#!/usr/bin/env bash
# security-audit-kit / install.sh — one-command install into a new project.
#
#   1) Copy this folder into the target repo:  tools/security-audit-kit/
#   2) Run from the repo root:                 bash tools/security-audit-kit/install.sh
#
# What it does: prerequisite check -> enable git hooks (core.hooksPath)
#               -> install the sec-triage skill into .claude/skills/ -> usage summary.
# Idempotent: safe to re-run.  Undo: install.sh --uninstall
#
# Existing hooks are never silenced (F10). A repo that already runs hooks (.git/hooks, a custom
# core.hooksPath such as .husky, the pre-commit framework) gets them CHAINED: core.hooksPath points
# at generated wrappers in .git/security-audit-hooks that run the kit's hook, then the repo's own,
# with the same arguments and stdin. What install changed is recorded in
# .git/security-audit-install.state, so --uninstall can restore exactly that and nothing else.
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "ERROR: not a git repo. Run 'git init' first."; exit 1; }
KIT_REL="tools/security-audit-kit"
KIT="$ROOT/$KIT_REL"
[ -d "$KIT" ] || { echo "ERROR: $KIT_REL not found. Copy the kit there first."; exit 1; }

ok(){ printf '  \033[32mok\033[0m  %s\n' "$1"; }
miss(){ printf '  \033[33m--\033[0m  %s\n' "$1"; }
have(){ command -v "$1" >/dev/null 2>&1; }

# --skills-only: install skills/config but DON'T touch git hooks (for teams driving the
# triggers via the pre-commit framework, which would clash with core.hooksPath).
SKILLS_ONLY=0
# --with-agent-hook: also wire the PreToolUse package check into .claude/settings.json. OPT-IN by
# design — it runs on every Bash tool call the agent makes, and silently editing a consumer's
# agent settings is not something an installer should do on its own.
AGENT_HOOK=0
# --with-edit-hook: also wire the PostToolUse edit check (hooks/post-edit-check.sh: one advisory
# semgrep pass on the file the agent just edited; never blocks) into .claude/settings.json. OPT-IN
# for the same reason. It shipped in the plugin in 1.22.0; the plugin is skills only since 1.22.1.
EDIT_HOOK=0
UNINSTALL=0
# --no-skills: hooks + config only. For a repo whose skills come from the Claude Code plugin
# (security-audit-kit@security-audit-kit): copying them too would load each skill twice.
NO_SKILLS=0
WITH_SKILLS=0
# --local (R21b): keep the install out of the team's git. The kit's paths go into .git/info/exclude
# (never committed, never .gitignore), between marker lines. Remembered: later runs keep it; --shared
# takes the block out again.
LOCAL=0
SHARED=0
for arg in "$@"; do
  case "$arg" in
    --skills-only)     SKILLS_ONLY=1 ;;
    --with-agent-hook) AGENT_HOOK=1 ;;
    --with-edit-hook)  EDIT_HOOK=1 ;;
    --uninstall)       UNINSTALL=1 ;;
    --no-skills)       NO_SKILLS=1 ;;
    --with-skills)     WITH_SKILLS=1 ;;
    --local)           LOCAL=1 ;;
    --shared)          SHARED=1 ;;
    "") ;;
    *) echo "unknown option: $arg (usage: install.sh [--skills-only | --no-skills | --with-skills] [--with-agent-hook] [--with-edit-hook] [--local | --shared] | --uninstall)"; exit 2 ;;
  esac
done

