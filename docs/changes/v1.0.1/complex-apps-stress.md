# Change Contract: Really complex apps: remove the size limits and find where VibeOS stops

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none (closed)<br>
**Current blocker:** none<br>
**Created:** 2026-12-24<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/complex-apps-stress`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-24 17:45 +0100 | Project Manager | User | Intent & Release recorded from the User's request and the form answers. Please release the Contract. |
| 2026-12-24 18:10 +0100 | User | Project Manager | Did not release. The User wants no line limit and no 3500-token limit, and names real targets: a 3D game and automotive requirements management with traceability (User input, translated from German: "I do not want the line limit any more, and 3500 tokens do not seem appropriate to me either"). Test with XCUITest only (User input: "playwright=XCUITest only"). |
| 2026-12-24 18:30 +0100 | Project Manager | User | Intent rewritten for these targets. Please release the Contract. |
| 2026-12-24 18:45 +0100 | User | Project Manager | Released Intent & Release at `0ac691c` (User input: "release"). Intent unchanged since. |
| 2026-12-25 22:45 +0100 | Project Manager | User | Rounds 0 to 7 recorded. Please validate (User Validation): read the round tables and Findings, and let the Project Manager run the screenshot run (`scripts/stress-complex-apps.sh`), which needs you to answer the macOS automation dialog. Open decisions for you are in Findings. |
| 2026-12-26 11:45 +0100 | User | Project Manager | Answered the four decisions (see Intent and Findings) and ordered: close all pull requests, bring everything to `development`, delete all branches except `main` and `development` (User input, translated from German: "now close all pull requests and bring everything to development"). Contract closed. |

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | released |
| `development` | Project Manager | not held |

## Intent

**User story:** The maintainer wants VibeOS to make really complex apps, not toys. Two examples: a 3D game, and requirements management software for the automotive domain with complete traceability (requirements, typed links, trace matrix, suspect links after a change, baselines, coverage, export). Today three limits stop such apps before the model can show what it can do: the prompt says "Be compact: under 180 lines", the shell asks for at most 3500 output tokens (an answer cut at the limit shows "The app was too big"), and the client caps every request at 8192 tokens. The maintainer wants these limits removed and VibeOS improved, step by step, until such apps work well, and wants the point where it still stops named.<br>
**Scope:** Included:
1. The three limits above: the prompt line limit, the 3500-token request limit in `shell.html`, the 8192-token cap in `AnthropicClient.swift`.
2. A repeatable stress harness in the repository, XCUITest only (the real WKWebView, as the screenshot scheme does). For each app it opens the app in VibeOS, runs fixed behavior checks, and writes one result row (truncated or not, JavaScript errors, checks passed, tokens, seconds).
3. Ten complex apps (requests and checks live in the harness): (1) Requirements management for automotive with traceability, (2) Test management with coverage that links to the requirements of app 1 through `vibe.fs`, (3) 3D action game with a third-person robot character (WebGL), (4) 3D voxel world builder, (5) Spreadsheet with formulas and charts, (6) Multi-file code editor with syntax highlighting, (7) Chess with an engine, (8) Terminal with virtual file system and scripting, (9) Music tracker (`vibe.music` only, no own audio code), (10) Gantt project planner with dependencies and critical path.
4. Rounds. Round 0 measures the current VibeOS as baseline. Each later round changes VibeOS where the measurements show a cause, then measures again. One round is one commit with before and after rows. Candidate levers, each to be confirmed or dropped by measurement: higher or removed output caps with a visible progress display; continuing an answer that was cut at the limit; changes to an existing app by search-and-replace edits instead of the full document; sending JavaScript errors of the running app back to the model for a repair with a retry limit; sandbox permissions that 3D games need (for example pointer lock); a `vibe` API for file import (needed for ReqIF and CSV); vetted libraries bundled with the app (for example a 3D library) if measurement shows the model cannot do without them; persistence of large data; prompt guidance for large apps (local logic, structure, tests of its own); model choice for creating complex apps.
5. A final check of the improved VibeOS in the real app (XCUITest) for all ten apps.
6. README and CHANGELOG notes for changed behavior.

Excluded: new built-in apps; shipping generated apps as files in the repository; network access for generated apps; a release or a version change; the visual quality of the apps beyond "usable" (judged by the User at User Validation).<br>
**Observable outcome:** A results table (Verification record) shows round 0 and every later round for all ten apps. After the last round the Contract names, per app, either "passes its checks" or the limit that stops it (for example model capability, missing `vibe` API, WebKit limit). The three limits above are gone. Unit tests stay green. The harness runs with one command from the crew worktree.

**Decisions from the User (2026-12-24):**
- Operation Mode autonomous (User input: "mode=autonomous").
- The tests are meant to use the app default model, Haiku (User input: "model=Haiku (app default)"). Rounds 0 to 3 ran with `claude-sonnet-5-5` by mistake of the Project Manager (the `.env` setting overrides the default); later runs set `VIBEOS_MODEL=claude-haiku-5-5` explicitly. The stronger model is used where the shell already uses it (changes to an existing app, repairs) and, if a round shows it is needed for creation, only after the Project Manager records the measurement.
- Test with XCUITest only (User input: "playwright=XCUITest only").
- The line limit and the 3500-token limit go away (User input, translated from German: "I do not want the line limit any more, and 3500 tokens do not seem appropriate to me either").
- Think in really complex apps; the examples are a 3D game and automotive requirements management with traceability (User input, translated from German: "I want to be able to play, for example, Android in 3D, or complex requirements management software in the automotive area that ensures complex traceability").
- The Contract is released (User input, translated from German: "release. Rewrite my user input in English. Everything in the repository must be in English"). All User quotes in the repository are English; German ones are translated.

**Open points (the Project Manager decides unless the User objects):**
- "Android in 3D" is read as a 3D game with a third-person robot character. The word "Android" is a product name, and the prompt says not to name real products, so the app request says "robot". The User can correct this reading.
- Stop rule: stop when two successive rounds give no more passing checks, or after six rounds, whichever comes first.
- Bundled libraries (lever in item 4) are a larger decision (size, licence, update). The Project Manager asks the User before adding one.
- XCUITest costs about two minutes per app. The harness runs one app per test so that a failed app does not hide the others.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ 0ac691c |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | n/a (no Need or specification artifact in the repository covers the shell, the client, or the stress tools; the design decisions are recorded in the round texts of this Contract) |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | done (see Infrastructure & Tooling; the Project Manager did this Goal, no separate Admin session) |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | done (rounds 1 to 7; the Project Manager did this Goal, no separate Developer session) |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | done (README and CHANGELOG; no docs build is affected by these files; written by the Project Manager) |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | done with limits (unit suite 40/0; ten apps measured on smoke and monkey level in seven rounds; deep feature checks and the final screenshot run are open, see Verification) |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | done (the User answered the four open decisions and ordered the merge on 2026-12-26; the final screenshot run was not made and is not required by the User) |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done (squash-integrated through PR #14; statistics not run: n/a, the Release start gate the script needs does not exist for this Contract; Crew1 released) |

## Records

### Impact

Impact query: not run yet

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|

### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `scripts/stress-complex-apps.sh`, `VibeOSUITests/ComplexAppStressTests.swift`, `VibeOS.xcodeproj` | New XCUITest class and script (result table and one screenshot per app). The test skips unless the script sets `VIBEOS_STRESS_RUN`, so the README screenshot script and CI are not affected. | The User chose XCUITest. | dcbac04 |
| `scripts/stress-direct.sh`, `scripts/stress_table.py` | New runner that starts the built VibeOS.app once per app and reads the result line; it needs no UI automation permission and makes no screenshots. | The macOS dialog "XCTest is trying to Enable UI Automation" returned for each test session and blocked runs for hours; the User approved a runner without it. | 3cec81e |
| macOS Developer Mode | Enabled with `sudo -A DevToolsSecurity -enable` after the User approved it. It did not stop the dialog. | The User's decision; recorded because it is a system setting outside the repository. | — |
| CI (`.github/workflows/ci.yml`) | No change. The unit tests grew from 36 to 40; the stress runs are not part of CI because they need a model endpoint. | Cost and an endpoint that CI does not have. | — |
| `.env` | Not changed. Finding: `VIBEOS_MODEL` in the User's `.env` overrides the app default, so the default model (Haiku) is only used when the variable is unset or set to Haiku. | Explains the model mix-up of rounds 0 to 3. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Project Manager | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` after each round | Round 7: `Executed 40 tests, with 0 failures`, `** TEST SUCCEEDED **` | 832fec8 |
| Project Manager | `node --check` on the script of `shell.html` after each edit | Syntax OK | 832fec8 |
| Project Manager | `scripts/stress-direct.sh round7-haiku` (all ten apps, Haiku default) | Ten of ten `ok`, no JS error, no CSP block, no model event; see round 7 | 832fec8 |
| Project Manager | Screenshots of rounds 0 to 4 viewed (XCUITest runs) | Round 0 apps are toys; round 1 and later look like real products; the round 4 voxel builder is a working 3D editor, the round 4 test manager has coverage, defect and audit views | — |
| Project Manager | Not done | No screenshot run after round 4, so the User cannot yet see the final apps; the XCUITest run needs the User to answer the macOS dialog. Deep feature checks (is chess legal, are formulas right, is traceability complete) are not automated. | — |

