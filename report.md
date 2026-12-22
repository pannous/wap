UNFINISHED: `wap/laws/types/prelude.wap` gave no verdicts to compare; of the other programs 25 laws compared, 0 differ

## Laws that differ

None.

## NOT COMPARED

- `samples/laws/basic_laws.wap` (4 laws in the file): no verdict line in both trees. OLD exit 0, last lines: `wap verify: /home/user/old/data/wap-tests/wap1-62aafd19a006e944/bin/wap-seed/types/types.certs is missing: their proofs are searched`. NEW exit 0, last lines: `wap verify: /home/user/new/data/wap-tests/wap1-57d34e704af6ae6d/bin/wap-seed/types/types.certs is missing: their proofs are searched`.
- `wap/laws/types/prelude.wap` (4 laws in the file): no verdict line in both trees. OLD exit 1, last lines: `    GC heap out of memory: no capacity for allocation of 96 bytes /  / wap: /home/user/old/data/wap-tests/wap1-62aafd19a006e944/bin/wap-seed/verify.wasm's live data outgrew half its GC heap of 4096 MB (--heap-mb <n> before the program changes it)`. NEW exit 1, last lines: `    GC heap out of memory: no capacity for allocation of 64 bytes /  / wap: /home/user/new/data/wap-tests/wap1-57d34e704af6ae6d/bin/wap-seed/verify.wasm's live data outgrew half its GC heap of 4096 MB (--heap-mb <n> before the program changes it)`.

## Per program

| program | laws OLD | proved OLD | laws NEW | proved NEW | verdicts OLD | verdicts NEW | exit OLD | exit NEW |
|---|---|---|---|---|---|---|---|---|
| lib/logic.laws.wap | 1 | 0 | 1 | 0 | 1 Untested | 1 Untested | 0 | 0 |
| lib/math.laws.wap | 4 | 4 | 4 | 4 | 4 Proved | 4 Proved | 0 | 0 |
| lib/text.laws.wap | 1 | 1 | 1 | 1 | 1 Proved | 1 Proved | 0 | 0 |
| wap/laws/types/algebra.wap | 12 | 12 | 12 | 12 | 12 Proved | 12 Proved | 0 | 0 |
| wap/proofs/sqrt2/√2_irrational.wap | 1 | 1 | 1 | 1 | 1 Proved | 1 Proved | 0 | 0 |
| samples/laws/basic_laws.wap | 0 | 0 | 0 | 0 | no verdict | no verdict | 0 | 0 |
| samples/laws/project_laws.wap | 1 | 1 | 1 | 1 | 1 Proved | 1 Proved | 0 | 0 |
| samples/proofs/√2_irrational.wap | 1 | 0 | 1 | 0 | 1 refused | 1 refused | 1 | 1 |
| samples/proofs/divisor_sum.wap | 1 | 1 | 1 | 1 | 1 Proved | 1 Proved | 0 | 0 |
| samples/proofs/no_largest.wap | 1 | 1 | 1 | 1 | 1 Proved | 1 Proved | 0 | 0 |
| samples/proofs/odd_remainder.wap | 2 | 2 | 2 | 2 | 2 Proved | 2 Proved | 0 | 0 |
| wap/laws/types/prelude.wap | 0 | 0 | 0 | 0 | no verdict | no verdict | 1 | 1 |

`samples/proofs/√2_irrational.wap`: in both trees the program is refused, with the same line: `line 3:17: refused by unknown name: nothing defines ℚ, neither the program nor the library: assume √2 ∈ ℚ`. It is counted above as one law, refused.

## The laws of prelude.wap one at a time (an extra check, not counted in the first line)

`prelude.wap` as a whole ran out of heap in both trees, so each of its laws was also verified alone, in a file of its own outside the trees (`use types.floats` and the law line, unchanged), in the same direct form with `--seconds 2400` (logs/prelude_split/). 4 laws, 0 differ.

| law | OLD | NEW | exit OLD | exit NEW |
|---|---|---|---|---|
| truncated_identity | Proved | Proved | 0 | 0 |
| euclidean_identity | Untested | Untested | 0 | 0 |
| remainder_nonnegative | Proved | Proved | 0 | 0 |
| remainder_below | Untested | Untested | 0 | 0 |

## Versions

- OLD: 64395f42e2a355a1fe7cc6d3532ebc827d27b335
- NEW: 5bb8caff72debee2ec22c26b69639a1dc0ca3b22
- samples: 6f9590ae1082732ad999c7453a8943b1a3907b40, the same copy in both trees
- verify.wasm OLD: 75a748a546c33049296db69282a47c95495f14d5fab5344db14eb78773519e75
- verify.wasm NEW: 79780032a848563916b044bdada8841f2ecb7c3e60b0902ecf11f5fdfb91ac0b

## Control (an extra check)

A law of test/wap/test_theory_verify.wap ("a law about every function is not proved by an item of a list that may be empty"), verified by both tools (logs/control/): OLD `any_function: Proved, rests on #`, exit 0; NEW `refused by effect: any_function is declared ! Pure but has Fail`, exit 1. So the two provers do behave differently on indexing.

## Done differently from the steps

- The worktrees held no certificates. The build copied 147 certificate files from the installed seed into each of the two wap-seed folders of each tree (294 a tree); these copies were deleted after the build and before the runs, and none was left. The installed seed in /opt was not touched.
- Each verify run writes fresh certificates beside its program. The files of a program were deleted before each of its runs; `--again` trusts none.
- Three programs ran at once, each with wap's default caps (4096 MB heap, 1800 s), the same for both trees.
- `samples/laws/basic_laws.wap` was also run in the direct form of verify.wasm in both trees (logs/basic_direct/): no output, exit 0 in both.
- `prelude.wap` ran in the direct form, `<wap> --seconds 10800 <seed>/verify.wasm --seed <seed> --again <file>`, in both trees, as `wap verify` starts the verify tool without passing `--seconds` on, so it would stop at 1800 s. Both runs ended by themselves after about 1900 s (see NOT COMPARED); the heap of 4096 MB is the largest a 32-bit heap holds, so they were not repeated with more. This form runs no trials, so a law it leaves open says Untested, never Tested.
- No law differed, so no program was repeated for stability.
