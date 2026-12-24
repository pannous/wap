# Cloud landing suite: land-cloud-rename-linked-3

## Setup warnings
none

- Branch: land-cloud-rename-linked-3 @ 651c74322 "test: rename through a linked folder with the samples"; first parent 3f285d598; main 0e339ddf4
- Areas asked: hello files proof_refusals_wanted samples
- Areas run: hello files proof_refusals_wanted samples (4 test files, all with results)
- Baseline: 0deb4518c (59 min old) — 5397 ✓, 639 ✗ in 472 tests (full suite)
- This run: wap tests: 50 ✓, 11 ✗, 0 ⊘ skipped in 4 tests, 1495 s
- Native wap built: yes (tree's compiler wap1-651497d5914ce60f built; hello 11 ✓). Compiler packed: yes (5.3M). Setup 15 s; run about 25 min.

## NEWLY FAILING (test_samples.sh, by name)
These two are not in the baseline by name; the baseline's only samples line was "no samples folder", so they come from samples being present for the first time, not from a regression visible by diff:
- ✗ every headless sample compiles: got .../samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program or in .../bin/wap-seed/lib and its folders
- ✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: < ...

## NEW lines
none besides the above. proof_refusals_wanted's 9 red lines are all already red in the baseline. 0 newly passing in files that ran, except the baseline's "no samples folder" line (1).
