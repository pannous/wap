# Cloud landing suite: land-cloud-spaced-landed

## Setup warnings
none

- Branch: land-cloud-spaced-landed ece7808f2 "test: spaced calls on everything approved"; first parent 508b0885f; main 0e339ddf4
- Areas asked: block_wanted call_wanted calls calls_spaced charged_wanted class_page closure_page conditions_forms dsl_page dynamic effects errors errors_wanted functions functions_calls functions_library functions_wanted guardrails hello hex_wanted it_page it_wanted keyword_wanted lambda_page lambda_wanted law_runs laws_page library lists lists_wanted loops markup markup_wanted matching matching_lists number_page number_wanted numbers operator_page operator_wanted operators optional_page overloading rules samples self signal_wanted signals string_page string_wanted theory theory_verify type_page types unit_page units 
- Areas run: block_wanted call_wanted calls calls_spaced charged_wanted class_page closure_page conditions_forms dsl_page dynamic dynamic_wanted effects effects_refusals_wanted effects_wanted errors errors_wanted functions functions_calls functions_library functions_page functions_returns functions_wanted guardrails hello hex_wanted it_page it_wanted keyword_wanted lambda_page lambda_wanted law_runs laws_page library library_names_wanted lists lists_page lists_wanted loops markup markup_wanted matching matching_lists matching_wanted number_page number_wanted numbers numbers_written operator_page operator_wanted operators operators_wanted optional_page overloading overloading_wanted rules samples self signal_wanted signals string_page string_wanted theory theory_arithmetic theory_connectives theory_connectives_wanted theory_effects theory_effects_wanted theory_elaborate theory_elaborate_wanted theory_excluded_middle_wanted theory_induction theory_logic theory_measures theory_measures_wanted theory_nested theory_overloads theory_prelude_checked theory_prelude_checked_wanted theory_prelude_numbers theory_proof_steps theory_recursors_wanted theory_statements theory_statements_wanted theory_subtypes theory_subtypes_wanted theory_untyped theory_values theory_verify theory_verify_wanted type_page types types_letter types_own unit_page units units_wanted 
- Baseline: 0deb4518c (2 hours old, full suite): wap tests: 5397 ✓, 639 ✗, 10 ⊘ skipped in 472 tests, 3
- This run: wap tests: 2129 ✓, 209 ✗, 1 ⊘ skipped in 100 tests, 3782 s; failed: test_b
- Native wap built: yes (tree's wap1 built from seed). Compiler packed: yes (build.tar.xz 5.8M). Setup ~ 5 min; run ~63 min.
- Note: the baseline covers the whole suite, so the newly-passing count (433) mostly counts files not run; not meaningful.

## NEWLY FAILING (4)
✗ an overload writing more structure is more specific: T? beats T: same(maybe, maybe)
✗ every headless sample compiles
✗ every sample with a kept text prints it
✗ test_lists.wap compiled and ran
Full text:
- an overload writing more structure is more specific: T? beats T: same(maybe, maybe): got "any", expected "optional"
- every headless sample compiles: samples/crates/regex_and_sha2.wap: no module crate (crate.wap/crate.warp not found beside program or in seed lib) — probably cloud sandbox/samples clone
- every sample with a kept text prints it: got acceleration/gpu_f16.wap: <  ---  (likely sandbox: no GPU)
- test_lists.wap compiled and ran

NEW lines: none noted
