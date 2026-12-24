# wap's red checks, `rest`, part 2 of 3

Part 2 is 118 lines of test/reds.txt (origin/main 834d2dc): first file `test_it_wanted.wap`, last file
`test_primitive_wanted.wap`. Part 1 then ends with `test_interpret_wanted.wap` (121 lines) and part 3 starts with
`test_python_wanted.wap` (119 lines).

| class | groups | checks |
|---|---|---|
| GREEN | 0 | 0 |
| FAULT | 19 | 37 |
| FORM | 5 | 11 |
| DROP | 22 | 67 |
| TEST | 2 | 2 |
| HOST | 1 | 1 |
| **sum** | **49** | **118** |

**None is green today**: every one of the 118 is still red in a run of the 24 test files. Each program was also run alone, with
the plain wap that would replace it.

**Look at these first**, because wap gives a wrong value without a word: `-2^2` is 4, `3½` is 1.5, `(1 2; 3 4)` loses its first
row, `x.upper!` does nothing, i32 does not wrap, `1/10 + 2/10 == 3/10` is no, `yes & no` is 0, `0 and 1` is no.

**Three decisions settle many checks**: whether numbers are exact by default (5 checks), whether meta keys stay (12), whether
phrase heads with several parameters stay (8).

Not judged here: the Polymarket check, as this box may not reach that service. The language server's
causes were tried on a changed copy of its library, which still does not pass.

"Uses" counts lines of `.wap` files in samples, lib and wap without comments, by text search, so they are approximate. Every
number of lines to write is an estimate. DROP follows the rule "no use, so DROP"; it is a proposal, not a verdict on the idea.

Causes come from reading the source and from second programs; none was tested by changing the compiler.

## FAULT: a power of a negative numeral has the wrong sign (1 check)

```
print(-2^2)        # wap: 4      expected: -4
x = 2
print(-x^2)        # wap: -4, right
```
**Silent wrong value.** `3 - 2^2` and `-(2^2)` are right; only a sign glued to a numeral goes wrong (`-2.0^2` too).
Spec: number.md, Footguns.md "Unary minus and power": -4. Cause: the minus is read as part of the numeral, so `^` never
sees it apart. Likely place: the numeral reader in `wap/core/parse/atoms.wap`. Uses: no sample writes it today, but every
formula can. Core: about 2 lines (estimate).

Lines of test/reds.txt:
```
test_number_wanted.wap: a unary minus binds weaker than ^: -2^2
```

## FAULT: a whole number glued to a fraction sign multiplies instead of adds (1 check)

```
print(3½)          # wap: 1.5    expected: 3.5
print(2¾)          # wap: 1.5    expected: 2.75
print(-1¼)         # wap: -0.25  expected: -1.25
```
**Silent wrong value.** `½` alone and `3 + ½` are right. Spec: number.md "A glyph number". Cause: `½ := 0.5` is an ordinary
name (`wap/types/numbers.wap`), so `3½` is read like `3x`, a product. Fix in the numeral reader (`core/parse/atoms.wap`),
or refuse the glued form. Uses: no sample glues them; `½` alone stands in kitchensink, sound_patterns, usd_bodies and
julia_sliders. Core: about 3 lines (estimate).

Lines of test/reds.txt:
```
test_number_wanted.wap: 3½
```

## FAULT: rows parted by a semicolon in round brackets lose every row but the last (1 check)

```
print((1 2; 3 4))  # wap: [3, 4]            expected: [[1, 2], [3, 4]]
print([1 2; 3 4])  # wap: [[1, 2], [3, 4]]  right
```
**Silent wrong value**: the first row is dropped without a word. Spec: list.md, "`(1 2, 3 4; 5 6, 7 8)` is a tensor", and
"`(1;2;3)` … keep every item"; `(1;2;3)` gives 3. Cause: round brackets with `;` are read as statements, whose value is the
last. Either they are rows, as in square brackets, or they are refused, naming `[1 2; 3 4]`. Uses: none in samples or lib,
so the refusal is enough if the reading as statements is wanted. Likely place: `core/parse` or `core/rules/lowering.wap`
(Block). Core: 1 to 3 lines (estimate).

Lines of test/reds.txt:
```
test_lists_wanted.wap: a semicolon parts the rows of a matrix
```

## FAULT: a call ending in ! does nothing, silently (1 check)

```
x = "test"
x.upper!
print x            # wap: test   expected: TEST
```
**Silent wrong value.** `xs.sort!` leaves `[3, 1, 2]` as it is, too. Spec: mutability.md "A variable is changed in place by
calling with `!`", and block.md names `xs.sort!`. Cause: `!` after a value is only "required" (`types/operators.wap`), so
the line works out a value and drops it. Idea: `x.f!` as a statement is `x = x.f()`, one rule beside `x++` in
`sugar/definitions.wap`; if it is not wanted, refuse it. Plain wap today: `x = x.upper()`. Uses: none. Lines: 1 to 2 in
sugar (estimate).

Lines of test/reds.txt:
```
test_mutability_wanted.wap: a call ending in ! changes its value in place: x.upper! is x = x.upper()
```

