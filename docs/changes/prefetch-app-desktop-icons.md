# Change Contract: Desktop icons for prefetch apps

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/change.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none<br>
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
| 2026-12-22 10:12 +0100 | Quality@Crew1 | Developer@Crew1 | Architecture & Specification checked @ b26658b. Icon Design verified: seven SVG blocks parse as XML, strict build exit 0, readings (a) and (b) accepted (Findings round 6). Start Implementation of the icons per `### Icon Design`. |
| 2026-12-22 10:14 +0100 | Quality@Crew1 | Technical Writer@Crew1 | Implementation checked @ 823c7d8. The six SVG blocks and the default match `### Icon Design` after whitespace normalization; `shell.html` scripts parse. Start User Documentation for the icons. |
| 2026-12-22 10:16 +0100 | Quality@Crew1 | Tester@Crew1 | User Documentation checked @ c6d2ce2. README and CHANGELOG describe the six built-in icons and the plain default for other prefetch apps, matching `### Icon Design`. Strict build exit 0. Start Acceptance Testing for the icon design. |
| 2026-12-22 10:30 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ c6d2ce2 for the icon design: README "Common apps in advance" says the six built-in apps have a Windows 95 style icon and other apps get a plain default icon; CHANGELOG Added entry says the same. Earlier `.env` wording unchanged. Sphinx strict build exit 0. Please check the User Documentation Goal; Tester follows. |
| 2026-12-22 10:20 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ 823c7d8 (icon art and lookup in `shell.html`). The seven SVGs match `### Icon Design` after whitespace normalization; the script parses. Please check the Implementation Goal. |
| 2026-12-22 10:25 +0100 | Developer@Crew1 | Quality@Crew1 | Implementation done @ 2a987d9 (round 10). `renderIcons` skips a prefetch name when an installed app matches it after trim and case-insensitive comparison. Installed `PAINT` plus prefetch `Paint` shows one icon (Node check with a DOM stub). Please check the Implementation Goal; Tester re-runs the duplicate check. |
| 2026-12-22 09:50 +0100 | Quality@Crew1 | Quality@Crew1 | Acceptance Testing checked @ 8e38310. Full-suite gate 35 of 35, domain checks and code-read walkthroughs recorded; GUI walkthroughs belong to User Validation. Starting User Validation. |
| 2026-12-22 09:42 +0100 | Project Manager | Technical Writer@Crew1 | ACK of eb97b37. Start User Documentation. Acceptance Testing (Tester) follows after your handback. |
| 2026-12-22 09:50 +0100 | Technical Writer@Crew1 | Quality@Crew1 | User Documentation done @ 80e595b. Please check the User Documentation Goal. Acceptance Testing (Tester) follows after your check. |
| 2026-12-22 09:47 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ 377012f: full-suite gate passes (35 of 35), `prefetchList()` edge cases pass (7 of 7), walkthroughs recorded. Please check the Acceptance Testing Goal; then User Validation (Quality). |
| 2026-12-22 10:40 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ c82c60f for the icon design: full-suite gate 35 of 35; icon domain checks 35 of 35 (six names, case and spacing, installed default names, `constructor`); seven SVG blocks well-formed. Walkthroughs by code reading. One Finding (round 10): installed and prefetch names are compared case-sensitively for the duplicate skip. Please check the Goal and round 10. |
| 2026-12-22 10:45 +0100 | Tester@Crew1 | Quality@Crew1 | Acceptance Testing done @ af4d9db after the round 10 fix: full-suite gate 35 of 35; duplicate-icon checks 8 of 8 (installed PAINT plus prefetch Paint shows one icon; Notepad and Calculator still shown; padded installed name skips the prefetch icon; empty host list shows only installed icons). One observation (round 11, Low). Please check the Goal. |
| 2026-12-22 10:18 +0100 | Quality@Crew1 | Developer@Crew1 | Round 10 verified: `renderIcons` (`shell.html` line 705) skips a prefetch name only on an exact match, while the art lookup ignores case and spaces. Installed `PAINT` plus prefetch `Paint` shows two icons. Reopened Implementation and Acceptance Testing. Fix the duplicate skip to the same trimmed, case-insensitive match; the Contract already requires it (DDR "The name match ignores case and surrounding spaces"). |
| 2026-12-22 10:20 +0100 | Quality@Crew1 | Tester@Crew1 | Implementation checked @ 2a987d9. The duplicate skip uses the same trimmed, lowercase match as the art lookup; `shell.html` scripts parse. Acceptance Testing stays reopened (round 10): re-run the duplicate check, then hand back to Quality. |
| 2026-12-22 10:01 +0100 | Project Manager | Quality@Crew1 | ACK of 143a3cf. Scope changed by the User (Intent @ 394a50a, Intent & Release checked @ 394a50a): icon design is in Scope. Please reopen Architecture & Specification, Implementation, User Documentation and Acceptance Testing, then hand to Architect@Crew1. |
| 2026-12-22 10:23 +0100 | Quality@Crew1 | Quality@Crew1 | Acceptance Testing checked @ af4d9db (duplicate checks 8 of 8, full-suite 35 of 35, strict build exit 0). Round 11 case-variant prefetch names (`Paint` and `paint`) left as an open decision for Architect: the DDR drops exact duplicates only. Quality presents User Validation next. |
| 2026-12-22 10:31 +0100 | Quality@Crew1 | Project Manager | User Validation accepted by User @ d30e9a8 for the icon design (rebuilt app: six built-in icons, plain default for other prefetch apps, double click opens). Integration & Closure is next. Open for Architect: round 11 case-variant prefetch names. |
| 2026-12-22 10:08 +0100 | Architect@Crew1 | Quality@Crew1 | Icon Design specified; Architecture & Specification done @ b26658b3e24b558c37dfe44797956b5455e12fe6. Please check the Oracle; open reading to confirm in Findings round 6. Then Implementation (Developer). |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `Crew1` | Project Manager | released at closure |
| `development` | Project Manager | released at closure |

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
| **Architecture & Specification** | Architect | The project's impact skill script is authoritative for discovered Need IDs: `### Impact` records the query and a disposition for every reported ID, with directly identified artifacts outside the script's reach recorded separately. Affected Needs/artifacts and architecture match the settled intent; strict docs and graph checks pass. | Quality | checked @ b26658b3e24b558c37dfe44797956b5455e12fe6 |
| **Infrastructure Impact** | Admin | `### Infrastructure & Tooling` records directly confirmed changes or no-change assessments for affected infrastructure and tooling. | Quality | checked @ 3f424034367d253edf0f53addf0c9ec02821ed30 |
| **Implementation** | Developer | Code/templates realize the specification. | Quality | checked @ 2a987d9406deeea3a8db35fc6d2eaa2733b16eeb |
| **User Documentation** | Technical Writer | Affected guides and available documentation links are coherent, reviewed, and build cleanly. | Quality | checked @ c6d2ce2 |
| **Acceptance Testing** | Tester | Domain checks, adversarial unautomated-behavior walkthroughs, and one full-suite gate prove the outcome. | Quality | checked @ af4d9db0fd7d1bc9a5907bc892624c486124bc0b |
| **User Validation** | Quality | Observable outcome is presented from the crew worktree and accepted directly by User. | User | accepted by User @ d30e9a854e83dff1f88eea4ee03a27249741790d |
| **Integration & Closure** | Project Manager | All other active Goals are checked; feature is squash-integrated, pushed, statistics recorded, and locks released. | — | done @ closure commit of PR #3 (squash merge into `development`) |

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
| `VibeOS/shell.html` | changed | Desktop icons for the effective prefetch list; one list function shared with `prefetchStart`; SVG icon art and `iconFor` (see Icon Design) | — |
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
| Icon art is kept as SVG string constants in `shell.html`, looked up by app name in one function (`iconFor`). | Single-file shell; no asset pipeline or image file. | — |

