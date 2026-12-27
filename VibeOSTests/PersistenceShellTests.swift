import WebKit
import XCTest

// The shell side of the persistence acknowledgments, in the production shell with the real store.
// Scenario 16: a late answer for an older revision. Scenario 17: retry without a model request.
@MainActor
final class PersistenceShellTests: XCTestCase {
    private var dataDir: URL!
    private var shells: [CacheShell] = []

    override func setUp() async throws {
        dataDir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-ack-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        shells.forEach { $0.close() }
        shells = []
        try? FileManager.default.removeItem(at: dataDir)
    }

    // A writer that fails while `failing` is true.
    private final class Switch { var failing = false }

    private func makeShell(_ fail: Switch) async throws -> CacheShell {
        var files = FileOperations()
        files.write = { data, url in
            if fail.failing { throw CocoaError(.fileWriteOutOfSpace) }
            try data.write(to: url, options: .atomic)
        }
        let s = CacheShell(dataDir: dataDir, prefetchApps: nil, files: files)
        shells.append(s)
        try await s.load()
        _ = try await s.eval("window.VIBE_PLAN = false")
        return s
    }

    private func run(_ s: CacheShell, _ app: String) async throws {
        _ = try await s.eval("(function(){ document.getElementById('runname').value = \(jsString(app)); document.getElementById('runbtn').click(); })()")
    }

    private func unsavedShown(_ s: CacheShell) async throws -> Bool {
        (try await s.eval("!document.getElementById('unsaved').classList.contains('hidden')")) as? Bool == true
    }

    private func settle() async throws { try await Task.sleep(nanoseconds: 500_000_000) }

    func testFailedSaveIsShownAndRetriedWithoutModelRequest() async throws {
        let fail = Switch()
        fail.failing = true
        let s = try await makeShell(fail)
        try await run(s, "Clock")
        try await s.waitUntil("failure shown") { (try? await self.unsavedShown(s)) == true }
        XCTAssertNil(try? Data(contentsOf: s.store.cacheFile("Clock")))
        try await s.closeWindow("Clock")
        try await run(s, "Clock")
        try await s.waitUntil("still usable from memory") { (try? await s.mountedVersion("Clock")) == 1 }

        fail.failing = false
        _ = try await s.eval("document.getElementById('unsaved').click()")
        try await s.waitUntil("saved") { (try? await self.unsavedShown(s)) == false }
        XCTAssertNotNil(try? Data(contentsOf: s.store.cacheFile("Clock")))
        XCTAssertEqual(s.model.count("Clock"), 1, "the retry writes the same data without a model request")
    }

    func testLateAnswerForOlderRevisionDoesNotMarkNewerOneSaved() async throws {
        let fail = Switch()
        let s = try await makeShell(fail)
        s.holdAcks = true
        try await run(s, "Clock")
        try await s.waitUntil("first save") { s.acks.count == 1 }
        fail.failing = true
        try await s.sendFromApp("Clock", vibe: "event", key: "text", text: "change")
        try await s.waitUntil("second save") { s.acks.count == 2 }
        s.acknowledge(s.acks[1])
        try await s.waitUntil("failure shown") { (try? await self.unsavedShown(s)) == true }
        s.acknowledge(s.acks[0])   // the late success of revision 1
        try await settle()
        let shown = try await unsavedShown(s)
        XCTAssertTrue(shown, "revision 2 is not on disk")
    }

    // User files that could not be read: a retry loads them first and keeps both the stored files and the new ones.
    func testRetryAfterAnUnreadableFileMergesInsteadOfReplacing() async throws {
        let plain = Persistence(env: ["VIBEOS_DATA_DIR": dataDir.path])
        try plain.saveFs(user: "user", fs: [["path": "/Documents/stored.txt", "content": "old"], ["path": "/Documents/gone.txt", "content": "x"]])
        let fail = Switch()
        fail.failing = true
        var files = FileOperations()
        let read = files.read
        files.read = { if fail.failing { throw CocoaError(.fileReadNoPermission) }; return try read($0) }
        let s = CacheShell(dataDir: dataDir, prefetchApps: nil, files: files)
        shells.append(s)
        try await s.load()
        _ = try await s.eval("window.VIBE_PLAN = false")
        _ = try await s.eval("window.webkit.messageHandlers.bridge.postMessage(JSON.stringify({control:'loadfs', user:'user'})); 0")
        try await settle()
        try await run(s, "Clock")
        try await s.waitUntil("app shown") { (try? await s.mountedVersion("Clock")) == 1 }
        _ = try await s.eval("""
        (function(){ var f = \(s.window("Clock")).querySelector('iframe.app');
          window.dispatchEvent(new MessageEvent('message', { data: { vibe: 'fs-write', path: '/Documents/new.txt', content: 'new' }, source: f.contentWindow })); })()
        """)
        try await s.waitUntil("failure shown") { (try? await self.unsavedShown(s)) == true }
        _ = try await s.eval("""
        (function(){ var f = \(s.window("Clock")).querySelector('iframe.app');
          window.dispatchEvent(new MessageEvent('message', { data: { vibe: 'fs-delete', path: '/Documents/gone.txt' }, source: f.contentWindow })); })()
        """)
        _ = try await s.eval("document.getElementById('unsaved').click()")   // still unreadable
        try await settle()
        fail.failing = false
        _ = try await s.eval("document.getElementById('unsaved').click(); document.getElementById('unsaved').click()")
        try await s.waitUntil("saved") { (try? await self.unsavedShown(s)) == false }
        try await settle()
        let stored = try plain.loadFsJSON(user: "user")
        XCTAssertTrue(stored.contains("stored.txt") && stored.contains("new.txt"), stored)
        XCTAssertFalse(stored.contains("gone.txt"), "a file deleted meanwhile stays deleted")
    }

    func testDamagedStoredFilesAreReportedNotOverwritten() async throws {
        let store = Persistence(env: ["VIBEOS_DATA_DIR": dataDir.path])
        try "{broken".write(to: store.fsFile("user"), atomically: true, encoding: .utf8)
        let s = try await makeShell(Switch())
        _ = try await s.eval("window.webkit.messageHandlers.bridge.postMessage(JSON.stringify({control:'loadfs', user:'user'})); 0")
        try await settle()
        XCTAssertEqual(try String(contentsOf: store.fsFile("user"), encoding: .utf8), "{broken")
    }
}
