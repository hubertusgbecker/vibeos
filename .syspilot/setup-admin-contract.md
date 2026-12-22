# Tool Development Admin Setup

**Status:** closed<br>
**Definitions:** inline below<br>
**Contract owner:** Admin<br>
**Current responsibility:** none<br>
**Current blocker:** none<br>
**Target project root:** {path}<br>
**Flight profile:** `tool-dev`<br>

## Definitions

- **Source:** Bootstrap's `.syspilot/bootstrap.md` contains the Setup Decision
  Records. This Contract is the committed `.syspilot/setup-admin-contract.md`
  copied from the selected profile's `entry`.
  Core license assets come from the pinned Core commit. The profile's
  `profile.toml` defines its Card, entry and installable Contracts. Detailed
  installation and preservation requirements are in
  `docs/syspilot/requirements/req_setup.rst` in the pinned Core source.
- **Status:** `open` is pending, `done @ <sha>` cites the Owner's evidence
  commit, `checked @ <sha>` records the named checker's acceptance, `reopened`
  records a finding, and `n/a` requires a reason. The Contract is `active`,
  `blocked` with a concrete blocker, or `closed` after Project Manager's ACK.
  Preserve the Setup branch and existing project files for recovery.
- **Plan:** Inspect the target, configured Actor folder, session tools, local
  and remote branches, occupied and ignored destinations, and the clean-tree
  state. Missing required file, terminal, Actor or messaging tools are explicit
  blockers with enablement guidance. Run pre-write `git check-ignore` for
  `.github/instructions/`, `.syspilot/LICENSE` and conditional
  `.syspilot/NOTICE`. An audited,
  platform-appropriate script uses the same operations for `--dry-run` and
  execution; the dry run reports all creates, retains, collisions, approved
  integrations, verification and blockers before confirmation.
- **Plan defaults:** Propose the project folder name, existing release trunk
  and `development` integration branch, or `main` and `development` for a new
  repository. Single-branch mode is an explicit User choice. Inspect each
  remote: use a local integration branch, track an agreeing remote-only
  branch, or create it from the release branch only when absent. Conflicting
  remotes or unresolved collisions block. Default to every Contract in
  `profile.toml`; `contract-documents.md` and `change.md` are mandatory.
  Preserve existing coding guidelines or propose
  `scaffold/coding-guidelines.md`. Record project name, branches, Contracts,
  guidelines, toolchain, collisions, additive integrations and authorization
  for execution, commit, merge, Crew1 sync and handoff in one plan. Commit
  the plan for the User's single confirmation (`checked @ <plan-sha>`).
  Material changes require approval of the revised committed plan.
- **Tools and documentation:** The plan identifies Python 3.13+, `uv` and
  Sphinx-Needs 4.1.0+, their paths and versions, and any installation method
  and destination. Reuse suitable environments; authorize additions before
  installation and verify them in a fresh process. Preserve an existing
  ontology and documentation environment independently; otherwise install the
  profile ontology and neutral documentation scaffold. Use a literal
  `needs_from_toml` binding only with a supported version, and approve existing
  documentation integrations additively. Provision or reuse the Crew1
  environment from a reproducible source without changing a preserved main
  environment; record its executable and version before verification.
- **Installation:** Install the approved profile role cards, Contracts and
  generated registries in project-named folders, coding guidelines, instructions
  in `.github/instructions/`, all profile skills in
  `<jarvis-actors-folder>/skills/`, and ignored `.syspilot/stats/`. No profile
  skills go in `.github/skills/`. Substitute confirmed branch placeholders only
  in `change.md` and `release.md`; keep `model-considerations.md` unchanged.
  Retain identical files; differing release-owned license assets block and other
  differing destinations require approved integration. Ignored required outputs
  block without an approved policy change. Preserve both Setup records outside
  the installed Contracts.
- **Baseline:** `.syspilot/project.toml` records `schema_version = 1`,
  `source_repo`, `source_tag`,
  `source_commit`, `flight_profile = "tool-dev"`, `project_name`,
  `release_branch`, `integration_branch`, `installed_contracts` and
  `baseline_status`. Copy the pinned `LICENSE` and conditional `NOTICE` to
  `.syspilot/`, preserving root license files. The baseline stays `preparing`
  until Continuation, the User-checked Setup Plan, Project Installation and
  Actors, Crew & Resources are complete and verification evidence is satisfied.
  Verification & Baseline sets it to `verified`; a later integration failure
  blocks handoff without reverting it.
