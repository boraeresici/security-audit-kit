# Releasing security-audit-kit

This kit is **vendored into other repos** and consumers **pin to a release tag** (recorded in their
`.kit-version` as `ref` + resolved `SHA` + a content digest, enforced by `bootstrap.sh --expect=<sha>`
and re-checked by `scan.sh verify`). That gives us a simple,
low-friction release model:

> **Consumers only ever get a *blessed* release tag — never `main` HEAD. So `main` can move freely;
> instability reaches consumers only when we cut a new *stable* tag.** Every stable release is gated
> behind a **release candidate (RC)** that we test in real projects first.

`main` does **not** have to be perfect at every commit — the **last non-prerelease tag is "stable."**

---

## Version scheme (SemVer)
- **MAJOR.MINOR.PATCH** — feature ⇒ MINOR (`1.10.0` → `1.11.0`), fix ⇒ PATCH (`1.11.0` → `1.11.1`).
- **Release candidates:** `vX.Y.Z-rc.N` (`v1.11.0-rc.1`, `-rc.2`, …). Marked **pre-release** on GitHub
  so they never become "Latest".
- The **final** `vX.Y.Z` tag is cut on the **exact commit** of the last green RC — we ship what we tested.

---

## The flow

### 1. Land the work on `main`
Feature branches → PR → CI green (shellcheck / pytest / e2e / self-audit / checksums) → merge. (Same as today.)

### 2. Prep the release commit — through a PR, like any other change
`main` is protected (PR + required checks). The release prep is a change like any other: branch it,
open a PR, let the checks run, merge. Pushing straight to `main` bypasses the very gate this repo
asks its consumers to keep.

```sh
git checkout main && git pull --ff-only
git checkout -b chore/release-vX.Y.Z
```
Then, on that branch:
```sh
# 1) finalize the CHANGELOG section header for this version (keep the date for step 6/promote)
#    and set the same version in plugin/.claude-plugin/plugin.json AND codex/plugin.json
#    (release.sh refuses a mismatch in either)
#    then record the skill templates being released (install.sh uses them to recognise its own
#    copies on upgrade; release.sh refuses if they are missing):
bash scripts/skill-sums.sh
# 2) regenerate + verify the integrity manifest (kit files changed)
bash scan.sh checksums
bash scan.sh verify
# 3) full local e2e must pass
bash tests/e2e.sh
git add -A && git commit -m "chore: prep vX.Y.Z (release date, doc sweep, checksums)"
git push -u origin chore/release-vX.Y.Z
gh pr create --base main --title "Release vX.Y.Z" --body "..."
```
Wait for the PR checks, merge, then `git checkout main && git pull --ff-only`. Tags are cut on
`main` after the merge — the tag itself is not a PR.

**Doc sweep belongs in this commit** (standing rule): READMEs (en **and** tr), badges,
`docs/compare/*` + re-run `landing/build.py`, the lifecycle diagrams, and any doc the release
invalidates — then regenerate `CHECKSUMS`, because docs are inside the manifest.

### The CI gate
`scripts/release.sh final` (and `preflight --stable`) stops unless the newest run of every required
check (`shellcheck pytest e2e plugin checksums self-audit`; a fork sets its own list with
`RELEASE_REQUIRED_CHECKS="…"`) is completed and green on the exact commit,
and `origin/main` is that commit. It stops when any of these happens:
- `gh` is missing;
- the API call fails;
- there are no check-runs;
- a required check is pending or missing;
- `origin` cannot be fetched.

A check that was re-run counts by its newest run. An RC only warns on these: its gate is the
dogfood. If CI really cannot be verified (an API outage, say) and you have checked by hand,
`--ci-unverified="<reason>"` lets a final through. The reason is required and is written into the
tag message.