## FAULT: and, on numbers, gives "no" instead of the value that decided (1 check)

```
print([0 ⋁ 0 ∧ 1])  # wap: [no]   expected: [0]
print(0 and 1)      # wap: no     expected: 0      (12 and 10 is 10, right)
x: int = 0 and 1    # compiles, then stops: "this any holds a value of another type than the int wanted"
```
**Wrong value, and a crash at run time in a typed place.** The symbols ⋁ and ∧ and their binding are right. Cause:
`rule $a and $b => If($a, $b, no)` in `wap/sugar/conditions.wap` writes `no` for the first part that failed, while the rule
for `or` below it keeps its value. Fix: hold a and give it back, as `or` does; the comment there says the condition must
stay visible to the second part. The narrower choice is to say in the wiki that `and` always gives a bool when it fails.
Uses: `and` stands everywhere, but nearly always on bools. Lines: 1 to 2 in sugar (estimate).

Lines of test/reds.txt:
```
test_kotlin_wanted.wap: ⋁ and ∧ are or and and, ∧ binding tighter
```

## FAULT: & of two truth values gives a number (1 check)

```
print(yes & no)            # wap: 0   expected: no
print((1 < 2) & (3 < 2))   # wap: 0   expected: no
```
**Wrong value.** Spec: operator.md "& and |": "of truth values they are the logical and and or". Cause: `types/prelude.wap`
has `&` and `|` for ints only, and a bool is taken as an int. Fix in plain wap: `&(a: bool, b: bool) as bool := a and b`,
the same for `|`, as `xor` has already. Plain wap: `yes and no`. Uses: none in samples. Lines: 2 in types, 0 in core
(estimate).

Lines of test/reds.txt:
```
test_operator_wanted.wap: yes & no
```

## FAULT: an i32 does not compute as a machine word (3 checks)

```
print((2147483647 as i32) * 2)          # wap: 4294967294   expected: -2
sq(x: i32) as i32 := x * x              # refused: this gives int, the function says it gives i32
```
**Wrong value**, and any function from i32 to i32 is refused. i64 does both (`f(x: i64): i64 := x * 2` wraps). Checked on
all three: the @primitive check fails with the same refusal without `@primitive`, and passes with `(x * x) as i32`. Spec:
number.md "`i32` and `i64`, which wrap", primitive.md. Cause: `types/words.wap` has `+ - *` for i64 only; its TODO (card
t8b-words) says so. Uses: i32 stands in C imports of samples and in lib (189 lines), primitive files in 8 samples.
Lines: about 6 in types, 0 in core (estimate).

Lines of test/reds.txt:
```
test_number_wanted.wap: i32 wraps as the machine does
test_primitive_wanted.wap: @primitive sq(x: i32) as i32 := x * x
test_primitive_wanted.wap: a function marked @primitive is called like any other
```

## FAULT: a quotient of whole numbers is not exact unless the program says `use exact` (5 checks)

```
print(1/10 + 2/10 == 3/10)     # wap: no                   expected: yes
print(1/3 + 1/3)               # wap: 0.6666666666666666   expected: 2/3
print(numerator(6/8))          # refused: no numerator takes (float)
```
**Wrong value by number.md** ("Divisions of integers stay exact"). Under `use exact` four of the five hold today: tried,
`2/3`, `yes`, numerator 3, denominator 3. The fifth, `x / 3` for x = 2, then shows `2/3`, where the check wants `0.6̅`;
`decimal(2/3)` gives that. Cause: `/` of two ints is a float in `types/prelude.wap`. The wiki calls the default "one switch
in the preload". **One decision settles all five**: exact by default, or the wiki sentence limited to `use exact` and
`use exact` written at the head of these checks. Uses: only lib/money and lib/extra/real_field say `use exact`; about 40
sample lines divide numerals, and exact numbers would slow the graphics ones. Core: 0 lines, a preload change (estimate).

Lines of test/reds.txt:
```
test_number_wanted.wap: a division of two int parameters stays exact: halved(1, 3) + halved(1, 3)
test_number_wanted.wap: denominator(-1/3)
test_number_wanted.wap: divisions of integers are exact
test_number_wanted.wap: numerator(6/8)
test_number_wanted.wap: text(real_x / 3)
```

## FAULT: a list has no `first` (1 check)

```
print([1, 2].first)            # refused: no first takes (list<int>)
print([1, 2].last)             # wap: 2
print("a:b".split(":")#1)      # wap: a
```
Spec: standard-library.md "xs.first() is first(xs)". Cause: only `first(m: map)` exists (`types/maps.wap`), while `last`
has its list form (`types/lists.wap`). The branch land-cloud-list-first-1 adds `first(xs: list<T>): T := xs#1`; its test
run turned this check green and broke test_records_used, whose program defines a `first` of its own type. So the open
question is whether a program may give a library word a new type. Uses: samples write `#1` or `[0]`. Lines: 1 in types, 0 in core.

Lines of test/reds.txt:
```
test_lists_wanted.wap: the first item of a split text
```

## FAULT: `or=` is not read (2 checks)