### Stress results

Measured with `scripts/stress-complex-apps.sh <round>`, with the model named in the User's `.env`, which is `claude-sonnet-5-5` for rounds 0 to 3. This was found only after round 3: `VIBEOS_MODEL` in `.env` overrides the app default `claude-haiku-5-5`, so the planned Haiku runs were Sonnet runs, and the "Haiku" in the first versions of this Contract was wrong. Runs with `VIBEOS_MODEL=claude-haiku-5-5` follow and are labelled. Real WKWebView, fresh data dir per app. "Model events" is the number of clicks that the shell would have sent to the model (the harness counts them and does not send them); in rounds 0 and 1 the probe clicks every element with an id `R<n>`, at most 80. "JS errors" are uncaught errors, rejections, and `console.error` calls in the app after load and the clicks. All checks are smoke and monkey level: they show that an app loads, is alive, and throws no error, not that every feature is right. Screenshots (git-ignored, in `build/stress/<round>/`) are for the User's judgment.

**Round 0: baseline, current VibeOS** (prompt "Be compact: under 180 lines", shell `max: 3500`, client cap 8192). Commit: harness at `dcbac04`. The "Save a file" panel of app01 stayed open over the window during the screenshot (the probe clicked an export button); the harness answers it with Cancel from round 1 on.

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Model events | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 16.8 | 6093 | 59 | 1692 | 68 | 13 | 0 | 6 | 8 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 12.6 | 4787 | 69 | 1330 | 40 | 17 | 0 | 11 | 18 | 0 | 0 |
| app03 3D Robot Action Game | ok | 16.4 | 4877 | 62 | 1355 | 21 | 7 | 1 | 1 | 52 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 17.4 | 5326 | 69 | 1479 | 30 | 16 | 1 | 12 | 66 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 17.6 | 5800 | 85 | 1611 | 336 | 10 | 1 | 5 | 484 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 15.5 | 5450 | 67 | 1514 | 32 | 13 | 0 | 6 | 9 | 0 | 0 |
| app07 Chess with Engine | ok | 18.5 | 5445 | 66 | 1512 | 82 | 68 | 0 | 2 | 2 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 13.2 | 4101 | 61 | 1139 | 17 | 5 | 0 | 2 | 0 | 0 | 0 |
| app09 Music Tracker | ok | 12.3 | 4343 | 74 | 1206 | 59 | 12 | 0 | 9 | 23 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 13 | 4622 | 68 | 1284 | 93 | 10 | 0 | 6 | 2 | 0 | 0 |