### 3. Cut the RC and mark it pre-release
```sh
VER=v1.11.0
git tag -a ${VER}-rc.1 -m "${VER}-rc.1 — <one-line summary>"
git push origin ${VER}-rc.1
gh release create ${VER}-rc.1 --prerelease \
  --title "${VER}-rc.1" \
  --notes "Release candidate for ${VER}. Testing in real projects before promotion."
```
`--prerelease` keeps GitHub's "Latest" pointing at the previous **stable** release.

### 4. Dogfood the RC in real projects (the actual gate)
Start with the scripted run. It clones each consumer repo, so the real repos are untouched. It
also tries a fresh install, and prints one table:
```sh
scripts/dogfood.sh ${VER}-rc.1 ~/src/consumer-a ~/src/consumer-b     # exit 1 = do not promote
```
It fails when any of these happens:
- bootstrap or `verify` fails;
- there is no `summary.json`;
- any dimension is `error`;
- `--check` after the upgrade offers an older tag.

Those are the shapes of v1.20.0's two dogfood bugs. Findings and `skipped` dimensions are reported
in the table, not failed. Then do the manual part below and the checklist; a script cannot judge a
triage pass.

In **≥1 real consumer project** (ideally 2–3 across stacks), pin to the RC and exercise it:
```sh
# get the COMMIT the RC tag points at — `git rev-parse ${VER}-rc.1` returns the annotated tag
# OBJECT, which --expect will (correctly) refuse:
git rev-parse ${VER}-rc.1^{commit}
# in the consumer repo — point the vendored kit at the RC tag + verify that exact SHA
bash tools/security-audit-kit/bootstrap.sh ${VER}-rc.1 --expect=<rc_commit_sha>
bash tools/security-audit-kit/scan.sh all
bash tools/security-audit-kit/scan.sh doctor
# run at least one skill pass (e.g. /sec-audit) if the change touches the AI layer
```
Use the **dogfood checklist** below.

### 5. Bugs found? → fix on `main` → new RC
Fix on `main` via PR (CI green), then cut the next candidate and re-test:
```sh
git tag -a ${VER}-rc.2 -m "${VER}-rc.2 — <what changed>"; git push origin ${VER}-rc.2
gh release create ${VER}-rc.2 --prerelease --title "${VER}-rc.2" --notes "..."
```
Repeat step 4. **Never promote a commit you didn't test.**

### 6. Promote: cut the final stable tag
On the **exact commit** the last green RC points to:
```sh
git checkout main && git pull --ff-only
# ensure HEAD == the tested RC commit:
test "$(git rev-parse HEAD)" = "$(git rev-parse ${VER}-rc.2^{commit})" || echo "WARN: HEAD != tested RC"
# finalize CHANGELOG date for [X.Y.Z] if not already, commit if needed
git tag -a ${VER} -m "${VER} — <summary>"
git push origin ${VER}
gh release create ${VER} --latest \
  --title "${VER}" \
  --notes-file <(sed -n "/## \[${VER#v}\]/,/## \[/p" CHANGELOG.md | sed '$d')
```
`--latest` blesses it as the stable release consumers pick up.

`scripts/release.sh final` then fast-forwards the **`release` branch** to the tagged commit. The
plugin directory tracks `release`, not `main`: merges to `main` between releases never become a
directory version, and each release goes through the directory's checks once. The script checks
that `release` can fast-forward **before** it tags anything; if someone moved it, the final stops
with nothing pushed. A fork without a `release` branch is told so and releases as before
(`RELEASE_BRANCH=` turns the step off). By hand: `git push origin ${VER}^{commit}:refs/heads/release`.

### Kit release or plugin release

Every move of `release` is a new version in the plugin directories, and each gets its own review.
Every new version can be refused, and a version under review is held. So a final release is one of
two kinds:

| Kind | When | What moves | The directories |
|---|---|---|---|
| **Kit release** | Scanner fixes, tests, docs: `plugin/` is unchanged apart from the manifests' version | the tag, `stable`, Homebrew | Not touched; they keep showing the last plugin release |
| **Plugin release** | The skills or the plugin README changed: a milestone, such as a new skill rule | the tag, `stable`, Homebrew, **`release`** | Claude reviews the new `release`; the ChatGPT ZIP is uploaded by hand |

