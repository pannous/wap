#!/bin/bash
# instrument.sh <built compiler folder>: its compiler and tools, in place, say each function they enter; done once
set -e
here=$(cd "$(dirname "$0")" && pwd); to=$1; seed=$to/bin/wap-seed
[ -f "$to/bin/wap.real" ] && exit
# binaryen's newer features off, those this release knows: the native wap's wasmtime reads neither
off=(); for feature in compact-imports custom-descriptors; do ! wasm-opt --help | grep -q -- "--disable-$feature" || off+=("--disable-$feature"); done
mkdir -p "$to/cov" "$to/bin/hits"
for tagged in w:wap v:verify c:check u:usage f:fix p:parse; do
	letter=${tagged%%:*} tool=${tagged#*:}
	work=$to/cov/$tool
	wasm-opt --all-features --log-execution "$seed/$tool.wasm" -S -o "$work.log.wat"
	python3 "$here/map.py" "$work.log.wat" "$to/cov/$letter.ids.tsv"
	python3 "$here/patch.py" "$work.log.wat" "$work.cov.wat" "$letter"
	wasm-opt --all-features "${off[@]}" "$work.cov.wat" -o "$work.wasm"
	rm -f "$work.log.wat" "$work.cov.wat"
	for copy in "$seed" "$to/wap-seed" "$to"; do
		[ $tool = wap ] && [ "$copy" = "$to" ] && copy=$to/wap1.wasm || copy=$copy/$tool.wasm
		rm -f "$copy"; cp "$work.wasm" "$copy"
	done
done
# the modules' machine code and the verifier's warm state are of the plain ones: made anew, before many tests need them
find "$to" \( -name 'wap-*.cwasm' -o -name 'wap1-*.cwasm' -o -name 'verify*.cwasm' -o -name 'check-*.cwasm' -o -name 'verify.warm' \) -exec rm -f {} +
mv "$to/bin/wap" "$to/bin/wap.real"; cp "$here/wap-wrapper" "$to/bin/wap"; chmod +x "$to/bin/wap"
echo 'print("instrumented")' >"$to/cov/first.wap"
"$to/bin/wap" "$seed/wap.wasm" "$to/cov/first.wap" "$to/cov/first.wasm" && "$to/bin/wap" "$to/cov/first.wasm"
"$to/bin/wap" verify "$to/cov/first.wap" || true
