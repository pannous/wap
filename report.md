# Landing suite: land-cloud-trim-exports-2

## Setup warnings
none

Branch land-cloud-trim-exports-2 @ c7dfe47cd "chore: cloud run of trim-exports on main"; first parent 7e6174050; main d72d39be7.
Areas asked: native law_runs subtype_laws certificates cli cli_wanted debug use_page foreign playground modules markup
Areas run: the same (15 test files: markup, markup_wanted, use_page, cli, cli_wanted, modules, modules_wanted, native, law_runs, subtype_laws, certificates, debug, foreign, playground, hello-free).
Baseline: d72d39be7 (47 min old) full suite 5369 ✓, 646 ✗.
This run: wap tests: 412 ✓, 17 ✗, 1 ⊘ skipped in 15 tests, 1643 s.

NEWLY FAILING (by test name vs baseline): none.
NEW (file absent from baseline): none.
Newly passing: not computed per file (the comm count of 628 is baseline reds of areas not run). Run's own summary: test_playground "the page loads" fixed (green, still in test/reds.txt).
The run's summary lists as regressions vs test/reds.txt (already red in the baseline, so not newly failing): wap/test_native.sh "C's doubles cross both ways, whatever their bits"; wap/test_native.sh "a standalone wap runs a program and verifies a file with no seed folder beside it".
NOT RUN: none.
Native wap built: yes (hello green, 8 s). Compiler packed: yes (wap1-2ac218df98cea261, 5.3M).
Setup: ~17 s; run: ~27 min.
