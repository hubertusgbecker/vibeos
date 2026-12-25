import XCTest

// Stress harness for really complex apps (Change Contract complex-apps-stress). Run by scripts/stress-complex-apps.sh.
// Each test opens one app by its name in the real VibeOS app with a fresh data dir, so the app is made by a real API call.
// The shell runs in stress mode (VIBEOS_STRESS): it counts the app's events instead of asking the model, and the host
// writes one JSON result line to VIBEOS_STRESS_FILE. The test attaches that line and a screenshot to the result bundle.
// A test passes when it measured the app, even if the app is broken: the point is the result table, not a verdict.
final class ComplexAppStressTests: XCTestCase {
    // The app name is the whole request; the shell cuts names at 60 characters.
    static let apps: [(key: String, name: String)] = [
        ("app01", "Automotive Requirements Management with Traceability"),
        ("app02", "Test Management with Requirement Coverage"),
        ("app03", "3D Robot Action Game"),
        ("app04", "3D Voxel World Builder"),
        ("app05", "Spreadsheet with Formulas and Charts"),
        ("app06", "Multi-File Code Editor with Syntax Highlighting"),
        ("app07", "Chess with Engine"),
        ("app08", "Terminal with Virtual File System and Scripting"),
        ("app09", "Music Tracker"),
        ("app10", "Gantt Project Planner with Critical Path"),
    ]

    func testApp01RequirementsManagement() throws { try measure(0) }
    func testApp02TestManagement() throws { try measure(1) }
    func testApp03RobotGame() throws { try measure(2) }
    func testApp04VoxelWorld() throws { try measure(3) }
    func testApp05Spreadsheet() throws { try measure(4) }
    func testApp06CodeEditor() throws { try measure(5) }
    func testApp07Chess() throws { try measure(6) }
    func testApp08Terminal() throws { try measure(7) }
    func testApp09MusicTracker() throws { try measure(8) }
    func testApp10GanttPlanner() throws { try measure(9) }

    private func measure(_ index: Int) throws {
        let runnerEnv = ProcessInfo.processInfo.environment
        guard let envFile = runnerEnv["VIBEOS_ENV_FILE"], runnerEnv["VIBEOS_STRESS_RUN"] != nil else {
            throw XCTSkip("Run scripts/stress-complex-apps.sh, which sets VIBEOS_ENV_FILE and VIBEOS_STRESS_RUN.")
        }
        let (key, name) = Self.apps[index]
        let timeout = TimeInterval(runnerEnv["VIBEOS_STRESS_TIMEOUT"] ?? "") ?? 900

        let tmp = FileManager.default.temporaryDirectory
        let dataDir = tmp.appendingPathComponent("vibeos-stress-\(UUID().uuidString)")
        let resultFile = tmp.appendingPathComponent("vibeos-stress-\(UUID().uuidString).jsonl")
        let app = XCUIApplication()
        // Model and limit settings pass through, so a round can compare models. A fresh data dir means no cached app.
        var env = runnerEnv.filter { $0.key.hasPrefix("VIBEOS_") && $0.key != "VIBEOS_STRESS_RUN" && $0.key != "VIBEOS_STRESS_TIMEOUT" }
        env["VIBEOS_ENV_FILE"] = envFile
        env["VIBEOS_DATA_DIR"] = dataDir.path
        env["VIBEOS_AUTOOPEN"] = name
        env["VIBEOS_PREFETCH"] = "0"
        env["VIBEOS_STRESS"] = "1"
        env["VIBEOS_STRESS_FILE"] = resultFile.path
        // The app's "save a file" panel would block the window; answer it with Cancel unless the caller chose otherwise.
        if env["VIBEOS_UI_AUTOANSWER"] == nil { env["VIBEOS_UI_AUTOANSWER"] = "save:cancel" }
        app.launchEnvironment = env
        app.launch()
        defer {
            app.terminate()
            try? FileManager.default.removeItem(at: dataDir)
            try? FileManager.default.removeItem(at: resultFile)
        }

        var line: String?
        var lastProgress: String?
        let deadline = Date().addingTimeInterval(timeout)
        let started = Date()
        while Date() < deadline {
            // The app also writes progress lines; the result is the first line that is not one.
            if let text = try? String(contentsOf: resultFile, encoding: .utf8) {
                let lines = text.split(separator: "\n").map(String.init)
                if let first = lines.first(where: { !$0.contains("\"status\":\"progress\"") }) { line = first; break }
                lastProgress = lines.last
            }
            if app.state != .runningForeground && app.state != .runningBackground { break }
            Thread.sleep(forTimeInterval: 2)
        }
        let seconds = Int(Date().timeIntervalSince(started))
        let json = line ?? "{\"app\":\"\(name)\",\"status\":\"\(app.state == .notRunning ? "crashed" : "timeout")\",\"waitSecs\":\(seconds),\"last\":\(lastProgress ?? "null")}"

        let result = XCTAttachment(data: Data(json.utf8), uniformTypeIdentifier: "public.json")
        result.name = "\(key)result"
        result.lifetime = .keepAlways
        add(result)

        let png = XCTAttachment(data: app.windows.firstMatch.screenshot().pngRepresentation, uniformTypeIdentifier: "public.png")
        png.name = key
        png.lifetime = .keepAlways
        add(png)
    }
}
