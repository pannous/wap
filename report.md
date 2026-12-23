# Cloud landing suite: land-cloud-format-in-place-1

## Setup warnings
none

- Branch: land-cloud-format-in-place-1, 78106d963 "chore: cloud run of format-in-place on main"; first parent c1c2dbbf4; origin/main c2cd080be
- Areas: hello cli cli_wanted native format_wanted
- Baseline: 3faa1edeb (25 minutes old) "wap full suite 5060 ✓, 737 ✗ in 473 tests"
- Summary: wap tests: 201 ✓, 6 ✗, 0 ⊘ skipped in 6 tests, 1188 s; failed: wap/test_cli_wanted.wap wap/test_native.sh
- Hello: 11 ✓, 0 ✗ (green)
- NEWLY FAILING: none (all 6 red lines are also red in the baseline)
- NEW lines: none
- NEWLY PASSING: 0
- Red lines (also in baseline): wap --sandbox refuses a process; a whole-number result is the exit status; a run whose value is a class holding a function ends well; an error in the debug build mode names its file and line; C's doubles cross both ways; a standalone wap runs a program and verifies a file with no seed folder beside it (native wap's standalone binary missing in this run; baseline has the same red, with a different line number)
- Native wap built: yes (hello green; no build errors noted)
- Compiler packed: yes (wap1-4b10b83fd2515931, 5.0M)
- Setup: 14 s; run: ~20 minutes
