# Change Contract: Canonical application patch persistence

**Status:** closed (effective on integration of PR #20)<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager until integration<br>
**Current blocker:** Required PR CI until integration<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Branch:** `fix/canonical-application-patches`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 23:20 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ a81522c: `CanonicalPatchTests` covers scenarios 1 to 17; 17 of 17 pass. Full suite 66 of 66. Against the pre-change `5adb3df`, 15 of 17 fail; 8 and 17 are guards only. Finding round 2 lists the guard-only scenarios. |
| 2026-12-26 | User | Project Manager | Requested a separate canonical patch Change after the cache consistency PR merged. Opened from `development` at `e51e0e1`, the merge of PR #18. |
| 2026-12-26 | Project Manager | Architect@Crew1 | User approved the Contract at `417e69f` in autonomous mode and requested integration into `development`. Define the transaction and acceptance oracle before implementation. |
| 2026-12-26 22:30 +0100 | Architect@Crew1 | Quality@Crew1 | Architecture & Specification done @ d6a1dc9. Impact via uv (exit 3, 0 Needs), transaction, runtime acknowledgment, `#id` selector scope and bounded fallback recorded. Open for Project Manager: selector scope and history growth (Findings round 1). Please check the Oracle. |
| 2026-12-26 22:50 +0100 | Quality@Crew1 | Architect@Crew1 | Architecture check: the design covers the Oracle topics, and the cited code lines match (SystemPrompt line 42, ENGINE injection, parsePatches, the patch post). Reopened for two Records defects: (1) the Verification scenario list has no table header (the owner table header sits after the list); (2) the last Findings row ends with a stray `|---|`. Please fix both in a committed write and hand back to Quality. The design is unchanged. |
| 2026-12-26 23:00 +0100 | Quality@Crew1 | Admin@Crew1 | Architecture & Specification checked @ 70dc9d6: the scenario table has its header and the Limit row has six cells; the strict build exit 0 on this Records commit. Start Infrastructure Impact: the production shell, iframe message boundary, cache and persistence interfaces, and the existing WebKit test harness. |
| 2026-12-26 23:10 +0100 | Quality@Crew1 | Developer@Crew1 | Infrastructure Impact checked @ b8920aa: the app iframe is sandboxed as `allow-scripts allow-modals` with no `allow-same-origin`; the Host cache pass-throughs and the uv impact command (exit 3) are verified. Start Implementation. |
| 2026-12-26 23:20 +0100 | Quality@Crew1 | Technical Writer@Crew1 | Implementation checked @ e0b6873: `applyPatchSet` is shared by the canonical step and the iframe; the commit happens only on an ok ack with the pending rid; rollback and timeout remount the previous document; scripts parse. Start User Documentation for the patch behavior and its limits. |
| 2026-12-26 23:30 +0100 | Quality@Crew1 | Tester@Crew1 | User Documentation checked @ aebc654: the README and the Unreleased changelog entry describe the kept patches, the #identifier rule and the limits; the published 1.0.1 section is identical to main; strict build exit 0. Start Acceptance Testing: the 17 regression scenarios and the full suite. |
| 2026-12-26 23:40 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ a81522c: 17 of 17 scenarios, full suite 66 of 66, baseline 5adb3df fails 15 of 17. Scenario 10 assertion tightened (element markup, not the word) and scenario 15 depends on listener order (noted). Quality checks and presents User Validation. |
| 2026-12-26 23:05 +0100 | Architect@Crew1 | Quality@Crew1 | Both defects fixed: the scenario table has its header and separator, and the last Findings row has six cells. Architecture & Specification done @ 70dc9d6. Please check the Records. |
| 2026-12-26 23:20 +0100 | Admin@Crew1 | Quality@Crew1 | Infrastructure Impact done @ b8920aa. No project, scheme, CI or `.gitignore` change; the existing `ApplicationCacheTests` harness runs under `xcodebuild` (exit 0, 9 tests, 0 failures) and is reused. The uv impact command exits 3, as recorded. Please check the Infrastructure Impact Goal. |
| 2026-12-26 23:40 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ e0b6873. `applyPatchSet` is shared by the canonical step and the iframe; the patch path commits only on an ok `patch-ack` with the pending rid, otherwise rolls back. Node/jsdom checks and the existing `ApplicationCacheTests` (9 of 9) pass. Open for Project Manager and carried from the ADR: selector scope (SystemPrompt says "CSS selector") and history growth (a full document per accepted patch). Please check the Implementation Goal. |
| 2026-12-26 23:55 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ aebc654. README "Small updates" describes the `#identifier` rule (exactly one match), kept patches across close, reopen and restart, and that rejected, partial, stale or unconfirmed patches change nothing. Limits named: the model's "CSS selector" wording and history growth. CHANGELOG entry is under `## [Unreleased]`; the published 1.0.1 section is untouched. Strict docs build exit 0. Please check the User Documentation Goal. |
| 2026-12-27 10:20 +0100 | Quality@Crew1 | Project Manager | User Validation checked @ 35b7262, on the User's instruction relayed by Project Manager ("Test with a real model and take the API key from the .env file. If the test is green, merge."). It rests on Project Manager's automated real-model run, not on the User driving the app. SHA map for the removed trailers recorded in Records. Integration & Closure is yours; Project Manager pushes and merges. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | release after integration |
| `development` | Project Manager | held at closure; release after integration |

## Intent

**User story:** When a generated app accepts a patch, reopening it or restarting VibeOS must restore the patched source and the matching conversation.<br>
**Scope:** Transform only the canonical HTML in a detached, inert document. Validate the supported selector and HTML payload, resolve targets in sequential order, and reject the entire collection on any error. Preserve the doctype, scripts, styles, metadata and unaffected content. Keep the iframe sandbox and existing user file persistence. Confirm the matching runtime patch before updating `w.doc`, committing history, and saving through the shared `commitCache`. Do not serialize live iframe DOM or persist transient UI state, injected bridge code, or runtime-only elements. Preserve or restore the previous revision on runtime failure or timeout. Provide a bounded full-document fallback where appropriate. Do not add a patch log, version history, a new persistence architecture, or a broader generation protocol change.<br>
**Observable outcome:** Successful patches survive close, reopen and restart without an unnecessary iframe remount; rejected, partial, stale or unacknowledged updates cannot change the committed document, history, or cache.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Intent & Release | Project Manager | User checks scope, dependency, branch, and operation mode in the opened Contract. | User | checked @ 417e69f |
| Architecture & Specification | Architect | Define supported patch semantics, inert transform, transactional ordering, runtime acknowledgment and rollback, committed history, and the bounded fallback. Record impact and open design decisions. | Quality | checked @ 70dc9d6dcb3955fe968e60b5dfd1f8fb82837f64 |
| Infrastructure Impact | Admin | Assess the production shell, iframe message boundary, cache and persistence interfaces, and the existing mocked WebKit test harness. | Quality | checked @ b8920aa |
| Implementation | Developer | One accepted revision is reflected in canonical HTML, runtime, conversation and cache. Error and timeout paths preserve the previous commit and existing sandbox and user data. | Quality | checked @ e0b6873 |
| User Documentation | Technical Writer | English documentation and the Unreleased changelog describe the behavior, compatible updates, and remaining limits. | Quality | checked @ aebc654 |
| Acceptance Testing | Tester | The 17 regression scenarios below and the full suite pass with deterministic model responses and no live API credentials. | Quality | checked @ a81522c |
| User Validation | Quality | Present verified behavior from Crew1 and obtain User acceptance. | User | checked @ 35b7262 |
| Integration & Closure | Project Manager | Submit `fix: persist application patches in canonical HTML` against `development`. The PR describes root cause, transaction design, failure handling, security, tests and compatibility. Integrate after required checks and release the reservations. | — | done @ b25713e (effective on integration and resource release) |

## Records

### Dependency and impact

Impact query: no start IDs, so no traversal. Command, run through uv:
`uv run --project . python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py ROOT_VIBEOS --direction both --depth 2 --no-build`
exit 3, "Needs data not available" (0 Needs). `ROOT_VIBEOS` is a placeholder start ID that the script accepts as an argument; it is not a Need ID. The strict docs build exits 0. The artifacts below were identified directly; they are not impact-tool evidence.

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| Application cache consistency (PR #18) | Integrated baseline | Reuse `commitCache`; do not implement a second cache writer. | `e51e0e1` |
| `VibeOS/shell.html` | In scope | `done` (the `patch` branch), `parsePatches`, `commitCache` and the bridge `patch` handler inside `BRIDGE` change. `applyPatchSet` is added and injected into the bridge the way `ENGINE` is. | `e51e0e1` |
| `VibeOS/SystemPrompt.swift` | No change | The model instruction (lines 41–42) stays as written. Selector scope is an open Finding. | — |
| `VibeOS/Host.swift` | No change | `savecache` is a pass-through. The iframe acknowledgment stays inside the shell and never reaches Swift. | — |
| `VibeOS/Persistence.swift` | No change | Disk format, file location and the single writer are unchanged. | — |
| `VibeOSTests/ApplicationCacheTests.swift` | Existing test harness | `CacheShell` drives the production shell with a fake model and a real store in a temporary directory, loaded through `#filePath`. It can drive the acknowledgment; Infrastructure Impact (Admin) confirms the scope. | `e51e0e1` |
| `VibeOSTests/PersistenceTests.swift` | No change | Covers the Swift store only. | — |
| `VibeOS.xcodeproj`, CI, `.gitignore` | No change | No file is added. Infrastructure Impact (Admin) confirms. | — |

### Transaction boundary

Apply the existing patch protocol to a detached candidate before touching the
runtime. Do not execute app scripts in the transformation. Acknowledge only the
matching request from the current iframe; reject stale, foreign, or missing
acknowledgments and restore the previous committed revision if runtime changes
cannot be completed safely. Leave the window mounted on success. Failed patch
text may be retained for diagnostics, but not as committed conversation history.
Ensure later model requests reflect the committed canonical source. A
runtime-only target is a rejection, not a reason to save stale source. Use a
bounded full-document fallback when appropriate and do not change user data
persistence or add disk acknowledgments.

### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|
| A patch set is a transaction on the canonical document. The candidate is `applyPatchSet` run on an inert parse of `w.doc`. The iframe applies the same set only when every target still holds exactly its source and has no script-added handlers, custom elements or user input. Only an `ok` acknowledgment with the matching request id updates `w.doc`, `w.history` and `commitCache`. Any other outcome commits nothing; a possibly half-patched page is mounted again. | A patch must give the same result on screen and after reopening. | — |
| Supported selector: `#` followed by an identifier of ASCII letters, digits, `-` and `_`, starting with a letter. The target must match exactly one element. The system prompt states the rule. | Model examples use ids (`#R7`). Exact-one matching makes sequential resolution deterministic. | — |
| `applyPatchSet(root, patches)` and `applyLivePatches` are functions in `shell.html`; the bridge receives them with `.toString()` inside its own closure. | One rule on both sides; an app cannot replace the helper. | — |
| The inert transform parses with `DOMParser` and sets each payload with `innerHTML` in that document. `script` and custom elements in a payload reject the set. | Do not execute app scripts in the transformation. | — |
| The committed history holds the accepted full document. Only the current and the previous document stay; older ones become a placeholder; at most 41 messages with alternating roles. | Later requests reflect the canonical source without filling the model context. | — |
| The canonical text is the original doctype plus `documentElement.outerHTML`. | Keep the document mode. | — |
| Acknowledgment: `{vibe:'patch-ack', rid, ok, error, dirty}` from the current iframe. Timeout 3000 ms. | The runtime acknowledgment is the only confirmation needed for a patch. | — |
| `w.busy` stays true until acknowledgment or rollback; user events wait in a queue of five and are cancelled with a notice when a whole document replaces the app. | No silent loss of user actions. | — |
| Fallback: an answer with a full document wins over patches in it. A rejected patch set causes one request for the whole document (`PATCH-REJECTED`); if that fails, the user sees a notice. Plain text changes nothing. | A change must not disappear silently (seen with a real model). | — |
| A new document keeps what the user typed. A field is the same only when its identity and source default match; other input goes to a "Recovered" file on the desktop. | A full update must not destroy typed input (seen with a real model). | — |
| A window closed during generation or an update is hidden until the answer is saved; messages from its app are ignored. Request ids carry a per-page token. | A finished app must not be lost; an answer of an old page must not reach a new window. | — |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| Duplicate matches reject the set; the first match is never used. | Exact-one matching is the only deterministic rule. | — |
| The shell-side check repeats the canonical check on the live DOM. A live-only target (for example runtime-created) is rejected in the canonical step first, so no stale source is saved. | Scenario 16: runtime-only targets are rejected safely. | — |
| A late acknowledgment after remount, closure or a new request is ignored. | The request id and source check reject it. | — |
| The window closed before acknowledgment: the pending patch is dropped. | A patch needs its runtime confirmation. | — |
| The constant is `PATCH_ACK_MS = 3000`. | Bounded wait for a synchronous apply in the same frame. | — |

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `VibeOS/shell.html`: iframe boundary | No change | The app iframe is `sandbox="allow-scripts allow-modals"` (line 659), with no `allow-same-origin`. It reaches the shell only through `postMessage`: the app sends `parent.postMessage(…,'*')` (lines 503–504), and the shell listens at line 771. Patch delivery is `postMessage({vibe:"patch"…},"*")` (line 959). The acknowledgment stays in the shell, as the Architect specified. | — |
| `VibeOS/Host.swift` (bridge) | No change | `savecache` (line 204) is a pass-through and `loadcache` (line 203) returns `store.loadCacheJSON()`. No iframe acknowledgment reaches Swift. | — |
| `VibeOS/Persistence.swift` | No change | Disk format, location and the single writer are unchanged; `commitCache` remains the only writer (PR #18). | — |
| `VibeOSTests/ApplicationCacheTests.swift` (existing WebKit harness) | Reuse, no change | It loads the production shell through `#filePath` in an unhosted test, drives it with a fake model and a real store in a temporary directory. Run: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO -only-testing:VibeOSTests/ApplicationCacheTests`: exit 0, "Executed 9 tests, with 0 failures". The WebKit `RBSServiceErrorDomain` / `XPCConnectionTerminationWatchdog` log line in that run is a WebKit log message, not a failure. | — |
| `VibeOS.xcodeproj`, `VibeOS.xcscheme` | No change | `VibeOSTests` is a testable in the existing scheme. Test files in `VibeOSTests/` are covered by a synchronized group, so a new case needs no project edit. | — |
| CI (`.github/workflows/ci.yml`) | No change | The single step `xcodebuild test -scheme VibeOS` runs the new cases. | — |
| `.gitignore` | No change | No new generated path. | — |
| Impact command (Dependency and impact) | Verified | `uv run --project . python …/get_need_links.py ROOT_VIBEOS --direction both --depth 2 --no-build`: exit 3, "Needs data not available" (0 Needs). Re-run by Admin at this commit, same outcome. | — |

### Verification

| # | Regression scenario |
|---|---|
| 1 | A valid patch updates the canonical source. |
| 2 | Multiple patches produce a deterministic result. |
| 3 | A later patch can target content created by an earlier patch. |
| 4 | An invalid selector leaves the original document unchanged. |
| 5 | A missing target is rejected. |
| 6 | Malformed patch data is rejected. |
| 7 | Failure of one patch rejects the entire collection. |
| 8 | Scripts, styles, and unrelated content stay intact. |
| 9 | Parsing does not execute application scripts. |
| 10 | Temporary runtime DOM state is not persisted as source. |
| 11 | A committed patch survives closing and reopening. |
| 12 | A committed patch survives restart and reopening from disk. |
| 13 | The canonical document and committed conversation stay consistent. |
| 14 | A runtime patch failure leaves the previous cache entry valid. |
| 15 | Stale and missing acknowledgments cannot commit a patch. |
| 16 | Runtime-only targets are rejected safely, with any fallback bounded. |
| 17 | Complete HTML updates still work. |

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Developer | Node with jsdom (scratch, outside the repo), run on the extracted `applyPatchSet`, `canonicalPatched`, `patchWindow`, `patchAck`, `patchRollback` and `commitCache` from `VibeOS/shell.html`. Canonical step: valid patch keeps doctype, style, script and unrelated content; multiple and sequential patches apply; class selector, missing target, duplicate ids, script payload, malformed and empty set are rejected; a script in the parsed text is not run. Transaction: before ack nothing changes; a stale rid is ignored; ok ack commits doc, history and cache; runtime failure and timeout commit nothing and remount the previous doc; canonical rejection sends no runtime message. Live-DOM `applyPatchSet` applies and rejects as specified. | All pass after one scratch-test expectation fix (the rollback pops the user message) | e0b6873 |
| Developer | `xcodebuild test ... -only-testing:VibeOSTests/ApplicationCacheTests` (existing WebKit harness, loads the production shell). | `TEST SUCCEEDED`; 9 of 9 passed | e0b6873 |
| Developer | Not run: the 17 Acceptance scenarios and the full suite; they belong to Tester. The running app is not observed. Limit observed: a runtime failure can leave the partial patch visible for an instant before the remount. | — | — |

| Tester | Commands: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO -only-testing:VibeOSTests/CanonicalPatchTests`. First run: 16 of 17 pass. The failing one, scenario 10, was a test-assertion error: the app's own boot script contains the word `runtime`. The assertion now checks the rendered element text `>runtime</div>`. Re-run: 17 of 17 pass. | 17 of 17 pass at a81522c | a81522c |
| Tester | Scenario to test (`VibeOSTests/CanonicalPatchTests.swift`): 1 `testValidPatchUpdatesCanonicalSource`; 2 `testMultiplePatchesAreDeterministic`; 3 `testLaterPatchTargetsContentFromEarlierPatch`; 4 `testInvalidSelectorIsRejected`; 5 `testMissingTargetIsRejected`; 6 `testMalformedPatchDataIsRejected`; 7 `testFailureOfOnePatchRejectsWholeCollection`; 8 `testScriptsStylesAndUnrelatedContentStayIntact`; 9 `testScriptPayloadIsRejected`; 10 `testRuntimeCreatedElementIsNotPersisted`; 11 `testCommittedPatchSurvivesCloseAndReopen`; 12 `testCommittedPatchSurvivesRestart`; 13 `testCanonicalDocumentAndHistoryStayConsistent`; 14 `testRuntimeFailureLeavesPreviousCacheEntryValid`; 15 `testStaleAndMissingAcknowledgmentsCannotCommit`; 16 `testRuntimeOnlyTargetIsRejectedWithoutRequest`; 17 `testCompleteHTMLUpdateStillWorks`. | Mapping, one test per scenario | a81522c |
| Tester | Baseline: the same tests against `5adb3df` (the commit before the transaction change `e0b6873`), temporary worktree, removed. | 15 of 17 fail. Failure signature: a rejected answer commits (saves 2, expected 1); the saved source keeps `old` (scenario 1); the history's last assistant entry is the raw `<vibe-patch>` text (13); reopen times out (11, 12). Scenarios 8 and 17 pass on the baseline. | 5adb3df |
| Tester | Full suite: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` at a81522c. | `TEST SUCCEEDED`; 66 of 66 (49 earlier plus 17 new). | a81522c |
| Tester | Deterministic model and no credentials: the answers are scripted (`Outcome.raw`) or the deterministic document of `FakeModel`. The new files contain no reference to `AnthropicClient`, `VIBEOS_API_KEY`, `ANTHROPIC` or a network URL (`grep`). | Verified by grep; by construction, the tests use no live model. | a81522c |
| Tester | Guard-only scenarios: 8 and 17 pass on the baseline, so they guard behavior that the change must keep. Scenario 9 is a guard only: "parsing does not execute scripts" is not observable from outside the shell; the test checks only that a `<script>` payload is rejected. Scenario 15 relies on WebKit delivering the capture listener before the shell's listener, to stop the patch message in the app frame. | Recorded as Finding round 2. | a81522c |


| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 1 | Info | Architecture & Specification | Architect | The current patch path commits the unchanged `w.doc` with the raw patch text in history (`shell.html`, the `done` handler: `save`/`commitCache` after `postMessage`). Reopening a patched app therefore loses the patch. This Change fixes it through the transaction in the ADR. | — |
| 1 | — | Architecture & Specification | Architect | Open for Project Manager: selector scope. The model prompt says "CSS selector" (`SystemPrompt.swift` line 42), but the ADR accepts only `#identifier`. Option (a), recommended: keep the prompt and reject other selectors as a whole set. Option (b): change the prompt to `#id`, which changes the generation protocol text, excluded by the Intent. | — |
| 1 | — | Architecture & Specification | Architect | Open for Project Manager and User: history grows by one full document per accepted patch. The existing repair and full-update paths already add full documents, so this is not new in kind. History compaction is out of scope. | — |
| 1 | — | Architecture & Specification | Architect | Limit: a non-full canonical document becomes a full document on its first accepted patch (normalization), and the runtime shows the same tree. | — |
| 1 | — | Integration & Closure | Project Manager | Decision on both open round 1 points: option (a) stays (prompt unchanged, other selectors rejected), and history growth is accepted. Both are documented limits in the README and changelog. A follow-up needs an explicit User request. | b25713e |
| 2 | Info | Acceptance Testing | Tester | Guard-only scenarios at a81522c: 8 (scripts, styles, unrelated content stay intact) and 17 (complete HTML update) pass on the pre-change baseline, so they protect behavior the change must keep. 9 (script payload rejected) is a guard only, since "no execution during parsing" is not observable from outside the shell. 15 depends on WebKit running the capture-phase listener in the app frame first; if that order changes, the test fails rather than passes. Not tested: the partial patch visible for an instant before a runtime-failure remount (the Developer's recorded limit). | a81522c |
| 3 | Info | User Validation | Quality | Decision recorded by Tester for Quality, from the User's run at f9af01e: the green Notepad was not saved because the window was closed while the create answer was still generating. The done handler returns at its window guard, so nothing is committed or logged. The guard is in the pre-change baseline `5adb3df`, so it predates this Change; commitCache does not refuse a normal create. (1) User Validation of canonical patches stays open until the User repeats the steps with the window kept open. (2) The closed-during-generation commit is a separate Change, to be decided by PM and Architect: commit by job id independent of the window, or keep the rule. | f9af01e |
| 4 | Info | User Validation | Quality | Reproduced baseline behavior (Quality, 27 Dec 2026): in the production shell, driven in a WKWebView through the Run dialog with a fake model, a create whose window is closed while the answer is still generating commits nothing; with the window kept open the same create commits and the cache file is written. The gate is the done handler's window check (`if (!w) return`). It predates this Change (baseline `5adb3df`). The reproduction is recorded as the expected failure `testCloseWhileGeneratingLosesTheFinishedApp` in `VibeOSTests/AppRemoteTests.swift`, merged to development as PR #19 (`7d3e87c`). Project Manager decision: this behavior stays out of the canonical patch and atomic persistence Changes; no separate implementation is authorized, and a change to it needs explicit product intent. User Validation stays open: the User repeats the steps with the window kept open until generation and patch complete, then verifies reopen and restart. | 7d3e87c |
| 5 | Info | User Validation | Quality | Checked per the User's instruction as relayed by Project Manager ("Test with a real model and take the API key from the .env file. If the test is green, merge."). Evidence is Project Manager's automated run on the branch merged with development `7d3e87c`: a scratch XCTest, not committed, with the production `shell.html`, the real `AnthropicClient` using the `.env` settings, and real `Persistence` in a temporary directory; 1 test, 0 failures. A Notepad was created; the change was answered with a `vibe-patch` on `#R4`, acknowledged and committed; the saved document changed; reopen and restart mounted the same document with 0 new requests. Full suite on the merged head: 72 of 72. This check rests on that automated run. The packaged app window was not driven, and the User did not run the four steps by hand. The closed-during-generation behavior stays out of scope (rounds 3 and 4). | 35b7262 |

| 6 | Info | Integration & Closure | Project Manager | On the User's instruction to test all three changes intensively with the real model and fix until 10/10, Project Manager hardened the shell directly (no Crew handoffs). Found and fixed, among others: a patch plus a full document saved the patch and dropped the document; a restart could save one app's answer under another name; a closed window lost a finished app; full updates lost typed text. Two independent adversarial reviews (cache lifecycle, patches) ran until both gave 10/10. Decisions that supersede earlier rows are in the ADR. Verification: full suite 85 of 85; live runs of the built app with the real model (Notepad and a joke app: create, patch, full update, reopen, restart) through a scratch driver that is not committed. | — |

### History rewrite and SHA map

Before the first push, Project Manager removed Copilot co-author trailers from the unpublished history of this branch (`AGENTS.md`: never add them). Trees, authors, dates and subjects are unchanged; for `e0b6873`, `a81522c` and `5e2901e` the old and the new tree are identical (checked with `git diff`). Commit references above that name an old SHA map to the new one:

| Old | New | Subject |
|---|---|---|
| `d6a1dc9` | `660c3b8` | Architecture and specification Records |
| `5c0e419` | `d92907e` | Architecture check |
| `b8920aa` | `7c2ab33` | Infrastructure Impact Records |
| `5adb3df` | `b6b7578` | Infrastructure check (the pre-change baseline named in Verification and Findings) |
| `e0b6873` | `e995e31` | Implementation (`VibeOS/shell.html`) |
| `8bf55fc` | `2c52884` | Implementation check |
| `aebc654` | `7e2f402` | User documentation |
| `6ea1802` | `924db56` | User Documentation check |
| `a81522c` | `cde49ce` | Regression tests |
| `f9af01e` | `d8a7c89` | Acceptance Testing check |
| `5e2901e` | `1565e69` | Findings round 4 |
| `0c62c97` | `35b7262` | Merge of `development` (`7d3e87c`) |
