# Cloud landing suite: land-cloud-piped-function-1

## Setup warnings
none

- Branch: land-cloud-piped-function-1, e153b8ace "chore: cloud run of piped-function on main"; first parent 361a11db6; main c2cd080be
- Areas: hello cli cli_wanted native self texts functions_calls lambda_page system. `system` does not exist ("no test of system"), so the first run aborted at once. The run was repeated without `system`, and everything below is that repeat.
- Baseline: 3faa1edeb, 27 minutes old: 5060 ✓, 737 ✗ in 473 tests (a full-suite run, so only the matching test files count)
- This run: wap tests: 367 ✓, 7 ✗, 1 ⊘ skipped in 10 tests, 824 s
- Hello: green (11 ✓). The native wap build was not checked. Compiler packed: yes (build.tar.xz, 5.0M). Setup: 23 s.

## NEWLY FAILING (1)
✗ a program that is a function takes the result piped into it: got hint: line 1:1: square comes from math: write use math (test/wap/test_native.sh)

## Other red lines (also red in the baseline, or the baseline holds no line for them)
- wap --sandbox refuses a process: got 0, expected 1
- wap format writes a file's canonical layout in place: got "x=1+2\n", expected "x = 1 + 2\n"
- a run whose value is a class holding a function ends well: got 1, expected 0
- an error in the debug build mode names its file and line: got no, expected yes
- C's doubles cross both ways, whatever their bits: got 2.1…
- a standalone wap runs a program and verifies a file with no seed folder beside it: …/standalone/wap: No such file or directory (the run script itself, test_native.sh line 357)

run.sh listed 3 test_native.sh lines as regressions, red and not in test/reds.txt: C's doubles, a program that is a function takes the result piped into it, and the standalone wap.
Newly passing: not meaningful for an areas run (the comparison was made against a baseline that holds all files).
