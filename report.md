# Cloud landing suite: land-cloud-as-marks-type-4

## Setup warnings
none

Branch: land-cloud-as-marks-type-4 @ f933d534f "chore: cloud run of as-marks-type on main"; first parent 24ec89e4e; main 0e339ddf4
Areas asked: conversion conversion_page functions_page matching matching_lists pattern_matching_page rules samples_lost typed_rules types_own use_page 
Areas run: conversion conversion_page functions_page matching matching_lists pattern_matching_page rules samples_lost typed_rules types_own use_page (all asked; plus hello)
Baseline: 0deb4518c, 23 minutes old (full suite): 5397 ✓, 639 ✗ in 472 tests
This run: wap tests: 316 ✓, 13 ✗, 0 ⊘ skipped in 15 tests, 200 s; failed: test_conversion_wanted.wap test_matching_wanted.wap wap/test_samples_lost.sh

NEWLY FAILING (test files the baseline holds): none
NEW (file not in baseline): wap/test_samples_lost.sh: 1 line: "✗ test_samples_lost.sh ran to its end: got stopped"
NEWLY PASSING: not computed for areas beyond the failing set; 0 among the ran files
Other 12 reds (conversion_wanted, matching_wanted) are also red in the baseline.
Native wap built: hello green (no build errors noted). Compiler packed: yes (wap1-cbc0fccddec6bfd5, 5.3M). Samples cloned: yes.
Setup: 23 s; run: ~3.5 min.
