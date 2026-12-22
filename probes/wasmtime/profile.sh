#!/usr/bin/env bash
# profile.sh <lab> <settings> <what>: a run of the lab's wap sampled, what = self or a program's path; the shares by function in
# data/lab/profile/<lab>-<what>.txt (scripts/profile_self.py). Run it inside scripts/job-slot.sh
set -euo pipefail
tree=$(cd -P "$(dirname "$0")/../.." && pwd -P)
name=$1 settings=${2#-} what=$3
lab=$tree/data/lab wap=$tree/data/lab/$name/bin/wap seed=$tree/data/lab/$name/bin/wap-seed
out=$lab/profile/$name-$(basename "$what" .wap); mkdir -p "$out"
source=$lab/$name/source/compiler.wap; [ -f "$source" ] || source=$lab/source/compiler.wap
# a self-compile runs minutes, each sample stopping it a moment; a program about a second
if [ "$what" = self ]; then milliseconds=10; else milliseconds=1; fi
if [ "$what" = self ]; then run=("$wap" --heap-mb 4096 "$seed/wap.wasm" "$source" "$out/out.wasm")
else run=("$wap" --no-window "$what"); fi
# the machine code built and kept first, so the sample is of the run alone
export PROTO=${settings:+$settings,}profile=1
echo 'print "hello"' >"$out/hello.wap"
if [ "$what" = self ]; then "$wap" "$out/hello.wap"; else "${run[@]}"; fi >/dev/null 2>&1
"${run[@]}" >"$out/said.txt" 2>&1 &
pid=$!
/usr/bin/sample "$pid" 3600 "$milliseconds" -mayDie -file "$out/sample.txt" >/dev/null 2>&1 || true
wait "$pid"
mv "/tmp/perf-$pid.map" "$out/perf.map"
python3 -I "$tree/scripts/profile_self.py" "$out/sample.txt" "$out/perf.map" >"$out.txt"
head -45 "$out.txt"
