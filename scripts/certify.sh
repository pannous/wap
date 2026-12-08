#!/bin/bash
# certify.sh [<wap>]: the types module's certificates written and signed (wap/extensions/prove/certificates.wap):
# wap verify --certify proves each question the types module asks every program once, alone, and the file is signed
# with the Mac's certificate key, which never leaves it; wap verify reads the file only where the signature holds
# against wap/certificates/allowed_signers. The wap is the tree's build by default (test/wap/compile.sh).
set -euo pipefail
KEY=~/.ssh/wap_certificates
SIGNER=wap
NAMESPACE=wap-certificate
tree=$(cd "$(dirname "$0")/.." && pwd)
certificates=$tree/wap/types/types.certs
signers=$tree/wap/certificates/allowed_signers
# A program with no question of its own: every question its verify asks is the types module's.
program=$tree/data/certify/empty.wap

if [[ ${1-} == --help || ${1-} == -h ]]; then sed -n '2,5p' "$0"; exit 0; fi
[[ -f $KEY ]] || { echo "certify: no certificate key $KEY: certificates are signed on the Mac only" >&2; exit 1; }
wap=${1:-$(source "$tree/test/wap/compile.sh" >/dev/null && echo "$wap")}
mkdir -p "$(dirname "$program")" && echo "0" >"$program"
written=$certificates.new
"$wap" verify --certify "$written" "$program" >/dev/null
ssh-keygen -Y sign -q -f "$KEY" -n "$NAMESPACE" "$written"
ssh-keygen -Y verify -f "$signers" -I "$SIGNER" -n "$NAMESPACE" -s "$written.sig" <"$written" >/dev/null
mv -f "$written" "$certificates" && mv -f "$written.sig" "$certificates.sig"
echo "certify: $certificates, $(wc -c <"$certificates") bytes, signed"
