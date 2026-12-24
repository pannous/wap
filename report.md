# Faults of the kind proof, part 2: what is fixed and what is not

The groups are those of `cloud-results/reds-proof-2:part.md`. Four branches, each from origin/main, one commit per
fix. "Core lines" are net lines in wap/core; no kernel and no sugar file changed.

## FIXED

### Branch `fix-proof-reading`

| group | what it does now | core lines | checks green |
|---|---|---|---|
| a proof hides the axiom or the open proof it rests on | `axiom p: Prop`, `hp: p := unproven`, `t: p := hp` says `t: Unproven`; every axiom a proof uses is named, also one that names a proposition | 3 | 1 |
| a theorem whose hypothesis is a family or an `Equal` is left out | `same`, `turned` and `chained` are Proved, a false one is refused; a match on the equation by `refl` works | 3 | 3 |
| a proof about a family at a number that is not written out (part) | `Even.step(e)` for a `nat` n and `Even(z(n))` are Proved, `Even(n + 1)` from `Even(n)` is refused; a hypothesis `Exists(int, x => x == 1)` is read | 0 | - |
| found on the way: `Equal.refl(int, x)` of a parameter stopped the compiler | Proved | 0 | new line |
| a value read out of a proof gives a wrong value | refused by elimination where it is written, in a build too, also when nothing calls the function | 2 | 2 new lines |

### Branch `fix-refused-forms`

| group | what it does now | core lines | checks green |
|---|---|---|---|
| the recursor of a program's own enum cannot be called | `Shape.recursor(0, r => r, s)` and `Light.recursor(10, 20, Light.green)` compute | 0 | 2 |
| `type of` a subtype's name (part) | `type of nat` and `type of one_only` give `Type` | 2 | 1 |
| a case with two arms is accepted | refused by pattern | 1 | 1 |
| `by` with two laws and a comma | `by add_zero, add_commutes` runs both | 2 | 3 |
| a case whose letter nothing tells stops the compiler | "here cannot tell which n it means" | 2 | 2 |

### Branch `fix-proofs-by-laws`

| group | what it does now | core lines | checks green |
|---|---|---|---|
| a law of the library cannot be named after `by` | `by add_commutes`, `by remainder_nonnegative` and `by euclidean_identity` are Proved; a library law nobody proved is said to be Tested, no longer "nothing defines" | 0 (6 in prove) | 2 |
| a statement written with `Equal(…)` and no proof is Untested | Proved | 0 (0 in prove) | 1 |
| a law's short name breaks a pattern that uses the same name | the name in the pattern is the pattern's own, beside a law or any proof of that name | 2 | 2 |

### Branch `fix-types-as-values`

| group | what it does now | core lines | checks green |
|---|---|---|---|
| two types joined by `or` are compared as truth values | `(int or bool) == int` is refused by condition, it no longer says `yes`; so is `if int` | 1 | new line |
| a constant that holds ø does not compute in a law | Proved | 0 | 1 |
| `wap verify` accepts programs that a build refuses (part) | a `break` or `continue` outside a loop is refused by statement in both | 0 | 1 |
| of two definitions, the one whose condition fails is not passed over | `pick(1)` gives `yes`, `pick(2)` gives 2 when run; the two checks stay red, as they want the choice made while compiling and in a law | 2 | new line |

All four are on main 2faf324. 17 fixes, 20 red checks turned green, 12 new check lines. Each branch ran hello and the areas it
touches (9 to 16 test files) on that main: no new red. The four merge without a conflict. Joined, on a main a few hours
older, they ran 60 test files and all 318 samples (compiled only): no sample fails that main compiles; the one red,
`lib/host/native/paint.wap`, was killed for lack of memory and compiles when run alone. The joined tree was not run again on the
newest main. Not run: test_self and the census, which stay with the integrator.

To know when merging: a report now names every axiom a proof uses, so the one of samples/proofs/√2_irrational.wap is longer (it
adds `in`, `√`, `==`, `/`, `coprime`).

## BIGGER

