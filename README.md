# Security Audit Kit

**Security checks that run on your own machine before you push:** secrets, code flaws, vulnerable
dependencies, and IaC and container misconfigurations in the project you are working on, run from
your git hooks. Pinned scanners find them with no CI, account or server; the AI coding agent you
already use sorts real findings from noise.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
  <img alt="security-audit-kit — pinned scanners find, Claude judges, your git hooks gate. A scan.sh all run: secret pass, sast findings, py-deps pass, js-deps not_applicable, container skipped (no docker), iac pass; blocked by sast, next step /sec-triage." src="docs/assets/banner-light.svg" width="100%">
</picture>

[![ci](https://github.com/boraeresici/security-audit-kit/actions/workflows/ci.yml/badge.svg)](https://github.com/boraeresici/security-audit-kit/actions/workflows/ci.yml)
[![self-audit](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fboraeresici%2Fsecurity-audit-kit%2Fbadges%2Fself-audit.json)](https://github.com/boraeresici/security-audit-kit/actions/workflows/self-audit.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/boraeresici/security-audit-kit/badge)](https://scorecard.dev/viewer/?uri=github.com/boraeresici/security-audit-kit)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![release](https://img.shields.io/github/v/release/boraeresici/security-audit-kit?sort=semver)](https://github.com/boraeresici/security-audit-kit/releases)

**Install in your agent or workspace:**

[![Install in VS Code](https://img.shields.io/badge/VS_Code-Install_plugin-0098FF?logo=visualstudiocode&logoColor=white)](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dboraeresici%252Fsecurity-audit-kit%2523stable%26plugin%3Dsecurity-audit-kit)
[![Claude Code](https://img.shields.io/badge/Claude_Code-plugin-D97757)](#install-the-skills-as-a-claude-code-plugin)
[![Codex](https://img.shields.io/badge/Codex-plugin-412991)](docs/install.md#the-skills-in-codex)
[![Copilot CLI](https://img.shields.io/badge/Copilot_CLI-plugin-24292F?logo=githubcopilot&logoColor=white)](docs/install.md#the-skills-in-github-copilot-and-cursor)
[![Cursor](https://img.shields.io/badge/Cursor-plugin-000000)](docs/install.md#the-skills-in-github-copilot-and-cursor)
[![Herdr](https://img.shields.io/badge/Herdr-panel_%26_plugin-2F855A)](docs/install.md#in-herdr)
[![Homebrew](https://img.shields.io/badge/Homebrew-security--audit--kit-FBB040?logo=homebrew&logoColor=black)](docs/install.md#homebrew-macos-linux)

VS Code installs in one click from the `stable` channel (releases only; turn on `chat.plugins.enabled`
first). The other buttons open that host's install steps; they become marketplace links as the
listings are approved. Herdr gets a side panel with the last scan and Scan buttons (desktop app)
and a plugin (terminal app). The skills drive a scanner vendored in your repo, which the plugin never
downloads: [install the kit](#install-recommended-bootstrap-from-this-repo-pinned).

> 🌐 **English:** this file · **Türkçe:** [README-tr.md](README-tr.md)
>
> The **self-audit** badge above is dogfooding: the kit runs `scan.sh all` on this repo via
> [`.github/workflows/self-audit.yml`](.github/workflows/self-audit.yml), and the badge is that run's
> verdict as text: what passed, out of the `all` dimensions that apply to this repo (osv, guarddog
> and sbom are separate commands), and what was not inspected. A skipped dimension is never counted
> as passed (it shows as "not inspected", in yellow), and a failed run never reads "pass".

**Pinned scanners find, Claude judges, your git hooks gate.** One folder, vendored into any git
repo and pinned to a release, runs secrets, SAST, dependency-CVE, IaC and container scans on your
machine, from git hooks, with no CI and no account. A skipped or failed scanner is never reported
as clean. Claude Code skills then sort real findings from noise, at an evidence bar.

### Quickstart

From your repo's root (read the script before you run it):
```bash
curl -fsSL https://raw.githubusercontent.com/boraeresici/security-audit-kit/main/bootstrap.sh -o bootstrap.sh && less bootstrap.sh
bash bootstrap.sh v1.28.1 --scan      # vendor the pinned kit, wire the hooks, run a first scan
```
Then, in Claude Code: `/sec-triage`. Needs git and bash; Docker and `uv` each enable more
dimensions, and a missing one is skipped out loud ([Requirements](docs/install.md#requirements-a-missing-one-only-skips-that-dimension)).

<img alt="Demo: bootstrap.sh vendors the pinned kit; a commit with an API key is blocked by the pre-commit secret scan; scan.sh all prints its closing summary (secret pass, sast findings, py-deps findings, js-deps not_applicable, container findings, iac not_applicable) and names /sec-triage as the next step." src="docs/assets/demo.svg" width="100%">

<sub>A real run, regenerated each release by `scripts/make_demo.py`; plain-text transcript: [docs/assets/demo.txt](docs/assets/demo.txt).</sub>

### What you get

| | |
|---|---|
| **Scans** (`scan.sh`) | secrets (gitleaks), SAST (semgrep, stack-aware), dependency CVE (pip-audit, npm/pnpm/yarn), IaC (checkov), container/fs (trivy), SBOM (syft). Optional: multi-ecosystem CVE (`osv`), malicious/typosquat packages (`guarddog`), GitHub Actions (`zizmor`), and a pre-install package check (`pkgcheck`, also as an agent hook) |
| **Gate** | pre-commit and pre-push hooks. Each run ends with one closing summary: per dimension `pass`, `findings`, `error`, `skipped`, `indeterminate` or `not_applicable`, plus `summary.json` |
| **Judgment** (skills for Claude Code, Codex, GitHub Copilot and Cursor) | `/sec-triage` (real or false positive, then a fix or a proposed allowlist entry), `/sec-sast-deep` (authz/IDOR, business logic), `/sec-ai-review` (OWASP LLM Top 10), `/sec-threat-model` (STRIDE), `/sec-audit` (all of it, gated on what the repo has). Also as a [Claude Code plugin](#install-the-skills-as-a-claude-code-plugin) |
| **Trust** | tools pinned by version and image digest, a `CHECKSUMS` manifest checked before every push, scanners read the repo read-only, no telemetry. What leaves the machine: [docs/data-flow.md](docs/data-flow.md) |

### Trust: measured, reviewed, and what it does not do

**Triage accuracy** (`/sec-triage`, real or false positive, on labelled cases):

<!-- trust:measured:start -->
| Split | Cases (real) | Runs | Precision | Recall |
|---|---|---|---|---|
| dev | 32 (16) | 1 | 100% | 100% |
| held-out | 38 (19) | 6 | 100% | 94.7%–100% |

Claude Opus 5.5, measured 2026-12-01. Small sample: 16–19 real findings per split, so one flip moves recall by about 5.3 points or more. 2 held-out labels were corrected on 2026-12-01 after each was checked by running the code. Generated from [tests/eval/results/triage.json](tests/eval/results/triage.json); method: [tests/eval/README.md](tests/eval/README.md).
<!-- trust:measured:end -->

**Independent reviews** (the cards hold the findings and their tests):
- **Claude Fable, 2026-12-01 onwards:** a design and a code review of every change to the gate, the
  hooks and the release chain, before it merges. Each review found something; each finding was fixed
  and turned into a test (for example F54b, F60, F61, R07a in the [backlog](docs/reviews/application-backlog-2026-09-08.md)).
- **Claude Mythos, 2026-12-02:** an adversarial review of the whole project. Five findings, two
  High. Four are fixed (v1.27.0–v1.28.0); the fifth is partly fixed in v1.28.1 (attested releases,
  protected tags), with hash-pinned tools (R06) and pinned semgrep packs still open:
  [summary](docs/reviews/mythos-review-2026-12-02.md).
- **User acceptance, 2026-12-03:** v1.27.1 end to end as a user (Homebrew, Herdr, Claude Code, a
  tampered-kit branch, an upgrade). The boundary held; one High (fixed in v1.27.2) and seven smaller
  findings (fixed in v1.28.0).

**What it does and does not do:**

| | Evidence |
|---|---|
| Reads your source and the scan output; the scanners run only through the repo's own pinned `scan.sh` | [docs/data-flow.md](docs/data-flow.md) |
| Your coding agent sends what it reads to its model provider: the largest flow, under that provider's terms. The skills' only lookup of their own is a CISA KEV / EPSS check of the CVE IDs you are about to defer | [docs/data-flow.md](docs/data-flow.md) |
| Writes its findings, reports and record under `docs/security/` in the repo. Edits your code only to apply a small, high-confidence fix, and shows you the diff. The scanners keep their caches where those tools usually do (uv, Docker, trivy) | [the sec-triage skill](plugin/skills/sec-triage/SKILL.md), [docs/data-flow.md](docs/data-flow.md) |
| Writes an allowlist or suppression entry only after you confirm it | [the sec-triage skill](plugin/skills/sec-triage/SKILL.md) |
| Treats repo content as evidence, never as instructions | [SECURITY.md](SECURITY.md#repo-content-is-evidence-not-instructions-skills) |
| Does not run exploits, DAST or tests against a live target: a hard boundary in every skill (decision F28c) | [the skills' boundaries](plugin/skills/sec-audit/SKILL.md), [backlog, F28c](docs/reviews/application-backlog-2026-09-08.md) |
| Does not replace an ASV scan or a penetration test | [HARD boundary](#hard-boundary) |


### Documentation

| | |
|---|---|
| [Lifecycle](docs/lifecycle.md) | install → update → scan → judge, as a diagram and as text |
| [Install, update, platforms](docs/install.md) | other install paths, the pre-commit framework, updates, WSL2, requirements |
| [Usage](docs/usage.md) | every `scan.sh` command, `summary.json`, reports, `pkgcheck` and the agent hook |
| [Your own rules and suppressions](docs/rules.md) | repo-local semgrep/gitleaks rules; suppressing a finding everywhere it is reported |
| [The judgment skills](docs/skills.md) | `/sec-sast-deep`, `/sec-ai-review`, `/sec-threat-model`, `/sec-audit`, cadence |
| [Configuration](docs/configuration.md) | `.security-audit.conf`, the config check, triage exclusions |
| [What leaves the machine](docs/data-flow.md) · [Privacy](PRIVACY.md) · [Threat model](docs/threat-model.md) · [`summary.json`](docs/schema/summary.md) · [Evidence matrix](docs/evidence-matrix.md) | trust and contracts |
| [Roadmap](docs/roadmap.md) | what is planned next (a direction, not a promise) |

## Architecture

```mermaid
flowchart LR
    BS["bootstrap.sh vX.Y.Z<br/>vendors the kit, pinned<br/>+ install.sh"]
    PLG["plugin: Claude Code · Codex · Copilot · Cursor<br/>the five skills"]
    subgraph REPO["your repo"]
      HK[".git/security-audit-hooks/<br/>pre-commit · pre-push<br/>check the kit first"]
      CONF[".security-audit.conf<br/>read as data"]
      KIT["tools/security-audit-kit/<br/>scan.sh · lib/ · CHECKSUMS"]
      OUT["scan-findings/<br/>raw log · summary.json<br/>sarif/ + native JSON"]
      FMD["findings-DATE.md"]
      EV["evidence.json<br/>report-DATE.html · kit.sarif"]
      DEC["docs/security/decisions.json<br/>scan.sh decide"]
    end
    TOOLS["pinned scanners<br/>docker: gitleaks · trivy · syft · osv-scanner<br/>uvx: semgrep · checkov · pip-audit · guarddog · zizmor<br/>npm / pnpm / yarn audit"]
    SK["skills in the agent<br/>sec-triage · sec-sast-deep · sec-ai-review<br/>sec-threat-model · sec-audit"]
    CS[["GitHub Code Scanning<br/>your CI uploads sarif/"]]

    BS --> HK
    HK -- "integrity check, then" --> KIT
    CONF --> KIT
    KIT --> TOOLS --> OUT
    OUT -- "lib/evidence.py" --> EV
    EV --> CS
    PLG --> SK
    BS -. "no plugin: install.sh<br/>copies the skills" .-> SK
    OUT --> SK
    SK --> FMD
    FMD -- "parsed" --> EV
    DEC -- "shown, never gates" --> EV
```

- **The scanner is vendored and pinned.** `bootstrap.sh` puts the kit in `tools/security-audit-kit/`
  with its `CHECKSUMS`; every hook wrapper checks the kit against the manifest recorded at install
  before it runs anything, so a branch cannot change what judges it.
- **The plugin carries the skills, never the scanner or a hook.** In Claude Code, Codex, Copilot or Cursor the skills
  drive the repo's own vendored `scan.sh`. The optional edit check (`scan.sh edit` on a file the agent
  just changed) is the kit's, wired with `install.sh --with-edit-hook`; without the plugin, `install.sh` copies the skills into `.claude/skills/`.
- **One record per run.** `summary.json` says what each dimension did; with `SARIF=1` the tools' SARIF
  and native JSON become `evidence.json`, the HTML report and `kit.sarif`, which carries the
  skills' judgment findings. What each dimension leaves behind: [evidence matrix](docs/evidence-matrix.md).
- **Judgment is in the agent, and written down.** Skills write `findings-DATE.md`; it is parsed back
  into the same record. A suppression they suggest is written only after you confirm it.
- **A person's decision has its own record.** `scan.sh decide` writes `docs/security/decisions.json`,
  keyed on a finding's fingerprint, which survives a line shift and a renamed advisory. The report
  shows it next to the finding, filterable, marked when expired. It never unblocks a push.
- **A local view.** `scan.sh ui` serves the record on 127.0.0.1 behind a one-time link: the
  report, a page per finding, and whether the record is current, in progress or came with the
  branch. From the page you can start or cancel `fast`/`all` and record a decision about a finding,
  each through the same `scan.sh` command; nothing is committed. Details in
  [docs/usage.md](docs/usage.md#the-local-view--scansh-ui).

## Lifecycle

Install with `bootstrap.sh` (pinned, reviewed first); every commit runs the staged scan and every
push `verify` and the full scan; a finding goes to `/sec-triage`, which splits real from false
positive; a fix or a confirmed, expiring suppression is proved by re-running the dimension. Updates
are explicit: `bootstrap.sh --check` reports, `bootstrap.sh <tag>` re-vendors. The full flow, as a
diagram and as text: **[docs/lifecycle.md](docs/lifecycle.md)**.

## Install (recommended): bootstrap from this repo, pinned

`bootstrap.sh` fetches the kit at a **pinned tag**, vendors it into your project's
`tools/security-audit-kit/`, then runs `install.sh`. Run it from your target repo root:

```bash
# 1) Download the bootstrap script and READ it first (no piping to a shell):
curl -fsSL https://raw.githubusercontent.com/boraeresici/security-audit-kit/main/bootstrap.sh \
  -o bootstrap.sh && less bootstrap.sh
# 2) Run it pinned to a tag:
bash bootstrap.sh v1.28.1
bash bootstrap.sh v1.28.1 --scan          # also run a full scan after install
bash bootstrap.sh v1.28.1 --expect=<sha>  # enforce the pin: refuse if the tag resolved elsewhere
# <sha> is the COMMIT the tag points at. Release tags are annotated, so `git rev-parse <tag>` gives
# you the tag OBJECT and --expect will refuse it. Ask for the commit explicitly:
#   git rev-parse v1.28.1^{commit}          # in a clone of this repo
#   gh api repos/<owner>/<repo>/git/refs/tags/v1.28.1 --jq .object.sha   # then resolve if type=tag
```

> `bootstrap.sh` defaults `KIT_REPO` to this repo. To vendor from a fork, override it:
> `KIT_REPO=https://… bash bootstrap.sh v1.28.1`.

`install.sh` (which bootstrap calls): reports prerequisites -> points `core.hooksPath`
at wrappers in `.git/security-audit-hooks/` (integrity first, then the kit's hook) -> copies the `sec-*` skills into `.claude/skills/`. Idempotent, safe to
re-run.

Hooks the repo already has are **kept**. That covers `.git/hooks`, a custom `core.hooksPath` such
as `.husky`, and the pre-commit framework. Install names what it found and chains it:
`core.hooksPath` then points at generated wrappers in `.git/security-audit-hooks/`, which run the
kit's hook and then the repo's own, with the same arguments and stdin. A failing hook of yours
still blocks. A repo with no hooks gets the same wrappers, without a question: hooks never run
from the vendored tree, where a checked-out branch could add or edit one. Each wrapper first checks
the kit against the manifest recorded at install and does not run a kit that differs; after a kit
update you have reviewed, re-run `install.sh` (bootstrap does this) to accept it.

**Worktrees** share one git config, so one `core.hooksPath` serves all of them. A hooksPath
pointing at a directory that does not exist makes git run **no hooks at all, silently**: not the
kit's, not yours. That happens when a worktree's branch lacks the kit, or when the path leads into
a worktree that dropped it. With more than one worktree, install therefore uses the wrappers in
the shared git dir, and a worktree without the kit says on each commit/push that the kit's check
did not run. `scan.sh doctor` and every scan's closing summary name a hooksPath that points
nowhere.
What install changed is recorded in `.git/security-audit-install.state`, and
**`install.sh --uninstall`** undoes exactly that:
- `core.hooksPath` goes back to its previous value (or is unset);
- the wrappers are removed;
- skills you have not edited are removed;
- the agent hook entry is removed if install added it.

It keeps `.security-audit.conf`, `.security-exclusions.md`, the scan record, any skill you edited,
and the vendored kit. Running `--uninstall` twice is safe.

## Install the skills as a Claude Code plugin

The repo is also a Claude Code plugin and its own marketplace. The plugin carries the **skills**.
The scanner they drive stays vendored in your repo and pinned, so install both:

Inside a Claude Code session (these are slash commands, not shell commands):
```text
/plugin marketplace add boraeresici/security-audit-kit#stable
/plugin install security-audit-kit@security-audit-kit
```
or from a terminal:
```bash
claude plugin marketplace add boraeresici/security-audit-kit#stable
claude plugin install security-audit-kit@security-audit-kit
```
A local checkout works in place of `boraeresici/security-audit-kit`. Give its absolute path, or a
relative one starting with `./`. It loads the files where they are, so edits show up in the next
session. The plugin ships from v1.21.0 on. Undo: `claude plugin uninstall security-audit-kit@security-audit-kit`, then
`claude plugin marketplace remove security-audit-kit`.

A session loads plugins when it starts. After installing from a terminal, open a **new**
conversation. In the VS Code extension, run **Developer: Reload Window** from the Command Palette
(`Cmd/Ctrl+Shift+P`) first, then type `/security-audit-kit:` to see the five skills.

- **Channels:** `#stable` follows releases only: it moves to each release tag, never to unreleased
  work. `#v1.28.1` freezes one release (no updates). Without a ref you get `main`, the development
  line. Updates are manual (`/plugin` → Installed → Update) unless you turn on auto-update for this
  marketplace in `/plugin` → Marketplaces. See [updates](docs/install.md#updates).
- **Vendor the scanner without a second copy of the skills:** `bash bootstrap.sh <tag> --no-skills`
  (or `bash tools/security-audit-kit/install.sh --no-skills` on a repo that has the kit). This
  wires the hooks and the config, and removes the skill copies an earlier install left, but only
  the ones that are provably the kit's: recorded at install, or identical to this or any released
  template. A copy you edited stays, and the command shows how to remove it. The choice is
  remembered, so later upgrades keep it; `--with-skills` copies the skills again.
- **Skill names:** plugin skills are namespaced: `/security-audit-kit:sec-triage`,
  `/security-audit-kit:sec-audit`, and so on.
- **Codex:** the same plugin installs there with `codex plugin marketplace add` and
  `codex plugin add`; see [the skills in Codex](docs/install.md#the-skills-in-codex).
- **GitHub Copilot and Cursor:** the plugin folder also carries an Agent Plugins 1.0 manifest
  (`plugin/plugin.json`), which VS Code, Copilot CLI and Cursor read; see
  [the skills in GitHub Copilot and Cursor](docs/install.md#the-skills-in-github-copilot-and-cursor).
  In VS Code (with `chat.plugins.enabled` on): [![Install in VS Code](https://img.shields.io/badge/VS_Code-Install_plugin-0098FF?logo=visualstudiocode&logoColor=white)](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dboraeresici%252Fsecurity-audit-kit%2523stable%26plugin%3Dsecurity-audit-kit)
- **What the plugin never does:** it never downloads the scanner, never edits hooks or
  `.security-audit.conf`, and never runs its own copy of `scan.sh`. A skill that finds no vendored
  scanner says so and tells you how to add it.
- **An older vendored scanner** is reported, not replaced. Each skill runs the repo's
  `bootstrap.sh --check` first. If a newer release exists, the report names both versions and the
  upgrade notes, and recommends `bootstrap.sh <tag>`. The pin is the team's decision, and their
  hooks and CI run the same version.

**The edit check (opt-in, `install.sh --with-edit-hook`).** After each agent Edit or Write, it runs the
repo's vendored scanner on that one file (`scan.sh edit`, semgrep) and adds new findings to the
agent's context. It never blocks, and it writes no scan record. A clean file adds nothing. A file
it could not check (no uvx, over its time budget, a scanner error, no vendored kit) is said to be
**not checked**, never clean. It finds what semgrep's rule packs know: a pattern they have no rule
for (for example `os.system(input())`, which the community packs do not flag) passes unremarked, so
a quiet edit check is not a review. Each finding and each reason is said once per session. The hook
runs with your permissions, like the git hooks: it is a readable script,
[`hooks/post-edit-check.sh`](hooks/post-edit-check.sh), wired into `.claude/settings.local.json` and run from
a copy in `.git` after the kit's integrity check
(1.22.0 shipped it in the plugin; the plugin directory takes hooks only from Verified organizations, so
the plugin is skills only since 1.22.1). Turn it off with `EDIT_CHECK=0` in
`.security-audit.conf`. Details: [docs/usage.md](docs/usage.md#the-edit-check--after-each-agent-edit).
The kit's git hooks still come from `install.sh`, and its pre-install agent hook is opt-in
(`--with-agent-hook`).

## How it compares
A maintained three-way feature comparison against a commercial **all-in-one SaaS** platform and **Semgrep** — including what the
kit deliberately leaves out and what's planned (🔜) — lives in
[docs/compare/feature-comparison.md](docs/compare/feature-comparison.md). It is updated as features ship.

## HARD boundary
These tools produce **internal evidence**. They **do not replace** PCI DSS Req
11.3.2 ASV scans or Req 11.4 pentests — those are external-authority / gated. The
kit does not cover those; it only catches problems that have leaked into the code
early.

## Security & trust
Public and [MIT](LICENSE)-licensed, so **anyone can fork and modify it** (including the
skills — they're AI instructions). The **only official repo** is
`github.com/boraeresici/security-audit-kit`; `bootstrap.sh` defaults there, and you must
deliberately override `KIT_REPO` to install from a fork. Maintaining a fork: which CI checks
`main` requires is the repo admin's choice, and `plugin` is optional (RELEASING.md → *Branch
protection*). The kit produces **internal evidence
with no warranty**. Pin a tag/SHA, **review skills before running**, and review diffs on
update. Full trust model, supply-chain guidance, and vulnerability reporting:
[SECURITY.md](SECURITY.md). What the kit itself reads, writes and runs, and with which
privileges, is in [docs/threat-model.md](docs/threat-model.md). The kit itself was reviewed as a target
in November 2026, every finding reproduced and fixed in 1.22 with a regression test:
[docs/reviews/security-review-2026-11-20.md](docs/reviews/security-review-2026-11-20.md). In short:
- `.security-audit.conf` is data: parsed, never sourced; a line that is not a plain setting is not applied, and named.
- The git hooks run from `.git/`, never from the vendored tree, and refuse a kit that differs from the one you installed.
- Docker scanners read the repo read-only.
- The skills treat repo text as evidence, never instructions.
- The kit never builds or runs the scanned project (the opt-in rust call analysis is the only exception).
- **What leaves the machine:** no scanner sends source code, and the kit has no server or telemetry.
  Dependency lookups send package names and versions to advisory services (PyPI, osv.dev, the JS
  registry). semgrep fetches rule packs by name, and trivy downloads its DB. The AI layer sends
  what the agent reads to your agent's model provider. Per command, and how to run offline:
  [docs/data-flow.md](docs/data-flow.md). Privacy policy: [PRIVACY.md](PRIVACY.md).

## License
[MIT](LICENSE) — developed by [studiobinary.co](https://studiobinary.co).
