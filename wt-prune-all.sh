#!/usr/bin/env bash
# Remove merged Worktrunk worktrees and branches in every repo under a folder.
# wt skips worktrees with uncommitted changes and branches with unmerged work.
#
# Usage: wt-prune-all.sh [--dry-run] [ROOT] [MIN_AGE]
#   ROOT     folder to search, two levels deep (default: ~/github)
#   MIN_AGE  skip worktrees younger than this (default: 3d)
set -euo pipefail

dry_run=()
if [ "${1:-}" = "--dry-run" ]; then
  dry_run=(--dry-run)
  shift
fi
root="${1:-$HOME/github}"
min_age="${2:-3d}"

command -v wt >/dev/null || { echo "wt is not installed" >&2; exit 1; }

# A .git directory marks a main checkout; linked worktrees have a .git file.
find "$root" -mindepth 2 -maxdepth 3 -type d -name .git -prune | sort |
  while read -r gitdir; do
    repo="${gitdir%/.git}"
    [ "$(git -C "$repo" worktree list | wc -l)" -gt 1 ] ||
      [ "$(git -C "$repo" branch | wc -l)" -gt 1 ] || continue
    echo "=== ${repo#"$root"/}"
    wt -C "$repo" step prune --min-age="$min_age" --foreground \
      ${dry_run[@]+"${dry_run[@]}"} </dev/null || true
  done
