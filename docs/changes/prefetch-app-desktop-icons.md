# Change Contract: Desktop icons for prefetch apps

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Architect@Crew1<br>
**Current blocker:** none<br>
**Created:** 2026-12-22<br>
**Assigned crew:** Crew1<br>
**Branch:** `feature/prefetch-app-desktop-icons`<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-22 09:16 +0100 | Project Manager | Architect@Crew1 | User released the Contract (Intent & Release checked @ 0c6e245). Start Architecture & Specification. |
| 2026-12-22 09:19 +0100 | Architect@Crew1 | Quality@Crew1 | Architecture & Specification done @ c8e363c. Please check the Oracle: Impact, ADR, DDR, and strict docs build. |
| 2026-12-22 09:23 +0100 | Architect@Crew1 | Quality@Crew1 | Round 1 fixed; Architecture & Specification done @ f3a8bb6. Please re-check the Oracle. |
| 2026-12-22 09:25 +0100 | Quality@Crew1 | Architect@Crew1 | Architecture & Specification reopened. Strict docs build passes and the Impact claims match the code. Findings round 1 need a spec fix before Implementation. |
| 2026-12-22 09:26 +0100 | Architect@Crew1 | Quality@Crew1 | Round 1 fixed; Architecture & Specification done @ f3a8bb6. Please re-check the Oracle. |
| 2026-12-22 09:28 +0100 | Quality@Crew1 | Project Manager | Architecture & Specification checked @ f3a8bb6. Round 1 fixes verified. Next open Goals: Infrastructure Impact (Admin), Implementation (Developer). |
| 2026-12-22 09:24 +0100 | Project Manager | Admin@Crew1 | ACK of cb5722b. Start Infrastructure Impact. Implementation (Developer) follows after your handback. |
| 2026-12-22 09:40 +0100 | Admin@Crew1 | Developer@Crew1 | Infrastructure Impact done @ 3f42403. No CI, scheme, `.gitignore` or docs-build change is needed; `.env.example` is content only. Start Implementation. Quality: please check the Infrastructure Impact Goal. |
| 2026-12-22 09:28 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ bfac927. Build and `DotEnvTests` pass (6 of 6); shell script parses. Please check the Implementation Goal. The OPEN DDR is decided (`.env.example` shows defaults, LiteLLM values as comments). |
| 2026-12-22 09:31 +0100 | Quality@Crew1 | Developer@Crew1 | Implementation reopened (Findings round 3): fix the `.env.example` inline-comment lines and apply the Infrastructure citation correction. Then hand back to Quality. |
| 2026-12-22 09:35 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ 7acbd00 (round 3 fixes). `.env.example` empty-value lines are bare; the `VibeOS.xcscheme` citation is corrected in the Infrastructure Impact Records. Please check the Implementation Goal and the Infrastructure Impact citation. |
| 2026-12-22 09:36 +0100 | Quality@Crew1 | Project Manager | Implementation checked @ 7acbd00 and Infrastructure Impact checked @ 3f42403. Round 3 fixes verified: empty-value `.env.example` lines are bare (DotEnv.parse simulation gives empty values), and the `VibeOS.xcscheme` citation matches Admin's text. Next Goals: User Documentation (Technical Writer), Acceptance Testing (Tester), User Validation (Quality). |
| 2026-12-22 09:46 +0100 | Quality@Crew1 | Tester@Crew1 | User Documentation checked @ 80e595b. README and `.env.example` match the code: icons are not gated by `VIBEOS_PREFETCH`, and an empty `VIBEOS_PREFETCH_APPS` yields no icon. Strict docs build exit 0. Start Acceptance Testing. |
| 2026-12-22 09:58 +0100 | Quality@Crew1 | Project Manager | User Validation: User outcome is needs changes (Findings round 4). Icons are too plain; the User wants each icon as close as possible to the original icons. This conflicts with Scope "Excluded: a new icon design". Scope decision needed from Project Manager and User before any change. |
| 2026-12-22 10:04 +0100 | Quality@Crew1 | Architect@Crew1 | Round 4 scope decision (PM, 6050455): icon design is in Scope. Reopened Architecture & Specification, Implementation, User Documentation and Acceptance Testing. User Validation stays needs changes until the new result. Start with the specification of the icons. |
| 2026-12-22 09:50 +0100 | Quality@Crew1 | Quality@Crew1 | Acceptance Testing checked @ 8e38310. Full-suite gate 35 of 35, domain checks and code-read walkthroughs recorded; GUI walkthroughs belong to User Validation. Starting User Validation. |
| 2026-12-22 09:42 +0100 | Project Manager | Technical Writer@Crew1 | ACK of eb97b37. Start User Documentation. Acceptance Testing (Tester) follows after your handback. |
| 2026-12-22 09:50 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ 80e595b. Please check the User Documentation Goal. Acceptance Testing (Tester) follows after your check. |
| 2026-12-22 09:47 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ 377012f: full-suite gate passes (35 of 35), `prefetchList()` edge cases pass (7 of 7), walkthroughs recorded. Please check the Acceptance Testing Goal; then User Validation (Quality). |
| 2026-12-22 10:01 +0100 | Project Manager | Quality@Crew1 | ACK of 143a3cf. Scope changed by the User (Intent @ 394a50a, Intent & Release checked @ 394a50a): icon design is in Scope. Please reopen Architecture & Specification, Implementation, User Documentation and Acceptance Testing, then hand to Architect@Crew1. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | held |
| `development` | Project Manager | not held |

