# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed
- Patches of an open app are kept after you close it, reopen it or restart VibeOS. A patch selects one element by `#identifier`. A patch is applied only when it will look the same after reopening; otherwise VibeOS asks the model once for the whole app, and tells you if the change could not be applied.
- When a change replaces the whole app, what you typed stays. Input without a matching field is saved as a "Recovered" text file on the desktop.
- A finished app is saved even when you closed its window while it was being made. A restart can no longer put an old answer into a new window. Events you trigger while the model works wait their turn.
- Desktop icons fill columns and scroll, so new files stay visible.
- Reopening an app shows its latest complete version, after generation, a full update, a repair or a background preparation. Edits in an open app no longer change the cached copy of its conversation, and a failed or cut-off answer leaves the cache unchanged. The cache format is unchanged.
- Apps, your files and your settings are written atomically, and the Mac answers every save. A failed save shows "Not saved - Retry" in the taskbar; the retry writes the same data without asking the model. VibeOS asks before you quit, restart or reset the key with unsaved changes. Damaged files are kept as a copy and reported, never silently replaced, and files that cannot be read are not overwritten. Atomic writes do not protect against every power loss.

## [1.0.1] - 2026-12-26

### Changed
- The apps the model makes now follow the Windows 95 look. The system prompt named Windows 98 before; it now says Windows 95 everywhere.
- The three size limits for apps are gone: the prompt no longer says "under 180 lines", the shell asks for up to 32000 output tokens (was 3500), and the client cap is 64000 (was 8192). Apps are now much longer and more complete.
- A click or an edit goes to the model only when the element has the attribute `data-ai` (and an id). Before, every element with an id sent an event, which cost one model request per click. Script can still call `vibe.event(text)`. Cached apps are made again (`CACHE_V` 13).
- New windows open at 80% of the desktop width and 86% of its height (minimum 520 by 380 pixels).
- Apps may use `alert`, `confirm` and `prompt`: the iframe sandbox now has `allow-modals`, and the host opens a native dialog (also for `prompt`, which had no handler). Before, `confirm` and `prompt` returned at once with "no" and "nothing", so delete confirmations and rename dialogs of generated apps did nothing.
- An app that throws an uncaught error within 20 seconds after it starts goes back to the stronger model once or twice with the error text. The full document that comes back replaces the app.
- An answer that is cut at the token limit is continued up to three times (for requests with a limit of 4000 tokens or more). A stream that ends without a stop reason counts as a failure and is tried again, and the shell drops the partial text of the failed try. Before, the text of two tries could end up in one app.
- A new app that is not one of the common apps gets a short feature plan from the model first, and the plan goes into the request that makes the app. A request with a plan goes to the stronger model, because the default model used up its whole output budget without writing text when a plan was present. `VIBEOS_PLAN=0` turns the plan off.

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