```
ob = no
ob or= yes                     # refused: the typing stage reads only kernel forms
ob ||= yes                     # works
```
Spec: keyword.md "`and=` and `or=` assign", operator.md "or= ||=". The discouraged spelling works and the canonical one does
not, with a message about the compiler's inside. Cause: the reader joins `=` to a sign, not to a word. Plain wap:
`ob = ob or yes`. Uses: none. Likely place: `core/parse` where `+=` is joined. Core: 1 to 2 lines (estimate).

Lines of test/reds.txt:
```
test_keyword_wanted.wap: ob
test_keyword_wanted.wap: ob or= yes
```

## FAULT: an event may not be named like a library word (2 checks)

```
on ring { hits += 1 }          # refused: no on takes (function, function)
on bell { hits += 1 }          # works
```
`on open` is refused too. The message says nothing about the name. Spec: signal.md, keyword.md: an event is sent and handled
by its plain name. Cause: `on(event: phrase, …)` in lib/events.wap takes words, but a word that is already a function
(`ring` of lib/pga_draw.wap, `open`) is read as that function; so any new library word can break a program. Likely place:
the choice of `on` in `core/analyze/calls.wap`, or `phrase_text` in `core/parse/atoms.wap`. Uses: `on <name> {` stands in
33 samples. Core: about 3 lines (estimate).

Lines of test/reds.txt:
```
test_keyword_wanted.wap: on ring {1}
test_keyword_wanted.wap: on ring {2}
```

## FAULT: one-line arms need a separator, though other braces do not (2 checks)

```
switch x { 1: 'one' 2: 'two' default: 'many' }    # refused: wap does not lower this form
match x { 1: 'one'; 2: 'two'; _: 'many' }         # works, also with commas or new lines
match 7 { 1 => 'one' _ => 'many' }                # compiles, then stops: no case for _
```
The arrow form is the worst: it compiles and stops at run time. Spec: keyword.md writes both checks so, and `{a:1 b:2}`
needs no commas anywhere else. Cause: a row of `key: value` items parted by blanks is one item for the rules in
`sugar/matching.wap`; maps take such rows apart (`written_fields`, `core/rules/lowering.wap`), arms do not. Uses: none;
every one-line match in samples has `;`. Core: 2 to 4 lines (estimate).

Lines of test/reds.txt:
```
test_keyword_wanted.wap: match mx { 1: 'one' _: 'many' }
test_keyword_wanted.wap: switch sx { 1: 'one' 2: 'two' default: 'many' }
```

## FAULT: a list written in place does not take the function type of the list beside it (2 checks)

```
steps: list<(int) -> int> := [double]
joined = steps + [square]      # refused: no + takes (list<(int) -> int>, list<function>)
joined = steps + square        # works
```
Also refused with a lambda in the list, and with the written list on the left. Spec: list.md "a list on the right
concatenates". Cause: `[square]` is typed alone, as `list<function>`, before `+(a: list<T>, b: list<T>)` could tell it T.
Likely place: `core/analyze/fits.wap` / `calls.wap`. Uses: lists of functions stand in lib; no sample joins one. Core: 3 to
6 lines (estimate).

Lines of test/reds.txt:
```
test_list_join_wanted.wap: a written list of a function joins a list of functions
test_list_join_wanted.wap: joined = steps + [square]
```

## FAULT: a function value with a condition on its parameter takes no numeral (1 check)

```
print(((a: int) => a + 1)(2))       # wap: 3
print(((a: nat) => a + 1)(2))       # refused: no λ takes (function, int)
f(a: nat): int := a + 1             # f(2) works
```
Same for any `type small = int where …`. This is the right-hand side of the check, so it stays red whatever ∈ does. Cause:
the numeral is not proved to be a nat where a function *value* is called (`core/analyze/calls.wap`). Its left side,
`(a∈ℕ) => …`, is a second spelling: ℕ is not defined, no sample writes it, and `a: nat` does the same. Suggest to fix the
call, and drop "a∈ℕ" from operator.md ("element colon") and from the check. Core: 2 to 4 lines (estimate).

Lines of test/reds.txt:
```
test_operator_wanted.wap: a binder a∈ℕ is a: nat
```

## FAULT: a list pattern inside a list pattern fails when the items differ in kind (1 check)

```
match [1, [2, [3]]] { [a, [b, [c]]] => a + b + c; _ => 0 }   # refused: a list pattern fits a list, not int or list<…>
match [[1], [2, 3]] { [[a], [b, c]] => a + b + c; _ => 0 }   # wap: 6
```
Spec: pattern-matching.md "Lists", the page's own example; for `x: list<any>` the pattern is refused too. Cause: the pattern
asks that the item's type *is* a list, where it could test the value. Likely place: `core/analyze/matching.wap`. Uses:
samples match flat lists only. Core: 3 to 6 lines (estimate).

Lines of test/reds.txt:
```
test_pattern_matching_wanted.wap: match [1, [2, [3]]] { [outer, [middle, [inner]]] => outer + middle + inner; _ => 0 }
```

## FAULT: `find` takes only map patterns (1 check)

