import Foundation

struct ChatMessage {
    let role: String
    let content: String
}

// Streams one chat request to the Messages API.
// Test hooks: VIBEOS_API_BASE changes the host. VIBEOS_TIME_SCALE scales all retry waits.
final class AnthropicClient {
    // Default models: the fast one for new apps and AI calls, the stronger one for changes to an existing app.
    static let defaultModel = "claude-haiku-5-5"
    static let complexModel = "claude-sonnet-5-5"
    // Output limits. A complex app can be many thousands of tokens long, so the default is high.
    static let defaultMaxTokens = 32000
    static let maxTokensCap = 64000

    let apiKey: String
    var model = AnthropicClient.defaultModel

    init(apiKey: String) { self.apiKey = apiKey }

    func stream(system: String,
                messages: [ChatMessage],
                maxTokens: Int = AnthropicClient.defaultMaxTokens,
                modelOverride: String? = nil,
                onChunk: @escaping (String) -> Void,
                onDone: @escaping (String, Bool) -> Void,   // (full text, truncated)
                onError: @escaping (String) -> Void) {
        let useModel = modelOverride ?? model
        let env = DotEnv.merged()
        let base = DotEnv.baseURL(env)
        let timeScale = Double(env["VIBEOS_TIME_SCALE"] ?? "") ?? 1.0
        Task {
            var attempt = 0
            while true {
                attempt += 1
                do {
                    var req = URLRequest(url: URL(string: base + "/v1/messages")!)
                    req.httpMethod = "POST"
                    req.timeoutInterval = 180
                    req.setValue("application/json", forHTTPHeaderField: "content-type")
                    req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
                    req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                    // Some gateways drop the "system" field. With VIBEOS_SYSTEM_IN_USER=1 the rules go
                    // into the first user message instead. Only the wire request changes, not the history.
                    let inUser = ["1", "true", "yes"].contains((env["VIBEOS_SYSTEM_IN_USER"] ?? "").lowercased())
                    var wire = messages.map { ["role": $0.role, "content": $0.content] }
                    if inUser, !wire.isEmpty { wire[0]["content"] = "<instructions>\n" + system + "\n</instructions>\n\n" + wire[0]["content"]! }
                    var body: [String: Any] = [
                        "model": useModel,
                        "max_tokens": max(200, min(AnthropicClient.maxTokensCap, maxTokens)),
                        "stream": true,
                        "messages": wire
                    ]
                    if !inUser { body["system"] = [["type": "text", "text": system, "cache_control": ["type": "ephemeral"]]] }
                    req.httpBody = try JSONSerialization.data(withJSONObject: body)

                    let (bytes, response) = try await URLSession.shared.bytes(for: req)
                    guard let http = response as? HTTPURLResponse else { onError("No response from API"); return }

                    // Rate limited: wait and retry.
                    if (http.statusCode == 429 || http.statusCode == 529) && attempt < 4 {
                        let header = http.value(forHTTPHeaderField: "retry-after")
                        let wait = Double(header ?? "") ?? Double(8 * attempt)
                        try? await Task.sleep(nanoseconds: UInt64((wait + 1) * timeScale * 1_000_000_000))
                        continue
                    }
                    guard http.statusCode == 200 else {
                        var errBody = ""
                        for try await line in bytes.lines {
                            errBody += line
                            if errBody.count > 1000 { break }
                        }
                        onError("API error \(http.statusCode): \(errBody.prefix(500))")
                        return
                    }

                    var full = ""
                    var truncated = false
                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        guard let data = String(line.dropFirst(6)).data(using: .utf8),
                              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let type = obj["type"] as? String else { continue }
                        if type == "content_block_delta",
                           let delta = obj["delta"] as? [String: Any], let text = delta["text"] as? String {
                            full += text
                            onChunk(text)
                        } else if type == "message_delta",
                                  let delta = obj["delta"] as? [String: Any],
                                  (delta["stop_reason"] as? String) == "max_tokens" {
                            truncated = true
                        }
                    }
                    onDone(full, truncated)
                    return
                } catch {
                    if attempt < 3 {
                        try? await Task.sleep(nanoseconds: UInt64(3 * timeScale * 1_000_000_000))
                        continue
                    }
                    onError(error.localizedDescription)
                    return
                }
            }
        }
    }
}
