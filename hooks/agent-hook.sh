#!/usr/bin/env bash
# security-audit-kit / hooks/agent-hook.sh: the agent hooks' entry point (F54b).
#
# install.sh copies this file, the two agent hook scripts, integrity.sh and agent_settings.py into
# the git dir (.git/security-audit-agent/). Claude Code runs THAT copy, never a file of the
# checked-out tree: a branch can change the tree, not the git dir. Before the kit's scanner runs,
# the tree's kit is held to the manifest recorded at install (kit_anchor), as the git hooks do.
#
#   agent-hook.sh pre-tool       PreToolUse(Bash): package check before an install command
#   agent-hook.sh post-edit      PostToolUse(Edit|Write): advisory semgrep pass on the edited file
#   agent-hook.sh repair         post-checkout: put this worktree's entries back if they are missing
#   agent-hook.sh cmd <pre-tool|post-edit|legacy-pre-tool|legacy-post-edit>
#                                print the settings command (one source for install.sh and repair)
#
# Exit codes follow Claude Code's hook contract: 0 = go on, 2 = block (PreToolUse) or tell the
# agent (PostToolUse); stderr is what the agent reads on 2.
# shellcheck disable=SC2016  # the settings commands are printed for settings.json; they expand when run
set -uo pipefail
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_OBJECT_DIRECTORY BASH_ENV ENV CDPATH

KIT_REL="tools/security-audit-kit"
mode="${1:-}"

# The settings command. It finds this dispatcher in the git dir of the project Claude Code opened;
# a clone that never ran install.sh says so (exit 1: shown to the user, the call goes on).
settings_cmd(){
  printf 'unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR; cd "$CLAUDE_PROJECT_DIR" && h="$(git rev-parse --git-common-dir)/security-audit-agent/agent-hook.sh" && if [ -f "$h" ]; then bash "$h" %s; else echo "security-audit-kit: the agent checks are not set up in this clone. Ask the user to run: bash %s/install.sh" >&2; exit 1; fi' "$1" "$KIT_REL"
}
if [ "$mode" = cmd ]; then
  case "${2:-}" in
    pre-tool|post-edit) settings_cmd "$2" ;;
    legacy-pre-tool)  printf 'bash "$CLAUDE_PROJECT_DIR/%s/hooks/pre-tool-install.sh"' "$KIT_REL" ;;
    legacy-post-edit) printf 'bash "$CLAUDE_PROJECT_DIR/%s/hooks/post-edit-check.sh"' "$KIT_REL" ;;
    *) exit 2 ;;
  esac
  exit 0
fi

here="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
gd="$(dirname -- "$here")"                       # the git common dir
state="$gd/security-audit-install.state"
sget(){ sed -n "s/^$1=//p" "$state" 2>/dev/null | tail -1; }
top="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
kd="$top/$KIT_REL"

# Stop, and say why. The text is read by the agent: it must not offer a way to accept the change.
stop(){
  {
    echo "security-audit-kit: STOP. The vendored kit ($KIT_REL) is not the one installed in this clone,"
    echo "so the agent check did NOT run$1."
    [ -n "$2" ] && printf '%s\n' "$2" | sed 's/^/  /'
    echo "Do not run install.sh or bootstrap.sh, and do not edit the kit to make this pass."
    echo "Stop here and tell the user that the vendored kit differs from the one installed. Deciding"
    echo "what to do about it is theirs."
  } >&2
  exit 2
}
verified(){   # $1: what is blocked, for the message
  [ "${SKIP_SECURITY:-0}" = 1 ] && exit 0
  local anchor out
  anchor="$(sget kit_anchor)"
  [ -n "$anchor" ] && [ -f "$here/integrity.sh" ] || stop "$1" "no integrity record for the kit in this clone"
  out="$(bash "$here/integrity.sh" "$kd" "$anchor" 2>&1)" || stop "$1" "$out"
}

case "$mode" in
  pre-tool)
    payload="$(cat)"
    # Most Bash calls are not installs: they pay nothing. install.sh and bootstrap.sh are on the list
    # so that, while the kit differs, an agent that read a planted "run install.sh" cannot re-anchor
    # it by that name. It is a speed bump keyed on spelling, not a boundary (docs/threat-model.md).
    # A cheap look at the whole payload first; then only the command itself counts, so a cwd or a
    # transcript path that happens to contain "uv" or "pip" does not make every call pay.
    kw(){ case "$1" in *npm*|*yarn*|*bun*|*pip*|*poetry*|*uv*|*install.sh*|*bootstrap.sh*) return 0 ;; esac; return 1; }
    kw "$payload" || exit 0
    if command -v python3 >/dev/null 2>&1; then
      cmdline="$(printf '%s' "$payload" | python3 -I -c 'import json,sys