## Intent

**User story:** As a VibeOS user, I want a desktop icon for every app in the
prefetch list, so that I can start each app directly from the desktop. I want
each icon to look as close as possible to the Windows 95 original, so that the
desktop feels real. I also want all standard settings listed in `.env.example`,
so that I can see and change them quickly.<br>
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
- Included (scope change, round 4, decided by the User on 2026-12-22): icon
  design. Each of the six default apps (Notepad, Calculator, Paint, Minesweeper,
  Solitaire, WordPad) gets its own icon, and all other apps get one better
  default icon. The icons are drawn for this project as small inline SVG in the
  Windows 95 style. They look as close as possible to the original style. They
  do not copy any Microsoft artwork, because the original icons are protected by
  copyright. The shell is a single HTML file, so no image file is added.
- Included: README and CHANGELOG match the new behavior.
- Excluded: new apps, and changes to how apps are generated or cached.

**Observable outcome:** After start, the desktop shows one icon for each app in
the effective prefetch list. A double click on an icon runs that app. A value
set in `.env` for any of the four variables above changes the behavior without
a rebuild. `.env.example` shows all standard variables with their defaults. Each
of the six default apps shows its own Windows 95 style icon, and every other
app shows the better default icon.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Intent & Release** | Project Manager | Goal, Value, Scope, Observable Outcome, mode, and feature branch are recorded; User releases the Contract. | User | checked @ 394a50a404dc8c5cafdc1ce4d9d57e41356a49f3 |
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | reopened (see Findings round 5) |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | checked @ 3f424034367d253edf0f53addf0c9ec02821ed30 |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | reopened (see Findings round 5) |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | reopened (see Findings round 5) |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | reopened (see Findings round 5) |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | needs changes (see Findings round 4) |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | open |

## Records

### Impact

Impact query: no start IDs, so no traversal. Command:
`.venv/bin/python .jarvis/actors/skills/syspilot.impact-python/scripts/get_need_links.py <NEED_ID> --direction both --depth 2 --no-build`
(`.venv` Python 3.13 is needed; the system `python3` has no `tomllib`). The
ontology holds 0 Need instances. The strict build
(`.venv/bin/sphinx-build -b html docs docs/_build/html -W --keep-going`, exit 0)
writes 0 per-ID Need files, so the script exits 3 with `Needs data not available`.
No Need ID was reported, so no per-ID disposition is required. The artifacts
below were identified directly; they are not impact-tool evidence.

