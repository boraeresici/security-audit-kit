# Install, update and platforms

How install wires the hooks, other install paths, making the skills visible, the skills in Codex, the skills in GitHub Copilot and Cursor, the Skills CLI, the pre-commit framework, updates, reachability, platform notes and requirements. Start with the [README](../README.md).

## How install wires the hooks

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

## Other ways to install

Both land the kit at `tools/security-audit-kit/` in the target repo, then run
`install.sh` from the repo root (the hooks hard-code that path).

**Clone, then copy it in** — air-gapped, or you want to inspect the full repo first:
```bash
git clone https://github.com/boraeresici/security-audit-kit.git
mkdir -p /target/project/tools
cp -R security-audit-kit /target/project/tools/security-audit-kit
cd /target/project && bash tools/security-audit-kit/install.sh
```

**Copy from a project that already has it** — offline, no network; propagate the same
vendored copy laterally to another local repo:
```bash
cp -R /project-a/tools/security-audit-kit /project-b/tools/
cd /project-b && bash tools/security-audit-kit/install.sh
```

## After install: making the skills visible in Claude Code

The five `sec-*` skills are plain files at `<repo-root>/.claude/skills/<name>/SKILL.md`.
Claude Code reads them off disk, so **you do not need to commit anything to see them**.
Two things decide whether they show up:

1. **Claude Code's working root must BE the repo root** that holds `.claude/skills`. Only
   `<root>/.claude/skills` is scanned — subdirectories are not, and `--add-dir` does not
   extend the scan. If you keep several repos side by side under a container folder and
   open the **container** in your editor, skills installed into one of the repos will not
   load:

   ```
   work/acme/                 <- opening THIS in the editor: no skills
     backend/                 <- opening THIS: skills load
       tools/security-audit-kit/
       .claude/skills/sec-*/
     frontend/                <- needs its own install
   ```

2. **Start a new session.** Skills are enumerated at session start; toggling them in
   `/skills` mid-session does not discover newly installed ones.

Confirm with `/skills` — `sec-audit`, `sec-triage`, `sec-sast-deep`, `sec-ai-review` and
`sec-threat-model` should all be listed.

**Committing is for your teammates, not for you.** The skills reach the rest of the team
the way any other file does, through git:

```bash
git add .claude/skills tools/security-audit-kit .security-audit.conf .security-exclusions.md
git commit -m "chore(sec): add security-audit-kit"
```

**What lands in `tools/security-audit-kit/`.** Since 1.26, `bootstrap.sh` copies the runtime only:
`scan.sh`, `install.sh`, `bootstrap.sh`, `lib/`, `hooks/`, the skills, the reference docs
(`docs/usage.md`, `docs/schema/`, …), the example config, `CHANGELOG.md` and `CHECKSUMS`. The kit's
development files stay out: tests, the landing page, maintainer scripts, other hosts' packages and
planning notes. The list is the kit's [`lib/vendor-exclude`](../lib/vendor-exclude). `scan.sh verify`
accepts those paths as absent, and still reports a runtime file that is missing or changed, any
file added anywhere (an excluded folder included) and an edit to the list itself. Re-vendoring over
an older, full copy removes the development paths. A copy made with `cp -R` of the whole repo also
verifies.

**Trying it alone first: `--local`.** `bash tools/security-audit-kit/install.sh --local` (or
`bootstrap.sh <tag> --local`) writes the kit's paths into `.git/info/exclude` between marker lines:
the vendored kit, the skills it copied, `.security-audit.conf`, `.security-exclusions.md`, the scan
record and `decisions.json`. That file is never committed, so `git status` stays clean and the team
sees nothing; `.gitignore` is not touched. The hooks run as usual, in this clone only, and teammates
and CI do not run the kit until it is committed. Later installs keep the choice. `--shared` takes
the block out (then commit as above); `--uninstall` removes it and leaves the rest of
`.git/info/exclude` as it was. A path git already tracks cannot be hidden this way; the install says
so.

**One install per repository.** The kit is repo-scoped by design: hooks are wired through
that repo's `core.hooksPath`, `.security-audit.conf` carries that repo's SAST paths, and
findings land in that repo's `docs/security/scan-findings/`. A backend and a frontend in
two repos need two installs — there is no cross-repo mode.

## The skills in Codex

