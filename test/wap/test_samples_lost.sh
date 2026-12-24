#!/bin/bash
# the samples main's compiler compiles and this branch's does not: one ✗ line each (only on a land-cloud branch)
here=$(cd "$(dirname "$0")/../.." && pwd); out="$here/data/samples_lost"; mkdir -p "$out"
store_of() { (cd "$1" && bash -c 'source test/wap/compile.sh >/dev/null 2>&1; dirname "$(dirname "$wap")"'); }
git -C "$here" fetch -q origin main
[ -e "$out/main/wap" ] || git -C "$here" worktree add -q --detach "$out/main" FETCH_HEAD
[ -d "$out/samples" ] || git clone -q --depth 1 https://github.com/pannous/samples "$out/samples"
new=$(store_of "$here"); old=$(store_of "$out/main")
[ -x "$new/bin/wap" ] && [ -x "$old/bin/wap" ] || { echo "✗ both compilers build: new $new, old $old"; exit 1; }
compiles() { (cd "$(dirname "$2")" && timeout 240 "$1/bin/wap" "$1/wap1.wasm" "$(basename "$2")" "$3" 2>&1); }
one() { local wasm said; wasm=$(mktemp); said=$(compiles "$2" "$1" "$wasm") && { echo "kept $1"; return; }
	if compiles "$3" "$1" "$wasm" >/dev/null; then echo "✗ sample $1: $(echo "$said" | grep -v '^hint' | tail -1 | cut -c1-220)"; else echo "red on both $1"; fi; }
export -f compiles one
find "$out/samples" -name '*.wap' | sort | xargs -P 2 -I{} bash -c 'one "$@"' _ {} "$new" "$old" >"$out/said.txt"
grep '^✗' "$out/said.txt"
echo "✓ $(grep -c '^kept' "$out/said.txt") samples compile, $(grep -c '^red' "$out/said.txt") red with both, $(grep -c '^✗' "$out/said.txt") lost"
