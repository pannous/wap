# Wrong tests of wap, corrected

Branch `wip-corrected-tests`, 21 commits on origin/main, one per test file and one for the lines that pass already. Only files under test/ change.

The groups hold 85 lines of test/reds.txt. 53 of them are corrected or green and left the list, with one more that turned green on the way. 32 stay and stand under ASK.

## FIXED

The program given to wap is unchanged except for its names and `use` lines. Four points to look at when reading:

- In some checks the helper around the program changed with the expected text: `wap_verified` or `checked` (the whole `wap verify`) for the door that only proves, and `lines_with(…, "<words>")` where wap refuses in plain words without a rule's name.
- `3 + bool.yes` and `2 * bool.yes` became `3 + ø` and `2 * ø`: `yes` would be taken as 1, so another value was needed that + and * do not take.
- test_theory_elaborate: the shared enum `Truth` has the cases `off` and `on` now, so other checks of the file show new names too. "sort computes with them" turned green by that.
- Two checks have a new name with their new text: "is Untested" for "is Tested", "two written numbers" for "nat". `test_subtype_laws.sh` has a small function that counts the condition.

### Can the corrected checks fail?

Each corrected refusal was tried against a program that should pass, and gave none of the expected words:

| check | the program that passes |
|---|---|
| a match's patterns are cases; each field once; one arm for the cases left out | the same match without the wrong arm or field: accepted |
| a host's operation proves nothing | `made(n: nat): Equal(nat, 1, 1) := Equal.refl(nat, 1)` as the proof of `1 == 1`: accepted |
| a value of no part of an optional | `y: nat? := 3`: accepted |
| no declaration of the operator fits | `type of 3 + 4`: int |
| sort computes | the list in the wrong order: refused by value type |
| a part of a value | `s = n` for `s#1 = n`: accepted |
| two vectors of different lengths | two of length 3: 32 |
| a list is no int or text | `"a"`: a |
| a call two functions fit equally | a third argument: 1000001 |
| a failed run-time check names the condition | `"a" as char`: a |
| the page's square law | `square(-x) == square(x) + 1`: not Proved |
| laws of functions that grow their list | a function that leaves the list alone: Proved, not Tested |
| a position from a stale count | without `xs.pop()`: no condition is left to the run |
| wap check writes the program without the checks | `h(n)` for `h(n + 1)`: the module prints Fail |
| the proved call carries no test | the plain module of the same check: 1 |

The two effect refusals (`! Bogus`, `answer := 42 ! IO`) have their passing programs in the same file: `g(n: nat): nat ! IO := n` is accepted. `a <= b` has none here: the check wants FAILED with its counterexample, which a true law cannot give.

### Runs

- After the changes: the 20 changed files, the four that pass already and test_kernel_pitfalls_wanted, 25 files, 468 checks pass, 153 fail, every one of them known in test/reds.txt, none new.
- Main then moved with a change to `*` on texts. The 11 files it or the refusals of `*` could touch were run again on it: no new red. The other files were not run again on that commit.
- The last rebase brought no change to wap/ or lib/, and nothing was run after it.
- The full suite was not run.

## Old and new lines

`-` is the old line, `+` the new one.

### test/test_dsl_wanted.wap

```diff
+use shaders
```

### test/test_node_wanted.wap

```diff
-check("a quoted pair's parts: key, value, operator and name", [pair.key, pair.value, pair.op, pair.name], data [x 3 ":" "x"])
+check("a quoted pair's parts: key, value, operator and name", "${[pair.key, pair.value, pair.op, pair.name]}", "[x, 3, \":\", \"x\"]")
```

### test/test_truthiness_wanted.wap

```diff
-# a typed optional given ø is refused as "no place to assign" (`x: int? = ø`)
-absent: int? = ø
-check("or gives a default for a missing value", absent or 3, 3)
+missing: int? = ø
+check("or gives a default for a missing value", missing or 3, 3)
```

### test/test_type_wanted.wap

```diff
-check("type reports a list's inferred element type", text(type([1/2, 3/4])), "list of exact")
+check("type reports a list's inferred element type", text(type([1/2, 3/4])), "list<float>")
-enum Expression { number(n: int), block(body: list<Statement>) }
-enum Statement { show(e: Expression), assign(name: text, e: Expression) }
-check("two enums name each other", block([show(number(1))]) is Expression, yes)
+enum Expression { literal(n: int), block(body: list<Statement>) }
+enum Statement { shown(e: Expression), assign(name: text, e: Expression) }
+check("two enums name each other", block([shown(literal(1))]) is Expression, yes)
```

