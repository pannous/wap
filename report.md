# Landing suite: land-cloud-as-marks-type-2

## Setup warnings
none

Areas asked: (none: the cloud-areas line is empty) / Areas run: whole suite (472 tests)
Branch: land-cloud-as-marks-type-2 8a6aa159e "chore: cloud run of as-marks-type on main"; first parent e0b8299f4; main fee40a7e0.
Note: the push that fired this routine was land-cloud-as-marks-type-1; the newest unclaimed branch was type-2, so that is what ran.
Baseline: 594d47733 (57 min old, "chore: wap full suite"): 5334 ✓, 653 ✗, 9 ⊘ in 472 tests, 5097 s.
This run: 5345 ✓, 650 ✗, 9 ⊘ in 472 tests, 6630 s.

NEWLY FAILING (1):
✗ wap1 compiles wap's compiler in under two minutes: got  CPU, expected under two minutes
(A timing check; this run took 6630 s against 5097 s for the baseline, so the machine was probably slower. Not a code regression on its face.)

NEW lines (test file not in baseline): 0
NEWLY PASSING: 4
✗ a function's effects are asked after a statement reading a top-level variable, as wap verify finds
✗ emit-infers-type
✗ for x in [foe("Ann"), friend("Bob"), foe("Cy"), friend("Di")] where it is friend: filtered += x.name
✗ for x in xs where it is friend takes only the friends

Native wap built: yes (no build.log errors). Compiler packed: yes (wap1-9f2e5c7783bbc6c1, 5.3M). Setup: 15 s. Run: about 110 min.
Other: wap/test_samples.sh is red because there is no samples folder in this sandbox.