```
[[1, 2], [3, [1, 5]]] find [1, x]      # refused: nothing defines x
page find {type: "image", src}         # works
```
Spec: pattern-matching.md "find matches a pattern at every depth". Cause: in `sugar/matching.wap`, `find` is a rule for
braces only, `$held find $pattern: Braces`. Uses: samples use `find` 5 times, always with a map. Lines: about 3 in sugar, 0
in core (estimate).

Lines of test/reds.txt:
```
test_pattern_matching_wanted.wap: [[1, 2], [3, [1, 5]]] find [1, x]
```

## FAULT: a block after a call goes to the first parameter, not to the one that takes a block (5 checks)

```
use markup
to_html(p { "hello" })         # refused: no p takes (text)
to_html(p({}) { "hello" })     # wap: <p>hello</p>
```
All five give the expected text once `({})` is written before each block (four tried so; the escaped text tried in
`html{…}`). The same without markup: `tag(set: text = "", content: block)` refuses `tag { "x" }`. Spec: block.md, and the
head of lib/markup.wap promises `div { h1 { "Fruit" } }`. Cause: in `core/rules/lowering.wap` (`call_arguments_lowered`,
`takes_code`) the block's place is counted from the left, parameters with a default included. Idea: a block after a call
belongs to the last parameter. Uses: 20 samples write pages, all as `html{…}`, which works. Core: 3 to 5 lines (estimate).

Lines of test/reds.txt:
```
test_markup_wanted.wap: a list a block ends in is its content in order
test_markup_wanted.wap: a loop in a block makes an element each round
test_markup_wanted.wap: a tag's block is its content
test_markup_wanted.wap: a text is escaped
test_markup_wanted.wap: tags nest by their blocks
```

## FAULT: a block naming `it` is not a function after a method call, nor for `sort` (2 checks)

```
[1, 2].map { it * 10 }                 # refused: nothing defines it
[1, 2].map({ it * 10 })                # wap: [10, 20], nested blocks too
sort(words, {it.length})               # refused: nothing defines it
sort(words, w => w.length)             # works
```
Spec: it.md, lambda.md "`{it.length}` is `x => x.length`". Cause: the place where `it` makes a function is decided in
`core/rules/lowering.wap` (`takes_code`), before types are known: it looks at a called *name* only, so `.map { … }` is
missed. `sort` needs a second repair in the same place: it has two definitions, one taking a function of one parameter (`by`) and one a function of two (`before`). A program with two such definitions fails the same way, and with the first alone it works. Uses: about 80 `.map(`
lines in samples and 480 in lib could use the short form; two samples hold it as a commented-out "todo how?"
(life_idiomatic, life_kotlin_ranges). Core: 3 to 8 lines (estimate).

Lines of test/reds.txt:
```
test_it_wanted.wap: it belongs to the innermost block
test_lambda_wanted.wap: sort by a block of it orders by its value
```

## FAULT: the language server stops, or finds nothing (4 checks)

```
use json
print(unwrapped(parse("f(x)")))    # stops: this value is of another shape than the Node wanted
```
That is what lib/lsp/lsp.wap does. Three causes, one behind the other; no core line is needed for the first two:
1. `use json` brings json's own `parse`, which hides the compiler's (use.md says so). Without `use json`, and with
   `json.parse_json(…)`, `json.to_json(…)` written in full, all four checks stop crashing (tried on a copy).
2. Go to definition and hover then answer `null`: the server looks for `Key(left, :=, right)`, but `parse("a := 1")` gives
   `(Call := a 1)`. pattern-matching.md's `pattern Definition = Key($head, Op.Define, $body)` expects the old shape too.
3. The diagnostic runs `wap compile file`, which is no command: wap takes "compile" for a program. The copy then finds 0
   diagnostics instead of 1. A compile-only command belongs in `wap/extensions/native/commands.wap`.

Uses: the server itself; no wiki page promises it (open-decisions.md, item 8), so the other answer is to drop lib/lsp and its
test. Lines: about 10 in lib/lsp, 5 to 10 for the command, 0 in core (estimate).

Lines of test/reds.txt:
```
test_lsp_wanted.wap: a file that does not compile has a diagnostic
test_lsp_wanted.wap: found = to_json(answer(at_call))
test_lsp_wanted.wap: go to definition finds where a name is defined
test_lsp_wanted.wap: hover shows the definition's line
```

## FORM: named arguments nobody declared are gathered into the map parameter (4 checks)

```
a(href: "/about", class: "quiet") { "about" }      # refused: no a has parameters of these names
a({href: "/about", class: "quiet"}) { "about" }    # works
```
Idea: as extra arguments gather into a last list parameter (argument.md "Gathering"), extra *named* ones gather into a map
parameter, `set: map<text, any>`. The head of lib/markup.wap already promises it. The page check (50) needs more: with
`html({title: "Counter"}) {…}` its button still fails, since `on click {…}` in a plain block finds no `on` taking it. The
same page as `html{ title: "Counter" … }` counts to 2 with a plain variable. Uses: 20 page samples could use it, all
written with `html{…}` today; options of lib/shaders and of web requests are the other candidates. Core: 5 to 8 lines
(estimate).

Lines of test/reds.txt:
```
test_markup_wanted.wap: a handler writes a signal and the page shows it
test_markup_wanted.wap: attributes are named arguments
test_markup_wanted.wap: page = html(title: "Counter") {
test_markup_wanted.wap: press(page, "+1")
```