Reading: no app was cut by the 3500-token limit; the binding limit was the prompt. Every app has 59 to 85 lines (1100 to 1700 tokens), a toy size. The requirements app showed four rows and no trace matrix.

**Round 1: remove the three size limits** (prompt line limit replaced by a SCALE rule, shell `max` 32000 for making and changing an app, client default 32000 and cap 64000, `CACHE_V` 13). The API accepted 32000 output tokens for `claude-sonnet-5-5`. Unit tests 36, 0 failures.

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Model events | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 40.1 | 15031 | 198 | 4175 | 147 | 29 | 0 | 11 | 40 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 39.8 | 15306 | 182 | 4252 | 95 | 10 | 0 | 4 | 30 | 0 | 0 |
| app03 3D Robot Action Game | ok | 31.8 | 9359 | 193 | 2600 | 25 | 11 | 1 | 2 | 212 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 37 | 12154 | 295 | 3376 | 52 | 32 | 1 | 21 | 160 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 45.2 | 15070 | 195 | 4186 | 858 | 22 | 1 | 10 | 7887 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 100.5 | 27822 | 433 | 7728 | 91 | 55 | 0 | 27 | 49 | 0 | 0 |
| app07 Chess with Engine | ok | 50.5 | 12676 | 264 | 3521 | 128 | 73 | 0 | 69 | 10666 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 27.5 | 9169 | 117 | 2547 | 18 | 4 | 0 | 2 | 0 | 0 | 0 |
| app09 Music Tracker | ok | 17.7 | 6915 | 149 | 1921 | 67 | 19 | 0 | 10 | 303 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 35.8 | 13201 | 210 | 3667 | 250 | 32 | 0 | 17 | 23 | 0 | 0 |

Reading: apps are 2 to 7 times longer (117 to 433 lines, 1900 to 7700 tokens) and look like real products (the requirements app has filters, ASIL, status, a trace matrix tab and a coverage and issues tab; the code editor has six files, find, go to line, run). No truncation, no JS error. The model (`claude-sonnet-5-5` in this round) still stops at about 200 lines for most apps although the prompt says there is no limit. Visible limits for the next rounds: the fixed window of 520 by 380 pixels cuts the apps' panels; each click on an element with an id would be a model request carrying the whole app (11 to 69 per app in the probe).

**Round 2: events go to the model only from `data-ai` elements; larger windows** (prompt sections ELEMENT IDS and EVENTS rewritten, the bridge sends a click or an edit only from an element with `data-ai`, new windows open at 80% by 86% of the desktop). The probe now clicks buttons, links, tabs and checkboxes as well as elements with an id (up to 120), so "Clicked" is new and "Mutations" and "JS errors" are not comparable with round 1. Unit tests 36, 0 failures. The harness needed the User to answer a macOS dialog ("XCTest is trying to Enable UI Automation") before a run; Developer Mode was enabled with the User's approval, and the dialog still came back after about 30 minutes.

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 44 | 15347 | 195 | 4263 | 287 | 22 | 0 | 20 | 0 | 35 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 42.4 | 16214 | 171 | 4504 | 87 | 10 | 0 | 18 | 0 | 32 | 0 | 0 |
| app03 3D Robot Action Game | ok | 34.3 | 10186 | 129 | 2829 | 24 | 11 | 1 | 11 | 0 | 286 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 24.9 | 8036 | 91 | 2232 | 44 | 13 | 1 | 13 | 0 | 28 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 87.4 | 30423 | 410 | 8451 | 1586 | 39 | 1 | 35 | 0 | 139 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 36.9 | 13020 | 160 | 3617 | 85 | 27 | 0 | 20 | 0 | 5 | 0 | 0 |
| app07 Chess with Engine | ok | 45.7 | 14500 | 267 | 4028 | 128 | 14 | 0 | 14 | 0 | 7 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 268 | 26960 | 256 | 7489 | 18 | 4 | 0 | 4 | 0 | 0 | 1 | 0 |
| app09 Music Tracker | ok | 20.9 | 7503 | 105 | 2084 | 262 | 18 | 0 | 18 | 0 | 96 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 219.9 | 12536 | 252 | 3482 | 117 | 27 | 1 | 19 | 0 | 6 | 0 | 0 |

