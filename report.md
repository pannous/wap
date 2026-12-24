# Cloud landing suite: land-cloud-less-matching-3

## Setup warnings
none

- Branch: land-cloud-less-matching-3 037e2baf9 "chore: cloud run of less-matching with the samples"; first parent 2e821519d; main 2faf324f1
- Areas asked: samples_lost rules matching matching_lists pattern_matching_page conversion conversion_page typed_rules
- Areas run: all asked (12 tests); samples_lost ran only partly (killed by guarded.sh)
- Baseline: 0deb4518c 51 min old: 5397 ✓, 639 ✗ in 472 tests (whole suite)
- This run: 241 ✓, 14 ✗ in 12 tests, 229 s
- NEWLY FAILING (by name): none among tests the baseline holds. NEW (baseline holds no test_samples_lost): 2 lines in wap/test_samples_lost.sh:
  - ✗ test_samples_lost.sh exited 137
  - ✗ test_samples_lost.sh ran to its end: got stopped after 0 minutes, guarded.sh: killed a runaway: it took 9.4 GB, past the cap of 9 GB (23 processes; largest 3.1 GB)
- Other 12 reds are in test_conversion_wanted / test_matching_wanted, all present in baseline.
- Newly passing: 0 (in these areas)
- Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-f65079c944a4c217, 5.4 MB)
- Setup 15 s; run about 4 min
