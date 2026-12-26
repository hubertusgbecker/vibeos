import WebKit
import XCTest

// Remote control for the production shell, for tests and for interactive checks without any macOS permission.
// It drives the real shell.html in a WKWebView through the DOM, as a user does: the Run dialog, the desktop
// icons, the window close button and messages from an app frame. It reads the window state from the DOM and the
// cache from the temporary data directory. It builds on CacheShell (fake bridge, fake model, real Persistence),
// so it needs no credentials, no network, no Accessibility and no Screen Recording grant.
//
// A restart opens a new page on the same data directory, as a new start of VibeOS does. Keep the remote
// referenced for the whole test: WebKit fails when a web view is released while its page is still loading.
@MainActor
final class AppRemote {
    enum AppState: Equatable {
        case absent                       // no window with this title
        case generating                   // window open, no app mounted yet
        case shown(version: Int?)         // an app document is mounted; version of the scripted document
        case failed(String)               // the window shows an error; the status text
    }

    struct CacheEntry: Equatable {
        let schema: Int?
        let documentBytes: Int
        let historyCount: Int
    }

    private(set) var shell: CacheShell
    private var retired: [CacheShell] = []
    private let dataDir: URL
    private let prefetchApps: [String]?
    private let planning: Bool

    // planning false: a new app is made in one request. true: the shell plans it first, as in production.
    init(dataDir: URL, prefetchApps: [String]? = nil, planning: Bool = false) {
        self.dataDir = dataDir
        self.prefetchApps = prefetchApps
        self.planning = planning
        shell = CacheShell(dataDir: dataDir, prefetchApps: prefetchApps)
    }

    var model: FakeModel { shell.model }

    // MARK: life cycle

    func start() async throws {
        try await shell.load()
        if !planning { _ = try await shell.eval("window.VIBE_PLAN = false") }
    }

    func stop() {
        shell.close()
        retired.forEach { $0.close() }
    }

    // A new start of VibeOS on the same data directory. Pending model answers of the old page are lost.
    func restart() async throws {
        shell.close()
        retired.append(shell)
        shell = CacheShell(dataDir: dataDir, prefetchApps: prefetchApps)
        try await start()
    }

    // MARK: desktop

    // The Start menu's Run field, typed and confirmed: opens any name, also one without an icon.
    func run(_ name: String) async throws {
        _ = try await shell.eval("""
        (function(){ var i = document.getElementById('runname'); i.value = \(jsString(name)); document.getElementById('runbtn').click(); })()
        """)
    }

    func doubleClickIcon(_ name: String) async throws { try await shell.openApp(name) }

    func closeWindow(_ name: String) async throws { try await shell.closeWindow(name) }

    func windowTitles() async throws -> [String] {
        (try await shell.eval("[...document.querySelectorAll('.win .title')].map(t => t.textContent)") as? [String]) ?? []
    }

    // MARK: app window

    func state(of name: String) async throws -> AppState {
        let found = try await shell.eval("""
        (function(){
          var w = [...document.querySelectorAll('.win')].filter(w => w.querySelector('.title') && w.querySelector('.title').textContent === \(jsString(name)))[0];
          if (!w) return ['absent', ''];
          if (w.classList.contains('failed')) { var s = w.querySelector('.status'); return ['failed', s ? s.textContent : '']; }
          if (w.querySelector('iframe.app')) return ['shown', ''];
          return ['generating', ''];
        })()
        """) as? [String]
        guard let r = found, r.count == 2 else { return .absent }
        switch r[0] {
        case "shown": return .shown(version: try await shell.mountedVersion(name))
        case "failed": return .failed(r[1])
        case "generating": return .generating
        default: return .absent
        }
    }

    // A message from the app frame, as a generated app sends one when the user clicks or edits.
    func sendEvent(_ name: String, text: String) async throws {
        try await shell.sendFromApp(name, vibe: "event", key: "text", text: text)
    }

    // MARK: model

    func holdAnswers(for app: String) { model.holdApps.insert(app) }
    func releaseAnswers(for app: String) { model.release(app) }

    // Requests over all starts of this remote, so a restart does not hide a repeated request.
    func requestCount(_ app: String, kind: String? = nil) -> Int {
        (retired.map { $0.model } + [shell.model]).reduce(0) { $0 + $1.count(app, kind: kind) }
    }

    // MARK: cache on disk (names and sizes only, never the content)

    func cachedApps() -> [String] {
        let files = (try? FileManager.default.contentsOfDirectory(atPath: shell.store.cacheDir.path)) ?? []
        return files.filter { $0.hasSuffix(".json") }
            .compactMap { Persistence.unsafeName(String($0.dropLast(5))) }
            .sorted()
    }

    func cacheEntry(_ name: String) -> CacheEntry? {
        guard let data = try? Data(contentsOf: shell.store.cacheFile(name)),
              let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        return CacheEntry(schema: obj["v"] as? Int,
                          documentBytes: (obj["doc"] as? String)?.utf8.count ?? 0,
                          historyCount: (obj["history"] as? [Any])?.count ?? 0)
    }

    // MARK: waiting

    func waitUntil(_ what: String, timeout: TimeInterval = 10, _ condition: () async -> Bool) async throws {
        try await shell.waitUntil(what, timeout: timeout, condition)
    }

    func waitUntilShown(_ name: String, version: Int? = nil) async throws {
        try await shell.waitUntil("\(name) is shown") {
            guard case .shown(let v)? = try? await self.state(of: name) else { return false }
            return version == nil || v == version
        }
    }

    func waitUntilCommitted(_ name: String) async throws {
        try await shell.waitUntil("\(name) is committed") { self.shell.saves.contains(name) }
    }

    // Lets pending bridge messages and timers run before a negative check.
    func settle(_ seconds: Double = 0.4) async throws {
        try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }
}
