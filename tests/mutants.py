"""Mutation self-test (F47): break a check on purpose and require the test suite to go red.

A green suite proves little if it would stay green with the check removed. Each mutant below is one
named way a check can stop working: the skipped-is-not-pass rule removed, `verify` returning 0, a
grader that always passes, a hook that exits 0 early, the two eval parsers disagreeing, a
zero-inspected guard dropped. Each is applied to a copy of the kit (CHECKSUMS regenerated, so only
the mutation differs) and the named suite is run on that copy, stopping at its first failure.

A mutant counts as killed only when that first failure is the test meant for it (the `kill`
text): a suite that failed for another reason, a flake say, has not shown that the check is
tested. A surviving mutant, a kill by the wrong test, and an anchor that no longer matches exactly
once all fail the run, so the list cannot rot silently.

`baseline` runs both suites on the same copy with no mutation, and must stay green. CI runs it as
the job every mutant job waits for.

Usage (from the repo root):
    python3 -I tests/mutants.py              # baseline, then every mutant (slow: e2e per mutant)
    python3 -I tests/mutants.py NAME...      # only those (CI runs one per job)
    python3 -I tests/mutants.py --list
Exit 0 = baseline green and every mutant killed by its own test. Offline: the e2e suite runs with
the system PATH, as in CI.
"""
import os
import shutil
import signal
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SYS_PATH = "/usr/bin:/bin:/usr/sbin:/sbin"
TIMEOUT = 1500   # seconds per suite run; the CI job has its own limit above this

