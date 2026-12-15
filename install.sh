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
# --with-agent-hook: also wire the PreToolUse package check for Claude Code. OPT-IN by design: it
# runs on every Bash tool call the agent makes. In a terminal, install.sh asks once instead.
AGENT_HOOK=0
# --with-edit-hook: also wire the PostToolUse edit check (hooks/post-edit-check.sh: one advisory
# semgrep pass on the file the agent just edited; never blocks). OPT-IN for the same reason.
EDIT_HOOK=0
# Where the agent hooks go (F54b): .claude/settings.local.json, this clone only, never committed,
# by default. --shared-agent-hooks writes them into .claude/settings.json for the whole team; a
# branch can then change that entry. Either way the entry runs the dispatcher in the git dir
# (.git/security-audit-agent/agent-hook.sh), which checks the kit's integrity first.
# --local-agent-hooks moves them back; --no-agent-hooks takes both out. The choice is remembered.
SHARED_AGENT_HOOKS=0
LOCAL_AGENT_HOOKS=0
NO_AGENT_HOOKS=0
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
    --shared-agent-hooks) SHARED_AGENT_HOOKS=1 ;;
    --no-agent-hooks)  NO_AGENT_HOOKS=1 ;;
    --local-agent-hooks) LOCAL_AGENT_HOOKS=1 ;;
    "") ;;
    *) echo "unknown option: $arg (usage: install.sh [--skills-only | --no-skills | --with-skills] [--with-agent-hook] [--with-edit-hook] [--shared-agent-hooks | --local-agent-hooks | --no-agent-hooks] [--local | --shared] | --uninstall)"; exit 2 ;;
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
AGENT_DIR="$GITDIR/security-audit-agent"
# The kit's agent settings files are edited by lib/agent_settings.py (one implementation, also used
# from the git dir by the post-checkout repair). An invalid settings file is refused, never rewritten.
settings_py(){ python3 -I "$KIT/lib/agent_settings.py" "$@"; }
agent_cmd(){ bash "$KIT/hooks/agent-hook.sh" cmd "$1"; }
worktree_tops(){ git -C "$ROOT" worktree list --porcelain 2>/dev/null | sed -n 's/^worktree //p'; }
# The four commands the kit ever wrote: the dispatcher (F54b) and the tree paths before it.
all_agent_cmds(){ local c; for c in pre-tool post-edit legacy-pre-tool legacy-post-edit; do agent_cmd "$c"; printf '\n'; done; }
# .claude/settings.local.json must stay out of git; Claude Code normally ignores it already.
EXCL_MARK="# security-audit-kit: agent hooks stay local (install.sh --uninstall removes these two lines)"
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
     && [ "$(state_get agent_hooks_file)" = shared ] \
     && ! git -C "$ROOT" ls-files --error-unmatch .claude/settings.json >/dev/null 2>&1; then
    printf '/.claude/settings.json\n'
  fi
}

# excl_local <add|remove>: the two marked lines in .git/info/exclude for settings.local.json.
excl_local(){
  local f="$GITDIR/info/exclude" tmp
  if [ "$1" = add ]; then
    grep -qxF "$EXCL_MARK" "$f" 2>/dev/null && return 0
    mkdir -p "$GITDIR/info"
    local nl=""; [ -s "$f" ] && [ -n "$(tail -c1 "$f")" ] && nl=1
    { [ -n "$nl" ] && echo; printf '%s\n/.claude/settings.local.json\n' "$EXCL_MARK"; } >> "$f"
  else
    [ -f "$f" ] && grep -qxF "$EXCL_MARK" "$f" || return 0
    tmp="$(mktemp)"
    awk -v m="$EXCL_MARK" '$0==m {skip=1; next} skip && $0=="/.claude/settings.local.json" {skip=0; next} {skip=0; print}' "$f" > "$tmp" && mv -f "$tmp" "$f"
  fi
}
# Take every form of the kit's agent entries out of both settings files of every worktree, whatever
# the install record says (a clone with no record can still hold a shared entry). Says what it did.
agent_remove_all(){
  local t f cmds=() c
  have python3 || { miss "python3 MISSING -> the agent entries in .claude/settings*.json were not removed"; return 0; }
  while IFS= read -r c; do [ -n "$c" ] && cmds+=("$c"); done < <(all_agent_cmds)
  while IFS= read -r t; do
    [ -n "$t" ] || continue
    for f in "$t/.claude/settings.local.json" "$t/.claude/settings.json"; do
      [ -f "$f" ] || continue
      local before after
      before="$(cksum < "$f")"
      if [ "${f##*/}" = settings.local.json ]; then settings_py remove "$f" --delete-if-empty "${cmds[@]}"
      else settings_py remove "$f" "${cmds[@]}"; fi || { miss "${f#"$ROOT"/} left as is (not valid JSON?)"; continue; }
      after="$(cksum 2>/dev/null < "$f" || echo gone)"
      [ "$before" != "$after" ] && ok "removed the kit's agent hooks from ${f#"$ROOT"/}"
      if [ "${f##*/}" = settings.json ] && [ "$before" != "$after" ] \
         && git -C "$t" ls-files --error-unmatch .claude/settings.json >/dev/null 2>&1; then
        miss "  .claude/settings.json is committed: commit this change so teammates lose the old entry too"
      fi
    done
  done < <(worktree_tops)
  rm -rf "$AGENT_DIR"
  excl_local remove
  state_del agent_hook; state_del edit_hook; state_del agent_hooks_file
}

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
    agent_remove_all   # an entry can be there without a record: a shared settings.json (Fable M4)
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
  rm -f "$GITDIR/security-audit-integrity.sh" "$GITDIR/security-audit-kit-check"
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
  agent_remove_all
  rmdir "$ROOT/.claude/skills" "$ROOT/.claude" 2>/dev/null || true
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

