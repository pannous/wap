works: 3 / 6 lines

(core 3, kernel 0, sugar 0 net; extensions 6, comments included; the `use` line in wap/types/rules.wap not counted.)
Two of the asked examples do **not** run as written: `adult(p: Person) := p.age >= 18` needs its result written, `as bool`, and `even numbers := …` as a two-word name.
Branch `wip-narrowed-types`, one commit on origin/main 6b04418. The wiki was not in the checkout.

The rule itself is one line, in wap/extensions/narrowed.wap:
`rule $test: predicate $type: type => $type where $test(it)`
Plain wap was not enough: `even int` calls `even` with a type, so every test would need an overload of its own taking a Type.

## The examples

| example | output | lines beyond the rule |
|---|---|---|
| `half(n: even int) := n + 2; half(4)` | `6` | 0 |
| `half(3)` | `half: refused by condition: even(it), wanted at …:1:1`, the same as with `type E = int where even(it)` | 0 |
| `4 is even int`, `3 is even int` | `yes`, `no` | 0 |
| `greet(p: adult Person)`, with `adult(p: Person) as bool := …` | `hello Ann`; Bo, 9: `refused by condition: adult(it)`, while compiling | 3 in core |
| the same with `adult(p: Person) := …` as asked | refused as today, `no adult takes (Type)` | not built, see below |
| `for (even int) in [1, 2, 3, 4] { print it }` | `2`, `4`; `1 to 6` gives 2 4 6 | 1 rule and its 2 comment lines in extensions |
| `type evens = even int` | `4 is evens` yes, `3 is evens` no | 0 |
| `even numbers := int where even it`, then `half(n: even numbers)` | `nothing defines numbers` | not built |
| `type Evens = int where even it`, `half(4)` | `6`; `[1, 2, 3, 4] where even it` gives `[2, 4]` | 0 net: `$condition` became `$condition...` in sugar/data.wap |

It also works as a variable's type, a field's, a result's and an optional's: `x: even int = 4`, `class Box { n: even int }`, `g(k: int): even int`, `(even int)?`.

**The 3 core lines** are not about this rule. On main a field cannot be read on any subtype of a class: `type adult = Person where it.age >= 18; greet(p: adult) := "hello " + p.name` says `nothing defines name`. They fix that for every subtype.

**One core line changed, 0 net** (matcher.wap `is_test`): a function of a type is no test of one value. Without it `wordy(T: Type) as bool := yes; wordy int`, which prints `yes` today, was refused.

**The unwritten result.** The rule sees declarations before typing, so it knows only a written `bool`; `Person("Ann", 40) is adult` is refused today for the same reason. I built the 0-net-line loosening (an unwritten result counts as a test) in a scratch copy: the asked example then prints `hello Ann`, but with `twofold(n: int) := n * 2`, `3 is twofold` prints `6` where it is refused today. That is a wrong value, so it is not on the branch. Done safely it also needs a check that the result is a bool. I estimate about 2 more core lines, 5 in all, over the limit of 3.

**`even numbers := …`.** `name name := …` already reads as a function with a parameter (`fibonacci number := …`), so the line itself is accepted as `even(numbers)`. It is a second reading, not a small addition. `type evens = even int` says it today. A bare `Evens := int where even(it)` without `type` is no type on main either.

## When the word is no yes/no function of the type

- `half(n: abs int)`: today's error, unchanged: `no abs takes ()`.
- `half(n: even text)`: still refused, the text differs: `no even takes (text)`, before `no even takes (Type)`. The rule does not compare the test's parameter with the type.
- `f(xs: wrapped int)` with `wrapped(T: Type): Type := list<T>`: still 2.
- `even int` alone as a value: still refused, now with `no where takes (Type, function)`, which is a worse message.
- `for (int x) in [1, 2]`: still refused, now with a misleading message (`wgsl has rules …`), before `no place to assign`.

## Where two readings could hold

- A parameter named like the test: `f(even: int, n: even int)` is refused, `a rule reads even as the function even, but a variable of that name hides it: rename the variable`.
- The loop's rule matches any two words in brackets that are assigned a value just before a block, `(a b) = v; { … }`, not only a loop: `g() := { (even int) = 4; { print it } }` prints 4, where main says `no place to assign`. That is an accidental meaning; `(foo bar) = 4; { … }` stays refused.
- A test overloaded for int and text (`small int`, `small text`) picks by the type: both ran.

## Limits seen