`release.sh final` decides this by itself (`RELEASE_PLUGIN=auto`, the default). It compares
`plugin/` at the tag with what `release` points at. It ignores the manifests' `"version"` line,
which every release bumps. If nothing else differs, `release` stays and the script says why. The
ChatGPT upload reminder is printed only when `release` moves. Override it with
`RELEASE_PLUGIN=always` (move it anyway) or `RELEASE_PLUGIN=never` (hold it for a plugin change too,
for example while a review is pending).

Merges to `main` never reach the directories, so they can be as frequent as the work needs. Collect
skill changes on `main` and ship them as one plugin release at a milestone. Before a plugin release:

- run the e2e directory checks;
- compare the skill text with `tests/eval/run_skill.sh <last plugin tag>` against the working tree.

It fast-forwards the **`stable` branch** the same way. `stable` is the users' channel: the VS Code
install link and the documented `#stable` / `--ref stable` commands install from it, and hosts update
by pulling it, so users get releases only, never unreleased `main`. It is independent of `release`:
while the Claude directory review holds `release` (`RELEASE_BRANCH=`), `stable` still moves.
`STABLE_BRANCH=` turns it off. After the push the script reads origin back and prints the repair
command if the branch did not land. By hand: `git push origin ${VER}^{commit}:refs/heads/stable`.

**The directory's plugin path is `plugin/` (R17).** The plugin lives in that folder so the
directory's checks read the plugin, not the whole kit. A submission's repository and path are fixed,
so a listing submitted with the repository root as its path cannot be moved: the folder needs a
**new submission** with path `plugin`, tracking `release`. Anything added to `plugin/` ships to every
plugin user and is read by the directory; e2e lists the folder's exact contents and fails on a file
that is not on the list.

### 7. Consumers update on their own schedule
`bootstrap.sh --check` offers them the newest **stable** release. An RC is offered only to someone
who opted into the rc channel (`--check --channel=rc` / `KIT_CHANNEL=rc`), so cutting an RC never
reaches people who did not ask for one.
Downstream repos bump their `.kit-version` (`ref` + new `SHA`) / re-run `bootstrap.sh ${VER} --expect=<sha>`
when they choose. Nothing is forced on them.

---

## Dogfood checklist (before promoting)
- [ ] `scan.sh all` runs clean (or only expected findings) on ≥1 real project.
- [ ] `scan.sh doctor` shows the expected toolchain + resolved config (e.g. `semgrep cfg … (stack-auto)`).
- [ ] New/changed dimension actually fires on a known-bad fixture and is quiet on clean input.
- [ ] `scan.sh verify` passes on the vendored copy (integrity intact after vendoring).
- [ ] If the AI layer changed: one skill pass (`/sec-audit` or the specific skill) produces a sane findings file.
- [ ] No regression in an unrelated stack (test both a Python and a JS project when touching SAST).

---

## Branch protection (recommended, one-time, optional)
Only a repo admin can set this, so on a fork it is that fork owner's choice. The kit does not
require it: `release.sh`'s CI gate reads check runs, not the protection settings. On GitHub →
Settings → Rules → Rulesets (or Branch protection) for `main`:
- Require a pull request before merging.
- Require status checks to pass: `shellcheck`, `pytest`, `e2e`, `checksums`, `self-audit`.
- Optionally also `plugin` (the `claude plugin validate --strict` job). Add it only once `main`'s
  own `ci.yml` has that job: a required check that a branch's workflow never runs leaves every
  PR from that branch waiting. Leave it out if you do not ship the plugin.
- Disallow direct pushes / force-pushes to `main`.

