#!/usr/bin/env bash
# The playground (web/playground, a copy of warp's on wap's compiler): built from this checkout, its tour's first
# examples and their samples show what they promise in headless Chrome, without console errors
# (web/playground/test_in_browser.py, the check the Pages workflow gates a deploy on).
source "$(dirname "$0")/compile.sh"
# the tour's examples checked: its first, a text, and a refusal the page shows
EXAMPLES="hello text conditions"
bash "$tree/web/playground/build.sh" --lib "$(dirname "$compiler")" >/dev/null || { check "the playground builds" "no" "yes"; exit 1; }
checked=$(cd "$tree" && python3 web/playground/test_in_browser.py --examples $EXAMPLES 2>&1)
check "the tour's first examples show what they promise in the page" "$(echo "$checked" | grep '^FAIL' | head -3)" ""
check "the page loads" "$(echo "$checked" | grep -c '^ok   (loading the page)')" "1"
exit $((failures > 0))
