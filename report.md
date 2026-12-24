# Spellings of other languages as modules

Branch `language-modules`, on main 9704d19, 11 commits (one per language, so more than the usual five fixes, because they all shorten `test/reds.txt`). No core, kernel, sugar or extension line. Each module is a small file; a program without the `use` line gets nothing of it.

## FIXED

| Write | and get | core lines | red checks gone |
|---|---|---|---|
| `use R` (lib/R.wap) | `x <- 3` | 0 | 2 |
| `use ruby` | `while n < 3 do n += 1 end`, also with `for` and `until` | 0 | 2 |
| `use kotlin` | `x ?: 1`, `Int`, `fun f(n) = n + 1`, `def f(n, i=2) = n + i` | 0 | 6 |
| `use julia` | `f(n) = n * n` | 0 | 2 |
| `use cpp` | `new Plain("joe")`, `unsigned int`, `long long`, `0.1f` | 0 | 6 |
| `use python` (lib/native/python.wap) | `dict.fromkeys(["a", "b"], 0)` | 0 | 1 |
| `use haskell` | `map &square xs`, `total := fold +` | 0 | 3 |
| `use tex` | `\infinity`, `∞` | 0 | 1 |
| `use spoken` | `10%`, `50 % of 200`, `each xs: …`, `all xs: …`, `all xs > 2: …`, `expect 30 10+20` | 0 | 8 |

The new modules are in `lib/extra/`, because a word of a module in `lib/` itself brings that module in without a `use`. The checks moved to `test/test_<module>.wap`; `dict.fromkeys` to `test_python_wanted.wap`.

Plain wap where it could be: `0.1f` and `10%` are suffix operators, `dict.fromkeys`, `expect` and `map` functions, `∞` a constant. The rest are rewrite rules.

Limits: Ruby's loops take one statement on one line before `end`. `unsigned short`, `unsigned long` and `unsigned char`, which the wiki also lists, are not built.

**Dropped, with their checks** (plain wap in brackets): Swift's `$0` and `$1` (`(a, b) => a + b`), because a rule reads every `$name` as a hole and cannot ask whether a word stands somewhere in a block; and `y:2` as an assignment (`y = 2`), because its rule would also take every parameter, field and map entry.

**Checked.** The 34 test programs and 3 scripts the change touches: 374 green, no line red that `test/reds.txt` does not know. They ran on main d72d39b; the one commit since then changes only proof tests, so I did not repeat them. Not run: the full suite, the census, test_self.

**A program without a `use`.** Five programs that write these forms without the `use` line are refused with exactly the same words as on main, and a new check in `test_words_without_use.wap` shows that `new`, `dict`, `percent` and `unsigned` stay a program's own names. Compiling hello takes 1,117,849,150 wasm instructions, on main 1,117,819,533: 0.003 % more. That is not zero; I did not trace it, but the likely cause is that `lib/R.wap` and `lib/native/python.wap` grew, and the compiler carries both in its library.

## BIGGER

**A rule whose pattern is a row of statements**, `rule for $x in $xs; $body...; end => for $x in $xs { $body... }`. Today such a rule loads and never fires, because a rule sees one statement at a time. The idea: where a list of statements is rewritten, try such rules on the shortest run of lines from each line on, the last line first, so inner loops close first.

- Smallest program: `n = 0`, then `for x in 0..3; n += x; end` (still red in `test_for_wanted.wap`, 2 lines).
- Cost, from a diff I built: **13 net lines in core** (`wap/core/rules/stages.wap`, 15 added, 2 removed). Hello passed with it. It is not in the branch.
- Forms it frees: Ruby's `for … end`, `while …; …; end` and `if …; …; end`, and bodies of several lines before `end`, as Lua and Julia write them too.
- Tried with it: two loops one inside the other gave the right 36; a loop of two lines and an `if … end` inside a function gave the right 100. Still refused: `while n < 3; n = n + 1; end`, and an indented body at the top level of a program. So 13 lines is the start, not the whole price.

## ASK

1. **A program's own word loses to a library word without a message.** `joined := (xs => "mine")`, then `print(joined ["a", "b"])` prints `ab`, the library's `joined`. The wiki says a name of your own always wins. I recommend treating it as a fault.
2. **A number type of another module is lost on the way through a second module.** A module with `use primitive` and `rule uu => u32` makes `x: uu = 3` fail with "this gives int, the name holds u32"; the same lines in one file work. So `use cpp` writes the range of `unsigned int` out itself.
3. **`$0`**: is dropping it fine? Only Swift programs would want it.

## WIKI (old → new, not pushed)

