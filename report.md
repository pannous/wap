INCOMPLETE: names named_patterns maps format (no such test area exists in the tree; the first run refused with "no test of names", so the rest ran without them)

# Cloud landing suite: land-cloud-unicode-cases-1

## Setup warnings
none

- Branch: land-cloud-unicode-cases-1 e337f099c "chore: cloud run of unicode-cases on main"; first parent 7142e0806; main ebb781eca
- Areas asked: hello self texts texts_words string_page string_wanted unicode unicode_wanted uniscript idna i18n names matching named_patterns lists maps format cli
- Areas run: hello self texts texts_words string_page string_wanted unicode unicode_wanted uniscript idna i18n matching lists cli (22 test files)
- Baseline: 02fa92914 (24 min old), full suite 5285 ✓, 664 ✗
- This run: wap tests: 441 ✓, 18 ✗, 1 ⊘ skipped in 22 tests, 705 s; failed: test_lists_wanted.wap test_matching_wanted.wap tes
- NEWLY FAILING (vs baseline, by test name): none (18 red lines, all also red in baseline)
- NEW lines (test file not in baseline): none
- Newly passing: the run's own notes say 'test_string_wanted.wap: upper knows all of Unicode' is fixed and green now (in test/reds.txt as known red). Full per-test count not computed (baseline covers the whole suite).
- Regression note from run.sh: "regressions, red and not in test/reds.txt: test_uniscript.wap: test_uniscript.wap compiled and ran"
- Native wap built: hello green with the tree's compiler; compiler packed: yes (wap1-98ba3cbfc56968fc, 5.3M)
- Setup 15 s; run about 12 min