### Design Decision Records (DDR)

| Decision | Rationale | Commit |
|---|---|---|
| One icon per name, with key `app:NAME`, the same key as installed apps. An installed app of the same name keeps its own icon and no second icon is added. | One icon per app; saved icon positions keep working. | — |
| Prefetch icons show whether `VIBEOS_PREFETCH` is on or off. | The Observable Outcome names icons for the effective list with no prefetch condition. Easy to reverse; see Findings. | — |
| The six default apps (Notepad, Calculator, Paint, Minesweeper, Solitaire, WordPad) get their own inline SVG icon in Windows 95 style, drawn for this project (see Icon Design). The name match ignores case and surrounding spaces. Installed apps with one of these names use the same SVG. | Intent, round 4: each default app shows its own Windows 95 style icon. | — |
| Every other prefetch app gets the default SVG icon (a grey window with a navy title bar). Installed apps with other names keep their text glyph from `install`. | Intent says "every other app shows the better default icon". This reads it as every other prefetch app, because installed apps keep the icon the model chose. Reading to confirm with Quality. | — |
| SVG markup is inserted only from constants in `shell.html`. Installed glyphs stay text, set with `textContent`. | A model-supplied icon string must not inject markup. | — |
| Icon art is 32 by 32 px, shown inside the existing `.dicon .g` box. No image file is added. | The shell is one HTML file; the existing icon box size stays. | — |
| An empty `VIBEOS_PREFETCH_APPS` shows no icons. | Matches the Host comment: an empty value means no app. | — |
| Name handling matches `prefetchStart`: trim, cut at 60 characters, drop empty names, drop duplicates. | One rule for the icons and the prefetch. | — |
| Double click calls the existing `openApp(name)`. `start()` already uses the cache or the running prefetch job. The open path is not changed. | Intent: the icon uses the prefetched app when it is ready. | — |
| `.env.example` lists the ten README settings variables. Each shows its default. Every variable is a commented line with its default, except the active lines of the chosen option. Option A (keep the LiteLLM values): active `VIBEOS_API_KEY`, `VIBEOS_BASE_URL`, `VIBEOS_MODEL` and `VIBEOS_SYSTEM_IN_USER=1`. Option B (defaults): active `VIBEOS_API_KEY` only; the LiteLLM values appear as comments. The Developer chooses A or B (see the OPEN row). | Copying the file must keep the built-in defaults; the Observable Outcome needs every variable with its default visible. | — |
| `VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are real-environment-only. A value in `.env` has no effect. Exact wording. README "Configuration", first paragraph, after "...then from a `.env` file.": "`VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are the exception: set them as real environment variables (the shared Xcode scheme sets `VIBEOS_ENV_FILE`); a value in `.env` has no effect." README settings table: append to the Purpose cell of both rows: "Real environment only; a value in `.env` has no effect." `.env.example` header, after "Real environment variables win over `.env` values.": "`VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are read only from the real environment; a value in this file has no effect." Each of the two commented lines gets the same note. | `VIBEOS_ENV_FILE` selects the `.env`; `VIBEOS_DATA_DIR` is read by `Persistence` from the process environment and also locates the `.env`. | — |
| Decided by Developer (Option B): `.env.example` shows the defaults. The only active line is `VIBEOS_API_KEY`. The LiteLLM values (`VIBEOS_BASE_URL`, `VIBEOS_MODEL`, `VIBEOS_SYSTEM_IN_USER=1`) are commented in the file. | Copying the file keeps the built-in defaults, as the DDR above requires. | bfac927 |

### Icon Design

Drawn for this project in the Windows 95 style: flat grey face `#c0c0c0`, dark
outline `#000000`, navy title `#000080`, teal `#008080`, white `#ffffff`, shadow
grey `#808080`. Each icon is a 32 by 32 `viewBox`. No Microsoft artwork is copied.
Lookup: `iconFor(name)` trims the name, lowercases it, and returns the matching
SVG or the default. The SVG is inserted as markup only from these constants.

