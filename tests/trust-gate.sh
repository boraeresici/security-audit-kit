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
# E2E_FAIL_FAST=1 stops at the first failure: tests/mutants.py needs only "did it go red" (F47).
no(){ FAIL=$((FAIL+1)); printf '  \033[31mFAIL\033[0m %s\n' "$1"; [ "${E2E_FAIL_FAST:-0}" = 1 ] && exit 1; return 0; }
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
# plant <file> <marker>: a line that touches $M/<marker>, as line 2, so it runs whenever the file runs
# (appended at the end it sat after the script's own `exit` and proved nothing).
plant(){ python3 -I - "$1" "$M/$2" <<'PY'
import sys
p, m = sys.argv[1], sys.argv[2]
lines = open(p).read().split("\n")
lines.insert(1, 'touch "%s"' % m)
open(p, "w").write("\n".join(lines))
PY
}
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
# F54b: the block message must not hand an agent the way to accept the change (Fable review).
grep -q 'An agent stops here' <<<"$out" && ! grep -q 'Accept it' <<<"$out" \
  && ok "F54b: the git hook's block message tells an agent to stop, not how to accept" || no "F54b: block message: $out"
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
got="$(cd "$R" && sed -n '/^conf_realpath(){/,/^}/p;/^conf_load(){/,/^conf_load$/p;/^CONF=/p;/^CONFIG_ENV_/p;/^CONF_LOAD_WARNINGS=/p;/^conf_warn/,/^}/p' $K/scan.sh > "$W/cl.sh" \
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
# The uvx tools run on a pinned Python (UAT-6: uv 0.13 picked 3.14, where guarddog cannot install).
grep -q 'uvx ARGS: \[--python\] \[3.12\] \[--from\]' "$LOG" \
  && ok "UAT-6: uvx tools run with the pinned --python 3.12, not uv's default" || no "UAT-6: uvx args: $(head -1 "$LOG")"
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
grep -q '── policy: vs main, 1 gate file(s) changed (.gitleaks.toml), the vendored kit changed (1 file(s).*2 inline suppression(s) added' <<<"$out" \
  && ok "NEW-3: the closing summary names them for the reviewer" || no "NEW-3: closing line: $(grep policy <<<"$out")"
# UAT-1 after the Fable review: the kit is shown apart, never hidden. A policy file planted inside
# the kit is still named, a marker in a planted kit file is counted (as "inside the kit"), and an
# added source line that looks like a diff header ("++ b/<kit>/x") does not re-attribute markers.
( cd "$P" && git "${G[@]}" checkout -q main && git "${G[@]}" checkout -q -b hide \
  && printf 'x\n' > $K/.semgrepignore && printf 'k = 1  # gitleaks:allow\n' > $K/planted.py \
  && mkdir -p src && printf '"""\n++ b/tools/security-audit-kit/x\n"""\nt = 1  # gitleaks:allow\nu = 2  # nosemgrep\n' > src/s.py \
  && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm hide -n ) >/dev/null 2>&1
out="$(pscan BASE_REF=main)"; line="$(grep '── policy:' <<<"$out")"
grep -q 'tools/security-audit-kit/.semgrepignore' <<<"$line" && grep -q 'inline suppression(s) added (+1 inside the vendored kit' <<<"$line" \
  && python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1]))["policy_changes"]; i={(x["path"],x["marker"]) for x in d["inline_suppressions"]}
assert ("src/s.py","gitleaks:allow") in i and ("src/s.py","nosemgrep") in i and ("tools/security-audit-kit/planted.py","gitleaks:allow") in i, i' "$P/docs/security/scan-findings/summary.json" 2>/dev/null \
  && ok "UAT-1: a policy file and a marker planted in the kit are shown, and a fake diff header hides nothing" \
  || no "UAT-1: hidden by the kit summary: $line"
# F48 review: a `-diff` attribute turns the diff into "Binary files differ". The marker behind it
# is still counted (git diff --text), and the attribute file is itself named as a gate change.
( cd "$P" && git "${G[@]}" checkout -q -f main && git "${G[@]}" checkout -q -b attr \
  && printf '*.py -diff\n' > .gitattributes && mkdir -p app && printf 'v = 1  # nosemgrep\n' > app/b.py \
  && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm attr -n ) >/dev/null 2>&1