Details: app08: `error: Script error. (line 0)`. The screenshot of app08 shows a black window without any text: the Terminal app did not start. In round 1 the Terminal app (117 lines) did start; in round 2 it was 256 lines and broken. Two reruns of app08 did not finish (one timeout after 900 s with no answer from the endpoint, one "Timed out while enabling automation mode"), so the cause of "Script error" is not found yet.

Reading: all 172 clicks of the probe stay local: "Model events" went from 2 to 69 per app (round 1) to 0. The spreadsheet grew to 410 lines. The apps keep their size (91 to 410 lines); the larger window shows the panels in full. One of ten apps (Terminal) fails at start. Generation times of app08 and app10 (268 s and 220 s) came from a network interruption on the maintainer's machine, not from the model.

**Round 3: repair loop** (every app reports uncaught errors and rejections to the shell; an error within 20 s after start, from the app's own start or from the probe's clicks, sends the app back to the stronger model once or twice with the error text, and the full document it returns replaces the app; prompt gets a REPAIR section). Unit tests 36, 0 failures. Single run per app; the probe's own click bug in app10 (SVG elements have no `click()`) is fixed after this round and the line counts differ by up to a factor of two between runs of the same app, so size differences smaller than that are noise.

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 49.5 | 17567 | 250 | 4880 | 151 | 26 | 0 | 26 | 0 | 20 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 30.2 | 11045 | 135 | 3068 | 68 | 12 | 0 | 12 | 0 | 15 | 0 | 0 |
| app03 3D Robot Action Game | ok | 26.7 | 7639 | 99 | 2122 | 24 | 10 | 1 | 10 | 0 | 112 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 28.5 | 9245 | 122 | 2568 | 53 | 14 | 1 | 14 | 0 | 30 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 70.7 | 24211 | 274 | 6725 | 2891 | 32 | 1 | 29 | 0 | 57666 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 31.4 | 11549 | 150 | 3208 | 72 | 27 | 0 | 21 | 0 | 4 | 0 | 0 |
| app07 Chess with Engine | ok | 88.7 | 18997 | 415 | 5277 | 161 | 18 | 0 | 18 | 0 | 22 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 38.1 | 12224 | 164 | 3396 | 19 | 5 | 0 | 5 | 0 | 0 | 0 | 0 |
| app09 Music Tracker | ok | 23.3 | 8584 | 163 | 2384 | 123 | 24 | 0 | 24 | 0 | 87 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 42.4 | 14315 | 204 | 3976 | 204 | 27 | 0 | 18 | 0 | 6 | 1 | 0 |

Repairs (from the JSON lines): one app, app07 Chess, threw an error at start and was repaired once (18997 to 18855 characters, no error after the repair). The other nine needed none. The Terminal app started this time (164 lines, no error), so the repair loop is not shown to rescue a broken start yet; it is shown to work in one case. The one "JS error" of app10 is the probe's own click bug.

