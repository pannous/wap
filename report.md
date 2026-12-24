# Cloud run: land-cloud-unicode-cases-2

## Setup warnings
none

- Branch: land-cloud-unicode-cases-2 @ 3d112bbec "chore: cloud run of unicode-cases on main"; first parent 1826712d3; main c0f22ad64
- Areas asked: data_page effects errors functions_page regex rules string_page string_wanted texts theory_effects types unicode uniscript 
- Areas run: the same (25 test files ran, all have results)
- Baseline: main test/results.txt, 604a88b97 (51 minutes old): 5344 ✓, 649 ✗, 9 ⊘ in 472 tests (full suite)
- This run: wap tests: 564 ✓, 39 ✗, 0 ⊘ skipped in 25 tests, 445 s
- NEWLY FAILING: none (all 39 red lines are also red in the baseline, by test name)
- NEW lines (file absent from baseline): none
- NEWLY PASSING: 1 (see below)
- Run's own note: "fixed, green now": test_string_wanted.wap "upper knows all of Unicode"; "regressions, red and not in test/reds.txt": test_uniscript.wap "compiled and ran" (also red in baseline)
- Native wap built: hello ran green (11 ✓, 0 ✗)
- Compiler packed: yes (wap1-83f24cb44cebdac8, 5.3M)
- Setup: about 7 min including toolchain; run 7.5 min (445 s)