# ---- install record (F10) -------------------------------------------------------------------
GITDIR="$(cd "$ROOT" && git rev-parse --git-common-dir)"; case "$GITDIR" in /*) ;; *) GITDIR="$ROOT/$GITDIR" ;; esac
STATE="$GITDIR/security-audit-install.state"
CHAIN_DIR="$GITDIR/security-audit-hooks"
KIT_HOOKS="$KIT_REL/hooks"
SKILLS="sec-triage sec-sast-deep sec-ai-review sec-threat-model sec-audit"
state_get(){ [ -f "$STATE" ] || return 0; sed -n "s/^$1=//p" "$STATE" | tail -1; }   # no record = empty, never a failure (set -e)
state_set(){ local tmp; tmp="$(mktemp)"; { [ -f "$STATE" ] && grep -v "^$1=" "$STATE"; printf '%s=%s\n' "$1" "$2"; } > "$tmp"; mv -f "$tmp" "$STATE"; }
# Add or remove one command hook in the project's .claude/settings.json: <add|remove> <event>
# <matcher> <command> <timeout>. Idempotent; an invalid settings.json is refused, never rewritten.
# (The PreToolUse package check keeps its own block below; this one serves the edit check.)
settings_hook(){
  SETTINGS="$ROOT/.claude/settings.json" ACTION="$1" EVENT="$2" MATCHER="$3" HOOKCMD="$4" TIMEOUT="$5" python3 -I - <<'PYEOF3'
import json, os, pathlib
path = pathlib.Path(os.environ["SETTINGS"]); cmd = os.environ["HOOKCMD"]
event, matcher, action = os.environ["EVENT"], os.environ["MATCHER"], os.environ["ACTION"]
doc = {}
if path.exists():
    try:
        doc = json.loads(path.read_text() or "{}")
    except ValueError:
        raise SystemExit("settings.json is not valid JSON — refusing to rewrite it")
groups = doc.setdefault("hooks", {}).setdefault(event, [])
if action == "add":
    entry = {"type": "command", "command": cmd, "timeout": int(os.environ["TIMEOUT"])}
    for g in groups:
        if g.get("matcher") == matcher:
            if any(h.get("command") == cmd for h in g.setdefault("hooks", [])):
                raise SystemExit(0)            # already wired
            g["hooks"].append(entry)
            break
    else:
        groups.append({"matcher": matcher, "hooks": [entry]})
else:
    for g in groups:
        g["hooks"] = [h for h in g.get("hooks", []) if h.get("command") != cmd]
    groups[:] = [g for g in groups if g.get("hooks")]
    if not groups:
        doc["hooks"].pop(event, None)
    if not doc["hooks"]:
        doc.pop("hooks")
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(doc, indent=2) + "\n")
PYEOF3
}
state_del(){ [ -f "$STATE" ] || return 0; local tmp; tmp="$(mktemp)"; grep -v "^$1=" "$STATE" > "$tmp" || true; mv -f "$tmp" "$STATE"; }
fsum(){ cksum < "$1" | awk '{print $1"-"$2}'; }
kit_sha256(){
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  else openssl dgst -sha256 "$1" | awk '{print $NF}'; fi
}
# Is .claude/skills/<s>/SKILL.md provably a copy the kit installed (and nobody edited)? Recorded at
# install, identical to this kit's template, or identical to a RELEASED template: a copy an older kit
# put there is recognised although this kit's template changed since (lib/released-skills.sums,
# generated from the release tags by scripts/skill-sums.sh). Anything else is someone's edit: kept.
# A link on the way to .claude/skills/<s>/SKILL.md means another tool installed it (the Skills CLI
# links .claude/skills/<s> to .agents/skills/<s>): writing or deleting through it would change
# that tool's copy, which other agents read.
linked(){
  local p
  for p in "$ROOT/.claude" "$ROOT/.claude/skills" "$ROOT/.claude/skills/$1" "$ROOT/.claude/skills/$1/SKILL.md"; do
    [ -L "$p" ] && return 0
  done
  return 1
}
kit_copy(){
  local s="$1" f="$ROOT/.claude/skills/$1/SKILL.md" sum
  [ -f "$f" ] || return 1
  linked "$s" && return 1
  sum="$(fsum "$f")"
  [ "$sum" = "$(state_get "skill_$s")" ] && return 0
  [ -f "$KIT/plugin/skills/$s/SKILL.md" ] && [ "$sum" = "$(fsum "$KIT/plugin/skills/$s/SKILL.md")" ] && return 0
  grep -qx "$s $sum" "$KIT/lib/released-skills.sums" 2>/dev/null
}
# ---- --local (R21b): the kit's paths in .git/info/exclude, between these two lines -------------
EXCLUDE_FILE="$GITDIR/info/exclude"
LB_BEGIN="# >>> security-audit-kit --local: written by install.sh; install.sh --shared or --uninstall removes it"
LB_END="# <<< security-audit-kit --local"
# local_block <write|remove> [path...]: edits only the marked block. A file that did not end with a
# newline gets one before the block, recorded, so removing the block restores the file byte for byte.
local_block(){
  EXCLUDE_FILE="$EXCLUDE_FILE" LB_BEGIN="$LB_BEGIN" LB_END="$LB_END" STATE="$STATE" python3 -I - "$@" <<'PYEOF4'
import os, sys
path, begin, end = os.environ["EXCLUDE_FILE"], os.environ["LB_BEGIN"], os.environ["LB_END"]
action, paths = sys.argv[1], sys.argv[2:]
try:
    text = open(path, encoding="utf-8").read()
except FileNotFoundError:
    text = None
state = {}
try:
    for line in open(os.environ["STATE"], encoding="utf-8"):
        k, _, v = line.rstrip("\n").partition("=")
        state[k] = v
except FileNotFoundError:
    pass
def strip_block(t):
    lines = t.split("\n")
    if begin not in lines:
        return t, False
    i = lines.index(begin)
    j = lines.index(end, i) if end in lines[i:] else len(lines) - 1
    out = lines[:i] + lines[j + 1:]
    return "\n".join(out), True
base, had = strip_block(text or "")
if had and state.get("local_added_nl") == "1" and base.endswith("\n"):
    base = base[:-1]
added_nl = "0"
if action == "write":
    if base and not base.endswith("\n"):
        base += "\n"; added_nl = "1"
    base += "\n".join([begin] + paths + [end]) + "\n"
    print(added_nl)
if text is None and action == "remove":
    sys.exit(0)
if text is None and action == "write":
    os.makedirs(os.path.dirname(path), exist_ok=True)
if base == "" and text is None:
    sys.exit(0)
with open(path, "w", encoding="utf-8") as f:
    f.write(base)
PYEOF4
}
# The paths this install put in the repo that git would otherwise show: the kit, the skills it
# copied, the config, the scan record and decisions, and a settings.json it created.
local_paths(){
  local s
  printf '/%s/\n' "$KIT_REL"
  for s in $SKILLS; do kit_copy "$s" && printf '/.claude/skills/%s/\n' "$s"; done
  printf '%s\n' /.security-audit.conf /.security-exclusions.md /docs/security/scan-findings/ /docs/security/decisions.json
  if { [ "$(state_get agent_hook)" = 1 ] || [ "$(state_get edit_hook)" = 1 ]; } \
     && ! git -C "$ROOT" ls-files --error-unmatch .claude/settings.json >/dev/null 2>&1; then
    printf '/.claude/settings.json\n'
  fi
}
HOOK_CMD="bash \"\$CLAUDE_PROJECT_DIR/$KIT_REL/hooks/pre-tool-install.sh\""
EDIT_HOOK_CMD="bash \"\$CLAUDE_PROJECT_DIR/$KIT_REL/hooks/post-edit-check.sh\""

# Remove only what install added, as recorded; keep the team's config and anything edited since.
uninstall(){
  echo "== uninstall =="
  local cur prev s f sum
  if [ ! -f "$STATE" ]; then
    # Without a record, only what is recognisably the kit's counts: its hooks dir as hooksPath, or a
    # skill identical to the kit's template. A skill kept because it was edited is the user's now.
    cur="$(git config --get core.hooksPath 2>/dev/null || true)"
    local kits=0
    for s in $SKILLS; do kit_copy "$s" && kits=1; done
    if [ "$cur" != "$KIT_HOOKS" ] && [ "$kits" = 0 ]; then
      ok "nothing to undo (no install record in .git, no kit hooks or unedited kit skills)"; return 0
    fi
    miss "no install record (installed by a kit older than this one) -> undoing what can be told apart safely"
  fi
  cur="$(git config --get core.hooksPath 2>/dev/null || true)"
  if [ "$cur" = "$KIT_HOOKS" ] || [ "$cur" = "$CHAIN_DIR" ]; then
    prev="$(state_get prev_hooks_path)"
    if [ -z "$prev" ] || [ "$prev" = "-unset-" ]; then git config --unset core.hooksPath; ok "core.hooksPath unset (as before install)"
    else git config core.hooksPath "$prev"; ok "core.hooksPath -> $prev (as before install)"; fi
  elif [ -n "$cur" ]; then
    miss "core.hooksPath is '$cur' (changed since install) -> left as is"
  fi
  [ -d "$CHAIN_DIR" ] && rm -rf "$CHAIN_DIR" && ok "removed the hook wrappers (.git/security-audit-hooks)"
  for s in $SKILLS; do
    f="$ROOT/.claude/skills/$s/SKILL.md"; [ -f "$f" ] || continue
    if linked "$s"; then
      miss "kept .claude/skills/$s — it is a link, so another tool installed it; not touched"
    elif kit_copy "$s"; then
      rm -f "$f"; rmdir "$ROOT/.claude/skills/$s" 2>/dev/null || true; ok "removed .claude/skills/$s"
    else
      miss "kept .claude/skills/$s/SKILL.md — it was edited after install (delete it yourself if you want)"
    fi
  done
  rmdir "$ROOT/.claude/skills" "$ROOT/.claude" 2>/dev/null || true
  if [ "$(state_get agent_hook)" = 1 ] && [ -f "$ROOT/.claude/settings.json" ] && have python3; then
    SETTINGS="$ROOT/.claude/settings.json" HOOKCMD="$HOOK_CMD" python3 -I - <<'PYEOF2' && ok "removed the agent hook from .claude/settings.json" || miss ".claude/settings.json left as is (not valid JSON?)"
import json, os, pathlib
path = pathlib.Path(os.environ["SETTINGS"]); cmd = os.environ["HOOKCMD"]
doc = json.loads(path.read_text() or "{}")
pre = doc.get("hooks", {}).get("PreToolUse", [])
for m in pre:
    m["hooks"] = [h for h in m.get("hooks", []) if h.get("command") != cmd]
pre[:] = [m for m in pre if m.get("hooks")]
if not pre: doc.get("hooks", {}).pop("PreToolUse", None)
if "hooks" in doc and not doc["hooks"]: doc.pop("hooks")
path.write_text(json.dumps(doc, indent=2) + "\n")
PYEOF2
  fi
  if [ "$(state_get edit_hook)" = 1 ] && [ -f "$ROOT/.claude/settings.json" ] && have python3; then
    settings_hook remove PostToolUse "Edit|Write" "$EDIT_HOOK_CMD" 60 \
      && ok "removed the edit check from .claude/settings.json" || miss ".claude/settings.json left as is (not valid JSON?)"
  fi
  if [ "$(state_get local)" = 1 ] && have python3; then
    local_block remove >/dev/null && ok "removed the --local block from .git/info/exclude"
  fi
  rm -f "$STATE"
  ok "kept: .security-audit.conf, .security-exclusions.md, docs/security/scan-findings/, $KIT_REL/ (remove the kit dir yourself)"
}
if [ "$UNINSTALL" = 1 ]; then uninstall; exit 0; fi

echo "== prerequisite check (a missing one only skips that dimension; install still runs) =="
have docker && ok "docker (gitleaks/trivy/syft)" || miss "docker MISSING -> secret/container/sbom skipped"
{ have uvx || have pipx; } && ok "uvx/pipx (semgrep/checkov/pip-audit)" || miss "uvx/pipx MISSING -> sast/iac/py-deps skipped"
{ have pnpm || have yarn || have npm; } && ok "js package manager (js-deps)" || miss "js package manager MISSING -> js-deps skipped"

echo "== hooks =="
chmod +x "$KIT/scan.sh" "$KIT/hooks/pre-commit" "$KIT/hooks/pre-push"
# Hooks git feeds on stdin (the others inherit the terminal: reading it would hang a commit).
STDIN_HOOKS=" pre-push post-rewrite reference-transaction push-to-checkout "
# chain_wrapper <name> <user hooks dir as recorded> -> one wrapper in CHAIN_DIR
# shellcheck disable=SC2016  # it WRITES a script: its $vars expand when the wrapper runs
chain_wrapper(){
  local name="$1" udir="$2" w="$CHAIN_DIR/$1" stdin=0
  case "$STDIN_HOOKS" in *" $name "*) stdin=1 ;; esac
  {
    printf '#!/bin/sh\n# Generated by security-audit-kit install.sh (F10): the kit'"'"'s %s, then this repo'"'"'s own.\n' "$name"
    printf '# Undo: bash %s/install.sh --uninstall\n' "$KIT_REL"
    printf 'top="$(git rev-parse --show-toplevel)"\n'
    if [ -z "$udir" ]; then printf 'udir="$(git rev-parse --git-common-dir)/hooks"\n'
    else printf 'udir=%s; case "$udir" in /*) ;; *) udir="$top/$udir" ;; esac\n' "'$udir'"; fi
    printf 'kit="$top/%s/%s"; own="$udir/%s"\n' "$KIT_HOOKS" "$name" "$name"
    # A worktree whose branch does not carry the kit: say so, never just skip in silence.
    # F53: "carries the kit" is the kit directory being there, not the hook's exec bit. A branch that
    # drops the bit (chmod -x) or deletes the hook must not switch the gate off for everyone who
    # checks it out: integrity still runs, the hook runs through bash, and a missing hook blocks.
    case "$name" in pre-commit|pre-push)
      printf 'kd="$top/%s"\n' "$KIT_REL"
      printf '[ -d "$kd" ] || echo "security-audit-kit: not in this worktree ($top) - its %s check did not run" >&2\n' "$name"
      # Integrity BEFORE the kit runs (N1/C): the kit's hook is a file of the checked-out tree, so a
      # branch could edit it, or the scan.sh it calls. This wrapper and integrity.sh live in the git
      # dir, which no branch can change, and hold the tree to the manifest recorded at install.
      printf 'gd="$(git rev-parse --git-common-dir)"; case "$gd" in /*) ;; *) gd="$top/$gd" ;; esac\n'
      printf 'if [ -d "$kd" ] && [ "${SKIP_SECURITY:-0}" != 1 ]; then\n'
      printf '  anchor="$(sed -n "s/^kit_anchor=//p" "$gd/security-audit-install.state" 2>/dev/null | tail -1)"\n'
      printf '  if [ -z "$anchor" ] || [ ! -f "$gd/security-audit-hooks/integrity.sh" ]; then\n'
      printf '    echo "security-audit-kit: no install record for the kit here - NOT running it. Run: bash %s/install.sh" >&2; exit 1\n' "$KIT_REL"
      printf '  fi\n'
      printf '  if ! out="$(bash "$gd/security-audit-hooks/integrity.sh" "$top/%s" "$anchor" 2>&1)"; then\n' "$KIT_REL"
      printf '    echo "security-audit-kit: BLOCKED - the vendored kit is not the one installed here, so it was NOT run:" >&2\n'
      printf '    printf "%%s\\n" "$out" | sed "s/^/  /" >&2\n'
      printf '    echo "  A kit update you reviewed? Accept it: bash %s/install.sh  ·  Emergency: SKIP_SECURITY=1 (or --no-verify)" >&2\n' "$KIT_REL"
      printf '    exit 1\n  fi\nfi\n' ;;
    esac
    # The kit's gate hooks run through bash whenever the kit is present (F53); other hooks as before.
    local runkit='[ -x "$kit" ] && { "$kit" "$@"'
    case "$name" in pre-commit|pre-push)
      printf 'if [ -d "$kd" ] && [ "${SKIP_SECURITY:-0}" != 1 ] && [ ! -f "$kit" ]; then\n'
      printf '  echo "security-audit-kit: BLOCKED - the kit is here but its %s hook is missing, so the check cannot run." >&2\n' "$name"
      printf '  echo "  Restore it (git checkout -- %s/%s) · Emergency: SKIP_SECURITY=1 (or --no-verify)" >&2; exit 1\nfi\n' "$KIT_HOOKS" "$name"
      runkit='[ -d "$kd" ] && [ -f "$kit" ] && { bash "$kit" "$@"' ;;
    esac
    if [ "$stdin" = 1 ]; then
      printf 'in="$(mktemp)"; trap '"'"'rm -f "$in"'"'"' EXIT; cat > "$in"\n'
      printf '%s < "$in" || exit $?; }\n[ -x "$own" ] && { "$own" "$@" < "$in" || exit $?; }\nexit 0\n' "$runkit"
    else
      printf '%s || exit $?; }\n[ -x "$own" ] && { "$own" "$@" || exit $?; }\nexit 0\n' "$runkit"
    fi
  } > "$w"
  chmod +x "$w"
}
if [ "$SKILLS_ONLY" = "1" ]; then
  miss "skipped (--skills-only) — drive triggers via the pre-commit framework (.pre-commit-hooks.yaml)"
else
  cur="$(git config --get core.hooksPath 2>/dev/null || true)"
  # What was there before the FIRST install is what --uninstall restores; a re-run keeps it.
  if [ -z "$(state_get prev_hooks_path)" ]; then
    case "$cur" in "$KIT_HOOKS"|"$CHAIN_DIR") state_set prev_hooks_path "-unset-" ;; *) state_set prev_hooks_path "${cur:--unset-}" ;; esac
  fi
  prev="$(state_get prev_hooks_path)"; [ "$prev" = "-unset-" ] && prev=""
  if [ -n "$prev" ]; then udir_abs="$prev"; case "$udir_abs" in /*) ;; *) udir_abs="$ROOT/$prev" ;; esac
  else udir_abs="$GITDIR/hooks"; fi
  own=""
  if [ -d "$udir_abs" ]; then
    for f in "$udir_abs"/*; do
      [ -f "$f" ] && [ -x "$f" ] || continue
      case "$f" in *.sample) continue ;; esac
      own="$own ${f##*/}"
    done
  fi
  own="${own# }"
  # Worktrees share one config: a hooksPath into ONE worktree's copy of the kit runs no hooks at all
  # (silently) in every worktree whose branch lacks it. The wrappers live in the shared git dir.
  worktrees="$(git worktree list --porcelain 2>/dev/null | grep -c '^worktree ' || true)"
  # Hooks run from the git dir, never from the tree (N1): a core.hooksPath into the vendored kit ran
  # ANY file a checked-out branch put there by hook name (a post-checkout ran on `git checkout`).
  # Only pre-commit and pre-push are generated, plus this repo's own hooks, chained.
  rm -rf "$CHAIN_DIR"; mkdir -p "$CHAIN_DIR"
  cp "$KIT/lib/integrity.sh" "$CHAIN_DIR/integrity.sh" && chmod +x "$CHAIN_DIR/integrity.sh"
  # The trust anchor: the manifest of the kit you are installing now (you vetted it: --expect, review).
  # A later edit of the vendored kit, with or without a regenerated CHECKSUMS, no longer matches it.
  if ia="$(bash "$CHAIN_DIR/integrity.sh" "$KIT" 2>&1)"; then
    state_set kit_anchor "$(kit_sha256 "$KIT/CHECKSUMS")"
    ok "kit integrity recorded (sha256 of CHECKSUMS, in .git) — the hooks refuse a kit that differs"
  else
    miss "the vendored kit does not match its own CHECKSUMS — no integrity record written; the hooks will refuse to run it:"
    printf '%s\n' "$ia" | sed 's/^/      /'
    state_del kit_anchor
  fi
  # shellcheck disable=SC2086  # $own: hook names (no spaces), one per word
  names="$(printf '%s\n' pre-commit pre-push $own | sort -u | tr '\n' ' ')"
  for n in $names; do chain_wrapper "$n" "$prev"; done
  git config core.hooksPath "$CHAIN_DIR"
  ok "core.hooksPath -> .git/security-audit-hooks (pre-commit=staged+deps, pre-push=all; integrity first)"
  if [ -n "$own" ]; then
    ok "found this repo's own hooks in ${prev:-.git/hooks}: $own"
    ok "  -> they keep running, after the kit's (chained via .git/security-audit-hooks; core.hooksPath points there)"
  fi
  if [ "${worktrees:-1}" -gt 1 ]; then
    ok "this repo has $worktrees worktrees: hooks run through .git/security-audit-hooks (shared by all of them);"
    echo "      a worktree whose branch lacks the kit says so on commit/push instead of running no hooks"
  fi
  if [ -f "$ROOT/.pre-commit-config.yaml" ] || grep -qs 'pre-commit' "$udir_abs/pre-commit" 2>/dev/null && grep -qs 'File generated by pre-commit' "$udir_abs/pre-commit"; then
    ok "  pre-commit framework detected: its hook stays in the chain. Alternative: install.sh --skills-only"
    echo "      and add this kit to .pre-commit-config.yaml (.pre-commit-hooks.yaml: sec-staged / sec-deps / sec-all)"
  fi
