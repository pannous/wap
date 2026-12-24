# Cloud landing suite: land-cloud-earlier-landed

## Setup warnings
none

- Branch: land-cloud-earlier-landed at 23d0e8ae7 "test: fields naming earlier fields, on the waiting batch"; first parent 7a9a1748e; main 2faf324f1
- Areas asked: calls check check_wanted class_init class_page class_wanted conditions_forms constructor_wanted dsl_page dynamic effects erasure errors errors_wanted feeds fields_wanted final_wanted guardrails hello keyword_wanted lambda_page law_runs laws_page laws_wanted lists optimize optional_page optional_wanted proof_page proof_refusals_wanted proof_wanted records records_used rules samples self string_page subtype subtype_laws subtype_lists_wanted subtype_page subtype_wanted theory theory_elaborate theory_induction theory_logic theory_measures theory_nested theory_statements theory_subtypes theory_subtypes_wanted theory_values theory_verify type_page type_wanted typed_rules types types_letter types_own unit_page 
- Areas run: all asked (60 areas; none missing)
- Baseline: 0deb4518c, 2 hours old (full suite): wap tests: 5397 ✓, 639 ✗, 10 ⊘ skipped in 472 tests, 3666 s
- This run: wap tests: 1684 ✓, 231 ✗, 1 ⊘ skipped in 89 tests, 3206 s
- Native wap built: yes (hello green, 11 ✓); compiler packed: yes (wap1-5a8da8e354d69eb1, 5.4M)
- Setup: 17 s; run: 53 min (3206 s in the summary)
- Samples cloned: yes

## NEWLY FAILING (3, by name, vs the whole-suite baseline)
- ✗ an overload writing more structure is more specific: T? beats T: same(maybe, maybe)
- ✗ every headless sample compiles
- ✗ every sample with a kept text prints it

Details: 
- test_calls "T? beats T: same(maybe, maybe)": got "any", expected "optional" (the baseline had it green).
- test_samples.sh "every headless sample compiles": got samples/crates/regex_and_sha2.wap: no module crate (crate.wap / crate.warp not found beside the program or in the seed lib).
- test_samples.sh "every sample with a kept text prints it": got acceleration/gpu_f16.wap: <  --- (diff output).
The baseline holds no test_samples.sh lines, so those two are NEW (2 in wap/test_samples.sh) and may be environment (Linux cloud) reds rather than regressions.

## NEWLY PASSING
Not meaningful as a count for an areas run: ~409 baseline reds are absent here, mostly from tests outside the asked areas. The run's own "fixed, green now" list: wap/test_theory_arithmetic.wap "a list whose type says it holds an item has a position in range".

Regressions per the run (red and not in test/reds.txt): the 3 above.
