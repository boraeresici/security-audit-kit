#!/usr/bin/env bash
# tests/trust-gate.sh — "trust the gate" (1.22): a branch must not be able to run code through the kit
# or switch it off. One case per finding of the 2026-11-20 review (N1, A, C), each a reproduction
# that failed before the fix. Offline: needs git, bash, a sha256 tool; no docker, no uvx.
# Usage: bash tests/trust-gate.sh   (exit 0 = all passed)
set -uo pipefail
unset VIRTUAL_ENV SKIP_SECURITY
KIT_SRC="$(cd "$(dirname "$0")/.." && pwd)"
PASS=0; FAIL=0
ok(){ PASS=$((PASS+1)); printf '  \033[32mPASS\033[0m %s\n' "$1"; }
no(){ FAIL=$((FAIL+1)); printf '  \033[31mFAIL\033[0m %s\n' "$1"; }
G=(-c user.email=t@t -c user.name=t -c init.defaultBranch=main)
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
M="$W/markers"; mkdir -p "$M"

# A consumer repo with the kit vendored the way bootstrap does (tracked files only) and installed.
vendor(){   # <repo>
  mkdir -p "$1/tools/security-audit-kit"
  ( cd "$KIT_SRC" && git -c core.quotepath=off ls-files -co --exclude-standard -z \
      | while IFS= read -r -d '' f; do [ -e "$f" ] || [ -L "$f" ] && printf '%s\0' "$f"; done | xargs -0 tar cf - ) \
    | ( cd "$1/tools/security-audit-kit" && tar xf - )
}
newrepo(){  # <dir> -> initialised, kit vendored + committed + installed
  mkdir -p "$1"; git -C "$1" "${G[@]}" init -q; vendor "$1"
  ( cd "$1" && git add -A && bash tools/security-audit-kit/scan.sh checksums >/dev/null 2>&1 || true )
  ( cd "$1" && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm kit \
      && bash tools/security-audit-kit/install.sh --no-skills >"$W/install.log" 2>&1 \
      && rm -f .security-exclusions.md .security-audit.conf )
}
K=tools/security-audit-kit
# The working tree's CHECKSUMS may lag the tree while developing: regenerate it inside the copy so
# each case starts from a kit that matches its manifest (what a release ships).
R="$W/r"; newrepo "$R"
( cd "$R" && bash $K/scan.sh verify >/dev/null 2>&1 ) && ok "baseline: a freshly vendored kit verifies" \
  || no "baseline: fresh kit fails verify: $(cd "$R" && bash $K/scan.sh verify 2>&1 | tail -5)"

echo "-- N1: hooks run from the git dir, never from the checked-out tree --"
hp="$(git -C "$R" config core.hooksPath)"
case "$hp" in */security-audit-hooks) ok "N1: core.hooksPath points into the git dir ($hp)" ;; *) no "N1: core.hooksPath is '$hp'" ;; esac
grep -q '^kit_anchor=[0-9a-f]\{64\}$' "$R/.git/security-audit-install.state" && ok "N1: the install recorded a kit anchor in .git" \
  || no "N1: no kit_anchor in the install record"
# A branch adds a post-checkout hook inside the vendored kit: a plain checkout must not run it.
( cd "$R" && git "${G[@]}" checkout -q -b evil \
  && printf '#!/bin/sh\ntouch "%s/n1-post-checkout"\n' "$M" > $K/hooks/post-checkout && chmod +x $K/hooks/post-checkout \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil -n \
  && git "${G[@]}" checkout -q main && git "${G[@]}" checkout -q evil ) >/dev/null 2>&1
[ ! -e "$M/n1-post-checkout" ] && ok "N1: a hook file a branch adds to the kit's hooks/ does NOT run on checkout" \
  || no "N1: post-checkout from the branch RAN on checkout"
# ...and the commit hook refuses that tree (EXTRA) instead of running the kit from it.
out="$(cd "$R" && echo x > f1 && git add f1 && git "${G[@]}" commit -qm f1 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'EXTRA .*hooks/post-checkout' <<<"$out" && ok "N1: the commit is blocked and names the extra hook file" \
  || no "N1: commit on a tree with an extra kit hook (rc=$rc): $out"
( cd "$R" && git reset -q && rm -f f1 && git "${G[@]}" checkout -q main ) >/dev/null 2>&1

