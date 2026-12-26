# Change Contract: Canonical application patch persistence

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Architect@Crew1<br>
**Current blocker:** none<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Branch:** `fix/canonical-application-patches`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 | User | Project Manager | Requested a separate canonical patch Change after the cache consistency PR merged. Opened from `development` at `e51e0e1`, the merge of PR #18. |
| 2026-12-26 | Project Manager | Architect@Crew1 | User approved the Contract at `417e69f` in autonomous mode and requested integration into `development`. Define the transaction and acceptance oracle before implementation. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** When a generated app accepts a patch, reopening it or restarting VibeOS must restore the patched source and the matching conversation.<br>
**Scope:** Transform only the canonical HTML in a detached, inert document. Validate the supported selector and HTML payload, resolve targets in sequential order, and reject the entire collection on any error. Preserve the doctype, scripts, styles, metadata and unaffected content. Keep the iframe sandbox and existing user file persistence. Confirm the matching runtime patch before updating `w.doc`, committing history, and saving through the shared `commitCache`. Do not serialize live iframe DOM or persist transient UI state, injected bridge code, or runtime-only elements. Preserve or restore the previous revision on runtime failure or timeout. Provide a bounded full-document fallback where appropriate. Do not add a patch log, version history, a new persistence architecture, or a broader generation protocol change.<br>
**Observable outcome:** Successful patches survive close, reopen and restart without an unnecessary iframe remount; rejected, partial, stale or unacknowledged updates cannot change the committed document, history, or cache.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Intent & Release | Project Manager | User checks scope, dependency, branch, and operation mode in the opened Contract. | User | checked @ 417e69f |
| Architecture & Specification | Architect | Define supported patch semantics, inert transform, transactional ordering, runtime acknowledgment and rollback, committed history, and the bounded fallback. Record impact and open design decisions. | Quality | open |
| Infrastructure Impact | Admin | Assess the production shell, iframe message boundary, cache and persistence interfaces, and the existing mocked WebKit test harness. | Quality | open |
| Implementation | Developer | One accepted revision is reflected in canonical HTML, runtime, conversation and cache. Error and timeout paths preserve the previous commit and existing sandbox and user data. | Quality | open |
| User Documentation | Technical Writer | English documentation and the Unreleased changelog describe the behavior, compatible updates, and remaining limits. | Quality | open |
| Acceptance Testing | Tester | The 17 regression scenarios below and the full suite pass with deterministic model responses and no live API credentials. | Quality | open |
| User Validation | Quality | Present verified behavior from Crew1 and obtain User acceptance. | User | open |
| Integration & Closure | Project Manager | Submit `fix: persist application patches in canonical HTML` against `development`. The PR describes root cause, transaction design, failure handling, security, tests and compatibility. Integrate after required checks and release the reservations. | — | open |

## Records

### Dependency and impact

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| Application cache consistency (PR #18) | Integrated baseline | Reuse `commitCache`; do not implement a second cache writer. | `e51e0e1` |
| `VibeOS/shell.html` | In scope | The current patch path sends changes to the sandboxed iframe but commits the unchanged `w.doc` with the patch conversation. | `e51e0e1` |
| `VibeOSTests/ApplicationCacheTests.swift` | Existing test harness | Drives the production shell with a fake bridge/model and the real disk store in a temporary directory. Validate suitability for runtime acknowledgments and restart. | `e51e0e1` |

### Transaction boundary

Apply the existing patch protocol to a detached candidate before touching the
runtime. Do not execute app scripts in the transformation. Acknowledge only the
matching request from the current iframe; reject stale, foreign, or missing
acknowledgments and restore the previous committed revision if runtime changes
cannot be completed safely. Leave the window mounted on success. Failed patch
text may be retained for diagnostics, but not as committed conversation history.
Ensure later model requests reflect the committed canonical source. A
runtime-only target is a rejection, not a reason to save stale source. Use a
bounded full-document fallback when appropriate and do not change user data
persistence or add disk acknowledgments.

### Verification

| # | Regression scenario |
|---|---|
| 1 | A valid patch updates the canonical source. |
| 2 | Multiple patches produce a deterministic result. |
| 3 | A later patch can target content created by an earlier patch. |
| 4 | An invalid selector leaves the original document unchanged. |
| 5 | A missing target is rejected. |
| 6 | Malformed patch data is rejected. |
| 7 | Failure of one patch rejects the entire collection. |
| 8 | Scripts, styles, and unrelated content stay intact. |
| 9 | Parsing does not execute application scripts. |
| 10 | Temporary runtime DOM state is not persisted as source. |
| 11 | A committed patch survives closing and reopening. |
| 12 | A committed patch survives restart and reopening from disk. |
| 13 | The canonical document and committed conversation stay consistent. |
| 14 | A runtime patch failure leaves the previous cache entry valid. |
| 15 | Stale and missing acknowledgments cannot commit a patch. |
| 16 | Runtime-only targets are rejected safely, with any fallback bounded. |
| 17 | Complete HTML updates still work. |

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|