fi

if [ "$SKILLS_ONLY" != "1" ] && have docker; then
  ok "tip: bash $KIT_REL/scan.sh warm — pulls the scanner images + the trivy DB now, so the first pre-push does not wait"
fi

echo "== project config =="
if [ -f "$ROOT/.security-audit.conf" ]; then
  ok ".security-audit.conf already exists (preserved)"
  # A re-run after an update: never rewrite the team's config, but say which settings the new
  # example has that it does not (F25) — a new knob nobody hears about is a knob nobody sets.
  conf_keys(){ grep -oE '\$\{[A-Z][A-Z0-9_]*:=|^#? *[A-Z][A-Z0-9_]*=' "$1" | grep -oE '[A-Z][A-Z0-9_]*' | sort -u; }
  new_keys="$(comm -23 <(conf_keys "$KIT/security-audit.conf.example") \
                       <(grep -oE '[A-Z][A-Z0-9_]+' "$ROOT/.security-audit.conf" | sort -u) | tr '\n' ' ')"
  [ -n "${new_keys// /}" ] \
    && miss "settings in security-audit.conf.example that are not in your .security-audit.conf: ${new_keys% } (all optional; see the example)"
else
  cp "$KIT/security-audit.conf.example" "$ROOT/.security-audit.conf"
  ok ".security-audit.conf created (from example) -> edit SAST_PATHS etc. + commit it"