### test/wap/test_check_wanted.wap

```diff
-check("wap check app.wap out.wasm writes the program without the checks the provers proved", said([script.wap, "check", written("check_module", "h(m: int where it > 1): int := m\ng(n: int where it > 0): int := h(n + 1)\nprint(effects of g)"), "check_module.wasm"]) + said([script.wap, "check_module.wasm"]), "Pure")
+check("wap check app.wap out.wasm writes the program without the checks the provers proved", (said([script.wap, "check", written("check_module", "h(m: int where it > 1): int := m\ng(n: int where it > 0): int := h(n + 1)\nprint(effects of g)"), "check_module.wasm"]) + said([script.wap, "check_module.wasm"])).ends_with("Pure"), yes)
```

### test/wap/test_overloading_wanted.wap

```diff
-check("a call two functions fit equally is refused as ambiguous, naming both", lines_with(ran("ambiguous", TWO_SUMMED + "print summed(1000000, 0)"), "is ambiguous"), 1)
+ambiguous = ran("ambiguous", TWO_SUMMED + "print summed(1000000, 0)")
+check("a call two functions fit equally is refused as ambiguous, naming both", ["this reads as a call of each of", "summed(a: int, b: int = 10, c: int = 100)", "summed(n: int, total: int)"].map(part => lines_with(ambiguous, part)), [1, 1, 1])
```

### test/wap/test_proof_refusals_wanted.wap

```diff
-check("a law whose proof module is left out is Tested", verified("apart_left_out", stated), "double_even: Tested")
+check("a law whose proof module is left out is Untested", verified("apart_left_out", stated), "double_even: Untested")
```

### test/wap/test_subtype_laws.sh

```diff
-check "the proved call carries no test" "$([ "$(wc -c <"$stage/proved/app.mod.wasm")" -lt "$(wc -c <"$stage/plain/app.mod.wasm")" ] && echo smaller)" "smaller"
+# the condition a module's call tests as it runs, named in it once
+tests_carried() { grep -ao "it > 0, wanted at" "$stage/$1/app.mod.wasm" | wc -l | tr -d " "; }
+check "the proved call carries no test" "$(tests_carried plain) $(tests_carried proved)" "1 0"
```

### test/wap/test_subtype_wanted.wap

```diff
-check("a failed run-time check names the condition", lines_with(ran("as_char", "line = \"ab\"\nf = line as char\nprint f"), "#\"ab\" == 1"), 1)
+check("a failed run-time check names the condition", lines_with(ran("as_char", "line = \"ab\"\nf = line as char\nprint f"), "refused by condition: #it == 1"), 1)
-check("a type holds a sized list of itself", ran("sized_tree", "enum Tree2 { leaf, node(children: vector(Tree2, 2)) }\nprint \"\${node([leaf, leaf]) is Tree2}\""), "true")
+check("a type holds a sized list of itself", ran("sized_tree", "enum Tree2 { leaf, node(children: vector(Tree2, 2)) }\nprint \"\${node([leaf, leaf]) is Tree2}\""), "yes")
```

### test/wap/test_theory.wap

```diff
-check("one definition at two levels: a value", said_of("identity_value", identity + "type of identity[1](num, three)"), "num")
-check("one definition at two levels: a type", said_of("identity_type", identity + "type of identity[2](Type, num)"), "Type")
-check("a definition's levels are found where it is used", said_of("identity_bare", identity + "type of identity(num, three)"), "num")
+check("one definition at two levels: a value", said_of("identity_value", identity + "type of identity[1](num, three)"), "num\nnum: Axiom\nthree: Axiom")
+check("one definition at two levels: a type", said_of("identity_type", identity + "type of identity[2](Type, num)"), "Type\nnum: Axiom\nthree: Axiom")
+check("a definition's levels are found where it is used", said_of("identity_bare", identity + "type of identity(num, three)"), "num\nnum: Axiom\nthree: Axiom")
```

### test/wap/test_theory_arithmetic.wap

```diff
-check("a bound no hypothesis gives is not Proved", verified("unbounded", "law unbounded(a: nat, b: nat): a <= b"), "unbounded: FAILED, counterexample a = nat.successor(nat.zero), b = nat.zero")
+check("a bound no hypothesis gives is not Proved", wap_verified([written("unbounded", "law unbounded(a: nat, b: nat): a <= b")]), "unbounded: FAILED, counterexample a = 1, b = 0")
```

