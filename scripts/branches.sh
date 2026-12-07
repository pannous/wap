#!/usr/bin/env bash
# scripts/branches.sh [--remove]: the fleet's branches against origin/main, as the supervisor's integration round reads
# them. A worktree whose branch holds nothing main lacks (merged, or every commit on main under another hash) is landed:
# listed, and with --remove its worktree and its branch, local and remote, go, when the tree is clean and untouched for
# a while; a fresh branch with no commit of its own is left alone. A branch older than STALE_HOURS that still holds
# commits main lacks is stale: listed with its count and age, for its owner to land, card or delete. Nothing holding work main lacks is ever removed.
set -uo pipefail
STALE_HOURS=24
# a tree changed this recently is someone's work in progress, never removed
UNTOUCHED_MINUTES=120
MAIN=origin/main
# trees that are never removed: the shared checkout and cowtree's donor
KEPT_TREES=("$(git rev-parse --show-toplevel)" /Volumes/Worktrees/wap)
remove=
[ "${1:-}" = --remove ] && remove=1
[ $# -le 1 ] && { [ $# = 0 ] || [ -n "$remove" ]; } || { echo "usage: scripts/branches.sh [--remove]" >&2; exit 2; }

git fetch -q origin --prune
now=$(date +%s)

# how many of a branch's commits main lacks, counted by patch, so a commit landed under another hash counts as landed
unlanded() { git cherry "$MAIN" "$1" 2>/dev/null | grep -c '^+'; }
kept() { local tree; for tree in "${KEPT_TREES[@]}"; do [ "$1" = "$tree" ] && return 0; done; return 1; }
# a branch made from main with no commit of its own yet: a worker's fresh start, never landed work
FIRST_PARENTS_READ=3000
fresh() { [ "$(git rev-list --first-parent --max-count=$FIRST_PARENTS_READ "$MAIN" | grep -cx "$(git rev-parse "$1")")" != 0 ]; }
untouched() { [ -z "$(git -C "$1" status --short -uall)" ] && [ -z "$(find "$1" -type f -mmin -$UNTOUCHED_MINUTES -not -path '*/.git*' -not -path '*/data/*' -print -quit 2>/dev/null)" ]; }

echo "landed (nothing main lacks):"
git worktree list --porcelain | awk '/^worktree /{tree=$2} /^branch /{sub("refs/heads/", "", $2); print tree, $2}' |
while read -r tree branch; do
	kept "$tree" && continue
	[ "$(unlanded "$branch")" = 0 ] && ! fresh "$branch" || continue
	if [ -z "$remove" ]; then echo "  $branch  $tree"
	elif untouched "$tree"; then
		git worktree remove "$tree" && git branch -D "$branch" >/dev/null && echo "  removed $branch  $tree"
		git ls-remote --exit-code --heads origin "$branch" >/dev/null && git push -q origin --delete "$branch"
	else echo "  kept $branch  $tree: changed in the last $UNTOUCHED_MINUTES min or not clean"; fi
done

# a local branch no worktree holds, whose commits are all on main: nobody's work any more
held=$(git worktree list --porcelain | awk '/^branch /{sub("refs/heads/", "", $2); print $2}')
git for-each-ref --format='%(refname:short)' refs/heads | while read -r branch; do
	[ "$branch" = main ] || grep -qx "$branch" <<<"$held" && continue
	[ "$(unlanded "$branch")" = 0 ] && ! fresh "$branch" || continue
	if [ -n "$remove" ]; then git branch -D "$branch" >/dev/null && echo "  removed $branch (no worktree)"; else echo "  $branch (no worktree)"; fi
done

echo "stale (older than $STALE_HOURS h, holding commits main lacks):"
git for-each-ref --format='%(refname:short) %(committerdate:unix)' refs/heads refs/remotes/origin |
while read -r ref stamp; do
	case $ref in origin|origin/HEAD|"$MAIN"|origin/cloud-*|origin/land-cloud-*|origin/suite-running|main) continue ;; esac
	hours=$(( (now - stamp) / 3600 ))
	[ $hours -ge $STALE_HOURS ] || continue
	count=$(unlanded "$ref")
	[ "$count" -gt 0 ] && echo "  $ref  +$count  ${hours} h"
done
