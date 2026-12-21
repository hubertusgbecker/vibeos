# Contributing

Thanks for your interest in VibeOS. Small, focused pull requests are easiest to review.

## Set up

1. Install Xcode and [Node.js](https://nodejs.org) (the tests use it for a fake API server).
2. Copy `.env.example` to `.env` and add your API key. The file is git-ignored.
3. Open `VibeOS.xcodeproj` and use the `VibeOS` scheme.

## Branches

- `main` is the default branch and holds released work only.
- `development` is where new work is collected.
- Nothing is pushed to either branch directly. Work on a feature branch, open a pull request into `development`, and let the CI pass.
- Only `development` is merged into `main`, also by pull request. The `Branch policy` check rejects any other pull request into `main`.

## Before you open a pull request

- Run the tests: **Product → Test** in Xcode, or

  ```sh
  xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'
  ```

- Add or update a test when you change behavior.
- Never commit secrets. Use `.env` for keys.
- Add a line to the `Unreleased` section of [CHANGELOG.md](CHANGELOG.md).

## Where things live

- `VibeOS/` holds the app. The desktop itself is `shell.html`. The rules for the model are in `SystemPrompt.swift`.
- `VibeOSTests/` holds the tests. `VibeOSTests/Mocks/` holds the fake Anthropic API.

By contributing you agree that your work is released under the [MIT License](LICENSE).
