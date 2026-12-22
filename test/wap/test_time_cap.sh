#!/usr/bin/env bash
# the time cap of the native wap, --seconds <n> (wiki/cli.md): a program past it ends with status 1, what it printed out;
# a law past it is FAILED and wap verify goes on. Run it with bash test/wap/test_time_cap.sh
source "$(dirname "$0")/compile.sh"
native_wap=$(tools_built) || exit 1
cd "$stage" || exit 1
printf '%s\n' 'print("before")' 'n = 0' 'while yes { n = n + 1 }' >looping.wap
ended=$("$native_wap" --seconds 1 looping.wap 2>&1; echo "status $?")
check "an endless loop ends at the cap, what it printed out" "$(echo "$ended" | grep -E '^(before|status|wap: )')" "before
wap: looping.wap ran past the time cap of 1 s (--seconds <n> before the program changes it, --backtrace shows where it was)
status 1"
printf '%s\n' 'spinning(n: int) as int := { m = n' 'while yes { m = m + 1 }' 'm }' 'print(spinning(1))' >lost.wap
check "--backtrace shows the function the cap ended" "$("$native_wap" --backtrace --seconds 1 lost.wap 2>&1 | grep -oE 'spinning|ran past the time cap' | sort -u)" "ran past the time cap
spinning"
printf '%s\n' 'spin(n: int) as int := { m = n' 'while yes { m = m + 1 }' 'm }' 'law forever(a: int): spin(a) == 1' 'law after(a: int): a * a >= 0' >laws.wap
verdicts=$("$native_wap" --seconds 1 verify laws.wap 2>/dev/null)
check "a law past the cap is FAILED, the law after it keeps its verdict" "$(echo "$verdicts" | grep -oE '^(forever: FAILED|after: (Proved|Tested))' | sed -E 's/Proved|Tested/held/')" "forever: FAILED
after: held"
exit $failures