**A recursion over `nat` does not compute in a law** (8 checks). Smallest program:

```wap
down(n: nat): int := if n == 0 then 0 else down(n - 1)
law r: down(3) == 0 := refl
```

Not one missing step but three, seen by printing what the prover is given. (1) Typing leaves no term for the body:
`n - 1` as a nat waits for its proof, so `course_compiled` (wap/prove/recursion.wap) is never asked; for `down` not even
`calls_itself` sees the call. That part lies in core. (2) The course looks for a parameter that is taken apart; a nat is an
int inside a subset, so none is found. (3) The proof that n is not negative has to travel with the recursion. Idea for 2
and 3: open the nat into its int and its proof, compile the course over the int with the proof as one more parameter
of the step, and give the case below zero by contradiction. No diff was tried, so I give no count. Two enums that name
each other stop elsewhere, at `taken_apart_into` in core/analyze/terms.wap, which takes blocks of one type only.

**A field's name in the number of a family** (4 checks). Smallest program:

```wap
enum Split: nat -> Prop { zero: Split(0), more(k: nat): Split(k + 1) }
theorem a: Split(3) := Split.more(2)
```

Tried: the fields of a value type stand among the letters the case reads (inductives.wap `case_indexed`, scope.wap
`found_scope`). With 2 net lines (one a comment) the enum is taken and `Split.zero` proved, but `Split.more(2)` still fails
with "a variable bound nowhere", because typing a case's value opens the letters and not the fields. So at least 4 lines.

## ASK

- **Two names for one refusal.** For the same program one check wants `refused by elimination`
  (test_proposition_refusals_wanted.wap, "a proof decides no data") and one wants `refused by value type`
  (test_theory.wap, "a proof is never taken apart into data"). I took elimination, the wiki's word. Both write `which(p: A or B)` without
  saying what A and B are, so nothing makes them propositions and both stay red; with `(A: Prop, B: Prop, p: Or(A, B))` the
  function is refused. I recommend to correct both lines that way.
- **`Exists.recursor` into a bool** (test_theory_logic.wap): the program is refused now, in a build and in `wap verify`, but
  with "witness takes a value for each of its fields", not `refused by argument type`. The check names a motive by hand, which
  no recursor of wap takes. I recommend to write it `Exists.recursor((x, p) => x, h)` and to expect a refusal of any wording.
- **Two types of one name** (`Side 206 2:6`): the number keeps the two apart when types are compared, `type of a == type of b`.
  Showing `Side` for both would make two different types equal. I recommend to change the check.
- **`or` between two types as a value**: refused now. The four checks want the union as a value; no sample or library file
  uses it.
- **`position(xs)`** (wiki/subtype.md): the library's `position` is a plain count from 1 and takes no list; the wiki page
  declares its own type of that name first. With that line in the program the check could pass.
- **`prim` in a program**: a check wants it refused, but test files and three library modules write it. So `wap verify` still
  says nothing about an unknown `prim anything(t)`.

## NOT DONE

- A list item that may be missing is not listed (1): the check would have to stand on the `#` of every program; not tried.
- An induction does not use the helper law before it (1): its check is over `nat` and waits for the recursion above.
- `Exists.witness(2, refl)`: "this gives int, the field holds T". The other half, `exists` in a law, is part 1's.
- A union or an `any` in a law (8), and an item, a letter or `==` of lists in a law (6): both need new terms in the kernel's
  reading; not tried.
- The rest of three groups: the first theorem of wiki/proof.md, `double_even`, waits for `double` over nat being seen
  to end; `type of (nat where it == 1)`, `type of rational`; `hole: Type := _` that nothing uses.
- `by remainder_below` and `by truncated_identity`: the first law is only Tested, the second needs `use` of floats.
- The length a call's result type promises (1).
- Seen on the way: `wap verify` says nothing when it refuses a function of the program that is named like a library word, such as `take`; a build does say it.
- Left to part 1, as told: the words `and`, `or`, `not`, `implies` between propositions, `exists`, and the type of a
  function shown without its types.
