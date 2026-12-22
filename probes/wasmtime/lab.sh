#!/usr/bin/env bash
# lab.sh: what a wasmtime library or setting costs wap, measured in folders of its own, never in the shared store.
#   lab.sh make <name> <library folder>     a lab: a clone of this commit's native wap, its compiler and seed folder,
#                                           with that folder's libwarp_wasmtime
#   lab.sh finals <name> <from>             the lab <from> with its compiler module's leaf types final (finals.py)
#   lab.sh compiler <name> <from> <folder>  the lab <from> with the seed folder and source of another compiler, a store folder's
#   lab.sh measure <name> <settings> [<what>…]   PROTO=<settings> (- for none; warp's tag archive/wasmtime-prototypes, lib.rs) on
#                                           build, hello, records, self or a program's path; a line each in results.tsv
# The columns: lab, settings, what, 10^9 instructions, 10^9 cycles, user seconds, peak footprint MB, output's hash
# Run measure inside scripts/job-slot.sh. `self` compiles the source of the lab's compiler, else the first lab's (data/lab/source).
set -euo pipefail
tree=$(cd -P "$(dirname "$0")/../.." && pwd -P)
lab=$tree/data/lab
results=$lab/results.tsv
HEAP=(--heap-mb 4096)
source "$tree/scripts/lib/wap-beside.sh"
base=$(wap_builds_found "$tree")/wap1-$(cat "$lab/compiler-key" 2>/dev/null || wap_compiler_key "$tree" "$(wap_seed_found)")
cloned() { cp -c -R "$1" "$2"; }
source_of() { ls "$lab/$1/source/compiler.wap" 2>/dev/null || echo "$lab/source/compiler.wap"; }

make_lab() {
	mkdir -p "$lab"
	[ -f "$lab/compiler-key" ] || echo "${base##*/wap1-}" >"$lab/compiler-key"
	[ -d "$lab/source" ] || cloned "$base" "$lab/source"
	rm -rf "${lab:?}/$1.new" && mkdir -p "$lab/$1.new" && cloned "$base/bin" "$lab/$1.new/bin"
	rm -f "$lab/$1.new"/bin/lib/*.dylib "$lab/$1.new"/bin/lib/*.a "$lab/$1.new"/bin/wap-seed/*.cwasm
	cp "$2/libwarp_wasmtime.dylib" "$lab/$1.new/bin/lib/"
	mv "$lab/$1.new" "$lab/$1"
	echo "lab $1: $(shasum "$lab/$1/bin/lib/libwarp_wasmtime.dylib" | cut -c1-10)"
}
final_lab() {
	rm -rf "${lab:?}/$1" && cloned "$lab/$2" "$lab/$1" && rm -f "$lab/$1"/bin/wap-seed/wap-*.cwasm "$lab/$1"/bin/wap-seed/wap.wasm
	python3 "$tree/probes/wasmtime/finals.py" "$lab/$2/bin/wap-seed/wap.wasm" "$lab/$1/bin/wap-seed/wap.wasm"
}
compiler_lab() {
	rm -rf "${lab:?}/$1" && cloned "$lab/$2" "$lab/$1" && rm -rf "$lab/$1/bin/wap-seed" && cp -RL "$3/wap-seed" "$lab/$1/bin/wap-seed"
	rm -f "$lab/$1"/bin/wap-seed/*.cwasm
	rm -rf "$lab/$1/source" && cloned "$3" "$lab/$1/source"
}
# timed <what> <output file or -> <command…>: the command's costs as a line of results.tsv
timed() {
	local what=$1 output=$2 stats=$lab/$name/stats.txt hash=-
	shift 2
	PROTO=$settings /usr/bin/time -l -o "$stats" "$@" >"$lab/$name/said.txt" 2>&1 || { echo "$name [$settings] $what FAILED"; tail -5 "$lab/$name/said.txt"; return 1; }
	[ "$output" = - ] && output=$lab/$name/said.txt
	hash=$(shasum "$output" | cut -c1-8)
	awk -v lab="$name" -v settings="${settings:--}" -v what="$what" -v hash="$hash" '
		/instructions retired/ { instructions = $1 / 1e9 } /cycles elapsed/ { cycles = $1 / 1e9 }
		/ user/ { user = $3 } /peak memory footprint/ { peak = $1 / 1048576 }
		END { printf "%s\t%s\t%s\t%.3f\t%.3f\t%s\t%.0f\t%s\n", lab, settings, what, instructions, cycles, user, peak, hash }' "$stats" | tee -a "$results"
}
# the compiler's machine code, and the programs', of other settings away: the next run builds it, `build` measured
code_cleared() { rm -f "$lab/$name"/bin/wap-seed/*.cwasm "$lab/$name"/bin/wap-seed/types-*.wasm; }
measure() {
	name=$1 settings=${2#-}
	shift 2
	local wap=$lab/$name/bin/wap seed=$lab/$name/bin/wap-seed work=$lab/$name/work what
	mkdir -p "$work"
	echo 'print "hello"' >"$work/hello.wap"
	for what in "$@"; do case $what in
		build) code_cleared; timed build - "$wap" "$seed/wap.wasm" "$work/hello.wap" "$work/hello.wasm"
			echo "$name	${settings:--}	code MB	$(cat "$seed"/wap-*.cwasm | wc -c | awk '{printf "%.2f", $1/1048576}')" | tee -a "$results" ;;
		# a run of a source the cache has not seen, compiled and run, the compiler's code loaded: the second of two, as the
		# first may build the types module's code
		hello) for n in 1 2; do echo "print \"hello $n $$\"" >"$work/hello.wap"; [ $n = 2 ] || PROTO=$settings "$wap" "$work/hello.wap" >/dev/null; done
			timed hello - "$wap" "$work/hello.wap" ;;
		records) timed records "$work/out.wasm" "$wap" "${HEAP[@]}" "$seed/wap.wasm" "$tree/test/test_records.wap" "$work/out.wasm" ;;
		self) timed self "$work/self.wasm" "$wap" "${HEAP[@]}" "$seed/wap.wasm" "$(source_of "$name")" "$work/self.wasm" ;;
		# a program's run alone: its machine code kept from the first run
		*) PROTO=$settings "$wap" --no-window "$what" >/dev/null 2>&1 || true
			timed "$(basename "$what")" - "$wap" --no-window "$what" ;;
	esac; done
}
case ${1-} in
	make) make_lab "$2" "$3" ;;
	finals) final_lab "$2" "$3" ;;
	compiler) compiler_lab "$2" "$3" "$4" ;;
	measure) shift; measure "$@" ;;
	*) awk 'NR > 1 { if (!/^#/) exit; sub(/^# ?/, ""); print }' "$0"; exit 2 ;;
esac
