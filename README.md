# VibeOS

**A desktop where nothing is installed and everything works anyway.**

VibeOS is a native macOS app that shows you a retro, Windows 95 style desktop.
The desktop is real code. The programs on it are not: when you open Notepad,
Minesweeper or an app you just made up, a Claude model writes that app on the
spot as a single HTML page, and the page runs in a window on your desktop. There
is no app list in the source code. You type a name, and the app appears.

Inspired by the vibeOS idea shown by Steve Sanderson at
[BUILD 2026](https://www.youtube.com/watch?v=7NfyZhV1dKM).

> **Heads-up:** every new app and every "smart" click is an API call to a
> language model. It costs tokens, and the result can be surprising. That is the
> point, but keep it in mind for your bill.

## What you get

- **A local shell.** Desktop icons, taskbar, Start menu, window frames, clock and
  balloon notifications are plain HTML, CSS and JavaScript in
  [`shell.html`](VibeOS/shell.html). They react instantly and cost nothing.
- **Apps on demand.** Choose **Start → Run…** (or **Find…**), type any app name
  and watch it stream in. Calculators calculate, games play, notepads save.
- **Apps that stay.** Every generated app is cached on disk, so it opens
  instantly the next time, also after a restart. The cache holds the latest
  complete version of each app. A failed or cut-off answer does not replace it.
- **Safe saving.** Apps, files and settings are written atomically, and every
  save is confirmed. A failed save shows "Not saved - Retry" in the taskbar.
  Damaged files are kept as a copy. Atomic writes are not a guarantee against
  every power loss.
- **Common apps in advance.** At start the shell quietly prepares Notepad,
  Calculator, Paint, Minesweeper, Solitaire and WordPad in the background. Each
  of them has its own desktop icon in the Windows 95 style, and a double click
  opens it. Any other app in the list gets a plain default icon. You can change
  this list with `VIBEOS_PREFETCH_APPS`.
- **A shared file system.** Apps read and write the same persistent files, so a
  note saved in one app can be opened in another. Files in `/Desktop/` show up
  as desktop icons.
- **Apps that talk to each other and to the OS.** They can open other apps, add
  desktop icons, show notifications, export files to your Mac, use the camera
  and ask the model questions at run time.
- **Generative music.** Apps can play deterministic, generated music and read
  its levels to draw a visualizer, so no app has to ship its own audio code.
- **Screenshots.** Press `Cmd+Shift+3` to save the desktop as a PNG.

## How it works

```
open app ─▶ shell sends the app name to the model
         ─▶ model streams back ONE self-contained HTML document
         ─▶ shell mounts it in a sandboxed iframe and injects the `vibe` API
         ─▶ the app runs locally, so most clicks cost nothing
         ─▶ elements marked data-ai (with an id R1, R2, …) report events to
            the model, which answers with small patches or a new document
```

A few design choices are worth knowing:

- **Small updates, not full re-renders.** For an event, the model usually
  answers with `<vibe-patch select="#R7">…</vibe-patch>` blocks. The shell swaps
  only that part of the page, so the app keeps running and few tokens are used.
  A patch selects one element by its `id` (`#identifier`); the id must match
  exactly one element. The shell applies a patch only when it will look the same
  after you reopen the app; otherwise it asks once for the whole app. When the
  whole app is replaced, what you typed stays; input without a matching field is
  saved as a "Recovered" text file on the desktop.
- **Isolated apps.** Each app lives in an iframe with `sandbox="allow-scripts allow-modals"`.
  It has no network, no cookies and no `localStorage`. `alert`, `confirm` and
  `prompt` open a native dialog. Anything an app wants to keep goes through `vibe.fs`.
- **Live preview.** While an app streams in, a second script-free iframe shows
  the page as it grows.
- **A thin native layer.** The Swift side hosts a `WKWebView`, streams requests
  to the Anthropic API, retries when the API is rate limited, and stores data on
  disk. All rules for the model live in one place:
  [`SystemPrompt.swift`](VibeOS/SystemPrompt.swift).

## Requirements

- macOS 13 or newer
- Xcode (the project uses Swift 5 and SwiftUI)
- An Anthropic API key from <https://console.anthropic.com>, or an
  Anthropic-compatible gateway such as LiteLLM

## Get started

```sh
git clone https://github.com/hubertusgbecker/vibeos.git
cd vibeos
cp .env.example .env      # then put your key into .env
open VibeOS.xcodeproj     # choose the VibeOS scheme and press Run
```

You can also skip the `.env` file. If no key is found, the app asks for one at
the first start and keeps it in its preferences. Use **VibeOS → Reset API Key…**
to change it later.

## Screenshots

One screenshot per standard app, taken from the desktop at release. Generated
apps differ between runs, so these are a snapshot.

<table>
<tr>
<td><img src="Screenshots/notepad.png" alt="Notepad in VibeOS" width="420"><br>Notepad</td>
<td><img src="Screenshots/calculator.png" alt="Calculator in VibeOS" width="420"><br>Calculator</td>
</tr>
<tr>
<td><img src="Screenshots/paint.png" alt="Paint in VibeOS" width="420"><br>Paint</td>
<td><img src="Screenshots/minesweeper.png" alt="Minesweeper in VibeOS" width="420"><br>Minesweeper</td>
</tr>
<tr>
<td><img src="Screenshots/solitaire.png" alt="Solitaire in VibeOS" width="420"><br>Solitaire</td>
<td><img src="Screenshots/wordpad.png" alt="WordPad in VibeOS" width="420"><br>WordPad</td>
</tr>
</table>

To regenerate them, put a working `.env` in the project folder (or set
`VIBEOS_ENV_FILE`; a worktree falls back to the `.env` of the main checkout) and run:

```sh
scripts/capture-readme-screenshots.sh
```

The script runs the `VibeOSScreenshots` scheme in Xcode (XCUITest) and writes
the PNG files into `Screenshots/`. It needs a model endpoint, and it takes about
two minutes. Run it at release, before the release is tagged.

## Tests

The unit tests need [Node.js](https://nodejs.org) on your `PATH`. The client
tests start a small fake of the Anthropic API from
[`VibeOSTests/Mocks/anthropic-mock.mjs`](VibeOSTests/Mocks/anthropic-mock.mjs), so they run
offline and cost nothing. Run them in Xcode with the `VibeOS` scheme
(**Product → Test**), or from the terminal:

```sh
xcodebuild test -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS'
```

## Configuration

Settings come from real environment variables first, then from a `.env` file.
`VIBEOS_ENV_FILE` and `VIBEOS_DATA_DIR` are the exception: set them as real environment variables (the shared Xcode scheme sets `VIBEOS_ENV_FILE`); a value in `.env` has no effect.
Nothing is fixed at build time. The app is not sandboxed and takes the first
`.env` it can read from these places:

1. the file named by `VIBEOS_ENV_FILE` (then no other place is searched)
2. the working directory
3. the folder that contains `VibeOS.app`
4. `~/Library/Application Support/VibeOS/.env`

When you run from Xcode, the shared `VibeOS` scheme sets `VIBEOS_ENV_FILE` to
the `.env` in the project folder. Never commit your real `.env`; it is git-ignored.

| Variable | Purpose | Default |
| --- | --- | --- |
| `VIBEOS_API_KEY` (or `ANTHROPIC_API_KEY`) | API key | asks at first start |
| `VIBEOS_BASE_URL` | API host. A trailing `/v1` is fine. | `https://api.anthropic.com` |
| `VIBEOS_MODEL` | Model for new apps and AI calls from apps | `claude-haiku-5-5` |
| `VIBEOS_MODEL_COMPLEX` | Model for changes to an existing app | `claude-sonnet-5-5` |
| `VIBEOS_SYSTEM_IN_USER` | Put the rules in the first user message, for gateways that drop the `system` field | off |
| `VIBEOS_CONCURRENCY` | Parallel generations, from 1 to 4 | `2` |
| `VIBEOS_PREFETCH` | `0`, `false` or `off` disables background preparation. The desktop icons stay. | on |
| `VIBEOS_PLAN` | `0`, `false` or `off` disables the short feature plan that a new app (not one of the common apps) gets before it is made. | on |
| `VIBEOS_REQUEST_TIMEOUT` | Seconds that a model stream may stay silent before the request fails and is tried again. | 300 |
| `VIBEOS_PREFETCH_APPS` | Comma separated list that replaces the default apps. Each app gets a desktop icon. An empty value means no app and no icon. | built-in list |
| `VIBEOS_AUTOOPEN` | App to open right after start | none |
| `VIBEOS_DATA_DIR` | Where cache, files and preferences are stored. Real environment only; a value in `.env` has no effect. | `~/Library/Application Support/VibeOS` |
| `VIBEOS_ENV_FILE` | Use exactly this `.env` file. Real environment only; a value in `.env` has no effect. | search order above |

Tip: the default model is the fast and cheap one. For richer apps, try a larger
model, for example `VIBEOS_MODEL=claude-sonnet-5-6`.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes are listed in [CHANGELOG.md](CHANGELOG.md).

## Using VibeOS

- **Open an app:** Start → Programs, Start → Run…, or a desktop icon. Each app in the prefetch list has its own desktop icon; double-click it to open the app.
- **Reset the app cache:** delete the `cache` folder inside the data directory.
- **Restart the desktop:** Start → Restart, or `Shift+Cmd+R`.
- **Take a screenshot:** `Cmd+Shift+3`, then choose where to save the PNG.
- **Camera apps:** macOS asks for permission the first time.

## Where your data lives

Everything stays on your Mac, in `~/Library/Application Support/VibeOS`
(or `VIBEOS_DATA_DIR`): generated apps in `cache/`, your files in `fs_*.json`
and desktop settings in `prefs.json`. The only data that leaves your machine is
what is sent to the model API you configured.

## Project layout

| Path | Contents |
| --- | --- |
| [`VibeOS/`](VibeOS) | The app: SwiftUI entry point, `WKWebView` host, API client, `.env` loader, storage |
| [`VibeOS/shell.html`](VibeOS/shell.html) | The whole desktop shell and the `vibe` API for apps |
| [`VibeOSTests/`](VibeOSTests) | Unit tests for the client, `.env` parsing and storage |
| [`VibeOSTests/Mocks/`](VibeOSTests/Mocks) | Fake Anthropic API used by the client tests |
| [`VibeOSUITests/`](VibeOSUITests) | UI tests: the README screenshots and the complex-app stress tests |
| [`scripts/`](scripts) | `capture-readme-screenshots.sh` (release helper) and `stress-complex-apps.sh` and `stress-direct.sh` (stress tests for complex apps) |
| [`Screenshots/`](Screenshots) | PNG screenshots of the standard apps, shown in this README |
| [`.github/workflows/`](.github/workflows) | CI: build and test on every push and pull request |

## License

Released under the [MIT License](LICENSE). Copyright (C) 2026 Dr. Hubertus Becker.
