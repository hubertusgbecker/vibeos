import Foundation

// Disk store for the app cache, the per-user files and the prefs.
// Layout: <data dir>/cache/<name>.json, <data dir>/fs_<name>.json, <data dir>/prefs.json
// <name> is the base64 of the key, with "/" as "_" and "+" as "-".
// The data dir is Application Support/VibeOS, or VIBEOS_DATA_DIR when it is set (test hook).
// Every write is atomic: the new file replaces the old one only when it is complete. This does not guarantee
// durability on a power loss. A damaged file is copied to <file>.damaged-<time> before it is replaced. A file that
// could not be read is not written until it is read again.

// What failed, and why. The text names the operation and the system error code, never file contents or names.
struct PersistenceError: Error, CustomStringConvertible {
    enum Kind: String { case directory, serialization, write, read, corrupted, delete, request }
    let kind: Kind
    let operation: String
    var underlying: Error? = nil
    var note: String? = nil

    var description: String {
        let what: String
        switch kind {
        case .directory: what = "the storage folder cannot be used"
        case .serialization: what = "the data cannot be written as JSON"
        case .write: what = "the file cannot be written"
        case .read: what = "the stored file cannot be read"
        case .corrupted: what = "the stored file is damaged"
        case .delete: what = "the file cannot be deleted"
        case .request: what = "the request is incomplete"
        }
        let copy = note.map { "; " + $0 } ?? ""
        guard let e = underlying as NSError? else { return "\(operation): \(what)\(copy)" }
        return "\(operation): \(what) (\(e.domain) \(e.code))\(copy)"
    }
}

// The file system calls of the store. Tests replace single calls to make them fail in a fixed way.
struct FileOperations {
    var createDirectory: (URL) throws -> Void = { try FileManager.default.createDirectory(at: $0, withIntermediateDirectories: true) }
    var write: (Data, URL) throws -> Void = { try $0.write(to: $1, options: .atomic) }
    var read: (URL) throws -> Data = { try Data(contentsOf: $0) }
    var remove: (URL) throws -> Void = { try FileManager.default.removeItem(at: $0) }
    var copy: (URL, URL) throws -> Void = { try FileManager.default.copyItem(at: $0, to: $1) }
    var list: (URL) throws -> [URL] = { try FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil) }
}

// Files whose content could not be read. Writing them would replace data that was never shown.
final class UnreadFiles {
    var paths: Set<String> = []
}

struct Persistence {
    let cacheDir: URL
    var baseDir: URL { cacheDir.deletingLastPathComponent() }
    var prefsFile: URL { baseDir.appendingPathComponent("prefs.json") }
    let files: FileOperations
    private let unread = UnreadFiles()
    // Set when the storage folder cannot be made at start. Each write tries again.
    let startError: PersistenceError?

