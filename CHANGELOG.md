# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.0.0] - 2026-12-24

### Added
- First version of VibeOS: a native macOS shell that lets a Claude model create the apps of a retro desktop on demand.
- Desktop icon for each app of the prefetch list (`VIBEOS_PREFETCH_APPS` or the built-in list). A double click opens the app. The six built-in apps have their own Windows 95 style icon; other apps get a plain default icon.
- `.env.example` lists every setting with its default value.
- MIT license and README.
- Unit tests with a local fake of the Anthropic API.
- Shared Xcode scheme and a GitHub Actions workflow that builds and tests the project.
- README screenshots of the six standard apps (Notepad, Calculator, Paint, Minesweeper, Solitaire, WordPad) in `Screenshots/`. `scripts/capture-readme-screenshots.sh` regenerates them through the XCUITest target `VibeOSUITests` (scheme `VibeOSScreenshots`). Run it at every release.

### Changed
- The default model is `claude-haiku-5-5` for new apps and AI calls, and `claude-sonnet-5-5` for changes to an existing app. The new variable `VIBEOS_MODEL_COMPLEX` sets the second one. Both are read from `.env` too.
- The `.env` file is searched relative to the working directory, the app bundle and the data directory. No path is fixed at build time.
- `VIBEOS_PREFETCH`, `VIBEOS_PREFETCH_APPS`, `VIBEOS_CONCURRENCY` and `VIBEOS_AUTOOPEN` are also read from `.env`. Real environment variables still win.
