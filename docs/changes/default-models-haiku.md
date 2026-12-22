# Change Contract: Haiku as default model, Sonnet for complex tasks

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none<br>
**Current blocker:** none<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/default-models-haiku`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 12:32 +0100 | Project Manager | Architect@Crew1 | User released the Contract (Intent & Release checked @ b850544). Start Architecture & Specification. |
| 2026-12-22 12:35 +0100 | Architect@Crew1 | Quality@Crew1 | Architecture & Specification done @ ea4ab5d. Model IDs checked against Anthropic docs; LiteLLM names unverified. Open for Project Manager: legacy `claude-sonnet-5-5` (Findings). Please check the Oracle. |
| 2026-12-22 12:45 +0100 | Quality@Crew1 | Admin@Crew1 | Architecture & Specification checked @ ea4ab5d. Model IDs verified on the Anthropic pages (`claude-haiku-5-5` Latest; `claude-sonnet-5-5` Legacy). Line references in Impact verified. Strict build exit 0. Start Infrastructure Impact. |
| 2026-12-22 12:55 +0100 | Admin@Crew1 | Quality@Crew1 | Infrastructure Impact done @ ebf4881. No CI, scheme, project, `.gitignore` or docs-build change is needed; `.env.example` is content only. Please check the Infrastructure Impact Goal. Implementation (Developer) is next. Removed the stray Surface table header under the ADR section. |
| 2026-12-22 12:58 +0100 | Quality@Crew1 | Developer@Crew1 | Infrastructure Impact checked @ ebf4881 (CI, scheme line numbers, .gitignore and docs build verified). Start Implementation of the model defaults. |
| 2026-12-22 12:50 +0100 | Quality@Crew1 | Technical Writer@Crew1 | Implementation checked @ 5cf3328. Host forwards the shell `model` to `modelOverride`; old model names gone; `.env.example` note says gateway names must match the gateway, not that they are verified. Start User Documentation. |
| 2026-12-22 12:52 +0100 | Quality@Crew1 | Tester@Crew1 | User Documentation checked @ 29a8277. README settings and model tip, `.env.example` note (gateway names must match the gateway, not verified) and the CHANGELOG entry under `### Changed` match the DDR. No stale model names outside the Contract. Start Acceptance Testing. |
| 2026-12-22 12:58 +0100 | Quality@Crew1 | Project Manager | Acceptance Testing checked @ 0053de6 (full-suite 36 of 36, routing checks 7 of 7). The pre-existing empty `VIBEOS_MODEL=` behaviour in `Host.boot` is out of this Change's scope, per the DDR. User Validation accepted by User @ 0053de6. Integration & Closure is next. |
| 2026-12-22 13:05 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ 5cf3328. Defaults, `DotEnv.setting`, Host injection, shell update model, tests, `.env.example`, README and CHANGELOG are in. Full suite 36 of 36 passed. Please check the Implementation Goal. |
| 2026-12-22 13:15 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ 29a8277. Reviewed README settings table and model tip, CHANGELOG entry (redundant "Changed:" prefix removed), and `.env.example` LiteLLM note (gateway names must match the gateway's configuration; not stated as verified). No stale model names outside the Contract. Strict Sphinx build exit 0. Please check the User Documentation Goal. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | released at closure |
| `development` | Project Manager | released at closure |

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
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ b850544 |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | checked @ ea4ab5d87e6d15ee77a45715f7ca2251d3ec92a7 |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | checked @ ebf48813e0e8cd64454da161ce5e1872b4488349 |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | checked @ 5cf332835c13180642afe77511b767ed975e5c13 |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | checked @ 29a82775ced8c1fb7706ad5bf24773207b923ab0 |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | checked @ 0053de6cb7cc494eff93a8f8ab513cc2af1b49f4 |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | accepted by User @ 0053de6cb7cc494eff93a8f8ab513cc2af1b49f4 |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done @ closure commit of PR #4 (squash merge into `development`) |

## Records

### Impact

Impact query: no start IDs, so no traversal. Command:
`.venv/bin/python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py <NEED_ID> --direction both --depth 2 --no-build`
(`.venv` Python 3.13 is needed). The ontology holds 0 Need instances. The strict
build (`.venv/bin/sphinx-build -b html docs docs/_build/html -W --keep-going`,
exit 0) writes 0 per-ID Need files, so the script exits 3 with `Needs data not available`.
No Need ID was reported, so no per-ID disposition is required. The artifacts
below were identified directly; they are not impact-tool evidence.

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| `VibeOS/AnthropicClient.swift` | changed | Default model `claude-haiku-5-5` (line 12, was `claude-haiku-4-5-20251001`); holds the two default constants | — |
| `VibeOS/Host.swift` | changed | `boot()` keeps reading `VIBEOS_MODEL`; reads `VIBEOS_MODEL_COMPLEX` through `DotEnv`; injects it as `window.VIBE_MODEL_COMPLEX`; header comment lists the new key | — |
| `VibeOS/DotEnv.swift` | changed | Adds the empty-value fallback helper used for both model settings; header comment lists the new key | — |
| `VibeOS/shell.html` | changed | `sendEvent` (update) adds `model: window.VIBE_MODEL_COMPLEX` to its request; `create-app` and `ai` send no `model` | — |
| `VibeOSTests/AnthropicClientTests.swift` | changed | Golden request expects the new default `claude-haiku-5-5` (line 76) | — |
| `VibeOSTests/DotEnvTests.swift` | changed | One test for the fallback helper: empty or unset gives the default, a value wins | — |
| `.env.example` | changed | `VIBEOS_MODEL` default line updated; `VIBEOS_MODEL_COMPLEX` line added; LiteLLM example uses both names | — |
| `README.md` | changed | Settings table rows for both variables with defaults; model tip (line 129) | — |
| `CHANGELOG.md` | changed | Unreleased entry for the default model and the new variable | — |
| `VibeOS/SystemPrompt.swift` | no change | Prompt text does not name a model | — |
| `VibeOS/Persistence.swift` | no change | The `vibeos.model` UserDefaults fallback stays as is (Scope: excluded) | — |
| `VibeOS.xcodeproj` | no change | No file is added or removed | — |
| `.github/workflows` (CI) | no change | Tests run without `.env`; the golden test's new default is in the code, not the workflow | — |


### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|
| Models are chosen per request. `create-app` and `ai` send no `model` field and use the host's `VIBEOS_MODEL`. The shell's update (`sendEvent`) sends `model: window.VIBE_MODEL_COMPLEX`. The host forwards it as `modelOverride`, as today. No protocol or client change. | The host already accepts a per-request model; the shell needs only one field. | — |
| The host injects `window.VIBE_MODEL_COMPLEX` in the same user script as the other globals, with the value already resolved (setting or default). | The shell never reads settings; the host resolves them in one place, as for `VIBE_CONC`. | — |
| Default model names are defined once in `AnthropicClient` (`defaultModel = "claude-haiku-5-5"`, `complexModel = "claude-sonnet-5-5"`). `Host` and the tests use these names. | One place per default; the golden test checks the same value. | — |
| Model names verified. `claude-haiku-5-5` is the Claude API ID of Claude Haiku 5.5 ("Latest", released 2026-10-07, retirement not sooner than 2027-10-07), per [Models overview](https://platform.claude.com/docs/en/models/overview) and [Haiku 5.5 page](https://platform.claude.com/docs/en/models/haiku-5-5/overview). `claude-sonnet-5-5` is the Claude API ID of Claude Sonnet 5.5, status "Active (legacy)", released 2026-09-28, retirement not sooner than 2027-09-28, per [Sonnet 5.5 page](https://platform.claude.com/docs/en/models/sonnet-5-5/overview). The current Sonnet is `claude-sonnet-5-6`. LiteLLM gateway names: NOT verified. They depend on the gateway's `model_list`, which this Architect cannot read. The User must check the gateway. | Anthropic's own docs confirm both IDs for the API. The gateway is outside this environment. | — |
| `claude-sonnet-5-5` is legacy. Keeping it is an open decision for Project Manager and User; see Findings. This Architect keeps the Intent's name. | Scope is fixed by the Intent. | — |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| Default `VIBEOS_MODEL` is `claude-haiku-5-5`; default `VIBEOS_MODEL_COMPLEX` is `claude-sonnet-5-5`. | Intent: the fast model by default, the stronger one for updates. | — |
| `VIBEOS_MODEL_COMPLEX` is read with `DotEnv.merged()` through a helper `DotEnv.setting(_:in:default:)`. The helper returns the value unless it is missing or empty; then the default. `VIBEOS_MODEL` keeps its current chain in `Host.boot()` (the `.env`, then the UserDefaults value, then the `AnthropicClient` default). Its empty value keeps today's `!m.isEmpty` rule. | The complex setting is new, so it gets the helper. Changing `VIBEOS_MODEL` handling is out of scope. | — |
| The shell update request (`sendEvent`) adds `model` only for updates. `create-app` (`start`, `prefetchPump`) and `ai` send none. | Intent: the kind of task decides the model. Only one place sends a model override. | — |
| `window.VIBE_MODEL_COMPLEX` is always set (default filled in by the host), so `sendEvent` needs no fallback. | The shell has no fallback of its own. | — |
| Tests: `AnthropicClientTests` golden default changes to `claude-haiku-5-5`. One `DotEnvTests` case covers the helper: unset and empty give the default, a value wins. Host wiring and the shell path are checked by the Tester. | New behavior gets one focused test; the helper is pure and testable. | — |
| `.env.example`: `VIBEOS_MODEL` default line shows `claude-haiku-5-5`; `VIBEOS_MODEL_COMPLEX` shows `claude-sonnet-5-5`, commented, like the other settings. The LiteLLM example shows `VIBEOS_MODEL=claude-haiku-5-5` and `VIBEOS_MODEL_COMPLEX=claude-sonnet-5-5`, with a note that gateway model names must match the gateway's configuration. | Copying the file keeps defaults; the LiteLLM example stays consistent with the new defaults. The gateway names are unverified (see ADR). | — |
| README settings table: `VIBEOS_MODEL` row (model for new apps and AI calls, default `claude-haiku-5-5`); new `VIBEOS_MODEL_COMPLEX` row (model for changes to an existing app, default `claude-sonnet-5-5`). The model tip (line 129) reads: set `VIBEOS_MODEL` to a larger model, for example `claude-sonnet-5-6`, which is the verified current Sonnet ID. | The tip example must not name a legacy model. `claude-sonnet-5-6` is verified in the ADR. | — |

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `.github/workflows/ci.yml` | no change | Runs `xcodebuild test` with no `VIBEOS_*` variable and no `.env` on the runner. The new default is in code (`AnthropicClient`), so the golden test in CI sees it with no workflow change. | — |
| `VibeOS.xcodeproj/xcshareddata/xcschemes/VibeOS.xcscheme` | no change | `VIBEOS_ENV_FILE` is set only in `LaunchAction` (the variable is at line 65; `EnvironmentVariables` lines 63–69; `LaunchAction` lines 43–70). `TestAction` (lines 25–42) is unchanged. `VIBEOS_MODEL_COMPLEX` needs no scheme entry: its default is in code and `.env` can set it. | — |
| `VibeOS.xcodeproj` (`project.pbxproj`) | no change | No source or test file is added or removed. The branch diff against `5179884` adds only the Contract. | — |
| `.gitignore` | no change | `.env` is ignored (line 1). `.env.example` stays tracked. | — |
| `docs/conf.py`, Sphinx build (`sphinx-build -W`) | no change | The build reads `docs/` only. No file under `docs/` includes `README.md` or `CHANGELOG.md`. | — |
| `.env.example` | no tooling change | Read by no tool, workflow or script. Referenced by `README.md` (line 77) and `CONTRIBUTING.md` (line 8, still accurate). Content is an Implementation task. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Developer | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'` (full suite) | `TEST SUCCEEDED`; 36 of 36 passed (`DotEnvTests` 7, `PersistenceTests` 13, `AnthropicClientTests` 16) | 5cf3328 |
| Developer | `grep` for `claude-haiku-4-5-20251001`, `claude-sonnet-4-6` and `claude-sonnet-5-5` in Swift, HTML and Markdown files | Old names gone; `claude-sonnet-5-5` only as the new `VIBEOS_MODEL_COMPLEX` default | 5cf3328 |
| Developer | `node` `vm.Script` parse of the `<script>` blocks of `VibeOS/shell.html` | Parses | 5cf3328 |
| Developer | Not run: the running app (a new app uses Haiku; an update sends Sonnet; `.env` changes apply without a rebuild). Tester checks these per the Acceptance Testing Goal. | — | — |
| Tester | Full-suite gate at 0053de6: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'`. | `TEST SUCCEEDED`; 36 of 36 passed. | 0053de6 |
| Tester | Model routing checks: the real `start`, `prefetchPump`, `sendEvent` and `post` from `VibeOS/shell.html` run against a stub bridge; 7 cases. Open an app and prefetch: no `model` field, so the client default applies. Update: sends the host's `VIBE_MODEL_COMPLEX`, `claude-sonnet-5-5` by default. Static: the `ai` post (`shell.html` line 674) sends no `model` field. Scratch script, not committed. | 7 of 7 pass. | 0053de6 |
| Tester | Code-read walkthroughs (not run in the app): (1) no setting: create and `ai` use `claude-haiku-5-5` (`AnthropicClient.defaultModel`, checked by `AnthropicClientTests`); update sends `claude-sonnet-5-5`. (2) `VIBEOS_MODEL=X` in `.env`: `Host.boot` sets the client model, so create and `ai` use X; updates still send Sonnet. (3) `VIBEOS_MODEL_COMPLEX=Y` in `.env`: `Host` injects Y, so updates send Y; create and `ai` are unchanged. (4) `VIBEOS_MODEL_COMPLEX=` (empty) in `.env`: `DotEnv.setting` gives Sonnet. (5) `VIBEOS_MODEL=` (empty) in `.env`: the client keeps Haiku (empty guard in `Host.boot`). (6) Real environment wins over `.env` for both keys (`DotEnv.merged`). | Pass by code reading. Running-app behavior belongs to User Validation. | 0053de6 |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 0 | Info | Intent & Release | Project Manager | Dependency resolved: PR #3 (Change `prefetch-app-desktop-icons`) is merged into `development` at `5179884`, so this Change builds on `.env.example`, `README.md` and `CHANGELOG.md` as they are there. This PR targets `development`. | — |
| 0 | Info | Intent & Release | Project Manager | Model names are used as the User gave them (`claude-haiku-5-5`, `claude-sonnet-5-5`). The README today shows names with a date or a dot version (`claude-haiku-4-5-20251001`, `claude-sonnet-4-6`). The Architect checks that the new names are valid for the Anthropic API and for the LiteLLM gateway in `.env.example`, and records the result in the ADR. | — |
| 1 | — | Architecture & Specification | Architect | Names verified for the Claude API (ADR). `claude-haiku-5-5` is the current Haiku. `claude-sonnet-5-5` is "Active (legacy)", with the current Sonnet at `claude-sonnet-5-6`. The LiteLLM gateway names could not be verified from this environment. The User must check them. | — |
| 1 | minor | Architecture & Specification | Project Manager | Decision needed for Project Manager and User: keep `claude-sonnet-5-5` (the Intent's name, legacy, retirement not sooner than 2027-09-28) or switch to `claude-sonnet-5-6` (current, same $2 / $10 price). The Architect did not change the name. | — |
| 2 | Low | Architecture & Specification | Quality | Checked @ ea4ab5d. Model IDs verified; Impact line references verified. Structural nit for Admin: an empty `| Surface | Change or assessment | Rationale | Commit |` table header sits under the ADR section with no heading; it belongs under `### Infrastructure & Tooling`, which Admin fills. No Oracle failure. | — |
| 2 | — | Architecture & Specification | Quality | Closed: the stray Surface table header under the ADR section is removed by Admin in ebf4881. | ebf4881 |
| — | — | Architecture & Specification | Project Manager | Closed by Project Manager: keep `claude-sonnet-5-5`, the User's name in the Intent. It is valid and retires not before 2027-09-28. The newer |
| 3 | Info | Acceptance Testing | Tester | `Host.boot` (`VibeOS/Host.swift` line 64) uses `DotEnv.merged()["VIBEOS_MODEL"] ?? defaults…`. An empty `VIBEOS_MODEL=` in `.env` wins over the UserDefaults value and is then ignored, so the client keeps Haiku. Nothing in the code writes `vibeos.model`, so no behavior changes today. Decide whether to treat empty as unset, as `DotEnv.setting` does for the complex model. | — | `claude-sonnet-5-6` exists; the User keeps `claude-sonnet-5-5` by choice and can set `VIBEOS_MODEL_COMPLEX=claude-sonnet-5-6` without a code change. Open limit: the LiteLLM gateway model names are not verified and the User must check them. The Intent is unchanged. | — |
| 4 | — | Integration & Closure | Project Manager | Statistics recorded in `.syspilot/stats/default-models-haiku-stat.md` (local, ignored by Git): 170 model calls, 377.8 AIU, 21 minutes wall clock from the start gate; 12% of AIU before the first handover to Quality. PR #4 is squash-integrated into `development`. Locks `Crew1` and `development` are released at closure. Open limit for the User: the LiteLLM gateway model names are not verified. | — |
