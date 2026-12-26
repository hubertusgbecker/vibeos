# Change Contract: README screenshots of the standard apps

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager<br>
**Current blocker:** none<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/readme-screenshots`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 13:50 +0100 | Project Manager | User | Intent & Release recorded from the User's answers (tool: XCUITest target, folder: `Screenshots`, mode: autonomous, release hook: yes). Please release the Contract. |
| Date unknown (chat) | User | Project Manager | Released Intent & Release at `8c9d2bf` (User input, translated from German: "yes, release for this contract"). Crew1 work was done by the Project Manager directly in Crew1; no separate Actor session was started for the other Goals. |
| 2026-12-24 | User | Project Manager | Accepted the six screenshots as they are (User input: "screenshot_decision=accept"). Contract closed; archived to `docs/changes/v1.0.0/`. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** Visitors of the README need to see what each standard app of VibeOS looks like, so the README shows one real screenshot per standard app.<br>
**Scope:** Included: a script that captures one PNG per standard app into `Screenshots/` at the repository root; an Xcode-compatible entry point (an XCUITest target run through `xcodebuild test`, wrapped by a shell script); README image links to the PNG files; the script is documented as a step to run at release so all screenshots stay consistent. Excluded: changes to app behavior or icon design; wiring into the release process itself (open for the Release Contract).<br>
**Observable outcome:** Running the entry point produces one PNG per standard app in `Screenshots/`, and `README.md` displays these PNGs.

**Decisions from the User (2026-12-22):**
- Tool: XCUITest target with a shell wrapper (Xcode-compatible).
- Folder: `Screenshots/`.
- Operation Mode: autonomous.
- Run at release: yes.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ 8c9d2bf |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | n/a (no specification or Need artifact in the repository covers the screenshot tooling; design choices are recorded under ADR and DDR) |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | done @ 6a88e7f |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | done @ 6a88e7f |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | done @ 6a88e7f |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | done @ 6a88e7f |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | done @ 4a812d2 |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done @ 4a812d2 |

## Records

### Impact

Impact query: n/a (no Need graph or specification artifact is covered by this change; the change adds a test target, a scheme, a script and README links)

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|

### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|
| Entry point is `scripts/capture-readme-screenshots.sh` over an XCUITest target with the shared scheme `VibeOSScreenshots`. No Makefile was added. | The User allowed a shell script or a Makefile and asked for an Xcode-compatible variant; the shared scheme gives Xcode a Run/Test path, and the script runs the same `xcodebuild test`. | 6a88e7f |
| Screenshots travel as `XCTAttachment`s in the result bundle; the script exports them with `xcresulttool` into `Screenshots/`. | The UI test runner is sandboxed and cannot write into the repository (verified: "Operation not permitted"). | 6a88e7f |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| Each PNG shows the whole VibeOS desktop window at 1800×1264, not a crop of the app. Accepted by the User as is (User input: "screenshot_decision=accept"). | The test captures `app.windows.firstMatch`, which includes the desktop shell around the app. | 6a88e7f |

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `VibeOS.xcodeproj` | Added target `VibeOSUITests` (`TEST_TARGET_NAME = VibeOS`, macOS 13.0). The shared `VibeOS` scheme and CI (`.github/workflows/ci.yml`) are unchanged. | CI runs `-scheme VibeOS`; the UI target is only in `VibeOSScreenshots`, so CI does not run the screenshot capture. | 6a88e7f |
| `.gitignore` | No change. `build/` (XCResult and exports) is already ignored. | Confirmed by `git check-ignore`. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Project Manager | `scripts/capture-readme-screenshots.sh` (full run, six apps) | 1 test, 0 failures, about 104 s. Six PNGs in `Screenshots/`, each opened and viewed; each shows its app in the VibeOS desktop with no "Failed" text. | 6a88e7f |
| Project Manager | `xcodebuild test -scheme VibeOS` (unit suite, the CI gate) | `Executed 36 tests, with 0 failures`, `** TEST SUCCEEDED **` | 6a88e7f |
| Project Manager | Running the `VibeOSScreenshots` scheme from the Xcode UI | Not verified. The script runs the same `xcodebuild` command, so the scheme is checked by CLI only. | — |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 1 | Finding | Implementation | Project Manager | The WebView exposes its text as `StaticText` with the text in `value`, not `label`; the wait predicates check both. | 6a88e7f |
| 1 | Finding | Implementation | Project Manager | The sandboxed runner cannot write PNGs into the repository; attachments with `xcresulttool export` are used instead. | 6a88e7f |
| 1 | Finding | Infrastructure Impact | Project Manager | `CODE_SIGNING_ALLOWED=NO` makes the UI runner get killed before it connects; the script uses `CODE_SIGN_IDENTITY=-`. | 6a88e7f |
| 1 | Finding | Implementation | Project Manager | The script's default `.env` is `$ROOT/.env`. In a worktree, `.env` (git-ignored) exists only in the main checkout, so `VIBEOS_ENV_FILE` must point there. | 6a88e7f |
| 1 | Finding | Implementation | Project Manager | The screenshots are one run of LLM-generated apps; they differ on the next release. The README says so. | 6a88e7f |
| 1 | Approved | User Validation | User | Screenshots accepted as they are; no crops requested (User input: "screenshot_decision=accept"). | 4a812d2 |
