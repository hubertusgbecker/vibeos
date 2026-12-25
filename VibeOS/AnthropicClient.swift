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
    // An answer that is cut at the token limit is continued up to this many times (only for requests with a large limit).
    static let maxContinuations = 3
    static let continueMinTokens = 4000
    static let defaultRequestTimeout = 300.0

    let apiKey: String
    var model = AnthropicClient.defaultModel

    init(apiKey: String) { self.apiKey = apiKey }

    func stream(system: String,
                messages: [ChatMessage],
                maxTokens: Int = AnthropicClient.defaultMaxTokens,
                modelOverride: String? = nil,
                onChunk: @escaping (String) -> Void,
                onRestart: @escaping () -> Void = {},         // the answer starts again from the beginning: drop what was delivered
                onDone: @escaping (String, Bool) -> Void,   // (full text, truncated)
                onError: @escaping (String) -> Void) {
        let useModel = modelOverride ?? model
        let env = DotEnv.merged()
        let base = DotEnv.baseURL(env)
        let timeScale = Double(env["VIBEOS_TIME_SCALE"] ?? "") ?? 1.0
        // Idle limit of one request in seconds: how long the stream may stay silent. A model can pause for minutes
        // while it works on a very long answer.
        let idleTimeout = Double(env["VIBEOS_REQUEST_TIMEOUT"] ?? "") ?? AnthropicClient.defaultRequestTimeout
        Task {
            var attempt = 0
            var carried = ""          // text of the earlier parts of an answer that was cut at the token limit
            var continuations = 0
            var delivered = false     // true once a chunk of the current answer reached the caller
            while true {
                attempt += 1
                do {
                    var req = URLRequest(url: URL(string: base + "/v1/messages")!)
                    req.httpMethod = "POST"
                    req.timeoutInterval = idleTimeout
                    req.setValue("application/json", forHTTPHeaderField: "content-type")
                    req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
                    req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                    // Some gateways drop the "system" field. With VIBEOS_SYSTEM_IN_USER=1 the rules go
                    // into the first user message instead. Only the wire request changes, not the history.
                    let inUser = ["1", "true", "yes"].contains((env["VIBEOS_SYSTEM_IN_USER"] ?? "").lowercased())
                    var wire = messages.map { ["role": $0.role, "content": $0.content] }
                    if inUser, !wire.isEmpty { wire[0]["content"] = "<instructions>\n" + system + "\n</instructions>\n\n" + wire[0]["content"]! }
                    if continuations > 0 {
                        wire.append(["role": "assistant", "content": carried])
                        wire.append(["role": "user", "content": "Continue exactly where you stopped. Do not repeat anything. Answer with only the rest."])
                    }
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
                    var complete = false   // the stream ended with a stop reason or message_stop; a dropped connection does not
                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        guard let data = String(line.dropFirst(6)).data(using: .utf8),
                              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let type = obj["type"] as? String else { continue }
                        if type == "message_stop" { complete = true }
                        if type == "content_block_delta",
                           let delta = obj["delta"] as? [String: Any], let text = delta["text"] as? String {
                            full += text
                            delivered = true
                            onChunk(text)
                        } else if type == "message_delta",
                                  let delta = obj["delta"] as? [String: Any] {
                            if delta["stop_reason"] is String { complete = true }
                            if (delta["stop_reason"] as? String) == "max_tokens" { truncated = true }
                        }
                    }
                    if !complete { throw URLError(.networkConnectionLost) }
                    if truncated, maxTokens >= AnthropicClient.continueMinTokens, continuations < AnthropicClient.maxContinuations {
                        carried += full
                        continuations += 1
                        attempt = 0
                        continue
                    }
                    onDone(carried + full, truncated)
                    return
                } catch {
                    if attempt < 3 {
                        // A try that failed in the middle of the stream starts again from the beginning,
                        // so the caller must drop the text it already has.
                        if delivered || continuations > 0 {
                            onRestart()
                            carried = ""; continuations = 0; delivered = false
                        }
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
