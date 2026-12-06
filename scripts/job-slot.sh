#!/usr/bin/env bash
# scripts/job-slot.sh [--alone] <command…>: the command run in one of the machine's job slots, niced, its output and exit status
# its own. Every wap test script and census run goes through it, from every worktree (test/wap/run.sh,
# ratchet_census.sh, vitals.py): it takes the first free slot of <store>/job-slots, job_slots() of them
# (scripts/lib/platform.sh), and waits for one when all are taken, saying so once
set -uo pipefail
RETRY_SECONDS=1
# an --alone run that, the oldest in the queue, found no idle machine within this time gives up loudly, freeing the slots it held meanwhile
ALONE_WAIT_SECONDS=1800
# the integrator's landing trees, warp's and wap's: their runs may take one more slot, which no other run takes, so a
# landing never starves (a tree whose name only starts the same, integrate2, is no landing tree)
INTEGRATION_TREES=(/Volumes/Worktrees/integrate /Volumes/Worktrees/wap-land)
source "$(dirname "$0")/lib/platform.sh"
source "$(dirname "$0")/lib/slots.sh"
[ $# -gt 0 ] || { echo "usage: job-slot.sh [--alone] <command…>" >&2; exit 2; }
# a runaway command, past the memory or time cap, is killed and named (scripts/guarded.sh)
guarded="$(dirname "$0")/guarded.sh"
# without a lock command there are no slots: every command runs at once, an --alone one too
[ -n "${SLOT_LOCK:-}" ] || { [ "$1" = --alone ] && shift; exec nice -n 19 "$guarded" "$@"; }
slots=$(job_slots) || exit 2
landing=
for tree in "${INTEGRATION_TREES[@]}"; do [[ " $PWD/ $*/" == *" $tree/"* ]] && { slots=$((slots + 1)); landing=1; break; }; done
jobs_folder=$slot_store/job-slots
# the start of the command line of a process holding a job slot
slot_holder="${SLOT_LOCK[*]} $jobs_folder/"
waited=
# says once that the run waits
say_waiting() { [ -n "$waited" ] || { echo "job-slot.sh: all $(job_slots) job slots taken, waiting" >&2; waited=1; }; }
# the command run in the slot that frees for the oldest waiter, its status; a landing run not yet the oldest tries its
# extra slot only
slot_waited() {
	slot_ticket_take "$jobs_folder"
	while :; do
		if slot_ticket_oldest "$jobs_folder"; then slot_from=1; elif [ -n "$landing" ]; then slot_from=$slots; else slot_from=; fi
		if [ -n "$slot_from" ]; then
			slot_tried "$jobs_folder" "$slots" "$@"
			status=$?
			[ $slot_held = no ] || return $status
		fi
		say_waiting
		sleep $RETRY_SECONDS
	done
}
# how many slots are taken by runs doing something: all taken but those up the process chain of this run and those
# around another --alone run, which waits for the machine too
slots_busy() {
	ps -A -o pid=,ppid=,command= | awk -v slot="$slot_holder" -v me=$$ -v alone_run="job-slot.sh --(alone|holding) " '
		{ pid = $1; parent[pid] = $2; $1 = $2 = ""; command[pid] = substr($0, 3) }
		END {
			for (pid in command) if (index(command[pid], slot) == 1 && substr(command[pid], length(slot) + 1, 1) ~ /[0-9]/) taken[pid] = 1
			for (pid in command) if (pid == me || command[pid] ~ alone_run) for (up = pid; up > 1; up = parent[up]) delete taken[up]
			busy = 0; for (pid in taken) busy++; print busy
		}'
}
# whether a process this one runs under holds a job slot: a slot's lock up the parent chain
slot_above() {
	local pid=$PPID
	while [ "$pid" -gt 1 ]; do
		case $(ps -o command= -p "$pid") in "$slot_holder"*) return 0 ;; esac
		pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
	done
	return 1
}
# --alone: the command runs once every slot is free but those held around idle runs (a measured run inside a test,
# whose instruction count grows with the machine's load). It takes its place in the queue and holds nothing until it is
# the oldest; then each slot is taken as it frees, no new job starting meanwhile as none is the oldest, and once none is
# free it runs when every slot still taken is held by its own process ancestry. Its ticket stays until it is done
alone_collecting() {
	local started=$SECONDS
	while :; do
		slot_ticket='' slot_tried "$jobs_folder" "$slots" "$0" --holding "$@"
		status=$?
		[ "$slot_held" = no ] || exit $status
		[ "$(slots_busy)" -gt 0 ] || { nice -n 19 "$guarded" "$@"; exit $?; }
		[ $((SECONDS - started)) -lt $ALONE_WAIT_SECONDS ] || {
			echo "job-slot.sh: --alone gave up after $((ALONE_WAIT_SECONDS / 60)) min: the machine never went idle ($*)" >&2; exit 75; }
		sleep $RETRY_SECONDS
	done
}
case $1 in
	--alone) shift
		# one inside a slot has queued since its test did: it heads the queue, so the slots drain for it
		if slot_above; then slot_ticket_take "$jobs_folder" 0; else slot_ticket_take "$jobs_folder"; fi
		until slot_ticket_oldest "$jobs_folder"; do say_waiting; sleep $RETRY_SECONDS; done
		alone_collecting "$@" ;;
	--holding) shift; alone_collecting "$@" ;;
esac
# a run inside one that holds a slot runs in that slot
! slot_above || exec nice -n 19 "$guarded" "$@"
slot_waited nice -n 19 "$guarded" "$@"