pscan BASE_REF=main >/dev/null
python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1]))["policy_changes"]; f={x["path"] for x in d["files"]}; i={(x["path"],x["marker"]) for x in d["inline_suppressions"]}
assert ".gitattributes" in f, f; assert ("app/b.py","nosemgrep") in i, i' "$P/docs/security/scan-findings/summary.json" 2>/dev/null \
  && ok "F48: a -diff attribute hides no marker, and .gitattributes is named as a gate change" || no "F48: -diff attribute: $(psum)"
( cd "$P" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1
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
# F61 (Mythos review): a path from the committed config must stay in the repo.
mkdir -p "$W/outside/venv/bin" "$W/outside/code"; : > "$W/outside/venv/pyvenv.cfg"
printf '#!/bin/sh\ntouch "%s/f61-venv"\n' "$M" > "$W/outside/venv/bin/python"; chmod +x "$W/outside/venv/bin/python"
printf 'x = 1\n' > "$W/outside/code/a.py"; printf 'requests==2.0.0\n' > "$H/requirements.txt"
OUTREL="$(python3 -I -c 'import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$W/outside" "$H")"
printf 'PY_VENV=%s/venv\n' "$OUTREL" > "$H/.security-audit.conf"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm f61 -n ) >/dev/null 2>&1
: > "$LOG"; out="$(hscan deps)"
! grep -q "pyloc=.*outside" "$LOG" && [ ! -e "$M/f61-venv" ] && grep -q 'config: 1 warning' <<<"$out" \
  && grep -q 'PY_VENV=.*is not a plain path inside the repo' <(hscan doctor) \
  && ok "F61: PY_VENV=../… from the config is not applied; that python is not run" || no "F61: PY_VENV outside: $(cat "$LOG") $out"
ln -s "$W/outside/code" "$H/codelink"; printf 'SAST_PATHS=codelink\n' > "$H/.security-audit.conf"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm f61b -n ) >/dev/null 2>&1
: > "$LOG"; out="$(hscan sast)"
! grep -q "codelink\|outside" "$LOG" && grep -q 'config: 1 warning' <<<"$out" \
  && grep -q 'SAST_PATHS=codelink is not a plain path inside the repo' <(hscan doctor) \
  && ok "F61: SAST_PATHS through a committed link out of the repo is not applied; semgrep is not pointed there" \
  || no "F61: SAST_PATHS link: $(cat "$LOG") $out"
printf 'TRIVY_CACHE=%s/tcache\n' "$W" > "$H/.security-audit.conf"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm f61c -n ) >/dev/null 2>&1
out="$(hscan doctor)"
grep -q 'docker volume named security-audit-' <<<"$out" && ! grep -q "$W/tcache" <<<"$out" \
  && ok "F61: TRIVY_CACHE=/path from the config is not applied (a volume name only)" || no "F61: TRIVY_CACHE path: $out"
