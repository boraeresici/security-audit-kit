#!/usr/bin/env bash
# Re-run the R12a SkillSpector pilot (backlog card R12). The fixtures are stored as *.fixture so no
# file in this repo, its clones or its release tarballs is named SKILL.md and picked up as a skill;
# this copies them to a temp dir under their real names and scans them, static only. Nothing in a
# fixture is executed. Exit: 0 or 1 (findings) per scan is expected; 2 or more is a tool error.
#   tests/fixtures/skillspector/run.sh [OUT_DIR]     # needs: skillspector 2.13.8 on PATH
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../.." && pwd)"
out="${1:-$(mktemp -d)}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
command -v skillspector >/dev/null || { echo "skillspector not on PATH (uv tool install --python 3.12 skillspector==2.13.8)" >&2; exit 2; }
(cd "$here" && find malicious benign -type f -name '*.fixture') | while IFS= read -r f; do
  mkdir -p "$work/$(dirname "$f")"
  cp "$here/$f" "$work/${f%.fixture}"
done
mkdir -p "$out"
worst=0
scan() {  # scan <target> <report>; a tool error (exit >= 2) is kept, findings (exit 1) are expected
  local rc=0
  skillspector scan "$1" --recursive --no-llm --format json -o "$2" >/dev/null || rc=$?
  if [ "$rc" -ge 2 ]; then echo "skillspector failed on $1 (exit $rc)" >&2; worst=2; fi
}
scan "$work/malicious" "$out/malicious.json"
scan "$work/benign" "$out/benign.json"
scan "$root/plugin/skills" "$out/kit-skills.json"
echo "reports: $out"
exit "$worst"
