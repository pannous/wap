# Landing suite: land-cloud-data-parameter

## Setup warnings
none

- Branch: land-cloud-data-parameter, 6b12acf71, "feature(minor): a `data` parameter takes its argument as data, and a word with an unread parameter may stand above its definition"
- First parent: 7f72f104f; main: 7f72f104f
- Areas asked: cli data data_page data_wanted dsl_page dsl_wanted events format_wanted markup pattern_matching_page reflection_page rules shaders signal_wanted signals storage use_page version 
- Baseline: 0deb4518c (11 minutes old) full suite: 5397 ✓, 639 ✗ in 472 tests
- This run: wap tests: 342 ✓, 17 ✗, 0 ⊘ skipped in 23 tests, 383 s
- NEWLY FAILING (2, the runner also lists them as "red and not in test/reds.txt"):
  - ✗ test_dsl_page.wap compiled and ran (dsl_page: tags like p/h1/a/li/html reject text args; "no p takes (text)", "no html has parameters of these names", "nothing defines page")
  - ✗ test_pattern_matching_page.wap compiled and ran
- Other red lines are also red in baseline (data_wanted, markup_wanted, storage_wanted, cli_wanted).
- NEW lines: none. Newly passing: not computed (baseline lines carry no file, covers whole suite).
- Native wap built: hello green with the installed toolchain, no build error noted. Compiler packed: yes (wap1-75040eed35c47625, 5.3M).
- Setup 16 s; run about 6.5 min.
