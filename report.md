# Cloud landing suite: land-cloud-own-words-2

## Setup warnings
none

- Branch: land-cloud-own-words-2, f3d7e855f "chore: cloud run of own-words on main"; first parent 497c0bf76; main 0e339ddf4
- Areas asked: functions_page own_words samples_lost
- Areas run: functions_page own_words samples_lost (all three have result files)
- Baseline: main test/results.txt at 0deb4518c, 23 minutes old: 5397 ✓, 639 ✗ in 472 tests. It holds no line for these three test files, so every red line below is NEW.
- This run: wap tests: 51 ✓, 2 ✗, 0 ⊘ skipped in 3 tests, 65 s
- NEWLY FAILING (in base): none
- NEW red lines (test file not in the baseline), 2:
  - test_own_words.wap: ✗ test_own_words.wap compiled and ran
  - wap/test_samples_lost.sh: ✗ test_samples_lost.sh ran to its end: got stopped
  - Cause seen in the run log: guarded.sh killed a runaway that took 9.1 GB, past the 9 GB cap (26 processes; the largest, 2.9 GB, was the compiler on gpu_f16.wap). That matches the "got stopped" line; the sandbox's memory limit may be the reason.
- Newly passing: 0
- Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-13efc482df2184b9, 5.3M)
- Setup: 13 s. Run: about 1 min.
