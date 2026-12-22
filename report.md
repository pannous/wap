ready: 3 / 3 lines

3 net lines in core (calls.wap 2, matcher.wap 1), 0 in kernel, 0 in sugar; 3 elsewhere (extensions/narrowed.wap, two of them its comment). `use` lines are not counted: one in core/analyze/calls.wap, one in types/rules.wap.
Branch `wip-narrowed-types-2`: one commit on origin/main a46be39 (main has moved to f1387c5 since; a merge conflicts only in test/test_subtype_page.wap, where both sides add lines at the end: keep both; wap/ merges without conflict; the merged tree was not built or tested). The prototype's commit was cherry-picked and the changes amended into it, as its message described the removed loop rule.

**One gate is not passed here:** `scripts/compiler-growth.sh .` exits 1 with `FAIL no wiki clone at /home/user/wap/wiki to check 'wiki/subtype.md' against`. The `spec:` line is in the commit; the check has to run where the wiki is.

## What changed

1. **The loop rule is out**, with its comment and its test lines. `[1, 2, 3, 4] where even it` has a check line instead.
2. **An unwritten result counts as a test** when it is a bool.
   - matcher.wap: a function that writes no result is accepted as a `predicate`, and the name keeps the hole's type.
   - calls.wap: a call of a name a rule read as a `predicate` must give a bool (2 lines).
   - dispatch.wap (0 net): a subtype's condition is a function written to give a bool, so any `int where …` is refused unless its condition is a bool.
3. **The fields of a narrowed class** cost 0 net lines, not 3: part_typed reads the type through the existing `parent_type`.

**The check on `where` alone was not enough.** `3 is twofold` never becomes a `where`: the rule of `is` calls `twofold(3)`, which gave 6. So the check in calls.wap is needed too. It covers both forms.

## The examples, run on the branch's own native wap

| example | output |
|---|---|
| `half(n: even int) := n + 2; half(4)` | `6` |
| `half(3)` | `half: refused by condition: even(it), wanted at …:1:1` |
| `4 is even int`, `3 is even int` | `yes`, `no` |
| `adult(p: Person) := p.age >= 18`, `greet(p: adult Person)`, `greet(Person("Ann", 40))` | `hello Ann` |
| `greet(Person("Bo", 9))` | `refused by condition: adult(it)` |
| `Person("Ann", 40) is adult Person`, the same for Bo, 9 | `yes`, `no` |
| `Person("Ann", 40) is adult` | `yes` |
| `twofold(n: int) := n * 2`, `3 is twofold` | `twofold is no test: it gives int, not bool` |
| `f(n: twofold int) := n; f(3)` | `twofold is no test: it gives int, not bool` |
| `3 is twofold int` | the same error |
| `type T = int where twofold it; 3 is T` | `this gives int, the function says it gives bool` |
| `type evens = even int`, 4 and 3 | `yes`, `no` |
| `[1, 2, 3, 4] where even it` | `[2, 4]` |
| `for (even int) in [1, 2] { print it }` | refused: `a call is no place to assign` |
| `p.age = p.age + 1` on an `adult Person` of 40 | `41` |

## Behaviour to know before landing

- **Fixed along the way:** `type T = int where it - 3; 5 is T` printed `2` on the seed's compiler; it is now refused. A type's condition that relied on truthiness, `int where it % 2`, is therefore refused as well. A list's `where` is a function `(T) -> bool` and refused such conditions already.
- **A function that writes neither type is no test:** `greet(x) := "hi " + text(x)` is called with a type too, and `greet int` prints `hi int` today. The first version refused that, so a parameter with no type, `any` or a letter needs `as bool` written. That is the 1 line in matcher.wap. So `ok(x) := x > 2; 3 is ok` stays refused as today.
- **Still changed from today:** with the result written and the parameter not, `known(x) as bool := yes; known int` printed `yes` and is now refused (`no where takes (Type, function)`). The prototype's rule does this too. It is an error, never a wrong value.
- A test that calls itself through `is` with no result written (`n - 1 is evenish` inside evenish) is refused: `it gives no type, not bool`.
- An overload that gives no bool is refused where it is the one chosen: `small(t: text) := #t; "ab" is small`.

## Tests

- **hello:** 10 ✓, 0 ✗.
- **The areas asked for, with hello:** 444 ✓, 13 ✗. test_subtype_page is 27 ✓, 0 ✗.
- **Also run:** the types, equality and iteration areas, then 27 more test files on subtypes, laws, proofs, conditions, letters, lists, classes, enums, signals, numbers and guardrails (620 ✓, 73 ✗).
- No test that is on main was changed or deleted.

