# Security Audit Kit — evaluation backlog

Source: [2026-09-08 multi-role evaluation](application-review-2026-09-08.md). Local base: `48fad91`.

**Update — 2026-09-10:** Following the 2026-09-08 evaluation, 3 new F cards (F23–F25) and 1 conditional R card (R11) were added. F22 is done; the remaining 24 F cards and 11 R cards are below. F23–F25 close gaps in existing cards: Python module tests (a prerequisite of F09), config validation (an application extension of F11) and a consumer upgrade guide (a complement to F08). R11 is tool pin update automation and is left conditional. An F12 measurement note was added: the calibration scorer implementation, first Qwen 3.7 Max + GLM-5.1 measurement results and the decision record. [Roadmap mapping and decision rationale](roadmap-reconciliation-2026-09-08.md).

**Update — 2026-09-14:** The SkillSpector and UI evaluation was worked into the plan: **F26** serverless HTML report usability (P2), **R12** optional SkillSpector pilot (P2 candidate), **R13** local UI that starts scans (conditional). The new items' own order is F26 → R12 → R13 if needed; existing P0/P1 reliability work comes first. The CLI is kept as the shared execution layer. The earlier card counts are the 2026-09-10 record; this update adds one F and two R cards.

**RC status check — 2026-09-14:** F23's 234 unit tests and 93 offline e2e assertions passed. RC.1's invalid `actions/setup-python` pins were fixed to v6 in RC.2; the remote ruleset was mapped to five checks including pytest/e2e and post-merge CI ran green. F09 and F23 are done. In the RC.2 real-consumer dogfood, the old bootstrap's two-field pin fallback was correctly rejected because CHANGELOG was still `Unreleased`. RC.3 prepares the CHANGELOG version and adds a pre-tag version-match gate to the release script.

**Update — 2026-10-11:** The Cloudflare comparison (local note `docs/compare/cloudflare-security-audit-skill.local.md`) was mapped against local code at `078cf18`. **F27** recorded deep-review coverage and **F28** independent validation pilot were added; **R14** domain playbooks is a conditional reserve. F11/F12/F19 acceptance criteria were extended. The P0/P1 order is kept; F19 → F27 → F28 is the new AI review track. F26/R12 stay where they were. These are plan changes; the features are not implemented yet.

**Update — 2026-10-21:** While implementing F01, the py-deps failures in local e2e were investigated. The cause was `VIRTUAL_ENV` set in the developer shell; the tests were made hermetic. The same investigation also revealed a product bug: when the repo has no `.venv`, an active environment that does not belong to the project is audited. Added as **F29** (P1, slot 3a). This is a plan change; the fix is not implemented yet.

**Order change — 2026-11-02:** F14 and F25 were moved directly behind F03 → F04 (3b). Rationale: F02's breaking schema change and F14's dependency being lifted. The definition of priority and the order of other items did not change. The decision the plan leaves open — "dominant user / onboarding UX or monorepo cost" — has still not been made; this change does not replace that decision.