## FORM: a function broadcasts over the values of a map, and with further arguments (3 checks)

```
square({a: 1.0, b: 2.0})       # refused; square([1.0, 2.0]) gives [1, 4]
log([1, 100], 10)              # refused; log([1.0, 100.0]) works
added(all [1, 2], 10)          # refused; double(all [1, 2]) gives [2, 4]
```
Idea: "wherever an item fits, a list of such items fits too" (operator.md "Broadcasting", also iteration.md, map.md,
all.md). Today it holds for one list and one parameter. Plain wap: `xs.map(x => log(x, 10.0))`;
`for k, v in m { m[k] = v * v }`. Uses: none in samples of these three shapes, though lists broadcast in the graphics
samples. If the count alone decides, this group is DROP, and the three wiki pages lose the map sentence. Core: 4 to 8 lines
(estimate).

Lines of test/reds.txt:
```
test_iteration_wanted.wap: a function of a number given a map maps its values
test_keyword_wanted.wap: added(all [1, 2], 10)
test_operator_wanted.wap: log([1, 100], 10)
```

## FORM: the plural of a field reads it from every item (2 checks)

```
people.names                   # refused: nothing defines names
names of people                # the same
people.map(p => p.name)        # works
```
Idea: a list's plural field, one general rule for both spellings. Spec: operator.md "A plural field reads the field of every
item". Uses: `.map(x => x.field)` stands 13 times in 6 samples and 25 times in lib. Core: 3 to 5 lines, or a rule in an
extension (estimate).

Lines of test/reds.txt:
```
test_operator_wanted.wap: names of people2
test_operator_wanted.wap: people.names
```

## FORM: an elementwise operator between two plain numbers (1 check)

```
print(3 .* 3)                  # refused: no .* takes (int, int)
print([1, 2] .* 3)             # wap: [3, 6]
```
Idea: a function written with `.*` serves numbers and vectors alike. Spec: number.md "applies to a plain number too". Cause:
`types/lists.wap` has list-list, list-value and value-list, but no value-value; adding `.*(a: float, b: float)` in a program
gave 9. Uses: about 13 sample lines use dotted operators, all with a list on one side. Lines: 4 to 5 in types, 0 in core
(estimate).

Lines of test/reds.txt:
```
test_number_wanted.wap: 3 .* 3
```

## FORM: are with a comparison (1 check)

```
all [1, 2, 3] are > 1          # refused: nothing defines are
all [2, 4] are even            # wap: yes      ([3, 3] are 3 and are int work too)
[1, 2, 3].all(x => x > 1)      # works
```
Idea: all.md, "whatever `is` asks, `are` asks of every item"; `3 is > 1` and `xs that are > 1` are refused as well, so one
rule for `is` followed by a comparison serves all three; an arm `> 1 =>` has it already. Uses: none in samples; laws read
better with it. Lines: 2 to 4 in sugar, 0 in core (estimate).

Lines of test/reds.txt:
```
test_iteration_wanted.wap: all are puts the item left of an operator
```

## DROP: meta keys on objects and comments as values (12 checks)

```
p = point{x:1 y:2 @source:"gps"}      # refused: nothing defines source
p.@source                             # refused: wap does not lower this form
use comments                          # refused: no module comments
```
Nothing of it is built: three ways to write a key, three to read it, a fallback, and rules for `#` and `==`. Plain wap: a
field, `source: text`, in the class, or a map beside the object. Uses: none; only a comment in samples/hello/comments.wap
speaks of it. Wiki lines that would go: meta.md "Meta keys on objects" and "Comments as meta", the `meta` row of keyword.md.

Lines of test/reds.txt:
```
test_meta_wanted.wap: a glued @ reads a meta key
test_meta_wanted.wap: a meta key is never a field: # does not count it
test_meta_wanted.wap: a meta key is never a field: == ignores it
test_meta_wanted.wap: a meta key is written as a field is
test_meta_wanted.wap: a meta key read by its name
test_meta_wanted.wap: a meta key written in front of a value
test_meta_wanted.wap: a meta key written inside the literal
test_meta_wanted.wap: p = point{x:1 y:2 @source:"gps"}
test_meta_wanted.wap: p.@source = "manual"
test_meta_wanted.wap: p.source falls back to the meta key @source
test_meta_wanted.wap: under use comments a binding carries its comment
test_meta_wanted.wap: use comments
```

## DROP: phrase heads with several parameters (8 checks)

```
to assign a photo to a contact: contact.image = photo
# refused: after `to` stand a function's name, the words of one parameter, … write any other head with brackets
```
Plain wap, tried: `cents(coin: Coin) := match coin { … }`, `f(a, b) := a + b`. The refusal names it. Heads with one
parameter work (`to kill a Dog: 2`, `to greet a full name: …`). Uses: **none** in samples or lib; the four `to` heads there
have one parameter. By the count this is DROP, but it is the wiki's own showpiece for "matching by type name", so it
deserves a deliberate yes or no. Wiki lines that would go: matching.md, the `to assign` and `to get value of coin in cents`
examples and the first two paragraphs of "The rule". Keeping it: 15 to 25 lines (estimate).
One fault stands beside it: `to plus number a to number b: a+b` gets the unhelpful "no number has parameters of these names".

