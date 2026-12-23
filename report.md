# Cloud landing suite: land-cloud-inline-comments-1

## Setup warnings
none

- Branch: land-cloud-inline-comments-1 a1d726d56 "chore: cloud run of inline-comments on main"; first parent 41987d1b0 (rev-parse of HEAD^1 printed an error once, then this); main c2cd080be
- Areas: hello format_wanted comments_page cli cli_wanted native texts
- Baseline: 3faa1edeb (4 minutes old): 5060 ✓, 737 ✗ in 473 tests
- This run: 287 ✓, 7 ✗, 0 skipped in 9 tests, 1152 s
- NEWLY FAILING (vs baseline, by name): none (the 7 red lines are all red in the baseline too; one, the native standalone test, fails with "standalone/wap: No such file or directory")
- NEW lines: none
- Newly passing: not computed for this areas run (the baseline holds all 473 tests)
- Native wap built: yes (hello green, compiler wap1-5072d267 built)
- Compiler packed: yes (5.0M)
- Setup: 15 s; run: ~19 min
- NOT RUN: none (test_format_wanted, comments_page, cli, cli_wanted, native, texts, hello all have result files)

Red lines:
✗ wap --sandbox refuses a process: got 0, expected 1
✗ a whole-number result is the exit status: got 0, expected 42
✗ wap format writes a file's canonical layout in place: got "x=1+2\n", expected "x = 1 + 2\n"
✗ a run whose value is a class holding a function ends well: got 1, expected 0
✗ an error in the debug build mode names its file and line: got no, expected yes
✗ C's doubles cross both ways, whatever their bits: got 2.1
✗ a standalone wap runs a program and verifies a file with no seed folder beside it: got /home/user/wap/test/wap/test_native.sh: line 357: /home/user/wap/data/wap-tests/24980/standalone/wap: No such file or directory, expected Hello
