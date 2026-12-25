import XCTest

// Runs VibeOSTests/Mocks/anthropic-mock.mjs as a child process and drives the real client against it.
final class AnthropicClientTests: XCTestCase {
    var proc: Process!
    var port = 0
    var base: String { "http://127.0.0.1:\(port)" }

    override func setUp() async throws {
        port = 18700 + Int.random(in: 0..<200)
        let dir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        proc.arguments = ["node", dir.appendingPathComponent("Mocks/anthropic-mock.mjs").path]
        var env = ProcessInfo.processInfo.environment
        env["MOCK_PORT"] = String(port)
        proc.environment = env
        proc.standardOutput = Pipe()
        try proc.run()
        for _ in 0..<50 {
            if (try? await post("/__reset", "{}")) != nil { break }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        setenv("VIBEOS_API_BASE", base, 1)
        setenv("VIBEOS_TIME_SCALE", "0.01", 1)
        setenv("VIBEOS_SYSTEM_IN_USER", "0", 1)   // a real .env must not change the tests
    }
    override func tearDown() async throws {
        proc.terminate()
        unsetenv("VIBEOS_API_BASE"); unsetenv("VIBEOS_TIME_SCALE"); unsetenv("VIBEOS_SYSTEM_IN_USER")
    }

    @discardableResult
    func post(_ path: String, _ body: String) async throws -> Data {
        var r = URLRequest(url: URL(string: base + path)!)
        r.httpMethod = "POST"; r.httpBody = body.data(using: .utf8)
        return try await URLSession.shared.data(for: r).0
    }
    func requests() async throws -> [[String: Any]] {
        let (d, _) = try await URLSession.shared.data(from: URL(string: base + "/__requests")!)
        return try JSONSerialization.jsonObject(with: d) as! [[String: Any]]
    }
    func script(_ json: String) async throws { try await post("/__script", json) }

    struct Result { var chunks: [String] = []; var done: (String, Bool)?; var error: String?; var restarts = 0 }

    func run(maxTokens: Int = 3500, model: String? = nil, key: String = "k-test") async -> Result {
        await withCheckedContinuation { cont in
            var res = Result()
            let lock = NSLock()
            let c = AnthropicClient(apiKey: key)
            c.stream(system: "SYS", messages: [ChatMessage(role: "user", content: "hi")], maxTokens: maxTokens, modelOverride: model,
                     onChunk: { lock.lock(); res.chunks.append($0); lock.unlock() },
                     onRestart: { lock.lock(); res.restarts += 1; res.chunks = []; lock.unlock() },
                     onDone: { res.done = ($0, $1); cont.resume(returning: res) },
                     onError: { res.error = $0; cont.resume(returning: res) })
        }
    }

    func testStreamsChunksAndDone() async throws {
        try await script(#"[{"text":["he","llo"]}]"#)
        let r = await run()
        XCTAssertEqual(r.chunks, ["he", "llo"])
        XCTAssertEqual(r.done?.0, "hello"); XCTAssertEqual(r.done?.1, false)
    }

    func testRequestGolden() async throws {
        try await script(#"[{"text":"x"}]"#)
        _ = await run(key: "sk-abc")
        let q = try await requests()
        XCTAssertEqual(q.count, 1)
        let h = q[0]["headers"] as! [String: Any]
        XCTAssertEqual(h["x-api-key"] as? String, "sk-abc")
        XCTAssertEqual(h["anthropic-version"] as? String, "2023-06-01")
        XCTAssertEqual(h["content-type"] as? String, "application/json")
        let b = q[0]["body"] as! [String: Any]
        XCTAssertEqual(b["model"] as? String, "claude-haiku-5-5")
        XCTAssertEqual(b["stream"] as? Bool, true)
        XCTAssertEqual(b["max_tokens"] as? Int, 3500)
        let sys = (b["system"] as! [[String: Any]])[0]
        XCTAssertEqual(sys["text"] as? String, "SYS")
        XCTAssertEqual((sys["cache_control"] as? [String: Any])?["type"] as? String, "ephemeral")
        let m = (b["messages"] as! [[String: Any]])[0]
        XCTAssertEqual(m["role"] as? String, "user"); XCTAssertEqual(m["content"] as? String, "hi")
    }

    func testSystemInUserMessage() async throws {
        setenv("VIBEOS_SYSTEM_IN_USER", "1", 1)
        _ = await run()
        let rq = try await requests(); let b = rq[0]["body"] as! [String: Any]
        XCTAssertNil(b["system"])
        let m = (b["messages"] as! [[String: Any]])[0]
        XCTAssertEqual(m["content"] as? String, "<instructions>\nSYS\n</instructions>\n\nhi")
    }

    func testMaxTokensClamped() async throws {
        for (given, want) in [(50, 200), (200, 200), (5000, 5000), (40000, 40000), (99999, 64000)] {
            try await post("/__reset", "{}")
            _ = await run(maxTokens: given)
            let rq = try await requests(); let b = rq[0]["body"] as! [String: Any]
            XCTAssertEqual(b["max_tokens"] as? Int, want, "given \(given)")
        }
    }

    func testModelOverride() async throws {
        _ = await run(model: "claude-x")
        let rq = try await requests(); let b = rq[0]["body"] as! [String: Any]
        XCTAssertEqual(b["model"] as? String, "claude-x")
    }

    func testMaxTokensStopSetsTruncated() async throws {
        try await script(#"[{"text":"cut","stop":"max_tokens"}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, "cut"); XCTAssertEqual(r.done?.1, true)
        let n = try await requests().count; XCTAssertEqual(n, 1, "a small limit is not continued")
    }

    func testContinuesAnAnswerCutAtTheLimit() async throws {
        try await script(#"[{"text":"abc","stop":"max_tokens"},{"text":"def"}]"#)
        let r = await run(maxTokens: 32000)
        XCTAssertEqual(r.done?.0, "abcdef"); XCTAssertEqual(r.done?.1, false)
        let rq = try await requests()
        XCTAssertEqual(rq.count, 2)
        let msgs = (rq[1]["body"] as! [String: Any])["messages"] as! [[String: Any]]
        XCTAssertEqual(msgs.map { $0["role"] as? String }, ["user", "assistant", "user"])
        XCTAssertEqual(msgs[1]["content"] as? String, "abc")
    }

    func testGivesUpAfterThreeContinuations() async throws {
        try await post("/__default", #"{"text":"x","stop":"max_tokens"}"#)
        let r = await run(maxTokens: 32000)
        XCTAssertEqual(r.done?.0, "xxxx"); XCTAssertEqual(r.done?.1, true)
        let n = try await requests().count; XCTAssertEqual(n, 4)
    }

    func testFailureInTheMiddleOfTheStreamRestartsTheAnswer() async throws {
        try await script(#"[{"text":["ab","cd"],"dropAfterChunks":1},{"text":["xy"]}]"#)
        let r = await run(maxTokens: 32000)
        XCTAssertEqual(r.restarts, 1)
        XCTAssertEqual(r.chunks, ["xy"])
        XCTAssertEqual(r.done?.0, "xy"); XCTAssertEqual(r.done?.1, false)
    }

    func testRetries429ThenSucceeds() async throws {
        try await script(#"[{"status":429,"headers":{"retry-after":"1"}},{"status":429},{"text":"ok"}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, "ok")
        let n = try await requests().count; XCTAssertEqual(n, 3)
    }

    func testRetryAfterHeaderSetsTheWait() async throws {
        // Time scale is 0.01, so retry-after 100 waits (100 + 1) * 0.01 = 1.01 s.
        // Without the header the wait would be (8 * 1 + 1) * 0.01 = 0.09 s.
        try await script(#"[{"status":429,"headers":{"retry-after":"100"}},{"text":"ok"}]"#)
        let t0 = Date()
        let r = await run()
        XCTAssertEqual(r.done?.0, "ok")
        XCTAssertGreaterThan(Date().timeIntervalSince(t0), 0.9)
    }

    func testRetries529() async throws {
        try await script(#"[{"status":529},{"text":"ok"}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, "ok")
        let n = try await requests().count; XCTAssertEqual(n, 2)
    }

    func testGivesUpAfterFourth429WithApiError() async throws {
        try await post("/__default", #"{"status":429,"errorBody":"slow down"}"#)
        let r = await run()
        let n = try await requests().count; XCTAssertEqual(n, 4)
        XCTAssertEqual(r.error, "API error 429: slow down")
    }

    func testNon200ErrorNotRetriedAndBodyTruncatedTo500() async throws {
        let big = String(repeating: "e", count: 900)
        try await script(#"[{"status":500,"errorBody":"\#(big)"}]"#)
        let r = await run()
        let n = try await requests().count; XCTAssertEqual(n, 1)
        XCTAssertEqual(r.error, "API error 500: " + String(repeating: "e", count: 500))
    }

    func testAuthErrorSurfaced() async throws {
        try await script(#"[{"status":401,"errorBody":"bad key"}]"#)
        let r = await run()
        XCTAssertEqual(r.error, "API error 401: bad key")
    }

    func testNetworkDropRetriesThenSucceeds() async throws {
        try await script(#"[{"dropBeforeResponse":true},{"text":"ok"}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, "ok")
        let n = try await requests().count; XCTAssertEqual(n, 2)
    }

    func testNetworkDropGivesUpAfterThreeAttempts() async throws {
        try await post("/__default", #"{"dropBeforeResponse":true}"#)
        let r = await run()
        XCTAssertNotNil(r.error)
        let n = try await requests().count; XCTAssertEqual(n, 3)
    }

    func testRequestTimeoutIsConfigurable() async throws {
        setenv("VIBEOS_REQUEST_TIMEOUT", "1", 1)
        defer { unsetenv("VIBEOS_REQUEST_TIMEOUT") }
        try await post("/__default", #"{"delayMs":2500,"text":"late"}"#)
        let r = await run()
        XCTAssertNotNil(r.error, "a stream that stays silent for longer than the limit fails")
        let n = try await requests().count; XCTAssertEqual(n, 3)
    }

    func testMalformedSseLinesIgnored() async throws {
        try await script(#"[{"text":"a","rawLines":["data: {not json","garbage","data: {\"type\":\"ping\"}"]}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, "a")
    }

    func testEmptyResponseIsDoneWithEmptyText() async throws {
        try await script(#"[{"text":[]}]"#)
        let r = await run()
        XCTAssertEqual(r.done?.0, ""); XCTAssertEqual(r.done?.1, false)
    }
}
