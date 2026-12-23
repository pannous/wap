# Cloud landing suite: land-cloud-json-objects-1

## Setup warnings
none

- Branch: land-cloud-json-objects-1 53239be7b "chore: cloud run of json-objects on main"; first parent a786c6df9; main 51a08fb8b
- Areas: hello json json_class yaml router class_page class_init class_wanted keyword_page generic_fields storage markup library self
- Baseline: 3faa1edeb (3 hours ago): wap tests: 5060 ✓, 737 ✗, 8 ⊘ in 473 tests (whole suite, not comparable in total)
- This run: wap tests: 397 ✓, 20 ✗, 1 ⊘ skipped in 19 tests, 665 s; failed: test_class_wanted.wap test_markup_wanted.wap test_storage_wanted.wap wap/test_library.sh 
- NEWLY FAILING (1, verbatim): ✗ lib/agent.wap compiles alone: got .../lib/agent.wap line 21:32: this calls λ (line 21 of agent.wap), which wap refuses: answer["content"].filter(part => part["type"] == "text").map(part => text(part[" …
- NEW lines (files absent from baseline): 0 found
- Newly passing: not computed (areas run; baseline holds unrun files). Other 19 red lines are all in the baseline (class_wanted, markup_wanted, storage_wanted).
- Native wap built: hello green with the tree's compiler (no build errors noted); compiler packed: yes (wap1-a27bb52325d4530e, 5.0M)
- Setup: 23 s; run: ~11 min (665 s)
