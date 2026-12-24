# Cloud landing suite: land-cloud-place-probe-2

## Setup warnings
none

- Branch: land-cloud-place-probe-2, 3c504e654 "test: probe of a place's name"; first parent c9c68ecfc; main 604a88b97
- Areas asked: hello subtype_page; areas run: hello, subtype_page (both have result files)
- Baseline: 604a88b97 (8 minutes old) chore: wap full suite 5344 ✓, 649 ✗, 9 ⊘ in 472 tests (full suite; compared only the files that ran)
- This run: wap tests: 51 ✓, 1 ✗, 0 ⊘ skipped in 2 tests, 10 s
- NEWLY FAILING (reported by the run as a regression, red and not in test/reds.txt):
  - ✗ probe: the place as this machine names it: got "refused by condition: #it == 1, wanted at types/texts.wap:11:26", expected ""
- NEW (file the baseline does not hold): test_subtype_page.wap — 1 failing line (the one above)
- Newly passing: 0
- Native wap built: yes (the tree's wap built, hello green)
- Compiler packed: yes (wap1-b8969ba1a361835d, 5.3M)
- Setup: 14 s; run: under 1 minute
