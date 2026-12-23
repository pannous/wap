# Cloud landing suite: land-cloud-format-faults-1

## Setup warnings
none

- Branch: land-cloud-format-faults-1 @ 77fa4caef "chore: cloud run of format-faults on main"; first parent aad181404; origin/main c2cd080be
- Areas: hello format_wanted dsl_page units operators number_wanted self cli native texts
- Baseline: 3faa1edeb (28 min old) full suite: 5060 ✓, 737 ✗, 8 ⊘ in 473 tests
- This run: 438 ✓, 29 ✗, 1 ⊘ skipped in 16 tests, 1367 s
- NEWLY FAILING (by name): 
  - ✗ wap1 compiles wap's compiler in under two minutes: got 135 s CPU, expected under two minutes (timing on the cloud box; baseline had it green)
- Also red and not in test/reds.txt: wap/test_native.sh "C's doubles cross both ways, whatever their bits" (got 2.1) and "a standalone wap runs a program ... no seed folder" (standalone/wap: No such file) — both red in the baseline too, so not new.
- NEW lines: none. Newly passing: not meaningful (baseline covers whole suite; the area run is a subset; 0 verified in ran files).
- Native wap built: yes (hello green, no build error). Compiler packed: yes (wap1-21f8002e73ae58d4, 5.0M). Setup 15 s; run ~23 min.
