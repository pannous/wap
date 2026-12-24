# Cloud landing suite: land-cloud-random-items-1

## Setup warnings
none

Branch: land-cloud-random-items-1 e115137e5 "chore: cloud run of random-items on main"; first parent 001579b36; main 9ff0334cd.
Areas asked: effects functions_calls hello indexing_wanted iteration_wanted lists random random_wanted range_page range_wanted ranges reflection_wanted self storage_wanted string_page texts theory_effects 
Areas run: hello self random random_wanted range_page range_wanted ranges lists texts string_page indexing_wanted iteration_wanted functions_calls effects theory_effects reflection_wanted storage_wanted (all 24 test files produced results)
Baseline: 604a88b97 (12 min old): 5344 ✓, 649 ✗, 9 ⊘ in 472 tests (whole suite)
This run: wap tests: 573 ✓, 56 ✗, 1 ⊘ skipped in 24 tests, 561 s
Hello: 11 ✓, 0 ✗ before the run.

NEWLY FAILING: 0 (every ✗ name also red in the baseline)
NEW lines: 0
NEWLY PASSING: 2 (compared by name against the baseline's ✗):
- a range shows as written
- random of a list picks an item

Failing files (all already red in baseline): test_effects_wanted, test_indexing_wanted, test_iteration_wanted, test_lists_wanted, test_random_wanted, test_reflection_wanted, test_storage_wanted, wap/test_effects, wap/test_effects_refusals_wanted, wap/test_indexing_wanted, wap/test_theory_effects, wap/test_theory_effects_wanted.
Native wap built: not reported as failing (hello green). Compiler packed: yes (wap1-7aae44a00936c4fd, 5.3M).
Setup: 15 s. Run: ~9.4 min.