### test/wap/test_theory_connectives.wap

```diff
-check("not of a bool is a bool", elaborated("not_bool", "type of not bool.yes"), "bool")
+check("not of a bool is a bool", elaborated("not_bool", "type of not yes"), "bool")
-check("an overload taking the value's own type wins over one reached through a conversion", elaborated("direct_fit", "f(b: bool): bool := b\nf(p: Prop): nat := 0\ntype of f(bool.yes)"), "bool")
+check("an overload taking the value's own type wins over one reached through a conversion", elaborated("direct_fit", "f(b: bool): bool := b\nf(p: Prop): nat := 0\ntype of f(yes)"), "bool")
-check("the page's square law, its x a whole number, is Proved", verified("square_page", "square(x) := x*x\nlaw square(-x) == square(x)"), "square: Proved")
+check("the page's square law, its x a whole number, is Proved", verified("square_page", "square(x) := x*x\nlaw square(-x) == square(x)"), "square(-x) == square(x), for every x: int: Proved")
```

### test/wap/test_theory_effects.wap

```diff
-check("a word that is no effect is refused", refused_by(elaborated("effects_unknown", "g(n: nat): nat := n ! Bogus")), "refused by effect")
-check("an effect bound on a value that is no function is misplaced", refused_by(elaborated("effects_misplaced", "answer := 42 ! IO")), "refused by effect")
+check("a word that is no effect is refused", lines_with(elaborated("effects_unknown", "g(n: nat): nat := n ! Bogus"), "! Bogus names no effect"), 1)
+check("an effect bound on a value that is no function is misplaced", lines_with(elaborated("effects_misplaced", "answer := 42 ! IO"), "misplaced effect constraint"), 1)
```

### test/wap/test_theory_elaborate.wap

