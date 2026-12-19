#!/usr/bin/env bash
# A landing branch is origin/land-cloud-<name>, and <name> may hold a slash (notes/cloud/landing-suite.md THE BRANCH).
tree=$(cd "$(dirname "$0")/../.." && pwd -P)
source "$tree/test/native/checks.sh"
notes="$tree/notes/cloud/landing-suite.md"
walk="git for-each-ref --sort=-committerdate --format='%(refname:short)' refs/remotes/origin | grep '^origin/land-cloud-'"
check "the landing walk keeps a land-cloud name that holds a slash" "$(grep -c -F "$walk" "$notes")" 1

scratch=$(mktemp -d "${TMPDIR:-/tmp}/land-cloud.XXXXXX")
trap 'rm -rf "$scratch"' EXIT
git -C "$scratch" init -q
git -C "$scratch" checkout -q -b main
echo a >"$scratch/f"
git -C "$scratch" add f
GIT_AUTHOR_DATE=2020-01-01T00:00:00 GIT_COMMITTER_DATE=2020-01-01T00:00:00 \
	git -C "$scratch" -c user.email=t@example.com -c user.name=t commit -qm base
git -C "$scratch" branch land-cloud-plain
echo b >>"$scratch/f"
git -C "$scratch" add f
GIT_AUTHOR_DATE=2020-01-02T00:00:00 GIT_COMMITTER_DATE=2020-01-02T00:00:00 \
	git -C "$scratch" -c user.email=t@example.com -c user.name=t commit -qm newer
git -C "$scratch" branch land-cloud-codex/proof-negated-of
echo c >>"$scratch/f"
git -C "$scratch" add f
GIT_AUTHOR_DATE=2020-01-03T00:00:00 GIT_COMMITTER_DATE=2020-01-03T00:00:00 \
	git -C "$scratch" -c user.email=t@example.com -c user.name=t commit -qm deepest
git -C "$scratch" branch land-cloud-a/b/c
git -C "$scratch" update-ref refs/remotes/origin/land-cloud-plain land-cloud-plain
git -C "$scratch" update-ref refs/remotes/origin/land-cloud-codex/proof-negated-of land-cloud-codex/proof-negated-of
git -C "$scratch" update-ref refs/remotes/origin/land-cloud-a/b/c land-cloud-a/b/c
got=$(git -C "$scratch" for-each-ref --sort=-committerdate --format='%(refname:short)' refs/remotes/origin | grep '^origin/land-cloud-')
check "a slashed land-cloud name is listed with the plain one, newest first" "$got" "origin/land-cloud-a/b/c
origin/land-cloud-codex/proof-negated-of
origin/land-cloud-plain"
exit $((failures > 0))
