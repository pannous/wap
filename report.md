# Cloud landing suite: land-cloud-own-words-1

## Setup warnings
none

- Branch: land-cloud-own-words-1 b9a33a6b1 "chore: cloud run of own-words on main"; first parent 497c0bf76; origin/main b233fa809
- Areas asked: effects functions_calls functions_page lambda_page library_names_wanted own_words rules types_own use_page 
- Areas run: own_words functions_page functions_calls lambda_page use_page library_names_wanted types_own rules effects (all asked areas have result files; effects also ran wap/test_effects and test_effects_refusals_wanted)
- Baseline: 0deb4518c, 23 minutes old (full suite, 5397 ✓, 639 ✗ in 472 tests)
- Summary: wap tests: 341 ✓, 21 ✗, 0 ⊘ skipped in 12 tests, 318 s; failed: test_effects_wanted.wap test_own_words.wap wap/test_effects.wap wap/test_effects_refusals_wanted.wap 
- Baseline summary: wap tests: 5397 ✓, 639 ✗, 10 ⊘ skipped in 472 tests, 3… (whole suite)
- NEWLY FAILING (1): ✗ test_own_words.wap compiled and ran  (the file does not compile/run; it is also listed by the run as a regression not in test/reds.txt)
- NEW lines (file absent from baseline): none
- NEWLY PASSING: none within the areas that ran
- Native wap built: yes (hello green, 11 ✓ in 7 s). Compiler packed: yes (wap1-13efc482df2184b9, 5.3M)
- Setup: 17 s. Run: about 5 minutes (318 s).
- Other reds (effects_wanted, wap/test_effects, effects_refusals_wanted) were already red in the baseline.
