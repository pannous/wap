# Cloud landing suite: land-cloud-silent-landed

## Setup warnings
none

Branch: land-cloud-silent-landed 473c16d7b "test: silent wrong values on the waiting batch"; first parent fcac10328; main b233fa809
Areas asked: c check conditions_forms data data_page dynamic effects effects_refusals_wanted effects_wanted errors guardrails hello law_runs laws_page library markup matching modules native node_wanted nodes proof_page raise rules samples self theory theory_effects theory_statements theory_verify try_wanted unit_page unit_wanted units units_wanted variants variants_named variants_shown 
Areas run: all asked (no missing result files)
Baseline: 0deb4518c, 79 minutes old: wap tests: 5397 ✓, 639 ✗, 10 ⊘ skipped in 472 tests, 3666 s; fai
This run: wap tests: 1622 ✓, 187 ✗, 1 ⊘ skipped in 74 tests, 3643 s; faile

NEWLY FAILING (2, both samples; samples cloned, but the sample files need modules crate/js/cargo not in the Linux seed lib, plus errors.wap):
✗ every headless sample compiles: got /home/user/wap/samples/crates/regex_and_sha2.wap line 1:1: no module crate: neither crate.wap nor crate.warp beside the program or in /home/user/wap/data/wap-tests/wap1-794c80fed6f9d7b4/bin/wap-seed/lib and its folders: #!/usr/bin/env warp
✗ every sample with a kept text prints it: got acceleration/gpu_f16.wap: <  --- 

NEW lines: 0
NEWLY PASSING: 453 (baseline was a whole suite; many files not in this areas run were excluded only if absent from new, so this count includes untested files)

Native wap built: yes (hello green). Compiler packed: yes (5.4M). Setup: 17 s. Run: 61 min.
Note: test_native.sh listed as red not in test/reds.txt: 2 lines (doubles cross both ways; standalone wap with no seed folder).
