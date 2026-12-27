# Change Contract: Atomic persistence and write acknowledgements

**Status:** closed (effective on integration of its PR)<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager until integration<br>
**Current blocker:** none<br>
**Created:** 2026-12-27<br>
**Assigned crew:** Crew1<br>
**Branch:** `fix/atomic-persistence`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 22:13 +0100 | User | Project Manager | Requested the Change "fix: ensure atomic persistence and explicit write acknowledgements" after the patch Change, to be implemented autonomously. |
| 2026-12-27 10:13 +0100 | User | Project Manager | Test all three changes with the real model, rate each 1 to 10, fix until all are 10; accept local test runs instead of CI. Project Manager implemented directly, without Crew handoffs. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | release after integration |
| `development` | Project Manager | held at integration; release after it |

## Intent

**User story:** A VibeOS user must never lose saved data to an interrupted or failed write, and must know when something is not saved.<br>
**Scope:** Atomic writes for app cache, user files and preferences; explicit errors; acknowledgements; save state and retry in the shell; safe handling of damaged and unreadable files. No database, write-ahead log, multi-file transaction, UI redesign or automatic deletion.<br>
**Observable outcome:** Every write either succeeds or shows an actionable error; failed writes keep the old file; stored data keeps its layout and format.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Intent & Release | Project Manager | The User's requirements define scope and mode. | User | checked @ the User's request of 2026-12-26 |
| Architecture & Specification | Project Manager | Decisions below. | Adversarial review | checked @ 887f99e |
| Infrastructure Impact | Project Manager | No project, scheme or CI change; new test file is in the synchronized test folder. | Adversarial review | checked @ 887f99e |
| Implementation | Project Manager | Requirements 1 to 8 of the User's request. | Adversarial review (10/10) | checked @ 887f99e |
| User Documentation | Project Manager | README and changelog. | Adversarial review | checked @ 887f99e |
| Acceptance Testing | Project Manager | The 19 scenarios and the full suite pass. | Local run | checked @ 887f99e |
| User Validation | Project Manager | The User asked for autonomous work and a rating; evidence below. | User | n/a (autonomous by User request) |
| Integration & Closure | Project Manager | PR `fix: ensure atomic persistence and explicit write acknowledgements` into `development`. | — | done (effective on integration) |

## Records

### Decisions

| Decision | Rationale |
|---|---|
| `Persistence` throws `PersistenceError` (directory, serialization, write, read, corrupted, delete, request). Messages name the operation and the system error code, never names or contents. | Actionable errors without sensitive data. |
| All writes use `Data.write(options: .atomic)` in one helper. File calls are injectable (`FileOperations`). | Deterministic failure tests. |
| A damaged file is copied to `<file>.damaged-<time>` before it is replaced; damaged user files and preferences are copied at load and VibeOS starts empty. Unreadable files are never written until reloaded; a retry reloads and merges, keeping deletions. | No silent loss. |
| Every save carries `rid`, `key` and `rev`; `Host` answers `window.vibeos.persisted`. Only the newest request marks data saved; no answer in 10 s counts as failed. | A late answer cannot mark a newer revision saved. |
| "Not saved - Retry" in the taskbar; Quit, Restart and Reset key ask first. | Minimal, consistent UI. |
| Stored layout, JSON schemas and `VIBEOS_DATA_DIR` are unchanged. | Compatibility. |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Project Manager | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` | 98 of 98 passed | 887f99e |
| Project Manager | Scenarios 1 to 15, 18, 19: `PersistenceTests` (real file system and injected failures, marked in the file). Scenarios 16 and 17, reload merge: `PersistenceShellTests`. | pass | 887f99e |
| Project Manager | Built app, real model: read-only cache folder showed "Not saved - Retry" and kept the old file; retry saved without a model request; a damaged cache file was reported, kept, and the app made again. | observed | scratch driver, not committed |
| Reviewer | Independent adversarial review, several rounds | 10/10 | 887f99e |

### Limits

Atomic writes do not guarantee durability on a power loss. Cache validation checks structure and completeness, not HTML correctness.
