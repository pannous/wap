#!/usr/bin/env bash
# The self-build: the compiler wap makes of itself compiles programs, is a fixed point, and is as fast as main.
# Each of wap's own files is checked by that build, which refuses a file using a word of a file it does not use.
# Source: warp-lead's self-build plan, 2026-11-18. Run it with bash test/wap/test_self.sh; its modules run on the native wap on PATH
source "$(dirname "$0")/compile.sh"
root="$(cd -P "$(dirname "$0")/../.." && pwd -P)"
# how many CPU seconds wap1 may take to compile wap's compiler
SELF_COMPILE_SECONDS=120
# the instructions wap1 retires compiling wap's compiler, main's as measured (notes/OLD/speed.md), and how many percent
# more a change may take: lower the ceiling when a landing measures less, raise it only with the change's OK
SELF_COMPILE_INSTRUCTIONS=610000000000
SLOWER_PERCENT=1
# the machine's load from which the count is only printed: a busy machine adds up to 6.5% to it, so the ceiling is
# compared on a quiet machine, at night, and a count read under load gates and blames nothing
BUSY_LOAD=2
# the mark of a line run.sh counts as skipped
SKIPPED="⊘"

# the module wap makes of its own compiler, wap1, compiles programs, and they run; wap1's build of the
# compiler, wap2, is the same bytes, a fixed point; both are built once, their types beside them (compile.sh
# compiler_built)
wap2=$(compiler_built "$stage/self" 2)
wap1=${wap2%2.wasm}1.wasm
# wap1 built, or why not
wap1_built() { [ -f "$wap1" ] || { echo "$wap2"; return 1; }; }
# what a program compiled by wap1 prints, or the error of either
self_built_ran() {
	wap1_built || return
	printf '%s\n' "$2" >"$stage/$1.wap"
	$wap "$wap1" "$stage/$1.wap" "$stage/$1.wasm" 2>&1 && $wap "$stage/$1.wasm" 2>&1
}
check "the compiler wap makes of itself compiles a program that runs" "$(self_built_ran hello 'print "hello from wap"')" "hello from wap"
check "wap built by itself is a fixed point: wap2 is wap1's bytes" "$(wap1_built && { cmp -s "$wap1" "$wap2" && echo same || echo differs; })" "same"
# wap1 compiling wap's compiler, measured by the system's time into the file given, each stage's cost beside it
# (wap/core/stage.wap costed), in a job slot taken with the options given (--alone for a measure the machine's load
# would change)
self_compiled() {
	local measure=$1
	shift
	wap1_built || return
	"$tree/scripts/job-slot.sh" "$@" /usr/bin/time -lp $wap "${WAP_COMPILE_HEAP[@]}" "$wap1" "$source_compiler" "$stage/self/compiled.wasm" --stage-costs >"$stage/self/compiled.txt" 2>"$measure" || { cat "$stage/self/compiled.txt" "$measure"; return 1; }
}
# and compiles wap's compiler in under two minutes, its CPU seconds, on an idle machine,
# so the machine's load leaves the measure alone
timed="$stage/self/timed.txt"
self_compile_time() {
	self_compiled "$timed" --alone || return
	seconds=$(awk '$1 == "user" || $1 == "sys" { cpu += $2 } END { printf "%d", cpu }' "$timed")
	[ $seconds -lt $SELF_COMPILE_SECONDS ] && echo "under two minutes" || echo "$seconds s CPU"
}
check "wap1 compiles wap's compiler in under two minutes" "$(self_compile_time)" "under two minutes"
# the instructions that run retires, at most main's and the slack (a machine whose time counts none says so): measured
# in any job slot, as a measure holds up no other run, and compared only where the machine is quiet (BUSY_LOAD)
measured="$stage/self/measured.txt"
self_compile_instructions() {
	self_compiled "$measured" || return
	retired=$(awk '$2 == "instructions" && $3 == "retired" { print $1 }' "$measured" 2>/dev/null)
	[ -n "$retired" ] || { echo "no instructions counted"; return; }
	# the count beside the check, green or red, so a landing reads its speed off this run
	echo "— wap1 retired $retired instructions compiling wap's compiler" >&2
	# and each stage's share, so a rise names its stage, or the one line saying the host counts none
	grep -E '^[a-z ]+: [0-9]+$|^stage costs:' "$measured" | sed 's/^/— /' >&2
	load=$(uptime | sed 's/.*load averages*: *//; s/[.,].*//')
	[ "$load" -lt $BUSY_LOAD ] || { echo "$SKIPPED busy (load $load): $((retired / 1000000000)) G, not compared with main's"; return; }
	[ $((retired * 100)) -le $((SELF_COMPILE_INSTRUCTIONS * (100 + SLOWER_PERCENT))) ] && echo "as fast as main" || echo "$retired instructions, main's $SELF_COMPILE_INSTRUCTIONS"
}
compared=$(self_compile_instructions)
# a count read under load is a skipped line, neither green nor red
[[ $compared == "$SKIPPED"* ]] && echo "$compared" || check "wap1 compiles wap's compiler at most $SLOWER_PERCENT% slower than main" "$compared" "as fast as main"
exit $((failures > 0))