Lines of test/reds.txt:
```
test_matching_wanted.wap: a phrase head of a type name matches an enum's cases
test_matching_wanted.wap: a phrase head's type words name its parameters: assign a photo to a contact
test_matching_wanted.wap: assign "me.png" to ann
test_matching_wanted.wap: cents = get value of Dime in cents
test_matching_wanted.wap: in each part of a head the last word names the parameter, the words before it its type
test_matching_wanted.wap: to assign a photo to a contact: contact.image = photo
test_matching_wanted.wap: to get value of coin in cents:
test_matching_wanted.wap: to plus number a to number b: a+b
```

## DROP: `each` and `all` as loop words before a colon (5 checks)

```
each [1,2,3]: walked.add(it)          # refused: wap does not lower this form
all numbers > 2: above.add(it)        # refused
for [1,2,3]: walked.add(it)           # works, and each [1,2,3] {walked.add(it)} too
```
A second and third spelling of `for`. Plain wap for the filter, tried: `numbers.filter(x => x > 2)`. Uses: none. Wiki lines
that would go: iteration.md "`each` / `all` as `for`-like forms" and the `all numbers > 2` example.

Lines of test/reds.txt:
```
test_iteration_wanted.wap: all [1,2,3]: walked.add(it)
test_iteration_wanted.wap: all numbers > 2: above.add(it)
test_iteration_wanted.wap: all walks the items a comparison keeps
test_iteration_wanted.wap: each [1,2,3]: walked.add(it)
test_iteration_wanted.wap: each and all walk a list as for does
```

## DROP: `it` and `result` as the value of the line before (4 checks)

```
3 + 4
print(it + 1)                         # refused: nothing defines it
sq(3)
print result                          # refused: nothing defines result
```
Plain wap, tried: `x = 3 + 4; print(x + 1)`. A program would change its meaning when a line is put in between. Uses: none;
`result` is an ordinary variable name in many samples. Wiki lines that would go: it.md "the last [[result]]" and "`It` is the
last result at the top level", result.md, the `result` row of keyword.md.

Lines of test/reds.txt:
```
test_it_wanted.wap: it is the last result at the top level
test_it_wanted.wap: it is the last statement's value
test_it_wanted.wap: last_doubled = it * 2
test_keyword_wanted.wap: result
```

## DROP: round brackets around pairs as a named tuple (3 checks)

```
named = (a:1 b:2 c:3)                 # refused: the typing stage reads only kernel forms
named = {a:1 b:2 c:3}; named.b        # wap: 2
```
`(a:1)` alone is refused the same way, which is why `{a:1} == (a:1)` fails. Uses: none. open-decisions.md already recommends
dropping `{a:1} == (a:1)`. The refusal should name the braces. Wiki lines that would go: pair.md "groups of pairs are named
tuples", map.md "A single entry in braces is a pair".

Lines of test/reds.txt:
```
test_maps_wanted.wap: a single entry in braces is a pair
test_pair_wanted.wap: a group of pairs in round brackets is a named tuple
test_pair_wanted.wap: named = (a:1 b:2 c:3)
```

## DROP: $0 and $1 as parameters (2 checks)

```
f = { $0 + $1 }                       # refused: nothing defines $0
f = (a, b) => a + b; f(2, 3)          # wap: 5
```
Swift's spelling. Uses: none. Wiki line that would go: it.md "`$0`, `$1` … are the positional parameters".

Lines of test/reds.txt:
```
test_it_wanted.wap: $0 and $1 are a block's positional parameters
test_it_wanted.wap: positional = { $0 + $1 }
```

## DROP: `like` between two classes (4 checks)

```
image like photo                      # refused: nothing defines like
area(p: photo | image) := p.width * p.height      # works, 12
class image extends photo { alt: text = "" }      # works too, and so does an untyped p
```
A third way to say what a union and `extends` say. Uses: none. Wiki: the page like.md would go, or shrink to its table of
what a typed parameter takes.

Lines of test/reds.txt:
```
test_like_wanted.wap: a type declared like another stands for it
test_like_wanted.wap: image like photo
test_like_wanted.wap: like changes no value: a thumb kept as a photo is read by its uses
test_like_wanted.wap: thumb like photo
```

## DROP: quoted-code helpers `bracketed` and `separated` (2 checks)

```
bracketed([1, 2], "(") == (1, 2)      # refused: nothing defines bracketed
```
Plain wap: write the code, `data (1, 2)`, `data [1; 2]`. Uses: none in samples; lib has its own `separated` for exact reals, a
clash; the compiler's own source has a few helpers of these names. Wiki line that would go: node.md "`bracketed(items, "(")`
… `separated(list, ";")`".

Lines of test/reds.txt:
```
test_node_wanted.wap: a built list equals the written one: bracketed
test_node_wanted.wap: a built list equals the written one: separated
```

## DROP: percent as a number sign (2 checks)