echo "== kit integrity record =="
# The trust anchor: the manifest of the kit you are installing now (you vetted it: --expect, review).
# A later edit of the vendored kit, with or without a regenerated CHECKSUMS, no longer matches it.
# Recorded whatever else is installed: the git hooks and the agent hooks both check against it.
old_anchor="$(state_get kit_anchor)"
if ia="$(bash "$KIT/lib/integrity.sh" "$KIT" 2>&1)"; then
  new_anchor="$(kit_sha256 "$KIT/CHECKSUMS")"
  # Running install.sh is how a person accepts a changed kit, and this file is the kit's own: a check
  # here could not stop a kit that rewrote it (Fable review, F54b). What protects the agent case is
  # that no hook offers this step to an agent, and that the agent hook blocks a call to it while the
  # kit differs. Saying that the record moved keeps it visible.
  [ -n "$old_anchor" ] && [ "$old_anchor" != "$new_anchor" ] \
    && miss "the vendored kit differs from the one installed here before: its new manifest is recorded now (you accept it by running install.sh)"
  state_set kit_anchor "$new_anchor"
  # A copy of the check, next to the record, for every entry point that runs the tree's kit from
  # outside it: the Homebrew launcher, the herdr plugin and panel (F60). In the git dir, where no
  # branch can change it, and present whatever else is installed (--skills-only too).
  cp "$KIT/lib/integrity.sh" "$GITDIR/security-audit-integrity.sh"
  # And the check the skills run before their first scan (F57), named so their text can say it.
  cp "$KIT/lib/kit-check" "$GITDIR/security-audit-kit-check" && chmod +x "$GITDIR/security-audit-kit-check" \
    || { rm -f "$GITDIR/security-audit-kit-check"; miss "could not write the checker the skills run before a scan (security-audit-kit-check)"; }
  ok "kit integrity recorded (sha256 of CHECKSUMS, in .git) — the hooks refuse a kit that differs"
else
  miss "the vendored kit does not match its own CHECKSUMS — no integrity record written; the hooks will refuse to run it:"
  printf '%s\n' "$ia" | sed 's/^/      /'
  state_del kit_anchor
  rm -f "$GITDIR/security-audit-kit-check"   # no record, no checker: its absence means exactly that
fi