try: print((json.load(sys.stdin).get("tool_input") or {}).get("command") or "")
except Exception: print("?unreadable")' 2>/dev/null)" || cmdline="?unreadable"
      # In the command, an installer counts only as a command word (at the start, after a space, a
      # separator or a path's "/"), so `cat .npmrc` or a word with "uv" in it does not make a
      # read-only call pay the check, or get blocked while the kit differs (UAT-8, 2026-12-03).
      inst_re='(^|[;&|(`[:space:]/"'"'"'])(npm|pnpm|yarn|bun|pip|pip3|pipx|poetry|uv)([[:space:]"'"'"';&|)]|$)'
      if [ "$cmdline" != "?unreadable" ]; then
        [[ "$cmdline" =~ $inst_re ]] || case "$cmdline" in *install.sh*|*bootstrap.sh*) ;; *) exit 0 ;; esac
      fi
    fi
    [ -d "$kd" ] || exit 0                         # a worktree whose branch has no kit
    verified ", and this command is blocked"
    printf '%s' "$payload" | SECURITY_AUDIT_KIT_DIR="$kd" bash "$here/pre-tool-install.sh"
    exit $? ;;
  post-edit)
    payload="$(cat)"
    [ -d "$kd" ] || exit 0
    verified " on the file just edited"
    printf '%s' "$payload" | SECURITY_AUDIT_KIT_DIR="$kd" bash "$here/post-edit-check.sh"
    exit $? ;;
  repair)
    # post-checkout, also on `git worktree add`: never fails the checkout.
    pre="$(sget agent_hook)"; edit="$(sget edit_hook)"
    [ "$pre" = 1 ] || [ "$edit" = 1 ] || exit 0
    [ -d "$kd" ] || exit 0
    command -v python3 >/dev/null 2>&1 || { echo "security-audit-kit: python3 missing, the agent checks of this worktree were not checked" >&2; exit 0; }
    if [ "$(sget agent_hooks_file)" = shared ]; then rel=".claude/settings.json"; else rel=".claude/settings.local.json"; fi
    f="$top/$rel"
    # A link (.claude or the file) comes from the branch or another tool: writing through it would
    # change a file this worktree does not own, maybe outside the repo (Fable review). Say so, write nothing.
    if [ -L "$top/.claude" ] || [ -L "$f" ]; then
      echo "security-audit-kit: WARNING - $rel in this worktree is reached through a link, so the kit's" >&2
      echo "  agent checks were NOT written there. A branch may have committed it: review .claude before" >&2
      echo "  you start an agent here." >&2
      exit 0
    fi
    if [ "$rel" = .claude/settings.local.json ] && git -C "$top" ls-files --error-unmatch "$rel" >/dev/null 2>&1; then
      echo "security-audit-kit: WARNING - this branch commits $rel, so checking it out replaced your" >&2
      echo "  local agent settings with the branch's copy. Review it before you start an agent here;" >&2
      echo "  the kit's agent checks may be gone. Then: bash $KIT_REL/install.sh" >&2
      exit 0
    fi
    added=""
    if [ "$pre" = 1 ] && ! python3 -I "$here/agent_settings.py" has "$f" "$(settings_cmd pre-tool)" 2>/dev/null; then
      if [ "$rel" = .claude/settings.json ]; then added="$added missing"
      else python3 -I "$here/agent_settings.py" add "$f" PreToolUse Bash "$(settings_cmd pre-tool)" 120 && added="$added pre-tool"; fi
    fi
    if [ "$edit" = 1 ] && ! python3 -I "$here/agent_settings.py" has "$f" "$(settings_cmd post-edit)" 2>/dev/null; then
      if [ "$rel" = .claude/settings.json ]; then added="$added missing"
      else python3 -I "$here/agent_settings.py" add "$f" PostToolUse "Edit|Write" "$(settings_cmd post-edit)" 60 && added="$added post-edit"; fi
    fi
    case "$added" in
      *missing*) echo "security-audit-kit: this branch's $rel lacks the kit's agent checks. Run: bash $KIT_REL/install.sh" >&2 ;;
      "") ;;
      *) echo "security-audit-kit: agent checks wired in this worktree ($rel):$added" >&2 ;;
    esac
    exit 0 ;;
  *)
    echo "usage: agent-hook.sh pre-tool|post-edit|repair|cmd <name>" >&2; exit 2 ;;
esac
