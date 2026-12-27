import XCTest

// Tests for the disk store. Each test uses its own temp folder through the data dir hook.
// "Real filesystem" tests use the default FileOperations. "Injected failure" tests replace one file system call,
// so they check how VibeOS reports and survives an error, not how macOS produces it. The shell side of the
// acknowledgments (stale answers, retry without a model request) is in PersistenceShellTests.
final class PersistenceTests: XCTestCase {
    var dir: URL!
    var p: Persistence!

    override func setUp() {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-test-\(UUID().uuidString)")
        p = Persistence(env: ["VIBEOS_DATA_DIR": dir.path])
    }
    override func tearDown() { try? FileManager.default.removeItem(at: dir) }

    private func store(_ change: (inout FileOperations) -> Void) -> Persistence {
        var f = FileOperations()
        change(&f)
        return Persistence(env: ["VIBEOS_DATA_DIR": dir.path], files: f)
    }
    private struct Injected: Error {}
    private func kind(_ work: () throws -> Void) -> PersistenceError.Kind? {
        do { try work(); return nil } catch { return (error as? PersistenceError)?.kind }
    }
    private func contents(_ url: URL) -> String? { try? String(contentsOf: url, encoding: .utf8) }
    private func damagedCopies(_ folder: URL) -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension.hasPrefix("damaged-") }
    }

    func json(_ s: String) -> [String: Any] {
        (try? JSONSerialization.jsonObject(with: Data(s.utf8)) as? [String: Any]) ?? [:]
    }

    func testSafeNameReplacesSlashAndPlus() {
        XCTAssertEqual(Persistence.safeName("Notes"), "Tm90ZXM=")
        XCTAssertEqual(Persistence.safeName("???>>>"), "Pz8_Pj4-")
        XCTAssertFalse(Persistence.safeName("???>>>").contains("/"))
        XCTAssertFalse(Persistence.safeName("???>>>").contains("+"))
    }

    func testUnsafeNameIsTheInverse() {
        for n in ["Notes", "???>>>", "a b/c+d", "Ärger"] { XCTAssertEqual(Persistence.unsafeName(Persistence.safeName(n)), n) }
        XCTAssertNil(Persistence.unsafeName("!!!"))
    }

    // Real filesystem: scenarios 1 and 2. The replacement leaves no temporary file behind.
    func testSaveCacheWritesAndReplacesTheEntry() throws {
        try p.saveCache(app: "Notes", doc: "<p>x</p>", history: [["role": "user", "content": "hi"]], v: 12)
        try p.saveCache(app: "Notes", doc: "<p>y</p>", history: [], v: 12)
        let e = json(p.loadCacheJSON())["Notes"] as? [String: Any]
        XCTAssertEqual(e?["doc"] as? String, "<p>y</p>")
        XCTAssertEqual(e?["v"] as? Int, 12)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: p.cacheDir.path), [p.cacheFile("Notes").lastPathComponent])
    }

    func testCacheFileSitsInCacheDir() {
        XCTAssertEqual(p.cacheFile("A").deletingLastPathComponent().lastPathComponent, "cache")
        XCTAssertEqual(p.cacheFile("A").lastPathComponent, Persistence.safeName("A") + ".json")
    }

    // Real filesystem: the writer asks for an atomic write (scenarios 1, 3, 4).
    func testDefaultWriterIsAtomic() throws {
        let target = dir.appendingPathComponent("t.json")
        try Data("old".utf8).write(to: target)
        let before = try FileManager.default.attributesOfItem(atPath: target.path)[.systemFileNumber] as? Int
        try FileOperations().write(Data("new".utf8), target)
        let after = try FileManager.default.attributesOfItem(atPath: target.path)[.systemFileNumber] as? Int
        XCTAssertNotEqual(before, after, "an atomic write replaces the file instead of rewriting it")
    }

    // Scenario 5.
    func testSerializationFailureIsReported() {
        XCTAssertEqual(kind { try self.p.saveCache(app: "A", doc: Date(), history: [], v: 12) }, .serialization)
        XCTAssertEqual(kind { try self.p.savePrefs(["n": Double.nan]) }, .serialization)
        XCTAssertFalse(FileManager.default.fileExists(atPath: p.cacheFile("A").path))
    }

    // Injected failure: scenarios 6 and 8. A failed replacement keeps the valid data.
    func testFailedWriteIsReportedAndKeepsTheOldFile() throws {
        try p.saveCache(app: "A", doc: "<p>old</p>", history: [], v: 12)
        try p.saveFs(user: "u", fs: [["path": "/a"]])
        try p.savePrefs(["a": 1])
        let old = [contents(p.cacheFile("A")), contents(p.fsFile("u")), contents(p.prefsFile)]
        let broken = store { $0.write = { _, _ in throw Injected() } }
        XCTAssertEqual(kind { try broken.saveCache(app: "A", doc: "<p>new</p>", history: [], v: 12) }, .write)
        XCTAssertEqual(kind { try broken.saveFs(user: "u", fs: [["path": "/b"]]) }, .write)
        XCTAssertEqual(kind { try broken.savePrefs(["a": 2]) }, .write)
        XCTAssertEqual([contents(p.cacheFile("A")), contents(p.fsFile("u")), contents(p.prefsFile)], old)
    }

    // Real filesystem: scenario 7. The data folder path is a file, so no folder can be made.
    func testUnusableStorageFolderIsReported() throws {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("not-a-folder")
        try Data().write(to: file)
        let s = Persistence(env: ["VIBEOS_DATA_DIR": file.path])
        XCTAssertEqual(s.startError?.kind, .directory)
        XCTAssertEqual(kind { try s.saveCache(app: "A", doc: "<p>x</p>", history: [], v: 12) }, .directory)
        XCTAssertNil(p.startError)
    }

    // Real filesystem: scenario 9.
    func testMissingFilesGiveDefaultsWithoutIssues() throws {
        let loaded = p.loadCache()
        XCTAssertEqual(loaded.json, "{}")
        XCTAssertEqual(loaded.issues.count, 0)
        XCTAssertEqual(try p.loadFsJSON(user: "A"), "[]")
        XCTAssertEqual(try p.loadPrefsJSON(), "{}")
    }

    // Real filesystem: scenario 10. Invalid JSON and a wrong shape are skipped, reported and kept.
    func testDamagedCacheFilesAreSkippedReportedAndKept() throws {
        try p.saveCache(app: "Good", doc: "<p>ok</p>", history: [], v: 12)
        try "not json".write(to: p.cacheFile("Bad"), atomically: true, encoding: .utf8)
        try "[1]".write(to: p.cacheFile("Shape"), atomically: true, encoding: .utf8)
        let loaded = p.loadCache()
        XCTAssertEqual(Set(json(loaded.json).keys), ["Good"])
        XCTAssertEqual(loaded.issues.map(\.kind), [.corrupted, .corrupted])
        XCTAssertNotNil(loaded.issues.first(where: { $0.underlying != nil }), "the parser error is kept")
        XCTAssertEqual(contents(p.cacheFile("Bad")), "not json")
    }

    // Real filesystem: scenario 11. A damaged user file or prefs file is reported, and a later save keeps a copy.
    func testDamagedUserFilesAndPrefsAreNeverOverwritten() throws {
        try FileManager.default.createDirectory(at: p.baseDir, withIntermediateDirectories: true)
        try "{broken".write(to: p.fsFile("u"), atomically: true, encoding: .utf8)
        try #"{"installed":42}"#.write(to: p.prefsFile, atomically: true, encoding: .utf8)
        XCTAssertEqual(kind { _ = try self.p.loadFsJSON(user: "u") }, .corrupted)
        XCTAssertEqual(kind { _ = try self.p.loadPrefsJSON() }, .corrupted)
        // Injected failure: the replacement fails after the copy. The original stays in place.
        XCTAssertEqual(kind { try self.store { $0.write = { _, _ in throw Injected() } }.saveFs(user: "u", fs: []) }, .write)
        XCTAssertEqual(contents(p.fsFile("u")), "{broken")
        try p.saveFs(user: "u", fs: [])
        try p.savePrefs(["a": 1])
        XCTAssertEqual(damagedCopies(p.baseDir).compactMap { contents($0) }.sorted(), [#"{"installed":42}"#, "{broken"].sorted())
        XCTAssertEqual(try p.loadFsJSON(user: "u"), "[]")
    }

    // Injected failure: an unreadable file is reported and never replaced, also when it can be read again later.
    func testUnreadableFileIsNotOverwritten() throws {
        try p.saveFs(user: "u", fs: [["path": "/keep"]])
        var readable = false
        let s = store { f in
            let read = f.read
            f.read = { if !readable { throw CocoaError(.fileReadNoPermission) }; return try read($0) }
        }
        XCTAssertEqual(kind { _ = try s.loadFsJSON(user: "u") }, .read)
        readable = true
        XCTAssertEqual(kind { try s.saveFs(user: "u", fs: []) }, .read, "the shell never saw these files")
        XCTAssertTrue(try s.loadFsJSON(user: "u").contains("keep"))
        try s.saveFs(user: "u", fs: [])
    }

    // Real filesystem: scenario 12. Injected failure: scenario 13.
    func testDeleteIgnoresMissingFilesAndReportsOtherFailures() throws {
        try p.deleteCache(app: "Missing")
        try p.deleteFs(user: "Missing")
        try p.saveCache(app: "A", doc: "<p>x</p>", history: [], v: 12)
        let s = store { $0.remove = { _ in throw CocoaError(.fileWriteNoPermission) } }
        XCTAssertEqual(kind { try s.deleteCache(app: "A") }, .delete)
        try p.deleteCache(app: "A")
        XCTAssertFalse(FileManager.default.fileExists(atPath: p.cacheFile("A").path))
    }

    // Scenarios 14 and 15: the acknowledgment of the host.
    func testAcknowledgmentReportsSuccessAndSafeFailure() throws {
        let request: [String: Any] = ["rid": "r1", "key": "cache:Secret", "rev": 3, "app": "Secret", "doc": "<p>private</p>", "history": [], "v": 13]
        let ok = try XCTUnwrap(p.perform("savecache", request))
        XCTAssertEqual(ok["ok"] as? Bool, true)
        XCTAssertEqual(ok["rid"] as? String, "r1")
        XCTAssertEqual(ok["key"] as? String, "cache:Secret")
        XCTAssertEqual(ok["rev"] as? Int, 3)
        let failed = try XCTUnwrap(store { $0.write = { _, _ in throw CocoaError(.fileWriteOutOfSpace) } }.perform("savecache", request))
        XCTAssertEqual(failed["ok"] as? Bool, false)
        let error = try XCTUnwrap(failed["error"] as? String)
        XCTAssertTrue(error.contains("save app cache") && error.contains("640"), error)
        XCTAssertFalse(error.contains("Secret") || error.contains("private"), error)
        XCTAssertEqual(p.perform("savefs", ["rid": "r2"])?["ok"] as? Bool, false)
        XCTAssertNil(p.perform("loadfs", [:]))
    }

    // Real filesystem: scenario 18. Files written by earlier versions stay readable.
    func testFilesOfEarlierVersionsAreReadable() throws {
        try FileManager.default.createDirectory(at: p.cacheDir, withIntermediateDirectories: true)
        try #"{"doc":"<p>old</p>","history":[],"v":13}"#.write(to: p.cacheFile("Old"), atomically: true, encoding: .utf8)
        try #"[{"path":"\/Documents\/a.txt","content":"x","type":"text","modified":1}]"#.write(to: p.fsFile("user"), atomically: true, encoding: .utf8)
        try #"{"installed":[],"icons":{}}"#.write(to: p.prefsFile, atomically: true, encoding: .utf8)
        XCTAssertEqual((json(p.loadCacheJSON())["Old"] as? [String: Any])?["doc"] as? String, "<p>old</p>")
        XCTAssertTrue(try p.loadFsJSON(user: "user").contains("a.txt"))
        XCTAssertNotNil(json(try p.loadPrefsJSON())["installed"])
    }

    func testAppNameWithSlashAndPlusRoundTrips() throws {
        try p.saveCache(app: "???>>>", doc: "<p>z</p>", history: [], v: 12)
        XCTAssertNotNil(json(p.loadCacheJSON())["???>>>"])
    }

    // Injected failure: the app cache cannot be listed. A stored app that was never loaded is copied before a new one replaces it.
    func testAppsThatCouldNotBeListedAreKeptBeforeReplacing() throws {
        try p.saveCache(app: "A", doc: "<p>stored</p>", history: [["role": "user", "content": "x"]], v: 13)
        let s = store { $0.list = { _ in throw CocoaError(.fileReadNoPermission) } }
        XCTAssertEqual(s.loadCache().issues.map(\.kind), [.read])
        try s.saveCache(app: "A", doc: "<p>new</p>", history: [], v: 13)
        try s.saveCache(app: "B", doc: "<p>new</p>", history: [], v: 13)
        XCTAssertEqual(damagedCopies(p.cacheDir).compactMap { contents($0)?.contains("stored") }, [true])
        XCTAssertEqual(kind { try self.p.saveCache(app: "C", doc: "not a document", history: [], v: 13) }, .serialization)
        XCTAssertEqual(kind { try self.p.saveCache(app: "C", doc: "<p></p>", history: [["role": "system", "content": "x"]], v: 13) }, .serialization)
    }

    // Real filesystem: scenario 19.
    func testFsPerUserIsolationAndDelete() throws {
        try p.saveFs(user: "A", fs: [["path": "/a", "content": "1"]])
        try p.saveFs(user: "B", fs: [["path": "/b", "content": "2"]])
        XCTAssertTrue(try p.loadFsJSON(user: "A").contains("a"))
        XCTAssertFalse(try p.loadFsJSON(user: "A").contains("b\""))
        try p.deleteFs(user: "A")
        XCTAssertEqual(try p.loadFsJSON(user: "A"), "[]")
        XCTAssertNotEqual(try p.loadFsJSON(user: "B"), "[]")
    }

    func testFsFileLivesNextToCacheDirNotInside() {
        XCTAssertEqual(p.fsFile("P").deletingLastPathComponent().standardizedFileURL.path, dir.standardizedFileURL.path)
        XCTAssertTrue(p.fsFile("P").lastPathComponent.hasPrefix("fs_"))
        XCTAssertEqual(p.prefsFile.lastPathComponent, "prefs.json")
    }

    func testPrefsRoundTrip() throws {
        try p.savePrefs(["theme": "dark", "n": 3])
        let m = json(try p.loadPrefsJSON())
        XCTAssertEqual(m["theme"] as? String, "dark")
        XCTAssertEqual(m["n"] as? Int, 3)
    }

    func testDataDirHookIsUsed() {
        XCTAssertTrue(FileManager.default.fileExists(atPath: dir.appendingPathComponent("cache").path))
    }

    func testDefaultDataDirIsVibeOSFolder() {
        let d = Persistence(env: [:])
        XCTAssertEqual(d.baseDir.lastPathComponent, "VibeOS")
    }
}
