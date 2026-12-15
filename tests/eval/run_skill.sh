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
# The behaviour eval (F57) asks what the skill DOES in a situation, graded by patterns:
#
#   bash tests/eval/run_skill.sh ''      behavior  # then: node tests/eval/score_behavior.mjs <output>
#
# Usage: run_skill.sh [<git ref>] [dev|holdout|behavior] [extra promptfoo args...]
# Output: tests/eval/output.skill.<ref or worktree>.<split>.json (EVAL_OUT overrides); score it
# with `node tests/eval/score.mjs <file>`. Skips cleanly without a key, like run.sh.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
ref="${1:-}"; split="${2:-${EVAL_SPLIT:-dev}}"
shift $(( $# < 2 ? $# : 2 ))

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
if [ "$split" = behavior ]; then
  python3 -I "$here/skill_prompt.py" --behavior "$root" ${ref:+"$ref"} > "$tmp/prompt.md"
  # Same model and settings; the behaviour cases and grader instead of the REAL/FP ones. The cases
  # carry metadata split=dev, which run.sh filters on.
  sed -e "s#file://triage_prompt.md#file://$tmp/prompt.md#" \
      -e "s#file://grade.mjs#file://$here/grade_behavior.mjs#" \
      -e "s#file://cases.yaml#file://$here/cases.behavior.yaml#" \
      -e "/file:\/\/cases.holdout.yaml/d" \
      "$here/promptfooconfig.opus55.yaml" > "$tmp/promptfooconfig.skill.yaml"
  run_split=dev
  # Scored per case by its own scorer; score.mjs would look for REAL/FP verdicts.
  export EVAL_SCORER="$here/score_behavior.mjs"
else
  python3 -I "$here/skill_prompt.py" "$root" ${ref:+"$ref"} > "$tmp/prompt.md"
  # The Opus 5.5 config, with every file reference made absolute (the config lives in $tmp).
  sed -e "s#file://triage_prompt.md#file://$tmp/prompt.md#" \
      -e "s#file://grade.mjs#file://$here/grade.mjs#" \
      -e "s#file://cases.yaml#file://$here/cases.yaml#" \
      -e "s#file://cases.holdout.yaml#file://$here/cases.holdout.yaml#" \
      "$here/promptfooconfig.opus55.yaml" > "$tmp/promptfooconfig.skill.yaml"
  run_split="$split"
fi
if grep -qE 'file://[^/]' "$tmp/promptfooconfig.skill.yaml"; then
  echo "[eval] ERROR: a relative file reference is left in the skill config" >&2; exit 2
fi

tag="$(printf '%s' "${ref:-worktree}" | tr -c 'A-Za-z0-9._-' '_')"
EVAL_CONFIG="$tmp/promptfooconfig.skill.yaml" EVAL_SPLIT="$run_split" \
  EVAL_OUT="${EVAL_OUT:-$here/output.skill.$tag.$split.json}" bash "$here/run.sh" "$@"
