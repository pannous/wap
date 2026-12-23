# Cloud landing suite: land-cloud-late-variable-types

## Setup warnings
none

- Branch: land-cloud-late-variable-types, 247d0d5cc, "test: cloud run" (tip; cloud-areas line given)
- First parent: 1b904beb2; main: 6622eef8b
- Areas: hello app apps dev dev_wanted app_wanted functions_calls functions_returns calls global_write variable_page variable_wanted use_page use_wanted types type_wanted rules markup signals router html time file os json yaml units cron timers records_used element_wise charged_page theory (76 test files)
- Baseline: 3faa1edeb, 2 hours old, "5060 ✓, 737 ✗ in 473 tests" (whole suite)
- This run: wap tests: 948 ✓, 249 ✗, 0 ⊘ skipped in 76 tests, 1713 s

## NEWLY FAILING (1)
- ✗ test_functions_calls.wap compiled and ran — compile error: test/test_functions_calls.wap line 107:98: "this call runs code that reads LATE_MARKS before the statement that gives it its value: give LATE_MARKS its value before this call runs" (check("a function giving an int or a text fits a function giving any: text(run_a …). Also hint at line 278:30: gcd comes from math or polynomials.

## NEW lines (test files absent from baseline): none seen
## NOT RUN: none (78 result files for 76 tests)
## NEWLY PASSING: 4 verified in this run's files (baseline red, now green): a duration in another unit; a universe never holds itself; in places an instant in a zone; levels do not include each other
(The baseline has no per-file split, so the raw comm count of 487 includes files outside the areas.)

Native wap built: hello ran green (no build.log errors noted). Compiler packed: yes (wap1-b514f0a6d4df294a, 5.0M). Setup 23 s; run about 29 min.
