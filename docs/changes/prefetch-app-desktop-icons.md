# Change Contract: Desktop icons for prefetch apps

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Architect<br>
**Current blocker:** none<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/prefetch-app-desktop-icons`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 09:16 +0100 | Project Manager | Architect@Crew1 | User released the Contract (Intent & Release checked @ 0c6e245). Start Architecture & Specification. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** As a VibeOS user, I want a desktop icon for every app in the
prefetch list, so that I can start each app directly from the desktop. I also
want all standard settings listed in `.env.example`, so that I can see and
change them quickly.<br>
**Scope:**

- Included: the apps in the effective prefetch list, which is `VIBEOS_PREFETCH_APPS`
  when it is set and the built-in default list otherwise. Each app gets one
  desktop icon. The icon opens the app like the existing desktop icons do (double
  click), and uses the prefetched app when it is ready.
- Included: `.env.example` lists every standard `VIBEOS_*` variable with its
  default value and a short comment, so a user can read and change them in one
  place.
- Included: `VIBEOS_PREFETCH`, `VIBEOS_PREFETCH_APPS`, `VIBEOS_CONCURRENCY` and
  `VIBEOS_AUTOOPEN` take effect when set in a `.env` file. Today
  `VibeOS/Host.swift` reads them only from the real process environment, so an
  entry in `.env.example` would have no effect. This is part of the Change
  because the `.env.example` goal is not met without it.
- Included: README and CHANGELOG match the new behavior.
- Excluded: a new icon design, new apps, and changes to how apps are generated
  or cached.

**Observable outcome:** After start, the desktop shows one icon for each app in
the effective prefetch list. A double click on an icon runs that app. A value
set in `.env` for any of the four variables above changes the behavior without
a rebuild. `.env.example` shows all standard variables with their defaults.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ 0c6e245e9f409d70132fa7b3479421d8b8f4a3c1 |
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
directly: `VibeOS/shell.html`, `VibeOS/Host.swift`, `VibeOS/DotEnv.swift`,
`.env.example`, `README.md`, `CHANGELOG.md` and the tests in `VibeOSTests/`.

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
| 0 | Info | Intent & Release | Project Manager | Open for the Developer to decide in a DDR: the example values now in `.env.example` (local LiteLLM URL and model) differ from the app defaults. Keep them, or switch to the defaults and show the LiteLLM values as comments. | — |
| 0 | Info | Intent & Release | Project Manager | The User chose a double click, as described. The User released the Contract with `approve`. | — |