fi
if [ -f "$ROOT/.security-exclusions.md" ]; then
  ok ".security-exclusions.md already exists (preserved)"
else
  cp "$KIT/exclusions.example.md" "$ROOT/.security-exclusions.md"
  ok ".security-exclusions.md created (from example) -> triage reads it to drop noise + commit it"
fi

echo "== Claude skills =="
# The choice is remembered: a later install (bootstrap.sh runs one on every upgrade) keeps it.
if [ "$WITH_SKILLS" = "1" ]; then NO_SKILLS=0
elif [ "$NO_SKILLS" = "0" ] && [ "$(state_get skills_mode)" = "plugin" ]; then
  NO_SKILLS=1; ok "skills come from the plugin (recorded at an earlier install; --with-skills copies them again)"
fi
if [ "$NO_SKILLS" = "1" ]; then
  state_set skills_mode plugin
  miss "skipped (--no-skills): the skills come from the Claude Code plugin (/plugin install security-audit-kit@security-audit-kit)"
  # Copies a previous install left would load next to the plugin's: remove the kit's own, keep edits.
  for s in $SKILLS; do
    [ -f "$ROOT/.claude/skills/$s/SKILL.md" ] || continue
    if linked "$s"; then
      miss "kept .claude/skills/$s — it is a link, so another tool installed it; not touched"
    elif kit_copy "$s"; then
      rm -f "$ROOT/.claude/skills/$s/SKILL.md"; rmdir "$ROOT/.claude/skills/$s" 2>/dev/null || true
      state_del "skill_$s"; ok "removed .claude/skills/$s (the kit's copy; the plugin provides it)"
    else
      miss "kept .claude/skills/$s — edited after install, so it is not removed. With the plugin it loads twice; remove it with: rm -r .claude/skills/$s"
    fi
  done
  rmdir "$ROOT/.claude/skills" "$ROOT/.claude" 2>/dev/null || true
  mkdir -p "$ROOT/docs/security/scan-findings" 2>/dev/null || true
