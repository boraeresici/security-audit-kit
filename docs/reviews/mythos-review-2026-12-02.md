# Adversarial review — Claude Mythos, 2026-12-02

An independent, threat-driven review of the whole project, read through three roles: AppSec,
platform/DevSecOps, and release/supply chain. The reviewer changed no file. This page summarises
its findings and what became of each; it was published only after every finding with a fix had
shipped (coordinated disclosure, [SECURITY.md](../../SECURITY.md)). The backlog cards hold the
detail, the reproductions and the tests.

**Outcome:** five findings, two of them High. Both High findings were reproduced as tests that failed
before the fix. All five are fixed or moved into the release process, in v1.27.0–v1.28.1.

| # | Finding | Severity | Card | Status |
|---|---|---|---|---|
| 1 | A venv inside a git submodule passed the "the branch's Python is never run" check: `git ls-files` sees nothing inside a submodule, so a committed `.venv` link into one had its interpreter run by `py-deps` | High | [F58](application-backlog-2026-09-08.md) | Fixed in v1.27.0 |
| 2 | The checkov `external-checks-git` and yarn `yarnPath`/`plugins` guards matched only a plain key at a line start; a quoted key or a flow mapping passed, and parent `.yarnrc.yml` files were not read | High | [F59](application-backlog-2026-09-08.md) | Fixed in v1.27.0 (fail closed) |
| 3 | The Homebrew launcher and the herdr plugin ran the checked-out tree's `scan.sh`/`bootstrap.sh` without the integrity check the git hooks use | Medium | [F60](application-backlog-2026-09-08.md) | Fixed in v1.27.1, together with the herdr panel and a link case found in that fix's own review |
| 4 | Some committed config values reached the host: `TRIVY_CACHE` paths, path settings such as `SAST_PATHS=../..`, `PY_VENV` outside the repo | Medium | [F61](application-backlog-2026-09-08.md) | Fixed in v1.28.0 |
| 5 | The release chain rested on one person and one machine: unsigned tags, version-pinned (not hash-pinned) uvx tools, semgrep packs fetched unpinned | Medium | [R07a](application-backlog-2026-09-08.md), R06 | Release tarballs attested and `v*` tags protected in v1.28.1. Hash pinning (R06) and pinned semgrep packs stay open |

**Low findings:**
- `npx -y <pkg>` and similar fetch-and-run forms do not reach the package check: open, card F34.
- A kit file whose name holds a newline could hide from the integrity check: fixed in v1.27.0.
- `pkgcheck` passed an unquoted package name to guarddog: fixed in v1.27.0.
- `bootstrap.sh` could write through a destination that was a symbolic link: fixed in v1.27.0.

**Not reviewed, so not called clean:** `lib/ui_server.py`, `lib/evidence.py`, `lib/report_html.py` and
the content of the five skills were not read in depth, and the test suites were not run by the
reviewer.

The original report is in Turkish and is kept by the maintainer; this summary is the public record.
