# Cloud landing suite: land-cloud-time-words-1

## Setup warnings
none

- Branch: land-cloud-time-words-1 b25f6bd9a "chore: cloud run of time-words on main"; first parent 3de719a5f; origin/main 68493b693
- Areas: hello cli time_patterns time_wanted time_zones timers unit_page unit_wanted units units_wanted async tasks signals (18 tests ran, all have results)
- Baseline: 49a802cfc (2 hours ago) "5204 ✓, 674 ✗ in 471 tests"
- This run: wap tests: 183 ✓, 6 ✗, 0 ⊘ skipped in 18 tests, 329 s; failed: test_async_wanted.wap test_time_wanted.wap test_uni
- NEWLY FAILING: none (all 6 red lines are in the baseline too)
- NEW lines: none
- Newly passing: none among the files that ran (all 6 reds were already red in baseline)
- Red lines: a glued unit wins over a variable; a task put into a place typed as a value is awaited (nothing defines awaited); an error in the debug build mode names its file and line; as converts a duration too (h: Quantity is no function); awaited: int = go {...}; wap --sandbox refuses a process
- Native wap built: yes (hello green, no build error). Compiler packed: yes (5.0M)
- Setup: 15 s; run: ~5.5 min (329 s)
