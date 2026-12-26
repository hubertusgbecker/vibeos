# Change Contract: Application cache consistency

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Architect@Crew1<br>
**Current blocker:** none<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Branch:** `fix/application-cache-consistency`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 | User | Project Manager | Approved the shared cache snapshot design and autonomous execution. |
| 2026-12-26 | Project Manager | Architect@Crew1 | The User checked Intent & Release at `e41cfe0`; assess impact and hand off the scoped Change through the crew. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** Reopen a generated app at its latest committed state without another model request.<br>
**Scope:** Use one validated cache commit for foreground generation, prefetch, full-document updates, repairs, and the existing patch-history save. Use independent conversation snapshots at commit and open. For patches, retain the last canonical document; do not serialize the patched DOM. Do not change the cache schema, version, or Swift bridge, or add a persistence acknowledgment protocol. An in-memory commit does not confirm disk persistence.<br>
**Observable outcome:** Regression tests show cache reuse after generation, full updates, repairs, prefetch, and restart; joining an in-flight prefetch does not duplicate requests; active history edits are isolated; and failed or truncated responses preserve valid snapshots.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Intent & Release | Project Manager | User checks the recorded scope, outcomes, branch, and mode. | User | checked @ e41cfe04b0c8a8c2b414d515078c0b92a580e694 |
| Architecture & Specification | Architect | Impact analysis records each affected Need and artifact; the cache snapshot and failure boundaries are specified. | Quality | open |
| Infrastructure Impact | Admin | Existing Swift protocol, test infrastructure, on-disk format, and CI impacts are assessed. | Quality | open |
| Implementation | Developer | One cache commit and independent snapshots cover the settled scope. | Quality | open |
| User Documentation | Technical Writer | The English changelog and affected documentation reflect cache behavior and persistence limitations. | Quality | open |
| Acceptance Testing | Tester | The eight requested scenarios and full test suite pass without live credentials. | Quality | open |
| User Validation | Quality | Presents verified behavior from Crew1 and requests acceptance. | User | open |
| Integration & Closure | Project Manager | The PR `fix: ensure consistent application cache commits` records cause, implementation, test results, compatibility, and limits; the checked Change is integrated and locks released. | — | open |

## Records

### Impact

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| `VibeOS/shell.html` | In scope | Foreground writes currently bypass memory, and cache hits share mutable history. | `3b7611d` |
| Swift cache bridge and store | Preserve interface | Use the established payload and disk format; no acknowledgment or atomic persistence change. | `3b7611d` |
| Patch completion | Retain legacy persistence scope | Record patch history with the unchanged canonical document; do not persist the live patched DOM. | `3b7611d` |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|