```diff
-check("an enum's parameter is found from its cases", elaborated("list_item", NAT + LIST + "type of Stack.item(nat.zero, Stack.empty)"), "Stack(nat)")
+check("an enum's parameter is found from its cases", elaborated("list_item", NAT + LIST + "type of Stack.item(nat.zero, Stack.empty)"), "Stack<nat>")
-check("`other` stands for the cases left out", elaborated("match_other", NAT + "enum True: Prop { yes }\nenum False: Prop { }\nis_zero(n: nat): Prop := match n { zero => True; other => False }\ntype of is_zero(nat.zero)"), "Prop")
+check("`other` stands for the cases left out", elaborated("match_other", NAT + "enum True: Prop { intro }\nenum False: Prop { }\nis_zero(n: nat): Prop := match n { zero => True; other => False }\ntype of is_zero(nat.zero)"), "Prop")
-check("a match's patterns are cases", refused_by(elaborated("match_stray", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; one => nat.zero; successor(k) => k }")), "refused by pattern")
-check("a pattern names each field once", refused_by(elaborated("match_fields", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; successor(k, j) => k }")), "refused by pattern")
+check("a match's patterns are cases", lines_with(elaborated("match_stray", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; one => nat.zero; successor(k) => k }"), "one takes every value, so the arms after it never run"), 1)
+check("a pattern names each field once", lines_with(elaborated("match_fields", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; successor(k, j) => k }"), "successor names each of its fields: n"), 1)
-check("a match has one arm for the cases left out", refused_by(elaborated("match_other_twice", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; other => nat.zero; _ => nat.zero }")), "refused by pattern")
+check("a match has one arm for the cases left out", lines_with(elaborated("match_other_twice", NAT + "predecessor(n: nat): nat := match n { zero => nat.zero; other => nat.zero; _ => nat.zero }"), "other takes every value, so the arms after it never run"), 1)
-BOOL := "enum Truth { no, yes }\n"
+BOOL := "enum Truth { off, on }\n"
-COLOR := "enum color { red, green }\nless(a: color, b: color): Truth := match a { red => match b { red => Truth.no; green => Truth.yes }; green => Truth.no }\n"
-SORT := "insert(x: T, l: Stack<T>): Stack<T> := match l { empty => Stack.item(x, Stack.empty); item(first, rest) => match less(x, first) { yes => Stack.item(x, Stack.item(first, rest)); no => Stack.item(first, insert(x, rest)) } }\nsort(l: Stack<T>): Stack<T> := match l { empty => Stack.empty; item(first, rest) => insert(first, sort(rest)) }\n"
+COLOR := "enum color { red, green }\nless(a: color, b: color): Truth := match a { red => match b { red => Truth.off; green => Truth.on }; green => Truth.off }\n"
+SORT := "insert(x: T, l: Stack<T>): Stack<T> := match l { empty => Stack.item(x, Stack.empty); item(first, rest) => match less(x, first) { on => Stack.item(x, Stack.item(first, rest)); off => Stack.item(first, insert(x, rest)) } }\nsort(l: Stack<T>): Stack<T> := match l { empty => Stack.empty; item(first, rest) => insert(first, sort(rest)) }\n"
-check("a trait's operation at a letter's type is the definition's to be given", elaborated("sort_type", SORTING + "type of sort(${COLORS})"), "Stack(color)")
+check("a trait's operation at a letter's type is the definition's to be given", elaborated("sort_type", SORTING + "type of sort(${COLORS})"), "Stack<color>")
-check("a choice by a bool computes", elaborated("if_bool", CHOOSING + "flip(b: Truth): Truth := if b then Truth.no else Truth.yes\nr: Equal(flip(Truth.yes), Truth.no) := Equal.refl"), "")
-check("a choice by a proposition matches its decision", elaborated("if_decided", CHOOSING + "pick(n: nat): Truth := if True then Truth.yes else Truth.no\nr: Equal(pick(nat.zero), Truth.yes) := Equal.refl"), "")
-check("a decision is built from the decisions of its parts", elaborated("if_built", CHOOSING + "axiom not_decided: (p: Prop) -> (d: Decidable(p)) -> Decidable(Not(p))\npick(n: nat): Truth := if Not(True) then Truth.yes else Truth.no\ntype of pick(nat.zero)"), "Truth")
-check("a choice by a proposition nothing decides is refused", refused_by(elaborated("if_undecidable", CHOOSING + "pick(n: nat): Truth := if False then Truth.yes else Truth.no")), "refused by undecidable condition")
+check("a choice by a bool computes", elaborated("if_bool", CHOOSING + "flip(b: Truth): Truth := if b then Truth.off else Truth.on\nr: Equal(flip(Truth.on), Truth.off) := Equal.refl"), "")
+check("a choice by a proposition matches its decision", elaborated("if_decided", CHOOSING + "pick(n: nat): Truth := if True then Truth.on else Truth.off\nr: Equal(pick(nat.zero), Truth.on) := Equal.refl"), "")
+check("a decision is built from the decisions of its parts", elaborated("if_built", CHOOSING + "axiom not_decided: (p: Prop) -> (d: Decidable(p)) -> Decidable(Not(p))\npick(n: nat): Truth := if Not(True) then Truth.on else Truth.off\ntype of pick(nat.zero)"), "Truth")
+check("a choice by a proposition nothing decides is refused", refused_by(elaborated("if_undecidable", CHOOSING + "pick(n: nat): Truth := if False then Truth.on else Truth.off")), "refused by undecidable condition")
-check("a proposition two declarations decide is refused naming both", refusals(elaborated("if_two_decisions", CHOOSING + "again_decided: Decidable(True) := Decidable.is_true(True.intro)\npick(n: nat): Truth := if True then Truth.yes else Truth.no")), ["refused by overload: True is decided by true_decided and again_decided: keep one"])
+check("a proposition two declarations decide is refused naming both", refusals(elaborated("if_two_decisions", CHOOSING + "again_decided: Decidable(True) := Decidable.is_true(True.intro)\npick(n: nat): Truth := if True then Truth.on else Truth.off")), ["refused by overload: True is decided by true_decided and again_decided: keep one"])
-check("a value of no part of an optional is refused", refused_by(elaborated("optional_none", "y: nat? := bool.yes")), "refused by value type")
+check("a value of no part of an optional is refused", refused_by(elaborated("optional_none", "y: nat? := yes")), "refused by value type")
-check("a call no declaration of its operator fits is refused", refused_by(elaborated("operator_no_fit", "type of 3 + bool.yes")), "refused by no fitting overload")
-check("a call no declaration fits names why each does not, a refusal inside an argument included", elaborated("operator_nested_no_fit", "type of 1 + (2 * bool.yes)").contains("* is none of"), yes)
+check("a call no declaration of its operator fits is refused", refused_by(elaborated("operator_no_fit", "type of 3 + ø")), "refused by argument type")
+check("a call no declaration fits names why each does not, a refusal inside an argument included", elaborated("operator_nested_no_fit", "type of 1 + (2 * ø)").contains("no * takes (int, ø); the nearest:"), yes)
-check("a host's operation giving a type that may be a proposition proves nothing", refused_by(elaborated("hosted_letter", "cheat(n: nat): T := prim anything(n)\nlaw wrong: 1 == 2 := cheat(1)")), "refused by hosted proposition")
+check("a host's operation giving a type that may be a proposition proves nothing", refused_by(elaborated("hosted_letter", "cheat(n: nat): T := prim anything(n)\nlaw wrong: 1 == 2 := cheat(1)")), "refused by proof")
-check("a refusal shows a list type as a program writes it, Stack<nat>", elaborated("list_type_shown", NAT + LIST + "wrong: nat := Stack.item(nat.zero, Stack.empty)").contains("is a Stack<nat>"), yes)
+check("a refusal shows a list type as a program writes it, Stack<nat>", elaborated("list_type_shown", NAT + LIST + "wrong: nat := Stack.item(nat.zero, Stack.empty)").contains("this gives Stack<nat>"), yes)
```

