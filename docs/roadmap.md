# Roadmap

What is planned next for security-audit-kit. This is a direction, not a promise: there are no dates,
and the order can change when a measurement, a review or a user report says so. What shipped is in
the [CHANGELOG](../CHANGELOG.md). The working plan, with acceptance criteria and the reasons behind
the order, is the [backlog](reviews/application-backlog-2026-09-08.md); the ids below (R07a, F34…)
point to its cards.

Security fixes are listed here only after the release that carries them.

## Next

- **Many repos on one machine (R23).** Commands that check and update every repo under a folder in
  one go (`security-audit-kit check-all`, `update-all`). Under evaluation: an opt-in machine mode
  for solo work, where the Homebrew copy of the kit runs the scans and nothing is vendored, and a
  one-off trial scan that installs no hooks and writes nothing into the repo. The
  pinned, per-repo copy stays the default for teams and CI, because it is what keeps everyone on
  the same reviewed version.
- **A lighter push (F31).** Today every push runs the full scan, which on a large repo takes
  minutes. An explicit push profile names what a push runs, the dimensions it leaves out are said in
  the closing summary, and the dimensions run in parallel. The full-history secret scan stays the
  default; scanning only the push range is an option.
- **Fetch-and-run installs in the package check (F34).** `npx -y <pkg>`, `pnpm dlx` and `bunx`
  download and run a package in one step; the agent's pre-install check does not see them yet.
- **A CI template for consuming repos (F48).** One workflow that runs `scan.sh verify` and
  `GATE_STRICT=1 scan.sh all` on pull requests, so the gate does not depend on every clone's hooks.
- **Every pinned scanner run for real in CI (F47, second part).** One job per tool on a known-bad
  fixture, with and without SARIF output, before any pin bump. The first part (checks that inspect
  nothing fail, and mutation tests) is in the next release.

## How this list changes

An item moves when it ships (it leaves this page and appears in the CHANGELOG), when a measurement
or a review changes its priority, or when a user report shows a gap. Ideas and requests are welcome
as GitHub issues; security reports go through [SECURITY.md](../SECURITY.md).
