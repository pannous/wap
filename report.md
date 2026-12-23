# Cloud landing suite: land-cloud-comprehension-walks-1

## Setup warnings
none

- Branch: land-cloud-comprehension-walks-1, 815ddfb68, "chore: cloud run of comprehension-walks on main"; first parent 615aeab58; origin/main 5c5a5118a
- Areas: hello for_page for_wanted loops keyword_page plural_page string_page string_wanted lists lists_wanted maps_page functions_page functions_calls rules pga pga_page compress wikipedia
- Baseline: 49a802cfc, 71 minutes old (full suite 5204 ✓, 674 ✗ in 471 tests)
- This run: wap tests: 462 ✓, 17 ✗, 0 ⊘ skipped in 21 tests, 184 s

## NEWLY FAILING (1)
✗ test_functions_calls.wap compiled and ran — the file does not compile: `test/test_functions_calls.wap line 278:30: gcd comes from math or polynomials: write use math or use polynomials`, and `line 317:78: no map takes (list<int>, function); the nearest: map(xs: list<T>, f: (T) -> U) as list<U>, line 150 of lists.wap`. It is not in test/reds.txt.

## NEW lines (test file absent from baseline): none
## NEWLY PASSING: not counted (the baseline holds the whole suite, this run only 19 files); the other 16 red lines (for_wanted, lists_wanted, string_wanted, wikipedia) are also red in the baseline.
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (wap1-d5081ec6c67cbfd7, 5.0M)
- Setup: 23 s; run: about 3 min. Note: test_wikipedia needs stream.wikimedia.org, which this sandbox blocks (HTTP 403).
