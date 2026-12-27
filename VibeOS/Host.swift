import SwiftUI
import WebKit
import AppKit

// Test hooks (no effect unless the variables are set):
//   VIBEOS_DEFAULTS_SUITE  API key and model live in this UserDefaults suite
//   VIBEOS_UI_AUTOANSWER   "save:<path>" | "save:cancel" | "key:<value>" | "key:cancel"
//   VIBEOS_API_BASE, VIBEOS_TIME_SCALE (client), VIBEOS_DATA_DIR (persistence)
//   VIBEOS_MODEL, VIBEOS_MODEL_COMPLEX, VIBEOS_CONCURRENCY, VIBEOS_API_KEY (or ANTHROPIC_API_KEY), VIBEOS_BASE_URL; see DotEnv.swift
//   VIBEOS_AUTOOPEN        app name the shell opens at start (process tests)
//   VIBEOS_PREFETCH        "0", "false" or "off" turns the background making of common apps off. Default: on.
//   VIBEOS_PREFETCH_APPS   comma list that replaces the default app list. An empty value means no app.
//   VIBEOS_PLAN            "0", "false" or "off" turns the planning step off. Default: on. A new app that is not in the prefetch list
//                          gets a short feature plan from the model first, and the plan goes into the request that makes the app.
//   VIBEOS_STRESS          "1" turns the stress hook on (complex-app tests): the shell does not send app events to the model,
//                          and it reports one JSON result line per app to the file in VIBEOS_STRESS_FILE.
//   VIBEOS_TRACE_FILE      path of a text file. The host adds one line per event:
//                          "conc <n>", "push <js>", "savename <name>". Used by process tests only.
final class Host: NSObject, WKScriptMessageHandler, WKUIDelegate {
    static let shared = Host()

    let webView: WKWebView
    let store = Persistence()
    var unsavedCount = 0   // saves that failed, as the shell counts them
    var client: AnthropicClient?
    var activity: NSObjectProtocol?   // keeps the app out of App Nap during stress runs
    // In a stress run a dialog of an app is answered at once (OK, true, the default text), so it cannot block the run.
    var stressMode: Bool { ["1", "true", "yes"].contains((DotEnv.merged()["VIBEOS_STRESS"] ?? "").lowercased()) }

    // Test hook: add one line to the trace file. Does nothing when the variable is not set.
    static func trace(_ line: String) {
        guard let path = ProcessInfo.processInfo.environment["VIBEOS_TRACE_FILE"], !path.isEmpty,
              let data = (line.replacingOccurrences(of: "\n", with: "\\n") + "\n").data(using: .utf8) else { return }
        if let h = FileHandle(forWritingAtPath: path) { h.seekToEndOfFile(); h.write(data); h.closeFile() }
        else { try? data.write(to: URL(fileURLWithPath: path)) }
    }

    // Test hook: add one result line to the file in VIBEOS_STRESS_FILE. Does nothing when the variable is not set.
    static func stressOut(_ line: String) {
        guard let path = ProcessInfo.processInfo.environment["VIBEOS_STRESS_FILE"], !path.isEmpty,
              let data = (line.replacingOccurrences(of: "\n", with: " ") + "\n").data(using: .utf8) else { return }
        if let h = FileHandle(forWritingAtPath: path) { h.seekToEndOfFile(); h.write(data); h.closeFile() }
        else { try? data.write(to: URL(fileURLWithPath: path)) }
    }

