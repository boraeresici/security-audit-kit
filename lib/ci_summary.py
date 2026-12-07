#!/usr/bin/env python3
"""The CI job summary for ci/gate.sh (F48): what blocked, what was not inspected, and what the change
does to the gate itself. Markdown, for $GITHUB_STEP_SUMMARY or any CI log. Stdlib only.

Usage: ci_summary.py <summary.json> <gate-files> <judge> <state> <scan-rc> [<base>]
  gate-files: `git diff --name-status` lines for the change's vendored kit and CI workflows
  judge:      base | change | own (whose kit ran; see ci/gate.sh)
  state:      ok | verify (verify failed, no scan) | links (symlinks on the results path, no scan)

Everything shown comes from the repo under review (paths, reasons), so it is escaped as text: a
file name cannot add markup, a link with other text, an image or a heading to the summary. A bare
URL in a path may still be shown as a link by the renderer; it shows its own address.
"""
from __future__ import annotations

import json
import sys

JUDGE = {
    "base": "the base branch's kit (the change cannot alter what judges it)",
    "change": "**this change's own kit**: the base branch has none, so nothing earlier could hold it",
    "own": "this commit's own kit",
}
NOT_INSPECTED = {"skipped", "indeterminate", "error"}


def text(s, limit=200) -> str:
    """Repo-controlled text as inert markdown: one line, short, no markup."""
    s = " ".join(str(s if s is not None else "").split())[:limit]
    for ch in "\\`*_[]()<>#|!~":
        s = s.replace(ch, "\\" + ch)
    return s


def main(argv) -> int:
    if len(argv) < 5:
        print(__doc__)
        return 2
    path, gate_files, judge, state, src = argv[:5]
    base = argv[5] if len(argv) > 5 else ""
    out = ["## security-audit-kit", ""]
    if state == "links":
        out += ["**Blocked: symlinks under `docs/security/`.** The scan writes its results there, so it "
                "was not run. Commit no links on that path.", ""]
    elif state != "ok":
        out += ["**Blocked: `verify` failed.** The judging kit does not match its manifest, so nothing was "
                "scanned. Restore it with `bootstrap.sh <pinned tag>`.", ""]
    d = None
    if state == "ok":  # a failed verify ran no scan: any summary.json is an earlier run's, never this one's
        try:
            with open(path, encoding="utf-8") as fh:
                d = json.load(fh)
        except (OSError, ValueError):
            d = None
    if state == "ok" and d is None:
        out += ["**No `summary.json`: the scan did not finish.** Treat this run as blocked; see the log.", ""]
    if d is not None:
        gate = d.get("gate") or {}
        blocked = gate.get("blocked_by") or []
        verdict = "**Blocked by " + ", ".join(text(b) for b in blocked) + ".**" if blocked else (
            "**Nothing blocks.**" if src == "0" else f"**Blocked (exit {text(src)}).**")
        out += [verdict + " `GATE_STRICT=1`: a dimension that was skipped, indeterminate or errored blocks too.", ""]
        out += ["| Dimension | Status | Gate | Reason |", "|---|---|---|---|"]
        for x in d.get("dimensions") or []:
            st = x.get("status")
            mark = " ⚠" if st in NOT_INSPECTED else ""
            out.append(f"| {text(x.get('name'))} | {text(st)}{mark} | {text(x.get('gate'))} | {text(x.get('reason'))} |")
        out.append("")
        pc = d.get("policy_changes")
        if pc is None and base:
            out += ["Changes to the gate: not computed (no base the kit could resolve).", ""]
        elif pc:
            files = pc.get("files") or []
            inline = pc.get("inline_suppressions") or []
            if files or inline:
                out += [f"### Changes to the gate since {text(pc.get('base'), 12)}", "",
                        "Review these like code: each is legitimate one day and a bypass the next.", ""]
                out += [f"- `{text(f.get('change'), 2)}` {text(f.get('path'))}" for f in files]
                out += [f"- {text(i.get('added'))} × {text(i.get('marker'))} added in {text(i.get('path'))}" for i in inline]
                out.append("")
    try:
        with open(gate_files, encoding="utf-8") as fh:
            changed = [ln.rstrip("\n").split("\t") for ln in fh if ln.strip()]
    except OSError:
        changed = []
    if changed:
        out += ["### The vendored kit and CI workflows, changed in this pull request", "",
                ("They take effect for the next pull request after this one merges; this one was judged by "
                 "the base branch's kit. " if judge == "base" else
                 "**This change's own kit judged it**, edits included: review them before you merge. ")
                + "A kit change should be a pin update (`bootstrap.sh <tag>`), never a hand edit.", ""]
        out += [f"- `{text(c[0], 4)}` {text(c[-1])}" for c in changed]
        out.append("")
    out.append(f"Judged by {JUDGE.get(judge, text(judge))}.")
    print("\n".join(out))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