- **Actors and resources:** Create or retain root Admin, Project Manager and
  Research, plus Architect, Admin, Developer, Technical Writer, Tester and
  Quality in the `Crew1` worktree. Created Actor summaries are the profile
  seeds rendered as single lines (`../skills` for root, `../../skills` for
  crew). Replace a newly created Admin's temporary context with its seed; a
  pre-existing Admin self-checks its role-card reference. Inspect other
  pre-existing memory read-only and request consent before onboarding an Actor
  with missing references. Verify each Actor's enclosing worktree and
  ignore state; add `.github/agents/` to the target `.gitignore` unless
  tracked. Declare compatible `Crew1`, release and integration branch, and
  `release-slot` resources without acquiring them. Verify registered Actor
  addresses and the Crew1 worktree separately. Stage 2 creates Actors through
  `jarvis_createActor` without an `initialMessage` or explicitly opening chats.
  Disclose and leave `jarvis.actors.openSessionOnCreate` unchanged; a chat
  opened by Jarvis under the effective setting does not block Setup. Do not edit
  other Actors' memory or model settings. Root Actor manual creation may be
  offered when the tool is missing, with name-by-name User confirmation;
  missing Crew1 creation requires `#jarvis_core_createActor` in the open
  workspace and blocks continuation.
- **Verification and integration:** Verify source integrity, declared output
  inventory, installed structure, Actor registration and project preservation.
  The allowed changes are the two Setup records, recorded Bootstrap Jarvis
  side effects, declared outputs and approved integrations. Record the strict
  documentation warning count; it must be zero. After Verification & Baseline
  is done and the record agrees with the baseline, commit and merge into the
  confirmed integration branch, leaving a distinct release branch untouched.
  Verify committed license assets, sync Crew1 to the integrated detached commit
  and run the target strict build there with zero warnings.
- **Handoff:** Record the integrated state, Crew1 sync evidence and handoff
  summary in a pre-transfer commit. Mark Handoff Readiness `done @ <sha>`
  using that evidence commit, set `Current responsibility` to Project Manager
  and append the Handover log in one commit on the integration branch. Send
  `Installation complete, welcome to this project`
  with profile, branches, installed Contracts, selected ontology and path,
  and a request for Project Manager to review ontology fit. On send failure,
  preserve the transfer commit and provide the User the manual chat, record
  path and refresh route. Report sent/awaiting until Project Manager refreshes
  context, verifies the transfer and readiness, records `checked @ <sha>` in
  its ACK commit and closes the Contract.

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 08:09 +0100 | Admin | Project Manager | Verified tool-dev setup and synchronized Crew1; review ontology fit. |
| 2026-12-22 09:01 +0100 | Project Manager | none | ACK of Handoff Readiness at d79fe96; Contract closed; ontology fit reviewed. |

## Intent

Install the selected Tool Development profile and transfer the verified project
and Crew1 to Project Manager.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Continuation** | Admin | Admin's context and role are refreshed; the Bootstrap handover, Setup Decision Records and this record agree; acknowledgement is committed before other target writes. | — | done @ 62afb8cf46d5f0b361275e026dab3665f431b0ca |
| **Setup Plan** | Admin | Preflight, execution-path dry run, dispositions and authorization scope are recorded in a reviewable consolidated plan. | User | checked @ 6c2f4ad62848ca1b293b66563e4e52a59a03721e |
| **Project Installation** | Admin | The approved profile inventory is installed and matches the plan and pinned sources. | — | done @ 30f450f781b10ade638097c59a9547b0b70219f7 |
| **Actors, Crew & Resources** | Admin | The declared Actors, Crew1 and resources are established; seeds, existing memory and ignore boundaries are verified. | — | done @ 30f450f781b10ade638097c59a9547b0b70219f7 |
| **Verification & Baseline** | Admin | Integrity, inventory, preservation and the zero-warning documentation build pass; the verified baseline agrees with this record. | — | done @ 80a244f26e30a41926cf90e01b6e28704dd287bf |
| **Integration & Crew1 Sync** | Admin | The approved outputs are integrated, committed license assets verified, and Crew1 synced with a zero-warning build. | — | done @ d79fe96515703adbdb2833ac89e9e5a9605af84b |
| **Handoff Readiness** | Admin | Verified Setup is integrated, Crew1 is synchronized, and the handoff summary is recorded. | Project Manager | checked @ d79fe96515703adbdb2833ac89e9e5a9605af84b |

## Records

### Continuation acknowledgement

Admin reviewed its context and the pinned Admin role card, and verified the
handover at `963c353`, the Setup Decision Records, the `tool-dev` profile and
this Contract against Syspilot v0.13.0 commit
`28fe097b15cfb40fc6d00ea75d33d77427ec427f`. Admin accepts Stage 2.

### Setup Plan

The User confirmed project name `VibeOS` (repository folder `vibeos`),
selected all five profile Contracts, and approved the initial plan at
`7e1ac83259874148c177ebe185bed3f609d0ad1b`, then approved the revised
dependency plan at `6c2f4ad62848ca1b293b66563e4e52a59a03721e`.

