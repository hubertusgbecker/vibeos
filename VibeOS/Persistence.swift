import Foundation

// Disk store for the app cache, the per-user files and the prefs.
// Layout: <data dir>/cache/<name>.json, <data dir>/fs_<name>.json, <data dir>/prefs.json
// <name> is the base64 of the key, with "/" as "_" and "+" as "-".
// The data dir is Application Support/VibeOS, or VIBEOS_DATA_DIR when it is set (test hook).
struct Persistence {
    let cacheDir: URL
    var baseDir: URL { cacheDir.deletingLastPathComponent() }
    var prefsFile: URL { baseDir.appendingPathComponent("prefs.json") }

    init(env: [String: String] = ProcessInfo.processInfo.environment) {
        let base: URL
        if let o = env["VIBEOS_DATA_DIR"], !o.isEmpty {
            base = URL(fileURLWithPath: o, isDirectory: true)
        } else {
            base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("VibeOS", isDirectory: true)
        }
        cacheDir = base.appendingPathComponent("cache", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
    }

    static func safeName(_ s: String) -> String {
        Data(s.utf8).base64EncodedString()
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "+", with: "-")
    }

    static func unsafeName(_ s: String) -> String? {
        let b64 = s.replacingOccurrences(of: "_", with: "/").replacingOccurrences(of: "-", with: "+")
        guard let d = Data(base64Encoded: b64) else { return nil }
        return String(data: d, encoding: .utf8)
    }

    func cacheFile(_ app: String) -> URL { cacheDir.appendingPathComponent(Self.safeName(app) + ".json") }
    func fsFile(_ user: String) -> URL { baseDir.appendingPathComponent("fs_" + Self.safeName(user) + ".json") }

    func saveCache(app: String, doc: Any, history: Any, v: Any) {
        let entry: [String: Any] = ["doc": doc, "history": history, "v": v]
        if let data = try? JSONSerialization.data(withJSONObject: entry) { try? data.write(to: cacheFile(app)) }
    }

    func deleteCache(app: String) { try? FileManager.default.removeItem(at: cacheFile(app)) }

    /// JSON text of {appName: entry}. Corrupt files are skipped.
    func loadCacheJSON() -> String {
        var map: [String: Any] = [:]
        if let files = try? FileManager.default.contentsOfDirectory(at: cacheDir, includingPropertiesForKeys: nil) {
            for f in files where f.pathExtension == "json" {
                guard let data = try? Data(contentsOf: f),
                      let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let app = Self.unsafeName(f.deletingPathExtension().lastPathComponent)
                else { continue }
                map[app] = obj
            }
        }
        if let data = try? JSONSerialization.data(withJSONObject: map), let s = String(data: data, encoding: .utf8) { return s }
        return "{}"
    }

    func saveFs(user: String, fs: Any) {
        if let data = try? JSONSerialization.data(withJSONObject: fs) { try? data.write(to: fsFile(user)) }
    }
    func deleteFs(user: String) { try? FileManager.default.removeItem(at: fsFile(user)) }
    func loadFsJSON(user: String) -> String {
        if let d = try? Data(contentsOf: fsFile(user)), let s = String(data: d, encoding: .utf8) { return s }
        return "[]"
    }

    func savePrefs(_ prefs: Any) {
        if let data = try? JSONSerialization.data(withJSONObject: prefs) { try? data.write(to: prefsFile) }
    }
    func loadPrefsJSON() -> String {
        if let d = try? Data(contentsOf: prefsFile), let s = String(data: d, encoding: .utf8) { return s }
        return "{}"
    }
}