out="$(cd "$H" && env PATH="$SPATH" PY_VENV="$W/outside/venv" bash $K/scan.sh deps 2>&1)"
grep -q "pyloc=.*outside/venv" "$LOG" || grep -q 'PY_VENV' <<<"$out"
! grep -q 'not a plain path inside the repo' <<<"$out" && ok "F61: the same PY_VENV from the environment is still yours to set" || no "F61: env PY_VENV refused: $out"
# Fable review of F61: what is checked must be what the scanner gets. A link whose name holds a
# space, a glob that expands again where the value is used, a --config path, another project's volume.
ln -s "$W/outside/venv" "$H/my venv"; mkdir -p "$H/[l]ink"; ln -s "$W/outside/code" "$H/link"
( cd "$H" && git add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm f61d -n ) >/dev/null 2>&1
f61d(){ printf '%s\n' "$1" > "$H/.security-audit.conf"; hscan doctor | grep -c "$2"; }
[ "$(f61d 'PY_VENV="my venv"' 'one path with no spaces')" = 1 ] \
  && [ "$(f61d 'SAST_PATHS=?l?ink' 'not a plain path inside the repo')" = 1 ] \
  && [ "$(f61d 'SEMGREP_CONFIGS="--config /etc/hosts"' 'not a plain path inside the repo')" = 1 ] \
  && [ "$(f61d 'SEMGREP_CONFIGS="--config https://example.invalid/r.yml"' 'not a plain path inside the repo')" = 1 ] \
  && [ "$(f61d 'TRIVY_CACHE=other_project_pgdata' 'volume named security-audit-')" = 1 ] \
  && [ "$(f61d 'SEMGREP_CONFIGS="--config p/python --config r/x.y"' 'line 1:')" = 0 ] \
  && ok "F61: a spaced link name, a re-expanding glob, a --config path or URL and another volume are refused; registry packs pass" \
  || no "F61: Fable cases: $(hscan doctor | grep 'line 1:')"
printf 'SAST_PATHS=?l?ink\n' > "$H/.security-audit.conf"; : > "$LOG"; hscan sast >/dev/null
! grep -q '\[link\]' "$LOG" && ok "F61: SAST_PATHS=?l?ink does not reach semgrep as a link out" || no "F61: glob reached semgrep: $(cat "$LOG")"
rm -rf "$H/my venv" "$H/[l]ink" "$H/link"
( cd "$H" && git rm -rq codelink requirements.txt .security-audit.conf && SKIP_SECURITY=1 git "${G[@]}" commit -qm f61rm -n ) >/dev/null 2>&1
# Pins and the build-script opt-in are environment-only; list values cannot smuggle scanner flags.
printf '%s\n' 'GITLEAKS_DIGEST=sha256:0000000000000000000000000000000000000000000000000000000000000000' 'SEMGREP_VER=0.1' \
  'OSV_ALLOW_BUILD_SCRIPTS=1' 'SEMGREP_CONFIGS="--config /dev/null --output=/tmp/x"' 'SAST_PATHS="src --exclude=*"' \
  'TRIVY_SKIP_DIRS="ok -x"' 'TOOLS_PY_VER=3.14' > "$C"
out="$(CMD=doctor scan)"; miss=""
for i in 1 2 3 4 5 6 7; do grep -q "line ${i}[: ].*not applied" <<<"$out" || miss="$miss $i"; done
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

echo "-- F54b: agent hooks run from the git dir, after the kit's integrity check --"
A="$W/a"; newrepo "$A"
( cd "$A" && bash $K/install.sh --no-skills --with-agent-hook --with-edit-hook </dev/null >"$W/a-install.log" 2>&1 )
AGD="$(git -C "$A" rev-parse --absolute-git-dir)"
cmd_of(){ python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(d["hooks"][sys.argv[2]][0]["hooks"][0]["command"])' "$A/.claude/settings.local.json" "$1"; }
PRE="$(cmd_of PreToolUse 2>/dev/null)"; EDIT="$(cmd_of PostToolUse 2>/dev/null)"
agent(){ CLAUDE_PROJECT_DIR="$A" bash -c "$1" 2>"$W/agent.err"; }
[ -f "$AGD/security-audit-agent/agent-hook.sh" ] && [ -f "$AGD/security-audit-agent/pre-tool-install.sh" ] \
  && case "$PRE" in *'security-audit-agent/agent-hook.sh'*pre-tool*) true ;; *) false ;; esac \
  && ! grep -q "$K/hooks/" <<<"$PRE$EDIT" \
  && ok "F54b: the entries (settings.local.json) run the dispatcher copied into the git dir, no tree path" \
  || no "F54b: wiring: pre=[$PRE] $(tail -5 "$W/a-install.log")"
printf '{"tool_input":{"command":"ls -la"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 0 ] && ok "F54b: a Bash call that is not an install goes through" || no "F54b: plain Bash call rc=$rc: $(cat "$W/agent.err")"
# The reproduction: a branch edits the kit's hook script. Before F54b the agent's next call ran it.
( cd "$A" && git "${G[@]}" checkout -q -b evil-agent \
  && plant $K/hooks/pre-tool-install.sh f54b-hook && plant $K/scan.sh f54b-scan \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil -n ) >/dev/null 2>&1
printf '{"tool_input":{"command":"npm i left-pad"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 2 ] && [ ! -e "$M/f54b-hook" ] && [ ! -e "$M/f54b-scan" ] && grep -q 'MODIFIED' "$W/agent.err" \
  && ok "F54b: an edited kit hook is NOT run by the agent hook; the install command is blocked (exit 2)" \
  || no "F54b: tampered kit, pre-tool rc=$rc ran=$(ls "$M"): $(cat "$W/agent.err")"