**Source and preflight.** Use `enthali/syspilot` tag `v0.13.0`, commit
`28fe097b15cfb40fc6d00ea75d33d77427ec427f`. All 44 downloaded profile and
license blobs match the pinned Git tree. There is no source `NOTICE`. The
repository has no existing documentation configuration, ontology, project
environment, coding-guidelines file or Crew1 worktree. The only existing Actor
is root Admin; no resources are declared. Admin's handoff was committed at
`62afb8cf46d5f0b361275e026dab3665f431b0ca`.

**Branches.** Use existing local `main` for releases and `development` for
integration; keep `main` unchanged and merge the setup branch into
`development`. The remote API reports both remote branches at
`43cd784c90ab9dec81fe2790edbc512de953ab3d`; local `development` includes the
separately committed Bootstrap resource log. SSH remote inspection failed,
so no push is authorized or assumed.

**Inventory and preservation.** Install all eight role cards and the five
selected Contracts in `docs/VibeOS Actors/` and `docs/VibeOS Contracts/`;
install the profile ontology in `docs/VibeOS Ontology/`, the supplied coding
guidelines at `docs/coding-guidelines.md`, a neutral documentation scaffold,
the profile instruction under `.github/instructions/`, all six skills under
`.jarvis/actors/skills/`, `.syspilot/LICENSE`, a preparing
`.syspilot/project.toml`, and ignored `.syspilot/stats/`. Keep both Setup
records, root license, existing workflows and all unrelated files. Bind only
the release and integration branch placeholders in `change.md` and
`release.md`; retain `model-considerations.md` unchanged.
Add `docs/constraints.txt` with `sphinx-needs==6.0.0`, preserving the copied
profile requirements file unchanged.

**Ignore integration.** `.github/instructions/` is currently ignored, so
installation is blocked without an approved policy change. Add rules that
unignore only `syspilot.contract-handling.instructions.md` while keeping the
existing Jarvis instructions ignored. Add rules for generated
`.github/agents/`, local Actor folders and messages, `.venv/`,
`.syspilot/stats/` and `docs/_build/`, while keeping profile skills trackable.
Preserve the existing untracked Admin metadata and Jarvis messages, and the
already tracked resource log; record the log's setup side effects separately.

**Toolchain.** Git is 2.54.0; `/opt/homebrew/bin/uv` is 0.13.7; existing
`/Users/HUB6ST6/.local/share/uv/python/cpython-3.13-macos-aarch64-none/bin/python3.13`
is 3.13.14. Python 3.13+, uv and Sphinx-Needs 4.1.0+ are required;
Sphinx-Needs is absent from that Python. Create project `.venv` and
`vibeos.worktrees/Crew1/.venv` using uv and the existing Python, and install
the pinned profile's `scaffold/requirements.txt` from the package index into
each, constrained by `docs/constraints.txt`. Do not install host Python or
modify a preserved environment. Verify each environment's executable and
Sphinx-Needs version in a fresh process. Run
`.venv/bin/sphinx-build -b html docs docs/_build/strict -W --keep-going` in
each checkout and require zero warnings. Unconstrained Sphinx-Needs 9.4.0,
8.0.0 and 7.0.0 produced deprecation warnings for the shipped ontology;
6.0.0 with Sphinx 8.2.3 passed a fresh strict build with zero warnings.

**Actors and resources.** Retain root Admin; create root Project Manager and
Research and the six Crew1 Actors Architect, Admin, Developer, Technical
Writer, Tester and Quality through Jarvis with rendered profile seeds, no
initial messages and no model changes. Create Crew1 detached through Jarvis;
declare `Crew1`, `development`, `main` and `release-slot` resources without
acquiring them. Verify actor registration, actual metadata paths, ignore state
and registered worktree independently. After installing its role card, Admin
replaces its own temporary context with its rendered profile seed. Jarvis
0.42.0 defaults
`jarvis.actors.openSessionOnCreate` to true; the effective profile value was
not established, so creation may open chats. Leave that setting unchanged.

**Dry run and authorization.** The session installer at
`/Users/HUB6ST6/.copilot/session-state/c8a08ef4-6e09-4a7e-bc09-5c8bc32419bd/files/syspilot_installer.py`
has SHA-256
`0359b319344df3a02451543fbe8f3c8e793d12f850ffe92ff6b55fa82e8c7e9d`.
Its revised same-path dry run reported the installed files as retained and
`docs/constraints.txt` as a new file, with no differing destinations; six
focused tests passed. Recheck the installer digest, source blobs and destination
state before applying it.
The User's plan check authorizes the listed filesystem changes, environment
provisioning, Actor and resource creation, verification commits, local merge,
Crew1 sync and Project Manager handoff.

