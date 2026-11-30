#!/usr/bin/env bash
# A call whose argument must meet a subtype's condition runs without that test when a Proved law the used module is
# stamped with has the condition as its conclusion (wiki/subtype.md). The stamp is written by hand here, as the
# verifier writes it into a module's wap.laws section.
source "$(dirname "$0")/compile.sh"

library='collatz(n: int) as int := if n <= 1 then 1 else if n % 2 == 0 then collatz(n ÷ 2) else collatz(3 * n + 1)
positive(m: int where it > 0) as int := m'
stamp='collatz_positive: Proved
law collatz_positive: collatz_positive(n: int) := collatz(n) > 0'

mkdir -p "$stage/plain" "$stage/proved"
printf '%s\n' "$library" >"$stage/lib.wap"
$wap "$compiler" "$stage/lib.wap" "$stage/lib.wasm" >/dev/null 2>&1 || { echo "the library did not compile"; exit 1; }
cp "$stage/lib.wasm" "$stage/plain/lib.wasm"
python3 - "$stage/lib.wasm" "$stage/proved/lib.wasm" "$stamp" <<'PY'
import sys
def leb(n):
    out = bytearray()
    while True:
        b = n & 0x7f; n >>= 7
        out.append(b | (0x80 if n else 0))
        if not n: return bytes(out)
data = open(sys.argv[1], 'rb').read()
name = b"wap.laws"
payload = leb(len(name)) + name + sys.argv[3].encode()
open(sys.argv[2], 'wb').write(data + b"\x00" + leb(len(payload)) + payload)
PY
program='use "lib.wasm"
f(k: int) as int := positive(collatz(k))
print f(7)'
for kind in plain proved; do
	printf '%s\n' "$program" >"$stage/$kind/app.wap"
	cp "$stage"/types-*.wasm "$stage/$kind/" 2>/dev/null
	$wap "$compiler" "$stage/$kind/app.wap" "$stage/$kind/app.wasm" >/dev/null 2>&1
done
check "a call proved by the module's law runs" "$($wap "$stage/proved/app.wasm" 2>&1)" "1"
check "a call without a proved law runs" "$($wap "$stage/plain/app.wasm" 2>&1)" "1"
check "the proved call carries no test" "$([ "$(wc -c <"$stage/proved/app.wasm")" -lt "$(wc -c <"$stage/plain/app.wasm")" ] && echo smaller)" "smaller"
exit $((failures > 0))