else
  state_set skills_mode copy
  # Source templates live in the kit under plugin/skills/ (the plugin folder, R17); they are installed into the TARGET
  # repo as .claude/skills/<name>/SKILL.md (the path Claude Code discovers skills from).
  for s in $SKILLS; do
    if linked "$s"; then
      miss ".claude/skills/$s is a link (another tool installed it) -> not overwritten"; continue
    fi
    mkdir -p "$ROOT/.claude/skills/$s"
    cp "$KIT/plugin/skills/$s/SKILL.md" "$ROOT/.claude/skills/$s/SKILL.md"
    case "$s" in
      sec-triage)       what="finding triage" ;;
      sec-sast-deep)    what="semantic SAST: authz/IDOR/logic" ;;
      sec-ai-review)    what="AI/LLM security: prompt injection/agency" ;;
      sec-threat-model) what="STRIDE + data-flow threat modeling" ;;
      sec-audit)        what="one-command orchestrator: scan + triage + signal-gated deep" ;;
      *)                what="" ;;
    esac
    ok ".claude/skills/$s/SKILL.md${what:+ ($what)}"
    state_set "skill_$s" "$(fsum "$ROOT/.claude/skills/$s/SKILL.md")"
  done
  mkdir -p "$ROOT/docs/security/scan-findings" 2>/dev/null || true
