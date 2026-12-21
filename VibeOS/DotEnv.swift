import Foundation

// Settings from the real environment and from a .env file.
// Real environment variables win over .env values.
// The app is not sandboxed, so it can read ./.env and the project folder .env.
// VIBEOS_ENV_FILE names one file and skips the search (test hook).
// Keys: VIBEOS_API_KEY, VIBEOS_BASE_URL, VIBEOS_MODEL.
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

    // Search order: VIBEOS_ENV_FILE (only this file when set), then ./.env,
    // then the .env in the project folder. The project folder is fixed at build time.
    static func candidates(env: [String: String], source: String = #filePath) -> [URL] {
        if let f = env["VIBEOS_ENV_FILE"], !f.isEmpty { return [URL(fileURLWithPath: f)] }
        let cwd = env["PWD"] ?? FileManager.default.currentDirectoryPath
        let project = URL(fileURLWithPath: source).deletingLastPathComponent().deletingLastPathComponent()
        return [URL(fileURLWithPath: cwd).appendingPathComponent(".env"), project.appendingPathComponent(".env")]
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

    // The client adds "/v1/messages". A base URL that ends in "/v1" or "/" is cleaned up.
    static func baseURL(_ e: [String: String]) -> String {
        var b = e["VIBEOS_API_BASE"] ?? e["VIBEOS_BASE_URL"] ?? "https://api.anthropic.com"
        while b.hasSuffix("/") { b.removeLast() }
        if b.hasSuffix("/v1") { b.removeLast(3) }
        return b
    }
}
