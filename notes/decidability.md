# Decidability: code runs finite algorithms, proofs may be classical

How wap keeps bools, propositions and proofs apart, and where it lets one become the other. Plan step S8 of
notes/audit/one-elaborator.md builds it.

## One condition, two readings

- A condition is one `bool` function. Run, it computes yes or no. Where a proposition is wanted it is the proposition
  `c == yes`, proved by computing c (reflection, as in SSReflect). Nothing else in the compiler reads a statement as
  both a bool and a truth.
- Bounded quantifiers are finite loops and so conditions: every item of `xs`, every `n < 100`.
- An unbounded proposition (`for n: nat …`) lives only in proofs and types. An `if` or `while` on it is refused,
  naming it (wiki/proposition.md:60). It is never decided by testing values.

## Proofs may be classical

- Excluded middle is a named axiom of the library. A proof may use it; `wap verify` and `axioms of` name it in
  "rests on", and Lean's second check accepts it (`Classical.em`).
- The logic stays consistent: classical axioms are sound beside proof irrelevance as long as no proof decides data
  (below).

## When data may be computed from a proof

The rule: data may depend on whether a proof exists, never on which proof it is. Proofs of one statement are equal
and erased when the program runs, so a value that could tell two of them apart would branch on nothing.

Allowed:
1. **A proposition with nothing to choose** (subsingleton elimination): every field of its case is a proof or an
   index of its type. `Equal` (a cast of data along an equality), `and`, `True`, `False` (any value from the
   impossible). The kernel's rule: wap/kernel/inductive.wap:28-30, `CaseFacts.small`.
2. **Recursion on a proof that it ends** (accessibility): the same rule; well-founded recursion computes by walking it.
3. **A decision procedure**: data that carries a proof, `yes(proof of P)` or `no(proof of not P)`, computed by a
   finite algorithm. Programs branch on it; the proof rides along. `assert(c)` is one: it computes c, and continuing
   gives a proof of c.
4. **A noncomputable definition**: a value defined through the classical axiom (`if P then … else …` on an undecided
   P) may appear in statements and proofs, never in code that runs. It is refused where it would run, naming the
   axiom.

Refused (refused by elimination):
- choosing between alternatives from a proof: `which(p: A or B): bool` (wiki/proposition.md:100);
- the witness of an existence proof: `p.first` on `exists n …` (wiki/proof.md:167).

Lifting this restriction while proofs stay equal and erased makes the logic inconsistent (Coquand, impredicative Prop).

## If the plan changes

- Alternative: `Prop = bool` (HOL, Isabelle). Every proposition a bool, classical; but `for n: nat …` would be a bool
  no algorithm computes, breaking "a bool runs". Not chosen.
- Alternative: no classical axiom (constructive only). Sound and computable everywhere, but proofs about unbounded
  statements need constructive arguments. A smaller change than the above: drop the axiom, keep rules 1-3.
- Alternative: proofs as data (no erasure, no proof irrelevance, as in Agda without Prop). Then any proof may decide
  data, but proofs run and cost at run time, and the classical axiom would block computation.