From the CLI, add one check to an existing ruleset without touching its other rules:
```sh
ID=$(gh api repos/OWNER/REPO/rulesets --jq '.[] | select(.name=="main-protection") | .id')
gh api repos/OWNER/REPO/rulesets/$ID \
  | jq '{name,target,enforcement,conditions,bypass_actors,rules}
        | (.rules[] | select(.type=="required_status_checks") | .parameters.required_status_checks) += [{"context":"plugin"}]' \
  | gh api -X PUT repos/OWNER/REPO/rulesets/$ID --input -
```
If you drop a job instead, also drop it from `release.sh`'s gate: `RELEASE_REQUIRED_CHECKS`.
Release tags are protected by [`.github/rulesets/release-tags.json`](.github/rulesets/release-tags.json)
(R07a, 2026-12-04): a `v*` tag can be created but not moved or deleted, except by a repo admin. A
moved tag would make the attested tarball of its release disagree with the tag, and the
release-assets workflow refuses to run then. Apply it once:
```sh
gh api -X POST repos/OWNER/REPO/rulesets --input .github/rulesets/release-tags.json
```

For the `release` and `stable` branches, [`.github/rulesets/release.json`](.github/rulesets/release.json): no
deletion, fast-forward only, and only repo admins may update them (the admin bypass is how
`release.sh final` moves them). The bypass does not skip fast-forward: both only move forward.
A repo that applied the ruleset before `stable` existed updates it with `gh api -X PUT repos/OWNER/REPO/rulesets/$ID --input .github/rulesets/release.json`.
```sh
gh api -X POST repos/OWNER/REPO/rulesets --input .github/rulesets/release.json
```

## Hotfix
For an urgent fix to the latest stable: branch from the stable tag, fix, PR to `main`, then run this
same flow as `vX.Y.(Z+1)` (a quick `-rc.1` dogfood is still worth it).

## Upgrade notes, deprecation and schema versions
Consumers update on their own schedule, often several versions at once, so what changed for *them*
has to be findable without reading every diff.

- **Every version section has `### Upgrade notes`.** `scripts/release.sh rc` refuses to tag without
  one. List only what a consumer must know or do: a changed output (`summary.json`, `evidence.json`,
  `sarif/`), a changed exit code, a new or renamed setting, a new required tool, a changed hook. If
  nothing changes for them, write `- None.` That way nobody has to guess whether the section was
  forgotten. `bootstrap.sh --check` prints these sections for every version between a consumer's pin
  and the latest release.
- **Removing or renaming a `scan.sh` command or a setting:** keep the old name working for at least
  one released version. It should print a deprecation warning that names the replacement. When it
  is finally removed, calling the old name must say what replaced it instead of failing as
  "unknown". Note both steps in the Upgrade notes of the versions that make them.
- **Schema versions.** A breaking change to `summary.json` bumps `schema_version`. A breaking change
  to `evidence.json` bumps the `security-audit-kit/evidence@N` tag. Additive fields do not bump
  either; readers must ignore unknown fields. Both files are rebuilt on every scan (`evidence.json`
  on `SARIF=1`), so an old file is never migrated in place: the first scan after an update replaces
  it. A consumer that keeps old copies reads them by their version field. The report renderer
  refuses an evidence schema it does not know rather than misreading it. Each schema doc has a
  *Migrating* section for the step.

## Notes
- Keep `CHANGELOG.md` the source of truth for release notes; the promote step extracts that section.
- Always regenerate `CHECKSUMS` (`scan.sh checksums`) whenever kit files change, before tagging —
  a stale manifest makes `scan.sh verify` fail for consumers.

## Dependabot pull requests (F44)

Dependabot proposes the pinned GitHub Actions once a week, in one grouped PR, after a 7-day
cooldown. Its `checksums` check fails every time: the workflows are listed in `CHECKSUMS`, and
Dependabot does not regenerate the manifest. Before merging one:

1. Read the diff: each `uses:` line moves to a new commit SHA with its `# vX` comment. A major
   version (`v6` -> `v7`) gets a look at that action's release notes.
2. On the PR's branch: `bash scan.sh checksums`, commit `CHECKSUMS`, push. Dependabot stops
   rebasing a branch that has someone else's commit, so do this last, right before the merge.