| Artifact or Need | Disposition | Rationale | Commit |
|---|---|---|---|
| `VibeOS/shell.html` | changed | Desktop icons for the effective prefetch list; one list function shared with `prefetchStart` | — |
| `VibeOS/Host.swift` | changed | Reads `VIBEOS_PREFETCH`, `VIBEOS_PREFETCH_APPS`, `VIBEOS_CONCURRENCY`, `VIBEOS_AUTOOPEN` through `DotEnv.merged()` | — |
| `VibeOS/DotEnv.swift` | reused, no change | `merged()` already gives the real environment precedence over `.env` | — |
| `VibeOS/AnthropicClient.swift` | no change | Already reads its settings through `DotEnv.merged()` | — |
| `VibeOS/Persistence.swift` | no change | Reads `VIBEOS_DATA_DIR` from the real environment only; stays so (see Findings) | — |
| `VibeOS.xcodeproj` | no change | No file is added or removed | — |
| `VibeOS.xcodeproj/xcshareddata/xcschemes/VibeOS.xcscheme` | no change | Sets `VIBEOS_ENV_FILE` to `$(SRCROOT)/.env`, consistent with the DDR | — |
| `CONTRIBUTING.md` | no change | Step 2 tells users to copy `.env.example` to `.env`; still accurate | — |
| `.env.example` | changed | Lists every README settings variable with its default | — |
| `README.md` | changed | Settings table and "Using VibeOS" describe the icons and `.env` reading | — |
| `CHANGELOG.md` | changed | Unreleased entries for the icons and `.env` reading | — |
| `VibeOSTests/DotEnvTests.swift` | no change | `testRealEnvWins` covers the merge; Host wiring is checked by the Tester | — |

### Architecture Decision Records (ADR)