- `list<even int>` is refused with the same error as today; `list<int where it > 0>` is refused on main too. The parser reads the `<` first.
- `big even int`, two tests in a row, is refused as today.
- `f(n: even int)` beside `f(n: int)`: `f(4)` takes the int one. A named `type Evens` does the same on this branch.
- `p.age = 5` on an `adult Person` is accepted and the value stays an adult: `Ann 5`. Reading fields makes this easier to meet.

## Tests

- The asked areas with hello: 389 ✓, 13 ✗ in 17 tests. test_subtype_page is 25 ✓, 0 ✗ with 7 new checks. In an earlier direct run one of my new checks expected the message without its leading `half: `; I corrected that new line. No existing test was changed.
- **No new red from this change.** The run names 4 lines not in test/reds.txt for Linux, all `as!` lines of test_conversion_wanted. reds.txt lists them for Darwin, and the four expressions give the same errors on the unchanged compiler.
- Also run: alias, for, loops, subtype and type pages, 185 ✓, 25 ✗ in 11 tests. It names 18 lines not listed for Linux; all 18 are listed for Darwin and red in main's committed test/results.txt.
- Those four wanted files run on the unchanged compiler too: the same 25 red checks, name by name.
- Not run: the full suite, the census, instruction counts and the compile-time cost of the new rules.
- `scripts/compiler-growth.sh` fails on this branch: landing needs a commit message with `spec: wiki/<page>.md` or `uses: …`. I left it out, as I could not check the wiki page.

## The diff of wap/

```diff
diff --git a/wap/core/analyze/calls.wap b/wap/core/analyze/calls.wap
index 47b4cc5..06f8c03 100644
--- a/wap/core/analyze/calls.wap
+++ b/wap/core/analyze/calls.wap
@@ -485,6 +485,9 @@ part_typed(n: Node, typed: Node, key: Node, s: TypingState, f: TypeFrame, expect
 	if key_type(held) != ø and not own_word(key, s, takes_map) {
 		return entry_read_typed(n, typed, key, TEXT_TERM, s, f)
 	}
+	# a subtype's field is its parent's, `p.name` of `p: Person where it.age >= 18`
+	parent = if subset_condition(held) == ø then ø else record_named(s.records, parent_type(held!))
+	if parent != ø and field_named(parent!, key) != ø { return part_typed(n, with_type_of(typed, parent_type(held!)), key, s, f, expected) }
 	# an any, or a union holding a map, `{b: 2, c: {d: 3}}.c`, reads a key as its map's entry when the program runs
 	read_as_any = (held == ANY_TERM or holds_map(held)) and not own_word(key, s, parameter => type_given(parameter) == ANY_TERM)
 	record = record_named(s.records, held)
diff --git a/wap/core/rules/matcher.wap b/wap/core/rules/matcher.wap
index 72bba93..3fd5baf 100644
--- a/wap/core/rules/matcher.wap
+++ b/wap/core/rules/matcher.wap
@@ -196,7 +196,7 @@ hole_declaration(m: Matcher, n: Node) as Signature? := {
 	   predicate: `x is bool` asks x's type. */
 	if records is not empty { return ø }
 	functions = declared[spelling_written(n)].filter(signature => is_function(signature))
-	is_test = signature => #signature.parameters == 1 and signature.result == BOOL_TERM
+	is_test = signature => #signature.parameters == 1 and universe_level(signature.parameters#1) == ø and signature.result == BOOL_TERM
 	tests = if spelling_written(m.type) == FUNCTION_HOLE then functions else functions.filter(is_test)
 	if tests is empty then ø else tests#1
 }
diff --git a/wap/extensions/narrowed.wap b/wap/extensions/narrowed.wap
new file mode 100644
index 0000000..e46ce2c
--- /dev/null
+++ b/wap/extensions/narrowed.wap
@@ -0,0 +1,6 @@
+# A test of one value before a type is the type of the values it says yes for (wiki/subtype.md): `even int` is
+# `int where even(it)`.
+rule $test: predicate $type: type => $type where $test(it)
+# A loop over a type takes the items of that type (wiki/for.md): `for (even int) in xs { print it }`; the loop's rules
+# (sugar/loops.wap) assign each item to what stands before `in`.
+rule { (($test $type) = $item); $body: Braces } => { Symbol("it") = $item; if it is ($test $type) $body }
diff --git a/wap/sugar/data.wap b/wap/sugar/data.wap
index 11027df..d36f941 100644
--- a/wap/sugar/data.wap
+++ b/wap/sugar/data.wap
@@ -22,4 +22,4 @@ rule (*$xs) => Symbol("...")($xs)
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
