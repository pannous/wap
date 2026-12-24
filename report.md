# Landing suite: land-cloud-last-landed a8f5ce952

## Setup warnings
none

- Branch: land-cloud-last-landed, a8f5ce952 "test: spaced calls by one rule and the tools fix, on everything approved"; first parent c1caf0baf; main 2faf324f1.
  (The push that fired this run was land-cloud-less-matching-3; per the instructions the newest unclaimed land-cloud-* branch, land-cloud-last-landed, was taken.)
- Areas asked: 62 areas from the commit's cloud-areas line (hello self samples rules dynamic … job_slot). Areas run: 106 test files, which run.sh expanded from them (more than the 62 names; my name-to-file check by `test_<area>` does not map 1:1, so I did not call any area missing).
- Baseline: 0deb4518c, 2 hours old, full suite: 5397 ✓, 639 ✗ in 472 tests.
- This run: wap tests: 2355 ✓, 213 ✗, 1 ⊘ skipped in 106 tests, 4216 s (run ≈ 70 min).
- Native wap built: yes. Compiler packed: yes (wap1-dec89d23330d5544, 5.8M). Setup: 17 s (toolchain); hello green (11 ✓).

## NEWLY FAILING (6, by test name)
- ✗ an overload writing more structure is more specific: T? beats T: same(maybe, maybe): got "any", expected "optional"  (test_calls.wap)
- ✗ test_lists.wap compiled and ran
- ✗ C calls back a function of the program the native wap runs: got typing holds no definition for this record: the pipeline lost it: "178#656 word"
- ✗ C calls back the export of a module the program uses: got typing holds no definition for this record: the pipeline lost it: "178#656 word", expected 1 2 3
- ✗ every headless sample compiles: got samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program … (samples-environment, probably cloud-only)
- ✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: < --- … (samples; probably environment)
Also red in test/wap/test_native.sh: "a standalone wap runs a program and verifies a file with no seed folder beside it" (run.txt lists it as a regression not in test/reds.txt).

NEW lines (test file not in baseline): none identified.
NEWLY PASSING: 62 of the baseline's reds pass here (e.g. 3 is an int; 3 times a text repeats it; Q.methods; `other` stands for the cases left out; a bottom of zero is refused; a call no declaration fits names why each does not; a hex value equals its number; a list a block ends in is its content in order; …). The baseline is the full suite so many baseline reds are simply not in this areas run.
