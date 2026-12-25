# Change Contract: Really complex apps: remove the size limits and find where VibeOS stops

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager<br>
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

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | held |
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
- The tests use the app default model, Haiku (User input: "model=Haiku (app default)"). The stronger model is used where the shell already uses it (changes to an existing app) and, if a round shows it is needed for creation, only after the Project Manager records the measurement.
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
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | open |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | open |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | open |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | open |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | open |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | open |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | open |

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

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|

### Stress results

Measured with `scripts/stress-complex-apps.sh <round>`, Haiku (`claude-haiku-5-5`) unless the round says otherwise, real WKWebView, fresh data dir per app. "Model events" is the number of clicks that the shell would have sent to the model (the harness counts them and does not send them); the probe clicks every element with an id `R<n>`, at most 80. "JS errors" are uncaught errors, rejections, and `console.error` calls in the app after load and the clicks. All checks are smoke and monkey level: they show that an app loads, is alive, and throws no error, not that every feature is right. Screenshots (git-ignored, in `build/stress/<round>/`) are for the User's judgment.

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

**Round 1: remove the three size limits** (prompt line limit replaced by a SCALE rule, shell `max` 32000 for making and changing an app, client default 32000 and cap 64000, `CACHE_V` 13). The API accepted 32000 output tokens for Haiku. Unit tests 36, 0 failures.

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

Reading: apps are 2 to 7 times longer (117 to 433 lines, 1900 to 7700 tokens) and look like real products (the requirements app has filters, ASIL, status, a trace matrix tab and a coverage and issues tab; the code editor has six files, find, go to line, run). No truncation, no JS error. Haiku still stops at about 200 lines for most apps although the prompt says there is no limit. Visible limits for the next rounds: the fixed window of 520 by 380 pixels cuts the apps' panels; each click on an element with an id would be a model request carrying the whole app (11 to 69 per app in the probe).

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

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