    init(env: [String: String] = ProcessInfo.processInfo.environment, files: FileOperations = FileOperations()) {
        let base: URL
        if let o = env["VIBEOS_DATA_DIR"], !o.isEmpty {
            base = URL(fileURLWithPath: o, isDirectory: true)
        } else {
            base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("VibeOS", isDirectory: true)
        }
        cacheDir = base.appendingPathComponent("cache", isDirectory: true)
        self.files = files
        do {
            try files.createDirectory(cacheDir)
            startError = nil
        } catch {
            startError = PersistenceError(kind: .directory, operation: "start storage", underlying: error)
        }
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

    // MARK: - Valid stored shapes: the fields that the shell uses

    private static func isCacheEntry(_ o: Any) -> Bool {
        guard let e = o as? [String: Any], let doc = e["doc"] as? String, let history = e["history"] as? [Any] else { return false }
        let text = doc.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let complete = !(text.hasPrefix("<!doctype") || text.hasPrefix("<html")) || text.hasSuffix("</html>")
        return text.hasPrefix("<") && complete && e["v"] is NSNumber && history.allSatisfy {
            let m = $0 as? [String: Any]
            return ["user", "assistant"].contains(m?["role"] as? String) && m?["content"] is String
        }
    }
    private static func isFiles(_ o: Any) -> Bool {
        (o as? [Any])?.allSatisfy {
            guard let f = $0 as? [String: Any], f["path"] is String else { return false }
            return f["content"] == nil || f["content"] is String
        } ?? false
    }
    private static func isPrefs(_ o: Any) -> Bool {
        guard let p = o as? [String: Any] else { return false }
        if let installed = p["installed"], !((installed as? [Any])?.allSatisfy { ($0 as? [String: Any])?["name"] is String } ?? false) { return false }
        return p["icons"] == nil || p["icons"] is [String: Any]
    }

    // nil when the file does not exist. Throws .read or .corrupted otherwise.
    private func readValid(_ url: URL, _ valid: (Any) -> Bool, _ operation: String) throws -> Data? {
        let data: Data
        do { data = try files.read(url) }
        catch let e as CocoaError where e.code == .fileReadNoSuchFile { unread.paths.remove(url.path); return nil }
        catch {
            unread.paths.insert(url.path)
            throw PersistenceError(kind: .read, operation: operation, underlying: error)
        }
        unread.paths.remove(url.path)
        let object: Any
        do { object = try JSONSerialization.jsonObject(with: data) }
        catch { throw PersistenceError(kind: .corrupted, operation: operation, underlying: error) }
        guard valid(object) else { throw PersistenceError(kind: .corrupted, operation: operation) }
        return data
    }

    // MARK: - Writes

    private func writeJSON(_ object: Any, to url: URL, valid: (Any) -> Bool, _ operation: String) throws {
        // JSONSerialization raises an Objective-C exception, not an error, for an invalid object.
        guard valid(object), JSONSerialization.isValidJSONObject(object) else { throw PersistenceError(kind: .serialization, operation: operation) }
        let data: Data
        do { data = try JSONSerialization.data(withJSONObject: object) }
        catch { throw PersistenceError(kind: .serialization, operation: operation, underlying: error) }
        do { try files.createDirectory(url.deletingLastPathComponent()) }
        catch { throw PersistenceError(kind: .directory, operation: operation, underlying: error) }
        try keepUnseen(url, operation)
        try keepDamaged(url, valid: valid, operation)
        do { try files.write(data, url) }
        catch { throw PersistenceError(kind: .write, operation: operation, underlying: error) }
    }

    // A file that was never loaded. User files and preferences wait until the shell loads them and merges its changes.
    // An app cache entry is replaced once it can be read again, after a copy of it is kept.
    private func keepUnseen(_ url: URL, _ operation: String) throws {
        let isCache = url.deletingLastPathComponent().standardizedFileURL.path == cacheDir.standardizedFileURL.path
        guard unread.paths.contains(url.path) || (isCache && unread.paths.contains(cacheDir.path)) else { return }
        if !isCache { throw PersistenceError(kind: .read, operation: operation) }
        do { _ = try files.read(url) }
        catch let e as CocoaError where e.code == .fileReadNoSuchFile { return }
        catch { throw PersistenceError(kind: .read, operation: operation, underlying: error) }
        try copyAside(url, operation)
        unread.paths.remove(url.path)
    }

    // A copy named after the file's change time, so a retry does not add more copies.
    @discardableResult
    private func copyAside(_ url: URL, _ operation: String) throws -> URL {
        let changed = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? Date()
        let copy = url.appendingPathExtension("damaged-\(Int(changed.timeIntervalSince1970 * 1000))")
        do { try files.copy(url, copy) }
        catch let e as CocoaError where e.code == .fileWriteFileExists {}
        catch { throw PersistenceError(kind: .write, operation: operation, underlying: error) }
        return copy
    }

    // A damaged file is copied first, so the original stays until the new file replaces it. An unreadable one stops the write.
    private func keepDamaged(_ url: URL, valid: (Any) -> Bool, _ operation: String) throws {
        do { _ = try readValid(url, valid, operation) }
        catch let e as PersistenceError where e.kind == .corrupted { try copyAside(url, operation) }
    }

    func saveCache(app: String, doc: Any, history: Any, v: Any) throws {
        try writeJSON(["doc": doc, "history": history, "v": v], to: cacheFile(app), valid: Self.isCacheEntry, "save app cache")
    }
    func saveFs(user: String, fs: Any) throws { try writeJSON(fs, to: fsFile(user), valid: Self.isFiles, "save user files") }
    func savePrefs(_ prefs: Any) throws { try writeJSON(prefs, to: prefsFile, valid: Self.isPrefs, "save preferences") }

    // MARK: - Deletes (a missing file is not an error)

    private func delete(_ url: URL, _ operation: String) throws {
        do { try files.remove(url) }
        catch let e as CocoaError where e.code == .fileNoSuchFile { return }
        catch { throw PersistenceError(kind: .delete, operation: operation, underlying: error) }
    }
    func deleteCache(app: String) throws { try delete(cacheFile(app), "delete app cache") }
    func deleteFs(user: String) throws { try delete(fsFile(user), "delete user files") }

    // MARK: - Reads

    /// JSON text of {appName: entry}, and what could not be loaded. Damaged and unreadable files are skipped and kept.
    func loadCache() -> (json: String, issues: [PersistenceError]) {
        var map: [String: Any] = [:]
        var issues: [PersistenceError] = []
        do {
            let found = try files.list(cacheDir)
            unread.paths.remove(cacheDir.path)
            for f in found where f.pathExtension == "json" {
                guard let app = Self.unsafeName(f.deletingPathExtension().lastPathComponent) else { continue }
                do {
                    if let data = try readValid(f, Self.isCacheEntry, "load app cache") { map[app] = try JSONSerialization.jsonObject(with: data) }
                } catch let e as PersistenceError { issues.append(e) }
                catch { issues.append(PersistenceError(kind: .read, operation: "load app cache", underlying: error)) }
            }
        } catch let e as CocoaError where e.code == .fileReadNoSuchFile {
        } catch {
            unread.paths.insert(cacheDir.path)
            issues.append(PersistenceError(kind: .read, operation: "load app cache", underlying: error))
        }
        if let data = try? JSONSerialization.data(withJSONObject: map), let s = String(data: data, encoding: .utf8) { return (s, issues) }
        return ("{}", issues + [PersistenceError(kind: .serialization, operation: "load app cache")])
    }

    func loadCacheJSON() -> String { loadCache().json }

    // A damaged user file or preference file is copied as soon as it is found, and the message names the copy.
    private func loadText(_ url: URL, valid: (Any) -> Bool, empty: String, _ operation: String) throws -> String {
        do {
            guard let data = try readValid(url, valid, operation) else { return empty }
            guard let s = String(data: data, encoding: .utf8) else { throw PersistenceError(kind: .corrupted, operation: operation) }
            return s
        } catch var e as PersistenceError where e.kind == .corrupted {
            do { e.note = "a copy is kept as \(try copyAside(url, operation).lastPathComponent)" }
            catch { e.note = "no copy could be made; the file is not replaced until one can" }
            throw e
        }
    }
    func loadFsJSON(user: String) throws -> String { try loadText(fsFile(user), valid: Self.isFiles, empty: "[]", "load user files") }
    func loadPrefsJSON() throws -> String { try loadText(prefsFile, valid: Self.isPrefs, empty: "{}", "load preferences") }

    // MARK: - Requests of the shell

    /// Runs a save or delete request of the shell and returns the acknowledgment for it, or nil for other controls.
    /// The acknowledgment repeats rid, key and rev, so the shell can match it to one revision.
    func perform(_ control: String, _ obj: [String: Any]) -> [String: Any]? {
        guard ["savecache", "savefs", "saveprefs", "delcache", "delfs"].contains(control) else { return nil }
        var ack: [String: Any] = ["op": control, "ok": true]
        for k in ["rid", "key", "rev"] { if let v = obj[k] { ack[k] = v } }
        do {
            let incomplete = PersistenceError(kind: .request, operation: control)
            switch control {
            case "savecache":
                guard let app = obj["app"] as? String, let doc = obj["doc"], let history = obj["history"], let v = obj["v"] else { throw incomplete }
                try saveCache(app: app, doc: doc, history: history, v: v)
            case "savefs":
                guard let user = obj["user"] as? String, let fs = obj["fs"] else { throw incomplete }
                try saveFs(user: user, fs: fs)
            case "saveprefs":
                guard let prefs = obj["prefs"] else { throw incomplete }
                try savePrefs(prefs)
            case "delcache":
                guard let app = obj["app"] as? String else { throw incomplete }
                try deleteCache(app: app)
            default:
                guard let user = obj["user"] as? String else { throw incomplete }
                try deleteFs(user: user)
            }
        } catch {
            ack["ok"] = false
            ack["kind"] = (error as? PersistenceError)?.kind.rawValue
            ack["error"] = String(describing: error)
            NSLog("VibeOS: %@", String(describing: error))
        }
        return ack
    }
}
