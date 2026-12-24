# Landing suite: land-cloud-export-traps-2 (cloud)
## Setup warnings
none
Branch: land-cloud-export-traps-2 @ 47489e3a0 "chore: cloud run of export-traps on main"; first parent dfdb70977; main 0e339ddf4.
(Note: the push that triggered this run, land-cloud-as-marks-type-3, was already claimed/newer-ordered elsewhere; this run took the newest unclaimed branch per the instructions.)
Areas asked: foreign functions_page native samples_lost  — Areas run: functions_page foreign native samples_lost (all four ran)
Baseline: 0deb4518c, 42 minutes old; base: 5397 ✓, 639 ✗ in 472 tests (whole suite).
This run: wap tests: 204 ✓, 3 ✗, 0 ⊘ skipped in 4 tests, 1017 s; failed: wap/test_native.sh wap/test_samples_lost.sh 
NEWLY FAILING:
- ✗ test_samples_lost.sh ran to its end: got stopped  (guarded.sh killed a runaway at 9.1 GB memory cap: gpu_f16.wap compile; test stopped)
Red in both (not new): C's doubles cross both ways (got 2.1); standalone wap runs a program with no seed folder (standalone/wap: No such file).
NEW lines: 0. Newly passing: 0.
Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-b854509b076f4dfc, 5.3M). Run: ~17 min.
