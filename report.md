# Cloud landing run: land-cloud-main-2ab3d337
## Setup warnings
none

- Branch: land-cloud-main-2ab3d337 2ab3d33 — Merge slot-test-own-store - fix: test_job_slot runs in a store of its own… (wap-tests)
- First parent: e66beb1; origin/main: does not exist in this clone (no origin/main ref)
- Areas: whole suite
- Baseline: 326687c cloud results ... on land-cloud-main-1e4595d1 (different tree)
- Run:  wap tests: 3789 ✓, 1015 ✗ in 459 tests, 2516 s
- Baseline: 3614 ✓, 1021 ✗ in 455 tests, 4203 s
- Native wap built: not determined (hello green with the toolchain's wap; no build.log errors seen)
- Compiler packed: yes (wap1-0156e4226ed09c5a, 3.3M)
- Setup: 8 s; run: ~42 min (2516 s)
- Newly passing: 55 (first 20 below)
- NEW lines in files absent from baseline: not separated; included in newly failing

## Newly failing (49)
```
✗ --no-hints shows warnings from weak up
✗ Exists eliminates into Prop only: its witness stays inside proofs
✗ a bool implies itself by the function giving its proof
✗ a difference is bounded from a hypothesis
✗ a filtered list of a subtype is a list of ints where one is wanted
✗ a filtered list of a subtype written as a list of ints is a copy
✗ a for over a type without a name binds it
✗ a getter whose body has effects gets a got-it warning at its definition (wiki/charged.md)
✗ a law over a class of finite fields is proved without a written proof
✗ a law over a finite type whose proof is refl is proved by running it
✗ a law resting on excluded middle is Proved
✗ a list<int> given where a list of a subtype is wanted, with no as, is refused with a fix-it naming as
✗ a parameter of kind type takes a type, as one of Type does
✗ a power of exact numbers stays exact: 2 ^ 100
✗ a run without a collector stops once it has allocated its heap
✗ a statement over a finite type runs
✗ a type named after a universe is that universe
✗ all are puts the item left of an operator
✗ all are tests every item with a word called on it
✗ an alias of unproven leaves a proof open: Unproven
✗ an error in the debug build mode names its file and line
✗ an int added to a list of a subtype is checked and added
✗ an unproven law shows as Unproven, and so does a law resting on it
✗ assume a: p, then assume the opposite, proves p implies not not p
✗ axioms of lists the unproven law a law rests on
✗ class Pair5 { a: Z5; b: Z5 }
✗ excluded middle needs no use
✗ excluded middle written a or not a is an axiom
✗ excluded middle written as Or of a and not a is an axiom
✗ fact(n) > 0 is proved along fact's own recursion with its helper law, left unproven here
✗ is a asks the type only
✗ is of a subtype asks its condition
✗ is puts its left value before an operator
✗ law lift_of(a: fraction): quotient.of(a).lift(f => sign(f.top * f.bottom)) == sign(a.top * a.bottom) := refl
✗ law one_neutral: ∀ Z5: it * 1 == it := refl
✗ law swapped_sum: ∀ Pair5: it.a + it.b == it.b + it.a
✗ law zero_added: ∀ nat: it + 0 == it
✗ or gives a default for a missing value
✗ positives.add(k)
✗ printing is IO
✗ swapped_x, swapped_y = swapped_y, swapped_x
✗ test_proposition_page.wap compiled and ran
✗ test_subtype_wanted.wap compiled and ran
✗ that are keeps the items is says yes for
✗ the page loads
✗ use constructive refuses a proof resting on excluded middle
✗ wap format check lists each line that would change and exits 1
✗ wap format prints the program in canonical spelling
✗ warn prints a warning and the program runs on
```
Note: many are proof/theory/subtype tests; the baseline tree differs, so some may be timing or unrelated.

## Newly passing (20)
```
✗ Even(3) has no proof
✗ a Tree counted through its children's map is not Div
✗ a break in an inner loop leaves only that loop
✗ a function made in a loop keeps that iteration's value
✗ a implies b between propositions is proved by a function from a's proofs to b's
✗ a law stated with implies applies to a goal it implies
✗ a law the values cannot decide is Untested
✗ a letter is filled by the first argument whose length it is
✗ a linked module names no folder to find modules in
✗ a list copied as a list of a subtype checks every item
✗ a list of three is a vector of three
✗ a list of two is no vector of three
✗ a list out of an any whose item its subtype refuses is refused as a list of the subtype
✗ a loop in a loop gives to the rest after both
✗ a module wap build --wasm made shows its laws' verdicts in a program that uses it
✗ a module's proved law shows its verdict alone in a program that uses it
✗ a subtype may give its own text
✗ a type depends only on values computed without acting
✗ a walk's rounds run from the start up
✗ an assume shows as Assumed, and so does a law resting on it
```
