#!/usr/bin/env python3
"""The README's measured-accuracy table, generated, never edited by hand (F45).

    scripts/trust_table.py --collect   # local eval outputs -> tests/eval/results/triage.json (commit it)
    scripts/trust_table.py --write     # tests/eval/results/triage.json -> README.md, README-tr.md, landing
    scripts/trust_table.py --check     # exit 1 when a table is not what --write would produce (e2e, CI)

--collect scores the promptfoo outputs listed in RUNS with tests/eval/score.mjs (node), so the numbers
are the scorer's, not retyped. The outputs themselves stay local (large); the summary is committed.
Every row carries its case count: with 19 REAL cases per split, one flip moves recall by ~5 points.
"""
import json
import os
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
RESULTS = ROOT / "tests/eval/results/triage.json"
# The runs the table reports: every measured run of the backend Claude Code runs the skills on, on the
# current labels, both splits, including the cross-check config's runs of the same model (one of which
# missed a case). An entry is a path, or (path, provider) for a multi-provider output.
RUNS = {
    "model": "Claude Opus 5.5",
    "provider": "claude-opus-5-5",
    "measured": "2026-12-01",
    # Held-out labels corrected after each was checked by running the code (tests/eval/README.md).
    "labels_corrected": {"date": "2026-12-01", "count": 2},
    "splits": [
        {"split": "dev", "outputs": ["tests/eval/output.opus55.dev.json"]},
        {"split": "held-out", "outputs":
            [f"tests/eval/output.opus55.holdout.v2.run{i}.json" for i in (1, 2, 3)]
            + [(f"tests/eval/output.xcheck.holdout.run{i}.json", "claude-opus-5-5") for i in (1, 2, 3)]},
    ],
}
KEYS = ("cases", "tp", "fp", "fn", "tn", "precision", "recall", "errors")
FILES = {
    "README.md": ("<!-- trust:measured:start -->", "<!-- trust:measured:end -->", "en"),
    "README-tr.md": ("<!-- trust:measured:start -->", "<!-- trust:measured:end -->", "tr"),
    "landing/index.html": ("<!-- trust:measured:start -->", "<!-- trust:measured:end -->", "html"),
}


def collect() -> int:
    splits = []
    for sp in RUNS["splits"]:
        runs = []
        for out in sp["outputs"]:
            out, provider = out if isinstance(out, tuple) else (out, None)
            with tempfile.NamedTemporaryFile(suffix=".json", delete=False) as t:
                tmp = t.name
            try:
                r = subprocess.run(["node", str(ROOT / "tests/eval/score.mjs"), str(ROOT / out)],
                                   env={**os.environ, "EVAL_SUMMARY_OUT": tmp}, capture_output=True, text=True)
                if r.returncode != 0:
                    print(f"trust_table: scoring {out} failed:\n{r.stdout}{r.stderr}", file=sys.stderr)
                    return 2
                found = json.loads(pathlib.Path(tmp).read_text())["rows"]
                if provider:
                    found = [x for x in found if x["provider"] == provider]
                if len(found) != 1:
                    print(f"trust_table: {out}: expected one row for {provider or 'the output'}, got {len(found)}",
                          file=sys.stderr)
                    return 2
                row = found[0]
            finally:
                os.unlink(tmp)
            runs.append({"output": out, **{k: row[k] for k in KEYS}})
        splits.append({"split": sp["split"], "runs": runs})
    data = {"model": RUNS["model"], "measured": RUNS["measured"], "labels_corrected": RUNS["labels_corrected"],
            "method": "tests/eval/README.md", "splits": splits}
    RESULTS.parent.mkdir(parents=True, exist_ok=True)
    RESULTS.write_text(json.dumps(data, indent=2) + "\n")
    print(f"trust_table: wrote {RESULTS.relative_to(ROOT)}")
    return 0


def pct_range(vals):
    lo, hi = min(vals), max(vals)
    f = lambda v: f"{round(v * 100, 1):g}%"
    return f(lo) if lo == hi else f"{f(lo)}–{f(hi)}"


def consistent(data):
    """What can be checked without the local outputs: the summary names the runs RUNS lists, in order,
    for the same model and dates, and each row's numbers add up. A hand edit that keeps the arithmetic
    consistent (a flipped case with its counts adjusted) cannot be seen here; --collect re-scores."""
    bad = []
    for k in ("model", "measured", "labels_corrected"):
        if data.get(k) != RUNS[k]:
            bad.append(f"{k} is {data.get(k)!r}, RUNS says {RUNS[k]!r}")
    want = [(sp["split"], [o[0] if isinstance(o, tuple) else o for o in sp["outputs"]]) for sp in RUNS["splits"]]
    have = [(sp["split"], [r.get("output") for r in sp["runs"]]) for sp in data["splits"]]
    if want != have:
        bad.append(f"the runs are not the ones RUNS lists: {have} != {want}")
    for sp in data["splits"]:
        cases = {r["cases"] for r in sp["runs"]}
        if len(cases) != 1:
            bad.append(f"{sp['split']}: runs disagree on the case count {sorted(cases)}")
        for r in sp["runs"]:
            tp, fp, fn, tn = r["tp"], r["fp"], r["fn"], r["tn"]
            # A run that scored nothing, or no REAL case, adds up and measures nothing (F47).
            if r["cases"] <= 0 or tp + fn == 0:
                bad.append(f"{sp['split']}: {r.get('output')}: no scored REAL cases; nothing was measured")
            if tp + fp + fn + tn != r["cases"]:
                bad.append(f"{sp['split']}: {r.get('output')}: tp+fp+fn+tn != cases")
            if tp + fp and abs(r["precision"] - tp / (tp + fp)) > 1e-9:
                bad.append(f"{sp['split']}: {r.get('output')}: precision != tp/(tp+fp)")
            if tp + fn and abs(r["recall"] - tp / (tp + fn)) > 1e-9:
                bad.append(f"{sp['split']}: {r.get('output')}: recall != tp/(tp+fn)")
            if r.get("errors"):
                bad.append(f"{sp['split']}: {r.get('output')}: {r['errors']} errored cases; a run with errors is not reported")
    return bad


