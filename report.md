# Cloud landing suite: land-cloud-trim-exports-1

## Setup warnings
none

- Branch: land-cloud-trim-exports-1, be7ae017f "chore: cloud run of trim-exports on main"; first parent 4258a8f47; main d72d39be7
- Areas asked: native law_runs subtype_laws certificates cli cli_wanted debug use_page foreign playground modules markup
- Areas run: all 11 (15 test files; each has a result file)
- Baseline: d72d39be7 (38 min old): 5369 ✓, 646 ✗, 10 ⊘ in 472 tests (whole suite)
- This run: 411 ✓, 18 ✗, 1 ⊘ skipped in 15 tests, 1301 s
- Failed files: test_markup_wanted.wap (10), wap/test_cli_wanted.wap (2), wap/test_modules.wap (1), wap/test_modules_wanted.wap (1), wap/test_native.sh (3), wap/test_subtype_laws.sh (1)

## NEWLY FAILING (1)
✗ a trimmed module keeps the functions it exports, which another program calls: got cannot read /home/user/wap/data/wap-tests/15802/real/shouting.wasm, expected OVER THERE!

(test_native.sh; the branch is "trim exports", so this is probably real)

## NEW lines (file absent from baseline): none
## Newly passing: not computed per file (baseline is a whole-suite file); no test newly passes in the ran files that I could see.
- Native wap built: yes (hello green, 11 ✓)
- Compiler packed: yes (wap1-2ac218df98cea261, 5.3M)
- Setup: 13 s; run: ~22 min