- **assignment.md** 37: "R's `x <- 3` assigns, with a note; glued `x<-3` is an error naming both readings (`x < -3`)." → "`use R` brings R's arrow: `x <- 3` assigns."
- **assignment.md** 33 (and function.md 5 and 10, variable.md 27): "and [[function]] [[declaration]] (`square(x) = x*x`)" → "; a function is defined with `:=`. `use julia` also takes `square(x) = x*x`."
- **variable.md** 66: "`def f(n, i=2) = n + i` takes `i = 2` as a default parameter" → "`def f(n, i=2) := n + i` takes `i = 2` as a default parameter; `use kotlin` also takes `=` there, and `fun` for `def`". Line 73: cut "`x:2; x` at main or block level binds x to 2".
- **keyword.md** 99, `do`: "`do … end` blocks" → "`use ruby`: `while x < 2 do x += 1 end`, one statement on one line". Row `end`: "closes `do` (`use ruby`)". Row `new`: "`use cpp`: `new Point(1, 2)` is `Point(1, 2)`". Row `expect`: "`use spoken`: `expect V C` is `test C == V`".
- **for.md** 26: "Ruby's form works too, with a hint naming the braces: `for x in 0..3; print x; end` is `for x in 0..3 { print x }`." → "`use ruby` brings Ruby's loop: `for x in 0..3 do print x end` is `for x in 0..3 { print x }`."
- **elvis.md** 1 and 5: "`?:` takes the **default** to the right, as `??` does: `ø?:1 == 1`" → "`??` takes the default to the right: `ø ?? 1 == 1`. `use kotlin` spells it `?:`."
- **type.md** 234: "Kotlin and Java type names (Int, Long, Double, …) are aliases of int, float, text, bool and char, with a hint naming the wap word" → "`use kotlin` brings Kotlin's `Int` for int". (I did not build the other names.)
- **unsigned.md**, "C's type names": → "`use cpp` brings `unsigned int`, 0 … 4294967295 and refused outside, and `long long`, wap's i64." The line on `unsigned short`, `unsigned long` and `unsigned char` goes.
- **constructor.md** 34: "`new person()` builds what `person()` builds: `new` is superfluous." → "`new` is superfluous; after `use cpp`, `new person()` is `person()`."
- **Footguns.md** 832: "the C/Java/C# suffixes `0.1f`/`0.1d` (float), `0.1l` (exact)" → "after `use cpp` the suffix `0.1f` (float)".
- **list.md** 181 and **standard-library.md** 82: "`dict.fromkeys(ks, v)`" → "`dict.fromkeys(ks, v)` after `use python`".
- **&.md** 15: "`map &square [1 2 3] == [1 4 9]`" → "`[1 2 3].map(&square)` is `[1 4 9]`; after `use haskell` also `map &square [1 2 3]`". broadcasting.md 23 the same.
- **folding.md** 3, **charged.md** 81, **examples.md** 49 to 52: "`fold +` folds a list with an operator" → "after `use haskell`, `total := fold +` is a function that adds up a list".
- **unicode.md** 9: "that is \infinity is equivalent to the symbol ∞." → "after `use tex`, `\infinity` is ∞." The line `\nat => ℕ` goes.
- **number.md** 163: "`10%` is 1/10 and `50 % of 200` is 100, while infix `%` stays the remainder." → "Infix `%` is the remainder; after `use spoken`, `10%` is 1/10 and `50 % of 200` is 100."
- **iteration.md** 48 to 57: "On lists, `each` / `all` as `for`-like forms run" → "After `use spoken`, `each xs: …` and `all xs: …` are loops, and `all numbers > 2: print it` walks the numbers above 2."
- **it.md** 21: cut "`$0`, `$1` … are the positional parameters of a block, as in Swift: `f = { $0 + $1 }; f(2, 3)` is 5."

## NOT DONE

- `for x in 0..3; …; end` waits for BIGGER; its two red lines stay.
- `test_for_wanted.wap`: "a loop variable named like a type takes every item" and the line before it are green now, from a fix already on main. I left them in `test/reds.txt`.

## The diff tried for BIGGER

```diff
diff --git a/wap/core/rules/stages.wap b/wap/core/rules/stages.wap
index f0b0001..8bcbca0 100644
--- a/wap/core/rules/stages.wap
+++ b/wap/core/rules/stages.wap
@@ -323,7 +323,7 @@ parts_applied(language: Language, rules: Rules, whole: Node, fired: list) as Nod
 			if bracket == Round and #items == 1 and is_phrase(items#1) then group_kept(applied(items#1), bracket)
 			# braces around a comma row a rule fits whole hold it as their one statement, `{ for k, v in m {…} }`
 			else if bracket == Curly and separator == Comma and #rule_applied(language, rules, comma_row(items)) > 0 then parts_applied(language, rules, with_facts_of(List([replaced(whole, comma_row(items))], bracket, Newline), whole), fired)
-			else with_facts_of(List(statements_applied(language, items, separator, applied, fired), bracket, separator), whole)
+			else with_facts_of(List(statements_applied(language, rules, items, separator, applied, fired), bracket, separator), whole)
 		}
 		# a key's word names, a field, a parameter or a map's key, `{yes: 1}`: no rule of one word takes it, its value is code
 		Key(left, Colon, right) => {
@@ -395,10 +395,23 @@ spread(result: Node, fired: list) as list := {
 	fired[CHANGED] = yes
 	items
 }
+# the head of a rule whose pattern is a row of statements, `rule for $x in $xs; $body...; end => …`
+ROW_HEAD := "${Bracket.None} ${Separator.Semicolon}"
+# The shortest run of statements from the first on that such a rule fits is rewritten as one; the rest stay.
+run_taken(language: Language, rules: Rules, lines: list<Node>, fired: list) as list<Node> := {
+	row = size => List(lines.take(size), Bracket.None, Separator.Semicolon)
+	size = (2 to #lines).find(size => #rule_applied(language, rules, row(size)) > 0) ?? return lines
+	[rewritten(language, rules, row(size), fired)] + lines.drop(size)
+}
 # Join each list statement with any lines that continue it, record the change, and apply the rules to each statement.
-statements_applied(language: Language, items: list, separator: Separator, applied: (Node) -> Node, fired: list) as list := {
+statements_applied(language: Language, rules: Rules, items: list, separator: Separator, applied: (Node) -> Node, fired: list) as list := {
 	lines = lines_of(language, items, separator)
 	if #lines != #items { fired[CHANGED] = yes }
+	if rules.by_head.has(ROW_HEAD) {
+		ruled: list<Node> = []
+		for line in lines.reverse { ruled = run_taken(language, rules, [line] + ruled, fired) }
+		lines = ruled
+	}
 	lines.flat_map(line => spread(applied(line), fired))
 }
 # Return the items a rule's sequence or row represents, or ø for any other result.
```
