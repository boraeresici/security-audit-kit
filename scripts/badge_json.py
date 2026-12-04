#!/usr/bin/env python3
"""A shields.io endpoint badge from a scan's summary.json, as text, not a score (F46).

    scripts/badge_json.py docs/security/scan-findings/summary.json   # prints one line of JSON

The message is the verdict and how much was inspected:
  "pass · 4/4 inspected"                       every inspected dimension passed      green
  "pass · 4/5 inspected (1 not inspected)"     one was skipped, indeterminate, ...   yellow
  "pass · 4/4 inspected (1 with findings, not blocking)"  soft findings, said            yellow
  "blocked · secret, sast"                     the gate blocked                      red
  "incomplete · exit 2"                        the run failed without a blocking dim   orange
  "nothing inspected"                          no dimension was inspected            lightgrey
A dimension that was skipped or could not be inspected is never counted as passed; one that does not
apply to the repo (not_applicable) is left out of the count. A missing or unreadable summary, or one
from a command other than `all`, is "not run", grey: never a pass.
"""
import json
import sys

INSPECTED_OK = {"pass", "findings"}          # findings that did not block (soft) still mean "looked"


def _out(message, color):
    return {"schemaVersion": 1, "label": "self-audit", "message": message, "color": color}


def badge(path):
    try:
        with open(path, encoding="utf-8") as f:
            s = json.load(f)
        dims = s["dimensions"]
        gate = s.get("gate") or {}
        blocked = [str(b) for b in (gate.get("blocked_by") or [])]
        rc = int(gate.get("exit_code", s.get("exit_code")))
        if s.get("command") != "all" or not isinstance(dims, list) or not all(isinstance(d, dict) for d in dims):
            raise ValueError("not an `all` run")
    except (OSError, ValueError, KeyError, TypeError, AttributeError):
        return _out("not run", "lightgrey")
    if blocked:
        return _out("blocked · " + ", ".join(blocked), "red")
    if rc != 0:
        return _out(f"incomplete · exit {rc}", "orange")
    counted = [d for d in dims if d.get("status") != "not_applicable"]
    looked = [d for d in counted if d.get("status") in INSPECTED_OK]
    missed = [d for d in counted if d.get("status") not in INSPECTED_OK]
    soft = [d for d in looked if d.get("status") == "findings"]
    if not looked:
        return _out("nothing inspected", "lightgrey")
    msg = f"pass · {len(looked)}/{len(counted)} inspected"
    notes = []
    if missed:
        notes.append(f"{len(missed)} not inspected")
    if soft:
        notes.append(f"{len(soft)} with findings, not blocking")
    if notes:
        msg += " (" + "; ".join(notes) + ")"
    return _out(msg, "yellow" if (missed or soft) else "brightgreen")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        sys.exit(2)
    print(json.dumps(badge(sys.argv[1]), ensure_ascii=False))
