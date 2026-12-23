# Landing suite: land-cloud-verdict-landed

## Setup warnings
none

- Branch: land-cloud-verdict-landed, cda427a "test: piped-function and law-verdict-always on main"; first parent 60199cf; main f9b7eb7
- Areas: hello native theory_verify theory_verify_wanted laws_page laws_wanted law_runs subtype_laws proof_page proof_wanted proof_refusals_wanted theory_proof_steps theory_statements theory_logic theory_measures theory_induction theory_arithmetic
- Baseline: 3faa1ed (3 hours old) `wap tests: 5060 ✓, 737 ✗, 8 ⊘ skipped in 473 tests, 4117 s` (whole suite)
- This run: wap tests: 443 ✓, 97 ✗, 0 ⊘ skipped in 19 tests, 1523 s; failed: test_proof_wanted.wap wap/test_native.sh wap/test
- NEWLY FAILING by test name: none (all 97 red lines also red in the baseline)
- NEW lines (file not in baseline): none
- NEWLY PASSING: 0
- run.sh "regressions, red and not in test/reds.txt": wap/test_native.sh: "C's doubles cross both ways, whatever their bits" (got 2.1); "a standalone wap runs a program and verifies a file with no seed folder beside it" (data/wap-tests/<n>/standalone/wap: No such file). Both also red in baseline.
- run.sh "fixed, green now": 3 tests in wap/test_proof_refusals_wanted.wap (a broken law shows its counterexample; a law nobody proved is Tested; an unproven law shows as Unproven)
- NOT RUN: none
- Native wap built: yes (hello green). Compiler packed: yes (wap1-a5f28abbbd098e3c, 5.0M)
- Setup 15 s; run ~25 min (1523 s)
