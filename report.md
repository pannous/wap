# Cloud landing suite: land-cloud-generic-methods-1

## Setup warnings
none

- Branch: land-cloud-generic-methods-1, 4d65c6363 "chore: cloud run of generic-methods on main"; first parent 6c9c5e374; origin/main edd3162ee (the trigger named land-cloud-trait-lists-1, but the rule took the newest unclaimed branch)
- Areas: hello generic_fields type_wanted universe_page class_page class_init class_wanted json_class lists storage theory rules functions_calls library self
- Run: wap tests: 1020 ✓, 234 ✗, 1 ⊘ skipped in 49 tests, 1927 s (finished)
- Baseline: f468a201d (2 minutes old, full suite): 5136 ✓, 702 ✗, 8 skipped in 472 tests
- NEWLY FAILING (1): ✗ lib/logic.wap verifies: got verifier exited 1: this list has no item at this place (in wap/test_library.sh; baseline passes it; run.sh lists it as a regression not in test/reds.txt)
- NEW lines: none
- Newly passing: 4: a universe never holds itself; init runs for an instance written in braces; levels do not include each other; wap1 compiles wap's compiler in under two minutes
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (wap1-75e085ee1298644e, 5.0M)
- Setup: 14 s; run: about 32 min
