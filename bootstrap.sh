#!/usr/bin/env bash
# security-audit-kit / bootstrap.sh — fetches the kit from ITS OWN repo, vendors it
# into the target project (tools/security-audit-kit/), and runs install.sh. One command.
#
# Philosophy (consistent with the kit itself): NO REMOTE PIPE. Download this file
# first, REVIEW it, then run it. The version is PINNED (tag/SHA) — "main" means drift.
#
# Usage (from the target repo root):
#   # 1) Download this file + read it (do not pipe):
#   curl -fsSL https://raw.githubusercontent.com/boraeresici/security-audit-kit/main/bootstrap.sh -o bootstrap.sh && less bootstrap.sh
#   # 2) Run pinned to a tag:
#   bash bootstrap.sh v1.0.0
#   bash bootstrap.sh v1.0.0 --scan          # also run a full scan after install
#   bash bootstrap.sh v1.0.0 --expect=<sha>  # REFUSE unless the ref resolves to <sha> (enforce the pin)
#   bash bootstrap.sh v1.0.0 --no-skills     # skills come from the Claude Code plugin: hooks + config only
#   bash bootstrap.sh --check                # IS THERE AN UPDATE? (no clone, read-only)
#   bash bootstrap.sh --check --channel=rc   # ...including release candidates (opt-in)
#     exit: 0 = up to date, 1 = update available, 2 = cannot tell (repo unreachable, no tags)
#
# Override (env): KIT_REPO, KIT_REF, DEST_REL, KIT_EXPECT_SHA, KIT_CHANNEL (stable|rc).
set -euo pipefail

# --- configurable ---
KIT_REPO="${KIT_REPO:-https://github.com/boraeresici/security-audit-kit.git}"
DEST_REL="${DEST_REL:-tools/security-audit-kit}"

# --- arg parse: first positional = ref (tag/SHA); --scan first scan; --check check;
#     --expect=<sha> enforce the pin; --allow-ref-change permit a moved ref ---
RUN_SCAN=0
DO_CHECK=0
ALLOW_REF_CHANGE=0
EXPECT_SHA=""
REF_ARG=""
INSTALL_ARGS=()   # passed through to install.sh
CHANNEL="${KIT_CHANNEL:-stable}"
for a in "$@"; do
  case "$a" in
    --scan) RUN_SCAN=1 ;;
    --check|check) DO_CHECK=1 ;;
    --allow-ref-change) ALLOW_REF_CHANGE=1 ;;
    --expect=*) EXPECT_SHA="${a#--expect=}" ;;
    --channel=*) CHANNEL="${a#--channel=}" ;;
    --no-skills|--with-skills|--skills-only|--with-agent-hook|--with-edit-hook|--shared-agent-hooks|--no-agent-hooks|--local|--shared) INSTALL_ARGS+=("$a") ;;
    -*) echo "unknown flag: $a (--scan | --check [--channel=stable|rc] | --expect=<sha> | --allow-ref-change | install: --no-skills --with-skills --skills-only --with-agent-hook --with-edit-hook --shared-agent-hooks --no-agent-hooks --local --shared)"; exit 2 ;;
    *) REF_ARG="$a" ;;
  esac
done
KIT_REF="${KIT_REF:-${REF_ARG:-}}"
EXPECT_SHA="${EXPECT_SHA:-${KIT_EXPECT_SHA:-}}"

ok(){ printf '  \033[32mok\033[0m  %s\n' "$1"; }
warn(){ printf '  \033[33m!!\033[0m  %s\n' "$1"; }
die(){ printf '\033[31mERROR:\033[0m %s\n' "$1"; exit 1; }
have(){ command -v "$1" >/dev/null 2>&1; }

have git || die "git is missing."
have rsync || true   # if rsync is absent we fall back to cp

# Target = the ROOT of the git repo you are inside (the kit is vendored there).
ROOT="$(git rev-parse --show-toplevel 2>/dev/null)" || die "not a git repo. Run inside the target project (run 'git init' first)."
cd "$ROOT"

