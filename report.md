# Landing suite: land-cloud-tags-inside-html

## Setup warnings
none

Branch: land-cloud-tags-inside-html, 0fbc2eb4c, "refactor: a page's markup is written inside html{…} only, the 46 tags as functions leave the markup module"
First parent: 7f72f104f. main: 0deb4518c.
Areas asked: app_wanted dsl_page functions functions_calls html markup modules samples use_page web_wanted
Areas run: same (15 test files, all with results).
Baseline: 0deb4518c (19 min old), full suite 5397 ✓, 639 ✗ in 472 tests.
This run: wap tests: 405 ✓, 11 ✗ in 15 tests, 467 s.

NEWLY FAILING (by name vs baseline), 1:
✗ to add_to a b := a + b: got line 17:18: nothing defines a, neither the program nor the library: to add_to a b := a + b, expected it compiles
(the runner also flags it as red and not in test/reds.txt; baseline has a different red, "after to a definition head needs no parentheses", for add_to in the same file)

Other reds (also in baseline by name): the other 10 ✗ lines, among them wap/test_samples.sh: no samples folder (cloud has no samples checkout).
NEW lines: 0. Newly passing: not computed for an areas run beyond names (none in these files).
Native wap built: hello ran with the installed toolchain, green (11 ✓). Compiler packed: yes (/tmp/build.tar.xz, 5.3M).
Setup 17 s; run 7.8 min.
