# Change Contract: Application cache consistency

**Status:** closed (effective on integration of PR #18)<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager until integration<br>
**Current blocker:** Required PR CI until integration<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Branch:** `fix/application-cache-consistency`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 23:30 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ 917f62d: harness `VibeOSTests/ApplicationCacheTests.swift`; viability passes; eight outcomes pass (9 of 9 tests); full suite 49 of 49 at 917f62d; baseline `cd28f81` fails six of eight. Finding round 5 asks Quality to confirm the outcome mapping. Branch does not contain main 1d1453f (not run). |
| 2026-12-26 | User | Project Manager | Approved the shared cache snapshot design and autonomous execution. |
| 2026-12-26 | Project Manager | Architect@Crew1 | The User checked Intent & Release at `e41cfe0`; assess impact and hand off the scoped Change through the crew. |
| 2026-12-26 20:12 +0100 | Architect@Crew1 | Quality@Crew1 | Architecture & Specification done @ 9b6bc80. Please check the Oracle. Open for Project Manager: JavaScript regression harness (Findings round 1). |
| 2026-12-26 20:20 +0100 | Quality@Crew1 | Admin@Crew1 | Architecture & Specification checked @ aaa01c9. The Records match `shell.html` (create save at the `mode === "create"` completion, repair `save` without memory update, `preDone` and `start()` sharing history, `preJobFor` join), `Host.swift` savecache/delcache and `Persistence.swift` lines. Strict build exit 0 on the commit. Impact script exits 3 as recorded. Start Infrastructure Impact; the JavaScript harness is for Admin to assess after Project Manager's decision. |
| 2026-12-26 20:35 +0100 | Admin@Crew1 | Quality@Crew1 | Infrastructure Impact done @ 5a38471. No project, scheme or CI change is made now. CI needs one added step only if the Node option (a) is chosen; XCTest option (b) is constrained by the unhosted test target (see Infrastructure & Tooling). Recommendation: option (a), for the PM decision. The impact command was run through uv: exit 3, "Needs data not available", as recorded. Please check the Infrastructure Impact Goal. |
| 2026-12-26 21:20 +0100 | Admin@Crew1 | Architect@Crew1 | Infrastructure Impact done @ f1dbc6f. Corrected Impact command (uv, exit 3, verified) and the harness decision (PM: unhosted XCTest, `WKWebView`, `#filePath`, no CI change; Node is the fallback). Please apply the ADR row (XCTest harness replaces the JavaScript harness row) and the DDR commitCache(app, doc, history, v) validation, reopen Architecture & Specification as needed, and hand back to Quality. Admin does not write the spec. |
| 2026-12-26 21:30 +0100 | Architect@Crew1 | Quality@Crew1 | ADR and DDR corrections applied; Architecture & Specification done @ 3c24798. Please check the Oracle: uv Impact command, XCTest harness ADR row, commitCache(app, doc, history, v) validation, and Infrastructure rows without option letters. |
| 2026-12-26 21:40 +0100 | Quality@Crew1 | Architect@Crew1 | Architecture & Specification reopened: one gap in Records > Impact. The paragraph states the uv command and exit 3 but does not say that `ROOT_VIBEOS` is a placeholder argument, not a Need ID, as agreed with Admin. Please add that sentence in your committed write, then hand back to Quality. The other corrections were checked and match the request. |
| 2026-12-26 21:50 +0100 | Quality@Crew1 | Developer@Crew1 | Architecture & Specification checked @ f12d7a5. The placeholder sentence is in Impact; the uv command exits 3; strict build exit 0. Start Implementation of the cache commit and snapshot scope. |
| 2026-12-26 22:00 +0100 | Quality@Crew1 | Technical Writer@Crew1 | Implementation checked @ 7c7d2fc: `commitCache` is the only writer, `preDone` and `start()` copy history, truncated and failed paths commit nothing; no Swift change. Start User Documentation for the cache behaviour and persistence limits. |
| 2026-12-26 22:10 +0100 | Quality@Crew1 | Technical Writer@Crew1 | User Documentation reopened: the CHANGELOG bullet was added to the published `## [1.0.1] - 2026-12-26` section. Published v1.0.1 notes must not change. Move the bullet into a new `## [Unreleased]` section above `## [1.0.1]` (with `### Changed`), and keep the rest. The README change is correct. |
| 2026-12-26 22:20 +0100 | Quality@Crew1 | Tester@Crew1 | User Documentation checked @ 9ffc71f: the cache bullet is under `## [Unreleased]`; the `[1.0.1]` section is identical to 1d1453f; strict build exit 0. Start Acceptance Testing: the XCTest harness and the eight scenarios. |
| 2026-12-26 22:40 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing checked @ 917f62d: 9 of 9 cache tests (viability plus eight scenarios mapped to the Intent outcomes), baseline 6 of 8 fail as expected, full suite 49 of 49. Comment label nit: the prefetch-join test is commented as Outcome 2, which is outcome 6. Start User Validation. |
| 2026-12-26 22:50 +0100 | Quality@Crew1 | Project Manager | User Validation accepted by User @ a4d287c (built from the crew worktree). Integration & Closure is next. |
| 2026-12-26 21:50 +0100 | Architect@Crew1 | Quality@Crew1 | Placeholder sentence added to Records > Impact; Architecture & Specification done @ f12d7a5. Please check the Oracle. |
| 2026-12-26 20:45 +0100 | Quality@Crew1 | Architect@Crew1 | Infrastructure Impact received, not accepted yet. The uv impact command verified: `uv run python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py NO_NEED_REPORTED ...` exits 3 with "Needs data not available". Gaps for the Architect: (1) the Impact record still shows the bare `.venv/bin/python` placeholder; (2) the ADR still says `commitCache(app, doc, history)` and the JavaScript-harness row still recommends Node; (3) the DDR has no validation rules and no explicit `v` parameter; (4) the Node-versus-XCTest labels in the Infrastructure record do not match PM's decision (option (a): unhosted XCTest loading the production `shell.html` through `#filePath`). Please apply the corrections as committed Records and hand back to Quality. |
| 2026-12-26 22:10 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ 7c7d2fc. `commitCache(app, doc, history, v)` is the only writer; foreground create, full update, patch save and repair call it; `preDone` and `start()` copy history. Node check passes. Please check the Implementation Goal. |
| 2026-12-26 22:30 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ 98d2f68. README "Apps that stay" describes the latest complete version and that a failed or cut-off answer leaves it unchanged. CHANGELOG [Unreleased] Changed entry covers reopen behavior, the history copy, the no-reply limit (no disk-write confirmation) and the unchanged cache format. Strict docs build exit 0. Please check the User Documentation Goal; Acceptance Testing (Tester) follows. |
| 2026-12-26 22:50 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ 9ffc71f (reopened by 43578aa). The cache entry moved from published `## [1.0.1]` into a new `## [Unreleased]` above it, with `### Changed`; the `[1.0.1]` section is identical to the published text (checked against `1d1453f`). README unchanged. Strict docs build exit 0. Branch note for Admin/PM: this branch does not contain `1d1453f`; syncing with main is their decision. Please check the User Documentation Goal. |
| 2026-12-26 | Project Manager | — | Quality confirmed Infrastructure Impact; the Project Manager re-ran all 49 tests on the sanitized PR head `9976032`. Close on protected squash integration of PR #18 and release the reservations. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | release after integration |
| `development` | Project Manager | acquire for integration; release afterward |

## Intent

**User story:** Reopen a generated app at its latest committed state without another model request.<br>
**Scope:** Use one validated cache commit for foreground generation, prefetch, full-document updates, repairs, and the existing patch-history save. Use independent conversation snapshots at commit and open. For patches, retain the last canonical document; do not serialize the patched DOM. Do not change the cache schema, version, or Swift bridge, or add a persistence acknowledgment protocol. An in-memory commit does not confirm disk persistence.<br>
**Observable outcome:** Regression tests show cache reuse after generation, full updates, repairs, prefetch, and restart; joining an in-flight prefetch does not duplicate requests; active history edits are isolated; and failed or truncated responses preserve valid snapshots.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Intent & Release | Project Manager | User checks the recorded scope, outcomes, branch, and mode. | User | checked @ e41cfe04b0c8a8c2b414d515078c0b92a580e694 |
| Architecture & Specification | Architect | Impact analysis records each affected Need and artifact; the cache snapshot and failure boundaries are specified. | Quality | checked @ 6e8f34f |
| Infrastructure Impact | Admin | Existing Swift protocol, test infrastructure, on-disk format, and CI impacts are assessed. | Quality | checked @ 6673cc9 |
| Implementation | Developer | One cache commit and independent snapshots cover the settled scope. | Quality | checked @ df1aa65 |
| User Documentation | Technical Writer | The English changelog and affected documentation reflect cache behavior and persistence limitations. | Quality | checked @ efb60a3 |
| Acceptance Testing | Tester | The eight requested scenarios and full test suite pass without live credentials. | Quality | checked @ dac6dc3 |
| User Validation | Quality | Presents verified behavior from Crew1 and requests acceptance. | User | checked @ afea271 |
| Integration & Closure | Project Manager | The PR `fix: ensure consistent application cache commits` records cause, implementation, test results, compatibility, and limits; the checked Change is integrated and locks released. | — | done @ 9976032 (effective on integration and resource release) |

## Records

### Impact

Impact query: no start IDs, so no traversal. Command:
`uv run --project . python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py ROOT_VIBEOS --direction both --depth 2 --no-build` (run with uv; exit 3, "Needs data not available"). `ROOT_VIBEOS` is a placeholder start ID that the script accepts as an argument; it is not a Need ID, and the ontology holds no Need, so the command reports exit 3 instead of a traversal.
The ontology holds 0 Need instances. The strict build (`-W --keep-going`) exits 0 and writes 0 per-ID Need files, so the script exits 3. No Need ID was reported. The artifacts below were identified directly from `VibeOS/shell.html`; they are not impact-tool evidence.

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| `VibeOS/shell.html` | In scope | Foreground writes currently bypass memory, and cache hits share mutable history. | `3b7611d` |
| Swift cache bridge and store | Preserve interface | Use the established payload and disk format; no acknowledgment or atomic persistence change. | `3b7611d` |
| Patch completion | Retain legacy persistence scope | Record patch history with the unchanged canonical document; do not persist the live patched DOM. | `3b7611d` |
| `VibeOS/Host.swift` (`savecache`, `loadcache`, `delcache`, lines 203–208) | No change | Pass-through to `store`; the payload and the `v` field are unchanged. | — |
| `VibeOS/Persistence.swift` (`saveCache` line 39, `deleteCache` line 44, `loadCacheJSON` line 47) | No change | Disk format and file location unchanged; `loadCacheJSON` returns the saved entries on restart. | — |
| `VibeOSTests/PersistenceTests.swift` | No change | Existing XCTest cases cover the Swift store only; no shell JavaScript is run by XCTest. | — |
| Regression harness for `shell.html` | Decided, see ADR | Unhosted XCTest with `WKWebView` (Project Manager, Findings round 2). No JavaScript harness exists in the repo today. | — |

### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|
| One function, `commitCache(app, doc, history, v)` in `shell.html`, is the only writer of the cache. It validates its inputs (DDR), sets `state.cache[app]` and posts `savecache` with the same `doc`, `history` and `v`. `v` is always `CACHE_V`; callers pass `CACHE_V` unchanged. Every writer calls it: foreground create, prefetch completion, full update, repair. | Memory and disk are written from the same values in one place, so they cannot diverge. | — |
| Commit and open each copy the history. The copy is a JSON round trip of the `[{role, content}]` array; it holds only strings, so the copy is exact. The cache keeps its own copy; each window keeps another. | Active history edits never change the cache. | — |
| Patches: the commit uses `w.doc`, the last canonical document, and the history with the raw patch text, as today. The live DOM is never serialized. | Keeps the existing patch-history save and the Intent's limit. | — |
| Test harness: an unhosted XCTest in `VibeOSTests` drives `WKWebView` with the production `shell.html`, resolved through `#filePath`, with a deterministic fake bridge and model, and a temporary real Swift `Persistence` store (`VIBEOS_DATA_DIR` hook) for the restart case. It is decided by Project Manager (Findings round 2). No UI Automation, no npm dependency, no `TEST_HOST`, existing scheme. Viability is not yet verified (headless `macos-latest`). | Replaces the earlier JavaScript harness row. | — |
| No change to `CACHE_V`, the disk schema, the `savecache`/`loadcache` payload, or the Swift bridge. No persistence acknowledgment. | Intent scope. An in-memory commit does not confirm disk persistence; the Swift side returns no result. | — |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| Foreground create completion (`done`, `mode === "create"`, full document) calls `commitCache` instead of `save(w)` alone. | Today it writes disk but not memory, so the same session regenerates the app on reopen. | — |
| Full update and repair completion call `commitCache`, which replaces the memory entry. | Today the disk gets the new document but memory keeps the old entry, so a reopen in the same session shows stale content. | — |
| `preDone` stores a copy of `job.history` in the cache and gives the window its own copy. | Today both share one array, so edits to the open window change the cache. | — |
| `start()` cache hit sets `w.history` to a copy of `hit.history`. | Same reason as above; the joined prefetch path (`preJobFor`) keeps its existing behavior. | — |
| Truncated or failed responses (`trunc`, `fail`, `repairDone` with no usable document, `preDone` failure) call no commit. The window copy is the only history changed (the existing pop of the last user message). | The cache keeps the last valid snapshot. | — |
| Prefetch join stays as is: `preJobFor` finds the job, so no second request. | Already the rule (`start()`); the Oracle checks it. | — |
| `commitCache(app, doc, history, v)` validates before any write. `app`: non-empty string, at most 60 characters. `doc`: passes `isDoc`. `history`: an array of `{role, content}` with `role` either `user` or `assistant` and `content` a string. `v`: equal to `CACHE_V`. Invalid input writes neither `state.cache` nor `savecache`, and the failure is logged to the console. | The disk and memory entry only ever hold data the loader accepts; the explicit `v` ties each write to the schema version. | — |

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `.github/workflows/ci.yml` | No change | The decided harness is an XCTest in `VibeOSTests`, which the existing `xcodebuild test -scheme VibeOS` step runs. No new step is needed. The Node fallback would need one added step (`node --test`), and would be a separate Admin change. | — |
| `VibeOS.xcodeproj` (`project.pbxproj`) | No change | The synchronized `VibeOSTests` group picks up test files without manual registration. | — |
| `VibeOS.xcodeproj/xcshareddata/xcschemes/VibeOS.xcscheme` | No change | `VibeOSTests` is a testable (`skipped = "NO"`), so new XCTest cases run in the existing `test` action. | — |
| `VibeOSTests` unit-test target (no `TEST_HOST`, no `BUNDLE_LOADER`) | Constraint on the XCTest harness | The unit-test bundle is not hosted, so `Bundle.main` is the test runner. The shell is loaded in `VibeOS/Host.swift:144` through `Bundle.main.url(forResource: "shell", …)`, which returns nil there. The harness resolves `shell.html` through `#filePath`, not the bundle. | — |
| `package.json` / npm | No change | None exists. The decided XCTest harness needs no npm manifest. | — |
| `.gitignore` | No change | A `tests/` directory and the Node test files are not ignored. `docs/_build/` is already ignored. | — |
| Persistence hook `VIBEOS_DATA_DIR` (`VibeOS/Persistence.swift:14`) | No change | Gives a temporary real Swift store for a restart test in either option. | — |
| Docs (`docs/conf.py`, strict Sphinx build) | No change | The build reads `docs/` only; this Change adds no `docs/` source except the Contract. | — |
| Impact tool invocation (Records > Impact) | Corrected invocation; outcome recorded | The Impact record originally showed `.venv/bin/python` with a placeholder. The invocation actually run, with `uv`, is `uv run --project . python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py ROOT_VIBEOS --direction both --depth 2 --no-build`: exit 3, "Needs data not available at …/docs/_build/html/needs_id" (0 Needs). `uv run python … --help` exits 0. No Need ID exists, so no per-ID query is due. | — |
**Harness decision and Admin assessment:**
- **Decided (PM):** an unhosted XCTest in `VibeOSTests` that drives `WKWebView` with the production `shell.html`, loaded from a repo-relative path resolved via `#filePath`. It fails with an explicit path error if the file is missing. No `TEST_HOST`, no new dependency, no UI Automation, existing scheme. Its first test is the viability check: the shell loads and delivers the fake bridge message under `xcodebuild test`, and the behavioral assertion fails for the baseline reason, not for resource lookup or WebKit.
- **Fallback (only after an observed WebKit or CI blocker, reported to the PM first):** Node `node --test` with a DOM stub and a real Swift Persistence round trip. This adds one CI step, and would be an Admin change.
- **Not verified in this environment:** that `WKWebView` runs JavaScript and delivers bridge messages in an unhosted run, including on the headless `macos-latest` runner. The viability test is the check.

### Verification

Before the first push, the Project Manager removed 13 prohibited attribution
trailers from unpublished commits. The rewrite preserved every tree, author,
committer, ordered parent relationship, and all other message content. Earlier
handover and verification records retain their original IDs. The corresponding
publication commits for the main evidence are:
`f1dbc6f` → `6673cc9` (infrastructure), `f12d7a5` → `6e8f34f` (specification),
`cd28f81` → `6886d75` (baseline), `7c7d2fc` → `df1aa65` (implementation),
`9ffc71f` → `efb60a3` (documentation), `917f62d` → `dac6dc3` (tests),
`a4d287c` → `afea271` (User validation), and `97c285c` → `f685e13` (handoff).

Integration: PR #18 targets `development` and requires the existing `test`
check. The Project Manager recorded local statistics in the ignored
`.syspilot/stats/application-cache-consistency-stat.md` file. The follow-up
canonical patch Change starts only after merge and crew release.

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Developer | Node check (read-only): `shell.html` parses; `commitCache` extracted from the file. A valid commit writes `state.cache` and one `savecache` with the same values; a caller's later edit to its history does not reach the cache; wrong `v`, non-`isDoc` doc, bad role, empty app and app over 60 characters are refused with no write. `save(` no longer appears in `shell.html`. | Pass by code run; the Swift suite is not affected (no Swift file changed) | 7c7d2fc |
| Developer | Not run: the XCTest harness and the eight Oracle scenarios; they belong to Acceptance Testing (Tester). The running app is not observed. | — | — |
| Tester | Viability: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' -only-testing:VibeOSTests/ApplicationCacheTests/testShellLoadsAndDeliversBridgeMessages`. Production `shell.html` loads unhosted; `loadcache` and `loadprefs` bridge messages arrive. | Passed | 917f62d |
| Tester | Eight scenarios, `-only-testing:VibeOSTests/ApplicationCacheTests`. The Contract names no numbered list; the eight are the Intent's observable outcomes, in order: (1) generation reuse on reopen; (2) full update reuse; (3) repair reuse; (4) prefetch reuse; (5) restart from disk; (6) joining an in-flight prefetch gives one request; (7) edits in an open window do not change the cached history (a truncated edit, then reopen, next request has 5 messages and no truncated edit); (8) failed and truncated answers keep the last valid snapshot, on screen and on disk. | 9 of 9 tests passed, including viability (`Executed 9 tests, with 0 failures`). | 917f62d |
| Tester | Baseline comparison: the same nine tests against the parent of `7c7d2fc` (`cd28f81`, pre-change `shell.html`), in a temporary worktree (removed). | Six fail, as the Intent predicts: (1) reopen regenerates (`Notepad shows v1` times out); (2), (7), (8) update never reaches memory (`shows v2` times out); (3) repair (`Calculator shows v2` times out); (5) restart shows the old version. Outcomes (4) and (6) pass on the baseline, so they guard against regression only. | cd28f81 |
| Tester | Full suite: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'` at 917f62d. The branch does not contain `main` 1d1453f (not run). | `TEST SUCCEEDED`; `Executed 49 tests, with 0 failures`. | 917f62d |
| Tester | Walkthrough by code reading (not run as a shell): the `commitCache` validation (`shell.html`, `commitCache`) is exercised by the scenarios only through valid input. Invalid input cases are not covered by the eight scenarios. | Not tested by the harness; the Developer's Node check (7c7d2fc) covers them. | 917f62d |
| Project Manager | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` on the sanitized publication tree. | 49 tests, zero failures, including the nine cache tests. | `9976032` |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 1 | Info | Architecture & Specification | Architect | Gaps found in `shell.html`: foreground create and full update/repair write disk without updating memory; cache hits and prefetch completion share the history array with the open window. Specified in ADR and DDR. | — |
| 1 | — | Architecture & Specification | Architect | Superseded by round 2 (Project Manager's decision): the regression harness is an unhosted XCTest with `WKWebView`, not a JavaScript harness. The earlier Node recommendation is withdrawn. | — |
| 2 | Info | Infrastructure Impact | Project Manager | Decision: unhosted XCTest in `VibeOSTests` with `WKWebView`, the production `shell.html` loaded via `#filePath`, failing with an explicit path error if missing; no `TEST_HOST`, no dependency, no UI Automation, existing scheme. Node is the fallback only after an observed WebKit or CI blocker. The Architect's ADR and DDR updates follow this decision (Architecture & Specification, handed back to the Architect). | — |
| 3 | — | Architecture & Specification | Quality | Round 3 check of 3c24798: the uv command matches the verified run (exit 3). Gap: the Impact paragraph lacks the sentence that ROOT_VIBEOS is a placeholder argument, not a Need ID. ADR (XCTest harness, commitCache signature), DDR validation rules and Infrastructure labels match the decision; Node is named as fallback only. Goal reopened until the sentence is added. | — |
| 4 | — | Architecture & Specification | Quality | Checked @ f12d7a5: the placeholder sentence is present and the uv command exits 3. Round 3 closed. | — |
| 5 | Info | Acceptance Testing | Tester | Harness note for Quality: the baseline comparison (`cd28f81`) fails six of eight outcomes, as the Intent predicts. Outcomes (4) prefetch reuse and (6) joining an in-flight prefetch pass on the baseline too, because `preJobFor` and prefetch commits already worked. They guard against regression but do not prove this Change. The eight outcomes are derived from the Intent's Observable outcome (the Contract lists no numbered scenarios); Quality should confirm that mapping. | 917f62d |
