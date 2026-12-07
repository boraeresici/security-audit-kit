"""Mutation self-test (F47): break a check on purpose and require the test suite to go red.

A green suite proves little if it would stay green with the check removed. Each mutant below is one
named way a check can stop working: the skipped-is-not-pass rule removed, `verify` returning 0, a
grader that always passes, a hook that exits 0 early, the two eval parsers disagreeing, a
zero-inspected guard dropped. Each is applied to a copy of the kit (CHECKSUMS regenerated, so only
the mutation differs) and the named suite is run on that copy. A mutant the suite does not kill is
a check nothing tests; an anchor that no longer matches exactly once fails too, so the list cannot
rot silently.

`baseline` runs both suites on the same copy with no mutation, and must stay green: a suite that
fails on the copy itself (a test that needs this repo's history, say) would "kill" every mutant.

Usage (from the repo root):
    python3 -I tests/mutants.py              # baseline, then every mutant (slow: e2e per mutant)
    python3 -I tests/mutants.py NAME...      # only those (CI runs one per job)
    python3 -I tests/mutants.py --list
Exit 0 = every mutant killed. Offline: the e2e suite runs with the system PATH, as in CI.
"""
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SYS_PATH = "/usr/bin:/bin:/usr/sbin:/sbin"

# name: (file, exact text, replacement, suite, what it stands for)
MUTANTS = {
    "skip-reads-as-pass": (
        "scan.sh",
        'dim_skip(){ warn "$1" "$2"; dim_mark skipped "$2"; }',
        'dim_skip(){ warn "$1" "$2"; }',
        "e2e", "a dimension whose tool is missing is no longer marked skipped"),
    "verify-returns-0": (
        "scan.sh",
        "printf '\\033[31m[scan:verify] integrity FAILED:\\033[0m\\n'; cat \"$issues\"; rm -f \"$issues\"; return 1",
        "printf '\\033[31m[scan:verify] integrity FAILED:\\033[0m\\n'; cat \"$issues\"; rm -f \"$issues\"; return 0",
        "e2e", "verify reports a tampered kit and still exits 0"),
    "pre-commit-exits-early": (
        "hooks/pre-commit",
        'if ! bash "$KIT/scan.sh" staged; then',
        'exit 0\nif ! bash "$KIT/scan.sh" staged; then',
        "e2e", "the pre-commit hook exits 0 before its scan"),
    "pre-push-exits-early": (
        "hooks/pre-push",
        'if ! bash "$ROOT/tools/security-audit-kit/scan.sh" verify; then',
        'exit 0\nif ! bash "$ROOT/tools/security-audit-kit/scan.sh" verify; then',
        "e2e", "the pre-push hook exits 0 before verify and the scan"),
    "sast-zero-inspected": (
        "scan.sh",
        "semgrep_inspected(){   # <semgrep exit> <captured output>",
        "semgrep_inspected(){ return 0;  # <semgrep exit> <captured output>",
        "e2e", "semgrep on 0 files or with 0 rules reads as pass"),
    "secret-zero-commits": (
        "scan.sh",
        'warn secret "INDETERMINATE — gitleaks scanned 0 commits; nothing was inspected"\n'
        '    dim_mark indeterminate "gitleaks scanned 0 commits"; return "$RC_INDETERMINATE"',
        ":",
        "e2e", "gitleaks over 0 commits reads as pass"),
    "iac-zero-checks": (
        "scan.sh",
        'dim_na iac "checkov checked no resources in $tf -> nothing inspected"; return 0',
        ":",
        "e2e", "checkov that checked nothing reads as pass"),
    "merge-helper-unchecked": (
        "scan.sh",
        ')" || { rm -rf "$od"; dim_error secret "could not tell incoming lines from yours in the merge scan (helper failed)"; return 1; }',
        ')"',
        "e2e", "the merge-time secret scan ignores its helper's failure"),
    "linkcheck-zero-links": (
        "tests/linkcheck.py",
        "sys.exit(1 if bad or checked == 0 else 0)",
        "sys.exit(1 if bad else 0)",
        "e2e", "the link check passes having checked nothing"),
    "trust-table-zero": (
        "scripts/trust_table.py",
        'if r["cases"] <= 0 or tp + fn == 0:',
        "if False:",
        "e2e", "the README accuracy table accepts a run that scored nothing"),
    "grader-always-passes": (
        "tests/eval/grade.mjs",
        "const pass = verdict === expected;",
        "const pass = true;",
        "eval", "the eval grader passes every answer"),
    "parsers-disagree": (
        "tests/eval/grade.mjs",
        "const verdict = verdictFromText(String(output));",
        "const verdict = ((String(output).match(/\\b(REAL|FP)\\b/i) || [])[1] || '').toUpperCase() || null;",
        "eval", "grade.mjs reads the first REAL/FP word again, unlike score.mjs (the 2026-12-01 bug)"),
}


