# Cloud landing suite: land-cloud-number-is-no-text-2

## Setup warnings
none

- Branch: land-cloud-number-is-no-text-2, 1c78e22 "test: areas of number-is-no-text"; first parent f503942; main 5e543b0
- Note: the push that fired the routine was land-cloud-number-is-no-text-1; the newest unclaimed branch was -2, so I ran that.
- Areas: the 69 listed in the tip's cloud-areas line
- Baseline: 49a802c (7 min old): 5204 ✓, 674 ✗, 8 ⊘ in 471 tests
- This run: 1459 ✓, 252 ✗, 0 ⊘ in 69 tests, 1846 s
- Native wap built: hello ran green with the installed toolchain (build log not checked). Compiler packed: yes (wap1-72b373c66280cc34, 5.0M)
- Setup 15 s; run about 31 min

## NEWLY FAILING (all in wap/test_playground.sh)
- ✗ a raylib program paints its frames in the page
- ✗ fetch gives a program the text of a file the page serves
- ✗ the page loads
- ✗ the page's window takes the width a program gives it
- ✗ uniscript is spelled out in the page
(run.txt lists four of these as regressions, red and not in test/reds.txt; likely the headless cloud sandbox has no browser for the page tests, not necessarily a branch regression.)

## NEW: none identified
## NOT RUN: not checked individually
## Newly passing: the comparison counted 426 baseline-only lines, but they come from the ~400 test files this areas run did not include, so it is not meaningful. Two guarded kills (timeouts) occurred during the run.
