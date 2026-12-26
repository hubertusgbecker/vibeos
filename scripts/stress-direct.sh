#!/bin/bash
# Stress test for really complex apps without UI automation. Usage: scripts/stress-direct.sh <round-label> [app01 app02 ...]
# It starts the real VibeOS.app once per app (same build, same WKWebView, same stress hook as the XCUITest run),
# waits for the result line that the app writes to VIBEOS_STRESS_FILE, and stops the app. It makes no screenshots;
# use scripts/stress-complex-apps.sh for those. It needs no macOS automation permission, so no dialog blocks it.
# Each app is made by a real API call, so the .env (or VIBEOS_ENV_FILE) needs a working endpoint.
# Any other VIBEOS_* variable you set (for example VIBEOS_MODEL) goes to the app. VIBEOS_STRESS_TIMEOUT sets the wait per app (default 900 s).
# Results: build/stress/<round-label>.jsonl and build/stress/<round-label>.md. The build/ folder is git-ignored.
set -euo pipefail

LABEL="${1:?Usage: scripts/stress-direct.sh <round-label> [app01 app02 ...]}"
shift || true
WANT=" $* "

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

OUT="$ROOT/build/stress"
RAW="$OUT/$LABEL.raw"
DERIVED="$ROOT/build/DerivedData"
TIMEOUT="${VIBEOS_STRESS_TIMEOUT:-900}"
rm -rf "$RAW"
mkdir -p "$RAW"

cd "$ROOT"
if ! xcodebuild build -project VibeOS.xcodeproj -scheme VibeOS -destination 'platform=macOS' \
     -derivedDataPath "$DERIVED" CODE_SIGNING_ALLOWED=NO > "$OUT/$LABEL-build.log" 2>&1; then
  tail -n 20 "$OUT/$LABEL-build.log" >&2
  exit 1
fi
BIN="$DERIVED/Build/Products/Debug/VibeOS.app/Contents/MacOS/VibeOS"

# The app names live in the XCUITest file, so both runners use the same list.
APPS="$(python3 - <<'PY'
import re
src = open("VibeOSUITests/ComplexAppStressTests.swift").read()
for key, name in re.findall(r'\("(app\d\d)", "([^"]+)"\)', src):
    print(key + "\t" + name)
PY
)"

while IFS=$'\t' read -r key name; do
  if [ "$WANT" != "  " ] && [[ "$WANT" != *" $key "* ]]; then continue; fi
  work="$(mktemp -d)"
  result="$work/result.jsonl"
  echo "== $key $name"
  # A fresh data dir means no cached app, so the app is made by a real API call. Prefetch stays off.
  VIBEOS_ENV_FILE="$ENV_FILE" VIBEOS_DATA_DIR="$work/data" VIBEOS_AUTOOPEN="$name" VIBEOS_PREFETCH=0 \
    VIBEOS_STRESS=1 VIBEOS_STRESS_FILE="$result" VIBEOS_UI_AUTOANSWER="${VIBEOS_UI_AUTOANSWER:-save:cancel}" \
    "$BIN" > /dev/null 2>&1 &
  pid=$!
  waited=0
  status=timeout
  while [ "$waited" -lt "$TIMEOUT" ]; do
    # The app also writes progress lines; the result is the first line that is not one.
    if [ -s "$result" ] && grep -qv '"status":"progress"' "$result"; then status=done; break; fi
    if ! kill -0 "$pid" 2>/dev/null; then status=crashed; break; fi
    sleep 2
    waited=$((waited + 2))
  done
  if [ "$status" = done ]; then
    grep -v '"status":"progress"' "$result" | head -n 1 > "$RAW/$key.json"
  else
    last="$(grep '"status":"progress"' "$result" 2>/dev/null | tail -n 1 || true)"
    printf '{"app":"%s","status":"%s","waitSecs":%d,"last":%s}\n' "$name" "$status" "$waited" "${last:-null}" > "$RAW/$key.json"
  fi
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  rm -rf "$work"
  cut -c1-160 "$RAW/$key.json"
done <<< "$APPS"

python3 - "$RAW" "$OUT/$LABEL.jsonl" <<'PY'
import json, os, sys

raw, dst = sys.argv[1:3]
with open(dst, "w") as f:
    for name in sorted(os.listdir(raw)):
        key = name[:-5]
        f.write(json.dumps(dict(json.load(open(os.path.join(raw, name))), key=key)) + "\n")
PY

python3 "$ROOT/scripts/stress_table.py" "$OUT/$LABEL.jsonl" "$OUT/$LABEL.md"
echo "Result table: $OUT/$LABEL.md"
