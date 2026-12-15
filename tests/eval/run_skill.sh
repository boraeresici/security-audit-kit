#!/usr/bin/env bash
# tests/eval/run_skill.sh — the triage eval on the sec-triage SKILL TEXT (dev-only).
#
# run.sh grades triage_prompt.md, a distillation of the skill, so it cannot see a change to the
# skill's own wording. This runs the same corpus, model and grader on the skill text itself,
# built by skill_prompt.py. Compare two versions by running both refs:
#
#   bash tests/eval/run_skill.sh v1.30.0 holdout
#   bash tests/eval/run_skill.sh ''      holdout   # the working tree
#
# Usage: run_skill.sh [<git ref>] [dev|holdout] [extra promptfoo args...]
# Output: tests/eval/output.skill.<ref or worktree>.<split>.json (EVAL_OUT overrides); score it
# with `node tests/eval/score.mjs <file>`. Skips cleanly without a key, like run.sh.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
ref="${1:-}"; split="${2:-${EVAL_SPLIT:-dev}}"
shift $(( $# < 2 ? $# : 2 ))

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
python3 -I "$here/skill_prompt.py" "$root" ${ref:+"$ref"} > "$tmp/prompt.md"

# The Opus 5.5 config, with every file reference made absolute (the config lives in $tmp).
sed -e "s#file://triage_prompt.md#file://$tmp/prompt.md#" \
    -e "s#file://grade.mjs#file://$here/grade.mjs#" \
    -e "s#file://cases.yaml#file://$here/cases.yaml#" \
    -e "s#file://cases.holdout.yaml#file://$here/cases.holdout.yaml#" \
    "$here/promptfooconfig.opus55.yaml" > "$tmp/promptfooconfig.skill.yaml"
if grep -qE 'file://[^/]' "$tmp/promptfooconfig.skill.yaml"; then
  echo "[eval] ERROR: a relative file reference is left in the skill config" >&2; exit 2
fi

tag="$(printf '%s' "${ref:-worktree}" | tr -c 'A-Za-z0-9._-' '_')"
EVAL_CONFIG="$tmp/promptfooconfig.skill.yaml" EVAL_SPLIT="$split" \
  EVAL_OUT="${EVAL_OUT:-$here/output.skill.$tag.$split.json}" bash "$here/run.sh" "$@"