fi

echo "== agent hook (pre-install package check) =="
if [ "$AGENT_HOOK" = "1" ]; then
  chmod +x "$KIT/hooks/pre-tool-install.sh"
  if have python3; then
    # `set -e` would abort the installer on a non-zero python exit, so branch on it directly.
    if SETTINGS="$ROOT/.claude/settings.json" HOOKCMD="$HOOK_CMD" python3 -I - <<'PYEOF'
import json, os, pathlib
path = pathlib.Path(os.environ["SETTINGS"])
cmd = os.environ["HOOKCMD"]
doc = {}
if path.exists():
    try:
        doc = json.loads(path.read_text() or "{}")
    except ValueError:
        raise SystemExit("settings.json is not valid JSON — refusing to rewrite it")
hooks = doc.setdefault("hooks", {}).setdefault("PreToolUse", [])
entry = {"type": "command", "command": cmd, "timeout": 120}
for matcher in hooks:
    if matcher.get("matcher") == "Bash":
        inner = matcher.setdefault("hooks", [])
        if any(h.get("command") == cmd for h in inner):
            raise SystemExit(0)          # already wired: idempotent, nothing to do
        inner.append(entry)
        break
else:
    hooks.append({"matcher": "Bash", "hooks": [entry]})
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(doc, indent=2) + "\n")
PYEOF
    then
      state_set agent_hook 1
      ok ".claude/settings.json -> PreToolUse(Bash) runs hooks/pre-tool-install.sh"
    else
      miss ".claude/settings.json NOT modified — add this hook by hand (see the kit's docs/usage.md, the agent hook)"
    fi
  else
    miss "python3 MISSING -> cannot edit .claude/settings.json; add the PreToolUse entry by hand"
  fi