    override init() {
        let config = WKWebViewConfiguration()
        // Real environment first, then .env (DotEnv.merged). VIBEOS_TRACE_FILE stays read from the real environment only (test hook).
        let settings = DotEnv.merged()
        let conc = Int(settings["VIBEOS_CONCURRENCY"] ?? "") ?? 2
        Host.trace("conc \(max(1, min(4, conc)))")
        let auto = settings["VIBEOS_AUTOOPEN"] ?? ""
        let pre = (settings["VIBEOS_PREFETCH"] ?? "1").lowercased()
        let prefetch = !(pre == "0" || pre == "false" || pre == "off")
        // The stronger model for changes to an existing app. The shell sends it as the request's model.
        let complex = DotEnv.setting("VIBEOS_MODEL_COMPLEX", in: settings, default: AnthropicClient.complexModel)
        // Prefetch: the shell makes the common apps in the background. VIBEOS_PREFETCH_APPS ("A,B,C") replaces the list.
        var listJS = ""
        if let raw = settings["VIBEOS_PREFETCH_APPS"] {
            let names = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            listJS = " window.VIBE_PREFETCH_APPS = [" + names.map { Host.js($0) }.joined(separator: ",") + "];"
        }
        let stress = ["1", "true", "yes"].contains((settings["VIBEOS_STRESS"] ?? "").lowercased())
        let planSetting = (settings["VIBEOS_PLAN"] ?? "1").lowercased()
        let plan = !(planSetting == "0" || planSetting == "false" || planSetting == "off")
        let script = WKUserScript(source: "window.VIBE_PREFETCH = \(prefetch); window.VIBE_PLAN = \(plan); window.VIBE_STRESS = \(stress); window.VIBE_CONC = \(max(1, min(4, conc))); window.VIBE_AUTOOPEN = \(Host.js(auto)); window.VIBE_MODEL_COMPLEX = \(Host.js(complex));" + listJS,
                                  injectionTime: .atDocumentStart, forMainFrameOnly: true)
        config.userContentController.addUserScript(script)
        config.mediaTypesRequiringUserActionForPlayback = []
        webView = WKWebView(frame: .zero, configuration: config)
        super.init()
        config.userContentController.add(self, name: "bridge")
        webView.uiDelegate = self
        // The key is asked after the window exists.
        DispatchQueue.main.async { self.boot() }
    }

    // MARK: - Boot and key

