#!/usr/bin/env bash
#
# Sync shared tooling from a local checkout of the upstream tronbyt-apps repo.
#
# Usage: scripts/sync-upstream.sh [UPSTREAM_DIR]
#   UPSTREAM_DIR  Path to the tronbyt-apps checkout (default: ~/git/tronbyt-apps).
#                 Pull it first; this script reads whatever is checked out.
#
# Files in COPY are taken verbatim. Files in ADAPTED were trimmed for this repo,
# so they are never overwritten: instead, the upstream changes to them since the
# last sync are printed for you to port by hand. The upstream commit of each
# sync is recorded in .upstream-sync.
#
# Exits non-zero if UPSTREAM_DIR is not a git checkout or a COPY file is missing.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM="${1:-$HOME/git/tronbyt-apps}"
STATE_FILE="${REPO_ROOT}/.upstream-sync"

COPY=(
  .editorconfig
  .gitattributes
  AGENTS.md
  CLAUDE.md
  PIXLET_VERSION
  categories.yaml
  .github/scripts/check-categories.py
  .github/scripts/setup.sh
)

# Upstream path -> what it maps to here.
ADAPTED=(
  .github/scripts/check-apps.sh             # local: same file, minus upstream's per-app exceptions
  .github/workflows/pull-request.yml        # local: .github/workflows/check.yml
  .github/workflows/main.yml                # local: .github/workflows/check.yml
  .github/dependabot.yml                    # local: github-actions entry only
  .gitignore                                # local: trimmed
)

if ! git -C "$UPSTREAM" rev-parse --git-dir >/dev/null 2>&1; then
  echo "ERROR: ${UPSTREAM} is not a git checkout" >&2
  exit 1
fi

new_sha="$(git -C "$UPSTREAM" rev-parse HEAD)"
old_sha="$(cat "$STATE_FILE" 2>/dev/null || true)"

echo "Syncing from ${UPSTREAM} @ ${new_sha:0:12}"
for f in "${COPY[@]}"; do
  if [[ ! -f "${UPSTREAM}/${f}" ]]; then
    echo "ERROR: upstream file missing: ${f} (renamed or removed upstream?)" >&2
    exit 1
  fi
  mkdir -p "$(dirname "${REPO_ROOT}/${f}")"
  cp -p "${UPSTREAM}/${f}" "${REPO_ROOT}/${f}"
done

echo
if [[ -z "$old_sha" ]]; then
  echo "No previous sync recorded; skipping the adapted-file report."
elif ! git -C "$UPSTREAM" cat-file -e "${old_sha}^{commit}" 2>/dev/null; then
  echo "Previous sync commit ${old_sha:0:12} not found upstream; compare adapted files by hand:"
  printf '  %s\n' "${ADAPTED[@]}"
elif [[ "$old_sha" == "$new_sha" ]]; then
  echo "Upstream unchanged since last sync."
else
  changes="$(git -C "$UPSTREAM" diff "$old_sha" "$new_sha" -- "${ADAPTED[@]}")"
  if [[ -n "$changes" ]]; then
    echo "Upstream changed adapted files since ${old_sha:0:12}; port what applies:"
    echo "$changes"
  else
    echo "No upstream changes to adapted files since ${old_sha:0:12}."
  fi
fi

echo "$new_sha" > "$STATE_FILE"

echo
echo "Local changes from this sync:"
git -C "$REPO_ROOT" status --short -- "${COPY[@]}" .upstream-sync