### test/wap/test_theory_overloads.wap

```diff
-check("an operator declared for two types is chosen by the values given: nat", elaborated("overload_nat", "type of 2 + 3"), "nat")
+check("an operator declared for two types is chosen by the values given: two written numbers", elaborated("overload_nat", "type of 2 + 3"), "int")
```

### test/wap/test_theory_statements.wap

```diff
-check("a part of a value is never given a value as if it were a name", refused_by(elaborated("statements_part", "f(n: nat): nat := {\n s = n\n s#1 = n\n s\n}")), "refused by statement")
+check("a part of a value is never given a value as if it were a name", refused_by(elaborated("statements_part", "f(n: nat): nat := {\n s = n\n s#1 = n\n s\n}")), "refused by argument type")
```

### test/wap/test_theory_subtypes.wap

```diff
-check("a position from a count taken before the list shrank is still checked when the program runs", lines_with(elaborated("stale_count", POSITIONED + "last_before(xs: list<nat>): nat := { n = #xs; xs.pop(); at(xs, n) }"), "is checked when the program runs"), 1)
+check("a position from a count taken before the list shrank is still checked when the program runs", lines_with(checked("stale_count", POSITIONED + "last_before(xs: list<nat>): nat := { n = #xs; xs.pop(); at(xs, n) }"), "1 <= it and it <= #xs is checked when the program runs: ") > 0, yes)
```

### test/wap/test_theory_untyped.wap

```diff
-check("an untyped function's type is found from its call", elaborated("square_call", "square(x) := x*x\ntype of square(3)"), "nat")
-check("an untyped function called with two kinds is one version per kind", elaborated("twice_kinds", "twice(x) := x + x\ntype of twice(2)\ntype of twice(\"a\")"), "nat\ntext")
+check("an untyped function's type is found from its call", elaborated("square_call", "square(x) := x*x\ntype of square(3)"), "int")
+check("an untyped function called with two kinds is one version per kind", elaborated("twice_kinds", "twice(x) := x + x\ntype of twice(2)\ntype of twice(\"a\")"), "int\ntext")
```

### test/wap/test_theory_verify.wap

```diff
-check("a refused function is said once a run", lines_with(resting_twice, "refused f ("), 1)
-check("each law resting on a refused function names it", lines_with(resting_twice, "refused, it rests on f"), 2)
+check("a refused function is said once a run", lines_with(resting_twice, "this gives text, the function says it gives int"), 1)
+check("each law resting on a refused function names it", lines_with(resting_twice, "this calls f ("), 2)
-check("a law of a function whose callee grows its list is run, never proved from the list as it was given", lines_with(verified("callee_grows", "grown(xs: list<int>): int := { xs.add(1); #xs }\ng(xs: list<int>): int := { k = grown(xs); #xs }\nlaw g_count(xs: list<int>): g(xs) == #xs"), "g_count: FAILED"), 1)
-check("a law of a function calling a function value it is given is run, never proved from the list as it was given", lines_with(verified("value_grows", "grows(xs: list<int>): int := { xs.add(1); #xs }\nf(xs: list<int>, g: (list<int>) -> int): int := { k = g(xs); #xs }\nlaw f_count(xs: list<int>): f(xs, grows) == #xs"), "f_count: FAILED"), 1)
+check("a law of a function whose callee grows its list is run, never proved from the list as it was given", lines_with(wap_verified([written("callee_grows", "grown(xs: list<int>): int := { xs.add(1); #xs }\ng(xs: list<int>): int := { k = grown(xs); #xs }\nlaw g_count(xs: list<int>): g(xs) == #xs")]), "g_count: Tested"), 1)
+check("a law of a function calling a function value it is given is run, never proved from the list as it was given", lines_with(wap_verified([written("value_grows", "grows(xs: list<int>): int := { xs.add(1); #xs }\nf(xs: list<int>, g: (list<int>) -> int): int := { k = g(xs); #xs }\nlaw f_count(xs: list<int>): f(xs, grows) == #xs")]), "f_count: Tested"), 1)
```

