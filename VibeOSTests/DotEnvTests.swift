import XCTest


final class DotEnvTests: XCTestCase {
    func testParse() {
        let e = DotEnv.parse("# c\nA=1\nexport B = two \nC=\"x y\" # note\nD=v # note\n\nbad\n")
        XCTAssertEqual(e["A"], "1"); XCTAssertEqual(e["B"], "two")
        XCTAssertEqual(e["C"], "x y"); XCTAssertEqual(e["D"], "v"); XCTAssertNil(e["bad"])
    }
    func testBaseURL() {
        XCTAssertEqual(DotEnv.baseURL(["VIBEOS_BASE_URL": "http://h:4000/v1/"]), "http://h:4000")
        XCTAssertEqual(DotEnv.baseURL(["VIBEOS_BASE_URL": "http://h:4000"]), "http://h:4000")
        XCTAssertEqual(DotEnv.baseURL(["VIBEOS_API_BASE": "http://a", "VIBEOS_BASE_URL": "http://b"]), "http://a")
        XCTAssertEqual(DotEnv.baseURL([:]), "https://api.anthropic.com")
    }
    func testKeyOrder() {
        XCTAssertEqual(DotEnv.apiKey(["VIBEOS_API_KEY": "a", "ANTHROPIC_API_KEY": "b"]), "a")
        XCTAssertEqual(DotEnv.apiKey(["ANTHROPIC_API_KEY": "b"]), "b")
        XCTAssertNil(DotEnv.apiKey(["VIBEOS_API_KEY": ""]))
    }
    func testRealEnvWins() throws {
        let f = FileManager.default.temporaryDirectory.appendingPathComponent("t.env")
        try "VIBEOS_API_KEY=file\nVIBEOS_MODEL=m\n".write(to: f, atomically: true, encoding: .utf8)
        let m = DotEnv.merged(env: ["VIBEOS_ENV_FILE": f.path, "VIBEOS_API_KEY": "real"])
        XCTAssertEqual(m["VIBEOS_API_KEY"], "real"); XCTAssertEqual(m["VIBEOS_MODEL"], "m")
    }
    func testSearchOrder() {
        let c = DotEnv.candidates(env: ["PWD": "/w"], source: "/p/VibeOS/DotEnv.swift").map(\.path)
        XCTAssertEqual(c, ["/w/.env", "/p/.env"])
        XCTAssertEqual(DotEnv.candidates(env: ["VIBEOS_ENV_FILE": "/x/e"]).map(\.path), ["/x/e"])
    }
}
