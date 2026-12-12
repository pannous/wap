# Logic at the boundary of execution

Read each file independently. These are design examples, with expected results for discussion. **Wiki** denotes an application of an existing language rule. **Proposal** resolves a conflict or makes an implicit restriction explicit. A refusal should identify the missing justification. A parse error would leave the design question unanswered.

| Script | Expected outcome | Design basis |
| --- | --- | --- |
| [same-question](same-question.wap) | `[yes, no, yes]` and `five` Proved | Proposal · A comparison used as a value has type `bool`. In a proof position its evidence type belongs to `Prop`. |
| [decision-in-hand](decision-in-hand.wap) | `decide_with` Proved without classical dependencies | Wiki · A decision is data. Either case carries enough evidence to establish the disjunction. |
| [missing-decision](missing-decision.wap) | Verification refusal at the split on `same(A)` | Proposal · Identity preserves the absence of a decision. A split on an arbitrary proposition needs a decision or a classical principle. |
| [classical-dependency](classical-dependency.wap) | Both theorems Proved, `[excluded_middle]` for the query | Wiki · The second proof inherits its classical dependency through the first. Adding `use constructive` must block it. |
| [finite-outer-loop](finite-outer-loop.wap) | Compile refusal naming the dependency on `pick` | Proposal · Two candidates suffice to enumerate the domain. Neither supplies an algorithm for the predicate. |
| [hidden-witness](hidden-witness.wap) | Refusal at elimination into `nat` | Wiki · A proof of existence cannot reveal which positive natural was used to prove it. |
| [checked-evidence](checked-evidence.wap) | `[1, 0]` in ordinary and optimized runs | Wiki · The result of a successful check is erasable. Its failure remains observable. |
| [first-failure](first-failure.wap) | `"first"` in ordinary and optimized runs | Proposal · Evaluate arguments left to right. Erasure cannot hoist a failing proof argument ahead of a failing data argument. |
| [descent](descent.wap) | `three` Proved | Proposal · The guard guarantees a lower bound along recursive calls. Count using exact integers. |
| [endless-descent](endless-descent.wap) | Verification refusal of `impossible` | Proposal · The signed integer argument decreases forever. Classify `down` as divergent unless the measure annotation itself is rejected. Do not execute it. |

The decisive pair is `decision-in-hand` and `missing-decision`. The two goals are identical. Only the first has a decision to inspect. In particular, ordinary `bool` enumeration cannot be used to manufacture a constructive proof of excluded middle by instantiating a helper at an arbitrary proposition.

See [proposition](https://github.com/pannous/wap/wiki/proposition), [decidability](https://github.com/pannous/wap/wiki/decidability), [proof](https://github.com/pannous/wap/wiki/proof), [effect](https://github.com/pannous/wap/wiki/effect) and [universe](https://github.com/pannous/wap/wiki/universe).
