# Cloud landing suite: land-cloud-round-places-1

## Setup warnings
none

- Branch: land-cloud-round-places-1, c2fdda9a5, "chore: cloud run of round-places on main"; first parent 93d860c3f; main 3d10514f5
- Areas: hello functions_page math numbers exact number sound pga prelude functions library
- NOT RUN: prelude (run.sh: "no test of prelude"; the first attempt stopped there, so the area was dropped and the run restarted without it)
- Baseline: 49a802cfc (8 minutes old, full suite): 5204 ✓, 674 ✗, 8 ⊘ in 471 tests
- This run: wap tests: 620 ✓, 25 ✗, 3 ⊘ skipped in 21 tests, 461 s; failed: test_functions_wanted.wap test_number_wanted.wap
- NEWLY FAILING: none (all 25 red lines also red in the baseline, compared by test name)
- NEW lines (test file not in baseline): 0 detected (results lines carry no file name, so compared by name only)
- NEWLY PASSING: not determinable per file (lines carry no file name); no baseline red of the ran files became green by name that I could attribute
- Native wap built: yes (hello green in 7 s; the toolchain script's output had no build errors)
- Compiler packed: yes (wap1-e62d1e7084aaf61f, 5.0M)
- Setup: 27 s; run: 461 s (7.7 min)