### test/wap/test_type_wanted.wap

```diff
-check("two vectors of different lengths", refused_by(ran("dot_lengths", "dot(a: vector(number, n), b: vector(number, n)): number := sum(a .* b)\ndot([1, 2, 3], [4, 5])")), "refused by argument type")
+check("two vectors of different lengths", refused_by(ran("dot_lengths", "dot(a: vector(number, n), b: vector(number, n)): number := sum(a .* b)\ndot([1, 2, 3], [4, 5])")), "refused by condition")
-check("a list is no int or text", refused_by(ran("union_refuses", "p: int | text = [1]")), "refused by value type")
+check("a list is no int or text", lines_with(ran("union_refuses", "p: int | text = [1]"), "this gives list<int>, the name holds int or text"), 1)
```

## Lines that left test/reds.txt

```
test_dsl_wanted.wap: a raw block keeps its foreign text verbatim
test_dsl_wanted.wap: glow = shader {
test_node_wanted.wap: a quoted pair's parts: key, value, operator and name
test_truthiness_wanted.wap: absent: int? = ø
wap/test_check_wanted.wap: wap check app.wap out.wasm writes the program without the checks the provers proved
wap/test_theory.wap: a definition's levels are found where it is used
wap/test_theory.wap: one definition at two levels: a type
wap/test_theory.wap: one definition at two levels: a value
wap/test_theory_arithmetic.wap: a bound no hypothesis gives is not Proved
wap/test_theory_connectives.wap: an overload taking the value's own type wins over one reached through a conversion
wap/test_theory_connectives.wap: not of a bool is a bool
wap/test_theory_connectives.wap: the page's square law, its x a whole number, is Proved
wap/test_theory_effects.wap: a word that is no effect is refused
wap/test_theory_effects.wap: an effect bound on a value that is no function is misplaced
wap/test_theory_overloads.wap: an operator declared for two types is chosen by the values given: nat
wap/test_theory_statements.wap: a part of a value is never given a value as if it were a name
wap/test_theory_untyped.wap: an untyped function called with two kinds is one version per kind
wap/test_theory_untyped.wap: an untyped function's type is found from its call
test_template.wap: test_template.wap compiled and ran
wap/test_overloading_wanted.wap: a call two functions fit equally is refused as ambiguous, naming both
wap/test_proof_refusals_wanted.wap: a law whose proof module is left out is Tested
test_for_wanted.wap: a loop variable named like a type takes every item
test_for_wanted.wap: for friend in [foe("Ann"), friend("Bob")]: everyone += 1
[Linux] wap/test_c.wap: test_c.wap ran to its end
wap/test_subtype_laws.sh: the proved call carries no test
wap/test_theory_verify.wap: a refused function is said once a run
wap/test_theory_verify.wap: each law resting on a refused function names it
wap/test_theory_verify.wap: a law of a function calling a function value it is given is run, never proved from the list as it was given
wap/test_theory_verify.wap: a law of a function whose callee grows its list is run, never proved from the list as it was given
wap/test_theory_elaborate.wap: `other` stands for the cases left out
wap/test_theory_elaborate.wap: a call no declaration fits names why each does not, a refusal inside an argument included
wap/test_theory_elaborate.wap: a call no declaration of its operator fits is refused
wap/test_theory_elaborate.wap: a host's operation giving a type that may be a proposition proves nothing
wap/test_theory_elaborate.wap: a match has one arm for the cases left out
wap/test_theory_elaborate.wap: a match's patterns are cases
wap/test_theory_elaborate.wap: a pattern names each field once
wap/test_theory_elaborate.wap: a refusal shows a list type as a program writes it, Stack<nat>
wap/test_theory_elaborate.wap: a trait's operation at a letter's type is the definition's to be given
wap/test_theory_elaborate.wap: a type's own definitions are its instance, and sort computes with them
wap/test_theory_elaborate.wap: a value of no part of an optional is refused
wap/test_theory_elaborate.wap: an enum's parameter is found from its cases
wap/test_theory_elaborate.wap: an operation two traits have is the declaration of its name that fits
wap/test_theory_subtypes.wap: a position from a count taken before the list shrank is still checked when the program runs
test_try_wanted.wap: guarded_sign(n: int): int := {
test_type_wanted.wap: a parameter named like a type is of that type
test_type_wanted.wap: enum Expression { number(n: int), block(body: list<Statement>) }
test_type_wanted.wap: enum Statement { show(e: Expression), assign(name: text, e: Expression) }
test_type_wanted.wap: fibonacci number := if number < 2 then number else fibonacci(number - 1) + fibonacci(number - 2)
test_type_wanted.wap: two enums name each other
test_type_wanted.wap: type reports a list's inferred element type
wap/test_subtype_wanted.wap: a failed run-time check names the condition
wap/test_subtype_wanted.wap: a type holds a sized list of itself
wap/test_type_wanted.wap: a list is no int or text
wap/test_type_wanted.wap: two vectors of different lengths
```

