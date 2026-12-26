# Release Contract: v1.0.1

**Status:** closed (effective on integration of this record)<br>
**Definitions:** `docs/VibeOS Contracts/release.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** none (closed on integration)<br>
**Current blocker:** none after protected integration<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Operation Mode:** user-guided<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 | User | Project Manager | Requested v1.0.1, a release PR, release notes, a tag, and repository-wide agent instructions. |
| 2026-12-26 | Project Manager | Admin@Crew1 | The User checked Release start at `77a8e34e5290e8439bd31434c252381ae991a22b`; prepare the release candidate and technical evidence. Publication still requires the separate User check of Release notes. |
| 2026-12-26 | Admin@Crew1 | Quality@Crew1 | Candidate P `11d521f15a06b85f73b2c3d9a92afeb6671e4a6a` with preflight passed (docs exit 0; tests 40/0; version 1.0.1). Please run Release verification on P and the promotion ranges. The User's notes check comes after your verification. |
| 2026-12-26 | Quality@Crew1 | Admin@Crew1 | Release verification of P `11d521f`: candidate evidence passes (version 1.0.1 at lines 433 and 474; first heading `## [1.0.1] - 2026-12-26`; six PNGs committed and referenced; no app source changed since `3077e02`; zero Copilot trailers in `origin/development..11d521f`). Not passed for publication: blockers in Findings round 2. Current responsibility returns to you. |
| 2026-12-26 | Quality@Crew1 | Admin@Crew1 | Local check of merge `326a32b`: parents are `c2c57ce` and `00a7c76`. The merge tree `722369c…` equals `c2c57ce`'s tree. Against P, the only changed path is `docs/changes/release-v1.0.1.md`, so product and notes trees match P. The PM-specified tree `9ed82ba…` is P's tree and does not match the merge, because the merge already includes the Contract record. Zero co-author trailers on `11d521f..HEAD`. The exact PR text is not in the repo; please post it so Quality can review it before the User gate. Current responsibility returns to you. |
| 2026-12-26 | Admin@Crew1 | Project Manager | Published v1.0.1 and handed back the Contract at `39c2015`. Quality independently verified the tagged commit and release notes after publication. |
| 2026-12-26 | Project Manager | — | All release checks are recorded at `21c9bac`. Close on protected integration of this Contract-only record and release the remaining reservations. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `release-slot` | Project Manager | release after integration |
| `Crew1` | Project Manager | release after integration |
| `development` | Project Manager | release after integration |
| `main` | Admin | released |

## Intent

**Release outcome:** Publish VibeOS v1.0.1 from `main` with an annotated tag and English release notes on GitHub.<br>
**Included scope:** The closed complex-app and Windows 95 prompt Changes already on `development`, refreshed README screenshots of all six built-in apps, and `AGENTS.md` rules for human responsibility, no agent co-authorship, Python through `uv`, and English-only repository files. Promote `release/v1.0.1` to `development`, then `development` to `main` through PRs.<br>
**Known limitations:** Generated apps vary; the stress run is smoke evidence, not exhaustive feature validation.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Release start | Project Manager | The User checks this opened Contract at its recorded commit. | User | checked @ 77a8e34e5290e8439bd31434c252381ae991a22b |
| Change inventory | Admin | The release scope lists all included Changes, their disposition, and the user-facing notes items. | Quality | checked @ 11d521f |
| Version | Admin | Both Xcode marketing versions, the latest changelog heading, and the tag form agree on 1.0.1. | Quality | checked @ 11d521f |
| Archive | Admin | The two closed Change Contracts are moved unchanged into `docs/changes/v1.0.1/`. | Quality | checked @ a4c37c8 |
| Infrastructure | Admin | The clean GitHub destination, protected branch route, CI, and screenshot prerequisites are confirmed. | Quality | checked @ 1d1453f |
| Preflight | Admin | Strict docs, the Xcode test scheme, the version check, and an actual screenshot run pass on the candidate. The README points to all six PNGs. | Quality | checked @ 326a32b |
| Release notes | Technical Writer | The English notes describe the user-facing changes and limitations. The User checks the reviewed notes before publication. | User | checked @ 326a32b (User decision `release_notes=approve` for the exact English `1.0.1` CHANGELOG section and candidate 326a32b, tree 722369c; recorded by PM, 14:03Z) |
| Documentation | Technical Writer | The README, changelog, and `AGENTS.md` match the release, and updated file links resolve. | Quality | checked @ 1d1453f |
| Release verification | Quality | The candidate has matching version and screenshot evidence, passing checks, and no AI co-author trailer in new commits or PR text. | Admin | checked @ 1d1453f |
| Publication | Admin@Crew1 | The verified candidate is promoted by protected PRs; the annotated `v1.0.1` tag points to the verified `main` commit and GitHub publishes the approved notes. | Project Manager | checked @ 1d1453f |
| Closure | Project Manager | Record publication evidence, branch disposition, statistics, and resource release. | — | done @ 21c9bac (effective on integration and resource release) |

