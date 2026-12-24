# Change Contract: README screenshots of the standard apps

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager<br>
**Current blocker:** User release of Intent & Release<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/readme-screenshots`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 13:50 +0100 | Project Manager | User | Intent & Release recorded from the User's answers (tool: XCUITest target, folder: `Screenshots`, mode: autonomous, release hook: yes). Please release the Contract. |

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

Impact query: open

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