# ---- agent checks: decided here, because the post-checkout wrapper below depends on it ---------
# Remembered from an earlier install; an entry the kit wrote before (the tree path in settings.json,
# shared by a teammate) counts as the choice too, so the move to the git-dir dispatcher needs nobody
# to know about it. In a terminal, with signs of Claude Code, the question is asked once.
if [ "$NO_AGENT_HOOKS" = 1 ]; then AGENT_HOOK=0; EDIT_HOOK=0
else
  [ "$(state_get agent_hook)" = 1 ] && AGENT_HOOK=1
  [ "$(state_get edit_hook)" = 1 ] && EDIT_HOOK=1
  [ "$SHARED_AGENT_HOOKS" = 1 ] && state_set agent_hooks_file shared
  [ "$LOCAL_AGENT_HOOKS" = 1 ] && state_del agent_hooks_file
  if have python3; then
    for f in "$ROOT/.claude/settings.json" "$ROOT/.claude/settings.local.json"; do
      [ -f "$f" ] || continue
      # shellcheck disable=SC2016  # the literal text of the entry, "$h" included
      found="$(settings_py find "$f" "$KIT_REL/hooks/pre-tool-install.sh" 2>/dev/null; settings_py find "$f" 'bash "$h" pre-tool' 2>/dev/null)"
      [ -n "$found" ] && AGENT_HOOK=1
      # shellcheck disable=SC2016
      found="$(settings_py find "$f" "$KIT_REL/hooks/post-edit-check.sh" 2>/dev/null; settings_py find "$f" 'bash "$h" post-edit' 2>/dev/null)"
      [ -n "$found" ] && EDIT_HOOK=1
    done
  fi
  if [ "$AGENT_HOOK" = 0 ] && [ "$EDIT_HOOK" = 0 ] && [ -z "$(state_get agent_hooks_asked)" ] \
     && [ -t 0 ] && [ -t 1 ] && { [ -d "$ROOT/.claude" ] || have claude; }; then
    echo "== agent checks (Claude Code) =="
    echo "  This repo looks like it is used with Claude Code. The kit can also check, in this clone only:"
    echo "    - a package before the agent installs it (npm i, pip install, ...): blocks a flagged one;"
    echo "    - each file right after the agent edits it: one semgrep pass, advisory, never blocks."
    printf '  Set them up? [Y/n] '
    read -r answer || answer=n
    case "$answer" in n|N|no|No) miss "not set up. Later: bash $KIT_REL/install.sh --with-agent-hook --with-edit-hook" ;;
      *) AGENT_HOOK=1; EDIT_HOOK=1 ;; esac
    state_set agent_hooks_asked 1
  fi
fi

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
      printf '    echo "  An agent stops here and tells the user; what to do about it is the user'"'"'s decision (review:" >&2\n'
      printf '    echo "  git diff -- %s). Emergency: SKIP_SECURITY=1 (or --no-verify)" >&2\n' "$KIT_REL"
      printf '    exit 1\n  fi\nfi\n' ;;
    esac
    # The kit's gate hooks run through bash whenever the kit is present (F53). Other hook names run
    # no file of the kit's tree: before F54b a branch could add hooks/<name> there and have it run
    # unchecked by a chained hook of this repo (post-merge, say). post-checkout runs the agent repair
    # from the git dir: a new worktree, or a checkout that lost the entry, gets it back.
    local runkit='{ :'
    if [ "$name" = post-checkout ]; then
      printf 'gd="$(git rev-parse --git-common-dir)"; case "$gd" in /*) ;; *) gd="$top/$gd" ;; esac\n'
      printf '[ -f "$gd/security-audit-agent/agent-hook.sh" ] && bash "$gd/security-audit-agent/agent-hook.sh" repair </dev/null || true\n'
    fi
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
  agent_names=""; { [ "$AGENT_HOOK" = 1 ] || [ "$EDIT_HOOK" = 1 ]; } && agent_names="post-checkout"
  # shellcheck disable=SC2086  # $own, $agent_names: hook names (no spaces), one per word
  names="$(printf '%s\n' pre-commit pre-push $agent_names $own | sort -u | tr '\n' ' ')"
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

