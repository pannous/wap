# Cloud landing suite: land-cloud-inner-function-calls-itself-2

## Setup warnings
none

Branch: land-cloud-inner-function-calls-itself-2, b143b1a9e test: areas of inner-function-calls-itself, first parent 4960d3b67, main 438233028
Areas asked: class_page closure_page collections dynamic errors functions functions_calls functions_page functions_returns hello lambda_page library markup matching optional_page overloading records rules self theory theory_arithmetic theory_connectives theory_connectives_wanted theory_effects theory_effects_wanted theory_elaborate theory_elaborate_wanted theory_excluded_middle_wanted theory_induction theory_logic theory_measures theory_measures_wanted theory_nested theory_overloads theory_prelude_checked theory_prelude_checked_wanted theory_prelude_numbers theory_proof_steps theory_quotients_wanted theory_recursors_wanted theory_statements theory_statements_wanted theory_subtypes theory_subtypes_wanted theory_untyped theory_values theory_verify theory_verify_wanted 
Areas run: all asked (every one has a result file with ✓/✗ lines)
Baseline: 1a5c8e5cb (37 minutes old): wap tests: 5358 ✓, 649 ✗, 10 ⊘ skipped in 472 tests, 3448 s; fai
This run: wap tests: 1195 ✓, 237 ✗, 1 ⊘ skipped in 61 tests, 2241 s

NEWLY FAILING: 0
NEW (file not in baseline): 0
NEWLY PASSING: 411 (baseline red lines of files outside the asked areas are counted here; compare only asked areas). First 20:
✗ ! Pure on an untyped function nothing calls is checked at each type its body takes
✗ ! Pure stands in the signature after the result type
✗ # sets a character safely
✗ $0 and $1 are a block's positional parameters
✗ & between two functions composes them in reading order
✗ &f passes a function
✗ (f|g)(x) is g(f(x))
✗ --no-hints shows warnings from weak up
✗ --warnings=severe shows only severe warnings
✗ 0.1f + 0.2 ≈ 0.30000000000000004
✗ 0.3̅ * 3
✗ 10%
✗ 3 .* 3
✗ 3 is an int
✗ 3 times a text repeats it
✗ 3½
✗ 50 % of 200
✗ := with a pipe of functions binds their composition
✗ < with a condition makes a new type of the values that meet it
✗ ?. reads the property of a value that is there

Remaining reds are in *_wanted files, theory files, records, dynamic, errors, markup, matching, functions_wanted, overloading_wanted, all also red in baseline.
Native wap built: yes (hello green, 11 ✓). Compiler packed: yes (wap1-c9c363b53fe8adbd, 5.3M).
Run: 37 minutes (2241 s); total incl. setup: 44 min
