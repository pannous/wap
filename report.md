# Cloud landing suite: land-cloud-type-named-methods-1

## Setup warnings
none

- Branch: land-cloud-type-named-methods-1, a662f4d97 "chore: cloud run of type-named-methods on main"; first parent 617c56439; main f468a201d
- Areas: hello class_page class_init class_wanted keyword_page functions_calls lists list generic_fields texts json storage markup rules library self
- Baseline: f468a201d, 26 minutes old (full suite: 5136 ✓, 702 ✗, 8 skipped in 472 tests)
- This run: wap tests: 814 ✓, 25 ✗, 1 skipped in 26 tests, 1105 s; failed: test_class_wanted.wap test_list_join_wanted.wap test_lists_wanted.wap test_markup_wanted.wap test_storage_wanted.wap

## NEWLY FAILING (1)
✗ class Box { v: int; double := v * 2 }: got line 9:21: a class member is a field, `name: type` (`addresses: list<text>`) or `name = default`, or a method `name(…) := …`: class Box { v: int; double := v * 2 }, expected it compiles
(file: test_class_wanted.wap; this is the type-named-methods feature under test: a method written `double := v * 2` without parentheses is refused.)

## NEW lines (file absent from baseline): 0
## NEWLY PASSING: not determined (the baseline results are not split by file, so an areas run cannot be compared on passes; 24 of the 25 red lines are also red in the baseline)
- Native wap built: yes (the tree's compiler built via hello, 11 ✓)
- Compiler packed: yes (wap1-546662cd2ac7555d, 5.0M)
- Setup: 16 s; run: about 18.5 min (1105 s)
