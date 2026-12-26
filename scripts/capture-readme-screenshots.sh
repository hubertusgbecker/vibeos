#!/bin/bash
# Capture one README screenshot per standard app into Screenshots/ at the repository root.
# Each app is made by a real API call, so the .env (or VIBEOS_ENV_FILE) needs a working endpoint.
# Run this at every release, before the release tag, so all screenshots come from the same build.
# Xcode can run the VibeOSScreenshots scheme's Test action, but only this script writes the PNGs into Screenshots/.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# A git worktree has no copy of the git-ignored .env; the main checkout holds it.
MAIN_ROOT="$(dirname "$(git -C "$ROOT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null || echo "$ROOT/.git")")"
ENV_FILE="${VIBEOS_ENV_FILE:-$ROOT/.env}"
if [ -z "${VIBEOS_ENV_FILE:-}" ] && [ ! -r "$ENV_FILE" ]; then
  ENV_FILE="$MAIN_ROOT/.env"
fi
if [ ! -r "$ENV_FILE" ]; then
  echo "No readable settings file at $ENV_FILE. Copy .env.example to .env and fill in your values." >&2
  exit 1
fi

RESULT="$ROOT/build/Screenshots.xcresult"
EXPORT="$ROOT/build/ScreenshotAttachments"
rm -rf "$RESULT" "$EXPORT"

# xcodebuild passes TEST_RUNNER_ variables to the test runner without the prefix.
# The test runner is sandboxed and cannot write into the repository, so the PNGs travel as result attachments.
export TEST_RUNNER_VIBEOS_ENV_FILE="$ENV_FILE"

cd "$ROOT"
# Ad-hoc signing: the UI test runner is killed at launch when the build is unsigned.
xcodebuild test \
  -project VibeOS.xcodeproj \
  -scheme VibeOSScreenshots \
  -destination 'platform=macOS' \
  -resultBundlePath "$RESULT" \
  CODE_SIGN_IDENTITY=-

xcrun xcresulttool export attachments --path "$RESULT" --output-path "$EXPORT" >/dev/null

mkdir -p "$ROOT/Screenshots"
uv run python - "$EXPORT" "$ROOT/Screenshots" <<'PY'
import json, os, shutil, sys

export_dir, out_dir = sys.argv[1], sys.argv[2]
standard = ["notepad", "calculator", "paint", "minesweeper", "solitaire", "wordpad"]
manifest = json.load(open(os.path.join(export_dir, "manifest.json")))
found = {}
for test in manifest:
    for att in test.get("attachments", []):
        base = att["suggestedHumanReadableName"].split("_")[0]
        if base in standard:
            found[base] = os.path.join(export_dir, att["exportedFileName"])
missing = [name for name in standard if name not in found]
if missing:
    sys.exit("No screenshot attachment for: " + ", ".join(missing))
for name in standard:
    shutil.copyfile(found[name], os.path.join(out_dir, name + ".png"))
PY

echo "Screenshots written to $ROOT/Screenshots:"
ls -1 "$ROOT/Screenshots"
