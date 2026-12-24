# Change Contract: Screenshot script finds the main checkout's `.env` from a worktree

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager<br>
**Current blocker:** none<br>
**Created:** 2026-12-24<br>
**Assigned crew:** Crew1<br>
**Branch:** `chore/screenshot-env-main-checkout`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-24 13:16 +0100 | Project Manager | User | Intent & Release recorded from the User's answer to the question about the `.env` lookup. Please release the Contract. |
| 2026-12-24 13:20 +0100 | User | Project Manager | Released Intent & Release at `58c00b1` (User input: "env_default=true"). |
| 2026-12-24 | User | Project Manager | Accepted the fix (User input: "env_fix_acceptance=accept"). Contract closed; archived to `docs/changes/v1.0.0/`. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** The release operator runs the screenshot script from a crew worktree, where the git-ignored `.env` does not exist. The script should find the `.env` of the main checkout without a manual `VIBEOS_ENV_FILE`.<br>
**Scope:** Included: `scripts/capture-readme-screenshots.sh` falls back to the main checkout's `.env` when `VIBEOS_ENV_FILE` is unset and the project `.env` is not readable; the matching README note. Excluded: any change to how the app reads `.env` (`Host.swift`, `DotEnv.swift`); reading, copying, or printing the key.<br>
**Observable outcome:** From a worktree with no `.env`, `scripts/capture-readme-screenshots.sh` runs with no `VIBEOS_ENV_FILE` set and writes the six PNGs.

**Decisions from the User (2026-12-24):**
- The script finds the main checkout's `.env` from a worktree by default (User input: "env_default=true").
- No Makefile (User input: "makefile=false").

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ 58c00b1 |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | n/a (no specification or Need artifact in the repository covers the screenshot script; the change is a fallback in one script) |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | done @ 78386cf |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | done @ 78386cf |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | done @ 78386cf |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | done @ 78386cf |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | done @ 01c1773 |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done @ 01c1773 |

## Records

### Impact

Impact query: n/a (one script and one README note; no Need graph or specification artifact covers them)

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
| `scripts/capture-readme-screenshots.sh` | Fallback to the main checkout's `.env` when `VIBEOS_ENV_FILE` is unset and the project `.env` is not readable. `git rev-parse --git-common-dir` finds the main checkout (git 2.31 or newer). | Worktrees lack the git-ignored `.env`. | 78386cf |
| CI (`.github/workflows/ci.yml`), `VibeOS.xcodeproj` | No change. | The screenshot scheme stays out of CI. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Project Manager | `scripts/capture-readme-screenshots.sh` run from the worktree, no `.env` there, no `VIBEOS_ENV_FILE` set | `Executed 1 test, with 0 failures`, `** TEST SUCCEEDED **`, six PNGs written. The PNGs were restored to the accepted versions with `git checkout`. Run before the comment-only edit in the same commit. | 78386cf |
| Project Manager | `bash -n` on the script after the final edit | Syntax OK | 78386cf |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 1 | Approved | User Validation | User | Fix accepted (User input: "env_fix_acceptance=accept"). Statistics not run: `syspilot.contract-statistics` is not available in this session (n/a). | 01c1773 |