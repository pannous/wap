#!/usr/bin/env bash
# wap verify --answers (wiki/proof.md "A second opinion", wap/prove/answers.wap): a question the provers leave open,
# proved elsewhere, counts as proved on a record signed by the key wap holds, for that question alone.
# Run it with bash test/wap/test_answers.sh; its modules run on the native wap on PATH. The records here are signed
# by a key made for the run, which the copy of the wap folder names as the signer's
source "$(dirname "$0")/compile.sh"
wap=$(tools_built) || exit 1
folder="$data/answers.$$"
mkdir -p "$folder/moved"
cloned "$(dirname "$wap")" "$folder/bin"
ssh-keygen -q -t ed25519 -N '' -C '' -f "$folder/key" </dev/null
signers="$folder/bin/wap-seed/certificates/allowed_signers"
own_signers=$(grep '^wap ' "$signers")
rm -f "$signers"
printf '%s\nwean namespaces="wean-certificate" %s\n' "$own_signers" "$(cat "$folder/key.pub")" >"$signers"

# no square is twice another: true, and past what wap's provers find
cat >"$folder/root.wap" <<'EOF'
squared(n: nat): nat := (n + 1) * (n + 1)
law root(a: nat, b: nat): squared(a) != 2 * squared(b)
EOF
# the same law of the same word, which means another thing here and is false
cat >"$folder/other.wap" <<'EOF'
squared(n: nat): nat := (n + 1) * (n + 1) * 0
law root(a: nat, b: nat): squared(a) != 2 * squared(b)
EOF
# the first program again, at other lines of another file
cat >"$folder/moved/again.wap" <<'EOF'
# a comment, and a word before it
other(n: nat): nat := n + 7

squared(n: nat): nat := (n + 1) * (n + 1)
law root(a: nat, b: nat): squared(a) != 2 * squared(b)
law rooted(a: nat): squared(a) != 2 * squared(3) := by root
EOF
# what verify says of a program: its verdicts and what stands beside them, the closing list left out
said() { "$folder/bin/wap" verify "$@" 2>&1 | grep -vE '^rests on|^certificates:'; }
verdicts() { said "$@" | grep -E '^root(ed)?: '; }
question() { said --lean "$1.lean" --questions "$1.wap" >/dev/null; sed -n 's/^theorem «question \([0-9a-f]*\)».*/\1/p' "$1.lean" | head -1; }
# a signed file of one record: its name, its question, then any field to write otherwise
CHECKERS='[{"name":"wean","lean":"4.34.1","files":[]},{"name":"lean","lean":"4.34.1","files":[]}]'
AXIOMS='[{"name":"propext"},{"name":"Classical.choice"}]'
record() {
	local file="$folder/$1.jsonl" format=${3:-2} uses=${4:-[]} axioms=${5:-$AXIOMS}
	printf '{"axioms":%s,"checkers":%s,"format":%s,"question":"%s","uses":%s}\n' "$axioms" "$CHECKERS" "$format" "$2" "$uses" >"$file"
	ssh-keygen -q -Y sign -f "$folder/key" -n wean-certificate "$file" 2>/dev/null
	echo "$file"
}
asked=$(question "$folder/root")
check "a law the provers leave open is one question" "${#asked}" "64"
check "the law of the same word defined otherwise is another question" "$([ "$(question "$folder/other")" != "$asked" ] && echo another)" "another"
answers=$(record answers "$asked")
check "a law a signed record answers is Proved, its checkers and classical choice named" "$(verdicts --answers "$answers" "$folder/root.wap")" "root: Proved, rests on wean, lean, Classical.choice"
check "the same definitions in another file have the same question, and a law by it rests on the same" "$(verdicts --answers "$answers" "$folder/moved/again.wap")" "root: Proved, rests on wean, lean, Classical.choice
rooted: Proved, rests on wean, lean, Classical.choice"
check "without the records the law is not proved, whatever a run with them left beside it" "$(said "$folder/root.wap" | grep -c Proved)" "0"
other=$(said --answers "$answers" "$folder/other.wap")
check "a false law is not proved by the record of a true one of its name" "$(grep -c Proved <<<"$other") $(grep -c 'are of no question' <<<"$other")" "0 1"
# a record wap does not take leaves the law open and says why
refused() { said --answers "$1" "$folder/root.wap" | grep 'is refused' | sed "s|.*$folder/||"; }
changed="$folder/changed.jsonl"
sed 's/4\.34\.1/4.34.2/' "$answers" >"$changed" && cp "$answers.sig" "$changed.sig"
check "a record changed by one byte is refused" "$(said --answers "$changed" "$folder/root.wap" | grep -c Proved) $(said --answers "$changed" "$folder/root.wap" | grep -c 'changed.jsonl is not signed by the key')" "0 1"
check "a record of another format is refused" "$(refused "$(record older "$asked" 1)")" "older.jsonl line 1 is refused: its format is 1, this wap reads 2"
check "a record built on others is refused" "$(refused "$(record built "$asked" 2 '["00"]')")" "built.jsonl line 1 is refused: its proof is built on other records"
check "a record resting on another axiom is refused by the axiom's name" "$(refused "$(record trusting "$asked" 2 '[]' '[{"name":"Lean.ofReduceBool"}]')")" "trusting.jsonl line 1 is refused: its proof rests on the axiom Lean.ofReduceBool"
printf 'use constructive\n' | cat - "$folder/root.wap" >"$folder/constructive.wap"
check "use constructive refuses an answer resting on classical choice" "$(said --answers "$answers" "$folder/constructive.wap" | grep -c 'refused by constructive logic: it rests on Classical.choice')" "1"
rm -rf "$folder"
exit $((failures > 0))