echo "== agent checks (Claude Code) =="
if [ "$AGENT_HOOK" = 1 ] || [ "$EDIT_HOOK" = 1 ]; then
  if ! have python3; then
    miss "python3 MISSING -> the agent checks cannot be set up (they edit .claude/settings.local.json)"
  else
    if [ "$(state_get agent_hooks_file)" = shared ]; then target=.claude/settings.json; other=.claude/settings.local.json
    else target=.claude/settings.local.json; other=.claude/settings.json; fi
    # The dispatcher and everything it runs before the integrity check live in the git dir (F54b).
    rm -rf "$AGENT_DIR"; mkdir -p "$AGENT_DIR"
    cp "$KIT/hooks/agent-hook.sh" "$KIT/hooks/pre-tool-install.sh" "$KIT/hooks/post-edit-check.sh" \
       "$KIT/lib/integrity.sh" "$KIT/lib/agent_settings.py" "$AGENT_DIR/"
    [ -n "$(state_get kit_anchor)" ] || miss "no kit integrity record (see above): the agent checks will stop and say so until it is fixed"
    pre_cmd="$(agent_cmd pre-tool)"; edit_cmd="$(agent_cmd post-edit)"
    legacy_pre="$(agent_cmd legacy-pre-tool)"; legacy_edit="$(agent_cmd legacy-post-edit)"
    wired=""
    while IFS= read -r t; do
      [ -n "$t" ] && [ -d "$t/$KIT_REL" ] || continue    # a worktree without the kit: post-checkout wires it
      label="${t#"$ROOT"}"; label="${label:+worktree $t: }"
      # A link (.claude or a settings file) is someone else's file, maybe outside the repo: not written.
      if [ -L "$t/.claude" ] || [ -L "$t/.claude/settings.json" ] || [ -L "$t/.claude/settings.local.json" ]; then
        miss "$label.claude or a settings file in it is a link -> not written; review it (a branch may have committed it)"
        continue
      fi
      # The kit's old entries (tree paths) go from both files; this choice's entries leave the other file.
      for f in "$t/.claude/settings.json" "$t/.claude/settings.local.json"; do
        [ -f "$f" ] || continue
        b="$(cksum < "$f")"
        if [ "${f##*/}" = settings.local.json ]; then del=--delete-if-empty; else del=; fi
        settings_py remove "$f" ${del:+"$del"} "$legacy_pre" "$legacy_edit" \
          || { miss "$label${f#"$t"/} is not valid JSON -> left as is; fix it and re-run"; continue; }
        if [ "$b" != "$(cksum 2>/dev/null < "$f" || echo gone)" ]; then
          ok "$label${f#"$t"/}: the kit's old agent entry removed (it ran the tree's script with no check)"
          [ "${f##*/}" = settings.json ] && git -C "$t" ls-files --error-unmatch .claude/settings.json >/dev/null 2>&1 \
            && miss "  .claude/settings.json is committed: commit this change, so the old entry leaves the team's file too"
        fi
        if [ "$f" = "$t/$other" ] && [ -f "$f" ]; then
          b="$(cksum < "$f")"
          settings_py remove "$f" ${del:+"$del"} "$pre_cmd" "$edit_cmd" || true
          [ "$b" != "$(cksum 2>/dev/null < "$f" || echo gone)" ] && ok "$label${f#"$t"/}: the kit's entries moved to $target"
        fi
      done
      # The shared file is the team's, committed from one checkout: only this worktree writes it.
      if [ "$target" = .claude/settings.json ] && [ "$t" != "$ROOT" ]; then continue; fi
      if [ "$AGENT_HOOK" = 1 ]; then settings_py add "$t/$target" PreToolUse Bash "$pre_cmd" 120
      else settings_py remove "$t/$target" "$pre_cmd"; fi || { miss "$label$target is not valid JSON -> not changed"; continue; }
      if [ "$EDIT_HOOK" = 1 ]; then settings_py add "$t/$target" PostToolUse "Edit|Write" "$edit_cmd" 60
      else settings_py remove "$t/$target" "$edit_cmd"; fi || { miss "$label$target is not valid JSON -> not changed"; continue; }
      wired="$wired $t"
    done < <(worktree_tops)
    if [ "$target" = .claude/settings.local.json ] && ! git -C "$ROOT" check-ignore -q .claude/settings.local.json 2>/dev/null; then
      excl_local add && ok ".claude/settings.local.json added to .git/info/exclude (it stays out of git)"
    fi
    if [ -n "$wired" ]; then
      state_set agent_hook "$AGENT_HOOK"; state_set edit_hook "$EDIT_HOOK"
      [ "$AGENT_HOOK" = 1 ] && ok "$target -> before an install command, the package is checked (blocks a flagged one)"
      [ "$EDIT_HOOK" = 1 ] && ok "$target -> after each agent edit, one advisory semgrep pass on that file"
      ok "  they run .git/security-audit-agent/agent-hook.sh, which first checks the kit against the install record"
      if [ "$target" = .claude/settings.local.json ]; then
        if [ "$SKILLS_ONLY" = 1 ]; then ok "  this clone only. --skills-only: no post-checkout hook, so a new worktree needs install.sh"
        else ok "  this clone only; a new worktree gets them on checkout. Teammates: the same install.sh asks them"; fi
      else
        miss "  --shared-agent-hooks: commit .claude/settings.json; a branch can change that entry (docs/threat-model.md)"
        echo "      back to this clone only: install.sh --local-agent-hooks"
      fi
      echo "      restart Claude Code (or open /hooks) to load them · remove: bash $KIT_REL/install.sh --no-agent-hooks"
    fi
  fi
else
  agent_remove_all
  miss "not set up (opt-in). For Claude Code: bash $KIT_REL/install.sh --with-agent-hook --with-edit-hook"
  echo "      package check before the agent installs anything; advisory check after each agent edit"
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
                  (both in .claude/settings.local.json, this clone only; --shared-agent-hooks for
                  the team's settings.json; --no-agent-hooks removes them)
                  (ad-hoc: bash $KIT_REL/scan.sh pkgcheck npm <pkg>)
  emergency bypass: SKIP_SECURITY=1 git commit   |   git push --no-verify
  undo          : bash $KIT_REL/install.sh --uninstall  (restores hooksPath; keeps config + edited skills)

HARD boundary: produces internal evidence; does NOT replace an ASV scan + pentest.
EOF
