# Cloud landing suite: land-cloud-shader-words-1

## Setup warnings
none

- Branch: land-cloud-shader-words-1 7675db6 "chore: cloud run of shader-words on main"; first parent 7e52759; main 88c1495
- Areas: hello types use_page wgsl shaders markup drawing samples dsl_page records signals json library self
- Baseline: aa150b6 (2 hours ago) "chore: wap full suite": wap tests: 5192 ✓, 674 ✗, 8 ⊘ skipped in 471 tests, 50 (whole suite)
- This run: wap tests: 432 ✓, 13 ✗, 1 ⊘ skipped in 23 tests, 1190 s; failed: test_markup_wanted.

## NEWLY FAILING
- ✗ wap1 compiles wap's compiler in under two minutes (test_self.sh: took 562 s on this cloud machine; timing, likely a machine-speed effect, not a code regression; the baseline's self test passed or was not red)
- Every other red line (11 names: markup/signals DSL page lines in test_markup_wanted.wap and wap/test_records.wap, plus 'no samples folder') is also red in the baseline.
- wap/test_samples.sh: no samples folder at /home/user/wap/samples (the samples repository is not linked in the cloud), so the samples test did not test anything.
## NEW lines (test file not in baseline): none found
## NEWLY PASSING: not computed per file (baseline is the whole suite); no name on the base side was checked for the ran files.
## NOT RUN: none (all 23 tests have result files)

- Native wap built: hello was green with the tree's compiler; no native build-error was noted.
- Compiler packed: yes, wap1-1d9576afc110f726, /tmp/build.tar.xz 5.0M
- Setup: 18 s; run: about 20 min (1190 s)