# --- upgrade notes (F25): what changes for a consumer between the pinned version and a target ---
semver_base(){ printf '%s' "${1#v}" | grep -oE '^[0-9]+\.[0-9]+\.[0-9]+' || true; }
ver_lt(){ [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1)" = "$1" ]; }
# Release order for tags: an RC comes BEFORE its final (sort -V alone puts v1.2.0-rc.1 after v1.2.0)
# and rc.10 after rc.2. Key: X.Y.Z.1 for a final, X.Y.Z.0.N for a pre-release N.
release_key(){
  local t="${1#v}" b n
  b="$(semver_base "$t")"; [ -n "$b" ] || return 0
  if [ "$t" = "$b" ]; then printf '%s.1\n' "$b"
  else n="$(printf '%s' "${t#"$b"}" | grep -oE '[0-9]+' | head -1 || true)"; printf '%s.0.%s\n' "$b" "${n:-0}"; fi
}
newest_tag(){   # tags on stdin -> the newest in release order
  local t k
  while IFS= read -r t; do k="$(release_key "$t")"; [ -n "$k" ] && printf '%s %s\n' "$k" "$t"; done \
    | sort -V -k1,1 | tail -1 | awk '{print $2}'
}
# <changelog> <pinned ref> <target tag> -> the "### Upgrade notes" of every version after the pin, up
# to and including the target, newest first. An RC pin (v1.2.0-rc.1) also gets 1.2.0's notes: the
# final may say more than the RC did.
upgrade_notes(){
  local cl="$1" from to pre="" v line last=""
  from="$(semver_base "$2")"; to="$(semver_base "$3")"
  case "$2" in *-*) pre=1 ;; esac
  awk '/^## \[[0-9]+\.[0-9]+\.[0-9]+\]/{v=$2; gsub(/[][]/,"",v); n=0; next}
       /^## /{v=""; next}
       /^### /{n=($0=="### Upgrade notes"); next}
       v!="" && n && NF {print v "\t" $0}' "$cl" |
  while IFS="$(printf '\t')" read -r v line; do
    ver_lt "$to" "$v" && continue
    if [ "$v" = "$from" ]; then [ -n "$pre" ] || continue
    elif ver_lt "$v" "$from"; then continue; fi
    [ "$v" = "$last" ] || { printf '  [%s]\n' "$v"; last="$v"; }
    printf '    %s\n' "$line"
  done
}

# --- --check: read-only update check (no clone of the kit; ls-remote + the target's CHANGELOG) ---
# The vendored copy is a static copy git cannot see; this mode tells you "did an
# update land": compares the local .kit-version against the newest remote semver tag, and prints
# what the versions in between ask a consumer to do.
if [ "$DO_CHECK" = "1" ]; then
  # Exit 2 = "cannot tell": it must never read as 1 ("update available") in automation.
  case "$CHANNEL" in stable|rc) ;; *) echo "ERROR: unknown channel '$CHANNEL' (stable | rc)"; exit 2 ;; esac
  cur="(no vendor)"; [ -f "$ROOT/$DEST_REL/.kit-version" ] && cur="$(awk '{print $1}' "$ROOT/$DEST_REL/.kit-version")"
  if ! refs="$(git ls-remote --tags --refs "$KIT_REPO" 2>/dev/null)"; then
    echo "ERROR: cannot reach $KIT_REPO -> update status unknown"; exit 2
  fi
  tags="$(awk -F/ '{print $NF}' <<<"$refs" | grep -E '^v?[0-9]+' || true)"
  # Channels (F08): stable (default) offers final releases only; rc, chosen explicitly, also offers
  # release candidates. Ordering is release order (release_key), not sort -V: that put a final's own
  # older RC above it, and an RC pin newer than the latest final was told to "update" — down.
  # `|| true`: under pipefail an empty tag list (grep -v matches nothing) silently ended the script.
  final="$(grep -v -- '-' <<<"$tags" | newest_tag || true)"
  newest="$(newest_tag <<<"$tags" || true)"
  [ -n "$newest" ] || { echo "ERROR: no release tags in $KIT_REPO -> update status unknown"; exit 2; }
  if [ "$CHANNEL" = "rc" ]; then latest="$newest"; else latest="${final:-$newest}"; fi
  echo "vendored version : $cur"
  echo "latest tag       : ${final:-(no final release yet)}"
  [ "$CHANNEL" = "rc" ] && [ "$newest" != "$final" ] && echo "newest pre-release: $newest (channel: rc)"
  # On stable, a newer RC is worth knowing about — never offered, just named with the opt-in.
  if [ "$CHANNEL" = "stable" ] && [ "$newest" != "$final" ] && [ "$newest" != "$cur" ]; then
    nk="$(release_key "$newest")"; ck0="$(release_key "$cur")"
    if [ -z "$ck0" ] || [ "$(printf '%s\n%s\n' "$ck0" "$nk" | sort -V | tail -1)" = "$nk" ]; then
      echo "  (a newer pre-release exists: $newest — offered only with --check --channel=rc)"
    fi
  fi
  if [ "$cur" = "$latest" ]; then
    ok "up to date."; exit 0
  fi
  ck="$(release_key "$cur")"
  if [ -n "$ck" ] && [ "$(printf '%s\n%s\n' "$ck" "$(release_key "$latest")" | sort -V | tail -1)" = "$ck" ]; then
    ok "ahead of the latest release ($latest) — nothing newer to move to."; exit 0
  fi
  warn "UPDATE AVAILABLE -> bash $DEST_REL/bootstrap.sh $latest"
  # One commit of the target tag, into a throwaway bare repo — enough to read its CHANGELOG.
  if [ -z "$(semver_base "$cur")" ]; then
    warn "the current pin is not a release version -> read CHANGELOG.md up to $latest before updating"
  else
    nt="$(mktemp -d)"
    if git -C "$nt" init -q --bare 2>/dev/null \
       && git -C "$nt" fetch -q --depth 1 "$KIT_REPO" "refs/tags/$latest:refs/tags/$latest" 2>/dev/null \
       && git -C "$nt" show "$latest:CHANGELOG.md" > "$nt/CHANGELOG.md" 2>/dev/null; then
      notes="$(upgrade_notes "$nt/CHANGELOG.md" "$cur" "$latest")"
      if [ -n "$notes" ]; then
        echo "upgrade notes $cur -> $latest (do these when you update):"
        printf '%s\n' "$notes"
      else
        ok "no upgrade notes between $cur and $latest"
      fi
    else
      warn "could not read $latest's CHANGELOG -> read its Upgrade notes before updating"
    fi
    # The exact, pinned command (R19c): the commit the tag resolves to, from the fetch above, so the
    # update refuses a tag that moved in between. Printed, never run.
    tsha="$(git -C "$nt" rev-parse -q --verify "refs/tags/$latest^{commit}" 2>/dev/null || true)"
    rm -rf "$nt"
    if [ -n "$tsha" ]; then
      echo "to update, after reading the notes above:"
      echo "  bash $DEST_REL/bootstrap.sh $latest --expect=$tsha"
      echo "  git diff --stat -- $DEST_REL      # review, then commit the change"
      echo "  teammates, after they pull: bash $DEST_REL/install.sh"
    fi
  fi
  exit 1   # usable in automation: 0=up to date, 1=update available