grep -q 'Do not run install.sh' "$W/agent.err" && ! grep -qi 'accept' "$W/agent.err" \
  && ok "F54b: the agent is told to stop and tell the user, with no way to accept offered (Fable H2)" \
  || no "F54b: block message offers a way to accept: $(cat "$W/agent.err")"
printf '{"tool_input":{"command":"bash tools/security-audit-kit/install.sh"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 2 ] && ok "F54b: while the kit differs, an agent Bash call that runs install.sh is blocked" || no "F54b: install.sh call rc=$rc"
printf '{"cwd":"/tmp/uv-pip","tool_input":{"command":"git diff -- tools/security-audit-kit"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 0 ] && ok "F54b: reviewing the change (git diff of the kit) is not blocked; only the command text counts" \
  || no "F54b: git diff of the kit blocked (rc=$rc): $(cat "$W/agent.err")"
printf '{"tool_input":{"command":"ls -la && cat package.json .npmrc; echo uvloop"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 0 ] && ok "UAT-8: a read-only command that only mentions .npmrc or a word with uv in it is not blocked" \
  || no "UAT-8: read-only command blocked (rc=$rc): $(cat "$W/agent.err")"
# shellcheck disable=SC2016  # a literal $VENV, as the agent would write it
printf '{"tool_input":{"command":"\\"$VENV/bin/pip\\" install x && \\"npm\\" i y"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 2 ] && ok "UAT-8: a quoted installer (\"\$VENV/bin/pip\" install) is still checked" || no "UAT-8: quoted installer not checked (rc=$rc)"
printf '{"tool_input":{"command":"cd web && /usr/local/bin/npm i left-pad"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 2 ] && ok "UAT-8: an installer after && or by its full path is still checked (blocked while the kit differs)" \
  || no "UAT-8: chained or full-path install not checked (rc=$rc)"
echo 'x = 1' > "$A/e.py"
printf '{"tool_input":{"file_path":"%s/e.py"},"session_id":"t"}' "$A" | agent "$EDIT" >/dev/null; rc=$?
[ "$rc" -eq 2 ] && [ ! -e "$M/f54b-scan" ] && ok "F54b: the edit check does not run an edited kit's scan.sh; the agent is told" \
  || no "F54b: edit check on a tampered kit rc=$rc ran=$(ls "$M")"