# name: (file, exact text, replacement, suite, the first failure that must kill it, what it stands for)
# The kill text is one string, or a tuple when more than one test is meant for the mutant (one runs
# only where docker is, as on CI runners).
MUTANTS = {
    "skip-reads-as-pass": (
        "scan.sh",
        'dim_skip(){ warn "$1" "$2"; dim_mark skipped "$2"; }',
        'dim_skip(){ warn "$1" "$2"; }',
        "e2e", "F02: no docker -> got", "a dimension whose tool is missing is no longer marked skipped"),
    "verify-returns-0": (
        "scan.sh",
        "printf '\\033[31m[scan:verify] integrity FAILED:\\033[0m\\n'; cat \"$issues\"; rm -f \"$issues\"; return 1",
        "printf '\\033[31m[scan:verify] integrity FAILED:\\033[0m\\n'; cat \"$issues\"; rm -f \"$issues\"; return 0",
        "e2e", "verify: rogue skill NOT detected", "verify reports a tampered kit and still exits 0"),
    "pre-commit-exits-early": (
        "hooks/pre-commit",
        'if ! bash "$KIT/scan.sh" staged; then',
        'exit 0\nif ! bash "$KIT/scan.sh" staged; then',
        "e2e", ("pre-commit: secret NOT blocked", "F47: pre-commit hook did not block"),
        "the pre-commit hook exits 0 before its scan"),
    "pre-push-exits-early": (
        "hooks/pre-push",
        'if ! bash "$ROOT/tools/security-audit-kit/scan.sh" verify; then',
        'exit 0\nif ! bash "$ROOT/tools/security-audit-kit/scan.sh" verify; then',
        "e2e", "pre-push: tampered kit NOT blocked", "the pre-push hook exits 0 before verify and the scan"),
    "sast-zero-files": (
        "scan.sh",
        'if [ "$f" -eq 0 ]; then dim_na sast "semgrep found no files to scan -> nothing inspected"; return 0; fi',
        ":",
        "e2e", "F47: semgrep on 0 files", "semgrep that saw no file reads as pass"),
    "sast-zero-rules": (
        "scan.sh",
        "if grep -Eq 'with 0 Code rules|^Nothing to scan\\.' \"$2\" 2>/dev/null; then",
        "if false; then",
        "e2e", "F47: semgrep with 0 Code rules", "semgrep with no effective rule reads as pass"),
    "secret-zero-commits": (
        "scan.sh",
        'warn secret "INDETERMINATE — gitleaks scanned 0 commits; nothing was inspected"\n'
        '    dim_mark indeterminate "gitleaks scanned 0 commits"; return "$RC_INDETERMINATE"',
        ":",
        "e2e", "F47: gitleaks 0 commits", "gitleaks over 0 commits reads as pass"),
    "iac-zero-checks": (
        "scan.sh",
        '[ "$checked" -eq 0 ] && dim_na iac "checkov checked no resources in $tf -> nothing inspected"',
        ":",
        "e2e", "F47: checkov 0 checks", "checkov that checked nothing reads as pass"),
    "iac-parse-errors": (
        "scan.sh",
        'if [ "$perr" -gt 0 ]; then',
        "if false; then",
        "e2e", "F47: checkov parse error", "terraform checkov could not parse reads as not applicable"),
    "merge-helper-unchecked": (
        "scan.sh",
        ')" || { rm -rf "$od"; dim_error secret "could not tell incoming lines from yours in the merge scan (helper failed)"; return 1; }',
        ')"',
        "e2e", "F47: merge scan helper crash passed",
        "the merge-time secret scan ignores its helper's exit (the count check still blocks; the test names the cause)"),
    "linkcheck-zero-links": (
        "tests/linkcheck.py",
        "sys.exit(1 if bad or checked == 0 else 0)",
        "sys.exit(1 if bad else 0)",
        "e2e", "F47: linkcheck passed with nothing", "the link check passes having checked nothing"),
    "trust-table-zero": (
        "scripts/trust_table.py",
        'if r["cases"] <= 0 or tp + fn == 0:',
        "if False:",
        "e2e", "F47: trust_table accepted", "the README accuracy table accepts a run that scored nothing"),
    "secret-binary-diff": (
        "scan.sh",
        '--log-opts="--text --full-history --all" ',
        '',
        "e2e", "F48: gitleaks log options", "gitleaks reads history through git's diff attributes, and a -diff file hides its secret"),
    "policy-binary-diff": (
        "scan.sh",
        '{ git diff --text -U0 "$base" HEAD 2>/dev/null; git diff --cached --text -U0 2>/dev/null; }',
        '{ git diff -U0 "$base" HEAD 2>/dev/null; git diff --cached -U0 2>/dev/null; }',
        "e2e", "F48: gate changes missing from the summary", "a -diff attribute hides added suppression markers from policy_changes"),
    "ci-kitless-base-passes": (
        "ci/github-actions.yml",
        'elif [ -n "$BASE_SHA" ] && [ "$BASE_BRANCH" != "$DEFAULT_BRANCH" ]; then',
        'elif false; then',
        "e2e", "F48: kitless non-default base", "a pull request into a branch with no kit gets a green check (the retarget bypass)"),
    "ci-results-symlink": (
        "ci/gate.sh",
        'if [ -n "$links" ]; then\n  state=links vrc=1',
        'if false; then\n  state=links vrc=1',
        "e2e", "F48: symlinked results", "a committed symlink on the results path lets the scan write anywhere"),
    "grader-always-passes": (
        "tests/eval/grade.mjs",
        "const pass = verdict === expected;",
        "const pass = true;",
        "eval", "FAIL grade case", "the eval grader passes every answer"),
    "parsers-disagree": (
        "tests/eval/grade.mjs",
        "const verdict = verdictFromText(String(output));",
        "const verdict = ((String(output).match(/\\b(REAL|FP)\\b/i) || [])[1] || '').toUpperCase() || null;",
        "eval", "FAIL grade case 3", "grade.mjs reads the first REAL/FP word again, unlike score.mjs (the 2026-12-01 bug)"),
}


