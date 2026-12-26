# Release Contract: v1.0.1

**Status:** active<br>
**Definitions:** `docs/VibeOS Contracts/release.md`. Read it first; this Contract applies.<br>
**Contract owner:** Project Manager<br>
**Current responsibility:** Admin@Crew1<br>
**Current blocker:** none<br>
**Created:** 2026-12-26<br>
**Assigned crew:** Crew1<br>
**Operation Mode:** user-guided<br>

## Handover log

| Date-Time | From Actor | To Actor | Note |
|---|---|---|---|
| 2026-12-26 | User | Project Manager | Requested v1.0.1, a release PR, release notes, a tag, and repository-wide agent instructions. |
| 2026-12-26 | Project Manager | Admin@Crew1 | The User checked Release start at `77a8e34e5290e8439bd31434c252381ae991a22b`; prepare the release candidate and technical evidence. Publication still requires the separate User check of Release notes. |

## Resources

| Resource | Held by | Status |
|---|---|---|
| `release-slot` | Project Manager | held |
| `Crew1` | Project Manager | held |
| `development` | Project Manager | not held |
| `main` | Admin | not held |

## Intent

**Release outcome:** Publish VibeOS v1.0.1 from `main` with an annotated tag and English release notes on GitHub.<br>
**Included scope:** The closed complex-app and Windows 95 prompt Changes already on `development`, refreshed README screenshots of all six built-in apps, and `AGENTS.md` rules for human responsibility, no agent co-authorship, Python through `uv`, and English-only repository files. Promote `release/v1.0.1` to `development`, then `development` to `main` through PRs.<br>
**Known limitations:** Generated apps vary; the stress run is smoke evidence, not exhaustive feature validation.

## Goals

| Goal | Owner | Oracle | Checked by | Status |
|---|---|---|---|---|
| Release start | Project Manager | The User checks this opened Contract at its recorded commit. | User | checked @ 77a8e34e5290e8439bd31434c252381ae991a22b |
| Change inventory | Admin | The release scope lists all included Changes, their disposition, and the user-facing notes items. | Quality | open |
| Version | Admin | Both Xcode marketing versions, the latest changelog heading, and the tag form agree on 1.0.1. | Quality | open |
| Archive | Admin | The two closed Change Contracts are moved unchanged into `docs/changes/v1.0.1/`. | Quality | open |
| Infrastructure | Admin | The clean GitHub destination, protected branch route, CI, and screenshot prerequisites are confirmed. | Quality | open |
| Preflight | Admin | Strict docs, the Xcode test scheme, the version check, and an actual screenshot run pass on the candidate. The README points to all six PNGs. | Quality | open |
| Release notes | Technical Writer | The English notes describe the user-facing changes and limitations. The User checks the reviewed notes before publication. | User | open |
| Documentation | Technical Writer | The README, changelog, and `AGENTS.md` match the release, and updated file links resolve. | Quality | open |
| Release verification | Quality | The candidate has matching version and screenshot evidence, passing checks, and no AI co-author trailer in new commits or PR text. | Admin | open |
| Publication | Admin@Crew1 | The verified candidate is promoted by protected PRs; the annotated `v1.0.1` tag points to the verified `main` commit and GitHub publishes the approved notes. | Project Manager | open |
| Closure | Project Manager | Record publication evidence, branch disposition, statistics, and resource release. | — | open |

## Records

### Version

**Version:** 1.0.1<br>
**Tag:** `v1.0.1`

### Change Inventory

| Change | Integrated commit | Release notes classification | Example Sync |
|---|---|---|---|
| Complex-app stress testing and reliability | `6702a38` | App generation, interactions, and reliability | Not applicable; no examples directory |
| Windows 95 prompt and Jarvis ignore rules | `0a3a372` | Windows 95 visual guidance; ignore rules are internal | Not applicable; no examples directory |

### Preflight

- Strict docs: from `docs/`, `uv run python docs-build.py clean`.
- Release tests: `xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO`.
- README screenshots: `scripts/capture-readme-screenshots.sh`; run Python through `uv`, verify all six PNGs and README references, and commit the verified images before the tag.
- Review new commit and PR text for agent co-author trailers; do not publish if the release gate fails.

### Findings & Final Approval

| Round | Severity | Goal | Owner | Finding or approval | Commit |
|---|---|---|---|---|---|
