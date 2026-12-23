#!/usr/bin/env bash
# first-round.sh base|patched: the labs of the library alone, or of each prototype patch, made once their library is there, and measured
set -uo pipefail
cd "$(dirname "$0")/../.."
lab=probes/wasmtime/lab.sh libraries=/Volumes/Worktrees/wasmtime-tuning-warp/data
measured() { scripts/job-slot.sh --measure $lab measure "$@"; }
made() { $lab make "$1" "$libraries/lib-$1"; }
case $1 in
	base)
		made base && $lab finals base-final base || exit 1
		measured base - build hello records self
		measured base epoch=no build hello records self
		measured base-final - build records self
		measured base-final epoch=no build records self ;;
	patched)
		for name in copy small array; do made $name || exit 1; done
		for name in copy small array; do measured $name - build records self; done ;;
esac
