# Cloud landing suite: land-cloud-playground-memory

## Setup warnings
none

- Branch: land-cloud-playground-memory 06171b9c4 "fix: fields painted in the page show their picture after the pane resized, and wait for the GPU, whose work piled up without end"
- First parent: f40f69eeb; origin/main: 252f8ea1b
- Areas: playground
- Baseline: aa150b6d9, 2 hours ago (chore: wap full suite 5192 ✓, 674 ✗, 8 ⊘ in 471 tests). It holds no result lines for wap/test_playground.sh, so the whole file counts as NEW.
- This run: wap tests: 2 ✓, 6 ✗, 0 ⊘ skipped in 1 tests, 48 s; failed: wap/test_playground.sh
- Hello: green (11 ✓). Native wap: built / not reported failing. Compiler packed: yes (wap1-f561114f8546161d, 5.0M)
- Setup 22 s; run under 1 min.

## Newly failing
none comparable (no baseline lines for this file)

## NEW (wap/test_playground.sh: 6 red; 5 are listed as regressions, not in test/reds.txt)
✗ the page's window takes the width a program gives it: got , expected window 320 by 480
✗ a raylib program paints its frames in the page: got 0, expected 1
✗ fetch gives a program the text of a file the page serves: got 0, expected 1
✗ uniscript is spelled out in the page: got , expected α 𝔄
✗ the page loads: got 0, expected 1
✗ a program over the page's memory limit is stopped, the page usable after it: got 0, expected 1

Note: the run printed "ls: cannot access 'samples/*/*.wap'": the samples folder is absent in this checkout. The page-loading reds ("the page loads", the raylib, fetch, uniscript, window and memory-limit tests) may be a cloud environment limit (no web view/GPU) rather than a regression of this branch.

## Newly passing
0