else
  miss "not wired (opt-in). Enable with: bash $KIT_REL/install.sh --with-agent-hook"
  echo "      what it does: checks a package with guarddog BEFORE 'npm i'/'pip install' runs it"
fi

echo "== agent edit check (one advisory semgrep pass after each agent edit) =="
if [ "$EDIT_HOOK" = "1" ]; then
  chmod +x "$KIT/hooks/post-edit-check.sh"
  if have python3; then
    if settings_hook add PostToolUse "Edit|Write" "$EDIT_HOOK_CMD" 60; then
      state_set edit_hook 1
      ok ".claude/settings.json -> PostToolUse(Edit|Write) runs hooks/post-edit-check.sh"
    else
      miss ".claude/settings.json NOT modified — add this hook by hand (see the kit's docs/usage.md, the edit check)"
    fi
  else
    miss "python3 MISSING -> cannot edit .claude/settings.json; add the PostToolUse entry by hand"
  fi
else
  miss "not wired (opt-in). Enable with: bash $KIT_REL/install.sh --with-edit-hook"
  echo "      what it does: after the agent edits a file, one semgrep pass on it; advisory, never blocks"
fi

if [ "$SHARED" = 1 ] || [ "$LOCAL" = 1 ] || [ "$(state_get local)" = 1 ]; then
  echo "== local or shared =="
  if ! have python3; then
    miss "python3 missing -> .git/info/exclude not changed"
  elif [ "$SHARED" = 1 ]; then
    local_block remove >/dev/null; state_del local; state_del local_added_nl
    ok "--shared: the kit's paths are no longer hidden from git; commit them to share the install"
  else
    # shellcheck disable=SC2046  # one path per word; the paths hold no spaces
    nl="$(local_block write $(local_paths))"
    state_set local 1; state_set local_added_nl "${nl:-0}"
    ok "--local: the kit's paths are in .git/info/exclude (not committed); git status stays clean of them"
    # shellcheck disable=SC2046  # one path per word; the paths hold no spaces
    tracked="$(cd "$ROOT" && git ls-files -- $(local_paths | sed 's|^/||; s|/$||') 2>/dev/null | head -5 | tr '\n' ' ')"
    [ -n "$tracked" ] && miss "already tracked, so not hidden (git rm --cached them yourself if you want): $tracked"
    miss "only this clone runs the kit: teammates and CI do not get it until it is committed (install.sh --shared)"
  fi
