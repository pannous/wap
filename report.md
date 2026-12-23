# Cloud landing suite: land-cloud-piped-function-5

## Setup warnings
none

- Branch: land-cloud-piped-function-5, 1713ad662, "chore: cloud run of piped-function on main"; first parent da64e82f1; main c282572fc
- Areas: hello library native cli cli_wanted functions_calls lambda_page
- Baseline: 3faa1edeb (2 hours ago) "chore: wap full suite 5060 ✓, 737 ✗ in 473 tests…"; compared only the failing lines of the files that ran
- This run: wap tests: 444 ✓, 5 ✗, 0 ⊘ skipped in 9 tests, 1061 s
- NEWLY FAILING: none (all 5 red lines are also red in the baseline)
- NEW lines: 0. Newly passing: none seen.
- Red lines (in baseline too):
  ✗ C's doubles cross both ways, whatever their bits: got 2.1
  ✗ a run whose value is a class holding a function ends well: got 1, expected 0
  ✗ a standalone wap runs a program and verifies a file with no seed folder beside it: got /home/user/wap/test/wap/test_native.sh: line 357: standalone/wap: No such file or directory, expected Hello
  ✗ an error in the debug build mode names its file and line: got no, expected yes
  ✗ wap --sandbox refuses a process: got 0, expected 1
- Hello: 11 ✓. The tree's native wap build was not checked in detail. test_native.sh reports "standalone/wap: No such file or directory", the same as the baseline.
- Compiler packed: yes (wap1-6b2f4e7d3bec3ceb, 5.0M)
- Setup: 23 s. Run: about 18 min.
- Note: the first pick, land-cloud-finished-landed, was already claimed by another run, so this run took the next unclaimed branch.
