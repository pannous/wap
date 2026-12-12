# Small experiments

Each file prints one result. These are proposed programs. Treat the results as values, independent of list formatting. The claims labelled `law` also require a proof. A successful example run says nothing about the universal case.

| Program | Expected result | Design pressure |
| --- | --- | --- |
| [Blind spot](blind-spot.wap) | `[push]` | The observation hides a latch. Enumerate discriminating interventions using an ordinary predicate. |
| [Affordance](affordance.wap) | `[0, 1, 2]` | Replay a trace with each action deleted. Propose a pure zero-based `without_index` library function. This measures necessity in one trace only. |
| [Planning horizon](policy.wap) | `[3, 8]` | A structural descent through a mapped closure should use the same termination rule as a direct call. `max` needs a nonempty collection on reachable paths. |
| [Discounted return](discounted.wap) | `7/2` | A right fold over exact fractions. The terminal reward 5 counts, the subsequent 100 cannot leak back. Supply `fold_right` in the library. |
| [Observer](observer.wap) | `[0, 1, 2]` | An immutable list update `with(index, value)` allows independent perturbations of one snapshot. |
| [Life of a bit](life-of-a-bit.wap) | `[no, yes, yes, no, no, yes, no]` | Rule 30. Nonempty rows stay nonempty under map. Use the same length fact to establish a nonzero divisor and valid indices. |
| [Oscillator](planet.wap) | `7` | Prove equality of the whole phase after reversing one symplectic Euler step, with unit mass, stiffness and timestep. |
| [A gap in a tablet](tablet.wap) | `[12]` | Sexagesimal digits, most significant first. Combine an ordinary fold with bounded search. |
| [Sign readings](signs.wap) | `["anki", "dingirki"]` | A toy reading table. Nested comprehensions preserve prefix order. These are candidates, with no linguistic claim about context. |
| [Cartridge](cartridge.wap) | `[2049, 49152]` | Decode unsigned octets to exact integers. The result bound should follow from the parameter types. |
| [Eclipse](eclipse.wap) | `[1, 3, 4, 5, 6, 7]` | A true run occupies a half-open interval. Short circuiting protects both sentinel reads, especially the valid negative index −1. |
| [Finite differences](step-size.wap) | `[-3, -1, 1, 3, 5]` | Higher-order programming and arithmetic reasoning should use the same definition of delta. |
| [Square root contract](isqrt-bounds.wap) | `[9]` | Uniqueness follows from monotonicity on naturals. Existence is a separate theorem. |
| [Fast square test](square.wap) | `[0, 1, 4, 9, 16, 25]` | Require an integer root satisfying both bounds. Compare with [bounded enumeration](../math/perfect-square.wap). Keep algorithm selection explicit. |

## From a question to a decision

A perfect square is a particularly useful comparison across files. The formula quantifies over all naturals. Enumeration through n suffices because every natural k satisfies k ≤ k². For a faster decision choose r with r² ≤ n < (r+1)². If k² = n then k satisfies the same bounds, so uniqueness gives k = r. Conversely a successful comparison supplies the witness r. Neither argument licenses searching an infinite domain at runtime.

The examples use the wiki's [indexing](https://github.com/pannous/wap/wiki/indexing), [range](https://github.com/pannous/wap/wiki/range), [proof](https://github.com/pannous/wap/wiki/proof) and [decidability](https://github.com/pannous/wap/wiki/decidability) conventions. Comprehensions, exact rational division in context and the listed helper names are design proposals wherever unspecified.