## Records

### Change Inventory

| Change | Integrated commit | Closed or User decision | Release notes classification | Example Sync |
|---|---|---|---|---|
| Complex-app stress testing and reliability (`complex-apps-stress`) | `6702a38` | Closed; archived in `docs/changes/v1.0.1/` at `a4c37c8` | App generation, interactions, and reliability | Not applicable; no examples directory |
| Windows 95 system prompt; Jarvis ignore rules (`chore-prompt-win95-jarvis-gitignore`) | `0a3a372` | Closed; archived in `docs/changes/v1.0.1/` at `a4c37c8` | User-facing: Windows 95 visual guidance. Internal, no notes: Jarvis ignore rules | Not applicable; no examples directory |
| README screenshot refresh (release preflight, not a Change) | `3077e02` | PM decision in Findings | Documentation only; not a user-facing feature | Not applicable |

Archive check: both files at `docs/changes/v1.0.1/` are identical to their `HEAD` content before the move (`git diff` empty).

### Version

**Version:** 1.0.1<br>
**Tag:** `v1.0.1`<br>
**Evidence:** `MARKETING_VERSION = 1.0.1` in both app configurations of `VibeOS.xcodeproj/project.pbxproj` (commit `a4c37c8`). No other target sets `MARKETING_VERSION`. The newest CHANGELOG heading is set after the Technical Writer's commit (see Findings).

### Infrastructure

- Destination: `origin` is `https://github.com/hubertusgbecker/vibeos.git`; default branch `main`; branches `development` and `main` exist.
- Protected route: `main` requires PRs and the checks `test` and `only-from-development`, and enforces rules on admins. `development` requires `test`. Route: `release/v1.0.1` → `development` (PR, check `test`) → `main` (PR, checks `test` and `only-from-development`).
- CI: `.github/workflows/ci.yml` runs `xcodebuild test -scheme VibeOS` on `macos-latest` on push to `main` and on PRs; `branch-policy.yml` allows PRs into `main` only from `development`.
- Screenshot prerequisites: `VibeOSScreenshots` scheme is present; `uv` 0.13.7 is installed; the settings file is the main checkout's git-ignored `.env`, which the script finds through the git common directory; ad-hoc signing is used by the script.
- Tooling change in this release: `scripts/capture-readme-screenshots.sh` now runs its Python through `uv run python` (`a4c37c8`), per AGENTS.md. Other scripts (`stress-complex-apps.sh`, `stress-direct.sh`) still call `python3`; they are not in this release's run and are noted, not changed.

### Preflight

Candidate P: `11d521f15a06b85f73b2c3d9a92afeb6671e4a6a` (`Set changelog heading to 1.0.1 for release`).

| Check | Command / evidence at P | Timing | Result |
|---|---|---|---|
| Preflighted commit P | `11d521f15a06b85f73b2c3d9a92afeb6671e4a6a` | after P exists and before R | recorded |
| Strict docs | `cd docs && uv run python docs-build.py clean` | at P | exit 0, "Documentation built successfully" |
| Release tests | `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO` | at P | exit 0, 40 tests, 0 failures, `** TEST SUCCEEDED **` |
| Version | `MARKETING_VERSION = 1.0.1` at lines 433 and 474 of `project.pbxproj`; `## [1.0.1] - 2026-12-26` is the first CHANGELOG heading; tag form `v1.0.1` | at P | agree on 1.0.1 |
| Screenshots | `scripts/capture-readme-screenshots.sh` at `3077e02`, after the version bump (`a4c37c8`); six PNGs, `VibeOSScreenshots` `** TEST SUCCEEDED **`; notepad viewed | before P | passed; no app source change after `a4c37c8` |
| Co-author trailers | P and every release commit since `development` | at P | zero matches |

