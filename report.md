# Landing suite report: land-cloud-enum-no-case-1

## Setup warnings
none

- Branch: land-cloud-enum-no-case-1, 1fccbaa04 "chore: cloud run of enum-no-case"; first parent 51c5013d0; origin/main 3e738b385
- Areas: hello self enum_page enum_wanted variants records matching theory theory_elaborate (44 test files)
- Baseline: d6f950bdf (2 hours old, full suite): wap tests: 5229 ✓, 677 ✗, 8 ⊘ skipped in 471 tests, 37
- This run: 612 ✓, 214 ✗, 1 ⊘ skipped in 44 tests, 1541 s (about 26 min)
- Newly failing: 0 (every red line of this run is also red in the baseline, compared by test name)
- NEW lines (failing, in no baseline file): 0
- Newly passing: 2 (a universe never holds itself; levels do not include each other)
- NOT RUN: none
- Native wap built: yes (hello green, no build errors)
- Compiler packed: yes (build.tar.xz, 5.0M)
- Setup: 14 s
- Note: the 214 reds are the failing tests of the theory, matching_wanted, variants and records files, and match the baseline.
- Note: the first run.sh was still running when a second start was attempted; the second refused, and the first finished normally.
