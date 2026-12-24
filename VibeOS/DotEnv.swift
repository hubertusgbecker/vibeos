import Foundation

// Settings from the real environment and from a .env file.
// Real environment variables win over .env values.
// The app is not sandboxed, so it can read a .env file from the places listed in `candidates`.
// VIBEOS_ENV_FILE names one file and skips the search.
// Keys: VIBEOS_API_KEY, VIBEOS_BASE_URL, VIBEOS_MODEL, VIBEOS_MODEL_COMPLEX.
enum DotEnv {
    static func parse(_ text: String) -> [String: String] {
        var out: [String: String] = [:]
        for raw in text.split(whereSeparator: \.isNewline) {
            var line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("export ") { line = String(line.dropFirst(7)) }
            guard let eq = line.firstIndex(of: "=") else { continue }
            let key = line[..<eq].trimmingCharacters(in: .whitespaces)
            var val = line[line.index(after: eq)...].trimmingCharacters(in: .whitespaces)
            if let f = val.first, f == "\"" || f == "'" {
                if let end = val.dropFirst().firstIndex(of: f) { val = String(val[val.index(after: val.startIndex)..<end]) }
            } else if let h = val.range(of: " #") {
                val = String(val[..<h.lowerBound]).trimmingCharacters(in: .whitespaces)
            }
            if !key.isEmpty { out[key] = val }
        }
        return out
    }

    // Search order: VIBEOS_ENV_FILE (only this file when set), then ./.env, then a .env next to
    // the app bundle, then the .env in the data directory (VIBEOS_DATA_DIR or Application Support/VibeOS).
    // No path is fixed at build time. The first file that can be read wins.
    static func candidates(env: [String: String],
                           bundleDir: URL? = Bundle.main.bundleURL.deletingLastPathComponent()) -> [URL] {
        if let f = env["VIBEOS_ENV_FILE"], !f.isEmpty { return [URL(fileURLWithPath: f)] }
        var out: [URL] = []
        let cwd = env["PWD"] ?? FileManager.default.currentDirectoryPath
        if cwd != "/" { out.append(URL(fileURLWithPath: cwd).appendingPathComponent(".env")) }
        if let b = bundleDir { out.append(b.appendingPathComponent(".env")) }
        out.append(dataDir(env: env).appendingPathComponent(".env"))
        return out
    }

    static func dataDir(env: [String: String]) -> URL {
        if let d = env["VIBEOS_DATA_DIR"], !d.isEmpty { return URL(fileURLWithPath: d, isDirectory: true) }
        return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("VibeOS", isDirectory: true)
    }

    // Real environment first, then the first .env file that can be read.
    static func merged(env: [String: String] = ProcessInfo.processInfo.environment) -> [String: String] {
        var file: [String: String] = [:]
        for u in candidates(env: env) {
            if let t = try? String(contentsOf: u, encoding: .utf8) { file = parse(t); break }
        }
        return file.merging(env) { _, real in real }
    }

    static func apiKey(_ e: [String: String]) -> String? {
        for n in ["VIBEOS_API_KEY", "ANTHROPIC_API_KEY"] { if let k = e[n], !k.isEmpty { return k } }
        return nil
    }

    // A setting from the merged values. A missing or empty value gives the default.
    static func setting(_ key: String, in e: [String: String], default def: String) -> String {
        if let v = e[key], !v.isEmpty { return v }
        return def
    }

    // The client adds "/v1/messages". A base URL that ends in "/v1" or "/" is cleaned up.
    static func baseURL(_ e: [String: String]) -> String {
        var b = e["VIBEOS_API_BASE"] ?? e["VIBEOS_BASE_URL"] ?? "https://api.anthropic.com"
        while b.hasSuffix("/") { b.removeLast() }
        if b.hasSuffix("/v1") { b.removeLast(3) }
        return b
    }
}
