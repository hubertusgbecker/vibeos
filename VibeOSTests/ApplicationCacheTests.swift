import WebKit
import XCTest

// Regression tests for docs/changes/application-cache-consistency.md (the eight observable outcomes of its Intent).
// Unhosted XCTest: a WKWebView loads the production shell.html, resolved through #filePath, with a fake bridge.
// The fake bridge answers the store messages as Host.handleControl does, using the real Persistence in a
// temporary data directory. A deterministic fake model answers requests. No credentials, no network.
// The shell is an IIFE, so tests drive it through the DOM, its window.vibeos callbacks and bridge messages only.

enum HarnessError: Error, CustomStringConvertible {
    case missingShell(String)
    case timeout(String)
    var description: String {
        switch self {
        case .missingShell(let p): return "shell.html not found at \(p)"
        case .timeout(let what): return "timed out waiting for: \(what)"
        }
    }
}

// Encodes a Swift string as a JavaScript string literal.
func jsString(_ s: String) -> String {
    let data = try! JSONSerialization.data(withJSONObject: [s])
    return String(String(decoding: data, as: UTF8.self).dropFirst().dropLast())
}

// Deterministic stand-in for the Messages API. Each accepted answer is a full app document whose
// version counts the accepted answers for that app. Outcomes are consumed in order, one per request.
@MainActor
final class FakeModel {
    enum Reply { case text(String, truncated: Bool), failed(String) }
    struct Request { let id: String; let app: String; let kind: String; let model: String?; let messages: [String] }
    enum Outcome { case ok, truncated, failed, raw(String) }

    private(set) var requests: [Request] = []
    private(set) var versions: [String: Int] = [:]
    var outcomes: [Outcome] = []
    var holdApps: Set<String> = []
    private var appForId: [String: String] = [:]
    private var held: [String: [() -> Void]] = [:]

    func count(_ app: String, kind: String? = nil) -> Int {
        requests.filter { $0.app == app && (kind == nil || $0.kind == kind) }.count
    }

    func handle(id: String, model: String?, messages: [String], reply: @escaping (Reply) -> Void) {
        let last = messages.last ?? ""
        // The app name is in the first message of every request: the create-app task. Updates and repairs
        // from a window opened from the cache carry it too, so the id alone is not enough.
        let first = (try? JSONSerialization.jsonObject(with: Data((messages.first ?? "").utf8))) as? [String: Any]
        let kind: String, app: String
        if let name = first?["app"] as? String { appForId[id] = name }
        app = appForId[id] ?? "?"
        if last.hasPrefix("REPAIR:") {
            kind = "repair"
        } else if messages.count == 1, first?["task"] as? String == "create-app" {
            kind = "create"
        } else {
            kind = "update"
        }
        requests.append(Request(id: id, app: app, kind: kind, model: model, messages: messages))
        let work = { [self] in
            let outcome = outcomes.isEmpty ? Outcome.ok : outcomes.removeFirst()
            switch outcome {
            case .ok:
                versions[app, default: 0] += 1
                reply(.text(Self.document(app, versions[app]!), truncated: false))
            case .truncated:
                reply(.text("<!DOCTYPE html><html><body><p id=\"v\">" + app + " v", truncated: true))
            case .failed:
                reply(.failed("scripted failure"))
            case .raw(let text):
                reply(.text(text, truncated: false))
            }
        }
        if holdApps.contains(app) { held[app, default: []].append(work) } else { work() }
    }

    // Releases the held answers for an app; the next request for it is answered normally.
    func release(_ app: String) {
        holdApps.remove(app)
        let pending = held.removeValue(forKey: app) ?? []
        pending.forEach { $0() }
    }

    static func document(_ app: String, _ v: Int) -> String {
        "<!DOCTYPE html><html><body><p id=\"v\">\(app) v\(v)</p></body></html>"
    }
}

// One shell page with its own WKWebView, fake bridge, fake model, and a Persistence store.
@MainActor
final class CacheShell: NSObject, WKScriptMessageHandler {
    let webView: WKWebView
    let store: Persistence
    let model = FakeModel()
    private(set) var controls: [String] = []
    private(set) var saves: [String] = []
    private(set) var acks: [[String: Any]] = []
    var holdAcks = false

