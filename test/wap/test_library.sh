#!/usr/bin/env bash
# every library module compiles alone, as the seed refresh compiles them (scripts/lib/wap-beside.sh
# wap_library_compiled), by the compiler under test in this test's own folder, beside the tree's library
source "$(dirname "$0")/compile.sh"
wap_beside_copied "$tree" "$stage" && wap_seed_linked "$compiler" "$stage" >/dev/null || exit 1
wap_library_compiled "$stage/wap.wasm" 2>/dev/null