## ASK

32 checks are left as they are and stay in test/reds.txt. The grant covers the expected text, the test's own names and `use` lines; each of these needs more, or the wiki says something else.

### The wiki says what the check says, wap does not (9 checks)

| check | the wiki | wap | question |
|---|---|---|---|
| test_pipe_wanted: `2\|square\|root` | pipe.md:5 shows it | `root` finds where a function is zero; `sqrt` works | Change pipe.md and the check to `sqrt`? I recommend yes. |
| wap/test_words_wanted: `-7 as i64 % 3 == 2` | number.md:149 shows exactly this line (the sorted file says the wiki has none) | `as` takes `i64 % 3` as the type and refuses | A fault of the operator table, or parentheses in wiki and check? `(-7 as i64) % 3 == 2` gives yes. |
| wap/test_trait_wanted: `smallest(xs: Comparable list)` | trait.md:119 shows exactly this | the item has no `.name` | A fault, or the letter form in wiki and check? `smallest(xs: list<T>): T where T is Comparable` gives Bo. |
| wap/test_theory_verify_wanted: `law widened(a∈ℕ, b∈ℕ): a < b ⇒ a < b + 1` | Normalization.md:95 shows exactly this | `∈ℕ` in a head is not read as a type | Drop the spelling in the wiki, or build it? |
| wap/test_theory_logic: `type of not(True)` is `Prop` | universe.md:7: `type of (1 == 1)` is Prop; polymorphism.md:25 has `not(p: Prop)` | bool | Which one holds? |
| wap/test_kernel_pitfalls_wanted: a term too large to compute, "refused by gave up" | proof.md:197 says "refused by gave up" | "refused by proof: this proof gives the kernel no term to check" | Change the page, or name the rule? |
| wap/test_theory_induction: `fact(n) > 0` alone is Tested | law.md:58 says it stays Tested | Untested, also from the whole `wap verify` | proof.md:118 foresees Untested for a trial that runs out of stack. Change law.md:58? |
| test_errors_wanted: effects of `divided` and `guarded` | Error.md:133-138 wants Fail and Allocation, on functions without types | refused without types; with `x: int` Fail and Pure | Change the page to `divided(x: int)` and Pure? The check then needs the types too. |
| test_fast_ints_wanted: `square_word(3037000500)` is "violated" | Footguns.md:360 shows a call that raises "law … violated"; law.md:13 and :43 say a plain run runs no law | -9223372036709301616 | The two pages disagree. I recommend law.md, and the wrapped number in the check. |

### The program itself would have to change (18 checks)

The lines marked "tried" were run and give the answer shown.

