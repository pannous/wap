# Landing suite: land-cloud-list-first-1

## Setup warnings
none

- Branch: land-cloud-list-first-1 @ 5353a7b8c "chore: cloud run of list-first on main"; first parent 0ae7c6d1a; origin/main 5c5a5118a
- Areas: the tip's cloud-areas line, minus `any` (no test file test_any.wap / wap/test_any.sh exists; with it run.sh printed "no test of any" and ran nothing). 19 areas run: hello self lists lists_wanted maps_page assignment_page texts multi_value_page records records_used shaders async random functions_page functions_calls type_wanted class_page dynamic
- Baseline: 49a802cfc, 84 minutes old: `wap tests: 5204 ✓, 674 ✗, 8 ⊘ in 471 tests` (full suite)
- This run: `wap tests: 637 ✓, 28 ✗, 1 ⊘ skipped in 24 tests, 390 s`
- hello: 11 ✓, 0 ✗

## NEWLY FAILING (1)
✗ test_records_used.wap compiled and ran
  got: /home/user/wap/test/test_records_used.wap line 7:1: first is a function every program has, line 255 of lists.wap, which takes these types already: give this one another name, or take a type the program declares, `first(s: Ship) := …`: first(xs: list<T>): T := xs#1

(The program defines its own `first`, which the branch's list-first now refuses.)

## NEW lines: 0
## Newly passing: not computed per file for an areas run (baseline lines carry no file); run.txt reports test_lists_wanted "the first item of a split text" fixed, green now.
Other reds (27) are all in the baseline.
- Native wap: no build error seen (hello green). Compiler packed: yes (wap1-0d5037f72ba45bb3, 5.0M). Setup 17 s; run 6.5 min.