**Red lines not in test/reds.txt, tags stripped:** 6. None comes from this change: origin/main a46be39, built in a second folder here, has all 6 too.
- test_equality_wanted.wap: equal maps descend into children, an int equal to a float. It is green in main's committed results.txt, so probably a commit on main after that run broke it.
- test_number_page.wap: test_number_page.wap compiled and ran
- wap/test_guardrails.wap: boxed-any, dynamic-prim, emit-infers-type
- wap/test_subtype_laws.sh: the proved call carries no test

All 12 failing files of the second round, and test_equality_wanted, ran on that main build as well: the same checks are green and red, name by name. The other failing files of the first round (conversion, iteration and matching `_wanted`, wap/test_records) did not run on main; their reds are all in reds.txt.

The guardrails one-owner and in-tree, red on main for many files, now name extensions/narrowed.wap as well: it has no line in notes/agents/wap-owner.md.

Not run: the full suite, the census, instruction counts, compile-time cost, the self-build beyond wap1.

## The diff of wap/

```diff
diff --git a/wap/core/analyze/calls.wap b/wap/core/analyze/calls.wap
index 47b4cc5..8b2ad48 100644
--- a/wap/core/analyze/calls.wap
+++ b/wap/core/analyze/calls.wap
@@ -13,6 +13,7 @@ use core.errors
 use core.stage
 use types.questions
 use core.bindings
+use core.rules.patterns
 use core.type_notation
 use kernel.environment
 use kernel.forms
@@ -305,6 +306,8 @@ call_typed_of(meant: Signature, called: Node, taken: list, n: Node, s: TypingSta
 	chosen = function_typed(meant, taken.map(value_type), s, n, denoted: denoted_types(taken))
 	if f != ø { called_reads(chosen, n, s, f!) }
 	call = result_of(refitted(Call(calling(called, chosen, s), taken), n), chosen)
+	# a function a rule reads as a test, `n is even`, gives yes or no
+	if text(hole_type(called)) == PREDICATE_HOLE and not typed_bool(call) { refused(n, "${called} is no test: it gives ${type_text(value_type(call))}, not bool") }
 	# a call of a law is a proof of its statement at the arguments, `easy(n)` of `n * n >= 0`
 	if f == ø or not is_held_written(chosen.written, parameters_of(chosen)) { return call }
 	result = chosen.result ?? return call
@@ -481,7 +484,7 @@ field_read(read: Node, field: Node, holder: Term, record: Node, s: TypingState,
    function f that takes x alone, `f(x)`; a map's value by its key (core/analyze/data.wap); on an any or a union, the
    field of whichever record holds it (core/analyze/dispatch.wap) */
 part_typed(n: Node, typed: Node, key: Node, s: TypingState, f: TypeFrame, expected: Term?) as Node := {
-	held = value_type(typed)
+	held = parent_type(value_type(typed) ?? EMPTY_TERM)
 	if key_type(held) != ø and not own_word(key, s, takes_map) {
 		return entry_read_typed(n, typed, key, TEXT_TERM, s, f)
 	}
@@ -495,9 +498,9 @@ part_typed(n: Node, typed: Node, key: Node, s: TypingState, f: TypeFrame, expect
 	case = if record == ø then ø else cases_of(record!).find(each => case_fields(each).any(field => same_name(field, key)))
 	if case != ø and not own_word(key, s, parameter => type_given(parameter) == held) { return typed_form(pattern_part(n, typed, key, s, case_term_of(text(case_name(case!)), record!))!, s, f, expected) }
 	field = if record == ø then ø else field_named(record, key)
-	if field != ø and hooked(GETTER_WORD, held, s, f) { return converted(word_called(n, GETTER_WORD, [typed, key_text(key)], ø, s, f), field_type_in(field!, held!, record!) ?? ANY_TERM, s, n, FIELD_HOLDS, f) }
+	if field != ø and hooked(GETTER_WORD, held, s, f) { return converted(word_called(n, GETTER_WORD, [typed, key_text(key)], ø, s, f), field_type_in(field!, held, record!) ?? ANY_TERM, s, n, FIELD_HOLDS, f) }
 	if field != ø {
-		return as_found(n, with_closed_term(field_read(refitted(Get(typed, key), n), field!, held!, record!, s, f), [typed], s, f), s, f)
+		return as_found(n, with_closed_term(field_read(refitted(Get(with_type_of(typed, held), key), n), field!, held, record!, s, f), [typed], s, f), s, f)
 	}
 	part = pattern_part(n, typed, key, s)
 	if part != ø { return typed_form(part, s, f, expected) }
diff --git a/wap/core/analyze/dispatch.wap b/wap/core/analyze/dispatch.wap
index a0b365b..b226367 100644
--- a/wap/core/analyze/dispatch.wap
+++ b/wap/core/analyze/dispatch.wap
@@ -376,7 +376,7 @@ condition_function(type: Term, s: TypingState) as Signature := {
 	if known != ø { return known! }
 	condition = subset_condition(type)!
 	made = match written_bound(condition, s) {
-		Fn(parameters, body) => function_added(placed_like(Define(name_once(condition_name(TYPES.environment, word)!, condition, s), parameters, body), condition), s)
+		Fn(parameters, body) => function_added(placed_like(Define(Key(name_once(condition_name(TYPES.environment, word)!, condition, s), Colon, written_of(BOOL_TERM)), parameters, body), condition), s)
 		_ => raise "a subtype's condition is a function value"
 	}
 	s.conditions_made[constant_id(word)] = made
diff --git a/wap/core/rules/matcher.wap b/wap/core/rules/matcher.wap
index 72bba93..f75ba9a 100644
--- a/wap/core/rules/matcher.wap
+++ b/wap/core/rules/matcher.wap
@@ -64,7 +64,7 @@ hole_matches(m: Matcher, n: Node, bindings: map<text, Node>) as bool := {
 taken_by_hole(m: Matcher, n: Node) as Node := {
 	if m.stage != DECLARED_STAGE or is_type_hole(m) { return n }
 	declaration = hole_declaration(m, n)!
-	with_fact(if spelling_written(m.type) == CLASS_HOLE then declaration.record! else n, Fact.ReadWith, declaration.definer)
+	with_fact(typed_hole(if spelling_written(m.type) == CLASS_HOLE then declaration.record! else n, m.type), Fact.ReadWith, declaration.definer)
 }
 
 # A literal matcher accepts a word spelled by any of its aliases and any other atom written alike.
@@ -183,7 +183,7 @@ is_type_name(m: Matcher, n: Node) as bool := {
 	is_name(n) and (TYPE_WORDS.contains(word) or declared.any(signature => signature.kind == DefinitionKind.Record or universe_level(signature.result) != ø))
 }
 /* A declaration hole asks for the declaration of a function, a test of one
-   value with result bool, or a class; the lookup returns ø when the code is no such name. */
+   value with result bool, or none written where it takes no type (`greet(x) := …` does), or a class; the lookup returns ø when the code is no such name. */
 hole_declaration(m: Matcher, n: Node) as Signature? := {
 	declared = m.declarations.by_name
 	if not is_name(n) or not declared.has(spelling_written(n)) or TYPE_WORDS.contains(spelling_written(n)) { return ø }
@@ -196,7 +196,8 @@ hole_declaration(m: Matcher, n: Node) as Signature? := {
 	   predicate: `x is bool` asks x's type. */
 	if records is not empty { return ø }
 	functions = declared[spelling_written(n)].filter(signature => is_function(signature))
-	is_test = signature => #signature.parameters == 1 and signature.result == BOOL_TERM
+	takes_types = signature => (signature.parameters#1 ?? ANY_TERM) == ANY_TERM or has_letters(signature.parameters#1)
+	is_test = signature => #signature.parameters == 1 and universe_level(signature.parameters#1) == ø and (signature.result ?? if takes_types(signature) then ANY_TERM else BOOL_TERM) == BOOL_TERM
 	tests = if spelling_written(m.type) == FUNCTION_HOLE then functions else functions.filter(is_test)
 	if tests is empty then ø else tests#1
 }
diff --git a/wap/extensions/narrowed.wap b/wap/extensions/narrowed.wap
new file mode 100644
index 0000000..25a99b7
--- /dev/null
+++ b/wap/extensions/narrowed.wap
@@ -0,0 +1,3 @@
+# A test of one value before a type is the type of the values it says yes for (wiki/subtype.md): `even int` is
+# `int where even(it)`.
+rule $test: predicate $type: type => $type where $test(it)
diff --git a/wap/sugar/data.wap b/wap/sugar/data.wap
index ce0f245..fa95e8b 100644
--- a/wap/sugar/data.wap
+++ b/wap/sugar/data.wap
@@ -21,4 +21,4 @@ rule (*$xs) => Symbol("...")($xs)
 # function of `it` it writes, so a list keeps the items that meet it and a type the values that meet it; a type may name
 # the failure a value that does not meet it raises, `int where it >= 0 else "an age is never negative"`.
 rule $type where $condition... else $failure: Text => where($type, it => $condition, $failure)
-rule $xs where $condition => where($xs, it => $condition)
+rule $xs where $condition... => where($xs, it => $condition)
diff --git a/wap/types/rules.wap b/wap/types/rules.wap
index 4b778c8..e608f2d 100644
--- a/wap/types/rules.wap
+++ b/wap/types/rules.wap
@@ -16,3 +16,4 @@ use sugar.events
 use sugar.laws
 use extensions.markup
 use extensions.static
+use extensions.narrowed
```