```
print(10%)                            # refused: no * takes (int, function)
print(50 % of 200)                    # refused
print(200 * 50 / 100)                 # wap: 100
```
`%` is the remainder, so `10%` reads two ways. Uses: none in code; only in texts and CSS. Wiki line that would go: number.md
"`10%` is 1/10 and `50 % of 200` is 100".

Lines of test/reds.txt:
```
test_number_wanted.wap: 10%
test_number_wanted.wap: 50 % of 200
```

## DROP: other spellings of an exact or a short decimal (3 checks)

```
0.3̅ * 3                               # refused: nothing defines ̅
use exact
exact("0.3̅") * 3                      # wap: 1
decimal(1/3)                          # wap: 0.3̅      ((1/3) as decimal is refused)
0.1 + 0.2 ≈ 0.30000000000000004       # wap: yes      (0.1f is refused)
```
The plain forms all work. Uses: none in samples; lib/exact.wap has the function. `f` is C's suffix. Wiki lines that would go:
number.md "A repeating decimal is written with an overline" (keep the text form of exact) and "`1/3 as decimal`".

Lines of test/reds.txt:
```
test_number_wanted.wap: 0.1f + 0.2 ≈ 0.30000000000000004
test_number_wanted.wap: 0.3̅ * 3
test_number_wanted.wap: text((1/3) as decimal)
```

## DROP: a declared int silently cut by /= (2 checks)

```
x: int = 7
x /= 2                                # refused: this gives float, the name holds int
x ÷= 2                                # wap: 3
```
Refusing is right: the same paragraph of number.md says a fraction reaching a declared int is an error, and that `x /= y` is
exactly `x = x / y`. Uses: none. Wiki words that would go: number.md "and an `x: int` keeps a whole number (`x: int = 7; x /= 2`
gives 3)".

Lines of test/reds.txt:
```
test_number_wanted.wap: x7
test_number_wanted.wap: x7 /= 2
```

## DROP: a plain result type read as optional (2 checks)

```
def half(x: int) as int { if x < 0 { return ø }; x / 2 }      # refused: this gives ø, the function says it gives int
half(x: int): int? := if x < 0 then ø else x ÷ 2              # works; half(-1) is missing: yes
```
Guessing `int?` from `int` goes against "refuse, never guess". The refusal should name the line (it prints none) and the fix
`int?`. Uses: none; samples and lib write the `?`. Wiki lines that would go: optional.md "Optional results", the warning.
One fault stands beside it: `def half(x: int): int? { … }` and `… as int? { … }`, the fix itself with `def`, are refused.

Lines of test/reds.txt:
```
test_optional_wanted.wap: a plain result type that can answer ø is read as optional, with a warning
test_optional_wanted.wap: def half(x: int) as int { if x < 0 { return ø }; x / 2 }
```

## DROP: Ruby, Python and English second spellings (9 checks)

| form | wap now | plain wap, tried |
|---|---|---|
| `add 3 to xs` | refused: no Range takes (int, list<int>) | `xs.add(3)` |
| `while dx < 2 do dx += 1 end` | refused: nothing defines do | `while dx < 2 { dx += 1 }` |
| `expect 30 10+20` | refused: no expect takes (int, int) | `test 10+20 == 30` |
| `dict.fromkeys(["a", "b"], 0)` | refused: nothing defines dict | `m = {}; for k in ["a", "b"] { m[k] = 0 }` |
| `set "a" of: held to: 1` | refused: set takes 1 arguments | `held["a"] = 1` |
| `length of characters in "hello"` | refused: no in takes (function, text) | `"hello".length`, also `length of "hello"` |

Six small forms, each its own cause; the checks `dx`, `xs` and "set … of: … to:" only follow from them. Uses: none in samples
or lib. Wiki lines that would go: the rows `do`, `end`, `add … to` and `expect` of keyword.md; `dict.fromkeys` in list.md and
standard-library.md; map.md "The setter reads as a sentence"; operator.md "`length of characters in "hello"` is 5".

Lines of test/reds.txt:
```
test_keyword_wanted.wap: add 3 to xs
test_keyword_wanted.wap: dx
test_keyword_wanted.wap: expect 30 10+20
test_keyword_wanted.wap: while dx < 2 do dx += 1 end
test_keyword_wanted.wap: xs
test_lists_wanted.wap: Python's fromkeys gives each key one value
test_maps_wanted.wap: set "a" of: held to: 1
test_maps_wanted.wap: set … of: … to: writes an entry
test_operator_wanted.wap: length of characters in "hello"
```

## DROP: a and an before a type (1 check)

```
print(3 is an int)                    # refused: (Call an int) is no type
print(3 is int)                       # wap: yes
```
Uses: none; the hits in samples are English sentences. Wiki line that would go: the row "a, an" of keyword.md.

Lines of test/reds.txt:
```
test_keyword_wanted.wap: 3 is an int
```

## DROP: `f each xs` (1 check)

```
length each words                     # refused: no count takes (function, list<text>)
words.map(length)                     # wap: [2, 1]
```
A function of one item broadcasts already, and `map` serves the rest. Uses: none. Wiki lines that would go: Julia.md "`each`
applies any other function to every item", each.md, first paragraph.

