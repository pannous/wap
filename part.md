# The red checks, rest, part 3 of 3

First file `test_python_wanted.wap`, last file `wap/test_words_wanted.wap`, 119 lines of test/reds.txt at main 834d2dc.
Run on a Linux x86-64 box with the compiler built from that commit. "Uses" are counted without comments, in samples, lib and wap. Every number of lines is an estimate.

| class | groups | checks |
|---|---|---|
| FAULT | 34 | 62 |
| FORM | 3 | 6 |
| DROP | 14 | 31 |
| TEST | 9 | 14 |
| HOST | 2 | 3 |
| GREEN | 1 | 3 |
| all | 63 | 119 |

## What I could not run

- The live feed programs past their first request (no network to those hosts), so 2 checks are judged by their first error only.
- The page in a browser (1 check).
- Nothing here says how the Mac behaves today; test_world.wap may have a second reason there.

New red, not in test/reds.txt: `wap/test_guardrails.wap: boxed-any`.


## FAULT: a false `! Pure` is accepted (1 check)

```wap
shown(n: int): int := { print(n); n }
apply(g: (int) -> int): int ! Pure := g(1)
print(apply(shown))
```
Gives `1` printed by `shown`, then `1`. Expected: refused, because nothing is known of what `g` does ("g's effects are unknown: write them on its type"). So a function that prints passes as pure. This stands first: a false claim is accepted. I did not try whether a proof can be built on it; that should be looked at.
Cause: a call of a function value held in a parameter adds no effect. Likely place: `wap/core/analyze/effects.wap`, where the callees are joined.
Uses: every function taking a function; `! Pure` itself is written in 4 lines of wap's source, in no sample. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a function value it is given is called with effects nothing knows: no Pure is claimed past it
```

## FAULT: `try x = m[key] else y` gives 0 and loses the fallback (1 check)

```wap
inventory = {a: 1}
try item = inventory["b"] else "invalidSelection"
print(item)
```
Gives `0`, silently; `else 7` gives `0` too. Expected `invalidSelection` (wiki/try.md, the page's first example).
`item = try inventory["b"] else "invalidSelection"` is right today. Cause: the assignment stands inside the `try`, so its `else` value goes nowhere. The general reading: `try x = v else y` is `x = try v else y`. Likely place: the try rules in `wap/sugar/`.
Uses: none in samples, lib or wap (a wrong value counts all the same). Core: none, about 1 to 3 lines of sugar (estimate).

Lines of test/reds.txt:
```
test_try_wanted.wap: try … else gives a missing value's fallback to the name
```

## FAULT: `xs.sort!` changes nothing and says nothing (1 check)

```wap
xs = [3, 1, 2]
xs.sort!
print(xs)
```
Gives `[3, 1, 2]`, expected `[1, 2, 3]`. `x = "ab"; x.upper!` and `sort! xs` do nothing either. wiki/mutability.md, block.md and variable.md all say `x.f!` is `x = x.f()`.
Cause: `x!` is only the "unwrap an optional" operator (`wap/types/operators.wap`, `required`), which gives a plain value back unchanged. If the form is not wanted, the least fix is a refusal; saying nothing is the fault.
Uses: none in samples or lib. Core: none, about 3 lines of sugar (estimate).

Lines of test/reds.txt:
```
test_variable_wanted.wap: a method's ! changes the receiver in place
```

## FAULT: a compiled module and its program each hold their own copy of a shared value (1 check)

Three files: `tally.wap` holds `class Tally { n: int }` and `TALLY = Tally(0)`; a compiled module `bumping` uses it and has `bump()` add 1 to `TALLY.n`; the program uses both files, calls `bump()` twice and prints `TALLY.n`.
Gives `0`, expected `2`. The file both use is compiled into each, so there are two `TALLY`.
Likely place: `wap/extensions/wasm/modules.wap` (what a compiled module exports and the program takes over). Extension: about 20 lines (estimate).
Run by hand too: the module's calls answer 1 and 2, the program still reads 0; used as source, `bumping.wap`, it is 2.

Lines of test/reds.txt:
```
wap/test_modules.wap: a compiled module and the program using it share the values of a file both use
```

## FAULT: a list of machine words in an `any` is unequal to the same ints (1 check)

```wap
xs: list<any> = [1 as i64, 2 as i64]
w: any = xs
print(w == [1, 2])
```
Gives `no`, expected `yes`: `1 as i64 == 1` held in `any` is `yes`. The Python test shows the odd "got [1, 2, 3], expected [1, 2, 3]" because Python's ints cross as i64.
Cause: comparing two lists whose items are boxed compares the boxes' kinds. Likely place: the `==` of `any` lists in `wap/types/`. A second, local fix: `python_int` in `lib/native/python.wap` gives an int.
Uses: everything read from Python or C into an `any` list. Core: none; types about 3 lines (estimate).

Lines of test/reds.txt:
```
test_python_wanted.wap: a Python list comes back as a list
```

## FAULT: a Node is unequal to the enum case it names (1 check)

```wap
enum TypeWord { int, float }
written: Node = symbol("int")
print(written == TypeWord.int)
```
Gives `no`, expected `yes`. The test names a decision (bare-kind A) that a case compared with a Node is read as the Node it names. `enum Word { red, green }` with `symbol("red")` gives `no` too, so the clash with the type `int` is not the reason.
Likely place: the conversion chosen for `==` of unlike types, `wap/core/analyze/fits.wap`. Core: about 3 to 8 lines (estimate).

Lines of test/reds.txt:
```
test_variants.wap: a Node equals the case it names
```

## FAULT: `3m` becomes 3 times a variable `m` (1 check)

```wap
use units
m = 4
print(3m)
```
Gives `12`, expected `3m`. wiki/unit.md, line 40: "with `m = 4`, `3m` is three metres", with a note naming the variable. No note is given either.
The test's text must also change: wap writes `3m`, not `3 m`: `check("a glued unit wins over a variable", "${3m}", "3m")`.
Likely place: `phrase_lowered` in `wap/core/rules/lowering.wap` ("a number glued to what follows multiplies it") or `lib/units.wap`. Core: about 3 lines (estimate).

Lines of test/reds.txt:
```
test_unit_wanted.wap: a glued unit wins over a variable
```

## FAULT: a C struct given by value reads rubbish on Linux x86-64 (1 check)

A C function `sum40(struct s40 s)` summing four fields of a 40 byte struct, called from wap with `40⋅byte`. Gives `93925881714525 0`, expected `14 1`.
Cause: `wap/extensions/native/host_words.wap`, near line 133, passes a pointer to a copy. That is the calling rule of ARM (the Mac); on x86-64 a struct over 16 bytes is copied onto the stack. No refusal, just wrong numbers.
Uses: wgpu's callback infos, so GPU programs on Linux. Extension: about 10 to 20 lines (estimate).

Lines of test/reds.txt:
```
[Linux] wap/test_c.wap: a C struct given by value
```

## FAULT: types as values: a list of them, comparing them, reading a computed one (3 checks)

```wap
print([int, text])
print(vector(int, 2 + 1) == vector(int, 3))
append(a: vector(T, m), b: vector(T, n)): vector(T, m + n) := a + b
print(type of append([1], [2, 3]))
```
1. `refused by argument type: Type is a Type(1), and list takes a Type`; expected the list. `a: list<Type> = [int, text]` is refused alike.
2. `no`, expected `yes` (first paragraph of wiki/type.md). `print(vector(int, 2 + 1))` shows `(2 + 1) * int`.
3. The compiler's inner term `+(int, list.item(int, 1, …` , expected `3 * int`. `append([1], [2, 3]) is vector(int, 3)` is `yes`.
Two causes, one idea (a type is an ordinary value): `list` takes only a small Type where wiki/universe.md has letters of any level (1), and a type used as a value is compared and shown as written, not after computing it (2 and 3).
Likely places: the `list` type's own declaration; `type of` and `==` of types in `wap/core/analyze`. Core: about 10 lines (estimate).

Lines of test/reds.txt:
```
test_type_wanted.wap: a result type computed from the arguments' types
test_type_wanted.wap: a type computes: vector(int, 2 + 1) is vector(int, 3)
test_type_wanted.wap: type of a value
```

## FAULT: `type of (1 == 1)` is bool, not Prop (1 check)

`print(type of (1 == 1))` gives `bool`, expected `Prop`: the first example of wiki/universe.md. `p: Prop = 1 == 1` is refused too ("this gives bool, the name holds Prop").
Cause: in a program `==` is read as the yes/no value; only a place wanting a proposition reads the statement, and `type of` wants nothing. This needs one decision: `bool` is also an honest answer, then the wiki line changes to `type of (1 == 1) // bool`. Uses: none. Core if built: about 3 lines (estimate).

Lines of test/reds.txt:
```
test_universe_wanted.wap: the type of a proposition is Prop
```

## FAULT: `version` takes the source text of its argument (3 checks)

```wap
use version
print(version("1.9") < version("1.10.0"))
v = "1.9"
print(version(v))
```
The first stops with `int: "1 is no decimal int` (the quote is taken as part of the version). The second prints an empty line: it took the name `v`, not its value. Expected: yes, 1.9.
And without the `use`, `version 1.9 < version 1.10.0` is refused ("nothing defines 0"), while wiki/use.md says a standard module's words work without it, and `date 2024-03-10` does.
Cause: `version(written: word)` takes a raw word, also in brackets (wiki/dsl.md says so of brackets), and a raw word is only known where the file already has the `use`. A quoted text or a variable in brackets silently read as its spelling is the fault; any function with a `word` or `phrase` parameter has it.
Likely place: `wap/core/pipeline.wap` near line 73 (words of raw parameters); the simplest cure is a second `version(written: text)` that brackets with a text choose. Uses: samples/numbers/versions.wap and laws/kitchensink.wap, both with `use` and unquoted, both right. Core: about 5 lines (estimate).
If the brackets are to stay raw, test_version.wap is wrong instead: `version(1.9) < version(1.10.0)` gives yes today.

Lines of test/reds.txt:
```
test_use_wanted.wap: a missing part of a version is 0
test_use_wanted.wap: versions compare part by part
test_version.wap: test_version.wap compiled and ran
```

## FAULT: a named function inside a function cannot give a function value reading the outer parameter (2 checks)

```wap
boxed(x: int): int := {
	held() := () => x
	held()()
}
print(boxed(1))
```
Refused: "a function value reads this before any value is given to it: boxed(x: int): int := {". Expected `1`.
The page's rule is that a named inner function reads no outer variable, and `held() := x + 1` is refused in exactly those words; the arrow inside slips past that check and gets a sentence that is no help. Either it works (wiki/type.md "untyped and any parameters" as the test cites it) or the clear refusal comes. `held = () => x + 1; held()` works today.
Likely place: `wap/core/analyze/scope.wap`. Uses: none found. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
test_type_wanted.wap: a nested function's value is its own in each instance
test_type_wanted.wap: boxed(x) := {
```

## FAULT: `as int or text` as a result type is refused, `: int or text` works (4 checks)

```wap
either(x: int) as int or text := if x > 0 then x else "neg"
print(either(-1))
```
Refused: "wap does not lower this form". With `:` in place of `as` it prints `neg`. `as int|text`, `as int or error` and the `def … { }` form are refused alike. wiki/return.md promises exactly these lines and Error.md writes `as int or error`.
Cause: `or` binds looser than `as`, so the head falls apart. `wap/sugar/definitions.wap` line 42 already handles this for `:` and `->`; `as` was left out. With brackets it works, `as (int or text)`, and that is what `wap format` writes for the `:` form.
Uses: none of the union with `as`. Core: none, about 2 lines of sugar (estimate).

Lines of test/reds.txt:
```
test_return_wanted.wap: a union result type with or, in a := definition
test_return_wanted.wap: a union result type with or, in a def
test_return_wanted.wap: def either(x) as int or text { if x > 0 { return x }; "neg" }
test_return_wanted.wap: either_short(x) as int or text := if x > 0 then x else "neg"
```

## FAULT: plain arithmetic is said to be able to fail (3 checks)

```wap
wave(x: float): float ! Pure := sin(x)
f(n: nat): nat ! Pure := n + 1
double(x) ! Pure := x * 2
print(double(3))
```
Each is refused: "wave … has Fail via wave → sin", "f … has Fail via f → narrowed(nat …) → raise", "double … has Fail via double → i64". Expected: all pure; wiki/effect.md writes `double` and says the math library is Pure.
Common cause, checked on all three: a check or conversion the compiler itself puts in counts as a possible failure, though it cannot fail here.
For the untyped function nothing calls, the test's own program gets another answer: "nothing calls it and x may be int or float …". Once a call is there, the refusal above comes.
Likely place: `wap/core/analyze/effects.wap` (the `raise` of `narrowed`) and `wap/types/numbers.wap` (`sine_turned`). Uses: every pure function over `nat`. Core: about 5 to 10 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects.wap: a function whose effects are asked early is still computed by a law
wap/test_effects.wap: ! Pure on an untyped function nothing calls is checked at each type its body takes
wap/test_effects_refusals_wanted.wap: the math library is Pure
```

## FAULT: library words show their insides as effects, not what the wiki says they do (3 checks)

```wap
use os
listed() := exec(["echo", "x"])
print(effects of listed)
```
Gives `(State IO FFI Div Fail)`, expected `IO`. Opening an sqlite3 database gives `(State FFI Fail)`, expected `FFI`. `go` and `await` give `(State IO Div Fail)`, expected `Async`; Async is never shown.
Idea: a word standing for a host operation declares its effect, and callers see that and not the wap code behind it, as the table in `types/effects.wap` does for primitives. A claim in the library's own head (`! IO`) could be that declaration.
Expected values need one look: "Fail" is right for `exec` by the page's own words, which the test leaves out.
Uses: `go` 15 lines in samples, `exec` 5 lines in lib. Core: about 5 lines, plus a claim on each word (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a function of a C library brought in with use is FFI
wap/test_effects_refusals_wanted.wap: exec runs a process: IO
wap/test_effects_refusals_wanted.wap: starting and awaiting a task is Async
```

## FAULT: a recursion that ends is called endless (2 checks)

```wap
bits(n: int): int := if n < 2 then 1 else 1 + bits(n ÷ 2)
effects of bits
```
Gives `Div` from a build and from `wap verify`; `gcd` with `@decreasing(b)` gives `(Div Fail)` in both. Expected `Pure`.
wiki/effect.md says two things: a build proves no ending, so `Div` is right there, and `wap verify` proves it. So the test must ask `verified(…)`, not `ran(…)`, and verify must then learn halving under a guard and `@decreasing`, both in the page.
Likely place: the measures of `wap/prove/`. Uses: `@decreasing` none; halving recursions are common in number code. Core: none, prover about 20 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a recursion on a number divided by 2 under a guard ends
wap/test_effects_refusals_wanted.wap: gcd falls in the measure @decreasing names, so it ends
```

## FAULT: an `i32` variable cannot count (1 check)

```wap
i: i32 = 0
i += 1
```
Refused: "this gives int, the name holds i32". The same with `i64` works, and wiki/number.md calls both the machine words. (`x: u32 = 3` is refused as well, where `x: i32 = 3` is not.)
`i = (i + 1) as i32` works; the test's program written so gives `(Div Fail)`.
Likely place: `wap/types/words.wap`, whose operators are written for i64 only. Uses: `: i32` or `: i64` stands in 9 lines of samples and 248 of lib. Core: none, types about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a while stepping a machine word may wrap and run on: Div
```

## FAULT: an error does not say where in the program it happened (3 checks)

```wap
xs = [1, 2]
print xs[5]
```
Prints `this list has no item at this place`, no file or line; `raise "boom"` prints `boom`; `10 ÷ 0` prints `divide by zero`. wiki/Error.md and cli.md ("Build modes") promise file, line and column in the default build.
`wap verify` has the same gap: for `f = line as char` it names `types/texts.wap line 11:26`, the library's line, where the program's `line 2:5` is wanted. It prints that library line for programs using no char at all.
Idea: a failing operation carries the place of the call in the program. The test of `wap check` also needs its line changed to allow the "got it" and "rests on" lines around it.
Uses: every program that fails. This is the group I would build first after the wrong values. Core: about 20 to 40 lines (estimate).

Lines of test/reds.txt:
```
wap/test_cli_wanted.wap: an error in the debug build mode names its file and line
wap/test_raise.wap: a raise names its line and column
wap/test_type_wanted.wap: in debug mode wap check lists the obligations left to the run
```

## FAULT: a variable that changes its type in a loop is refused (2 checks)

```wap
y = 1
for i in 1 to 2 { print "${y}"; y = "c" }
print y
```
Refused: "y is given a value of another type in this loop than it holds before it: give it that type before the loop, or use another name". Expected `1 c c`; wiki/type.md, line 32: "where an if or a loop joins two types, their union". An `if` does it today, and `y: int or text = 1` runs the loop rightly.
In the second check a trait test (`stone(1) is lit`) tries a function holding such a loop and stops with "this calls glow(any) (line ø of ), which wap refuses", where `no` is wanted; with a failing body without the loop the answer is `no`. So that check has a second small fault: this refusal is not caught by the trial.
Likely place: the loop's joining in `wap/core/analyze` (the refusal's own text finds it). If the clear refusal is preferred, the wiki line loses "or a loop", and the trial still has to say `no`. Core: about 10 lines (estimate).

Lines of test/reds.txt:
```
wap/test_traits.wap: a type a generic word's trial cannot type does not do the trait, and the trial leaves no hint
wap/test_type_wanted.wap: a loop that gives a name another type: each round reads what the round before gave it
```

## FAULT: a program may silently replace `True` and `refl` (3 checks)

```wap
True := 0
print True
```
Gives `0`; `refl(): int := 3` is taken too. wiki/function.md, line 177, says both are refused, naming the word.
An enum case `none` is refused, but as "line 1:1: a definition is named by a word, and this name reads as a value …: rename it: ()", with neither the word nor its line.
Idea: one check of a declared name against the language's own words. The list has to come from the types module, not from core. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_overloading_wanted.wap: a program's own case none, a word for ø, is refused, naming none
wap/test_overloading_wanted.wap: a program's own True := 0 replacing the language's word is refused, naming True
wap/test_overloading_wanted.wap: a program's own refl() replacing the language's word is refused, naming refl
```

## FAULT: an `emit` nobody answers (2 checks)

```wap
price(net: float): float := net * (1 + emit tax_rate)
print(price(100.0))
```
Stops with "+: no definition takes these values' types", expected the refusal "no handler for event tax_rate". `saved() := emit stored` with no handler says nothing, expected a warning of the same words (wiki/effect.md, "Effect handlers").
Likely place: `lib/events.wap` and the emit rule. Uses: `emit` in 6 lines of 4 samples; samples/web/page_custom_event.wap relies on an unanswered emit reaching the page, so the warning must not come there. Extension: about 8 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: an emit nobody handles does nothing and warns
wap/test_effects_refusals_wanted.wap: an emit used as a value without a handler is refused
```

## FAULT: `names.upper` is refused where `upper names` works (1 check)

```wap
names = ["a", "b"]
print(upper names)
print(names.upper)
```
The first gives `["A", "B"]`, the second "no upper takes (list<text>)". wiki/string.md, line 121, says they are the same, and `x.f` is `f(x)` everywhere else.
Likely place: the dot call in `wap/core/analyze/calls.wap` does not go over a list's items as the spaced call does. Uses: `.map(word)` stands in 18 lines of samples and 37 of lib, some of which would read better so. Core: about 3 lines (estimate).

Lines of test/reds.txt:
```
test_string_wanted.wap: names.upper is upper names
```

## FAULT: `upper` leaves letters that grow (1 check)

`print("ß".upper)` gives `ß`, expected `SS`; `ŉ` and the ligature `ﬁ` stay as well. wiki/Footguns.md, line 795, promises `STRASSE`.
Cause: the case table maps one letter to one letter. Likely place: `lib/unicode_data.wap` or the types module's `upper`. The special list of Unicode has about 100 entries. Core: none, data plus about 3 lines (estimate).

Lines of test/reds.txt:
```
test_string_wanted.wap: upper knows all of Unicode
```

## FAULT: a list pattern for the rest of a pattern (1 check)

```wap
pattern Run = (Run $first: Node $rest...: Node)
lone(n: Node) as text := match n { Run(first, [Text(word)]) => word; _ => "many" }
```
Refused: "a rest names the items it holds, `...rest`; [(Call Text word)] before `...` is no pattern". Expected: matches where the rest has one item. Two promised forms, a list pattern and a pattern's part, do not go together.
Today: `Run(first, rest) => if #rest == 1 then …` gives the wanted values.
Uses: wap's own source matches lists inside node patterns throughout; no sample does. Likely place: the pattern reading in `wap/core/rules/`. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_modules_wanted.wap: a pattern's rest part is matched by a list pattern
```

## FAULT: a block whose parameter type names the list beside it (1 check)

```wap
all_of(xs: list<T>, f: (x: T where x in xs) -> U): list<U> := xs.map(f)
print(all_of([1, 2, 3], x => x * 2))
```
Refused with an inner sentence: "a definition is named by a word, and this name reads as a value …: rename it: []". Expected `[2, 4, 6]` (wiki/subtype.md, as the test cites it). Without the `where` it works.
The test's program also defines `each`, a word every program has, and is refused for that first; rename it as above.
Uses: none. Likely place: `wap/core/analyze/conditions.wap`. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a block parameter's condition reads the list before it
```

## FAULT: `random bool` (1 check)

`print(random bool)` is refused inside the library ("no map takes (Type, function)", lib/random.wap line 43). Expected yes or no: wiki/random.md, "`random bool` is yes or no".
Cause: `random(T: Type)` goes over an enum's cases, and bool is not one. A `random` for bool in lib/random.wap cures it: `random_below(2) == 1`. Today: `random [yes, no]`. Uses: none. Core: none, library 1 line (estimate).

Lines of test/reds.txt:
```
test_random_wanted.wap: random bool is a bool
```

## FAULT: adding metres to seconds is only found when it runs (1 check)

`use units` and `print(3m + 2s)` compiles, then stops with "DimensionError: 3m + 2s: a length and a duration". wiki/type.md, line 114, says it is refused when the program is compiled; wiki/unit.md, line 67, only says DimensionError.
Cause: every quantity has one type, `Quantity`, its dimension a value inside. The idea in the page is that the unit is part of the type, which is a real piece of work in `lib/units.wap`. Moving the page's sentence to unit.md's wording is the cheap way out. Core: none if the library can say it; not clear that it can (estimate).

Lines of test/reds.txt:
```
wap/test_type_wanted.wap: a unit mismatch is found when compiling
```

## FAULT: the first example of wiki/world.md is refused (1 check)

```wap
use wikipedia
for edit in changes("enwiki").take(5) { print edit.title + " (" + edit.user + ")" }
```
Refused: "edit is any, so .title reads two ways: the entry edit["title"] or the word title(edit)". wiki/world.md shows this line, and `quake.title` for the earthquakes. `edit.user` alone compiles.
Cause: `title(page: Page)` in `lib/markup.wap` counts as a reading of an `any`, though no `Page` can be in a feed. Without a module bringing markup, `m.title` of an `any` works. So bringing in a library changes what a line elsewhere means.
Cure: give feeds a type, an `Edit` and a `Quake` class (samples/world/polymarket_odds.wap already writes `as Market`), or let a feed's items be maps. Library: about 10 lines, no core (estimate).

Lines of test/reds.txt:
```
test_world_wanted.wap: an edit is a map with a title
```

## FAULT: format and apply write brackets nobody needs (2 checks)

`wap format` of `print(square of 3 + "a")` writes `print(((square of 3) + "a"))`, one pair too many, and `wap apply style.wap` turns `if x > 1 { print x }` into `if (x > 1): print x`, expected `if x > 1: print x`.
Common idea: a bracket is written only where leaving it out would read otherwise. Likely place: `wap/core/format.wap`. The first test must also expect today's head: `square(x: int) as int := x * x`.
Uses: everything format and apply touch. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_operators_wanted.wap: format brackets the reading taken inside a call's brackets once
wap/test_usage.sh: apply of style.wap flattens a one-statement if block, the comment kept
```

## FAULT: two fields run together are refused without a useful hint (1 check)

`class Point { x: int y: int }` is refused with "no int has parameters of these names" and five kinds of `int`. Expected the fix `x: int; y: int` (wiki/class.md). The refusal is right, its words are not.
Likely place: the class rules in `wap/sugar/records.wap`. Core: none, about 3 lines of sugar (estimate).

Lines of test/reds.txt:
```
wap/test_records.wap: fields run together are refused, the fix separating them
```

## FAULT: `wap optimize` keeps a `use` nothing needs (2 checks)

A file with `use "helper.wap"` and `print 1`, where nothing of helper is called: optimize changes nothing and says nothing. wiki/cli.md, line 46: it "strips unused functions, constants and uses". Functions and constants work.
Also: `wap optimize app.wap` on the built native wap answers "nothing defines optimize"; the tests reach it only by naming the compiler module, so the command in the page does not exist.
Likely place: beside the optimize code of `wap/extensions/`. Extension: about 8 lines (estimate).

Lines of test/reds.txt:
```
wap/test_optimize_wanted.wap: optimize says each use nothing reaches
wap/test_optimize_wanted.wap: optimize writes the program without it
```

## FAULT: a type given to a function that does not use it, and a second name for Type (2 checks)

```wap
f(a: Type): int := 3
print f(int)
```
Refused: "no f takes ()", so the given type has vanished; expected `3`. With `a: type`, which wiki/operator.md writes, `f(a: type): a -> a := (h: a) => h; print f(int)(3)` is refused too, while `a: Type` works there.
`type kind = Type` is refused: "this gives Type(1), the type name says it gives Type".
Common idea: `type` is another word for `Type`, and a name for a type takes one of any level. Uses: `: type` stands in 9 lines of wap's own rules (as a rule's kind), none in samples or lib. The alias alone would be DROP; the lost argument is a fault. Core: about 5 lines (estimate).

Lines of test/reds.txt:
```
wap/test_operators_wanted.wap: a parameter of kind type takes a type, as one of Type does
wap/test_operators_wanted.wap: a type named after a universe is that universe
```

## FAULT: wap's own source breaks its house rules (7 checks)

`test/wap/test_guardrails.wap` checks the compiler's files, not a program. The counts over what is allowed:
- `in-tree`: 107 files missing from the tree in notes/agents/wap-owner.md; `one-owner`: 47 files no owner row names. Both are one stale document.
- `long-file`: 36 files over 300 lines, the longest `core/analyze/terms.wap` with 1376.
- `copied-growth`: 34 places; `one-fit`: 26 functions; `same-shape`: 22.
- `repeated-code`: none over the allowed number, only an allowance that is now too high; lowering it in `guardrails_allowed.txt` makes the check green.
`boxed-any` is red as well (extensions/markup.wap and schemas.wap) and not in test/reds.txt: a new one.
No user sees any of this, so it stands last. Two cheap steps (the document, the allowance) turn 3 of the 7 green; the others are real tidying.

Lines of test/reds.txt:
```
wap/test_guardrails.wap: copied-growth
wap/test_guardrails.wap: in-tree
wap/test_guardrails.wap: long-file
wap/test_guardrails.wap: one-fit
wap/test_guardrails.wap: one-owner
wap/test_guardrails.wap: repeated-code
wap/test_guardrails.wap: same-shape
```

## FAULT: seven sample programs do not compile (1 check)

The list has this check for the Mac only, because the test box has no samples beside the tree. With them there it is red on Linux too: I compiled all 230 the test covers (without the window, sound, event, server, GPU and native folders).
- `proofs/helpers.wap`: "the emitter has no value layout for the type Real: axiom ==(a: Real, b: Real): bool". A fault: an axiom of a program needs no code.
- `python/numpy_matrix.wap`: "nothing defines tolist …": a numpy object's `a.dot(a)` is read as wap's own `dot`, giving a number. A fault of the same kind as `.title` above: a word of a library is taken where the value is an `any`.
- `modules/javascript.wap`: `use js Math` finds no module js, though wiki/use.md, line 130, promises it.
- `crates/regex_and_sha2.wap` and `modules/rust_crates.wap` want the Rust crates, `modules/packages.wap` a package folder beside the project: old programs, or things the box lacks.
- `errors/errors.wap` is broken on purpose ("expected failure" in its second line), so the check can never be green: the test should leave the folder `errors` out.
Core: about 3 lines for the axiom (estimate); the rest is samples and test.

Lines of test/reds.txt:
```
[Darwin] wap/test_samples.sh: every headless sample compiles
```

## FORM: a function defined as a phrase with several parameters (4 checks)

```wap
to join number a to number b as number: a+b
print(join 1 to 2)
```
Refused: "after `to` stand a function's name, the words of one parameter …"; `to calculate number a, number b as real:` fails with "*'s T is a type". Expected `3`; wiki/return.md calls this the preferred style, wiki/signature.md lists it.
Idea: a type before a name declares a parameter (`int j = 7` works already), and the words between are part of the name.
Uses: `to …` heads with one parameter in 4 lines (samples/hello/phrases.wap, laws/kitchensink.wap); with two parameters none, as they are refused. Counted strictly by uses it would be DROP; I kept it because the page prefers it over all other heads. Today: `join(a: number, b: number) as number := a + b`. Core: none, about 15 to 30 lines of sugar (estimate).

Lines of test/reds.txt:
```
test_return_wanted.wap: a phrase head names its result type after as
test_return_wanted.wap: to calculate number a, number b as real:
test_signature_wanted.wap: a phrase head with types and a result type
test_signature_wanted.wap: to join number a to number b as number: a+b
```

## FORM: `wap --sandbox` (1 check)

`wap --sandbox program.wap` answers "wap: no option --sandbox". Expected: `exec` refused with "capability denied" (wiki/cli.md, "Sandbox").
Idea: the effects of a program are what it may be allowed. The compiler knows them, so a run could refuse IO of a kind before it starts. Uses: a sample cannot use an option; whoever runs a stranger's program needs it, and no plain wap does the same. Extension: about 30 lines, no core (estimate).

Lines of test/reds.txt:
```
wap/test_cli_wanted.wap: wap --sandbox refuses a process
```

## FORM: a warning for a name computed anew at every read (1 check)

```wap
global count = 0
next_id() := { count += 1; count }
id := next_id()
print id
print id
```
A close variant I ran prints 1, then 2, and says nothing. wiki/charged.md, line 114, wants "id runs next_id() at every read; write id = … for one value".
The test's own program is refused first: `count` needs `global` (open-decisions.md, item 3), so it needs that line either way.
Idea: `:=` with an effect behind it and no parameters gets a note. Uses: names defined by a call with `:=` are in 5 lines of samples and 76 of lib; how many have effects I did not count. Extension: about 6 lines (estimate).

Lines of test/reds.txt:
```
wap/test_warning_wanted.wap: a getter whose body has effects gets a got-it warning at its definition (wiki/charged.md)
```

## DROP: a node that points to its parent with `$a` (2 checks)

`x = a{ b: 2; c{ parent=$a } }` is refused ("nothing defines parent"). No sample or library uses it. Plain wap, tried: `x = {b: 2, c: {}}`, `x.c.parent = x`, then `x.c.parent.b` is 2.
Wiki: the section of reference.md from "A node can refer back" to "gives a got-it note naming `@1`".

Lines of test/reds.txt:
```
test_reference_wanted.wap: a node refers back to an enclosing node by name with $
test_reference_wanted.wap: x = a{
```

## DROP: three more ways to ask a value about itself (3 checks)

`dir({a: 1, b: 2})`, `f.name` of a function held in a variable, and `p4.class` are refused. Plain wap, tried: `m.keys` gives `["a", "b"]`; `f.name` works on a function the program defines, by its own name; `type(p4) == Point4` and `p4 is Point4` are yes.
Uses: `.class` none, `dir(` in 4 lines of samples, none on a map, `f.name` of a held function none.
Wiki: reflection.md, `p.class` in line 11, and lines 84 to 92 on a function known only when running.
Beside it, a real fault: `f = function gcd; print(f)` stops with "show: no show takes this value's type".

Lines of test/reds.txt:
```
test_reflection_wanted.wap: dir({a: 1, b: 2})
test_reflection_wanted.wap: f.name
test_reflection_wanted.wap: p4.class == Point4
```

## DROP: `stored_save` and `stored_table` (2 checks)

Nothing defines them, no wiki page names them. Plain wap, tried: `stored users: [User]`, `users.add(User("Ada", 36))`, `users.map(u => u.name)` gives `["Ada", "Bo"]`. Wiki: nothing to remove.

Lines of test/reds.txt:
```
test_storage_wanted.wap: a stored table gives its rows back as instances
test_storage_wanted.wap: stored_save("users", [User("Ada", 36), User("Bo", 20)])
```

## DROP: `use strict` and choosing the level of warnings (4 checks)

`use strict` finds no module, `warning("careful")` is not defined, `--warnings=severe` and `--no-hints` are no options. No sample uses any of them. Today: `warn "careful"` prints and goes on, `raise` stops.
There is no plain wap for the two options, so this is a choice about the tool: if wanted, build all four as one thing, about 25 lines in extensions, none in core (estimate).
Wiki: strict.md whole, "Showing fewer" and "Strict" in warning.md, the words "an error under `use strict`" in async.md, keyword.md and string.md, line 119 of uniscript.md.

Lines of test/reds.txt:
```
test_strict_wanted.wap: under use strict a warning is an error
test_strict_wanted.wap: use strict
wap/test_warning_wanted.wap: --no-hints shows warnings from weak up
wap/test_warning_wanted.wap: --warnings=severe shows only severe warnings
```

## DROP: `3 times "ab"` and `letters of` (2 checks)

Both refused, both unused (`3 times { … }` is used and works). Plain wap, tried: `"ab" * 3` is `ababab`; `"a1 b!".characters.filter(is_letter)` is `["a", "b"]`. Wiki: the ends of string.md lines 118 and 121.

Lines of test/reds.txt:
```
test_string_wanted.wap: 3 times a text repeats it
test_string_wanted.wap: letters of a text are its Unicode letters
```

## DROP: the value of a while loop (1 check)

`v = while i < 3 { i = i + 1 }` is refused with a sentence about types; inside a call it gives ø, expected 3. No program uses it. Plain wap, tried: read `i` after the loop. Wiki: switch.md, line 89. If it goes, the ø inside a call should become a refusal too.

Lines of test/reds.txt:
```
test_switch_wanted.wap: a while loop's value is its last body value
```

## DROP: `0 and "hi"` gives 0 (1 check)

Gives `no`. `and` gives yes or no unless both sides fit, and no page promises the first operand. Already in open-decisions.md, item 8. Plain wap, tried: `if 0 then "hi" else 0` gives 0. Wiki: nothing to remove.

Lines of test/reds.txt:
```
test_truthiness_wanted.wap: and gives its first operand when it is falsy
```

## DROP: type names of other languages (5 checks)

`Int(3)`, `x: unsigned int = 3`, `y: long long = 3` are refused, `Int` with "did you mean int?". No sample, library or wap file uses them (only comments do). Plain wap, tried: `int`, `y: i64 = 3`, `x: u32 = 3 as u32`.
Wiki: type.md lines 234 and 235 up to "shadows them"; unsigned.md, "C's type names".

Lines of test/reds.txt:
```
test_type_wanted.wap: Kotlin's Int is int
test_unsigned_wanted.wap: long long is C's int64
test_unsigned_wanted.wap: unsigned int is C's uint32
test_unsigned_wanted.wap: x: unsigned int = 3
test_unsigned_wanted.wap: y: long long = 3
```

## DROP: `\infinity` for ∞ (1 check)

Refused, as is `∞` itself ("nothing defines ∞"), and `\pi`. No program uses a backslash name. Today `1.0 / 0.0` gives ∞, and an editor can turn `\infinity` into the sign while typing, as it does for Lean. Wiki: unicode.md, "that is \infinity is equivalent" to "`\nat => ℕ`".
Naming `∞` itself would be a one line library constant.

Lines of test/reds.txt:
```
test_unicode_wanted.wap: a backslash name enters its symbol
```

## DROP: `def f(n, i=2) = n + i` and `y:2` (4 checks)

Second spellings of a definition and of an assignment. The first is refused with the right hint ("a function is defined with :="). Plain wap, tried: `def f(n, i=2) := n + i` gives 5 for `f(3)`; `y = 2`. No sample uses either as a statement. Wiki: variable.md line 66 (write `:=`) and the end of line 73.

Lines of test/reds.txt:
```
test_variable_wanted.wap: def f(n, i=2) = n + i
test_variable_wanted.wap: def takes a default parameter
test_variable_wanted.wap: y:2
test_variable_wanted.wap: y:2 at main level binds y
```

## DROP: an event's name as an effect (2 checks)

`effects of price` for a function with `emit tax_rate` gives `(State IO Fail)`, expected `tax_rate`; `! IO, tax_rate` is refused. No sample writes such a claim or asks for it; samples/events/effects.wap only uses the answer. Plain wap, tried: `price(net: float): float ! IO, State, Fail := …` is accepted and gives 120.
Wiki: effect.md, the paragraph "The compiler knows what a function asks for". If effects with names are to be the plan for handlers, this is FORM instead, about 15 lines of core (estimate).

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: a function names the events it emits
wap/test_effects_refusals_wanted.wap: a limit that names the event allows its emit
```

## DROP: the effect Allocation (2 checks)

`pair(a: int, b: int) := [a, b]` gives `Pure`, expected `Allocation`. test_effects.wap itself expects `Pure` for a function building a list, in a green check, so the tests disagree. No program asks for it. open-decisions.md, item 2, recommends Pure.
What wap does today needs no change: expect `"Pure\n3"` in the first test and drop the second line. Wiki: effect.md, the line "**Allocation**".

Lines of test/reds.txt:
```
wap/test_effects.wap: a function changing a list it made itself stays pure
wap/test_effects_refusals_wanted.wap: a list written in a function is Allocation
```

## DROP: `interpret(code)` (1 check)

Nothing defines it; no program calls it (one sample has it in a comment). Plain wap: a block is run by a call, `action()`. Wiki: effect.md, the line "**Eval**"; block.md line 36; charged.md lines 26, 152 and 185; full-evaluation.md.

Lines of test/reds.txt:
```
wap/test_effects_refusals_wanted.wap: running code given at run time is Eval
```

## DROP: `find "b" in: "abc"` (1 check)

Refused ("no find has parameters of these names"), also with `position p =` or `index i =` before it, so nothing silent happens. Not used anywhere. Plain wap, tried: `"abc".find("b")` is 2. Wiki: indexing.md lines 11 to 16.

Lines of test/reds.txt:
```
wap/test_indexing_wanted.wap: an untyped find is an ambiguity error naming both readings
```

## TEST: the test's own names hide words it uses (5 checks)

`enum Expression { number(n: int), … }` and `enum Statement { show(e: Expression), … }` stand in one file with `fibonacci number := …`. The case `number` hides the type, the case `show` meets the library's `show`. Alone, `fibonacci 10` gives 55 and two enums name each other. (open-decisions.md, item 6, recommends renaming.)
Corrected, tried, both green:
```wap
enum Expression { literal(n: int), body(items: list<Statement>) }
enum Statement { shown(e: Expression), assign(name: text, e: Expression) }
check("two enums name each other", body([shown(literal(1))]) is Expression, yes)
```
The fibonacci lines then stay as they are. A small fault remains: with the case `show`, wap says "this function was never placed", an inner error that helps nobody.

Lines of test/reds.txt:
```
test_type_wanted.wap: a parameter named like a type is of that type
test_type_wanted.wap: enum Expression { number(n: int), block(body: list<Statement>) }
test_type_wanted.wap: enum Statement { show(e: Expression), assign(name: text, e: Expression) }
test_type_wanted.wap: fibonacci number := if number < 2 then number else fibonacci(number - 1) + fibonacci(number - 2)
test_type_wanted.wap: two enums name each other
```

## TEST: a variable named `absent` (1 check)

`absent` is another word for ø, so naming a variable so is refused, rightly. Corrected, tried: `missing: int? = ø` and `check("or gives a default for a missing value", missing or 3, 3)`.

Lines of test/reds.txt:
```
test_truthiness_wanted.wap: absent: int? = ø
```

## TEST: the type of `[1/2, 3/4]` (1 check)

wap says `list<float>`, the test wants `list of exact`. `1/2` is a float (0.5) and types are written `list<…>`. Corrected, tried: `"list<float>"`.

Lines of test/reds.txt:
```
test_type_wanted.wap: type reports a list's inferred element type
```

## TEST: a check wanting only the second of two outputs (1 check)

The program without its proved checks is written and its run prints `Pure`; the test also catches what `wap check` says before it. Corrected: `….ends_with("Pure")` around the two outputs, `yes`. (The same two commands run by hand: the module prints `Pure`.)

Lines of test/reds.txt:
```
wap/test_check_wanted.wap: wap check app.wap out.wasm writes the program without the checks the provers proved
```

## TEST: three names for two values (1 check)

Not refused by the build; the run stops with "divmod(17, 5) gives 2 values, not 3", the wiki's own words (multi-value.md, "is an error"), and `core/rules/lowering.wap` line 101 says it is meant so. Corrected: `check("…", ran("call_arity", "…").contains("gives 2 values, not 3"), yes)`.

Lines of test/reds.txt:
```
wap/test_multi_value_wanted.wap: names taking a call's values apart are as many as it gives, or the build refuses
```

## TEST: the wording of two refusals (2 checks)

A call two functions fit equally is refused, naming both: "this reads as a call of each of: …"; the test looks for "is ambiguous". `p: int | text = [1]` is refused: "this gives list<int>, the name holds int or text"; the test looks for "refused by value type".
Corrected: look for `this reads as a call of each of` and for `this gives list<int>, the name holds int or text`.

Lines of test/reds.txt:
```
wap/test_overloading_wanted.wap: a call two functions fit equally is refused as ambiguous, naming both
wap/test_type_wanted.wap: a list is no int or text
```

## TEST: the wording for two vectors of different lengths (1 check)

Refused as "refused by condition: #it == #a", the test wants "refused by argument type". Corrected: `"refused by condition"`.
Note: with `vector(int, n)` the build refuses it, as Dependent.md says; with `vector(number, n)`, the test's own types, only the run does.

Lines of test/reds.txt:
```
wap/test_type_wanted.wap: two vectors of different lengths
```

## TEST: the smallest of a list of Comparable (1 check)

With `xs: Comparable list` the result is known only as a Comparable, which has no `name`, so `.name` is refused. The way to keep the class is a letter, tried, gives Bo:
`smallest(xs: list<T>): T where T is Comparable := (sort xs)#1`.

Lines of test/reds.txt:
```
wap/test_trait_wanted.wap: a parameter asks for a list of values that conform to a trait
```

## TEST: `-7 as i64 % 3` (1 check)

`as` takes all that follows as the type, so this reads `-7 as (i64 % 3)` and is refused. The same holds for `7 as float / 2`; no program writes it. Corrected, tried: `(-7 as i64) % 3 == 2`. The other three checks of the file pass when run apart. If `as` should end at the type's name instead, that is a change of the operator table; the wiki gives no line on it.

Lines of test/reds.txt:
```
wap/test_words_wanted.wap: test_words_wanted.wap compiled and ran
```

## HOST: live feeds need the network (2 checks)

This box may not reach stream.wikimedia.org, earthquake.usgs.gov and gamma-api.polymarket.com (all refused, 403). Both programs compile and stop at the first request. test_world.wap is listed as red everywhere, so on the Mac it may have another reason I cannot see.

Lines of test/reds.txt:
```
[Linux] test_wikipedia.wap: test_wikipedia.wap compiled and ran
test_world.wap: test_world.wap compiled and ran
```

## HOST: the page in a browser (1 check)

The test was skipped ("no browser here"): it needs agent-browser with Chrome for Testing. TODO.md already has the item. The runner reports the line as fixed; that is only the skip.

Lines of test/reds.txt:
```
[Linux] wap/test_playground.sh: the page loads
```

## GREEN: pass now (3 checks)

All three pass in today's run: mustache templates, `return` inside `try`, and test_c.wap reaching its end. The lines can go.

Lines of test/reds.txt:
```
test_template.wap: test_template.wap compiled and ran
test_try_wanted.wap: guarded_sign(n: int): int := {
[Linux] wap/test_c.wap: test_c.wap ran to its end
```