    // prefetchApps nil: prefetch off. A list: prefetch on for those apps (as Host sets VIBE_PREFETCH_APPS).
    init(dataDir: URL, prefetchApps: [String]?, files: FileOperations = FileOperations()) {
        store = Persistence(env: ["VIBEOS_DATA_DIR": dataDir.path], files: files)
        let config = WKWebViewConfiguration()
        var js = "window.VIBE_PREFETCH = \(prefetchApps != nil); window.VIBE_CONC = 2; window.VIBE_AUTOOPEN = \"\";"
        js += " window.VIBE_MODEL_COMPLEX = \"claude-sonnet-5-5\";"
        if let apps = prefetchApps { js += " window.VIBE_PREFETCH_APPS = [" + apps.map(jsString).joined(separator: ",") + "];" }
        config.userContentController.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 1024, height: 768), configuration: config)
        super.init()
        config.userContentController.add(self, name: "bridge")
    }

    func close() {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "bridge")
    }

    func load() async throws {
        let shell = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("VibeOS/shell.html")
        guard FileManager.default.fileExists(atPath: shell.path) else { throw HarnessError.missingShell(shell.path) }
        webView.loadFileURL(shell, allowingReadAccessTo: shell.deletingLastPathComponent())
        try await waitUntil("page load") { (try? await self.eval("document.readyState")) as? String == "complete" }
        try await waitUntil("cache load") { self.controls.contains("loadcache") }
    }

    // Bridge: messages from the shell. Store controls mirror Host.handleControl.
    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let text = message.body as? String,
              let obj = (try? JSONSerialization.jsonObject(with: Data(text.utf8))) as? [String: Any] else { return }
        if let name = obj["control"] as? String { control(name, obj); return }
        guard let id = obj["id"] as? String, let raw = obj["messages"] as? [[String: Any]] else { return }
        let contents = raw.compactMap { $0["content"] as? String }
        model.handle(id: id, model: obj["model"] as? String, messages: contents) { [weak self] reply in
            self?.deliver(id, reply)
        }
    }

    private func control(_ name: String, _ obj: [String: Any]) {
        controls.append(name)
        switch name {
        case "loadcache": push("window.vibeos.cacheLoaded(\(store.loadCacheJSON()))")
        case "savecache", "delcache", "savefs", "delfs", "saveprefs":
            // The same calls as Host.handleControl. Tests can hold acknowledgments back and deliver them later.
            if name == "savecache", let app = obj["app"] as? String { saves.append(app) }
            if let ack = store.perform(name, obj) { acks.append(ack); if !holdAcks { acknowledge(ack) } }
        case "loadfs":
            do { push("window.vibeos.fsLoaded(\(try store.loadFsJSON(user: obj["user"] as? String ?? "user")))") }
            catch { push("window.vibeos.loadFailed('fs')") }
        case "loadprefs":
            do { push("window.vibeos.prefsLoaded(\(try store.loadPrefsJSON()))") }
            catch { push("window.vibeos.loadFailed('prefs')") }
        default: break   // restart, export, screenshot, stress: outside the cache
        }
    }

    func acknowledge(_ ack: [String: Any]) {
        let data = try! JSONSerialization.data(withJSONObject: ack)
        push("window.vibeos.persisted(\(String(decoding: data, as: UTF8.self)))")
    }

    private func deliver(_ id: String, _ reply: FakeModel.Reply) {
        let js: String
        switch reply {
        case .text(let t, let truncated):
            js = "window.vibeos.chunk(\(jsString(id)), \(jsString(t))); window.vibeos.done(\(jsString(id)), \(truncated));"
        case .failed(let m):
            js = "window.vibeos.fail(\(jsString(id)), \(jsString(m)));"
        }
        push(js)
    }

    private func push(_ js: String) { webView.evaluateJavaScript(js, completionHandler: nil) }

    // MARK: UI driving (through the DOM, as a user would)

    func eval(_ js: String) async throws -> Any? { try await webView.evaluateJavaScript(js) }

    func window(_ app: String) -> String {
        "[...document.querySelectorAll('.win')].filter(w => w.querySelector('.title') && w.querySelector('.title').textContent === \(jsString(app)))[0]"
    }

    func openApp(_ app: String) async throws {
        let key = jsString("app:" + app)
        try await waitUntil("icon for \(app)") { (try? await self.eval("!!document.querySelector('[data-key=\(key)]')")) as? Bool == true }
        _ = try await eval("document.querySelector('[data-key=\(key)]').dispatchEvent(new MouseEvent('dblclick'))")
    }

    func closeWindow(_ app: String) async throws {
        _ = try await eval("(function(){ var w = \(window(app)); if (w) w.querySelector('.close-btn').click(); })()")
    }

    func windowCount(_ app: String) async throws -> Int {
        (try await eval("(function(){ return [...document.querySelectorAll('.win')].filter(w => w.querySelector('.title') && w.querySelector('.title').textContent === \(jsString(app))).length; })()") as? Int) ?? 0
    }

    // What the window shows: the document mounted in its app frame, or nil before a mount.
    func mountedVersion(_ app: String) async throws -> Int? {
        let srcdoc = (try await eval("(function(){ var w = \(window(app)); var f = w && w.querySelector('iframe.app'); return f ? f.srcdoc : null; })()")) as? String
        guard let s = srcdoc, let r = s.range(of: app + " v") else { return nil }
        return Int(s[r.upperBound...].prefix { $0.isNumber })
    }

    // An update or repair from the app frame: a message from its window, as a generated app sends one.
    func sendFromApp(_ app: String, vibe: String, key: String, text: String) async throws {
        _ = try await eval("""
        (function(){ var w = \(window(app)); var f = w.querySelector('iframe.app');
          window.dispatchEvent(new MessageEvent('message', { data: { vibe: \(jsString(vibe)), \(key): \(jsString(text)) }, source: f.contentWindow })); })()
        """)
    }

    // MARK: waiting

    func waitUntil(_ what: String, timeout: TimeInterval = 10, _ condition: () async -> Bool) async throws {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            if await condition() { return }
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        throw HarnessError.timeout(what)
    }
}

