# Sorted red checks: rest, part 1 of 3

From `test_R_wanted.wap` to `test_interpret_wanted.wap`: 121 lines of `test/reds.txt` at 834d2dc, 39 test files. (The kind `rest` holds 358 lines; the parts hold 121, 118 and 119.)

| class | groups | checks |
|---|---|---|
| FAULT | 19 | 34 |
| FORM | 5 | 20 |
| DROP | 26 | 54 |
| TEST | 4 | 5 |
| GREEN | 1 | 2 |
| HOST | 3 | 6 |
| sum | 58 | 121 |

Every program below was run alone with the compiler built from that commit, on Linux, and all 39 test files were run whole as well: the only lines of the list green there are the 2 under GREEN, and 2 reds are new, `test_dev_wanted.wap: use os` and `test_dev_wanted.wap: rebuilt()` (see the FORM group on `wap app` and `wap dev`). Where a group says "tried today", the plain wap was run too. Could not be judged here: the 6 checks under HOST. The numbers of core lines are estimates, not measured. "Uses" are counts of a text search over samples, lib and wap.

Look first at the first three FAULT groups: they give a wrong value without a word.

## FAULT: a comparison after a spaced call is swallowed as a number (1 check)

    fact(n: int): int := if n < 2 then 1 else n * fact(n - 1)
    print(fact 5 == 120)

- wap gives: `1`, with no word of warning: it runs `fact(5 == 120)`. Likewise `double 3 == 6` is 0, `if double 3 == 6 {…}` takes the wrong branch, and `hex 255 == 255` is `0x1`.
- expected: `yes` (120 == 120).
- cause or idea: An int parameter takes a yes/no as 1 or 0 (`counted`, wap/core/analyze/fits.wap:246), so the argument "still fits" and reaches past the `==`. function.md:17 says a comparison's yes or no ends the argument, but only thinks of lists. General rule: a comparison is never taken as a number by a spaced call. `count xs > 2` (a list) and `sqrt 16 == 4` (a float) already read right. `(fact 5) == 120` works today.
- uses: No sample line writes it, so nothing would change meaning there; but it is what people write first, and it goes wrong silently. This is the most serious group of this part.
- core lines (estimate): 3 to 8

Lines of test/reds.txt:

    test_hex_wanted.wap: a hex value equals its number

## FAULT: an index and a position are mixed up without a word (3 checks)

    tens = [10 20 30]
    print(tens[tens.index_of(20)])
    i: index = "abc".find("b")
    print(i)

- wap gives: `30` and `2`; `tens[tens.index_of(10) + 1]` is `30` too.
- expected: `20`, `1` and `20` (indexing.md:18-22 and the text on declared counts below its table).
- cause or idea: `index_of` and `find` give a plain `int` (wap/types/lists.wap:267, wap/types/texts.wap), and `position` and `index` are only `int where it >= 1` and `int where it >= 0` (wap/types/numbers.wap:146-147), so nothing knows which count a value is. Needs: the finding words give a `position`, and one conversion between the two counts at brackets and declared names. `tens#(tens.index_of(20))` is right today.
- uses: `[… index_of(…)]` or `[… find(…)]` in 2 lib files and 1 wap file (lib/template.wap:85, lib/graphs.wap:168, wap/core/rules/termination.wap:43): each must be read again when this changes.
- core lines (estimate): 5 to 15, the rest in types/

Lines of test/reds.txt:

    test_indexing_wanted.wap: a declared index holds the value counted its way
    test_indexing_wanted.wap: a position meeting brackets is converted to an index
    test_indexing_wanted.wap: arithmetic keeps a position a position