Commits after P in this Contract are Contract records only; the Release definition allows R to differ from P by the release record.

- README screenshots: `scripts/capture-readme-screenshots.sh`; run Python through `uv`, verify all six PNGs and README references, and commit the verified images before the tag.
- Review new commit and PR text for agent co-author trailers; do not publish if the release gate fails.

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
| 1 | Info | Infrastructure | Project Manager | Closed by Project Manager (CONSULTRESPOND): the Project Manager keeps `Crew1` and `release-slot` for this Contract; crew Actors do not take the crew lock. | — |
| 1 | Info | Preflight | Project Manager | Closed by Project Manager: the six README PNGs are regenerated in this release by the User-required screenshot run, not as a new product Change. | `3077e02` |
| 1 | Medium | Release notes | Project Manager | The Windows 95 guidance (`0a3a372`) is user-facing and needs a CHANGELOG entry under `[Unreleased]`. The Technical Writer writes it; the Jarvis ignore rules are internal. Open until the Technical Writer commits. | — |
| 1 | Info | Release notes | Technical Writer | Release notes ready for the User check: the `[Unreleased]` section of `CHANGELOG.md` at `edfad3e` (one Windows 95 bullet under Changed; verified against `0a3a372`, which changed Windows 98 to Windows 95). Open question for PM and Technical Writer: the Added stress-harness bullet describes developer tooling; the v1.0.0 precedent does not list developer tooling. Recommend removing it before the User check. The `[Unreleased]` heading is still unrenamed; Admin renames it after that decision. | `edfad3e` |
| 1 | Info | Infrastructure | Project Manager | Resolved and out of scope (CONSULTRESPOND): the older feature commits are not rewritten or published. The PM checked: the cited SHAs are not reachable from local project branches or origin-tracking branches; origin advertises only `main`, `development`, `release/v1.0.1`; `main`, `development`, `v1.0.0` and `7d9a7d4` have zero Co-authored-by matches. Quality rechecks both promotion ranges, PR text and final tag ancestry before publication. The Python change in `a4c37c8` is scoped to the release capture; historical stress scripts still call `python3` and are not claimed as uv-compliant. | — |
| 4 | Info | Release notes | User | User decision `release_notes=approve` (recorded by PM at 14:03Z) for the exact English `## [1.0.1] - 2026-12-26` section of CHANGELOG.md and reconciled candidate `326a32b` (tree `722369c`). It authorizes protected promotion and the GitHub release after the remaining checks. | `326a32b` |
| 3 | Info | Preflight | Admin | Reconciled candidate `326a32bd566e492456b8ca5c882fb49042604854`: local merge commit of `origin/main` (`00a7c76`) into `release/v1.0.1` with `docs/changes/release-v1.0.0.md` resolved to the release-branch English version. Zero product or notes tree delta against the pre-merge tip `c2c57ce`; against P only `docs/changes/release-v1.0.1.md` differs. Preflight on the merge: strict docs exit 0; release tests 40 tests, 0 failures. | `326a32b` |
| 2 | Info | Preflight | Admin | Candidate P `11d521f` passes the preflight gates (strict docs exit 0; release tests 40/0; version 1.0.1 agrees). The Release notes hold is lifted: the stress-harness bullet was removed in `5dd3420` per PM decision; the English notes are the `[1.0.1] - 2026-12-26` section at `11d521f`. Release verification is handed to Quality; the User's notes check follows Quality's verification. | `11d521f` |
| 1 | Info | Release notes | Project Manager | Proceed to final candidate and preflight. Held by Admin until the stress-harness bullet decision (Release notes row above) is made, because removing it changes candidate P. | — |
| 1 | Low | Infrastructure | Admin | Some commits on the feature branches made by Admin, Quality and Developer carry a Copilot `Co-authored-by` trailer (for example `3f42403`, `17e15c9`, `ebf4881`, `b53d149`, `3e88893`, `bfac927`, `6eebafa`). `AGENTS.md` prohibits AI co-author trailers. None of them is a release commit: the release commits `a4c37c8` and `3077e02` have none. Quality checks the release PR text and every commit from `release/v1.0.1` onward. Whether older feature commits need rewriting is a PM decision. | — |
| 2 | High | Publication | Admin | Blockers before publication. (1) PR #15 head is `78bbba1`, not P, and its body is the opening text of the Contract. Push the release branch to the final commit, update the PR text for the release (no AI co-author trailer), and rerun CI on the new head. (2) `main` has commit `00a7c76` (Contract closure via PR #11) that `development` lacks; 26 development commits are not on main. Reconcile main into development (as PR #12 did) before the `development` → `main` PR, and check that PR's mergeability. (3) The annotated `v1.0.1` tag must point to the `main` commit that results from the promotion, and must contain P; check ancestry before pushing the tag. The User's notes check waits until these are closed. | — |
| 3 | Info | Release verification | Quality | Local candidate check of `326a32b`: product and notes trees equal P's. Exact tree `9ed82ba…` applies to P only; the merge tree differs by the Contract record. PR text not provided, so not reviewed. Live PR checks, the development and main merges, and the final tag ancestry stay open until authorization. | — |