The plugin is listed in the [ChatGPT plugin directory](https://chatgpt.com/plugins/plugins_6b02dcdb93b08191a61c185cdc7e7d7d) (ChatGPT and Codex); install it
from that page. Codex also reads the plugin straight from this repository, with no separate
package. From a terminal:

```bash
codex plugin marketplace add boraeresici/security-audit-kit --ref stable
codex plugin add security-audit-kit@security-audit-kit
```

`--ref stable` follows releases only; `--ref v1.30.2` freezes one release; without `--ref` Codex follows
the default branch, `main`. See [updates](#updates). A local checkout works in
place of `boraeresici/security-audit-kit`. Start a new Codex session afterwards. The skills load as
`security-audit-kit:sec-triage`, `security-audit-kit:sec-audit`, and so on, the same names as in
Claude Code. Undo: `codex plugin remove security-audit-kit@security-audit-kit`, then
`codex plugin marketplace remove security-audit-kit`.

The scanner contract is the same as with the Claude Code plugin: the skills use the repo's vendored
scanner and never download one, so vendor it too (`bash bootstrap.sh <tag> --no-skills`).

Codex installs the same plugin folder and reads its `.claude-plugin/plugin.json` (checked with the
Codex CLI). The Codex listing manifest, `codex/plugin.json`, goes only into the OpenAI directory's
ZIP. The plugin has no hook since 1.22.1; the edit check
is wired per clone with `install.sh --with-edit-hook`, which writes Claude Code's
`.claude/settings.local.json` only ([where the agent hooks live](usage.md#where-the-agent-hooks-live)).

What is not there yet: `install.sh --with-agent-hook` wires the package pre-install check for
Claude Code only. The ChatGPT directory listing is a package built by `scripts/build_codex_zip.py`
(the manifest, the icon and the skills; no hooks, which that directory refuses). Unlike the Claude
directory it does not follow a branch: each release is a new upload, the maintainer's step in
[RELEASING.md](../RELEASING.md), so the listing can be a release behind the repository. Installed
from the repo, Codex caches the plugin folder (`plugin/`: the manifests, the icon, the skills, the
hook and the licence), not the scanner or the docs.

## The skills in GitHub Copilot and Cursor

The plugin folder also carries an [Agent Plugins 1.0](https://agent-plugins.org/) manifest,
`plugin/plugin.json`. VS Code, Copilot CLI, the Copilot app and Cursor read it. The five skills are the
same files, with the same scanner contract: they use the repo's vendored `scan.sh` and never download
one.

- **Copilot CLI:**
  - Add the marketplace on the `stable` channel with
    `copilot plugin marketplace add boraeresici/security-audit-kit#stable` (it reads
    `.claude-plugin/marketplace.json`), then `copilot plugin install security-audit-kit@security-audit-kit`.
  - `copilot plugin install boraeresici/security-audit-kit:plugin` also works, but follows `main`.
  - `copilot plugin list` shows it.
- **VS Code (Copilot Chat):**
  - Turn on `chat.plugins.enabled` and sign in to Copilot.
  - One click: [![Install in VS Code](https://img.shields.io/badge/VS_Code-Install_plugin-0098FF?logo=visualstudiocode&logoColor=white)](https://vscode.dev/redirect?url=vscode%3A%2F%2Fchat-plugin%2Finstall%3Fsource%3Dboraeresici%252Fsecurity-audit-kit%2523stable%26plugin%3Dsecurity-audit-kit). The link opens VS Code, which asks you to confirm the install; it installs
    from the `stable` branch, which only moves to release tags.
  - Or run *Chat: Install Plugin from Source* with the repository URL or a local checkout's `plugin/`
    folder.
  - The skills appear under the plugin in *Chat: Open Customizations* and in the `/` menu.
- **Cursor:**
  - Install from the Cursor Marketplace once it is listed.
  - For a local copy, put the `plugin/` folder (not a symlink to it) under
    `~/.cursor/plugins/local/security-audit-kit` and reload the window.

These steps come from each host's documentation (read 2026-11-30). The manifest is checked against
the Agent Plugins 1.0 schema in e2e, and `claude plugin validate` still passes with it in the folder.
**Tested:** the VS Code one-click install (VS Code 1.140, 2026-12-01), first from `main` and then,
after an uninstall, from `#stable`: the plugin page opens and the five skills appear in the `/` menu. Copilot CLI and Cursor are still the hosts' documented paths, not
tested ones.

## In Herdr

[Herdr](https://herdr.dev) runs coding agents in a workspace of terminals. The kit has a panel for
the Herdr desktop app and a plugin for the herdr terminal app. Both run the focused repo's own
vendored, pinned `tools/security-audit-kit/scan.sh` in a terminal you can see, and nothing else:
they download nothing, install nothing and set no gate knob. A repo without the kit gets a pointer
to the [quickstart](../README.md#quickstart). Triage stays with your agent (`/sec-triage`).

**Herdr desktop app (a mod):** a side panel with the repo's last scan (verdict, each dimension, what
was not inspected, whether the code moved since), *Scan fast*, *Scan all* and *Results*
(`scan.sh ui`), a notification when a scan finishes, and five "Security:" entries in the command
palette. Its scans also write the HTML report (`SARIF=1 REPORT=html`, output only). With findings, *Triage* types a
triage request into an idle agent in the same space (or starts one in a new tab with it); nothing is
sent until you click. *Check for updates*
shows the repo's pinned kit version against the latest release (the kit's own `bootstrap.sh
--check`, on click or once a day); *Update…* opens a tab with the upgrade notes and the exact
`bootstrap.sh <tag> --expect=<sha>` command to run yourself. With a kit older
than 1.23, which has no `scan.sh ui`, *Results* becomes *Report* and opens that report in
the browser. Ask your agent in Herdr to add it:

```text
Add the Herdr mod at https://github.com/boraeresici/security-audit-kit/tree/stable/herdr/security-audit-kit
```

The agent reads its [`RECIPE.md`](../herdr/security-audit-kit/RECIPE.md) and copies
`mods/security-audit-kit/` into `~/.config/herdr-app/mods/`. Open it with *Security: open panel*. The
recipe also describes an optional **Security** button at the top right, next to Files and Changes,
with a red, amber or green dot; it needs your own copies of Herdr's layout and tab bar, so it is your
choice. Listed at [herdr.dev/mods](https://herdr.dev/mods).

**herdr terminal app (a plugin, herdr 0.9.5 or later):**

```bash
herdr plugin install boraeresici/security-audit-kit/herdr/tui-plugin --ref stable
```

It adds five actions: *Security: scan fast* and *scan all* (a split pane), *last result* (a popup),
*open results* (`scan.sh ui` in a tab) and *check for updates* (`bootstrap.sh --check` in a split). The repo is the focused pane's. herdr shows the plugin's
commands before it installs. `--ref stable` follows releases only, and `herdr plugin update`
fetches the next one. Listed at [herdr.dev/tui/plugins](https://herdr.dev/tui/plugins/).

From a terminal, an action runs by its qualified id, for example
`herdr plugin action invoke security-audit-kit.scan-fast`. In herdr 0.9.5 the
`--plugin security-audit-kit scan-fast` form documented by herdr fails with "unknown option";
the qualified id works (checked 2026-12-03).

## Homebrew (macOS, Linux)

From 1.26 the kit also comes as a Homebrew formula. It installs one command, `security-audit-kit`,
and `uv`; the scanners stay pinned by the kit itself (digest-pinned images, versioned `uvx`), so the
brewed command never changes what your hooks and CI run.

```bash
brew install boraeresici/tap/security-audit-kit
cd your-repo
security-audit-kit init        # vendors this release into tools/security-audit-kit, pinned with
                               # --expect=<its commit>, and runs install.sh (any bootstrap option works)
security-audit-kit check       # is this repo's pinned kit behind? (read-only)
security-audit-kit scan all    # the repo's own tools/security-audit-kit/scan.sh all
```

The formula installs the release's own tarball, which carries a build-provenance attestation from the
release workflow. To check it yourself:
`gh attestation verify security-audit-kit-X.Y.Z.tar.gz -R boraeresici/security-audit-kit --signer-workflow boraeresici/security-audit-kit/.github/workflows/release-assets.yml`
(the file is on the release page; see [SECURITY.md](../SECURITY.md#release-provenance-from-1281)).

Homebrew's tap trust: installing by the full name (`boraeresici/tap/security-audit-kit`) trusts
that one formula. If you `brew tap` first and install by the short name, Homebrew may ask you to
trust it: `brew trust --formula boraeresici/tap/security-audit-kit`.

`init <tag>` vendors another release. The secret, container and sbom scans need Docker, which
Homebrew does not install for you; without it they are skipped and say so. `brew upgrade` updates the
command only: the repo's pinned kit moves when you run `init` with the new version and commit it.

## In CI

The hooks can be skipped (`--no-verify`); the team control is a CI job. The kit ships a GitHub
Actions template, `ci/github-actions.yml`, and the same steps for any other CI:
**[docs/ci.md](ci.md)**. It is never installed for you.

## Updates

Hosts update a plugin by pulling the branch it was installed from, so the channel you install from
decides what you get:

| Ref | What you get | Updates |
|---|---|---|
| `#stable` (VS Code link, the commands above) | The latest release. `stable` moves only when a release is tagged, by fast-forward | Yes |
| `#v1.30.2` | That release, frozen | Never; reinstall with a new tag |
| none (`owner/repo`) | `main`, the development line, including unreleased work | Yes, to every merge |

How each host updates:
- **Claude Code:** `/plugin` → Installed → Update, or `claude plugin update security-audit-kit@security-audit-kit`.
  Auto-update is off for third-party marketplaces; turn it on in `/plugin` → Marketplaces.
- **VS Code:** *Chat: Update Plugins*, or the Update action in *Chat: Open Customizations* → Plugins.
  Background checks run about every 24 hours unless `extensions.autoUpdate` is off (and not on
  metered connections). If an update does not apply, uninstall and install again.
- **Copilot CLI:** `copilot plugin update security-audit-kit` (or `--all`); `copilot plugin marketplace update`.
- **Codex:** Git marketplaces are upgraded when Codex starts; `codex plugin marketplace upgrade` does it now.
- **Cursor:** follows the branch the listing tracks.

**Moving an existing install to `stable`:** an install made from `owner/repo` (no ref) stays on
`main`; hosts treat a marketplace with a different ref as a different one, so it does not switch by
itself. Remove the plugin and its marketplace, then install again with `#stable` (in VS Code, uninstall
it and use the link above).

The vendored scanner is separate: the skills name the repo's pinned version and never update it.
Whether it is behind is `bootstrap.sh --check`, run by you; updating it stays the team's decision ([Detecting & applying updates](#detecting--applying-updates)).

## The skills with the Skills CLI

The [Skills CLI](https://github.com/vercel-labs/skills) (`npx skills`) installs `SKILL.md` folders
for many agents at once, Claude Code and Codex among them. It is a third-party tool, not part of
the kit. Tried with `skills@1.7.4`:

```bash
DISABLE_TELEMETRY=1 npx -y skills@1.7.4 add boraeresici/security-audit-kit#v1.30.2 -s '*' -a claude-code -a codex
```

- **Pin both.** `#v1.30.2` pins the skills; `skills-lock.json` records that ref and a hash per
  skill. `skills@1.7.4` pins the CLI: `npx skills` alone runs its newest release, which may be days
  old.
- **Telemetry is on by default.** The CLI reports installs, with the repo and skill names for a
  public GitHub source. `DISABLE_TELEMETRY=1` (or `DO_NOT_TRACK=1`) turns it off; see
  [data flow](data-flow.md).
- **Where the files go.** Each skill is copied to `.agents/skills/<name>/` and linked from
  `.claude/skills/<name>`. With `-a '*'` it also creates folders for every agent it knows, including
  an `agent/skills/` folder at the repo root; name the agents you use instead.
- **Only the skills.** The scanner is not installed, and the skills say so when it is missing, as
  with the plugin. Vendor it with `bash bootstrap.sh <tag> --no-skills`. `install.sh` leaves skill
  folders that are links alone in every mode: it neither overwrites nor removes them.

## Using the pre-commit framework (alternative to the kit's own hooks)

Already on [pre-commit](https://pre-commit.com)? Add the kit to your `.pre-commit-config.yaml`
instead of using its git hooks:

```yaml
- repo: https://github.com/boraeresici/security-audit-kit
  rev: v1.30.2          # pin a tag
  hooks:
    - id: sec-staged   # every commit: staged-secret scan
    - id: sec-deps     # on a dependency-manifest change: CVE audit
    - id: sec-all      # pre-push / manual: full scan
```
```bash
pre-commit install                         # sec-staged + sec-deps
pre-commit install --hook-type pre-push    # sec-all
```

Use **either** the pre-commit framework **or** the kit's own hooks (`install.sh` / `core.hooksPath`),
not both (`core.hooksPath` would shadow pre-commit). For the Claude skills + config without
touching hooks: `bash tools/security-audit-kit/install.sh --skills-only`.

Why this shape (consistent with the kit's own ethos):
- **No `curl | bash`.** This is a *security* tool — download, review, then run. Piping
  a remote script straight into a shell is the exact anti-pattern the kit warns against.
- **Pinning is required in practice.** A moving ref (`main`) breaks the "no drift vs.
  CI" promise; bootstrap warns if you don't pass a tag/SHA. It writes a `.kit-version`
  (ref + resolved SHA) you can commit so the whole team shares one pinned version. Pass
  `--expect=<sha>` — the **full** commit id the tag resolves to (40 hex characters; a prefix is
  refused since 1.22), not the annotated tag's own object id
  (`git rev-parse <tag>^{commit}`) — to **enforce** the pin (refuse if the ref resolves elsewhere), and a
  re-vendor of an already-pinned ref that now points to a different commit is refused
  (tag-repoint guard) unless you pass `--allow-ref-change`.
- **Auto-scan is opt-in** (`--scan`), not the default — it respects the kit's split
  between the gate (hooks, deterministic) and judgment (`/sec-triage`, needs Claude).
- **Idempotent.** Re-run `bash tools/security-audit-kit/bootstrap.sh <new-tag>` to
  update to a newer pinned version (overwrites the vendored copy, preserves your
  `.security-audit.conf`).

**Alternative for teams wanting upstream updates:** vendor the kit as a git
`submodule`/`subtree` instead of a bootstrap copy. Heavier (submodule friction);
only worth it if you want `git`-tracked updates from the kit repo.

### Detecting & applying updates

The bootstrap **vendors a copy**, so your project's `git` does not track the kit
repo — it won't tell you upstream changed. Two ways to find out:

1. **`--check` (built in, read-only).** Compares the vendored `.kit-version`
   against the newest **stable** release tag in the kit repo via `git ls-remote`. Release
   candidates are offered only on the rc channel, which you opt into with `--check --channel=rc`
   or `KIT_CHANNEL=rc`. On stable, a newer RC is mentioned but never offered. It then prints the **upgrade notes** of every version
   in between, read from that tag's CHANGELOG with a one-commit shallow fetch. Your vendored copy
   is not touched:
   ```bash
   bash tools/security-audit-kit/bootstrap.sh --check
   # vendored version : v1.19.1
   # latest tag       : v1.30.2
   # !! UPDATE AVAILABLE -> bash tools/security-audit-kit/bootstrap.sh v1.30.2
   # upgrade notes v1.19.1 -> v1.30.2 (do these when you update):
   #   [1.20.0]
   #     Read the first three before updating: they change what scripts that read the kit's output see.
   #     - **`summary.json` schema 2 (breaking for parsers of `status`).** The value "fail" is gone: ...
   ```
   Exit code: `0` = up to date, `1` = update available, `2` = cannot tell (kit repo unreachable,
   no release tags), so you can wire it into a periodic check or a `make` target. Every release carries an *Upgrade notes* section (the release
   script refuses to tag without one), so "nothing to do" is stated rather than implied. Re-running
   `install.sh` after an update keeps your `.security-audit.conf` and names any setting the new
   example has that your config does not.
2. **Watch the kit repo's releases** on GitHub (Watch → Custom → Releases) for a push
   notification when a new tag ships.

**Apply the update** (idempotent — overwrites the vendored copy, preserves your
`.security-audit.conf`):
```bash
bash tools/security-audit-kit/bootstrap.sh v1.30.2   # the new pinned tag
git diff -- tools/security-audit-kit                 # review what changed
git add tools/security-audit-kit && git commit -m "chore(sec): bump security-audit-kit to v1.30.2"
```
The committed `.kit-version` (ref + SHA + a content digest) is the team's shared record of which
pinned version is in use, and what `--check` compares against next time. The third field binds the
pin to the files: `scan.sh verify` recomputes it and **fails if the pin claims a release the
vendored files aren't** — the case where an untracked `.kit-version` outlives a checkout that
reverted the vendored tree, leaving the team convinced they run a version they don't. A pin written
by an older bootstrap has no digest; verify then falls back to comparing the tag against the
vendored `CHANGELOG`. Re-run `bootstrap.sh <tag> --expect=<sha>` to resolve a mismatch.

### Reachability for dependency CVEs (opt-in)

`OSV_CALL_ANALYSIS=go bash scan.sh osv` asks osv-scanner whether the vulnerable symbol is actually
**called** in your code. Two rules make it safe to turn on:

- **The gate does not loosen.** With call analysis on, osv-scanner drops uncalled vulnerabilities by
  default; the kit always pairs it with `--all-vulns`, so the finding set and the exit code are
  unchanged. What you gain is a *called / uncalled* signal for triage — not fewer findings.
- **No build scripts.** Rust call analysis works by running the dependency tree's build scripts. A
  scanner that executes untrusted code to decide what to report is an own-goal, so it is **refused**
  unless you explicitly accept it with `OSV_ALLOW_BUILD_SCRIPTS=1`.

Go is the ecosystem osv-scanner supports without executing anything. Python and JS reachability
needs a heavier tool (`dep-scan`) and is not shipped — an "uncalled" marking is also not proof:
call graphs miss reflection, dynamic dispatch and plugin loading, so `sec-triage` treats it as a
heavy thumb on the scale, never a verdict.

## Platform notes (Windows: use WSL2)

The kit is bash-first. Linux and macOS are native; on Windows the supported path is **WSL2**.

| Environment | Status | Notes |
|---|---|---|
| Linux | ✓ full | native |
| macOS | ✓ full | native (bash 3.2 — the scripts stay POSIX-ish on purpose); CI runs the offline e2e on `macos-latest` |
| **WSL2** | Expected, **not verified** | should work *inside* the WSL filesystem, with docker dimensions through Docker Desktop's WSL integration; no WSL2 run has been recorded yet (see below) |
| Git Bash / MSYS | Partial | `uvx`/`pipx` dimensions and the git hooks work; **docker** dimensions (secret, container, sbom, osv) are unreliable — MSYS rewrites the `/repo` mount into a Windows path before docker sees it. Prefix `MSYS_NO_PATHCONV=1`, or move to WSL2 |
| PowerShell / cmd | ✗ | not supported — no bash |

`scan.sh doctor` prints which of these it is running under, so a mangled mount is named rather than
debugged. Two WSL2 habits that matter:

- **Keep the repo on the Linux side** (`~/code/...`, not `/mnt/c/...`). Scanning across the
  `/mnt/c` bridge is slow enough to change behaviour — gitleaks over a large history goes from
  seconds to minutes.
- **Enable Docker Desktop's WSL integration** for your distro, otherwise `docker info` fails inside
  WSL and the kit skips those dimensions with a notice (the missing-toolchain contract, working as
  intended — but you will be scanning less than you think).

> **Not yet verified by us on a real WSL2 machine.** The path above follows from how the scripts
> work, and `doctor` will tell you what it detected; if you run it under WSL2 or Git Bash, the
> result is worth reporting back.

## Requirements (a missing one only skips that dimension)
- **docker** — gitleaks / trivy / syft / osv-scanner (pinned images, no install)
- **uvx or pipx** — semgrep / checkov / pip-audit / guarddog / zizmor (no install, on-demand)
- **pnpm / yarn / npm** — JS dep audit (whichever the project uses)
- **python3** *(optional)*, **3.9 or newer** (macOS's own `/usr/bin/python3` is 3.9) —
  `evidence.json`, `kit.sarif` and the HTML report; stdlib only, no packages to install. Without it
  the scan runs exactly as before, minus those artifacts. CI tests 3.9 and 3.13.

**Paths.** File and folder names with spaces or non-ASCII characters (`güvenlik modülü/`) are
scanned like any other. The lists you write in `.security-audit.conf` (`SAST_PATHS`, `JS_DIRS`,
`DEP_ALLOWLISTS`) are space-separated, so a path in them cannot contain a space; name a parent
folder instead.

You don't need to permanently install any tool. Every version is pinned — Python tools
(semgrep/checkov/pip-audit) by version, docker tools (gitleaks/trivy/syft) by **immutable
digest** — so there is no drift vs. CI. Run `scan.sh doctor` to print the resolved pins.

**trivy's vulnerability DB is downloaded once and reused.** It lives in a docker volume
(`security-audit-trivy`, ~1.7 GB on disk once unpacked from a ~130 MiB download), not in your repo.
It is refreshed when it is older than `TRIVY_DB_MAX_AGE_H` (default 24: upstream rebuilds it once a
day). Measured on this repo, `scan.sh all` went from 46–58 s to 6.5–9.6 s; the container scan went
from 39–49 s to ~2 s, with the same findings. The first run downloads the DB and says so;
`scan.sh warm` does that and pulls the pinned images ahead of time, so the first pre-push does not.
`SCAN_OFFLINE=1` never downloads: it uses the cached DB at any age, and with none the container
dimension is `skipped` (not a pass). For CI, set `TRIVY_CACHE` to an absolute path and cache that
directory. `scan.sh doctor` shows the cached DB and its age. `summary.json` records the DB's
`updated_at` in `provenance` (so in `evidence.json`) and its age in `trivy_db`. To reclaim the
space: `docker volume rm security-audit-trivy`.
