#!/usr/bin/env bash
# every sample compiled and run on a compiler (scripts/all-samples.sh <module> <out folder> [<sample>…]), the program beside its data: exit code, name, first error line; its last picture kept;
# a program ending well whose standard output is not its expected text (expected/<folder>/<name>.txt, golf's beside it) is named with the first line that differs
module=$1; out=$2; shift 2; samples=/Users/me/dev/angles/samples-text; mkdir -p "$out"; out=$(cd "$out" && pwd)
# difference <sample> <what it printed>: the first line unlike its expected text, nothing where they agree or none is kept
difference() {
	local expected=$samples/expected/${1%.wap}.txt; [ -f "$expected" ] || expected=$samples/${1%.wap}.txt; [ -f "$expected" ] || expected=$samples/${1%.short.wap}.txt
	case $expected in "$samples"/golf/* | "$samples"/expected/*) [ -f "$expected" ] && diff <(printf '%s\n' "$(cat "$expected")") <(printf '%s\n' "$2") | head -4 | tr '\n\t' '  ' | cut -c1-200 ;; esac
}
cd "$samples" && git -c core.quotePath=false ls-files -- "${@:-*.wap}" | while read -r name; do
	key=$(echo "$name" | tr / _); folder=$samples/$(dirname "$name"); cd "$folder" || exit 1; w=probe-$key.wasm
	given=(); while IFS= read -r one || [ -n "$one" ]; do given+=("$one"); done < <(plain=$(basename "$name" .wap); cat "${plain%.short}.args" 2>/dev/null)
	printed=""; : >"$out/$key.err"; said=$(timeout 90 wap "$module" "$(basename "$name")" "$w" </dev/null 2>&1) && printed=$(timeout 40 wap --no-window --mute "$w" ${given[@]+"${given[@]}"} </dev/null 2>"$out/$key.err"); code=$?
	[ -s "$out/$key.err" ] && said=$printed$'\n'$(cat "$out/$key.err")
	picture=$(printf '%s\n' "$said" | sed -n 's/^painted [^:]*: //p' | tail -1); [ -f "$picture" ] && cp "$picture" "$out/$key.png"
	mv -f "$w" "$out/$key.wasm" 2>/dev/null; mv -f "probe-$key"-*.cwasm "$out/" 2>/dev/null
	printf '%s\t%s\t%s\n' "$code" "$name" "$(if [ $code = 0 ]; then difference "$name" "$printed"; else printf '%s\n' "$said" | grep -v '^hint' | grep . | head -1 | cut -c1-200; fi)"
done
