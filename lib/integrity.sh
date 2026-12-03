#!/usr/bin/env bash
# security-audit-kit / lib/integrity.sh — is this kit directory exactly the files its manifest lists?
#
# Usage: integrity.sh <kit_dir> [<anchor>]
#   <anchor>  sha256 of the CHECKSUMS file as it was when the kit was installed (recorded in the git
#             dir by install.sh). Given, a manifest regenerated after an edit no longer passes.
# Prints one line per problem and exits 1:
#   MISSING   <path>   listed in CHECKSUMS, not on disk (paths in lib/vendor-exclude may be absent)
#   MODIFIED  <path>   on disk, content differs from CHECKSUMS
#   EXTRA     <path>   on disk (file or link, ANY directory), not in CHECKSUMS
#   LINK      <path>   a symbolic link under the kit dir (no kit file is one), listed or not
#   ANCHOR    ...      CHECKSUMS itself is not the manifest recorded at install
# Exit 0 = clean (silent). Exit 2 = cannot check (no directory, no manifest, no sha256 tool).
#
# Self-contained on purpose (no scan.sh, no python, no file of the checked tree): install.sh copies it
# into the git dir and the hook wrappers run THAT copy, so a branch that edits the vendored kit cannot
# also edit the check that guards it (N1/C). bash 3.2 compatible.
set -u
# Git exports GIT_DIR / GIT_INDEX_FILE / GIT_WORK_TREE to hooks (in a linked worktree they point at
# the worktree's). Inherited here, they made `git rev-parse` / `ls-files` answer for the wrong tree:
# every file of the worktree read as EXTRA and every commit was blocked (x-check, 1.22).
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES
kd="${1:-}"; anchor="${2:-}"
[ -n "$kd" ] && [ -d "$kd" ] || { echo "integrity: no kit directory: ${kd:-<none>}" >&2; exit 2; }
cd "$kd" || exit 2
[ -f CHECKSUMS ] || { echo "integrity: no CHECKSUMS manifest in $kd" >&2; exit 2; }
if command -v sha256sum >/dev/null 2>&1; then MODE=gnu
elif command -v shasum >/dev/null 2>&1; then MODE=bsd
elif command -v openssl >/dev/null 2>&1; then MODE=openssl
else echo "integrity: no sha256 tool (sha256sum, shasum or openssl)" >&2; exit 2; fi
hash1(){
  case "$MODE" in
    gnu) sha256sum "$1" | awk '{print $1}' ;;
    bsd) shasum -a 256 "$1" | awk '{print $1}' ;;
    *)   openssl dgst -sha256 "$1" | awk '{print $NF}' ;;
  esac
}
tmp="$(mktemp -d)" || exit 2
trap 'rm -rf "$tmp"' EXIT
export LC_ALL=C
out="$tmp/out"; : > "$out"

# The manifest: "<64 hex>  <path>" per line. A line of any other shape is itself a problem.
grep -vE '^[0-9a-f]{64}  .+$' CHECKSUMS | grep -v '^$' | sed 's/^/MODIFIED  CHECKSUMS (malformed line): /' >> "$out"
grep -E '^[0-9a-f]{64}  .+$' CHECKSUMS | sort -u > "$tmp/want"
sed 's/^[0-9a-f]\{64\}  //' "$tmp/want" | sort -u > "$tmp/listed"

# Paths a vendored copy leaves out on purpose (R21a, lib/vendor-exclude: tests, landing, maintainer
# scripts…). Absent, they are not MISSING. The list is itself in the manifest, so an edit to it reads
# as MODIFIED below, and a file added under one of these paths still reads as EXTRA.
: > "$tmp/excl"
if [ -f lib/vendor-exclude ]; then
  grep -vE '^[[:space:]]*(#|$)' lib/vendor-exclude | sed 's/[[:space:]]*$//' > "$tmp/excl"