@MainActor
final class ApplicationCacheTests: XCTestCase {
    private var dataDir: URL!
    private var shells: [CacheShell] = []

    override func setUp() async throws {
        dataDir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-cache-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        shells.forEach { $0.close() }
        shells = []
        try? FileManager.default.removeItem(at: dataDir)
    }

    private func makeShell(prefetch: [String]? = nil) -> CacheShell {
        let s = CacheShell(dataDir: dataDir, prefetchApps: prefetch)
        shells.append(s)
        return s
    }

    private func settle(_ seconds: Double = 0.4) async throws {
        try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    private func waitForVersion(_ shell: CacheShell, _ app: String, _ v: Int) async throws {
        try await shell.waitUntil("\(app) shows v\(v)") { (try? await shell.mountedVersion(app)) == v }
    }

    // Opens an app, waits for its first version, and closes the window.
    private func generate(_ shell: CacheShell, _ app: String) async throws {
        try await shell.openApp(app)
        try await waitForVersion(shell, app, 1)
        try await shell.closeWindow(app)
    }

    // Viability: the production shell loads under unhosted XCTest and its bridge messages arrive.
    func testShellLoadsAndDeliversBridgeMessages() async throws {
        let shell = makeShell()
        try await shell.load()
        XCTAssertTrue(shell.controls.contains("loadcache"))
        XCTAssertTrue(shell.controls.contains("loadprefs"))
    }

    // Outcome 1: cache reuse after generation (reopen in the same session, no request).
    func testGeneratedAppReopensFromCacheWithoutRequest() async throws {
        let shell = makeShell()
        try await shell.load()
        try await generate(shell, "Notepad")
        try await shell.openApp("Notepad")
        try await waitForVersion(shell, "Notepad", 1)
        try await settle()
        XCTAssertEqual(shell.model.count("Notepad"), 1)
        XCTAssertEqual(shell.saves.filter { $0 == "Notepad" }.count, 1)
    }

    // Outcome 2: a full update is cached, so reopening shows it without a request.
    func testFullUpdateReopensFromCacheWithoutRequest() async throws {
        let shell = makeShell()
        try await shell.load()
        try await generate(shell, "Notepad")
        try await shell.openApp("Notepad")
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "make it blue")
        try await waitForVersion(shell, "Notepad", 2)
        XCTAssertEqual(shell.model.requests.last?.model, "claude-sonnet-5-5")
        try await shell.closeWindow("Notepad")
        try await shell.openApp("Notepad")
        try await waitForVersion(shell, "Notepad", 2)
        try await settle()
        XCTAssertEqual(shell.model.count("Notepad"), 2, "one create and one update, nothing on reopen")
    }

    // Outcome 3: a repaired app is cached, so reopening shows the repair without a request.
    func testRepairReopensFromCacheWithoutRequest() async throws {
        let shell = makeShell()
        try await shell.load()
        try await generate(shell, "Calculator")
        try await shell.openApp("Calculator")
        try await shell.sendFromApp("Calculator", vibe: "apperror", key: "text", text: "ReferenceError: total is not defined")
        try await shell.waitUntil("repair request") { shell.model.count("Calculator", kind: "repair") == 1 }
        try await waitForVersion(shell, "Calculator", 2)
        XCTAssertEqual(shell.model.requests.last?.model, "claude-sonnet-5-5")
        try await shell.closeWindow("Calculator")
        try await shell.openApp("Calculator")
        try await waitForVersion(shell, "Calculator", 2)
        try await settle()
        XCTAssertEqual(shell.model.count("Calculator"), 2)
    }