**Round 3 repeat** (same code and model as round 3; the probe's click fix for SVG elements is in; a second independent run, to see the run-to-run spread).

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 40.8 | 14412 | 160 | 4003 | 198 | 31 | 0 | 30 | 0 | 0 | 37 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 32.5 | 12082 | 175 | 3356 | 68 | 14 | 0 | 14 | 0 | 0 | 16 | 0 | 0 |
| app03 3D Robot Action Game | ok | 28.1 | 8456 | 108 | 2349 | 24 | 10 | 1 | 10 | 0 | 0 | 415 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 29 | 8797 | 178 | 2444 | 40 | 15 | 1 | 15 | 0 | 0 | 25 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 61.6 | 19808 | 294 | 5502 | 2881 | 27 | 1 | 23 | 0 | 0 | 11 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 29.2 | 9946 | 113 | 2763 | 62 | 24 | 0 | 18 | 0 | 1 | 8 | 0 | 0 |
| app07 Chess with Engine | ok | 97.2 | 18506 | 411 | 5141 | 160 | 14 | 0 | 14 | 0 | 0 | 16 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | timeout | - | 0 | - | 0 | - | - | - | - | - | - | - | 0 | 0 |
| app09 Music Tracker | ok | 21.7 | 7609 | 114 | 2114 | 234 | 18 | 0 | 18 | 0 | 0 | 18 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 24.9 | 8639 | 138 | 2400 | 228 | 24 | 0 | 24 | 0 | 0 | 25 | 0 | 0 |

Reading: the line count of the same app differs by up to 40% between two runs (app01 250 and 160 lines, app10 204 and 138 lines), so single-run differences of that size are noise. One repair happened (app06, 1). Nine of ten apps ran; no JS error.

**Finding: the Terminal app (app08) often never reports.** Three of seven runs of app08 ended without a result after 900 s (the first rerun after round 2, the round 3 repeat, and a diagnostic run). In the diagnostic run the screenshot shows the app mounted with its menu bar, an empty black screen and an empty status bar. The VibeOS process and its web content process used 0.0% CPU after three minutes, so it is not an endless loop: the page is idle, and the probe (which waits for the page's `load` event) never reported. Cause not yet known. Round 4 adds a probe fallback (it measures after 12 seconds even without `load` and reports the `readyState`) and a load watchdog in every app (no `load` after 15 seconds counts as an error and starts a repair).

**Round 4: plan step before a new app, load watchdog** (a new app that is not one of the common apps first gets a feature plan from the model, 4000 tokens at most, and the plan goes into the create request; in every app a page that has not fired `load` after 15 seconds counts as an error and starts a repair; the probe measures after 12 seconds even without `load`). Model `claude-sonnet-5-5`. Unit tests 36, 0 failures. The "~Tokens" column is `chars / 3.6`; a direct API call for the Terminal app returned 17218 characters for 9589 output tokens (1.8 characters per token), so the column shows about half of the real token count.

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 108.6 | 33808 | 272 | 9391 | 86 | 25 | 0 | 34 | 0 | 0 | 32 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 123.5 | 40412 | 310 | 11226 | 136 | 28 | 0 | 20 | 0 | 0 | 105 | 0 | 0 |
| app03 3D Robot Action Game | ok | 80.4 | 17750 | 308 | 4931 | 40 | 14 | 1 | 8 | 0 | 0 | 45 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 87.7 | 21646 | 230 | 6013 | 119 | 23 | 2 | 32 | 0 | 0 | 462 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 117.3 | 34409 | 393 | 9558 | 2952 | 15 | 0 | 30 | 0 | 0 | 82 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | truncated | 587.6 | 38684 | 506 | 10746 | - | - | - | - | 0 | 0 | - | 0 | 0 |
| app07 Chess with Engine | failed | 0 | 0 | 0 | 0 | - | - | - | - | 0 | 0 | - | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | failed | 0 | 0 | 0 | 0 | - | - | - | - | 0 | 0 | - | 0 | 0 |
| app09 Music Tracker | ok | 90.9 | 27244 | 283 | 7568 | 1543 | 44 | 0 | 67 | 0 | 0 | 114 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 68.9 | 18987 | 204 | 5274 | 66 | 28 | 0 | 24 | 0 | 0 | 51 | 0 | 0 |

Reading: for the seven apps that finished, the plan step made the apps 1.5 to 2.5 times larger than in the round 3 runs (for example requirements management 33808 characters against 17567 and 14412; test management 40412 against 11045 and 12082) at about three times the time (70 to 124 s against 25 to 70 s); no JS error. Two apps failed with "The request timed out" after about 575 s, that is three attempts of 180 s without data; a direct API call for the Terminal app made right after the run went fine (55 s, steady stream, 9589 output tokens), so the stall probably came from the network path (a VPN login dialog of the maintainer's machine showed in a screenshot of round 2); not proven. Probable cause of the truncated app06 (587 s, 38684 characters, well below the 32000-token limit), found by reading the code and not yet proven: the client retries a request that failed in the middle of the stream, and the shell does not clear what the first attempt already delivered, so the text of two attempts ends up in one buffer. Round 5 fixes this and checks it with a unit test.

**Round 4 with the app default model `claude-haiku-5-5`** (`VIBEOS_MODEL=claude-haiku-5-5`, same code as round 4).

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | truncated | 143.8 | 2741 | 57 | 761 | - | - | - | - | 0 | - | 0 | 0 |
| app02 Test Management with Requirement Coverage | truncated | 138.4 | 10772 | 174 | 2992 | - | - | - | - | 0 | - | 0 | 0 |
| app03 3D Robot Action Game | truncated | 154.8 | 11845 | 254 | 3290 | - | - | - | - | 0 | - | 0 | 0 |
| app04 3D Voxel World Builder | truncated | 135.1 | 26416 | 596 | 7338 | - | - | - | - | 0 | - | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | truncated | 154.6 | 0 | 1 | 0 | - | - | - | - | 0 | - | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | truncated | 153.7 | 0 | 1 | 0 | - | - | - | - | 0 | - | 0 | 0 |
| app07 Chess with Engine | truncated | 154.5 | 0 | 1 | 0 | - | - | - | - | 0 | - | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | truncated | 163 | 0 | 1 | 0 | - | - | - | - | 0 | - | 0 | 0 |
| app09 Music Tracker | ok | 112.5 | 29592 | 680 | 8220 | 179 | 7 | 0 | 19 | 0 | 30 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | truncated | 152.3 | 0 | 1 | 0 | - | - | - | - | 0 | - | 0 | 0 |

Reading: **with the plan in the request, Haiku fails in 9 of 10 runs.** Reproduced outside the app with the real prompt: the plan step itself is fine (6 s, 1100 to 1500 output tokens), but the create request with the plan ran 135 to 144 s and ended at exactly 32000 output tokens (`stop_reason` `max_tokens`) with 0 characters of text and one empty text event; the same request without the plan finished in 53 s with 15799 characters (5082 tokens). A thinking parameter (`disabled`, or an enabled budget of 2000) and a plan cut to 1200 characters changed nothing. So the model spends its whole budget on output that the gateway does not pass on. Decision for round 5, based on this measurement: a request that carries a plan goes to the stronger model (`claude-sonnet-5-5`, which handled the same requests in 7 of 7 finishing runs); requests without a plan keep the default model.

**Round 5: robust long answers** (a stream that ends without a stop reason or `message_stop` counts as a failure and is tried again, and the shell drops what the failed try had delivered; an answer cut at the token limit is continued up to three times when the limit is 4000 tokens or more; a request with a plan goes to the stronger model). Unit tests 39, 0 failures (three new tests: continuation, giving up after three continuations, restart after a failure in the middle of the stream; the dropped-connection test first showed that the client took an incomplete stream as a finished answer).

**Round 5 results, app default model `claude-haiku-5-5` (plan by Haiku, apps that carry a plan by `claude-sonnet-5-5`), run with the new direct runner (`scripts/stress-direct.sh`, no UI automation, no screenshots).**

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | timeout | - | 0 | - | 0 | - | - | - | - | - | - | - | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 90.7 | 30836 | 287 | 8566 | 229 | 29 | 0 | 14 | 0 | 0 | 4 | 0 | 0 |
| app03 3D Robot Action Game | ok | 79.2 | 19854 | 188 | 5515 | 39 | 12 | 1 | 9 | 0 | 0 | 8 | 0 | 0 |
| app04 3D Voxel World Builder | failed | 0 | 0 | 0 | 0 | - | - | - | - | 0 | 0 | - | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 480.1 | 33210 | 369 | 9225 | 10942 | 50 | 1 | 49 | 0 | 1 | 4985 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 297.8 | 20168 | 168 | 5602 | 36 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| app07 Chess with Engine | failed | 0 | 0 | 0 | 0 | - | - | - | - | 0 | 0 | - | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | timeout | - | 0 | - | 0 | - | - | - | - | - | - | - | 0 | 0 |
| app09 Music Tracker | ok | 82.3 | 27018 | 254 | 7505 | 352 | 71 | 0 | 80 | 0 | 0 | 331 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 666.1 | 54219 | 492 | 15061 | 699 | 52 | 0 | 42 | 0 | 0 | 248 | 0 | 0 |

Details: app04 and app07 "The request timed out"; app05 used `confirm` once, `prompt` three times and `alert` once (the sandbox ignores these; see Findings); app06 has no element with an id and no clickable element left (36 elements; it may have started in an error state, not examined).

Reading: six of ten apps finished; the failures and timeouts of this run are **not** evidence about VibeOS (see the next finding). app10 is the largest app so far (54219 characters, 492 lines, 666 s) after a continued answer.

**Finding: direct runs stalled because the hidden app was throttled (App Nap), not because of the apps.** The progress lines that the stress hook writes every 30 seconds (added after round 5) stopped after 30 to 60 seconds in a first try of round 6 although the app was still running; the last line of a stalled app showed it in the middle of a stream. With the fix (a stress run comes to the front and holds a `beginActivity(.userInitiated, .latencyCritical)` assertion), app01 and app03, the two apps that had stalled, finished in 72 s and 62.6 s. The round 4 runs (XCUITest, app in front) are not affected. Rounds 5 and the stalled first try of round 6 are therefore only used for the findings above that were also reproduced outside the app (hidden deliberation of the model with a plan in the request, the retry bug, the idle limit).

**Finding: with a plan in the request, the model goes silent for minutes and spends its output budget on text the gateway does not forward.** Measured outside the app with the real prompt and the same app ("Automotive Requirements Management with Traceability"), `claude-sonnet-5-5`:

| Variant | Total s | First text s | Longest silence s | Characters | Output tokens | Stop |
|---|---|---|---|---|---|---|
| plan in the request | 220 | 2 | 177 | 17075 | 32000 | `max_tokens` |
| plan as a comment in the answer, one request | 50 | 1 | 1 | 17650 | 8635 | `end_turn` |
| plan in the request, plus "Start writing the document at once. Do not deliberate or reason before the first character." (two runs) | 128, 96 | 1, 1 | 1, 1 | 44962, 35064 | 23293, 17755 | `end_turn` |

The same last variant with Haiku (two runs): 121 s, longest silence 85 s, 25273 characters, `max_tokens` (a failure), and 67 s, longest silence 4 s, 37462 characters, `end_turn`. The 180-second idle limit of the client fits the 177-second silence exactly, which explains the "The request timed out" failures. Decision for round 6, from this measurement: the CREATE section of the prompt gets the sentence "Start writing the document at once. Do not deliberate or reason before the first character."; the idle limit of a request becomes 300 seconds and can be set with `VIBEOS_REQUEST_TIMEOUT`; apps that carry a plan stay with the stronger model, because Haiku was still unreliable.

**Round 6: no-deliberation rule, 300-second idle limit** (the progress lines of the stress hook and the direct runner are also in this commit). Unit tests 40, 0 failures (one new test for the configurable idle limit).

**Round 6 results, app default model `claude-haiku-5-5`** (direct runner with the App Nap fix; plan by Haiku, app by `claude-sonnet-5-5` because it carries a plan).

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 58.6 | 18938 | 177 | 5261 | 445 | 16 | 0 | 19 | 0 | 0 | 6 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 58.1 | 17901 | 146 | 4972 | 418 | 18 | 0 | 13 | 0 | 0 | 6 | 0 | 0 |
| app03 3D Robot Action Game | ok | 61.2 | 15109 | 103 | 4197 | 34 | 4 | 1 | 8 | 0 | 0 | 218 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 101.8 | 29620 | 351 | 8228 | 182 | 59 | 1 | 71 | 0 | 1 | 49 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 78.3 | 23360 | 264 | 6489 | 1763 | 30 | 1 | 29 | 0 | 0 | 25923 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 100.2 | 32031 | 258 | 8898 | 150 | 65 | 0 | 42 | 0 | 1 | 53 | 0 | 0 |
| app07 Chess with Engine | ok | 78.3 | 20931 | 244 | 5814 | 208 | 31 | 0 | 31 | 0 | 0 | 79 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 50 | 14702 | 153 | 4084 | 24 | 10 | 0 | 10 | 0 | 0 | 0 | 0 | 0 |
| app09 Music Tracker | ok | 77.1 | 24236 | 249 | 6732 | 151 | 54 | 1 | 70 | 0 | 0 | 134 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 96.5 | 31434 | 323 | 8732 | 775 | 45 | 0 | 25 | 0 | 0 | 121 | 0 | 0 |

**Round 6 results, `claude-sonnet-5-5` as the default model** (same code, `VIBEOS_MODEL=claude-sonnet-5-5`).

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 126.9 | 40777 | 309 | 11327 | 1350 | 37 | 0 | 109 | 0 | 0 | 53 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 77.1 | 23532 | 226 | 6537 | 192 | 24 | 0 | 19 | 0 | 0 | 2 | 0 | 0 |
| app03 3D Robot Action Game | ok | 105.4 | 24967 | 255 | 6935 | 25 | 4 | 1 | 9 | 0 | 0 | 219 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 128.9 | 37280 | 380 | 10356 | 157 | 39 | 2 | 33 | 0 | 0 | 187 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 426.8 | 25448 | 203 | 7069 | 2909 | 28 | 0 | 27 | 0 | 0 | 53 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 130.9 | 40516 | 349 | 11254 | 159 | 45 | 0 | 25 | 0 | 0 | 5 | 0 | 0 |
| app07 Chess with Engine | ok | 133.7 | 38964 | 389 | 10823 | 219 | 32 | 0 | 30 | 0 | 0 | 190 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 167.8 | 52880 | 512 | 14689 | 41 | 13 | 0 | 7 | 0 | 0 | 0 | 0 | 0 |
| app09 Music Tracker | ok | 99.7 | 31489 | 309 | 8747 | 383 | 55 | 9 | 66 | 0 | 1 | 427 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 100.7 | 29100 | 315 | 8083 | 315 | 46 | 0 | 40 | 0 | 1 | 66 | 0 | 0 |

Reading: **ten of ten apps start, are alive, and throw no JS error, with both default models** (Haiku: 15 to 32 thousand characters, 103 to 351 lines, 50 to 102 s each; Sonnet: 23 to 53 thousand characters, 203 to 512 lines, 77 to 427 s). Against the baseline of round 0 (59 to 85 lines, 1100 to 1700 estimated tokens) the apps are 2 to 7 times longer. Four repairs happened and all four ended without an error after the repair. The Sonnet default makes larger apps; the Haiku default is faster. Model events are 0 everywhere. The two "Clicked" counts above 100 (app01 Sonnet 109) show the probe reaches many controls.

**Round 7 baseline: what `alert`, `confirm` and `prompt` do in the sandbox** (round 6 apps called them: `alert` 1 to 2 times, `confirm` 1 to 2 times, `prompt` 1 to 3 times in four of ten Haiku apps and in three of ten Sonnet apps; the probe now records what the call returns). Run with five Haiku apps before the change: `prompt` returned `null` at once in three apps (4 calls), `alert` returned `undefined` without showing anything (3 calls). So the sandbox (`allow-scripts` only) blocks all three: a delete confirmation returns "no", a rename dialog returns "nothing", and the host's existing dialog code was never reached. app01 of that run again produced no result in 900 s (see the open finding below).

**Open finding: app01 sometimes never reports in direct runs** (one stall in four direct runs since the App Nap fix, as the first app of the run; two earlier stalls fall before the fix and are explained by it). In the stalled run the last progress line shows a window in phase "create" with the stream finished (`busy` false, empty buffer, plan present) after 900 s, and no result: the page was probably never mounted or never reported. The cause is not found; the progress lines now also carry whether an iframe is mounted, the size of the mounted document and the last error of the shell, so the next stall can be explained.

**Round 7: dialogs for apps** (iframe sandbox `allow-scripts allow-modals`; the host opens a native dialog for `alert`, `confirm` and the new `prompt` panel; in a stress run the host answers at once so a dialog cannot block the run). Unit tests 40, 0 failures. README and CHANGELOG say so. Haiku default, all ten apps:

| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| app01 Automotive Requirements Management with Traceability | ok | 80.8 | 26747 | 188 | 7430 | 443 | 21 | 0 | 18 | 0 | 0 | 8 | 0 | 0 |
| app02 Test Management with Requirement Coverage | ok | 78 | 24931 | 221 | 6925 | 1408 | 30 | 0 | 24 | 0 | 0 | 89 | 0 | 0 |
| app03 3D Robot Action Game | ok | 56.8 | 13855 | 160 | 3849 | 84 | 16 | 1 | 16 | 0 | 0 | 8 | 0 | 0 |
| app04 3D Voxel World Builder | ok | 70 | 19604 | 315 | 5446 | 134 | 40 | 1 | 51 | 0 | 0 | 26 | 0 | 0 |
| app05 Spreadsheet with Formulas and Charts | ok | 129.1 | 40834 | 472 | 11343 | 73 | 43 | 1 | 42 | 0 | 0 | 32 | 0 | 0 |
| app06 Multi-File Code Editor with Syntax Highlighting | ok | 101.6 | 34020 | 302 | 9450 | 220 | 56 | 0 | 31 | 0 | 0 | 63 | 0 | 0 |
| app07 Chess with Engine | ok | 89.9 | 25878 | 238 | 7188 | 178 | 34 | 0 | 37 | 0 | 0 | 34 | 0 | 0 |
| app08 Terminal with Virtual File System and Scripting | ok | 53.8 | 16285 | 152 | 4524 | 25 | 12 | 0 | 12 | 0 | 0 | 13 | 0 | 0 |
| app09 Music Tracker | ok | 81.7 | 25401 | 232 | 7056 | 126 | 47 | 1 | 58 | 0 | 0 | 114 | 0 | 0 |
| app10 Gantt Project Planner with Critical Path | ok | 98.7 | 31626 | 274 | 8785 | 688 | 48 | 0 | 28 | 0 | 0 | 51 | 0 | 0 |

Reading: ten of ten ok. The dialogs now reach the host: `confirm` returned `true` (4 calls in four apps), `prompt` returned the default text of the app (for example "workbook", "Sheet2", "SOP-2026-R1"), where before every `prompt` returned `null`. The stress host answers them, so this shows that the calls are delivered, not how the native dialogs feel.

### Findings & Final Approval

The result for each of the ten apps after round 7 (Haiku default; the Sonnet default gave the same picture in round 6): **all ten pass the smoke and monkey checks** (start, stay alive, no JS error, no blocked resource, no model request per click). No app is stopped by an output limit any more. What the checks do not prove is named under "Limits".

**Limits found, in the order they were met:**

1. Prompt size rule ("under 180 lines"), shell request limit (3500 tokens) and client cap (8192): removed in round 1; apps became 2 to 7 times longer.
2. Every click on an element with an id was a model request: apps are local now (round 2).
3. Window size 520 by 380 pixels: windows open at 80% by 86% of the desktop (round 2).
4. A stream that fails in the middle was tried again and its two halves were glued together; a dropped connection looked like a finished answer; an answer cut at the token limit was dead: fixed in round 5 with unit tests.
5. With a plan in the request the model goes silent for minutes and spends the output budget on text the gateway does not forward (Sonnet: 177 s of silence, 32000 tokens, 17075 characters; Haiku: 9 of 10 apps empty). The prompt sentence "Start writing the document at once. Do not deliberate or reason before the first character." removed the silence for Sonnet in two of two runs; Haiku was still unreliable (one of two). Requests with a plan therefore use the stronger model. This is a property of the model and the gateway, not of VibeOS; it can come back with another model.
6. `alert`, `confirm` and `prompt` did nothing in the sandbox: fixed in round 7.
7. The harness itself: a hidden app is throttled by macOS (App Nap), the macOS automation dialog blocks XCUITest sessions, and `.env` overrides the default model. All three are fixed or recorded.

**Not solved, not proven, or open:**

- **Behavior is only checked on smoke level.** Whether the chess engine plays legal moves, the spreadsheet formulas are right, or the requirements tool keeps its trace links consistent is not tested. Screenshots of round 4 show convincing screens; the final apps (round 7) have no screenshots yet.
- **Cross-app traceability is not tested.** Each app is generated alone; nothing tells the test manager which file format the requirements tool writes to `vibe.fs`, so the two apps do not share data unless the model happens to agree. Real traceability between apps needs an agreed data format (a decision for the User).
- **3D:** the JSON lines record the canvas contexts of each app; the one robot game inspected showed 2D canvas contexts only, and the context type of the voxel builder was not examined. No run used pointer lock or fullscreen (`apis` shows none). Whether a real 3D library would make the 3D apps better is unmeasured; adding one (for example a bundled three.js, MIT) needs the User's decision (size, licence).
- **File import** (ReqIF, CSV) has no API; apps can only export. Not measured, not built.
- **One unexplained stall:** app01 produced no result once in four direct runs since the App Nap fix; the progress lines now carry what is needed to explain the next one.
- **The "~Tokens" column is wrong by a factor of about two** (it uses 3.6 characters per token; measured 1.8 for Sonnet and 3.1 for Haiku on one app each).
- **Run-to-run spread:** the line count of the same app differs by up to 40% between runs, so every single-run difference below that is noise.
- **Model identity:** rounds 0 to 3 ran with `claude-sonnet-5-5`, not Haiku (see the note at the top of the results).

**Decisions for the User, answered on 2026-12-26 (translated from German):**

1. No 3D library is bundled: "no, no 3D library (for example three.js) shall be bundled. I want everything generated natively by the model". Closed, nothing to build.
2. No shared data format for requirements and tests: "no". Apps 1 and 2 stay independent.
3. No file import API (ReqIF/CSV): "no".
4. Requests with a plan stay on the stronger model: "yes, requests with a plan stay on the stronger model". This is the state of the code.

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 0 | Info | Acceptance Testing | Project Manager | Baseline: apps of 59 to 85 lines, no truncation. | dcbac04 |
| 1 | Info | Implementation | Project Manager | Size limits removed; apps 2 to 7 times longer. | 24ec267 |
| 2 | Info | Implementation | Project Manager | Clicks stay local; larger windows. | 0eab810 |
| 3 | Info | Implementation | Project Manager | Repair loop; one repair seen in each of two runs. | 8e256c7 |
| 4 | Info | Implementation | Project Manager | Plan step: apps 1.5 to 2.5 times larger with Sonnet. | 94902cb |
| 5 | Info | Implementation | Project Manager | Robust long answers; plan requests use the stronger model. | 36d64d9 |
| 6 | Info | Implementation | Project Manager | No-deliberation rule, idle limit 300 s; ten of ten with both models. | 3cec81e |
| 7 | Info | Implementation | Project Manager | Dialogs for apps. | 832fec8 |