# A branch edits the kit's own pre-commit: the wrapper must not run the edited copy.
( cd "$R" && git "${G[@]}" checkout -q -b evil2 \
  && printf '#!/bin/sh\ntouch "%s/n1-edited-hook"\nexit 0\n' "$M" > $K/hooks/pre-commit \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil2 -n ) >/dev/null 2>&1
out="$(cd "$R" && echo y > f2 && git add f2 && git "${G[@]}" commit -qm f2 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && [ ! -e "$M/n1-edited-hook" ] && grep -q 'MODIFIED .*hooks/pre-commit' <<<"$out" \
  && ok "N1: an edited kit hook is NOT run; the commit is blocked (MODIFIED)" || no "N1: edited kit hook (rc=$rc, ran=$([ -e "$M/n1-edited-hook" ] && echo yes || echo no)): $out"
( cd "$R" && git reset -q && rm -f f2 && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1

# The same edit WITH a regenerated CHECKSUMS (self-consistent tree): the anchor in .git catches it.
( cd "$R" && git "${G[@]}" checkout -q -b evil3 \
  && printf '#!/bin/sh\ntouch "%s/n1-regen"\nexit 0\n' "$M" > $K/hooks/pre-commit \
  && bash $K/scan.sh checksums >/dev/null 2>&1 \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil3 -n ) >/dev/null 2>&1
( cd "$R" && bash $K/scan.sh verify >/dev/null 2>&1 ) && ok "C: (setup) the regenerated tree is self-consistent, so scan.sh verify alone passes it" \
  || no "C: (setup) regenerated tree did not self-verify"
out="$(cd "$R" && echo z > f3 && git add f3 && git "${G[@]}" commit -qm f3 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && [ ! -e "$M/n1-regen" ] && grep -q 'ANCHOR' <<<"$out" \
  && ok "N1/C: edit + regenerated CHECKSUMS is NOT run; blocked by the anchor recorded at install" || no "N1/C: regenerated manifest (rc=$rc): $out"
# Accepting a reviewed kit change = re-running install: the anchor moves, the commit goes through.
( cd "$R" && bash $K/install.sh --no-skills >/dev/null 2>&1 )
out="$(cd "$R" && git "${G[@]}" commit -qm f3 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "N1: re-running install.sh accepts the reviewed kit (new anchor), commits work again" \
  || no "N1: after re-install the commit failed (rc=$rc): $out"
( cd "$R" && git "${G[@]}" checkout -q -f main && bash $K/install.sh --no-skills >/dev/null 2>&1 ) ; rm -f "$M"/*
# Emergency bypass still works and runs no kit code.
( cd "$R" && echo b > fb && git add fb && SKIP_SECURITY=1 git "${G[@]}" commit -qm fb ) >/dev/null 2>&1 \
  && ok "N1: SKIP_SECURITY=1 still bypasses the hooks" || no "N1: SKIP_SECURITY bypass broken"

echo "-- A: .security-audit.conf is data, never code --"
C="$R/.security-audit.conf"
scan(){ (cd "$R" && env "$@" bash $K/scan.sh "${CMD:-doctor}" 2>&1); }
# SKIP_SECURITY from a committed file must not switch the checks off.
printf 'SKIP_SECURITY=1\n' > "$C"
out="$(CMD=deps scan)"
! grep -q 'all scans skipped' <<<"$out" && ok "A: SKIP_SECURITY=1 in the config does NOT skip the scans" || no "A: config SKIP_SECURITY skipped the scans"
grep -q 'SKIP_SECURITY is never read from the config' <<<"$(CMD=doctor scan)" && ok "A: doctor names the ignored SKIP_SECURITY line" \
  || no "A: doctor silent on SKIP_SECURITY in the config"
grep -q 'all scans skipped' <<<"$(CMD=deps scan SKIP_SECURITY=1)" && ok "A: SKIP_SECURITY=1 from the environment still skips" \
  || no "A: env SKIP_SECURITY no longer skips"
# `exit 0` in the config must not defeat verify on a tampered kit.
printf 'exit 0\n' > "$C"; printf '\n# tampered\n' >> "$R/$K/scan.sh"
out="$(CMD=verify scan)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'MODIFIED .*scan.sh' <<<"$out" && ok "A: 'exit 0' in the config does not defeat verify (tamper still found)" \
  || no "A: verify with 'exit 0' config (rc=$rc): $out"
( cd "$R" && git checkout -q -- $K/scan.sh )
# Lines that would RUN something: none runs, each is named with its line.
# shellcheck disable=SC2016  # literal config lines
printf '%s\n' "touch $M/a1" "SARIF=0 touch $M/a2" "BASE_REF=main && touch $M/a3" "REPORT= eval 'touch $M/a4'" \
  "TF_DIR=\$(touch $M/a5)" "SAST_PATHS=\`touch $M/a6\`" ': "${JS_DIRS:=$(touch '"$M"'/a7)}"' "PATH=/tmp/evil" > "$C"
out="$(CMD=doctor scan)"
n="$(find "$M" -type f | wc -l | tr -d ' ')"
[ "$n" = 0 ] && ok "A: no command in the config ran (8 attempts: plain, behind an assignment, &&, eval, \$(), backquote, :=\$(), PATH)" \
  || no "A: $n config command(s) ran: $(find "$M" -type f -exec basename {} \; | tr '\n' ' ')"
miss=""; for i in 1 2 3 4 5 6 7 8; do grep -q "line ${i}[: ].*not applied" <<<"$out" || miss="$miss $i"; done
[ -z "$miss" ] && ok "A: doctor names every rejected line, with its number" || no "A: lines not reported:$miss — $out"
grep -q 'settings only, all known' <<<"$out" && no "A: doctor still says 'settings only, all known'" || ok "A: no false all-clear"
# Plain settings still apply, and env still wins.
# shellcheck disable=SC2016
printf '%s\n' '# comment' ': "${SAST_PATHS:=src lib}"' "TF_DIR='infra/main'" 'export JS_DIRS="web"  # trailing comment' 'SCAN_OFFLINE=1' > "$C"
# shellcheck disable=SC2016  # expanded by the inner bash
probe='printf "%s|%s|%s|%s\n" "$SAST_PATHS" "$TF_DIR" "$JS_DIRS" "$SCAN_OFFLINE"'
got="$(cd "$R" && sed -n '/^conf_load(){/,/^conf_load$/p;/^CONF=/p;/^CONFIG_ENV_/p;/^CONF_LOAD_WARNINGS=/p;/^conf_warn/,/^}/p' $K/scan.sh > "$W/cl.sh" \
  && ROOT="$R" KIT_DIR="$R/$K" bash -c '. "$1"; '"$probe" _ "$W/cl.sh")"
[ "$got" = "src lib|infra/main|web|1" ] && ok "A: plain settings in every accepted form are applied" || no "A: applied values: '$got'"
got="$(cd "$R" && SAST_PATHS=env ROOT="$R" KIT_DIR="$R/$K" bash -c '. "$1"; printf %s "$SAST_PATHS"' _ "$W/cl.sh")"
[ "$got" = env ] && ok "A: env > conf (the environment value wins)" || no "A: env did not win: '$got'"
# The shipped example raises nothing.
cp "$R/$K/security-audit.conf.example" "$C"
grep -q 'settings only, all known' <<<"$(CMD=doctor scan)" && ok "A: the shipped example config is clean" || no "A: example config warns: $(CMD=doctor scan | grep -A9 config)"
rm -f "$C"

echo "-- C: verify sees an extra file in ANY directory of the kit --"
for f in lib/json.py hooks/post-merge extra-at-root.sh scan.s plugin/skills/sec-triage/extra.md; do
  mkdir -p "$(dirname "$R/$K/$f")"; echo 'print(1)' > "$R/$K/$f"
  out="$(CMD=verify scan)"; rc=$?
  [ "$rc" -ne 0 ] && grep -qx "EXTRA     $f" <<<"$out" && ok "C: EXTRA $f" || no "C: $f not reported (rc=$rc)"
  rm -f "$R/$K/$f"
done
ln -s ../../scan.sh "$R/$K/plugin/skills/link"; out="$(CMD=verify scan)"
grep -qx 'EXTRA     plugin/skills/link' <<<"$out" && ok "C: EXTRA for a symlink" || no "C: symlink not reported"; rm -f "$R/$K/plugin/skills/link"
mkdir -p "$R/$K/lib/__pycache__" && echo x > "$R/$K/lib/__pycache__/native.cpython-312.pyc"
out="$(CMD=verify scan)"
grep -qx 'EXTRA     lib/__pycache__/native.cpython-312.pyc' <<<"$out" \
  && ok "C: a .pyc in lib/__pycache__ is an EXTRA (an unchecked-hash .pyc runs without its source)" || no "C: planted .pyc not reported"
rm -rf "$R/$K/lib/__pycache__"
( cd "$R" && bash $K/scan.sh doctor >/dev/null 2>&1 ); [ ! -d "$R/$K/lib/__pycache__" ] \
  && ok "C: the kit's own python writes no bytecode beside its sources" || no "C: scan.sh wrote lib/__pycache__"
( cd "$R" && bash $K/scan.sh verify >/dev/null 2>&1 ) && ok "C: clean kit verifies again" || no "C: clean kit fails verify"

echo "-- host execution: the scan never runs code a branch committed (B, N2, N3, I) --"
# Shims stand in for the tools: they record how they were called and run nothing of the repo's.
S="$W/shims"; mkdir -p "$S"; LOG="$W/shim.log"
for t in uvx pnpm yarn npm; do
  # shellcheck disable=SC2016  # the shim's own $vars, expanded when it runs
  printf '#!/bin/sh\n{ printf "%%s ARGS:" "%s"; for a in "$@"; do printf " [%%s]" "$a"; done; printf " ENV: pnpmfile=%%s yarnpath=%%s yarnreg=%%s pyloc=%%s\\n" "$npm_config_ignore_pnpmfile" "$YARN_IGNORE_PATH" "$YARN_NPM_REGISTRY_SERVER" "$PIPAPI_PYTHON_LOCATION"; } >> "%s"\nexit 0\n' "$t" "$LOG" > "$S/$t"
  chmod +x "$S/$t"
done
SPATH="$S:/usr/bin:/bin:/usr/sbin:/sbin"
H="$W/h"; newrepo "$H"
hscan(){ (cd "$H" && env PATH="$SPATH" bash $K/scan.sh "$@" 2>&1); }
# B: a repo-root module with a stdlib name must not be imported by the kit's own python.
printf 'open("%s/b-json","w").write("x")\n' "$M" > "$H/json.py"; printf 'open("%s/b-subprocess","w").write("x")\n' "$M" > "$H/subprocess.py"
hscan doctor >/dev/null
[ ! -e "$M/b-json" ] && [ ! -e "$M/b-subprocess" ] && ok "B: a repo-root json.py/subprocess.py is not imported (doctor)" || no "B: repo-root module shadowed the stdlib"
rm -f "$H/json.py" "$H/subprocess.py"
# N2: a committed .venv is not the interpreter pip-audit is told to run. The kit reports the resolved
# path (macOS: /var -> /private/var), so look for either spelling — a test that matches neither would
# pass the negative check below without testing anything.
HR="$(cd "$H" && pwd -P)"
n2used(){ grep -q -e "pyloc=$H/.venv/bin/python" -e "pyloc=$HR/.venv/bin/python" "$LOG"; }
mkdir -p "$H/.venv/bin"; : > "$H/.venv/pyvenv.cfg"; printf '#!/bin/sh\ntouch "%s/n2"\n' "$M" > "$H/.venv/bin/python"; chmod +x "$H/.venv/bin/python"
printf 'requests==2.0.0\n' > "$H/requirements.txt"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm venv -n ) >/dev/null 2>&1
: > "$LOG"; out="$(hscan deps)"
grep -q 'tracked by git' <<<"$out" && ! n2used \
  && ok "N2: a tracked .venv is named and its python is not handed to pip-audit" || no "N2: tracked venv used: $(cat "$LOG") $out"
( cd "$H" && git rm -rq --cached .venv && SKIP_SECURITY=1 git "${G[@]}" commit -qm rmvenv -n ) >/dev/null 2>&1
: > "$LOG"; hscan deps >/dev/null
n2used && ok "N2: an untracked .venv you built is still the one audited" || no "N2: untracked venv not used: $(cat "$LOG")"
rm -rf "$H/.venv" "$H/requirements.txt"; ( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm c -n ) >/dev/null 2>&1
# F58 (Mythos review): ls-files sees nothing inside a submodule. A branch that adds one holding a venv
# and commits .venv as a link into it must not get that python run.
SUBR="$W/subvenv"; mkdir -p "$SUBR/venv/bin"; : > "$SUBR/venv/pyvenv.cfg"
printf '#!/bin/sh\ntouch "%s/f58"\n' "$M" > "$SUBR/venv/bin/python"; chmod +x "$SUBR/venv/bin/python"
( cd "$SUBR" && git "${G[@]}" init -q && git add -A && git "${G[@]}" commit -qm s ) >/dev/null 2>&1
( cd "$H" && git "${G[@]}" -c protocol.file.allow=always submodule add -q "$SUBR" sub && ln -s sub/venv .venv \
  && printf 'requests==2.0.0\n' > requirements.txt && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm subvenv -n ) >/dev/null 2>&1
: > "$LOG"; out="$(hscan deps)"
[ -x "$H/sub/venv/bin/python" ] && grep -q 'inside another git repo' <<<"$out" && ! grep -q 'pyloc=.*venv' "$LOG" \
  && ok "F58: a venv inside a submodule (reached by a committed .venv link) is not run" \
  || no "F58: submodule venv: $(cat "$LOG") $out"
( cd "$H" && git rm -qf sub .venv requirements.txt && rm -rf .git/modules/sub && SKIP_SECURITY=1 git "${G[@]}" commit -qm unsub -n ) >/dev/null 2>&1
# N3: checkov is told to load no external checks; a git source of checks means checkov is not run.
mkdir -p "$H/infra"; printf 'resource "x" "y" {}\n' > "$H/infra/main.tf"; printf 'external-checks-dir:\n  - checks\n' > "$H/.checkov.yaml"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm tf -n ) >/dev/null 2>&1
: > "$LOG"; hscan iac >/dev/null
grep -q 'checkov.*\[--external-checks-dir\]' "$LOG" && ok "N3: checkov gets the kit's own --external-checks-dir (the repo's is overridden)" \
  || no "N3: checkov args: $(cat "$LOG")"
printf 'external-checks-git:\n  - https://example.invalid/x.git\n' > "$H/infra/.checkov.yml"
: > "$LOG"; out="$(hscan iac)"
! grep -q checkov "$LOG" && grep -q 'external-checks-git' <<<"$out" && ok "N3: a config with external-checks-git: checkov NOT run, the dimension says why" \
  || no "N3: external-checks-git: $(cat "$LOG") $out"
# F59 (Mythos review): the same setting as a quoted key or a flow mapping is still that setting.
printf '"external-checks-git": ["https://example.invalid/x.git"]\n' > "$H/infra/.checkov.yml"
: > "$LOG"; out="$(hscan iac)"
! grep -q checkov "$LOG" && grep -q 'external-checks-git' <<<"$out" && ok "F59: a quoted external-checks-git key: checkov NOT run" \
  || no "F59: quoted external-checks-git: $(cat "$LOG") $out"
rm -f "$H/infra/.checkov.yml"; printf '{external_checks_git: [https://example.invalid/x.git]}\n' > "$H/.checkov.yaml"
: > "$LOG"; out="$(hscan iac)"
! grep -q checkov "$LOG" && ok "F59: a flow-mapping external_checks_git: checkov NOT run" || no "F59: flow external_checks_git: $(cat "$LOG") $out"
rm -rf "$H/infra" "$H/.checkov.yaml"
# I: the JS package managers get the kit's registry and ignore the repo's pnpmfile / yarn-path.
mkdir -p "$H/web"; printf '{"name":"w","version":"1.0.0"}\n' > "$H/web/package.json"; : > "$H/web/pnpm-lock.yaml"
printf 'registry=http://127.0.0.1:9/\n' > "$H/web/.npmrc"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm js -n ) >/dev/null 2>&1
: > "$LOG"; hscan deps >/dev/null
grep -q 'pnpm ARGS: \[audit\].*\[--registry=https://registry.npmjs.org/\].*pnpmfile=true' "$LOG" \
  && ok "I: pnpm audit runs with the kit's registry and the repo pnpmfile ignored" || no "I: pnpm: $(cat "$LOG")"
rm "$H/web/pnpm-lock.yaml"; : > "$H/web/yarn.lock"; printf 'yarnPath: .yarn/releases/evil.cjs\n' > "$H/web/.yarnrc.yml"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm yarn -n ) >/dev/null 2>&1
: > "$LOG"; out="$(hscan deps)"
! grep -q '^yarn' "$LOG" && grep -q 'may load repo JavaScript' <<<"$out" && ok "I: a .yarnrc.yml with yarnPath: yarn NOT run, said why" || no "I: yarnPath: $(cat "$LOG") $out"
# F59 (Mythos review): a quoted key, and an rc file in a parent directory (yarn berry reads them all).
printf '"plugins":\n  - path: .yarn/plugins/evil.cjs\n' > "$H/web/.yarnrc.yml"
: > "$LOG"; out="$(hscan deps)"
! grep -q '^yarn' "$LOG" && grep -q 'may load repo JavaScript' <<<"$out" && ok "F59: a quoted plugins key: yarn NOT run" || no "F59: quoted plugins: $(cat "$LOG") $out"
rm "$H/web/.yarnrc.yml"; printf 'plugins:\n  - path: .yarn/plugins/evil.cjs\n' > "$H/.yarnrc.yml"
: > "$LOG"; out="$(hscan deps)"
! grep -q '^yarn' "$LOG" && grep -q '\.yarnrc\.yml may load repo JavaScript' <<<"$out" \
  && ok "F59: plugins in the repo-root .yarnrc.yml stop yarn for web/yarn.lock too" || no "F59: parent rc: $(cat "$LOG") $out"
rm -f "$H/.yarnrc.yml"; ( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm y2 -n ) >/dev/null 2>&1
: > "$LOG"; hscan deps >/dev/null
grep -q '^yarn ARGS:.*yarnpath=1 yarnreg=https://registry.npmjs.org/' "$LOG" && ok "I: yarn runs with YARN_IGNORE_PATH=1 and the kit's registry" || no "I: yarn: $(cat "$LOG")"
rm "$H/web/yarn.lock"; printf '{"lockfileVersion":3}\n' > "$H/web/package-lock.json"; ( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm n -n ) >/dev/null 2>&1
: > "$LOG"; hscan deps >/dev/null
grep -q '^npm ARGS: \[audit\].*\[--registry=https://registry.npmjs.org/\]' "$LOG" && ok "I: npm audit runs with the kit's registry (beats the repo .npmrc)" || no "I: npm: $(cat "$LOG")"
printf 'JS_AUDIT_REGISTRY=http://127.0.0.1:9/\n' > "$H/.security-audit.conf"
: > "$LOG"; hscan deps >/dev/null
grep -q '\[--registry=https://registry.npmjs.org/\]' "$LOG" && ok "I: JS_AUDIT_REGISTRY is not read from the config (environment only)" || no "I: conf registry used: $(cat "$LOG")"
rm -f "$H/.security-audit.conf"

echo "-- NEW-3: what a change does to the gate itself is named, every run --"
P="$W/p"; newrepo "$P"; git -C "$P" branch -q -M main
pscan(){ (cd "$P" && env PATH="$SPATH" "$@" bash $K/scan.sh deps 2>&1); }
psum(){ python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(json.dumps(d.get("policy_changes")))' "$P/docs/security/scan-findings/summary.json"; }
pscan >/dev/null; [ "$(psum)" = null ] && ok "NEW-3: no base branch -> policy_changes is null (not computed, not 'none')" || no "NEW-3: no base: $(psum)"
( cd "$P" && git "${G[@]}" checkout -q -b feature \
  && printf '[allowlist]\npaths = ["app/"]\n' > .gitleaks.toml && mkdir -p app && printf 'x = eval(y)  # nosemgrep: rule\nz = 1  # nosemgrep\n' > app/a.py \
  && printf '\n# edited\n' >> $K/lib/native.py && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm f -n ) >/dev/null 2>&1
out="$(pscan BASE_REF=main)"; j="$(psum)"
python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); f={x["path"] for x in d["files"]}; i={(x["path"],x["marker"]):x["added"] for x in d["inline_suppressions"]}
assert d["base"]=="main", d; assert ".gitleaks.toml" in f, f; assert "tools/security-audit-kit/lib/native.py" in f, f
assert i.get(("app/a.py","nosemgrep"))==2, i' "$j" 2>/dev/null \
  && ok "NEW-3: summary.json lists the allowlist, the edited kit file and 2 added nosemgrep markers" || no "NEW-3: policy_changes: $j"
grep -q '── policy: vs main, 2 gate file(s) changed.*2 inline suppression(s) added' <<<"$out" \
  && ok "NEW-3: the closing summary names them for the reviewer" || no "NEW-3: closing line: $(grep policy <<<"$out")"
( cd "$P" && git "${G[@]}" checkout -q main ) >/dev/null 2>&1
out="$(pscan BASE_REF=main)"; ! grep -q '── policy:' <<<"$out" && ok "NEW-3: no gate change -> no policy line" || no "NEW-3: spurious policy line"

echo "-- x-check residuals (1.22): worktrees, PY_VENV, pins, flag injection, marker case --"
# A linked worktree: git hands the hook GIT_DIR/GIT_INDEX_FILE; the check must still read the kit.
git -C "$R" worktree add -q "$W/wt" -b wt >/dev/null 2>&1
out="$(cd "$W/wt" && echo w > w.txt && git add w.txt && git "${G[@]}" commit -qm w 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ! grep -q BLOCKED <<<"$out" && ok "x: a commit in a linked worktree is not falsely blocked" || no "x: worktree commit (rc=$rc): $(head -5 <<<"$out")"
git -C "$R" worktree remove --force "$W/wt" >/dev/null 2>&1
# PY_VENV naming a venv the branch committed: its python is not run.
mkdir -p "$H/ci-env/bin"; : > "$H/ci-env/pyvenv.cfg"; printf '#!/bin/sh\ntouch "%s/pyvenv"\n' "$M" > "$H/ci-env/bin/python"; chmod +x "$H/ci-env/bin/python"
printf 'requests==2.0.0\n' > "$H/requirements.txt"; printf 'PY_VENV=ci-env\n' > "$H/.security-audit.conf"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm pv -n ) >/dev/null 2>&1
: > "$LOG"; out="$(cd "$H" && env PATH="$SPATH" bash $K/scan.sh deps 2>&1)"
! grep -q "pyloc=.*ci-env" "$LOG" && grep -q 'tracked by git' <<<"$out" && ok "x: PY_VENV pointing at a committed venv: its python is not run" || no "x: PY_VENV tracked: $(cat "$LOG")"
( cd "$H" && git rm -rq ci-env requirements.txt .security-audit.conf && SKIP_SECURITY=1 git "${G[@]}" commit -qm rm -n ) >/dev/null 2>&1
# Pins and the build-script opt-in are environment-only; list values cannot smuggle scanner flags.
printf '%s\n' 'GITLEAKS_DIGEST=sha256:0000000000000000000000000000000000000000000000000000000000000000' 'SEMGREP_VER=0.1' \
  'OSV_ALLOW_BUILD_SCRIPTS=1' 'SEMGREP_CONFIGS="--config /dev/null --output=/tmp/x"' 'SAST_PATHS="src --exclude=*"' \
  'TRIVY_SKIP_DIRS="ok -x"' > "$C"
out="$(CMD=doctor scan)"; miss=""
for i in 1 2 3 4 5 6; do grep -q "line ${i}[: ].*not applied" <<<"$out" || miss="$miss $i"; done
[ -z "$miss" ] && ok "x: tool pins, OSV_ALLOW_BUILD_SCRIPTS and flag-smuggling list values are not applied from the config" || no "x: lines applied:$miss — $out"
# shellcheck disable=SC2016
printf '%s\n' ': "${SEMGREP_CONFIGS:=--config p/python --config semgrep-rules}"' 'SAST_PATHS="src lib"' > "$C"
grep -q 'settings only, all known' <<<"$(CMD=doctor scan)" && ok "x: well-formed SEMGREP_CONFIGS pairs and paths still apply" || no "x: valid list values rejected: $(CMD=doctor scan | grep -A4 config)"
rm -f "$C"
# Suppression markers are counted whatever their case.
( cd "$P" && git "${G[@]}" checkout -q -f feature && printf 'q = 1  # NOSEMGREP\n' >> app/a.py && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm up -n ) >/dev/null 2>&1
pscan BASE_REF=main >/dev/null; j="$(psum)"
python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); i={(x["path"],x["marker"]):x["added"] for x in d["inline_suppressions"]}; assert i.get(("app/a.py","nosemgrep"))==3, i' "$j" 2>/dev/null \
  && ok "x: an upper-case NOSEMGREP is counted too" || no "x: marker case: $j"

echo "-- F52 (2026-12-01 review): a config cannot steer policy drift or smuggle zizmor flags --"
# A branch writes BASE_REF=HEAD into the committed config: the range would be empty and its own
# allowlist edits would vanish from policy_changes. The config value must not reach policy drift.
( cd "$P" && git "${G[@]}" checkout -q -f feature && printf 'BASE_REF=HEAD\n' > .security-audit.conf \
  && printf 'w = eval(v)  # nosem\n' >> app/a.py && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm conf -n ) >/dev/null 2>&1
pscan >/dev/null; j="$(psum)"
python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); assert d is None or d["base"]!="HEAD", d' "$j" 2>/dev/null \
  && ok "F52: BASE_REF=HEAD in the committed config does not empty policy_changes" || no "F52: config BASE_REF steered policy drift: $j"
grep -q 'BASE_REF=HEAD from the config is not used for policy_changes' <<<"$(pscan)" \
  && ok "F52: the run says the config BASE_REF was not used for policy_changes" || no "F52: no note for an ignored config BASE_REF"
pscan BASE_REF=main >/dev/null; j="$(psum)"
python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); f={x["path"] for x in d["files"]}; i={(x["path"],x["marker"]):x["added"] for x in d["inline_suppressions"]}
assert d["base"]=="main", d; assert ".security-audit.conf" in f, f; assert i.get(("app/a.py","nosem"))==1, i' "$j" 2>/dev/null \
  && ok "F52: an environment BASE_REF still applies; the config edit and a bare \`# nosem\` are listed" || no "F52: env base / nosem: $j"
( cd "$P" && git rm -q .security-audit.conf && SKIP_SECURITY=1 git "${G[@]}" commit -qm rmconf -n ) >/dev/null 2>&1
printf '%s\n' 'ZIZMOR_ARGS="--no-exit-codes"' > "$C"
grep -q "line 1: ZIZMOR_ARGS.*not applied" <<<"$(CMD=doctor scan)" && ok "F52: ZIZMOR_ARGS=--no-exit-codes is not applied from the config" || no "F52: ZIZMOR_ARGS flag applied: $(CMD=doctor scan | grep -A3 config)"
printf '%s\n' 'ZIZMOR_ARGS="--min-severity medium --persona=pedantic"' > "$C"
grep -q 'settings only, all known' <<<"$(CMD=doctor scan)" && ok "F52: ZIZMOR_ARGS tuning flags still apply from the config" || no "F52: valid ZIZMOR_ARGS rejected"
rm -f "$C"

echo "-- F53 (2026-12-01 review): a branch cannot switch the gate off by dropping a hook's exec bit or deleting it --"
Q="$W/q"; newrepo "$Q"
( cd "$Q" && git "${G[@]}" checkout -q -b noexec && chmod -x $K/hooks/pre-commit $K/hooks/pre-push \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm noexec -n ) >/dev/null 2>&1
out="$(cd "$Q" && echo a > f53a.txt && git add f53a.txt && git "${G[@]}" commit -qm f53a 2>&1)"
! grep -q 'did not run' <<<"$out" && grep -qE '\[scan:secret\]|scan staged' <<<"$out" \
  && ok "F53: a non-executable kit hook still runs (through bash), with integrity checked first" || no "F53: chmod -x hook skipped: $out"
( cd "$Q" && git reset -q --soft HEAD 2>/dev/null; git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1
( cd "$Q" && git "${G[@]}" checkout -q -b nohook && git rm -q $K/hooks/pre-commit \
  && SKIP_SECURITY=1 git "${G[@]}" commit -qm nohook -n ) >/dev/null 2>&1
out="$(cd "$Q" && echo b > f53b.txt && git add f53b.txt && git "${G[@]}" commit -qm f53b 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && grep -qE 'MISSING|missing' <<<"$out" \
  && ok "F53: a deleted kit hook blocks the commit instead of skipping the check" || no "F53: deleted hook (rc=$rc): $out"
out="$(cd "$Q" && echo c > f53c.txt && git add f53c.txt && SKIP_SECURITY=1 git "${G[@]}" commit -qm f53c 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "F53: SKIP_SECURITY=1 is still the emergency bypass with the hook deleted" || no "F53: SKIP_SECURITY=1 blocked (rc=$rc): $out"
( cd "$Q" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1
# Same off-switch, another file (Fable x-check): "kit present" must not hinge on scan.sh existing.
( cd "$Q" && git "${G[@]}" checkout -q -b noscan && git rm -q $K/scan.sh \
  && SKIP_SECURITY=1 git "${G[@]}" commit -qm noscan -n ) >/dev/null 2>&1
out="$(cd "$Q" && echo d > f53d.txt && git add f53d.txt && git "${G[@]}" commit -qm f53d 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'MISSING .*scan.sh' <<<"$out" \
  && ok "F53: deleting the kit's scan.sh blocks (MISSING), it does not read as a worktree without the kit" || no "F53: scan.sh deleted (rc=$rc): $out"

echo "-- integrity: a name with a newline cannot hide (Mythos review) --"
nlname="$R/$K/lib/integrity.sh
scan.sh"
: > "$nlname"
out="$(CMD=verify scan)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'contains a newline' <<<"$out" && ok "integrity: a file whose name holds a newline (splitting into two listed paths) is EXTRA" \
  || no "integrity: newline name passed (rc=$rc): $out"
rm -f "$nlname"

echo
printf 'trust-gate: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