### Project Installation

Profile inventory and approved ignore integration were committed at
`31ebf7c11ebe458e46d1e444447665c020583554`. The revised installer dry run
retained every installed destination byte-for-byte; source profile and license
matched all 44 pinned Git blobs. The root license and unrelated ignored Jarvis
instructions remain unchanged.

### Actors, Crew & Resources

Jarvis created root `Project Manager` and `Research`, and `Architect`,
`Admin`, `Developer`, `Technical Writer`, `Tester` and `Quality` at `Crew1`;
root `Admin` was created at Bootstrap. `jarvis_listActors` registered all nine.
Their metadata directories are `.jarvis/actors/<role>` for root and
`.jarvis/actors/Crew1/<role>` for crew; all resolve to the main checkout and
are ignored there. All nine context paragraphs match the rendered seeds.
Registration does not establish a live session's working directory.

`git worktree list` reports `vibeos.worktrees/Crew1` as detached. Resources
`Crew1`, `development`, `main` and `release-slot` were declared with no
holders. Crew1's Python is
`/Users/HUB6ST6/Projects/GitHub/hubertusgbecker/vibeos.worktrees/Crew1/.venv/bin/python`;
it reports Sphinx-Needs 6.0.0 and Sphinx 8.2.3.

### Verification & Baseline

Sphinx-Needs 9.4.0 produced three deprecation warnings. A fresh strict build
with Sphinx-Needs 6.0.0 and Sphinx 8.2.3 succeeded with zero warnings; the
reproducible constraint was approved in the revised plan.
The approved command `.venv/bin/sphinx-build -b html docs docs/_build/strict
-W --keep-going` succeeded in the main checkout with zero warnings. The
profile's original requirements file is byte-identical to its source.

### Integration & Crew1 Sync

The verified Setup was fast-forwarded into `development` at
`5d090f51ebc6fd48f8177819c4f2104caa18671f`; `main` remains
`43cd784c90ab9dec81fe2790edbc512de953ab3d`. The integrated `.syspilot/LICENSE`
matches the pinned source. Crew1 is detached at the integrated commit and its
approved strict documentation build succeeded with zero warnings.

### Handoff Readiness

Transfer `tool-dev` on `development`, with releases on `main`, to Project
Manager. All five Contracts are installed under `docs/VibeOS Contracts/`;
the project-owned seven-type ontology is `docs/VibeOS Ontology/ontology.toml`.
Ask Project Manager to review the ontology's fit with VibeOS.

### Project Manager acknowledgement

Project Manager refreshed its context and role card, and verified the transfer
at `c944b15` (Current responsibility: Project Manager; Handover log entry
present). Verified at `d79fe96`: the cited commits `5d090f5`, `80a244f` and
`62afb8c` are on `development`; `git status` is clean for tracked files; the
five Contracts, eight role cards, ontology and six skills are installed; and
`.syspilot/project.toml` reads `baseline_status = "verified"`. A fresh strict
build (`.venv/bin/sphinx-build -b html docs docs/_build/... -W --keep-going`)
exits 0 with no warnings, and `docs/conf.py` loads `VibeOS Ontology/ontology.toml`.
Handoff Readiness is checked at `d79fe96`; this ACK closes the Contract.

Open observations for Admin, not blocking closure: `.jarvis/resourcelogs/2026-12-22.jsonl`
is untracked; `.syspilot/stats/` and `docs/_build/` are ignored, as planned.

### Ontology fit review (Project Manager)

Verdict: **fits VibeOS; adopt**, subject to the User's decision. Reasons:

- VibeOS is a Swift macOS app with XCTest suites (`VibeOSTests/`) and a Sphinx
  docs site. The `req` → `design` → `vc` chain maps to specifications and tests,
  and the `realized_by` option points to Swift sources such as `VibeOS/Host.swift`,
  which the seven-type ontology supports without code-level tracing.
- The mandatory-link warnings in `ontology.toml` apply only to Needs that exist.
  The docs contain no Needs yet, so the strict build stays clean now and the
  first Change can introduce the graph.

Conditions and gaps, for a normal Change to address (ontology changes go
through Change per `docs/VibeOS Ontology/ontology.md`):

1. Exactly one `root` is required by the ontology but not enforced by any
   warning. The first Change adding a `story` must also add the single `root`.
2. VibeOS generates apps with a language model at runtime. Requirements on
   generated app behaviour are non-deterministic, so their `vc` needs a defined
   check, and `ac` (human-judged) carries most of that weight.
3. `ontology.toml` line 3 describes itself as an "Example ontology". For a
   project-owned ontology this text is misleading and should be corrected.

Decision owner: User (adoption); Project Manager proposes the first Change.
