# After the last meter: speed back, by the post-S8 audit

The source is [post-s8-elaboration.md](post-s8-elaboration.md) (eight changes, ordered). This plan orders them by what
they give back of the self-compile's instructions and puts the measurement first.

## Where the compile stands

| commit | self-compile instructions |
| --- | --- |
| 9c50b541f | 575 G |
| 514492cae | 787 G |
| 3c488a9b0 | 854 G (the ceiling, frozen until the one elaborator was done) |
| a3764b1ac | 1438 G |

The growth is 2.5×, with no ceiling holding it since 3c488a9b0. Every mechanism the audit names still exists on main:
readings_typed / trial_taken / trial_undone (calls.wap), Found / kept_if / back_to (holes.wap), settled_since,
deferred_typed, all_settled, distinct_instances, settled_everywhere (letters.wap), obliged / obligations_held
(dispatch.wap), problems_retried (unify.wap), the effects join cache (effects.wap), instance_entered (types.wap).

## Steps

| # | Step | Audit § | Gives | Now? |
| --- | --- | --- | --- | --- |
| 0 | Profile pair: per-function self time, 9c50b541f against main | 1 | names the growth | running now |
| 1 | Baseline: outcome tests + stage costs + the trace test `send(mark(1), n, assert(n > 0), mark(3))` | 1, 8 | the bar for every later step | after 0 |
| 2 | One rollback mark per trial; losing readings leave nothing | 2 | speed if losing trials re-do work, plus soundness | if 0 shows trials |
| 3 | Obligations get an id per use, no settled message strings | 3 | removes message scans; soundness | yes, small |
| 4 | Specializations settled once, one resolution table | 4 | removes duplicate body elaboration and equality scans | if 0 shows letters/instances |
| 5 | Wake only blocked problems whose holes changed | 5 | linear instead of quadratic retries | if 0 shows problems_retried |
| 6 | Effect summaries reused per recursive group | 6 | fewer join walks | if 0 shows effects |
| 7 | A declaration's disposition apart from its dependencies | 7 | measurement; a theorem is a dependency, not an effect | after the meter is 0 |

Each step is its own branch and review, with no new form and no kernel change. Its landing message gives instructions
before and after, and the self ceiling drops to each landing's measure.

## The last meter

The by-effect 1 is theorems_entered (types.wap:338 → terms.wap:1658). It enters the given theorems through
callee_entered after typing; typing reads that state, and the effects join never sees the read. The audit does not
remove it. Step 7 says the same thing in general: a theorem a proof uses is a dependency of the judgment, not an effect
of the function. The meter goes to 0 on its own branch (wap-cleanup) before step 2 starts.

## Stopping rule

The audit's own: a losing reading is invisible, each settled call has one meaning, repeated work is measured and
bounded. On top of that: self-compile back under the 854 G ceiling, then under 600 G.
