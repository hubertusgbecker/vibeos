# Release Contract: v1.0.0

**Status:** closed<br>
**Definitions:** `docs/VibeOS Contracts/release.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none (closed)<br>
**Current blocker:** none<br>
**Created:** 2026-12-24<br>
**Assigned crew:** Crew1<br>
**Operation Mode:** autonomous<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-24 | User | Project Manager | Release authorized (translated from German): "create version v1.0.0 from it" and "then bring everything to main". Release notes approved (User input: "release_notes=approve"). |
| 2026-12-24 | Project Manager | none | Published v1.0.0: tag on `main` `c40e465`, GitHub release. Closure recorded through this follow-up PR (User input: "closure_pr=followup_pr"). |

## Resources

| Resource | Held by | Status |
|---|---|---|
| release-slot | Project Manager | released at closure |
| Crew1 | Project Manager | released at closure |
| `development` | Project Manager | not held |
| `main` | Admin | not held |

## Intent

**Release outcome:** VibeOS v1.0.0 is published as a GitHub release with the tag `v1.0.0` on `main`. The README shows screenshots of the six standard apps.<br>
**Included scope:** Changes `readme-screenshots` (PR #5, `4a812d2`), `screenshot-env-main-checkout` (PR #7, `01c1773`), and the earlier archived Changes `default-models-haiku` (PR #4, `26c61f4`) and `prefetch-app-desktop-icons`. Publication: `release/v1.0.0` → `development` → `main`, because `main` accepts PRs only from `development` (`.github/workflows/branch-policy.yml`).<br>
**Known limitations:** The screenshots are one run of LLM-generated apps; they differ on the next run. The screenshot script was run from the worktree with the main checkout's `.env`; the Xcode UI run of `VibeOSScreenshots` is not verified.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| **Release start** | Project Manager | User checks the opened Contract at the recorded commit. | User | done (authorized in chat, translated from German: "create version v1.0.0 from it") |
| **Change inventory** | Admin | Included Changes have closure or a User decision plus recorded release-notes/Example Sync disposition in the crew worktree. | Quality | done @ 79ab5c8 |
| **Version** | Admin | Tag, newest release-notes heading, and version metadata agree. | Quality | done @ 79ab5c8 |
| **Archive** | Admin | Included Contracts are content-unchanged under `docs/changes/v{version}/` before P. | Quality | done @ 79ab5c8 |
| **Infrastructure** | Admin | Workflow, trigger inputs, environment, branches, and publication target are directly confirmed. | Quality | done @ 79ab5c8 |
| **Preflight** | Admin | Protected local checks pass on P and every triggered validation-only run passes. | Quality | done @ 79ab5c8 |
| **Release notes** | Technical Writer | One entry exists for each and only each user-facing Change; the User's check is the combined notes review and publication authorization after technical gates pass. | User | done (User input: "release_notes=approve") |
| **Documentation** | Technical Writer | Release-facing docs and version evidence build cleanly. | Quality | done @ 79ab5c8 |
| **Release verification** | Quality | Recorded evidence supports proceed with no open issue. | Admin | done (run by Project Manager; no separate Quality actor ran) |
| **Publication** | Admin@Crew1 | Admin and Quality record passing full P-to-R diff reviews; two-branch publication runs in the crew; release branch precedes tag and publication succeeds. | Project Manager | done (run by Project Manager; no separate Admin or Quality actor ran the full-diff reviews; P-to-R diff checked, see Publication) |
| **Closure** | Project Manager | Post-tag evidence, branch disposition, statistics, and locks are complete. | — | done (this PR) |

## Records

### Version

**Version:** 1.0.0<br>
**Tag:** `v1.0.0` (annotated, object `2fad47b`, on commit `c40e465`)<br>
**Release commit R:** `c40e4657f241d603322e5b9e3d0e261b74379cca` (squash of PR #9 onto `main`)

### Change Inventory

| Change | Integrated commit | Closed or User decision | Release notes classification | Example Sync |
|---|---|---|---|---|
| `readme-screenshots` | 4a812d2 | Closed; User accepted the screenshots (User input: "screenshot_decision=accept") | Added (README screenshots) | n/a (project has no examples directory) |
| `screenshot-env-main-checkout` | 01c1773 | Closed; User accepted the fix (User input: "env_fix_acceptance=accept") | Not listed: developer tooling of the screenshot script | n/a (project has no examples directory) |
| `default-models-haiku` | 26c61f4 | Closed (archived) | Changed (default model) | n/a (project has no examples directory) |
| `prefetch-app-desktop-icons` | earlier, archived | Closed (archived) | Added (desktop icons) | n/a (project has no examples directory) |

### Preflight

1. `cd docs && uv run python docs-build.py clean` (strict Sphinx build, `-W --keep-going`)
2. `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO`
3. Version check: `CHANGELOG.md` heading `## [1.0.0]`, `MARKETING_VERSION = 1.0.0` (both configurations), tag `v1.0.0`.

