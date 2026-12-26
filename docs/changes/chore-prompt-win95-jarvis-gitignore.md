# Change Contract: System prompt says Windows 95; ignore Jarvis runtime files

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none (closed)<br>
**Current blocker:** none<br>
**Created:** 2026-12-24<br>
**Assigned crew:** Crew1<br>
**Branch:** `chore/prompt-win95-jarvis-gitignore`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-24 17:20 +0100 | Project Manager | User | Intent & Release recorded from the User's request to commit the open edits in a new pull request and the answers in the form. |
| 2026-12-24 17:25 +0100 | User | Project Manager | Released Intent & Release (User input: "prompt_wording=set both to Windows 95", "commit_contract=small Change Contract (recommended)"; translated from German). |

## Resources

| Resource | Held by | Status |
|---|---|---|
| Crew1 | Project Manager | released |
| `development` | Project Manager | not held |

## Intent

**User story:** The maintainer edited the system prompt to say "Windows 95" and let Jarvis add its runtime files to `.gitignore`. Both edits sit uncommitted in the main checkout. They should be in the repository.<br>
**Scope:** Included: `.gitignore` gets the Jarvis managed block; `VibeOS/SystemPrompt.swift` says "Windows 95" in both places (the sentence "a Windows 95 style desktop" and the line "LOOK: Windows 95."). Excluded: `.jarvis/resources.yaml` (runtime lock state, not committed); any other prompt change.<br>
**Observable outcome:** `git grep "Windows 9" VibeOS/SystemPrompt.swift` shows only "Windows 95". Jarvis log, message, state, and heartbeat files no longer show up in `git status`.

**Decisions from the User (2026-12-24):**
- Both prompt places say Windows 95 (User input, translated from German: "prompt_wording=set both to Windows 95").
- `.jarvis/resources.yaml` is not committed (User input, translated from German: "resources_yaml=do not commit (recommended)").

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked (answers in the form, 2026-12-24) |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | n/a (a wording change in one prompt string and an ignore list; no Need or specification covers them) |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | done (see Infrastructure & Tooling) |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | done (this branch) |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | n/a (no guide mentions the prompt wording) |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | done (see Verification) |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | done (the PR was merged as PR #13 and the User confirmed the result in chat on 2026-12-25) |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done (squash-merged as `1a571b2`; statistics not run: n/a; Crew1 released) |

## Records

### Impact

Impact query: n/a (one prompt string and one ignore list; no Need graph or specification artifact covers them)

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
| `.gitignore` | Jarvis managed block added (`.jarvis/logs/`, `messages/`, `resources.yaml`, `resourcelogs/`, `state/`, `heartbeat.yaml`, `reminders.yaml`, `jarvis-*`). | Written by Jarvis (`jarvis.gitignore.autoManage`). `.jarvis/resources.yaml` and `.jarvis/resourcelogs/` are already tracked, so they stay tracked; this change does not untrack them. | — |
| CI (`.github/workflows/ci.yml`) | No change. | Tests cover the shell, not the prompt wording. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Project Manager | `grep -n "Windows 9" VibeOS/SystemPrompt.swift` | Lines 6 and 15 say "Windows 95"; no "Windows 98" left | — |
| Project Manager | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` | `Executed 36 tests, with 0 failures`, `** TEST SUCCEEDED **` | — |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