fi

# Pinning is not mandatory but strongly recommended; warn on a moving ref.
if [ -z "$KIT_REF" ]; then
  KIT_REF="main"
  warn "no ref given -> using 'main'. PINNING RECOMMENDED: bash bootstrap.sh <tag>"
elif printf '%s' "$KIT_REF" | grep -qiE '^(main|master|head)$'; then
  warn "moving ref ('$KIT_REF') -> drift risk. Pin a tag/SHA in production."
fi

echo "== fetching kit: $KIT_REPO @ $KIT_REF =="
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
# --branch works for both tag AND branch; for a SHA it falls back to clone then checkout.
if ! git clone --depth 1 --branch "$KIT_REF" "$KIT_REPO" "$TMP" 2>/dev/null; then
  git clone "$KIT_REPO" "$TMP" >/dev/null 2>&1 || die "clone failed: $KIT_REPO"
  git -C "$TMP" checkout --quiet "$KIT_REF" || die "ref not found: $KIT_REF"
fi
SHA="$(git -C "$TMP" rev-parse HEAD)"
ok "fetched @ $KIT_REF ($SHA)"

# --- SHA verification (Layer 0 hardening): ENFORCE the pin, don't just record it. ---
# Runs BEFORE the vendor step (the rsync --delete below would remove the old .kit-version).
# (a) --expect / KIT_EXPECT_SHA: refuse if the resolved SHA isn't the one you reviewed.
# Exact match only (NEW-2): a prefix test let `--expect=a` accept one commit in sixteen.
if [ -n "$EXPECT_SHA" ]; then
  case "$EXPECT_SHA" in
    *[!0-9a-fA-F]*|"") die "--expect=$EXPECT_SHA is not a commit id (hex)" ;;
  esac
  [ "${#EXPECT_SHA}" -eq "${#SHA}" ] \
    || die "--expect needs the full commit id (${#SHA} hex characters), not a prefix: '$KIT_REF' resolved to $SHA"
  if [ "$(printf '%s' "$EXPECT_SHA" | tr 'A-F' 'a-f')" = "$SHA" ]; then ok "SHA matches --expect ($SHA)"
  else die "SHA mismatch: '$KIT_REF' resolved to $SHA but --expect was $EXPECT_SHA. Refusing (possible tag repoint / wrong ref)."; fi
fi
# (b) Tag-repoint guard: re-vendoring the SAME ref already pinned, but it now resolves to a
#     DIFFERENT commit -> the tag/branch MOVED. Refuse unless explicitly allowed.
if [ -f "$ROOT/$DEST_REL/.kit-version" ]; then
  prev_ref="$(awk '{print $1}' "$ROOT/$DEST_REL/.kit-version")"
  prev_sha="$(awk '{print $2}' "$ROOT/$DEST_REL/.kit-version")"
  if [ "$prev_ref" = "$KIT_REF" ] && [ -n "$prev_sha" ] && [ "$prev_sha" != "$SHA" ]; then
    [ "$ALLOW_REF_CHANGE" = "1" ] \
      && warn "ref '$KIT_REF' moved ${prev_sha:0:12} -> ${SHA:0:12} (allowed via --allow-ref-change)" \
      || die "ref '$KIT_REF' now resolves to ${SHA:0:12} but the pinned .kit-version has ${prev_sha:0:12} — the tag/branch MOVED (possible repoint). Review it, then re-run with --expect=$SHA or --allow-ref-change."
  fi
