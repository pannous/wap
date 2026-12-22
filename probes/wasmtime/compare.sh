#!/usr/bin/env bash
# compare.sh <lab> <other lab>: what test programs print on both labs' native waps (lab.sh), a deep recursion's end, and
# the smallest --heap-mb a compile of test_records and of wap itself runs in. Run it inside scripts/job-slot.sh
set -uo pipefail
tree=$(cd -P "$(dirname "$0")/../.." && pwd -P)
STEP_MB=16
PROGRAMS=(test_records test_lists test_maps test_text test_strings test_enums test_classes test_match test_iteration test_errors test_numbers test_json test_sort)
work=$tree/data/lab/compare; mkdir -p "$work"
wap_of() { echo "$tree/data/lab/$1/bin/wap"; }
echo 'deep(n: int): int := if n == 0 then 0 else 1 + deep(n - 1)
print deep(1000000000)' >"$work/deep.wap"
for lab; do
	for program in "${PROGRAMS[@]}"; do [ -f "$tree/test/$program.wap" ] && "$(wap_of "$lab")" --no-window --mute --seconds 300 "$tree/test/$program.wap" >"$work/$program.$lab.txt" 2>&1; done
	echo "$lab deep recursion: $("$(wap_of "$lab")" "$work/deep.wap" 2>&1 | grep -o 'call stack exhausted')"
done
for program in "${PROGRAMS[@]}"; do
	[ -f "$work/$program.$1.txt" ] || continue
	cmp -s "$work/$program.$1.txt" "$work/$program.$2.txt" && same=same || same=DIFFERENT
	echo "$program: $same, $(grep -c '✓' "$work/$program.$2.txt") ✓ $(grep -c '✗' "$work/$program.$2.txt") ✗"
done
compiles() { "$(wap_of "$1")" --heap-mb "$2" "$tree/data/lab/$1/bin/wap-seed/wap.wasm" "$3" "$work/out.wasm" >/dev/null 2>&1; }
# smallest <lab> <source> <a heap too small> <one that is enough>
smallest() {
	local low=$3 high=$4 middle
	compiles "$1" "$high" "$2" || { echo "more than $high"; return; }
	while ((high - low > STEP_MB)); do middle=$(((low + high) / 2)); if compiles "$1" "$middle" "$2"; then high=$middle; else low=$middle; fi; done
	echo "$high"
}
for lab; do echo "$lab smallest heap: test_records $(smallest "$lab" "$tree/test/test_records.wap" 16 1024) MB, wap itself $(smallest "$lab" "$tree/data/lab/source/compiler.wap" 512 2048) MB"; done
