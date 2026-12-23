# Cloud landing suite: land-cloud-format-guard-1

## Setup warnings
none

- Branch: land-cloud-format-guard-1, 831b0d544 "chore: cloud run of format-guard on main"; first parent 45a4f230b; main c2cd080be
- Areas: hello format_wanted comments_page cli cli_wanted native self texts
- Baseline: 3faa1edeb (69 s old): 5060 ✓, 737 ✗, 8 ⊘ in 473 tests
- This run: 289 ✓, 7 ✗, 1 ⊘ skipped in 10 tests, 651 s; failed: wap/test_cli_wanted.wap wap/test_native.sh
- NEWLY FAILING: none (all 7 red lines are also red in the baseline)
- NEW lines: 0. NEWLY PASSING: 0 (by name in the files that ran)
- Red lines (not in test/reds.txt: the two test_native ones):
✗ C's doubles cross both ways, whatever their bits: got 2.1
✗ a run whose value is a class holding a function ends well: got 1, expected 0
✗ a standalone wap runs a program and verifies a file with no seed folder beside it: got /home/user/wap/test/wap/test_native.sh: line 357: standalone/wap: No such file or directory, expected Hello
✗ a whole-number result is the exit status: got 0, expected 42
✗ an error in the debug build mode names its file and line: got no, expected yes
✗ wap --sandbox refuses a process: got 0, expected 1
✗ wap format writes a file's canonical layout in place: got "x=1+2\n", expected "x = 1 + 2\n"
- Native wap built: yes (hello green, 5 s). Compiler packed: yes (wap1-e58e98285705750f, 5.0M)
- Setup 13 s; run 10.9 min
