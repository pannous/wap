# Cloud landing suite: land-cloud-number-is-no-text-1

## Setup warnings
none

- Branch: land-cloud-number-is-no-text-1 @ 5ff3c762d "test: areas of number-is-no-text"; first parent e57a6fe46; main 5e543b0df
- Areas: the 59 listed in the tip's cloud-areas line (68 test files ran)
- Baseline: 49a802cfc (3 minutes old at fetch): 5204 ✓, 674 ✗, 8 ⊘ in 471 tests (whole suite)
- This run: wap tests: 1430 ✓, 248 ✗, 0 ⊘ skipped in 68 tests, 1666 s
- Finished: yes (summary line printed). NOT RUN: none found.
- Baseline lines carry no file name, so comparison is by test name over the whole baseline.

## NEWLY FAILING (1)
✗ test_equality_page.wap compiled and ran — /home/user/wap/test/test_equality_page.wap line 45:1: alike is a function every program has, line 50 of traits.wap, which takes these types already: give this one another name, or take a type the program declares, `alike(s: Ship) := …`: alike(x: any, y: any) := x == y
(run.sh also lists it as a regression: red and not in test/reds.txt)

## NEW lines: 0 by name (all other red names exist in baseline)
## Newly passing: 3
=== leaves the class's own == out
a universe never holds itself
levels do not include each other
(run.sh: "test_equality_wanted.wap: === leaves the class's own == out" fixed, green now)

- Native wap built: yes (no build error noted; hello green, 11 ✓)
- Compiler packed: yes (wap1-72b373c66280cc34, 5.0M)
- Setup: 13 s; hello 6 s; run 27 min
- One test process was OOM/killed mid-run (line 278 Killed) and restarted by the runner.
