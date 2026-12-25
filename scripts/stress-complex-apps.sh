#!/bin/bash
# Stress test for really complex apps. Usage: scripts/stress-complex-apps.sh <round-label> [app01 app02 ...]
# Each app is made by a real API call, so the .env (or VIBEOS_ENV_FILE) needs a working endpoint.
# Any other VIBEOS_* variable you set (for example VIBEOS_MODEL) is passed to the app.
# Results go to build/stress/<round-label>.md, the JSON lines to build/stress/<round-label>.jsonl,
# and one screenshot per app to build/stress/<round-label>/. The build/ folder is git-ignored.
set -euo pipefail

LABEL="${1:?Usage: scripts/stress-complex-apps.sh <round-label> [app01 app02 ...]}"
shift || true
APPS=("$@")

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
RESULT="$OUT/$LABEL.xcresult"
EXPORT="$OUT/$LABEL-attachments"
rm -rf "$RESULT" "$EXPORT" "$OUT/$LABEL"
mkdir -p "$OUT"

# xcodebuild passes TEST_RUNNER_ variables to the test runner without the prefix.
export TEST_RUNNER_VIBEOS_ENV_FILE="$ENV_FILE"
export TEST_RUNNER_VIBEOS_STRESS_RUN=1
for name in $(env | grep -o '^VIBEOS_[A-Z_]*' | grep -v '^VIBEOS_ENV_FILE$' || true); do
  export "TEST_RUNNER_$name=${!name}"
done

ONLY=(-only-testing:VibeOSUITests/ComplexAppStressTests)
if [ ${#APPS[@]} -gt 0 ]; then
  ONLY=()
  for key in "${APPS[@]}"; do
    case "$key" in
      app01) t=testApp01RequirementsManagement ;;
      app02) t=testApp02TestManagement ;;
      app03) t=testApp03RobotGame ;;
      app04) t=testApp04VoxelWorld ;;
      app05) t=testApp05Spreadsheet ;;
      app06) t=testApp06CodeEditor ;;
      app07) t=testApp07Chess ;;
      app08) t=testApp08Terminal ;;
      app09) t=testApp09MusicTracker ;;
      app10) t=testApp10GanttPlanner ;;
      *) echo "Unknown app key: $key (use app01 to app10)" >&2; exit 1 ;;
    esac
    ONLY+=("-only-testing:VibeOSUITests/ComplexAppStressTests/$t")
  done
fi

cd "$ROOT"
# Ad-hoc signing: the UI test runner is killed at launch when the build is unsigned.
xcodebuild test \
  -project VibeOS.xcodeproj \
  -scheme VibeOSScreenshots \
  -destination 'platform=macOS' \
  -resultBundlePath "$RESULT" \
  "${ONLY[@]}" \
  CODE_SIGN_IDENTITY=- || echo "xcodebuild reported failures; the result table below shows what was measured."

xcrun xcresulttool export attachments --path "$RESULT" --output-path "$EXPORT" >/dev/null

python3 - "$EXPORT" "$OUT" "$LABEL" <<'PY'
import json, os, shutil, sys

export_dir, out_dir, label = sys.argv[1:4]
manifest = json.load(open(os.path.join(export_dir, "manifest.json")))
rows, shots = {}, {}
for test in manifest:
    for att in test.get("attachments", []):
        base = att["suggestedHumanReadableName"].split("_")[0]
        path = os.path.join(export_dir, att["exportedFileName"])
        if base.endswith("result"):
            rows[base[:-6]] = json.load(open(path))
        else:
            shots[base] = path
shot_dir = os.path.join(out_dir, label)
os.makedirs(shot_dir, exist_ok=True)
for key, path in shots.items():
    shutil.copyfile(path, os.path.join(shot_dir, key + ".png"))
with open(os.path.join(out_dir, label + ".jsonl"), "w") as f:
    for key in sorted(rows):
        f.write(json.dumps(dict(rows[key], key=key)) + "\n")

head = "| App | Status | Gen s | Chars | Lines | ~Tokens | Elements | Ids | Canvas | Clicked | Model events | Repairs | Mutations | JS errors | CSP blocks |"
lines = [head, "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
details = []
for key in sorted(rows):
    r = rows[key]
    chars = r.get("genChars", 0)
    lines.append("| {} {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} | {} |".format(
        key, r.get("app", ""), r.get("status"), r.get("genSecs", "-"), chars, r.get("genLines", "-"), round(chars / 3.6),
        r.get("elements", "-"), r.get("ids", "-"), r.get("canvases", "-"), r.get("clicked", "-"), r.get("events", "-"),
        r.get("repairs", "-"), r.get("mutations", "-"), len(r.get("errors", [])), len(r.get("csp", []))))
    for e in r.get("errors", [])[:5] + r.get("csp", [])[:5]:
        details.append("- {}: {}".format(key, e))
    if r.get("error"):
        details.append("- {}: {}".format(key, r["error"]))
text = "\n".join(lines) + ("\n\nDetails (first entries):\n" + "\n".join(details) if details else "") + "\n"
open(os.path.join(out_dir, label + ".md"), "w").write(text)
print(text)
PY

echo "Result table: $OUT/$LABEL.md  Screenshots: $OUT/$LABEL/"