Lines of test/reds.txt:
```
test_julia_wanted.wap: each applies a function to every item
```

## DROP: the methods of a class rather than of a value (1 check)

```
Q.methods                             # refused: no methods takes (Type)
Q(1).methods                          # wap: ["sq"]
```
`Q.fields` is refused the same way. Uses: one sample (types/reflection.wap), with a value. Wiki: the row `methods` of
keyword.md would show a value.

Lines of test/reds.txt:
```
test_keyword_wanted.wap: Q.methods
```

## DROP: the list of an event's listeners as a part of its name (1 check)

```
count bell.listeners                  # refused: nothing defines bell
#listeners_of("bell")                 # wap: 2   (after `use events`)
```
Uses: none. This check also needs the event `ring` of the fault above. Wiki line that would go: the row `listeners` of
keyword.md.

Lines of test/reds.txt:
```
test_keyword_wanted.wap: count ring.listeners
```

## DROP: running quoted code (1 check)

```
held = data 6*7
interpret held                        # refused: nothing defines interpret
```
It needs the compiler inside every program that uses it; lib/interpret.warp is the older language's file. Plain wap: a
function, `held() := 6*7`, called with `held()`. Uses: none in samples or lib. Wiki lines that would go: the row `interpret` of
keyword.md, block.md "`interpret x` runs a block fully".

Lines of test/reds.txt:
```
test_keyword_wanted.wap: interpret held_code
```

## DROP: the word value inside an arm (1 check)

```
match [4, 5, 6] { [a, ...rest] => value.length }          # refused: no length takes (function)
match all = [4, 5, 6] { [a, ...rest] => all.length }      # wap: 3
```
A variable's own name works in an arm too. Uses: none; `value` is a common variable name. Wiki words that would go:
pattern-matching.md "the word `value` means it for any subject".

Lines of test/reds.txt:
```
test_pattern_matching_wanted.wap: match [4, 5, 6] { [a, ...rest] => value.length }
```

## DROP: ≈ between a truth value and a number (1 check)

```
yes ≈ 2                               # refused: no ≈ takes (bool, int)
```
The refusal is right. Plain wap: `if 2 { … }`. Uses: none; open-decisions.md recommends the drop. In operator.md the sentence
is already commented out.

Lines of test/reds.txt:
```
test_operator_wanted.wap: yes ≈ 2
```

## DROP: a list on the left of a text (1 check)

```
[1] + " items"                        # refused: no + takes (list<int>, text)
"${[1]} items"                        # wap: [1] items
```
`+` after a list appends: `["a"] + " items"` is `["a", " items"]`, so the check asks for a second meaning. string.md promises
only `text + anything` and `number + text`. Uses: none. No wiki line goes. (`"n=" + [1]`, which string.md does promise, is
refused too: a gap no check here covers.)

Lines of test/reds.txt:
```
test_operator_wanted.wap: a list plus a text shows the list
```

## DROP: a pipe between two functions as a new function (1 check)

```
(squared|plus_one)(3)                 # refused: this gives int, the type made is plus_one or squared
3|squared|plus_one                    # wap: 10
both(x) := plus_one(squared(x))       # wap: 10
```
Between two names `|` is read as "one type or the other". Uses: none in samples or lib. Wiki lines that would go: pipe.md
"`(f|g)(x) := g(f(x))`" and the `printSum := sum|print` example.

Lines of test/reds.txt:
```
test_pipe_wanted.wap: (f|g)(x) is g(f(x))
```

## TEST: `root` is no square root (1 check)

```
2|square|root                         # refused: no | takes (float, function)
2|square|sqrt                         # wap: 2
```
Piping into library words works. `root(f, a, b)` of lib/numeric.wap finds where a function is zero; the square root is
`sqrt`. Corrected line:
`check("piping into the library words: 2|square|sqrt is sqrt(square(2))", 2|square|sqrt, 2.0)`.
pipe.md's `2|square|root` would become `2|square|sqrt`.

Lines of test/reds.txt:
```
test_pipe_wanted.wap: piping into the library words: 2|square|root is root(square(2))
```

## TEST: a list of nodes compared with one node (1 check)

```
pair = data (x: 3)
print([pair.key, pair.value, pair.op, pair.name])     # wap: [x, 3, ":", "x"], just what node.md shows
```
The parts are right. The check compares this list of four nodes with `data [x 3 ":" "x"]`, which is one node, so no `check`
takes the two. Corrected line, tried and green:
`check("a quoted pair's parts: key, value, operator and name", "${[pair.key, pair.value, pair.op, pair.name]}", "[x, 3, \":\", \"x\"]")`

Lines of test/reds.txt:
```
test_node_wanted.wap: a quoted pair's parts: key, value, operator and name
```

## HOST: Polymarket's web service (1 check)

`markets(1)` asks https://gamma-api.polymarket.com. This box's network refuses that address (`CONNECT tunnel failed, response
403`). The program compiles and starts; whether its answer is right I could not see here. The line is marked `[Linux]`, so it
is green on the Mac.

Lines of test/reds.txt:
```
[Linux] test_polymarket.wap: test_polymarket.wap compiled and ran
```