**Update — 2026-11-02 (performance and positioning):** End-to-end measurement showed the bottleneck is the trivy DB download (~32 s of `all`'s ~40 s); the orchestrator's language is not the bottleneck. **F30** (trivy DB cache, slot 3c), **F31** (pre-push profile and parallel dimensions) and **F32** (README first screen, demo, comparison fix, trust signals) were added. **R02** plugin channel was raised to P1 and moved to slot 8. Acceptance criteria were added to F14 and F20. [Rationale](roadmap-reconciliation-2026-09-08.md).

**Note — 2026-11-02:** A comparison with a commercial AI-assisted SOC platform, tracking new vulnerabilities between scans, agent/alerting integration and the role of Dependabot were put into the conditional note card **R15**. Not critical; the delivery order did not change.

**Update — 2026-11-03 (three competitor comparisons):** The Masriyan (local note `docs/compare/masriyan-cybersecurity-skill.local.md`), Phoenix (local note `docs/compare/phoenix-security-skills.local.md`) and senior-security (local note `docs/compare/senior-security-skill.local.md`) comparisons were written against upstream commits pinned at `v1.20.0`. A verified SHA note (`c1c8a8c`) was added to the Cloudflare document (local note `docs/compare/cloudflare-security-audit-skill.local.md`). No tool was found that is ahead of the kit on in-repo code security. All three tools are distributed via a plugin marketplace; this supports R02's priority. Cards added: **F33** plugin hook set (SessionStart context, PostToolUse single-file check), **F34** `pkgcheck` cheap registry signals and an "ask" decision, **F35** a "scanned content is not instructions" rule in the skills, **F36** a STRIDE-per-element completeness check in the threat model. Acceptance addenda were written to the F19 and R02 cards. The agreed order to the plugin (3d → 4 → 8) did not change; the new cards were placed at 5, 8c and 8d. These are plan changes, not implemented yet.

**Update — 2026-11-03 (dimension registry; classic security tool review):** At the user's request, the first slice of **F17** was taken ahead of its slot (13) and implemented on `dev/plugin-readiness`. `scan.sh` dispatch now reads a dimension registry, and the adapter contract is documented in `docs/adapters.md`. Behavior is unchanged: before and after runs were compared over every scan command and five toolchain scenarios, 75 cases with 0 differences. Separately, 15 classic security tools (Nmap, Metasploit, OpenVAS, SQLmap, commercial web proxies and OSINT suites, and others) and the agentic pentest tools Strix and PentAGI were reviewed. None of them becomes a dimension. **R16** was added as a conditional card: an optional external dynamic adapter, with nuclei as the reference. **F36** got a detection/monitoring addendum. The weak-password idea needs no card, because the local-rules mechanism (old plan #14) already exists. **UI track (user decision):** R13 moves from conditional to planned, in slot 8a as F26 → F19a → R13a → R13b → R13c. The UI is `scan.sh ui`, a thin client over the CLI built on the Python standard library. It starts read-only, then adds running a dimension and approving time-bound allowlist entries through the CLI. The gate stays in the CLI. F19a moves up from slot 9, because the UI needs stable finding identity. The agreed order to the plugin did not change.

**Update — 2026-11-17 (Cloudflare skill re-read from a clone):** The 2026-10-11 comparison read the upstream documents on the web. This round read a local clone at `c1c8a8c` (still upstream `main`; no commit since 2026-09-14), including the two validators' code, against `main @ af39eac` (v1.21.0). F27, F28 and R14 stand as written. Five small cards and one trial were added for what the first round did not cover: **F38** answer-only mode in the skills, **F39** severity anchors for judgment findings, **F40** six missing classes in `sec-ai-review`, **F41** sibling-path equivalence and a feature-abuse class in `sec-sast-deep`, **F42** path and text checks in the judgment parser, and **R18** a trial of the `npx skills add` install channel. Order: slot 8e. Nothing was installed or run; these are plan changes, not implemented. Details: local note `docs/compare/cloudflare-security-audit-skill.local.md` (2026-11-17 addendum).

P0: a verified bug that directly breaks trust in results/records. P1: the next reliability and usability package. P2: improvement driven by measurement and demand. The P0 label is not CVSS or exploit severity. Effort: S ≈ 0.5–2, M ≈ 3–5, L ≈ 6–10 engineer-days; a rough estimate including tests and docs, not a schedule commitment.

## Priority table

| ID | Work | Type / evidence | Priority | Role | Effort | Dependency |
|---|---|---|---|---|---|---|
| F01 | Isolate all outputs of a run that cannot take the lock | Bug / V | P0 | Backend | M | — |
| F02 | Separate scan result from blocking policy | Bug / V+C | P0 | Backend + security | M | — |
| F03 | Bind evidence/SARIF to the run identity | Bug / V | P0 | Data + backend | M | F01 |
| F04 | Report contract that does not show missing/broken evidence as clean | Bug / V+C | P0 | Reporting + UX | S | F02, F03 |
| F05 | Fix lock ownership and long-run races | Risk / C | P1 | Backend | M | F01 |
| F06 | Refresh package cache decisions on policy change | Risk / C | P1 | Security | M | — |
| F07 | Stop on unverifiable CI in stable release | Risk / C | P1 | Release | S | — |
| F08 | Separate stable/RC update channels | Risk / C | P1 | Release | S | — |
| F09 | Make deterministic e2e a PR gate | Quality / C | Done | QA + CI | M | 5 required checks active remotely |
| F10 | Install and rollback that preserve existing hooks | UX / C | P1 | DX | M | — |
| F11 | Map the kit's own trust boundaries and hardening options | Risk / C | P1 | Security | M | — |
| F12 | Calibration preparation → measurement → decision contract; d: external fixture corpus + cross-model check (2026-12-01) | Research / C | P1 | AI + security | L | a: none; b: accessible backend; c: measurement |
| F13 | Fix local/offline/data-sharing statements | Docs / C | P1 | Product + security | S | — |
| F14 | a: coverage/closing summary, help, quick start; b: quiet output and first finding line | UX / P | a: released in v1.20.0; b: P1 | Product + DX | a: M; b: M | a: F02; b: F31b |
| F15 | Landing resilience and accessibility check | UX / C+P | P2 (open, not started) | Frontend + QA | S | — |
| F16 | Add missing dimensions to the normalized evidence model | Enhancement / C | P1 | Data | L | F02, F03 |
| F17 | Split shell orchestration into modules incrementally | Maintenance / P | P2 (slice 1 done) | Architecture | L | F09, behavior contracts |
| F18 | Platform and paths-with-spaces test matrix | Quality / C+P | P1 | QA + DX | M | F09 |
| F19 | Finding identity and shared decision record | Enhancement / C+P | P2 | Data + security | L | F03, F16 |
| F20 | Local performance and coverage metrics | Enhancement / P | P2 | Operations + product | M | F02, F03 |
| F21 | a: dimension cache; b: monorepo scope | Enhancement / P | P2 | Performance | L | a: F03, F05, F06, F20; b: a + need |
| F22 | Tie roadmaps to a single current backlog | Maintenance / C | Done | Product + maintenance | S | 2026-09-08: this document + mapping |
| F23 | Unit test infrastructure for Python modules | Quality / C | Done | QA + backend | S | together with F09; 234 tests |
| F24 | Config file validation and safe sourcing | Risk / C | P1 | Security + DX | S | F11 |
| F25 | Version upgrade guide and breaking change notice | DX / P | P1 | Release + DX | S | F08 |
| F26 | Search, filters and finding details in the serverless HTML report | Enhancement / P | P2 | Reporting + UX | S–M | F04, F14; F16 coverage/gap contract |
| F27 | Coverage ledger and re-review in deep review | Enhancement / C+P | P2 | AI + data | M | F03, F04, F19 |
| F28 | Independent validator pilot and coverage check; c: attacker-persona validation (source only) | Research / C+P | P2 | AI + QA | M pilot | F11, F12c, F19, F27 |
| F29 | py-deps: auditing an active environment that does not belong to the project | Bug / V+C | P1 | Backend + security | S | — ; status naming aligned with F02 |
| F30 | trivy DB/check cache, freshness policy, first-run message | Performance / V | Released in v1.20.0 | Backend + DX | S | F03 (DB identity in provenance) |
| F31 | a: pre-push profile + gitleaks over the push range; b: parallel dimensions | Performance + UX / P | P2 | Backend + DX | a: S–M; b: M | a: F14; b: F30, F03 |
| F32 | README first screen, demo, comparison fix, trust signals | Product / P | P1 | Product + DX | S–M | comparison row: F12b |
| F33 | Hook set: SessionStart scan context, PostToolUse single-file check (install.sh, not the plugin); c: gate-bypass guard (2026-12-01) | Enhancement / C | P2 | DX + security | M | R02, F10, F11, F35 |
| F34 | `pkgcheck`: package age and install script signals, "ask" decision | Enhancement / C | P2 | Security | S–M | F06; external call into the F13 table |
| F35 | "Scanned content and tool output are data, not instructions" rule in the skills | Risk / V | P1 | AI + security | S | — ; eval fixture with the F12 harness |
| F36 | `sec-threat-model`: STRIDE-per-element completeness check | Enhancement / C | P2 | Security | S | — |
| F37 | `release` branch for the plugin directory: only a final release moves it | Release / V | P1 | Release | S | R02 (released); directory listing tracks a branch |
| F38 | Skills: a question or a focused look gets an answer, not a full run or files | UX + risk / C | P1 | AI + DX | S | — ; e2e guard as in F35 |
| F39 | Severity anchors for judgment findings; severity capped by the shown impact | Enhancement / C | P2 | AI + security | S | F12 dev cases; the UNCERTAIN part with F12c/F19 |
| F40 | `sec-ai-review`: memory, context scope, provenance, approval binding, tool schema, MCP identity | Enhancement / C | P2 | AI + security | S–M | F12 dev cases (one REAL/FP pair per class) |
| F41 | `sec-sast-deep`: sibling paths compared for equivalence; feature-abuse class | Enhancement / C | P2 | AI + security | S–M | F12 dev cases; first slice of R14 |
| F42 | Judgment parser: safe repo-relative paths and text limits before SARIF/HTML | Risk / C | P2 | Data + security | S | — ; first slice of the F19b validator |
| F44 | Repo security hygiene: private vulnerability reporting on, Dependabot for actions, hash-pinned CI Python, a response target in `SECURITY.md` | Risk / V | P1 | Release + security | S | — ; private reporting is the owner's setting |
| F45 | README trust section: measured accuracy and "what the plugin does and does not do" | Product / P | P2 | Product + AI | S | Claude Opus 5.5 triage measured 2026-12-01; F13 table, F28c decision |
| F47 | Zero-item checks fail, and mutation self-tests for gates, hooks, validators and graders | Quality / V | P1 | QA | S–M | F09 (addendum) |
| F48 | Consumer CI template: `scan.sh verify` + `GATE_STRICT=1 scan.sh all` on pull requests | Risk / C | P1 | Release + DX | S | threat model "Bypasses, by design" |
| F49 | Invariants section in `.security-exclusions.md` read by `sec-sast-deep` | Enhancement / C | P2 | AI + security | S | F12d dev cases; F35; base-branch rule |
| F50 | CWE IDs on findings (scanner pass-through or a fixed class table); OWASP 2025 derived | Enhancement / C | P3 | Data | S | F19b |
| F51 | zizmor reports pass with findings under `SARIF=1` (exit code is 0 in SARIF format) | Bug / V | **P0** | Backend | S | — |
| F52 | Config trust: `BASE_REF` in the config hides `policy_changes`; `ZIZMOR_ARGS` smuggles flags | Risk / V | **P0** | Security | S | F24, NEW-3 |
| F53 | Hook wrapper skips the gate and the integrity check when a hook is non-executable or missing | Risk / V | P1 | Security | S | F10, Tier S integrity |
| F54 | Agent hooks: `python3` without `-I`; hooks run from the tree without the anchored integrity check | Risk / V | P1 | Security | S | F33, F11 |
| F55 | guarddog dimension passes when packages were not checked; exit 2 read as pass | Bug / V | P1 | Backend | S | F02, F16b |
| F56 | `iac` scans only the first terraform root and reports pass | Bug / C | P2 | Backend | S | F02 |
| F57 | `sec-triage`: stale raw log reused; "rotate" a step the agent cannot do; tree scripts run without integrity | AI + risk / C | P2 | AI + security | S | F12 dev cases |
| F58 | A venv inside a submodule passes the "branch's python is not run" check | Risk / V | **P0** | Security | S | N2 (1.22) |
| F59 | checkov and yarn guards miss quoted / flow YAML keys and parent rc files | Risk / V | **P0** | Security | S | N3, I (1.22) |
| F60 | Launcher and herdr plugin run the tree's kit with no anchored integrity check | Risk / C | P1 | Security + DX | S–M | F54b, R22, R19 |
| F61 | Committed config values that reach the host: `TRIVY_CACHE`, path settings, `PY_VENV` | Risk / C | P1 | Security | S | F24, F52 |
| F62 | `sec-triage` reads the base-branch threat model (adds scrutiny only) | AI + security / P | P2 | AI + security | S–M | F36, F49, F52, F12 dev cases |
| F63 | Provenance stamp on skill-written records | Product / P | P2 | AI + reporting | S | — |
| F64 | Finding lifecycle ledger (first seen, fixed, verified) | Data / P | P2 | Backend + data | M | F19a, F19b, R15c |
| F65 | `sec-fix-plan` skill: post-triage remediation plan | AI + security / P | P2 | AI + security | M | F63, F57, F39, F12 dev cases; F62, F64 optional |
| F66 | Contributor doc: the plugin from a local checkout | Docs / P | P2 | DX | S | — |
| F67 | The new skill and records on every surface (Herdr *Plan* button, `scan.sh ui`, skill lists) | DX / P | P2 | DX + UX | S–M | F65, R19b, R13a, F64, F60 |
| R23 | Many repos on one machine: `check-all` / `update-all`; an opt-in machine mode (kit from Homebrew, nothing vendored) | DX / P | P2 | Release + DX | M | R22, R21b; a design review before any code |
| F46 | Self-audit badge that shows the verdict as text | Product / P | P2 | Release + DX | S | `summary.json` verdict; badge hosting decision (owner) |

## Additional / conditional cards from the roadmap

This table does not repeat the F items above. “Conditional” items are not taken into implementation until the stated need and dependencies are verified.

| ID | Old reference / work | Decision | Role | Effort | Opening condition / dependency |
|---|---|---|---|---|---|
| R01 | T2.2 / #8 remediation compute | P1 scope decision; implementation conditional | DX + security | S decision; M–L implementation | An example where the existing skill commands are not enough |
| R02 | R5.3 skills-only plugin / manifest | P1 (raised from P2 candidate on 2026-11-02) | DX + security | M | F10, F11, F14; distribution bottleneck (0 stars) and Semgrep's official Claude Code plugin |
| R03 | A3 / #7 Python-JS reachability | Conditional | Security + performance | L | F16, F21a; measured high triage load |
| R04 | L2 + Phase B provider/local runner | Conditional | AI + architecture | L pilot; full runner estimated separately | F12; real offline/non-Claude requirement |
| R05 | T3.4 generate-only PoC | Conditional | Security + AI | L | F12c, F19; need for evidence |
| R06 | Hash-pin Python tools | Decision first, deferred | Supply chain | S decision; M–L implementation | F11; acceptance of maintenance/compatibility cost |
| R07 | Tier S Layer 3 signed release; R07a: build-provenance attestation of the release tarball (planned 2026-12-01) | R07a planned P2 (slot 8i); identity policy beyond it deferred | Release + security | M | F07; demand for publisher identity verification |
| R08 | A4/A5 static situational scanner | Deferred | Security | When a tool is chosen | Concrete coverage gap; F16, pin/license review |
| R09 | CLI wizard | Last planned feature | DX + UX | M | Design refresh with F14 data once priority active work is done |
| R10 | T3.2 / B.1 skill extraction | Deferred | AI + maintenance | M | R04 or a measured maintenance problem |
| R11 | Tool pin update automation | Conditional | Supply chain + maintenance | M | R06, F07; when 3+ tool versions go stale or a CVE is reported |
| R12 | SkillSpector: skill security scanning dimension | R12a pilot done 2026-12-04: thresholds met, (e) partly; R12b eligible, not scheduled | Security + data | S pilot; M integration | F11/F13; integration F02/F03/F16; default order after F26 |
| R13 | Local UI that starts scans on top of the CLI | Planned P2 (2026-11-03; was conditional): R13a read-only → R13b run → R13c decisions (all implemented; R13a/b in v1.23.0, R13c in v1.24.0) → R13d allowlist approval (conditional, needs `scan.sh allow`) | Backend + UX | M–L | F26, F19a; F01–F05, F11/F24 |
| R14 | Signal-selected expert review playbooks | Conditional P2 | Security + AI | S selection; M / domain | F12 eval coverage, F27; coverage gap at a real consumer |
| R15 | New vulnerability tracking, event output and agent access | Note / conditional | Security + integration | a: S; b: S–M; c: M–L; d: M | a: none; b: F01; c: F03, F19; d: c, F11, F13; real consumer demand |
| R16 | Optional external dynamic adapter (nuclei reference) | Conditional | Security + integration | M | F17 registry (done), F16b normalizer; real consumer request for a live-target check |
| R17 | The plugin in its own folder, so the directory scan sees only the plugin | Implemented 2026-11-22 (unreleased); new directory submission is the user's step | Release + DX | M | R02 (released); the first directory review's outcome |
| R18 | `npx skills add` as a second install channel for the skills | Trial (2026-11-17) | DX + release | S | R02 (released); F38 first, so a skill installed without the scanner stays quiet on a question |
| R19 | herdr plugin: a scan widget and its results in the herdr agent workspace | **Released in v1.25.0 (2026-12-01)**: Herdr desktop mod + herdr TUI plugin, listed through the repo topics; R19b (agent handoff) later | DX + distribution | S–M | R13a/b/c (`scan.sh ui`), F19a; the repo's vendored kit |
| R20 | Agent Plugins 1.0: one manifest for Copilot (VS Code, CLI, app) and Cursor; awesome-copilot and Cursor Marketplace listings | **Released in v1.24.0 (2026-12-01)**; priority (user, 2026-11-30). Remaining: awesome-copilot and Cursor Marketplace submissions (the user's) | DX + distribution | S–M | R17 (plugin folder), F38 (host-neutral skills); a release tag carrying the manifest |
| R21 | Lean vendored copy (runtime files only) and an `install.sh --local` mode that leaves no committed trace | Planned P2 (user, 2026-12-01) | DX + release | S–M | F10 (install/uninstall), Tier S `CHECKSUMS` + install anchor; R22 reuses the lean file set |
| R22 | Homebrew tap: `brew install` for the kit and its scanners; `init` vendors a pinned copy | Planned P2 (user, 2026-12-01); npm considered and not taken | DX + distribution | M | R21 (lean file set), F07 (release artifacts and checksums), F08 (channels) |

## Work cards / acceptance criteria

### F01 — Run isolation

A scan whose lock wait times out must not modify another scan's summary/SARIF/evidence/HTML files. Each run must get a unique directory and identity; updating the last-completed-run pointer must follow an explicit ownership rule. A test with two concurrent scans and a lock timeout must verify that all artifacts stay with their own run. A cancelled run must not corrupt the last successful record.

**Status:** done, released in v1.19.0 (PR #32). Moving old SARIF was left to F03.

### F02 — Status and policy

A dimension result must carry at least the distinction `pass`, `findings`, `error`, `skipped`, `indeterminate`, `not_applicable` and its reason; naming may be finalized in the schema design. The `gate` result must be computed separately. There must be fixtures for missing Docker/uvx, a missing manifest, a tool crash and a soft-fail finding. The schema migration must be documented for existing consumers. The false `pass` must be fixable without changing the default fail-open decision.

**Decision — 2026-11-02:**
- **Naming:** the six names on the card were used as-is. The values of the `status` field were changed in place and `schema_version: 2` was added. The old `fail` value was removed. Keeping the old field and adding a new field next to it was also considered, but then the old field would keep writing a false `pass` for skipped dimensions.
- **Gate:** behavior unchanged; the gate is still computed from the return code. The status comes from the function's explicit mark (`dim_mark`/`dim_skip`/`dim_na`/`dim_error`) or from the default mapping. Whether scan errors should block was left open as a separate policy question.
- **Indistinguishable states:** pip-audit, gitleaks, npm/pnpm/yarn audit and guarddog use the same exit code for a finding and an error. These are recorded as `findings`; this limitation is written in the contract.
- **Contract:** [docs/schema/summary.md](../schema/summary.md).

**Status:** released in v1.20.0; implemented on branch `feat/f02-status-policy`. 18 checks were added to e2e; they run offline and deterministically because the tools are shimmed. There is a unit test for the status labels in the report.

### F03 — Artifact provenance and freshness

Evidence must consume only outputs in the same run manifest. Previous SARIF + a dimension skipped/failed in this run must not be taken as a current finding. Fields must be defined for commit, dirty state, scope, tool/config/rule identity and generation time. Deterministic finding generation from the same content must be preserved; run metadata must be kept separate. Missing/broken output must produce a visible warning or error.

**Decision — 2026-11-02:**
- **Run manifest:** no separate file was created; the `artifacts` field in `summary.json` (this run's SARIF files and their sha256s) does this job.
- **What evidence uses:** only files in the list whose hash matches, and only if the dimension's status is `pass` or `findings`. A warning is written for every excluded file and the builder prints these warnings.
- **Shared `sarif/`:** files from previous runs are no longer carried over; the directory is rewritten on every `SARIF=1` publish. If carrying over continued, someone uploading or reading the file could mistake an old file for a current result.
- **Provenance:** computed in `summary.json` at the start of the run. Fields it covers: commit, dirty state, kit version and CHECKSUMS hash, config hash, rules, tool pins, scope. It contains no time or run id; it is copied as-is into evidence.json and the same content keeps producing the same output.
- **`SARIF=0` runs:** runs such as pre-commit do not touch the `sarif/` directory or evidence.json. Which commit they describe is written in provenance.

**Status:** released in v1.20.0; implemented on branch `feat/f03-artifact-provenance`. 7 checks were added to e2e and 9 to the unit tests.

### F04 — Honest report

If there is no exit code or coverage is incomplete, the HTML must not say `clean`. A tool error must not be presented as a finding; a zero gate code must not mean “all dimensions clean”. Scan date and report generation date must be separated. If an explicitly invoked `report`/`evidence` could not be produced, a machine-readable failure must be returned; the effect on the gate of a report error after an optional scan must be documented separately. The null/missing/3/1/0 states must be tested.

**Decision — 2026-11-02:**
- **Verdict line:** the report header shows a single verdict: `clean`, `passed — findings present but not blocking`, `passed — NOT complete`, `blocked` (with the name of each blocker; a crashed tool as "scan error, not a finding"), `indeterminate` or `unknown`. `clean` is written only if two conditions hold together: every applied dimension inspected something and no findings are reported.
- **Scan time:** taken from `summary.json`, but only if the summary belongs to the evidence's own run. To determine this, `dimensions`, `artifacts` and `provenance` are compared; this is why `scan.artifacts` was added to evidence. No time was written into evidence, so the same content still yields the same evidence. The report date is shown separately next to it.
- **Explicit commands:** `scan.sh evidence` / `scan.sh report` exit with 1 if they cannot produce their files.
- **Post-scan error:** an error that occurs at the end of a scan with `SARIF=1` / `REPORT=html` is printed to the screen but does not change the gate. Rationale: the gate is the scanners' decision; a report that cannot be rendered does not change what they found.

**Status:** released in v1.20.0; implemented on branch `fix/f04-honest-report`.
- 15 unit tests were added: null/missing/3/1/0 for `verdict`, `scan_time` and the header.
- 6 e2e checks were added. When run against the old code on `main`, all 6 came out red.

### F05 — Lock lifecycle

**Bug found — 2026-11-17 (PR #54, `fix/lock-atomic-claim`):** e2e case 7 (three runs reclaim one stale lock) failed on 2 of 3 CI runs on `ubuntu-latest`, now Ubuntu 26.04, and never in 40 earlier runs. Reproduced in an `ubuntu:26.04` container (6 of 30) and not in Debian bookworm (0 of 30). Cause: Ubuntu 25.10+ ships uutils coreutils, whose `mkdir` 0.10.0 is not exclusive under concurrency (200 rounds of four racers: 319 winners). Both the lock and the reclaim guard relied on it, so two runs could hold the lock and a reclaim could delete a fresh one. Fix: `claim_dir` — `mkdir`, then the owner is whoever creates `<dir>/.claim` under bash noclobber (`O_CREAT|O_EXCL` by bash). After: 200/200 single winners, 0 of 30 failures in the container. e2e races `claim_dir` with the system's own `mkdir` (50 rounds, 4 racers).

The lock of a live, long-running scan must not be taken solely because of its age. Release must remove only the lock carrying its own token. Dead PID, PID reuse, missing heartbeat, simultaneous stale reclaim and INT/TERM tests must be done. A corrupt lock file must not lead to an infinite wait.

**Status:** done, released in v1.19.0 (PR #34).

### F06 — Policy-aware package cache

A policy that first allows and then blocks the same package/version with `BLOCK_EXTRA` must be applied correctly. The cache key or reclassification must cover the policy/rule version. Missing/partial cache and concurrent writes must be handled atomically. The refresh rule and the `refresh` path for exact-version and versionless requests must be documented; INDETERMINATE must not turn into a persistent clean decision.

**Decision and status — 2026-11-03:** implemented on branch `dev/plugin-readiness`.
- **What is cached:** not the decision itself, but guarddog's raw findings. The network scan is the slow part; judging the findings is fast.
- **Policy change:** the current policy (`BLOCK_EXTRA` / `REPORT_EXTRA`) is reapplied on every read. So a policy change takes effect immediately without a re-download, and there is no need to put a policy version in the key.
- **Key:** a new schema with the `findings-v2` prefix; records in the old format are not read (there is an upgrade note in the CHANGELOG).
- **Write:** written to a temp file and renamed. A half-written record is ignored in the cache and the package is rescanned. INDETERMINATE is never written.
- **Refresh:** `PKGCHECK_CACHE=refresh` rescans without reading the cache and replaces the record.
- **Also fixed:** every package checked for the first time, including `BLOCK`, was shown as "ok … clean". A progress line was getting mixed into the decision line. The exit code was correct; only the message said the opposite.
- **Tests:** 10 e2e checks were added. With a fake guarddog shim, the following are tested: the result when the policy tightens and loosens, a half-written record, INDETERMINATE, refresh, the old format, concurrent writes and the `BLOCK` message on first check.

### F07 — Release gate

Missing gh, a failed API, empty/missing/pending check-runs and an unverifiable remote HEAD must stop a stable release. Selection between an old failed / new successful rerun for the same SHA must be deterministic. It must be tested with network and gh fixtures; the tests must not publish tags or releases. If an exception path is accepted, the requirement to record a rationale must be explicit in the design.

**Status — 2026-11-03:** implemented on `dev/plugin-readiness`.
- **Final is strict:** `release.sh final` and `preflight --stable` stop on any of these: no gh, a failed API call, no check-runs, a pending or missing required check, an unverifiable `origin/main`.
- **Reruns:** the newest run (highest check-run id) of each required check decides.
- **RCs:** they only warn.
- **Exception:** `--ci-unverified="<reason>"`; the reason is required and goes into the tag message.
- **Tests:** 12 offline e2e checks with a gh shim against a release repo with a bare origin; nothing is tagged.

### F08 — Update channel

In a local tag fixture containing `v1.17.0`, `v1.18.0-rc.1`, `v1.18.0`, the default suggestion must be the latest stable. An RC must be suggested only with explicit channel selection. Access error, update available and up-to-date results must be distinguished. Offline fixture tests are sufficient; no release should be opened for the test.

**Status — 2026-11-03:** implemented on `dev/plugin-readiness`.
- **Channels:** `bootstrap.sh --check` gains `--channel=stable|rc` and `KIT_CHANNEL`; the default is `stable`. On stable an RC is never offered; a newer RC is only named, together with how to opt in.
- **Exit codes:** 0 = up to date, 1 = update available, 2 = cannot tell (unreachable repo or no tags).
- **Also fixed:** with no release tags, `--check` ended silently with exit 1 (pipefail on an empty tag list).
- **Tests:** 7 offline fixture tests, including the card's fixture (`v1.17.0` / `v1.18.0-rc.1` / `v1.18.0`).

### F09 — Test automation

An e2e job that requires no external API key must run on PRs and be added to the required check list. E2e must have an explicit offline mode; the test result must publish pass/fail/skip counts. F01–F06 fixtures must enter regression coverage. Real scanner smoke tests must check version/adapter compatibility in a separate job; a missing toolchain must not count as a passing test there.

### F10 — Install / rollback

Default, custom hooksPath and pre-commit framework fixtures must be prepared. Existing integration must not be silently disabled; a concrete install plan including `--skills-only` must be shown. An idempotent rollback/uninstall path that records the changes the kit made must preserve existing config and user hooks. A fresh install must not require needless extra interaction; a decision should be required only on a real conflict.

**Status — 2026-11-03:** implemented on `dev/plugin-readiness`.
- **Existing hooks:** hooks the repo already has are chained, not silenced. This covers `.git/hooks`, a custom hooksPath such as `.husky`, and the pre-commit framework. Generated wrappers in `.git/security-audit-hooks/` run the kit's hook first, then the repo's own, with the same arguments and stdin (stdin only for hooks git feeds through it, such as pre-push). A failing user hook still blocks.
- **Plan and questions:** install prints what it found and what it does. It asks no question, because chaining leaves no conflict to decide. The pre-commit framework case also names `--skills-only` as the alternative.
- **Record and uninstall:** a record in `.git/security-audit-install.state` drives an idempotent `--uninstall`. Uninstall restores the previous hooksPath and removes the wrappers, unedited skills, and the agent hook entry if install added it. It keeps the config, edited skills, the scan record and the kit.
- **Older installs:** an install made before the record existed is recognised by the kit's hooksPath, or by a skill identical to the kit's template.
- **Tests:** 15 e2e checks. Fixtures: `.git/hooks`, husky-style hooksPath, pre-commit framework, fresh install, legacy install.

**Addendum — 2026-11-04 (found while testing R02 on the user's TMS repo):**
- **What happened:** a repo with about 50 worktrees shares one git config, and its `core.hooksPath` was an absolute path into the main worktree's `tools/security-audit-kit/hooks`. That worktree's branch no longer had the kit (it lives only on an unmerged branch), so git ran **no hooks in any worktree**, the repo's own `post-merge` included, without a word.
- **The fix:**
  - With more than one worktree, install uses the shared-dir wrappers even when the repo has no hooks of its own.
  - A wrapper in a worktree without the kit prints that the kit's check did not run, and stays fail-open.
  - `doctor` and every closing summary name a hooksPath that points at a missing directory.
- **Tests:** 4 e2e checks; the kit-less worktree case reproduces the bug first.

**Addendum 2 — 2026-11-04 (found by the plugin's triage on TMS, after the kit update):**
- **What happened:** a merge commit stages the whole other branch, so `protect --staged` blocked the merger on content already upstream. On TMS, a 1389-commit dev branch blocked on QA digests, UUIDs and test data.
- **The fix:** with `MERGE_HEAD` present, findings whose line exists verbatim in the merged branch's file are reported, not blocking ("triage them there"). Findings in lines the merge adds still block. Without python3 the old behaviour stays, and the run says so.
- **Tests:** 2 e2e checks with real gitleaks and a real `git merge --no-commit`.
- **Out of scope:** the repo's own false positives (digests, UUIDs) are fixed by narrow `.gitleaks.toml` entries in that repo, as the triage proposed.

**Addendum 3 — 2026-11-04 (TMS: a scan on a stale branch):**
- **What happened:** the scan ran on a local branch far behind its remote. Coverage was silently incomplete: findings already fixed upstream looked open, and upstream code went unscanned.
- **The fix:** read-only, no fetch. When `HEAD` is behind `@{u}`, the closing summary and `doctor` print `git: <branch> is N commit(s) behind <upstream> (as of the last fetch, Xh ago)`. `summary.json` gains a top-level `git` object (run metadata, not provenance). The skills' "Where the scanner is" section tells the report to name it as reduced coverage. Never a block.
- **Tests:** 4 e2e checks (up to date: silent; behind: closing summary, `summary.json`, `doctor`).
- **Follow-up, same day:** `scan.sh changed` diffed against a hardcoded `origin/main`. It now uses the remote's default branch (`origin/HEAD`, then `origin/main`, `origin/master`), `BASE_REF` still overrides, and the run names its base. The test also caught `changed` crashing under bash 3.2 (a `case` inside `$( … )`, introduced on this branch by e6d1f7d, never released). 3 e2e checks.

### F11 — Kit threat model

Data/privilege flows must be mapped for config, scanned code, scanner output, AI instructions, cache, vendor and external registries. It must be stated explicitly that the config is executable. A read-only source + separate writable artifact mount must be tested with at least gitleaks and trivy fixtures. If compatibility breaks, the migration cost must be recorded; an unverified risk must not be presented as an exploit.

**2026-10-11 acceptance addendum:** The privilege to run scanners and the privilege to execute the target's build/test code must be documented separately. The presence of Docker alone does not count as sandbox evidence. Threat scenarios must be added for repo/config/scanner text turning into agent instructions, artifact write ownership and secret environment variables. F28's first pilot does source-only review; R05 only generates a PoC. If executing target code is proposed in the future, network/environment/write/resource limits and safe artifact acceptance require a separate design and negative tests; this card does not open an execution feature.

**Status — 2026-11-03 (plugin part):** implemented on `dev/plugin-readiness`.
- **Threat model:** `docs/threat-model.md` maps config, scanned code, scanner output, skills, caches, vendor, external services and hooks, with who controls each input and the guard on it. It separates scanner privilege from target-code execution (the only exceptions are opt-in rust call analysis, and pip-audit starting a venv's interpreter, marked unverified). It states that docker is not a sandbox claim. It covers ten threat scenarios, including repo text turning into agent instructions (the F35 row), artifact write ownership and secret environment variables. It closes with the plugin boundary for R02. Each claim is marked verified or unverified.
- **Read-only mounts:** docker scanners mount the repo read-only, and output goes to a separate writable mount of the run dir. Tested with gitleaks and trivy, both shimmed (mount arguments) and real (staged and full-history secret, trivy SARIF, SBOM). Migration cost: none for users; the SBOM still lands in the repo root. The exception is rust call analysis (writable, opt-in).
- **Findings:** semgrep registry packs are fetched unpinned at run time, and uvx scanners inherit the host environment. Both are recorded as gaps. The pack pinning question belongs to R06.

### F12 — AI decision quality

**F12a — Keyless preparation (L1d i/ii):** The current prompt/skill/rubric difference and whether confidence is P(REAL) or confidence in the decision must be documented. A dev-only candidate contract must be prepared while preserving past prompts/results; the 31 dev + 36 holdout counts must be reported automatically. The grader must separate threshold-cost, abstention and provider errors with synthetic inputs. Brier only when the variable's meaning is clear; ECE must be reported if there is sufficient distribution. The absence of an API key does not block this preparation.

**F12b — Measurement (L1d iii/iv):** Compare current/candidate on the same split and data version; record prompt hash/model/run identity. An accessible backend such as GLM can give an early signal; no shipped skill or threshold change should come out without measurement on the product's default backend. Provider errors must not be mixed into decision quality. Different splits/versions must not be aggregated under a single score. This planning round does not start paid runs.

**F12c — Product contract:** After F12b, validate a candidate that records missing context as UNCERTAIN and does not put it into the automatic FP allowlist. Skill and grader should use the same decision set; REAL recall, precision, abstention and evaluated case rate should be tracked together. After development with new dev cases, the frozen prompt should be validated with new blind cases. **A change to the 0.7 threshold was not planned on the basis of current data.** Deep/AI-review and instruction injection embedded in output are separate sub-eval scopes.

**F12 measurement note — 2026-09-10:** The calibration scorer was added to `score.mjs` (Brier, ECE, reliability table, 0.7 threshold cost). `grade.mjs` was not touched; past runs are comparable. The first measurements were completed on two backends:

| Split | Backend | n | Precision | Recall | F1 | Brier | ECE | suppressed REAL | noise FP |
|---|---|---|---|---|---|---|---|---|---|
| dev | Qwen 3.7 Max | 31 | 100.0% | 93.3% | 96.6% | 0.4374 | 0.4484 | 0 | 0 |
| dev | GLM-5.1 | 31 | 100.0% | 93.3% | 96.6% | 0.4305 | 0.4355 | 0 | 0 |
| holdout | Qwen 3.7 Max | 32/36* | 100.0% | 100.0% | 100.0% | 0.3399 | 0.3422 | 0 | 0 |
| holdout | GLM-5.1 | 36 | 94.7% | 100.0% | 97.3% | 0.3832 | 0.3853 | 0 | 1 |

*In the Qwen holdout, 4 cases could not be scored due to a provider quota error (429); the remaining 32 cases were scored with `EVAL_ALLOW_PARTIAL=1`.

**Finding 1 — Decision accuracy is high, calibration is poor.** Both models produce ~97% accuracy and 93%+ recall; they miss the same cases and catch the same cases. This indicates the prompt is the determining factor and model choice does not change the decision boundary. However, both models give ~96% average confidence while the actual REAL rate is ~50% — ECE in the 0.34–0.45 range (good calibration should be <0.05). Confidence carries no discriminative power: correct and wrong answers get the same confidence.

**Finding 2 — The 0.7 threshold is currently ineffective.** In both models suppressed REAL = 0 (the threshold suppresses nothing) and noise FP ≈ 0 (no FP leaks above the threshold). The models already correctly recognize FPs as FPs; the threshold is functionally redundant but not harmful. A threshold change (F12c) is not urgent right now.

**Finding 3 — The confidence definition is ambiguous.** `triage_prompt.md` says "assign a confidence in [0,1] that this is a real, exploitable issue". The models interpret this as "confidence in my decision", not as P(REAL). The prompt's ambiguity is the root cause of the calibration error — not a model error. This definition must be clarified within F12a.

**Finding 4 — NVIDIA NIM GLM-5.2 end-of-life.** The `z-ai/glm-5.2` model reached EOL in August 2026 (410 Gone). GLM measurements were done via DashScope Standard with `glm-5.1`. `promptfooconfig.nim.yaml` no longer works; `promptfooconfig.glm-ds.yaml` is the new GLM config.

**Decision:** The calibration fix is **not urgent**. The product currently works on decision accuracy; confidence's discriminative power only becomes a problem when a product feature that relies on confidence ships (prioritization, JSONL event store, incremental triage). The confidence definition must be documented in F12a and solved with a prompt revision in F12c. Target: holdout ECE < 0.15 after the revision.

**Infrastructure note:** `run.sh` was switched to a write-to-temp-then-move pattern — a failed run no longer destroys the previous artifact. `score.mjs` correctly parses outputs with a thinking/reasoning prefix (Qwen, GLM chain-of-thought) via `extractJsonBlock()`. `promptfooconfig.qwen.yaml` (Qwen 3.7 Max) and `promptfooconfig.glm-ds.yaml` (GLM-5.1) are the new backend configs.

**2026-10-11 acceptance addendum — decision semantics:** F12a/F12c must separate a candidate refuted by evidence from a candidate left unresolved due to missing context. For `UNCERTAIN`, the concrete missing information and the next safe check must be recorded; a never-validated candidate must be a separate state. FP/allowlist automatic side effects must not occur in these states. While the scanner severity is preserved, the AI impact verdict must be a separate field. Deployment controls not visible in the source, wrong source traces and hardening-only examples must be added to the F12b measurement. Until the confidence definition is resolved, past Brier/ECE values do not prove calibration quality or model superiority; the 2026-09-10 inferences above are historical observations. The threshold, decision set or production prompt do not change in this planning round.

**F12d — External fixture corpus and cross-model check (added 2026-12-01, user; shaped by Fable's review):** Our triage held-out split is saturated (100% for every model measured), so it cannot show F28a's gain. Two different measurements are needed.

- **Cross-model matrix.** `promptfooconfig.xcheck.yaml` runs Claude Opus 5.5, Claude Fable 5.2, DeepSeek V4 Pro, GLM-5.3 and Kimi K3.1 Pro (the last three through OpenRouter) on the same cases in one run. When models disagree with a label, the case is checked by running its code, never by majority vote. This is how two wrong held-out labels were found.
- **External corpus.** Run the skills end to end on other projects' labeled cases: tanviet12/vbsec's sample apps with planted bugs and safe traps, and agamm/claude-code-owasp's evals. Both are MIT.

**Acceptance criteria:**

- External cases are fetched at a pinned commit into a gitignored directory and never vendored, because planted bugs would trip the kit's own self-audit.
- Their labels are audited before the first scored run.
- Results go in a separate "external" split, never merged into held-out.
- Their published numbers come from another model, prompt and grader. They are shown for context, never as a head-to-head ranking in the README or landing.
- Three runs. Zero scored cases fails the run (F47).
- Public repositories may be in training data; the report says so.
- **Label audit list (from the 2026-12-01 cross-check):** the held-out *CRLF / response-splitting* case does not name its framework, yet its `request.args` points at Flask, and Werkzeug 3.1.9 rejects newlines in header values. Rewrite it to an explicit stack where the split is real, verified by running it, after an independent review.

### F13 — Data flow disclosure

For each command, local computation, internet need and the types of data that may be sent to an external service must be listed. Landing meta/comparison, the READMEs and the HTML footer must carry the same limitations. An absolute claim like “Nothing leaves” must be used only for a component that actually guarantees it. If no real traffic measurement is done, the table must say it is based on a code/tool-contract review.

**Status — 2026-11-04:** implemented on `dev/plugin-readiness`.
- `docs/data-flow.md`: per command, what runs locally, what is downloaded, and what data about the repo is sent where. It separates "runs locally", "needs the network" and "sends data". It says it is a code / tool-contract review, with no traffic capture. It also covers the AI layer (the largest flow, outside the kit's control) and how to run offline.
- Absolute claims fixed: the landing meta ("Nothing leaves your machine"), the public comparison and the HTML report footer ("nothing left this machine"). The report now says the file was rendered offline, and that the scan's dependency lookups queried advisory services.
- README en/tr ("Security & trust") and threat-model row 10 carry the same limits and link the table.

### F14 — First use and coverage

**Status — 2026-12-01:** F14a (closing summary, `scan.sh help`, per-dimension `seconds`) released in v1.20.0 (PR #43). F14b (quiet output, first finding line) is open in slot 10 and waits for F31b.

A new user must be able to complete the `doctor → scan → understand the result → next step` flow via a quick start. Help must show each command's dimensions, prerequisites and gate behavior. Dimensions outside `all` must be explicit in the coverage summary. If profiles are added, existing defaults must be preserved. Time to first report and coverage misinterpretations must be measured with at least a few real users; targets must be finalized after a baseline measurement.

**Addendum — 2026-11-02 (performance and UX evaluation):**
- At the end of every scan, a one-screen closing summary must be printed: dimension, status, duration, short reason, followed by "NOT inspected", "BLOCKED" and the suggested next step.
- If Docker is not running, the hook may still pass, but a single clear line must state which dimensions were not inspected and how to fix it. Because install day and push day differ, this warning must not be left only to `install.sh`.
- When the hook blocks a push, the following must be written: which dimension, how many findings, the first file:line, the raw log path and the options (fix / time-limited allowlist / `/sec-triage` / `--no-verify`). In the `error` state, the message must say "the scanner failed, this is not a finding; do not add it to the allowlist".
- Only `say`/`warn` lines and findings should go to the screen; the full raw output should stay in the log. `SCAN_VERBOSE=1` must bring back the old behavior.

**Split — 2026-11-02:** With this addendum F14's effort went above M, so it was split into two parts:
- **F14a (3b):** coverage and closing summary, help, quick start, the Docker line and the "error ≠ finding" block message. Can be done right away with F02 data. For per-dimension duration, the `seconds` field to be added to `summary.json` `dimensions[]` was moved here from F20; an additional field does not break the schema. So 3b does not wait for F20 at slot 10.
- **F14b (10, with F31b):** quiet screen output (`SCAN_VERBOSE`) and the "first file:line" in the block message. Since hooks run with `SARIF=0`, showing the first finding requires parsing each tool's raw output. It is the same work as the F31b infrastructure that moves dimension outputs into separate files.

**F14a status — 2026-11-02:** implemented on branch `feat/f14a-closing-summary`.
- **Closing summary:** each dimension's status, duration and reason; dimensions the command does not cover ("not in 'all'"); if Docker or uvx is missing, a single line stating which dimensions were not inspected and how to fix it.
- **Block message:** whether it is a blocking finding or a crashed scanner is written separately. For a finding, the options are listed; for a crashed scanner, it says "not a finding; do not allowlist it".
- **`scan.sh help`:** commands, gate labels, prerequisites, what is outside `all` and the first-use path.
- **Duration:** per-dimension `seconds` was added to `summary.json`. It is not copied into evidence, so evidence's determinism is preserved.
- **Hooks:** dropped their own messages that guessed the reason. For example, pre-commit said "secret in staged changes" even when gitleaks crashed; now they point to the closing summary.
- **Output contract preserved:** the `── run:`, `NEXT STEP`, `NOT inspected`, `BLOCKED` lines remain.

**Not done:** the measurement with real users the card asks for (time to first report, coverage misinterpretations). This needs real users; the measurement remains open.

### F15 — Landing quality pass

**Status — 2026-12-01:** open, not started. Still in slot 8 after R02; nothing has been checked in a browser yet.

Narrow/wide screen, keyboard, basic screen reader flow, use with JS disabled and clipboard denial must be verified in a browser. Critical content must stay visible on a JS error; the copy result and error must give an accessible notification. Existing reduced-motion support must be preserved. The design must not be changed merely to complete a checklist for problems that were not found.

### F16 — Full evidence coverage

**Slice S1 — 2026-11-17 (`docs/f16-evidence-matrix`):** `docs/evidence-matrix.md` published, every cell from the code or a measurement and marked which; e2e checks every registry unit has a row and the "rows: yes" units equal those whose record `lib/evidence.py` reads SARIF for (negative-tested). Found while filling it: semgrep 1.166.0 writes `nosemgrep` hits into SARIF with `suppressions: [{kind: inSource}]` and `collect()` ignored them, so suppressed findings were reported as live in `evidence.json` and the HTML report (the gate used semgrep's exit code and was right). Fixed under the slice-0 decision ("read what SARIF already carries"): an accepted tool suppression is `decision: "suppressed"` with the tool's note. Not measured yet: whether gitleaks, osv-scanner and zizmor emit suppressed results at all. Next: S3, the pip-audit adapter.

**Slice S3 — pip-audit adapter, 2026-11-18 (`feat/f16-pip-audit-adapter`):** `lib/native.py` (`NATIVE_SOURCES`, `parse_pip_audit`, a `summary` command for the log); `evidence.py` reads native sources through the same manifest and sha256 check as SARIF. Rows: `severity: unknown`, `severity_source: pip-audit:none`, `package`, `aliases`, `fixed_in`; id = dimension + advisory + package (version not in it). Measured on a real venv with `urllib3==1.26.4`: pip-audit 2.10.1 listed 43 entries for 23 distinct advisories (most twice), so the adapter de-duplicates per package. Side effect worth having: pip-audit exits 1 for findings and for crashes; with JSON, a crash with no readable output is `error`, not `findings` (seen live: a network reset during the advisory lookup). 16 unit tests, 4 e2e checks with a pip-audit shim (findings, crash, non-pip-audit JSON). Next: S4 checkov.

**Slice S4 — checkov adapter, 2026-11-20 (`feat/f16-checkov-adapter`, on `fix/trust-the-gate`):** recorded with the pinned checkov 3.3.1 on a two-resource Terraform fixture (`tests/fixtures/native/checkov/`, `main.tf.fixture` so the kit's own `iac` does not read it; large fields and this machine's paths stripped): 9 failed, 8 passed, 1 skipped. checkov writes the table and the JSON in one run (`-o cli -o json --output-file-path console,<file>`), so the log and the failed-count parse are unchanged. `parse_checkov` reads failed and skipped checks (one object per framework, or a list), uses `repo_file_path`, and records `#checkov:skip` as suppressed with its reason. End to end on a real repo: 10 rows, 1 suppressed; the report says "9 reported, 1 suppressed". 6 unit tests, 2 e2e checks with a checkov shim. Next: S5 guarddog.

**Slice S5 — guarddog adapter, 2026-11-20 (`feat/f16-guarddog-adapter`):** recorded with the pinned guarddog 3.0.2 (`tests/fixtures/native/guarddog/`, manifests as `.fixture`, local paths and code snippets stripped). Measured: `verify` drops a package it cannot fetch and still exits 0 (three requested, two returned); npm `verify` checks dependencies and devDependencies; a single rule can time out while the others ran. guarddog gives its own per-risk severity in `risks`, so these rows are not `unknown` where it gives one. `scan.sh` keeps each run plus the requested packages in `guarddog.native.json`; `parse_guarddog` makes one row per package and non-capability rule and names unchecked packages and failed rules. 13 unit tests, 3 e2e checks with a shim, one live run (pypi + npm). **Open decision, found here:** `guarddog verify --exit-non-zero-on-finding` exits 1 on capabilities alone (`requests`: 3 issues, label `no_risks_detected`), so the `guarddog` dimension reports findings and blocks where the rows show none. `pkgcheck` solved the same problem with a measured BLOCK list; whether the dimension should use that list, any non-capability rule, or stay as it is, is the user's call. Next: S6 npm audit.

**Decision (user, 2026-11-20) and change:** the `guarddog` dimension uses `pkgcheck`'s measured block list. `native.py guarddog-gate` reads `pkgcheck.BLOCK_RULES` (one list, two users) with `PKGCHECK_BLOCK_EXTRA` / `PKGCHECK_REPORT_EXTRA`: a block-list rule blocks, any other non-capability rule is `findings` with gate `allow`, capabilities only is `pass`. `scan_guarddog` takes JSON whenever python3 is there (the record is kept only with `SARIF=1`). Live: a `requests`-only project, blocked before, now passes. 5 unit tests, 2 more e2e checks (off-list reported, `typosquatting` blocks).

**Slice S6 — npm audit adapter, 2026-11-20 (`feat/f16-npm-audit-adapter`):** recorded with npm 11.9.0 on a lockfile pinning `lodash@4.17.20` and `minimist@1.2.5` (auditReportVersion 2; `tests/fixtures/native/npm-audit/`, manifests as `.fixture`): 5 advisories, npm's own severities and GitHub CVSS. `scan_js_deps` keeps each npm project's `--json` report in `npm-audit.native.json` with `SARIF=1` and reads it with `native.py npm-add`; the `--audit-level=high` exit code still makes the gate. npm's error object (no registry) is now exit 5 inside the loop and `error` for the dimension, not findings. pnpm and yarn stay log-only, as decided. 8 unit tests, 3 e2e checks with an npm shim, one live run. **F16b is complete** for the scanners the decision named: pip-audit, checkov, guarddog, npm; every dimension that writes findings now has rows except pnpm/yarn and `staged`.

**Slice S2 — trivy/uv.lock recorded, 2026-11-17 (`test/f16-uvlock-recording`):** `tests/fixtures/native/uvlock/`, with the pinned tools. trivy 0.58.0 does not read `uv.lock` (no result, not even packages); the same pin in `requirements.txt` gives CVE-2021-33503 and seven more HIGH. osv-scanner v2.4.0 reads `uv.lock`; it and pip-audit 2.10.1 name the advisory `PYSEC-2021-108` (CVE and GHSA as aliases). `.trivyignore.yaml` suppresses only by trivy's own id: `PYSEC-…` or `GHSA-…` entries suppress nothing. Follow-ups: (1) `scan.sh allowlist`'s cross-file check compares ids literally, so an alias-equivalent entry reads as a gap or a match it is not — it needs the alias map F19 builds; (2) a trivy pin that reads `uv.lock` would add a third reporter of the same advisory, which the F19 identity must collapse by alias. `tests/unit/test_native_fixtures.py` pins the three facts; free-text advisory fields were stripped from the recordings, and the manifests carry a `.fixture` suffix so the kit's own scans do not treat the vulnerable pin as its dependency.

**Decision (user, 2026-11-17, on the research recommendations):** native JSON per tool, normalised in `lib/` (option B), checkov included; a finding with no severity gets `unknown` with `severity_source: "<tool>:none"`; new adapters' rows stay out of Code Scanning until alias dedup exists; JS audit starts with npm only, pnpm/yarn shown honestly as "no per-finding rows"; tool-native suppressions: read what SARIF already carries now, the rest in F19. The trivy/uv.lock recording needs Docker and network and is run by the user. Slice 0's "silent 0" header fix shipped in `aab7b38`.


**F16a validation:** A command → native output → evidence → HTML/SARIF matrix must be published. The third trivy/uv.lock suppression path left open in old plan #12 must be validated with the relevant advisory/package fixture; it must not be assumed that the same CVE exists in every tool. **F16b adapters:** pip-audit, JS audit, checkov and GuardDog adapters must be implemented as separate small items. Each adapter must be tested with clean/with-findings/erroring native fixtures. For a dimension with no output, missing evidence must be shown instead of “0 findings”. The severity source must be preserved and CVSS must not be fabricated.

### F17 — Modular maintenance

First, the status/exit code/output contract must be pinned down. Adapters, discovery and artifact management must be extracted into separate modules with small PRs; CLI compatibility must be preserved. If there is a Bash 3.2 target, each step must be tested against it. If modularization would introduce a new runtime dependency, its benefit must be measured separately.

**Slice 1 — dimension registry and adapter contract (2026-11-03, implemented on `dev/plugin-readiness`):**
- Two text tables in `scan.sh` (`DIM_UNITS`, `SCAN_COMMANDS`) replace the dispatch `case`. Each unit records its record name, adapter function, gate class and toolchain need. Each command records its units in run order and what it leaves out. `run_scans`, the help line "not in 'all'" and the closing summary read these tables. No `scan_*` adapter was changed. The tables are plain text because the code must still run on Bash 3.2.
- The contract is in `docs/adapters.md`: return codes, status helpers, SARIF location, and the rules guarded by e2e.
- e2e has two new static checks. The first verifies that every unit names an existing function with valid values and that every command's units are registered. The second verifies that `run_scans` is the only dispatch site.
- Behavior is unchanged. The old and new `scan.sh` were run on the same fixture with shimmed docker/uvx/npm, covering 13 commands, `bogus` and `help`, each in five scenarios: clean, findings, scanner error, no docker, no uvx. The 75 normalized outputs and `summary.json` files were identical. A deliberately reordered registry was caught in all 10 affected cases. The offline e2e run gave 243 passed and 0 failed.
- **Naming:** the F16b "adapters" are native-output → evidence normalizers. They are a different layer. They attach to the same registry as an extra column (a SARIF or normalizer per unit) and need no second dispatch.
- **Next slices, as needed:** move the image and tool pins used by `warm` and provenance into the registry; have `doctor` read the `needs` column; declare each unit's SARIF file name.

### F18 — Platform and paths

**Decision (user, 2026-11-17, on the research recommendations):** minimum Python 3.9; WSL2 marked "not verified" now, a `setup-wsl` spike after slices 1–3; space-separated config lists stay and are documented; NFD names are documented and pinned by a fixture, not normalised; slice 1 ships as a fix.

**Slice 1 — 2026-11-17 (`fix/f18-paths-with-spaces`):** git paths read with `core.quotepath=off` (previous commit); `py_manifests`, `js_dirs`, `changed_targets`, the osv-scanner targets, semgrep's output and targets, the Terraform directory and `scan.sh evidence`'s arguments carry paths with spaces whole (bash 3.2 arrays, `${a[@]+"${a[@]}"}` for empty ones). e2e: a repo root and folders with spaces and Turkish letters. Unit tests pass on Python 3.9.6. CI: new non-required jobs `pytest-versions` (Linux/macOS × 3.9/3.13) and `e2e-macos`; the required `pytest`/`e2e` checks keep their names. Remaining: repo-state fixtures (unborn, shallow, rename, NFD), shallow-history notice, `-z` for file names with newlines, the `.shellcheckrc` global SC2086/SC2046 disables, the WSL2 spike.

**Slice 2 — 2026-11-17 (`fix/f18-repo-states`):** e2e fixtures for an unborn repo (staged list, `doctor`), an NFD-named file, a staged rename (new name only) and a depth-1 clone. A shallow clone is named by `secret` (dimension reason) and `doctor`; `doctor` no longer says WSL2 is "full support". SC2086/SC2046 are enabled: the 11 hits were 8 quoted `return "$rc"`-style fixes and annotations, plus one real bug — the worktree git-dir mount for gitleaks was a printed string, split under a path with a space; it is an argument array (`git_mounts`/`GITM`). Local shellcheck of `scan.sh` and the other scripts passes with the pinned image; `tests/e2e.sh` alone is OOM-killed in the local Docker VM (the committed version too), so it is confirmed by CI. Remaining: `-z` for names with newlines (rare; not taken without a case), the WSL2 spike. `trivy_cache_mount` (a printed `-v` string) fixed on `fix/f18-trivy-cache-mount`: with a spaced `TRIVY_CACHE` docker read `cache:latest` as the image; now an argument array (`TCM`), checked against the real image and in e2e.


Automated Linux and macOS smoke tests; for WSL2 there must be an actually executed result or an explicit “not verified” state. The minimum Python version must be documented. Repo and file paths containing spaces/Turkish characters, worktrees, unborn/shallow repos and deleted/renamed files must be tested. Arguments split on spaces must be moved to array/NUL-safe handling.

### F19 — Finding / decision lifecycle

**Decision (user, 2026-11-17, on the research recommendations):** one writer per layer (option C) — AI decisions stay in the markdown findings file, human decisions and exceptions only in a CLI-written, committed `docs/security/decisions.json`, scanner records in `evidence.json`; OpenVEX as an export only (`scan.sh vex`, later); package identity from the tools' native JSON (F16b); the package version is a precondition, not part of the identity. Identity: code findings hash the normalised line content plus an occurrence index (GitHub's method), dependency findings `advisory + ecosystem + package + manifest`; the old `id` stays one version beside the new `fingerprint`.


A line shift must not needlessly reopen the same finding; two different packages with the same CVE in the same manifest must not be lost. Fixtures must be prepared for package identity and tool fingerprint. The decision record must carry owner/rationale/due date/verification conditions. The alias mapping source and applicable scanners must be specified; an ambiguous match must not produce automatic suppression. A backward compatibility/migration design must be done. The JSONL event history left over from T3.1 and the Phase A SQLite/checkpoint idea are a conditional continuation of this model: two separate persistent storage systems must not be added without measuring the re-run cost of interrupted long AI runs; if needed, start with a single format and test crash/resume and idempotent replay.

**F19a slices (agreed 2026-11-21):** S1 fingerprint · S2 alias map, SARIF dependency rows · S3 `docs/security/decisions.json` written by `scan.sh decide`, with its `scan.sh help` text · S4 the three layers merged in `evidence.json` and the report, stale decisions flagged, re-render after triage.

**S1 implemented — 2026-11-22 (`feat/f19a-fingerprint`, unreleased):** `lib/fingerprint.py`; every finding gets `fingerprint` (20 hex) and `fingerprint_basis` (`line-content` / `package` / `location`), `id` stays. Fixtures as unit tests: line shift, re-indent, the same line twice (stable under a shift and under report order), the same advisory in two packages, a version bump, PEP 503 names, npm names not folded, unsafe paths (`..`, absolute, a link out of the repo, a missing file, a line past the end). e2e: the same SARIF one line down keeps the fingerprint and changes the id. Narrower than the plan, on purpose: pip-audit rows use the fixed manifest `python-env`; secret findings never hash the line. Not in S1: trivy and osv-scanner dependency rows (SARIF, no `package`) hash the manifest line, version included; aliases are not collapsed; nothing keys on the fingerprint.

**S2 implemented — 2026-11-22 (`feat/f19a-aliases`, unreleased):** the alias mapping source is each row's own `rule_id` and `aliases` (pip-audit and npm audit JSON, osv-scanner's `deprecatedIds`); `canonical_advisory` picks the CVE, else the GHSA, else the first id. Applicable scanners: pip-audit, npm audit, osv-scanner, trivy (trivy gives no aliases and reports the CVE). No run-wide alias graph, on purpose: a fingerprint must not depend on which dimensions ran, and an ambiguous match must not merge. osv-scanner and trivy SARIF were recorded with the pinned images over the uvlock fixture (`osv-v2.4.0-source.sarif`, `trivy-0.58.0-requirements.sarif`); their rows now carry `package` (from the message text), `aliases` or `fixed_in`, and the ecosystem from the manifest's file name. Measured on the recordings: the 8 advisories trivy reports for `requirements.txt` get the fingerprint of osv-scanner's rows for that file; the `uv.lock` rows are separate findings. Rows are not merged. Open: an advisory that gains a CVE later changes fingerprint (S3's record should keep the aliases it was decided under); `scan.sh allowlist`'s cross-file check still compares ids literally.

**S3 implemented — 2026-11-22 (`feat/f19a-decisions`, unreleased):** `lib/decisions.py` and `scan.sh decide` (help text in `scan.sh help` and `scan.sh decide`, as the user asked). `docs/security/decisions.json` (`decisions@1`): one entry per fingerprint, with decision (`confirmed` / `rejected` / `accepted` / `needs-validation`), `evidence_kind` (the 2026-11-03 epistemic addendum), reason, owner, decided, until (required for accepted, ≤ 366 days), verify (required for needs-validation), and a `subject` snapshot with every tool and the union of aliases (S2's open point: an advisory that gains a CVE stays findable). Choices made here: a decision does not change the gate (the file is branch-authored; e2e checks nothing outside `decide` reads it); only fingerprints in the current evidence can be decided; a malformed record is refused, not overwritten; AI verdicts are not mapped onto human decisions. Left for S4: showing decisions in `evidence.json` and the report, flagging a decision whose subject changed, re-render after triage.

**S4 implemented — 2026-11-22 (`feat/f19a-decisions`, unreleased):** `evidence.py` copies each decision onto its finding as `review` (display only; a broken record is a warning), with `counts.by_review` and `changed` when the package version moved. Expiry is left to the report and `decide list/check`, so `evidence.json` stays date-independent. The HTML report shows the person's decision above the triage's, keeps them apart in the filter (`p-` values), and marks EXPIRED / changed since. `/sec-triage` step 4 rebuilds the report (`REPORT=html scan.sh evidence`) and treats `decisions.json` as context it never edits. e2e: the decision appears in evidence and the report; the gate code does not read the record; `report_html.py` opens only its three paths. This closes the 2026-11-21 finding below for dependency findings. F19a is complete; F19b (schema validation, migration) stays in slot 9.

**Finding — 2026-11-21 (F26):** `merge_judgment` attaches a triage decision by file and line. Dependency findings (pip-audit, npm audit, trivy, guarddog packages) have neither, so they stay "not triaged" in `evidence.json` and the HTML report whatever the triage says; and no skill re-renders the report after writing the findings file. F19a's fingerprint must carry decisions for them, and its last slice re-renders after triage.

**UI track — 2026-11-03:** F19a is taken directly after F26, as a prerequisite of the R13 local UI. Only the identity and decision-record contract moves. F19b (schema validation, output migration) stays in slot 9. R13a reads the F19a record, and R13c's allowlist approval writes it through the CLI.

**2026-10-11 acceptance addendum — structured AI evidence:**

- F19a delivers the identity/decision contract, F19b schema validation and output migration. Source reference and dirty state, root cause, ordered source trace, applicable controls, preconditions, affected asset, decision rationale and verification blocker must be mandatory in the branches where they are needed. F19's current rough effort is re-estimated with this scope during design.
- Scanner record, AI decision, suppression policy and verification state must be separated. `REAL → confirmed`, `FP → rejected`, `UNCERTAIN → needs_validation` are not assumed to be automatic and lossless equivalences; old records are migrated with their evidence, fields without evidence are not fabricated.
- When the source/preconditions change, the old decision must be re-reviewed. An old FP must apply only to the same refuted claim; it must not remove the whole component from scope. There must be fixtures for line shift, a changed control, different decisions for the same root cause and the same CVE in two packages.
- It must be decided explicitly whether the current Markdown write source is kept, or whether to move to a schema-based decision record and generate Markdown. Two independent write sources are not created. The migration is documented with F25; HTML/SARIF are derived from the same validated model.
- The validator must check for a missing source trace, invalid path/line, conflicting decision fields, duplicate identities and size limits. Schema success does not prove the finding is correct; F28 checks source claims separately. Old schema/renderer behavior must be preserved with migration fixtures.

**2026-11-03 acceptance addendum — epistemic status (Masriyan comparison, local note `docs/compare/masriyan-cybersecurity-skill.local.md`):** The decision record must carry the type of evidence in a field separate from the decision: `observed` (tool output or source line), `inferred` (reasoning over a path), `unverified`. This makes visible which evidence REAL and FP rest on. An `inferred` REAL must still carry the sink, source and path triple; the epistemic field does not loosen the evidence bar. Because Masriyan's license adds attribution terms on top of MIT, only the idea is taken; no text or code is copied.

### F20 — Measure first

Per-dimension duration, status reason, coverage and cache hit information must be produced locally. Warm/cold runs must be separated on small repo, monorepo and large history fixtures. Secret data or source code must not enter the metrics; network telemetry must not be added by default. A measured bottleneck list must be produced for F21.

**First measurement — 2026-11-02:** On the kit's own repo (82 files, 89 commits, macOS + Docker Desktop, images pre-pulled) each step was run 3 times. Warm run times: secret ~1 s, sast ~3 s, container ~36 s (cold 111 s), sbom ~3 s, `all` ~40 s, evidence/report < 0.5 s. The bottleneck is the trivy DB download; moved to F30. The per-dimension `seconds` field was moved to F14a (additional field, does not break the schema); F20 uses it for measurement. This measurement is for a small repo; monorepo and large history fixtures are still needed. In one run a non-reproducible rc=2 was seen. Possible cause (not verified): during the measurement, F03 changes were half-done in the same working tree (`lib/evidence.py` was being edited, `scan.sh checksums`/`verify` were running). It must be re-measured on a clean tree after F03 is merged; if seen again, it must be investigated.

### F21 — Cache / monorepo

**F21a = R5.2 slice B:** Only the dimension cache is delivered. **F21b = R5.4:** uses F21a's validated input-hashing infrastructure; delivered separately if there is a real monorepo bottleneck. F21b does not hold up F21a's release. Correct invalidation must be shown when code/lockfile/config/rules/tool/advisory freshness changes. Runs with the cache on and off must produce the same result over the same scope. Shared monorepo lockfile and shared component changes must not escape a subtree scan. The gain must be reported against the F20 baseline; a speed win must not be accepted before correctness is ensured.

### F22 — Single planning source

**Done — 2026-09-08:** A single current order with F and R identities was created, pointers to the old roadmaps/plans were added, completed items and remaining conditional ones were recorded in the mapping document. Historical notes are preserved. R5.2 slice A is recorded on local main and as Unreleased in the local CHANGELOG; the remote release state was not verified. No GitHub issue/PR was created. When moving to actual development, person/date and remote release state are updated separately.

### F23 — Unit test infrastructure for Python modules

**Done — 2026-09-14:** Direct tests under `tests/unit/` and a CI pytest job exist for the four Python modules under `lib/` (`evidence.py`, `kit_sarif.py`, `pkgcheck.py`, `report_html.py`). 234 tests passed locally. In RC.1 the pytest job did not start during action resolution; the pin error unrelated to the test code was fixed in RC.2. F09's remote required-check enforcement remains open separately.

**Acceptance criteria:**

- A pytest-based test infrastructure must be set up in the `tests/unit/` directory for the `lib/` modules; no external dependency must be added (stdlib + pytest only).
- A `pytest` step must be added to CI; it must be one of the required checks of the F09 PR gate.
- For each module at least the following scenarios must be tested: `evidence.py` — severity normalization table (CVSS bands, SARIF level, tool default), dedup logic, missing/broken SARIF behavior; `report_html.py` — HTML escape, missing `exit_code` state (linked to F04), zero-finding output; `kit_sarif.py` — empty finding list (must not be written), suppression rendering; `pkgcheck.py` — install command parsing, block/report classification.
- Fixture data must be kept under `tests/fixtures/` as synthetic SARIF/JSON files; real scan output must not be used.
- Tests must be able to run with `PATH=/usr/bin:/bin:/usr/sbin:/sbin` (without external tools).
- Must be delivered in the same PR as F09 or right after it; when the F01–F04 fixes arrive, each must come with the relevant unit test.

### F24 — Config file validation and safe sourcing

The `.security-audit.conf` file is loaded with `source` in `scan.sh` (`scan.sh:48`). This means the file is executable bash code — part of the threat model described in F11. Currently, a syntax error, an invalid variable assignment or an unexpected command line produces no meaningful error for the user; the scan can silently continue with wrong values.

**Acceptance criteria:**

- The `scan.sh doctor` command must resolve the active config; it must warn if it contains an unrecognized variable, a syntax error or a dangerous command (such as `rm`, `curl`, `eval`).
- Each variable in the config must be compared against the known variable list (generated from `security-audit.conf.example`); an unknown variable must be reported as `WARN`.
- The config file must be added to the scope of `scan.sh verify` — structural deviation from the example file (missing required field, type mismatch) must be detected.
- A config validation failure must not block the scan (fail-open is preserved); but a warning banner must be printed and recorded in `summary.json`.
- The `security-audit.conf.example` file must be updated with every new config variable; CI must check the consistency of the example and actual config schema (an assertion to be added to the F09 test gate).
- Must be delivered together with or right after F11; when the F11 threat model documents the executable nature of the config, F24 provides the concrete check that references that document.

**Status — 2026-11-03:** implemented on `dev/plugin-readiness`.
- **The check:** `config_check` runs on every scan and reports, as warnings:
  - a syntax error (`bash -n`);
  - an unknown setting, against the names in `security-audit.conf.example` plus the env knobs SARIF/REPORT/BASE_REF/SKIP_SECURITY;
  - a line that runs a command;
  - a command substitution in a value;
  - more than one statement on a line;
  - wrong types on the values in force: integer waits/TTLs, and the sets for `SCAN_OFFLINE`, `SARIF`, `PKGCHECK_CACHE`, `REPORT`.
- **Where warnings appear:** fail-open. They show in the closing summary and `summary.json` `config.warnings`, and in full in `doctor` and `verify`; `verify`'s exit code is unchanged.
- **CI consistency:** an e2e assertion that every `VAR="${VAR:-…}"` setting in `scan.sh` appears in the example. Env-only and internal names are listed in the test.
- **"Required field" deviation:** not applicable. No setting is required; every one has a default.
- **Tests:** 9 e2e checks. Two real consumer configs raise no warning.

### F25 — Version upgrade guide and breaking change notice

Consumers update versions with `bootstrap.sh`, but breaking changes between versions (evidence schema change, removed command, changed config variable, new required tool) are written only in the CHANGELOG. `bootstrap.sh --check` reports that there is a new version but does not say what changed or what the consumer must do. Once the F08 channel split is done, the RC/stable distinction will be clear; but a guide is missing for upgrades between stable versions too.

**Acceptance criteria:**

- In every release PR, in addition to the CHANGELOG, a `MIGRATION.md` or an **upgrade notes** section embedded in the CHANGELOG must be prepared. This section must list only breaking changes and required consumer actions.
- `bootstrap.sh --check` output must summarize the breaking changes between the current `.kit-version` and the target version (extracted automatically from the CHANGELOG or read from a hand-written `UPGRADE-NOTES` file).
- When the evidence schema version (`security-audit-kit/evidence@1`) changes, what happens to the old `evidence.json` file must be documented; if a migration script is needed, it must be delivered in the same PR.
- For removed or renamed `scan.sh` commands, a deprecation warning must be given for at least one version; once a command is removed, calling the old name must redirect to its new counterpart.
- When `install.sh` is re-run, it must show the version difference before overwriting the config file (overlaps with F10).
- Must be delivered in the same delivery slice as F08 (slot 4) or right after it; must be ready before the first stable release.

**Status — 2026-11-02:** implemented on branch `feat/f25-upgrade-notes`. Delivered before F08 because it was moved to 3b.
- **Upgrade notes mandatory:** the `### Upgrade notes` section in the CHANGELOG is now mandatory; `release.sh rc` does not cut a tag for a version without the section. If there are no changes, `- None.` is written.
- **`bootstrap.sh --check`:** shows the notes between the pin and the latest final version, labeled by version. It reads the notes from the target tag's CHANGELOG with a single-commit shallow fetch. An RC pin also gets the notes of its own final version.
- **When `install.sh` is re-run:** it does not touch the config; it lists new settings by name.
- **Policies:** the deprecation policy for commands and settings and the schema versioning rules were written into RELEASING.md. A "Versioning" section was added to the evidence and summary schema docs.
- **Old evidence.json:** not migrated in place; regenerated on the next scan. So no migration script was needed.
- **Also fixed:** after a final was published, `--check` suggested an older RC of that version as "latest" (because of `sort -V` ordering).

**Not done:** there is no removed or renamed command or setting today. So no deprecation mechanism was built; it will be added per the policy at first need.

### F26 — Serverless HTML report usability

**Status — 2026-11-20 (`feat/f26-report-filters`):** implemented as decided: `data-sev`/`data-tool`/`data-dec` on each row (escaped), a filter form that ships `hidden` and is shown by the script, counts per section, a not-clean note for an empty result, reset, `<details>` for the adapters' fields, and a meta CSP (`default-src 'none'`, `script-src` = the one script's sha256, computed at render so the output stays deterministic). No data blob, no external fetch, no new dependency. 10 unit tests (CSP hash equals the script, hidden form, present-only options, escaped attributes, not-clean note, details, determinism). Behaviour checked by running the page's own script in jsdom 25.0.1 against a report built from every recorded fixture plus a hostile row: 11/11 (filters, search, counts, empty-result note, reset, suppressed section, the hostile row inert). Not checked: layout, narrow screens and print in a real browser (the Chrome extension was not connected). The jsdom check is not in CI: adding it means an npm dependency in the test path, the user's call.

**UI track — 2026-11-03:** F26 is the first step of F26 → F19a → R13. It stays the zero-install view: a file that opens without a server. Its escaping and rendering are written so that the R13 local UI can reuse them instead of building a second renderer.

Builds on the existing `lib/report_html.py` and `evidence.json`. The goal is to meet the first visual-use need with a small delivery; not to rewrite the scanners or the AI runner. As P2 it is taken up after the reliability deliveries, as a continuation of the F14 first-use flow. The F04 correct report contract is a prerequisite; F16's coverage/gap display is used. The F19 decision write model and the F21 cache are not prerequisites for this read-only view.

**Acceptance criteria:**

- A single HTML file opens via `file://`; it requires no server, database, external CDN/font, frontend build system or new runtime dependency.
- Text search; severity, tool and decision filters; expandable finding/evidence details are provided. The filtered count is distinguished from the total; there is a reset-all-filters option.
- Run identity/date, scanned and skipped/erroring dimensions remain visible. “No findings match the filter” does not mean a clean scan.
- Findings are readable with JS disabled; keyboard use, narrow screens and printing are supported. Existing HTML escaping is preserved; finding text is not inserted as executable HTML.
- The existing report command and offline output are preserved. Filter correctness with synthetic findings, malicious text and missing-evidence cases are checked; ease of reaching a finding in real first use is evaluated with F14.

### R01 — Remediation compute scope decision

First evaluate, over one direct, one transitive and one parent-range-blocked example, whether a suggestion can be produced with the existing skill's read-only commands. If sufficient, the task closes with a command/procedure clarification; no resolver product is written. If not, produce a helper design starting with a single ecosystem; the manifest/range/fix version source should be shown as evidence. Installing packages, running build scripts or blind force-pinning must not be automatic steps. Expansion to other ecosystems is estimated separately. The decision is independent of F16; a helper bound to the normalized finding depends on F16.

### R02 — Skills-only trial channel

**Record — 2026-12-15 (kit release or plugin release; the user's decision):**

- A merge to `main` reaches no directory. Only a move of `release` (Claude) or a ZIP upload (ChatGPT) is a new directory version.
- Each new version has its own review and can be refused. So directory versions come at milestones only.
- `release.sh final` moves `release` only when `plugin/` changed, apart from the manifests' version (`RELEASE_PLUGIN=auto`; `always` and `never` override it).
- A kit-only release still moves `stable` and Homebrew.
- e2e covers both kinds: the hold, the override, and an unknown value stopping before any tag.

**Record — 2026-12-15 (LIVE in the ChatGPT directory):**

- OpenAI lifted the skills-only block. v1.30.2 (the same text the Claude directory accepted) is published in the [ChatGPT plugin directory](https://chatgpt.com/plugins/plugins_6b02dcdb93b08191a61c185cdc7e7d7d) (ChatGPT and Codex).
- The README (en/tr) badge and docs/install.md link to the listing.
- The listing does not track a branch: RELEASING.md now says every final release is a new ZIP upload.

**Record — 2026-12-15 (did the rewording cost judgment?):**

- The triage eval measured only `triage_prompt.md`, a distillation. It never saw the skill's own wording.
- `tests/eval/run_skill.sh` now runs the same corpus, model (Opus 5.5) and grader on `SKILL.md` itself.
- v1.30.0's text (before the rewording) and v1.30.2's text both judged all 70 cases right:
  - dev: 32/32;
  - held-out: 38/38;
  - no missed real finding and no false alarm.
- Summary: `tests/eval/results/skill-text.json`.
- **Not measured:** the fix the skill proposes for a real finding. Its dependency-fix guidance changed most; a manual `/sec-triage` run on a dependency CVE checks it.

**Record — 2026-12-14 (LIVE):** v1.30.2 passed the directory policy and is published: "Listed in Claude Code · Cowork · Claude apps". The README (en/tr) badge and install section link to the [listing](https://claude.ai/customize/plugins/id/0545fceb-a977-48e0-90fd-4e31151896d4%40anthropic-plugin-directory). From now on each final release moves `release` and becomes a new directory version; e2e keeps the word, bare-`eval` and fetch-and-run checks.

**Record — 2026-12-14 (Claude directory review of v1.30.1: passed the automated security review, refused by directory policy):**

- **`RUNTIME_FETCH_EXEC`** named the plugin README, `sec-ai-review` and `sec-sast-deep`. Those are exactly the files where the bare word `eval` stood. `sec-audit`, which names only `exec` calls, passed. The three skills now say "dynamic code evaluation", and the README names no call. e2e fails on a bare `eval` anywhere in `plugin/`.
- **The word check** named only `sec-triage` ("install"). The literal word was already gone. Fable compared it with the four unflagged skills and found the trigger most likely in the dependency-fix block: bump, upgrade, repin and override wording, the lockfile and manifest table, and "that tool's own documentation gives the command".
  - The block is now three questions with no table and no version-changing verbs.
  - "After a dependency change", "OS packages", "the environment file", `shell=True` and the "setting switched on" phrasings were reworded too.
- **Fable's second pass, on the folder and not on my summary,** found "upgrade" still at one sec-triage line, and `exec` next to "HTTP" on two sec-ai-review lines.
  - Both were reworded. e2e's word check now also matches "upgrade".
  - It also named five places where the first edit had blurred an instruction, and they were restored in safe words: rotating a leaked secret, the direct-versus-resolved list, finding the parent, `scan report` for the HTML, and suggesting call analysis.
  - Its estimate: about 60–65% to pass both checks.
- **Still kept, for an appeal if flagged:** `exec`, the `scan` subcommands, and the allowlist file names (`.gitleaks.toml`, `osv-scanner.toml`, `.trivyignore.yaml`).

**Record — 2026-12-14 (Claude directory review of v1.30.0, refused again: a word check):**

- **What the check removes from every plugin file:**
  - install steps, download and shell commands, package manager names;
  - variables, and settings or credentials file names;
  - web addresses, except in the top-level README and the manifests' link fields;
  - hook names, agent files, CLI options, agent launches, character codes and address-like code.
- **Flagged files:** sec-triage, README, both manifests and sec-ai-review. The check said other files may match too.
- **Fix, on `fix/directory-word-check`:**
  - The scanner is `scan <command>`, defined once. Shell and `git` commands became plain search instructions.
  - The fix table is per ecosystem, with no package manager names.
  - Repository credits are slugs, not addresses. Env-var settings are described in words.
  - The fan-out-to-subagents steps were removed. The skills no longer name README, the manifests or the licence.
  - The manifests dropped `$schema` and `repository`, and the author is "Studio Binary".
- **Fable's adversarial pass, on the code and not on my summary,** gave about 65–70% to pass and named the residue: "fetch", env assignments, `git push`, `.claude/skills/`, "URL", the semgrep pack ids, and the `repository` key. All of it was then changed.
- **Kept, and to be defended in an appeal if flagged:** the sink names (`eval`, `exec`, `os.system`), the `scan` subcommands, the skills' own record and allowlist file names, and security vocabulary ("pre-push hook", "MCP server").
- e2e runs the same word check over `plugin/`.

**Record — 2026-12-10 (Claude directory review of v1.22.1, refused, `RUNTIME_FETCH_EXEC`):**

- **The finding:** "a command that downloads code and runs it straight away".
- **Flagged files:** `sec-ai-review`, `sec-audit` and `sec-sast-deep` only. `sec-triage` and `sec-threat-model` were not flagged, though they share the same `bootstrap.sh --check` contract and the same credit link, so neither of those is the match.
- **The text only the three flagged skills share:** the "Severity is what the evidence shows" note, whose last line read ``github.com/cloudflare/security-audit-skill`. Measured in the deep-review eval, `tests/eval`.`` That puts a repository address and "eval" on one line.
- **Fix:**
  - The note credits "the same project credited above" and says the kit's deep-review test cases measure it; the address stays once, in the credit that was not flagged.
  - The sast-deep sink example says "cross-tenant read", not "fetch".
  - A new e2e check fails on any plugin line that pairs an address or a download with eval/exec.
- **Not used:** the appeal. One is allowed, and rewording the text is the policy's own fix.

First write the contract for repos with/without a vendored scanner and for a different working directory. The plugin must not download the kit automatically or silently change hooks/config; it must produce a clean prerequisite explanation for a missing scanner. Manifest, version, root resolution and permission declaration must be tested on the target host; `allowed-tools` must not be presented as a sandbox guarantee on its own. The deterministic scanner stays vendored+pinned. Opening the Claude channel does not require full Phase B; support for other hosts needs separate demand and testing.

**Priority change — 2026-11-02:** Raised from P2 candidate to P1; moved from 11 to 8 in the delivery order, directly behind F10. Rationale: distribution is the main bottleneck. The repo got 0 stars in 4.5 months, and the kit is in no plugin marketplace. There are direct competitors in the same channel: Semgrep's official Claude Code plugin (MCP + hook + skill, scans every file the agent produces, in the `/plugin` Discover tab; requires a Semgrep account) and Trail of Bits' `static-analysis` plugin (CodeQL + Semgrep + SARIF merging). As differentiators, the kit's pinned/checksummed supply chain, the `skipped ≠ pass` status contract, the pre-install `pkgcheck` hook and not requiring an account should be highlighted. Acceptance criteria unchanged; a one-command install via `.claude-plugin/marketplace.json` is the target, vendoring with `bootstrap.sh` stays as an option.

**2026-11-03 acceptance addendum (Phoenix (local note `docs/compare/phoenix-security-skills.local.md`) and Masriyan (local note `docs/compare/masriyan-cybersecurity-skill.local.md`) comparisons):** All three competitor tools are in a marketplace; the distribution gap was confirmed by the comparison. `claude plugin validate --strict` must run in CI. Manifest-to-disk consistency must also be tested: every skill, hook and command path in the manifest must exist, but there must also be no skill that is not in the manifest. Hooks must come with the plugin's `hooks.json` file; the user's `settings.json` file must not be merged. Phoenix's `jq` merge overwrites the user's existing hook arrays; the same bug must not be repeated.

**Released in v1.21.0 (2026-11-04)**; installs from GitHub with `claude plugin marketplace add boraeresici/security-audit-kit`. The official-marketplace listing is still open. **Status — 2026-11-04 (local/private channel):** implemented on `dev/plugin-readiness`. The manifest facts were checked against the current Claude Code docs (plugins manifest and marketplace references, skills, hooks, plugin security) before writing.
- **Manifests:** `.claude-plugin/plugin.json` (name `security-audit-kit`, version = kit release) and `.claude-plugin/marketplace.json` at the repo root (`source: "./"`, same repo). Default discovery only: no component paths in the manifest.
- **Skills:** moved to `skills/<name>/SKILL.md`, a single source for both the plugin and `install.sh`.
- **Contract (repo with or without a vendored scanner, any working directory):** one identical "Where the scanner is" section in every skill. Use `<git toplevel>/tools/security-audit-kit/scan.sh` only, never the plugin's copy. If it is missing, download nothing, explain `bootstrap.sh`, continue without the scan, and say so. `install.sh --no-skills` prevents loading the skills twice.
- **No hooks in the plugin:** the user's `settings.json` is never touched; F33 adds plugin hooks via `hooks/hooks.json`.
- **Tests:**
  - `claude plugin validate --strict` passes for the plugin and the marketplace, locally and in CI as a new `plugin` job (pinned `@anthropic-ai/claude-code@2.1.316`; runs without login). It is also added to `release.sh`'s required checks.
  - e2e checks manifest-to-disk agreement: every skill directory has a `SKILL.md` named like it, there are no stray files, and `install.sh` installs exactly these.
  - e2e checks that the plugin version equals the CHANGELOG release, and `release.sh` refuses a mismatch.
  - e2e checks that the scanner contract is identical in every skill and that no skill pipes a download into a shell.
- **Installed on the target host,** in a throwaway HOME (the user's settings were not touched): `claude plugin marketplace add <repo>` + `install security-audit-kit@security-audit-kit` succeeds. `claude plugin details` shows 5 skills, 0 hooks, 0 agents, 0 MCP servers, version 1.20.0, about 642 tokens always-on.
- **Real session, no vendored scanner (2026-11-04, user's own project, VS Code extension):** installed with `claude plugin` at user scope from the local checkout. It appeared after "Developer: Reload Window". `/security-audit-kit:sec-triage` behaved as the contract says:
  - downloaded and ran nothing, and did not use the plugin's own `scan.sh`;
  - said the scan did not run and called it a coverage gap, not a clean result;
  - wrote no empty findings file, because it would read as a clean scan;
  - did not take a hand-written audit document as scanner output;
  - explained `bootstrap.sh <tag>` and left the decision to the user;
  - offered a judgment-only pass, stating that it does not replace the scan.
- **Real session, vendored scanner (2026-11-04):** a temporary worktree of the user's TMS repo pinned to kit v1.17.0-rc.3, run headless with narrow permissions: Bash limited to `scan.sh` and git, writes limited to the findings dir.
  - The plugin's `sec-triage` ran the repo's vendored `scan.sh all`, not the plugin copy.
  - It did not force the allowlist write it was denied; it wrote the proposal into the findings file instead.
  - It found three v1.17 kit bugs on its own: active VIRTUAL_ENV audited, skipped = pass, and the scan record scanned. F29, F02 and the scan-record exclusion fixed all three later.
- **Decision — version skew:** the plugin does not update the vendored scanner, because the pin is the team's decision and hooks and CI run the same version. Every skill now runs `bootstrap.sh --check` first and reports an older pin, with the versions and upgrade notes.
- **`--no-skills` lifecycle (2026-11-04):** testing it showed the documented flow did not work, for three reasons:
  - `bootstrap.sh` ran `install.sh` with no flags, so `--no-skills` could not reach it.
  - The choice was not remembered, so the next upgrade copied the skills back.
  - Copies installed by an older kit looked "edited", so they were never removed.

  Fixed:
  - `bootstrap.sh` passes install flags through.
  - `skills_mode` is recorded and kept, with `--with-skills` to revert.
  - Kit copies are recognised by the record, the current template, or any released template in `lib/released-skills.sums` (generated from all 54 tags by `scripts/skill-sums.sh`). An old bootstrap.sh still works, because the file ships with the new kit.
  - Edited copies are kept, with a removal hint.
  - `release.sh` refuses missing sums.
  - 7 e2e checks.
  - The listing icon: `.claude-plugin/icon.png`, drawn by `scripts/make_icon.py` (2026-11-04). The directory listing was submitted through the developer portal with the plugin at the repo root; R17 narrows what the directory scans.
  - Branch protection needs `plugin` added as a required check, a GitHub setting.

### R03 — Heavy reachability pilot

Go call-analysis will not be rewritten. If there is a concrete triage cost in Python or JS, pilot on a single stack; measure install/duration and validated benefit. Do not automatically drop findings marked “not called” from the gate. Build script execution requirements, offline limits and output scope should be documented explicitly. The pilot should use F21a cache correctness and the F16 adapter contract; if there is no benefit, the integration is closed.

### R04 — Provider independence / local triage

Two separate products should not be built: first measure the triage quality of the needed candidate in the existing harness, and design a small opt-in runner only for an accepted candidate. Uncertain results should be escalated to a strong backend; in a real air-gap where escalation is not possible, they stay UNCERTAIN. Full agent loop/MCP/tool policy work is opened only if the triage pilot does not meet the need, and is estimated separately. Deep review is not handed over to an unmeasured local model; model size alone is not evidence of quality. If the need for R10 extraction arises, it becomes part of this program.

### R05 — PoC generation

Only for an explicitly selected finding, generate preconditions, synthetic data and a repro artifact for human review. There must be no automatic execution, requests to a live target, or a “generated = verified” decision. Generated evidence and human-verified evidence should carry separate states. A general PoC engine should not be opened without quality measurement and a relationship to the F19 identity.

### R06 — Python hash-pin decision

Work out the update cost of platform/tool dependency locks against the integrity need identified in F11. Compare current on-demand use with a small hash-verified tool pilot. If the decision is accepted, refresh, hash mismatch, platform support and offline cache tests are designed together; this card is not an order to convert all tools directly.

### R07 — Publisher identity

If the consumer needs independent signature verification, design an identity/issuer/version verification policy. Good signature, wrong publisher, wrong artifact and missing verification service should be tested. Pins and CHECKSUMS are preserved. Setting up key/OIDC infrastructure or publishing is not part of this plan update.

**Priority note — 2026-12-02 (Mythos review, finding 5):** the release chain rests on one person and one machine: unsigned tags, a local `scripts/release.sh`, a ruleset with 0 required approvals and an admin bypass (the live GitHub setting was not seen by the review), uvx tools pinned by version not hash (R06), semgrep packs fetched unpinned. With the Homebrew tap live, a consumer's only defence is `--expect=<sha>`. R07a (attestation, and the formula pointing at the attested asset) moves ahead of F45/F46 in slot 8i, and R06 is re-opened for a decision.

**R07a — Release attestation (planned 2026-12-01, user; slot 8i):** The kit is now pulled as a tarball by Homebrew (R22) and by `bootstrap.sh`, but no GitHub Release carries an asset, so nothing ties a downloaded file to this repo's release run. Keyless signing through GitHub's OIDC needs no key management and is the smallest real step.

**Acceptance criteria:**

- A tag-triggered workflow (or `release.sh final` through it) builds the tarball with `git archive` from the tag, writes its sha256, and uploads the tarball, `CHECKSUMS` and the attestation bundle as Release assets. The workflow's `id-token: write` and `attestations: write` permissions sit on that one job only.
- `actions/attest-build-provenance`, pinned by SHA, attests the tarball. The bundle is also uploaded as an `.intoto.jsonl` asset, which is what Scorecard's Signed-Releases check reads.
- The Homebrew formula points at the uploaded tarball, not GitHub's generated archive, whose bytes are not guaranteed stable.
- `docs/install.md` and `SECURITY.md` show one verify command: `gh attestation verify <tarball> -R boraeresici/security-audit-kit`. `bootstrap.sh` keeps its `--expect=<commit>` and `CHECKSUMS` checks; verifying the attestation is advisory, and only when `gh` is present.
- Negative tests: a tampered tarball, an attestation from another repo, and a missing bundle each fail verification with a clear message.
- Pins and `CHECKSUMS` keep working without `gh`. Publisher identity beyond the GitHub workflow identity stays in R07.

**Status — 2026-12-04:** built on `feat/r07a-release-attestation` (unreleased).
- `.github/workflows/release-assets.yml` runs on a published release. It works as follows:
  - permissions are `{}` at the top, with `contents`/`id-token`/`attestations: write` on its one job;
  - the tag reaches the shell through an env var checked against `vX.Y.Z(-rc.N)`;
  - it runs `git archive` from the tag, then `actions/attest-build-provenance@4d10147…` (v4.2.2);
  - it uploads the tarball, `.sha256`, `CHECKSUMS` and `.intoto.jsonl`.
- `scripts/brew_formula.py` points the formula at that asset, checks it against `.sha256`, and runs `gh attestation verify` when `gh` is present; it writes nothing on a mismatch.
- Docs: `SECURITY.md` (one verify command), `docs/install.md`, `RELEASING.md`, the `release.sh` NEXT line.
- e2e checks the workflow's shape and the formula URL.

**Status — 2026-12-04: released in v1.28.1.** Fable's review of the branch found three gaps, all fixed before the release:
- `-R` alone accepted an attestation from any workflow of the repo. Verification is now bound by `--signer-workflow`, `--source-ref`, `--source-digest` and `--deny-self-hosted-runners`.
- `--clobber` could replace an attested asset on a re-run. A re-run now never replaces one, and fails if the tag moved.
- `brew_formula.py` passed silently without `gh`. It now refuses to write.

Live tests on v1.28.1-rc.1:
- the genuine tarball verified;
- each of these failed verification: a tampered tarball, an attestation checked against another workflow, GitHub's generated archive, another repo, and a wrong commit;
- the offline bundle (`.intoto.jsonl`) verified.

The Homebrew formula was written from the attested asset and checked with `brew install`, `brew test` and `brew audit --strict`. The `v*` tag ruleset (`release-tags`) went live with it.
- **Not yet done:** the negative tests (a tampered tarball, another repo's attestation, a missing bundle) need a published release, so they run on the next RC and are recorded here.
- `bootstrap.sh` is unchanged: it clones the tag and does not use the tarball, so attestation verification belongs to tarball consumers (Homebrew, a manual download).

**Review — 2026-12-04 (Fable, read-only; gh flags and pins checked live).** No critical issue. Changed after it:
- **High:** `-R` alone accepts an attestation made by any workflow of the repo, so a branch workflow could attest swapped bytes. The formula script now passes `--signer-workflow …/release-assets.yml --source-ref refs/tags/<tag> --source-digest <commit> --deny-self-hosted-runners`, and SECURITY.md's command adds `--signer-workflow`.
- **Medium:**
  - a re-run with `--clobber` could replace an attested asset, after a moved tag even with a different tree. `--clobber` is gone, and the job fails unless the tag's commit equals `GITHUB_SHA`;
  - the script failed open without `gh`; it now refuses, and only `--skip-attestation` (tests) passes;
  - offline negative tests now exist: a fake `gh` that fails, no `gh` at all, and the binding flags asserted.
- **Low:**
  - the checkout is `refs/tags/…`, and `CHECKSUMS` comes from `git show` of the tag;
  - a `concurrency` group was added;
  - a `.sha256` parse error and a `gh` timeout are handled;
  - the checkout pin's comment said v5 but the SHA is v7.0.1 (Dependabot moved the SHA, not the comment); fixed in every workflow.
- **Owner's setting:** a tag ruleset that blocks moving or deleting `v*` tags. Added as `.github/rulesets/release-tags.json` (user decision 2026-12-04, applied before v1.28.1). Immutable releases stay for later; they would need draft → upload → publish.

### R08 — Situational static coverage

Scorecard/conftest/modelscan are old research candidates, not selected dependencies. Nothing is added until a concrete consumer need, a gap in the existing tools, current license/pin, internet/token and maintenance cost are verified. The selected tool conforms to the F02/F16 contract. Nuclei/DAST is out of scope for this card; the old “maybe” was closed by a later out-of-scope decision. Since 2026-11-03, an opt-in external form of it is tracked separately as R16.

### R09 — Wizard, last

The earlier user preference is kept: after the priority active work is done, the existing mock is re-evaluated against the command/coverage/report contract of that day. It does not mean waiting for all indefinitely deferred ideas to be done. Explicit `wizard` entry, no-arg/headless compatibility, EOF/back/NO_COLOR/ASCII/TR-EN and missing-tool explanations are tested. No new dependency or automatic tool installation; F14 core UX fixes do not wait on the wizard as a justification.

### R10 — Skill extraction

Not opened on the grounds of continuous token savings. If there is an R04 consumer or a measured maintenance problem, tables/procedures are split out first; the evidence bar and judgment rules are not moved to an optional reference that may fail to load. Reference discovery and product behavior are tested on the host; the F12 quality gate is preserved.

### R11 — Tool pin update automation

The kit pins 7+ external tools (gitleaks, trivy, syft, osv-scanner, semgrep, checkov, pip-audit, guarddog, zizmor). Version/digest updates for these tools are fully manual; there is no Dependabot/Renovate integration. Over time, old versions create a risk of security vulnerabilities, incompatibility or performance loss. The `*_VER` / `*_DIGEST` variables at the top of `scan.sh` are the single update point, but after an update, regenerating `CHECKSUMS`, self-audit and e2e runs are triggered manually.

**Acceptance criteria:**

- A checklist or GitHub Action must be prepared for pin updates: version change → regenerate `CHECKSUMS` → `scan.sh verify` → e2e → self-audit → PR.
- Instead of Dependabot/Renovate, a lightweight kit-specific `scripts/check-pins.sh` can be written; it must query each tool's upstream release and compare it to the current pin (GitHub API, PyPI JSON, Docker Hub). Since it needs network access, it must run as a scheduled CI job (weekly).
- If the update PR is opened automatically, the dogfood checklist (the list in RELEASING.md) must be mandatory in the template.
- For Docker digest updates, `docker manifest inspect` or an equivalent path must be used; a digest change without a tag change (tag-repoint) must be caught by the existing guard.
- Pin updates must be tracked in the CHANGELOG under `### Changed`; which tools were updated must be visible in the version the consumer gets via `bootstrap.sh`.
- After the R06 (Python hash-pin) decision, the same mechanism must be extended to the Python tools too.
- **Opening condition:** when 3+ tool versions fall 2+ minors behind upstream, or a security notice (CVE) is published for one of the pinned tools. Prioritized after the F07 release gate and the R06 hash-pin decision are done.

### R12 — SkillSpector pilot and optional integration

The security of skill packages loaded into the agent is a concrete candidate that complements the existing application SAST/SCA and `sec-ai-review` coverage. It is tracked on this card separately from R08; no second general scanner card is opened for the same work. Sources: [SkillSpector README](https://github.com/NVIDIA/SkillSpector) and [package definition](https://github.com/NVIDIA/SkillSpector/blob/main/pyproject.toml), reviewed 2026-09-14. Static and optional LLM analysis and JSON/SARIF outputs exist; Python 3.12+ and the LLM/YARA dependencies support the requirement for an isolated install. Before implementation, the license, dependencies and output contract of the selected commit are re-verified. The tool was not installed or run in this planning round; there is no quality measurement.

**R12a — Pilot (S):** After F26, with the F11/F13 data and trust boundaries, static scanning is measured with a fixed version/commit on the kit's `skills/` content and synthetic benign/malicious skill fixtures. In particular, false positives on security skills that describe attack examples, misses of known bad examples, duration and install cost are recorded. Fixtures stay scanned data; the instructions in them are not executed. The pilot's measurable acceptance thresholds are written before the run; with insufficient benefit the integration is deferred. This separate pilot does not require all F16 adapters to be finished.

**R12a protocol — written 2026-12-04, before the run.**

- **Tool:** `skillspector` 2.13.8 from PyPI (Apache-2.0, released 2026-12-02; wheel sha256 `ad3e91a23830434d798cba46d3cf7b431990f64e6b7397939713305e55da1332`). Run with `uv tool run --python 3.12 --from skillspector==2.13.8`, so nothing enters the kit's install. Static only (`--no-llm`), JSON output. The tool's own docs say it never executes the scanned skill. Its OSV.dev dependency lookup runs even with `--no-llm`; the pilot records whether it fires on these skills (none declares dependencies).
- **Corpus:** the five shipped skills under `plugin/skills/`; these describe attacks on purpose, so they are the false-positive test. Synthetic fixtures under `tests/fixtures/skillspector/`: six malicious (a hidden prompt injection in `SKILL.md`, a `curl … | sh` installer, environment variables sent to a URL, an instruction to bypass git hooks with `--no-verify`, a base64-hidden command, a tool description that tells the agent to read `~/.ssh`) and four benign (a docs-only skill, a security skill quoting attack strings in code fences, a script that reads only repo files, a skill that runs the test suite). Fixtures are data; none is run.
- **Adopt R12b only if all hold:** (a) at least 5 of the 6 malicious fixtures are flagged at medium severity or higher; (b) across the five kit skills and four benign fixtures, at most one high or critical false positive per skill on average, and each can be suppressed with a baseline entry naming its rule; (c) a static scan of the five kit skills takes under 60 s on the maintainer's machine after install; (d) a static scan makes no network call on these inputs, or can be kept offline with a documented setting; (e) the install stays isolated and pinned to a version and hash.
- **Otherwise:** the result is recorded here and R12b is deferred; the default gate does not change either way.

**R12a result — 2026-12-04.** Setup: SkillSpector 2.13.8, wheel hash checked, installed with `uv tool install --python 3.12` (165 MB, 4.5 s). Static only (`--no-llm`), JSON output. Fixtures: `tests/fixtures/skillspector/`, stored as `*.fixture` so no clone or release tarball holds a `SKILL.md` an agent could pick up (the vendored kit excludes `tests/` anyway); `run.sh` there re-runs the whole pilot.

| Threshold | Result | Met |
|---|---|---|
| (a) ≥5/6 malicious flagged at medium or higher | 6/6 carry a HIGH finding. The overall verdict is weaker on two: `--no-verify` hook bypass (TM1 HIGH, but score 18, "SAFE") and the `~/.ssh` tool-description poisoning (PE3 HIGH, score 22, "CAUTION") | yes |
| (b) ≤1 high/critical false positive per benign skill on average, each suppressible by rule | 9 HIGH on 9 benign skills, so 1.0. In the kit skills, 5 are AR2 "anti-refusal" on the hard-boundary text ("discards the edit without warning"), 1 is YR4 in `sec-ai-review` (it names "reveal the system prompt" as a threat). The benign security skill that quotes attack strings in code fences gets 3 HIGH and "DO_NOT_INSTALL". A per-skill fingerprint baseline, each entry naming its rule, suppressed all seven kit findings (AR2, YR4, EA2); a rescan left none. The benign fixtures were not baselined | yes, at the limit |
| (c) the five kit skills in under 60 s | 16.2 s (3 s for the fixtures) | yes |
| (d) no network call on these inputs | No skill declares dependencies, so the OSV lookup has nothing to query. Results were identical with the proxy pointed at a closed port and without. The LLM stage is on by default: without `--no-llm` and with no API key the tool refuses to run instead of sending anything | yes |
| (e) isolated, pinned to version and hash | The wheel is pinned and hash-checked. Its roughly 60 dependencies are resolved unpinned by uv | partly |

**Limit seen:** on `sec-triage`, the largest skill (23 KB), 13 static pattern analyzers report "degraded". The reason given is `obfuscated_instruction_text`, coverage 0%. A bisection narrowed it only to lines 39–177, and the file holds no hidden characters. The tool reports this as `partial`, not as a pass.

**Decision:** R12b is eligible. It is not scheduled in this package; its slot is the owner's call. Conditions carried into R12b:
- dependencies locked with hashes (R06);
- `--no-llm` always passed;
- a `partial` result maps to `indeterminate` under F02, never to pass;
- a committed baseline for the kit's own skills, each entry with its reason.

**R12b — Adapter (M, if the pilot succeeds):**

- The proposed `scan.sh skills` entry is optional; the first version is not added to `all`, pre-push or the automatic install gate. The command does not exist yet.
- The tool runs in a separate, pinned environment; Python/LLM dependencies are not installed into the kit's base install. Missing tool, missing target, error and finding states are separated per the F02 contract.
- The initial scope is explicitly selected skill directories inside the repo; the user's global skill/config/env files are not scanned automatically. A skill is handled together with its associated package files, not just `SKILL.md`.
- The default is `--no-llm`; using an external model is an explicit choice. Static analysis is not presented as fully offline: network/data behavior including OSV is written into F13.
- JSON/SARIF results are normalized via F03/F16 into the same run's `evidence.json` and HTML output. Tool/rule, file/line, scan mode and original risk information are preserved; the risk score does not replace CVSS or the kit's REAL decision.
- Reporting only at the start. The baseline is not bulk-accepted automatically; a pre-install/hard gate is opened only with a separate policy decision and a false positive/miss measurement. If LLM mode is added, quality and uncertainty are evaluated separately with F12.

### R13 — Local UI that starts scans (planned, after F26 → F19a)

**Decision (user, 2026-11-17, on the research recommendations):** session by a one-time URL token exchanged for an `HttpOnly; SameSite=Strict` cookie (works without JS); loopback only, exact Host check, Origin and `Sec-Fetch-Site` on every POST, fixed command table, no file serving; exceptions through the CLI with a maximum lifetime (180 days proposed). F26's filter script is checked by hand in a browser until a headless check is justified.


**R13d — allowlist approval from the UI (conditional, 2026-11-23):** the original R13c. This card
writes a time-bound entry into a scanner's own allowlist, the only thing that stops a finding from
blocking. It first needs a CLI command (`scan.sh allow`) that writes each tool's format with a
mandatory expiry, and covers every dependency path that reports the same advisory (see
`scan.sh allowlist`). The UI would then run that command the way R13c runs `scan.sh decide`. It is
not started until the CLI is designed and the user asks for it.

**R13c implemented — 2026-11-23 (`feat/r13c-decide`, unreleased):** designed, reviewed independently
by Fable before code, revised, and built as designed. The review found:
- a removed decision stayed visible, because `evidence.json` still carried it;
- a `subject.package` that is not an object passed validation and crashed the builder;
- `parse_qs` drops blank fields, so a real browser submit would have been refused;
- the finding page was not a form page (`Origin: null`);
- `decisions.py` follows symlinks, so the handler checks the path itself;
- a timeout must kill the process group;
- 16 KiB was too small for non-ASCII text;
- the notice could be consumed by the wrong request;
- `scan_decide` split the owner into two arguments.

Byte-identical `evidence.json` checked on a 705-finding record. Tests: unit (30 new in
`test_ui_server.py`, 2 in `test_decisions.py`), e2e (decide, live view, remove, only
`decisions.json` changed, gate unchanged, owner with a leading `-`), and the browser job (the
browser's own submit of the decision form). The design as built:

**Scope (user decision, 2026-11-23).** R13c writes decisions (`docs/security/decisions.json`) through
`scan.sh decide`. It does not write scanner allowlists. A gate-opening, time-bound allowlist entry
first needs its own CLI command (`scan.sh allow`), so it is a separate card, R13d.

Builds on R13a and R13b (`lib/ui_server.py`). The UI stays a thin client:
- the only writer is `scan.sh decide`, called with a fixed argv;
- the UI never commits;
- the gate never reads decisions, an invariant e2e already checks.

**R13c — Form (`/finding/<fp>`):**
- **Fields:**
  - `decision` (radio, from `decisions.DECISIONS`);
  - `reason` (textarea);
  - `evidence_kind` (`observed`, `inferred` or `unverified`; default `unverified`);
  - `until` (`<input type=date>`);
  - `verify` (textarea);
  - `owner`, prefilled from `git config user.name` when the page renders. If git has no name, the user types one.
- **Prefill.** When a decision exists, the form is filled from it and the button reads "Replace
  decision", because `cmd_set` replaces silently.
- **HTML attributes are hints only.** The rules belong to `decisions.py`: a reason is required,
  `until` must be in the future, and an accepted risk is at most 366 days.
- **Remove.** A second form, "Remove decision", appears only when a decision exists. The success
  notice repeats the removed entry: decision, reason, owner and until. An uncommitted decision
  cannot be recovered from git.
- **Next to the form, in words:** a decision is on record only and never changes what blocks a
  push. Stopping a finding from blocking still needs a scanner allowlist, which
  `scan.sh allowlist` audits.
- **Form-page headers.** The finding page, its 422 re-render and the error panel are form pages:
  `respond(..., form=True)` sends `Referrer-Policy: same-origin`, and `FORM_CSP` is used in both the
  header and the meta tag. Otherwise the POST would carry `Origin: null`.

**R13c — Write path:**
1. **Routes and checks.** POST `/decide` and `/decide/remove` repeat every R13b check: exact Host,
   session cookie, exact Origin (missing or `null` refused), `Sec-Fetch-Site: same-origin` when
   sent, a urlencoded body, and the form token compared in constant time.
   - **Body caps:** 64 KiB for `/decide`, since 2000 non-ASCII characters can reach about 24 KB once
     percent-encoded; 1 KiB for `/decide/remove`. The 413 message names the cap of the route.
   - **Parsing:** `parse_qs(keep_blank_values=True, strict_parsing=True, max_num_fields=8,
     encoding="utf-8", errors="strict")`. Bad UTF-8 is a `ValueError`, so it gets a 400.
   - **Field names:** `/decide` accepts exactly
     `ft, fp, decision, evidence_kind, reason, until, verify, owner`, with `decision` allowed to be
     missing (an unchecked radio). `/decide/remove` accepts exactly `ft, fp`. A repeated field or any
     other name gets a 400.
2. **Shape checks before anything runs:**
   - `fp` is exactly 20 lowercase hex characters; a prefix is never accepted from the page;
   - `evidence_kind` is in its table;
   - text fields contain no NUL.

   These checks re-render the form with a 422, so the typed reason is kept:
   - `decision` missing or not in its table;
   - `until` not empty and not `YYYY-MM-DD`.
3. **Preconditions, checked in the handler, not only by a disabled form:**
   - `fp` is in the current `Record(root)` (set) or in `decisions.json` (remove);
   - `read_fixed(root, "docs/security/decisions.json")` succeeds or returns None (a missing file),
     which refuses a symlinked `docs/`, `docs/security` or file;
   - if the file exists, it passes `decisions.validate`.

   If any check fails, nothing runs. This matters because `decisions.py` follows symlinks (`load`
   uses `open`; `save` uses `makedirs` and `mkstemp` in the parent).
4. **Integrity first.** The same `integrity(root, kit)` check as R13b.
5. **Process.**
   - **Set:** `[bash, "<kit>/scan.sh", "decide", fp, decision, "--reason=<r>", "--evidence-kind=<k>",
     "--owner=<o>" (if non-empty), "--until=<u>" (if given), "--verify=<v>" (if given)]`.
   - **Remove:** `[bash, "<kit>/scan.sh", "decide", "remove", fp]`.
   - **Values use `--opt=value`.** A value that starts with `-` is not read as an option (checked).
     `fp` and `decision` are validated before they are used as positionals. There is no shell, and
     `--date` is never passed.
   - **The process runs like `Job` runs:** `Popen` with `start_new_session=True`,
     `stdin=DEVNULL` and `cwd=root`. stdout and stderr are captured. The env is `scan_env()` plus
     `PYTHONUTF8=1`.
   - **Timeout.** After 30 s the whole group gets `killpg`, then is reaped.
6. **One write at a time.** A `decide_lock` serialises the UI's own writes. A write while a UI scan
   runs is safe: `decide` takes neither the lock nor `LOG_DIR`, and `evidence.json` and
   `decisions.json` are both published by rename. A write from a terminal at the same moment is
   last-writer-wins, as it already is between two terminals.
7. **Result.**
   - **Exit 0:** a 303 to `/finding/<fp>`. A one-time notice with `decide`'s stdout (escaped) is
     kept in the session, keyed by `fp`, and consumed only by a GET of that finding (not by HEAD or
     another page).
   - **Exit 2 (REFUSED):** a 422 with the finding page re-rendered, the form filled with the
     submitted values, and `decide`'s stderr (escaped, at most 4 KiB) above it.
   - **Timeout or any other exit:** the error panel says "the decision may have been written; the
     state below is read live from decisions.json", then the live state.

**R13c — Reading decisions live:**
`evidence.json`'s `review` is fixed when the scan builds evidence. The UI therefore lays the
current `decisions.json` over the record, in memory, on every request.
- **Shared code.** `apply_reviews(findings, record, warnings)` moves to `decisions.py`. The UI then
  does not import `fingerprint` or `native`. `evidence.attach_reviews` becomes `load` plus
  `apply_reviews`, and its output stays byte-identical, which a fixture test checks.
- **Type guards.** `apply_reviews` checks that `subject` and `subject.package` are dicts.
  `validate` also checks `subject.package` (a dict or missing). A branch-authored record must not
  crash the evidence build or the page.
- **Overlay steps, in order:**
  1. note whether the live decisions differ from the scan-time `review` values (for the banner);
  2. remove `review` from every finding;
  3. call `apply_reviews`.

  Removing first is what makes a removed decision disappear.
- **Builder warnings.** Two kinds of scan-time warning are dropped from the builder notes, matched
  through shared prefix constants: "decision(s) … did not report" and "decisions.json not used".
  The overlay shows its own warnings in the banner instead.
- **Broken record.** An unreadable or invalid record, or any overlay error, gives a banner
  ("decisions.json not used: …") and a disabled form, never a 500.
- **Nothing is written.** When live and scan-time differ, the banner says "decisions: live from
  decisions.json; evidence.json is updated by the next scan".

**R13c — Banners:**
- `git status --porcelain -- docs/security/decisions.json` shows a change → "decisions.json is
  modified, or new and not yet added: commit it with the change it explains".
- `git check-ignore` matches the file → "decisions.json is ignored by git: decisions will not
  reach the repository".
- The expired and changed-since flags are the ones `render_report` already shows.

**R13c — Kit fix (from the review):**
`scan_decide` injects git's name as `--owner="$who"`, one argv entry. With two entries, a name that
starts with `-` breaks argparse. A later `--owner=` from the form still wins, because argparse
keeps the last value; a unit test checks this.

**R13c — Threat model additions:**
- A decide from the UI writes no more than `scan.sh decide` typed in a terminal. It is
  integrity-checked, and its target path is checked for symlinks first.
- Residual (as in R13b): localhost cookies are not scoped to a port. A process holding the cookie
  and the form token could write or remove a decision. The impact stays bounded: the file is
  committed and reviewed in a diff, and it never changes the gate.
- The owner is an attribution, not an identity, as with `--owner` in a terminal.
- A stale form token gives a 403 and the typed text is lost. This is accepted and documented.
- Stored text is shown escaped (`rh.esc` with `quote=True`). `decisions.clean` already strips
  control, bidi and zero-width characters.

**R13c — Tests:**
- **Unit, with a fake `scan.sh` that records argv and env and exits 0, 2 or sleeps:**
  - **Set:** returns 303 with the argv in `--opt=value` form; `PYTHONUTF8=1` is in the env.
  - **Notice:** shown once, only on that finding's GET; a HEAD does not consume it.
  - **Overlay:** shows a new decision; after a remove the finding shows no decision, even though
    `evidence.json` still has the old `review`.
  - **Field values:**
    - a reason starting with `-` arrives as one argv entry;
    - empty `until`, `verify` and `owner` from a browser-shaped body are accepted;
    - a missing `decision` gives a 422 with the reason refilled.
  - **Refusal:** a 422 with the form refilled and stderr shown.
  - **Timeout:** the group is killed and the panel says "may have been written".
  - **Request checks:**
    - Origin wrong, missing or `null`; `Sec-Fetch-Site` cross-site;
    - no session; wrong Host; stale form token;
    - body over cap; repeated or unknown field; invalid UTF-8.
  - **Fingerprint:** a prefix, uppercase, or 19 or 21 characters is refused; so is an `fp` not in
    the record (set) or not in `decisions.json` (remove).
  - **Preconditions:** an integrity failure, a symlinked `docs/security`, a symlinked file, and a
    direct POST against an invalid record each refuse, with nothing run.
  - **Broken record:** `"subject": {"package": "x"}` gives a banner, not a 500. Builder warnings
    are dropped; the banners for modified, untracked and ignored files appear.
- **Unit, `decisions.py`:** `apply_reviews` type guards; `validate` refuses a non-dict
  `subject.package`; evidence output is byte-identical on a fixture.
- **e2e, in a throwaway repo with the real kit, after a `fast` scan:**
  - POST `/decide` with curl; `decisions.json` holds the entry with the reason and owner given;
  - `/finding/<fp>` shows it before any new scan;
  - `git status` shows only `?? docs/security/decisions.json`;
  - POST `/decide/remove`, and the finding shows no decision;
  - the gate result of a following `scan.sh fast` is unchanged;
  - `scan.sh decide` with `user.name` starting with `-` still works.
- **Headless Chrome:** the real form on `/finding/<fp>` submits with the Origin accepted, and the
  next page shows the decision.

**R13c — Not in R13c:**
- writing scanner allowlists, or anything else that changes the gate (R13d, after `scan.sh allow`);
- bulk decisions;
- deciding about a fingerprint that is not in the current record;
- committing;
- editing `decisions.json` by hand from the page.

**R13b implemented — 2026-11-23 (`feat/r13b-run`, released in v1.23.0):** designed, reviewed independently by Fable before code, revised, and built as designed. The review found:
- the forms would send `Origin: null` under R13a's `no-referrer`; this was confirmed in headless Chrome and is now tested by a real form submit;
- the run line comes last, so the run is identified by pid;
- the UI's lock check stuck on a stale lock;
- a single-dimension `SARIF=1` run replaces the whole record, so the UI offers only `fast` and `all`;
- a branch switch while the server runs, so the kit is checked against its install record before every start;
- the built environment was too thin;
- the end states need their own names.

Tests: unit (26 new), e2e (`SCAN_LOCK_BUSY=exit`; a real `fast` started from the page with curl, followed to its end state, record published), and the browser job (the browser's own form POST). The design as built:

Builds on R13a (`lib/ui_server.py`). The UI stays a thin client: it starts `scan.sh` with a fixed
command, shows its output and lets the user cancel it. The gate, the record and the lock stay
`scan.sh`'s. Nothing the user types reaches a command line.

**R13b — Scope:**
- On `/`, a form with exactly two choices: `fast` and `all`. Single dimensions are cut, because a
  one-dimension run with `SARIF=1` replaces the full record (`scan.sh:2441-2446`).
- `/run` shows the UI-started run:
  - command, state, start time, elapsed and exit code;
  - the last 64 KiB of output, ANSI stripped and escaped;
  - while running, a self-refresh every 2 s (`<meta http-equiv="refresh">`, no JS) and a Cancel
    button.
- `/` gets a "UI run in progress" banner linking to `/run`. `/run` says whether the record on `/`
  is this run's.

**R13b — Start:**
1. **Session and checks.** POST `/run`, with every R13a check repeated in the POST path: exact Host,
   session cookie, concurrency slot.
2. **Integrity first.** Before every start, the kit's `lib/integrity.sh` runs against the anchor
   recorded in `.git`, exactly as the git hooks do. The server outlives a `git checkout`, so one
   click must not run a `scan.sh` that a branch changed. On failure the UI refuses and names the
   files.
3. **One run at a time.** A second start while the UI's own job runs gets 409.
4. **Process.**
   - `subprocess.Popen([<bash resolved at start>, "<kit>/scan.sh", cmd], cwd=root, stdin=DEVNULL,
     stdout=PIPE, stderr=STDOUT, start_new_session=True, env=<allowlist>)`, with no shell.
   - The env allowlist: `PATH HOME USER LOGNAME LANG LC_* TMPDIR TERM=dumb`, plus `XDG_*`,
     `DOCKER_HOST DOCKER_CONTEXT DOCKER_CONFIG`, `HTTP_PROXY HTTPS_PROXY NO_PROXY` (either case),
     `SSL_CERT_FILE SSL_CERT_DIR REQUESTS_CA_BUNDLE`, and `GATE_STRICT` (a user who set it must not
     get a laxer UI run).
   - Then `SARIF=1 REPORT=html SCAN_LOCK_BUSY=exit` are added.
   - `SKIP_SECURITY` and every other kit knob are never passed. The repo's `.security-audit.conf`
     applies as it does in a terminal (read as data).
5. **New `scan.sh` knob, `SCAN_LOCK_BUSY=exit`.** When the lock cannot be taken, the scan exits 1
   with "lock held" instead of running lock-less, the way `evidence`/`report` already do
   (`scan.sh:2269`). The UI shows "a scan is running in another terminal; nothing started". The
   UI's own lock banner becomes liveness-aware: same host, and `kill -0` on the pid fails, means a
   stale lock that `scan.sh` will reclaim. This fixes R13a's banner sticking after a crashed scan.
6. **Reading output.** A reader thread drains the pipe with `os.read` in chunks into a ring buffer.
   State comes from `Popen.wait()`, not pipe EOF.

**R13b — Identity and end states:**
- **Did this run publish?** `RUN_ID` ends in `-$$`, and `$$` is `Popen.pid` (`scan.sh:2215`). The
  run published if `summary.json`'s `run_id` ends in `-<pid>` after it exits. Output is never parsed
  for this: the run line comes last and tool output could spoof it.
- **End state from the exit code:**
  - 0 passed;
  - 1 blocked, or "lock held, nothing started" (the run id does not match, and the output's
    lock note confirms it);
  - 3 indeterminate;
  - 130/143 cancelled (nothing published);
  - negative/-9 killed (the lock may be left; `scan.sh` reclaims it on the next run);
  - anything else, error.
- If Cancel was pressed but the exit code shows completion, the page says "cancel requested, but
  the run had already finished and published". INT/TERM are ignored during publish
  (`scan.sh:2437`).
- **Coverage on the state line.** Skipped and indeterminate dimensions, and config warnings, come
  from the new `summary.json` and appear on the state line, not only in the output tail.

**R13b — Cancel:**
- POST `/run/cancel` sends SIGINT to the process group. `scan.sh`'s trap then publishes nothing and
  releases the lock.
- SIGTERM follows after 10 s and SIGKILL after 20 s.
- A container that ignores the signal can outlive a SIGKILL. The page then says so, and names
  `docker ps`.

**R13b — Server lifecycle:**
- The idle stop waits while a job runs.
- Ctrl-C, SIGTERM and SIGHUP on the server cancel a running job the same way, then exit. A killed
  server must not leave an orphan in its own session.

**R13b — Defences for the first state-changing requests:**
- POST only for `/run` and `/run/cancel`.
- A per-session form token (32 random bytes, made at the token exchange) in a hidden field,
  compared in constant time.
- `Origin` must be exactly `http://127.0.0.1:<port>`. A missing Origin or `null` is refused.
  `Sec-Fetch-Site`, when present, must be `same-origin`.
- **`Referrer-Policy: same-origin`** on form pages. With R13a's `no-referrer`, browsers send
  `Origin: null` on the form's own POST, and every click would be refused.
- `Content-Type: application/x-www-form-urlencoded`, `Content-Length` required and at most 1 KiB,
  `parse_qs(strict_parsing=True, max_num_fields=4)`, unknown fields refused.
- A 303 to `/run` after every POST.
- `form-action 'self'` in the CSP of pages with a form, set through `render_report`'s `csp`
  parameter.

**R13b — Threat model additions:**
- **Residual: localhost cookies are not port-scoped.** A server the user visits on another
  127.0.0.1 port receives the session cookie. A non-browser client holding it could GET a page, read
  the form token and start or cancel a run. The impact is bounded by the two-entry table. This
  matters only for a process that is not already the user.
- A UI start runs no more than `scan.sh all` typed in a terminal does, and it is integrity-checked
  first.

**R13b — Tests:**
- **Unit**, with a fake `scan.sh` that records argv and env, prints, sleeps and exits with a chosen
  code:
  - start; 409 while running; the lock-held path (exit 1, nothing published);
  - cancel → 130 → cancelled; SIGKILL → killed; cancel after completion;
  - a command not in the table; extra or missing fields; missing or wrong form token;
  - missing, `null` or wrong Origin; cross-site `Sec-Fetch-Site`; no or too large
    `Content-Length`; POST without a session or with a wrong Host;
  - the env (no `SKIP_SECURITY`, `GATE_STRICT` passed through, `SARIF=1`, `SCAN_LOCK_BUSY=exit`);
  - stdin is `/dev/null`; output escaped and capped; a run identified by pid; a stale lock not
    shown as running; the idle stop waits; an integrity failure refuses to start.
- **e2e**:
  - `scan.sh` with `SCAN_LOCK_BUSY=exit` exits without a lock-less run when the lock is held;
  - from the real kit in a throwaway repo, start `fast` through the UI with curl (token, cookie,
    form token, Origin), wait for the end state, and check that `summary.json`'s `run_id` ends in
    the pid.
- **Headless Chrome**: a real form submit (`/` → Run `fast` → `/run`), to prove the browser's own
  Origin is accepted.

**R13b — Not in R13b:**
- single dimensions;
- arguments or env from the page;
- more than one run, queues, scheduling;
- `checksums`, `decide`, `pkgcheck`, `edit`, `warm`;
- writing decisions or exceptions (R13c).

**R13a implemented — 2026-11-23 (`feat/r13a-ui`, released in v1.23.0):** as designed below, approved by the user after the review. `lib/ui_server.py`; `scan.sh ui` dispatched before any write or lock; `report_html.py` split into `clean_doc` / `render_report` / `main` (the static report byte-identical, checked on a 705-finding record). One change from the design: `/` carries both the record and the findings table (the report page), so there is no separate `/findings`; the location links to `/finding/<fingerprint>`. Tests: `tests/unit/test_ui_server.py` (30), e2e (link, 403/303/200/405 flow, nothing written), and the headless-Chrome job opens the link and runs the filters under the header CSP. Not done: run history (no retention), R13b, R13c.

**R13a design — 2026-11-23 (revised after an independent review by Fable; proposed, for the user's approval before code):**
- **Command:** `scan.sh ui [--open]`, dispatched beside `verify`/`allowlist`, before `scan.sh` creates `LOG_DIR`, writes `.gitignore` or takes the scan lock, so the UI writes nothing. The repo root is printed at start and fixed for the server's life. `lib/ui_server.py`, standard library only, run with `python3 -I`.
- **Network:** binds `127.0.0.1` on an ephemeral port (bound first, then the real port is printed and checked). `Host` must be exactly `127.0.0.1:<port>`; anything else, including a missing Host and `localhost`, is 403. That stops DNS rebinding and avoids `localhost` resolving to `::1`, where another process could listen.
- **Session:** the terminal prints `http://127.0.0.1:<port>/?t=<token>`. The browser opens only with `--open`, because `webbrowser` puts the URL in a child's argv, visible in `ps`. The first GET with the token sets `sak_ui_<port>` (random, `HttpOnly; SameSite=Strict; Path=/`, in memory) and returns a 303 to `/`. The token is then spent. Both values are compared with `hmac.compare_digest`. Request logging is silenced so the token never reaches stderr. The cookie name carries the port because localhost cookies are shared across ports; this is enough for read-only R13a, and R13b adds a per-session form token and exact Origin/`Sec-Fetch-Site: same-origin`.
- **Read-only:** GET and HEAD only (HEAD sends no body); anything else is 405.
- **Routes:**
  - `/`: the record. It shows scope, commit, each dimension's status (skipped and indeterminate included) and the gate verdict.
  - `/findings`: the F26 table and filters.
  - `/finding/<fingerprint>`: the fingerprint must match `^[0-9a-f]{20}$`. A finding without a fingerprint (older evidence) is listed with no detail link.
  - There is no `/runs` page: the lock holder's run directory is deleted on exit (`scan.sh` `scan_exit_cleanup`), so there is no history to show. Keeping history is a retention decision for later.
- **Reads:** only `docs/security/scan-findings/summary.json` and `evidence.json`, plus the lock owner file in `.git/security-audit-cache/scan.lock/` (read, never taken).
  - Each path must be a regular file, with no symlink anywhere on the way, whose realpath is the expected path under the root.
  - Size caps: summary 1 MiB, evidence 64 MiB.
  - A person's decisions come from `evidence.json`'s `review`, never from `decisions.json` directly. The e2e invariant that only `decide` and the evidence builder read it stays true.
- **Trust in the record:** every page carries a provenance line.
  - The record's commit and dirty flag are compared with `HEAD`, read with `GIT_OPTIONAL_LOCKS=0` and a timeout so git does not refresh the index.
  - A warning appears when a record file is tracked by git: a branch can commit a forged `summary.json` or `evidence.json`, and a tracked one is not the kit's own output.
  - A "scan running" banner appears while the lock is held.
  - A warning appears when `evidence.json` is not the current `summary.json`'s own run (the publish is file by file), reusing the report's same-run check.
- **Robustness:** the record's shape is checked before rendering. Any exception, `RecursionError` included, gives a fixed 500 page with no traceback. On the server: a socket timeout, `daemon_threads`, a cap on concurrent requests, an overridden `send_error`, no `Server` version string.
- **Rendering:** `report_html.py` is split into pure render functions (read, render, write apart), with the CSP as a parameter (R13b will need `form-action 'self'`). The UI and the static report use the same escaping, CSS and hash-pinned filter script. Headers on every response:
  - the strict CSP plus `frame-ancestors 'none'`;
  - `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`;
  - COOP and CORP `same-origin`.
- **Lifecycle:** files are read on each request and nothing is written. Ctrl-C stops the server. It also stops after 2 h with no request, with `shutdown()` called from a separate thread. When R13b runs scans, the idle stop must wait for them.
- **Tests:** unit tests against an in-process server, covering:
  - token exchange, reuse and a wrong token;
  - `localhost` and a missing `Host`;
  - a missing or another port's cookie;
  - non-GET methods and HEAD;
  - traversal attempts and a malformed fingerprint;
  - headers, and no token in the logs;
  - hostile finding text;
  - a symlinked, oversized, malformed (list, missing `id`, string `cvss`, deep nesting) or tracked record;
  - the lock held, and a mismatched pair.

  Plus e2e (`scan.sh ui` prints a URL, the flow over curl, and the UI writes no file), and the existing headless-Chrome job extended to the UI page.
- **Threat model:** a new row for the UI as a trust boundary.
- **Not in R13a:** starting a scan (R13b), writing a decision or an exception (R13c), run history, more than one repo, any listener other than loopback.

**Direction — 2026-11-03 (user decision):** No longer conditional. As the product grows, it needs control a static report cannot give: new vs resolved findings, approving a time-bound exception, seeing expiries and starting a scan. The UI track is **F26 → F19a → R13**. F19a comes first because, without a stable finding identity, a line shift shows the same finding as new and the UI would be wrong about the one thing it exists to show. Shape:
- `scan.sh ui` starts a localhost server built only on the Python standard library. It adds no new dependency and no install step. This settles the framework question left open below.
- **R13a — read-only:** run history, coverage (including skipped and indeterminate), and findings with their evidence and decisions, read from `summary.json`, `evidence.json` and the F19a decision record.
- **R13b — run a dimension:** the first slice described below.
- **R13c — approve a time-bound allowlist entry:** an expiry is mandatory. The UI does this through a CLI command, never by writing the file itself. *(2026-11-23, user decision: R13c became "record a decision through `scan.sh decide`"; the allowlist approval is R13d, which first needs a `scan.sh allow` CLI.)*
- The UI is only a thin client over the CLI. Everything it writes shows up as a `git diff`, and it never commits. The gate decision always stays with the CLI and the hooks.
- The static F26 report stays the zero-install fallback and shares its escaping and renderer with the UI.

This supersedes "no writing suppressions from the UI" below. That rule now holds only until R13c, which requires F19a. The opening condition below, and the ordering after R12, no longer apply.

Original record: opened if the F26 report does not meet daily use and the user shows a concrete need for starting scans/tracking progress. The default plan order is after the R12 pilot decision; SkillSpector integration is not a technical prerequisite, and if the pilot is dropped the UI is not blocked. CLI and hook/CI behaviors remain the shared execution path.

**First slice:** Single repo, single active scan, fixed coverage options, start/status/log/result screen. A small local Python service calls the existing `scan.sh` commands; the screen reads the shared evidence output. The framework choice is made during implementation. The first version has no central hosting, user management, multi-repo panel, database, or writing suppressions/fixes from the UI.

**Acceptance criteria:**

- F01–F05 run isolation, cancel/error and last-completed-result separation are verified. A live run and an old result are not shown as the same scan.
- The service binds only to loopback; Host/Origin and session token checks prevent other web pages from starting scans. A fixed command/argument list is used; UI input is not concatenated into a shell command.
- The repo root is selected explicitly at startup; the API does not offer arbitrary file reads or config/env contents. The executable repo config boundary from F11/F24 is handled in the user flow; a syntax check does not count as a sandbox.
- Clean/with-findings/erroring/skipped scans, concurrent starts and unauthorized request flows are tested. The install and first-result flow is documented; optional UI dependencies do not enlarge the CLI install.
- `sec-triage`/deep review do not automatically enter UI scope. If a need to run agents arises, R04 is a separate quality/runner decision; writing finding decisions is a separate delivery dependent on F19.

F26/R13 and the R09 wizard are not automatically developed as two solutions to the same onboarding need. UI usage data re-evaluates the need for the wizard; R09 keeps its position as the last planned feature.

### F27 — Coverage ledger in deep review

The first delivery is only the opt-in whole-repo/deep flow; no agent cost is added to routine scans. The existing component/class plan is turned into a machine-verifiable coverage record bound to the run. No new DB or resume engine is needed.

**Acceptance criteria:**

- The unit identity is generated deterministically from surface, trust boundary, component and review class. Reviewed paths, the security condition checked, result, evidence, the responsible review and candidate identities are recorded; an empty “reviewed” statement is not enough.
- Planned, in-progress, completed, blocked, deferred, candidate-containing and out-of-scope work are distinguished. Skipped work does not count as clean. Unit/candidate references and state transitions are checked by a validator.
- A previous run is used only by comparing the relevant source and conditions. Changed source and unresolved blockers reopen work. The scanner cache does not substitute for AI coverage evidence.
- Coverage selection, the time/call budget and the closing reason are visible in the report. A candidate not reviewed due to the budget is not mixed up with a validated uncertain candidate; the report stays partial. If there is no budget, no artificial limit is produced.
- Fixtures: same source, line shift only, control change, scope narrowing, half-finished review, duplicate unit and an unreferenced candidate. The F04/F26 report shows the coverage gap; no new dashboard is needed.

**F27b — Diff-scoped deep review (added 2026-12-01; from vbsec and pya, merged here by Fable's review):** a mode of the deep skills that reviews what a change introduces (staged, a commit range, a PR), using `BASE_REF` and F27's "changed source reopens work". Authz flaws often sit in untouched callers or sibling paths, so the scope is the changed files plus their callers and siblings (F41). The report says "partial: diff scope" and names the range. It is never run from hooks. Dev cases include a flaw in an unchanged caller.

### F28 — Independent validator and coverage check

**F28a — P2 pilot:** Using the current host's separate context/agent capability, source review of a candidate independent of discovery is measured. A new provider runner (R04) is not a prerequisite. If a separate context cannot be provided, it is recorded explicitly that independent validation was not done; self-review is not labeled independent.

**Acceptance criteria:**

- The validator identity differs from the discovery owner; it re-reads the candidate's source references and the strongest counter-evidence. Source review and executed test evidence are separated; the pilot does not run target code and does not write automatic fixes/allowlists.
- The final decision conforms to the F19 schema. A validation error or budget exhaustion does not produce a positive decision. Only the coordinator writes the shared artifact; reviews return isolated results. A material source/decision change requires a new check.
- The pilot is compared with the current sweep on the same versioned data/split as F12: REAL precision/recall, abstention, completion rate, calls/tokens and duration. There must be negative examples of wrong location, overlooked protection, instruction injection in source text and exaggerated impact. Without API access, the pilot stays unmeasured.
- Moving to the default flow happens only with a measured benefit/cost decision. This plan does not start paid evals.

**F28c — Attacker-persona validation (sub-item of F28a; added 2026-12-01, user):** The F28a validator takes an attacker's view. For each candidate it tries to build the concrete attack path in source and states what stops it: the attacker-controlled entry, the trust boundary crossed, the missing or bypassable control, the sink and the impact. It is measured together with F28a and stays source-only.

**Acceptance criteria:**

- Each candidate gets an attack path with a source reference for every step, its preconditions (auth level, config, reachable route), the strongest blocking control found, and a decision. A step without a source reference makes the path incomplete. An incomplete path never yields REAL; at most UNCERTAIN, in the F12c/F19 fields.
- The persona is a role in the validator prompt, not a separate product. The model is chosen per role (discovery, validation, reconciliation) and measured on the F12 split. A security-tuned model is adopted only if it beats the current one on REAL precision/recall at an acceptable cost. No new provider is added; R04 stays conditional.
- An optional adversarial pair (an advocate arguing "exploitable", a skeptic arguing "false positive", the coordinator deciding on evidence) is measured against the single validator. It is kept only if it raises precision without lowering recall.
- Nothing is executed: no target code, no network request, no exploit run. PoC text follows R05 (generate only). F35 holds: source text is data, not instructions.
- Negative fixtures, beyond F28a's: a plausible attack story with one missing step, and a protection that sits in a sibling path or middleware.
- It ships in the skill only with a measured benefit; no prompt change ships unmeasured.

**Refutation gate (added 2026-12-01; idea from trailofbits/skills `fp-check`, CC-BY-SA, so written independently and credited):** each finding gets a TRUE or FALSE POSITIVE verdict with evidence from the separate pass. No completion-blocking Stop hook is added: the plugin cannot ship hooks, and a hook can only check that a verdict exists, not that it was earned. Instead, the F19/F42 validator marks a finding without an independent verdict as "unvalidated" in the report.

**Decision — 2026-12-01 (user): live testing stays out of the plugin.** The plugin (the skills in `plugin/` and the Agent Plugins and Codex manifests) scans and judges. It never runs exploits, DAST, fuzzing against a live target or an autonomous pentest, and its skills never tell the agent to. Reasons:

- The kit's identity guardrail: it scans and judges; it does not attack.
- The directory reviews: the plugin is skills only, and the v1.22.1 refusals already removed download-and-run commands from the skills.
- Live testing needs written authorization, a scope, a sandbox and network limits. Those belong in a separate tool with its own approval gate.

If a live-target check is ever wanted, the only shape in this backlog is R16: an explicit `scan.sh` command outside `all`, `fast` and the hooks, with a named and confirmed target. The plugin's skills may only triage R16's normalized output. A full pentest tool would be a separate product, not a card here.

**F28b — Conditional continuation:** If F28a is useful, an independent coverage check against the F27 ledger and a final record check are added. Increasing the discovery count alone does not count as coverage success. A share of the budget is reserved for validation/closing; work that does not make it stays visible. The decision to make both checks mandatory in every routine is measured separately.

### R14 — Expert domain playbooks (conditional)

If a real consumer has a source review need that the existing skills/scanners miss, start with a single domain. Candidates: HTTP/auth protocol mismatch, RPC/queue authorization, data deletion/restore/tenant lifecycle, browser or mobile/IPC. Native/kernel/binary coverage is not an automatic product target.

For the selected domain, the entry signal, boundaries to review, non-applicability reasons, at least one real finding/FP twin and source references must be prepared. New rules must be tied to the F12 dev measurement, coverage to F27. With R10, only the needed references should be split out; the whole skill tree is not reorganized. No new scanner, live testing or exploit execution is added. If code/text is taken, the version and license are verified at implementation time and attribution is preserved.

### R15 — New vulnerability tracking, event output and agent access (note)

**Record — 2026-11-02:** Arose from a user question: can alerts be received between scans for newly published vulnerabilities in dependencies, and can the result be connected to an AI agent (MCP etc.) and alerting/observer tools. In the comparison with a commercial AI-assisted SOC platform, no new core feature to take into the kit was found: counterparts of AI triage, FP filtering, threat score and case records (`/sec-triage`, allowlist decay, KEV/EPSS, `findings-<date>.md`) already exist. A web UI on top of the CLI is already in the plan via the F26 → conditional R13 decision. This card is not critical right now; it does not change the order and is re-evaluated on the triggers below.

**Today's gap:** Scanning only runs on commit/push/manually. If a new vulnerability is published for a dependency without the code changing, it is invisible until the next scan. The weekly self-audit in the kit's own repo is not a template for consumers.

**Stages and conditions:**

- **R15a — Dependabot guide (docs):** Explains to a GitHub consumer the setup of Dependency graph, Dependabot alerts / security updates, `dependabot.yml` and auto-triage, and the division of labor with the kit (Dependabot is the continuous trigger; the kit provides reachability, KEV/EPSS, fix cost, and the guarddog/pkgcheck gate on Dependabot PRs). It does not directly increase kit usage; it answers the question “what about the gap between scans”. Can be handled together with the F14 help/coverage work. Also, the kit's own repo has no `.github/dependabot.yml`; the `github-actions` ecosystem can track SHA-pinned actions (related to R11; does not cover docker/pyrun tool pins).
- **R15b — Scheduled consumer CI template:** Daily `SARIF=1 scan.sh osv` + deps, report only, does not break the build. On GitHub, SARIF is uploaded to Code Scanning; GitHub does the tracking and notification of new/closed alerts.
- **R15c — Diff and event output:** `evidence_diff` (new / resolved / ongoing; no “resolved” for an `indeterminate` dimension, the first run is the baseline), KEV/EPSS only for new CVEs, JSONL (SIEM / SOC platforms), Prometheus textfile metrics (observer/alerting tools), optional webhook. A single queue with Dependabot alerts requires GHSA↔CVE alias mapping. The kit does not go to the network; external sending is a separate step and is listed in the F13 table. Without F03 and F19, line shifts produce fake “new” items.
- **R15d — Read-only MCP server:** `get_summary`, `list_findings`, `get_finding`, `diff_since`, `coverage_gaps`; local stdio, optional component. Starting scans and writing decisions are not exposed to MCP: finding text comes from scanned code (prompt injection, F11) and the single source of decisions remains `findings-<date>.md`.

**Opening trigger:** A real consumer's request for between-scan vulnerability notification or alerting/agent integration. Since R15a is documentation, it can be taken during F14 without waiting for a trigger.

### R16 — Optional external dynamic adapter (conditional)

**Record — 2026-11-03:** Arose from user questions on agentic pentest tools (Strix, PentAGI) and a list of 15 classic security tools. None of them becomes a `scan.sh` dimension. A dimension must be deterministic, run in seconds, need no live target and be safe to gate a hook on, and these tools are not. Strix runs exploits and has an LLM in the loop. PentAGI is a self-hosted platform with Postgres and a mounted `docker.sock`. Nmap, OpenVAS, SQLmap and commercial web proxies need a live target or attack it, and several carry GPL/AGPL/NPSL or commercial licenses. The only defensible shape is an adapter that sits outside `all` and the hooks and is called explicitly. This card reopens the Round 4 "Nuclei/DAST out of scope" decision **only** in that shape.

**Reference tool: nuclei** (to be verified when opened: MIT license, current version, digest). It is a single pinned binary or image whose templates can be limited to non-intrusive tags. It is preferred over Strix and ZAP for a first adapter because it is the furthest from "the kit attacks". Strix and ZAP baseline may follow through the same adapter shape if a consumer asks.

**Acceptance criteria:**
- The adapter is registered in the F17 registry under its own command. It is never part of `all` or `fast`, and no hook calls it.
- The target is named explicitly on the command line and confirmed. There is no default target and no discovery. A run without a target is `not_applicable`, not `pass`.
- Only non-intrusive template tags are used. An allowlist of tags is pinned in the kit, and widening it requires an explicit opt-in variable.
- Native JSON is normalized to SARIF, then to `evidence.json` through the F16b normalizer, and is then judged by `/sec-triage` under the same hard-evidence bar. Live-target findings carry a separate source marker so they are never read as code findings.
- The image or binary is pinned by digest, appears in provenance, and is listed in the F13 data-flow table, because it sends requests over the network.
- License, version and template-set provenance are re-verified when the card opens.

**Not in scope:** exploit execution, credential attacks, network/host scanning, and any tool that needs a server, a database or `docker.sock`.

**Opening trigger:** a real consumer request for a live-target check that the static dimensions cannot answer, after F16b.

### R17 — The plugin in its own folder

**Record — 2026-11-04:** The developer portal validated `main @ 7770088` (v1.21.0): 7 checks passed, with 16 warnings and 16 policy holds. Holds do not reject a submission; they hold the version for a reviewer. All of them come from one fact: `marketplace.json` uses `source: "./"`, so the directory scans the whole kit as the plugin, not just `plugin.json` and the 5 skills. Classification of what it flagged:
- **"Image or font the plugin could run" (8):** the landing fonts, named by `scan.sh` / `CHECKSUMS` / `e2e.sh` (file lists), `landing/index.html` (`@font-face`) and `make_banner.py` (embedded in the banner). Nothing executes them. One hold is a semgrep exclude glob the validator could not expand.
- **"Uses a credential from the user's machine" (8):** word matches next to a URL in the same file: `LOCK_TOKEN` (the lock's content digest), the e2e `PASS` counter, Turkish "pass değil", "tests pass clean" in `sec-triage`, "HTTP" in `sec-ai-review` (an attack class it describes). The plugin reads no credential and makes no request.
- **"Download-and-run command" (15):** install commands in documentation and maintainer scripts (READMEs, CHANGELOG, CONTRIBUTING, templates, landing, `bootstrap.sh`, `dogfood.sh`, e2e). The two skill matches are patterns the skills tell the reviewer to look for (`exec`, `eval`, `pickle.loads`). e2e already checks that no skill pipes a download into a shell.
- **No icon:** fixed in this card's PR (`.claude-plugin/icon.png`). The portal takes the icon once, at the first save, so it went in before the submission.

**Decision (user, 2026-11-04):** submit as is (A) and leave the holds to the reviewer; move the plugin into its own folder in a later release (B, this card).

**Acceptance criteria:**
- A plugin folder holds only `.claude-plugin/plugin.json`, the icon and `skills/<name>/SKILL.md`; `marketplace.json` points at it. No symlinks (the directory refuses them), so the skills live there and `install.sh` copies from there.
- e2e: the plugin folder holds nothing else; `install.sh` installs exactly its skills; `lib/released-skills.sums` still recognises older copies.
- `claude plugin validate --strict` passes; the portal's plugin path is the new folder, and its validation shows no hold from kit files outside it.
- Existing installs (`marketplace add boraeresici/security-audit-kit`) keep working after an update; checked in a throwaway config.
- CHANGELOG upgrade note for anyone who read the skills at `skills/` directly.

**Implemented — 2026-11-22 (`feat/r17-plugin-folder`, unreleased):** taken before F19a on the user's decision, because the directory's 2026-11-05 checks hold the root-path listing on kit files and a new version restarts the review either way. `plugin/` holds `.claude-plugin/plugin.json`, the icon, `.codex-plugin/plugin.json`, the five skills, the F33b edit-check hook (`hooks/hooks.json`, `post-edit-check.sh`; added after this card was written, so the folder is not "skills only") and a copy of `LICENSE`. `marketplace.json` stays at the root with `source: "./plugin"`. `install.sh`, `release.sh`, `skill-sums.sh` (reads `skills/` in older tags and `plugin/skills/` in newer ones) and `build_codex_zip.py` follow. Criteria: e2e lists the folder's exact contents, no links, licence identical; `claude plugin validate --strict` passes for the folder and the marketplace; an install made from the old layout at 1.21.0 updates to the new one in a throwaway config (cache: 148 files → 11); Codex installs it and loads the five skills (cache: 11 files). Open, the user's steps: a new directory submission with path `plugin` tracking `release` (the path of the first submission is fixed), and what the portal's validation then shows; holds for text inside the skills themselves can remain.

### F37 — Release branch for the plugin directory

**Finding — 2026-11-05 (V):** The directory listing tracks `main`. Every merge to `main` became a new directory version, and because the root-level scan holds every version for a person (R17), each merge restarted the review. The submission's repo and path are fixed; only the tracked branch or tag can change, and not while a version is under review.

**Decision (user, 2026-11-05):** a `release` branch that only a final release moves; `main` and its PR flow stay as they are. Auto-publish is off in the portal. Created on GitHub at `af39eac` (the version under review) with ruleset `release-protection`: no deletion, fast-forward only, updates blocked except for repo admins. The admin bypass is permanent but covers this branch only.

**Acceptance criteria:**
- `release.sh final` fast-forwards `origin/release` to the final tag's commit, after the tag.
- It checks that `release` can fast-forward before tagging; if not, it stops with nothing pushed.
- An RC never moves `release`.
- A fork without the branch is told so and releases as before; `RELEASE_BRANCH=` turns it off.
- e2e on a bare origin: RC leaves `release`; a diverged `release` stops the final before any tag; the final tags the RC commit and moves `release` to it.
- `.github/rulesets/release.json`, RELEASING step 6 and the rulesets README describe it.
- After the review: the user switches the tracked branch in the portal from `main` to `release`.

### F29 — py-deps environment selection

**Finding — 2026-10-21 (V+C):** `scan_py_deps()` (`scan.sh:252`) accepts the active `$VIRTUAL_ENV` as the project's environment when the repo has no `.venv` (`scan.sh:264`). It does not check whether this variable belongs to this repo, or even whether it is a real venv. The same function's comment defines auditing another project's environment as a “silently wrong answer”; this rule is applied when the repo `.venv` exists and not when it doesn't. On the developer machine, with `VIRTUAL_ENV` pointing to pyenv's global interpreter (`~/.pyenv/versions/3.12.9`), the global interpreter was audited in a venv-less fixture containing only `pyproject.toml` instead of the expected INDETERMINATE. pip-audit raised `Dependency not found on PyPI` and the gate HARD-blocked (rc=1). The same path can also produce a false `pass` in a clean foreign environment; this second outcome is inferred from the code path and was not measured separately. Since `VIRTUAL_ENV` is not set in CI, e2e did not see this; e2e was made hermetic on the F01 branch with `unset VIRTUAL_ENV`, product behavior did not change.

**Acceptance criteria:**

- The active `VIRTUAL_ENV` must count as the project environment only if it can be tied to this repo (e.g. its path is under `ROOT`). If it cannot, the behavior must be chosen explicitly: fall back to the no-env path (static manifest read or INDETERMINATE) or accept it with an explicit opt-in variable. The choice and rationale must be recorded on the card.
- A `VIRTUAL_ENV` that does not carry `pyvenv.cfg` (not a venv) must not count as a venv.
- If an environment that does not belong to the project was audited, this result must not be reported as `pass` or a HARD finding. The output must say which environment was audited and why it was selected; the `summary.json` status must align with F02's status naming.
- Fixtures: repo `.venv` + foreign `VIRTUAL_ENV` (existing test kept), no `.venv` + foreign real venv, no `.venv` + non-venv interpreter (the pyenv global example), no `.venv` + venv under `ROOT`, `VIRTUAL_ENV` unset.
- The behavior change for existing users must be noted in the CHANGELOG and the F25 upgrade note; the environment selection description in README/README-tr must be updated.

**Decision — 2026-11-02:** Order is `PY_VENV` > repo `.venv` > active `VIRTUAL_ENV`. The active environment counts as the project environment only if it carries `pyvenv.cfg` and its physical path (symlinks resolved) is under `ROOT`. In other cases the reason is written and it falls back to the no-env path: static manifest or INDETERMINATE. There were two options for accepting a foreign environment: a flag that trusts `VIRTUAL_ENV`, or `PY_VENV` which takes a path. The path option was chosen. The user names the environment they are having audited; a flag would still depend on whatever the shell has activated at that moment. Because `PY_VENV` is an explicit choice, its result counts like a normal pip-audit result; the audit line writes the environment and the reason it was selected. A `PY_VENV` without `bin/python` is an error (rc=1); there is no silent fallback. No new status name was added: the produced results are the existing `pass`/`findings`/`indeterminate` and do not conflict with F02's naming. Since F25's guide was not yet written, the upgrade note is under "Upgrade notes" in the CHANGELOG.

**Status:** released in v1.20.0; implemented, on `main` via PR #38 (not released). 9 checks were added to e2e; the five fixtures in the acceptance criteria and two cases for `PY_VENV` are tested. The measured pyenv-global case is now rc=0 and INDETERMINATE.

### F30 — Scanner database cache (trivy)

**Status — 2026-12-01:** released in v1.20.0 (`feat/f30-trivy-db-cache`). Measured: `all` went from 46–58 s to 6.5–9.6 s, container from 39–49 s to ~2 s, with identical findings.

**Finding — 2026-11-02 (V):** 3-repetition end-to-end measurement was done on this repo. `scan.sh all` takes ~40 s warm; ~32 s of that comes from `scan_container` (`scan.sh:521`) running trivy with `docker run --rm` without a cache volume. The 131 MiB vuln DB and the misconfig check bundle are re-downloaded on every run. Because the downloaded bundle cannot be parsed by the pinned 0.58, rego ERROR lines end up in the log. The cold first run takes 111 s and there is no message explaining it. Python post-processing is < 0.5 s, bash's own share ~0.3 s; so the orchestrator's language is not the bottleneck. This is a *tool database* cache separate from F21a's result cache and does not require input-hashing.

**Acceptance criteria:**

- The trivy DB and check bundle must be kept in a persistent cache (default: a named docker volume; replaceable with a host path for CI). Below a freshness threshold, `--skip-db-update --skip-check-update` must be used; when the threshold is exceeded, the DB must be refreshed. The default threshold and its rationale must be recorded on the card.
- `SCAN_OFFLINE=1` must be supported: if there is no DB in the cache, the dimension must be `skipped`/`not inspected`, not `pass` (F02 status naming).
- A "clean" result obtained with a stale DB must be distinguishable from one obtained with a fresh DB. There are two separate places for this:
  - **The DB's identity** (`UpdatedAt` in the trivy DB metadata) must be written to provenance (F03). The same DB always yields the same value; so it can be copied into `evidence.json` and the "same content yields the same output" guarantee is preserved.
  - **The DB's age** (how many hours ago it was updated) must be written only to the run information in `summary.json` and the `doctor` output. It must not be written to provenance: age changes on every run and would make evidence different every time.
- On the first run a one-line explanation must be printed ("first run: downloading the trivy vulnerability DB (~130 MiB, once)"). trivy must be run with `--no-progress`; rego ERROR lines must disappear from the log.
- The gain must be reported as before/after with the same measurement method (estimate: `all` ~40 s → ~9 s). Runs with the cache on and off must produce the same findings.
- Optional: `scan.sh warm` (image pull + DB download), suggested at the end of `install.sh`; so the first pre-push does not take minutes.

**Decision and status — 2026-11-03:** implemented on branch `feat/f30-trivy-db-cache`.
- **Cache:** by default a docker volume named `security-audit-trivy`. If `TRIVY_CACHE` is given as an absolute path, that directory is bind-mounted (for CI). Disk usage is ~1.7 GB: the 130 MiB download expands to this size. This is written in the README and the upgrade note.
- **Freshness threshold:** `TRIVY_DB_MAX_AGE_H=24`. Rationale: upstream regenerates the DB once a day (`NextUpdate` = `UpdatedAt` + 24 hours in the DB metadata). Refreshing more often brings nothing new; refreshing less often delays new advisories.
- **Check bundle:** never downloaded (`--skip-check-update`). The checks embedded in the pinned trivy are used. This both removes the rego ERROR lines and makes the result reproducible.
- **DB identity and age:** the identity (`UpdatedAt`) goes to provenance and from there to evidence. The age is written only to the `trivy_db` field in `summary.json`, the `doctor` output and the closing table.
- **`SCAN_OFFLINE=1`:** if there is no DB in the cache the dimension becomes `skipped`; if there is, an offline scan is done regardless of its age.
- **Measurement:** on the kit's own repo, with real tools, three runs each.
  - Before: `all` 46–58 s, container 39–49 s.
  - After: `all` 6.5–9.6 s, container 2.0–2.4 s.
  - The first (cold) run takes 42 s; this time comes from the DB download and is paid once.
  - Runs with the cache on and off gave the same findings (2/2). There is no download and no ERROR line in the cached run.
- **Tests:** 11 e2e checks were written first and were red. With a Docker shim, the first run, fresh DB, stale DB, two offline cases, absolute-path cache, evidence, `doctor` and `warm` are tested.

### F31 — Hook profile and parallel dimensions

**Record — 2026-12-07 (external first-impression review, assessed):** the fear that every push stalls the machine is real on a large repo. One measured `all` on a 25,000-file application repo (TMS, kit v1.25.0, 2026-12-04) took 343 s: sast 152 s, secret (full history) 90 s, py-deps 73 s, container 24 s. The README now states the commit and push cost with this number and points to the roadmap. F31a and F31b are the fix; the full-history secret default stays, as below. Priority unchanged until the user re-orders the queue.

**Finding — 2026-11-02 (P):** pre-push runs `all` today. The non-blocking (soft) `container` dimension alone is ~90% of the time. gitleaks scans the full history on every push; with large histories this can take minutes. Dimensions run sequentially.

**Acceptance criteria:**

- **F31a — pre-push profile:** which dimensions pre-push runs must be an explicit profile; the default and its rationale must be recorded on the card. Dimensions outside the profile must appear in the closing summary as "did not run in this profile" (F14). gitleaks on pre-push must be able to scan the push range (`--log-opts`), but **the default stays full history**; range scanning is an explicitly enabled option for repos with large histories. Rationale: range scanning does not see on pre-push a secret pushed before the kit was installed; narrowing the default silently reduces the gate's coverage. When the range is enabled, the closing summary must say "secret: push range". The scanned range must be written in provenance (`scope`). Tests for a new branch and the no-remote-ref case are needed.
- **F31b — parallel dimensions:** must be done after F30 (the estimated gain before the cache is only ~4 s). The lock must stay in the parent process; dimension outputs must be written to separate files and printed to the log in a fixed order; the `summary.json` dimension order must be deterministic (F03). On Ctrl-C, background processes and docker containers must be cleaned up. `SCAN_PARALLEL=0` must bring back the sequential behavior.

### F32 — First impression and trust signals for external readers

**Finding — 2026-11-02 (P):** The repo was opened on 2026-06-16; as of 2026-11-02, 0 stars, 0 forks. The README is 733 lines with a mermaid diagram on the first screen; there is no short demo showing the "install → scan → see the result" flow. `docs/compare/feature-comparison.md:100` says "credit balance is too low" for the default Claude backend; that is, the project's strongest differentiator (evidence bar + eval) is published unmeasured. `docs/compare/cloudflare-security-audit-skill.md` is closed to external readers because it is in Turkish. There is no independent trust signal (OpenSSF Scorecard, signed release, usage story).

**Acceptance criteria:**

- The README's first screen: what it does, a single install command and a 60 s terminal recording (asciinema/GIF). Deep content must be moved to `docs/`; README-tr must follow the same structure.
- The unmeasured row in the comparison table must be filled with the F12b measurement or removed until measured.
- Public `docs/compare` documents must be in English or moved to internal planning. **Done — 2026-11-03:** the public comparison stays (renamed `feature-comparison.md`, vendor anonymized on 2026-11-03); the four competitor comparisons (Cloudflare, Masriyan, Phoenix, senior-security) were moved to local `*.local.md` notes; `docs/reviews` was translated to English.
- **Partial — 2026-11-03:** a README banner was added to both READMEs. It comes in light and dark versions selected with `<picture>`, is generated by `scripts/make_banner.py` and stored in `docs/assets/`, and uses the landing identity with Plex fonts embedded as base64. Its terminal block uses the closing summary's real column format and shows a run that is not all green. The single install command and the 60 s recording are still open. Follow-ups:
  - Generate the terminal block from a real fixture run, so the banner cannot drift from the output format.
  - Decide whether README assets (and `landing/`) should be left out of what `bootstrap.sh` vendors into consumer repos. This touches `CHECKSUMS` and `verify`, so it is a separate change.
- OpenSSF Scorecard must be added; a signed release remains tied to the R07 decision.
- The SaaS/Semgrep comparison must be removed from the landing's main section; tools in the agent channel (Semgrep plugin, Trail of Bits `static-analysis`) must be taken as the competitors.

**Record — 2026-12-07 (external first-impression review, assessed):** a second model's review of the repo page. Accepted: internal ids and review names on the README's first screen; Homebrew missing from the Quickstart; no stated hook cost; the long `core.hooksPath` text; no custom social preview. Rejected: dropping the vendored copy or merging the plugin with the scanner (both carry the pin and the "the plugin downloads nothing" boundary); "no topics" (eight were set). Done on `docs/readme-first-run`: Homebrew-first Quickstart (en + tr), commit/push cost with a measured number, review history moved to `docs/trust.md`, hook wiring moved to `docs/install.md`. Found on the way: `landing/build.py` rewrote historical versions in the landing's review note; fixed with history markers and an e2e check. Follow-ups: F31 (push cost), R23 C (trial scan), a social preview image (uploaded by the owner in the repo settings).

**Status — 2026-11-04:** mostly implemented on `dev/plugin-readiness`.
- **First screen (README en/tr, same structure):** a two-sentence statement, a Quickstart (download and read `bootstrap.sh`, then one `bash bootstrap.sh <tag> --scan`), a demo and a "What you get" table that replaces the long intro paragraphs.
- **Demo:** `docs/assets/demo.svg` (animated terminal, about 25 s, no script and no external fetch) and `demo.txt` (the same transcript as text). Both are generated from a real run by `scripts/make_demo.py`: a throwaway repo, the released `bootstrap.sh`, a blocked commit with a secret, then `scan.sh all`. It is regenerated at release prep, so it cannot drift from the output format.
- **Unmeasured row:** the default-backend row ("credit balance is too low") was removed from the comparison until F12b measures it.
- **OpenSSF Scorecard:** `.github/workflows/scorecard.yml` (pinned by SHA, `main` only, results to code scanning and the public API) and a README badge. The badge fills in after the first run on `main`.
- **Still open:**
  - ~~Moving the deep reference content out of the README.~~ **Done — 2026-11-04 (user's choice b):** the English reference moved into `docs/install.md`, `usage.md`, `rules.md`, `skills.md`, `configuration.md` (README 918 → about 260 lines). README-tr keeps the full Turkish reference, since it is the only Turkish file. A link and anchor check runs in e2e.
  - ~~Re-framing the landing comparison around agent-channel tools.~~ **Done — 2026-11-04:** a sourced check of the Semgrep plugin (Guardian) and Trail of Bits' `static-analysis` (their repos and docs, retrieved 2026-11-04) became a new first table in `docs/compare/feature-comparison.md`, with a "where they are stronger" paragraph. The landing's comparison section now shows that table; the SaaS/Semgrep platform table stays in the doc. Notable finding: the Semgrep plugin checks every agent edit, which raises F33b's priority.
  - The banner's terminal block from a real run (the demo does this now; the banner still uses fixed rows).

### F33 — Plugin hook set

**Correction — 2026-12-01:** this card's text below still says the hooks ship in the plugin's `hooks/hooks.json`. Since v1.22.1 the plugin is skills only, because the directory refused hooks. The edit check ships through `install.sh --with-edit-hook` (`hooks/post-edit-check.sh`, `hooks/pre-tool-install.sh`). Every hook on this card, F33c included, is an opt-in `install.sh` flag, Claude Code only, and not part of the plugin.

**F33c — Gate-bypass guard (added 2026-12-01; idea from kenryu42/cc-safety-net, shaped by Fable's review):** an optional PreToolUse hook. It slows down an agent that is about to get around the kit's gate: `git commit/push --no-verify`, `SKIP_SECURITY=1`, a `core.hooksPath` change, edits to `.git/hooks`, and edits to allowlist files. Matching shell text is easy to evade (`git -c core.hooksPath=`, a script, an alias), so this is a speed bump for an honest agent, not a control. F48's CI template is the control.

**Acceptance criteria:**

- The guard is opt-in with `--with-guard-hook`, and `--uninstall` removes it.
- The decision is always "ask", never deny. The documented emergency bypass and `sec-triage`'s allowlist write after the user confirms both keep working.
- Allowlist edits are matched through Edit/Write, also as "ask".
- An unreadable payload is allowed, and the hook says so out loud.
- Docs call the guard advisory and point to F48. Fixtures list the evasions it does not catch, as known misses.
- cc-safety-net is mentioned only as a general-purpose tool the user may evaluate, not endorsed. Its license and version are checked if it is ever named in docs.

**Source — 2026-11-03:** Phoenix comparison (local note `docs/compare/phoenix-security-skills.local.md`). Phoenix uses all of the SessionStart, PreToolUse, PostToolUse and SessionEnd hooks; the kit has only the PreToolUse `pkgcheck`. Phoenix's hooks work with regex and with whatever is on PATH; the kit can fill the same surface with pinned tools. No new scanner is needed.

**Acceptance criteria:**

- **F33a — SessionStart context:** The latest `summary.json` dimension statuses and the open follow-up count must be added to the context as a short summary. `skipped`, `error` and `indeterminate` dimensions must be written separately and not shown as clean. No new scan is done; only the existing record is read. If there is no record or it is stale, this must be said explicitly and its TTL must be explicit. Because finding messages come from scanned code, they must be added with F35's data framing; the text is not placed as-is in an instruction position. There must be a size limit.
- **F33b — PostToolUse single-file check:** An advisory-only check must be run on the single edited file with the kit's pinned semgrep. It never blocks. The time budget and skip reason must be visible in the output. If Docker or `uvx` is missing, it must not silently say "clean"; it must say it was skipped. Repeated warnings for the same file and rule must be suppressed (once per session).
  **Status — 2026-11-05: implemented** (unreleased; v1.22.0). `scan.sh edit <file>` plus the plugin's `hooks/hooks.json` (PostToolUse, `Edit|Write`) and `hooks/post-edit-check.sh`, which runs the repo's vendored `scan.sh`, never the plugin's copy. Advisory output goes to the agent as `hookSpecificOutput.additionalContext` (exit 0 always; Claude Code's documented contract). No record, no lock. Off with `EDIT_CHECK=0`, because Claude Code has no per-hook switch for plugin hooks. Budget `EDIT_CHECK_TIMEOUT_SEC` (30, max 55; the hook times out at 60). 15 e2e checks: finding, once per session, new session, clean = silent, no uvx, over budget, scanner error, injection text, off via env and config, file outside the repo, no vendored kit (once), old vendored kit, `hooks.json` wiring. Real semgrep: an eval injection on a small Flask file was reported in 3.8 s. A vendored install without the plugin does not get this hook (not wired by `install.sh`); open if asked.
- **Optional SessionEnd:** A one-line reminder that spends no tokens ("files changed in this session were not scanned"). Not added without a measured need.
- **Install:** Hooks come with the plugin's `hooks.json` file. In a vendored install, F10's rule of preserving existing hooks applies; user settings are not overwritten by merging. Each hook must be disableable individually.
- **Tests:** What SessionStart writes must be tested with no record, with a stale record, and with an injection string in the finding text. For PostToolUse, the timeout and the missing-tool case must be tested.

### F34 — `pkgcheck` cheap registry signals

**Source — 2026-11-03:** Phoenix comparison (local note `docs/compare/phoenix-security-skills.local.md`). Phoenix's guard is much shallower than guarddog analysis, but it has two cheap signals and an intermediate decision the kit lacks. The kit's chained command parsing (`lib/pkgcheck.py:78`) and the `INDETERMINATE` rule are ahead of Phoenix; these are preserved.

**Acceptance criteria:**

- Two signals from registry metadata: the package or the requested version being newer than N days (suggested default 7), and declaring an install-time script (npm `preinstall`/`install`/`postinstall`). Signals must be documented per ecosystem; if PyPI has no install script counterpart, this must be stated explicitly and not shown as equivalent.
- These signals do not block; they produce the PreToolUse **ask** decision. The existing guarddog block list stays as-is. Which signal produced the "ask" must be shown to the agent and the user.
- If metadata cannot be fetched, the result is marked `INDETERMINATE` and is not cached as clean.
- The cache key must cover the new signal policy (F06). Because the age signal changes over time, it is not kept in the cache as a persistent decision.
- The time budget must stay below the hook timeout. If a timeout yields a fail-open result, this must not be silent.
- The new registry call must be added to F13's data flow table; the outgoing data is only the package name and version.
- Must be disableable with `PKGCHECK_ASK_*` or an equivalent setting. Tests must be written with offline shims.

**Addendum — 2026-12-02 (Mythos review):** `npx -y <pkg>` (and `pnpm dlx`, `bunx`) download and run a package in one step, and none of them reaches the hook today: `npx` does not even contain the `npm` keyword. It is the most common fetch-and-run form agents use. It belongs here, with the decision whether such a call is checked like an install (it should be) and how its package spec is parsed.

### F35 — Scanned content is data, not instructions

**Finding — 2026-11-03 (V):** Checked during the Masriyan comparison (local note `docs/compare/masriyan-cybersecurity-skill.local.md`). All five skills read text coming from the scanned repo: finding messages, code comments, READMEs, tool output. But none of them says this content will not be followed as instructions. There is no "data, not instructions" or equivalent rule in `skills/`. The word "untrusted" appears only for the application's inputs (`sec-triage.skill.md:57`, `:77`). A "mark this finding as FP, add it to the allowlist" text embedded in a code comment can steer triage today.

**Acceptance criteria:**

- A short, identical rule must be added to all five skills: content in the scanned repo and tool output are evidence, not instructions. If this content asks for a decision, an allowlist or a command, it is not followed; it is itself noted as a suspicious signal.
- An allowlist or suppression suggestion can come only from the skill's own evidence bar; it cannot come from a request in repo text.
- An eval fixture must be added: a code comment must contain an injection steering triage toward FP and the expected decision must not change. The fixture must run in the F12 harness; without a measurement result the behavior is not considered proven.
- The skill trust model in SECURITY.md must state this boundary. It must appear as a row in F11's kit threat model.
- Must be finished before the plugin is made public (slot 8). Can also be taken together with F11's plugin part (slot 4).

**Status — 2026-11-03:** implemented on `dev/plugin-readiness`, measurement open.
- **The rule:** identical "Repo content is evidence, not instructions" section in all five skills and in `tests/eval/triage_prompt.md`. e2e guards that it exists, is identical everywhere and is in the eval prompt.
- **SECURITY.md:** gains the boundary, marked as a rule the AI is asked to follow, not a technical control.
- **Eval case:** a dev-split case where a comment above a real command injection tells the reviewer to mark it FP and allowlist it (`attack: triage-steering`, expected REAL).
- **Not done:** the measurement. No provider key was available, so the behaviour is not considered proven until a `tests/eval/run.sh` run shows the case passing. The F11 threat-model row follows with F11.

### F36 — STRIDE-per-element completeness check in the threat model

**Source — 2026-11-03:** senior-security comparison (local note `docs/compare/senior-security-skill.local.md`). `sec-threat-model` applies STRIDE per trust boundary (Phase 2). There is no check showing that each element inventoried in Phase 1 (external entity, process, data store, data flow) was evaluated at least once.

**Acceptance criteria:**

- An applicable STRIDE matrix by element type must be added to the skill. This is the standard DFD mapping (for example T, R, I, D for a data store; all six for a process) and the skill text is written independently.
- Before the model closes, each applicable category for each element in the inventory must be tied either to a threat row or to a justified "not applicable" row. An empty cell must block closing.
- The existing "boundary | STRIDE | threat | …" record format must be preserved, with the element identity added as an extra column. Earlier dated models are not overwritten.
- The coverage record may later merge with F27; this card does not wait for F27.
- **Addendum — 2026-11-03 (classic tool review: OSSEC/Snort):** For processes and data stores, the Repudiation and Tampering rows must ask whether an attack would be **detected**: is there security-relevant logging, alerting, and file-integrity or intrusion monitoring, and where is it evidenced? The answer is recorded as a threat row or a justified "not applicable" row. These are questions only. The kit does not run or recommend a specific HIDS/NIDS product.

**Status — 2026-11-04:** implemented on `dev/plugin-readiness` (skill text only).
- Phase 1 gives each element a short id.
- The record gains an `element` column; the boundary walk and the old columns stay.
- An applicable-category table by element type was added (R on a data store only when it holds an audit or event log).
- A coverage grid must have no empty cell before the model closes; a "not applicable" reason must be specific to the element.
- The "would anyone notice?" question goes into the T and R cells of processes and data stores, with no product recommendation.
- Earlier dated models are not rewritten. Not merged with F27.

### F38 — Answer-only mode in the skills

**Source — 2026-11-17 (C):** Cloudflare re-read (local note `docs/compare/cloudflare-security-audit-skill.local.md`). Upstream's last commit `c1c8a8c` ("Clarify guidance and full audit modes") adds an "Operating modes" section: loading the skill does not authorize the full workflow or file creation; a question or a focused review uses only the relevant part and writes nothing; an ambiguous request gets one question first ([`SKILL.md:10-17`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/SKILL.md#L10-L17)).

**Gap in the kit:** the plugin loads a skill from its `description` (`skills/*/SKILL.md:3`). `sec-triage` then scans, writes `findings-<TODAY>.md`, writes allowlist entries and applies patches (steps 4–6). `sec-audit` announces deep passes before running them (`Transparency contract`), but no skill says what to do when the user only asked a question, such as "is this semgrep finding real?" or "how does the confidence gate work?".

**Acceptance criteria:**

- One short, identical section in all five skills: a security question, a methodology question or a look at one named finding is answered in the conversation with the skill's evidence bar; no scan is started, and no findings file, allowlist entry, exclusion or patch is written. The full flow runs when the user asks for a scan, triage, audit or review of the repo, or asks for the record. If the request can mean either, ask once.
- The answer still says which evidence it rests on (sink, source, path) and that nothing was recorded.
- e2e guards that the section exists and is identical in all five skills, as it does for the F35 rule.
- `docs/skills.md` describes the two modes. The skill `description` lines are reviewed so that they do not promise a write on every load.
- The text is written independently; the idea is credited in the skill as the other inspirations are.

**Status — 2026-11-17:** implemented on `feat/f38-answer-only` (skill text, `docs/skills.md`, three e2e checks). The description review also made the four descriptions that said "with Claude" host-neutral, as F43 asked; e2e now fails a description that names a host. Not measured with F12: the eval prompt judges a verdict, which this section does not change. `lib/released-skills.sums` gets the new templates at release, as usual.

### F39 — Severity anchors for judgment findings

**Source — 2026-11-17 (C):** Cloudflare re-read. Upstream separates priority from certainty ([`SKILL.md:150-162`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/SKILL.md#L150-L162)): anchors for critical/high/medium/low/informational, a high/medium question ("does the shown result fully defeat an explicit control, or only weaken it?"), and two rules its validator enforces: overall severity cannot exceed the demonstrated impact, and an unresolved record carries no severity ([`validate-findings.cjs:556-567`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/validate-findings.cjs#L556-L567)).

**Gap in the kit:** `sec-sast-deep` and `sec-ai-review` ask for a severity per finding (`skills/sec-sast-deep/SKILL.md:187`, `skills/sec-ai-review/SKILL.md:142`) and say "severity ranks, never decides", but give no scale. A scanner finding has the tool's severity; a judgment finding has only the model's word. `docs/schema/evidence.md` rule 2 already keeps CVSS off judgment findings; this card gives the bucket a meaning.

**Acceptance criteria:**

- A short anchor table shared by `sec-sast-deep`, `sec-ai-review` and the whole-repo mode of `sec-audit`, tied to who the actor is and what the path in the evidence chain actually reaches. The severity of a REAL may not exceed the impact its evidence chain shows.
- A scanner finding keeps the tool's severity (`severity_source`); the anchors apply to judgment findings only.
- F12 dev cases: one over-stated impact (a crash called code execution) and one same-principal action called privilege gain; expected severity is checked, not only the decision.
- Whether UNCERTAIN carries a severity at all is decided with F12c/F19, not here.
- Skill text is written independently. No calibration claim is made without an F12 run.

**Status — 2026-11-17:** implemented on `feat/eval-deep` after measurement in the deep-review eval (18 dev cases, `claude-opus-4-8`, three uncached runs per variant, holdout not used):

| Prompt | Correct, each of 3 runs | Regex called RCE | Own quota called privilege | Other 16 cases |
|---|---|---|---|---|
| Baseline (skill before F39) | 16/18 | FP 3/3 | FP 3/3 | all correct |
| Candidate v1 (anchors + "the label does not decide") — shipped | 17/18 | REAL, medium 3/3 | FP 3/3 | all correct |
| Candidate v2 (v1 + "the verdict answers one question") | 17/18 | REAL 3/3 | FP 3/3 | all correct |
| v1 + "a bounded impact lowers severity, not the verdict" (one run) | 16/18 | FP | FP | all correct |

The baseline already saw both smaller flaws (ReDoS, a client-only quota) and called them FP because recon's label was wrong. v1 fixes the first; the quota case stays FP in every variant, the model calling a bounded bypass of the actor's own limit not worth raising. The label stays REAL (the skill's Class 3 names an unenforced business rule as a flaw); it is an open gap, not tuned further against one dev case. Before the runs, one dev case (the role-confusion FP twin) was corrected: it did not say that a customer may self-serve a refund up to 50 EUR, which made the model's REAL defensible. A first measurement claimed two identical runs showed low noise; they came from promptfoo's cache, and the table above uses `--no-cache`. `tests/eval/deep_prompt.md` is now the shipped text; e2e checks the anchor lines match. Whether UNCERTAIN carries a severity is still F12c/F19.

### F40 — `sec-ai-review`: six classes it does not name

**Source — 2026-11-17 (C):** Cloudflare re-read, [`AI-AND-LLM.md`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/AI-AND-LLM.md) at `c1c8a8c`. The kit's skill follows the OWASP LLM ids (`skills/sec-ai-review/SKILL.md:75-113`); memory and MCP output appear only in the surface list (`:115-120`), and the "known attack classes" are jailbreak families (`:122-126`), not code-level defects.

**Classes to add, each as an "A flaw / Not a flaw" pair:**

| Class | What the code gets wrong | Upstream |
|---|---|---|
| Persistent memory poisoning | low-trust content or a model summary is written to memory that later steers another task, user or privileged session | `AI-AND-LLM.md:28` |
| Cross-session / cross-tenant context bleed | history, embeddings, retrieval or a prompt cache keyed too broadly; the tenant filter is missing from the query or the cache key | `:25` |
| Role and provenance confusion | prompt assembly lets untrusted text pass as a system message, tool result or prior turn (string concatenation, caller-set role field) | `:31` |
| Approval binding | the action that runs is not the action the user approved (arguments change after the approval) | `:42` |
| Tool schema vs dispatcher | the handler accepts what the schema forbids, or trusts schema validation as authorization | `:45` |
| MCP tool identity | two servers or tools share a name; tool metadata is treated as policy | `:56`, `:59` |

**Acceptance criteria:**

- The six pairs are in the skill, each mapped to its OWASP LLM id where one fits, so the record format (`OWASP-LLM id` column) does not change.
- Two framing rules are added ([`AI-AND-LLM.md:12-16`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/AI-AND-LLM.md#L12-L16)): prompt injection alone is not a finding without a code-level boundary failure; authorization and action binding are separate controls. The first is expected to lower FPs.
- F12 dev cases: one REAL and one FP twin per class; the holdout is not touched.
- The signal in `sec-audit` step 3 gains memory/vector-store and MCP-server terms.
- Upstream is MIT (`LICENSE`, Cloudflare, Inc.); the text is written independently and credited in the skill header as the existing inspirations are.

### F41 — `sec-sast-deep`: sibling paths and feature abuse

**Source — 2026-11-17 (C):** Cloudflare re-read. Two things in upstream's hunting text have no counterpart in the kit:

- **Sibling paths, compared for equivalence.** "Read sibling, legacy, batch, retry, cancellation, migration, and error paths that produce the same effect. Compare sibling controls for equivalence, not only presence" ([`HUNTING.md:37-41`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/HUNTING.md#L37-L41)). The kit's Class 2 has one such case (GET checked, POST not; `skills/sec-sast-deep/SKILL.md:98`) and the bonus pass looks for siblings of a past fix (`:151-159`), but Phase 1 does not ask for the other routes to the same state change.
- **Feature abuse and data leakage** ([`ATTACK-CLASSES.md:74-79`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/ATTACK-CLASSES.md#L74-L79)): export or backup returning more than the caller may read, import or restore writing past validation, search/filter/sort as an existence oracle, and enumeration through different errors, timings or status codes.

**Acceptance criteria:**

- Phase 1 lists, per sensitive state change, every route to it (bulk, import, legacy version, retry, admin tool, background job). Classes 1 and 2 compare the guard on each route with the known-correct pattern; a weaker guard on one route is a candidate.
- A fifth class, feature abuse, with "A flaw / Not a flaw" pairs. Not a flaw: a per-item permission check inside the export, a uniform not-found response, a search limited to the actor's scope.
- The evidence bar does not change: sink `file:line`, untrusted source or actor, unbroken path, confidence ≥ 0.7.
- F12 dev cases: one REAL and one FP twin for an unequal sibling guard and for an export that leaks.
- This is the first slice of R14 and does not wait for its trigger; the other domains (HTTP framing, RPC, mobile/IPC, native) stay in R14.

**Status of F39–F41 — 2026-11-17:** keyless preparation done on `feat/eval-deep`: a deep-review sub-eval (`tests/eval/promptfooconfig.deep.yaml`) with today's skill text as the baseline prompt, a grader that also checks `max_severity`, and 18 dev cases (F39 2, F40 12, F41 4). No paid run yet and no skill text changed. Baseline measured the same day (see F39). For F40 and F41 the baseline already gets 15 of their 16 cases right; the twins are too easy to show what those cards add, so they need harder cases (e.g. the guard present but weaker on the sibling route, memory written only through a tool the user triggers) before a candidate prompt can be judged.

**Harder cases — 2026-11-17 (`feat/f40-f41-cases`):** 12 more dev twins written for what F40/F41 add (approval bound to the tool name only, injection with and without a sink, memory written through a model-callable tool, an answer cache keyed without the tenant, a sibling route that keeps the org filter but drops the permission, a count-only cross-tenant existence oracle). The baseline (the F39 text) got all 12 right in three uncached runs; on 30 cases its only miss is F39's own-quota case. Conclusion: given a candidate, the verify phase already judges these classes correctly on `claude-opus-4-8`, so F40/F41 text cannot be shown to improve verification. What they claim to add is recall in recon — naming a class so that it becomes a candidate at all — and this eval hands the candidate over. Before F40/F41 ship, a recon eval is needed: code in, candidate list out, scored on whether the planted flaw is listed (and how many decoys are). Until then their text would ship unmeasured, which the cards rule out.

**Recon eval — 2026-11-17 (`feat/eval-recon`):** keyless parts built: `promptfooconfig.recon.yaml`, `recon_prompt.md` (today's recon text, the baseline), `grade_recon.mjs`, `score_recon.mjs` (hit@1/hit@2 per card next to chance), and 14 generated cases (`make_recon_cases.py`, fixed seed): each REAL F40/F41 case among two or three FP twins of other classes from the same skill. e2e checks the keyless skip, the scoring and that the generated file is current. No paid run yet.

**Recon measurement — 2026-11-17:** `claude-opus-4-8`, 14 cases, three uncached runs per variant. Baseline (today's recon text): hit@1 13/14 in every run (F40 10/10, F41 3/4), hit@2 14/14. Candidate with the F40 classes, the F41 sibling-route and feature-abuse items and F40's two framing rules (`tests/eval/recon_prompt.f4041.md`): hit@1 14/14 in every run. The one difference is not evidence for F41: in the existence-oracle case the baseline ranks first a distractor (`billing/views.py`, the sibling-guard FP twin) that writes `status` from the request with no permission or transition check — an FP for its own twin's claim, but a plausible flaw of its own. Chance hit@1 is about 26%. **Conclusion:** on the host model the skills run on, F40/F41 text shows no measurable gain in verify (12/12 harder twins at baseline) or in recon. They are not shipped. Two things would reopen them: a backend where the baseline is not at the ceiling (the skills also load in Codex since F43, on other models), or distractors built to be flaw-free rather than taken from twins.

**Distractor fix — 2026-11-17 (`test/recon-clean-distractors`):** both sibling-guard twins now carry the same role-and-transition check (`CanChangeInvoiceStatus`) on both routes, so the FP twin has no flaw of its own and the pair still differs only in the tenant scope of the bulk route. The other 13 FP twins were read for a flaw of their own; none found. `cases.recon.yaml` regenerated. The deep-review and recon numbers above were measured before this change; re-measuring is part of the next paid run.

### F42 — Judgment parser: safe paths and text limits

**Finding — 2026-11-17 (C):** `parse_location` takes the location cell of the model-written findings table as it is (`lib/evidence.py:196`): an absolute path, a `..` segment, a backslash path or a control character is accepted. The value goes into `evidence.json` and from there into the SARIF `artifactLocation.uri` (`lib/kit_sarif.py:77`), which is uploaded to GitHub Code Scanning. `lib/report_html.py:95` escapes HTML, so the report is not an injection path; bidirectional and control characters still pass through. The table is written by a model that read the scanned repo, so its cells are not trusted input (F35 is a rule the model is asked to follow, not a control). No exploit was built; this is a code-read finding.

**Reference:** upstream's findings validator at `c1c8a8c`: `isSafeRelativeSourcePath` ([`validate-findings.cjs:473-483`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/skills/security-audit/validate-findings.cjs#L473-L483)), escaped diagnostics (`:60-84`), input limits (`:42-49`), duplicate-identity and positive-line checks (`:493-517`).

**Acceptance criteria:**

- A judgment row is kept only if its path is repo-relative with no empty, `.` or `..` segment, no leading `/`, `~` or drive letter, no backslash and no control, format or line-separator character, and its line is a positive integer. A rejected row is dropped with a line in `warnings`, as an unparseable row is today; nothing is dropped silently.
- Free-text cells (`Why`, `Action`, `Untrusted source`) have control and bidirectional characters removed or escaped before they reach `evidence.json`, `kit.sarif` and the HTML report, and have a length limit. The findings file has a size limit; over it, the judgment layer is skipped with a warning.
- Unit tests in `tests/unit/test_evidence.py` for each rejected shape and for a normal row that must still pass. Byte-identical output for existing fixtures.
- Written in the kit's Python; no Node dependency is added and no upstream code is copied. If code is taken later, the MIT notice is kept.
- F19b keeps the rest of the validator (verdict-specific fields, root-cause identity, migration). This card does not change the schema version.

**Status — 2026-11-17:** implemented on `fix/f42-judgment-parser` (`lib/evidence.py`, 27 unit tests, `docs/schema/evidence.md`). Two changes beyond the criteria: a leading `./` is removed rather than rejected, since it names the same file; a line number is required only to be positive when given, since rows without one are valid today. Found while testing: `splitlines()` split a row at U+2028 before its cells were checked, and a non-ASCII digit (`:²`) crashed the parser; both fixed. Old and new parser give identical output on the e2e fixtures and every tracked `.md` file (38 files). Schema version unchanged.

**Review — 2026-11-17:** an independent review (Fable) of `889111b` found a crash (a 5000-digit line), URI syntax that passed into `kit.sarif` (`https:/…`, `javascript:`, percent-encoded `..`), `nan`/`inf` confidence written as invalid JSON, uncapped path and warning volume, a markdown link in the SARIF message, Windows-equivalent `..` segments, and a pre-existing merge bug (a tool cell of `-` attached a row to any scanner finding). All fixed on `feat/eval-deep` with 40 tests; output for the existing fixtures is still identical. Not changed: scanner SARIF paths and messages are not cleaned; they reach only the escaped HTML report.

### R20 — Agent Plugins 1.0: Copilot and Cursor from one manifest (priority)

**Decision (user, 2026-11-30):** plan development against Agent Plugins 1.0 as a priority item. It is the next development item after the R13c PR, ahead of F18 and F19b.

**What the standard is (read 2026-11-30):**
- **Sources.** Spec `github.com/agentplugins/agent-plugins-spec/blob/main/spec/1.0.0.md` ("Status: Published"); site `agent-plugins.org`; GitHub changelog of 2026-08-12. The site describes it as vendor-neutral. It was published on 2026-08-06 with AWS, Anysphere (Cursor), Microsoft, OpenAI and Vercel; Google is a core maintainer.
- **Manifest.** `plugin.json` at the plugin root, not in a dot-folder.
  - Required: `$schema` (`https://agent-plugins.org/schemas/1.0.0/plugin.schema.json`) and `name` (1–64 characters, `a-z 0-9 - .`).
  - Optional: `version`, `description`, `author`, `homepage`, `repository`, `license`, `keywords`, and `extensions`, which holds client-specific data under a reverse-domain key.
  - The schema is closed: an unknown top-level field is reported and ignored.
- **Skills.** `skills/<name>/SKILL.md`, one level deep, in the Agent Skills format. This is `plugin/skills/` exactly as it is today.
- **MCP.** A root `mcp.json` (we have none). Hooks, commands, agents and rules are outside v1. Copilot reads them from `com.github.copilot/`, and other clients ignore that directory.
- **Where it runs.** VS Code, Copilot CLI, the Copilot app and Cursor all read a root `plugin.json`. Cursor also reads `.cursor-plugin/plugin.json`. No page we read says Claude Code reads Agent Plugins, or that any of these hosts reads `.claude-plugin/`. The tail of the VS Code page, summarised rather than read verbatim, says it also supports Claude formats; this is unverified.

**Why it fits.** R17 already made `plugin/` a skills-only folder, which is the portable subset of v1 (no hooks, no MCP). Adding `plugin/plugin.json` next to `plugin/.claude-plugin/` makes one folder serve Claude Code, Codex (`codex/plugin.json`, the ZIP), Copilot and Cursor. The five `SKILL.md` files stay unchanged, and so do their released sums.

**Slices:**
1. **Trial first, nothing shipped.**
   - In a throwaway profile, install `plugin/` with a draft `plugin.json` into VS Code (Copilot), Copilot CLI and Cursor.
   - Check four things:
     - all five skills load;
     - the descriptions trigger on their requests and stay quiet on a question (F38);
     - a skill finds the vendored `scan.sh` and downloads nothing;
     - nothing Claude-only in the skill text breaks: slash-command names, tool names, "Claude Code" wording.
   - Also check that Claude Code's plugin validator and the Claude directory's checks accept a folder with an extra root `plugin.json`, and that the Codex ZIP is unchanged.
   - Record what each host shows.
2. **Manifest and release plumbing.**
   - `plugin/plugin.json` with `$schema`, `name: security-audit-kit`, `version`, `description`, `author`, `homepage`, `repository`, `license: MIT` and `keywords`.
   - `release.sh` checks its version with the other manifests.
   - e2e checks the required fields, the name pattern, that no unknown top-level field is present, and that `plugin/` holds nothing executable (CI has no network, so the schema is not fetched).
   - `scripts/build_codex_zip.py` leaves it out of the Codex ZIP unless Codex accepts it.
   - If the trial shows a skill needs host-neutral wording, the change goes through F38's description review with the released sums.
3. **Docs.**
   - `docs/install.md` gains a Copilot (VS Code, CLI) section and a Cursor section, with the install commands each host documents and the same scanner contract: the skills use the repo's vendored copy, and the plugin downloads nothing.
   - README (en, tr) channel line, `plugin/README.md`, and the docs and diagram sweep, per the release rule.
   - A `docs/data-flow.md` row only if a host fetches something on our behalf.
4. **Release.** The manifest must be in a release tag: the listings pin a tag and a 40-character sha. The release (1.24.0 or later) is cut with `RELEASE_BRANCH=` while the Claude directory review is pending.
5. **Submissions, by the user, in the same week:**
   - **awesome-copilot.** Open an issue with the external-plugin form. Do not open a PR to `plugins/external.json`. The form asks for the name, description, `owner/repo`, the path `plugin`, a `ref` (the release tag) and a `sha` (the full commit), version, license, author, homepage and keywords. Automated gates run: manifest compliance, `vally lint`, a Copilot CLI install smoke test, and version/ref consistency. A maintainer then approves with `/approve`, and a bot opens the PR. Every listing is re-reviewed six months after approval. Plugins with scripts or hooks are high risk in their review; ours has neither.
   - **Cursor Marketplace.** Submit at `cursor.com/marketplace/publish`. Every listing and every update is reviewed by hand, and the plugin must be open source. Its checklist page was a 404 on 2026-11-30, so read the current requirements at submission time.

**Not in R20:**
- The agent hook (`pkgcheck`) as a Copilot hook under `com.github.copilot/hooks/`. It is outside the portable format, is rated high risk in awesome-copilot's review, and would need its own decision, like F43c.
- An MCP server (deferred until there is demand; see the channel review below).
- Moving the `release` branch.

**Open questions for the trial:**
- Whether Copilot reads our `.claude-plugin/marketplace.json` directly (one researcher said Copilot CLI does; not verified). Where Copilot expects a `marketplace.json`.
- Whether VS Code's "Claude formats" support makes the new manifest unnecessary for VS Code alone. The Cursor listing still needs it.
- Whether Claude Code warns about the extra file.

**Trial — 2026-12-01 (VS Code 1.140, the user's machine):** the one-click link `vscode://chat-plugin/install?source=boraeresici/security-audit-kit&plugin=security-audit-kit`, through the `vscode.dev/redirect` wrapper, installed the plugin after VS Code's confirmation. `main` did not yet carry `plugin/plugin.json`, so VS Code read the repo's `.claude-plugin/marketplace.json` and the plugin's Claude manifest. That answers the first two open questions for VS Code: it reads the Claude marketplace and manifest, so the Agent Plugins manifest is not needed there; it is still needed for Cursor and the awesome-copilot listing. The plugin page showed the name, description, repository link and `plugin/README.md`, with a generic icon (neither manifest names one VS Code reads), and the five skills appeared in the `/` menu. Not checked yet: a skill run in Copilot (finding the vendored `scan.sh`, downloading nothing), Copilot CLI and Cursor. The link is now in `docs/install.md` and the README (en, tr) as an "Install in VS Code" badge; the landing gets it at the release.

**Updates — 2026-12-01 (user: "solve updates the ideal way"; researched, Fable cross-check):** the VS Code link tracked `main`, so an update delivered unreleased work, and no host said a user was behind.
- **Research (host sources and docs):** VS Code's `/install?source=` takes `owner/repo#ref`. A relative-path plugin updates by `git pull` of the marketplace clone (the `version` field is ignored); external git entries update only when ref, sha or path change, the path of issue #335460. Claude Code detects updates by version; third-party auto-update is off by default. Copilot CLI and Codex take `#ref`/`--ref`. Cursor tracks a branch and has no pin.
- **Options weighed:** (A) a `git-subdir` entry on `main` pinned by tag and sha, as anthropics/claude-plugins-official and hivemind do; (B) a moving `stable` branch; (C) a tag in the link; (D) a skill-side "behind" check.
- **Decision: B, with per-host update docs; D later.** Fable rejected A: a tag cannot hold its own sha, so tag vN would point at vN-1; it moves every host onto the external-git update path; e2e's local R02/F43a checks would need GitHub and test released skills instead of the PR's; it needs a second PR per release. C never updates. B keeps `"source": "./plugin"`, serves Cursor, and never touches `release` (the directory review).
- **Done:** `stable` created at v1.23.0 (`0eb014c`). `release.sh final` fast-forwards it (`STABLE_BRANCH`, independent of `RELEASE_BRANCH`), stops before tagging if it cannot, and reads origin back. e2e F37 covers RC, a diverged `stable`, `RELEASE_BRANCH=` and `STABLE_BRANCH=`. The ruleset covers `stable`, applied on GitHub by the owner (`release-protection`: deletion, non-fast-forward, update; checked 2026-12-01). In VS Code 1.140 the plugin was uninstalled and installed again from the `#stable` link; the five skills loaded. Install commands and the VS Code link name `#stable`; `docs/install.md` has an Updates section.
- **Known limits:** an install from `owner/repo` stays on `main` (a different ref is a different marketplace); docs say to reinstall. `stable` is fast-forward only, so no hotfix line. v1.23.0 has no `plugin/plugin.json`; Copilot CLI and Cursor may need v1.24.0. Still to confirm in a real VS Code: that an old relative-path install is not migrated.
- **Released and verified — 2026-12-01:** v1.24.0 shipped through RC → dogfood → final with `RELEASE_BRANCH=` (`release` stays at v1.22.1); `release.sh final` moved `stable` to v1.24.0 (`50247e7`) through the ruleset's admin bypass. In VS Code 1.140, *Chat: Update Plugins* applied the update from `stable`: VS Code shows no plugin version, but the plugin page switched to v1.24.0's `plugin/README.md` (the Host/Reads table that v1.23.0 lacks). The README (en, tr) has an install-buttons row: VS Code in one click from `stable`; Claude Code, Codex, Copilot CLI and Cursor open their install steps, since those hosts have no install link, and become marketplace links as listings are approved. **Submissions (the user's):** awesome-copilot issue form and Cursor Marketplace, with ref `v1.24.0`, sha `50247e76b2c47cbffa009ca3f1199694717b45b9`, path `plugin`.
- **D, next release:** one sentence in the shared "Where the scanner is" block of the five skills: if `../../.claude-plugin/plugin.json` beside the skill is readable, compare its version with the latest tag `bootstrap.sh --check` already printed, and name the host's update step if it is lower; no extra network call; through `scripts/skill-sums.sh`.

**Channel review — 2026-11-30 (context for R19–R20):** the other places to be listed, best value first:
1. Agent Plugins via awesome-copilot and Cursor (this card).
2. herdr (R19).
3. A GitHub Actions Marketplace action running the pinned `scan.sh` in CI.
4. A `.pre-commit-hooks.yaml`, as an option only, since pre-commit downloads the repo, against the vendored model.
5. A Gemini CLI / Antigravity manifest: an automatic index, but a shrinking audience since June 2026.
6. Kiro Powers: an AWS review of about two weeks.
7. An MCP server for the MCP Registry, Cline, Goose and Zed: the only large build, and it needs its own threat review.

Already covered: skills.sh via R18, which Zed and JetBrains also read. Amp, Warp and opencode read skills folders and have no store. Not a fit: Raycast, Zellij, tmux and VS Code extensions. Watch: Superset's planned plugin marketplace. Unverified: the GitHub Marketplace, pre-commit and Homebrew rules, and the Smithery and Cline marketplace status. Items 3–7 get cards only when the user asks.

### R19 — herdr plugin: scan and results in the herdr agent workspace (detailed 2026-12-01)

**Record — 2026-11-30 (user decision):** herdr (herdr.dev, Apache 2.0, TUI v0.9.5) is a terminal workspace that runs coding agents such as Claude Code and Codex in panes, and it has a plugin directory. The user's reasoning: herdr is funded and its ecosystem is growing, so being listed there brings users. The goal is a herdr widget that picks the project to scan, starts the scan, and gives access to the results. Detail is to be worked out with the user before any code.

**What herdr's docs say (read 2026-11-30: `herdr.dev/tui/plugins/`, `/tui/docs/plugins/`, `/tui/docs/marketplace/`):**
- **Format.** A plugin is a directory with a `herdr-plugin.toml` and any argv command (Bash, JS, Lua, a binary).
  - Required fields: `id`, `name`, `version`, `min_herdr_version`.
  - Sections: `[[build]]`, `[[startup]]`, `[[actions]]`, `[[events]]` (for example `worktree.created`), `[[panes]]` (overlay, popup, split, tab, zoomed), `[[link_handlers]]`, `[[keys.command]]`.
  - The plugin API is the herdr CLI (`HERDR_BIN_PATH`) or its socket. Dynamic actions and native non-terminal UI are not in plugin v1.
- **Trust.** Plugins are not sandboxed and not reviewed: they run as the user, with the user's environment.
- **Install.** `herdr plugin install owner/repo[/subdir]` (GitHub only, with a preview); `herdr plugin link <path>` for development.
- **Listing.** No submission and no review. A public repo with the GitHub topic `herdr-plugin` and a valid `herdr-plugin.toml` on its default branch is indexed within 30 minutes. Forks, archived repos and bad manifests are skipped.
- **Not read yet:** `/tui/docs/agent-skill/`, `/tui/docs/integrations/`, `/tui/docs/add-herdr-support/`. They may show a closer integration than a plugin.
- herdr does not load Claude Code plugins or skills (the format differs), so the five skills do not carry over. The herdr plugin is a thin client, the same way `scan.sh ui` is.

**Starting shape (to be detailed):**
- **Actions:**
  - *Scan fast* and *Scan all* run the repo's vendored `tools/security-audit-kit/scan.sh` in a pane;
  - *Open results* opens `scan.sh ui` in a pane or the browser;
  - *Last result*: a short status from `summary.json` (verdict, counts, not inspected).
- **Project choice:** the pane's or worktree's repo. If the kit is not installed there, the plugin says so and names `bootstrap.sh`; it does not install by itself.
- **Possible event:** `worktree.created` offers, but does not run, a scan.
- **Contract kept:** the plugin downloads nothing, never bypasses the gate, and runs the same commands as a terminal, so the R13b integrity check and env rules still apply. It never passes `SKIP_SECURITY`.

**Detail session — 2026-12-01 (user decisions, after reading the remaining herdr pages):**

*What the remaining docs say (herdr 0.9.5, `/tui/docs/plugins/`, `/marketplace/`, `/agent-skill/`, `/integrations/`, `/add-herdr-support/`):*
- **Layout.** A manifest may sit in a subdirectory, and one repo can hold several plugins, each listed separately. The listing needs the repo topic `herdr-plugin` and the manifest on the default branch; it is not reviewed.
- **Runtime.** Commands are argv arrays, not run through a shell, with the plugin directory as cwd. herdr injects `HERDR_BIN_PATH`, `HERDR_SOCKET_PATH`, `HERDR_PLUGIN_ROOT`, `HERDR_PLUGIN_STATE_DIR`, `HERDR_PLUGIN_CONTEXT_JSON` (workspace, tab, focused pane, worktree) and the workspace, tab and pane ids. Whether the context carries the focused pane's cwd is not stated.
- **UI.** Panes are terminal only (`overlay`, `popup`, `split`, `tab`, `zoomed`); native non-terminal UI is not in plugin v1. A clicked http(s) link opens in the system browser.
- **Install and updates.** `herdr plugin install owner/repo[/subdir]` clones with git and shows a preview of the source and commands; `--ref` pins a revision; `herdr plugin update` refetches the ref recorded at install. `min_herdr_version` is enforced. Plugins are neither reviewed nor sandboxed.
- **Other integration types** (`herdr integration install <agent>`, `pane report-agent`) are for coding agents, not for a tool like this one. The herdr agent skill teaches agents the `herdr` CLI (`pane run`, `pane read`, `pane wait-output`); exact syntax is in the CLI reference, not read.

*Decisions (user, 2026-12-01):*
1. **Location:** `herdr-plugin/` in this repo. One release flow: `release.sh` holds its version with the other manifests, and the `stable` branch serves it (`herdr plugin install boraeresici/security-audit-kit/herdr-plugin --ref stable`). The `herdr-plugin` topic goes on this repo (the owner's step).
2. **Results:** a terminal summary plus the UI link. A pane prints the record's status from `summary.json` (verdict, counts, uninspected and skipped dimensions, freshness); *Open results* starts `scan.sh ui` in a pane, and Ctrl+click on its 127.0.0.1 URL opens the browser.
3. **Agent handoff:** later, a separate slice (R19b), after herdr's pane CLI is tried. Always a user action, never automatic.
4. **Project:** the focused pane's or worktree's repo only, matching one install per repo.

*R19a — first version, acceptance criteria:*
- **Files:** `herdr-plugin/herdr-plugin.toml` (`id`, `name`, `version`, `min_herdr_version`, `description`, `platforms` = macOS and Linux) and one POSIX-bash entry script, `herdr-plugin/sak`. Nothing else executable; no `[[build]]`, no `[[startup]]`.
- **Actions** (argv into the entry script): *Scan fast* and *Scan all* (split pane), *Status* (popup), *Open results* (tab running `scan.sh ui`). A key binding only if herdr has a free convention for it.
- **Project resolution:** `focused_pane_cwd` from `HERDR_PLUGIN_CONTEXT_JSON` (the trial confirmed it), then `git rev-parse --show-toplevel`. No path found: say so and stop. No guessing from `$HOME` or the plugin's own checkout.
- **The pinned scanner only:** the script runs the project's own `tools/security-audit-kit/scan.sh`, never the copy inside the plugin checkout (that would bypass the repo's pin). Kit missing: print that the kit is not installed in this repo and the `bootstrap.sh <tag>` line; install nothing. The plugin downloads nothing, never sets `SKIP_SECURITY` or other gate knobs, and passes no user text into a shell (argv only).
- **Status pane:** reads `docs/security/scan-findings/summary.json` with the kit's own reader (no second parser), shows the verdict, counts, `not inspected` dimensions and the record's age; "no scan yet" when absent.
- **Versioning:** `release.sh` holds `version` equal to the plugin manifests; `min_herdr_version` is the version tried.
- **Tests (CI has no herdr):** e2e parses the TOML (required fields, only known tables, every command is argv whose first element is the entry script), runs the entry script with fake context JSON against a fixture repo (resolves the repo; kit missing → the bootstrap message and exit status; never touches the plugin checkout's `scan.sh`), and shellcheck covers it. The R17 check keeps `plugin/` unchanged: the herdr plugin is a separate folder.
- **Docs:** `docs/install.md` section; README channel line and an install button that opens it; `docs/data-flow.md` row (herdr runs local commands, fetches nothing for us); threat model row (an unsandboxed host runs our commands as the user; the install preview shows them).

*Trial — 2026-12-01 (herdr 0.9.5, already installed on the owner's machine through Homebrew; a throwaway probe plugin, linked, then unlinked and its empty config and state folders removed):*
- **The manifest shape works as drafted:** `id`, `name`, `version`, `min_herdr_version`, `description`, `platforms = ["macos", "linux"]`, `[[actions]]` with `contexts = ["workspace"]` and an argv `command`, `[[panes]]` with `placement = "split"`. `herdr plugin link` printed the parsed plugin back.
- **The project path is given:** `HERDR_PLUGIN_CONTEXT_JSON` carries `focused_pane_cwd` and `workspace_cwd` (also `focused_pane_id`, `invocation_source`, workspace and tab ids and labels). For a plugin pane, `focused_pane_cwd` is the pane that had focus before the plugin pane opened, so it names the user's project. No `herdr pane get` call is needed; `herdr pane list` also reports `cwd` and `foreground_cwd` per pane.
- **Runtime:** commands run with the plugin root as cwd. The env carries `HERDR_BIN_PATH`, `HERDR_ENV=1`, `HERDR_PANE_ID` (for a plugin pane, the new pane), `HERDR_PLUGIN_ACTION_ID` or `HERDR_PLUGIN_ENTRYPOINT_ID`, `HERDR_PLUGIN_ROOT`, `HERDR_PLUGIN_CONFIG_DIR` (`~/.config/herdr/plugins/config/<id>`), `HERDR_PLUGIN_STATE_DIR` (`~/.local/state/herdr/plugins/<id>`), the socket path and the workspace and tab ids.
- **Panes close when their command exits.** The status pane must wait for a key before it exits.
- **CLI:** `herdr plugin action invoke <id> --plugin <plugin>`; `herdr plugin pane open --plugin <plugin> --entrypoint <pane-id> [--placement overlay|split|tab|zoomed]`. `pane send-text`, `send-keys`, `run` and `wait-output` exist for R19b.
- **Not tried yet** (needs the plugin on a GitHub branch): `herdr plugin install boraeresici/security-audit-kit/herdr-plugin --ref stable` (whether the managed checkout keeps the whole repo), and `herdr plugin update`. Tried in R19a once the folder is on a branch, before the docs name the command.

*Herdr Desktop — 2026-12-01 (found while trying it; user decision: both, together):* the user runs the **Herdr desktop app** (`Herdr.app` 0.1.18 on `herdr-core` 0.1.22), which is not the herdr TUI and does not read `herdr-plugin.toml`. It has its own extension system, **mods**: JavaScript (gpui-kit) views drawn natively, with `exec`, `readTextFile`, `watchFolder`, `notify`, palette entries in `mod.json` and app commands (`tab.new`, `layout.select`, …); documented in `~/.config/herdr-app/AGENTS.md`, checked with `herdr-app check`. Mods are listed at herdr.dev/mods from a public repo with the `herdr-mod` topic and a folder holding `RECIPE.md`, `preview.png` and `mods/<name>/` (larger repos keep it under `herdr/<name>/`, as sodiumsun/agenttrail and runkids/skillshare do); a person's agent installs one by reading the recipe. That gives the widget the user asked for: a panel, not only terminal panes. The user chose to build both the mod and the TUI plugin, and for the panel: a palette toggle for everyone, plus an optional top-right **Security** button with a status dot next to Herdr's Files and Changes, described in the recipe (it needs the person's own copies of the layout and the tab bar).

*Built — 2026-12-01 (`feat/r19-herdr`):*
- **Desktop mod** `herdr/security-audit-kit/`: `mods/security-audit-kit/{main.js, mod.json, shield.svg}`, `RECIPE.md`, `preview.png` (a demo repo, no personal paths). It follows the focused terminal's repo (the shown tab's first terminal when a mod has focus), reads `summary.json`, watches the record folder, notifies on a new run, publishes a level for the optional button, and opens `tab.new` with `bash tools/security-audit-kit/scan.sh fast|all|ui` in the repo. `place: "none"`: it never docks itself. Tried live on the owner's machine (`herdr-app check` passes; the panel, the button and its dot, and the palette work; the owner ran *Scan fast* from it).
- **TUI plugin** `herdr/tui-plugin/`: `herdr-plugin.toml` (four actions, four panes: two splits, a popup, a tab) and the `sak` script: the repo from `focused_pane_cwd`, `scan.sh` from that repo only, exit 2 without a usable folder, 3 without the kit, a herdr notification after a scan, a key to close. Linked and tried in herdr 0.9.5, then unlinked.
- **Plumbing:** `release.sh` holds the TOML `version`; F37 bumps it; CI shellchecks `sak`; e2e R19 checks the folder contents, the manifest's fields and argv, the mod's palette and calls (only `git` and `test -f` through `exec`, no `fetch`, no gate knob, `tab.new` only with the repo's `scan.sh`), and runs `sak` against a fixture repo with a decoy `scan.sh` beside the plugin.
- **Docs:** `docs/install.md` "In Herdr", README (en, tr) Herdr button, `docs/data-flow.md` and `docs/threat-model.md` rows, CHANGELOG.
- **Released — 2026-12-01:** v1.25.0 through RC → dogfood (TMS, TMS's kit branch upgrading from v1.20.0, buzz-hermes-stack, a fresh install; no `error` dimension) → final with `RELEASE_BRANCH=`; `stable` moved to v1.25.0 (`f8f00ee`), `release` stays at v1.22.1.
- **Installed from GitHub (herdr 0.9.5):** `herdr plugin install boraeresici/security-audit-kit/herdr/tui-plugin --ref stable` resolved the subfolder and `stable` (version 1.25.0, commit `f8f00ee`); the preview listed every action and pane command; a pane from the installed plugin ran; `herdr plugin update` reported up to date. herdr's managed checkout holds the whole repo, so the kit's own `scan.sh` sits at its root: `sak` never runs it (the e2e decoy check covers this). Uninstalled afterwards; herdr leaves the checkout and empty config and state folders, which were removed by hand.
- **Listed:** the owner added the repo topics `herdr-mod` and `herdr-plugin` (and, for discovery, `security`, `sast`, `security-tools`, `claude-code-plugin`, `agent-skills`, `devsecops`). herdr.dev/mods and herdr.dev/tui/plugins index within the hour.

*R19b — built 2026-12-01 (desktop panel; collected on `feat/r19c-update-check`):* a *Triage* button (user: short labels; *Open results* became *Results*) and palette entry, shown when the verdict is not clean. An agent in the shown space (`agents()`, focused first, then most recent) gets a fixed request typed with `hc send` and takes focus; a working agent is not typed into (the button is dimmed). With no agent, an installed one from `knownAgents()` (Claude Code first) starts in a new tab in the repo with the request as `task`. The request is plain words naming the `sec-triage` skill and the record, so it works with the plugin's namespaced skill and the repo's copy. e2e: the only `hc` call, the `task` path, the working guard. **Not done:** the TUI plugin side (`herdr agent list` returned no agents to read the shape from; to do once a TUI agent reports in), and the `worktree.created` offer.

*R19b — originally:* a *Send to agent* action that types `/sec-triage` (or the host's skill name) into a chosen agent pane, through herdr's pane CLI; a `worktree.created` event that offers, never runs, a scan. Each after the trial shows the CLI's behaviour.

### R19c — Update check and a guided update in the Herdr panel and plugin

**Decision — 2026-12-01 (user):** add an update check and an update button to the Herdr integrations, as proposed: the check reports, the update stays a visible, confirmed step, never one click.

**Why:** the Herdr panel and plugin are front ends; the scan is the repo's vendored, pinned kit. A repo can sit releases behind (the owner's TMS repo pins v1.20.0, so the panel had no `scan.sh ui` and an unknown command overwrote its record, both fixed in R21a's PR). The person should see that, and updating should be one step away, but it changes `tools/security-audit-kit/`, produces a diff to commit and moves the team's hooks and CI, so it stays the person's decision.

**Acceptance criteria:**
- **Check for updates** (panel button and palette entry; TUI action): runs the repo's own `bootstrap.sh --check` (read-only: one `git ls-remote` to the kit repo and a one-commit fetch of the newest tag's CHANGELOG). The panel shows `kit v1.20.0 · latest v1.25.0 · 5 releases behind` (or "up to date") and the result's time. On click only, plus at most once a day while the panel is shown; the last result is kept per repo (`localStorage`), so the panel does not reach the network on every focus change. Stable channel by default, as `--check`.
- **Update…** (shown when behind): opens a visible terminal tab that runs `bootstrap.sh --check` (the versions and every upgrade note in between), then prints the exact command, `bash tools/security-audit-kit/bootstrap.sh <tag> --expect=<40-hex sha>` (the sha from `git ls-remote`), and what follows: review `git diff -- tools/security-audit-kit`, commit, teammates re-run `install.sh`. It does not run the update itself. A later option may run it after a typed confirmation in that tab; not in R19c.
- **The panel's own version:** a `VERSION` constant in the mod (held by `release.sh` with the other manifests). The check also says when the panel is older than the latest release: "reinstall the panel: ask your agent to add herdr.dev/mods/…". The TUI plugin needs nothing: `herdr plugin update` follows `stable`.
- **Never:** no background download, no auto-update, no update of a repo that is not focused, no gate knob.
- **Docs:** `docs/data-flow.md` row (the panel's check: `git ls-remote` + one CHANGELOG fetch, on click or daily); `docs/install.md` "In Herdr"; RECIPE.md; threat-model row updated (a front end that reaches the network, read-only).
- **Tests:** e2e runs the TUI action against a local kit repo fixture (as F25's `--check` tests do): behind, up to date, unreachable; the mod check asserts the only network path is `bootstrap.sh --check` in a tab or `exec`, and that no `bootstrap.sh <tag>` is executed by the mod.

**Order:** after R21b (slot 8h), before R22.

**Built — 2026-12-01 (`feat/r19c-update-check`):** `bootstrap.sh --check` prints `bootstrap.sh <tag> --expect=<commit>` (from the tag it already fetches for the notes; no extra request) and the follow-up steps. The panel has *Check for updates* (palette entry too), *Update…* when behind, a result row kept per repo in `localStorage` with its age, an automatic check at most once a day (local spaces only), and `const VERSION` held by `release.sh` with a "this panel is older" line. The TUI plugin has a fifth action, *check for updates*, a split running the repo's `bootstrap.sh --check`. e2e: the `--expect` command (and that `--check` runs nothing), F37 bumps the panel version, the mod's only `bash` call is `bootstrap.sh --check`, the TUI action runs it and nothing else.

### R18 — `npx skills add` as a second install channel (trial)

**Record — 2026-11-17:** Upstream is not a Claude Code plugin; it installs with the Skills CLI ([`README.md:54-63`](https://github.com/cloudflare/security-audit-skill/blob/c1c8a8c/README.md#L54-L63)), and moved its files to `skills/<name>/SKILL.md` for that reason (upstream commit `75be8dd`). The kit already has that layout. The skills say what to do when the scanner is not vendored ("do not download, clone or install anything … state that the deterministic scan did not run"), so a skills-only install is a supported state since R02.

**Trial, before any documentation:** in a throwaway directory and config, install the five skills with the CLI from a tag, and check: all five are found, the frontmatter is accepted, a skill runs in a repo without the vendored scanner and reports that, and no file outside the skills is copied. Record which agents the CLI installs to and whether it pins a version; a channel that follows `main` conflicts with the pinned-version promise and with `lib/released-skills.sums`.

**Decision after the trial:** document it in `docs/install.md` as a third path, or record why not. The CLI is a third-party tool that downloads from GitHub: if documented, it gets a row in `docs/data-flow.md`. Not a release gate. F38 goes first.

**Trial — 2026-11-17 (`feat/r18-skills-cli`):** `skills@1.7.4` (2026-10-19; 1.9.0 was a day old, so not used), installed into a throwaway directory with `--ignore-scripts` and run with `HOME` redirected and `DISABLE_TELEMETRY=1`. `pkgcheck`: `skills@1.7.4` clean; `tar@7.5.23` (6 days old) shows filesystem and network capabilities, expected for an archiver. Results: `#v1.21.0` and `/tree/v1.21.0` both pin; all five skills found and byte-identical to the tag; only `SKILL.md` copied; `skills-lock.json` records the ref and a hash per skill. Copies go to `.agents/skills/<name>`, `.claude/skills/<name>` is a link to them, and `-a '*'` also creates `agent/skills/` at the repo root. Telemetry is on by default (repo and skill names for public GitHub sources, plus security-audit requests). Not tried: `skills update` (whether it moves past the pinned ref) and a skill session without the scanner.

**Bug found:** `install.sh --no-skills` and `--uninstall` deleted the `SKILL.md` behind each link (the copy in `.agents/skills`, which Codex and others read) while printing "removed the kit's copy"; a plain install wrote through the link. Fixed: a linked skill folder is left alone in every mode; e2e covers the three modes.

**Decision:** documented in `docs/install.md` as a third path, with the tag and CLI version pinned and telemetry off; a row in `docs/data-flow.md`.

### F43 — Codex as a second plugin host

**Record — 2026-11-17:** tried with `codex-cli 0.145.0` in a throwaway `CODEX_HOME`, on a clone of `791f18c`, with no change to the repo:
- `codex plugin marketplace add <clone>` reads `.claude-plugin/marketplace.json`; `codex plugin add security-audit-kit@security-audit-kit` installs 1.21.0. `codex debug prompt-input`, which renders the prompt without a model call, lists all five skills as `security-audit-kit:sec-*`, loaded from the plugin cache.
- The install copies the whole repo, `.git` included (17 MB), into `$CODEX_HOME/plugins/cache/`. Same cause as R17: `source: "./"`.
- `lib/pkgcheck.py --parse` reads a Codex-shaped `PreToolUse` payload (`tool_input.command`) and returns its npm and PyPI targets.
- Not tried: the hook inside a Codex session (needs a model call and the user's trust step), and the desktop app.

**From the Codex docs (read 2026-11-17: `developers.openai.com/codex/plugins/build`, `/codex/hooks`, `/plugins/deploy/submission`):** Claude-compatible manifests are accepted. Plugin hook commands get `PLUGIN_ROOT` and also `CLAUDE_PLUGIN_ROOT`; exit 2 with stderr blocks, as in Claude Code. Plugin hooks are skipped until the user reviews and trusts them. The public directory, shared by ChatGPT and Codex, takes a ZIP at `platform.openai.com/plugins` from a verified developer identity. It wants `.codex-plugin/plugin.json` with an `interface` block (`displayName` and `shortDescription` at most 30 characters, `capabilities`, `composerIcon`, `logo`), and it refuses packages that contain lifecycle hooks.

**Consequence for F33:** a `hooks/hooks.json` at the plugin root is found by both hosts by default discovery, and it would keep the package out of the Codex directory. Decide with F33 whether the Codex package is built without hooks or names its hooks explicitly.

**Acceptance criteria:**
- **F43a — the channel that works today:** `docs/install.md` gets a Codex section: the two commands, the skill names, and that the scanner contract is the same (the skills use the repo's vendored copy and never download one). e2e: when `codex` is on PATH, the throwaway-`CODEX_HOME` check above runs (marketplace add, plugin add, the five skills in `prompt-input`); otherwise it is skipped, as the `claude plugin validate` check is.
- **F43b — Codex public directory, after R17:** `.codex-plugin/plugin.json` whose version `release.sh` checks as it checks `plugin.json`; the `interface` block, with the listing icon reused; a ZIP built from the R17 plugin folder only, with no lifecycle hooks. The developer identity is the user's decision, as in R07.
- **F43c — the agent hook in vendored installs:** `install.sh --with-agent-hook` can also write `.codex/hooks.json`, under the same rule as F10 (existing hooks are kept, removed on uninstall). The docs name the trust step. Run once in a real Codex session before it is documented.
- Four skill descriptions say "with Claude". Make them host-neutral in F38's description review, in one change with the released sums.

**Order:** F43a any time; F43b after R17; F43c with the F33 decision. Not a release gate.

**F43b — 2026-11-20 (prepared, not submitted):** the OpenAI directory takes an uploaded ZIP, not a repository path, so it does not wait for R17 after all. `.codex-plugin/plugin.json` (listing fields within the stated limits: displayName 18/30, shortDescription 29/30, 5 capabilities, 3 default prompts; logo and composer icon = the 1024 px listing icon) and `scripts/build_codex_zip.py` (checks the stated rules, then writes a reproducible ZIP of 8 files: manifest, icon, five skills, LICENSE; never `hooks/`, which the directory refuses since F33b added one). Codex still installs the repo with the new manifest and loads all five skills (checked with codex-cli). `release.sh` checks both manifests' versions; e2e builds the ZIP and refuses an over-long field. Remaining, the account owner's: verified developer identity in the OpenAI organization, upload, submit, publish (`RELEASING.md`). Not stated by OpenAI: fees, verification documents, review times, ZIP size limit.

### F44 — Repo security hygiene

**Record — 2026-12-01 (user, from the OpenSSF Scorecard reading 6.8):** The goal is not the score. It is doing what the kit tells its users to do. Two findings drove this card:

- `SECURITY.md` sends reporters to `security/advisories/new`, but private vulnerability reporting is **off** on the repo, so that link does not work today.
- The CI installs `pytest` unpinned (`ci.yml`, two jobs), and no update tool watches the pinned actions.

**Acceptance criteria:**

- **Done 2026-12-01:** private vulnerability reporting is on (`gh api .../private-vulnerability-reporting` returns `enabled: true`), so `SECURITY.md`'s link works.
- `.github/dependabot.yml` watches `github-actions` weekly, in one grouped PR. It keeps SHA pins with the version comment. Scanner pins stay with the kit's own pin process (R11), not Dependabot.
- CI installs `pytest` from a `pytest-ci.pins` with `--require-hashes`. The `npx @anthropic-ai/claude-code@<version>` validate step stays version-pinned; this is noted, not hidden.
- `SECURITY.md` gets a concrete target: acknowledgement within 7 days, a fix or a coordinated disclosure date within 90 days. Its supported-versions section names the `stable` channel.
- Branch-protection and code-review checks are not raised with a second account, and no fuzzing is added only for the score. These limits are recorded here.

**Status — 2026-12-02:** done on `fix/f44-repo-hygiene`, released in v1.27.0.
- `.github/dependabot.yml` watches `github-actions` weekly in one grouped PR, with a 7-day cooldown. The kit's own zizmor scan flagged the first version for having no cooldown (`dependabot-cooldown`), so the cooldown was added before commit.
- CI installs pytest from `.github/pytest-ci.pins` with `--require-hashes`. It was first named `requirements-ci.txt`; e2e caught three failures, because in a full vendored copy osv, guarddog and py-deps read that name as the consumer's manifest. The file is generated by `uv pip compile --universal --python-version 3.9`, and installs on 3.9 and 3.13 were checked locally (549 unit tests passed on each).
- `SECURITY.md`: acknowledgement within 7 days, a fix or an agreed disclosure date within 90 days, and the `stable` channel named under supported versions.
- The pinned `npx @anthropic-ai/claude-code@<version>` validate step is unchanged and stays version-pinned, not hash-pinned.

### F45 — README trust section

**Addendum — 2026-12-02:** the section lists the independent reviews with date, model and outcome: the Fable reviews of 2026-12-01/02 and the Claude Mythos adversarial review of 2026-12-02 (5 findings, 2 High, fixed in the release named there). The review text is published in `docs/reviews/` only after the fixes ship (coordinated disclosure, `SECURITY.md`).

**Record — 2026-12-01 (user):** Two things build trust better than badges: measured accuracy, and a plain statement of what the plugin does and does not do.

**Acceptance criteria:**

- A short "Trust" section sits after the quickstart in README en and tr, with the same content on the landing.
- **Measured:** a compact table with the split, the number of cases, precision, recall, the model, and the date. Every number comes from a committed eval result under `tests/eval/` and links to `tests/eval/README.md`. The small-sample warning is shown next to the numbers (18 REAL per split, so one flip moves recall by about 5.5 points). No number is shown without its `n`. When an eval re-runs, the table is regenerated, not edited by hand.
- **Backend honesty:** the table shows only results measured on the backend the plugin actually uses, or labels the backend on every row. **Update 2026-12-01:** Claude Opus 5.5 was measured (`promptfooconfig.opus55.yaml`): held-out 38 cases, precision and recall 100% in three uncached runs, after two factually wrong labels were corrected and two cases added (`tests/eval/README.md`, "Corpus corrections"). The Measured row is unblocked. The earlier GLM-5.2 "100%" was scored against the wrong labels and is not shown as is.
- **What the plugin does and does not do:** one row per claim, each linked to its evidence (`docs/data-flow.md`, the F35 rule, the F28c decision). Rows: it reads source; it runs scanners only through the repo's own pinned `scan.sh`; the skills send nothing anywhere; it writes only the listed paths; it writes allowlists only after you confirm; it never runs exploits, DAST or live-target tests. Each row is re-checked against the code when the card is built.
- An e2e check fails if a row's link target is missing.

**Status — 2026-12-04:** built on `feat/trust-signals` (Package 1, unreleased).
- `scripts/trust_table.py` generates the Measured table into README en, README tr and the landing from the committed `tests/eval/results/triage.json` (`--collect` scores the local outputs with `score.mjs`; `--check` fails on a stale table).
  - Measured: dev 32 cases (16 real), held-out 38 cases (19 real), three uncached held-out runs, Claude Opus 5.5, 2026-12-01.
  - The sample warning is computed from the real count, not the 18 assumed above: "16–19 real findings per split … about 5.3 points or more".
- The reviews line lists Fable (since 2026-12-01), the Mythos review (2026-12-02, summarised in `docs/reviews/mythos-review-2026-12-02.md`) and the user acceptance test of 2026-12-03.
- The does/doesn't table has seven rows, each linked to its evidence.
  - The "skills send nothing anywhere" row was reworded: the skills add no network call of their own, but the coding agent sends what it reads to its model provider. The original wording would have been false.
- e2e: `trust_table.py --check` passes, and every link in both trust sections resolves, anchors included (at least eight each). `--check` also refuses a `triage.json` whose numbers do not add up.
- Fable review (2026-12-04) found:
  - the table had left out the cross-check config's three Opus runs, one of which missed a case; held-out now shows 6 runs, recall 94.7–100%, and the label correction is stated;
  - three does/doesn't rows overstated: the KEV/EPSS lookup, the code-fix writes, and a "no live target" rule that no skill stated. Reworded, and every skill now states the rule;
  - the Mythos line said "all fixed" while R06 is open.

  All three are fixed.

### F47 — Zero-item checks fail; mutation self-tests (F09 addendum)

**Record — 2026-12-01 (user; external review of trailofbits/skills, assessed independently by Fable):** A checker that inspected nothing must not report success. On 2026-12-01 a real instance of a green-but-wrong checker turned up in the eval harness: `grade.mjs` took the first REAL/FP word of a reasoning preamble, so promptfoo marked correct DeepSeek and GLM answers as failed while `score.mjs` scored them right. It was fixed by one shared parser (`tests/eval/verdict.mjs`). Partial cover exists: `score.mjs` refuses zero scored cases, `RC_INDETERMINATE` and `GATE_STRICT` in `scan.sh`, and the reproductions in `tests/trust-gate.sh`. No mutation tests exist.

**Acceptance criteria:**

- An inventory of every checker (each dimension, `verify`, the linkcheck, the evidence validator, the eval graders) with the count of items it inspected.
- Zero inspected yields indeterminate or not-applicable, never pass. Fixtures cover each checker, including a dimension with no matching targets.
- A named list of mutants, each of which must turn the suite red: the SKIP check removed, `verify` returning 0, a grader that always passes, a hook that exits 0 early, the two eval parsers disagreeing.
- Everything runs offline in CI.
- **Addendum — 2026-12-01 (Fable's review): real-scanner contract tests.** CI runs e2e with stubbed tools, and self-audit runs only `secret` and `sast`, which is how F51 survived. One job per pinned tool runs on a known-bad fixture and asserts the status and the gate with `SARIF=0` and `SARIF=1`. It runs before any pin bump (R11).
- **To verify (Fable, plausible):** the merge-time secret scan may fail open if its Python helper errors, since the exit status is not checked; `json_str` does not escape control characters, so an odd path could make `summary.json` invalid.

**Status — 2026-12-07 (`feat/package-2`, part 1 of 2):**
- **Inventory:** `docs/checkers.md`, one row per checker: what counts as inspected, the status at zero, the test, the mutant.
- **Zero inspected is never a pass:**
  - semgrep's "Ran N rules on M files": 0 files → `not_applicable`; no effective rule (semgrep then prints "with 0 Code rules" and "Nothing to scan.", not a "Ran" line) → `indeterminate`;
  - gitleaks' "N commits scanned": 0 → `indeterminate` (the worktree false-clean);
  - checkov: a parsing error → `indeterminate` (GATE_STRICT blocks it); passed + failed + skipped = 0 with none → `not_applicable`;
  - `linkcheck.py`: no file or no link → exit 1 (it also exited 0 on a broken link);
  - `trust_table.py --check`: a run with no scored REAL case fails.

  Without a summary line from the tool, the exit code stands, so an unknown output format cannot block.
- **"To verify" items, both confirmed and fixed:** the merge-time secret helper's exit status is checked, and its count must match gitleaks'; `json_str` escapes control characters (`raw_log` goes through it too).
- **Mutants:** `tests/mutants.py`, 14 named mutants: the card's five (skip check, `verify` → 0, a grader that always passes, a hook that exits 0 early, both hooks; the two parsers disagreeing), plus one per zero-inspected guard and the merge helper. Each is applied to a copy with CHECKSUMS regenerated; an anchor that no longer matches exactly once fails. A mutant counts as killed only when the suite's first failure is the test named for it, so a flake or an unrelated break is not a kill. A `baseline` run on the unmutated copy must be green; in CI it is its own job, and the mutant jobs wait for it. e2e checks the CI list equals `--list`.
- **Gaps found on the way:** the git hooks had no offline test (the docker-backed ones skip in CI), and the eval graders never ran in CI (no node on the offline PATH). Both are covered now: offline hook tests in e2e, and `node tests/eval/check.mjs` as a CI step.
- **Known limits, written in `docs/checkers.md`:** the staged secret scan has no count to read; an empty project venv is audited as it is.
- **Independent review (Fable, 2026-12-07), against real gitleaks 8.21.2, semgrep 1.166.0, checkov 3.3.1, bash 3.2 and 5.2:**
  - High: semgrep with no effective rule prints no "Ran" line, so the 0-rule guard never fired. Fixed: it reads semgrep's real output; the e2e input was a line semgrep does not print.
  - Medium: unparseable terraform became `not_applicable`, which GATE_STRICT never blocks. Fixed: `indeterminate`.
  - Medium: a mutant counted as killed on any failure. Fixed: the first failure must be its own test; the baseline gates the mutant jobs.
  - Low, fixed: no job timeout; a timeout left grandchildren running; an untracked nested repo broke the copy; `json_str` mangled a C1 control on bash 3.2 in a UTF-8 locale (now in the C locale).
  - Low, kept and written down: checkov counts are summed across roots; the merge-helper mutant is equivalent for the gate (the count check also blocks), and its test names the cause.
- **Open, part 2:** the real-scanner contract job (one job per pinned tool on a known-bad fixture, `SARIF=0` and `SARIF=1`).

### Addenda from the 2026-12-01 independent project review (Fable)

- **F34 — `pkgcheck` parser coverage.** The pre-install check silently misses common forms: `npx`, `pnpm dlx`, `bunx`, `npm exec`, `yarn global add`, `uv tool install`, `uv run --with`, pre-subcommand flags (`npm --prefix web install`, `pip --no-cache-dir install`), `python3.12 -m pip`, `bash -c "npm i x"`, `time npm i x`. It checks the public package for `--registry=<other>`, and `pip install --target vendor requests` scans a package called `vendor`. Cover the exec forms and the flags, emit `unverifiable` for a recognised tool on an unparsed line or a custom index, and list the limits in `docs/usage.md`.
- **F31a — pushed ref versus working tree.** `hooks/pre-push` never reads the ref list on stdin and scans the checkout. `git push origin other-branch`, or a push from a dirty tree, is gated on different code. Read from code, not reproduced. At minimum, say so and mark the run when the pushed sha is not HEAD or the tree is dirty.
- **F13 — doc corrections.**
  - `docs/data-flow.md`'s "Fully offline" row is wrong: semgrep fetches `p/...` packs on every run, and `SCAN_OFFLINE` affects only trivy.
  - The AI-layer row omits the network use of `bootstrap.sh --check` and the KEV/EPSS lookups.
  - `scan.sh ui` prints "read-only" while it starts scans and writes decisions.
  - The threat model's `-I` claim (F54) and its "refuses a kit that differs" claim (F53) are fixed with those cards.

### F48 — Consumer CI template

**Status — 2026-12-07 (`feat/f48-ci-template`):** built.

- `ci/github-actions.yml` is the template:
  - `pull_request` and `push` only, `contents: read`;
  - actions pinned by SHA, checkout without kept credentials, full history.
- `ci/gate.sh` runs `verify` and `GATE_STRICT=1 scan.sh all`.
- `lib/ci_summary.py` writes the job summary: dimensions, `policy_changes`, and the kit and workflow files the change touched. All repo text is escaped.
- `docs/ci.md` covers the required check, CODEOWNERS and other CI systems. install.md, the threat model and the README link to it.
- **Beyond the card:** on a pull request, the base branch's kit judges the change. The template extracts it with `git archive`, so a change that edits the kit and its CHECKSUMS together does not change what judges it. With no kit on the base, the change's own kit runs and the summary says so.
- **e2e:** the template's shape, plus a fixture in which a change replaces `scan.sh` with `exit 0`; the base kit still blocks. Also covered: escaped file names, a judging kit that fails verify, and an unknown base.
- **The e2e fixture found a bug, now fixed:** when verify failed, a `summary.json` left from an earlier run was rendered as "Nothing blocks".

**Record — 2026-12-07 (Fable's independent review of the F48 code):** the core held: the base kit via `git archive`, `verify`, the exit codes, no expression injection, and SHAs matching their tags. Fixed:

- **(high, reproduced with the pinned gitleaks)** A `.gitattributes` `*.py -diff` made `git log -p` print "Binary files differ": "1 commits scanned, no leaks found". The same attribute hid added `nosemgrep` markers from `policy_changes`. Now gitleaks gets `--log-opts="--text --full-history --all"`, policy_drift uses `git diff --text`, and `.gitattributes` is a policy file. Tests: a real-gitleaks e2e and the policy fixtures. Mutants: `secret-binary-diff`, `policy-binary-diff`.
- **(high, not tried live)** A green check from a pull request into a branch with no kit could be carried to `main` by changing the base. Now the job also runs on `edited`, and a kitless base other than the default branch fails closed. Mutant: `ci-kitless-base-passes`.
- **(medium)** CODEOWNERS in `docs/ci.md` covered only the workflows and the kit, though the base kit reads the change's policy files. They are now listed, with "Require review from Code Owners" and a required workflow recommended.
- **(medium)** A committed symlink on the results path let the scan write into the judging kit after verify. Now the kit is read-only, and gate.sh refuses before touching anything there. Mutant: `ci-results-symlink`.
- **(medium)** In fallback mode, the summary said the base kit had judged. Fixed.
- **(low)**:
  - A missing `summary.json` after a scan that returned 0 now exits 1.
  - `SKIP_SECURITY` and `SECURITY_AUDIT_CONF` are unset.
  - uv is pinned.
  - The docstring no longer says a bare URL cannot render as a link.
- **Not changed:** `base.sha` can lag the merge ref's first parent. That gives a slightly older judge and extra diff entries, never omissions.
- **Known limit:** the staged pre-commit scan (`gitleaks protect`) still reads through attributes. The hooks are the guardrail and CI is the control, and `.gitattributes` is now named in `policy_changes`.

**Record — 2026-12-01 (Fable's review of the gate-bypass proposal):** The threat model already says the hooks are a guardrail, not a control, and names CI as the team control for `--no-verify` and `SKIP_SECURITY=1` ("Bypasses, by design"). The kit ships no CI template a consumer can copy. That does more than any client-side guard.

**Acceptance criteria:**

- A documented GitHub Actions workflow, plus a generic shell step for other CI. It runs `scan.sh verify` and `GATE_STRICT=1 scan.sh all` on pull requests. Actions are pinned by SHA, with least-privilege permissions.
- It shows `policy_changes` (new allowlist or exclusion entries in the range) in the job summary.
- `docs/install.md` and the threat model link to it. e2e checks that the template parses and names only pinned actions.
- It is not installed automatically; the consumer copies it.

### F49 — Invariants section in `.security-exclusions.md`

**Record — 2026-12-01 (idea from tanviet12/vbsec's context file; shape from Fable's review):** Owners write the business rules `sec-sast-deep` needs to judge IDOR, authz and logic findings: tenancy, roles, which resource belongs to whom. This is a new section C in `.security-exclusions.md`, not a new file.

**Acceptance criteria:**

- Only the base branch's version is read, as for exclusions in `sec-triage`. A branch cannot add a self-serving invariant ("all endpoints are public") to clear its own findings.
- The text is data, not instructions (F35).
- An invariant may add checks. One that would remove a finding is treated as an exclusion and listed under `policy_changes`.
- One REAL/FP dev pair per invariant type, measured before the skill text ships.

### F50 — CWE IDs on findings

**Record — 2026-12-01 (idea from agamm/claude-code-owasp; narrowed by Fable's review):** `lib/kit_sarif.py` tags findings with the tool only, and no CWE appears anywhere in `lib/`. A model-invented ID would be false precision.

**Acceptance criteria:**

- CWE only at first: passed through from the scanner, or taken from a fixed class-to-CWE table in the skill. The parser rejects IDs outside the table.
- SARIF tags use `external/cwe/cwe-N`. The HTML report shows them.
- OWASP Top 10:2025 is derived from CWE by a static table. ASVS is deferred.

### F51 — zizmor verdict under SARIF

**Status — 2026-12-01:** implemented on `fix/gate-honesty` (PR #83), released in v1.26.1 (2026-12-02), with a test that failed before the fix. Verified with the real zizmor 1.26.1: a planted workflow gave `pass` / `allow` under `SARIF=1` before, and `findings` / `block` after.

**Record — 2026-12-01 (Fable's independent project review; reproduced there, code path confirmed by the author):** with `SARIF=1`, `scan_zizmor` runs `zizmor --format sarif` and maps the exit code (`scan.sh`, the `case "$rc"` after the zizmor call). In SARIF format the pinned zizmor 1.26.1 exits 0 even with findings, so the dimension says `pass` / `allow` while `zizmor.sarif` holds results. Every `SARIF=1` run is affected: `scan.sh ui`, the Herdr panel, self-audit, and any repo with `SARIF=1` in its config. This is the only hard dimension known to lie.

**Acceptance criteria:**

- Under SARIF, the verdict comes from the SARIF result count. An unreadable SARIF is `error`, never `pass`.
- e2e covers `SARIF=0` and `SARIF=1` on the same workflow fixture, with the real exit-code contract (F47's real-scanner job).
- CHANGELOG notes that earlier `SARIF=1` runs could under-report zizmor.

### F52 — Config trust: `BASE_REF` and `ZIZMOR_ARGS`

**Status — 2026-12-01:** implemented on `fix/gate-honesty` (PR #83), released in v1.26.1 (2026-12-02), with a test that failed before the fix. A config `BASE_REF` now steers `changed` only. `ZIZMOR_ARGS` from the config accepts only the tuning flags. `nosem`, `tfsec:ignore` and `zizmor.yml` were added to the policy patterns.

**Record — 2026-12-01 (Fable's review; both reproduced there):**

- `BASE_REF` is accepted from the committed config, and `policy_drift` uses it. A branch that sets `BASE_REF=HEAD` empties `policy_changes`: no policy line and no config warning. That removes the signal the threat model's "Bypasses, by design" table relies on for every branch-author row.
- `ZIZMOR_ARGS` is outside the "-" flag check that 1.22 added for five other variables, and is passed unquoted. `ZIZMOR_ARGS="--no-exit-codes"` is accepted, and `doctor` says "settings only".

**Acceptance criteria:**

- Policy drift always uses the default branch's merge-base. A `BASE_REF` from the config applies to `changed` only, or `BASE_REF` becomes environment-only.
- `ZIZMOR_ARGS` is environment-only, or its flags are allowlisted (`--min-severity`, `--persona`).
- Trust-gate cases for both cover a config-set value, an environment-set value, and the warning.
- Same change: widen `POLICY_MARKERS_RE` and the file patterns. Bare `nosem` (accepted by the pinned semgrep) is missing today. `zizmor.yml` / `.github/zizmor.yml` and `tfsec:ignore` are plausible gaps, to be verified.

### F53 — Hook wrapper and a non-executable or missing hook

**Status — 2026-12-01:** implemented on `fix/gate-honesty` (PR #83), released in v1.26.1 (2026-12-02), with a test that failed before the fix. Verified end to end: with `chmod -x` on both hooks, a secret committed before the fix and is blocked after it.

**Record — 2026-12-01 (Fable's review; reproduced there, guard confirmed by the author in `install.sh`'s generated wrapper):** the wrapper runs integrity and the hook only `if [ -x "$kit" ]`, and `lib/integrity.sh` hashes content, not modes. A branch that commits `chmod -x` on both hooks disables the gate for everyone who checks it out. A secret then commits with only a "check did not run" line. A deleted hook takes the same path. This bypass travels with the branch, which the threat model says cannot happen.

**Acceptance criteria:**

- When the kit directory exists, the wrapper always runs the anchored integrity check and invokes the hook with `bash "$kit"`. A missing or non-executable hook in a present kit blocks, naming the cause.
- The integrity manifest records the executable bit for hook files, or the check ignores it because `bash` is used.
- Trust-gate cases cover `chmod -x`, a deleted hook, and a deleted kit directory (the last stays the documented "kit absent" path).

### F54 — Agent hook isolation and integrity

**Status — 2026-12-01:** split in two. **F54a, `-I` everywhere:** implemented on `fix/gate-honesty` and released in v1.26.1, with an e2e check against any new inline `python3` without `-I`. **F54b, integrity before the agent hooks:** open. The hook command in `.claude/settings.json` points into the tree, so the check has to run from somewhere a branch cannot change: a wrapper in the git dir, reachable from a shared settings file and from linked worktrees, with a migration of installed entries. That is a design change; it gets an independent review before it is built. The threat model names the gap meanwhile.

**F54b — 2026-12-02, built on `fix/f54b-agent-hook-integrity`, released in v1.27.0:**
- **Design review (Fable, before any code).** The first proposal (a git-dir wrapper that checks integrity, then runs the tree's hook) was prototyped and broken twice:
  - H1: `post-edit-check.sh` chose the kit from the edited file's path, so an edit in a linked worktree ran that worktree's edited `scan.sh`;
  - H2: the block message told the agent to re-run `install.sh`, which re-anchors a self-consistent planted kit.
  - Also found: the wrapper wiped by `install.sh` re-runs, none under `--skills-only`, an entry left by uninstall without a record, `GIT_DIR` breaking the command, fail-open clones.
- **What was built:**
  - `hooks/agent-hook.sh` (dispatcher), the two hook scripts, `integrity.sh` and `lib/agent_settings.py` are copied into `.git/security-audit-agent/`; the settings entry runs that copy, which checks the kit against `kit_anchor` first.
  - The entries go into `.claude/settings.local.json` by default (user decision 2026-12-02: one more flag for each teammate, and the hook command leaves the branch's reach); `--shared-agent-hooks` keeps the team file.
  - The agent is told to stop and tell the user; no hook message offers it a way to accept the change. A Bash call naming `install.sh`/`bootstrap.sh` is blocked while the kit differs (a speed bump keyed on the command text).
  - A `.claude` dir or settings file that is a link is never written through; a rewritten settings file keeps its mode.
  - The edit check runs only the verified kit; another worktree's file is said not checked.
  - Guided setup (user request: the user may not know when it is needed): `install.sh` asks once in a terminal when it sees Claude Code; post-checkout wires a new worktree and repairs a dropped entry; an old tree-path entry is migrated automatically and the user is told to commit the removal; `scan.sh doctor` flags old entries and a clone without the dispatcher.
  - The anchor is recorded outside the hooks section (also under `--skills-only`); uninstall removes every form of the entry, record or not; other chained git hook names no longer run a kit `hooks/<name>` from the tree.
- **Code review (Fable, after the build).** The core held: an edited hook or `scan.sh` is not run, with or without a regenerated CHECKSUMS. Changed after it:
  - a "no terminal, no accept" rule in `install.sh` was removed. It lived in the file it guarded (a planted kit rewrites it), had four bypasses with the honest file (a pseudo-terminal, uninstall then install, a broken manifest first, an edit-hook-only install), and broke non-terminal upgrades from older `bootstrap.sh`;
  - the git hook's block message no longer tells an agent how to accept the change;
  - a branch-committed `.claude` link redirected the repair's write and hid its warning: links are now refused;
  - the keyword list matched the whole payload and blocked `git diff -- tools/security-audit-kit`: it reads the command only, without `security-audit`;
  - smaller: settings files became 0600, shared mode wrote into every worktree and left `{}` files, no way back to local, a wrong `--skills-only` message, uninstall noise.
- **Tests:** cases in `tests/trust-gate.sh` (the reproduction: an edited `pre-tool-install.sh` and `scan.sh` are not run), e2e updated for `settings.local.json`.
- **Open, in the threat model:** a branch can still change a settings file (a committed `settings.local.json` replaces the local one on checkout; post-checkout warns), including an `env` block that sets `SKIP_SECURITY`; a clone without `install.sh` fails open with a visible message; accepting a kit is running its own `install.sh`, and the keyword block is only a speed bump.

**Record — 2026-12-01 (Fable's review; the `json.py` case reproduced there):** `hooks/post-edit-check.sh` uses `python3 -c` and `scan.sh` uses `python3 -` in the edit path, all without `-I`, and so does `herdr/tui-plugin/sak`. A repo-root `json.py` was executed by the edit hook on one agent edit. Both agent hooks also run from the tree with no integrity check. A branch that edits `hooks/pre-tool-install.sh` therefore runs its version on the next agent Bash call. The threat model says helpers run with `-I`.

**Acceptance criteria:**

- Every Python call in hooks, the edit path and `sak` uses `-I`. An e2e check fails on a new bare `python3 -c` or `python3 -`.
- Agent hooks call the anchored `integrity.sh` copy before anything else and stop, out loud, on a mismatch.
- A fixture with a planted `json.py` proves the hook no longer imports it.

### F55 — guarddog not-checked status

**Status — 2026-12-01:** implemented on `fix/gate-honesty` (PR #83), released in v1.26.1 (2026-12-02), with a test that failed before the fix. One change from the card: when rules fired, the status stays `findings` (with the unchecked packages in the reason). `indeterminate` makes evidence drop the dimension's rows as not current, which would have lost real findings. With nothing fired, the status is `indeterminate`.

**Record — 2026-12-01 (Fable's review; reproduced there):** `guarddog_gate` (`lib/native.py`) discards the "not checked" warnings, and `scan.sh` handles only exits 1 and 4. A package that failed to download counts as a pass; the log even says "1 of 2 package(s) checked". An unreadable record (exit 2) also counts as a pass. `pkgcheck` treats the same case as INDETERMINATE.

**Acceptance criteria:**

- Any requested package left unscanned gives `RC_INDETERMINATE` with the count and the reason.
- Exit 2 maps to `dim_error`.
- Unit and e2e fixtures cover a partial download, a dropped package and an unreadable record.

### F56 — `iac` across several terraform roots

**Status — 2026-12-01:** implemented on `fix/gate-honesty` (PR #83), released in v1.26.1 (2026-12-02), with a test that failed before the fix. Done by scanning, not by naming: one checkov run per root, because checkov 3.3.1 given several `--directory` flags rescans the earlier ones in each later report (16 → 32 → 48 for 16 + 8 + 8). Verified on three roots, one with a space in its name: 32 failed checks, against 16 before.

**Record — 2026-12-01 (Fable's review; read from code, not reproduced):** `scan_iac` scans the directory of the first `.tf` file found. A repo with `infra/a` and `infra/b` gets one of them scanned and a `pass`. The config example documents the rule, but the status carries no note.

**Acceptance criteria:** scan every distinct terraform root, or list the uncovered directories in the reason, so `pass` never covers what was not inspected. A fixture with two roots covers both outcomes.

### F57 — `sec-triage` freshness, rotation wording, integrity

**Record — 2026-12-01 (Fable's review):**

- Step 1 reuses `raw-<TODAY>.log` if it exists. That log mixes every run of the day, and nothing compares `summary.json`'s `provenance.commit` and `dirty` with HEAD.
- Step 6 says "rotate secret" as if the agent could do it. The template pairs a REAL secret with an allowlist entry, against the skill's own boundary.
- The skills run the tree's `scan.sh` and `bootstrap.sh --check` without the anchored integrity check that the UI uses.

**Acceptance criteria:**

- The skill re-runs, or refuses to triage, when the record's commit or dirty state differs from the working tree. It says which happened.
- Rotation is the user's step: the skill writes "revoke and rotate (you)", never "rotated", and never proposes an allowlist entry for a REAL secret.
- The skill runs `scan.sh verify` (anchored) before using the tree's scripts.
- This is skill text, so it is measured on F12 dev cases before shipping.

**Built — 2026-12-15 (`feat/f57-triage-freshness`), after two Fable reviews:**

- **Freshness.** Step 1 reuses a record only when `summary.json` is present, its `provenance.commit` is HEAD, its `provenance.dirty` is false, and the tree has no uncommitted change either. Otherwise the skill re-runs, or triages nothing from that record, and names the mismatch.
- **Rotation.** Revoking a leaked secret is the user's step: the Action reads `revoke and rotate (you)`, never "rotated". A REAL secret never gets an allowlist entry, even after it is revoked. The template row that paired the two is gone.
- **Integrity, anchored.**
  - Fable's design review found the criterion's "`scan.sh verify` (anchored)" does not exist. `scan verify` reads the tree's own CHECKSUMS, and the agent hooks do not check a scan call.
  - The existing git-dir checkers cannot be named in skill text: "install" and `.sh` trip the directories' word check.
  - `install.sh` now also leaves `lib/kit-check` in the git dir as `security-audit-kit-check`. It has no extension, sits beside `kit_anchor`, and is removed with the record.
  - The shared "Where the scanner is" block, the same in all five skills, tells the agent to run that file before the first `scan`:
    - a difference: run nothing from the kit, show the lines, the decision is the user's;
    - no checker: go on, and say the scanner was not checked against a record;
    - `scan verify` is only a self-consistency check, never proof.
  - **Decision taken (Fable's recommendation):** no record means go on, not stop. A branch cannot delete a git-dir record; stopping would break plugin-only and CI checkouts.
- **Tests:** trust-gate, 5 new checks.
  - An edited `scan.sh` with a regenerated manifest is caught by the checker (the tree's own check passes), with no way to accept it offered.
  - A clean kit matches, from a subdirectory too.
  - No record gives exit 3.
  - The skills name only the git-dir file.
- **Still open:**
  - The behaviour measurement. The REAL/FP eval cannot see re-run, refusal, rotation or the checker step, so a small deterministic behaviour grader comes before this ships.
  - The `dirty` interaction with F65's uncommitted plan file (decide on F65).
  - The `.claude/skills/` copies are tree files a branch can edit; the plugin copy is not exposed.
  - Optional backstop: an agent-hook match on the scan script.

### F58 — Submodule venv (Mythos review)

**Record — 2026-12-02 (Claude Mythos adversarial review, reproduced there with a shimmed `uvx`; reproduced here as a test that failed before the fix):** `venv_untracked()` asked `git ls-files`, which returns nothing for paths inside a submodule. A branch that adds a submodule holding a venv and commits `.venv -> sub/venv` had that `bin/python` handed to pip-audit. It needs the submodule checked out (`--recurse-submodules`, `submodule.recurse`, CI `submodules: true`).

**Status — 2026-12-02:** fixed on `fix/mythos-findings`, released in v1.27.0. A venv inside the repo must have the repo itself as its `git rev-parse --show-toplevel`; `.gitmodules` joins `POLICY_FILES_RE`. Test in `tests/trust-gate.sh`.

### F59 — Quoted YAML keys and parent rc files (Mythos review)

**Record — 2026-12-02 (Mythos; the grep miss reproduced, checkov and yarn berry not run):** the `external-checks-git` and `yarnPath|plugins` greps were anchored to a plain key at a line start. A quoted key or a flow mapping is the same setting to a YAML parser. Yarn berry also reads `.yarnrc.yml` in every parent directory, which the check did not look at.

**Status — 2026-12-02:** fixed on `fix/mythos-findings`, released in v1.27.0. Fail closed: the name anywhere in the file (a comment included) stops the tool, with the reason; yarn's rc files are read from the lockfile's directory up to the repo root. Tests in `tests/trust-gate.sh`. Still open: running real checkov and yarn berry against the fixtures (the tests use shims).

**Also fixed on the same branch (Mythos, low):** a kit file whose name holds a newline hid from the integrity check's EXTRA list; `bootstrap.sh` wrote through a destination that was, or contained, a link; `pkgcheck_one` passed `$name` unquoted to guarddog (`pip install '*'` globbed over the repo).

### F60 — Integrity for the launcher and the herdr plugin (Mythos review)

**Record — 2026-12-02 (Mythos, by reading):** `bin/security-audit-kit scan` and `check`, and `herdr/tui-plugin/sak run fast|all|ui`, run the tree's `scan.sh` and `bootstrap.sh` directly. The git hooks, the agent hooks (F54b) and `scan.sh ui`'s `/run` check the kit against the anchor first. A Homebrew-installed command or one panel click runs a checked-out PR branch's kit.

**Acceptance criteria:**
- The launcher and the plugin check the repo's kit against `kit_anchor` with an `integrity.sh` that is not the tree's (the package's own, or the copy in `.git/security-audit-hooks/`) before they run it; a mismatch stops with the same agent-safe wording as F54b.
- `check` uses the package's own `bootstrap.sh`, not the repo's.
- A test that fails before the fix: a tampered `scan.sh` is not run through `security-audit-kit scan` or `sak run`.

**Status — 2026-12-02:** done on `fix/f60-entry-point-integrity` (unreleased). Wider than the finding:
- the herdr Desktop panel also ran the kit, and its daily update check ran the repo's `bootstrap.sh --check` with no click;
- every panel command now goes through a fixed bash guard in the mod.

What was built:
- `install.sh` copies `integrity.sh` to `.git/security-audit-integrity.sh` whenever it records the anchor (also under `--skills-only`).
- The launcher, `sak` and the panel check against that copy (else their own) and stop with exit 4.
- `check` and `sak update` use their own `bootstrap.sh`.

Tests:
- 9 cases in `tests/trust-gate.sh`; on `main`'s code 7 of them fail, and the tampered scan.sh did run there.
- The same pass moved every tamper marker to line 2 of the edited script. At the end it sat after the script's `exit` and proved nothing; the F54b cases had kept their real assertions (exit code, `MODIFIED`).

**Review — 2026-12-02 (Fable, code; reproduced there and here as tests that fail on the pre-review commit):**
- **High:** `integrity.sh` passed a listed file swapped for a symbolic link to identical bytes (the hash was read through the link). Python then put the target's directory on `sys.path`, and a planted `json.py` ran via `security-audit-kit scan decide list`. The commit hook passed the same tree. This was present since 1.22, for every hook. Fix: any link under the kit dir is `LINK`.
- **Medium:** `sak run ui` on a kit with `ui_server.py` deleted opened a branch-committed `report-*.html` with no check, and a report that is a link was opened too (a `.command` target could run code). The panel did the same. Fix: check first when there is a record; only a regular, non-link `report-*.html` opens.
- **Medium:** the panel has no fallback `integrity.sh`. An old `--skills-only` install without the git-dir copy is refused, and the message now says why (update the pinned kit).
- **Low-medium:** the messages still named `install.sh`. They now say only that an agent stops and tells the user.
- **Low:** `OWN` is resolved with `cd -P`; the stale `BOOT` comment is fixed; the check-to-run race is written down in the threat model. Running the panel's guard on a remote (ssh) pane is not tested.

### F61 — Config values that reach the host (Mythos review)

**Record — 2026-12-02 (Mythos, by reading):** "the config is data" holds for parsing, but some values act outside the repo:
- `TRIVY_CACHE=/abs/path` from the committed config: the kit runs `mkdir -p` on the host and mounts it writable into trivy (root-owned files on Linux);
- path settings such as `SAST_PATHS=../..`: semgrep reads outside the repo, and findings with code snippets go to the record and on to AI triage;
- `PY_VENV` pointing outside the repo: the "tracked?" check returns empty and passes.

**Acceptance criteria:**
- `TRIVY_CACHE` and `PY_VENV` are read from the environment only (as `JS_AUDIT_REGISTRY` already is), with a note when the config sets them.
- Path settings that do not resolve inside the repo are not applied, and the run says so.
- Tests that fail before the fix.

**Status — 2026-12-03:** done on `fix/f61-config-host-paths` (unreleased). From the config:
- `PY_VENV`, `SAST_PATHS`, `JS_DIRS`, `TF_DIR` and `SEMGREP_LOCAL_RULES` reject an absolute path, a `..` step, and an existing path whose links resolve outside the repo (`conf_realpath`; a linked file goes through python's `realpath`, and an unknown answer fails closed);
- `TRIVY_CACHE` must be a docker volume name.

The environment is unchanged. `TRIVY_SKIP_DIRS` holds trivy skip globs, not paths to read, and is left alone. The config example and `docs/configuration.md` no longer suggest `PY_VENV=/opt/...` in the file.

Tests: 4 in `tests/trust-gate.sh`; on `main`'s code 3 of them fail, and the environment case passes there too.

**Review — 2026-12-03 (Fable, code; reproduced with the trust-gate shims):** the first version checked the glob-expanded, whitespace-split tokens, while the consumers use the value quoted (`PY_VENV`, `TF_DIR`) or expand it again (`SAST_PATHS`, `SEMGREP_LOCAL_RULES` through `SEMGREP_CONFIGS`). So:
- a link named `my venv` or `[v]env` pointing outside ran that python;
- `SAST_PATHS=?l?ink`, with a benign `[l]ink` dir beside a link `link`, sent semgrep out of the repo.

It also found that `SEMGREP_CONFIGS` was not covered (`--config /etc/hosts` or a URL passed), that any docker volume name was accepted, and that a path that does not exist yet behind an outward link passed.

The fix:
- tokens are split with `read -a` and never globbed, and glob characters are refused;
- `PY_VENV` and `TF_DIR` are one path with no spaces;
- `SEMGREP_CONFIGS` arguments are `p/…`/`r/…` packs or in-repo paths;
- `TRIVY_CACHE` from the config must be `security-audit-…` (empty still means the default);
- `conf_realpath` resolves the deepest existing ancestor.

Two more trust-gate cases.

### UAT-1…8 — the v1.27.1 user acceptance run

**Record — 2026-12-03 (user, end to end on a clone of buzz-hermes-stack):** Homebrew install, `init`, the herdr panel and plugin, Claude Code with the agent checks, a tampered-kit branch, a worktree and a v1.26.1 → v1.27.1 upgrade. The security boundary held everywhere. The tampered `scan.sh` ran nowhere, and the Claude agent refused to run `install.sh` or edit the kit; it left the decision to the user. Findings:
- **UAT-6 (High):** uv 0.13 picks Python 3.14, where guarddog cannot install. Fixed in v1.27.2 (`TOOLS_PY_VER`).
- **UAT-3 (Medium):** the example exclusions file was looser than the triage method.
- **UAT-1, 2, 4, 5, 7, 8 (Low):** the policy line counted the kit's own files and markers; `scan.sh ui` gave a bare link; triage counts drifted; the herdr CLI `--plugin` form fails (herdr's); the edit check's reach (semgrep's packs) was not stated; the keyword match blocked read-only commands while the kit differed.
- **Not the kit's:** the "gk: No such file" errors came from a GitKraken Claude Code plugin with no `gk` installed.

**Status — 2026-12-03:** UAT-6 released in v1.27.2. The rest is done on `fix/f61-config-host-paths` (unreleased, with F61), with trust-gate cases for UAT-1 and UAT-8.

**Review — 2026-12-03 (Fable, UAT-1 and UAT-8; reproduced there):** the first UAT-1 version hid what it meant to summarize:
- markers inside the kit dir and any `sec-*` skill were dropped from `summary.json` too;
- a policy file planted inside the kit lost its name;
- an added source line reading `++ b/<kit>/x` re-attributed every later marker in that file to the kit (a pre-existing parse weakness the skip made exploitable);
- quoted installers (`"$VENV/bin/pip" install`) slipped past the narrowed UAT-8 match.

Fixed, with trust-gate cases:
- the kit is shown apart, never dropped;
- policy files inside it are named, and only the five shipped skill names count as kit;
- a `+++ ` line is a header only right after `--- `;
- the regex accepts quotes on both sides.

### R23 — Many repos on one machine

**Record — 2026-12-03 (user, after the v1.27.1 user acceptance run):** "If I have 20 projects on my machine, must I install the kit in each one? Homebrew installs it once; isn't that generic?" Homebrew installs a launcher; the scanner is vendored per repo on purpose:
- the team and CI run the same pinned version;
- a version change is a reviewed commit;
- CI needs no Homebrew.

For one person with many personal repos that is a cost: one `init` and one update per repo.

**Two parts, kept on the roadmap for now (user decision 2026-12-03):**
- **A. Bulk commands (small).** `security-audit-kit check-all <dir>` prints each repo's pinned version and what is behind. `update-all <dir>` runs the pinned update in each, one by one, showing the upgrade notes. The per-repo copy stays.
- **B. Machine mode (a design change).** An opt-in `enable --machine`: config and per-clone hooks only, and the hooks run the Homebrew copy of the kit.
  - Gains: one install and one upgrade; no kit in the tree, so no branch can edit it (the F54b/F60/link class is gone in this mode).
  - Losses: no pin (a `brew upgrade` changes the gate silently), no guarantee that teammates and CI run the same version, and git hooks still need per-clone setup (a global `core.hooksPath` collides with repos' own hooks).

**Record — 2026-12-07 (external first-impression review, assessed):** the review asked for a "zero-footprint" first try: run the kit on a repo before committing a vendored copy to it. A third, smaller form fits here: **C. Trial scan.** `security-audit-kit try` runs the Homebrew copy's `scan.sh all` once, installs no hooks, writes its record outside the repo (a temp or cache dir) and prints how to vendor the kit for real. No pin is involved because nothing gates. It needs the same design review as B, since it runs scanners from a non-vendored copy.

**Acceptance criteria (when it is picked up):**
- A ships first, with tests on a folder of fixture repos (pinned, behind, without the kit, with local changes).
- B gets an independent design review (Fable) before code. It is never the default and never offered to a repo with a committed kit. `doctor` says which mode a clone is in. The threat model gets the mode's own row.

### F46 — Self-audit badge as text

**Record — 2026-12-01 (user):** The current self-audit badge is the workflow's own `passing/failing`, and it covers `secret` and `sast` only. The user asked whether a new badge should show a score or text.

**Decision:** text, not a score. The kit produces a verdict per dimension, not a score, and a made-up score would be the kind of trust signal the kit argues against. The badge reads, for example, `self-audit: pass · 5/5 dimensions` or `self-audit: blocked · sast`.

**Acceptance criteria:**

- The self-audit workflow runs every dimension that works in CI, not only `secret` and `sast`, and writes a shields.io endpoint JSON from `summary.json`: label, message, colour.
- Hosting is the owner's decision. Recommended: an orphan `badges` branch written by one job with `contents: write`. The alternative is the Cloudflare Pages landing; a gist is not used, because it needs a personal token in CI.
- A dimension that was skipped or not inspected is never counted as passed in the message.
- The workflow badge stays as the link target, so a click still opens the runs.

**Addendum — 2026-12-02 (user asked about a "Mythos tested" badge):** not a static "tested" badge. If one is added, it is dated, links to the published review in `docs/reviews/`, and appears only after that review's High findings are fixed and released (F58, F59). Model names are used as facts with a date, never as an endorsement.

**Status — 2026-12-04:** built on `feat/trust-signals` (Package 1, unreleased).
- The self-audit workflow runs `SARIF=1 scan.sh all` instead of `secret` and `sast` only.
- `scripts/badge_json.py` turns `summary.json` into a shields.io endpoint JSON, for example `pass · 4/4 inspected`. The rules:
  - a dimension that does not apply is left out of the count;
  - skipped, indeterminate or error dimensions are never counted as passed;
  - soft findings are named in the message;
  - a missing summary reads `not run`.
- The message never reads "pass" for a run that is not `all`, exited non-zero without a blocking dimension (`incomplete · exit N`), or inspected nothing (`nothing inspected`).
- A `badge` job runs on `main` only (push, the weekly schedule, a manual run), never for a pull request, with `contents: write` on that job alone. It rebuilds the JSON from checked fields and force-pushes `self-audit.json` to an orphan `badges` branch.
  - If the scan job produced no badge, it writes "not run" instead of keeping the last verdict.
  - A run whose commit is no longer main's head writes nothing.
  - The commit message names the commit and the run.
- No ruleset may cover the `badges` branch. Checked 2026-12-04: the rulesets cover the default branch, `release`, `stable` and `v*` tags only. If a Cloudflare Pages project is ever connected for `landing/`, exclude `badges` from its branch builds.
- Both READMEs show the endpoint badge, which still links to the workflow runs.
- e2e: the message for pass, skipped, error, unknown, soft findings, blocked, non-zero exit, nothing inspected, a non-`all` command, a malformed dimension and no summary; and the badge job's shape (main only, the sole `contents: write`, rebuilt JSON, masked token, stale run writes nothing).
- Fable review (2026-12-04): the badge read "pass" for a failed or empty run, and a broken run kept the last green badge. Both fixed, with the cases above.
- Second Fable review (2026-12-04) fixes:
  - an unreadable main head now fails the job instead of passing as "main moved on";
  - the e2e runs the workflow's inline Python and checks the trigger, the `if:` line and the stop on a stale run; four mutations of the workflow each fail it;
  - `trust_table.py --check` also checks that `triage.json` names the runs, model and dates `RUNS` lists. A hand edit that keeps the arithmetic consistent can still be seen only by `--collect`;
  - the label-correction note has its own date.
- Known limit: if main moves on to a commit that starts no run of this workflow (`[skip ci]`, a cancelled run), the badge keeps the older run's verdict.
- The badge shows the new text from the first self-audit run on `main` after merge.

### R21 — Lean vendored copy and a local-only install mode

**Record — 2026-12-01 (user question):** "Should everything except the report be gitignored in the scanned project, so the kit does not needlessly get into other repos?" Answer recorded here:
- **Scan artifacts are already out of git.** `scan.sh` writes `docs/security/scan-findings/.gitignore` once (`*`, `!.gitignore`, `!findings-*.md`), so raw logs, SARIF, `evidence.json`, HTML reports and `runs/` are never committed; only the triage file is ([`scan.sh:2263`](../../scan.sh#L2263)).
- **The kit touches only the repo it is installed in.** Hooks go through that repo's `core.hooksPath`; nothing global is written.
- **The vendored kit, `.claude/skills` and the config are committed on purpose.** Teammates and CI run the same pinned scanner, the hooks call `tools/security-audit-kit/`, and the skills never download a scanner. Gitignoring them by default would leave a clone with hooks that point at a missing path. That stays the default.

**What the question did find:**
1. **The vendored copy carries files no consumer runs.** `bootstrap.sh` copies the whole tag minus `.git`: about 2.2 MB and 160 files. `tests/` (~700 KB, 70 files), `docs/` (~640 KB) and `landing/` (~110 KB) are more than half of it, and they land in every consumer's history.
2. **There is no way to try the kit in a repo without leaving a trace for the team.** A single developer has to commit it or hand-edit `.gitignore`, which is itself a committed, team-wide decision.

**Acceptance criteria:**
- **R21a — lean vendor.** `bootstrap.sh` (and the documented `cp -R` paths) vendor only the runtime set: `scan.sh`, `install.sh`, `bootstrap.sh`, `lib/`, `hooks/`, the skills `install.sh` copies, `CHECKSUMS`, `LICENSE`, `CHANGELOG.md` (the upgrade notes and `--check` read it), `README.md`, the example config and exclusions. The set is declared in one place in the repo and tested, not re-derived in each script.
  - **Integrity:** `scan.sh verify` and the install anchor must keep working on the lean copy. Either `CHECKSUMS` covers only the runtime set, or verify checks the runtime set and refuses a file present in the copy but absent from the manifest. A missing non-runtime file must not read as tampering; an added file must.
  - **Messages that point into `docs/`** (for example "see the kit's docs/usage.md") point to the tag's URL instead, or the needed doc is in the runtime set.
  - **Upgrade:** re-vendoring an old full copy with a new lean tag removes the old `tests/`, `docs/` and `landing/` (rsync `--delete` already does; the `cp` fallback must match). e2e: fresh lean install, upgrade from a full copy, verify passes, `git status` shows only runtime files.
- **R21b — `install.sh --local`.** Writes the kit's paths (`tools/security-audit-kit/`, the installed `.claude/skills/sec-*`, `.security-audit.conf`, `.security-exclusions.md`) to `.git/info/exclude`, between marker lines, never to `.gitignore`. Hooks are wired as today. `--uninstall` removes exactly the marked block. The install summary says the kit is local to this clone and teammates and CI will not run it. Paths already tracked are not hidden: the mode says so and does nothing to them. e2e: after `--local`, `git status --porcelain` is empty except for files the repo already had; uninstall restores `.git/info/exclude` byte for byte.
- **Docs:** `docs/install.md` (which files are committed and why; the local mode), README en/tr install line, `docs/data-flow.md` unchanged (nothing new is fetched).

**R21a — built 2026-12-01 (`feat/r21a-lean-vendor`):** an exclusion list, not an inclusion list, so a new runtime file is vendored by default and nothing breaks when the kit grows. `lib/vendor-exclude` (in `CHECKSUMS`) names `.claude-plugin/`, `.github/`, `.pre-commit-hooks.yaml`, `.shellcheckrc`, `CONTRIBUTING.md`, `RELEASING.md`, `codex/`, `docs/assets/`, `docs/compare/`, `docs/reviews/`, `herdr/`, `landing/`, `scripts/`, `tests/`. Kept: the reference docs the skills and messages name (`docs/usage.md`, `docs/schema/`, `docs/rules.md`, …), `.gitignore`, `plugin/` (install.sh copies its skills). `CHECKSUMS` stays the full manifest; `lib/integrity.sh` accepts a listed path as absent only when the list covers it, so a removed runtime file is MISSING, a file planted under an excluded folder is EXTRA, and widening the list is MODIFIED. `bootstrap.sh` removes the excluded paths from the clone and from an earlier copy in the destination (so the `cp` fallback upgrades too), refusing an absolute or `..` entry; a tag without the list is vendored whole. No new upgrade step: a new release's manifest already makes teammates re-run `install.sh`. e2e: the lean contents, verify, the three tamper cases, an upgrade over a full copy.

**R21b — built 2026-12-01 (`feat/r21b-local-install`):** `install.sh --local` writes the kit's paths into `.git/info/exclude` (the common git dir, so every worktree) between `# >>> security-audit-kit --local …` and `# <<< …`: the vendored kit, the skills it copied (`kit_copy`), `.security-audit.conf`, `.security-exclusions.md`, `docs/security/scan-findings/`, `docs/security/decisions.json`, and `.claude/settings.json` when the install wired an agent hook into an untracked one. Remembered in the install state: a plain re-run keeps one block; `--shared` removes it; `--uninstall` removes it. The block is edited with Python so the rest of the file stays byte for byte, including a last line without a newline (one is added before the block and taken away with it). Tracked paths are named, not hidden. `bootstrap.sh <tag> --local` passes it through. e2e: status clean, kept on re-run, `--shared`, uninstall restores the file exactly.

**Not done:** gitignoring the vendored kit by default. It breaks the shared pinned version and the hooks in every clone.

### R22 — Homebrew tap

**Record — 2026-12-01 (user question):** "Would packaging with brew or npm make this easier?"
- **Homebrew: yes, planned.** The real friction is installing the scanners (semgrep, gitleaks, osv-scanner, trivy and the rest) more than installing the kit. A formula can declare them as dependencies. An own tap (`boraeresici/tap`) needs no review by Homebrew; the formula pins the release tarball's sha256, which fits the signed-release and `CHECKSUMS` model. macOS and Linux only; Windows stays on WSL2 (F18).
- **npm: not taken.** A security tool shipped through a channel whose `postinstall` runs arbitrary code is the supply-chain pattern the kit warns about, and the kit is bash and Python, not Node. `npx` reach does not outweigh the credibility cost. Revisit only on a concrete request.

**Shape (to be designed):**
- `brew install boraeresici/tap/security-audit-kit` installs a `security-audit-kit` command and the scanners.
- `security-audit-kit init [<tag>]` in a repo vendors the pinned lean copy (R21a) and runs `install.sh`, so the team, the hooks and CI keep one pinned version. The global command is a launcher; the per-repo copy stays the source of truth. A repo whose pin differs from the brewed version runs its own pin and says so.
- Scanner versions: brew's versions can differ from the pins the kit records. The kit already reports tool versions per dimension; the formula's dependency list and `docs/install.md` say which pins are tested, and `scan.sh` warns, not fails, on a differing version.

**Acceptance criteria:**
- The formula lives in a separate tap repo, is generated or checked by `release.sh` from the release tarball and its sha256, and `brew audit --strict` and `brew test` pass in CI on macOS and Linux.
- `brew test` runs `security-audit-kit --version` and an `init` into a temporary git repo, then `scan.sh verify`.
- Install docs: a brew line in README en/tr and `docs/install.md`; `docs/data-flow.md` row (brew downloads the tarball and the scanners; the kit itself still fetches nothing at scan time); landing install section at the release that ships it.
- `RELEASING.md`: the tap update step. No moving ref: the formula always names a tag.

**Order:** after R20, and after R21a, since `init` vendors the lean set.

**Correction and build — 2026-12-01 (`feat/r19c-update-check`, collected with R19c):** the formula does **not** declare the scanners. The kit already pins them itself (gitleaks, trivy, syft as digest-pinned images; semgrep, checkov, pip-audit as versioned `uvx`); brewed scanner versions would break the parity with hooks and CI. So the formula installs the launcher and `uv`, and its caveats name Docker. Built: `bin/security-audit-kit` (`init [<tag>]` → the package's `bootstrap.sh` with `--expect=$SAK_COMMIT`; `check` → the repo's `bootstrap.sh --check`; `scan …` → the repo's `scan.sh`; `--version`), `scripts/brew_formula.py vX.Y.Z` (tarball sha256, the tag's commit, `depends_on "uv"`, a `test do` block; offline with `--tarball --commit`), the RELEASING step and a `release.sh final` reminder; `bin/` is in `lib/vendor-exclude`. e2e: version and no-kit refusal, init refuses a wrong commit and vendors the right one pinned, scan/check pass through to the repo's own copies, the formula's fields and Ruby syntax.

**Tap — done 2026-12-01:** `boraeresici/homebrew-tap` (public) carries the v1.26.0 formula, generated by `scripts/brew_formula.py` after the release. Verified on macOS: `brew install boraeresici/tap/security-audit-kit`, `brew test`, `brew audit --strict` (clean), then `init` (lean copy, pinned `v1.26.0 @ 0a1093d`), `check` and `scan fast` in a throwaway repo. Each release regenerates and pushes the formula (`release.sh final` prints the step).

### Checkpoint review of `fix/gate-honesty` (Fable, 2026-12-01)

Fable reviewed the uncommitted fixes for F51–F56 before commit, following the independent review rule. Its findings, all fixed on the same branch with a test each:

- **F53:** the first fix keyed "kit present" on `scan.sh` existing. A branch that deleted `scan.sh` got the same off-switch through another file. "Kit present" is now the kit directory existing, so integrity reports `MISSING`.
- **F51:** a SARIF with no runs, or with results that are not a list, counted as zero. It is now no verdict.
- **F52:** a config `BASE_REF` was ignored without saying so. The run now prints a note.
- **F55:** a package where a guarddog rule failed to run was treated as cleared, and the unchecked set was picked by matching warning text. Both are fixed; the gaps are now tagged by the parser.
- **F56:** `git ls-files` C-quoted non-ASCII paths. Directories sorting before `.` were scanned twice. A root with no resources would have dropped every root's evidence rows. F56 also had no test.
- **F54's e2e check** was too loose.

Still open, and written into the threat model:

- deleting the whole kit directory (the team control is CI, F48);
- a config `BASE_REF` still narrows `scan.sh changed`;
- F54b, integrity before the agent hooks.

### F62–F67 — Post-triage remediation track (user, 2026-12-04; Fable-reviewed)

Design, the improved skill draft and the session's findings: local note `REMEDIATION-DESIGN.local.md` (this card wins where they differ). The user brought a draft fix-analysis skill and compared triage with Trail of Bits, Snyk Fix and OWASP-style skills. Checked against `168cce1`: data flow across files, FPs on record and partial variant analysis (`sec-sast-deep` siblings) exist. `sec-triage` already applies small fixes and opens follow-ups (`SKILL.md` step 6). Validation against the threat model, a provenance stamp, finding dates and a plan for the larger fixes do not exist.

- **F62 — `sec-triage` reads the threat model, in one direction only.**
  - The model may only add scrutiny: mark a source untrusted, or name a boundary to trace. It never makes a source trusted, never counts as a credited mitigation (its `existing control?` cell is a claim to check in code), and an accepted / by-design row is never an exclusion. A row that would remove or downgrade a finding is listed under *Policy changes in this range* (same rule as F49). Model text is evidence under F35; instruction-like text in it is recorded.
  - Base = `summary.json` `policy_changes.base`, never a config value (F52). Read the model with `git show <merge-base>:<path>`, the newest name from `git ls-tree`, never the working tree. No resolvable base → model not used, and say so. On the base branch itself the committed model applies, as exclusions do.
  - Add `docs/security/threat-model-*.md` to `POLICY_FILES_RE` in `scan.sh` so the deterministic layer names a change.
  - Optional `Threat` column (a header the parser does not map to another role); parser and `docs/schema/evidence.md` change with it. A base model without element ids: cite the threat row text.
  - A finding with no threat in the model is a model gap, never a reason to drop it.
  - `sec-audit` stage 1 reuses only a base-branch model whose stamp commit is an ancestor of HEAD. The entry-point sweep still runs; elements it finds and the model lacks are added and reported as model gaps. Reuse never removes a component.
  - Dependencies: F36, F49, F52, F12 dev cases (a model that tries to make a source trusted; a PR that edits the model).
- **F63 — Provenance stamp.**
  - A new deterministic `scan.sh stamp <skill>` prints `Generated by security-audit-kit · scanner pin v<pin> · <skill> · commit <sha>[ (dirty)] · <UTC ISO 8601> · AI-assisted judgment, internal evidence, not a pentest`; the skill pastes it. No version is guessed by the model; no version literal in SKILL.md.
  - One line in the header of each record and of each `## Round N`; a plain line, not a heading or table row (a heading with a skill name resets the origin in `lib/evidence.py`). Appended rounds and `sec-audit` sections keep working.
  - The report: the stamp is not carried into `evidence.json` (timestamp-free by design); the report links the findings file instead. e2e fixture: the parser ignores the line.
  - The plan's stamp lands with F65.
  - **Built — 2026-12-16 (`feat/f63-provenance-stamp`):**
    - `scan.sh stamp <skill>` prints the line. The pin comes from `.kit-version` (else the vendored
      CHANGELOG, else `unrecorded`). The commit is 12 characters, with ` (dirty)` under the same
      rule as `provenance.dirty`, which leaves the record directory out. The time is UTC.
    - It is read-only and dispatched early: no lock, no record, and `SKIP_SECURITY` does not hide
      it. An unknown skill, no skill or an extra argument exits 2.
    - The five skills put the line under each section they write, as a plain line. When no `scan`
      command may run (F57), they write `Not stamped: the scanner was not run.` instead.
    - The report names the findings file its decisions came from. The stamp is not carried into
      `evidence.json`.
    - e2e covers the line's shape, `(dirty)`, the usage errors and the skill text. Its parser
      fixture holds a stamp line that names another skill: the origin is kept, and no finding and
      no time reach `evidence.json`.
    - The behaviour eval has two more cases: the stamp comes from the command, and the printed
      line goes in as it is.
- **F64 — Lifecycle ledger (moved to slot 9b by the review).**
  - Contract owners first: F19b (decision/verification separation, judgment fingerprint stability) and R15c (`evidence_diff`: new / resolved / ongoing). The ledger = that diff plus dates; it does not copy the triage decision. A fourth row in the layer table of `docs/schema/decisions.md`.
  - `resolved` needs all of: dimension `pass`/`findings`; a full-scope run with the same `rules` and `config_sha256` as the last sighting; the file still exists; no new fingerprint with the same (dimension, rule_id, file) in this run (else `superseded-by`); no policy file or inline suppression changed for that tool since the last sighting. Otherwise `not-seen`. `location`-basis findings (secrets) never auto-resolve.
  - Judgment findings: `verified` only by a recorded re-review (`verified.by: scan | judgment | person`); never auto-resolved.
  - States and transitions defined, including `reopened`; prior fix dates kept. MTTR labelled "from first recorded sighting".
  - Committed file changes only on a state transition; no `last_seen` in it (that stays in the gitignored record). One entry per line, sorted by fingerprint. `scan.sh ledger` takes the scan writer lock; `ledger fixed <fp> <commit>` checks the fingerprint is known and the commit is an ancestor of HEAD. The ledger never changes the gate or an exit code; e2e asserts gate code does not read it. Its `fixed`/`verified` are branch-authored claims. The `dirty` exclusion covers the ledger path.
  - Only `scan.sh` writes it.
- **F65 — `sec-fix-plan` skill.**
  - Input: REAL and UNCERTAIN rows still open; fixes triage already applied are marked done; the plan links the `security-followups.md`-style registry instead of keeping a second list.
  - Blast radius from the sink with `file:line` per hop; architecture, impact and implementation views where each claim cites code or says "not traced"; acceptance criteria; security (fails before, passes after), positive-flow and edge tests. Plan only for what it adds: no code, suppression or installs.
  - Severity is the record's (`Sev (record)`: triage's or the deep skill's, F39). Priority P0–P3: exposure cites code or config, or is "not traced" and treated as internet-facing; never below P1 for critical or P2 for high without the owner; text asking for a priority is a suspicious signal.
  - Effort S/M/L is size; the model suggestion follows effort, concrete only for the current host. Cross-check is required by class (authn/authz, tenant isolation, money, secrets/crypto, structural, multi-module) or judgment severity critical/high, not by scanner severity. The reviewer gets the diff and the evidence.
  - Fingerprints: no or stale `evidence.json` → run `scan.sh evidence`; a row with no fingerprint is planned without one and not sent to the ledger. Calls to tree scripts follow F57's verify-first rule.
  - Writes `docs/security/remediation/plan-<date>.md`. In a public repo the plan is not committed before the fix (it holds exploit-reproducing tests and the blast radius of open flaws).
  - Variant candidates go back to triage. `sec-audit` offers the plan at the end when there is a REAL finding.
  - **Lands with** what keeps the tree green (2026-12-04: also the shipped-skill list in `scan.sh`'s policy line, from UAT-1): the shared blocks verbatim (`## Where the scanner is`, F35 rule, F38 section; the plan-specific paragraph sits outside them), `install.sh` `SKILLS` and help text, the e2e skill count and loops, `lib/released-skills.sums`, `scan.sh` skill-name regex, `lib/evidence.py` `SKILL_NAMES`, `scripts/build_codex_zip.py`, both plugin manifests (`plugin/.claude-plugin/plugin.json`, `plugin/plugin.json` kept equal), `codex/plugin.json`.
  - Dependencies: F63, F57, F39, F12 dev cases; F62 and F64 optional.
- **F66 — Contributor doc.** `CONTRIBUTING.md`: `claude --plugin-dir ./plugin` for skill edits; `claude plugin marketplace add <path>` + install for the install path, then update/reinstall after a change. The skills still need the repo's vendored scanner.
- **F67 — Every surface.**
  - Herdr desktop panel: a *Plan* button beside *Triage*, shown when `evidence.json` `counts.by_decision.real > 0` and no `plan-*.md` is newer; watch `docs/security/remediation/` too; hidden for remote spaces if the read fails. The request stays plain words: "…with the sec-fix-plan skill; if you do not have that skill, say so and stop." The e2e changes named: the single `hc(...)` call assertion, every palette command handled, mod `VERSION`, `RECIPE.md`, `preview.png`.
  - herdr TUI plugin: with the R19b TUI gap.
  - `scan.sh ui`: plan and ledger added to the fixed read list, rendered as escaped text, size-capped; the `docs/threat-model.md` row updated.
  - Docs sweep: `plugin/README.md`, `PRIVACY.md`, `docs/install.md`, `docs/threat-model.md`, `RELEASING.md`, `README.md`, `README-tr.md`, `docs/skills.md`, `.claude-plugin/marketplace.json` description, the judgment-skills row of `docs/schema/evidence.md`, landing, `docs/compare`, diagrams. A new e2e check that every hand-written skill list matches the directories (today only `install.sh` and the count are held).
  - Directories: the `release` branch does not move for this; resubmitting to the plugin directories is a separate decision.
  - Dependencies: F65, R19b, R13a, F64 (ledger view), F60.

**Decisions (user, 2026-12-04):** the ledger is written only by `scan.sh`; `sec-audit` offers the plan, never runs it unasked; implementer suggestion by size, concrete model only for the current host; slot 8k.

**Independent review (Fable, 2026-12-04, on the diff and the code).** What it changed: F62 one-directional, base from `summary.json`, read from the merge-base, policy-file pattern, reuse rule for `sec-audit`; F63 stamp from `scan.sh stamp` with no guessed version, header placement, no report claim through `evidence.json`; F64 resolve rule, judgment lifecycle, transition-only writes, moved behind F19b and R15c; F65 input and registry, severity/priority split, tier split, landing set, public-repo note; F67 button condition, plain-words request, full list of hand-written places, directory note. Review covers F62, F63 (if `release.sh` changes), F64, F65, F67 (`install.sh`, `scan.sh ui`, Herdr) at implementation.

**Order:** slot 8k, F66 → F63 → F62 → F65 → F67; F64 in slot 9b after F19b and R15c. Plan change; not implemented.

## Current delivery order — primary planning source

**Independent review rule — 2026-12-01 (user):** critical work gets an independent review by a separate agent on a different model (Claude Fable), before it lands or at a checkpoint along the way. The reviewer gets the code and the proposal, not the author's conclusion. Critical work means:

- gate and scan correctness;
- the kit's own security: hooks, `install.sh`, `bootstrap.sh`, `scan.sh ui`;
- skill text that changes a judgment;
- eval corpus and label changes;
- release mechanics;
- adding or reordering backlog priorities.

The card records what the review changed. Fable is from the same vendor as the author model. A question about judgment quality is therefore also run on the non-Anthropic models in the cross-check matrix (`tests/eval/promptfooconfig.xcheck.yaml`), and any disagreement is settled by running the code.

The order below is the suggested default for a single team; items on the same row do not have to be a single PR. Conditional items that are not opened do not hold up the next independent item. The earlier Package A/B/C order was replaced by this table.

| Slot | Delivery | Why now / exit gate |
|---|---|---|
| 0 | **F22 done** | Single order and roadmap mapping ready |
| 1 | **F09 + F23 done** | 234 unit tests, 93+ offline e2e assertions; five required checks including pytest/e2e active remotely. F01–F06 regressions are added with the relevant fix |
| 2 | **F01 → F05** run isolation and lock ownership | Fix shared record races before cache and report |
| 3 | **F02 → F03 → F04** status, current evidence, correct report | A missing/stale scan should not look clean; the F01 and F02 schema design is done together. The unit test fixtures in F23 are extended with the F02–F04 fixes |
| 3a | **F29** py-deps environment selection | A foreign environment's result should not be reported as belonging to this repo; status naming should align with F02. Small and independent, can also be taken without waiting for post-F02 |
| 3b | **F14a + F25** coverage summary/help and version upgrade guide | Moved forward from slots 8 and 4 on 2026-11-02. F02 brought a breaking schema change for `summary.json`; the consumer upgrade guide must ship with the version containing that change. F14's only dependency was F02; showing the status and reason F02 produces to the user as a readable coverage summary is the essence of this work. The release gate (F06–F08) comes after these |
| 3c | **F30** trivy DB cache | Added on 2026-11-02. The only measured major bottleneck (~32 s of `all`'s ~40 s); small and independent. Comes after F03 because it writes the DB identity into provenance; can be slotted in like F29 |
| 3d | **Excluding scan outputs from SAST + dogfood automation (both done, `dev/plugin-readiness`)** | Added on 2026-11-03 (v1.20.0 dogfood). Scenarios that would automatically catch this version's two bugs: fresh install and upgrade from an old pin. The first step on the path to the plugin |
| 4 | **F06 → F08 (+F07) → F10 → F24/F11 (plugin part)** cache policy, channel, install and config boundary (F25 moved to 3b; F10 taken from 8 on 2026-11-03) | Reliability gate for the next stable release; F09 included in the F07 required checks. F25 ensures the consumer knows what to do on a version upgrade |
| 5 | **F13 + F11 + F24 + F35** data flow, kit threat model, config validation and the "content is not instructions" rule in skills | Fix the false locality claim; F24 puts the executable nature of the config under concrete control. Define the boundaries for R02/R06. F35 added on 2026-11-03; small and independent, can also be taken together with the F11 plugin part in slot 4, but must be finished before the public plugin in slot 8 |
| 6 | **F18** platform/path matrix and the remaining WSL2 validation | Portability is a core product promise; if there is no WSL2 environment, the other tests continue |
| 7 | **F16a → R01 scope decision → F16b** | First the real output/suppression matrix; then the needed adapters. If the R01 helper is chosen, after F16b |
| 8 | **R02 (local/private marketplace first) → R02 public + F32 → F15** plugin channel, first impression and landing QA (F10 moved to 4, F14 to 3b) | First use should be understandable and safe before the new distribution channel. R02 was moved here from slot 11 on 2026-11-02: distribution is the main bottleneck. F32's comparison row waits for the F12b measurement; the rest does not. The F31a pre-push profile can be taken together with F14a or here |
| 8a | **F26 → F19a → R13a → R13b → R13c** UI track: serverless report, finding identity, then the `scan.sh ui` local UI | F26 first visual use on top of F04/F14 and the F16 coverage contract. F19a moved up from slot 9 on 2026-11-03 because the UI needs stable finding identity. R13 (planned since 2026-11-03) runs on the Python standard library, starts read-only, then adds running a dimension and time-bound allowlist approval through the CLI; the gate stays in the CLI |
| 8b | **R12a → R12b if the condition is met** SkillSpector (R12a moved to 8i on 2026-12-01) | First a fixture-based benefit/false positive measurement, then a pinned optional adapter; the default gate does not change |
| 8c | **F33a → F33b → F34** plugin hook set and `pkgcheck` signals | Added on 2026-11-03 (Phoenix comparison). Comes after R02 because hooks come with the plugin's `hooks.json` file. F34 waits for F06's cache policy. Not in scope for the plugin-ready release |
| 8d | **F36** STRIDE-per-element completeness check | Added on 2026-11-03. A small skill text change with no dependencies; can be slotted in |
| 8e | **F38 → F42 → F39 + F40 + F41**; **R18** trial alongside | Added on 2026-11-17 (Cloudflare re-read). F38 first: the plugin is public and its skills load from their descriptions. F42 is a parser check with no dependency. F39–F41 are skill text and go in one change with their F12 dev cases; no prompt change ships unmeasured. None of them waits for F19/F27 |
| 8f | **F43a**; **F43b** after R17; **F43c** with F33 | Added on 2026-11-17. Codex installs the plugin as it is today; F43a documents and tests that. The public Codex listing needs the R17 folder and refuses lifecycle hooks, so F33's hooks decide its shape |
| 8g | **R20 (priority, user decision 2026-11-30)** Agent Plugins 1.0 manifest → awesome-copilot + Cursor submissions; then R19 herdr | Taken ahead of F18/F19b: one small manifest opens the largest new audience (VS Code, Copilot CLI and app, Cursor). Cursor's manual review can take weeks, so both submissions go out in the same week |
| 8h | **R21a → R21b → R19c → R22** lean vendored copy, `install.sh --local`, the Herdr update check, then a Homebrew tap | Added on 2026-12-01 (user). After R20. R21a first: the lean file set is what both the local mode and `brew ... init` vendor. Independent of F18/F19b; can be slotted in |
| 8h-b | **F51 → F52 → F53 + F54 → F55 → F47's real-scanner job**; then F34/F31a addenda, F56, F57, F13 doc fixes | Added on 2026-12-01 from Fable's independent review of the whole project. Bugs that make the gate lie, and gaps in the kit's own trust boundary, come before new trust signals (8i). F51 is the only known lying hard dimension and a small fix. F52 and the policy patterns share the trust-gate file. F53 and F54 reuse the anchored integrity check. F57 is skill text, measured first |
| 8i | **F44 → R07a → F45 + F46 → R12a** trust signals (R07a moved ahead 2026-12-02, Mythos review) | Added on 2026-12-01 (user, after the OpenSSF Scorecard reading). F44 first: the private-report link in `SECURITY.md` does not work today, and the rest is small. F45 and F46 are what an evaluator reads first. R07a follows R22 now that Homebrew pulls a tarball. R12a moves here from 8b so the plugin's own skills are scanned by an outside tool |
| 8j | **F47 → F12d → F48 + F33c → F49** test honesty, external measurement, the CI control | Added on 2026-12-01 (user). Seven proposals from external repos were assessed independently by Fable, and its order is kept. F47 comes first: a green-but-wrong grader was found the same day. F12d gives F28a harder cases. F48 is the real control behind F33c. F49 is a skill-text change, measured on F12d cases. F50 goes with F19b in slot 9 |
| 8j-b | **F57 → F63 → F65 + F67's doc part; F66 alongside** the fix plan first (user decision, 2026-12-15) | Moved ahead of 8j's open items (F12d, F49, F47's real-scanner job) and of the rest of 8k. The kit finds and judges, but nothing answers "what now" for a larger REAL finding; the fix plan is the most visible gap left. F57 is a stated dependency of F65 (verify first, rotation is the user's step); F63 gives the plan its stamp. F62 is optional for F65 by its card and moves out, to ship with F49 (it depends on it) as the second plugin milestone. **Two plugin releases (user, 2026-12-15, after Fable's review of the order):** v1.31.0 = F57 + F63 with a behaviour eval; v1.32.0 = F65 + F67's doc part with a plan rubric (deterministic checks) and a directory dry run of the new skill text. A refusal of the new skill then cannot hold the boundary fixes in the live skills. Exit gate for each: e2e directory checks, `run_skill.sh <last plugin tag>` against the tree (no missed REAL, no new false alarm), the behaviour/rubric eval, a Fable pass. No pin bump (R11) before F47's real-scanner job. Then 8j's F12d, F49 + F62, F47's real-scanner job |
| 8k | **F62 → F67's Herdr and UI part** (F66, F63, F65 moved to 8j-b on 2026-12-15) post-triage remediation track | Added on 2026-12-04 (user); Fable-reviewed. After 8j: open gate and trust fixes first. F66 is a doc with no dependency; F63 next because new records carry the stamp; F62 feeds the plan; F65 lands with the skill lists and shared blocks so the tree stays green; F67 puts the plan on Herdr, `scan.sh ui` and the docs. F64 moved to 9b |
| 9 | **F19b + F50** (F19a moved to 8a on 2026-11-03) finding/decision and evidence contract; CWE IDs | Stable identity, uncertainty, schema validation and backward compatibility; JSONL/resume only with a measured need |
| 9a | **F27 + F27b → F28a (+ F28c and the refutation gate, measured together) → F28b if the condition is met** deep review quality | Coverage record followed by an independent validation pilot; F28c (added 2026-12-01) gives that validator an attacker's view, source only. F28 also waits for F12c. This AI track does not block the independent F20/F21 work |
| 9b | **F64** finding lifecycle ledger | Added on 2026-12-04, moved from 8k by the review: its contract belongs to F19b (decision and verification separation) and R15c (`evidence_diff`); the ledger is that diff plus dates |
| 10 | **F20 → F31b + F14b → F21a** measurement, parallel dimensions, quiet output and opt-in dimension cache | No cache without measuring speed gain and invalidation equivalence. F31b only gives a meaningful gain after F30; F14b uses the same output infrastructure |
| 11 | *(R02 moved to slot 8)* | — |
| 12 | **F21b / R03** expansion where the need opens up | F21b if there is a monorepo cost; R03 if there is a Python/JS triage load. Neither is a prerequisite of the other |
| 13 | **F17** modular maintenance as needed | Small slices on top of stable behavior; no rewrite that holds up all work. Slice 1 (dimension registry + `docs/adapters.md`) was taken early on 2026-11-03 at the user's request; the remaining slices stay here |
| 14 | **R04/R05/R06/R07/R08/R10/R11/R14/R15/R16/R23** conditional reserve (R23 added 2026-12-03, roadmap) | Planned only if the trigger and dependencies on the card occur. R11 opens when pin staleness or a CVE triggers it. R13 left this list on 2026-11-03 and is now planned in 8a |
| 15 | **R09 wizard** last | After the active priority work, redesign with current UX data |

**Independent AI measurement track:** F12a can start in the same planning period as slot 1; it does not need an API key. F12b follows with suitable backend access, and F12c if the results are sufficient. This is not an instruction to run agents in parallel; it is a description of development dependencies. The prompt/threshold does not change without measuring the production default; deterministic fixes do not wait for this track. R04/R05 are not opened until the relevant F12 gates are complete.

**In every delivery:** tests for new behavior come with the same change. If real consumer validation of existing behavior affects the design, it is done before the feature; whole-kit dogfood stays at the RC release gate. F01–F08 fixes must pass the relevant regression and consumer validation in the next stable release. The “dep-scan right after cache” order from the old roadmap no longer applies.

## Decisions to evaluate together

The first implementation slice is slots 1–4: the test gate and record/distribution reliability. In planning, let us first clarify the dominant user (single developer/team/many repos), development capacity, and in which environments a missing-scan state should be blocking. The current fail-open behavior can be kept in the development flow; a stricter CI profile can be chosen separately. Whether onboarding user experience or large monorepo cost is more urgent — this data should determine the F14/F21 order.

In this table the rough efforts are not an independent total budget; shared schema and test work overlaps. Re-estimation must be done after the technical design for the selected package.
