# Cloud landing suite: land-cloud-data-parameter-2

## Setup warnings
none

Branch: land-cloud-data-parameter-2 5088f358d "fix: data given to a library word is any value of type Data, only a parameter typed `data` quotes what it takes"
First parent: 6b12acf71; main: b233fa809
Areas asked: data data_page data_wanted dsl_page events format_wanted json_tools markup pattern_matching_page pattern_matching_wanted reflection_page rules shaders signals storage use_page version wgsl 
Areas run: all asked except format_wanted (21 test files ran)
NOT RUN: format_wanted (no result file)
Baseline: 0deb4518c (24 min old) 5397 ✓, 639 ✗ in 472 tests (whole suite)
This run: wap tests: 298 ✓, 20 ✗, 0 ⊘ skipped in 21 tests, 304 s
NEWLY FAILING (4; in new, not in baseline):
✗ simplify(code) := match code { data($a + 0) => a; data($a * 1) => a; _ => code }: got line 43:32: no enum the program declares has this case
✗ simplify(data(n * 1)): got ... Data is no function to call
✗ test_data.wap compiled and ran
✗ test_pattern_matching_page.wap compiled and ran
(the latter two are whole-file compile failures; test_pattern_matching_page also shows x unbound, nested list pattern and value.length errors)
NEW lines (file absent from baseline): none checked beyond the above
Newly passing: 622 by name comparison (mostly baseline reds of files not run, so not meaningful for an areas run)
Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-ad0db14a48c27b17, 5.3M)
Setup: 24 s. Run: ~5 min (304 s).
