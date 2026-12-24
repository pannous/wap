# Landing suite: land-cloud-wordlaw-landed

## Setup warnings
none

- Branch: land-cloud-wordlaw-landed, 8febb48af "test: the wider areas of the word and law landings"; first parent 4cf779c92; main 4cf779c92
- Areas asked: binding check class_page conditions_forms dsl_page dynamic effects errors errors_wanted functions_calls guardrails hello law_runs laws_page library modules modules_wanted music proposition_refusals_wanted rules standard_library subtype_page tasks theory theory_arithmetic theory_connectives theory_effects theory_elaborate theory_induction theory_logic theory_statements theory_subtypes theory_verify time_wanted units usage words_without_use 
- Areas run: all of them (every asked area has a result file)
- Baseline: 02fa92914 (14 minutes old at the run) — wap tests: 5285 ✓, 664 ✗, 9 ⊘ skipped in 471 tests, 5606 s; fail
- This run: wap tests: 1404 ✓, 247 ✗, 0 ⊘ skipped in 66 tests, 1939 s; faile
- NEWLY FAILING: 0 (by test name, against the baseline's files)
- NEW lines (file not in baseline): 0
- NEWLY PASSING: 415 (names in baseline red, not red now); the baseline covers the whole suite, so many are "wanted" files red there and the same here only if listed; first 20:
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
✗ ?: keeps a value that is there
✗ ?: takes the default to the right of an absent value
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (build.tar.xz, 5.2M)
- Setup: 30 s; run: about 32 minutes (1939 s)
- Note: summary.txt lists a "regressions, red and not in test/reds.txt" entry: wap/test_effects.wap "a function's effects are asked after a statement reading a top-level variable, as wap verify finds"; also wap/test_guardrails.wap boxed-any, emit-infers-type (these are red in the run; not newly failing against test/results.txt baseline).
