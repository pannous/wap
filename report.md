INCOMPLETE: enums (the area "enums" has no test: run.sh printed "no test of enums" and ran nothing; I reran the other 15 areas)

# Landing suite: land-cloud-unsettled-shown
## Setup warnings
none

- Branch: land-cloud-unsettled-shown, bcc96bc72 "fix: a list nothing was put in and a call that gives nothing are printed, and shown as the last value"
- First parent: 5969147b9; main: 2faf324f1
- Areas asked: hello self rules theory functions_calls functions_returns events signals markup lists_page conversion interpolation units data channels enums
- Areas run: all but enums (52 test files)
- Baseline: 0deb4518c (2 hours old) full suite: 5397 ✓, 639 ✗ in 472 tests
- This run: wap tests: 957 ✓, 224 ✗, 1 ⊘ skipped in 52 tests, 1236 s
- NEWLY FAILING (by test name vs. baseline): none (0)
- NEW lines (test files absent from baseline): none found
- NEWLY PASSING: 414 by name, but the baseline covers 472 test files and this run only 52, so this number is not a real improvement count (not itemised).
- Reds are in test_channels_wanted, test_conversion_wanted, test_data_wanted, test_markup_wanted and the wap/test_theory* files, all red in the baseline too.
- Samples cloned and present; test_samples.sh was not in the areas.
- Native wap built: hello green (12 ✓), build.log not inspected further.
- Compiler packed: yes (wap1-a5bad58502d1e790, 5.3M)
- Setup: 12 s (toolchain script); run: about 21 min (1236 s)
