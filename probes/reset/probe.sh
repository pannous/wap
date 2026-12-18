#!/usr/bin/env bash
# Check that a saved consumer sees a module's callback container replaced with its defaults, then installed again.
# Run from any checkout: bash probes/reset/probe.sh. Generated programs and build output stay under data/.
probe_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
source "$probe_root/test/wap/compile.sh"
check "a saved consumer reads replacement callback state across modules" "$(ran reset_lifecycle "use \"$probe_root/probes/reset/hooks.wap\"
use \"$probe_root/probes/reset/consumer.wap\"
read_value = reader()
install(4)
print read_value(3)
reset()
print read_value(3)
install(9)
print read_value(3)")" '7
3
12'
exit $((failures > 0))
