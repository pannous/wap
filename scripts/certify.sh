#!/bin/bash
# certify.sh [<program.wap|folder>…]: the types module's certificates written and signed (wap/extensions/prove/certificates.wap)
# into the installed seed's folder, which publishes them (scripts/refresh-seed.sh), and the tree's built wap's.
# Each program is verified once by the tree's verify tool, given the certificates so far and adding one for each
# question its provers answer, so a question the types module asks of any of the programs is proved once; the file
# is signed with the Mac's certificate key, which never leaves it, and wap verify reads it only where the signature
# holds against wap/certificates/allowed_signers. The programs are the wiki pages' tests by default.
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

if [[ ${1-} == --help || ${1-} == -h ]]; then sed -n '2,7p' "$0" | sed 's/^# //'; exit 0; fi
[[ -f $KEY ]] || { echo "certify: no certificate key $KEY: certificates are signed on the Mac only" >&2; exit 1; }
programs=()
for given in "${@:-${DEFAULT_PROGRAMS[@]}}"; do
	if [[ -d $given ]]; then programs+=("$given"/*.wap); elif [[ -f $given ]]; then programs+=("$given"); else echo "certify: no program or folder $given" >&2; exit 2; fi
done
# the tree's native wap with its tools beside it (test/wap/compile.sh), sourced in a function so it reads none of these arguments
tree_wap() { source "$tree/test/wap/compile.sh" >/dev/null && tools_built; }
wap=$(set +e; tree_wap)
seed=$(dirname "$wap")/wap-seed
mkdir -p "$tree/data"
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
