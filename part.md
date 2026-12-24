# Sorted reds: proof, part 1

**The part:** 119 of the 287 lines of kind `proof` in `test/reds.txt` (origin/main 834d2dc). First file `test_proof_wanted.wap`, last file `wap/test_theory_effects_wanted.wap`; part 2 starts at `wap/test_theory_elaborate.wap` and holds the other 168. Whole files only: cutting after the next file would give 176 and 111, further from half.

| class | groups | checks |
|---|---|---|
| GREEN | 0 | 0 |
| FAULT | 25 | 67 |
| FORM | 3 | 12 |
| DROP | 8 | 22 |
| TEST | 1 | 18 |
| HOST | 0 | 0 |
| **sum** | **37** | **119** |

**All 119 are still red**, in one run of the 18 test files on Linux (165 green, 118 red printed; the 119th is a check on a page that does not compile). So the list is up to date for this part, and no check needs a machine or service this box lacks. All of them could be run. Nothing here was seen on a Mac.

**What to decide first**
1. Two groups accept what they should refuse, with a result that shows: a function that tells equal quotient values apart, and a `list<int>` with -1 in it taken as a list of positives. No false statement could be proved in any attempt.
2. Two groups break everyday programs: a list of a subclass given as a list of its parent does not start, and nothing can be added to a `list<nat>`.
3. The largest proof group (9 checks) is one cause, `nat`: recursion over it is not seen to end, and propositions over it do not take it.
4. The DROP groups take 22 checks away without code.

Core lines are estimates from reading the source, not from trying a change. "Tried" means the program was run here. Use counts are files that contain the word, found by search.

## FAULT: a function that tells equal values of a quotient apart is accepted (1 check)

```wap
class fraction { top: int; bottom: int where it != 0 }
same_value(a: fraction, b: fraction) := a.top * b.bottom == b.top * a.bottom
type rational = quotient(fraction, same_value)
top(q: rational): int := q.lift(f => f.top)
half: rational = fraction(1, 2)
other: rational = fraction(2, 4)
print(half == other)             // yes
print(top(half) == top(other))   // no
```

