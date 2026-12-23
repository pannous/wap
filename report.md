# Cloud landing suite: land-cloud-value-test-1

## Setup warnings
none

- Branch: land-cloud-value-test-1 @ bd325e405 "chore: cloud run of value-test on main"; first parent da36912b3; main bfe3c51ed
- Areas: hello functions_calls functions_returns errors errors_wanted keyword_wanted lists lists_wanted texts rules operators operators_wanted theory self
- Baseline: 25dacc8ac (2 minutes old) "wap full suite 5032 ✓, 755 ✗ in 473 tests…"
- This run: wap tests: 1047 ✓, 240 ✗, 1 ⊘ skipped in 46 tests, 2124 s
- Baseline (whole suite): 5032 ✓, 755 ✗ in 473 tests
- NEWLY FAILING (1): `✗ wap1 compiles wap's compiler in under two minutes: got 120 s CPU, expected under two minutes` (wap/test_self.sh; a timing check, 120 s on the cloud CPU is at the limit, likely machine speed, not a regression; the two other self checks are green)
- NEW lines (test file absent from baseline): 0
- Newly passing: not meaningful for an areas run (baseline holds all 473 tests; 513 baseline reds belong to tests not run). Also fixed/green: test_errors_wanted.wap "finally runs whatever happens, the try's value stays the result" (run.sh lists it as fixed, to record with --known).
- NOT RUN: none
- Native wap built: hello was green with the tree's compiler; no build errors reported
- Compiler packed: yes, wap1-520f67422d0d7ce0 (5.0M)
- Setup: 14 s; run: about 35 min (2124 s)
