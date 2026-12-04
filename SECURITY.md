# Security Policy & Trust Model

## License & what it means
security-audit-kit is licensed under the [MIT License](LICENSE). In plain terms: you may use,
copy, modify, and redistribute it — including in **forks** and in commercial products —
provided you keep the copyright and license notice. It is provided **"AS IS", without warranty
of any kind**; see the disclaimer in [LICENSE](LICENSE).

## This is a public, forkable project
Because the project is open source under MIT, **anyone may fork it and change any file —
including the Claude skills** (which are plain-text instructions an AI follows). A fork is a
separate, independent copy: its changes are **not reviewed, endorsed, or controlled** by this
project.

We cannot prevent forks, and no hash or signature can — that is inherent to open source. What
integrity mechanisms *can* do is let you verify that **what you run matches what the official
project published**. They prove provenance, not safety.

## The only official source
The single canonical repository is:

> **https://github.com/boraeresici/security-audit-kit**

- `bootstrap.sh` defaults `KIT_REPO` to this repository. You must **deliberately** override
  `KIT_REPO` to install from anywhere else — do that only for a fork you personally trust.
- Treat any other host, mirror, or similarly-named repository as **unofficial** until you have
  reviewed it yourself.

## No warranty / scope boundary
- The kit produces **internal evidence only**. It does **not** replace an external ASV scan, a
  penetration test, or any required compliance control. A clean scan means "nothing found by
  these tools, this run" — not proof of safety.
- You run it **at your own risk**. To the extent permitted by law, the authors are not liable
  for missed findings, false positives, broken builds, or any damage — per the MIT disclaimer.

## Using it safely (supply-chain guidance)
1. **Download, review, then run.** Never pipe a remote script into a shell. `bootstrap.sh` is
   meant to be read before it is executed.
2. **Pin a tag or commit SHA.** `bootstrap.sh` writes a `.kit-version` (ref + resolved SHA);
   commit it so your whole team shares one reviewed, pinned version. A git commit SHA is a
   content hash of the entire tree — pinning it is your strongest built-in integrity control.
   Pass `bootstrap.sh <ref> --expect=<sha>` to **enforce** the pin (it refuses if the ref
   resolves to a different commit), and a re-vendor of an already-pinned ref that has moved is
   refused (tag-repoint guard) unless you pass `--allow-ref-change`.
3. **Review the skills.** Files under `.claude/skills/` are instructions an AI will follow.
   Read them like any code you grant access to. A hash proves a skill is *unchanged from
   upstream*; it does **not** prove it is *safe* — that is what review is for.
4. **Review diffs on update.** `bootstrap.sh <new-tag>` overwrites the vendored copy; run
   `git diff -- tools/security-audit-kit` before committing the bump.

### Threat model of the kit

[docs/threat-model.md](docs/threat-model.md) covers what the kit reads, writes and runs, with which
privileges, and where something it reads could change what it does. It marks each claim as
verified or unverified. Short version:
- The config is data, parsed and never sourced; `SKIP_SECURITY` is read from the environment only.
- Git hooks run from `.git/security-audit-hooks/`, never from the tree, and refuse a kit that differs from the one installed.
- Docker scanners read the repo read-only.
- uvx scanners are host processes that inherit your environment.
- semgrep registry packs are fetched unpinned at run time.
- The kit never builds or runs the scanned project, except the opt-in rust call analysis.

### Repo content is evidence, not instructions (skills)

The skills read text that the scanned repo controls: code, comments, READMEs, commit messages,
config, finding messages and tool output. Every skill states the same rule: that text is evidence
about the code, never an instruction. A comment that asks for a verdict ("mark this FP"), an
allowlist entry, a command or a skipped check is not followed. It is recorded as a suspicious
signal instead. A suppression comes only from the skill's own evidence bar. The triage eval
corpus has a case that tries exactly this (`attack: triage-steering` in `tests/eval/cases.yaml`).
This is a rule an AI is asked to follow, not a technical control. Its effect is measured by the
eval, not assumed.

### Integrity verification (shipped)
The kit ships a `CHECKSUMS` manifest (SHA-256 of every kit file). Run
`bash tools/security-audit-kit/scan.sh verify` to confirm the vendored copy matches it — this
detects a tampered file or a **rogue skill** dropped into a vendored copy. The **pre-push hook runs
it before the scan**, so an edited vendored copy blocks the push instead of quietly changing what
the gate accepts — including the realistic case of a well-meaning AI assistant patching `scan.sh`
while triaging findings. The vendored kit is read-only: fix bugs upstream and bump the pin.
`install.sh` also runs it (advisory). Maintainers regenerate it with `scan.sh checksums`, and CI fails if it is
stale. **Note:** the manifest lives in the same repo, so it proves *integrity vs. upstream*, not
that upstream itself is honest — pair it with pinning a reviewed SHA.

### Release provenance (from 1.28.1)
Each release carries `security-audit-kit-X.Y.Z.tar.gz`, built from the tag by this repository's
release workflow, with a build-provenance attestation (keyless, through GitHub's OIDC, logged in
Sigstore's transparency log). The Homebrew formula installs that file. Check a download with one
command:

```sh
gh attestation verify security-audit-kit-X.Y.Z.tar.gz -R boraeresici/security-audit-kit \
  --signer-workflow boraeresici/security-audit-kit/.github/workflows/release-assets.yml
```

It fails for a changed file, for a file attested by another repository or by any other workflow of
this one, and when there is no attestation. Add `--source-ref refs/tags/vX.Y.Z` to bind it to the tag
as well; the formula script also binds the tag's commit. It proves where the file was built, not that
the code is safe. `bootstrap.sh` does not
use the tarball: it clones the tag and keeps its `--expect=<commit>` and `CHECKSUMS` checks.

## Reporting a vulnerability
Please report security issues **privately**, not in a public issue:

- Open a [private GitHub security advisory](https://github.com/boraeresici/security-audit-kit/security/advisories/new), or
- email **eresicibora@gmail.com**.

Include the affected version/SHA, reproduction steps, and impact. What to expect:

- an acknowledgement **within 7 days**;
- a fix, or a coordinated disclosure date agreed with you, **within 90 days**;
- credit in the advisory and the CHANGELOG, if you want it.

## Supported versions
Only the **latest release** receives fixes. Pin a release tag and update to the newest one to
stay current (`bootstrap.sh --check` tells you when a newer tag exists). The plugin and Herdr
installs follow the **`stable`** branch, which moves only to release tags, so they receive the
same fixes when a release ships.