**Gives:** it compiles, runs and prints `yes` then `no`: two equal values give two results. `wap verify` says nothing and exits 0. **Expected:** refused (wiki/quotient.md, "Functions out of a quotient": "without it the function is refused").
**Cause:** `lift` in `wap/types/quotients.wap` takes any function; the proof that it gives equal results for joined values is never asked for (the file's own closing note lists it as waiting). Of the wrong values in this part this one is the most serious.
**Uses:** `quotient` stands in 1 sample file and 4 lib files, counting comments. **Core lines (estimate):** 10 to 20, a condition asked where `lift` is called.

Lines of test/reds.txt:
```
wap/test_quotient_refusals_wanted.wap: a function that tells joined values apart is refused
```

## FAULT: `wap verify` is silent about a function that reads data out of a proof (2 checks)

```wap
use logic
which(A: Prop, B: Prop, p: Or(A, B)): bool := match p { left(a) => yes; right(b) => no }
```

**Gives:** nothing, exit 0. Called from a law it is refused, but only then ("this calls which …, which wap refuses"). A smaller case, `enum Two: Prop { one, two }` with `pick(t: Two): bool := match t { one => yes; two => no }`, is refused by the kernel when asked for, yet a plain run prints `yes`. **Expected:** refused by elimination, where it is written (wiki/proposition.md "What a proof keeps to itself").
**Not unsound as far as tried:** six attempts to prove `yes == no` through such a function were all refused.
**Cause:** `wap verify` types a function with letters or `Prop` parameters only for the calls it finds, so one nobody calls is never judged. Likely place: `wap/prove/verify.wap` and the list of instances it walks. The tests also expect two different rule names (`elimination`, `value type`) for the same program: one of the two lines has to change.
**Uses:** the logic library is used by 1 sample and 2 lib files. **Core lines (estimate):** 5 to 10.

Lines of test/reds.txt:
```
wap/test_proposition_refusals_wanted.wap: a proof decides no data
wap/test_theory.wap: a proof is never taken apart into data
```

## FAULT: a list<int> is taken as a list of a subtype without a check (2 checks)

```wap
type positive = int where it > 0
count(ys: list<positive>) := #ys
xs: list<int> = [0 - 1, 2]
print count(xs)    // 2
```

**Gives:** `2`, although -1 is in the list. An item is checked only if the function happens to use it as a positive. **Expected:** refused, the fix-it naming `xs as list<positive>` (wiki/subtype.md "Lists of a subtype").
**Cause:** the conversion of a list to a list of narrower parts goes through instead of being refused; the place is the choice of conversion in `wap/core/analyze/fits.wap` (`repacked`, `shared`).
**Uses:** a list of a subtype is written in lib and wap itself; every such parameter is affected. **Core lines (estimate):** under 5.

Lines of test/reds.txt:
```
wap/test_subtype_wanted.wap: a list<int> given where a list<nat> is wanted is refused, naming as list<nat>
wap/test_subtype_wanted.wap: a list<int> given where a list of a subtype is wanted, with no as, is refused with a fix-it naming as
```

## FAULT: a list of a subclass given as a list of its parent makes a broken module (2 checks)

```wap
class Animal { name: text }
class Cat extends Animal {}
name_count(xs: list<Animal>) := #xs
cats: list<Cat> = [Cat("Tom")]
print name_count(cats)
```

**Gives:** `Invalid input WebAssembly code … type mismatch: expected (ref null $type)`; the program does not start. The same with `cats as list<Animal>`. `[Cat("Tom")]` written where a `list<Animal>` is wanted works. **Expected:** 1 (wiki/subtype.md: "a list<Cat> fits where a list<Animal> is read").
**Cause:** typing says the two lists are the same value, but the emitter gives them two unrelated WebAssembly array types. Places: `parts_as_they_are` and `shared` in `wap/core/analyze/fits.wap`, or the list types in `wap/core/emit`.
**Uses:** `extends` in 3 sample files, 1 lib file and 9 wap files. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```
test_subtype_lists_wanted.wap: a list of a subclass is shared where a list of its parent is only read
test_subtype_lists_wanted.wap: rename_all(cats as list<Animal>)
```

## FAULT: nothing can be added to a list of a subtype (4 checks)

```wap
xs: list<nat> = [1]
xs.add(2)
print xs
```

**Gives:** `xs is shared as a list<int>, which may only be read, but it is changed: write xs as list<int> for a copy that may change`. The same for `list<char>` and `list<positive>`, and inside a function. **Expected:** `[1, 2]`, the added item checked. `xs = xs + [2]` works and is the way round today.
**Cause:** the list's own `add` is read as a function of a `list<int>`, so the rule against sharing (`shared`, `shared_refused` in `wap/core/analyze/fits.wap`) hits the owner too. The letter of `add` should be bound to the subtype.
**The two "filtered list" lines** are red only because the add before them was left out; the filter alone gives the right `[2, 3]` (tried).
**Uses:** `.add(` in 15 sample files and 64 lib files; every list of a `nat`, `char` or own subtype meets it. **Core lines (estimate):** 3 to 8.

Lines of test/reds.txt:
```
test_subtype_lists_wanted.wap: an int added to a list of a subtype is checked and added
test_subtype_lists_wanted.wap: positives.add(k)
test_subtype_lists_wanted.wap: a filtered list of a subtype is a list of ints where one is wanted
test_subtype_lists_wanted.wap: a filtered list of a subtype written as a list of ints is a copy
```

## FAULT: proofs and recursion over `nat` (9 checks)

```wap
double(n: nat): nat := match n { zero => 0; successor(k) => double(k) + 2 }
law doubled(n: nat): double(n) == n + n
effects of double
```

**Gives:** `(Div Fail)` and `doubled: Untested`, and in the proof of `Even(double(n))`: `step's values give one letter two types`. **Expected:** Pure, `doubled: Proved`, `double_even: Proved`: the first example of wiki/proof.md. This is the largest group of this part.
**Cause, tried on variants:** `nat` is `int where it >= 0`, and the theory treats it as that and nothing more.
1. *Ending and coverage.* The same function over an own `enum N { z, s(k: N) }` is Pure and its law Proved; over `int` with `if n <= 0` it is Pure too. Over `nat` it is `(Div Fail)` or `Div`, by `match`, by `n <= 0` and by `nat.recursor`. The match goes through `zero⁻¹` and `successor⁻¹`, functions that may give nothing, so it counts as one that may fail, and a missing case is not seen either: over an own enum a missing case is "refused by covering" (tried), over `nat` it is not.
2. *Propositions over nat.* `enum Even: nat -> Prop` takes an `int`: with `double(k)` a nat the kernel says "double(k) is a nat, and Even takes a int". With `Even: int -> Prop` and an int `double`, the same step is Proved (tried).
**Idea:** teach the kernel once that nat has the two cases zero and successor and a recursion that ends, and read a nat as its int where a proposition is indexed.
**Places:** `wap/types/numbers.wap` (the inverses), `wap/prove/matches.wap`, `wap/prove/recursion.wap`, `case_bound` in `wap/core/analyze/fits.wap`.
**Also seen:** `wap verify` prints a raw WebAssembly backtrace ("call stack exhausted") above the verdict `Untested, its trial ran out of stack`.
**Uses:** `nat` in 1 sample, 1 lib and 38 wap files, and nearly every proof page of the wiki. **Core lines (estimate):** 30 to 60, mostly in `prove/`.
No fix was tried; each half of the cause was confirmed on two or more programs.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law double_even(n: nat): Even(double(n)) :=
test_proof_wanted.wap: a law's proof is a function giving a proof for each value
test_proof_wanted.wap: axioms of a law proved without any
wap/test_proof_refusals_wanted.wap: wap verify: a law with its proof is Proved
wap/test_proof_refusals_wanted.wap: wap verify: a law over nat is proved by induction
wap/test_proof_refusals_wanted.wap: wap verify: a by in a recursive proof's arm is answered
wap/test_proof_refusals_wanted.wap: a match that misses a case proves nothing
wap/test_proof_refusals_wanted.wap: a proof apart from its law proves it
wap/test_proof_refusals_wanted.wap: a proof in a module the program uses proves its law
```

## FAULT: a law without a written proof is no function to call (3 checks)

```wap
law add_commutes(a: int, b: int): a + b == b + a
law again(a: int, b: int): a + b == b + a := add_commutes(a, b)
```

**Gives:** `add_commutes: Proved`, then `nothing defines add_commutes`. `:= by add_commutes` does work, and so does a call once the law is written with `:= by auto` (both tried). `axioms of same` and `type of same(1)` fail the same way. **Expected:** a proved law is called like a function (wiki/proof.md "By other laws"), and a law nobody proved is refused with a message that names it, never "nothing defines".
**Cause:** a law without `:=` declares no definition, so only `by` finds it. Places: `definitions_asked` (`wap/core/analyze/effects.wap`), `axioms_of_typed` (`calls.wap`) and the laws' list in `wap/prove/laws.wap`.
**The i64 check needs one thing more:** `law added_alike(a: i64, b: i64): a + b == b + a` is Untested today, "the kernel only assumes +", so with its name found it would still not rest on `[i64_add_wraps]`.
**Uses:** 10 laws and theorems in samples, 6 in lib, 37 in wap. **Core lines (estimate):** 5 to 15, the i64 axioms not counted.

Lines of test/reds.txt:
```
test_proof_wanted.wap: a proved law is used by calling it
test_proof_wanted.wap: an i64 law proved through i64_add_wraps without a `by`
wap/test_proof_refusals_wanted.wap: a tested law proves nothing
```

## FAULT: `by` with several steps reads its first step as a value (3 checks)

```wap
law add_zero(a: int): a + 0 == a
law add_commutes(a: int, b: int): a + b == b + a
law swap(a: int, b: int): a + b + 0 == b + a := by add_zero, add_commutes
```

**Gives:** `nothing defines add_zero`, though the line above defines it. One step (`by add_commutes`) is understood; even `by computing, arithmetic`, wap's own steps, fails. **Expected:** Proved (wiki/proof.md "By steps": "by runs the steps it names, one after the other").
**Cause:** with a comma the names are bound as ordinary values, while a single name is left alone. Place: the binding of `by` (`NAMING_WORDS` in `wap/types/questions.wap`, `wap/core/analyze/scope.wap`).
**Uses:** `by` with a step in about 4 proof files of the samples; a second step is the natural next thing. Other checks of the same kind stand in `wap/test_theory_verify*.wap`, the other part. **Core lines (estimate):** 1 to 5.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law swap(a: int, b: int): a + b + 0 == b + a := by add_zero, add_commutes
test_proof_wanted.wap: law swap_held(a: int, b: int): a + b + 0 == b + a := {
test_proof_wanted.wap: a by in a let proves the statement its name is declared
```

## FAULT: `And`, `Or` and `not` over propositions are not there without `use logic`, and only half there with it (8 checks)

```wap
law both_equal: Equal(nat, 1, 1) and Equal(nat, 2, 2)
law no_is_no_yes: not Equal(bool, no, yes)
```

**Gives:** `nothing defines And`, and `not's p is a type, and this is a value`. Between comparisons it all works: `1 == 1 and 2 == 2`, `1 == 2 or 2 == 2` and `not (no == yes)` are Proved (tried). With `use logic`, `And(…)` and `Or(…)` are read but stay Untested, and `and` between two propositions still says `nothing defines And`. **Expected:** Proved (wiki/proposition.md, the table of connectives; "Without it, logic is classical").
**Cause:** `and`, `or` and `not` are the bool words, turned into `And`/`Or` by name although those live in `lib/logic.wap`, which is not loaded for them. The introduction step (`wap/prove/introduction.wap`) also does not find the parts of a library `And`. The library's law `and_swap` cannot be named by `by`, not even after `use logic` (tried): `lib/logic.laws.wap` is not read.
**Uses:** `And(`/`Or(` in 1 sample, 3 lib and 8 wap files. **Core lines (estimate):** 10 to 25.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law swapped(a: Prop, b: Prop, h: And(a, b)): And(b, a) := by and_swap
test_proof_wanted.wap: a by names a law the program does not define
wap/test_theory_connectives.wap: both of two propositions hold, a proof of each
wap/test_theory_connectives.wap: one of two propositions holds, a proof of it
wap/test_theory_connectives.wap: a goal stated with not is proved by a law concluding False
wap/test_theory_connectives.wap: and joins two propositions nothing decides
wap/test_theory_connectives.wap: or joins two propositions nothing decides
wap/test_theory_connectives.wap: not of a proposition is a proposition
```

## FAULT: an axiom about any proposition cannot be used in a proof (5 checks)

```wap
axiom choice(a: Prop): a
law anything(a: Prop): a := choice(a)
```

**Gives:** `this proof gives the kernel no term to check … the kernel only assumes choice (Noncomputable)`. The same with an axiom over an int, `axiom choice(n: int): n * n >= 0`, is `Proved, rests on choice` (tried). Printing `axioms of anything` in a plain run crashes the compiler: `function_key: this value is of another shape than the Define wanted at core/bindings.wap:148:1`. **Expected:** `anything: Proved, rests on choice`.
**Cause:** where the parameter is a proposition, the axiom's call keeps no kernel term. The three laws that rest on excluded middle fail here too, and two of them need two things more: `A or not A` is refused (`not A` is no type there), and `excluded_middle` lives in `lib/classical.wap`, which `use logic` does not bring, against the wiki's "excluded middle needs no use". Places: `wap/prove/laws.wap`, `wap/prove/bodies.wap`.
**Uses:** 1 sample and 2 lib files declare axioms. **Core lines (estimate):** 10 to 20.

Lines of test/reds.txt:
```
wap/test_proposition_refusals_wanted.wap: excluded middle needs no use
wap/test_proposition_refusals_wanted.wap: use constructive refuses a proof resting on excluded middle
wap/test_theory.wap: the axioms a law rests on
wap/test_theory.wap: two proofs of one proposition are equal
wap/test_theory_connectives_wanted.wap: a proposition a function gives is read as its call inside a type
```

## FAULT: `exists` is not read in a law or a condition (3 checks)

```wap
law some_sum: exists n: nat where n + n == 4
if exists n: nat where n * n == 2 { print 1 }
```

**Gives:** `nothing defines n`, for the law under `wap verify` and for the `if` in a run, with or without `use logic`. **Expected:** the law is wiki/proposition.md's own example; the `if` and `while` are refused as undecidable; `p.first` is refused because the witness stays in the proof. So all three programs are refused today, but for a reason that sends the reader the wrong way.
**Cause:** the rule `exists $name: $type where $condition` of `lib/logic.wap` does not fire in these places, although the axiom of twin primes, with the `exists` on its own line, is accepted.
**Uses:** `exists` or `∃` in 1 sample, 2 lib and 5 wap files (the sample is the proof about √2). **Core lines (estimate):** 5 to 10, plus the refusal "undecidable condition", about 5.

Lines of test/reds.txt:
```
wap/test_proposition_refusals_wanted.wap: an if on a proposition nobody can decide is refused
wap/test_proposition_refusals_wanted.wap: a while on a proposition nobody can decide is refused too
wap/test_kernel_pitfalls_wanted.wap: the witness of an exists is not projected
```

## FAULT: `True.intro` is not known (2 checks)

```wap
use logic
law t: True := True.intro
```

**Gives:** `nothing defines intro … did you mean int_of?`; `:= refl` and `:= by auto` do not prove `True` either, so `True` has no proof at all. `law nope: False := True.intro` is refused, as it should be, but for that reason and without a rule's name. **Expected:** wiki/proposition.md's table: a proof of `True` is `True.intro`.
**Cause:** the kernel declares `·True.intro` (`wap/kernel/logic.wap`) and gives programs only the names `True` and `False`, not the case.
**Uses:** no sample writes it; it is the base case of the wiki's table. **Core lines (estimate):** 1 to 3, one more name in `logic_declared`.

Lines of test/reds.txt:
```
test_proposition_wanted.wap: True has its proof
wap/test_proposition_refusals_wanted.wap: False has no proof
```

## FAULT: the type of a function is shown without its types (5 checks)

```wap
f(x: int): int := x + 1
print(type of f)                // function
g: int -> int = f
print(type of g)                // (int) -> int
law self_implied(a: Prop): a implies a := (h: a) => h
print(type of self_implied(True))   // (a) -> a
```

**Gives:** as in the comments; the last one keeps the letter `a` where `True` was given, which is wrong, and `type of And.intro` or `type of Coin.Dime` is refused ("takes a value for each of its fields"). **Expected:** `int -> int`, `True implies True`, and a case's type as a function of its fields.
**Cause:** `type of` answers the word `function` for a definition instead of its signature, and does not fill the letters of a call. Place: `answered` in `wap/core/analyze/calls.wap`.
**The line "compiled and ran"** is red because the check beside it stops the page.
**Uses:** `type of` in 3 sample files and 2 lib files. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```
test_proposition_page.wap: a implies b between propositions is proved by a function from a's proofs to b's
test_proposition_page.wap: test_proposition_page.wap compiled and ran
wap/test_theory_connectives.wap: a choice by a comparison is a choice of data
wap/test_theory.wap: an enum's case is declared under its type's name
wap/test_theory.wap: enums that name each other are one block
```

## FAULT: a type that reads an earlier list fails in a generic function (3 checks)

```wap
type position(xs: list<T>) = nat where 1 <= it and it <= #xs
at(xs: list<T>, p: position(xs)): T := xs#p
print at([10, 20, 30], 2)
```

**Gives:** `at's arguments give one letter two types`. With `list<int>` in place of `list<T>` it gives 20 (tried). A list with a condition of its own fails in the same way: `first_of(xs: list<nat> where #it > 0): nat := at(xs, 1)` says `xs is a where, and position(xs) takes a list<nat>`. **Expected:** 20, and the second accepted (wiki/subtype.md "A subtype that takes a value").
**Cause:** the list given to the type `position(xs)` is not read as the plain list it is: its letter is bound twice, or its condition stands in the way. Place: `arguments_fitted` (`wap/core/analyze/calls.wap`). The check that uses `position(xs)` without declaring it also meets the library's own `position`, which takes no value; the wiki shows both.
**Uses:** `xs#i` on lists is everywhere; types with a value are used only in wap's own `word(bits)`. **Core lines (estimate):** 5 to 10.

Lines of test/reds.txt:
```
test_subtype_wanted.wap: the type of i names the argument before it
wap/test_subtype_wanted.wap: a parameter's type reads an earlier parameter: an index of the list given
wap/test_theory_arithmetic.wap: a list whose type says it holds an item has a position in range
```

## FAULT: a length named in a type is unknown to the conditions after it (3 checks)

```wap
at_index(xs: vector(int, n), i: int, inside: i < n = by auto): int := xs#i
print at_index([5, 6, 7], 2)
```

**Gives:** `nothing defines n`; also in a body, `size_of(xs: vector(int, n)): int := n`. `#xs` in place of `n` works: with `xs: list<int>` and `i < #xs` it prints 6 (tried). `i: int where it < n` was not refused where it stood in a parameter's own type (tried). **Expected:** 6: n is the length of the list given.
**Cause:** the letter is bound as a type's letter only, never as a value. Place: `wap/core/analyze/scope.wap`.
**Uses:** none in samples or lib, which write `#xs`. It stays a FAULT because the letter already works in the result type and in other parameters, so half of one rule is missing. **Core lines (estimate):** 5 to 10.

Lines of test/reds.txt:
```
test_proof_wanted.wap: at_index(xs: vector(int, n), i: int, inside: i < n = by auto): int := xs#i
test_proof_wanted.wap: second_of_three(): int := at_index([5, 6, 7], 2)
test_proof_wanted.wap: a call's proof may name a letter its arguments' types give
```

## FAULT: a new type's own text is ignored when it is joined to a text (1 check)

```wap
type Color < int
text(c: Color): text := "color " + (c as int)
print "" + (5 as Color)     // 5
print "${5 as Color}"       // color 5
```

**Gives:** `5` with `+`, `color 5` in every other place. **Expected:** `color 5` (wiki/subtype.md "A new type from an old one" shows this very line).
**Cause:** `+` with a text turns the Color into its int first and prints that. Place: the text join in `wap/types/operators.wap` or its lowering.
**Uses:** no sample or lib file declares such a type; wap has `hex`, `binary` and `path`. **Core lines (estimate):** 1 to 5.

Lines of test/reds.txt:
```
test_subtype_wanted.wap: a subtype may give its own text
```

## FAULT: an optional subtype and a plain value do not share a letter (1 check)

```wap
type positive = int where it > 0
same(value: T, expected: T) := value == expected
three: any = 3
print same(three as positive?, 3)
```

**Gives:** `no same takes (positive?, int)`. With `int?` it is accepted (tried), and `x == 3` is yes. **Expected:** yes, as for `int?`.
**Cause:** the letter T joins `int?` with `int`, and `positive` with `int`, but not both steps at once. Place: `letters_bound` in `wap/core/analyze`.
**Uses:** rare in samples. **Core lines (estimate):** 1 to 5.

Lines of test/reds.txt:
```
test_subtype_lists_wanted.wap: an any's value as an optional subtype is the value
```

## FAULT: a recursor called through its type takes the type as an argument (1 check)

```wap
enum Light { red, green }
print Light.recursor(10, 20, Light.green)
```

**Gives:** `no recursor takes (list<Light>, int, int, Light)`; `nat.recursor(…)` works. **Expected:** 20 (wiki/enum.md "The recursor").
**Cause:** `Light` in front of the dot is read as the list of its cases and put first. Place: `owned`/`owners` in `wap/core/analyze/calls.wap`.
**Uses:** `recursor(` in no sample, 1 lib and 9 wap files; the wiki says programs rarely call it. **Core lines (estimate):** 1 to 5.

Lines of test/reds.txt:
```
test_proof_wanted.wap: a recursor called through its type is that type's, with another enum's in scope
```

## FAULT: a case's value keeps its run-time test inside a law (2 checks)

```wap
enum Figure { Circle(radius: int), Square(side: int) }
area(c: Circle) as int := c.radius * c.radius
law circle_area: area(Circle(2)) == 4 := refl
```

**Gives:** the kernel refuses it: the statement holds `narrowed(Circle(…), "this value is of another shape …")`, which it cannot compute. `print area(Circle(2))` gives 4. **Expected:** Proved: the case is written right there.
**Cause:** a value built by its own case still gets the test for the case's shape. Place: `narrowing_converted` (`wap/core/analyze/fits.wap`), which should skip a test decided by the value's own form.
**Uses:** functions of one case's shape are common in programs; laws about them are not yet. **Core lines (estimate):** 1 to 5. The skipped test would save run time too.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law circle_area: area(Circle(2)) == 4 := refl
test_proof_wanted.wap: a law calling a function of a case's shape with a value of that case is proved by refl
```

## FAULT: an axiom whose statement stands on the next line loses its name (1 check)

```wap
axiom foo: 1 == 1
print axioms of foo      // [foo]
axiom baz:
	2 == 2
print axioms of baz      // [==]
```

**Gives:** `[==]`, or `[=]` for the wiki's twin primes. **Expected:** `[baz]`. `wap verify` lists the axiom by its right name.
**Cause:** the name is taken from the statement's first node in that layout. Place: `key_word` over `axioms_named` (`axioms_of_typed` in `wap/core/analyze/calls.wap`), or the layout rule of `axiom`.
**Uses:** the wiki writes its axiom so. **Core lines (estimate):** 1 to 3.

Lines of test/reds.txt:
```
wap/test_proof_refusals_wanted.wap: an axiom is reported
```

## FAULT: a hypothesis of two parts joined by `and` is not used (1 check)

```wap
law predecessor(i: nat, n: nat, h: 1 <= i and i <= n): i - 1 <= n
```

**Gives:** `Tested`. With the two parts as two hypotheses, `h: 1 <= i, k: i <= n`, it is Proved (tried, for nat and for int). **Expected:** Proved.
**Cause:** the prover for sums and comparisons takes a hypothesis only when it is one comparison. Place: where `wap/prove/linear.wap` gathers its facts.
**Uses:** every range condition is of this form: all of `lib/primitive.wap`, `position`, `byte`. **Core lines (estimate):** 2 to 5.

Lines of test/reds.txt:
```
wap/test_theory_arithmetic.wap: an index in its range keeps its predecessor in range, Proved
```

## FAULT: a loop that reads a list by position is not seen to end or to be safe (1 check)

```wap
total(xs: list<int>): int := { at = 0; s = 0; while at < #xs { at += 1; s += xs#at }; s }
law t: total([10, 5]) == 15 := refl
```

**Gives:** `effects of total` is `(Div Fail)` and the law is refused, "the kernel only assumes total". The early `return` in the check is not the cause: the same loop over a number, with a `return` in the middle, is Pure and Proved (tried). **Expected:** Pure and Proved: `at < #xs` before `at += 1` keeps `xs#at` in range.
**Cause:** the read `xs#at` may fail as long as the loop's own condition is not used as a fact, and a loop that may fail is not measured. Places: `wap/prove/loops.wap`, `wap/core/analyze/effects.wap`.
**Uses:** this is one of the most common loops in samples and lib. **Core lines (estimate):** 10 to 20.

Lines of test/reds.txt:
```
wap/test_theory_effects_wanted.wap: a loop that returns early computes without acting, so a law reads its function's value
```

## FAULT: a sum of nats is said to fail (2 checks)

```wap
s(n: nat): nat := { total = 0; for i in 1 to n { total = total + i }; total }
effects of s      // Fail
```

**Gives:** `Fail`; with a call that may not end in the loop, `(Div Fail)`. **Expected:** Pure here, `Div` in the two checks. `{ m = 3; m + n }` is Pure (tried).
**Cause:** the sum is an int that must be shown to be 0 or more, and the loop's variable, or a call's result, brings no such fact, so a run-time check is left. Place: `wap/prove/loops.wap` and the facts of `wap/core/analyze/conditions.wap`.
**Uses:** any function that adds up into a nat. **Core lines (estimate):** 5 to 15.

Lines of test/reds.txt:
```
wap/test_theory_effects.wap: a computation reading a let's name runs inside the let
wap/test_theory_effects.wap: a loop's round runs the computation in it
```

## FAULT: a number too large for its word is refused only when the program runs (1 check)

```wap
x: i64 = 2^70
```

**Gives:** the program compiles, and its run stops: `1180591620717411303424 does not fit an i64`. The number written out does the same (tried). **Expected:** refused while compiling (wiki/number.md: "A literal that does not fit its declared type is refused"). No wrong value.
**Cause:** the condition of a word on a constant is not computed by the compiler. Place: `wap/core/analyze/conditions.wap`.
**Uses:** `i64` in 4 sample and 15 lib files. **Core lines (estimate):** 1 to 5.

Lines of test/reds.txt:
```
wap/test_subtype_wanted.wap: a literal that does not fit its declared word is refused while compiling (wiki/number.md)
```

## FAULT: a type written as a range cannot be a field's type (1 check)

```wap
type Z5 = 0 ... 4
class Pair5 { a: Z5; b: Z5 }
```

**Gives:** `a field has a type: class Pair5 { a: Z5; b: Z5 }`. With `type Z5 = int where 0 <= it and it <= 4` it works, and `p.a + p.b == p.b + p.a` over it is Proved (tried). **Expected:** the class is declared; wiki/decidability.md uses `Z5` as a type.
**Cause:** `0 ... 4` is a value to `field_type` (`wap/core/analyze/fits.wap`), not a type; a law over it is left out by typing as well.
**Uses:** none in samples or lib. **Core lines (estimate):** 2 to 5: read a range in a type's place as `int where` it holds the number.

Lines of test/reds.txt:
```
test_proof_wanted.wap: class Pair5 { a: Z5; b: Z5 }
```

## FORM: the laws of quotients: `quotient_sound`, equal functions, and laws over lifted functions (8 checks)

```wap
type rational = quotient(fraction, same_value)    // fraction and same_value as above
law joined(a: fraction, b: fraction, h: same_value(a, b)): quotient.of(a) == quotient.of(b)
law same: add_one == one_more := function_extensionality(n => add_commutes(n, 1))
```

**Gives:** `no any takes (fraction, fraction)` for the first, `no == takes (function, function)` for the second; `axioms of function_extensionality` names no definition, `x as rational` says the type names no type, and a law over `lift` says "a statement is computed without acting". Declaring a rational, comparing two and calling a lifted function all work. **Expected:** each Proved, resting on `[quotient_sound]` (wiki/quotient.md).
**The idea:** one axiom, "values the relation joins are equal", from which the equality of functions follows. The kernel has the terms (`wap/kernel/quotients.wap`); the closing note of `wap/types/quotients.wap` lists what waits.
**Uses:** `quotient` stands in 1 sample and 4 lib files, counting comments; candidates are `rational`, `set` and the words of 64 bits. **Core lines (estimate):** 40 to 80, most of it in the library and `prove/`; `as rational` alone is about 3. If the user wants no quotients in proofs, this is the group to park.
The red line `type rational = …` comes only from the `as rational` further down in the same file.

Lines of test/reds.txt:
```
test_quotient_wanted.wap: functions equal for every argument are equal
test_quotient_wanted.wap: a bool relation's quotient is the one its joined proposition makes
test_quotient_wanted.wap: law joined_values(a: fraction, b: fraction, h: same_value(a, b)): (quotient.of(a) as rational) == quotient.of(b) := quot
test_quotient_wanted.wap: law lift_of(a: fraction): quotient.of(a).lift(f => sign(f.top * f.bottom)) == sign(a.top * a.bottom) := refl
test_quotient_wanted.wap: law same: add_one == one_more := function_extensionality(n => add_commutes(n, 1))
test_quotient_wanted.wap: type rational = quotient(fraction, same_value)
wap/test_quotient_refusals_wanted.wap: lift of a made value is the function applied
wap/test_quotient_refusals_wanted.wap: values the relation joins give equal quotient values, resting on quotient_sound
```

## FORM: `set([1, 2, 2])` makes a set (3 checks)

```wap
print set([1, 2, 2]) == set([2, 1])
made: set<int> = quotient.of([2, 1, 2])
```

**Gives:** `set's T is a type, and this is a value`, and for the second `set is a Type, no function, and is given int`. `set(int)` with round brackets works as the type: `made: set(int) = quotient.of([2, 1, 2])` equals `quotient.of([1, 2])` (tried). **Expected:** yes (wiki/quotient.md "Quotients in the library").
**The idea:** a type with letters makes its value when it is called with one, as every other type does, and `name<T>` means `name(T)` for a type declared with letters.
**Uses:** no sample writes `set<` or `set(`; 6 lib files have the word in a similar place. Lists made unique by hand would read better with it. **Core lines (estimate):** 5 to 10.

Lines of test/reds.txt:
```
test_quotient_wanted.wap: a set is a list up to order and repeats
test_quotient_wanted.wap: made_set: set<int> = quotient.of([2, 1, 2])
test_quotient_wanted.wap: quotient.of finds each relation from the type wanted
```

## FORM: a product of positive numbers is positive (1 check)

```wap
law positive_product(x: nat, y: nat): x > 0 and y > 0 implies x * y > 0
law fact_positive(n: nat): fact(n) > 0
```

**Gives:** both Untested at the door; `wap verify` says Tested for the first and `its trial ran out of stack` for the second. **Expected:** both Proved (wiki/law.md "Checking a law" shows exactly this).
**The idea:** the prover knows sums and comparisons, not the sign of a product. One rule, "a product of two parts above 0 is above 0", settles the first law. The second needs it plus induction over `fact`; over `nat` it also needs the group "proofs and recursion over nat".
**Uses:** the wiki's own page on laws. **Core lines (estimate):** 10 to 20 in `prove/`, none in core.

Lines of test/reds.txt:
```
wap/test_theory_connectives_wanted.wap: fact(n) > 0 is Proved with its helper law first, both Proved
```

## DROP: `∀` over a type without a name (7 checks)

```wap
law zero_added: ∀ nat: it + 0 == it
```

**Gives:** `wap does not lower this form`. **Plain wap that does the same, tried:** `law zero_added(n: nat): n + 0 == n` is Proved, and so is the law over the numbers 0 to 4 with `type Z5 = int where 0 <= it and it <= 4` and `law o(z: Z5): z * 1 == z`. A statement run over a few values is `(0..4).all(z => z * 1 == z)`, which gives yes.
**Uses:** `∀` in no sample, lib or wap file. **Wiki lines that would go:** proposition.md 82 and 83 (and 69, if `∀` goes altogether), decidability.md 15 and 16, which would be written with a parameter.
**Note:** a `for n: nat` line above the statement is another form; it works and is not touched. The refusals themselves are clear errors, no wrong values.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law zero_added: ∀ nat: it + 0 == it
test_proof_wanted.wap: law one_neutral: ∀ Z5: it * 1 == it := refl
test_proof_wanted.wap: law swapped_sum: ∀ Pair5: it.a + it.b == it.b + it.a
test_proof_wanted.wap: a statement over a finite type runs
test_proof_wanted.wap: a for over a type without a name binds it
test_proof_wanted.wap: a law over a finite type whose proof is refl is proved by running it
test_proof_wanted.wap: a law over a class of finite fields is proved without a written proof
```

## DROP: a statement over every n written as a function type (1 check)

```wap
print type of ((n: nat) -> n + n == 2 * n)
```

**Gives:** `… is no type`. **Plain wap, tried:** `law d(n: nat): n + n == 2 * n`, Proved.
**Uses:** none. **Wiki lines:** none show it; the red test line alone would go.

Lines of test/reds.txt:
```
test_proposition_wanted.wap: a statement over every n is a proposition
```

## DROP: `chain` with a reason on each line (3 checks)

```wap
theorem swap_steps(a: int, b: int): a + b + 0 == b + a := chain
	a + b + 0 ==
		a + b       by add_zero ==
		b + a       by add_commutes
```

**Gives:** `a by step stands in a chain; state it as a law`, which is confusing, since it does stand in a chain. **Plain wap, tried:** `:= by auto` or `:= by arithmetic` proves the same theorem; longer proofs name a law for each step.
**Uses:** none in samples, lib or wap. The sample proof about √2 writes `statement by reason` on each line, another form. **Wiki lines that would go:** proof.md "By a chain of steps", lines 82 to 88.
**If you would rather keep it:** the message suggests the reader exists and only the layout `by … ==` is misread; then it is a FAULT of a few lines.

Lines of test/reds.txt:
```
test_proof_wanted.wap: law swap_steps(a: int, b: int): a + b + 0 == b + a := chain
test_proof_wanted.wap: a chain of steps proves its statement, each step by its own law
wap/test_proof_refusals_wanted.wap: a theorem proved by a chain of steps is Proved
```

## DROP: `<` together with `where` in one type (2 checks)

```wap
type Port < int where 0 <= it and it < 65536
```

**Gives:** `this gives int where …, the function says it gives Port`. **Plain wap, tried:** `type Port = int where 0 <= it and it < 65536`, then `8080 as Port` prints 8080. What is lost is a text of its own for such a type.
**Uses:** none; the three types written with `<` (`hex`, `binary`, `path`) have no condition. **Wiki lines that would go:** subtype.md, "`<` with a condition makes a new type" and its example, lines 135 to 140.

Lines of test/reds.txt:
```
test_subtype_wanted.wap: type Port < int where 0 <= it and it < 65536
test_subtype_wanted.wap: < with a condition makes a new type of the values that meet it
```

## DROP: words of the old elaborator in the effect tests (6 checks)

```wap
law other: Equal(Eff[1](diverging, nat), f(bool.no), pure[1](diverging, nat, 0))
t := nat ! IO
```

**Gives:** `nothing defines pure`, `nothing defines (Item Eff 1)`, `nothing defines IO`, `no unit takes (Type)`. These programs write the inside of an earlier compiler: `Eff[1]`, `pure[1]`, `never[1]`, `Effects.set`, `opaque`, `Unit.unit`, and a type with effects as a value.
**Plain wap, tried:** a claim beside a result, `g(n: nat): nat ! IO := n`, and `effects of g`. A law over a printing function is refused in plain wap: `law l: say(1) == say(1) := refl` says "a statement is computed without acting".
**Worth a look by itself:** in plain wap, `law same: away(0) == away(0) := refl` over a function that may not end is `Proved, rests on away(int)`, not refused. The value is right and the verdict names what it rests on.
**Uses:** none. **Wiki lines that would go:** none use these words.

Lines of test/reds.txt:
```
wap/test_theory_effects_wanted.wap: the other branch runs no computation: it is the computation of its value alone
wap/test_theory_effects.wap: a law of a function into a computation type named by a definition is never proved
wap/test_theory_effects.wap: a law of a definition that gives nothing is never proved
wap/test_theory_effects.wap: a law of a computation is never proved
wap/test_theory_effects.wap: a type with effects is a type
wap/test_theory_effects.wap: several effects are written with commas
```

## DROP: an effect's word in small letters (1 check)

`g(n: nat): nat := n ! io` gives `! io names no effect: a claim names Pure, State, Allocation, IO, …`, a clear message with the right word in it. The check wants `got it: io is IO`. **Plain wap:** `! IO`, green in the same test file.
**Uses:** none. **Wiki lines:** none; effect.md always writes `! IO`.

Lines of test/reds.txt:
```
wap/test_theory_effects.wap: an effect's word in any case is that effect, with a note
```

## DROP: the word `wrapped` for i64 as a quotient (1 check)

`(quotient.of((a + b) as int) as wrapped) == …` gives `wrapped names no type and no test`. No wiki page and no program names `wrapped`. **Plain wap:** a wrapping sum is `a + b` of two `i64`; `law added_alike(a: i64, b: i64): a + b == b + a` states a law of it, although `wap verify` says Untested for that law today (see the group "a law without a written proof").
**Uses:** none. **Wiki lines that would go:** none needed; quotient.md's sentence that i64 is a quotient can stay as an explanation.

Lines of test/reds.txt:
```
wap/test_quotient_refusals_wanted.wap: wap verify: a word's sum is the exact sum up to multiples of 2^64
```

## DROP: an enum in any sort, `Sort(u)` (1 check)

```wap
enum Two: Sort(u) { one, two }
```

**Gives:** `refused by level parameter: the level u is no level parameter of this declaration`. It is refused, under another rule than the test's `elimination`. **Plain wap, tried:** an enum with `: Prop` or without a sort; reading data out of `enum Two: Prop { one, two }` is refused by the kernel.
**Uses:** none. **Wiki lines:** none.

Lines of test/reds.txt:
```
wap/test_kernel_pitfalls_wanted.wap: a two-case type in any sort gives no data
```

## TEST: right refusals and values, pinned by the wrong words (18 checks)

Behaviour is right in each; every corrected line below was run and is green, except where noted.

| check | wap gives | corrected line |
|---|---|---|
| one definition at two levels: a value, a type; a definition's levels are found (3) | the type, then the verdicts of the two axioms | `elaborated(…)` in place of `said_of(…)`: it leaves settled verdicts out |
| yes is not no | the helper enum `make(first: A, second: B): Couple(A, B)` is refused first | `refused_by(verified("yes_no", "law bad: Equal(bool, yes, no) := Equal.refl(bool, yes)"))`, "refused by value type" |
| not of a bool is a bool; an overload taking the value's own type (2) | `bool.yes` is no name programs write | `yes` in place of `bool.yes` |
| the page's square law | the law has no name, so its statement is shown | expected `square(-x) == square(x), for every x: int: Proved` |
| a bound no hypothesis gives is not Proved | the door proves only; `wap verify` also tries values | `wap_verified([written("unbounded", …)])`, expected `unbounded: FAILED, counterexample a = 1, b = 0` |
| a law whose proof module is left out is Tested | `Even(…)` cannot be run on a value | expected `double_even: Untested` |
| a type holds a sized list of itself | `yes`, wap's word for true | expected `yes` |
| a failed run-time check names the condition | `refused by condition: #it == 1, wanted at …` | `lines_with(…, "#it == 1")`: the wiki names the condition with `it` |
| a word that is no effect | `! Bogus names no effect: …` | `lines_with(…, "Bogus names no effect")`, 1 |
| an effect bound on a value | `a misplaced effect constraint: …`, the wiki's words | `lines_with(…, "misplaced effect constraint")`, 1 |
| a host operation does not unfold in a proof | `a statement is computed without acting, …` | `lines_with(…, "computed without acting")`, 1 |
| a proof is not taken out of an any | `Even(3) names no type and no test`; a law using it is refused too | `lines_with(…, "names no type and no test")`, 1 |
| a term too large to compute gives up | `refused by proof` | expected `refused by proof`; the wiki's proof.md says "refused by gave up" and would change with it |
| a type depends on no reading of the world | the helper enum `Vector` is refused first | the library's own: `v: vector(int, read_number()) = [1]`, which is "refused by effect" (tried by itself, not as a test line) |
| the proved call carries no test | the check is gone from the proved module, but that module is 71 bytes larger for other reasons (23843 and 23914 bytes) | look for the check itself: `grep -c "it > 0, wanted at"` gives 1 for the plain and 0 for the proved module (tried by itself) |

**An alternative for the four refusals without a `refused by …`:** wiki/proof.md says wap names "the rule that stops it". If every refusal of the theory should carry its rule's name, these messages would change instead of the tests.

Lines of test/reds.txt:
```
wap/test_theory.wap: one definition at two levels: a value
wap/test_theory.wap: one definition at two levels: a type
wap/test_theory.wap: a definition's levels are found where it is used
wap/test_theory.wap: yes is not no
wap/test_theory_connectives.wap: not of a bool is a bool
wap/test_theory_connectives.wap: an overload taking the value's own type wins over one reached through a conversion
wap/test_theory_connectives.wap: the page's square law, its x a whole number, is Proved
wap/test_theory_arithmetic.wap: a bound no hypothesis gives is not Proved
wap/test_proof_refusals_wanted.wap: a law whose proof module is left out is Tested
wap/test_subtype_wanted.wap: a type holds a sized list of itself
wap/test_subtype_wanted.wap: a failed run-time check names the condition
wap/test_theory_effects.wap: a word that is no effect is refused
wap/test_theory_effects.wap: an effect bound on a value that is no function is misplaced
wap/test_kernel_pitfalls_wanted.wap: a host operation does not unfold in a proof
wap/test_kernel_pitfalls_wanted.wap: a proof is not taken out of an any
[Linux] wap/test_kernel_pitfalls_wanted.wap: a term too large to compute gives up, and is no proof
wap/test_kernel_pitfalls_wanted.wap: a type depends on no reading of the world
wap/test_subtype_laws.sh: the proved call carries no test
```