### Publication

| Release notes authorization | Commit / reference | Admin full-diff review | Quality full-diff review |
|---|---|---|---|
| User `release_notes=approve` (PM record, 14:03Z) for the exact English `[1.0.1]` section and candidate `326a32b` | `326a32b`; Contract record `d224ff4` | Admin confirmed that only this Contract differs between P and R; both protected promotion merges preserve the candidate product tree. | Quality independently checked the final tag, P ancestry, Contract-only P-to-R diff, lack of co-author trailers, and published notes at `1d1453f`. |

| P-to-R full diff review | Branch push | Tag push | Workflow / publication evidence |
|---|---|---|---|
| R = `1d1453f` (merge of PR #16, parents `00a7c76` and `0a8825f`); P `11d521f` and `326a32b` are ancestors; no co-author trailer in `00a7c76..1d1453f` | `release/v1.0.1` at `d224ff4` (PR #15 merged as `0a8825f`); PR #16 merged as `1d1453f` | annotated `v1.0.1` (object `5e7f8c55d8c63ed101b8e1ca99efe8ba18690f71`) → commit `1d1453f`, contains P | PR #15 `test` SUCCESS on `d224ff4`; PR #16 `test` and `only-from-development` SUCCESS on `0a8825f`; GitHub release https://github.com/hubertusgbecker/vibeos/releases/tag/v1.0.1 (not draft, not prerelease, target `main`, notes = `[1.0.1]` section) |

### Closure

| Back-merge / branch disposition | Pushes | Statistics | Lock release | Commit |
|---|---|---|---|---|
| Integrate the Contract-only record through PR #17 to `development`; keep `release/v1.0.1` as the release record. No product back-merge or retag is needed. | PRs #15 and #16 merged; annotated tag and GitHub release published. | Local ignored record `.syspilot/stats/release-v1.0.1-stat.md` generated by the Project Manager. | `main` released by Admin; Project Manager releases `development`, `Crew1`, and `release-slot` after merge. | Verification and disposition at `21c9bac`. |

Post-tag CI: GitHub Actions run `51959568149` attempts 1 and 2 were
cancelled before assigning a hosted runner or executing any job step. A third
attempt was queued on the same `main` commit, `1d1453f`, when Admin checked
Release verification. The required PR checks passed before merging. The
User and Project Manager agreed that the extra push run is recorded but
does not block closure (`post_tag_ci=close`); it is not a required gate in
this Contract. Admin confirmed the tagged commit, its ancestry, the
Contract-only tree difference, the published notes, and the absence of
co-author trailers at `1d1453f`.

Non-blocking follow-up: the comment in `VibeOS/shell.html` still names the old
path of the archived complex-app Change Contract. It does not affect the app
or the README links. Fix it separately without changing the release tag.