def kit_copy(dest):
    """The kit's files as git knows them (tracked + new, not ignored), as a fresh git repo."""
    files = subprocess.run(["git", "-C", ROOT, "-c", "core.quotepath=off", "ls-files", "-co", "--exclude-standard", "-z"],
                           check=True, capture_output=True).stdout.decode().split("\0")
    for f in filter(None, files):
        src = os.path.join(ROOT, f)
        # An untracked nested repository is listed as "dir/": not a kit file.
        if f.endswith("/") or not os.path.lexists(src) or (os.path.isdir(src) and not os.path.islink(src)):
            continue
        os.makedirs(os.path.dirname(os.path.join(dest, f)) or dest, exist_ok=True)
        shutil.copy2(src, os.path.join(dest, f), follow_symlinks=False)
    g = ["git", "-C", dest, "-c", "user.email=m@m", "-c", "user.name=m"]
    subprocess.run(g + ["init", "-q"], check=True)
    subprocess.run(g + ["add", "-A"], check=True)


def prepared_copy(tmp):
    kit = os.path.join(tmp, "kit")
    os.makedirs(kit)
    kit_copy(kit)
    return kit


def run_suite(kind, kit):
    """(exit code, first FAIL line), or (None, why) when the suite could not run to an answer."""
    if kind == "eval":
        node = shutil.which("node")
        if not node:
            return None, "no node for the eval suite"
        cmd, env = [node, os.path.join(kit, "tests/eval/check.mjs")], dict(os.environ)
    else:
        env = dict(os.environ, PATH=SYS_PATH, E2E_FAIL_FAST="1")
        env.pop("VIRTUAL_ENV", None)
        cmd = ["bash", os.path.join(kit, "tests/e2e.sh")]
    # Its own process group, so a timeout ends every process the suite started, not only bash
    # (a grandchild holding the output pipe would keep the run hanging).
    p = subprocess.Popen(cmd, cwd=kit, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                         text=True, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=TIMEOUT)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        p.communicate()
        return None, f"the {kind} suite timed out after {TIMEOUT}s"
    first = next((ln.strip() for ln in out.splitlines() if "FAIL" in ln), "")
    return p.returncode, first


def baseline():
    with tempfile.TemporaryDirectory(prefix="mutant-") as tmp:
        kit = prepared_copy(tmp)
        subprocess.run(["bash", "scan.sh", "checksums"], cwd=kit, check=True, capture_output=True)
        for kind in ("e2e", "eval"):
            rc, first = run_suite(kind, kit)
            if rc is None:
                return f"NOT RUN baseline: {first}"
            if rc != 0:
                return f"BASELINE RED ({kind}) on the unmutated copy: {first[:200]}"
            print(f"  green   baseline ({kind})")
    return None


def run(name):
    if name == "baseline":
        return baseline()
    path, old, new, kind, kill, what = MUTANTS[name]
    with tempfile.TemporaryDirectory(prefix="mutant-") as tmp:
        kit = prepared_copy(tmp)
        target = os.path.join(kit, path)
        text = open(target, encoding="utf-8").read()
        n = text.count(old)
        if n != 1:
            return f"STALE    {name}: the anchor occurs {n} times in {path} (update the mutant)"
        with open(target, "w", encoding="utf-8") as fh:
            fh.write(text.replace(old, new))
        subprocess.run(["bash", "scan.sh", "checksums"], cwd=kit, check=True, capture_output=True)
        rc, first = run_suite(kind, kit)
        if rc is None:
            return f"NOT RUN  {name}: {first}"
        if rc == 0:
            return f"SURVIVED {name}: {what}, and the {kind} suite stayed green"
        kills = kill if isinstance(kill, tuple) else (kill,)
        if not any(k in first for k in kills):
            return f"WRONG KILL {name}: the first failure is not a test meant for it ({kills!r}): {first[:200]}"
        print(f"  killed  {name} ({kind}): {first[:160]}")
        return None


def main(argv):
    if argv[:1] == ["--list"]:
        for k, v in MUTANTS.items():
            print(f"{k:24} {v[3]:5} {v[5]}")
        return 0
    names = argv or ["baseline", *MUTANTS]
    unknown = [n for n in names if n not in MUTANTS and n != "baseline"]
    if unknown:
        print(f"unknown mutant(s): {', '.join(unknown)} (--list)")
        return 2
    bad = [m for m in (run(n) for n in names) if m]
    for m in bad:
        print(m)
    print(f"mutants: {len(names) - len(bad)}/{len(names)} as expected (killed by their own test, or baseline green)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
