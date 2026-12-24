# Sorted reds: proof, part 2

Main at 834d2dcf6. First file `wap/test_theory_elaborate.wap`, last file `wap/test_theory_verify_wanted.wap`, 19 files, 168 checks. The proof kind has 287 lines; whole files do not cut closer to the middle than 119 and 168.

I ran all 19 files on Linux with the tree's own compiler: 168 red, exactly the lines of the list, nothing fixed and nothing new. None could not be run, and none needs a machine or service the box lacks. The small programs below were run one by one, with `wap verify` or as a plain run. "Place" and "Core lines" come from reading the source, not from trying a fix. Uses are counts of files that a text search finds in samples, lib and wap.

| class | groups | checks |
|---|---|---|
| FAULT | 28 | 84 |
| FORM | 1 | 2 |
| DROP | 8 | 41 |
| TEST | 5 | 41 |
| HOST | 0 | 0 |
| GREEN | 0 | 0 |
| **sum** | **42** | **168** |

**What to look at first:** the first two groups. A build takes a yes/no out of a proof and prints the wrong one, and a theorem resting on an open proof is called Proved.

**What frees the most:** recursion in the kernel (8 checks, 5 of them over `nat`) and families at a computed number (5 checks); both stand in the first examples of wiki/proof.md. Unions and `any` in laws hold 8 checks but few programs need them.

## FAULT: a value read out of a proof is accepted, and the run gives a wrong value (1 check)

```wap
enum Some: Prop { here; there }
which(p: Some): bool := match p { here => yes; there => no }
print which(Some.there)
```

**Now:** the build accepts it and prints `yes`, the arm of the other case. `wap verify` on the function alone says nothing and exits 0; only when something it checks calls `which` does the kernel refuse.

**Expected:** refused, as wiki/proposition.md "What a proof keeps to itself" says of this very `which`. The check does the same with `Exists.recursor` into a bool: accepted without a word.

**Cause:** typing lets a match (or recursor) on a value whose type is in Prop give data; the proof has no value when the program runs, so the first arm is taken. No false law came out of it here: the kernel refuses the function where a law calls it.

**Place:** core/analyze/matching.wap, where a match is typed; the proofs are dropped in core/emit/erasure.wap.

**Uses:** none, it must be refused. **Core lines (estimate):** 3 to 6.

Lines of test/reds.txt:
```text
wap/test_theory_logic.wap: Exists eliminates into Prop only: its witness stays inside proofs
```

## FAULT: a proof hides the axiom or the open proof it rests on (1 check)

```wap
axiom p: Prop
law hp: p := unproven
theorem t: p := hp
```

**Now:** `hp: Unproven`, then `t: Proved, rests on p`. With `axiom hp: p` the report also names only `p`.

**Expected:** `t: Unproven`, and with the axiom `rests on p, hp` (wiki/proof.md: every report that rests on an axiom names it).

**Cause:** `axiom p: Prop` seems to be read as a type of data, not as a proposition: `And(p, p)` answers `p is a Type, and And takes a Prop`. A proof of it is then not followed. With a parameter, `axiom p(n: int): Prop`, and with ordinary statements the report is right. Beside it: a proof over the wiki's Even and Odd pair says `Proved, rests on Odd`, and Odd is an enum, no axiom.

**Place:** core/analyze/terms.wap (how an axiom of type Prop enters), read by `resting_on` in wap/prove/laws.wap.

**Uses:** samples/proofs/helpers.wap declares its propositions as axioms (those take parameters). **Core lines (estimate):** 3 to 10.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a proof that uses an axiom is Proved and names what it rests on
```

## FAULT: two types joined by `or` are compared as truth values (4 checks)

```wap
print (int or bool) == int
```

**Now:** prints `yes`. As a law, `(nat or bool) == (bool or nat)` is refused with an inner error about `truthy` in prelude.wap.

**Expected:** `no`, and `yes` for the same types in the other order (wiki/type.md: two types are the same when they compute to the same; a type word is compared like any value).

**Cause:** in a value's place `or` between two types is the `or` of truth values and gives its first side.

**Place:** the `or` rule and its typing, core/analyze/conditions.wap or types.wap.

**Uses:** none found in samples or lib. It stays a FAULT because the value is wrong; refusing the comparison would settle it too. **Core lines (estimate):** 3 to 8.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: two types joined by or are their union, one of the two written either way round
wap/test_theory_elaborate.wap: a union holds each type once
wap/test_theory_elaborate.wap: a union of one type is that type
wap/test_theory_elaborate.wap: an optional type as a call's last argument
```

## FAULT: `wap verify` accepts programs that a build refuses (3 checks)

```wap
f(n: nat): nat := { break; n }
```

**Now:** `wap verify` prints nothing and exits 0. The build refuses: "this jumps out of a loop, and no loop is around it". The same holds for `prim anything(t)` ("no primitive of this name") and for `hole: Type := _` once the hole is used ("nothing defines _").

**Expected:** verify refuses what a build refuses.

**Cause:** the first two refusals are made only while the module is written, and verify does not need the module; a constant that is a type is never looked at until it is used. With a law beside them, verify does add "the laws did not run: …".

**Place:** wap/prove/verify.wap (`unran` is said only where a law waits), or move the refusals into core/analyze.

**Uses:** every program that is verified. **Core lines (estimate):** 0 to 10, mostly in prove.

Lines of test/reds.txt:
```text
wap/test_theory_statements.wap: a break outside a loop leaves nothing
wap/test_theory_elaborate.wap: only the language every program gets names the host's operations: a program's would be believed unproved
wap/test_theory_elaborate.wap: a hole nothing answers cannot be found
```

## FAULT: a list item that may be missing is not listed, and `--strict` lets it pass (1 check)

```wap
first_of(xs: list<nat>): nat := xs#1
```

**Now:** `wap verify` and `wap verify --strict` both say nothing and exit 0; `first_of([])` stops the run with "this list has no item at this place".

**Expected:** the place is listed as checked when the program runs, and `--strict` refuses it (wiki/type.md "Proved or checked" names the index first).

**Cause:** only conditions of written subtypes become obligations; the built-in `#` and `[ ]` raise on their own. The two green checks saying that a loop's `xs#i` leaves "no check left" therefore pass without showing anything.