fi

echo "== integrity =="
# Advisory (not fatal): confirm the vendored kit matches its CHECKSUMS manifest. A modified
# fork without a regenerated manifest will warn here — that is expected; review and proceed.
if [ -f "$KIT/CHECKSUMS" ]; then
  if bash "$KIT/scan.sh" verify >/dev/null 2>&1; then
    ok "scan.sh verify: kit files match CHECKSUMS"
  else
    miss "scan.sh verify: MISMATCH — run 'bash $KIT_REL/scan.sh verify' and review before trusting"
  fi
else
  miss "no CHECKSUMS manifest (older kit or a fork) -> skipping integrity check"
fi

cat <<EOF

== install complete ==
  ad-hoc scan   : bash $KIT_REL/scan.sh all      (or: fast|deps|secret|sast|changed|iac|container|sbom)
  every commit  : pre-commit runs a staged-secret scan; + 'deps' when a manifest changes
  before a PR   : pre-push automatically runs 'all'
  finding triage: /sec-triage in Claude  -> docs/security/scan-findings/findings-<date>.md
  deep SAST     : /sec-sast-deep in Claude (authz/IDOR/logic; pre-cutover / after a new endpoint)
  AI/LLM review : /sec-ai-review in Claude (prompt injection/agency; if the code calls an LLM)
  threat model  : /sec-threat-model in Claude (STRIDE/data-flow; new subsystem / design review)
  one-command   : /sec-audit in Claude (orchestrator: scan + triage + signal-gated deep passes)
  skills visible: open THIS repo root in Claude Code (not a parent folder) and start a NEW
                  session — only <root>/.claude/skills is scanned; confirm with /skills
  share w/ team : git add .claude/skills tools/security-audit-kit .security-audit.conf \\
                  .security-exclusions.md   (uncommitted works for YOU; teammates need the commit)
  pre-commit fw : already use pre-commit? add this repo via .pre-commit-hooks.yaml instead of
                  the kit's hooks; run 'install.sh --skills-only' for the skills (no hooksPath)
  agent hook    : install.sh --with-agent-hook -> checks a package BEFORE the agent installs it
  edit check    : install.sh --with-edit-hook  -> one advisory semgrep pass after each agent edit
                  (ad-hoc: bash $KIT_REL/scan.sh pkgcheck npm <pkg>)
  emergency bypass: SKIP_SECURITY=1 git commit   |   git push --no-verify
  undo          : bash $KIT_REL/install.sh --uninstall  (restores hooksPath; keeps config + edited skills)

HARD boundary: produces internal evidence; does NOT replace an ASV scan + pentest.
EOF
