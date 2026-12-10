#!/usr/bin/env bash
# wap verify's proof certificates (wap/extensions/prove/certificates.wap): a proof certified once is taken in a later
# run without its search, and the verdicts stay the ones a search gives.
# Run it with bash test/wap/test_certificates.sh; its modules run on the native wap on PATH
source "$(dirname "$0")/compile.sh"
wap=$(tools_built) || exit 1
seed=$(dirname "$wap")/wap-seed
folder="$data/certificates.$$"
mkdir -p "$folder"
cat >"$folder/let_result.wap" <<'EOF'
g(n: nat): nat := n * 2
p(n: nat): nat := {
	m = n + 1
	m * g(m)
}
law r: p(2) == 18 := refl
EOF
verified() { "$wap" "$seed/verify.wasm" --seed "$seed" "$@" "$folder/let_result.wap" 2>&1 | head -1; }
check "wap verify proves a law" "$(verified)" "r: Proved"
check "wap verify --certify writes the certificates of the proofs it found" "$(verified --certify "$folder/run.certs") $(test -s "$folder/run.certs" && echo written)" "r: Proved written"
check "a law proved with the certificates of an earlier run is proved" "$(verified --certificates "$folder/run.certs")" "r: Proved"
# a wap without its certificate file, or with one wap's key did not sign, says so in a line and proves by searching
cloned "$(dirname "$wap")" "$folder/bin" && rm -f "$folder/bin/wap-seed/types/types.certs"*
cloned_verified() { "$folder/bin/wap" verify "$folder/let_result.wap"; }
check "a missing certificate file is said in a line, the law proved by searching" "$(cloned_verified 2>&1 >/dev/null | grep -c 'types.certs is missing') $(cloned_verified 2>/dev/null | head -1)" "1 r: Proved"
cp "$folder/run.certs" "$folder/bin/wap-seed/types/types.certs"
check "a certificate file wap's key did not sign is refused by name" "$(cloned_verified 2>&1 >/dev/null | grep -o 'types.certs is not signed by the key')" "types.certs is not signed by the key"
check "the types module's certificates leave every verdict as it is without them" "$("$wap" verify "$folder/let_result.wap" 2>/dev/null)" "$(cloned_verified 2>/dev/null)"
# a law its search leaves open stays open with the certificates of that search: a certificate never upgrades a verdict
cat >"$folder/open_law.wap" <<'EOF'
law added_alike(a: i64, b: i64): a + b == b + a
law turned(a: int, b: int): a + b == b + a
law used(a: int, b: int): b + a == a + b := by turned
axioms of added_alike
axioms of used
EOF
verdicts() { "$wap" "$seed/verify.wasm" --seed "$seed" "$@" "$folder/open_law.wap" 2>/dev/null; }
check "certified runs say what runs without certificates say, the axioms too" "$(verdicts --certify "$folder/open.certs"; verdicts --certificates "$folder/open.certs")" "$(verdicts; verdicts)"
check "every law program has the verdicts of a search whether it reads the certificates its own first run wrote" "$(bash "$(dirname "$0")/../../scripts/certify.sh" --check --wap "$wap" >/dev/null 2>&1; echo $?)" "0"
rm -rf "$folder"
exit $((failures > 0))
