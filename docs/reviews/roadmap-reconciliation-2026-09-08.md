# Roadmap review and unified work order

Date: 2026-09-08 · Baseline: local `main / 48fad91`.

The current implementation order and acceptance criteria are in the [unified work list](application-backlog-2026-09-08.md). This document explains why old roadmap items were closed, merged or deferred. Sources reviewed: `ROADMAP.local.md`, `IMPLEMENTATION-PLAN.local.md`, `AI-JUDGMENT-DESIGN.local.md`, `WIZARD-DESIGN.local.md`, CHANGELOG and the related application code. Historical statements in local sources were not counted as current product/provider measurements; external tool licenses and capabilities were not re-researched.


## 2026-12-16 — F57 merged; F63 built

- **F57 merged** (PR #116, 2026-12-15). Its behaviour eval met 8 of 8 cases on the F57 text and 4 of 8
  on v1.30.2's. The REAL/FP judgment was unchanged.
- **F63 built** on `feat/f63-provenance-stamp`: `scan.sh stamp <skill>`, the stamp in all five skills,
  and the report naming the findings file. Details are on the card.
- **Next:** release v1.31.0, a plugin release. Then v1.32.0, with the plan skill.

## 2026-12-15 — Reorder: the fix plan first (user)

- New slot 8j-b, ahead of 8j's open items: F57 → F63 → F65 with F67's doc part, and F66 alongside.
- **Split into two plugin releases (user decision, after Fable's review of the order):**
  - v1.31.0: F57 + F63, with a behaviour eval;
  - v1.32.0: the plan skill, with a rubric eval and a directory dry run.
- A refusal of the new skill cannot then hold the boundary fixes.
- F62 moves out of the plan's path. It is optional for F65, and it ships with F49, which it depends on, as the second plugin milestone.
- **After the milestone:** F12d, then F49 + F62, then F47's real-scanner job. F64 stays in 9b.
- **Next:** F57.

## 2026-12-15 — Kit release or plugin release

- The user agreed: directory versions only at milestones.
- `release.sh final` now holds `release` when `plugin/` is unchanged apart from the version.
- Kit fixes still reach `stable` and Homebrew.
- The rule is in RELEASING.md; the record is on the R02 card.

## 2026-12-15 — LIVE in the ChatGPT plugin directory

- OpenAI accepted the skills-only plugin, and v1.30.2 is published for ChatGPT and Codex.
- The README and install docs link to the listing.
- Each final release is now also a ZIP upload there; see RELEASING.md.
- The record is on the R02 card.

## 2026-12-15 — The skill-text eval: the rewording cost no judgment

- `tests/eval/run_skill.sh` grades `SKILL.md` itself, not only its distilled prompt.
- v1.30.0's text and v1.30.2's text both judged 70/70 cases right.
- The record is on the R02 card.
- **Next:** a manual `/sec-triage` run on a dependency CVE, for the fix guidance.

## 2026-12-14 — LIVE in the Claude plugin directory (v1.30.2)

- v1.30.2 passed the directory policy and is published for Claude Code, Cowork and the Claude apps.
- The README (en/tr) links to the listing. The record is on the R02 card.
- **Next:** each final release becomes a new directory version; keep the e2e directory checks green.

## 2026-12-14 — Claude directory refused v1.30.1 (bare "eval"; install-like text in sec-triage)

- v1.30.1 passed the automated security review. Directory policy refused it on two counts:
  - `RUNTIME_FETCH_EXEC` on the three files holding the bare word `eval`;
  - the word check on `sec-triage` for install-like text.
- Both were fixed on `fix/directory-eval-install`, after an independent Fable pass. e2e forbids a bare `eval` in `plugin/`. The record is on the R02 card.
- **Next:** v1.30.2, then a new directory version.

## 2026-12-14 — Claude directory refused v1.30.0 (word check)

- A broader word check covered install, download and shell text, package managers, variables, settings files and addresses in every plugin file.
- The plugin folder was rewritten on `fix/directory-word-check`. Fable did an independent adversarial pass, and its residue was fixed too.
- e2e now runs the word check.
- The record is on the R02 card.
- **Next:** v1.30.1, then a new directory version.

## 2026-12-10 — Claude directory refused v1.22.1 (fetch-and-run text in three skills)

- **Refusal:** `RUNTIME_FETCH_EXEC` on `sec-ai-review`, `sec-audit` and `sec-sast-deep`.
- **The match:** their shared severity note put `github.com/…` and "eval" on one line.
- Reworded on `fix/directory-fetch-exec-text`, and e2e now forbids the pairing anywhere in `plugin/`. The record is on the R02 card.
- **Next:** a release, then `release` is fast-forwarded and a new directory version submitted.

## 2026-12-07 — Package 2: F48 (the gate in CI)

- On `feat/f48-ci-template`, after F47 part 1 (#104, merged).
- **Built:**
  - the copyable GitHub Actions template;
  - `ci/gate.sh` and its job summary;
  - `docs/ci.md`.
- **On a pull request, the base branch's kit judges the change.** The check is a team control only if the change cannot edit what judges it. The card asked only for `verify` + `scan.sh all`, which a change editing the kit and CHECKSUMS together would pass.
- **Found by the new e2e fixture and fixed:** a stale `summary.json` was rendered after a failed verify.
- **Fable's independent review of the code, all fixed:**
  - a `.gitattributes` that blinded the full-history secret scan (reproduced with the real gitleaks image; also affects the hooks' push scan);
  - the retarget bypass;
  - CODEOWNERS coverage;
  - symlinks on the results path;
  - the fallback summary text.

  The record is on the F48 card. Mutants: 14 → 18.
- Package 2 continues with F12d, F49, then F47 part 2.

## 2026-12-07 — Package 2: F47 part 1 (checks that inspect nothing fail; mutants)

- On `feat/package-2`, on top of the README PR (#103, merged).
- **Built:**
  - zero-inspected guards for semgrep, gitleaks, checkov, the link check and the accuracy table;
  - the two "to verify" items from Fable's review (merge helper fail-open, `json_str`), confirmed and fixed;
  - offline tests for the git hooks;
  - `tests/eval/check.mjs`;
  - `tests/mutants.py` with 14 mutants, each killed by its own test, after a baseline job;
  - the inventory in `docs/checkers.md`.
- **Part 2 still open:** the real-scanner contract job.
- Package 2 continues with F48, F12d, F49.

## 2026-12-07 — First-impression review assessed; README first screen (F32)

- An external model's review of the repo page was assessed point by point (record on the F32 card).
- **Done on `docs/readme-first-run`:**
  - Quickstart: Homebrew first, then the read-first bootstrap;
  - what lands in the repo, and the commit and push cost (343 s measured on TMS);
  - review history moved to `docs/trust.md`;
  - hook wiring moved to `docs/install.md`.

  README-tr follows.
- **Fixed:** `landing/build.py` turned the landing's historical versions into the current one; history markers and an e2e check.
- **Roadmap:** F31 (lighter push) listed; R23 gains C, a one-off trial scan.
- **GitHub:** topics added; the social preview image is generated and waits for the owner to upload it.
- **Rejected:** dropping the vendored copy, merging the plugin with the scanner.
- Package 2 (F47 first) continues on `feat/package-2`.

## 2026-12-04 — Package 1 built: F45, F46, R12a; README title

- The user asked for releases in packages instead of one item per release. Package 1 is F45 + F46 + R12a, on `feat/trust-signals`.
- **F45:**
  - a generated Measured table;
  - reviews with their dates;
  - a seven-row does/doesn't table, each row linked to its evidence;
  - the public Mythos summary (`docs/reviews/mythos-review-2026-12-02.md`).

  The "skills send nothing" claim was reworded to what is true.
- **F46:** the self-audit badge is text from `summary.json`, hosted on an orphan `badges` branch.
- **R12a:** pilot run. Thresholds (a)–(d) met; (e) partly. R12b is eligible but not scheduled. See the R12 card.
- **README title (user):**
  - The title is "Security Audit Kit".
  - The tagline now says the checks run on your machine before you push. "Portable local security scanning" read as scanning the machine, and "scans your git repository" read as scanning the remote.
  - The GitHub About text gets the same change at release.
- **Next, Package 2:** F47, F48, F12d, F49.

## 2026-12-04 — v1.28.1 released (R07a)

- **v1.28.1** (patch, `6eed4db`): release tarballs attested; the Homebrew formula installs and verifies them; `v*` tags cannot be moved or deleted (ruleset `release-tags`).
- **Live tests on rc.1:** the genuine tarball verified; a tampered file, another workflow, the generated archive, another repo and a wrong commit all failed. The offline bundle verified.
- **Dogfood:** all `ok`.
- **Homebrew:** formula from the attested asset, checked with `brew install`, `brew test` and `brew audit --strict`.
- **Branches:** `stable` moved; `release` stays at v1.22.1.

## 2026-12-04 — v1.28.0 released (F61, UAT-1…8); remediation plan folded in

- **v1.28.0** (minor, `5afff23` after rc.1): F61 (Mythos review; committed config paths stay in the repo) and the v1.27.1 user acceptance fixes UAT-1, 2, 3, 4, 5, 7 and 8. Both were reviewed by Fable, and every review finding is a trust-gate case.
  - Dogfood: all `ok`, and no real project's config tripped F61.
  - Homebrew: formula `853e7b8`, checked with `brew install`, `brew test` and `brew audit --strict`.
  - `stable` moved; `release` stays at v1.22.1.
- **The F62–F67 plan** (`cd06dec`, entry below) ships with the next development PR, as the user asked; no PR of its own.
- **Checked against v1.28.0:** UAT-1 put the five shipped skill names in `scan.sh`'s policy line. F65's "lands with" list gains that list, and F67's skill-list check covers it.

## 2026-12-04 — Post-triage remediation track planned (F62–F67)

- **Trigger:** the user brought a draft fix-analysis skill and asked how triage compares with Trail of Bits, Snyk Fix and OWASP-style skills. Checked against `168cce1`: data flow across files, FPs on record and partial variant analysis exist; validation against the threat model, a provenance stamp, finding dates and a post-triage fix plan do not.
- **Cards:** F62 (triage reads the base-branch threat model), F63 (provenance stamp), F64 (lifecycle ledger, written only by `scan.sh`), F65 (`sec-fix-plan` skill), F66 (contributor doc for a local plugin), F67 (the skill and records on every surface, including a Herdr *Plan* button).
- **Decisions (user):** ledger written only by `scan.sh`; `sec-audit` offers the plan, never runs it unasked; implementer suggestion by size, concrete model only for the current host; slot 8k after 8j.
- **Independent review (Fable, on the diff and the code):** 9 must-fix and 16 should-fix points, all worked into the cards. Main changes: F62 may only add scrutiny and reads the model from the merge-base; F63's stamp comes from a new `scan.sh stamp`, with no guessed version; F64 gets a stricter resolve rule, a judgment lifecycle and transition-only writes, and moves to slot 9b behind F19b and R15c; F65 lands with the skill lists and shared blocks so the tree stays green; F67's Herdr button reads `evidence.json`.
- **Not taken:** a CodeQL engine or named-model assignment in the skill text. Design and skill draft: local note `REMEDIATION-DESIGN.local.md`. Plan change; nothing implemented.

## 2026-12-03 — User acceptance of v1.27.1; v1.27.2 released (UAT-6)

- **UAT:** the user ran v1.27.1 end to end as a user (`~/uat/`, guided step by step). Results are on the UAT card. The boundary held. In particular, on a tampered-kit branch the Claude agent stopped and left the decision to the user.
- **v1.27.2** (patch, `857e609` after rc.1) pins the uvx tools' Python (`TOOLS_PY_VER=3.12`). uv 0.13's default 3.14 had disabled the package pre-install check and the guarddog dimension. Checked live on the RC: guarddog `pass` on `requests`, pkgcheck notes and allows. It also shipped the public roadmap page `docs/roadmap.md` and the R23 card.
  - Dogfood: all `ok`.
  - Homebrew formula: `f365713`, checked with `brew install`, `brew test` and `brew audit --strict`.

## 2026-12-03 — v1.27.1 released (F60, links in the kit); F61 built

- **v1.27.1** is a security patch, cut on `96f7baa` after `v1.27.1-rc.1`. `stable` moved to it; `release` stays at v1.22.1. It carries:
  - F60: the Homebrew launcher, the herdr plugin and the herdr panel check the kit against the install record before running it;
  - the Fable review's High finding: the integrity check passed a kit file swapped for a link to identical bytes, and a planted python module then ran. Present since 1.22, for every hook; any link is now `LINK`.
- **Dogfood:** `tms`, `tms-security-audit-kit` (from v1.20.0), `buzz-hermes-stack` and a fresh install. All `ok`.
- **Homebrew:** the formula is at v1.27.1 (`ca2bbe9`), checked with `brew install`, `brew test` and `brew audit --strict`. F60 was also checked through the installed command: after `init` a clean `scan` runs; an edited `scan.sh` is refused and not run.
- **Process note:** PR #92 (docs) was merged while a non-required macOS job was still queued. That job was later cancelled with no runner (not a test failure). Merges wait for every check from now on.
- **F61** built on `fix/f61-config-host-paths` (see the card).

## 2026-12-02 — v1.27.0 released (F44, F54b, F58, F59)

- **v1.27.0** was cut on `677773c` after `v1.27.0-rc.1`. It is a minor release because the agent hooks move to `.claude/settings.local.json`. `stable` moved to it; `release` stays at v1.22.1.
- **Dogfood** (with Docker): `tms`, `tms-security-audit-kit` (from v1.20.0), `buzz-hermes-stack` and a fresh install. All `ok`, with no error dimensions.
- **Upgrade path checked by hand.** A repo with v1.26.1 and `--with-agent-hook` was upgraded with its own old `bootstrap.sh`, without a terminal. Result:
  - the tree-path entry left `settings.json`, and the dispatcher entry went into `settings.local.json`;
  - an edited `hooks/pre-tool-install.sh` was then blocked and not run.
- **Homebrew:** the tap formula is at v1.27.0 (`67f9b08`). `brew install`, `brew test` and `brew audit --strict` were checked.
- **CI:** macOS runners keep cancelling jobs with no runner; they were re-run until green. Dependabot's first grouped PR (#89) touches `main`'s workflows only, so it does not affect the directory review of `release`. Its `checksums` check needs the manifest regenerated on the branch (RELEASING.md).
- **Next:** F60, the launcher and the herdr plugin and panel checking the kit's integrity; then F61.

## 2026-12-02 — Adversarial review (Claude Mythos): F58–F61; F58 and F59 fixed

The user ran Claude Mythos on the project as a threat-driven senior review (AppSec, platform, release). It changed no file. Five findings; the two High ones were reproduced here as tests that failed before the fix:
- **F58 (High):** a venv inside a submodule passed the "branch's python is not run" check. Fixed.
- **F59 (High):** checkov's and yarn's guards missed quoted or flow-mapping YAML keys and parent `.yarnrc.yml` files. Fixed, fail closed.
- **F60 (Medium):** the Homebrew launcher and the herdr plugin run the tree's kit without the anchored integrity check. Card, P1.
- **F61 (Medium):** some committed config values reach the host. Card, P1.
- **Release chain (Medium):** R07a moves ahead in slot 8i; R06 re-opened.
- **Low:** three fixed with F59 (newline name, bootstrap link destination, unquoted package name); `npx` goes to F34.

Mythos found nothing new in F54b. A "Mythos tested" badge was discussed: not until the High findings ship, and then dated and linked to the published review (F45, F46 addenda).

## 2026-12-02 — v1.26.1 released (F51–F56); Homebrew tap live

- **v1.26.1** is a PATCH release with the gate-honesty fixes from PR #83 (F51–F56, F54a). It was cut on `40fecb6` after `v1.26.1-rc.1`. `stable` moved to it; `release` stays at v1.22.1 during the directory review.
- **Dogfood** (with Docker): `tms`, `tms-security-audit-kit` (upgrading from v1.20.0), `buzz-hermes-stack` and a fresh install. All `ok`, with no error dimensions.
- **Homebrew (R22):** the tap `boraeresici/homebrew-tap` carries the formula (v1.26.0 on 2026-12-01, v1.26.1 now). Both were checked with a real `brew install`, `brew test` and `brew audit --strict`. On v1.26.0, `init`, `check` and `scan fast` were also run in a throwaway repo. The landing page shows the Homebrew line (PR #84).
- **Still open:** F54b and F57. R07a: the formula still points at GitHub's generated archive.

## 2026-12-01 — Cross-model check, external-repo proposals, and an independent project review (Fable)

- **Cross-model matrix** (`promptfooconfig.xcheck.yaml`): Claude Opus 5.5, Claude Fable 5.2, and three models through OpenRouter (DeepSeek V4 Pro, GLM-5.3, Kimi K3.1 Pro). Held-out over three runs:
  - Fable and Kimi scored 100% in every run.
  - Opus, DeepSeek and GLM each missed one case in one run.
  - Every miss was checked by running code. DeepSeek and GLM were wrong on the two relabelled cases. Opus's miss was on an ambiguous label: the CRLF case says nothing of its framework, and Werkzeug rejects newlines in header values. It goes on F12d's audit list.
- **Grader bug:** `grade.mjs` read the first REAL/FP word of a reasoning preamble, so promptfoo marked correct answers as failed. It now shares `verdict.mjs` with `score.mjs`.
- **Proposals from seven external repos:** shaped by an independent Fable review into F12d, F27b, F33c, the F28 refutation gate, and F47–F50 (slot 8j). Fable rejected a completion-blocking Stop hook. It also found that F33's text was stale and that no consumer CI template ships (F48).
- **Independent project review (Fable):** found F51–F57 plus addenda to F13, F31a, F34 and F47.
  - F51–F56 were fixed on `fix/gate-honesty` (PR #83), after a second Fable review of the fixes found a bypass in the first F53 fix.
  - F54b and F57 stay open.
- **Rule (user):** critical work gets an independent review on a different model. Judgment-quality questions also go through the non-Anthropic matrix. The rule is at the top of the delivery order.

## 2026-12-01 — Claude triage measured (Opus 5.5); two held-out labels corrected; private vulnerability reporting on

- **Measurement:** the triage eval ran on Claude Opus 5.5 for the first time (`promptfooconfig.opus55.yaml`; promptfoo 0.121.17 needed adaptive thinking set explicitly, or it sent `temperature` and every call failed with a 400). Dev 32/32. Held-out on the corrected 38 cases: precision and recall 100% in three uncached runs. Total cost about $4.
- **Corpus:** Opus 5.5 disagreed with two held-out labels, and running the code proved both labels wrong: `zipfile.extractall` is not zip-slip-able, and a `urlparse` redirect guard is bypassable. They were relabelled with the evidence in their metadata, and the two cases they were meant to be were added. The prompt did not change. Older GLM and Qwen held-out results had agreed with the wrong labels, so their "100%" hid two misses.
- **F45:** the Measured half is unblocked.
- **F44:** private vulnerability reporting was turned on, at the owner's request, so the link in `SECURITY.md` now works. The rest of F44 stays open.

## 2026-12-01 — Trust signals planned: F44, F45, F46, R07a; R12a moved forward (slot 8i)

The user asked whether raising the OpenSSF Scorecard (6.8, measured on `3e66f5c`) is worth it, and what else would make the plugin more trustworthy. The answer: fix what is real, not the score. Slot **8i** after 8h:

- **F44:** repo hygiene. `SECURITY.md` links to private advisories, but private vulnerability reporting is off, so the link fails today. The card also covers Dependabot for actions, hash-pinned CI `pytest`, and a response target.
- **F45:** a README trust section with measured accuracy (from the committed eval, `n` always shown) and a "does / does not do" table linked to evidence.
- **F46:** a self-audit badge that shows the verdict as text, not a score, over every CI-capable dimension. Hosting is the owner's choice.
- **R07a:** a build-provenance attestation of the release tarball, now that R22 (released in v1.26.0) has Homebrew pulling a tarball. Today no release carries an asset.
- **R12a:** moved here from 8b, so an outside tool scans the plugin's own skills.

Branch protection, code review and fuzzing are not raised for the score; F44 records why. R22 itself needed no new slot: it shipped in v1.26.0, and the tap `boraeresici/homebrew-tap` carries the v1.26.0 formula (install, `brew test`, `brew audit --strict`, `init`, `check` and `scan fast` verified on 2026-12-01).

## 2026-12-01 — R21a and R21b built; R19c added (update check in the Herdr panel)

- **R21a (PR #78):** `bootstrap.sh` vendors a lean copy (about half the size); `lib/vendor-exclude` lists the development paths, and `lib/integrity.sh` accepts them as absent while still catching a removed, added or edited file. The same PR fixes two bugs found by the owner in Herdr on a v1.20.0 repo: an unknown `scan.sh` command no longer overwrites the scan record, and *Open results* on a kit older than 1.23 opens the newest HTML report instead of running `scan.sh ui`.
- **R21b:** `install.sh --local` keeps an install out of the team's git through `.git/info/exclude`; `--shared` and `--uninstall` take it out, byte for byte.
- **R19c (user decision):** an update check and a guided update in the Herdr panel and plugin. The check reports (`bootstrap.sh --check`, on click or daily); the update opens a visible tab with the notes and the exact pinned command, and never runs by itself. Slot 8h, after R21b.
## 2026-12-01 — F28c added: attacker-persona validation; live testing stays out of the plugin; status gaps closed

- **F28c:** The user asked whether the plugin should run white-hat checks with security-focused models. The useful part became **F28c**, a sub-item of F28a. The independent validator builds the attack path in source with a reference for every step, and an incomplete path is never REAL. Models are chosen per role on the F12 split, not by their label. It is measured with F28a in slot 9a and stays source-only.
- **Decision (user):** Live testing stays out of the plugin: no exploits, DAST, live fuzzing or autonomous pentest. R16 stays the only shape for a live-target check: an explicit `scan.sh` command whose output the skills may triage. This confirms the existing guardrail; it does not reopen anything.
- **Status gaps:** F14a and F30 were released in v1.20.0, but their summary-table rows and cards had no status. Both are now marked. F15 is marked open, not started. No code changed.

## 2026-12-01 — v1.25.0 released (R19); herdr install from `stable` verified

v1.25.0 shipped the Herdr desktop panel and the herdr TUI plugin through RC → dogfood → final (`release` held at v1.22.1, `stable` moved). The TUI plugin installed from `boraeresici/security-audit-kit/herdr/tui-plugin --ref stable` in herdr 0.9.5 and was removed afterwards. The owner added the `herdr-mod` and `herdr-plugin` topics, plus six discovery topics. Next: R19b when wanted, R21a, or the remaining backlog.

## 2026-12-01 — R19 built: a Herdr desktop panel and a herdr TUI plugin

Trying the plugin showed that the user runs the Herdr **desktop** app, whose extensions are JavaScript mods that draw native panels, not the TUI's `herdr-plugin.toml`. The user chose to build both: a mod with the repo's last scan, Scan and Open results buttons and palette entries (plus, as an opt-in in its recipe, a top-right Security button with a status dot), and the TUI plugin as detailed. Both run only the focused repo's own `scan.sh`. Tried live on the owner's machine; e2e covers both. Details on the R19 card.

## 2026-12-01 — R19 detailed with the user

The remaining herdr pages were read (plugins, marketplace, agent skill, integrations, add-herdr-support). The user chose: the plugin in `herdr-plugin/` in this repo, served by the `stable` branch; a terminal summary plus a link to `scan.sh ui`; the focused pane's repo only; the agent handoff as a later slice (R19b). R19a's acceptance criteria are on the card. A trial with the herdr 0.9.5 already on the owner's machine (a throwaway linked plugin, removed afterwards) confirmed the manifest shape and that the plugin context carries the focused pane's cwd, so the plugin can find the project without guessing. Next: R19a code.

## 2026-12-01 — v1.24.0 released (R13c, R20); plugin update verified in VS Code

- **v1.24.0:** shipped R13c (decisions from `scan.sh ui`) and R20 (Agent Plugins 1.0 manifest, the VS Code one-click install, the `stable` channel). RC → dogfood → final. The RC dogfood was OK on clones of TMS, TMS's kit branch (upgrade from a v1.20.0 pin), buzz-hermes-stack and a fresh install, with no `error` dimension. The release was cut with `RELEASE_BRANCH=`: `release` stays at v1.22.1 for the Claude directory review, and `stable` moved to v1.24.0.
- **Update verified:** in VS Code, *Chat: Update Plugins* pulled v1.24.0 from `stable` (the plugin page shows v1.24.0's plugin README).
- **README:** an install-buttons row, then a fix so the click target sits on each badge.
- **Next:** the awesome-copilot and Cursor submissions (the user's); then R19 (herdr, to be detailed together) or R21a.

## 2026-12-01 — R20: plugin updates through a `stable` branch

The VS Code install link followed `main`, so plugin updates delivered unreleased work. After research into each host's update mechanism and a Fable cross-check, a `stable` branch that only release tags move was chosen over pinning the marketplace entry by tag and sha (details on the R20 card). `stable` was created at v1.23.0; `release.sh final` now moves it independently of `release`, so the pending directory review is untouched. A skill-side "plugin is behind" note is planned for the next release.

## 2026-12-01 — R21 and R22 added: lean vendored copy, local-only install, Homebrew tap

The user asked whether everything but the report should be gitignored in a scanned project, and whether brew or npm would make installing easier. Scan artifacts are already gitignored by `scan.sh`; the vendored kit, skills and config stay committed by default, because the team, the hooks and CI share one pinned version. The question found two real gaps, now **R21**: the vendored copy carries `tests/`, `docs/` and `landing/` (more than half of ~2.2 MB) that no consumer runs, and there is no way to try the kit without a committed trace (`install.sh --local`, through `.git/info/exclude`). **R22** is a Homebrew tap that installs the kit and its scanners and vendors the pinned lean copy with `init`. npm was considered and not taken: a `postinstall` channel contradicts the kit's supply-chain advice. Order slot 8h, after R20.

## 2026-11-30 — R20 added as a priority: Agent Plugins 1.0 (Copilot, Cursor); channel review

The user made Agent Plugins 1.0 a priority item. It is a vendor-neutral manifest (a root `plugin.json`) that VS Code, Copilot CLI and app, and Cursor read. One file next to the R17 plugin folder opens the awesome-copilot and Cursor Marketplace listings, with the five skills unchanged. R20 is the next development item after the R13c PR, ahead of F18 and F19b (order slot 8g). A channel review ranked the other listings: a GitHub Action, pre-commit, Gemini/Antigravity, Kiro and an MCP server. They are recorded on the R20 card and get cards only on request.

## 2026-11-30 — R19 added: herdr plugin (planned, to be detailed with the user)

The user asked for a herdr presence: a widget in the herdr agent workspace that scans the chosen project and opens its results. The reasoning is that herdr is a funded, growing ecosystem, so being listed brings users. herdr's plugin format and its automatic, review-free directory were read and recorded on the card. The scope is to be detailed with the user before code. The order of the planned work does not change.

## 2026-11-23 — v1.23.0 released (R13a, R13b); R13c implemented (`feat/r13c-decide`, unreleased)

- **v1.23.0:** shipped `scan.sh ui` with R13a (read-only view) and R13b (start and cancel `fast`/`all`). It was released with `RELEASE_BRANCH=`, so the `release` branch stays at v1.22.1 while the Claude directory review is pending.
- **R13c scope (user decision):** R13c writes decisions only, through `scan.sh decide`. The card's original "approve a time-bound allowlist entry" needs a CLI that writes scanner allowlists, which does not exist. It becomes **R13d**, conditional on a `scan.sh allow` design.
- **R13c:** designed, reviewed independently (Fable), revised and built. The review found five problems:
  - a removed decision stayed visible;
  - a branch-authored record could crash the evidence build;
  - `parse_qs` dropped the browser's blank fields;
  - the finding page was not sent as a form page;
  - `decisions.py` follows symlinks.

  All are fixed and tested.

## 2026-11-23 — v1.22.0 and v1.22.1 released; directory submissions; R13a implemented (`feat/r13a-ui`, unreleased)

- **v1.22.0 and v1.22.1:** v1.22.0 shipped F26, R17 and F19a. v1.22.1 followed the plugin directory's refusals: the plugin is skills only (the edit check moved to `install.sh --with-edit-hook`), the Codex listing manifest moved out of `plugin/` to `codex/plugin.json`, and skills name no download-and-run command.
- **Claude directory:** the new submission (path `plugin`, branch `release`) validated with no blocking finding. The remaining warning comes from attack patterns named in three skills, explained in `plugin/README.md`.
- **OpenAI directory:** blocked by its "not accepting more skills-only submissions" policy, with no date given. The draft stays uploaded.
- **R13a:** designed, reviewed independently (Fable), revised and built. It is a read-only local UI on 127.0.0.1 behind a one-time link, showing provenance on every page.

## 2026-11-22 — F19a slice 4: decisions shown on findings; F19a complete (`feat/f19a-decisions`, unreleased)

Decisions appear on their findings in `evidence.json` (`review`) and in the report, kept apart from the AI pass's verdict, marked when expired or made at another package version. Dependency findings can now carry a decision (they have no file:line for a triage row to attach to). Expiry stays out of `evidence.json` to keep it byte-identical over unchanged code. `/sec-triage` rebuilds the report after writing its file. Next on the UI track: R13a (read-only local UI over `evidence.json` and `decisions.json`).

## 2026-11-22 — F19a slice 3: the decision record (`feat/f19a-decisions`, unreleased)

`scan.sh decide` writes `docs/security/decisions.json`, keyed on the fingerprint, with owner, reason, until, verify, evidence kind and a snapshot of the finding. Decided while building, all on the side of not hiding findings: a decision never changes the gate, only a fingerprint the current scan reported can be decided, and a malformed record is refused rather than replaced. Next: S4 shows decisions next to findings.

## 2026-11-22 — F19a slice 2: aliases and SARIF dependency rows (`feat/f19a-aliases`, unreleased)

osv-scanner and trivy SARIF were recorded with the pinned images instead of assumed. Findings: the package is only in the message text, neither tool names the ecosystem, osv-scanner's SARIF leads with the CVE and lists aliases in `deprecatedIds`. The fingerprint's advisory is one name from the row's own ids (CVE, else GHSA); no run-wide alias graph, so the identity does not depend on which dimensions ran. On the recordings trivy's 8 advisories meet osv-scanner's rows for the same file. Rows with one fingerprint are not merged.

## 2026-11-22 — F19a slice 1: fingerprint (`feat/f19a-fingerprint`, unreleased)

`evidence.json` findings carry `fingerprint` and `fingerprint_basis` beside `id`. Code findings: rule, file, the reported line with whitespace collapsed, occurrence index (GitHub's method); dependency rows with `package`: advisory, ecosystem, name, manifest, version left out. Two decisions taken while building, both narrower than the plan: pip-audit rows use the fixed manifest `python-env` (a venv path is per machine), and secret findings keep the location basis (a hash of the line would be a hash of the secret in a report that is mailed). Slices left, agreed with the user on 2026-11-21: S2 alias map and SARIF dependency rows (trivy, osv-scanner), S3 `decisions.json` and `scan.sh decide` (described in `scan.sh help`), S4 the merged view in evidence and the report, re-render after triage.

## 2026-11-22 — R17 implemented: the plugin in its own folder (`feat/r17-plugin-folder`, unreleased)

The directory's automated checks of 2026-11-05 hold the listing on files that are not the plugin (landing fonts, maintainer scripts, install commands in the docs), because the submission's path is the repository root. The portal's wording says a font or a download-and-run command can be refused for an organization that is not Verified; the account is "Community", with both prerequisites for a Verified request met (user, 2026-11-22). Since any new version restarts the review anyway, R17 was taken before F19a (user decision): `plugin/` holds the two manifests, the icon, the five skills, the edit-check hook (F33b, added after the card was written) and a copy of the licence. Measured in throwaway configs: Claude Code updates an install from 1.21.0 and caches 11 files instead of 148; Codex caches the same 11. The Codex ZIP is unchanged (8 files). Left to the user: a new directory submission with path `plugin` tracking `release`, and the Verified request. Not known until that submission: which holds remain for text inside the skills.

## 2026-11-21 — F26 implemented: filters in the HTML report (PR #56, merged into `dev/post-v1.21.0`)

Search, severity, tool and decision filters as progressive enhancement; one inline script pinned by hash in the page's CSP; a details toggle for the adapter fields. Checked in headless Chrome in CI (`report-browser`, not required), with no npm test dependency. Found while answering a user question: a triage decision attaches by file and line, so dependency findings (no file, no line) stay "not triaged" whatever the triage says. F19a's fingerprint is the fix; noted on that card's plan.

## 2026-11-20 — One draft PR (#54): trust-the-gate, README, F16b S4, F37, F33b, F43b

On the user's request everything open goes under draft PR #54 while the plugin directory review (which tracks `main`) is pending; nothing merges to `main`. `dev/post-v1.21.0` was fast-forwarded to `fix/trust-the-gate` (PR #55 closed with a note, branch kept), then the README architecture and the checkov adapter, then #52 (F37) and #53 (F33b) re-applied on top; their only conflicts were CHANGELOG, CHECKSUMS and the plan logs, resolved as unions. Two integration checks: F33b's `EDIT_CHECK` is accepted by trust-the-gate's config parser (the known names come from the example config, which F33b extended); the README's "plugin carries the five skills only" became "the five skills + an advisory edit hook". CI on #55 had found a macOS-only test bug in `tests/trust-gate.sh` (N2, `/var` vs `/private/var`); fixed. F43b prepared: Codex manifest and the directory ZIP.

## 2026-11-20 — README architecture; lifecycle moved to docs (`docs/readme-architecture`)

On the user's request the README gets an architecture diagram (vendored kit, plugin for Claude Code and Codex, hook wrappers and their integrity check, scanners, run outputs, evidence, skills, Code Scanning), each box checked against the code first. The 42-line lifecycle diagram and the text finding loop moved to `docs/lifecycle.md` and were updated for this branch and `fix/trust-the-gate` (wrappers, config as data, `policy_changes`, `GATE_STRICT`, proposed suppressions, native JSON). README 267 → 250 lines, README-tr 915 → 894. Both diagrams rendered with mermaid-cli to check them.

## 2026-11-17 — Research for F16, F18 and the UI track; four fixes that needed no decision (`fix/f16-silent-zero`)

Three read-only research passes (an independent model, Fable) on prior art and the code. The recommendations and the decisions they leave to the user are in the session report; none is taken here. Fixed now because each is a false-clean or a wrong claim with only one right answer:

- **Non-ASCII paths (F18):** git's default `core.quotepath` quoted `güvenlik/requirements.txt`, so the dimension was skipped as not applicable. `scan.sh` and the pre-commit hook now read paths unquoted; e2e covers it. Paths with spaces are still split in `py_manifests`, `js_dirs`, `changed_targets` and `scan.sh evidence` (which crashes under a root with spaces): F18 slice 1, with a CI OS matrix.
- **"0 findings" for a dimension with no adapter (F16):** checkov, pip-audit, the JS audit and guarddog write no rows; the report header now names them instead of counting 0, and `evidence.json` warns.
- **Expired allowlist entries:** `.trivyignore.yaml` expiry is `expired_at`, not `expiredAt`; osv-scanner also accepts `effectiveUntil`. Expired Trivy deferrals passed as undated.
- **`sakFindingId` claim:** GitHub matches alerts on `primaryLocationLineHash`, not on the kit's id; the spec said otherwise.

## 2026-11-17 — R18 trial: documented; an install.sh bug fixed

The Skills CLI installs the five skills pinned to a tag, with a lockfile; telemetry is on by default. The trial found that `install.sh` deleted through the CLI's `.claude/skills` links. Fixed and covered by e2e; the CLI path is documented with pins and telemetry off.

## 2026-11-17 — F40/F41 recon measured; not shipped

Recon baseline hit@1 13/14, candidate 14/14, the difference coming from a distractor with a flaw of its own. With no measurable gain in verify or recon on `claude-opus-4-8`, F40/F41 text is held. Reopened by a non-ceiling backend (Codex hosts other models, F43) or flaw-free distractors.

## 2026-11-17 — F40/F41: verify is not the gap

12 harder dev twins were added; the baseline got all of them right in three uncached runs. F40/F41 target recon recall, which the deep-review eval does not measure. Next: a recon eval (code in, candidates out) before any F40/F41 text ships.

## 2026-11-17 — F39 measured and implemented (`feat/eval-deep`, unreleased)

The deep-review baseline ran on `claude-opus-4-8` (16/18). The F39 candidate fixed one of the two over-stated cases with no regression in three uncached runs and shipped in three skills; the other case is an open gap. F40/F41 cases are too easy for the baseline to show their value and need harder cases next.

## 2026-11-17 — F42 reviewed; deep-review eval for F39–F41 (`feat/eval-deep`, unreleased)

An independent review of F42 found a crash, URI syntax reaching `kit.sarif`, non-finite confidence written as invalid JSON and a pre-existing merge bug; all fixed with tests, fixture output unchanged. The existing eval measured only triage, so F39–F41 could not be measured; a deep-review sub-eval now exists, keyless parts tested. The baseline run needs a paid API call and waits for the user.

## 2026-11-17 — F42 implemented (`fix/f42-judgment-parser`, unreleased)

The judgment parser now drops a findings row whose location is not a safe repo-relative path, strips control and bidirectional characters from the other cells, and caps cell and file size. Testing found two more defects in the same parser (a U+2028 row split, a crash on a non-ASCII digit), fixed with it. Output for the existing fixtures is unchanged. Next in slot 8e: F39–F41, which need their F12 dev cases.

## 2026-11-17 — F38 implemented (`feat/f38-answer-only`, unreleased)

All five skills carry one identical section: a question is answered in the conversation with the evidence bar and nothing is written; the full flow runs only when a scan, triage, audit or review is asked for. The descriptions no longer say "with Claude" (F43). e2e 322/0, unit 262/0. Next in slot 8e: F42, then F39–F41 with their F12 dev cases.

## 2026-11-17 — Other agent hosts; F43

On the user's request, Codex, Hermes Agent, OpenClaw and the DeepSeek CLIs were assessed as hosts for the kit. All four read `SKILL.md` folders, so the skills need no fork; only packaging differs per host.

- **Codex, first:** it installs the current plugin unchanged, from `.claude-plugin/marketplace.json`, and loads all five skills (tried with `codex-cli 0.145.0`, details in F43). Its hook payload and exit-code contract match Claude Code's. Card **F43**, slot 8f.
- **DeepSeek CLIs:** Deep Code CLI reads skills from `~/.agents/skills/`, the path Codex uses; DeepSeek Harness has its own plugin API, in preview. No card. R18's trial records whether the Skills CLI covers these paths.
- **OpenClaw, Hermes:** both are personal assistants, not repo tools, and the kit's core use (scan a repo, gate a push) fits them poorly. ClawHub publishes everything as MIT-0. Hermes plugins are Python. No card without a request from a user of either.

Only Codex was tried; the others were read from their docs, and their formats were not re-verified beyond that.

## 2026-11-17 — Cloudflare skill re-read from a clone; F38–F42 and R18

The 2026-10-11 comparison (local note `docs/compare/cloudflare-security-audit-skill.local.md`) read upstream's documents on the web. On the user's request the repo was cloned and read in full at `c1c8a8c`, including `validate-findings.cjs`, `validate-coverage-ledger.cjs` and their tests, against `main @ af39eac` (v1.21.0, plugin released). Upstream has no commit after 2026-09-14. Nothing was installed or run, and upstream's tests were not executed.

**What did not change:** the first round's conclusion. The two projects share the judgment principles (an evidence chain from entry to sink, disprove by default, a missing second layer is not a finding, a clean pass is not proof) and share no code: upstream has no scanner, hook, installer or CI, only skill text, a JSON schema and two validators. F27, F28 and R14 stand. Still not taken: executing target code in a sandbox, multi-wave agent orchestration as the default, JSON as the write source, the native/kernel domain.

**What the first round did not cover, now cards (slot 8e):**

- **F38** answer-only mode: a skill loaded for a question writes nothing. From upstream's last commit; matters more now that the plugin loads skills by description.
- **F39** severity anchors for judgment findings, capped by the impact the evidence shows.
- **F40** six classes `sec-ai-review` does not name: memory poisoning, context bleed, provenance confusion, approval binding, tool schema vs dispatcher, MCP tool identity.
- **F41** `sec-sast-deep`: every route to a state change compared for an equal guard; a feature-abuse class (export, import, search oracle, enumeration). First slice of R14.
- **F42** the judgment parser accepts any path from the findings table (`lib/evidence.py:196`) and passes it to SARIF (`lib/kit_sarif.py:77`). A code-read finding; first slice of the F19b validator.
- **R18** trial: the kit's `skills/<name>/SKILL.md` layout is what `npx skills add` expects.

**Where the kit is ahead, checked in the clone:** upstream's four workflow files (`SKILL.md`, `RECONNAISSANCE.md`, `HUNTING.md`, `VALIDATION-AND-REPORTING.md`) have no rule that text in the reviewed repo is not an instruction (F35); the companion files were not searched for one. Upstream's tests cover the validators only; it has no measurement of the skill's decisions (F12). Neither point goes into public comparison text without a re-check at the time.

**Open PRs touching the same tables:** #52 (F37) and #53 (F33b) were open when this was written; the priority table and this log will need a manual merge with whichever lands second.
## 2026-11-05 — directory review; `release` branch (F37); R17 deferred

The directory took `af39eac` (main after the PRIVACY.md merge) as a new version and put it back in review: every merge to `main` was a new version, and the credential-word hold (R17) sends each one to a person. The portal fixes the repo and path per submission; only the tracked branch or tag can change, and not during a review. So:
- **F37:** a `release` branch that only `release.sh final` moves, by fast-forward. Created at `af39eac` with ruleset `release-protection` (admin bypass, ff-only). Auto-publish is off. The user switches the tracked branch to `release` once the review ends; until then, PRs wait unmerged.
- **R17** needs a new submission (the path is fixed), so it is deferred.
- **F33b** follows F37 in v1.22.0.
## 2026-11-05 — F33b edit check implemented (unreleased)

After each agent Edit/Write, the plugin's PostToolUse hook runs the repo's vendored `scan.sh edit` on that file: one pinned-semgrep pass, advisory, no record. Status and tests are in the F33 card. With it, the plugin carries a hook for the first time. PRIVACY.md, README en/tr, data-flow, threat model, usage and the comparison row were updated. The comparison row changed from "planned" to "advisory, no fix loop". It goes out in v1.22.0 with F37. Branch `feat/f33b-edit-check` is held unmerged until the directory review ends.

## 2026-11-04 — directory submission: listing icon, plugin folder planned (R17)

The developer portal validated `main @ 7770088`: 7 checks passed, 16 warnings and 16 policy holds, all from the plugin root being the repo root (classification in the R17 card). The user decided to submit as is and leave the holds to the reviewer (A), and to move the plugin into its own folder later (B → R17, P2). The listing icon was the only real gap; the portal takes it once, at the first save, so `.claude-plugin/icon.png` (drawn by `scripts/make_icon.py`, checked by e2e) went to `main` before the submission.

## 2026-11-04 — v1.21.0 released (plugin-ready)

`dev/plugin-readiness` merged to `main` as PR #49 (squash). `v1.21.0-rc.1` was cut on that commit. CI on the PR first failed two e2e tests that assumed the local git default branch and gh location; both were fixed in the PR (`RELEASE_GH`, `clone -b main`).

**Dogfood (`scripts/dogfood.sh`):** OK on clones of TMS (300 s; real findings, no `error`), buzz-hermes-stack (11 s) and a fresh install. Also OK on TMS's kit branch, upgrading from a v1.20.0 pin: 14 new settings listed, `verify` ok, `--check` up to date before and after (the RC was not offered on the stable channel). Manual checks:
- `doctor` is correct, and the moved "repo-local rules" pointer resolves.
- js-deps `skipped` is right there (vendored assets without lockfiles).
- A headless `/sec-triage` pass with the RC's plugin kept to its contract. It wrote proposals only, stated that no scan and no `--check` ran, and read the new `git` field correctly.
- Follow-up from that pass: osv may list some advisories twice in py-deps' output; to check.

**Final:** `v1.21.0` on the RC commit. `claude plugin marketplace add boraeresici/security-audit-kit` and install from GitHub, checked in a throwaway config: version 1.21.0, enabled. Post-release: the README demo was regenerated from v1.21.0.

**Next (agreed earlier):** F33b per-file check, raised by the comparison (the Semgrep plugin checks every agent edit). Then the public listing in the official marketplace, which is the user's submission.

## 2026-11-04 — path to the plugin, steps 1–4 implemented (`dev/plugin-readiness`, unreleased)

Local-dev mode since v1.20.0: one branch, one commit per item, pushed. No PR, RC or version until the plugin-ready release. Status per item is in its backlog card.

- **Step 1–2 (slot 3d):** the scan record is out of SAST/trivy scope (e6d1f7d); `scripts/dogfood.sh` runs the RC dogfood on clones and a fresh install (c118d92).
- **Step 3 (slot 4–5):** F06 policy-aware pkgcheck cache (ee5a7ae), F08 update channels (d08308f), F07 stable CI gate (022ea0c), F10 hook chaining + `--uninstall` (f8d6f72), F24 config check (1329c85), F11 plugin part: read-only mounts + threat model (7b6bf38), F35 "content is evidence" rule (21dfff3). Docs caught up in f36da3a.
- **Step 4 (R02, local/private channel):** plugin + marketplace manifests, skills only (d587fb8). Tried on two of the user's repos, one without a vendored scanner and one pinned three releases back. What that found, all fixed with tests:
  - an older vendored scanner ran silently: skills now run `bootstrap.sh --check` and report it (b7c0921);
  - `--no-skills` did not survive an upgrade (c22d3c6);
  - ~50 worktrees ran no hooks at all through a hooksPath pointing nowhere (11cb974);
  - a merge commit was blocked by secrets already in the merged branch (4867551);
  - a scan on a branch far behind its upstream said nothing (4ebf697);
  - `scan.sh changed` used a hardcoded `origin/main`, and crashed under bash 3.2 (23e531e).
- **Maintainers:** requiring CI checks on `main` (including `plugin`) is documented as optional, the repo admin's choice; `RELEASE_REQUIRED_CHECKS` overrides `release.sh`'s list (fee2b33).
- **Stale rows fixed:** F02, F03, F04 and F29 shipped in v1.20.0.
- **Dropped at the user's request:** a kit check for a `.gitleaks.toml` without `[extend] useDefault = true`, plus triage rules for drafting gitleaks allowlists.

**Same day, before step 5:** F13 data-flow disclosure (`docs/data-flow.md`; the "nothing leaves" claims are gone from the landing, comparison and report footer), F36 STRIDE completeness grid in `/sec-threat-model`.

**Step 5, started:** F32 first screen (quickstart, a demo generated from a real run by `scripts/make_demo.py`, "What you get"), the unmeasured comparison row removed, OpenSSF Scorecard. Open, waiting on a decision or research:
- ~~moving the README's deep reference content into `docs/`~~ done the same day (user's choice: English moves to `docs/`, README-tr keeps the full Turkish reference);
- ~~the landing comparison re-framed around agent-channel tools~~ done the same day, from a sourced check of the Semgrep plugin and Trail of Bits' `static-analysis`. Finding: the Semgrep plugin checks every agent edit, so F33b (per-file check) matters more than its P2 suggested;
- the public plugin listing: after the plugin-ready release reaches `main`.

**Next:** the plugin-ready release through RC → dogfood → final (needs the user's approval for the PR, tags and release).

## 2026-11-03 — dimension registry (F17 slice 1), external tool review, R16

**Implemented, out of order at the user's request:** F17 slice 1, the dimension registry and adapter contract (`scan.sh` `DIM_UNITS`/`SCAN_COMMANDS`, `docs/adapters.md`, two static e2e checks). The question behind it was whether SAK should get a core "engine" so that external security and pentest tools can plug in later. The answer was to define a contract instead of rewriting the code. Dispatch was the scattered part: the `case` table, the "not in 'all'" lists in help and in the closing summary, and the help tags all had to be kept in step by hand. They now read one registry. Behavior is unchanged: the old and new script gave 0 differences over 75 cases, and the offline e2e run gave 243 passed and 0 failed. F17's slot (13) did not move. The remaining slices stay there.

**Reviewed, not taken as dimensions:**
- Agentic pentest tools: Strix (Apache-2.0; LLM-driven exploit validation in a Docker sandbox) and PentAGI (MIT; self-hosted Go/Postgres/React platform with a mounted `docker.sock`).
- 15 classic security tools: network scanners, packet capture, exploit frameworks, commercial web proxies, vulnerability scanner servers, password crackers, Wi-Fi tools, IDS/HIDS, OSINT, social engineering and forensics.

The kit's boundary is unchanged: it scans and judges, it does not attack. None of these tools meets the dimension contract, which requires the tool to be deterministic, run in seconds, need no live target and be safe to gate a hook on.

**Plan changes:**
- **R16** (new, conditional): an optional external dynamic adapter, with nuclei as the reference. It is never in `all` or the hooks, takes an explicit target and uses non-intrusive templates only. This reopens the Round 4 nuclei decision only in this shape.
- **F36 addendum:** detection and monitoring questions under the Repudiation and Tampering rows. This is the useful idea from the IDS/HIDS tools.
- **No change:** weak or committed passwords. The idea came from the password crackers, but the local-rules mechanism (old plan #14) already covers it, and the kit ships no consumer rules.

**Agent access (question recorded):** Agents other than Claude Code (MCP clients) are covered by the existing R15d read-only MCP card. The CLI and its JSON outputs (`summary.json`, `evidence.json`, SARIF) remain the contract any agent with a shell can use. MCP is not a prerequisite for the plugin, and no order changed.

**UI track (user decision): R13 goes from conditional to planned.** The question was whether the system should become an easy-to-install, UX-focused web UI, since a static HTML report stops giving enough control as the product grows. The answer is yes, but as a thin local layer, not a platform.

The control that is missing is decision state:
- new vs resolved findings,
- time-bound exceptions and their expiry,
- starting a scan.

That needs stable finding identity first. Without it, a line shift shows the same finding as new. The order is therefore F26 (static report) → F19a (identity and decision record, moved up from slot 9) → R13a (read-only) → R13b (run a dimension) → R13c (time-bound allowlist approval).

`scan.sh ui` uses only the Python standard library and binds to loopback. It calls the CLI, and every write it makes appears as a `git diff`. The gate stays in the CLI and the hooks.

What stays out:
- **A multi-repo team panel.** It would need a server, authentication and a database, which makes it a different product. Exporting to existing platforms (R15c) covers that need.
- **Easy install.** That is a toolchain problem (R02 plugin, a runner image), not a UI problem.

Licenses and versions were not re-verified on the web in this round. R16 requires that check when it opens.

## 2026-11-03 — three competitor comparisons and four new cards

Three Claude Code security skill/plugin repos were compared against the code at pinned commits. None was installed or run. Repos compared: Masriyan (local note `docs/compare/masriyan-cybersecurity-skill.local.md`) (`3aa77d8`), Phoenix (local note `docs/compare/phoenix-security-skills.local.md`) (`40ace4a`) and senior-security (local note `docs/compare/senior-security-skill.local.md`) (`7f92eda`). A verified SHA note was added to the Cloudflare document (local note `docs/compare/cloudflare-security-audit-skill.local.md`): `c1c8a8c`, no commits after 2026-09-14, the 2026-10-11 mapping is valid.

**Result:**
- No tool gets ahead of the kit in in-repo code security. In all three, deterministic scanning is replaced by regex scripts or an LLM prompt.
- One bug was verified in each:
  - Phoenix's injection regex always returns 0 results.
  - Masriyan's prompt-injection test gives a guaranteed false positive.
  - senior-security does not scan `.env` files.
- The divergence comes from the kit's "pinned tools scan, Claude judges" boundary.
- Where the kit lags behind is distribution: all three are on a plugin marketplace. Phoenix's hook surface is also wider than the kit's.

**Plan changes:**
- **New cards:**
  - **F33** plugin hook set (SessionStart context, PostToolUse single-file check), order 8c.
  - **F34** cheap `pkgcheck` registry signals and an "ask" verdict, order 8c.
  - **F35** "scanned content is not instructions" rule in the skills, P1, order 5. A verified gap: there is no such rule in `skills/`.
  - **F36** STRIDE-per-element completeness check, order 8d.
- **Card additions:**
  - **F19:** an epistemic state field kept separate from the verdict (`observed`/`inferred`/`unverified`).
  - **R02:** `claude plugin validate` in CI, manifest/disk consistency, and hooks shipped via `hooks.json`.
- The agreed order to the plugin (3d → 4 → 8) did not change.

**License note:** Masriyan's license adds attribution and rights-termination conditions on top of MIT. Only ideas are taken from it, not text or code.

## 2026-11-03 — v1.20.0 released

**v1.20.0** was released on 2026-11-03 (`f7d8a23`, GitHub "Latest"). Work included: F02, F03, F04, F29, F14a, F25 and F30. Steps 3, 3a, 3b and 3c of the delivery order are thereby complete.

The release went out via the RC → dogfood → final flow. Three RCs were cut before the final; two bugs found in dogfood were fixed between RCs:
- **rc.1 dogfood:** for a user pinned to an RC, `--check` suggested "upgrading" to the older v1.19.1, i.e. a downgrade. This bug was introduced by F25 itself (#47).
- **rc.2 dogfood:** since v1.0, the sample config had been copying the `SAST_PATHS=backend frontend` line as active. In every repo without these two directories, sast crashed on every scan and blocked the push. Before F02 this looked like a "HARD finding" (#48). After the fix, a real finding in the dogfood repo (`subprocess` + `shell=True`) that had until then been hidden behind the scanner error came to light.

**rc.3 dogfood:** tried on two consumer repos and a fresh install; all clean.
- **Fresh install:** the first `all` took 7.9 s, rc=0.
- **Measurements:** trivy 46 s on the first run, then 2–4 s. When `install.sh` was re-run, it listed the 4 newly added settings by name.
- **Post-release check:** for a user pinned to v1.19.1, `--check` suggests v1.20.0 and shows the upgrade notes with the breaking change first.

**Follow-up (dogfood finding):** Scan outputs committed in old versions (`docs/security/scan-findings/raw-*.log`) are also scanned by semgrep; a timeout warning was seen. The scan output directory should be kept out of SAST scope (`.semgrepignore` or `--exclude`). A small, independent item; it can be slotted in before F06.

**Decision — 2026-11-03, the path to the plugin:** The plugin (R02) is moved forward, but not as the tool for "testing a new release on different projects". Rationale:
- The plugin only carries the skill layer; the scanner core continues to be vendored into each repo.
- v1.20.0's two dogfood bugs were in the install, upgrade and config layer; the plugin would not have caught them.

To test releases on different projects, dogfood is being automated. Work the plugin directly depends on is finished before it is opened to the public.

Agreed order:
1. Take scan outputs out of SAST scope.
2. Dogfood automation: `scripts/dogfood.sh`, plus fresh-install and upgrade-from-old-pin scenarios in e2e.
3. F06 → F08 (+F07) → F10 → F24 and the part of F11 needed for the plugin.
4. R02, first as a local/private marketplace, on the user's own projects.
5. Opening R02 to the public, and F32.

**Way of working:** After v1.20.0, every item goes into the `dev/plugin-readiness` branch as a local commit. No PR, RC or release; the plugin-ready release will go out in one go via the RC → dogfood → final flow. Rationale: release and PR frequency was high.

## 2026-11-02 — F01/F05 released; F29 and F02 implemented

Item 2 of the delivery order is done. **F01** (each run in its own directory, only the lock owner publishes the record) and **F05** (the owner's liveness is checked instead of lock age, only the holder of its own token releases the lock) were released with **v1.19.0** (`ddff75f`). The rc.1 dogfood found a `kit.sarif` rename bug and temporary paths showing in messages; both were fixed in rc.2. This release's dogfood showed that the `scan-findings/` directory, which the README calls "gitignored", was not actually ignored; the fix was released with **v1.19.1** (`295532f`). Both releases were cut from a clean clone via the RC → dogfood → final flow.

**F29** from order 3a went into `main` with PR #38; **F02** from order 3 is on the `feat/f02-status-policy` branch, awaiting merge. Neither has been released yet:
- **F29:** an active `VIRTUAL_ENV` is audited only if it is a real venv inside the repo; for an environment outside the repo, `PY_VENV` is used. The measured pyenv-global case went from a HARD block to INDETERMINATE.
- **F02:** with `summary.json` schema 2, each dimension keeps `status` (six values), `reason` and gate effect separately. Gate behavior did not change. In dogfood, the semgrep exit that used to look like a "HARD finding" turned out to actually be a configuration error (`Invalid scanning root`); it is now recorded as `error`.

**Order change:** F14 (coverage summary, help) and F25 (upgrade guide) were moved behind F03 → F04 as 3b; the release gate F06–F08 comes after them. Rationale: F02 is a breaking change for consumers, its guide should ship with the same release; F14's only dependency was F02. It was noted that the order is built by criticality (P0 = verified bug that breaks trust in the result) and dependency, which is why UX work stayed behind.

**F03** (2026-11-02, `feat/f03-artifact-provenance`): evidence only uses this run's SARIF files that are in the manifest and whose hash matches; provenance is in `summary.json` and evidence. The shared `sarif/` no longer carries previous runs' files; the question left open in F01 is thereby closed.

**F04** (2026-11-02, `fix/f04-honest-report`) completed item 3 of the delivery order.
- **Report header:** writes only what it can vouch for (`clean`, `NOT complete`, `blocked`, `unknown`). A crashed tool is shown not as a finding but as "scan error, not a finding".
- **Date:** scan time and report date are separate.
- **Explicit commands:** `scan.sh evidence`/`report` exit with 1 if they cannot produce their files.
- **Dogfood:** the header that used to say "findings present (exit 1)" now says `blocked (exit 1): sast (scan error, not a finding), py-deps (findings)`.

**F04** is in `main` with PR #42.

**F14a** (2026-11-02, `feat/f14a-closing-summary`): every scan now ends with a one-screen closing summary.
- **Summary contents:** each dimension's status, duration and reason; what to do if Docker or uvx is missing; whether the blocker is a finding or a crashed scanner. There is also a new `scan.sh help` command.
- **Dogfood finding:** the summary revealed that in `pass`/`findings` states an unrelated warning looked like a "reason"; fixed.

**F14a** is in `main` with PR #43.

**F25** (2026-11-02, `feat/f25-upgrade-notes`): an "Upgrade notes" section is now mandatory in every release's CHANGELOG. `bootstrap.sh --check` shows the notes between the pin and the latest release; when re-run, `install.sh` lists new settings by name. While testing against a real repo, a pre-existing bug surfaced: with v1.19.1 released, `--check` was suggesting the older v1.19.1-rc.1 to the user. This was also fixed. 3b is thereby complete.

**F25** is in `main` with PR #44.

**F30** (2026-11-03, `feat/f30-trivy-db-cache`): the trivy DB is now cached between runs. Measured gain: `all` went from 46–58 s to 6.5–9.6 s, container from 39–49 s to ~2 s; findings identical. The PERF review's estimate (~9 s) held. By the user's decision, F30 is included in v1.20.0.

**Next:** v1.20.0. Flow: release-prep PR (including README pins, compare, landing, CHECKSUMS), then RC, dogfood and final. Then the release gate F06–F08. Each will be opened on a separate branch from `origin/main` after the previous one is merged; PRs will not be chained. Status against decisions and acceptance criteria is in the respective cards.

## 2026-11-02 — Performance measurement and positioning (F30–F32, R02 moved forward)

Following the question "would moving to Rust make it faster?", an end-to-end measurement was done on the kit's own repo; each step was run 3 times. `scan.sh all` takes ~40 s warm; ~32 s of that comes from trivy re-downloading the 131 MiB DB on every run because there is no cache. Python post-processing < 0.5 s, bash's own share ~0.3 s. Result: a language change is not on the agenda; the bottleneck was added as **F30** (trivy DB cache) and placed at order 3c. Hook profile, gitleaks over the push range and parallel dimensions became **F31**. Closing summary, Docker warning and block message were added to F14, and per-dimension duration to F20, as acceptance criteria.

A positioning review was done the same day. The repo got 0 stars in 4.5 months; the kit is not on any plugin marketplace. In the same channel there are Semgrep's official Claude Code plugin and Trail of Bits' `static-analysis` plugin. Therefore **R02** (plugin channel) was raised from a P2 candidate to P1 and moved from order 11 to order 8, behind F10. The README first screen, a demo, the unmeasured comparison row ("credit balance is too low") and trust signals became **F32**.

This review provides data for the open question in the "Decisions to evaluate together" section (getting-started UX or monorepo cost?): the measured bottleneck and adoption barriers are on the getting-started UX side. However, it was not counted as a decision.

Four corrections were applied to the plan after the review:
- **F30:** provenance will record the DB's identity (`UpdatedAt`), not its age. Since age changes over time, it would break F03's evidence determinism; age only in `summary.json` and `doctor` output.
- **F14:** split into a/b. The per-dimension `seconds` field was moved from F20 to F14a.
- **F31a:** full history stays the default; push-range scanning is an optional setting.
- **rc=2:** probably stems from the half-done F03 working tree. Not verified; will be re-measured after F03 is merged.

**Current order:** F03 → F04 → F14a + F25 (3b) → F30 (3c) → release gate F06–F08.

## 2026-11-02 — SOC platform comparison, new-vulnerability tracking and agent access (R15 note)

Claims about a commercial AI-assisted SOC platform, made in a conversation with an AI assistant, were checked. The vendor's site only mentions MITRE ATT&CK; the Sigma/YARA/Kestrel etc. libraries the assistant listed are not on it. The assistant had taken the kit for an endpoint auditing tool; the kit is a repo/supply-chain scanner. No new core feature to adopt into the kit came out of it; the web UI decision (F26 → conditional R13) did not change. New-vulnerability notification between scans, alert/agent integration and the division of labor with Dependabot are kept in the conditional note card **R15**; the delivery order did not change.

## 2026-10-21 — py-deps environment selection (F29)

While running the full e2e on the F01 branch, 6 py-deps failures that were also seen on a clean `main` were investigated. The cause was `VIRTUAL_ENV` in the developer shell pointing to the pyenv global interpreter. Because `scan_py_deps()` treats this variable as the project environment when the repo has no `.venv`, the venv-less fixture produced a HARD block instead of INDETERMINATE. The test side (`unset VIRTUAL_ENV`) was fixed on the F01 branch. The product behavior was moved to card **F29**: P1, order 3a, consistent with F02 status naming. The possibility of a false `pass` is an inference from the code path, not measured.

## 2026-10-11 — Cloudflare feature comparison

A Cloudflare comparison (local note `docs/compare/cloudflare-security-audit-skill.local.md`) was done against local `078cf18`. Threat model, evidence chain, signal-driven deep review and JSON/SARIF/HTML already exist; no re-development was opened. The current “independent” triage instruction does not provide a separate validator context; the coverage note is also not a verified coverage ledger.

F11 was extended with execution/artifact boundaries, F12 with uncertainty semantics, F19 with a versioned verdict schema and re-verification of old verdicts. The new **F27** whole-repo coverage record and **F28** independent validation pilot are at order 9a, after F19. F28's F12c quality dependency is kept; the AI track does not block performance work. **R14** expert domain content is a conditional reserve. The decisions R05 generate-only and R09 last did not change.

In this round no code or skill prompt was changed; no new security scan/eval was run. Previous RC/CI results are not counted as re-verified. External `main` contents were read from the web; since the remote commit SHA could not be obtained, the comparison is not a pinned benchmark. Detailed evidence and sources are in the comparison file, acceptance criteria in the unified backlog.

## 2026-09-14 — SkillSpector and UI priority decision

Following the user's review, the [unified backlog](application-backlog-2026-09-08.md) was extended with three cards: **F26** serverless HTML report usability, **R12** SkillSpector pilot/adapter, **R13** conditional local scan UI. Default order: current P0/P1 reliability and coverage work → F26 → R12; R13 is opened only if report usage proves insufficient. F26/R12 were placed in the delivery order as 8a/8b, before the F19/cache expansion; they do not require an AI runner or a persistent verdict store.

The CLI execution core is kept. The current HTML report is not rewritten; search/filter/detail are added. F04 honest report and F03 run provenance are the foundation of the visual expansion. SkillSpector is a separate candidate for pre-install skill security; it does not duplicate the R08 general scanner reserve. First false-positive/miss measurement, then a pinned, reporting-only optional adapter; it is not added by default to `all`/pre-push or the automatic hard gate scope. Source and acceptance criteria are kept in the R12 card.

R13 can be opened on a real UI need even if SkillSpector is not successful; F01–F05 and the F11/F24 boundaries are prerequisites. AI review from the UI depends on R04, verdict writing on F19; they are separate items. Wizard R09 remains the last planned feature; its need is re-evaluated before solving the same onboarding problem twice with the UI.

In the RC check, 234 unit tests and 93 offline e2e assertions passed. RC.1's invalid `actions/setup-python` pins were fixed to v6 in RC.2; post-merge CI ran green and the remote required-check list was matched with the local ruleset. F09 and F23 are complete. In RC.2's real consumer dogfood, the old bootstrap's two-field pin check rejected the install because the CHANGELOG said `Unreleased`. RC.3 prepares the section header as `1.18.0`, prevents the release script from cutting a tag with a mismatched CHANGELOG, and verifies the legacy RC pin in E2E.

## Core decision

We are updating the old order's “cache immediately, then remediation and heavy reachability” flow. First, the faulty scan records and the package-cache policy problem will be fixed. A cache is valuable only once we can prove it stores the correct result. On the other hand, remediation's small scope decision and L1d's keyless preparation do not have to wait for the cache.

F21 from the initial review was also split into two deliveries: **F21a dimension cache → F21b monorepo scope**. The monorepo delivery will not wait for the cache to ship. F12 was split into **definition/measurement infrastructure → backend measurement → product verdict change**. The current historical results are not sufficient to change the 0.7 threshold.

## Existing or closed items — no re-development

| Old reference | State seen locally / evidence | New decision |
|---|---|---|
| T1.1–T1.4; C1; plan #4; Phase A | Evidence threshold, exclusion, reachability, 3-stage review and consistency check exist in `skills/` | Foundation done; calibration/UNCERTAIN gap is F12 |
| T2.1; R1/R2; plan #15 | AI surfaces, threat model, incomplete-fix and availability questions exist | No re-adding; quality measurement in F12 scope |
| T2.2 offline OSV→SQLite | The roadmap already dropped the custom DB sync; `scan_osv` exists | Closed; do not equate OSV's presence with the whole flow being network-free, F13 |
| T2.2 / #8 judgment half | `sec-triage` asks direct/transitive and parent-range questions | Exists; only the compute need is R01 |
| T2.3 KEV/EPSS | Skill and CHANGELOG describe an optional live query | Exists, but do not count the roadmap's initial “offline snapshots, pinned” design as realized; fix in F13 |
| T3.1 / plan #5 a+b+c | `lib/evidence.py`, `lib/kit_sarif.py`, `lib/report_html.py` and schema exist | All three outputs done; correctness F01–F04, coverage F16; JSONL/resume a separate remaining need |
| T3.3 / Incoming sec-audit | Orchestrator exists | Closed |
| Tier S Layer 0/2 + non-crypto + CI pins | bootstrap pin check, CHECKSUMS/verify and pinned workflows exist | Foundation done; release gaps F07/F08, threat model F11 |
| Incoming OSV; A1/A2; plan #1/#2 | `scan_osv`, `scan_guarddog`, `scan_zizmor` exist | Do not count old empty checkboxes as new work |
| L1/C3; L1b/#10; L1c | Harness, matrix config, provider filtering/score grouping exist; 31 dev + 36 holdout = 67 case headers in YAML | Infrastructure done; not a corpus/model quality claim. Calibration and new coverage F12 |
| plan #12 suppression fan-out | Skill mapping table and mandatory re-scan exist | Mechanism done; real trivy/uv.lock verification F16a; alias/verdict lifecycle F19 |
| plan #13 allowlist drift | Exists in `scan_allowlist` and CHANGELOG | Foundation done; exact-id and existing-file limitations F19 |
| plan #14 local rules | Discovery, adding local rules and `rules-test` exist | Done; do not add consumer-specific rules to the kit |
| plan #11 stack-auto field verify | The previous plan closed it with e2e since no suitable real consumer was found | Keep closed; if a suitable consumer appears, add to an RC round, not an independent blocking item |
| R5.1 install-time hook | `pkgcheck`, parser, PreToolUse hook exist | Feature done; cache policy bug F06 |
| R5.2 slice A | Lock code is on main; released in v1.19.0 with the F01/F05 fixes (2026-11-02) | Done; cache slice (slice B) in the F20 → F21a order |
| #9 WSL2 | Docs/platform detection exist; no real WSL2 verification | Partial; remaining is F18, do not open a new platform-docs project |

## Assessment of open roadmap items

| Old item | Value / cost assessment | New counterpart / opening condition |
|---|---|---|
| R5.2 slice B | Reduces repeated scan cost; missing invalidation makes a false clean result persistent | F21a after the F20 measurement; kit/pin/config/rule/allowlist/advisory freshness included in the key; dimensions that cannot be proven stay out of the cache |
| R5.4 affected subtree | Useful in a large monorepo; shared lockfiles and common components can miss scope | F21b; after F21a, if there is a real monorepo bottleneck |
| L1d calibration | High value for giving meaning to the AI layer's current quality claims | F12a keyless definition/rubric/fixture → F12b same-split measurement → F12c product change; earliest independent track |
| #8 compute half | Can give the user an actionable fix; writing a resolver for all ecosystems is expensive | R01 first a K-effort scope decision. If the skill's current read-only commands suffice, do not open new scanner code |
| #7/A3 Python-JS reachability | Go slice exists. The rest brings heavy installation and runs that can take minutes | R03; limited pilot after a consumer showing high triage load + F21a + F16 |
| R5.3 skills-only plugin | Makes trying the judgment layer easier without vendoring; dependencies on the scanner path must be resolved | R02; after F10/F11/F14. First the manifest/permission/root contract, then distribution. Phase B is not a prerequisite |
| T3.2/#6 and B.1 extraction | The roadmap's own measurement refuted the continuous token-saving rationale | R10 deferred; no standalone refactoring without a real maintenance problem or R04 need |
| T3.1 JSONL chain; Phase A SQLite/checkpoint | Reports exist, but a durable event history/resume are different capabilities | Conditional slice tied to the F19 identity/verdict model; do not build JSONL and a DB together without showing the cost of interrupted long runs |
| T3.4 prove-it PoC | Can strengthen review evidence; generation cost and security boundary are higher | R05, need-based after F12/F19; generation only, no automatic execution |
| L2 triage-lite + Phase B | Answers the offline/non-Claude need; tool loop and quality responsibility are a new maintenance burden | R04 one program, two consecutive slices: a measured triage-lite pilot; a full agent loop if needed |
| L3 deep on a strong model | Not a feature delivery but a quality constraint | R04 acceptance criterion. Historical assumptions that a small model is sufficient or a large model insufficient are not used in place of measurement |
| Python tool hash-pin | Provides extra integrity; per-tool dependency/platform locks need maintenance | R06; after F11, first a maintenance-cost decision; do not silently change the runtime model |
| Tier S Layer 3 cosign/Rekor | Answers the need for independent publisher identity | R07; after consumer/adoption demand and F07; alongside, not instead of, the current hash check |
| A4/A5 scorecard/conftest/modelscan | Necessity for the general user not shown | R08 conditional; if there is a concrete static coverage gap, compatible distribution and license verification |
| CLI wizard | Design/mock ready; new runtime value not yet measured | R09; the earlier “last” preference is kept; F14 short help is not a wizard replacing it |
| MCP inputs / declarative manifest / SQLite | Valuable if there is integration or orchestration pain | MCP requires a real data consumer for R04 or F16; manifest/resume are not opened as a separate main item without measurement |

## Not taken into the active order

Although Nuclei was a “maybe” in the early list, it was left out of scope in the later Round 4 DAST decision. It is not reopened without a new request. On 2026-11-03 a new request reopened it, but only as the opt-in external adapter R16, never as a dimension (see the dated section above). R3 fuzzing/differential testing, runtime monitoring, host/DB backup tools, CSPM, autonomous exploits, external agent multiplexers and tools that duplicate existing scanners are not kit work. The need is handled in the consumer project; even a sample fuzz scaffold requires a separate request.

The current ordering is not an external package selection or installation approval. When plugin/provider work is to be implemented, the relevant host contracts and the tools' features/licenses as of that day must be re-verified. What is done now is a value and dependency assessment of the existing local designs.

## Changes relative to the old order

1. The lock slice is no longer “done, move to cache”; F01/F05 correctness fixes first.
2. The F09 test gate moved to the front; F07/F08 became the gate before the next stable release.
3. The remediation scope decision R01 was moved before the heavy cache/reachability work; we do not mix the small decision with the big implementation.
4. Calibration F12a can start without depending on a key. Measurement F12b and product change F12c are separate gates; the 0.7 threshold is kept for now.
5. Plugin R02 is the expansion candidate before heavy reachability R03; not a permanent preference, but items opened by onboarding and triage data.
6. F21a cache and F21b monorepo are delivered separately. JSONL/resume was conditionally tied to F19.
7. Wizard is the last planned feature; local model, full provider runner, new scanner and signing did not become automatic sprint commitments.

## Verification and maintenance

In this round only planning documents were updated; application/prompts were not changed, tests or LLM eval were not re-run. Functions in the current code, CHANGELOG, eval provider grouping/filtering and corpus header counts were compared. The previous review's 93/0 offline test result is not presented as a new run.

Local roadmap/plan files remain gitignored; the persistent shareable source is the unified work list under `docs/reviews/` and this mapping document. As of 2026-11-03, the competitor comparisons in `docs/compare/` are local-only `*.local.md` notes; only `feature-comparison.md` is public. Remote release/issue status was not queried in this round. Old research texts are kept as history; in case of conflict, the current work order prevails.