def kit_copy(dest):
    """The kit's files as git knows them (tracked + new, not ignored), as a fresh git repo."""
    files = subprocess.run(["git", "-C", ROOT, "-c", "core.quotepath=off", "ls-files", "-co", "--exclude-standard", "-z"],
                           check=True, capture_output=True).stdout.decode().split("\0")
    for f in filter(None, files):
        src = os.path.join(ROOT, f)
        if not os.path.lexists(src):
            continue
        os.makedirs(os.path.dirname(os.path.join(dest, f)) or dest, exist_ok=True)
        shutil.copy2(src, os.path.join(dest, f), follow_symlinks=False)
    g = ["git", "-C", dest, "-c", "user.email=m@m", "-c", "user.name=m"]
    subprocess.run(g + ["init", "-q"], check=True)
    subprocess.run(g + ["add", "-A"], check=True)


def suite(kind, kit):
    if kind == "eval":
        node = shutil.which("node")
        if not node:
            return None
        return [node, os.path.join(kit, "tests/eval/check.mjs")], dict(os.environ)
    env = dict(os.environ, PATH=SYS_PATH, E2E_FAIL_FAST="1")
    env.pop("VIRTUAL_ENV", None)
    return ["bash", os.path.join(kit, "tests/e2e.sh")], env


def baseline():
    with tempfile.TemporaryDirectory(prefix="mutant-") as tmp:
        kit = os.path.join(tmp, "kit")
        os.makedirs(kit)
        kit_copy(kit)
        subprocess.run(["bash", "scan.sh", "checksums"], cwd=kit, check=True, capture_output=True)
        for kind in ("e2e", "eval"):
            cmd = suite(kind, kit)
            if cmd is None:
                return "NOT RUN baseline: no node for the eval suite"
            r = subprocess.run(cmd[0], cwd=kit, env=cmd[1], capture_output=True, text=True, timeout=1200)
            if r.returncode != 0:
                first = next((ln.strip() for ln in (r.stdout + r.stderr).splitlines() if "FAIL" in ln), "")
                return f"BASELINE RED ({kind}) on the unmutated copy: {first[:200]}"
            print(f"  green   baseline ({kind})")
    return None


def run(name):
    if name == "baseline":
        return baseline()
    path, old, new, kind, what = MUTANTS[name]
    with tempfile.TemporaryDirectory(prefix="mutant-") as tmp:
        kit = os.path.join(tmp, "kit")
        os.makedirs(kit)
        kit_copy(kit)
        target = os.path.join(kit, path)
        text = open(target, encoding="utf-8").read()
        n = text.count(old)
        if n != 1:
            return f"STALE   {name}: the anchor occurs {n} times in {path} (update the mutant)"
        with open(target, "w", encoding="utf-8") as fh:
            fh.write(text.replace(old, new))
        subprocess.run(["bash", "scan.sh", "checksums"], cwd=kit, check=True, capture_output=True)
        cmd = suite(kind, kit)
        if cmd is None:
            return f"NOT RUN {name}: no node for the eval suite"
        try:
            r = subprocess.run(cmd[0], cwd=kit, env=cmd[1], capture_output=True, text=True, timeout=1200)
        except subprocess.TimeoutExpired:
            return f"NOT RUN {name}: the {kind} suite timed out"
        if r.returncode == 0:
            return f"SURVIVED {name}: {what}, and the {kind} suite stayed green"
        first = next((ln.strip() for ln in (r.stdout + r.stderr).splitlines() if "FAIL" in ln), "")
        print(f"  killed  {name} ({kind}): {first[:160]}")
        return None


def main(argv):
    if argv[:1] == ["--list"]:
        for k, v in MUTANTS.items():
            print(f"{k:24} {v[3]:5} {v[4]}")
        return 0
    names = argv or ["baseline", *MUTANTS]
    unknown = [n for n in names if n not in MUTANTS and n != "baseline"]
    if unknown:
        print(f"unknown mutant(s): {', '.join(unknown)} (--list)")
        return 2
    bad = [m for m in (run(n) for n in names) if m]
    for m in bad:
        print(m)
    print(f"mutants: {len(names) - len(bad)}/{len(names)} as expected (killed, or baseline green)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
