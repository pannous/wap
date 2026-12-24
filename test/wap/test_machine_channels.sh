#!/usr/bin/env bash
# a named channel between two running programs (wiki/async.md "Channels"), its folder the user's alone
source "$(dirname "$0")/compile.sh"
export HOME="$stage/home"
mkdir -p "$HOME"

compiled() { printf '%s\n' "$2" >"$stage/$1.wap" && $wap "$compiler" "$stage/$1.wap" "$stage/$1.wasm"; }
compiled listener 'use channels
chat = channel "chat"
print "listening"
print chat.receive()' && compiled speaker 'use channels
chat = channel "chat"
chat.send([1, "two"])'
$wap "$stage/listener.wasm" >"$stage/heard.txt" 2>&1 &
listener=$!
until [ -s "$stage/heard.txt" ] || ! kill -0 $listener 2>/dev/null; do sleep 0.1; done
$wap "$stage/speaker.wasm"
wait $listener
check "a value sent by one program is received by another" "$(cat "$stage/heard.txt")" 'listening
[1, "two"]'
check "no other user may read the machine's channels" "$(ls -ld "$HOME/.wap/channels" | cut -c1-10)" "drwx------"
exit $((failures > 0))