    func boot() {
        guard let key = resolveAPIKey() else { NSApp.terminate(nil); return }
        let c = AnthropicClient(apiKey: key)
        if let m = DotEnv.merged()["VIBEOS_MODEL"] ?? defaults.string(forKey: "vibeos.model"), !m.isEmpty {
            c.model = m
        }
        client = c
        // A stress run can start the app behind other windows. A hidden window makes macOS throttle the page and the app
        // (App Nap), and a long answer then never arrives. So a stress run comes to the front and stays awake.
        if ["1", "true", "yes"].contains((DotEnv.merged()["VIBEOS_STRESS"] ?? "").lowercased()) {
            activity = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical], reason: "VibeOS stress run")
            NSApp.activate(ignoringOtherApps: true)
        }
        loadShell()
    }

    var defaults: UserDefaults {
        if let n = ProcessInfo.processInfo.environment["VIBEOS_DEFAULTS_SUITE"], !n.isEmpty,
           let d = UserDefaults(suiteName: n) { return d }
        return .standard
    }

    func autoAnswer(_ kind: String) -> String? {
        guard let a = ProcessInfo.processInfo.environment["VIBEOS_UI_AUTOANSWER"] else { return nil }
        for part in a.split(separator: "|", omittingEmptySubsequences: true) where part.hasPrefix(kind + ":") {
            return String(part.dropFirst(kind.count + 1))
        }
        return nil
    }

    func askSaveURL(title: String, name: String) -> URL? {
        Host.trace("savename \(name)")
        if let a = autoAnswer("save") { return a == "cancel" ? nil : URL(fileURLWithPath: a) }
        let panel = NSSavePanel()
        panel.title = title
        panel.nameFieldStringValue = name
        panel.canCreateDirectories = true
        return panel.runModal() == .OK ? panel.url : nil
    }

    func resolveAPIKey() -> String? {
        if let k = DotEnv.apiKey(DotEnv.merged()) { return k }
        if let k = defaults.string(forKey: "vibeos.apiKey"), !k.isEmpty { return k }
        if let a = autoAnswer("key") {
            if a == "cancel" || a.isEmpty { return nil }
            defaults.set(a, forKey: "vibeos.apiKey")
            return a
        }
        let alert = NSAlert()
        alert.messageText = "Welcome to VibeOS"
        alert.informativeText = "Enter your Anthropic API key. It is stored in this app's preferences on your Mac."
        let field = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 340, height: 24))
        field.placeholderString = "sk-ant-..."
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "Start")
        alert.addButton(withTitle: "Quit")
        if alert.runModal() == .alertFirstButtonReturn {
            let k = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !k.isEmpty { defaults.set(k, forKey: "vibeos.apiKey"); return k }
        }
        return nil
    }

    func loadShell() {
        if let url = Bundle.main.url(forResource: "shell", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }

    func restart() { if confirmDiscard() { loadShell() } }

    // Asks before something that loses changes which are not on disk.
    func confirmDiscard(_ action: String = "Restart") -> Bool {
        guard unsavedCount > 0 else { return true }
        let a = NSAlert()
        a.messageText = "VibeOS"
        a.informativeText = "Some changes are not saved and will be lost. \(action) anyway?"
        a.addButton(withTitle: "Cancel")
        a.addButton(withTitle: action)
        return a.runModal() == .alertSecondButtonReturn
    }

    func resetKey() {
        guard confirmDiscard("Reset the key") else { return }
        defaults.removeObject(forKey: "vibeos.apiKey")
        if let key = resolveAPIKey() {
            let c = AnthropicClient(apiKey: key)
            c.model = client?.model ?? c.model
            client = c
            loadShell()
        } else {
            NSApp.terminate(nil)
        }
    }

    // MARK: - Bridge

    func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "bridge",
              let text = message.body as? String,
              let data = text.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }
        if let control = obj["control"] as? String { handleControl(control, obj); return }
        guard let id = obj["id"] as? String, let raw = obj["messages"] as? [[String: Any]] else { return }
        let msgs: [ChatMessage] = raw.compactMap {
            guard let r = $0["role"] as? String, let c = $0["content"] as? String else { return nil }
            return ChatMessage(role: r, content: c)
        }
        guard !msgs.isEmpty, let client = client else { return }
        client.stream(system: SystemPrompt.text, messages: msgs,
                      maxTokens: obj["max"] as? Int ?? AnthropicClient.defaultMaxTokens, modelOverride: obj["model"] as? String) { [weak self] chunk in
            self?.push("window.vibeos.chunk(\(Self.js(id)),\(Self.js(chunk)))")
        } onRestart: { [weak self] in
            self?.push("window.vibeos.restart(\(Self.js(id)))")
        } onDone: { [weak self] _, truncated in
            self?.push("window.vibeos.done(\(Self.js(id)),\(truncated))")
        } onError: { [weak self] err in
            self?.push("window.vibeos.fail(\(Self.js(id)),\(Self.js(err)))")
        }
    }

    func handleControl(_ control: String, _ obj: [String: Any]) {
        switch control {
        case "quit": NSApp.terminate(nil)
        case "resetkey": DispatchQueue.main.async { self.resetKey() }
        case "restart": break   // the shell reloads itself
        case "unsaved": unsavedCount = obj["count"] as? Int ?? 0
        case "stress": Host.stressOut(obj["json"] as? String ?? "")
        case "export":
            let name = obj["name"] as? String ?? "vibeos.txt"
            let content = obj["content"] as? String ?? ""
            DispatchQueue.main.async {
                if let url = self.askSaveURL(title: "Save a file", name: name) {
                    do { try content.write(to: url, atomically: true, encoding: .utf8) }
                    catch { self.report([PersistenceError(kind: .write, operation: "export file", underlying: error)]) }
                }
            }
        case "loadcache":
            unsavedCount = 0   // a new page starts with nothing unsaved
            let loaded = store.loadCache()
            push("window.vibeos.cacheLoaded(\(loaded.json))")
            report((store.startError.map { [$0] } ?? []) + loaded.issues)
        case "savecache", "delcache", "savefs", "delfs", "saveprefs":
            if let ack = store.perform(control, obj), let data = try? JSONSerialization.data(withJSONObject: ack) {
                push("window.vibeos.persisted(\(String(decoding: data, as: UTF8.self)))")
            }
        case "loadfs":
            guard let u = obj["user"] as? String else { break }
            do { push("window.vibeos.fsLoaded(\(try store.loadFsJSON(user: u)))") }
            catch { loadFailed("fs", error, empty: "window.vibeos.fsLoaded([])") }
        case "loadprefs":
            do { push("window.vibeos.prefsLoaded(\(try store.loadPrefsJSON()))") }
            catch { loadFailed("prefs", error, empty: "window.vibeos.prefsLoaded({})") }
        case "screenshot":
            let name = obj["name"] as? String ?? "VibeOS-screenshot.png"
            DispatchQueue.main.async {
                self.webView.takeSnapshot(with: WKSnapshotConfiguration()) { image, _ in
                    guard let image = image, let tiff = image.tiffRepresentation,
                          let rep = NSBitmapImageRep(data: tiff),
                          let png = rep.representation(using: .png, properties: [:]) else {
                        self.push("window.vibeos.shotDone(false)"); return
                    }
                    if let url = self.askSaveURL(title: "Save Screenshot", name: name) {
                        do { try png.write(to: url, options: .atomic); self.push("window.vibeos.shotDone(true)") }
                        catch { self.push("window.vibeos.shotDone(false)"); self.report([PersistenceError(kind: .write, operation: "save screenshot", underlying: error)]) }
                    } else {
                        self.push("window.vibeos.shotDone(false)")
                    }
                }
            }
        default: break
        }
    }

    // A damaged file is kept as a copy, so VibeOS starts empty. An unreadable one blocks writes until it is read.
    private func loadFailed(_ what: String, _ error: Error, empty: String) {
        let damaged = (error as? PersistenceError)?.kind == .corrupted
        push(damaged ? empty : "window.vibeos.loadFailed('\(what)')")
        report([error])
    }

    // Storage problems that are not the answer to a save request.
    func report(_ errors: [Error]) {
        guard !errors.isEmpty else { return }
        let texts = errors.map { String(describing: $0) }
        texts.forEach { NSLog("VibeOS: %@", $0) }
        push("window.vibeos.storageIssue([\(texts.map { Host.js($0) }.joined(separator: ","))])")
    }

    static func js(_ s: String) -> String {
        guard let d = try? JSONEncoder().encode(s), let r = String(data: d, encoding: .utf8) else { return "\"\"" }
        return r
    }

    func push(_ js: String) {
        Host.trace("push \(js)")
        DispatchQueue.main.async { self.webView.evaluateJavaScript(js, completionHandler: nil) }
    }

    // MARK: - JS dialogs and media

    func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        if stressMode { completionHandler(); return }
        let a = NSAlert(); a.messageText = "VibeOS"; a.informativeText = message; a.addButton(withTitle: "OK")
        a.runModal(); completionHandler()
    }

    func webView(_ w: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        if stressMode { completionHandler(true); return }
        let a = NSAlert(); a.messageText = "VibeOS"; a.informativeText = message
        a.addButton(withTitle: "OK"); a.addButton(withTitle: "Cancel")
        completionHandler(a.runModal() == .alertFirstButtonReturn)
    }

    func webView(_ w: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        if stressMode { completionHandler(defaultText ?? ""); return }
        let a = NSAlert(); a.messageText = "VibeOS"; a.informativeText = prompt
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = defaultText ?? ""
        a.accessoryView = field
        a.addButton(withTitle: "OK"); a.addButton(withTitle: "Cancel")
        a.window.initialFirstResponder = field
        completionHandler(a.runModal() == .alertFirstButtonReturn ? field.stringValue : nil)
    }

    func webView(_ w: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        decisionHandler(.grant)   // macOS still shows its own permission prompt the first time
    }
}