fi

# Vendor: copy the clone contents into DEST (excluding .git). Idempotent: overwrites.
rm -rf "$TMP/.git"
# Lean copy (R21a): the kit's own lib/vendor-exclude names what a consumer never runs (tests, the
# landing page, maintainer scripts…). Those paths are left out, and removed from an earlier full copy,
# so they never land in the consumer's history; scan.sh verify accepts them as absent. A tag from
# before 1.26 has no list and is vendored whole, as before. Entries are plain relative paths.
EXCL_LIST="$TMP/lib/vendor-exclude"
# The destination must be a plain directory of this repo. A branch that makes it (or a directory in it)
# a link would turn the removals and the rsync --delete below into writes elsewhere (Mythos review).
dest_link=""
[ -L "$ROOT/${DEST_REL%%/*}" ] && dest_link="${DEST_REL%%/*}"
[ -L "$ROOT/$DEST_REL" ] && dest_link="$DEST_REL"
[ -z "$dest_link" ] && [ -d "$ROOT/$DEST_REL" ] \
  && dest_link="$(cd "$ROOT/$DEST_REL" && find . -type l -print 2>/dev/null | head -1)"
[ -n "$dest_link" ] && die "refusing to vendor: $dest_link under $DEST_REL is a symbolic link (the kit has none). Remove it and re-run."
mkdir -p "$ROOT/$DEST_REL"
if [ -f "$EXCL_LIST" ]; then
  n_excl=0
  while IFS= read -r e; do
    e="${e%%[[:space:]]}"
    case "$e" in ""|\#*) continue ;; /*|*..*) die "lib/vendor-exclude: refusing the entry '$e' (absolute or with '..')" ;; esac
    e="${e%/}"
    rm -rf "${TMP:?}/$e" "${ROOT:?}/$DEST_REL/$e"
    n_excl=$((n_excl + 1))
  done < "$EXCL_LIST"
  ok "lean copy: $n_excl development path(s) left out (lib/vendor-exclude)"
fi
if have rsync; then
  rsync -a --delete --exclude '.security-audit.conf' "$TMP"/ "$ROOT/$DEST_REL"/
else
  cp -R "$TMP"/. "$ROOT/$DEST_REL"/
fi
ok "vendored: $DEST_REL/ (pin $KIT_REF @ ${SHA:0:12})"

# Evidence trail: which version was vendored (can be committed). The 3rd field binds the pin to
# the CONTENT: sha256 of the vendored CHECKSUMS manifest. Without it, `.kit-version` (untracked in
# most consumers) can outlive a checkout that reverted the vendored files to an older release and
# claim a version that isn't on disk — `scan.sh verify` recomputes this and refuses.
CK_DIGEST=""
CK_FILE="$ROOT/$DEST_REL/CHECKSUMS"
if [ -f "$CK_FILE" ]; then
  if have shasum; then CK_DIGEST="$(shasum -a 256 "$CK_FILE" | awk '{print $1}')"
  elif have sha256sum; then CK_DIGEST="$(sha256sum "$CK_FILE" | awk '{print $1}')"
  elif have openssl; then CK_DIGEST="$(openssl dgst -sha256 "$CK_FILE" | awk '{print $NF}')"
  fi
fi
printf '%s %s%s\n' "$KIT_REF" "$SHA" "${CK_DIGEST:+ $CK_DIGEST}" > "$ROOT/$DEST_REL/.kit-version"
ok ".kit-version written (commit it -> team-shared pinned version)"
if [ -z "$CK_DIGEST" ]; then
  warn "no sha256 tool -> pin written without a content digest (verify falls back to the CHANGELOG label check)"
fi

echo "== delegating to install.sh =="
bash "$ROOT/$DEST_REL/install.sh" "${INSTALL_ARGS[@]+"${INSTALL_ARGS[@]}"}"

if [ "$RUN_SCAN" = "1" ]; then
  echo "== first scan (--scan) =="
  bash "$ROOT/$DEST_REL/scan.sh" all || true   # findings may surface; triage with /sec-triage
fi

cat <<EOF

== bootstrap complete ==
  vendor       : $DEST_REL/  (pin: $KIT_REF @ ${SHA:0:12})
  update?      : bash $DEST_REL/bootstrap.sh --check       (compare against latest remote tag)
  update       : bash $DEST_REL/bootstrap.sh <new-tag>     (idempotent, overwrites)
  ad-hoc scan  : bash $DEST_REL/scan.sh all
  triage       : /sec-triage in Claude
EOF
