# Cloud run land-cloud-main-0de0172c
## Setup warnings
none

- Branch: land-cloud-main-0de0172c 0de0172 — Merge lambda-purity-at-pull - fix: typing reads a function value's term without asking whether it changes a value in place, the effects of every function typed so far joined anew for each lambda: the 
- First parent: b11724e; origin/main: not present (no such ref)
- Areas: whole suite
- Baseline: 326687c (cloud-baseline) — 
- This run: wap tests: 3788 ✓, 1015 ✗ in 459 tests, 2547 s; failed: test_R_wan
- Native wap built: yes (hello green, 9 ✓); compiler packed: yes (wap1-26f86433d7965a3f, 3.3M)
- Setup: 7 s; run: ~42 min
- Newly failing: 49 (failing lines compared by test name; NEW-by-file lines not separable, results lack file names)
```
✗ --no-hints shows warnings from weak up: got "wap: no option --no-hints; the options, before the command or file:\n  --memory-gb <n>                     The run's memory cap in GB (default 12)\n  --seconds <n>                       The time cap in seconds of a run and of each law a check runs (de
✗ Exists eliminates into Prop only: its witness stays inside proofs: got "", expected "refused by argument type"
✗ a bool implies itself by the function giving its proof: got "bool_self_implies: bool_self_implies.wap line 1:1: refused by value type: this gives function, the function says it gives a -> a: law bool_self_implies(a: bool): a implies a := h => h", expected "bool_self_implies: Proved"
✗ a difference is bounded from a hypothesis: got "refused by argument type", expected ""
✗ a filtered list of a subtype is a list of ints where one is wanted: got [2], expected [2, 3]
✗ a filtered list of a subtype written as a list of ints is a copy: got [2], expected [2, 3]
✗ a for over a type without a name binds it: got line 67:62: axioms of zero_added: zero_added names no definition: check("a for over a type without a name binds it", axioms of zero_added, []), expected it compiles
✗ a law over a class of finite fields is proved without a written proof: got line 74:90: axioms of swapped_sum: swapped_sum names no definition: check("a law over a class of finite fields is proved without a written proof", a …, expected it compiles
✗ a law over a finite type whose proof is refl is proved by running it: got line 70:89: axioms of one_neutral: one_neutral names no definition: check("a law over a finite type whose proof is refl is proved by running it", ax …, expected it compiles
✗ a law resting on excluded middle is Proved: got "refused by argument type: any is a Type, and Or takes a Prop", expected "middle: Axiom\neither: Proved"
✗ a list<int> given where a list of a subtype is wanted, with no as, is refused with a fix-it naming as: got 0, expected 1
✗ a parameter of kind type takes a type, as one of Type does: got "lower_type.wap line 2:7: no f takes (Type); the nearest:\n  f(a: type) as (a) -> a, line 1 of lower_type.wap\ndefine f(a: Type) to take them: print f(int)(3)", expected "3"
✗ a run without a collector stops once it has allocated its heap: got , expected GC heap out of memory
✗ a statement over a finite type runs: got line 71:46: wap does not lower this form: check("a statement over a finite type runs", ∀ Z5: it * 1 == it, yes), expected it compiles
✗ a type named after a universe is that universe: got "universe_alias.wap line 1:13: this gives Type(1), the type name says it gives Type: type kind = Type", expected "3"
✗ all are puts the item left of an operator: got line 17:66: nothing defines this name, neither the program nor the library: check("all are puts the item left of an operator", all [1, 2, 3] are > 1, no), expected it compiles
✗ all are tests every item with a word called on it: got line 16:71: nothing defines this name, neither the program nor the library: check("all are tests every item with a word called on it", all [2, 4] are even,  …, expected it compiles
✗ an alias of unproven leaves a proof open: Unproven: got "trust_alias.wap line 2:22: refused by unknown name: nothing defines this name, neither the program nor the library: theorem t: 1 == 1 := trust", expected "t: Unproven"
✗ an error in the debug build mode names its file and line: got no, expected yes
✗ an int added to a list of a subtype is checked and added: got [1, 2], expected [1, 2, 3]
✗ an unproven law shows as Unproven, and so does a law resting on it: got "assumed.wap line 5:70: step cannot tell which n it means: write the type wanted, or an argument that has it: law uses_hard(n: nat): Even(nat.successor(nat.successor(n))) := Even.step(hard(n …\nthe unknown item type α420 
✗ assume a: p, then assume the opposite, proves p implies not not p: got "doubly_negated: -> writes a function type; a function value is written with =>: `(a, b) => a + b`: p -> not not p", expected "doubly_negated: Proved"
✗ axioms of lists the unproven law a law rests on: got "[]\n[hard]\nhard: Unproven\ndouble_even: axioms_of.wap line 4:95: step cannot tell which n it means: write the type wanted, or an argument that has it: law double_even(n: nat): Even(double(n)) := match n { zero => Even.zero; success …", exp
✗ class Pair5 { a: Z5; b: Z5 }: got line 72:1: a field has a type: class Pair5 { a: Z5; b: Z5 }, expected it compiles
✗ excluded middle needs no use: got "classical_default.wap line 2:27: (Call not A) is no type: law either(A: Prop): A or not A := excluded_middle(A)", expected "either: Proved, rests on excluded_middle"
✗ excluded middle written a or not a is an axiom: got "middle_or.wap line 1:29: (Call not a) is no type: axiom middle(a: Prop): a or not a", expected "middle: Axiom"
✗ excluded middle written as Or of a and not a is an axiom: got "refused by argument type: any is a Type, and Or takes a Prop", expected "middle: Axiom"
✗ fact(n) > 0 is proved along fact's own recursion with its helper law, left unproven here: got "positive_product: Unproven\nfact_positive: Untested, the kernel only assumes fact ((Div Fail))", expected "positive_product: Unproven\nfact_positive: Unproven"
✗ is a asks the type only: got line 29:36: (Call a number) is no type: check("is a asks the type only", 3 is a number, yes), expected it compiles
✗ is of a subtype asks its condition: got line 28:50: is: positive names no type and no test: define a type positive, or positive(x): bool: check("is of a subtype asks its condition", 7 is positive, yes), expected it compiles
✗ is puts its left value before an operator: got line 27:54: nothing defines this name, neither the program nor the library: check("is puts its left value before an operator", 3 is > 5, no), expected it compiles
✗ law zero_added: ∀ nat: it + 0 == it: got line 66:1: wap does not lower this form: law zero_added: ∀ nat: it + 0 == it, expected it compiles
✗ or gives a default for a missing value: got ø, expected 3
✗ printing is IO: got "refused by argument type: ·case is a byte_at(t, at + i) != byte_at(part, i) == bool.no, and + takes a int", expected "IO"
✗ swapped_x, swapped_y = swapped_y, swapped_x: got line 11:1: a row with an = inside reads as a list holding one assignment, not as names taking values apart: write one assignment a line: swapped_x, swapped_y = swapped_y, swapped_x, expected it compiles
✗ that are keeps the items is says yes for: got line 18:64: nothing defines this name, neither the program nor the library: check("that are keeps the items is says yes for", [1, 2, 3, 4] that are even, [2 …, expected it compiles
✗ the page loads: got 0, expected 1
✗ use constructive refuses a proof resting on excluded middle: got "constructive.wap line 3:27: (Call not A) is no type: law either(A: Prop): A or not A := excluded_middle(A)", expected "either: refused by constructive logic: it rests on excluded_middle, a classical axiom, which `use constructive`
✗ wap format check lists each line that would change and exits 1: got hint: unformatted.wap line 2:3: a comes from markup: write use markup
✗ wap format prints the program in canonical spelling: got hint: unformatted.wap line 2:3: a comes from markup: write use markup
✗ warn prints a warning and the program runs on: got "careful.wap line 1:1: nothing defines warn, neither as a function nor as a field of text: warn \"careful\"; 1", expected "warning: careful\n1"
```
- Newly passing: 55; first 20:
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