fi
excluded(){ # <path>: 0 when it is an excluded file or lies under an excluded directory
  local e
  while IFS= read -r e; do
    case "$e" in
      */) case "$1" in "$e"*) return 0 ;; esac ;;
      *)  [ "$1" = "$e" ] && return 0 ;;
    esac
  done < "$tmp/excl"
  return 1
}

# MISSING / MODIFIED: one hashing call for every present file, not one process per file.
: > "$tmp/present"
while IFS= read -r p; do
  if [ -f "$p" ]; then printf '%s\n' "$p" >> "$tmp/present"
  elif ! excluded "$p"; then printf 'MISSING   %s\n' "$p" >> "$out"; fi
done < "$tmp/listed"
if [ -s "$tmp/present" ]; then
  case "$MODE" in
    gnu) tr '\n' '\0' < "$tmp/present" | xargs -0 sha256sum ;;
    bsd) tr '\n' '\0' < "$tmp/present" | xargs -0 shasum -a 256 ;;
    *)   while IFS= read -r p; do printf '%s  %s\n' "$(hash1 "$p")" "$p"; done < "$tmp/present" ;;
  esac | sort -u > "$tmp/got"
  # A computed line that is not in the manifest = that path's content changed.
  comm -13 "$tmp/want" "$tmp/got" | sed 's/^[0-9a-f]\{64\}  //' | sed 's/^/MODIFIED  /' >> "$out"
fi

# EXTRA: everything under the kit dir, in every directory, files AND links. Exact path match (the old
# check was a substring test on skills/ only: an extra hooks/post-checkout or lib/json.py passed).
# Not counted: the manifest and the pin file. Bytecode caches DO count: an unchecked-hash .pyc
# (PEP 552) is run without looking at its source, and scan.sh never writes one (it runs python with
# PYTHONPYCACHEPREFIX elsewhere). In the kit's own git repo (maintainer), ignored files are noise.
top="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [ -n "$top" ] && [ "$(cd "$top" && pwd -P)" = "$(pwd -P)" ]; then
  git -c core.quotepath=off ls-files -co --exclude-standard
else
  find . \( -type f -o -type l \) -print | sed 's|^\./||'
fi | grep -vE '^(CHECKSUMS|\.kit-version)$' | sort -u > "$tmp/found"
comm -23 "$tmp/found" "$tmp/listed" | sed 's/^/EXTRA     /' >> "$out"
# LINK: no kit file is a link. A listed file swapped for a link to identical bytes elsewhere passed
# the hash (read through the link), and python then put the link's real directory on sys.path, so a
# module planted beside the target ran (Fable review of F60, reproduced). Any link under the kit dir
# is reported, listed or not.
# The candidates are what EXTRA looked at (in the kit's own repo, the files git knows: an ignored
# .venv's links are not the kit's), plus every listed path.
cat "$tmp/found" "$tmp/listed" | LC_ALL=C sort -u | while IFS= read -r p; do
  [ -L "$p" ] && printf 'LINK      %s\n' "$p"
done >> "$out"
# A name with a newline in it prints as two lines, each of which can be a listed path, so it would
# read as nothing extra (Mythos review). No kit file has one: any such name is reported.
nl="$(printf '\nx')"; nl="${nl%x}"
if [ -n "$(find . -name "*$nl*" -print 2>/dev/null | head -c1)" ]; then
  printf 'EXTRA     (a file or link whose name contains a newline)\n' >> "$out"
fi

# ANCHOR: the manifest itself must be the one recorded at install (else edit + regenerate passes).
if [ -n "$anchor" ]; then
  got="$(hash1 CHECKSUMS)"
  [ "$got" = "$anchor" ] || printf 'ANCHOR    CHECKSUMS is not the manifest recorded at install (now %s, recorded %s)\n' \
    "$(printf '%s' "$got" | cut -c1-12)" "$(printf '%s' "$anchor" | cut -c1-12)" >> "$out"
fi

[ -s "$out" ] || exit 0
cat "$out"; exit 1
