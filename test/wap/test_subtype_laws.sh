#!/usr/bin/env bash
# A call whose argument must meet a subtype's condition runs without that test when a law the used module proved has
# the condition as its conclusion (wiki/subtype.md): `wap build --wasm` carries each law it proved as a theorem.
source "$(dirname "$0")/compile.sh"
wap=$(tools_built) || exit 1

library='bump(x: int) as int := x * x + 1
positive(m: int where it > 0) as int := m'
law='law bump_positive(x: int): bump(x) > 0'
program='use "lib.wasm"
f(k: int) as int := positive(bump(k))
print f(7)'

mkdir -p "$stage/plain" "$stage/proved"
printf '%s\n' "$library" >"$stage/plain/lib.wap"
printf '%s\n%s\n' "$library" "$law" >"$stage/proved/lib.wap"
for kind in plain proved; do
	(cd "$stage/$kind" && "$wap" build --wasm lib.wap >/dev/null 2>&1) || { echo "the $kind library did not build"; exit 1; }
	printf '%s\n' "$program" >"$stage/$kind/app.wap"
	$wap "$compiler" "$stage/$kind/app.wap" "$stage/$kind/app.wasm" >/dev/null 2>&1
done
check "a call proved by the module's law runs" "$($wap "$stage/proved/app.wasm" 2>&1)" "50"
check "a call without a proved law runs" "$($wap "$stage/plain/app.wasm" 2>&1)" "50"
check "the proved call carries no test" "$([ "$(wc -c <"$stage/proved/app.wasm")" -lt "$(wc -c <"$stage/plain/app.wasm")" ] && echo smaller)" "smaller"
exit $((failures > 0))
