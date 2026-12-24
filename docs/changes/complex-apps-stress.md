# Change Contract: Ten complex apps: find and raise the limit of what VibeOS can build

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

## Resources

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** The maintainer wants to know how far VibeOS goes. Today the model must keep an app "under 180 lines" and the shell asks for at most 3500 output tokens, so only small apps work. The maintainer wants ten very complex apps made by VibeOS, and VibeOS improved step by step until these apps work well, and wants the point where it stops working to be found and named.<br>
**Scope:** Included:
1. A repeatable stress harness in the repository. For each of ten apps it sends the real system prompt and a fixed request to the model, loads the answer in a WebKit page with a `vibe` API stub, runs fixed behavior checks, and writes one result row per app (truncated or not, JavaScript errors, checks passed, tokens, seconds).
2. Ten complex apps (the requests and checks live in the harness): Spreadsheet with formulas, Rich-text word processor, Code editor with syntax highlighting, File explorer (`vibe.fs`), Chess with an engine, Terminal / shell emulator, Synthesizer / tracker (`vibe.music` only, no own audio code), Vector drawing with layers, 3D raycaster shooter, Kanban / project planner.
3. Rounds. Round 0 measures the current VibeOS as baseline. Each later round changes VibeOS where the measurements show a cause (for example the token cap in `shell.html` and `AnthropicClient.swift`, the prompt size rule, handling of truncated answers, JavaScript error feedback to the model, gaps in the `vibe` API), then measures all ten apps again. Each round is one commit with before and after rows.
4. A final check of at least three apps in the real app (WKWebView) with `xcodebuild`, as the screenshot scheme does.
5. README and CHANGELOG notes for changed behavior.

Excluded: new built-in apps or shipping generated apps as files; changing the default model; network access for generated apps; a release or a version change; the visual quality of the apps beyond "usable" (judged by the User at User Validation).<br>
**Observable outcome:** A results table (Verification record) shows round 0 and every later round for all ten apps. After the last round the Contract names, per app, either "passes its checks" or the limit that stops it (for example output length, model capability, missing `vibe` API, WebKit limit). Unit tests stay green. The harness runs with one command from the crew worktree.

**Decisions from the User (2026-12-24):**
- The app list is the proposal above (User input: "app_list=Vorschlag übernehmen").
- Operation Mode autonomous (User input: "mode=autonomous").
- The tests use the app default model, Haiku (User input: "model=Haiku (App-Default)"). The stronger model is used only where the shell already uses it (changes to an existing app).
- Work step by step and test the limit (User input: "denemsc rotte für schritt und probeire die grenze aus, was geht").

**Open points (Project Manager decides unless the User objects):**
- Stop rule: stop when two successive rounds give no more passing checks, or after six rounds, whichever comes first.
- The harness uses Playwright WebKit (same engine as WKWebView) installed under the git-ignored `.stress/`; this needs a download of about 100 MB. Alternative if refused: XCUITest only, about 2 minutes per app.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | open |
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
