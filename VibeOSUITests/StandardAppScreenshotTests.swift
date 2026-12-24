import XCTest

// Captures one PNG per standard app for the README. Run by scripts/capture-readme-screenshots.sh.
// The script passes VIBEOS_ENV_FILE (the .env with the API settings). Each app is made by a real API call,
// so a run needs a working endpoint. The test runner is sandboxed, so each PNG is attached to the result
// bundle; the script exports the attachments into Screenshots/.
final class StandardAppScreenshotTests: XCTestCase {
    static let standardApps = ["Notepad", "Calculator", "Paint", "Minesweeper", "Solitaire", "WordPad"]
    let generationTimeout: TimeInterval = 600

    func testCaptureStandardApps() throws {
        guard let envFile = ProcessInfo.processInfo.environment["VIBEOS_ENV_FILE"] else {
            throw XCTSkip("Run scripts/capture-readme-screenshots.sh, which sets VIBEOS_ENV_FILE.")
        }

        for name in Self.standardApps {
            let dataDir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-shot-\(UUID().uuidString)")
            let app = XCUIApplication()
            // A fresh data dir means no cached app, so every screenshot shows a newly made app. Prefetch stays off.
            app.launchEnvironment = [
                "VIBEOS_ENV_FILE": envFile,
                "VIBEOS_DATA_DIR": dataDir.path,
                "VIBEOS_AUTOOPEN": name,
                "VIBEOS_PREFETCH": "0",
            ]
            app.launch()
            defer {
                app.terminate()
                try? FileManager.default.removeItem(at: dataDir)
            }

            // WebView text is exposed as StaticText with the text in `value`, not `label`.
            let generating = app.webViews.staticTexts.matching(NSPredicate(format: "value BEGINSWITH %@ OR label BEGINSWITH %@", "Generating \(name)", "Generating \(name)"))
            let failed = app.webViews.staticTexts.matching(NSPredicate(format: "value BEGINSWITH %@ OR label BEGINSWITH %@", "Failed", "Failed"))
            guard generating.firstMatch.waitForExistence(timeout: 120) else {
                XCTFail("\(name): the app window did not show a generation status")
                continue
            }
            guard generating.firstMatch.waitForNonExistence(timeout: generationTimeout) else {
                XCTFail("\(name): generation did not finish within \(Int(generationTimeout)) s")
                continue
            }
            guard !failed.firstMatch.exists else {
                XCTFail("\(name): generation failed; no screenshot written")
                continue
            }
            // Let the generated app paint its first frame before the capture.
            Thread.sleep(forTimeInterval: 3)

            let png = app.windows.firstMatch.screenshot().pngRepresentation
            let attachment = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
            attachment.name = "\(name.lowercased())"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }
}