    // Outcome 4: a prefetched app is cached; opening it later makes no request.
    func testPrefetchedAppOpensFromCacheWithoutRequest() async throws {
        let shell = makeShell(prefetch: ["Paint"])
        try await shell.load()
        try await shell.waitUntil("prefetch saved") { shell.saves.contains("Paint") }
        try await shell.openApp("Paint")
        try await waitForVersion(shell, "Paint", 1)
        try await settle()
        XCTAssertEqual(shell.model.count("Paint"), 1)
    }

    // Outcome 5: restart. A new shell page with the same data directory reopens the app from disk.
    func testRestartReopensUpdatedAppFromDisk() async throws {
        let first = makeShell()
        try await first.load()
        try await generate(first, "Notepad")
        try await first.openApp("Notepad")
        try await first.sendFromApp("Notepad", vibe: "event", key: "text", text: "make it blue")
        try await waitForVersion(first, "Notepad", 2)
        try await first.closeWindow("Notepad")
        first.close()

        let second = makeShell()
        try await second.load()
        try await second.openApp("Notepad")
        try await waitForVersion(second, "Notepad", 2)
        try await settle()
        XCTAssertEqual(second.model.requests.count, 0, "restart must not make a request")
    }

    // Outcome 6: joining an in-flight prefetch makes no second request.
    func testOpeningDuringPrefetchJoinsOneRequest() async throws {
        let shell = makeShell(prefetch: ["Minesweeper"])
        shell.model.holdApps = ["Minesweeper"]
        try await shell.load()
        try await shell.waitUntil("prefetch request") { shell.model.count("Minesweeper") == 1 }
        try await shell.openApp("Minesweeper")
        try await shell.waitUntil("window open") { (try? await shell.windowCount("Minesweeper")) == 1 }
        try await settle()
        shell.model.release("Minesweeper")
        try await waitForVersion(shell, "Minesweeper", 1)
        try await settle()
        XCTAssertEqual(shell.model.count("Minesweeper"), 1)
    }

    // Outcome 7: active history edits are isolated from the cache. A truncated edit in one window
    // must not appear in the history of a window opened later from the cache.
    func testEditsInOpenWindowDoNotChangeCachedHistory() async throws {
        let shell = makeShell()
        try await shell.load()
        try await generate(shell, "Notepad")
        try await shell.openApp("Notepad")
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "first")
        try await waitForVersion(shell, "Notepad", 2)
        shell.model.outcomes = [.truncated]
        try await settle()
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "bad")
        try await shell.waitUntil("truncated edit answered") { shell.model.count("Notepad", kind: "update") == 2 }
        try await settle()
        try await shell.closeWindow("Notepad")
        try await shell.openApp("Notepad")
        try await waitForVersion(shell, "Notepad", 2)
        try await settle()
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "second")
        try await shell.waitUntil("reopened edit sent") { shell.model.count("Notepad", kind: "update") == 3 }
        let messages = shell.model.requests.last?.messages ?? []
        XCTAssertEqual(messages.count, 5, "create, answer, first, answer, second")
        XCTAssertFalse(messages.contains { $0.contains("bad") }, "a truncated edit must not reach the cache")
    }

    // Outcome 8: failed and truncated answers keep the last valid snapshot, on screen and on disk.
    func testFailedAndTruncatedAnswersKeepLastValidSnapshot() async throws {
        let shell = makeShell()
        try await shell.load()
        try await generate(shell, "Notepad")
        try await shell.openApp("Notepad")
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "first")
        try await waitForVersion(shell, "Notepad", 2)
        let savesBefore = shell.saves.count
        shell.model.outcomes = [.truncated, .failed]
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "broken one")
        try await shell.waitUntil("truncated answer") { shell.model.count("Notepad", kind: "update") == 2 }
        try await settle()
        try await shell.sendFromApp("Notepad", vibe: "event", key: "text", text: "broken two")
        try await shell.waitUntil("failed answer") { shell.model.count("Notepad", kind: "update") == 3 }
        try await settle()
        XCTAssertEqual(shell.saves.count, savesBefore, "no commit for a truncated or failed answer")
        let mounted = try await shell.mountedVersion("Notepad")
        XCTAssertEqual(mounted, 2)
        try await shell.closeWindow("Notepad")
        try await shell.openApp("Notepad")
        try await waitForVersion(shell, "Notepad", 2)
        try await settle()
        XCTAssertEqual(shell.model.count("Notepad"), 4, "one create and three updates; reopen makes no request")
    }
}