**Place:** the `#` of wap/types/list_items.wap, core/analyze/conditions.wap, wap/prove/check.wap.

**Uses:** `#1` and its like stand in 41 sample files and 21 lib files. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a list's item at a place nothing proves in range is refused
```

## FAULT: a recursion that computes in a run does not compute in a law (8 checks)

```wap
down(n: nat): int := if n == 0 then 0 else down(n - 1)
law r: down(3) == 0 := refl
```

**Now:** refused: the kernel keeps `down(3)` as it stands. The same text with `n: int` and `n <= 0` is Proved.

**Expected:** Proved (wiki/proof.md "By computing" and "A proof computes and ends").

**Cause:** the kernel takes a recursion only in a few shapes. Tried and missing: a `nat` parameter, by `if` or by `zero`/`successor` (ten programs, all red); two enums that name each other; an enum with a type parameter; a function whose result is a function. An own enum with neither (`enum N { nought, next(n: N) }`) computes. For the last three `effects of` says `Div`, for a match on nat `(Div Fail)`. wiki/proof.md's own `double(3) == 6` is among the refused.

**Place:** wap/prove/recursion.wap (`course_compiled`, `taken_value`, `coursed`): the value taken apart is looked for as a parameter, and a nat is an int inside a subset, so it is not found. The mutual enums stop at "enum of one type" there. One missing step may not be enough for all four shapes.

**Uses:** `(n: nat)` in 1 sample, 1 lib and 12 wap files; `nat` is the wiki's own number for proofs. **Core lines (estimate):** 0 in core, 25 to 60 in prove.

Lines of test/reds.txt:
```text
wap/test_theory_measures.wap: a recursion choosing by an operator's comparison toward its bound computes
wap/test_theory_measures.wap: a recursion moving a number down by one toward its guarded bound computes
wap/test_theory_measures.wap: a recursion moving a number down by two toward its guarded bound computes
wap/test_theory_measures.wap: an arm of a recursion's match reads the parameter as the value it took apart
wap/test_theory_subtypes_wanted.wap: a recursive function over a subtype computes
wap/test_theory_elaborate.wap: a match takes apart one of two enums that name each other
wap/test_theory_elaborate.wap: a parameter that stays meets a result that is a function
wap/test_theory_elaborate.wap: a type's own definitions are its instance, and sort computes with them
```

## FAULT: an induction does not use the helper law stated before it (1 check)

```wap
fact(n: int): int := if n <= 0 then 1 else n * fact(n - 1)
law positive_product(x: int, y: int, a: x > 0, b: y > 0): x * y > 0 := unproven
law fact_positive(n: int): fact(n) > 0
```

**Now:** `positive_product: Unproven`, `fact_positive: Untested`, for `int` as for `nat`.

**Expected:** `fact_positive: Unproven`: proved with the open helper (wiki/proof.md "Left open": it counts as proved for the ones after it).

**Cause:** not found for certain. For `nat` the group above stands in the way too; for `int`, where `fact` computes, the step still does not find the helper with its two hypotheses.

**Place:** wap/prove/induction.wap, whose head comment names this very example.

**Uses:** any law about a recursive function. **Core lines (estimate):** 0 in core, 10 to 30 in prove.

Lines of test/reds.txt:
```text
wap/test_theory_induction.wap: fact(n) > 0 is proved along fact's own recursion with its helper law, left unproven here
```

## FAULT: a proof about a family at a number that is not written out is refused (5 checks)

```wap
enum Even: nat -> Prop { zero: Even(0), step(e: Even(n)): Even(n + 2) }
double(n: nat): nat := match n { zero => 0; successor(k) => double(k) + 2 }
theorem double_even(n: nat): Even(double(n)) := match n { zero => Even.zero; successor(k) => Even.step(double_even(k)) }
```

**Now:** "step's values give one letter two types". With the test's own `nat` the words are "no Even takes (Even(nat.zero))"; `z_even(n: nat): Even(z(n)) := Even.zero` says "this gives Even(0), the function says it gives Even(z(n))".

**Expected:** Proved. This is the first theorem of wiki/proof.md.

**Cause:** typing compares the family's number as a piece of text or a written number. At `double(k) + 2`, `n + 2` or `z(n)` it neither computes nor asks the kernel. Even `more(n: nat, e: Even(n)): Even(n + 2) := Even.step(e)` fails; `Even.step(Even.step(Even.zero))` for `Even(4)` works.

**Place:** core/type_notation.wap (`index_term`, `function_word`) and core/analyze/fits.wap `case_bound`; it is step S5 of notes/audit/one-elaborator.md.

**Uses:** 6 wap files declare a family into Prop, no sample yet; every induction over a family needs it. **Core lines (estimate):** 20 to 40, or fewer than now if S5 lands as planned.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a proof by induction
wap/test_theory_elaborate.wap: a proof by induction with the products bound
wap/test_theory_elaborate_wanted.wap: a family over a program's function of a nat is read, Even(z(n))
wap/test_theory_verify.wap: a law with its proof is Proved
wap/test_theory_verify.wap: axioms of lists the unproven law a law rests on
```

## FAULT: a theorem whose hypothesis is a family or an `Equal` is left out (3 checks)

```wap
theorem same(a: int, b: int, h: Equal(int, a, b)): Equal(int, a, b) := h
```

**Now:** `same: typing left same out`. The same with `h: Even(n)` or `h: And(a == b, b == a)`.

**Expected:** Proved; `turned` and `chained` stand in wiki/proof.md "By an equation". With `h: a == b` it is Proved.

**Cause:** a function whose parameter type is a family at its other parameters is made only for a call, and nothing calls a theorem, so it never reaches the kernel.

**Place:** wap/prove/laws.wap (the message, about line 244) and the instances made in core/analyze/calls.wap and letters.wap.

