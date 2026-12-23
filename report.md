# Landing suite: land-cloud-spaced-units

## Setup warnings
none

- Branch: land-cloud-spaced-units eb46f9468 "chore: areas of dates, units and names"; first parent e86d010f7; main c2cd080be
- Areas: the tip's cloud-areas, minus the names with no test file (unit library_words prelude format warm functions modules use dispatch variables classes enum). The first start aborted on "no test of library_words", so the run was repeated with the valid names only.
- Baseline: 3faa1edeb (20 minutes old): 5060 ✓, 737 ✗ in 473 tests (whole suite)
- This run: 605 ✓, 13 ✗, 3 ⊘ skipped in 36 tests, 330 s
- NEWLY FAILING: none (all 13 red lines are also red in the baseline)
- NEW lines (test files the baseline lacks): none
- NEWLY PASSING: not determinable per file (the baseline lines carry no file); the run shows 13 red, all red in the baseline
- Red files: test_dynamic_wanted, test_list_join_wanted, test_pattern_matching_wanted, test_time_wanted, test_unit_wanted, wap/test_operators_wanted
- Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-634576a66076daf3, 5.0M).
- Setup/hello: about 1317 s total since hello; run: 341 s
- NOT RUN: the 11 area names above that have no test file