| App key (lowercase) | Drawing |
|---|---|
| `notepad` | White page with a navy title band and grey text lines. |
| `calculator` | Grey body, teal display, nine white keys. |
| `paint` | Tan palette with four coloured paint dots. |
| `minesweeper` | Grey tile with a black mine and spikes. |
| `solitaire` | White playing card with a black spade. |
| `wordpad` | White page with a grey ruler and navy text lines. |
| default (any other name) | Grey window with a navy title bar and a white panel. |

```xml
<!-- notepad -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">
  <rect x="6" y="3" width="20" height="26" fill="#ffffff" stroke="#000000"/>
  <rect x="6" y="3" width="20" height="5" fill="#000080"/>
  <path d="M10 13h12M10 17h12M10 21h12M10 25h8" stroke="#808080"/>
</svg>

<!-- calculator -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">
  <rect x="6" y="3" width="20" height="26" fill="#c0c0c0" stroke="#000000"/>
  <rect x="9" y="6" width="14" height="5" fill="#008080" stroke="#000000"/>
  <g fill="#ffffff" stroke="#808080">
    <rect x="9" y="14" width="4" height="3"/><rect x="14" y="14" width="4" height="3"/><rect x="19" y="14" width="4" height="3"/>
    <rect x="9" y="19" width="4" height="3"/><rect x="14" y="19" width="4" height="3"/><rect x="19" y="19" width="4" height="3"/>
    <rect x="9" y="24" width="4" height="3"/><rect x="14" y="24" width="4" height="3"/><rect x="19" y="24" width="4" height="3"/>
  </g>
</svg>

<!-- paint -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <path d="M16 3C8 3 3 9 3 16c0 6 5 10 9 10 2 0 2-2 1-3s0-3 2-3h3c5 0 10-3 10-8C28 8 23 3 16 3z" fill="#e8c888" stroke="#000000"/>
  <circle cx="10" cy="12" r="2" fill="#ff0000"/>
  <circle cx="16" cy="9" r="2" fill="#00a000"/>
  <circle cx="22" cy="12" r="2" fill="#0000ff"/>
  <circle cx="9" cy="19" r="2" fill="#ffff00"/>
</svg>

<!-- minesweeper -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">
  <rect x="4" y="4" width="24" height="24" fill="#c0c0c0" stroke="#000000"/>
  <path d="M16 6v20M6 16h20M9 9l14 14M23 9L9 23" stroke="#000000"/>
  <circle cx="16" cy="16" r="6" fill="#000000"/>
  <rect x="13" y="13" width="2" height="2" fill="#ffffff"/>
</svg>

<!-- solitaire -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">
  <rect x="7" y="3" width="18" height="26" rx="2" fill="#ffffff" stroke="#000000"/>
  <path d="M16 9C12 13 9 15 10 18c.6 1.6 2.6 1.4 3.4.4L12 23h8l-1.4-4.6c.8 1 2.8 1.2 3.4.4C23 15 20 13 16 9z" fill="#000000"/>
</svg>

<!-- wordpad -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">
  <rect x="6" y="3" width="20" height="26" fill="#ffffff" stroke="#000000"/>
  <rect x="8" y="6" width="16" height="3" fill="#c0c0c0" stroke="#808080"/>
  <path d="M8 6v3M11 6v1M14 6v3M17 6v1M20 6v3M23 6v1" stroke="#000000"/>
  <path d="M9 14h14M9 18h14M9 22h10" stroke="#000080" stroke-width="2"/>
</svg>

<!-- default -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">
  <rect x="3" y="5" width="26" height="22" fill="#c0c0c0" stroke="#000000"/>
  <rect x="4" y="6" width="24" height="4" fill="#000080"/>
  <rect x="6" y="13" width="20" height="10" fill="#ffffff" stroke="#808080"/>
</svg>
```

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
| Developer | Round 10: `renderIcons` run in Node with a DOM stub (`VibeOS/shell.html` functions extracted, read-only). Installed `PAINT` and prefetch `Paint`: one `Paint` icon. Notepad and Calculator still shown. Script parses. | One icon for `PAINT`; no other change | 2a987d9 |
| Developer | Icon art: the seven SVG blocks of `### Icon Design` compared with `ICON_ART` and `ICON_DEFAULT` in `VibeOS/shell.html` after whitespace normalization, in Node (read-only). `iconFor` checked: `" Paint "` gives paint, `"WORDPAD"` gives wordpad, `"Foo"` gives default, `"default"` and `"constructor"` give null. Script parses. | 7 of 7 match; lookup as specified | 823c7d8 |
| Developer | Not run: the icons, prefetch list and `.env` wiring in the running app. Tester checks these per the Acceptance Testing Goal. | — | — |
| Technical Writer | Read README (settings table, Using VibeOS, Configuration), CHANGELOG and `.env.example` against `Host.swift` and `shell.html` (`prefetchList`, icon loop). Strict Sphinx build (`-W --keep-going`) exit 0. | Done: README now says icons follow `VIBEOS_PREFETCH_APPS`, stay when `VIBEOS_PREFETCH` is off, empty means no icon, double click opens. `.env.example` has a note on `VIBEOS_PREFETCH_APPS`. CHANGELOG unchanged (already accurate). | 80e595b |
| Tester | Full-suite gate: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'` at 377012f. | 35 of 35 passed (`DotEnvTests` 6, `PersistenceTests` 13, `AnthropicClientTests` 16). `TEST SUCCEEDED`. | 377012f |
| Tester | Domain check: loaded `prefetchList()` from `VibeOS/shell.html` in Node and ran 7 inputs: unset list (default), empty list, whitespace and empty names, duplicates after trim, duplicates after the 60-character cut, `null` and number entries, order kept. Scratch script, not committed. | 7 of 7 as specified. Empty host list gives no icons; duplicates collapse to one icon key. | 377012f |
| Tester | Walkthrough by code reading (not run in the GUI): (1) `VIBEOS_PREFETCH=0` with default list: `renderIcons` does not read `VIBE_PREFETCH`, so icons show. (2) `VIBEOS_PREFETCH_APPS=` (empty) in `.env`: `Host` sets `[]`, no icons. (3) Installed `Paint` plus prefetch `Paint`: one icon, the installed one (`renderIcons` skips the prefetch name). (4) Real env `VIBEOS_PREFETCH_APPS` set and `.env` differs: real value wins (`DotEnv.merged`). (5) `VIBEOS_ENV_FILE` set to a missing path: no fallback to other `.env` files. (6) `VIBEOS_PREFETCH_APPS=Paint, WordPad` in `.env`: names trimmed. (7) Double click: `dblclick` calls `openApp(n)`. | Pass by code reading. Not observed on a running app: the desktop icons, double click, and `.env` changes without rebuild. These belong to User Validation. | 377012f |
| Tester | Full-suite gate at c82c60f: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'`. | 35 of 35 passed, `TEST SUCCEEDED`. | c82c60f |
| Tester | Icon domain checks: loaded `ICON_ART`, `ICON_DEFAULT`, `knownIcon`, `iconFor` from `VibeOS/shell.html` in Node; 35 checks. Six names each as lowercase, uppercase, and padded mixed case; `iconFor` returns each built-in's own art; `Foo` gets the default; `default`, `constructor`, `__proto__`, `toString`, empty, `null`, and `notepad2` get no built-in art; `constructor` as a prefetch name gets the default art, not an error. Scratch script, not committed. | 35 of 35 as specified. | c82c60f |
| Tester | SVG check: the seven `ICON_ART` and `ICON_DEFAULT` strings parsed as XML (Python `xml.etree`); each root is `svg` with `viewBox="0 0 32 32"`. | 7 of 7 well-formed. | c82c60f |
| Tester | Walkthrough by code reading (not run in the GUI): (1) installed `Paint` with prefetch `Paint`: one icon, with the built-in art (`renderIcons` skips the prefetch name). (2) installed `Foo` with a text glyph: text glyph kept (`knownIcon` gives null, `textContent` is used). (3) prefetch `Foo`: default art. (4) installed `PAINT` with prefetch `paint`: two icons (see round 10). (5) installed `constructor`: text glyph kept. (6) only the six names get built-in art; an installed name cannot inject markup (art comes only from the constants). | Pass for (1), (2), (3), (5), (6). Case (4) fails the one-icon rule: round 10. GUI behavior belongs to User Validation. | c82c60f || Tester | Duplicate-icon check at af4d9db: real `renderIcons`, `iconFor` and `prefetchList` from `VibeOS/shell.html` run against a stub DOM; 8 cases. Installed `PAINT` with the default list: one Paint icon (`app:PAINT`), Notepad and Calculator shown, 6 icons. Installed padded `  paint  `: no prefetch Paint icon. Installed `Foo` with host list `Paint`: both shown. Empty host list: installed only. No installed apps: 6 built-in icons. Installed `Paint` with prefetch `Paint`: one icon. Scratch script, not committed. | 8 of 8 pass. | af4d9db |
| Tester | Full-suite gate at af4d9db: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'`. | 35 of 35 passed, `TEST SUCCEEDED`. | af4d9db |
| Tester | Observation (not a pass/fail): prefetch names `Paint` and `paint` with no installed app give two icons, `app:Paint` and `app:paint`. `prefetchList` drops only exact duplicates; the installed-name rule is case-insensitive, the prefetch-name rule is not. | Recorded as round 11. | af4d9db |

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
| 6 | — | Architecture & Specification | Architect | Icon Design specified (SVG per app, lookup `iconFor`, DDR superseded). Two readings to confirm with Quality: (a) "every other app" is read as every other prefetch app, so installed apps with other names keep their text glyph; (b) the six names match case-insensitively, and an installed app with one of them uses the SVG. | — |
| 7 | — | Architecture & Specification | Quality | Checked @ b26658b. Reading (a) accepted: the Intent's Observable Outcome places "every other app" inside the effective prefetch list, and installed apps keep their glyph. Reading (b) accepted: "each of the six default apps gets its own icon" applies to an installed app with that name. Strict build exit 0; seven SVG blocks parse as XML. | — |
| 8 | — | Implementation | Quality | Checked @ 823c7d8. Icon art matches the Contract's SVG blocks (six app icons and the default) after whitespace normalization. `iconFor` and `knownIcon` use `hasOwnProperty`, so `constructor` gets no art. SVG markup comes only from constants; installed glyphs stay text. | — |
| 9 | — | User Documentation | Quality | Checked @ c6d2ce2. README "Common apps in advance" and CHANGELOG match the icon design: six built-in apps have their own Windows 95 style icon, other prefetch apps get the plain default. | — |
| 10 | Medium | Implementation | Tester | Duplicate icon: `renderIcons` skips a prefetch name only when `installedNames.indexOf(n)` finds an exact match (`VibeOS/shell.html` line 705). The art lookup (`knownIcon`) is case-insensitive and trimmed. So installed `PAINT` plus prefetch `paint` shows two icons, `app:PAINT` and `app:paint`. Same for installed names with surrounding spaces. Fix options for Developer and Architect: compare with the same trim and lowercase rule, or state in the Specification that the duplicate check is exact. Decide; Tester does not change code. | — |
| 11 | Medium | Implementation, Acceptance Testing | Quality | Verified Tester round 10. The duplicate skip in `renderIcons` (line 705) is case-sensitive and untrimmed, but the Contract requires the match to ignore case and spaces (DDR "The name match ignores case and surrounding spaces"; one icon per app). No spec change is needed. Developer fixes the code; Tester re-runs the duplicate check and Quality re-checks. | — |
| 12 | — | Implementation | Quality | Checked @ 2a987d9. Duplicate skip compares installed names trimmed and lowercased, matching the art lookup; `PAINT` plus prefetch `Paint` shows one icon. | — |
| 11 | Low | Implementation | Tester | Observation at af4d9db: prefetch names `Paint` and `paint` with no installed app give two icons. `prefetchList` drops only exact duplicates, but the installed-name skip is case-insensitive. Decide with Architect: keep (names differ as typed) or drop case variants too, as the installed rule now does. Not a regression of round 10. | — |
| 13 | — | Acceptance Testing | Quality | Checked @ af4d9db. Duplicate-icon checks 8 of 8, full-suite gate 35 of 35, strict build exit 0. Round 11 (Low) is an open decision for Architect: prefetch names `Paint` and `paint` give two icons because the prefetch list drops exact duplicates only, as the DDR says. | — |
| 14 | — | User Validation | User | Accepted: the observable outcome is confirmed on the rebuilt app at d30e9a8 (six built-in icons, plain default for other prefetch apps, double click opens). | — |
| 15 | — | Implementation | Project Manager | Round 11 (Low) closed. Architect decision accepted: the DDR stays and prefetch names dedupe on the exact name only. The shell compares app names with case (cache, open window, prefetch job), so `Paint` and `paint` are two apps and both show the same Paint icon. No change to the Records or code. | — |
| 16 | — | Integration & Closure | Project Manager | Statistics recorded in `.syspilot/stats/prefetch-app-desktop-icons-stat.md` (local, ignored by Git): 423 model calls, 675.8 AIU, 85 minutes wall clock from the start gate; 4% of AIU before the first handover to Quality. PR #2 (Syspilot setup) merged first at `35c2046`; PR #3 is squash-integrated into `development`. Locks `Crew1` and `development` are released at closure. | — |
