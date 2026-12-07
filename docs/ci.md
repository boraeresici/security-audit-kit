# The gate in CI

The git hooks are a guardrail for a developer who wants them. `git push --no-verify` and
`SKIP_SECURITY=1` skip them by design (see the [threat model](threat-model.md#bypasses-by-design-and-what-shows-them-f11-r-122)).
The team control is a CI job that runs the same gate on every pull request: `scan.sh verify`, then
`GATE_STRICT=1 scan.sh all`. The kit ships that job as a template. It is never installed for you.

## GitHub Actions

Copy the template from the vendored kit and commit it:

```bash
mkdir -p .github/workflows
cp tools/security-audit-kit/ci/github-actions.yml .github/workflows/security-audit.yml
```

Then, in the repository settings:

1. **Make `security-audit` a required check** for the default branch (a branch ruleset or branch
   protection). Without it the job reports and nothing waits for it.
2. **Protect the gate with CODEOWNERS, and turn on "Require review from Code Owners"** in the same
   rule (without it, CODEOWNERS only requests a review). The base branch's kit judges the change,
   but it reads the change's own policy files: a `.security-audit.conf` with `SAST_PATHS=docs`
   scans clean, and the summary only lists it. Own them all:

   ```text
   /.github/                  @your-team
   /tools/security-audit-kit/ @your-team
   .security-audit.conf       @your-team
   .security-exclusions.md    @your-team
   .gitleaks.toml             @your-team
   .gitleaksignore            @your-team
   .semgrepignore             @your-team
   /.semgrep/                 @your-team
   /semgrep-rules/            @your-team
   .trivyignore*              @your-team
   trivy.yaml                 @your-team
   .checkov.yaml              @your-team
   osv-scanner.toml           @your-team
   .pip-audit-ignore          @your-team
   zizmor.yml                 @your-team
   .gitattributes             @your-team
   ```

   `/.github/` covers the workflows and `CODEOWNERS` itself.
3. **Better still, a required workflow.** A pull request runs its own copy of this workflow, and could
   add a second workflow with a job named `security-audit` that passes. An organization ruleset that
   requires this workflow from a pinned ref runs your copy instead, whatever the change contains.

### What it does

- **The base branch's kit judges the change.** A pull request can edit the vendored kit, its
  `CHECKSUMS` and its pin in one commit, and then its own `verify` proves only that it agrees with
  itself. The job extracts the kit from the pull request's base commit (`git archive`) and runs
  that copy against the change. A kit update in a pull request (`bootstrap.sh <tag>`) takes effect
  for the pull requests after it merges.
- **`scan.sh verify`** checks the judging kit against its manifest. If it fails, nothing is scanned
  and the job fails.
- **`GATE_STRICT=1 scan.sh all`** runs every dimension. Under `GATE_STRICT=1` a dimension that was
  skipped, indeterminate or errored blocks, like a finding: in CI "not scanned" means "not merged".
- **The job summary** shows each dimension's status and reason, then what the change does to the
  gate itself: allowlist and scanner-config edits, inline suppressions (`policy_changes` in
  [`summary.json`](schema/summary.md)), and changes to the vendored kit and the CI workflows. These
  never block on their own: a reviewed allowlist entry is the normal way to close a finding. They are
  there so a reviewer sees them.
- **Least privilege:** `contents: read` only, every action pinned by commit SHA, no credentials left
  in the checkout, and the `pull_request` event (never `pull_request_target`), so a fork's pull
  request runs without secrets.

On a push to the default branch, the commit's own kit judges it (it is already the base). When the
base of a pull request is changed, the job runs again against the new base (the `edited` event).

Two hardening steps run around the scan:

- **The judging kit is read-only** once extracted, and the job refuses to scan if
  `docs/security/` (where the scan writes its results) is or contains a symlink. A committed link
  there would make the scan write into the judging kit after `verify`.
- **The secret scan and `policy_changes` read every file as text.** A `.gitattributes` line such as
  `*.py -diff` would otherwise show the content as "Binary files differ" and hide it from both. The
  attribute file is itself listed as a gate change.

### Tools on the runner

The template installs `uv` (for semgrep, checkov and pip-audit, which the kit runs pinned through
`uvx`). Docker and npm are on GitHub's Ubuntu runners. A pnpm or yarn project needs that package
manager installed in a step before the scan; without it `js-deps` is `skipped`, and the strict gate
blocks on it instead of calling it clean.

The full history is fetched (`fetch-depth: 0`): the secret scan reads every commit, and the base
commit must be present for the extraction and for `policy_changes`.

### The first pull request

The pull request that adds the kit and this workflow has no kit on its base. It is judged by its own
kit, and the job says so in a warning and in the summary. The same happens once when the base's kit
predates `ci/gate.sh` (1.30): the pull request that updates the pin is judged by the new kit.

This fallback applies only to pull requests into the default branch. Into any other branch with no
kit, the job fails: otherwise a pull request could collect a green check against a branch without a
kit and then be retargeted.

## Other CI systems

The same steps, in any shell with git, bash, python3, Docker and `uv`. `BASE` is the commit the change
is merged into (for a merge request, its target branch's head):

```bash
BASE="$(git merge-base HEAD origin/main)"   # or your CI's target commit
KIT_REL=tools/security-audit-kit
judge="$(mktemp -d)"
if git cat-file -e "$BASE:$KIT_REL/ci/gate.sh" 2>/dev/null; then
  git archive "$BASE" "$KIT_REL" | tar -x -C "$judge"
  bash "$judge/$KIT_REL/ci/gate.sh" --base "$BASE" --judge base
else
  bash "$KIT_REL/ci/gate.sh" --base "$BASE" --judge change
fi
```

The exit code is the gate: 0 when nothing blocks; 1 when `verify` failed, the scan blocked or did not
finish, or `docs/security/` holds a symlink. The
summary goes to the log, and to `$GITHUB_STEP_SUMMARY` when that is set. `SARIF=1` also writes SARIF
under `docs/security/scan-findings/sarif/` for a code-scanning upload.
