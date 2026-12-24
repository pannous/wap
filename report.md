INCOMPLETE: native (test_native.sh not run: the harness skipped it, nothing under its watched paths changed since origin/main)

# Landing suite: land-cloud-export-traps-1

## Setup warnings
none

- Branch: land-cloud-export-traps-1 @ be53afd90 "chore: cloud run of export-traps on main"; first parent dfdb70977; origin/main 0deb4518c
- Areas asked: cli debug foreign functions_page functions_wanted markup modules native playground rules
- Areas run: cli debug foreign functions_page functions_wanted markup modules playground rules (hello too)
- NOT RUN: native
- Baseline: 0deb4518c (15 min old), full suite: 5397 ✓, 639 ✗ in 472 tests (not comparable in totals; areas run only)
- This run: wap tests: 303 ✓, 19 ✗, 1 ⊘ skipped in 14 tests, 404 s; failed: test_functions_wanted.wap test_markup_wanted.wap wap/test_cli_wanted.wap wap/test_modules.wap wap/test_modules_wanted.wap 
- NEWLY FAILING (by test name, vs baseline for the same files): none (18 distinct red names, all already red in baseline)
- NEW lines (files absent from baseline): none checked beyond the above; test_hello.sh is extra
- Newly passing: the name comparison is not file-restricted, so its count is unreliable; the run printed "fixed, green now: wap/test_playground.sh: the page loads"
- Native wap built: yes (hello green, 11 ✓, 6 s)
- Compiler packed: yes (wap1-b854509b076f4dfc, 5.3M)
- Setup: 14 s; run: ~7 min
