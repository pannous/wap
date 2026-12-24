# Cloud landing suite: land-cloud-own-words-3

## Setup warnings
none

- Branch: land-cloud-own-words-3, 4f215851b "chore: cloud run of own-words on main"; first parent fc40ed0d8; main 0e339ddf4
- Areas asked: own_words functions_page samples_lost
- Areas run: own_words functions_page samples_lost (all three ran)
- Baseline: b233fa809 55 minutes ago (hourly full suite); it holds none of the three test files, so every red line here is NEW.
- Summary: wap tests: 52 ✓, 1 ✗, 0 ⊘ skipped in 3 tests, 1400 s; failed: test_own_words.wap
- Baseline summary: 5397 ✓, 639 ✗ in 472 tests, 3666 s
- Newly failing vs baseline: none comparable (baseline lacks these files)
- NEW failing (1, test_own_words.wap): test_own_words.wap line 6:55: no joined takes (list<text>); the nearest: joined(), line 4 of test_own_words.wap / joined(a: text, b: text) as text, line 192 of types.wasm — ✗ test_own_words.wap compiled and ran
- Newly passing: 0
- test_functions_page: 51 ✓; test_samples_lost: 306 samples compile, 12 red with both, 0 lost (✓)
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (wap1-13efc482df2184b9, 5.3M)
- Setup 18 s; run about 23 min (1400 s)