**Uses:** such hypotheses in 1 lib file and 2 wiki pages; every theorem with an equation as hypothesis. **Core lines (estimate):** 5 to 20.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a proof matches an Equal proof by refl: the equation turned
wap/test_theory_verify.wap: a proof matches an Equal proof by refl: two equations chained
wap/test_theory_verify_wanted.wap: a parameter of a family over a computed index reads its index with the program's functions
```

## FAULT: `implies`, `not`, `and`, `or` between propositions taken as parameters (5 checks)

```wap
law self_implies(p: Prop): p implies p := h => h
axiom middle(a: Prop): a or not a
```

**Now:** the first is refused ("a law's proof is refl, …"), the second too ("(Call not a) is no type"). `h: P and Q` says "nothing defines And". `Or(p, not p) := middle(p)` is refused though the axiom itself is taken.

**Expected:** Proved, and Axiom: wiki/proposition.md says a proof of `A implies B` is a function from proofs of A to proofs of B, and "A or not A holds for every A".

**Cause:** the four words become an `if` over truth values before typing. For two comparisons that works (`a < b implies a < b + 1` is Proved); for a parameter of type Prop, or a proof written as a function, there is no truth value to choose by. notes/audit/one-elaborator.md lists the function proof as a need of its step S7.

**Place:** core/analyze/function_values.wap `adapted_name`, and the lowering of the four words; lib/logic.wap holds `not` and `implies` as functions already.

**Uses:** `implies` in 2 lib and 9 wap files, `not` of a proposition in lib/logic.wap. **Core lines (estimate):** 15 to 30.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a proposition implies itself by the function giving its proof
wap/test_theory_verify.wap: a bool implies itself by the function giving its proof
wap/test_theory_verify.wap: assume a: p, then assume the opposite, proves p implies not not p
wap/test_theory_excluded_middle_wanted.wap: excluded middle written a or not a is an axiom
wap/test_theory_excluded_middle_wanted.wap: a law resting on excluded middle is Proved
```

## FAULT: `exists n: nat where …` is not read, and `Exists.witness` proves nothing (2 checks)

```wap
use logic
law some_sum: exists n: nat where n + n == 4 := Exists.witness(2, refl)
```

**Now:** "nothing defines n", with or without a proof, with or without `use logic`. Written as `Exists(nat, (n: nat) => n + n == 4)` the statement is read, but the witness is refused: "this gives int, the field holds T".

**Expected:** Proved, the wiki's own line (wiki/proposition.md).

**Cause:** two. The rule in lib/logic.wap should win over `$xs where $condition` and does not; and a case whose type parameter only its fields tell does not find it.

**Place:** lib/logic.wap line 12 and core/rules/stages.wap; core/analyze/fits.wap `case_bound`.

**Uses:** 0 samples write `exists`, samples/proofs/helpers.wap writes `Exists(…)`; 5 wiki pages write the word form. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```text
wap/test_theory_logic.wap: an exists is proved by its witness and a proof for it
wap/test_theory_logic.wap: Exists.intro is another name of Exists.witness
```

## FAULT: the recursor of a program's own enum cannot be called (2 checks)

```wap
enum Shape { Dot, Circle(r: int) }
size(s: Shape): int := Shape.recursor(0, r => r, s)
print size(Shape.Circle(5))
```

**Now:** "Circle takes a value for each of its fields", and for an enum of plain cases "no recursor takes (list<Coin>, int, int, Coin)", also in a plain build. `Equal.recursor` in a proof fails the same way.

**Expected:** 5 (wiki/enum.md: every enum has a recursor). `nat.recursor(…)` works in a run.

**Cause:** the enum's name before the dot is read as a value, the list of its cases, and handed over as a first argument. `nat` escapes because it is no enum of the program.

**Place:** core/analyze/calls.wap and scope.wap, where a call through a type's name is read; the message is from core/analyze/types.wap line 1116.

**Uses:** 0 samples, 1 lib file (`False.recursor`), 28 wap files. The wiki says programs rarely call it. **Core lines (estimate):** 3 to 8.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a recursor called takes its motive from the type wanted
wap/test_theory_induction.wap: a law over a number is proved by induction, its step by an earlier law and the hypothesis
```

## FAULT: a call or a match on a union or an `any` does not compute in a law (8 checks)

```wap
size(n: int): int := n
size(b: bool): int := 1
s: int or bool := 3
law number: size(s) == 3 := refl
```

**Now:** "a statement is computed without acting, so a proof can state it". The run gives 3. A match by type, `match a { int => 2; text => 3; _ => 4 }` with `a: any`, is refused in a law with the same words and is right in a run.

**Expected:** Proved.

**Cause:** the choice by the kind of value at hand has no kernel term, so the function is taken as assumed. A second small gap: `size(o: ø)` beside the others is refused even in a run ("a value any holds is tested for references and plain values").

**The checks' own lines need a new spelling too:** `yes` for `bool.yes`, and `int`, `text`, `list`, `bool` as the arms of a match on `any` (`empty`, `truth(b)`, `number(n)` name nothing).

**Place:** core/analyze/dispatch.wap and terms.wap (a union as a kernel sum).

**Uses:** `any` in 33 samples and 83 lib files; laws about such functions: none found. **Core lines (estimate):** 30 to 60.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a call on a union of a number takes the number's declaration
wap/test_theory_elaborate.wap: a call on a union of a bool takes the bool's declaration
wap/test_theory_elaborate.wap: a call on a union of three parts takes nothing's declaration
wap/test_theory_elaborate.wap: a call on two unions takes the declaration of both values
wap/test_theory_elaborate.wap: any holds a list of anys
wap/test_theory_elaborate.wap: any holds a number
wap/test_theory_elaborate.wap: any holds a text
wap/test_theory_elaborate.wap: any holds nothing
```

## FAULT: an item, a letter or an item-by-item product does not compute in a law (6 checks)

```wap
law r: [10]#1 == 10 := refl
law b: "abc"#2 == "b" := refl
```

**Now:** both refused, the kernel keeps `#` as it stands. Without `:= refl` they are Untested: "the kernel only assumes # (Fail)". Likewise `#"ab" == 2` ("only assumes byte_count"), `[1, 2] == [1, 2]` and `sum([1, 2] .* [3, 4]) == 11`. `#[1, 2, 3]`, `sum([1, 2, 3])` and a `match xs { [x, ...rest] => … }` compute.

**Expected:** Proved, and `d: char := "ab"` refused at once by verify, since `#"ab" == 1` is no.

**Cause:** these words may raise or are taken from the machine (`prim`), so the kernel has no definition of them. One cause for `#` of lists; texts need their own.

**Place:** wap/types/list_items.wap, texts.wap, and what core/analyze/terms.wap takes as computing.

