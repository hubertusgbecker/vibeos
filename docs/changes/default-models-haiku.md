# Change Contract: Haiku as default model, Sonnet for complex tasks

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Project Manager<br>
**Current blocker:** Crew1 is held by the Change `prefetch-app-desktop-icons` until it is integrated. The crew starts after that Change closes and this Contract is released by the User.<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/default-models-haiku`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | not held (held by `prefetch-app-desktop-icons`) |
| `development` | Project Manager | not held |

## Intent

**User story:** As a VibeOS user, I want every app to be made with the fast and
cheap model `claude-haiku-5-5` by default, and the stronger model
`claude-sonnet-5-5` only when a task is more complex, so that VibeOS stays fast
and low in cost and still gives good results where it matters.<br>
**Scope:**

- Included: the default model is `claude-haiku-5-5` everywhere a default is set
  or shown. This covers `VibeOS/AnthropicClient.swift` (today
  `claude-haiku-4-5-20251001`), `.env.example` (today `claude-sonnet-5-5`), the
  README settings table and its model tip (today `claude-sonnet-4-6`), the
  comments in `VibeOS/Host.swift` and `VibeOS/DotEnv.swift`, and the test that
  expects the old default.
- Included: the stronger model is `claude-sonnet-5-5`. It is set by a new
  variable `VIBEOS_MODEL_COMPLEX`, with the default `claude-sonnet-5-5`. It is
  read through `DotEnv.merged()` like `VIBEOS_MODEL`, so it also works from
  `.env`.
- Included: the model is chosen by the kind of task. `create-app` (a new app)
  and `ai` (an AI call from inside an app) use `VIBEOS_MODEL`. An update of an
  existing app (the shell mode `update`, sent by `sendEvent`) uses
  `VIBEOS_MODEL_COMPLEX`. The shell passes the choice to the host with the
  existing per request `model` field, which the host already forwards as
  `modelOverride`.
- Included: when the User sets `VIBEOS_MODEL` to another model, all `create-app`
  and `ai` tasks use it. The User keeps full control by setting both variables
  to the same value.
- Included: `.env.example`, README and CHANGELOG list both variables with their
  defaults.
- Excluded: automatic detection of complexity by size or content, a retry with
  a stronger model after an error (the shell has no retry path today), changes
  to the API client protocol, the system prompt, caching, and the model setting
  stored in `UserDefaults`.

**Observable outcome:** With no model setting, a new app is made with
`claude-haiku-5-5` and an AI call from an app uses `claude-haiku-5-5`. A change
to an existing app is sent with `claude-sonnet-5-5`. Setting `VIBEOS_MODEL` or
`VIBEOS_MODEL_COMPLEX` in `.env` changes the model for its tasks without a
rebuild. `.env.example` and the README show both variables with their defaults.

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

Impact query: not run yet. The Architect runs the impact skill script. The
ontology holds no Needs yet, so the Architect also records the affected files
directly: `VibeOS/AnthropicClient.swift`, `VibeOS/Host.swift`,
`VibeOS/DotEnv.swift`, `VibeOS/shell.html`, `.env.example`, `README.md`,
`CHANGELOG.md`, `VibeOSTests/AnthropicClientTests.swift` and
`VibeOSTests/DotEnvTests.swift`.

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
| 0 | Info | Intent & Release | Project Manager | Dependency: this Change is stacked on `feature/prefetch-app-desktop-icons` (PR #3), because both change `.env.example`, `README.md` and `CHANGELOG.md`. Retarget this PR to `development` after PR #3 is merged. | — |
| 0 | Info | Intent & Release | Project Manager | Model names are used as the User gave them (`claude-haiku-5-5`, `claude-sonnet-5-5`). The README today shows names with a date or a dot version (`claude-haiku-4-5-20251001`, `claude-sonnet-4-6`). The Architect checks that the new names are valid for the Anthropic API and for the LiteLLM gateway in `.env.example`, and records the result in the ADR. | — |