| check | what is in the way | proposed line |
|---|---|---|
| test_broadcasting_wanted: an operator … broadcasts | broadcasting.md:47: operators do not broadcast, so the check asks for the opposite | `[1, 2, 3] ./ 2`, tried: [0.5, 1, 1.5] |
| wap/test_theory: yes is not no | the shared `STRUCTURES` is refused first, at the case of `Couple` | without it, `law bad: Equal(bool, yes, no) := Equal.refl(bool, yes)`, tried: refused by value type; with `yes, yes` it is Proved |
| wap/test_theory_logic: a wrong value is refused | `Equal[1]` and `negated` are unknown | `law wrong: Equal(bool, not no, no) := Equal.refl(bool, no)`, tried: refused by value type |
| wap/test_theory_verify: laws `by` names that rewrite without end | over nat with `Equal(nat, …)` it is refused by proof, not by endless rewriting | with `int` and `==`, tried: refused by endless rewriting |
| wap/test_theory_verify: … is Tested | the program's own `nat` gives no values to try | `law hard(n: nat): n * n * n >= n`, tried: Tested. test_proof_refusals_wanted already has such a check: drop this one? |
| wap/test_theory_verify: a broken law shows its counterexample | the same | `n + n == n`, tried: counterexample n = 1. Also there already: drop this one? |
| wap/test_theory_verify: rewriting both sides with earlier laws | the proof uses `equal_congruent`, which programs no longer have | `law one_left(n: int): 1 * n == n` and `law both(m: int, n: int): m + (0 + 1 * n) == m + n`, tried: both Proved |
| wap/test_theory_verify: a law the provers proved proves the laws after it | `:= add_zero_right(m + 0)` calls a law without a written proof; reds-proof-1 sorts that as a FAULT | `:= by add_zero_right`, tried: both Proved. First decide whether it is a fault. |
| wap/test_theory_elaborate: a choice by a bool computes | the shared `LOGIC` is refused first, at the cases of `Decidable` | without it, `flip(b: bool): bool := if b then no else yes` and `Equal(flip(yes), no)`, tried: accepted; with `yes` for `no` refused |
| wap/test_theory_elaborate: a count is a number | `list.empty(nat)` is refused | `#[1, 2]`, tried: int |
| wap/test_theory_elaborate: letters whose types depend on each other | the shared `f: (x: Type) -> Type := x => x` is refused | `f: (x: nat) -> nat := x => x + 1`, tried: (nat) -> nat |
| wap/test_theory_elaborate: a function's binder takes its type | the answer is right (`int`), but the unused `f` of the shared start is refused beside it | without `f`, tried: int |
| wap/test_theory_elaborate: a letter given nothing cannot be found | wap accepts `type of identity` and says `function`; the check wants a refusal | is accepting it right? |
| wap/test_theory_elaborate: an operation two traits have is refused | wap accepts the program; the check wants a refusal | is accepting it right? |
| wap/test_theory_elaborate: a type without the trait's operation | refused by argument type, naming the missing `less`, but not the trait, which is what the check is about; trait.md:85 names it | keep it as a to-do |
| wap/test_theory_subtypes: a name a function's body sets is no constant | the assignment itself is refused ("write `let total` or `global total`"), so changing only the expected words would check something else. With `global total` wap accepts `now: nat := total`; a law `now == 0` is not proved, so I found nothing false accepted. | what should the check say? |
| wap/test_multi_value_wanted: … or the build refuses | the build does not refuse, the run stops with "gives 2 values, not 3" | test/wap/test_matching.wap:11 already checks that stop. Drop this one, or keep it as the wish for a refusal by the build? |
| wap/test_kernel_pitfalls_wanted: a type depends on no reading of the world | the program's own `Vector` is refused first | `v: vector(int, read_number()) := []`, tried: refused by effect. test_type_wanted has that check already. |

### The refusal comes for the wrong reason (5 checks)

Here the proposed expectation would be green, but would not show what the check claims.

- wap/test_theory_elaborate, a recursor takes apart its own type: `flag.recursor(…)` is refused by argument type for a value of `flag` too, because the type is taken as an argument (a FAULT of reds-proof-1). The corrected line would be green whatever the last argument is.
- wap/test_theory_logic, the axiom is the only door: `proposition_extensionality(a, a, (x: a) => x, (x: a) => x)` is refused by argument type also as the proof of `Equal(Prop, a, a)`, so the refusal says nothing about the false law.
- wap/test_theory_statements_wanted, `s#1: nat = n`: "this name reached the typing stage unbound" is an inner error, and a real list gets it too. Pinning it would pin a flaw.
- wap/test_kernel_pitfalls_wanted, `print` in a proof and a proof out of an `any`: both are refused, but in words that name no rule. The file's head and proof.md:186 ask for the rule's name. Should the messages carry it, or the checks look for the words?

## NOT DONE

Nothing of the groups is left out. The 32 checks above wait for an answer.
