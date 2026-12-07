# Checks that inspect nothing

A check that looked at nothing must not report success. This page lists every checker in the kit,
what it counts as inspected, what it reports when that count is zero, and the test and the mutant
that hold it there. A mutant is the check broken on purpose (`tests/mutants.py`): the suite must go
red, or the check is one nothing tests.

Statuses are those of [`summary.json`](schema/summary.md): `not_applicable` (nothing of this kind
in the repo), `skipped` (it could have run, a tool was missing), `indeterminate` (it ran and
inspected nothing; blocks only under `GATE_STRICT=1`), `error` (the tool failed). None of them is
ever counted as a pass.

## Scan dimensions

| Checker | Inspected = | Zero inspected → | Test · mutant |
|---|---|---|---|
| Any dimension whose tool is missing | the tool ran | `skipped`, never `pass` | e2e F02 · `skip-reads-as-pass` |
| `secret`, full history (gitleaks `detect`) | gitleaks' "N commits scanned", over history read as text (a `-diff` attribute would show "Binary files differ") | `indeterminate` (0 commits: an empty history, or the worktree mount gitleaks cannot see through). A shallow clone is named in the reason | e2e F47, F48 · `secret-zero-commits`, `secret-binary-diff` |
| `secret`, staged (gitleaks `protect --staged`) | the staged diff | gitleaks prints no count here; git refuses an empty commit unless asked (`--allow-empty`) | e2e pre-commit (docker) and F47 (offline) |
| `secret`, during a merge | every finding gitleaks reported, each classified as incoming or yours | `error` when the classifier fails or classifies a different number of findings (two checks: either alone blocks) | e2e F47 · `merge-helper-unchecked` |
| `sast`, `changed` (semgrep) | semgrep's "Ran N rules on M files", or its "with 0 Code rules" / "Nothing to scan." when no rule applies | 0 files → `not_applicable`; no effective rule → `indeterminate`. No summary line: the exit code stands | e2e F47 · `sast-zero-files`, `sast-zero-rules` |
| `py-deps` | a project venv, or committed manifests read by osv-scanner | no Python manifest → `not_applicable`; no venv and no readable manifest, or none parsed → `indeterminate` | e2e F02 and py-deps fixtures |
| `js-deps` | each JS project directory with a lockfile | none auditable → `skipped`; no JS project → `not_applicable` | e2e F02 |
| `iac` (checkov) | passed + failed + skipped checks over every terraform root, and its "Parsing errors" | no `.tf` → `not_applicable`; a file it could not parse → `indeterminate` (named next to findings, if any); 0 checks and no parse error → `not_applicable` | e2e F02, F47 · `iac-zero-checks`, `iac-parse-errors` |
| `container` (trivy fs) | the repo as a filesystem target | an `fs` scan always has a target; a failed run is `error` | e2e F02 |
| `osv` | lockfiles across ecosystems | none found (exit 128) → `not_applicable` | e2e F02 |
| `guarddog` | each package the manifests ask for | no manifest → `not_applicable`; with `SARIF=1`, a package it could not fetch is named as not checked | e2e F16b |
| `zizmor` | the workflows under `.github/workflows` | none → `not_applicable`; an unreadable SARIF → `error` | e2e F51 |
| `sbom` (syft) | an inventory, not a gate | a failed run → `error` | e2e |

**Known limits.**
- A project venv that holds no packages is audited as it is: pip-audit reports what it found there.
- checkov's counts are summed over every terraform root, so a root with no resource next to one
  with resources is not named on its own. `edit` (the per-file check after an agent edit) says "not checked", never clean,
when it could not run.

## The gate around the scans

| Checker | Inspected = | Zero inspected → | Test · mutant |
|---|---|---|---|
| `verify` | every kit file against `CHECKSUMS` | an empty manifest leaves every file unlisted (`EXTRA`) and fails | e2e verify · `verify-returns-0` |
| `hooks/pre-commit` | runs `scan.sh staged` (and `deps` when a manifest changed) and blocks on its status | — | e2e F47 (offline) · `pre-commit-exits-early` |
| `hooks/pre-push` | runs `verify`, then `scan.sh all`, and blocks on either | — | e2e verify and F47 · `pre-push-exits-early` |
| `policy_changes` | gate files and added suppression markers in `<base>...HEAD`, the diff read as text | no base → `null` (not computed), never "none" | trust-gate NEW-3, e2e F48 · `policy-binary-diff` |
| `ci/gate.sh` and the CI template | the base branch's kit, verified, then `GATE_STRICT=1 scan.sh all` | no kit on a non-default base → fails; no `summary.json` → fails; a symlink on the results path → refused | e2e F48 · `ci-kitless-base-passes`, `ci-results-symlink` |

## The kit's own tests and measurements

| Checker | Inspected = | Zero inspected → | Test · mutant |
|---|---|---|---|
| `tests/linkcheck.py` | relative links in the files given | no file, a missing file, or no link → exit 1 | e2e F47 · `linkcheck-zero-links` |
| `tests/eval/grade.mjs` (per case) | the verdict in the last JSON object of the answer | unreadable answer → the case fails | `tests/eval/check.mjs` · `grader-always-passes` |
| `tests/eval/score.mjs` (the metrics) | scored cases | no results → exit 2; every backend errored → exit 2 | `tests/eval/check.mjs` |
| `grade.mjs` and `score.mjs` together | one parser (`verdict.mjs`) for both | — | `tests/eval/check.mjs` · `parsers-disagree` |
| `scripts/trust_table.py --check` | each run in the committed eval summary | a run with no scored REAL case fails the check | e2e F45, F47 · `trust-table-zero` |

## Running the mutants

```bash
python3 -I tests/mutants.py --list      # the named mutants
python3 -I tests/mutants.py baseline    # both suites green on the unmutated copy
python3 -I tests/mutants.py NAME...     # some of them; with no name, baseline and all (slow)
```

A mutant counts as killed only when the suite's first failure is the test meant for it; a kill by
another test (a flake, an unrelated break) fails the run. In CI the baseline is a job of its own,
and one job per mutant waits for it. A new check gets a row here, a test that fails without it, and
a mutant.
