import XCTest

// Tests for the disk store. Each test uses its own temp folder through the data dir hook.
final class PersistenceTests: XCTestCase {
    var dir: URL!
    var p: Persistence!

    override func setUp() {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-test-\(UUID().uuidString)")
        p = Persistence(env: ["VIBEOS_DATA_DIR": dir.path])
    }
    override func tearDown() { try? FileManager.default.removeItem(at: dir) }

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

    func testSaveCacheWritesFileAndLoadReturnsIt() {
        p.saveCache(app: "Notes", doc: "<p>x</p>", history: [["role": "user", "content": "hi"]], v: 12)
        XCTAssertTrue(FileManager.default.fileExists(atPath: p.cacheFile("Notes").path))
        let m = json(p.loadCacheJSON())
        let e = m["Notes"] as? [String: Any]
        XCTAssertEqual(e?["doc"] as? String, "<p>x</p>")
        XCTAssertEqual(e?["v"] as? Int, 12)
        XCTAssertEqual((e?["history"] as? [[String: Any]])?.count, 1)
    }

    func testCacheFileSitsInCacheDir() {
        XCTAssertEqual(p.cacheFile("A").deletingLastPathComponent().lastPathComponent, "cache")
        XCTAssertEqual(p.cacheFile("A").lastPathComponent, Persistence.safeName("A") + ".json")
    }

    func testDeleteCacheRemovesFileAndMissingIsNoCrash() {
        p.saveCache(app: "A", doc: "x", history: [], v: 12)
        p.deleteCache(app: "A")
        XCTAssertFalse(FileManager.default.fileExists(atPath: p.cacheFile("A").path))
        p.deleteCache(app: "Missing")
    }

    func testLoadCacheSkipsCorruptFiles() throws {
        p.saveCache(app: "Good", doc: "ok", history: [], v: 12)
        try "not json".write(to: p.cacheFile("Bad"), atomically: true, encoding: .utf8)
        let m = json(p.loadCacheJSON())
        XCTAssertNotNil(m["Good"])
        XCTAssertNil(m["Bad"])
    }

    func testLoadCacheEmptyIsEmptyObject() { XCTAssertEqual(p.loadCacheJSON(), "{}") }

    func testAppNameWithSlashAndPlusRoundTrips() {
        p.saveCache(app: "???>>>", doc: "z", history: [], v: 12)
        XCTAssertNotNil(json(p.loadCacheJSON())["???>>>"])
    }

    func testFsPerUserIsolationAndDelete() {
        p.saveFs(user: "A", fs: [["path": "/a", "content": "1"]])
        p.saveFs(user: "B", fs: [["path": "/b", "content": "2"]])
        XCTAssertTrue(p.loadFsJSON(user: "A").contains("/a"))
        XCTAssertFalse(p.loadFsJSON(user: "A").contains("/b"))
        p.deleteFs(user: "A")
        XCTAssertEqual(p.loadFsJSON(user: "A"), "[]")
        XCTAssertTrue(p.loadFsJSON(user: "B").contains("/b"))
    }

    func testFsFileLivesNextToCacheDirNotInside() {
        XCTAssertEqual(p.fsFile("P").deletingLastPathComponent().standardizedFileURL.path, dir.standardizedFileURL.path)
        XCTAssertTrue(p.fsFile("P").lastPathComponent.hasPrefix("fs_"))
        XCTAssertEqual(p.prefsFile.lastPathComponent, "prefs.json")
    }

    func testPrefsRoundTripAndDefault() {
        XCTAssertEqual(p.loadPrefsJSON(), "{}")
        p.savePrefs(["theme": "dark", "n": 3])
        let m = json(p.loadPrefsJSON())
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