3. Merge when CI is green. A merge to `main` between steps 2 and 3 means regenerating again.

## Homebrew formula (R22)

After the final release is published, `.github/workflows/release-assets.yml` builds
`security-audit-kit-X.Y.Z.tar.gz` from the tag, attests it (R07a) and uploads it to the release with
its `.sha256`, `CHECKSUMS` and the `.intoto.jsonl` bundle. Wait for that run (`gh run list
--workflow release-assets.yml`), then write the formula into a checkout of the tap repository and push
it. The script downloads the asset, checks it against the `.sha256` asset and, with `gh` present, runs
`gh attestation verify`; it writes nothing when either fails:

```sh
python3 scripts/brew_formula.py vX.Y.Z --out ../homebrew-tap/Formula/security-audit-kit.rb
cd ../homebrew-tap && git commit -am "security-audit-kit X.Y.Z" && git push
```

The formula pins the attested tarball's sha256 (not GitHub's generated archive, whose bytes are not
guaranteed stable) and records the tag's commit, which `security-audit-kit init`
passes as `--expect`. It installs a launcher and `uv`; it never brings scanners of its own.
`release.sh final` prints this step.

## The OpenAI plugin directory (ChatGPT and Codex) — F43b

The OpenAI directory takes an uploaded ZIP, not a repository path. The ZIP is built from the plugin
folder (`plugin/`, R17), the same folder the Claude directory reads. After a final release:

```bash
python3 scripts/build_codex_zip.py          # -> dist/security-audit-kit-codex-<version>.zip
```

The script checks what the OpenAI pages state (name, version equal to `plugin/.claude-plugin/plugin.json`,
listing field lengths, a category, icons, no hooks, no apps, no MCP) and packages only the manifest, the icon,
the five skills and the licence. The same commit gives the same bytes. e2e builds it and checks its
contents.

What only the account owner can do, at platform.openai.com/plugins:

1. Be the organization owner, or have an owner grant **Apps Management Write**.
2. Complete individual or business **verification** in the organization settings; the directory
   shows the verified developer identity chosen at upload.
3. Upload the ZIP, choose the identity, fix anything the automated "Metadata & Skills" checks report,
   then **Submit for review** with the policy attestations. One review per plugin at a time.
4. After approval, **publish** it (it does not publish itself). Every later version is a new ZIP with
   its own checks and review outcome.

**Category (found at the first upload, 2026-11-22):** the upload refused a manifest with no
`interface.category`, with a message that suggests omitting it. The pages name it a required
"category title from the dashboard, such as Productivity or Developer Tools" and publish no list;
the kit uses `Developer Tools`. The upload then asked for `websiteURL`, `supportURL`,
`privacyPolicyURL` and `termsOfServiceURL` under `interface`, which the docs list as optional for a
skills-only ZIP; the kit points them at the repository, its issues, `PRIVACY.md` and `LICENSE`.
The same check reported **"We are not accepting more skills-only submissions at this time."** No
OpenAI page states that rule; the guidelines say only that skills-only plugins "may be subject to
additional Directory eligibility requirements". A plugin made only of skills cannot be listed
while that holds.

**Published (2026-12-15):** the block was lifted and v1.30.2 is live in the
[ChatGPT plugin directory](https://chatgpt.com/plugins/plugins_6b02dcdb93b08191a61c185cdc7e7d7d). The listing does not track a branch. **After every final release, build the ZIP
and upload it as a new version** (steps 3–4 above). Until it is approved, the listing stays one release behind.

Not in the ZIP, on purpose: the scanner (the skills drive the repo's own vendored copy), the docs,
and the test fixtures. The plugin folder has no hooks since 1.22.1 (the Claude directory takes them
only from Verified organizations, the OpenAI one not at all); the edit check is the kit's
(`install.sh --with-edit-hook`). Not stated by OpenAI, so not assumed here: fees,
verification documents, review times, a ZIP size limit.

