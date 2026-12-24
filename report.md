# Cloud landing suite: land-cloud-tasks-at-once-6

## Setup warnings
none

- Branch: land-cloud-tasks-at-once-6, 5dccc246d "test: tasks at once with the samples"; first parent 589d59aef; main 0e339ddf4
- Areas asked: certificates channels functions_calls hello law_runs samples shared tasks
- Areas run: the same (hello, tasks, channels, shared, law_runs, certificates, functions_calls, samples)
- Baseline: 0deb4518c, 72 minutes old, "wap full suite 5397 ✓, 639 ✗ in 472 tests" (baseline holds no test_samples.sh result)
- This run: wap tests: 211 ✓, 5 ✗, 0 ⊘ skipped in 10 tests, 2120 s; failed: test_channels_wanted.wap wap/test_samples.sh
- NEWLY FAILING (vs baseline by name): none among the test_*.wap files (the 3 red lines of test_channels_wanted.wap are red in the baseline too)
- NEW (file not in baseline), wap/test_samples.sh, 2 lines:
  - ✗ every headless sample compiles: got /home/user/wap/samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program or in .../bin/wap-seed/lib and its folders: #!/usr/bin/env warp
  - ✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: <  ---
  (both listed by the run as "red and not in test/reds.txt")
- Newly passing: 0 (samples cloned from pannous/samples at its head)
- Native wap built: yes (hello green); compiler packed: yes (/tmp/build.tar.xz, 5.7M)
- Setup 17 s; hello 7 s; run 2120 s (~35 min)
- NOTE: this run also claimed land-cloud-as-marks-type-5 by mistake (cloud-claim exists, no results); land-cloud-spaced-landed was claimed by another run concurrently.