## FAULT: quoted data is counted and indexed as if it were its letters (2 checks)

    colors = data [red green blue]
    print(colors.count)
    print(colors#1)

- wap gives: `39` and `L`; `#(data [cube 3])` is `30`.
- expected: `3`, `red` and `2` (data.md:32-33).
- cause or idea: A Node turns by itself into its inner written form (`LIST([RED, …`) wherever a text is wanted, and `#`, `count` and `#1` are found only for texts. Verified on both checks. Needs `#`, `count` and item reading for a Node beside the other node words (lib/code.wap), and no silent Node-to-text for these words.
- uses: 9 sample lines quote code with `data(…)` (samples/matching/code_templates.wap, pattern_clauses.wap, samples/functions/code_as_data.wap).
- core lines (estimate): 0 (about 5 library lines), if the more exact definition wins over the text one

Lines of test/reds.txt:

    test_charged_wanted.wap: data keeps a call as a list
    test_data_wanted.wap: a word in data is a symbol: data [red green blue]

## FAULT: a constructor named as in JavaScript or Python is silently never run (2 checks)

    class Shouted { name: text; constructor(name) := { self.name = name + "!" } }
    print(Shouted("joe").name)

- wap gives: `joe`; the same for `__init__`, and also for `initialize` and a method named like the class.
- expected: `joe!` (constructor.md:31-34), with a note naming `init`.
- cause or idea: Only `init` is known (wap/sugar/records.wap:47); any other name is an ordinary method, so the code is skipped without a word. Two clean ends: one rule that turns the listed names into `init` with a note, or a refusal saying "write init". The refusal is enough, since no program uses the names. `init(name) := …` works today.
- uses: 0 in samples, lib and wap.
- core lines (estimate): 0 (1 or 2 rule lines in sugar/)

Lines of test/reds.txt:

    test_constructor_wanted.wap: JavaScript's constructor names the init
    test_constructor_wanted.wap: Python's __init__ names the init

## FAULT: two functions that do the same are said to be different (1 check)

    made(n) := (x => x + n)
    print(made(1) == made(1))

- wap gives: `no`.
- expected: `yes`, or a refusal where wap cannot decide (equality.md:12-21).
- cause or idea: Functions held in values are compared as one and the same object. `f == g` of two named functions is refused, which is honest. The smallest right step is to refuse here too; `yes` needs the prover.
- uses: 0 uses.
- core lines (estimate): 1 or 2 for the refusal; the proof is a job for prove/

Lines of test/reds.txt:

    test_equality_wanted.wap: functions are equal when they give equal results for every argument

## FAULT: `is` says no where the type fits (2 checks)

    print(3 is i32)
    print(type(0) is number)

- wap gives: `no` and `no` (`3 is i64` and `3 is byte` say yes, `int is number` and, for `class B extends A`, `B is A` say no).
- expected: `yes` and `yes` (equality.md:8 and 53-57).
- cause or idea: The type test (`type_test_typed`, wap/core/analyze/conditions.wap:187) knows byte and i64 by their conditions but not i32, and a type on the left is compared as a value instead of asked whether it is a subtype.
- uses: 0 sample uses of either form; ` is number` on values works.
- core lines (estimate): 3 to 8

Lines of test/reds.txt:

    test_equality_wanted.wap: an int is of a type it can become
    test_equality_wanted.wap: is between types is the subtype test

## FAULT: setting canvas.width does not make a new canvas (1 check)

    use draw
    canvas.width = 100
    canvas.height = 50
    print(#canvas.pixels)

- wap gives: `307200`; width reads 100 while the pixels are still those of 640 by 480.
- expected: `5000` (graphics.md:30).
- cause or idea: `canvas` is a plain Picture and its fields are simply written (lib/draw.wap:26-37). Needs a setter for a field (`set width of canvas`) in the library, or a compiler hook if a class cannot say it. `canvas(100, 50)` gives 5000 today.
- uses: 1 sample: samples/graphics/window_size.wap (4 lines, two of them commented out).
- core lines (estimate): 0 if a class may define a setter

Lines of test/reds.txt:

    test_draw_wanted.wap: writing canvas.width and canvas.height makes a canvas of that many pixels

## FAULT: `as!` is read as "as not" (4 checks)

    print(300 as! byte)
    print((2 ^ 63) as! i64)

- wap gives: refused: "this gives byte, the type made is (byte) -> False".
- expected: `44` and `-9223372036854775808` (conversion.md:98-107, Footguns.md:358).
- cause or idea: The reader knows no `as!`, so the `!` becomes the "not" of the type. Needs `as!` as an operator that calls the type's own forcing rule. That rule exists for machine words (`wrapped`, wap/types/words.wap:20). Today: `wrapped(2 ^ 63, 64)` and `300 % 256` give the right numbers. All four fail with the same message.
- uses: 0 in samples and lib; the wiki names it as the one way to wrap on purpose.
- core lines (estimate): 1 or 2, plus about 6 lines in types/

Lines of test/reds.txt:

    test_conversion_wanted.wap: as! forces a value by the wanted type's lossy rule: an int wraps into a byte
    test_conversion_wanted.wap: as! wraps 2^63 into an i64
    test_conversion_wanted.wap: as! wraps an int into an i32: 2^31
    test_conversion_wanted.wap: as! wraps an int into an i32: 2^40

## FAULT: a claim `! Pure` on a function without types is refused (2 checks)

    doubled_purely(x): int ! Pure := x * 2
    print(doubled_purely(3))

- wap gives: refused: "this gives float, the function says it gives int" and "this gives text …".
- expected: `6`; effect.md:106 shows this very line and says such a function is checked for every type it is *called* with.
- cause or idea: With a claim, the function is typed for all the types `x * 2` allows; without one (`d(x): int := x * 2`) it is typed for the calls and works. The claim should be checked at the same calls. `doubled_purely(x: int): int ! Pure := …` works today.
- uses: The claim stands in 10 wap files, always with types; 0 samples.
- core lines (estimate): 3 to 6

Lines of test/reds.txt:

    test_effects_wanted.wap: ! Pure stands in the signature after the result type
    test_effects_wanted.wap: doubled_purely(x): int ! Pure := x * 2

## FAULT: an item that is a function cannot be called at once (2 checks)

    fs = []
    for i in 0..3 { fs.add(n => n + i) }
    print(fs#1(0))

- wap gives: refused: "1: int is no function to call".
- expected: `0`.
- cause or idea: After `#1` a glued `(` is read as a call of the number 1. Rule: a literal number is never called, so the call belongs to the item. `(fs#1)(0)` and `fs[0](0)` read well, and the loop part of the check is right today: `[0, 1, 2]`. The block check fails the same way and has a second gap behind it: `code a+1` gives quoted text, not a block that runs (block.md:6); `() => a+1` does the same today.
- uses: 0 in samples in this glued form.
- core lines (estimate): 1 or 2, and 1 rule for `code`

Lines of test/reds.txt:

    test_block_wanted.wap: code before an expression keeps it as a block
    test_charged_wanted.wap: a function made in a loop keeps that iteration's value

## FAULT: a method call without parentheses takes no argument (2 checks)

    grown = [1 2]
    grown.add 4
    print(grown)

- wap gives: refused: "no add takes (list<int>)".
- expected: `[1, 2, 4]` (function.md:68).
- cause or idea: The spaced-call rule works for `f x` but stops at a dot. `xs.map { it * 10 }` and `xs.each { print it }` fail for the same reason (each.md:12, it.md), though `map xs { … }` works. `grown.add(4)` works today.
- uses: 0 sample lines use it yet; every trailing block after `.map`, `.filter` or `.each` would read better.
- core lines (estimate): 3 to 6

Lines of test/reds.txt:

    test_functions_wanted.wap: a method call needs no parentheses
    test_functions_wanted.wap: grown.add 4

## FAULT: a minus before a spaced call is refused (1 check)

    print(-sin 0.0)

- wap gives: refused: "no - takes (function)".
- expected: `-(sin 0.0)`, 0 (call.md:7-12).
- cause or idea: The minus takes the bare word `sin` before the word has taken its argument. `-sin(0.0)` and `-(sin 0.0)` work today.
- uses: 0 sample lines.
- core lines (estimate): 1 to 3

Lines of test/reds.txt:

    test_call_wanted.wap: a minus before a call negates it

## FAULT: a map with number keys cannot be written (2 checks)

    numbered = {1: 2, 3: 4}
    print(numbered[3])

- wap gives: refused: "a map's keys are words or texts"; the test's `{1:2 3:4}` even reads as clock times: "no local_time takes …".
- expected: `4` (SPECIFICATION.md:228 "no restriction on map keys", crystal.md:15).
- cause or idea: Such maps exist: `m: map<int, int> = {}; m[1] = 2` works and is shown as `{1: 2, 3: 4}`, which wap cannot read back. Allow a number as a written key. Without commas `1:2 3:4` also looks like times, so the comma should stay required there: then the test line needs a comma.
- uses: 0 samples write such a map; lib/map.wap's `invert` promises to give one.
- core lines (estimate): 2 to 5

Lines of test/reds.txt:

    test_crystal_wanted.wap: a map with number keys needs no commas
    test_crystal_wanted.wap: numbered = {1:2 3:4}

## FAULT: a field given a value with `:` breaks the class (2 checks)

    class Animal { name: "?" }
    print(Animal().name)

- wap gives: refused: "no Animal takes ()"; the class alone stops the compiler with "the emitter has no value layout for the type ?".
- expected: `?` (class.md:42).
- cause or idea: The text `"?"` is taken as the field's type. One more class rule beside the others (wap/sugar/records.wap `member_as`): a literal after `:` is a default. `name = "?"` and `name: text = "?"` work today.
- uses: 1 sample, commented out as broken (samples/laws/kitchensink.wap:73).
- core lines (estimate): 0 (1 or 2 rule lines in sugar/)

Lines of test/reds.txt:

    test_class_wanted.wap: a field given a value declares its default
    test_class_wanted.wap: class Animal { name: "?" }

## FAULT: a character of a text cannot be replaced in place (2 checks)

    t = "abc"
    t#2 = 'β'
    print(t)

- wap gives: refused: "no set takes (text, text, int)".
- expected: `aβc` (Footguns.md:590, char.md).
- cause or idea: Lists and maps have a `set`, texts have none, and a text itself never changes, so the assignment has to put a new text into the variable. Today: `t = t#1 + "β" + t[2 ..]` or `t.replace("b", "β")`.
- uses: 1 sample, commented out as broken (kitchensink.wap, "a character of a text replaced in place").
- core lines (estimate): 3 to 6

Lines of test/reds.txt:

    test_char_wanted.wap: # sets a character safely
    test_char_wanted.wap: replaced#2 = 'β'

## FAULT: a list of any values cannot be sorted (1 check)

    ys: list<any> = ["b", "a"]
    print(ys.sorted())

- wap gives: stops while running: "sorted: no definition takes these values' types"; `[2, 1]` as `list<any>` too.
- expected: `["a", "b"]`.
- cause or idea: `sorted` is looked up for the type any, which has no order (wap/types/traits.wap). The order should be asked of each held value, as `==` and `is` are. With a known type, `["b", "a"].sorted()` works.
- uses: JSON and feed data arrive as `list<any>` (lib/earthquakes.wap, lib/json.wap).
- core lines (estimate): 0 to 5

Lines of test/reds.txt:

    test_dynamic_wanted.wap: texts held as any sort

## FAULT: `try X except Y` given straight to a function has the wrong type (1 check)

    use test.check
    check("a", try 1/0 except 6, 6)

- wap gives: refused: "no check takes (text, Error or float, int)"; stored first, the value is right (6).
- expected: accepted, as Error.md:91 says.
- cause or idea: It is read as a bare `try` around `1/0 except 6`, and a bare `try` may hold an Error. `try 1/0 else 6` and `1/0 except 6` both pass the same check today. `except` should join `else` in the try rule.
- uses: 0 uses.
- core lines (estimate): 0 or 1

Lines of test/reds.txt:

    test_errors_wanted.wap: try X except Y is the same fallback

## FAULT: characters as a reader sees them have no counting word (1 check)

    print(count graphemes of: "⚠️βć")

- wap gives: refused: "no count takes (function, text)".
- expected: `3` (char.md, "counting characters").
- cause or idea: `count chars of:` and `count bytes of:` work through the list of units `CountUnit` (types module); graphemes is missing from it. `count graphemes of "…"` without the colon, and `"…".graphemes.count`, give 3 today.
- uses: `.graphemes` is used in 1 sample, 2 lib files and 1 wap file.
- core lines (estimate): 0 (1 case and 1 line in types/)

Lines of test/reds.txt:

    test_char_wanted.wap: count graphemes of a text counts the characters a reader sees

## FAULT: a one-line `def` with `global` crashes the compiler (2 checks)

    squared_global = 3
    def read_global(): global squared_global; squared_global*squared_global
    print(read_global())

- wap gives: the compiler stops with its own error, "this list has no item at this place".
- expected: the function, reading the variable at each call.
- cause or idea: The body after `:` ends at the `;`, so it holds only `global x`, a statement without a value, which later stages do not expect. Take the rest of the line as the body, or refuse. With braces it works today and gives 16: `def read_global(){ global squared_global; … }`.
- uses: 0 uses.
- core lines (estimate): 1 to 3

Lines of test/reds.txt:

    test_charged_wanted.wap: global reads the variable as it is when called
    test_charged_wanted.wap: def read_global(): global squared_global; squared_global*squared_global

## FORM: extra arguments gather into a last list (3 checks)

    total(xs: list<int>) := sum(xs)
    print(total 1 2 3)

- wap gives: refused: "no total takes (int, int, int)"; the same for `c(1, 2, 3)` of `use R` and for `say "warn" "a" "b"`.
- expected: `6` (argument.md, "Gathering").
- cause or idea: The mirror of broadcasting: when no definition takes the arguments and the last parameter is a list, the rest go into it. Verified on all three. Today: `total [1 2 3]`.
- uses: lib/R.wap's `c`; `total([1, 2, 3])`, `min([a, b, c])`, `norm([…])`, `normalize([…])`, `play([…])` in samples/matching, samples/text, samples/sound (about 100 sample lines pass a written list; only part of them would change).
- core lines (estimate): 10 to 20 in the choice of definitions

Lines of test/reds.txt:

    test_R_wanted.wap: c gathers its arguments into a list
    test_argument_wanted.wap: extra arguments gather into a last list parameter
    test_argument_wanted.wap: extra texts gather into a last list of texts

## FORM: a parameter typed `data` takes its argument unevaluated (4 checks)

    query(q: data) := q
    asked = query {select: [name age], from: people}

- wap gives: refused: "nothing defines data".
- expected: the map with its bare words as symbols (dsl.md:51-61).
- cause or idea: One of the five ways a word takes its argument; `raw`, `phrase`, `word` and `block` are built (wap/core/parse/raw.wap), so `data` is the missing row. The check that counts `asked.select` also needs the Node words of the FAULT group on quoted data. Today: `query(q: Node) := q` called as `query(data {…})`.
- uses: 9 sample lines and the libraries of rules pass `data(…)` by hand: samples/matching/code_templates.wap, samples/matching/pattern_clauses.wap, samples/functions/code_as_data.wap.
- core lines (estimate): 5 to 10

Lines of test/reds.txt:

    test_dsl_wanted.wap: a data parameter keeps bare words as symbols
    test_dsl_wanted.wap: a data parameter keeps the structure
    test_dsl_wanted.wap: asked = query {select: [name age], from: people}
    test_dsl_wanted.wap: query(q: data) := q

## FORM: running a text or a block as code: `eval` and `interpret` (6 checks)

    print(eval("x*2", with: {x: 5}))

- wap gives: refused: "the typing stage reads only kernel forms"; `use interpret` fails in the library's own old source (lib/interpret.warp:6).
- expected: `10` (evaluation.md:19, full-evaluation.md).
- cause or idea: One missing word, `eval`: a text compiled and run as a program of its own, its names given by `with:`. `interpret` is two library lines on top of it. The compiler already runs beside programs for `parse` (parse.wasm), so the same way is open. `interpret three` for a plain block is only `three()`, which works today.
- uses: samples/laws/kitchensink.wap (2 lines, commented out as broken), lib/interpret.warp.
- core lines (estimate): 0 in core; about 40 to 80 in an extension and the native wap

Lines of test/reds.txt:

    test_charged_wanted.wap: interpret runs a block fully
    test_evaluation_wanted.wap: eval runs its text as a separate program, values given explicitly
    test_interpret_wanted.wap: interpret runs a block fully
    test_interpret_wanted.wap: interpret runs a text as code
    test_interpret_wanted.wap: with: names the values the code sees
    test_interpret_wanted.wap: use interpret

## FORM: `?.` reads a field of a value that may be missing (1 check)

    class P { a: int }
    p: P? = P(1)
    print(p?.a)

- wap gives: refused: "nothing defines ?.".
- expected: `1`, and ø for a missing p (elvis.md:6).
- cause or idea: Step into an optional without unwrapping by hand. Today: `if p == ø then ø else p!.a`.
- uses: No sample writes it; kitchensink.wap lists it as wanted (2 lines), and 22 lines in samples and lib read `x!.y`, some after a test for ø. The weakest of the FORM groups.
- core lines (estimate): 0 to 3 (1 operator row, 1 rule)

Lines of test/reds.txt:

    test_elvis_wanted.wap: ?. reads the property of a value that is there

## FORM: the native wap lacks the options `wap app` and `wap dev` call (6 checks)

    use lib.app.command
    print(page_html("page.wap", ""))

- wap gives: "700000001 is no handle of this run"; the real reason is hidden: `wap --page-steps …` says "no option --page-steps". `wap build` has no `--dev --site` either.
- expected: the page's HTML; the site built and served (cli.md:14-16).
- cause or idea: lib/app/command.wap and lib/dev/command.wap are written against `--page-steps` and `build --dev --site`, which wap/extensions/native does not have. Two faults show on the way: a failed `command(…)` loses its own error message, and a program with `use lib.dev.command` and `use os` that calls `command(…)` is now refused ("reads EPOCH_FIELDS before the statement that gives it its value", lib/time.wap:136). Both show as reds not in the list, `test_dev_wanted.wap: use os` and `test_dev_wanted.wap: rebuilt()`. The web view part (`wap app check`) may need a Mac as well.
- uses: Two commands the wiki promises; samples/web would be shown by both.
- core lines (estimate): 0 in core; about 60 to 120 in the native wap

Lines of test/reds.txt:

    test_app_wanted.wap: a check line's steps are done and the page's text compared
    test_app_wanted.wap: a page is read in the web view
    test_dev_wanted.wap: and the version is served
    test_dev_wanted.wap: the page is answered with the dev script
    test_dev_wanted.wap: the program is built into a version
    test_dev_wanted.wap: the state says the version

## DROP: prepositions as argument labels in a definition's head (8 checks)

    shifted(x, from a, to b) := x + a - b
    print(shifted(1, to: 3, from: 10))

- wap gives: refused: "a parameter is a name, or a name and its type".
- expected: `8`.
- cause or idea: A label with a second, inner name. The label can simply be the name. Tried today: `move(piece, from, to) := piece + from - to; move(1, to: 3, from: 10)` gives 8, in any order; `play(tone, duration)` called with `duration: 2` gives 880; `saved("a", file: "b")` gives ab. (Without parentheses, `move 1 from: 10 to: 3`, named arguments are refused even then: worth a look on its own.)
- uses: 0 heads with a label in samples, lib and wap. Wiki lines that would go: argument.md from line 61 to the end of its `to move piece` example.
- core lines (estimate): 0 (built, it would cost about 10 to 20)

Lines of test/reds.txt:

    test_argument_wanted.wap: after to, a preposition in the head labels an argument
    test_argument_wanted.wap: as labels an argument
    test_argument_wanted.wap: for labels an argument
    test_argument_wanted.wap: labelled arguments come in any order
    test_argument_wanted.wap: play(tone, for duration) := tone * duration
    test_argument_wanted.wap: saved(made, as file) := made + file
    test_argument_wanted.wap: shifted(x, from a, to b) := x + a - b
    test_argument_wanted.wap: to move piece from a to b := piece + a - b

## DROP: joining two functions with `&` or `|` (3 checks)

    doubled(n: int) := n*2
    plus_one(n: int) := n+1
    both := doubled | plus_one

- wap gives: refused: "no | takes (function, function)".
- expected: a function; `both(4)` is 9.
- cause or idea: Tried today: `both(n: int) := n | doubled | plus_one` gives 9. It could come back as one library line, `&(f: (T) -> U, g: (U) -> V): (T) -> V := x => g(f(x))`, which already works in a program for functions with types, but not for the untyped ones of the `&` check.
- uses: 0 in samples; lib has a handful of `x => f(g(x))` that would hardly gain. Wiki: &.md:4-10, assignment.md:8 (second half), charged.md:84.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_ampersand_wanted.wap: & between two functions composes them in reading order
    test_assignment_wanted.wap: := with a pipe of functions binds their composition
    test_assignment_wanted.wap: doubled_plus_one := doubled | plus_one

## DROP: `map &square xs`, the function first (1 check)

    square(x) := x * x
    print(map &square [1 2 3])

- wap gives: refused: "no map takes (function, list<int>)".
- expected: `[1, 4, 9]`.
- cause or idea: Tried today: `square [1 2 3]`, `[1 2 3].map(square)` and `[1 2 3].map(&square)`. The wiki itself says it should rarely be needed.
- uses: 0. Wiki: &.md:15, broadcasting.md:23.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_ampersand_wanted.wap: &f passes a function

## DROP: `fold +` (2 checks)

    total := fold +
    print(total [1 2 3])

- wap gives: refused: "no fold takes (function)".
- expected: `6`.
- cause or idea: Tried today: `sum [1 2 3]` and `[1 2 3].fold(0, (a, b) => a + b)`, both 6.
- uses: 0 for `fold +`; the full `.fold(…)` is in 4 sample and 34 lib files. Wiki: charged.md:81, examples.md:49-52, folding.md:3.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_examples_wanted.wap: fold + makes a sum
    test_examples_wanted.wap: total := fold +

## DROP: R's arrow `x <- 3` (2 checks)

    arrowed <- 3

- wap gives: refused: read as `arrowed < -3`.
- expected: 3.
- cause or idea: Another language's word. Tried today: `arrowed = 3`.
- uses: 0. Wiki: assignment.md:37.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_assignment_wanted.wap: R's <- assigns
    test_assignment_wanted.wap: arrowed <- 3

## DROP: Ruby's `for … end` (2 checks)

    for x in 0..3; rubyish += x; end

- wap gives: refused: "nothing defines x".
- expected: 3.
- cause or idea: Another language's form. Tried today: `for x in 0..3 { rubyish += x }`.
- uses: 0. Wiki: for.md:26.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_for_wanted.wap: Ruby's for … end works too
    test_for_wanted.wap: for x in 0..3; rubyish += x; end

## DROP: `it` beside a named loop variable (2 checks)

    named = 0
    for x in [1, 2] { named += it }

- wap gives: refused: "nothing defines it".
- expected: 3.
- cause or idea: A second name for x. Tried today: `for x in [1, 2] { named += x }` and `for [1, 2] { named += it }`.
- uses: 0. No wiki line promises it (it.md gives `it` only to a loop without a name).
- core lines (estimate): 0

Lines of test/reds.txt:

    test_for_wanted.wap: for x in [1, 2] { named += it }
    test_for_wanted.wap: in for x in xs the variable is also it

## DROP: an English definition, `To square_english a number: return it times it` (2 checks)

    To square_english a number: return it times it
    print(square_english 3)

- wap gives: refused: "nothing defines square_english"; with a small `to`, "nothing defines it".
- expected: 9.
- cause or idea: Tried today: `to square_to x := x*x`.
- uses: 0 in samples. Wiki: function.md:4, code.md:9, matching.md:58, inventions.md:108-123. The wiki leads with this form, so the user should see this one.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_functions_wanted.wap: To square_english a number: return it times it
    test_functions_wanted.wap: an English To definition, as to defines

## DROP: a function defined with `=` (2 checks)

    square_assigned(n)=n*n

- wap gives: refused with a good hint: "a function is defined with :=".
- expected: 9.
- cause or idea: Tried today: `square_assigned(n) := n*n`.
- uses: 0. Wiki: assignment.md:33, function.md:5 and 10, variable.md:27.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_functions_wanted.wap: a definition written with = after a head
    test_functions_wanted.wap: square_assigned(n)=n*n

## DROP: `to` with two bare parameters (1 check)

    to add_to a b := a + b
    print(add_to 1 2)

- wap gives: refused: "no add_to takes (int, int); the nearest: add_to(b)"; the `a` is taken as an article. `x y` instead: "nothing defines x".
- expected: 3.
- cause or idea: `to` takes one parameter. Tried today: `add_to a b := a + b` without the `to` gives 3, and `to square_to x := x*x` gives 9.
- uses: 0 with two. Wiki: assignment.md:13 would say "one parameter".
- core lines (estimate): 0

Lines of test/reds.txt:

    test_functions_wanted.wap: after to a definition head needs no parentheses

## DROP: `new` before a class (1 check)

    class Plain { name: text }
    print((new Plain("joe")).name)

- wap gives: refused: "nothing defines new".
- expected: joe.
- cause or idea: Tried today: `Plain("joe")`. The wiki calls `new` superfluous itself. A hint would be kind.
- uses: 0. Wiki: constructor.md:34, keyword.md:83.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_constructor_wanted.wap: new before a class call builds what the call builds

## DROP: a value turned into a class because the place wants it (3 checks)

    class Base { x: int }
    base_x(a: Base) := a.x
    print(base_x({x: 3}))

- wap gives: refused: "no base_x takes (map<text, int>)"; for lengths `use units` defines no `Length` at all.
- expected: 3; `5m` for `measured(5)`.
- cause or idea: One missing idea, a silent conversion at a place typed by a class; a conversion the program declares itself (`Celsius(n: int) := …`) is not used there either. Tried today: `base_x(Base{x: 3})` and `{x: 3} as Base`, both 3. Written out, it is clearer, and a bare `5` that becomes 5 metres is a guess.
- uses: 0. Wiki: class.md:58-59.
- core lines (estimate): 0 (built, about 5 to 15)

Lines of test/reds.txt:

    test_class_wanted.wap: a conversion to the class fits a place typed by it
    test_class_wanted.wap: a map with all the fields fits a class extending none
    test_class_wanted.wap: measured(d: Length) := d

## DROP: a task waited for without saying so (2 checks)

    use tasks
    awaited: int = go { 9 }

- wap gives: refused: "this gives Task, the name holds int".
- expected: 9.
- cause or idea: Tried today: `awaited: int = await go { tripled(3) }` gives 9. The wiki warns about the silent form anyway.
- uses: 0; 6 samples write `await`. Wiki: async.md:32-33 and 65-67.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_async_wanted.wap: a task put into a place typed as a value is awaited
    test_async_wanted.wap: awaited: int = go { tripled(3) }

## DROP: a channel shared by the whole machine, `channel "chat"` (3 checks)

    use channels
    chat = channel "chat"
    chat.send("hi")

- wap gives: refused: it reads as a list of the word and the text.
- expected: hi.
- cause or idea: A new thing (messages between running programs), not a spelling; nobody uses it. Tried today, within one program: `chat = channel()`, `go { chat.send("hi") }`, `chat.receive()` gives hi. Nothing in plain wap does it between programs.
- uses: 0. Wiki: async.md:105, Footguns.md:163.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_channels_wanted.wap: channel "chat" is the machine-wide channel of that name, listening from its assignment on
    test_channels_wanted.wap: chat = channel "chat"
    test_channels_wanted.wap: chat.send("hi")

## DROP: `?:` as a second spelling of `??` (2 checks)

    missing: int? = ø
    print(missing ?: 1)

- wap gives: refused: "the typing stage reads only kernel forms".
- expected: 1.
- cause or idea: Tried today: `missing ?? 1` gives 1 and a present 3 stays 3. Only the message is poor.
- uses: 0; `??` is in 80 or so lib and sample lines. Wiki: elvis.md:1 and 5, Footguns.md:608.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_elvis_wanted.wap: ?: keeps a value that is there
    test_elvis_wanted.wap: ?: takes the default to the right of an absent value

## DROP: a class's word `similar` behind `~` (1 check)

    class Fuzzy { v: int; similar(other: Fuzzy) := yes }
    print(Fuzzy(1) ~ Fuzzy(2))

- wap gives: refused: "no ~ takes (Fuzzy, Fuzzy)".
- expected: yes.
- cause or idea: Tried today: `~(a: Fuzzy, b: Fuzzy): bool := yes`, the operator defined like `==`.
- uses: 0. Wiki: equality.md:28-29 and the sentence on `similar` and `approximately` below the table.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_equality_wanted.wap: ~ asks the class's similar

## DROP: `x is a number` (1 check)

    print(3 is a number)

- wap gives: refused: "(Call a number) is no type".
- expected: yes.
- cause or idea: Tried today: `3 is number`.
- uses: 1 commented-out sample line. Wiki: equality.md:64, Features.md:98.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_equality_wanted.wap: is a asks the type only

## DROP: a field typed with `as` (1 check)

    class aged { age as int }

- wap gives: refused with the right form named.
- expected: 3 for `aged{age: 3}.age`.
- cause or idea: Tried today: `class aged { age: int }`.
- uses: 0. Wiki: field.md:18.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_fields_wanted.wap: class aged { age as int }

## DROP: `final` (2 checks)

    final kept = 3

- wap gives: refused: "no place to assign".
- expected: 3.
- cause or idea: Another language's word. Tried today: `const kept = 3` and `let kept = 3`.
- uses: 0; `const` is in 4 samples. Wiki: final.md, constant.md:3, mutable.md:16. As an alias it would be one rule line, if the user likes the word.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_final_wanted.wap: a final name reads its value, as a const one does
    test_final_wanted.wap: final kept = 3

## DROP: a block shown only by a colon and indentation (2 checks)

    example:
     field: 1
    print(example.field)

- wap gives: refused: "nothing defines example".
- expected: 1.
- cause or idea: Tried today: `example = {`, `field: 1`, `}` gives 1.
- uses: 0. Wiki: agnostic.md:4-17.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_agnostic_wanted.wap: an indented block after a colon is the braced one
    test_agnostic_wanted.wap: example:

## DROP: an object's fields read by number (1 check)

    class Spot { x: int; y: int }
    print(Spot(2, 3)#1)

- wap gives: refused: "no # takes (Spot, int)".
- expected: 2.
- cause or idea: Tried today: `Spot(2, 3).x`.
- uses: 0. Wiki: class.md:20 and its example.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_class_wanted.wap: an instance built by position reads by position

## DROP: `each` as a value (1 check)

    print(each [1, 2, 3] {it * 10})

- wap gives: refused here; in the test it gives ø, as `each` only runs its block.
- expected: [10, 20, 30].
- cause or idea: A second word for map. Tried today: `map [1, 2, 3] {it * 10}` and `[1, 2, 3].map(x => x * 10)`.
- uses: 0. Wiki: each.md:5-13 (the loop `each xs {print it}` works and stays).
- core lines (estimate): 0

Lines of test/reds.txt:

    test_each_wanted.wap: each used as a value maps

## DROP: a function of a number applied to a map's values (1 check)

    squared(n: int) := n*n
    print(squared({a: 1, b: 2, c: 3}))

- wap gives: refused: "no squared takes (map<text, int>)".
- expected: {a: 1, b: 4, c: 9}.
- cause or idea: The wiki lists it as an open question. Tried today: `{a: 1, b: 2, c: 3}.map_values(squared)` gives {a: 1, b: 4, c: 9}.
- uses: 0. Wiki: the words "and pair values" in all.md:10, inventions.md:174, iteration.md:1.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_broadcasting_wanted.wap: a function of one number broadcasts over a map's values

## DROP: `find "b" in: text` (4 checks)

    position p = find "b" in: "abc"
    print(p)

- wap gives: refused: "no find has parameters of these names".
- expected: 2 (and 1 for `index i = …`).
- cause or idea: Tried today: `position p = "abc".find("b")` gives 2. With `index i = …` that spelling also gives 2, which is wrong and belongs to the FAULT group on index and position: fix that one, then write both lines with `"abc".find("b")`.
- uses: 0 for the `in:` form. Wiki: indexing.md:13-14, respelled.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_indexing_wanted.wap: a wanted index makes find count from 0
    test_indexing_wanted.wap: a wanted position makes find count from 1
    test_indexing_wanted.wap: index i = find "b" in: "abc"
    test_indexing_wanted.wap: position p = find "b" in: "abc"

## DROP: the comment of a piece of quoted data (2 checks)

    settings = data {
    	// how many
    	count: 3
    }
    print(settings#1.comment)

- wap gives: refused: "nothing defines comment".
- expected: how many.
- cause or idea: Comments would have to be kept from the reader on. Tried for lines and columns: `quoted.line` works. A note a program needs can be an entry of its own: `count: {value: 3, note: "how many"}`.
- uses: 1 sample speaks of it in a comment only (samples/hello/comments.wap). Wiki: data.md:51 (its second half) and 54-70.
- core lines (estimate): 0 (built, about 10 to 20)

Lines of test/reds.txt:

    test_data_wanted.wap: quoted data keeps the comment above an entry
    test_data_wanted.wap: quoted data keeps the comment ending an entry's line

## DROP: a computed entry in a plain object (2 checks)

    a = 1; b = 2
    o = {s1: a+b, s2 := a+b}
    print([o.s1, o.s2])

- wap gives: refused with several unrelated messages from the library's own files ("no # takes (int)").
- expected: [3, 3].
- cause or idea: Tried today: a class, `class O { a: int; b: int; s2 := a+b }`, `O(1, 2).s2` is 3. If it goes, wap must still refuse it in one clear sentence.
- uses: 1 sample line, commented out as broken (kitchensink.wap, `settings`). Wiki: charged.md:64 (last sentence) and its section 4.
- core lines (estimate): 0 to 2 for the clear refusal

Lines of test/reds.txt:

    test_charged_wanted.wap: in braces : gives data and := a getter
    test_charged_wanted.wap: o = {s1: a+b, s2 := a+b}

## TEST: operators do not broadcast by themselves (1 check)

    print([1, 2, 3] ÷ 2)

- wap gives: refused, rightly.
- expected: the test wants [0.5, 1.0, 1.5].
- cause or idea: broadcasting.md says "Operators do not broadcast" and gives the dotted form; `÷` also divides whole numbers. Corrected line, green when tried:

    check("a dotted operator works on each item", [1, 2, 3] ./ 2, [0.5, 1.0, 1.5])
- uses: dotted operators in 19 sample files.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_broadcasting_wanted.wap: an operator with no meaning of its own for lists broadcasts

## TEST: the shader test forgets its library (2 checks)

    glow = shader { … vec2f($mouse) … }

- wap gives: refused: "nothing defines $mouse", as `shader` is unknown.
- expected: the text of the block, its comment kept.
- cause or idea: `shader` lives in lib/shaders.wap. Corrected: add the line `use shaders` below `use test.check`; both checks are then green (tried).
- uses: 18 sample files use `shader {`.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_dsl_wanted.wap: a raw block keeps its foreign text verbatim
    test_dsl_wanted.wap: glow = shader {

## TEST: the effects of a function nobody calls (1 check)

    divided(x) := 10/x
    print(effects of divided)

- wap gives: refused: "nothing calls it and x may be int or float: write their types".
- expected: the test wants Fail and Allocation.
- cause or idea: The refusal is right, and a caught failure on whole numbers allocates nothing. Corrected lines, green when tried:

    divided(x: int) := 10/x
    guarded(x: int) := try divided(x) else 0
    check("effects of a function that can fail name Fail, try removes it", [text(effects of divided), text(effects of guarded)], ["Fail", "Pure"])
- uses: 1 sample asks for effects.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_errors_wanted.wap: effects of a function that can fail name Fail, try removes it

## TEST: a law does not stop a running program (1 check)

    square_word(x: i64): i64 := x * x
    law square_word(x) >= 0
    print(try square_word(3037000500) else "violated")

- wap gives: -9223372036709301616.
- expected: the test wants "violated".
- cause or idea: law.md: "a plain run prints no verdict and runs no law", and a law "never stops the program". Corrected line (tried): check the wrapped value,

    check("a law over i64 lets its square wrap in a plain run", "${square_word(3037000500)}", "-9223372036709301616")

Worth its own test: `wap verify` calls this false law "Untested, no values of its binders' types to try", where it should find the counterexample. It accepts nothing false, but it does not warn.
- uses: laws stand in 3 sample and 3 lib files.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_fast_ints_wanted.wap: a law over i64 is violated where the square wraps: square_word(3037000500)

## GREEN: a loop variable named like a type (2 checks)

    class friend{name:text}
    class foe{name:text}
    everyone = 0
    for friend in [foe("Ann"), friend("Bob")]: everyone += 1
    print(everyone)

- wap gives: 2.
- expected: 2.
- cause or idea: Passes alone and in the whole test file: take both lines out of the list.
- uses: for.md:30.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_for_wanted.wap: a loop variable named like a type takes every item
    test_for_wanted.wap: for friend in [foe("Ann"), friend("Bob")]: everyone += 1

## HOST: the earthquake feed needs the internet (2 checks)

    use earthquakes
    print(#quakes_now(2.5))

- wap gives: compiles; then "CONNECT tunnel failed, response 403".
- expected: the day's quakes.
- cause or idea: The test box may not reach earthquake.usgs.gov. The test's first line, "wap does not compile yet", is out of date. Not judged here.
- uses: 1 library.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_earthquakes_wanted.wap: a day's quakes are listed with their place
    test_earthquakes_wanted.wap: the first quake of the feed has a magnitude

## HOST: reading a field back from the graphics card (1 check)

    use draw
    use wgsl
    ones = field(1, 4, 4)
    one(x, y) := 1
    paint([ones: one])
    print(ones(2, 2))

- wap gives: "no libwgpu_native beside wap …".
- expected: 1.0.
- cause or idea: Needs the wgpu-native library and a graphics card (or a software one). Not judged here.
- uses: samples/gpu.
- core lines (estimate): 0

Lines of test/reds.txt:

    test_graphics_wanted.wap: a field drawn on the graphics card is read back on the CPU

## HOST: lines red on a Mac only (3 checks)

    paged = [10 20 30 40]
    print(paged#(2 to 3))
    print(paged#(2…3))

- wap gives: [20, 30] twice; `present: int? = 3` compiles too.
- expected: the same.
- cause or idea: All three are green on this Linux box, as the list says. Whether they are still red on the Mac needs a Mac; as they hold nothing about a system, they are probably out of date.
- core lines (estimate): 0

Lines of test/reds.txt:

    [Darwin] test_elvis_wanted.wap: present: int? = 3
    [Darwin] test_indexing_wanted.wap: a range of positions takes a slice
    [Darwin] test_indexing_wanted.wap: … is a range too

