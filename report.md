# Landing suite: land-cloud-letters-of-1

INCOMPLETE: strings (no test file test/test_strings.wap or test/wap/test_strings.sh exists; run.sh refused the whole run with "no test of strings", so the other ten areas were run in a second run)

## Setup warnings
none

- Branch: land-cloud-letters-of-1 ab88df0cb "chore: cloud run of letters-of on main"; first parent e7bea4a81; main f6ef1c195
- Areas asked: hello unicode unicode_normalization unicode_wanted string_wanted string_page texts strings cli wgsl slugs
- Areas run: hello unicode unicode_normalization unicode_wanted string_wanted string_page texts cli wgsl slugs (13 test files incl. texts_words, cli_wanted)
- NOT RUN: strings
- Baseline: f6ef1c195, 28 minutes old: wap full suite 5267 ✓, 667 ✗ in 471 tests
- Summary: wap tests: 196 ✓, 8 ✗, 0 ⊘ skipped in 13 tests, 41 s; failed: test_string_wanted.wap test_unicode_wanted.wap wap/t
- NEWLY FAILING: none (all 8 ✗ are also red in the baseline: test_string_wanted, test_unicode_wanted, wap/test_cli_wanted)
- NEW lines: none
- Newly passing: 0 among the files that ran
- Native wap built: yes (tree's compiler built from the seed; hello green, 11 ✓)
- Compiler packed: yes (wap1-17862f047b891501, 5.0M)
- Setup 24 s; run about 1 min (41 s)
