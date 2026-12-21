# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- First version of VibeOS: a native macOS shell that lets a Claude model create the apps of a retro desktop on demand.
- MIT license and README.
- Unit tests with a local fake of the Anthropic API.
- Shared Xcode scheme and a GitHub Actions workflow that builds and tests the project.

### Changed
- The `.env` file is searched relative to the working directory, the app bundle and the data directory. No path is fixed at build time.
