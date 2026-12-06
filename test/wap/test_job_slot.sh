#!/usr/bin/env bash
# Job slots are fair (scripts/job-slot.sh): a freed slot goes to the oldest waiter, whose process lives, and an --alone
# run takes its place in the same queue, holding nothing until it is the oldest. Runs in a store of its own with a few
# slots, in seconds. Run it with bash test/wap/test_job_slot.sh
source "$(dirname "$0")/../native/checks.sh"
job_slot="$(cd "$(dirname "$0")/../.." && pwd)/scripts/job-slot.sh"
HOLD_SECONDS=3
WORK_SECONDS=0.4
ARRIVAL_SECONDS=0.3
scratch="$(cd "$(dirname "$0")/../.." && pwd)/data/job-slot-test/$$"
trap 'rm -rf "$scratch"' EXIT

# fresh_store <slots>: an empty store of that many slots, the log empty
fresh_store() {
	rm -rf "$scratch"; mkdir -p "$scratch/job-slots"
	echo "$1" >"$scratch/job-slots/count"
	: >"$scratch/log"
}
# job_slot_run <name> [--alone]: a run logging when it starts and ends; its pid is waiter_pid
job_slot_run() {
	local name=$1
	shift
	WARP_COMPILER_STORE=$scratch "$job_slot" "$@" bash -c 'echo "start $0" >>"$1"; sleep '$WORK_SECONDS'; echo "end $0" >>"$1"' "$name" "$scratch/log" &
	waiter_pid=$!
}
# hold_slot: a run that keeps one slot for HOLD_SECONDS, so the runs after it queue
hold_slot() {
	WARP_COMPILER_STORE=$scratch "$job_slot" sleep $HOLD_SECONDS &
	sleep $ARRIVAL_SECONDS
}
# the log as one line
log_line() { tr '\n' ' ' <"$scratch/log"; }

fresh_store 1
hold_slot
for name in A B C D; do job_slot_run $name; sleep $ARRIVAL_SECONDS; done
wait
check "waiters run in the order they arrived" "$(log_line)" "start A end A start B end B start C end C start D end D "

fresh_store 1
hold_slot
for name in A B C D; do job_slot_run $name; [ $name != B ] || killed=$waiter_pid; sleep $ARRIVAL_SECONDS; done
kill -9 "$killed"
wait
check "a waiter killed mid-queue is skipped, the next runs" "$(log_line)" "start A end A start C end C start D end D "

fresh_store 2
hold_slot
hold_slot
job_slot_run A
sleep $ARRIVAL_SECONDS
job_slot_run ALONE --alone
sleep $ARRIVAL_SECONDS
job_slot_run B
wait
check "an --alone run waits its turn in the queue and runs by itself" "$(log_line)" "start A end A start ALONE end ALONE start B end B "

fresh_store 1
touch "$scratch/job-slots/started.$$.0"
dead=$(bash -c 'echo $$')
touch "$scratch/job-slots/started.$dead.0"
job_slot_run A
wait
check "a mark of a dead process is removed, one of a living process stays" "$(ls "$scratch/job-slots" | grep -c '^started\.')" "1"

fresh_store 2
for name in A B; do
	WARP_COMPILER_STORE=$scratch "$job_slot" bash -c 'WARP_COMPILER_STORE=$2 "$1" --alone bash -c "echo start $0 >>$3; sleep '$WORK_SECONDS'; echo end $0 >>$3" "$0"' "$name" "$job_slot" "$scratch" "$scratch/log" &
	sleep $ARRIVAL_SECONDS
done
wait
check "--alone runs inside slots of their own each run by itself, one after the other" "$(log_line)" "start A end A start B end B "

fresh_store 1
WARP_COMPILER_STORE=$scratch "$job_slot" bash -c 'sleep '$HOLD_SECONDS'; WARP_COMPILER_STORE=$2 "$1" --alone bash -c "echo start $0 >>$3; echo end $0 >>$3"' A "$job_slot" "$scratch" "$scratch/log" &
sleep $ARRIVAL_SECONDS
job_slot_run B
wait
check "an --alone run inside a slot goes before the runs queued behind its slot" "$(log_line)" "start A end A start B end B "
exit $((failures > 0))
