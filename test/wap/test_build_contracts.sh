#!/usr/bin/env bash
tree=$(cd "$(dirname "$0")/../.." && pwd -P)
source "$tree/scripts/lib/platform.sh"
source "$tree/test/native/checks.sh"
mkdir -p "$tree/data/build-contracts" || exit 1
scratch=$(mktemp -d "$tree/data/build-contracts/check.XXXXXX") || exit 1
trap 'rm -rf "$scratch"' EXIT

publication() {
	local name=$1 destination=$2 expected=$3 status=0
	mkdir -p "$scratch/$name"
	printf '%s\n' staged >"$scratch/$name/ready"
	placed "$scratch/$name" "$scratch/$destination" ready >"$scratch/$name.log" 2>&1 || status=$?
	check "$name publication status" "$status" "$expected"
	[ "$status" = "$expected" ]
}

publication successful published 0
check 'published build contains its output' "$(cat "$scratch/published/ready")" staged
publication duplicate published 0
check 'competing build stays complete' "$(cat "$scratch/published/ready")" staged
publication missing-parent missing/published 1
check 'failed publication retains its output' "$(cat "$scratch/missing-parent/ready" 2>/dev/null)" staged
mkdir "$scratch/incomplete"
printf '%s\n' unrelated >"$scratch/incomplete/other"
publication invalid-winner incomplete 1
check 'invalid winner retains the staged output' "$(cat "$scratch/invalid-winner/ready" 2>/dev/null)" staged
mkdir "$scratch/unfinished"
status=0
placed "$scratch/unfinished" "$scratch/published" ready >"$scratch/unfinished.log" 2>&1 || status=$?
check 'unfinished build cannot be published' "$status" 1
check 'unfinished build is retained' "$(test -d "$scratch/unfinished" && echo yes)" yes
publication concurrent-one concurrent 0 &
first=$!
publication concurrent-two concurrent 0 &
second=$!
status=0
wait "$first" || status=$?
wait "$second" || status=$?
check 'concurrent publishers succeed' "$status" 0
check 'concurrent publication contains its output' "$(cat "$scratch/concurrent/ready")" staged
exit "$failures"
