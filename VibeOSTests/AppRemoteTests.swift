import XCTest

// Scenarios driven through AppRemote: the production shell, operated like a user, with a fake model and a real
// store in a temporary directory. They check what the cache must do for a person who creates, closes, reopens
// and restarts. No credentials, no network, no macOS permission.
@MainActor
final class AppRemoteTests: XCTestCase {
    private var dataDir: URL!
    private var remotes: [AppRemote] = []

    override func setUp() async throws {
        dataDir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-remote-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        remotes.forEach { $0.stop() }
        remotes = []
        try? FileManager.default.removeItem(at: dataDir)
    }

    private func makeRemote(prefetch: [String]? = nil, planning: Bool = false) async throws -> AppRemote {
        let r = AppRemote(dataDir: dataDir, prefetchApps: prefetch, planning: planning)
        remotes.append(r)
        try await r.start()
        return r
    }

    // The Run dialog opens any name. The new app is committed to memory and to disk.
    func testRunDialogCreatesAndCommitsANewApp() async throws {
        let name = "Notepad with green background"
        let r = try await makeRemote()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.waitUntilCommitted(name)
        let titles = try await r.windowTitles()
        XCTAssertEqual(titles, [name])
        XCTAssertEqual(r.cachedApps(), [name])
        let entry = try XCTUnwrap(r.cacheEntry(name))
        XCTAssertGreaterThan(entry.documentBytes, 0)
        XCTAssertEqual(entry.historyCount, 2, "the create request and the answer")
    }

    // Closing the window after the app is shown keeps the app: reopening makes no new request.
    func testCloseAndReopenShowsTheSameAppWithoutANewRequest() async throws {
        let name = "Notepad with green background"
        let r = try await makeRemote()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.closeWindow(name)
        let afterClose = try await r.state(of: name)
        XCTAssertEqual(afterClose, .absent)
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.settle()
        XCTAssertEqual(r.requestCount(name), 1)
    }

    // A restart opens a new page on the same data directory: the app comes from disk, not from the model.
    func testRestartReopensTheAppFromDisk() async throws {
        let name = "Notepad with green background"
        let r = try await makeRemote()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.waitUntilCommitted(name)
        try await r.closeWindow(name)
        try await r.restart()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.settle()
        XCTAssertEqual(r.requestCount(name), 1, "no request after the restart")
    }

    // An update from the open app is committed too: after a restart the app shows the update.
    func testUpdateSurvivesRestart() async throws {
        let name = "Notepad with green background"
        let r = try await makeRemote()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        try await r.sendEvent(name, text: "make it blue")
        try await r.waitUntilShown(name, version: 2)
        try await r.settle()
        try await r.closeWindow(name)
        try await r.restart()
        try await r.run(name)
        try await r.waitUntilShown(name, version: 2)
        try await r.settle()
        XCTAssertEqual(r.requestCount(name), 2, "one create and one update, none after the restart")
    }

    // A failed answer leaves the window with an error and commits nothing.
    func testFailedCreateIsReportedAndNotCommitted() async throws {
        let name = "Broken app"
        let r = try await makeRemote()
        r.model.outcomes = [.failed]
        try await r.run(name)
        try await r.waitUntil("\(name) failed") {
            if case .failed? = try? await r.state(of: name) { return true } else { return false }
        }
        try await r.settle()
        XCTAssertEqual(r.cachedApps(), [])
    }

    // An answer that arrives after its window was closed is still saved, and opening the app shows it without a new request.
    func testCloseWhileGeneratingKeepsTheFinishedApp() async throws {
        let name = "Notepad with green background"
        let r = try await makeRemote()
        r.holdAnswers(for: name)
        try await r.run(name)
        try await r.waitUntil("request sent") { r.requestCount(name) == 1 }
        try await r.closeWindow(name)
        r.releaseAnswers(for: name)
        try await r.waitUntilCommitted(name)
        XCTAssertTrue(r.cachedApps().contains(name))
        try await r.run(name)
        try await r.waitUntilShown(name, version: 1)
        XCTAssertEqual(r.requestCount(name), 1)
    }

    func testReopenWhileGeneratingShowsTheSameRequest() async throws {
        let name = "Clock"
        let r = try await makeRemote()
        r.holdAnswers(for: name)
        try await r.run(name)
        try await r.waitUntil("request sent") { r.requestCount(name) == 1 }
        try await r.closeWindow(name)
        try await r.run(name)
        r.releaseAnswers(for: name)
        try await r.waitUntilShown(name, version: 1)
        XCTAssertEqual(r.requestCount(name), 1)
    }

    // The host can deliver an answer of the old page after a restart. Ids of two page loads must not collide.
    func testRequestIdsDifferBetweenPageLoads() async throws {
        let r = try await makeRemote()
        try await r.run("Clock")
        try await r.waitUntil("first request") { r.requestCount("Clock") == 1 }
        let first = r.model.requests[0].id
        try await r.restart()
        try await r.run("Timer")
        try await r.waitUntil("request after restart") { r.requestCount("Timer") == 1 }
        XCTAssertNotEqual(r.model.requests[0].id, first)
    }

    // A stream that ends inside the document is not an app.
    func testIncompleteDocumentIsNotSaved() async throws {
        for (i, answer) in ["<!DOCTYPE html><html><body><script>function broken(", "<div><script>function broken("].enumerated() {
            let r = try await makeRemote()
            r.model.outcomes = [.raw(answer)]
            try await r.run("Clock\(i)")
            try await r.waitUntil("failure shown") { if case .failed? = try? await r.state(of: "Clock\(i)") { return true }; return false }
            XCTAssertEqual(r.cachedApps(), [])
        }
    }
}
