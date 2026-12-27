import XCTest

// Regression scenarios for docs/changes/canonical-application-patches.md (Verification list, scenarios 1 to 17).
// They reuse the WebKit harness in ApplicationCacheTests.swift: the production shell.html, the fake bridge,
// a fake model with scripted answers (Outcome.raw), and a temporary Persistence store. No live credentials.
// The app is "Notes". It is prefetched, so it is saved and can be opened from the desktop icon.
// Scenario 9 is a guard only: "parsing does not execute scripts" is not observable from outside the shell.

private let baseDoc = """
<!DOCTYPE html><html><head><style>.k{color:red}</style></head><body><div id="R7">old</div><p id="R8">keep</p><script>window.__appBoot = 1;</script></body></html>
"""

// Inserts an app script before </body>. It runs in the app frame when the frame boots.
private func withScript(_ doc: String, _ script: String) -> String {
    doc.replacingOccurrences(of: "</body>", with: "<script>\(script)</script></body>")
}

@MainActor
final class CanonicalPatchTests: XCTestCase {
    private var dataDir: URL!
    private var shells: [CacheShell] = []

    override func setUp() async throws {
        dataDir = FileManager.default.temporaryDirectory.appendingPathComponent("vibeos-patch-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        shells.forEach { $0.close() }
        shells = []
        try? FileManager.default.removeItem(at: dataDir)
    }

    private func makeShell(_ dir: URL? = nil) -> CacheShell {
        let s = CacheShell(dataDir: dir ?? dataDir, prefetchApps: ["Notes"])
        shells.append(s)
        return s
    }

    private func settle(_ seconds: Double = 0.6) async throws {
        try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    // The saved entry of the app, as the shell wrote it through commitCache.
    private func entry(_ shell: CacheShell) -> [String: Any]? {
        let map = (try? JSONSerialization.jsonObject(with: Data(shell.store.loadCacheJSON().utf8))) as? [String: Any]
        return map?["Notes"] as? [String: Any]
    }

    private func savedDoc(_ shell: CacheShell) -> String? { entry(shell)?["doc"] as? String }

    private func savedHistory(_ shell: CacheShell) -> [[String: Any]] {
        entry(shell)?["history"] as? [[String: Any]] ?? []
    }

    // The document mounted in the Notes window (what the user sees).
    private func mounted(_ shell: CacheShell) async throws -> String {
        (try await shell.eval("(function(){ var w = \(shell.window("Notes")); var f = w && w.querySelector('iframe.app'); return f ? f.srcdoc : ''; })()") as? String) ?? ""
    }

    // Starts the app: its first answer is `doc`; it is saved by prefetch and opened from the icon.
    private func start(_ shell: CacheShell, doc: String) async throws {
        shell.model.outcomes = [.raw(doc)]
        try await shell.load()
        try await shell.waitUntil("Notes saved") { shell.saves.contains("Notes") }
        try await shell.openApp("Notes")
        try await shell.waitUntil("Notes shown") { ((try? await self.mounted(shell)) ?? "").contains("id=\"R7\"") }
        try await settle()
    }

    // Sends one user edit whose answer is `answer`, and waits until the answer is processed.
    private func edit(_ shell: CacheShell, _ answer: String) async throws {
        let n = shell.model.count("Notes", kind: "update") + 1
        shell.model.outcomes.append(.raw(answer))
        try await shell.sendFromApp("Notes", vibe: "event", key: "text", text: "change")
        try await shell.waitUntil("update answered") { shell.model.count("Notes", kind: "update") >= n }
        try await settle()
    }

    // Each answer must be rejected: one bounded fallback request for the whole document, which answers with plain text,
    // then nothing is committed and the window still shows the previous revision.
    private func rejected(_ answers: [String], doc: String = baseDoc) async throws {
        let shell = makeShell()
        try await start(shell, doc: doc)
        let before = try XCTUnwrap(savedDoc(shell))
        let saves = shell.saves.count, history = savedHistory(shell).count, requests = shell.model.requests.count
        for answer in answers {
            shell.model.outcomes = []
            let n = shell.model.count("Notes", kind: "update") + 2
            shell.model.outcomes = [.raw(answer), .raw("I cannot do that.")]
            try await shell.sendFromApp("Notes", vibe: "event", key: "text", text: "change")
            try await shell.waitUntil("fallback answered") { shell.model.count("Notes", kind: "update") >= n }
            try await settle()
            XCTAssertTrue(shell.model.requests.last?.messages.last?.hasPrefix("PATCH-REJECTED:") == true, "the fallback names the reason")
        }
        XCTAssertEqual(savedDoc(shell), before, "a rejected answer must not change the canonical source")
        XCTAssertEqual(shell.saves.count, saves, "a rejected answer must not commit")
        XCTAssertEqual(savedHistory(shell).count, history, "a rejected answer must not change the history")
        XCTAssertEqual(shell.model.requests.count, requests + 2 * answers.count, "exactly one fallback request per rejection")
    }

    // Sends an acknowledgment from the app frame, as the runtime would.
    private func injectAck(_ shell: CacheShell, rid: String, ok: Bool) async throws {
        _ = try await shell.eval("""
        (function(){ var w = \(shell.window("Notes")); var f = w.querySelector('iframe.app');
          window.dispatchEvent(new MessageEvent('message', { data: { vibe: 'patch-ack', rid: \(jsString(rid)), ok: \(ok) }, source: f.contentWindow })); })()
        """)
    }

    // 1. A valid patch updates the canonical source.
    func testValidPatchUpdatesCanonicalSource() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##)
        let doc = try XCTUnwrap(savedDoc(shell))
        XCTAssertTrue(doc.contains(##"<div id="R7"><b>new</b></div>"##), doc)
        XCTAssertFalse(doc.contains(">old<"), doc)
    }

    // 2. Multiple patches produce a deterministic result: two independent runs give the same source.
    func testMultiplePatchesAreDeterministic() async throws {
        let answer = ##"<vibe-patch select="#R7"><b>A</b></vibe-patch><vibe-patch select="#R8"><i>B</i></vibe-patch>"##
        var docs: [String] = []
        for run in ["one", "two"] {
            let shell = makeShell(dataDir.appendingPathComponent(run, isDirectory: true))
            try await start(shell, doc: baseDoc)
            try await edit(shell, answer)
            docs.append(try XCTUnwrap(savedDoc(shell)))
        }
        XCTAssertEqual(docs[0], docs[1])
        XCTAssertTrue(docs[0].contains("<b>A</b>") && docs[0].contains("<i>B</i>"), docs[0])
    }

    // 3. A later patch can target content created by an earlier patch.
    func testLaterPatchTargetsContentFromEarlierPatch() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"><span id="R9">x</span></vibe-patch><vibe-patch select="#R9"><i>y</i></vibe-patch>"##)
        let doc = try XCTUnwrap(savedDoc(shell))
        XCTAssertTrue(doc.contains(##"<span id="R9"><i>y</i></span>"##), doc)
        XCTAssertFalse(doc.contains(">x<"), doc)
    }

    // 4. An invalid selector leaves the original document unchanged.
    func testInvalidSelectorIsRejected() async throws {
        try await rejected([##"<vibe-patch select=".k"><b>z</b></vibe-patch>"##])
    }

    // 5. A missing target is rejected.
    func testMissingTargetIsRejected() async throws {
        try await rejected([##"<vibe-patch select="#NOPE"><b>z</b></vibe-patch>"##])
    }

    // 6. Malformed patch data is rejected: an unclosed element and an empty selector.
    func testMalformedPatchDataIsRejected() async throws {
        try await rejected([
            ##"<vibe-patch select="#R7"><b>x</b>"##,
            ##"<vibe-patch select=""><b>x</b></vibe-patch>"##,
        ])
    }

    // 7. Failure of one patch rejects the entire collection.
    func testFailureOfOnePatchRejectsWholeCollection() async throws {
        try await rejected([##"<vibe-patch select="#R7"><b>good</b></vibe-patch><vibe-patch select="#NOPE"><b>x</b></vibe-patch>"##])
    }

    // 8. Scripts, styles and unrelated content stay intact, and the doctype is kept.
    func testScriptsStylesAndUnrelatedContentStayIntact() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##)
        let doc = try XCTUnwrap(savedDoc(shell))
        XCTAssertTrue(doc.hasPrefix("<!DOCTYPE html>"), doc)
        XCTAssertTrue(doc.contains("<style>.k{color:red}</style>"), doc)
        XCTAssertTrue(doc.contains("<script>window.__appBoot = 1;</script>"), doc)
        XCTAssertTrue(doc.contains(##"<p id="R8">keep</p>"##), doc)
    }

    // 9. GUARD ONLY. A script payload is rejected. Non-execution during parsing is not observable here.
    func testScriptPayloadIsRejected() async throws {
        try await rejected([##"<vibe-patch select="#R7"><script>window.__x = 1</script></vibe-patch>"##])
    }

    // 10. Temporary runtime DOM state is not persisted as source: an element the app creates at boot is not saved.
    func testRuntimeCreatedElementIsNotPersisted() async throws {
        let doc = withScript(baseDoc, #"document.body.appendChild(Object.assign(document.createElement('div'),{id:'RT',textContent:'runtime'}));"#)
        let shell = makeShell()
        try await start(shell, doc: doc)
        try await edit(shell, ##"<vibe-patch select="#R8"><b>k</b></vibe-patch>"##)
        let saved = try XCTUnwrap(savedDoc(shell))
        XCTAssertTrue(saved.contains(##"<p id="R8"><b>k</b></p>"##), saved)
        XCTAssertFalse(saved.contains(">runtime</div>"), saved)
        XCTAssertFalse(saved.contains(##"id="RT""##), saved)
    }

    // 11. A committed patch survives closing and reopening, with no request.
    func testCommittedPatchSurvivesCloseAndReopen() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##)
        try await shell.closeWindow("Notes")
        try await shell.openApp("Notes")
        try await shell.waitUntil("patched revision shown") { (try? await self.mounted(shell))?.contains("<b>new</b>") == true }
        try await settle()
        XCTAssertEqual(shell.model.requests.count, 2, "one create and one patch request, nothing on reopen")
    }

    // 12. A committed patch survives a restart: a new page with the same store reopens it from disk, with no request.
    func testCommittedPatchSurvivesRestart() async throws {
        let first = makeShell()
        try await start(first, doc: baseDoc)
        try await edit(first, ##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##)
        try await first.closeWindow("Notes")
        first.close()

        let second = makeShell()
        try await second.load()
        try await second.openApp("Notes")
        try await second.waitUntil("patched revision shown after restart") { (try? await self.mounted(second))?.contains("<b>new</b>") == true }
        try await settle()
        XCTAssertEqual(second.model.requests.count, 0, "restart must not make a request")
    }

    // 13. The canonical document and the committed conversation stay consistent: the last assistant message is the saved source.
    func testCanonicalDocumentAndHistoryStayConsistent() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##)
        let last = try XCTUnwrap(savedHistory(shell).last)
        XCTAssertEqual(last["role"] as? String, "assistant")
        XCTAssertEqual(last["content"] as? String, savedDoc(shell))
    }

    // 14. A runtime patch failure leaves the previous cache entry valid. The app removes #R8 at boot, so the
    // canonical source accepts the patch but the live frame does not.
    func testRuntimeFailureLeavesPreviousCacheEntryValid() async throws {
        try await rejected([##"<vibe-patch select="#R8"><b>k</b></vibe-patch>"##], doc: withScript(baseDoc, #"document.getElementById("R8").remove();"#))
    }

    // A patch to content that the app writes at start would be overwritten on reopen, so it is rejected.
    func testPatchOfContentTheAppRendersAtStartIsRejected() async throws {
        try await rejected([##"<vibe-patch select="#R7"><b>k</b></vibe-patch>"##], doc: withScript(baseDoc, #"document.getElementById("R7").textContent = "rendered";"#))
    }

    // 15. Stale and missing acknowledgments cannot commit a patch. The app drops the patch message, so the runtime
    // never acknowledges. A stale acknowledgment is injected, then the 3 second timeout rolls back.
    func testStaleAndMissingAcknowledgmentsCannotCommit() async throws {
        let doc = withScript(baseDoc, "window.addEventListener('message',function(e){if(e.data&&e.data.vibe==='patch'){e.stopImmediatePropagation();}},true);")
        let shell = makeShell()
        try await start(shell, doc: doc)
        let before = try XCTUnwrap(savedDoc(shell))
        let saves = shell.saves.count
        let n = shell.model.count("Notes", kind: "update") + 1
        shell.model.outcomes = [.raw(##"<vibe-patch select="#R7"><b>new</b></vibe-patch>"##), .raw("I cannot do that.")]
        try await shell.sendFromApp("Notes", vibe: "event", key: "text", text: "change")
        try await shell.waitUntil("update answered") { shell.model.count("Notes", kind: "update") >= n }
        try await settle(0.3)
        try await injectAck(shell, rid: "stale", ok: true)
        try await settle(0.5)
        XCTAssertEqual(shell.saves.count, saves, "a stale acknowledgment must not commit")
        try await settle(3.0)
        XCTAssertEqual(shell.saves.count, saves, "no acknowledgment: the timeout must not commit")
        XCTAssertEqual(savedDoc(shell), before)
        let shown = try await mounted(shell)
        XCTAssertFalse(shown.isEmpty, "the timeout remounts the previous revision")
    }

    // 16. A runtime-only target is rejected safely, with one bounded fallback.
    func testRuntimeOnlyTargetIsRejectedWithBoundedFallback() async throws {
        let doc = withScript(baseDoc, #"document.body.appendChild(Object.assign(document.createElement('div'),{id:'RT'}));"#)
        try await rejected([##"<vibe-patch select="#RT"><b>z</b></vibe-patch>"##], doc: doc)
    }

    // The whole document wins over a patch in the same answer (seen with a real model).
    func testFullDocumentAfterAPatchWins() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, ##"<vibe-patch select="#R7"></vibe-patch>"## + "\nA patch cannot change styles.\n```html\n<!DOCTYPE html><html><body><p id=\"R7\">green</p></body></html>\n```")
        let doc = try XCTUnwrap(savedDoc(shell))
        XCTAssertEqual(doc, "<!DOCTYPE html><html><body><p id=\"R7\">green</p></body></html>")
        XCTAssertEqual(shell.model.count("Notes", kind: "update"), 1)
    }

    // A rejected patch leads to the whole document; the rejected patch text is not saved.
    func testRejectedPatchFallsBackToFullDocument() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        shell.model.outcomes = [.raw(##"<vibe-patch select=".k"><b>z</b></vibe-patch>"##), .raw("<!DOCTYPE html><html><body><div id=\"R7\">full</div></body></html>")]
        try await shell.sendFromApp("Notes", vibe: "event", key: "text", text: "change")
        try await shell.waitUntil("fallback committed") { self.savedDoc(shell)?.contains("full") == true }
        let history = savedHistory(shell).compactMap { $0["content"] as? String }
        XCTAssertFalse(history.joined().contains("vibe-patch"))
        XCTAssertEqual(history.count, 4)
        XCTAssertEqual(history.filter { $0.hasPrefix("<!DOCTYPE") }.count, 2, "only the current and the previous document stay in the history")
    }

    // A patch must not destroy what the app added at run time: handlers, later renders, or user input.
    func testPatchOverScriptHandlersIsRejected() async throws {
        let doc = withScript(baseDoc.replacingOccurrences(of: ##"<div id="R7">old</div>"##, with: ##"<div id="R7"><button id="B">b</button></div>"##),
                             #"document.getElementById("B").addEventListener("click", function () {});"#)
        try await rejected([##"<vibe-patch select="#R7"><button id="B">c</button></vibe-patch>"##], doc: doc)
    }

    func testPatchOverDelayedRenderIsRejected() async throws {
        try await rejected([##"<vibe-patch select="#R7"><b>k</b></vibe-patch>"##],
                           doc: withScript(baseDoc, #"setTimeout(function () { document.getElementById("R7").textContent = "late"; }, 200);"#))
    }

    func testPatchOverTypedInputIsRejected() async throws {
        let doc = withScript(baseDoc.replacingOccurrences(of: ##"<div id="R7">old</div>"##, with: ##"<div id="R7"><input id="I"></div>"##),
                             #"document.getElementById("I").value = "typed";"#)
        try await rejected([##"<vibe-patch select="#R7">new</vibe-patch>"##], doc: doc)
    }

    // A full document keeps patch-like text in its scripts unchanged.
    func testPatchTextInsideAFullDocumentIsKept() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        let full = ##"<!DOCTYPE html><html><body><script>var x = '<vibe-patch select="#R7">y</vibe-patch>';</script></body></html>"##
        try await edit(shell, full)
        XCTAssertEqual(savedDoc(shell), full)
    }

    // Many changes keep the history short, with alternating roles and one document.
    func testHistoryStaysBoundedAndAlternates() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        for i in 1...22 {
            shell.model.outcomes = [.raw("<!DOCTYPE html><html><body><p>\(i)</p></body></html>")]
            try await shell.sendFromApp("Notes", vibe: "event", key: "text", text: "change \(i)")
            // Wait for the new page, not only the save: an event sent while the page is replaced is refused.
            try await shell.waitUntil("change \(i)") {
                let shown = (try? await self.mounted(shell)) ?? ""
                return self.savedDoc(shell)?.contains("<p>\(i)</p>") == true && shown.contains("<p>\(i)</p>")
            }
        }
        let roles = savedHistory(shell).compactMap { $0["role"] as? String }
        XCTAssertLessThanOrEqual(roles.count, 41)
        XCTAssertEqual(roles.first, "user")
        XCTAssertFalse(zip(roles, roles.dropFirst()).contains { $0 == $1 }, roles.joined(separator: " "))
    }

    // A full document that changes the app keeps what the user typed, also in fields without id, and in several selections.
    func testTypedTextSurvivesAFullUpdate() async throws {
        let fields = ##"<textarea></textarea><select id="M" multiple><option>a</option><option>b</option><option>c</option></select>"##
        let doc = baseDoc.replacingOccurrences(of: ##"<div id="R7">old</div>"##, with: ##"<div id="R7">\##(fields)</div>"##)
        let shell = makeShell()
        try await start(shell, doc: withScript(doc, #"document.querySelector("textarea").value = "my note"; var o = document.getElementById("M").options; o[0].selected = o[2].selected = true;"#))
        try await edit(shell, "<!DOCTYPE html><html><body style=\"color:green\">\(fields)<script>var seen; document.getElementById('M').addEventListener('change', function () { seen = 'changed'; parent.postMessage({ vibe: 'notify', title: 'seen', body: '' }, '*'); });</script></body></html>")
        try await shell.waitUntil("restored") {
            (try? await shell.eval("document.getElementById('balloon').textContent")) as? String == "seen"
        }
        let restored = try await shell.webView.callAsyncJavaScript("""
        return await new Promise(function (res) { var w = \(shell.window("Notes")); var f = w.querySelector('iframe.app');
          function on(e) { if (e.data && e.data.vibe === 'fields') { window.removeEventListener('message', on); res(JSON.stringify(e.data.fields)); } }
          window.addEventListener('message', on); f.contentWindow.postMessage({ vibe: 'fields?', rid: 'test' }, '*'); });
        """, contentWorld: .page) as? String
        XCTAssertTrue(restored?.contains("my note") == true, restored ?? "")
        XCTAssertTrue(restored?.contains(#"[\"a\",\"c\"]"#) == true, restored ?? "")
        XCTAssertFalse(savedDoc(shell)?.contains("my note") == true, "typed text is not part of the saved source")
    }

    // Values never move to another field: two forms with the same field name keep their own, an ambiguous one is reported.
    // A handler that rebuilds the page does not lose later fields, and restoring sends nothing to the model.
    func testTypedValuesDoNotMoveBetweenFieldsOrCallTheModel() async throws {
        let forms = ##"<div id="R7"><input id="A"><form id="bill"><input name="email"></form><form id="ship"><input name="email"></form><input name="x"><input name="x"></div>"##
        let doc = baseDoc.replacingOccurrences(of: ##"<div id="R7">old</div>"##, with: forms)
        let shell = makeShell()
        try await start(shell, doc: withScript(doc, #"var i = document.querySelectorAll("input"); i[0].value = "first"; i[1].value = "bill@x"; i[2].value = "ship@x"; i[3].value = "lost";"#))
        let swapped = ##"<input id="A"><form id="ship"><input name="email"></form><form id="bill"><input name="email"></form><input name="x"><input name="x">"##
        let script = "document.getElementById('A').addEventListener('change', function () { var f = document.getElementById('bill'); f.innerHTML = f.innerHTML; vibe.event('restored'); });"
        try await edit(shell, "<!DOCTYPE html><html><body style=\"color:green\">\(swapped)<script>\(script)</script></body></html>")
        try await shell.waitUntil("lost value reported") {
            let text = (try? await shell.eval("document.getElementById('balloon').textContent")) as? String
            return text?.contains("saved on the desktop") == true
        }
        XCTAssertTrue(try shell.store.loadFsJSON(user: "user").contains("lost"), "the value without a field is kept in a file")
        let values = try await shell.webView.callAsyncJavaScript("""
        return await new Promise(function (res) { var w = \(shell.window("Notes")); var f = w.querySelector('iframe.app');
          function on(e) { if (e.data && e.data.vibe === 'fields') { window.removeEventListener('message', on); res(e.data.fields.map(function (x) { return x.key + '=' + x.value; }).join(';')); } }
          window.addEventListener('message', on); f.contentWindow.postMessage({ vibe: 'fields?', rid: 'test' }, '*'); });
        """, contentWorld: .page) as? String
        XCTAssertTrue(values?.contains("input|text||email|bill||=bill@x") == true, values ?? "")
        XCTAssertTrue(values?.contains("input|text||email|ship||=ship@x") == true, values ?? "")
        XCTAssertFalse(values?.contains("=first") == true, "two unnamed, unlabelled text fields are ambiguous")
        XCTAssertTrue(try shell.store.loadFsJSON(user: "user").contains("first"), "it is kept in the file instead")
        try await settle()
        XCTAssertEqual(shell.model.count("Notes", kind: "update"), 1, "restoring must not ask the model")
    }

    // 17. Complete HTML updates still work.
    func testCompleteHTMLUpdateStillWorks() async throws {
        let shell = makeShell()
        try await start(shell, doc: baseDoc)
        try await edit(shell, "<!DOCTYPE html><html><body><p>replaced</p></body></html>")
        XCTAssertTrue(try XCTUnwrap(savedDoc(shell)).contains("<p>replaced</p>"))
        let shown = try await mounted(shell)
        XCTAssertTrue(shown.contains("<p>replaced</p>"))
    }
}
