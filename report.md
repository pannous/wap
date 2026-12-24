# Cloud landing suite: land-cloud-tags-inside-html-2

## Setup warnings
none

Note: the triggering push was land-cloud-law-function-types-4, but per the instructions the newest unclaimed land-cloud-* branch was taken: land-cloud-tags-inside-html-2.

- Branch: land-cloud-tags-inside-html-2, 4533f991c "chore: cloud run of tags-inside-html with the samples"; first parent c81427c30; main 2faf324f1
- Areas asked: app_wanted, functions_wanted, markup, samples_lost, web_wanted. Areas run: the same 5 (test_samples_lost.sh, test_app_wanted, test_functions_wanted, test_markup, test_web_wanted); hello green first (11 ✓).
- Baseline: 0deb4518c, 63 minutes old (5397 ✓, 639 ✗ in 472 tests)
- This run: `wap tests: 61 ✓, 10 ✗, 0 ⊘ skipped in 5 tests, 364 s`

## Newly failing (name not in baseline)
- ✗ test_samples_lost.sh exited 137 (guarded.sh killed a runaway: tree took 10.2 GB, past the 9 GB cap; largest process 3.1 GB: wap1.wasm compiling gpu_f16.wap)
- ✗ test_samples_lost.sh ran to its end (same kill)
- ✗ to add_to a b := a + b (in test_functions_wanted; baseline has no such line, possibly a new/changed test in this branch)

## Other reds (also in baseline)
To square_english a number: return it times it; a check line's steps are done and the page's text compared (got 700000010 is no handle of this run, expected it runs); a method call needs no parentheses; a page is read in the web view (same handle error); after to a definition head needs no parentheses; an English To definition, as to defines; grown.add 4.

- NEW files: none beyond the baseline-less test_samples_lost.sh (see above).
- Newly passing: not computed meaningfully (areas run; baseline holds 630 reds from other files).
- Native wap built: yes (tree compiler built by hello). Compiler packed: yes (wap1-049e6007ce35c408, 5.4M).
- Setup 16 s; run about 6 min.