def rows(data):
    out = []
    for sp in data["splits"]:
        r0 = sp["runs"][0]
        real = r0["tp"] + r0["fn"]
        out.append({"split": sp["split"], "cases": r0["cases"], "real": real, "runs": len(sp["runs"]),
                    "precision": pct_range([r["precision"] for r in sp["runs"]]),
                    "recall": pct_range([r["recall"] for r in sp["runs"]])})
    return out


def render(data, lang):
    rs = rows(data)
    lc = data["labels_corrected"]
    lo, hi = min(r["real"] for r in rs), max(r["real"] for r in rs)
    real = f"{lo}" if lo == hi else f"{lo}–{hi}"
    step = 100 / hi
    if lang == "html":
        body = "".join(
            f"<tr><td>{r['split']}</td><td>{r['cases']} ({r['real']} real)</td><td>{r['runs']}</td>"
            f"<td>{r['precision']}</td><td>{r['recall']}</td></tr>" for r in rs)
        return (f'<table class="measured"><thead><tr><th>Split</th><th>Cases</th><th>Runs</th>'
                f'<th>Precision</th><th>Recall</th></tr></thead><tbody>{body}</tbody></table>'
                f'<p class="note">{data["model"]}, measured {data["measured"]}. Small sample: {real} real '
                f'findings per split, so one flip moves recall by about {step:.1f} points or more. {lc["count"]} held-out '
                f'labels were corrected on {lc["date"]} after each was checked by running the code.</p>')
    if lang == "tr":
        head = "| Bolum | Vaka (gercek) | Kosu | Precision | Recall |\n|---|---|---|---|---|\n"
        body = "".join(f"| {r['split']} | {r['cases']} ({r['real']}) | {r['runs']} | {r['precision']} | {r['recall']} |\n" for r in rs)
        note = (f"\n{data['model']}, olcum {data['measured']}. Kucuk orneklem: bolum basina {real} gercek "
                f"bulgu; tek bir degisim recall'u en az yaklasik {step:.1f} puan oynatir. {lc['count']} held-out etiketi "
                f"{lc['date']} tarihinde, her biri kod calistirilarak dogrulandiktan sonra duzeltildi. Sayilar "
                f"[tests/eval/results/triage.json](tests/eval/results/triage.json) dosyasindan uretilir; "
                f"yontem: [tests/eval/README.md](tests/eval/README.md).")
        return head + body + note
    head = "| Split | Cases (real) | Runs | Precision | Recall |\n|---|---|---|---|---|\n"
    body = "".join(f"| {r['split']} | {r['cases']} ({r['real']}) | {r['runs']} | {r['precision']} | {r['recall']} |\n" for r in rs)
    note = (f"\n{data['model']}, measured {data['measured']}. Small sample: {real} real findings per "
            f"split, so one flip moves recall by about {step:.1f} points or more. {lc['count']} held-out labels were "
            f"corrected on {lc['date']} after each was checked by running the code. Generated from "
            f"[tests/eval/results/triage.json](tests/eval/results/triage.json); method: "
            f"[tests/eval/README.md](tests/eval/README.md).")
    return head + body + note


def apply(check: bool) -> int:
    data = json.loads(RESULTS.read_text())
    bad = consistent(data)
    if bad:
        print("trust_table: tests/eval/results/triage.json does not add up:\n  " + "\n  ".join(bad), file=sys.stderr)
        return 1
    stale = []
    for name, (start, end, lang) in FILES.items():
        p = ROOT / name
        s = p.read_text(encoding="utf-8")
        if start not in s or end not in s:
            print(f"trust_table: {name} has no {start} … {end} markers", file=sys.stderr)
            return 2
        i = s.index(start) + len(start)
        j = s.index(end)
        new = s[:i] + "\n" + render(data, lang) + "\n" + s[j:]
        if new != s:
            stale.append(name)
            if not check:
                p.write_text(new, encoding="utf-8")
    if check and stale:
        print(f"trust_table: stale table in {', '.join(stale)}: run scripts/trust_table.py --write", file=sys.stderr)
        return 1
    if not check:
        print(f"trust_table: {'updated ' + ', '.join(stale) if stale else 'already current'}")
    return 0


if __name__ == "__main__":
    arg = sys.argv[1] if len(sys.argv) > 1 else ""
    if arg == "--collect":
        sys.exit(collect())
    if arg in ("--write", "--check"):
        sys.exit(apply(arg == "--check"))
    print(__doc__, file=sys.stderr)
    sys.exit(2)