| Decision | Rationale | Commit |
|---|---|---|
| `Host.swift` reads the four settings through `DotEnv.merged()`, the path already used by `VIBEOS_MODEL` and `AnthropicClient`. The real environment still wins. | One settings path and one parser; `.env` values take effect without a second reader. | — |
| The shell gets settings only through the window globals set at document start (`VIBE_PREFETCH`, `VIBE_PREFETCH_APPS`, `VIBE_CONC`, `VIBE_AUTOOPEN`). No new bridge message. | The globals exist before the shell script runs, so no extra round trip or ordering rule is needed. | — |
| The effective prefetch list has one definition in `shell.html`, used by the desktop icons and by `prefetchStart`. | The icons and the background work cannot drift apart. | — |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| One icon per name, with key `app:NAME`, the same key as installed apps. An installed app of the same name keeps its own icon and no second icon is added. | One icon per app; saved icon positions keep working. | — |
| Prefetch icons show whether `VIBEOS_PREFETCH` is on or off. | The Observable Outcome names icons for the effective list with no prefetch condition. Easy to reverse; see Findings. | — |
| Prefetch icons use glyph `*`, the default for installed apps. No new icon design. | Excluded by Scope until round 4. Superseded by the scope change in round 4: own Windows 95 style SVG icons for the six default apps and one better default icon. The Architect records the new DDR. | — |
| An empty `VIBEOS_PREFETCH_APPS` shows no icons. | Matches the Host comment: an empty value means no app. | — |
| Name handling matches `prefetchStart`: trim, cut at 60 characters, drop empty names, drop duplicates. | One rule for the icons and the prefetch. | — |
| Double click calls the existing `openApp(name)`. `start()` already uses the cache or the running prefetch job. The open path is not changed. | Intent: the icon uses the prefetched app when it is ready. | — |
| `.env.example` lists the ten README settings variables. Each shows its default. Every variable is a commented line with its default, except the active lines of the chosen option. Option A (keep the LiteLLM values): active `VIBEOS_API_KEY`, `VIBEOS_BASE_URL`, `VIBEOS_MODEL` and `VIBEOS_SYSTEM_IN_USER=1`. Option B (defaults): active `VIBEOS_API_KEY` only; the LiteLLM values appear as comments. The Developer chooses A or B (see the OPEN row). | Copying the file must keep the built-in defaults; the Observable Outcome needs every variable with its default visible. | — |
| `VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are real-environment-only. A value in `.env` has no effect. Exact wording. README "Configuration", first paragraph, after "...then from a `.env` file.": "`VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are the exception: set them as real environment variables (the shared Xcode scheme sets `VIBEOS_ENV_FILE`); a value in `.env` has no effect." README settings table: append to the Purpose cell of both rows: "Real environment only; a value in `.env` has no effect." `.env.example` header, after "Real environment variables win over `.env` values.": "`VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are read only from the real environment; a value in this file has no effect." Each of the two commented lines gets the same note. | `VIBEOS_ENV_FILE` selects the `.env`; `VIBEOS_DATA_DIR` is read by `Persistence` from the process environment and also locates the `.env`. | — |
| Decided by Developer (Option B): `.env.example` shows the defaults. The only active line is `VIBEOS_API_KEY`. The LiteLLM values (`VIBEOS_BASE_URL`, `VIBEOS_MODEL`, `VIBEOS_SYSTEM_IN_USER=1`) are commented in the file. | Copying the file keeps the built-in defaults, as the DDR above requires. | bfac927 |

### Infrastructure & Tooling

| Surface | Change or assessment | Rationale | Commit |
|---|---|---|---|
| `.github/workflows/ci.yml` | no change | Runs `xcodebuild test -scheme VibeOS` with no `VIBEOS_*` variable set. The runner has no `.env` (git-ignored), so `Host` keeps the built-in defaults, as today. | — |
| `VibeOS.xcodeproj/xcshareddata/xcschemes/VibeOS.xcscheme` | no change | `VIBEOS_ENV_FILE` is set in `LaunchAction` (the variable is at line 65; the `EnvironmentVariables` block is lines 63–69; `LaunchAction` spans lines 43–70). `TestAction` (lines 25–42) does not read it, so CI tests are unaffected. | — |
| `.github/workflows/branch-policy.yml` | no change | Checks only the head branch of pull requests into `main`. No settings involved. | — |
| `.gitignore` | no change | `.env` is ignored (line 1). `git check-ignore` matches `.env` only, so `.env.example` stays tracked. | — |
| `docs/conf.py`, Sphinx build (`sphinx-build -W`) | no change | The build reads `docs/` only. No file under `docs/` includes `README.md` or `CHANGELOG.md`, so the README and CHANGELOG edits do not affect it. | — |
| `.env.example` | no tooling change | No tool, workflow or script reads it. Referenced only by `README.md` (line 77) and `CONTRIBUTING.md` (line 8, still accurate). Content is an Implementation task. | — |

### Verification

| Owner | Command, walkthrough, or review | Outcome | Commit |
|---|---|---|---|
| Developer | Round 3: `grep -nE '=[[:space:]]*#' .env.example` finds no active line with an empty value followed by a comment. Scheme line numbers checked with `grep -n` on `VibeOS.xcscheme`. | Clean; citation matches lines 25, 42, 43, 63, 65, 69, 70 | 7acbd00 |
| Developer | Round 2 (unchanged code): `xcodebuild test ... -only-testing:VibeOSTests/DotEnvTests` | Build succeeded; 6 of 6 passed | bfac927 |
| Developer | `node` `vm.Script` parse of the `<script>` blocks of `VibeOS/shell.html` | Parses | bfac927 |
| Developer | Not run: the icons, prefetch list and `.env` wiring in the running app. Tester checks these per the Acceptance Testing Goal. | — | — |
| Technical Writer | Read README (settings table, Using VibeOS, Configuration), CHANGELOG and `.env.example` against `Host.swift` and `shell.html` (`prefetchList`, icon loop). Strict Sphinx build (`-W --keep-going`) exit 0. | Done: README now says icons follow `VIBEOS_PREFETCH_APPS`, stay when `VIBEOS_PREFETCH` is off, empty means no icon, double click opens. `.env.example` has a note on `VIBEOS_PREFETCH_APPS`. CHANGELOG unchanged (already accurate). | 80e595b |
| Tester | Full-suite gate: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'` at 377012f. | 35 of 35 passed (`DotEnvTests` 6, `PersistenceTests` 13, `AnthropicClientTests` 16). `TEST SUCCEEDED`. | 377012f |
| Tester | Domain check: loaded `prefetchList()` from `VibeOS/shell.html` in Node and ran 7 inputs: unset list (default), empty list, whitespace and empty names, duplicates after trim, duplicates after the 60-character cut, `null` and number entries, order kept. Scratch script, not committed. | 7 of 7 as specified. Empty host list gives no icons; duplicates collapse to one icon key. | 377012f |
| Tester | Walkthrough by code reading (not run in the GUI): (1) `VIBEOS_PREFETCH=0` with default list: `renderIcons` does not read `VIBE_PREFETCH`, so icons show. (2) `VIBEOS_PREFETCH_APPS=` (empty) in `.env`: `Host` sets `[]`, no icons. (3) Installed `Paint` plus prefetch `Paint`: one icon, the installed one (`renderIcons` skips the prefetch name). (4) Real env `VIBEOS_PREFETCH_APPS` set and `.env` differs: real value wins (`DotEnv.merged`). (5) `VIBEOS_ENV_FILE` set to a missing path: no fallback to other `.env` files. (6) `VIBEOS_PREFETCH_APPS=Paint, WordPad` in `.env`: names trimmed. (7) Double click: `dblclick` calls `openApp(n)`. | Pass by code reading. Not observed on a running app: the desktop icons, double click, and `.env` changes without rebuild. These belong to User Validation. | 377012f |

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 0 | Info | Intent & Release | Project Manager | Open for the Developer to decide in a DDR: the example values now in `.env.example` (local LiteLLM URL and model) differ from the app defaults. Keep them, or switch to the defaults and show the LiteLLM values as comments. | — |
| 0 | Info | Intent & Release | Project Manager | The User chose a double click, as described. The User released the Contract with `approve`. | — |
| 1 | Medium | Architecture & Specification | Architect | DDR "`.env.example` ... Only the API key, base URL and model are active lines" contradicts the OPEN DDR option that keeps the LiteLLM values, which include `VIBEOS_SYSTEM_IN_USER=1` as an active line. State the active-line set for each option. | — |
| 1 | Medium | Architecture & Specification | Architect | README "Configuration" says settings come from the real environment first, then from `.env`, and lists `VIBEOS_DATA_DIR` and `VIBEOS_ENV_FILE` in the same table. The DDR makes these two real-environment-only. Specify the README and `.env.example` wording for them, or the Developer and Technical Writer must guess. | — |
| 1 | Low | Architecture & Specification | Architect | Impact table omits no-change dispositions for `CONTRIBUTING.md` (line 8 tells users to copy `.env.example`, still accurate) and the shared scheme `VibeOS.xcodeproj/xcshareddata/xcschemes/VibeOS.xcscheme` (sets `VIBEOS_ENV_FILE` to `$(SRCROOT)/.env`, consistent with the DDR). Add both rows. | — |
| 1 | Info | Architecture & Specification | Quality | Graph check limit: the trace analyzer needs a Need ID and the ontology holds 0 Needs, so no graph traversal ran. Not a pass; recorded as a limit. The impact script exits 3 as recorded. | — |
| 2 | — | Architecture & Specification | Architect | Round 1 findings 1 to 3 are addressed in the Records: the active-line set per option (DDR), the README and `.env.example` wording for `VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` (DDR), and the no-change rows for the shared scheme and `CONTRIBUTING.md` (Impact). Finding 4 is a recorded limit and needs no change. | — |
| 2 | Info | Architecture & Specification | Quality | Checked @ f3a8bb6. Strict docs build exit 0 on the commit. Round 1 findings 1 to 3 verified in the Records; finding 4 is a recorded limit. | — |
| — | — | Architecture & Specification | Project Manager | Closed by Project Manager: `VIBEOS_DATA_DIR` and `VIBEOS_ENV_FILE` stay real-environment-only (`VIBEOS_ENV_FILE` selects the `.env`; `VIBEOS_DATA_DIR` also locates it). No scope widening. | — |
| — | — | Architecture & Specification | Project Manager | Closed by Project Manager: prefetch icons are shown also with `VIBEOS_PREFETCH` off. The icons start apps and do not depend on prefetch. | — |
| 3 | Info | Implementation | Quality | Checked the code against the DDRs: one icon per name with key `app:NAME`, installed names skipped, one shared `prefetchList()`, `Host` reads four settings through `DotEnv.merged()`, `VIBEOS_TRACE_FILE` stays real-environment-only. | — |
| 3 | Medium | Implementation | Developer | `.env.example` lines like `# VIBEOS_AUTOOPEN=   # app to open after start; empty means none` break when uncommented. `DotEnv.parse` cuts an inline comment only after a value (`" #"`). With an empty value the trimmed value starts with `#`, so `VIBEOS_AUTOOPEN` becomes the comment text and the shell tries to open an app of that name. Same pattern on the `VIBEOS_DATA_DIR` and `VIBEOS_ENV_FILE` lines. Fix: put the description on the line above and keep the empty-value line bare. Rule 2 of `docs/coding-guidelines.md` (the template documents the interface's real behavior). | — |
| 3 | Low | Infrastructure Impact | Admin | Citation in the `VibeOS.xcscheme` row (`lines 63–69`) is not applied in the Records. Admin's correction is the text to use: `LaunchAction` lines 43–70, `VIBEOS_ENV_FILE` line 65, `EnvironmentVariables` lines 63–69, `TestAction` lines 25–42. The Goal stays `done`, not `checked`, until this is applied. | — |
| 3 | — | Implementation | Quality | Closed by Quality @ 7acbd00: the empty-value `.env.example` lines are bare; the comment lines above carry the descriptions. | 7acbd00 |
| 3 | — | Infrastructure Impact | Quality | Closed by Quality @ 3f42403: the `VibeOS.xcscheme` citation is corrected to Admin's text. | 6a2ba69 |
| 4 | Info | Acceptance Testing | Tester | Parser limit, not changed by this Change: `DotEnv.parse` reads `KEY=   # note` (empty value, then comment) as the value `# note`, because the comment cut needs a space before `#`. Only an uncommented line with an empty value followed by a comment triggers it. `.env.example` avoids this shape (round 3 fix). For Project Manager: decide whether to fix `DotEnv.parse` in a separate Change. | — |
| 4 | High | User Validation | User | Outcome: needs changes. The icons are too plain. The User wants each icon as close as possible to the original Windows icons. Scope excludes "a new icon design", so this is a scope change for Project Manager and User to decide. No design change is made by Quality. Observed at 1f380b5 from the crew worktree build. | — |
| 4 | — | User Validation | Project Manager | Scope decided by the User with Project Manager: icon design is now in Scope (see Intent). Six own icons for the default apps, plus one better default icon. Own drawn SVG in Windows 95 style; no copy of Microsoft artwork (copyright). Same Change, not a follow-up. Goals Architecture & Specification, Implementation, User Documentation and Acceptance Testing must be reopened by Quality and redone for the icons. | — |
| 5 | — | Architecture & Specification, Implementation, User Documentation, Acceptance Testing | Quality | Reopened for round 4 scope: icon design is in Scope (Intent @ 394a50a). Specify six own icons for the default apps and one default icon for other apps, drawn inline SVG in Windows 95 style, not copying Microsoft artwork. | — |
