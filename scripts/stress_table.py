#!/usr/bin/env python3
"""Turn stress result lines into a Markdown table.

Usage: stress_table.py <results.jsonl> <table.md>
Each line of the input is the JSON result of one app, with the extra field "key" (app01 to app10).
The table is written to the second file and printed.
"""
import json
import sys

src, dst = sys.argv[1:3]
rows = {}
for line in open(src):
    if line.strip():
        r = json.loads(line)
        rows[r["key"]] = r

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
    if r.get("apis"):
        details.append("- {}: API use {}".format(key, json.dumps(r["apis"])))
text = "\n".join(lines) + ("\n\nDetails (first entries):\n" + "\n".join(details) if details else "") + "\n"
open(dst, "w").write(text)
print(text)
