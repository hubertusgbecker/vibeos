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

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
