# Cloud landing suite: land-cloud-shown-functions-1

## Setup warnings
none

- Branch: land-cloud-shown-functions-1, 50c104b "chore: cloud run of shown-functions on main"; first parent df8867e; origin/main 51a08fb
- Note: the triggering ref land-cloud-regex-beside-events was not on origin; per instructions the newest unclaimed land-cloud-* branch was run.
- Areas: hello cli cli_wanted native functions_calls class_page lambda_page library (native not run: nothing under its paths changed since origin/main)
- Baseline: f468a20 (5 minutes old, full suite) `wap tests: 5136 ✓, 702 ✗, 8 ⊘ skipped in 472 tests`
- This run: `wap tests: 328 ✓, 2 ✗, 0 ⊘ skipped in 9 tests, 690 s; failed: wap/test_cli_wanted.wap`
- NEWLY FAILING: none (both reds are in the baseline: "wap --sandbox refuses a process", "an error in the debug build mode names its file and line")
- NEW lines: none
- NEWLY PASSING: 1 — "a run whose value is a class holding a function ends well" (test_cli_wanted.wap)
- NOT RUN: test_native.sh (skipped by the runner, see above)
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (wap1-c96f33739d6b7b09, 5.0M)
- Run: ~11.5 minutes
