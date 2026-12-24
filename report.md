# wap landing suite (cloud): land-cloud-final-landed

## Setup warnings
none

Branch: land-cloud-final-landed @ 07b416981 "test: everything approved, inner functions last"; first parent 3d633f4ab; main 0e339ddf4.
Areas asked: (85 areas from the commit's cloud-areas line) / Areas run: all of them (115 test files, none missing, none without a ✓/✗ line). NOT RUN: none.
Baseline: 0deb4518c, 2 hours old: 5397 ✓, 639 ✗, 10 ⊘ in 472 tests (full suite).
This run: wap tests: 2412 ✓, 211 ✗, 1 ⊘ skipped in 115 tests, 3719 s.

NEWLY FAILING (3, compared by test name):
- ✗ test_lists.wap compiled and ran  (result file shows only "ran to its end", no got/expected text; also listed by run.sh as "red and not in test/reds.txt")
- ✗ every headless sample compiles: got .../samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program or in .../wap-seed/lib and its folders  (wap/test_samples.sh)
- ✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: < --- graphics/ez_forest.wap, graphics/meshlet_grid.wap, graphics/tree_study.wap, sound/sound_kick_samples.wap, text/uniscript_text.wap (expected empty)  (wap/test_samples.sh)
(The two samples lines may come from the cloud checkout of the samples repo, not from the branch.)

NEW lines (test files absent from the baseline): none found by name.
Newly passing: the comm count was 430, but that counts the baseline's reds in the 357 test files this areas run did not include; not a per-file figure. The run itself listed 3 "fixed, green now": test_keyword_wanted.wap: Q.methods; wap/test_theory_arithmetic.wap: a list whose type says it holds an item has a position in range; wap/test_theory_verify_wanted.wap: a parameter of a family over a computed index reads its index with the program's functions.
Native wap built: not checked separately (hello green, 11 ✓ in 6 s). Compiler packed: yes (wap1-3471597a068a3106, 5.8M).
Setup: 326 s (toolchain + clone); run: 3719 s = about 62 min.