**Uses:** `#1` and its like in 41 samples, 21 lib and 140 wap files. **Core lines (estimate):** 5 to 15 in core, 20 to 40 in the types' files.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: an item of a list is read by its place, the place proved in range from the list's type
wap/test_theory_elaborate.wap: a text's letter is read by its place
wap/test_theory_elaborate_wanted.wap: a law computes a comparison of a list's item
wap/test_theory_elaborate_wanted.wap: a law computes a list's item at a position
wap/test_theory_subtypes_wanted.wap: two vectors of one length
wap/test_theory_subtypes.wap: a text of two characters is no char
```

## FAULT: a constant that holds ø does not compute in a law (1 check)

```wap
y: int? := ø
law fallback: (y ?? 7) == 7 := refl
```

**Now:** refused, `y` is kept as it stands. With `y: int? := 4` the law is Proved, and so is `f(ø)` for a parameter.

**Expected:** Proved.

**Place:** core/analyze/terms.wap, a constant's definition whose value is ø (likely taken for "no value").

**Uses:** optionals in 17 samples and 34 lib files. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: ø where an optional value is wanted is the value missing
```

## FAULT: of two definitions, the one whose condition fails is not passed over (2 checks)

```wap
pick(n: nat where it == 1): bool := yes
pick(n: nat): nat := n
print pick(2)
```

**Now:** "refused by condition: it == 1". With `int` in place of `nat` the second is taken, but the law `pick(1) == 10 := refl` is refused.

**Expected:** 2; wiki/subtype.md gives exactly this pair.

**Cause:** `nat` is itself a subtype, and the choice does not treat the two conditions apart; and a choice made by a condition has no kernel term.

**Place:** core/analyze/dispatch.wap.

**Uses:** parameters with a condition: 3 lib and 15 wap files. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```text
wap/test_theory_subtypes.wap: an overload whose condition computes to no does not fit
wap/test_theory_subtypes_wanted.wap: an overload chosen by a condition computes
```

## FAULT: a law of the library cannot be named after `by` (6 checks)

```wap
theorem never_negative(a: int, b: int where it != 0): 0 <= a % b := by remainder_nonnegative
```

**Now:** "nothing defines remainder_nonnegative". `by add_commutes` says the same; `by add_zero` says "add_zero is Tested, so it proves nothing".

**Expected:** Proved; wiki/proof.md "By a library law" names these three.

**Cause:** the laws exist (wap/laws/types/prelude.wap lines 6 to 9, algebra.wap lines 4 and 6) but the file with the program's proof does not see them. Without `by`, verify did not finish on the three remainder laws in 90 seconds.

**The checks' own lines:** `add_commutative` is now `add_commutes`, and `truncated_quotient` asks for a `use` of wap/types/floats.wap.

**Place:** wap/prove/laws.wap line 174 (which law files are read) and `lemma`, about line 554.

**Uses:** `:= by …` in 3 samples and 1 lib file. **Core lines (estimate):** 0 in core, 5 to 10 in prove.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a dividend is its Euclidean quotient times the divisor plus its remainder
wap/test_theory_verify.wap: a dividend is its truncated quotient times the divisor plus its remainder
wap/test_theory_verify.wap: the Euclidean remainder is never negative
wap/test_theory_verify.wap: the Euclidean remainder is below the divisor's distance from zero
wap/test_theory_verify.wap: a theorem is proved by the law its `by` names
wap/test_theory_verify.wap: a theorem is proved by the laws `by` names in parentheses
```

## FAULT: `by` with two laws and a comma (2 checks)

```wap
law add_zero(a: int): a + 0 == a
law add_commutes(a: int, b: int): a + b == b + a
theorem swap(a: int, b: int): a + b + 0 == b + a := by add_zero, add_commutes
```

**Now:** "nothing defines add_zero". `by(add_zero, add_commutes)` and `by auto` are Proved.

**Expected:** Proved, the wiki's own line (wiki/proof.md "By steps").

**Cause:** the comma ends the proof before `by` has read its names. The first check also needs `add_commutes` for its old name. Beside it: the wiki's `chain` example on the same page is refused too, "a by step stands in a chain".

**Place:** the rule for `by` in wap/extensions (law statements) or its place in the operator table.

**Uses:** no sample gives two laws yet; 1 wiki page. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a theorem is proved by the laws its `by` names, one after the other
wap/test_theory_verify_wanted.wap: by runs the laws it names as steps, one after the other
```

## FAULT: a statement written with `Equal(…)` and no proof is left Untested (1 check)

```wap
law four: Equal(nat, 2 + 2, 4)
```

**Now:** `four: Untested`, for `int` too. `2 + 2 == 4` is Proved, and so is `Equal(nat, 2 + 2, 4) := refl`.

**Expected:** Proved: `wap verify` tries `auto` on a law without a proof.

**Cause:** a law without parameters is judged by computing it to yes, and an `Equal` is no yes; with a parameter, `Equal(nat, n + 0, n)`, the provers are asked and it is Proved.

**Place:** wap/prove/laws.wap `typed_verdict`.

**Uses:** `Equal(` in 1 sample, 1 lib and 22 wap files. **Core lines (estimate):** 0 in core, 2 to 4 in prove.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a law whose two sides compute to the same is Proved without a proof
```

## FAULT: a field's name is not known in the types after it, in a case of a family (4 checks)

```wap
enum Split: nat -> Prop { zero: Split(0), more(k: nat): Split(k + 1) }
```

**Now:** "nothing defines k". The same for `witness(n: nat, e: Equal(nat, n + n, 4))`, and for a letter inside a call: `more: Split(N.next(k))`.

**Expected:** accepted. lib/logic.wap's `witness(x: T, h: p(x))` works, and a function's parameter may name the one before it (wiki/type.md "Dependent Types").

**Cause:** a name in an argument of the family is looked up as a word of the program; only a letter standing alone, or in `n + 1`, is taken as the case's own.

**Place:** core/analyze/inductives.wap and letters.wap.

**Uses:** 6 wap files declare families; the wiki's `Even(e: Even(n))` form gets by without. **Core lines (estimate):** 5 to 12.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a proof by cases on its subject
wap/test_theory_elaborate.wap: a proof by cases two patterns deep
wap/test_theory_recursors_wanted.wap: Even and Odd name each other: one block, each recursor taking both motives
wap/test_theory_verify_wanted.wap: a case's field may name the fields before it
```

## FAULT: a case whose letter nothing tells stops the compiler (2 checks)

