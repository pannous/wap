#!/bin/bash
# certify.sh [<program.wap|folder>…]: the types module's certificates written and signed (wap/extensions/prove/certificates.wap)
# into the installed seed's folder, which publishes them (scripts/refresh-seed.sh), and the tree's built wap's.
# Each program is verified once by the tree's verify tool, given the certificates so far and adding one for each
# question its provers answer, so a question the types module asks of any of the programs is proved once; the file
# is signed with the Mac's certificate key, which never leaves it, and wap verify reads it only where the signature
# holds against wap/certificates/allowed_signers. The programs are the wiki pages' tests by default.
# certify.sh --check [<program.wap|folder>…]: no key needed, nothing installed. Each program with a law, a theorem or an
# axiom, and each such program a test/wap script writes (--wap <native wap> uses the tools beside that wap and takes no slot), is verified three times by the tree's verify tool: without
# certificates (cold), with the types module's, writing its own (run 1), and with the ones run 1 wrote (run 2). The verdict
# of every law must be the same cold and in run 2, as a proof read back is the proof a search finds; a line that differs
# is printed with its program and the exit is 1.
set -eo pipefail
KEY=~/.ssh/wap_certificates
SIGNER=wap
NAMESPACE=wap-certificate
tree=$(cd "$(dirname "$0")/.." && pwd)
source "$tree/scripts/lib/wap-beside.sh"
installed=$(dirname "$(wap_seed_found)")
certificates=$installed/${WAP_CERTIFIED[0]}
signers=$tree/wap/certificates/allowed_signers
DEFAULT_PROGRAMS=("$tree"/test/test_*_page.wap)
LAW_LINE='^[[:space:]]*(law|theorem|axiom)[[:space:]]'
# the programs a script writes between <<'EOF' and EOF, one file each in <folder>, where a line states a law
heredoc_programs() {
	local script=$1 folder=$2
	awk -v dir="$folder" -v base="$(basename "$script" .sh)" '/<<.?EOF.?$/ {n++; out=sprintf("%s/%s-%d.wap", dir, base, n); next} /^EOF$/ {out=""; next} out {print > out}' "$script"
}
# the verdict lines of a verify run: the verdict's word, never what it rests on
verdicts() { { grep -E '^[A-Za-z_0-9.]+: ' || true; } | sed -E 's/, rests on.*//'; }

check=; given_wap=
[[ ${1-} == --check ]] && { check=1; shift; }
# --wap <native wap>: with the tools beside it (a test's own tools_built), so a test takes no second job slot
[[ ${1-} == --wap ]] && { given_wap=$2; shift 2; }
if [[ ${1-} == --help || ${1-} == -h ]]; then sed -n '2,12p' "$0" | sed 's/^# //'; exit 0; fi
[[ -n $check ]] || [[ -f $KEY ]] || { echo "certify: no certificate key $KEY: certificates are signed on the Mac only" >&2; exit 1; }
programs=()
[[ -n $check && $# == 0 ]] && set -- $(grep -rlE "$LAW_LINE" "$tree/test" "$tree/lib" | grep '\.wap$')
for given in "${@:-${DEFAULT_PROGRAMS[@]}}"; do
	if [[ -d $given ]]; then programs+=("$given"/*.wap); elif [[ -f $given ]]; then programs+=("$given"); else echo "certify: no program or folder $given" >&2; exit 2; fi
done
# the tree's native wap with its tools beside it (test/wap/compile.sh), sourced in a function so it reads none of these arguments
tree_wap() { source "$tree/test/wap/compile.sh" >/dev/null && tools_built; }
wap=${given_wap:-$(set +e; tree_wap)}
seed=$(dirname "$wap")/wap-seed
mkdir -p "$tree/data"
if [[ -n $check ]]; then
	work=$tree/data/certify-check; mkdir -p "$work"
	for script in $(grep -lE "$LAW_LINE" "$tree"/test/wap/*.sh); do heredoc_programs "$script" "$work"; done
	programs+=($(grep -lE "$LAW_LINE" "$work"/*.wap 2>/dev/null || true))
	mismatches=0
	for program in "${programs[@]}"; do
		own=$work/$(basename "$program" .wap).certs; rm -f "$own"
		verify() { { "$wap" "$seed/verify.wasm" --seed "$seed" "$@" "$program" 2>&1 || true; } | verdicts; }
		cold=$(verify)
		verify --certificates "$seed/${WAP_CERTIFIED[0]}" --certify "$own" >/dev/null
		warm=$(verify --certificates "$seed/${WAP_CERTIFIED[0]}" --certificates "$own")
		if [[ $cold == "$warm" ]]; then echo "same  $program"; else mismatches=1; echo "DIFF  $program"; { diff <(echo "$cold") <(echo "$warm") || true; } | sed 's/^/    /'; fi
	done
	exit $mismatches
fi
so_far=$tree/data/types.certs.so-far next=$tree/data/types.certs.next
rm -f "$so_far" "$next"
for program in "${programs[@]}"; do
	given=(); [[ -f $so_far ]] && given=(--certificates "$so_far")
	"$wap" "$seed/verify.wasm" --seed "$seed" "${given[@]}" --certify "$next" "$program" >/dev/null 2>&1 || true
	[[ -f $next ]] && mv -f "$next" "$so_far"
done
[[ -f $so_far ]] || { echo "certify: no program answered a question" >&2; exit 1; }
ssh-keygen -Y sign -q -f "$KEY" -n "$NAMESPACE" "$so_far"
ssh-keygen -Y verify -f "$signers" -I "$SIGNER" -n "$NAMESPACE" -s "$so_far.sig" <"$so_far" >/dev/null
mv -f "$so_far" "$certificates" && mv -f "$so_far.sig" "$certificates.sig" && wap_certified_copied "$installed" "$seed"
echo "certify: $certificates from ${#programs[@]} programs, $(wc -c <"$certificates" | tr -d ' ') bytes, signed"