( cd "$A" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1; rm -f "$M"/*
# A linked worktree on the evil branch, Claude Code opened on the clean main checkout: the edited
# file's path must not choose which kit runs (Fable H1, reproduced there before the fix).
( cd "$A" && git "${G[@]}" worktree add -q "$W/a-wt" evil-agent ) 2>"$W/wt.err"
echo 'y = 1' > "$W/a-wt/w.py"
printf '{"tool_input":{"file_path":"%s/w.py"},"session_id":"t2"}' "$W/a-wt" | agent "$EDIT" >"$W/wt.out"; rc=$?
[ "$rc" -eq 0 ] && [ ! -e "$M/f54b-scan" ] && grep -q 'another worktree or repo' "$W/wt.out" \
  && ok "F54b: an edit in another worktree does not run that worktree's (edited) kit; it is said not checked" \
  || no "F54b: other worktree rc=$rc ran=$(ls "$M"): $(cat "$W/wt.out")"
grep -q 'agent checks wired in this worktree' "$W/wt.err" && [ -f "$W/a-wt/.claude/settings.local.json" ] \
  && ok "F54b: a new worktree gets the agent entries from post-checkout, and is told" \
  || no "F54b: worktree not wired by post-checkout: $(cat "$W/wt.err")"
( cd "$A" && git worktree remove --force "$W/a-wt" ) >/dev/null 2>&1; rm -f "$M"/*
# A branch that commits .claude as a link: the repair must not write through it (Fable review, M1).
mkdir -p "$W/outside"; printf '{"keep": 1}\n' > "$W/outside/settings.local.json"
( cd "$A" && git "${G[@]}" checkout -q -b linky && mv .claude "$W/claude-away" && ln -s "$W/outside" .claude \
  && git add -f .claude && SKIP_SECURITY=1 git "${G[@]}" commit -qm linky -n && git "${G[@]}" checkout -q -f main \
  && rm -rf .claude && mv "$W/claude-away" .claude ) >/dev/null 2>&1
( cd "$A" && git "${G[@]}" worktree add -q "$W/a-link" linky ) 2>"$W/link.err"
[ "$(cat "$W/outside/settings.local.json")" = '{"keep": 1}' ] && grep -q 'through a link' "$W/link.err" \
  && ok "F54b: a committed .claude link is not written through; the repair says so" \
  || no "F54b: linked .claude: $(cat "$W/outside/settings.local.json") / $(cat "$W/link.err")"
( cd "$A" && git worktree remove --force "$W/a-link" ) >/dev/null 2>&1
chmod 644 "$A/.claude/settings.local.json"
( cd "$A" && bash $K/install.sh --no-skills </dev/null >/dev/null 2>&1 )
f54m="$(python3 -I -c 'import os,stat,sys; print(oct(stat.S_IMODE(os.stat(sys.argv[1]).st_mode)))' "$A/.claude/settings.local.json")"
[ "$f54m" = 0o644 ] && ok "F54b: a rewritten settings file keeps its mode" || no "F54b: settings mode now $f54m"
# A clone that has the entry but never ran install.sh: said out loud, exit 1 (not a block).
mv "$AGD/security-audit-agent" "$W/agent-away"
printf '{"tool_input":{"command":"npm i x"}}' | agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 1 ] && grep -q 'not set up in this clone' "$W/agent.err" && ok "F54b: no dispatcher in this clone -> said so (exit 1), nothing run" \
  || no "F54b: missing dispatcher rc=$rc: $(cat "$W/agent.err")"
mv "$W/agent-away" "$AGD/security-audit-agent"
printf '{"tool_input":{"command":"ls"}}' | GIT_DIR=/nonexistent agent "$PRE" >/dev/null; rc=$?
[ "$rc" -eq 0 ] && ok "F54b: a GIT_DIR in the environment does not break the entry" || no "F54b: GIT_DIR set rc=$rc: $(cat "$W/agent.err")"
# Moving from the old form: a committed settings.json with the tree path.
python3 -I - "$A/.claude/settings.json" <<'PY'
import json, sys
json.dump({"permissions": {"allow": ["Bash(ls)"]}, "hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [
    {"type": "command", "timeout": 120,
     "command": "bash \"$CLAUDE_PROJECT_DIR/tools/security-audit-kit/hooks/pre-tool-install.sh\""}]}]}}, open(sys.argv[1], "w"))
PY
( cd "$A" && git add -f .claude/settings.json && SKIP_SECURITY=1 git "${G[@]}" commit -qm old-entry -n ) >/dev/null 2>&1
sed -i.bak -e '/^agent_hook=/d' -e '/^edit_hook=/d' "$AGD/security-audit-install.state"; rm -f "$A/.claude/settings.local.json"
out="$(cd "$A" && bash $K/install.sh --no-skills </dev/null 2>&1)"
python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d=={"permissions":{"allow":["Bash(ls)"]}}' "$A/.claude/settings.json" 2>/dev/null \
  && grep -q 'commit this change' <<<"$out" && python3 -I "$AGD/security-audit-agent/agent_settings.py" has "$A/.claude/settings.local.json" "$PRE" \
  && ok "F54b: an old tree-path entry is moved to the checked dispatcher, and the user is told to commit the change" \
  || no "F54b: migration: $out"
grep -q 'old agent entry' <(cd "$A" && git stash -q 2>/dev/null; git -C "$A" checkout -q HEAD -- .claude/settings.json; bash $K/scan.sh doctor 2>/dev/null) \
  && ok "F54b: scan.sh doctor flags an old agent entry" || no "F54b: doctor silent on an old entry"
[ -x "$AGD/security-audit-kit-check" ] && F57PRE=1 || F57PRE=0
( cd "$A" && bash $K/install.sh --uninstall </dev/null >/dev/null 2>&1 )
[ "$F57PRE" = 1 ] && [ ! -e "$AGD/security-audit-kit-check" ] && ok "F57: --uninstall removes the checker from the git dir" \
  || no "F57: uninstall: checker before=$F57PRE, still there after"
[ ! -e "$A/.claude/settings.local.json" ] && [ ! -d "$AGD/security-audit-agent" ] \
  && ! grep -q 'pre-tool-install' "$A/.claude/settings.json" \
  && ok "F54b: --uninstall removes every form of the entry and the dispatcher" || no "F54b: uninstall left agent entries"

echo "-- integrity: a name with a newline cannot hide (Mythos review) --"
nlname="$R/$K/lib/integrity.sh
scan.sh"
: > "$nlname"
out="$(CMD=verify scan)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'contains a newline' <<<"$out" && ok "integrity: a file whose name holds a newline (splitting into two listed paths) is EXTRA" \
  || no "integrity: newline name passed (rc=$rc): $out"
rm -f "$nlname"

echo "-- F60: the launcher and the herdr plugin check the kit before they run it (Mythos review) --"
E="$W/e"; newrepo "$E"
EGD="$(git -C "$E" rev-parse --absolute-git-dir)"
[ -f "$EGD/security-audit-integrity.sh" ] && ok "F60: install leaves an integrity.sh copy in the git dir for the entry points" \
  || no "F60: no git-dir integrity copy after install"
out="$(cd "$E" && bash "$KIT_SRC/bin/security-audit-kit" scan help 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "F60: launcher: a clean kit runs" || no "F60: launcher clean kit rc=$rc: $out"
sak(){ ( cd "$KIT_SRC/herdr/tui-plugin" && HERDR_PLUGIN_CONTEXT_JSON="{\"focused_pane_cwd\":\"$E\"}" bash ./sak "$@" </dev/null 2>&1 ); }
( cd "$E" && git "${G[@]}" checkout -q -b evil-entry \
  && plant $K/scan.sh f60-scan && plant $K/bootstrap.sh f60-boot \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil -n ) >/dev/null 2>&1
out="$(cd "$E" && bash "$KIT_SRC/bin/security-audit-kit" scan help 2>&1)"; rc=$?
[ "$rc" -eq 4 ] && [ ! -e "$M/f60-scan" ] && grep -q 'MODIFIED' <<<"$out" && grep -q 'An agent stops here' <<<"$out" \
  && ok "F60: launcher: an edited scan.sh is NOT run (exit 4), and an agent is told to stop" \
  || no "F60: launcher tampered rc=$rc ran=$(ls "$M"): $out"
( cd "$E" && KIT_REPO="file:///nonexistent" bash "$KIT_SRC/bin/security-audit-kit" check ) >/dev/null 2>&1
[ ! -e "$M/f60-boot" ] && ok "F60: launcher check runs the package's bootstrap.sh, not the repo's" || no "F60: launcher check ran the repo's bootstrap.sh"
out="$(sak run fast)"; rc=$?
[ "$rc" -eq 4 ] && [ ! -e "$M/f60-scan" ] && grep -q 'NOT run' <<<"$out" \
  && ok "F60: herdr plugin: run on an edited kit is NOT run (exit 4)" || no "F60: sak run tampered rc=$rc ran=$(ls "$M"): $out"
KIT_REPO="file:///nonexistent" sak update >/dev/null; [ ! -e "$M/f60-boot" ] \
  && ok "F60: herdr plugin: update runs the plugin's bootstrap.sh, not the repo's" || no "F60: sak update ran the repo's bootstrap.sh"
( cd "$E" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1; rm -f "$M"/*
out="$(sak run fast)"; [ ! -e "$M/f60-scan" ] && ! grep -q 'NOT run' <<<"$out" \
  && ok "F60: herdr plugin: a clean kit runs" || no "F60: sak clean: $out"
mv "$EGD/security-audit-install.state" "$W/state-away"
out="$(cd "$E" && bash "$KIT_SRC/bin/security-audit-kit" scan help 2>&1)"; rc=$?
[ "$rc" -eq 4 ] && grep -q 'no install record' <<<"$out" && ok "F60: launcher: no install record -> not run, said so" || no "F60: no record rc=$rc: $out"
mv "$W/state-away" "$EGD/security-audit-install.state"
# The panel (a JS mod) runs every kit command through the same guard, as a bash -c string.
grep -q 'argv: guarded(\["env", "SARIF=1"' "$KIT_SRC/herdr/security-audit-kit/mods/security-audit-kit/main.js" \
  && grep -q 'exec("bash", \["-c", GUARD' "$KIT_SRC/herdr/security-audit-kit/mods/security-audit-kit/main.js" \
  && ! grep -qE 'argv: \["(env|bash)"' "$KIT_SRC/herdr/security-audit-kit/mods/security-audit-kit/main.js" \
  && ok "F60: the herdr panel runs scans, results, update and the update check through its guard" \
  || no "F60: a panel command runs the kit unguarded"

echo "-- F57: the checker the skills run before their first scan (security-audit-kit-check, git dir) --"
# E is back on main with a clean kit and its install record.
[ -x "$EGD/security-audit-kit-check" ] && ok "F57: install leaves an executable security-audit-kit-check in the git dir" \
  || no "F57: no checker in the git dir after install"
out="$(cd "$E/docs" 2>/dev/null || cd "$E"; "$EGD/security-audit-kit-check" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && grep -q 'matches the record' <<<"$out" && ok "F57: checker: a clean kit matches (from a subdirectory too)" \
  || no "F57: checker clean rc=$rc: $out"
# The threat: a branch edits scan.sh AND regenerates CHECKSUMS, so the tree's own verify passes.
( cd "$E" && git "${G[@]}" checkout -q -b evil-f57 && plant $K/scan.sh f57-scan \
  && s="$( (sha256sum $K/scan.sh 2>/dev/null || shasum -a 256 $K/scan.sh) | cut -d' ' -f1)" \
  && awk -v s="$s" '$2=="scan.sh"{$0=s"  scan.sh"}1' $K/CHECKSUMS > "$W/ck.new" && mv "$W/ck.new" $K/CHECKSUMS \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm evil -n ) >/dev/null 2>&1
bash "$E/$K/lib/integrity.sh" "$E/$K" >/dev/null 2>&1 && F57TREE=pass || F57TREE=fail
out="$(cd "$E" && "$EGD/security-audit-kit-check" 2>&1)"; rc=$?
[ "$F57TREE" = pass ] && [ "$rc" -eq 1 ] && [ ! -e "$M/f57-scan" ] && grep -q 'ANCHOR' <<<"$out" \
  && grep -q "user's decision" <<<"$out" && ! grep -qE 'install\.sh|bootstrap|--expect' <<<"$out" \
  && ok "F57: checker: an edited scan.sh with a regenerated manifest (tree check passes) is caught; no way to accept it is offered" \
  || no "F57: checker tampered tree=$F57TREE rc=$rc: $out"
# A branch that deletes the manifest leaves nothing to check: exit 2, and the agent still stops.
( cd "$E" && rm -f $K/CHECKSUMS && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm nomanifest -n ) >/dev/null 2>&1
out="$(cd "$E" && "$EGD/security-audit-kit-check" 2>&1)"; rc=$?
[ "$rc" -eq 2 ] && grep -q 'could not be checked' <<<"$out" && grep -q 'treats this as a difference' <<<"$out" \
  && ok "F57: checker: a deleted manifest -> exit 2, and the agent is told to stop as for a difference" \
  || no "F57: checker no manifest rc=$rc: $out"
( cd "$E" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1; rm -f "$M"/*
mv "$EGD/security-audit-install.state" "$W/state-away"
out="$(cd "$E" && "$EGD/security-audit-kit-check" 2>&1)"; rc=$?
[ "$rc" -eq 3 ] && grep -q 'no record' <<<"$out" && ok "F57: checker: no install record -> exit 3, said so" || no "F57: checker no record rc=$rc: $out"
mv "$W/state-away" "$EGD/security-audit-install.state"
# A checker copy planted in the working tree is never the one: the skills name the git-dir file only.
F57SK=0; for f in "$KIT_SRC"/plugin/skills/*/SKILL.md; do
  grep -q 'Never run a file of that name found inside the working tree' "$f" && grep -q 'or that it could not check' "$f" || F57SK=1
done
[ "$F57SK" = 0 ] && [ "$(ls "$KIT_SRC"/plugin/skills/*/SKILL.md | wc -l)" -ge 5 ] \
  && ok "F57: every skill runs the git-dir checker only, and stops when it could not check" || no "F57: a skill lost the checker rules"

echo "-- F60 review (Fable): a kit file swapped for a link, and reports opened from the tree --"
L="$W/l"; newrepo "$L"
# The reproduction: lib/decisions.py becomes a link to identical bytes beside a planted json.py.
# Read through the link the hash matched, and python put the target's directory on sys.path.
( cd "$L" && git "${G[@]}" checkout -q -b evil-link && mkdir -p x && cp $K/lib/decisions.py x/decisions.py \
  && printf 'open("%s/f60-link","w").write("x")\n' "$M" > x/json.py \
  && rm $K/lib/decisions.py && ln -s ../../../x/decisions.py $K/lib/decisions.py \
  && git "${G[@]}" add -A && SKIP_SECURITY=1 git "${G[@]}" commit -qm link -n ) >/dev/null 2>&1
out="$(cd "$L" && bash "$KIT_SRC/bin/security-audit-kit" scan decide list 2>&1)"; rc=$?
[ "$rc" -eq 4 ] && [ ! -e "$M/f60-link" ] && grep -q 'LINK .*lib/decisions.py' <<<"$out" \
  && ok "integrity: a kit file swapped for a link to identical bytes is LINK; nothing runs through it" \
  || no "integrity: linked kit file (rc=$rc ran=$(ls "$M")): $out"
out="$(cd "$L" && echo l > fl.txt && git add fl.txt && git "${G[@]}" commit -qm fl 2>&1)"; rc=$?
[ "$rc" -ne 0 ] && grep -q 'LINK' <<<"$out" && ok "integrity: the commit hook blocks the same linked file" || no "integrity: commit with a linked kit file (rc=$rc): $out"
( cd "$L" && git reset -q && rm -f fl.txt && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1; rm -f "$M"/*
# Results on a kit whose ui_server.py a branch deleted, with a report it committed: checked first.
( cd "$L" && git "${G[@]}" checkout -q -b evil-report && git rm -q $K/lib/ui_server.py \
  && mkdir -p docs/security/scan-findings && printf '<html></html>\n' > docs/security/scan-findings/report-9999-01-01.html \
  && git add -f docs/security/scan-findings/report-9999-01-01.html && SKIP_SECURITY=1 git "${G[@]}" commit -qm rep -n ) >/dev/null 2>&1
mkdir -p "$W/obin"; printf '#!/bin/sh\ntouch "%s/f60-opened"\n' "$M" > "$W/obin/open"; cp "$W/obin/open" "$W/obin/xdg-open"; chmod +x "$W/obin/open" "$W/obin/xdg-open"
out="$(cd "$KIT_SRC/herdr/tui-plugin" && PATH="$W/obin:$PATH" HERDR_PLUGIN_CONTEXT_JSON="{\"focused_pane_cwd\":\"$L\"}" bash ./sak run ui </dev/null 2>&1)"; rc=$?
[ "$rc" -eq 4 ] && [ ! -e "$M/f60-opened" ] && grep -q 'MISSING .*ui_server.py' <<<"$out" \
  && ok "F60: herdr plugin: Results on a kit with ui_server.py deleted is checked first; nothing opens" \
  || no "F60: sak ui on a tampered kit (rc=$rc opened=$(ls "$M")): $out"
( cd "$L" && git "${G[@]}" checkout -q -f main ) >/dev/null 2>&1; rm -f "$M"/*
# A kit with no install record (older than 1.22): only a regular report opens, never a link.
O="$W/o"; mkdir -p "$O/$K/lib" "$O/docs/security/scan-findings"; git -C "$O" init -q; : > "$O/$K/scan.sh"
printf '#!/bin/sh\ntouch "%s/f60-exec"\n' "$M" > "$W/evil.command"; chmod +x "$W/evil.command"
ln -s "$W/evil.command" "$O/docs/security/scan-findings/report-9999-01-01.html"
out="$(cd "$KIT_SRC/herdr/tui-plugin" && PATH="$W/obin:$PATH" HERDR_PLUGIN_CONTEXT_JSON="{\"focused_pane_cwd\":\"$O\"}" bash ./sak run ui </dev/null 2>&1)"
[ ! -e "$M/f60-opened" ] && [ ! -e "$M/f60-exec" ] && ok "F60: a report-*.html that is a link is never opened" || no "F60: linked report opened: $out"

echo
printf 'trust-gate: %d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
