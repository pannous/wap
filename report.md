# Cloud landing suite: land-cloud-wiki-words-1

## Setup warnings
none

- Branch: land-cloud-wiki-words-1, 6b0943836 "chore: cloud run of wiki-words on main"; first parent 4a4a01ba2; main 63e343f8f
- Areas: hello math tables terminal warning_wanted argument_wanted enum_page variants apps/name_matcher apps/recipe_scaler
  (run.sh refuses `apps/name_matcher` and `apps/recipe_scaler` as area names; the two were run as test/apps/*.wap files, which prints no check lines, so they showed red. Area `apps` (which holds them) run separately: 4 ✓, 0 ✗.)
- Baseline: d6f950bdf, 46 minutes old: 5229 ✓, 677 ✗, 8 ⊘ in 471 tests (full suite)
- This run: wap tests: 137 ✓, 17 ✗, 0 ⊘ skipped in 13 tests, 29 s (failing: test_argument_wanted, test_variants, wap/test_warning_wanted; plus the two file-form artefacts above)
- NEWLY FAILING (by test name vs baseline): none. All 15 real ✗ lines are already red in the baseline.
- NEW lines: none
- Newly passing: 0
- NOT RUN: none (apps/name_matcher and apps/recipe_scaler by area name: refused by run.sh, covered by area `apps`)
- Native wap: built/hello green (11 ✓). Compiler packed: yes (wap1-13fb2c89225ca525, 5.0M)
- Setup 11 s; run under 1 minute
