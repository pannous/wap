# Cloud landing suite: land-cloud-dotted-words-2

## Setup warnings
none

- Branch: land-cloud-dotted-words-2, 94fe882a3 "chore: cloud run of dotted-words on main"; first parent 5d2dbdc8d; main 594d47733
- Areas asked: class_page cli errors functions functions_calls hello i18n json lists markup modules modules_wanted rules samples self sound string_page string_wanted unicode units use_page use_wanted
- Areas run: the 40 test files of those areas (all asked areas ran; one of them, samples, is red: no samples folder at /home/user/wap/samples, so wap/test_samples.sh is red from the environment, not the branch)
- Baseline: 594d47733 (43 min old) "wap tests: 5334 ✓, 653 ✗, 9 ⊘ in 472 tests" (whole suite)
- This run: wap tests: 919 ✓, 33 ✗, 5 ⊘ skipped in 40 tests, 985 s
- NEWLY FAILING (by test name, vs baseline): none (32 distinct red names, all also red in the baseline; the 33rd ✗ is the samples-folder failure)
- NEW lines: none
- Newly passing: not determined per file (result lines carry no file prefix; the whole-suite baseline cannot be narrowed to the areas). The run itself reported "test_string_wanted.wap: letters of a text are its Unicode letters" as fixed, green now.
- Native wap built: yes (hello green, 11 ✓ in 8 s)
- Compiler packed: yes (wap1-e9950f40b8fe9cf5, 5.3M)
- Setup: 17 s; run: about 16.5 min
