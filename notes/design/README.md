# Wap by example

**113 independent proposals for programs we would like to write.** Start with [stamps in packs of four and seven](ideal/math/coins.wap). Can a statement with two unbounded existential quantifiers become a single comparison? The equation 4a + 7b = n forces b ≡ −n modulo four. Take the smallest possible b and check the price.

```wap
fillable(n: nat): bool ! Noncomputable :=
    exists a: nat where exists b: nat where 4 * a + 7 * b == n

sevens(n: nat) := (-n) % 4
can_fill(n: nat) := 7 * sevens(n) <= n

law certificate(n: nat): can_fill(n) == fillable(n)
```

The program calls the fast function explicitly. Its law asks for a proof. This example depends on Euclidean remainder, exact arithmetic and a clear rule about using noncomputable expressions in statements. It needs no special compiler knowledge of number theory.

## Read the programs

Each directory contains a table of expected answers and the language or library choice behind each one. The files are independent. Some deliberately ask for a precise refusal. An unrelated syntax error cannot satisfy such a test. They live outside the active test suite, so they can be debated without changing compiler requirements.

| Collection | Files | A useful comparison |
| --- | ---: | --- |
| [Mathematics](ideal/math/) | 21 | [Dual numbers](ideal/math/dual-cubic.wap) and [infinitesimals](ideal/math/infinitesimal.wap) differentiate the same cubic. Where does the higher-order information go? |
| [Everyday programs](ideal/everyday/) | 20 | [Keep a zero](ideal/everyday/keep-zero.wap) and [delete a setting](ideal/everyday/merge-settings.wap). When is an entry missing? |
| [Notation](ideal/notation/) | 16 | [Capture once](ideal/notation/clock.wap) or [recompute on every read](ideal/notation/sundial.wap). Which spelling tells the reader? |
| [Types](ideal/types/) | 16 | [A comparison succeeds](ideal/types/spelling.wap) while [a rewrite fails](ideal/types/unsafe-rewrite.wap). What can an observer tell apart? |
| [Systems](ideal/systems/) | 16 | [Arguments out of order](ideal/systems/wire_order.wap) and [an erased argument](ideal/systems/guard.wap). Which effects run first? |
| [Small experiments](ideal/lab/) | 14 | [Discover a hidden state](ideal/lab/blind-spot.wap) and [identify needed actions](ideal/lab/affordance.wap) by replay. |
| [Logic](ideal/logic/) | 10 | [Split a decision](ideal/logic/decision-in-hand.wap) and [try to split an arbitrary claim](ideal/logic/missing-decision.wap) under constructive rules. |

## Read the design

1. [Open language decisions](open-language-decisions.md) ranks the choices with the greatest consequences.
2. [Specification contradictions](specification-contradictions.md) gives source references, counterexamples and proposed outcomes. Some entries expose gaps rather than direct contradictions.
3. [Conceptual unifications](conceptual-unifications.md) compares five spellings of the same task and identifies where unification loses information.
4. [Removable complexity](removable-complexity.md) separates language reductions from compiler cleanups.
5. [Minimal Wap](minimal-wap.md) assembles one coherent candidate for discussion. Its choices are proposals, including where they differ from the wiki.
6. [Elaboration after S8](../audit/post-s8-elaboration.md) gives a separate implementation sequence with test gates.

## How to promote an example

Pick the most legible spelling, settle the cited language choice, and try an ordinary library definition first. Check one positive and one discriminating negative outcome. If both are already possible, retain the example without extending the compiler. Agree on wiki wording before adding a normative test. Keep fixtures deterministic. For mathematical examples, record the printed answer, proof verdict and assumptions separately.

The source references use Wap [05e05dc](https://github.com/pannous/wap/tree/05e05dca0933f0d3c817c673a3c7f108fefc135a) and the [Wap wiki](https://github.com/pannous/wap/wiki) at `d0683b84587d5e422d5207cdf7c8a837440fee6b`. Expected outcomes are design targets. Arithmetic cross-checks cannot establish a universal law or Wap compiler support.
