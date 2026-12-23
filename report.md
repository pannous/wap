# Cloud landing suite: land-cloud-equal-landed

## Setup warnings
none

- Branch: land-cloud-equal-landed a7600f39c test: strict equality on the proof fix (first parent cf962aea6); main 252f8ea1b
- Areas: hello self check theory equality_page enum_page records json dynamic markup conditions_forms errors class_page lists rules functions_calls
- Baseline: 49a802cfc, 42 min old: wap tests: 5204 ✓, 674 ✗, 8 ⊘ skipped in 471 tests, 5239 s; failed: test_R
- This run: wap tests: 1152 ✓, 226 ✗, 1 ⊘ skipped in 55 tests, 225
- Note: baseline holds no per-file names, so newly passing counts only names green here and red in base.

## Newly failing (1)
✗ wap1 compiles wap's compiler in under two minutes: got 130 s CPU, expected under two minutes
(timing of a cloud host; the run's own regression list also names wap/test_check.wap 'a decision that may fail is checked when the program runs', which is also red in the baseline)

## NEW lines: 0. NOT RUN: none noted.
## Newly passing (3): a number never equals the text spelling it;a universe never holds itself;levels do not include each other
- Native wap built: hello green with the tree's compiler; compiler packed: yes (5.0M). Setup 27 s; areas run ~37 min.