| Check | Command / evidence at P | Timing | Result |
|---|---|---|---|
| Preflighted commit P | `79ab5c83f5841d8cbd0fc9e4bb2168ad0806775e` | after P exists and before R | recorded |
| Docs build | `docs-build.py clean` at P: "[OK] Documentation built successfully!" | at P | pass |
| Unit tests | `xcodebuild test` at P: "Executed 36 tests, with 0 failures", "TEST SUCCEEDED" | at P | pass |
| Version agreement | `## [1.0.0]` in CHANGELOG; `MARKETING_VERSION = 1.0.0` ×2 in `VibeOS.xcodeproj/project.pbxproj`; no `v1.0.0` tag on origin yet | at P | pass |

### Revalidation

| Trigger | Observable evidence | Fired |
|---|---|---|
| Workflow input changed | No file under `.github/workflows/` changed in the release (`git diff origin/development -- .github/workflows`). | no |
| Environment change | Not applicable: no change to the build environment. | no |

| Validation-only run | User permission | Result |
|---|---|---|
| none | — | — |

### Release Verification

**Version and tag:** 1.0.0 / `v1.0.0`<br>
**Judgment:** proceed. Evidence: docs strict build and 36 unit tests passed at P (`79ab5c8`); CI `test` passed on PR #8 (run `51586285948`); on PR #9 the first `test` run was cancelled by the runner queue with no steps and passed after `gh run rerun --failed` (run `51587328379`); `only-from-development` passed (run `51587328482`).<br>
**Open issues:** None

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| — | — | — | — | No findings | — |

### Publication

| Release notes authorization | Commit / reference | Admin full-diff review | Quality full-diff review |
|---|---|---|---|
| User input: "release_notes=approve" | `CHANGELOG.md` at `a69ca4b` | not run as a separate actor; the Project Manager checked the P-to-R diff | not run as a separate actor (same check) |

| P-to-R full diff review | Branch push | Tag push | Workflow / publication evidence |
|---|---|---|---|
| `git diff --stat 79ab5c8 c40e465` = `docs/changes/release-v1.0.0.md` only (+116); the release content is the same as P | `release/v1.0.0` at `5c049d9` (PR #8, squash to `development` `862cfec`) | `v1.0.0` → `2fad47b` on `c40e465` (PR #9 squash to `main`) | Release https://github.com/hubertusgbecker/vibeos/releases/tag/v1.0.0 (not draft, not pre-release); `main` README shows `Screenshots/*.png`; `only-from-development` passed |

### Closure

| Back-merge / branch disposition | Pushes | Statistics | Lock release | Commit |
|---|---|---|---|---|
| `main` and `development` have identical trees (`git diff origin/development origin/main` empty); `release/v1.0.0` kept on origin as the release record | `release/v1.0.0` (`5c049d9`), `development` (`862cfec`), `main` (`c40e465`), tag `v1.0.0` (`2fad47b`); this closure PR goes through `development` to `main` | `.syspilot/stats/release-v1.0.0-stat.md` (git-ignored local record, not committed): 60 calls, 12.2 AIU, Project Manager. Window starts at explicit `2026-12-24 13:19:51 +0100` (first release commit `a69ca4b`), since the Release start row has no `checked @ <sha>` gate for the script | `release-slot` and `Crew1` released by Project Manager | this PR (closure commit) |
