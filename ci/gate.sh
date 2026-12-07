#!/usr/bin/env bash
# security-audit-kit / ci/gate.sh — the gate in CI, for the change a pull request brings (F48).
#
# The hooks are a guardrail: `--no-verify` and SKIP_SECURITY=1 skip them by design. This is the team
# control. It runs `scan.sh verify` and `GATE_STRICT=1 scan.sh all` on the change, and names what
# the change does to the gate itself: allowlists, scanner configs, the vendored kit, CI workflows.
#
# Which kit judges matters. A pull request can edit the vendored kit, its CHECKSUMS and its pin
# together, so its own `verify` proves only that it agrees with itself. Run THIS script from the
# BASE branch's copy of the kit (ci/github-actions.yml extracts it with `git archive`), and the
# change is judged by the kit the base already accepted. With no kit on the base (the pull request
# that adds it), the change's own kit runs, and the summary says so.
#
# Usage, from the root of the checked-out change:
#   bash <kit>/ci/gate.sh --base <sha> --judge base|change
#     --base   the base commit (a pull request's base sha); the range for policy_changes
#     --judge  whose kit this is: "base" (trusted) or "change" (the change's own; no trusted kit)
#   bash <kit>/ci/gate.sh                 # a push to the default branch: its own kit judges
# Env: KIT_REL (default tools/security-audit-kit, where the change keeps its vendored kit),
#      SARIF=1 (also write SARIF for code scanning), GITHUB_STEP_SUMMARY (written when set).
# Exit: 0 = nothing blocks; 1 = verify failed or the scan blocked; 2 = usage.
set -uo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
KIT_REL="${KIT_REL:-tools/security-audit-kit}"
base="" judge="own"
while [ $# -gt 0 ]; do
  case "$1" in
    --base) base="${2:-}"; shift 2 ;;
    --judge) judge="${2:-}"; shift 2 ;;
    *) echo "ci/gate.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done
case "$judge" in base|change|own) ;; *) echo "ci/gate.sh: --judge base|change" >&2; exit 2 ;; esac
[ -z "$base" ] || git cat-file -e "$base^{commit}" 2>/dev/null \
  || { echo "ci/gate.sh: base $base is not a commit here (check out with fetch-depth: 0)" >&2; exit 2; }

say(){ printf '\033[36m[ci:gate]\033[0m %s\n' "$1"; }
OUT="$(mktemp -d)"; trap 'rm -rf "$OUT"' EXIT

case "$judge" in
  base)   say "judged by the base branch's kit ($base)" ;;
  change) say "the base branch has no kit: this change's own kit judges it (it cannot be held to an earlier one)" ;;
  own)    say "judged by this commit's own kit" ;;
esac

# The scan writes its logs and summary under docs/security/scan-findings. A change that commits a
# symlink on that path would have the scan write (and this script delete) wherever it points, the
# judging kit included, after verify. Checked before anything there is touched.
links=""
for p in docs docs/security docs/security/scan-findings; do [ -L "$p" ] && links="$links $p"; done
[ -z "$links" ] && [ -d docs/security ] && links="$(find docs/security -type l 2>/dev/null | head -5 | tr '\n' ' ')"
# The run's switches are this job's, never inherited: SKIP_SECURITY would skip every dimension.
unset SKIP_SECURITY SECURITY_AUDIT_CONF
SUMMARY="docs/security/scan-findings/summary.json"
state="" vrc=0 src=0
if [ -n "$links" ]; then
  state=links vrc=1
  say "symlinks where the scan writes its results:${links%% }: refusing to scan"
else
  # A summary.json already in the tree (committed, cached, an earlier run's) is never this run's.
  rm -f "$SUMMARY"
  bash "$KIT/scan.sh" verify || vrc=$?
  if [ "$vrc" -eq 0 ]; then
    BASE_REF="$base" GATE_STRICT=1 bash "$KIT/scan.sh" all || src=$?
  else
    state=verify
    say "verify failed: the judging kit does not match its manifest, so no scan was run"
  fi
fi

# A scan that ended without summary.json finished nothing: never a pass.
[ -z "$state" ] && [ ! -s "$SUMMARY" ] && [ "$src" -eq 0 ] && src=1

# What the change does to the gate that summary.json cannot see from a kit outside the tree: the
# change's own vendored kit and its CI workflows.
if [ -n "$base" ]; then
  git diff --name-status "$base"...HEAD -- "$KIT_REL" .github/workflows > "$OUT/gate-files" 2>/dev/null || true
fi
python3 -I "$KIT/lib/ci_summary.py" "$SUMMARY" "$OUT/gate-files" \
  "$judge" "${state:-ok}" "$src" "${base:-}" > "$OUT/summary.md" 2>&1 \
  || printf 'security-audit-kit: the summary could not be written; see the log above.\n' > "$OUT/summary.md"
cat "$OUT/summary.md"
[ -n "${GITHUB_STEP_SUMMARY:-}" ] && cat "$OUT/summary.md" >> "$GITHUB_STEP_SUMMARY"

[ "$vrc" -eq 0 ] && [ "$src" -eq 0 ] && exit 0
exit 1