```wap
enum Anywhere: nat -> Prop { here: Anywhere(n) }
s = Anywhere.here
```

**Now:** "the unknown item type α34 settles to any, which it cannot hold" or "this list has no item at this place", without a line.

**Expected:** "here cannot tell which n it means" (wiki/enum.md).

**Cause:** the good message exists and is given for `step`; here the name `s` is typed first and the open letter is settled to `any`.

**Place:** core/analyze/holes.wap and types.wap (a constant's type).

**Uses:** an error message only. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a call that nothing tells the letter of says which
wap/test_theory_elaborate_wanted.wap: a case that nothing tells the letter of says which, over the language's nat
```

## FAULT: a law's short name breaks a pattern that uses the same name (2 checks)

```wap
enum tree { leaf, node(left: tree, right: tree) }
left_leaf(t: tree): bool := match t { node(leaf, r) => yes; _ => no }
law r: left_leaf(tree.node(tree.leaf, tree.leaf)) == yes := refl
```

**Now:** "left_leaf … this calls r", a circle that is not there. With the law named `a` both checks' laws are Proved.

**Expected:** Proved: the `r` in the pattern is a new name.

**Cause:** the bare `r` in a nested pattern is taken for the program's definition `r`, since a law without parameters is a constant. For a real constant wap says so and asks for another name; for a law it does not.

**Place:** core/analyze/matching.wap, where a pattern's name is compared with the program's words.

**Uses:** any program with a law named by one letter. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a pattern inside a pattern computes
wap/test_theory_elaborate.wap: a pattern inside a pattern falls to the next arm
```

## FAULT: the type of a named function is only the word `function` (7 checks)

```wap
g(n: int): int := n + 1
print type of g
h: int -> int = g
print type of h
```

**Now:** `function`, then `(int) -> int`.

**Expected:** `(int) -> int` both times. The checks write `nat -> nat`; their lines should take the printed form with parentheses.

**Cause:** `type of` a definition's name answers with the kind, not with the written type.

**Place:** core/type_notation.wap lines 649 to 651, `type_of_typed` in core/analyze/calls.wap.

**Uses:** `type of` in 3 samples and 2 lib files. **Core lines (estimate):** 2 to 5.

Lines of test/reds.txt:
```text
wap/test_theory_overloads.wap: a chain of twelve overloaded operators is read as the one type they keep
wap/test_theory_overloads.wap: an operator declared for two types is chosen by the values given: a list
wap/test_theory_statements.wap: a block's names are lets
wap/test_theory_statements.wap: a name written with its type holds a value of it
wap/test_theory_statements.wap: a range walk is a function of its bound
wap/test_theory_untyped.wap: a whole number is an integer where one is wanted
wap/test_theory_subtypes_wanted.wap: a parameter's condition proves the value made of it
```

## FAULT: `type of` a subtype's name (3 checks)

```wap
type one_only = nat where it == 1
type of one_only
```

**Now:** "nothing defines type_of", also for `type of nat` and `type of rational`. `type of int` and a class or enum give `Type`. `type of (nat where it == 1)` is refused with "no == takes (nat, int)", while `(int where it == 1)` gives `Type`.

**Expected:** `Type` (wiki/type.md: a type is a value, so it has a type too).

**Cause:** a name declared by `type … = …` is not taken as a value after `type of`; and a condition on `nat`, itself a subtype, does not see that a nat is an int.

**Place:** the rule for `type of` and core/analyze/scope.wap. The check on rational, set and map also writes `set[1](nat)`, which should be `set<nat>`.

**Uses:** a question asked by hand; no sample. **Core lines (estimate):** 2 to 5.

Lines of test/reds.txt:
```text
wap/test_theory_subtypes.wap: a definition whose condition names it is a type
wap/test_theory_subtypes.wap: a condition written with operators
wap/test_theory_prelude_checked.wap: a rational, a set and a map are data
```

## FAULT: a type that takes a value cannot be used on a parameter given just before it (1 check)

```wap
first(xs: list, i: position(xs)) := xs#i
print(first([5, 6, 7], 2))
```

**Now:** "no first takes (list<int>, int)"; written with `list<int>`, the `#` inside is refused as well.

**Expected:** 6, the wiki's own lines (wiki/subtype.md "A subtype that takes a value").

**Cause:** the library's `position(xs)` is not worked out: the message shows it as a type still applied to `xs`. A `position` the program declares itself works in other checks.

**Place:** core/type_notation.wap, a library type with a value parameter.

**Uses:** no sample or lib file found; 3 wiki pages. **Core lines (estimate):** 3 to 8.

Lines of test/reds.txt:
```text
wap/test_theory_subtypes.wap: a position of a list is a number that indexes it
```

## FAULT: the length a call's result type promises is not used (1 check)

```wap
type vector(T, n: nat) = list<T> where #it == n
append(a: vector(T, m), b: vector(T, n)): vector(T, m + n) := a + b
x: vector(int, 2) := append([1, 2], [3])
```

**Now:** verify lists `#it == 2` as checked when the program runs; the run then stops there.

**Expected:** refused at once: the result is a vector of 3.

**Cause:** the condition is asked of the call's value only; that the result type already says `#it == 3` is not a known fact at that place.

**Place:** core/analyze/conditions.wap, wap/prove/statements.wap.

**Uses:** sized lists in 9 wap files, no sample. **Core lines (estimate):** 3 to 10.

Lines of test/reds.txt:
```text
wap/test_theory_subtypes_wanted.wap: an append of two vectors is no vector of another length
```

## FAULT: two types of one name are shown with the compiler's own numbers (1 check)

```wap
use "sides_library.wap"      // enum Side { left; right }, leftmost: Side := Side.left
enum Side { up; down }
type of Side.up
```

**Now:** `Side 206 2:6`.

**Expected:** `Side`. A single `Side` is shown rightly.

**Cause:** where two modules declare one name, the key that tells them apart is printed.

**Place:** core/type_notation.wap, the word shown for a type. The trait messages show the same kind of key (`held_Orderable 193 4:1`).

**Uses:** what a user reads. **Core lines (estimate):** 1 to 2.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: two modules that each declare the same name are both accepted
```

## FAULT: a case with two arms is accepted (1 check)

```wap
enum Coin { Penny, Dime }
worth(c: Coin): int := match c { Penny => 1; Penny => 2; Dime => 10 }
```

**Now:** accepted; the second arm never runs.

**Expected:** refused, as wap does for an arm after a catch-all ("the arms after it never run").

**Place:** core/analyze/matching.wap, beside that refusal.

**Uses:** a slip people make. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a case has one arm
```

## FORM: equal values of a quotient in a law (2 checks)

```wap
class fraction { top: int; bottom: int where it != 0 }
same_value(a: fraction, b: fraction) := a.top * b.bottom == b.top * a.bottom
type rational = quotient(fraction, same_value)
half: rational = fraction(1, 2)
law halves: half == fraction(2, 4)
```

**Now:** the run says `yes`; the law is refused: "the kernel only assumes quotient". `set([1, 2, 2])` is refused even in a run: "set's T is a type, and this is a value".

**Expected:** Proved, both from wiki/quotient.md.

**Idea:** a value of a quotient is its carrier, and its `==` is the relation; the law then computes the relation. Known as open work in the comment of wap/types/quotients.wap line 29.

**Uses:** 0 samples and 0 lib files write `quotient(`; set and rational rest on it. That is thin for a FORM; I keep it here because the wiki has a page on it and the library's set needs it.

**Beside it, found by the way:** `top(q: rational): int := q.lift(f => f.top)` is accepted and gives 1 in a run; the wiki says it is refused, since 1/2 and 2/4 would give two answers.

**Core lines (estimate):** 40 to 80.

Lines of test/reds.txt:
```text
wap/test_theory_prelude_checked_wanted.wap: half is two quarters: 1/2 == 2/4
wap/test_theory_prelude_checked_wanted.wap: a set equal to itself in another order
```

## DROP: the kinds of functions by glyph: `↣` `↠` `⤖` `≃` (5 checks)

```wap
next: nat ↣ nat := x => x + 1
```

**Now:** "no ↣ takes (Type, Type)", and "nothing defines ⤖" or "≃"; `injection(nat, nat)` is not defined either. The checks also write a function value with `->`, which wap refuses with a hint.

**Plain wap today, tried:** state the law. `law next_injective(x: nat, y: nat, h: next(x) == next(y)): x == y` is Proved, and `law undoes(b: bool): flip(flip(b)) == b` is Proved.

**Uses:** 0 samples, 0 lib files (`↣` in lib is the product of pga.wap).

**Wiki lines that go:** all of function-kinds.md, and in subtype.md the sentence "The kinds of functions are subtypes of a function type: …".

Lines of test/reds.txt:
```text
wap/test_theory_subtypes_wanted.wap: a function giving different results for different arguments is an injection
wap/test_theory_subtypes_wanted.wap: a function reaching every value is a surjection
wap/test_theory_subtypes_wanted.wap: a function that is not injective is refused, naming injective
wap/test_theory_subtypes_wanted.wap: a function that undoes itself is a bijection
wap/test_theory_subtypes_wanted.wap: an equivalence holds a function and the function back
```

## DROP: the kernel's own spelling: levels, motives, `Subset.intro`, `list.item(nat, …)` (26 checks)

```wap
law four: Equal[1](nat, 2 + 2, 4) := Equal.refl[1](nat, 4)
```

**Now:** "nothing defines (Item Equal 1)", or the matching refusal for `Subset.intro[1](…)`, `quotient.of[1](…)`, `int.of_nat(2)`, `list.empty(nat)`, `type of nat.recursor[1]`, `type of And.intro`, `Point.Point(…)`, `Not`.

**Expected by the checks:** the terms and types of the old theory's own language.

**Plain wap today, tried:** `Equal(nat, 2 + 2, 4) := refl`, `Point(1, 2)`, `type of count([1, 2])`, `not`, a match in place of a written motive; `c: char := "é"`; `fraction(1, 0)` is refused by condition; `law wraps: (9223372036854775807 as i64) + 1 == (-9223372036854775808 as i64)` is Tested.

**Uses:** 0 samples, 0 lib files. **Wiki lines that go:** none, the wiki writes none of these.

Lines of test/reds.txt:
```text
wap/test_theory_logic.wap: And.intro takes both proofs
wap/test_theory_logic.wap: Equal at a level
wap/test_theory_logic.wap: Not is a function to False
wap/test_theory_logic.wap: a law's statement is its type
wap/test_theory_nested.wap: a nested type takes its parameters first
wap/test_theory_nested.wap: a tree holding a list of trees has a recursor with a motive for the list
wap/test_theory_nested.wap: the recursor computes through the children: a node with one leaf counts two
wap/test_theory_overloads.wap: a call giving every binder, the found ones too, leaves a function result alone
wap/test_theory_overloads.wap: a conversion's second declaration is chosen by the type wanted
wap/test_theory_overloads.wap: a prelude function finds the type of the list it is given
wap/test_theory_overloads.wap: a prelude function given every binder finds none
wap/test_theory_overloads.wap: an operator's second declaration is chosen by the values given: int
wap/test_theory_prelude_checked.wap: a bottom of zero is refused
wap/test_theory_prelude_checked.wap: a text of one code point is a char
wap/test_theory_prelude_checked.wap: a text of two code points is no char: refused
wap/test_theory_prelude_checked.wap: half is not two thirds: refused
wap/test_theory_prelude_checked_wanted.wap: the largest i64 plus one is the smallest
wap/test_theory_quotients_wanted.wap: induct proves a property of every value from the made ones
wap/test_theory_quotients_wanted.wap: lift on a made value computes: refl proves it
wap/test_theory_recursors_wanted.wap: False, And, Or and Exists are accepted with their recursors
wap/test_theory_recursors_wanted.wap: a proof of Equal computes by K
wap/test_theory_recursors_wanted.wap: a recursor on a case computes: two and two make four by refl
wap/test_theory_recursors_wanted.wap: list's recursor takes the parameter first
wap/test_theory_recursors_wanted.wap: nat is accepted with its recursor
wap/test_theory_elaborate.wap: a class is an enum of one case
wap/test_theory_elaborate.wap: a proposition's letter is found
```

## DROP: data indexed case by case: `enum vector(T): nat -> Type` (2 checks)

```wap
enum Sized: nat -> Type { bare: Sized(0), push(head: int, tail: Sized(n)): Sized(n + 1) }
```

**Now:** "an enum's case is a name, …": a result type per case is read only for families into Prop.

**Plain wap today, tried:** `type vector(T, n: nat) = list<T> where #it == n`, the wiki's own vector.

**Uses:** 0 samples, 0 lib files. **Wiki lines that go:** none; enum.md shows result types per case only for Prop, and one sentence there could say so.

Lines of test/reds.txt:
```text
wap/test_theory_nested.wap: a block nested under a container whose index lies in the block is refused
wap/test_theory_recursors_wanted.wap: vector is accepted: its recursor takes the index before the value
```

## DROP: an `if` decided by a program's own `Decidable` (4 checks)

```wap
pick(n: nat): bool := if True then yes else no
```

**Now:** the checks declare their own `enum Decidable(p: Prop): Type { is_false(h: Not(p)): Decidable(p), … }`, whose cases wap does not read; the refusals they expect never come up.

**Plain wap today, tried:** `if` on a bool: `flip(b: bool): bool := if b then no else yes` with `law r: flip(yes) == no := refl` is Proved.

**Uses:** 0 samples; `Decidable` stands in lib/logic.wap only. **Wiki lines that go:** none, no page names it. What stays, and fails today only because `exists` is not read: `if exists n: nat where n * n == 2` must be refused.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a choice by a proposition matches its decision
wap/test_theory_elaborate.wap: a choice by a proposition nothing decides is refused
wap/test_theory_elaborate.wap: a decision is built from the decisions of its parts
wap/test_theory_elaborate.wap: a proposition two declarations decide is refused naming both
```

## DROP: a subtype whose condition is an axiom (1 check)

```wap
axiom odd(n: int): bool
type odd_number = int where odd(it)
```

**Now:** refused: "a type depends only on values computed without acting, but odd(it) has Noncomputable". That is wiki/type.md's rule.

**Plain wap today, tried:** `type odd_number = int where it % 2 == 1` with `f(n: odd_number): int := n + 1` and `law r(n: odd_number): f(n) == n + 1` is Proved.

**Uses:** none. **Wiki lines that go:** none.

Lines of test/reds.txt:
```text
wap/test_theory_subtypes_wanted.wap: a function over a subtype whose condition the kernel only assumes computes
```

## DROP: a name first given in both parts of an `if`, used after it (1 check)

```wap
f(n: nat): nat := {
 if n == 0 { t = 2 } else { t = 3 }
 t
}
```

**Now:** "nothing defines t", in a build and in verify.

**Plain wap today, tried:** `t = if n == 0 then 2 else 3` (its law is Proved), or `t = 0` before the `if`.

**Uses:** none can exist, the build refuses it. **Wiki lines that go:** none found that promise it.

Lines of test/reds.txt:
```text
wap/test_theory_statements.wap: a name both parts give is seen after the choice
```

## DROP: an alias of a quoted keyword, `alias trust => :unproven` (1 check)

**Now:** "nothing defines :unproven".

**Plain wap today, tried:** `alias trust => unproven` gives `t: Unproven`.

**Uses:** 0 samples, 0 lib files. **Wiki lines that go:** alias.md lines 110 and 111, written without the colon instead.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: an alias of unproven leaves a proof open: Unproven
```

## DROP: a class with fields that extends a number (1 check)

```wap
class Meters < int {unit: text}
```

**Now:** "nothing defines Meters", so the law about it has no verdict and nothing false is proved.

**Plain wap today, tried:** `class Larger extends Base { y: int }` for classes; wiki/subtype.md has `type Color < int` for a number with words of its own.

**Uses:** none in samples or wiki. **Wiki lines that go:** none.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a law rebuilding a class that extends a number is not proved
```

## TEST: the program is refused, only the rule's name is another (14 checks)

`refused_by` keeps a line only where it says "refused by <rule>"; these programs are refused with another rule or in plain words. For the first eight I read the refusal itself. Corrected:
- `one => …` before the last arm, `other` beside `_`, `successor(k, j)`: `check(…, elaborated(…) != "", yes)`. The refusals are "one takes every value, so the arms after it never run", the same for `other`, and "successor names each of its fields: n".
- `Truthy.recursor(N.nought, N.nought, n)` on an `N`, with an enum not named `bool`: `"refused by argument type"`.
- a law proved by a function of the host: `"refused by proof"`.
- `s#1 = n` on a number: `"refused by argument type"`; `s#1: nat = n`: `"refused by unknown name"`.
- a name set inside a function: `!= "", yes`; the refusal says to write `let total` or `global total`.
- `proposition_extensionality(a, a, …)` as a proof of `a`: `"refused by argument type"`.
- `law wrong: Equal(bool, not no, no) := Equal.refl(bool, no)` without levels: `"refused by value type"`, as expected.
- `by grow`, stated with `==` over `int`: `law grow(n: int): same(n) == same(same(n))`, then `law looping(a: int): same(a) == a + 1 := by grow`: `"refused by endless rewriting"`, as expected.
- `y: nat? := yes` for `bool.yes`: `"refused by value type"`, as expected.
- `type of 3 + P(1)` with `class P { x: int }` for `3 + bool.yes`: `"refused by argument type"`. (`3 + yes` is 4 in wap.)
- `type of 1 + (2 * shade.dark)` with `enum shade { dark }`: the answer holds `no * takes (int, shade)`.

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: a match's patterns are cases
wap/test_theory_elaborate.wap: a match has one arm for the cases left out
wap/test_theory_elaborate.wap: a pattern names each field once
wap/test_theory_elaborate.wap: a recursor takes apart its own type
wap/test_theory_elaborate.wap: a host's operation giving a type that may be a proposition proves nothing
wap/test_theory_statements.wap: a part of a value is never given a value as if it were a name
wap/test_theory_statements_wanted.wap: a part of a value written with a type is never given a value as if it were a name
wap/test_theory_subtypes.wap: a name a function's body sets is no constant, a set inside a branch too
wap/test_theory_logic.wap: the axiom is the only door to an unproved statement
wap/test_theory_logic.wap: a recursor's computing is refl's to prove: a wrong value is refused
wap/test_theory_verify.wap: laws `by` names that rewrite without end are refused
wap/test_theory_elaborate.wap: a value of no part of an optional is refused
wap/test_theory_elaborate.wap: a call no declaration of its operator fits is refused
wap/test_theory_elaborate.wap: a call no declaration fits names why each does not, a refusal inside an argument included
```

## TEST: the program names its things by words that wap keeps for itself (6 checks)

`enum Truth { no, yes }`, `enum True: Prop { yes }`: a case cannot be named `yes` or `no`. With wap's own `bool` the behaviour is right. Corrected:
- `enum N { nought, next(n: N) }`, `is_zero(n: N): Prop := match n { nought => True; other => False }`, `type of is_zero(N.nought)` → `Prop`
- `flip(b: bool): bool := if b then no else yes`, `law r: flip(yes) == no := refl` → `r: Proved`
- the sorted stack with `less(a: color, b: color): bool`: `type of sorted_stack(…)` → `Stack<color>`
- a type without `less`: `"refused by argument type"`; the message names the missing `less(a: shade, b: shade)` but not the trait, which wiki/trait.md wants for `sort`
- two traits with one `less`: the type's own is taken. `type of smaller(color.red, color.green)` → `color`, `type of less(color.red, color.green)` → `bool`

Lines of test/reds.txt:
```text
wap/test_theory_elaborate.wap: `other` stands for the cases left out
wap/test_theory_elaborate.wap: a choice by a bool computes
wap/test_theory_elaborate.wap: a trait's operation at a letter's type is the definition's to be given
wap/test_theory_elaborate.wap: a type without the trait's operation is refused naming the trait
wap/test_theory_elaborate.wap: an operation two traits have is refused naming both
wap/test_theory_elaborate.wap: an operation two traits have is the declaration of its name that fits
```

## TEST: the answer is right and is spelled or typed another way (10 checks)

Corrected, each run by me:
- `type of 2 + 3` → `int`; `square(3)` → `int`; `twice(2)`, `twice("a")` → `int`, `text` (wiki/type.md: `type of 3` is `int`)
- `type of Stack.item(nat.zero, Stack.empty)` → `Stack<nat>`
- `type of #[1, 2]` → `int`, for the count of a `list.item(nat, …)`
- `type of not(True)` → `bool` (wiki/proposition.md; note that wiki/universe.md says `type of (1 == 1)` is `Prop`)
- `type of identity` → `function` for a function with a letter that nothing tells
- `compose(f, f)` with `f: (x: nat) -> nat := x => x + 1` → `(nat) -> nat`; the `f: (x: Type) -> Type := x => x` of these programs is refused, a function on types nobody writes. `twice((x: int) => x, 0)` without that `f` → `int`
- a list where an int is wanted: the message holds `gives Stack<int>` (for a `nat` item `gives Stack<nat>`), not `is a Stack<nat>`

Lines of test/reds.txt:
```text
wap/test_theory_overloads.wap: an operator declared for two types is chosen by the values given: nat
wap/test_theory_untyped.wap: an untyped function's type is found from its call
wap/test_theory_untyped.wap: an untyped function called with two kinds is one version per kind
wap/test_theory_elaborate.wap: an enum's parameter is found from its cases
wap/test_theory_elaborate.wap: a count is a number
wap/test_theory_logic.wap: not is a function to a proposition
wap/test_theory_elaborate.wap: a letter given nothing to find it from cannot be found
wap/test_theory_elaborate.wap: letters whose types depend on each other are found
wap/test_theory_elaborate.wap: a function's binder takes its type from the one wanted
wap/test_theory_elaborate.wap: a refusal shows a list type as a program writes it, Stack<nat>
```

## TEST: the check asks the wrong half of `wap verify` (6 checks)

The module these checks run says Proved, FAILED for a law without parameters, or Untested. "Tested", a counterexample and the conditions left to the run come from the other parts of the `wap verify` command. Corrected, with `wap_verified` or `checked` in place of `verified` or `elaborated`:
- `law hard(n: nat): n * n * n >= n` → `hard: Tested`
- `law wrong_add(n: nat): n + n == n` → `wrong_add: FAILED, counterexample n = 1`. For an enum that holds itself wap says "no values of its binders' types to try".
- `fact_positive` alone → `Untested, its trial ran out of stack`, which wiki/proof.md foresees for a trial like this
- the count taken before `xs.pop()`: `wap verify` does list `1 <= it and it <= #xs is checked when the program runs`, at two places, and `it >= 0` once: expect `lines_with(checked(…), "it <= #xs") > 0`
- `g_count` and `f_count`: `unproved(verified(…), "g_count")` → `yes`. They are not false: `g(xs) == #xs` grows the list first and then counts it, a run says `yes`, and `wap verify` says Tested.

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a law nobody proved, every tried value holding it, is Tested
wap/test_theory_verify.wap: a broken law shows its counterexample
wap/test_theory_induction.wap: fact(n) > 0 alone stays Tested
wap/test_theory_subtypes.wap: a position from a count taken before the list shrank is still checked when the program runs
wap/test_theory_verify.wap: a law of a function whose callee grows its list is run, never proved from the list as it was given
wap/test_theory_verify.wap: a law of a function calling a function value it is given is run, never proved from the list as it was given
```

## TEST: the proof or the wording has moved on (5 checks)

Corrected, each run by me unless noted:
- `law one_left(n: int): 1 * n == n`, then `law both(m: int, n: int): m + (0 + 1 * n) == m + n` → both Proved, for the proof through `equal_congruent`, which is gone
- `law twice_zero(m: nat): m + 0 + 0 == m := by add_zero_right` for `:= add_zero_right(m + 0)`: a law without a written proof is not called, it is named after `by` (run with `int`)
- a refused function: `lines_with(resting_twice, "this gives text, the function says it gives int") == 1` and `lines_with(resting_twice, "this calls f (") == 2`; the output says both
- `law widened(a: nat, b: nat): a < b ⇒ a < b + 1` → `widened: Proved`; `a∈ℕ` as a parameter is a second spelling of `a: nat` that no sample uses in a law

Lines of test/reds.txt:
```text
wap/test_theory_verify.wap: a law is proved by rewriting both sides with earlier laws that shrink them
wap/test_theory_verify.wap: a law the provers proved proves the laws after it
wap/test_theory_verify.wap: a refused function is said once a run
wap/test_theory_verify.wap: each law resting on a refused function names it
wap/test_theory_verify_wanted.wap: an implication in unicode proves a bound widened by one, as the named hypothesis does
```
