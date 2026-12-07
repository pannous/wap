# The gaps plan: every place the playground and the samples wait on, closed by example

notes/warp-to-wap.md lists each place where a tour example, a guide or primer snippet or a sample waits on a feature.
This plan is the specification by example for closing them. Each place has its program written as it reads in wap as
designed, under `gaps/`:

- `gaps/samples/<folder>/<file>.wap` is the sample of that path in the samples repository;
- `gaps/playground/{tour,guide,expert,primer}/<name>.wap` is a tour example or the snippets of a guide chapter.

A printed line carries its result as an end comment, a program's value stands on its last line. Each file is a test:
a worker makes it run and compares the output. The library words the programs use are in `lib/`, in plain wap. The
wanted lines of the general mechanisms are in `test/test_block_arguments_wanted.wap`, `test_dynamic_member_wanted.wap`,
`test_named_gathering_wanted.wap`, `test_iterator_wanted.wap`, `test_event_words_wanted.wap`, `test_markup_wanted.wap`,
`test_stored_wanted.wap`, and the green `test/test_shaders.wap`.

The column "today" is what the compiler of the seed `wap-seed.lock` names says of the file, beside this tree's `lib/`,
run on the tree's native wap: **runs** (to its end, exit 0), **compiles** (the run fails or needs a window, a speaker
or a network), **refused** (with the first error).

## The ladder

A gap closes on the lowest rung that says it:

1. a **library function** (with a `block`, `phrase`, `word` or `raw` parameter where the call reads as a phrase:
   wiki/dsl.md), a **class**, an **enum**, an **operator overload**;
2. plain wap in **wap/types** (the language every program gets): proposed below, never a rule;
3. a **sugar rule** for a spelling the wiki gives the language itself;
4. **core**, for a general mechanism only, with three libraries that use it.

## The designs

### Events: `on`, `emit`, one word each

`on(event, handler: block)` hears, `emit(event)` and `emit(event, data)` send. An event is a value, by default an
enum's case, so a program declares its events as it declares any vocabulary; the handler's data is the block's `it`:

```wap
use events
enum Machine { ping, overheat }
on ping { print "pong" }
on overheat { print "too hot: ${it.degrees}" }
emit ping
emit(overheat, {degrees: 97})
```

Libraries declare their events the same way and overload `on` for their enum: `Key` (lib/keys.wap: `on Key.escape { exit }`,
`on key { … it … }`), `Moment` (lib/frames.wap: `on frame {…}`, `on exit {…}`), `PageEvent` (lib/markup.wap: `on click {…}`
inside a tag's block), `every(500ms)` and a clock word (lib/timers.wap: `on every(500ms) {…}`, `at 9:00 {…}`),
`message_from("chat")` (lib/channels.wap). No event word is known to the compiler.

### Signals

`x = signal(0)` is a value whose writes are heard; a later `x = 6` writes it (a value a name's type does not hold goes
to the type's `set`). `on change x { … it … }`, `on set x {…}`, `whenever x > 5 {…}`, `once x == 5 {…}` are calls
with block parameters: the condition is a block too, so it is read again after each write. A derived value is
`total = derived { price * count }`. `stored("visits", 0)` (lib/storage.wap) is the same kind of value, its writes
kept across runs; `table(Person)` is a class's table.

### Markup: tags are functions, a page is a block

```wap
use markup
count = signal(0)
page = html(title: "Counter") {
	h1 { "Counter" }
	p { "n = ${count}" }
	button { on click { count += 1 }; "+1" }
	ul { for fruit in ["apple", "pear"] { li { fruit } } }
	a(href: "/about", class: "quiet") { "about" }
	p { ["Fresh ", b { "pears" }, " today"] }
}
print to_html(page)
```

A tag is a library function whose last parameter is a block; what the block makes, in order, is the tag's content:
the tags called in it, and its value where that is a text, a number or a list. Attributes are named arguments.
A handler is a statement of the block and belongs to the tag it stands in. Loops and conditions are ordinary code.
A block that reads a signal is run again when the signal is written, so only that tag is drawn again. A component is a
function that returns an Element. A route is `get "/hi" { "hello" }`, the request the block's `it`.
Nothing here is markup syntax: the compiler knows no tag.

### Shaders

`shader(wgsl: raw): Shader` keeps a braced WGSL block verbatim (wiki/dsl.md "Raw block"): `glow = shader { … }`.
`paint(glow)`, `paint(glow, width, height)`, and the values a shader reads by `$name` as a map,
`paint(rings, width, height, {channel0: noise})`; `time`, `mouse`, `frame` and `previous` are always among them.
`paint(f, width, height)` of a wap function `f(x, y)` is a library overload that asks f for each pixel; translating f
to WGSL is an extension that changes the speed only. `gpu { … }` and `cpu { … }` (lib/acceleration.wap) say where a
block's heavy maps run. The pointer is `use pointer`: `mouse_x`, `mouse_y`, `mouse_down`, `mouse_wheel`.

### Words that read their own argument

`version 1.10.0` (a `word` parameter), `date 2024-07-01T12:00Z` and `sh ls ~/` (a `phrase` parameter), `at 9:00 {…}`
(a `word`, then a `block`): each is a library function; the reader learns no literal for them.

### Tests in a program

`test square(3) == 9` is the library function `test(passed: bool)` (lib/tests.wap); the run's end prints the summary.

## (a) Every gap

Today, of the 266 programs under `gaps/`: 44 run, 26 compile, 196 are refused.

| part | programs | runs | compiles | refused |
|---|---|---|---|---|
| samples | 169 | 24 | 17 | 128 |
| playground | 97 | 20 | 9 | 68 |

A program that runs gives its pinned output except where its row says otherwise. Each row is one place or one family of
places; the per-file list is at the end.

### Language, numbers, objects, text, modules (samples)

| place | the wap written (the telling line) | mechanism | lib file | today |
|---|---|---|---|---|
| advanced/neural_net.wap | `use matrix; hidden_weights = random_matrix(INPUTS, HIDDEN)`; `hidden, output = forward(input)`; `for (input, target) in examples { … }` | lib function (matrix words) + sugar rule (a for head is an assignment target; several values assigned) | lib/matrix.wap | refused: no place to assign `(input, target)` |
| advanced/self_parser.wap | `shown(code: Node): text := match code { Key(left, op, right) => "(${op} …)"; _ => text(code) }` | CORE (parse gives the Node enum; enum-case patterns on it) | | compiles, run fails (parse gives the text back) |
| algorithms/swap_sort.wap | `A[i], A[j] = A[j], A[i]` | sugar rule (several values assigned, items as targets) | | refused: a list's items are of one type |
| errors/try_failed_json.wap | `settings = try parse("{ not json") else {theme: "light"}; settings.theme` | CORE (a field read on a dynamic value goes to its `#(x, name)`) | lib/json.wap | refused: nothing defines theme … of any |
| functions/block_arguments.wap | `repeats 3 { … }`; `3 times { … }`; `twice(body: block) := 2 times body` | block parameter + operator overload (times, wap/types proposal) | wap/types (proposal) | refused: `3 times {` a list's items are of one type |
| functions/functions.wap | `square := it * it`; `square(all numbers).filter(x => x > 5)`; `… \| filter(_, x => x > 5) \| sum`; `increment := plus(1, _)`; `nonlocal count` | CORE (broadcasting with all); the rest plain | | refused: `square(all numbers)` not lowered |
| functions/queens.wap | `is_safe(queens: list<int>, row: int, col: int): bool := …`; `place(n times [0], 0, n)` | operator overload (times of a list, wap/types proposal) | wap/types (proposal) | refused: `n times [0]` gives function |
| functions/list_overloads.wap | `play(xs: notes) := "playing ${count xs} notes"`; `total(xs: ints) := sum xs` | CORE (a plural type word is the list of its type) + type aliases ints, texts (wap/types proposal) | wap/types (proposal) | refused: no # takes (notes) |
| functions/code_as_data.wap | `simplify(code) := match code { data($a + 0) => a … }` | CORE (code patterns, parse as Node) | | refused: `data($a + 0)` unknown |
| functions/warp_reads_warp.wap | `data($a + $b) => evaluate(a, bindings) + evaluate(b, bindings)` | CORE (code patterns, parse as Node) | | refused |
| functions/y_combinator.wap | unchanged: `half(f: function) := x => f(v => x(x)(v))` | drop candidate | | refused: no * takes (int, ø) |
| golf/arabic-to-roman.wap | `symbols = [(1000, "M"), (900, "CM"), …]; for (value, symbol) in symbols { … }` | plain list of pairs + sugar rule (for head as target) | | refused: no place to assign |
| golf/arabic-to-roman.short.wap | `for (v,s) in [(1000,"M"),…]: while n>=v: {r+=s;n-=v}` | same | | refused: no place to assign |
| golf/quine.wap | `print format(template, [newline, …, quote, template, quote, newline])` | lib function | lib/text.wap | runs |
| hello/phrases.wap | `class full name { … }`; `to greet a full name: …`; `(render "hello") as pdf` | sugar rule (to-phrases, wiki/matching.md) + drop candidate (multi-word class names) | | refused: `class full name` |
| hello/natural.wap | `result = (numbers where it > 0).sort(by: it => abs(it)).slice(0, 10)` | operator overload with a block operand (where, wap/types proposal) | wap/types (proposal) | refused: where not lowered |
| objects/references.wap | `use tests; test ours.balance == mine.balance; backup = copy(mine)` | lib function (test) + CORE (copy of an instance: one generic copy over any class) | lib/tests.wap | refused: no copy takes (Account) |
| types/polymorphism.wap | `use tests; test combine(1.1, 2.2) == 3.3` | lib function | lib/tests.wap | runs |
| types/return_polymorphism2.wap | `use tests; test oki2 == "Integer 2"` | lib function | lib/tests.wap | runs |
| types/return_polymorphism.wap | `sample(): int := 7; sample(): text := "seven"; "hi " + (sample() as text)` | plain (variants by result type, with their parentheses) | | runs |
| types/types.wap | `class Person { … email: text? = ø }; enum Color { red, green, blue, rgb(r: int, g: int, b: int) }; class Stack<T> { … }; type Predicate<T> = T -> bool` | class / enum (plain) | | refused: a refusal inside types/host.wap (a compiler bug on this file) |
| types/pattern_types.wap | `pattern Pair = [$a: int, $b: int]; area(r: Pair) := r.a * r.b` | CORE (named patterns as types) | | refused: no area takes (list<int>) |
| types/reflection.wap | `p.fields`, `p.methods`, `area.params`, `area.signature`, `area.body` | CORE (reflection words) | | refused: nothing defines methods |
| lists/typed_lists.wap | `scores: ints = [90, 75]`; `mixed: list<any> = [1]`; `line = 5 times "-="` | type alias + operator overload (wap/types proposal) | wap/types (proposal) | refused: this gives list<int>, the name holds ints |
| lists/dot.wap | `use matrix; xs = float[n]; d1 = xs ∘ ys` | operator overload (∘) + overload of # for a type (wap/types proposal) | lib/matrix.wap, wap/types (proposal) | refused: no # takes (Type, int) |
| loops/game_of_life.wap | `global grid: list<bool> = (width * height) times [no]`; `for (dx, dy) in [(1, 0), …]` | sugar rule (for head as target) + times | | refused: no place to assign |
| loops/life_kotlin_ranges.wap | `for (r, c) in [(0, 1), …] {` | sugar rule (for head as target) | | refused: no place to assign |
| loops/iterators.wap | `class Countdown { n: int; next() := … }; for x in Countdown(3) { print x }` | CORE (a for loop over any value with next(), until ø) | | refused: no # takes (Countdown) |
| matching/code_templates.wap | `data($a - $b) => data($b - $a)`; `rules { … }` | CORE (code patterns and templates) | | refused |
| matching/matching.wap | `0 to 12 => …; Saturday \| Sunday => …; i: int => …; [first, ...rest] => …; {status: 301 \| 302} => …` | sugar rule (match arms are patterns, wiki/pattern-matching.md) | | refused |
| matching/pattern_clauses.wap | `fib(0) := 0; fib(n) := …; total([first, ...rest]) := …` | sugar rule (clauses lower to one match) | | refused: a parameter is a name |
| matching/pattern_values.wap | `page find {type: "image", src}` | sugar rule (find / replace with patterns) | | refused |
| matching/text_patterns.wap | `"0x" + h: hex => from_base(h, 16)` | sugar rule (text patterns) | | refused |
| matching/tree_patterns.wap | `pattern Tagged = ["tag", $label, ..]`; `page replace {…} with {…}` | sugar rule (patterns) | | refused |
| conditions/control_flow.wap | `n if n < 0 => "negative"` | sugar rule (guards in match arms) | | refused: matches literals, names and _ so far |
| objects/data_structures.wap | `colors = data [red green blue]`; `mixed = data [1 "two" three 4.0]` | CORE (data keeps words as symbols) | | refused |
| objects/json_parser.wap | `obj: map<text, any> = {}`; `parse_json(source: text): any`; `print parsed.name` | CORE (field read on a dynamic value); the parser itself plain | | refused: nothing defines name … of any |
| objects/mixins.wap | `mixin Walker { steps: int = 0; walk() := name + " walks" }; class Duck with Walker, Swimmer { name: text }` | sugar rule (mixin: its fields and methods copied into the class) | | refused |
| numbers/bits.wap | `use bits; print binary(5)`; `0b101 + 1`; `7 modulo 3`; `3 is not 4` | lib function (binary) + CORE (reader: 0b literals) + alias rows (modulo, is not) | lib/bits.wap | refused: 0b101 |
| numbers/dates.wap | `use time; noon = date 2024-07-01T12:00Z`; `leap_day = date 2024-02-29`; `zoned(date(2030-07-01T09:30), "America/New_York")` | phrase parameter; zoned, fields (.year, .weekday, .day_of_year) and spaced units `1 hour` are library work left | lib/time.wap | refused: `1 hour + 30 minutes` (spaced unit); `date …` itself runs |
| numbers/factorial.wap | `postfix operator !(n: int) := factorial(n); test factorial(1000) > 10 ^ 2500; 5!` | operator overload (a program's overload for int beats the generic unwrap) + CORE (unbounded ints) | lib/tests.wap | refused: ! takes these types already |
| numbers/hyperreals.wap | `print ε < 0.0001; print ω - 1000 < ω` | operator overload (compare of a Hyperreal with a float) | lib/hyperreal.wap | runs |
| numbers/measurements.wap | `use units; use uncertain; use measured; length = 6.0m ± 0.3m; area.certainly_above(10 * 1m²)` | operator overload (± of quantities) + class Measured + methods | lib/measured.wap (new), lib/uncertain.wap | runs |
| numbers/power.wap | `print [2⁻¹, 2⁰, 2¹, …, 2¹⁰]; use tests; test pow(2, 10) == 2 ^ 10` | CORE (reader: a superscript run is a power) + lib function (test) | lib/tests.wap | refused: superscripts not lowered |
| numbers/sin.wap | `sine(angle: float): float := { x = angle % τ; if x >= π { x = x - τ } … }` | plain function | wap/types (proposal: % of floats, τ) | refused: τ unknown |
| numbers/sine.wap | `sine(angle: float): float := { if angle < 0 { return -sine(-angle) } … }; sine(π / 2) ≈ 1` | plain function | wap/types (proposal) | refused: τ unknown |
| numbers/versions.wap | `use version; print version 1.2.3 < version 1.10.0` | word parameter + operator overload | lib/version.wap | runs |
| text/calculator.wap | `parse_expr(): float := …; apply(name: text, arg: float): float; raise "Unknown function: " + name` | plain functions | wap/types (proposal: % of floats) | refused: no % takes (float, float) |
| text/uniscript_text.wap | `use uniscript; print uniscript("<:alpha/> <:fracture A/> <:infinity/>")`; `"${entity("alpha")} + ${entity("beta")}"` | lib function + class Style | lib/uniscript.wap | runs |
| system/unix_commands.wap | `use shell; count(ls("~"))`; `(sh uname -s)#1`; `profile = "~/.profile"` | lib function + phrase parameter (sh) | lib/shell.wap | runs |
| world/polymarket_odds.wap, world/strong_quakes.wap, world/wikipedia_edits.wap | `market.question`; `quake.title`; `edit.bot` | CORE (field read on a dynamic value) | | refused: nothing defines … of any |
| physics/usd_bodies.wap, physics/usd_collisions.wap | `b = Body{ name: w#2, … }`; `World{ bodies: bodies, … }` | class (brace construction glued to the name) | | refused: line 170 `w.bodies` nothing defines bodies … of World (typing) |
| modules/ask_claude.wap | `use agent; summary = try agent("Summarize …: ${notes}") else "no answer …"` | lib function; typed answers `agent("33/3", int)` take the type as a value | lib/agent.wap (new) | runs (answers the fallback without a key) |
| native/fib.wap, native/structs.wap, native/uses.wap | `@primitive; fib(n: i64) as i64 := …; fib 30` | extension (primitive files; a numeral takes the sized int type its parameter names) | | refused: no fib takes (int) |
| native/arguments.wap, native/files.wap | `arg_count()`, `arg(i)`; `write_file`, `read_file` | host (words of a primitive program) | | refused |
| native/c_calls.wap, modules/test_ffi_extended.wap | `import (getenv, strlen) from "c"`; `import strcmp from "c"` | extension (named foreign imports, wiki/effects.md) | | refused |
| modules/rust_crates.wap, crates/regex_and_sha2.wap | `use cargo strsim`; `use crate "regex@1"` | host (crates as wasm modules) | | refused |
| modules/javascript.wap | `use js Math` | host (browser) | | refused |
| modules/packages.wap | `use "../../packages/colors/colors.wap"` | host (the package folder is not beside the project) | | refused: cannot read |
| python/numpy_matrix.wap, python/python_modules.wap | `use python numpy` | host | | refused |
| wasm/component_reflection.wap, wasm/wasm_interop.wap | `use wasm rust_demo.wasm as demo`; `use { memory, table } from "env"` | host / extension | | refused |
| errors/errors.wap | unchanged: deliberate parse errors | expected failure | | refused, as meant |

### Events, signals, timers, tasks, storage, sound (samples)

| place | the wap written (the telling line) | mechanism | lib file | today |
|---|---|---|---|---|
| samples/events/effects.wap | `enum Ask { tax_rate }; price(net: float): float := net * (1 + emit tax_rate); on tax_rate { 0.2 }` | enum + lib function (emit gives the last handler's value); `effects of f` stays the language's reflection | lib/events.wap | runs (price 120, basket 36; `effects of price` lists State IO Div Fail) |
| samples/events/ticks.wap | `global ticks = 0; on every(200ms) { ticks += 1; … }` | lib function + block parameter | lib/timers.wap | runs (tick 1..3) |
| samples/signals/signal_fields.wap | `class Person { name: text; age: Signal }; watch(p: Person) := on change p.age { print "age now ${it}" }` | class + block parameter; the handler's `it` is the value written | lib/signals.wap | refused: a block reading `it` where `on` has a block overload and a function overload ("nothing defines this name") |
| samples/tasks/async.wap | `user = go { fetch_user(7) }; print await_all(jobs); await_any([slow, quick]); parallel([1, 2, 3], square); counted = after { done } { count }; global done = no` | lib functions + block parameters (go, after), `shared` is `global` | lib/tasks.wap, lib/channels.wap | runs |
| samples/tasks/parallel_let.wap | `left, right = await_all [go { sum_from(depth - 1, x * 2) }, go { sum_from(depth - 1, x * 2 + 1) }]` | lib function; taking the list apart is the language's multi-value assignment (sugar) | lib/tasks.wap | refused: `a, b = list` ("nothing defines this name") |
| samples/tasks/threads.wap | `a = go { work(500ms) }; total = await(a) + await(b) + await(c); hits = int[1]` | lib functions; `int[n]` an overload of # for a type (wap/types) | lib/tasks.wap | refused: no # takes (Type, int) |
| samples/storage/store.wap | `a = stored("a", 1); a += 1; print a` | class Stored with get/set (a value whose writes persist) | lib/storage.wap | compiles, run failed: `a += 1` on a value read through its type's get (signals fail the same way) |
| samples/storage/orm.wap | `people = table(Person); people.add(Person("Ann", 7)); grown = people where it.age > 18; people.row(bo); people.save(bo)` | class Table + lib functions; `where` an overload for Table | lib/storage.wap | refused: `bo.team = climbers` on a row read from a list<any> ("reached the emitter unbound") |
| samples/storage/orm_transaction.wap | `transfer(amount: int) := transaction { al.balance -= amount; … accounts.save(al) }` | block parameter (transaction) + class Table | lib/storage.wap | refused: a definition whose body is a call with a block (`f(x) := transaction { … }`) reads the block as a class body |
| samples/storage/orm_units.wap | `class Run { distance: km; note: text; climb: m? }; runs = table(Run); runs where it.distance > 5km` | class Table; unit-typed fields are the language's (wiki/unit.md) | lib/storage.wap, lib/units.wap | refused: a field typed by a unit takes no Quantity (`Run(5km, …)`) |
| samples/clustering/emeans.wap | `on Key.escape { exit() }; on Key.space { round_number += 1; new_round() }` | enum Key + overload of on | lib/keys.wap, lib/frames.wap | refused: `painting_headless_frame` is defined nowhere in lib/ (host word of the frames) |
| samples/sound/filters.wap | `wave_shape = sawtooth; filter = Filter.lowpass; play([A2, C3, E3, A3], beat(1/2)); play(chord(A3, minor), bar(1))` | enums Wave, Filter; settings are the module's globals | lib/sound.wap | refused: `minor` is a case of ChordKind and Scale though chord expects a ChordKind (names from the expected type) |
| samples/sound/signal_graph.wap | `delay_time = beat(3/8); play(chord(A3, minor), bar(1))` | as filters.wap | lib/sound.wap | refused: the same bare enum case |
| samples/sound/hum_blocks.wap | `hum(block: list<float>, t: float) := for i in 1 to #block { block#i = … }; play(hum, 3s)` | lib overload of play for a block-filling function | lib/sound.wap | runs |
| samples/sound/stereo_sound.wap | `two_tones(left: list<float>, right: list<float>, t: float) := { … }; play(two_tones, 3s)` | lib overload of play (two blocks: stereo); `linear` dropped | lib/sound.wap | runs |
| samples/sound/music.wap | `play [C4, D4, E4, F4, G4]; play(220Hz, 300ms, square); play "c4 e4 g4 [c4 g4]"` | lib function; music as data is the text notation play reads already | lib/sound.wap | runs (plays past the 5 s check limit, no player in the box) |
| samples/sound/rhythm.wap | `play([C4, E4, G4, B4.flat], beat(1/2)); play(F3.sharp + A3 + C4.sharp, beat(1)); play(A3 + C4 + E4, beats(2))` | lib functions sharp, flat (a method of Note) | lib/sound.wap | compiles, run failed: a list<Note> does not reach pitches_of(list<any>) at run time |
| samples/sound/sound_features.wap | `print help(sound); for word in dir(sound) { print help(word); print word.definition }` | extension: a module as a value with its words and their comments (reflection, wiki/reflection.md) | — | refused: nothing defines help |
| samples/sound/sound_kick_samples.wap | `save(sound, "kick.wav"); kick = sample("kick.wav"); play(kick, 2)` | lib functions; paths are texts | lib/sound.wap | compiles, run failed: pitches_of of a list<Note> |
| samples/sound/sound_patterns.wap | `offbeat() := play([rest, G4, rest, G4 ~ 1/2, G4 ~ 1/2], beat(1)); bass_voice = live_loop 4 { bass() }` | operator overload ~ (tie), rest a nullary word, block parameter (live_loop) | lib/sound.wap | compiles, run failed: show of a step in a list<any> |
| samples/sound/sound_pipes.wap | `osc(C4, 1s, saw) \| lowpass(900) \| delay(0.25) \| out; hall = bus() \| reverb(0.5); osc(C4, 0.5s) \| hall` | class Stage + operator overload \| (signal \| stage, bus \| stage, signal \| bus) | lib/sound.wap | refused: a pipe into a word with several definitions (`\| out`) asks for a function type |
| samples/sound/visualizer.wap | `tune = [C4, E4, G4, [C4, E4, G4], …]; song = melody_samples(tune, 0.25); shown = float[bands]` | lib overload melody_samples(notes, seconds); `float[n]` (wap/types) | lib/sound.wap | refused: no # takes (Type, int) |
| samples/sound/voices.wap | `3 times { bass = go { play([C3, G2, A2, F2], beat(1)) }; …; await bass }` | infix operator times with a block (wap/types) + lib go | lib/sound.wap, lib/tasks.wap | compiles, run failed: pitches_of of a list<Note> (today `3 times { }` compiles here) |
| samples/sound/gpu_visualizer_warp.wap | not written (a shader sample: dotted operators and paint(f), worker of the gpu folders) | — | — | — |
| playground: system values | `use system; on change dark_mode { … }; if online { … }` | lib signals written by the host's exports | lib/system.wap (new) | runs (headless: the host never writes them) |
| playground: channels | `on message_from("chat") { print it.text }; send({text: "hi"}, to: "chat")` | class Named + overload of on, lib function send | lib/channels.wap | runs within one program; the host's relay between programs is missing |
| playground: timers | `at 9:00 { … }; on every(friday, at: "17:00") { … }; on every(weekdays, at: "9:00") { … }` | word parameter (the clock time), enum Day | lib/timers.wap | `on every(…, at: "…")` runs; `at 9:00 { … }` refused: a block after a word argument |
| playground: emit and on, listeners | `enum Machine { ping, overheat }; on ping { … }; emit ping; emit(overheat, {degrees: 97}); h = on ping { … }; remove h; #listeners(ping)` | enum + generic lib functions on, emit, listeners, remove, once_on | lib/events.wap | runs for handlers without `it`; with `it` refused (below) |
| playground: signals | `total = derived { price * count }; whenever total > 10 { … }; on change total { print it }` | lib function derived (tracks the signals its block reads) | lib/signals.wap | runs (the `it` handler refused, below) |
| playground: tasks | `go { sleep(100ms); print "late" }` | lib: the tasks nobody awaited finish in `export finished()` | lib/tasks.wap | runs (late is printed) |
| playground: on key | `on key { if it == Key.space { … } }` | enum Keyboard { key } + overload of on | lib/keys.wap | refused: `it` in the block |

### Markup and servers (samples)

| place | the wap written | mechanism | lib file | today |
|---|---|---|---|---|
| samples/web/hello_div.wap | `html { h1 { "hello" }; p { "…" } }` | lib function (tag) + block parameter | lib/markup.wap | refused: a bare text in a sole block is evaluated, not kept as a block (`h1 { "hello" }`: no h1 takes (text)) |
| samples/web/counter.wap | `button { on click { count += 1 }; "+1" }; p(id: "shown") { "count: ${count}" }` | block parameter + enum PageEvent + overload of on | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/form_submit.wap | `form { on submit { guests += ["${it.name} (${it.age})"] }; input(name: "name", …) }` | block parameter (handler's `it` = the fields), named arguments | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/page_elements.wap | `element(page, "who")`, `value_of("who")`, `focus(element(page, "who"))` | lib function | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/component_totals.wap | `count = state(start, "count")`; `states("count")#1.value = 0` | lib function (a component is a function giving an Element; state kept by place) | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/keyed_counters.wap | `for item in items { keyed(item) { Counter(item) } }` | lib function + block parameter | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/component_binding.wap | `input(bind: name, aria_label: "name")` | named arguments gathered into a map parameter | lib/markup.wap | refused: no input has parameters of these names |
| samples/web/computed_tags.wap | `tagged("h${section.level}") { section.title }` | lib function | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/collatz_bars.wap | `bars = [div(style: {width: "1px", …}) for steps in lengths]`; `div(style: {…}) { bars }` | lib function (elements are values; a list a block ends in is its content) | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/html.wap | `style({".form-group": {margin: "8px 0"}})`; `label(for: "email") { … }`; `button(class: ["btn", "btn-info"])` | lib function, style sheet as a map | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/html_dsl.wap | `html(lang: "en", title: "My Page") { header { h1 { "Welcome" }; nav { a(href: "/") { "Home" } } } }` | lib function + named arguments | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/keyframes.wap | `li(key: item, style: {animation: "pop 400ms"}, leave: "pop 400ms reverse") { item }` | lib function; nested map as CSS | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/leaving_list.wap | `li(key: todo.id, starting_style: {opacity: 0}, style: {transition: "…"}) { todo.text }` | lib function | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/live_region.wap | `go { people = parse(fetch(url)) }`; `div(aria_live: "polite") { if people is empty { … } else { ul { … person.login … } } }` | lib function; the live region is an attribute the program writes | lib/markup.wap, lib/tasks.wap, lib/net.wap | refused: block after a parenthesized call (also needs `.login` on a dynamic value) |
| samples/web/page_custom_event.wap | `enum Notice { saved }`; `emit(saved, {count: saves})`; `script { "…" }` | enum + lib function emit | lib/events.wap, lib/markup.wap | refused: block after a parenthesized call; an unhandled emit reaching the page as a CustomEvent is host |
| samples/web/select_binding.wap | `select(bind: fruit, aria_label: "fruit") { option { "apple" }; … }` | lib function (bind takes a signal) | lib/markup.wap | refused: block after a parenthesized call |
| samples/web/typed_form.wap | `global guests = signal(2)`; `input(bind: guests)` (the field's kind from the value's type) | lib function | lib/markup.wap | refused: block after a parenthesized call |
| samples/servers/hosting.wap | `get "/fib/:n:int" { {n: it.n, fib: fib(it.n)} }` | block parameter, the path's parameters its `it` | lib/router.wap | refused: `it` in a block argument (nothing defines this name) |
| samples/servers/route_headers.wap | `get "/teapot" { status 418; header "X-Wap" "brewed"; "short and stout" }` | lib function + block parameter | lib/router.wap | runs |
| samples/servers/worker.wap | `get "/square/:n:int" { {n: it.n, square: it.n * it.n} }` | block parameter with `it` | lib/router.wap | refused: `it` in a block argument |
| samples/servers/server.wap | `users = table(User)`; `route "/users/:id:int" { div { h1 { "User ${users#(it.id).name}" } } }`; `page_at("/")` | lib function (table, route), class | lib/markup.wap, lib/router.wap, lib/storage.wap (table: storage worker) | refused: block after a parenthesized call |
| samples/storage/todo_app.wap | `todos = table(Todo)`; `todos.where { not it.done }`; `form(method: "post", action: "/todos") { … }` | lib function, class, block parameter | lib/markup.wap, lib/router.wap, lib/storage.wap | refused: block after a parenthesized call |
| samples/system/crontab.wap | `jobs = [line for line in (sh crontab -l).split("\n") if is_job(line)]`; `td(class: "when", title: …) { timing(job) }` | phrase parameter (sh), lib function (tags), style sheet as a map | lib/markup.wap, lib/shell.wap (sh: other worker) | refused: block after a parenthesized call |

### GPU, graphics, acceleration (samples)

| place | the wap written (the telling line) | mechanism | lib file | today |
|---|---|---|---|---|
| gpu/kaleidoscope, lava_lamp, ringed_planet, northern_lights | `lamp = shader { …WGSL… }; on frame { paint(lamp) }; on Key.escape { exit }` (any key: `on_key { exit }`) | raw parameter + class Shader + block parameter + enum Key | lib/shaders.wap (new), frames, keys | lava_lamp compiles; the three with `on_key { exit }` refused: `exit` reads as frames' case Moment.exit |
| gpu/rings | `paint(rings, window.width, window.height, {channel0: noise, channel1: tint})` | raw parameter, values as a map, `window` as a function giving a Frame | lib/shaders.wap, lib/display.wap | refused: frames.wap line 12 (the handler's λ) |
| gpu/gpu_visualizer | `paint(tunnel, width, height, {bass: bass, kick: kick, levels: levels, tone: tone, treble: treble})` | raw parameter, values as a map | lib/shaders.wap | refused in lib/sound terms (melody_samples of a nested note list; sound worker) |
| gpu/scene_3d | `mesh = scene_triangles(placed); paint(render, size, size, {angle: angle, colors: colors, corners: corners, eye: eye, mesh: mesh, size: [size, size]})` | raw parameter, values as a map; `[vec3]` annotations dropped (the library's lists are GPU lists) | lib/shaders.wap, lib/scene.wap | refused: a comprehension inside a lambda (line 11) |
| graphics/shader, shader_trails, webgpu | `rings = shader { … }; on frame { paint(rings) }` | raw parameter | lib/shaders.wap | compiles (all three) |
| graphics/shader_fields | `on frame { paint({ink: ink, spread: spread}, show) }` (fields as a map name → shader, then the shader shown; a body without `fn` is a fragment shader's) | raw parameter + overload paint(map<text, Shader>, Shader) | lib/shaders.wap over lib/gpu_passes.wap | compiles |
| graphics/shader_brush | `on click { ripple = [mouse_down_x, mouse_down_y, 0.0] }; paint(brush, {ripple: ripple})` | enum Pointing {click} + block parameter; values map | lib/pointer.wap (new), lib/shaders.wap | refused: frames.wap line 12 (the handler's λ) |
| graphics/paint_text_gpu | `paint(picture, width, height, {glyph: glyph, glyph_size: glyph_size, …})` | raw parameter, values map | lib/shaders.wap | refused: `blank_color` (lib/draw has paper; draw's text coverage words not ported) |
| graphics/meshlet_grid | `paint(grid_shader, 160, 90, {vertices: vertices, indices: indices, depth: 1, compute: LOD_INDEX, …})` | raw parameter, values map | lib/shaders.wap, lib/meshlets.wap | refused: grid_levels(int, int, list<int>): an int list where list<float> is wanted (numeric list widening) |
| graphics/ez_forest, million_trees, tree_study, gaussian_splats | `woods_values(): map<text, any> := {centre: centre, eye: eye, …}; paint(woods.with(woods_values()), {depth: 1})` | raw parameter, method with(Shader, map), values map | lib/shaders.wap, forest, meshlets, splats | million_trees runs; ez_forest refused (`args`, window_possible: host words a program lacks), tree_study refused (program_folder), gaussian_splats refused (`list<int> .* float`) |
| gpu/stripes, voronoi, sdf_scene, ocean, ocean_sunset, warp_compiled_wgsl_shader, julia, fish, aquarium, manual_3d_object_viewer; graphics/julia_sliders | `stripes(x, y) := [sin x, cos y, 1]; paint(stripes, 64, 32)` | library overload paint(f: (float, float) -> list<float>, width, height) (CPU; the WGSL translation and shader_of(f) are an extension) | lib/image.wap | stripes runs; the others refused on what their bodies use: `.^`, a number `.+` a list, `. ^` spaced, `½`, `x²`, hash/fract/norm of lib/math, one `global` per line (fixed in fish, fish_mesh), program_folder(), lib/callbacks.wap |
| graphics/paint_function | `ink(column: int, row: int): Color := …; paint(ink, width, height)` | library overload paint(ink: (int, int) -> Color, width, height) | lib/image.wap | runs |
| graphics/color_swatches | `for named in named_colors { swatches += channels(named.color) }; test bands_hold(); paint(ink, width, swatch_height)` | library function named_colors() over class NamedColor; test of lib/tests | lib/color.wap, lib/image.wap | see status file (needs `use tests`: the tests worker's word) |
| graphics/function_fields | `ink = field(1, columns, rows); paint({ink: dabbed}, show)` (drop renamed dabbed: drop is a list word) | overload paint(map<text, function>, function): needs functions translated to passes | lib/gpu_passes.wap + extension (wap → WGSL) | refused: `on_key { exit }` (Moment.exit), then no paint of functions as passes |
| graphics/fluid_25d, fluid_flame_mouse | `on click { mode = 3 - mode }; on_key { if it == Key.q { exit } … }; on frame { paint({detail: octaves, velocity: drift, …}, show) }` (only the event lines and mouse words rewritten; the 300 lines of passes kept) | enum Pointing, Key, block parameters; passes of functions: extension | lib/pointer.wap, keys, frames | refused: a function reading a changing global needs `global frame_i` |
| graphics/finger_paint | `on Key.space { clear(paper); show() }; on Key.s { save(canvas, "painting.png") }; on frame { down = mouse_down … }` | enum Key + block parameter; pointer functions | lib/pointer.wap, keys, frames, draw | refused: frames.wap line 12 (the handler's λ) |
| graphics/window_size | `window(640, 360); canvas(320, 180); label(4, 74, "window ${window.width}×${window.height}", ink)` | functions window(): Frame / window(width, height), as draw's canvas | lib/display.wap | compiles |
| graphics/plot_siren | `use plot; plot(siren, 0, π/100); play(siren, 2s)` | library function plot(f, from, step) | lib/plot.wap (new) | runs |
| graphics/load_bmp, load_jpeg, postcard, make_image | `evening = mirrored(picture).tinted(rgb(255, 120, 60), 0.3); save(evening, "evening.bmp"); paint(evening)` | library functions, paths as texts | lib/image.wap | compile (the three reading a photo stop at the missing file); make_image runs |
| graphics/raylib_sleep | `import InitWindow from "raylib"` kept | extension: named C imports (wiki/effects.md) | — | refused |
| acceleration/gpu_arrays, gpu_map, gpu_million | `totals = gpu { prices .* counts }; on_cpu = cpu { sum(xs.map(heavy)) }` | block parameter: gpu(body: block), cpu(body: block) set the device of the block's maps | lib/acceleration.wap (new) | refused: `list<float> .* list<int>` (gpu_arrays), `float[n]` (the other two); with float literals gpu_arrays runs |
| acceleration/gpu_f16 | `doubling = shader { enable f16; … }; halves: list<f16> = [0.25, 1.5, 1000, 0.1]; doubled = computed(doubling, halves, 1)` | raw parameter + library function computed(kernel, arrays, workgroups) | lib/shaders.wap | refused: a float literal is no f16 |
| geometry/pga_visual | `use pga; use pga_draw; use pointer; use frames; global last_x = mouse_x; on frame { if mouse_down { … } }` | pointer functions, block parameter | lib/pointer.wap | refused inside lib/pga_draw.wap (sketch(all: list<T>, …) calling sketch(any, Color)) |
| advanced/filled_circle | `surface = [(y - center.y) ^ 2 + (x - center.x) ^ 2 < radius ^ 2 for y in 0..height for x in 0..width]; paint(surface, width, height)` | library overload paint(marks: list<bool>, width, height); window() | lib/image.wap, lib/display.wap | runs |
| advanced/mandelbrot_canvas | `paint([inked(col, row) for row in 0..height for col in 0..width], width, height)` | the same overload | lib/image.wap | runs |

### Playground: tour, guide, expert guide, primer

| place | the wap written | mechanism | lib file | today |
|---|---|---|---|---|
| tour/numbers, guide/numbers, expert/numbers, primer/numbers | `2 ^ 100`, `10 / 4` → 5/2, `1/3 + 1/6` → 1/2, `0.1 + 0.2 == 0.3`, `√2 * √2`, `0.1f + 0.2` | CORE/types: the number tower (unbounded int, exact fraction, exact decimal and root literals, the suffix f) | wap/types (proposal) | runs ✗value (2^100 is 0, 10/4 is 2.5); guide refused: `0.1f` nothing defines this name |
| tour/constants | `pi = 4` is refused | CORE: a library constant is no place to assign | – | runs ✗value (gives 8) |
| tour/changing_variables | `x max= 10` | CORE: op= for every operator, word operators too | – | refused: the typing stage reads only kernel forms |
| tour/counting_up_and_down | `i += 1; i -= 1` | plain (decision 7) | – | runs |
| tour/let_and_var | `var count = 1` | sugar: var declares a variable | – | refused: no place to assign |
| tour/swap | `a, b = b, a` | sugar: several places assigned at once, right side first | – | runs ✗value ([1, 2]) |
| tour/lazy_ranges | `[count r, sum r, r#123456789]` of 1..10^12 | lib function: sum(r: Range) in closed form | wap/types (proposal) | compiles, run failed: sum walks the range (out of memory) |
| tour/arrays | `xs = int[5]` | operator overload: #(kind: Type, count: int) | wap/types (proposal) | refused: no # takes (Type, int) |
| tour/matching, guide/matching (3rd) | `page find {type: "image", src}` | sugar: find with a pattern | – | refused: nothing defines this name (src) |
| tour/arguments | `total(xs: numbers) := sum(xs); total(1, 2, 3)` | CORE: gathering into a last list parameter; type word numbers | wap/types (numbers) | refused: no sum takes (numbers) |
| tour/polyglot_calls | `add = (a, b) => a + b; twice = { it * 2 }; [1 2 3].map { $0 * 10 }; plus(all [1 2 3], 10)` | plain + CORE ($0 positional block parameters, all) | – | refused: nothing defines this name ($0) |
| tour/broadcasting, guide+expert/whole_lists_at_once, primer/lists (3rd item) | `square(x: number) := x * x; square [1 2 3]; square(all xs)` | CORE: a scalar parameter broadcasts over a list | – | refused: no square takes (list<int>) |
| tour/classes, primer/types_and_classes | `class Animal { name: text; speak := … }; class Dog extends Animal { speak := super.speak + … }`; `name = "?"` | sugar: getters in a class body, super; a field default gives its type | – | refused: nothing defines speak … of Dog |
| tour/properties | `set fahrenheit(f: float) := {…}; water.fahrenheit = 212; class Box<T> { item: T }; squared(n: int) := n * n; 3.squared()` | sugar: set accessor; class + function | – | refused: no fahrenheit takes (Temperature, int) |
| tour/welcoming_errors | `say(x) := x; say 3 == 3` is refused naming both readings | CORE: refusal of a two-way call of an untyped parameter | – | runs ✗value (gives yes) |
| tour/derived_signals | `price = signal(3); total = derived { price * count }; whenever total > 10 {…}; on change total { … ${it} }` | lib function + block parameter | lib/signals.wap: derived | refused: `it` inside `${…}` of a block: nothing defines this name |
| tour/listeners | `alarm = whenever t > 30 {…}; remove alarm; count(listeners(t))` | lib function (a watch is a value) | lib/signals.wap: whenever gives the Watch, remove(watch), listeners(s) | refused: `${it}` in a block |
| tour/signals_in_lists | `watch_all(xs: list<Signal>) := for s in xs { on change s {…} }` | lib function | lib/signals.wap | refused: `${it}` in a block |
| tour/emit_and_on, guide+expert/events_and_timers, primer/events_and_reactive_values | `enum Machine { overheat }; on overheat { … it.degrees }; emit(overheat, {degrees: 97})`; `on ping { print "pong" }; emit ping` | enum + block parameter | lib/events.wap: on(event: T, handler: block), emit(event), emit(event, data) | ping runs; with data refused: `it.degrees` / `${it…}` in the block: nothing defines this name |
| primer/effects | `enum Ask { tax_rate }; price(net: float) := net * (1 + emit tax_rate); on tax_rate { 0.2 }` | enum + lib function (emit gives the handler's value) | lib/events.wap | runs (120) |
| tour/timer_ticks | `on every(1 second) {…}; at 9:00 {…}` | block + word parameter | lib/timers.wap: at(time: word, handler: block) | refused: `at 9:00 {` wap does not lower this form yet |
| tour/game_of_life | `global cells = int[width * height]; for (x, y) in [(1, 0), …] {…}; on every(500ms) {…}; paint(ink(cells), width, height)` | sugar (pair in a for head) + lib | lib/timers.wap, lib/image.wap, lib/color.wap | refused: no place to assign (for (x, y) in) |
| tour/shader, primer/graphics | `gradient = shader { … $blue … }; paint(gradient, 64, 32, {blue: frame / 20})` | raw parameter + lib function | lib/shaders.wap | refused: no paint takes (Shader, int, int, map<text, float>): a literal map does not reach map<text, any> |
| tour/shader_mouse | `ripples = shader { … $mouse … $time … }; paint(ripples, 64, 32)` | raw parameter + lib | lib/shaders.wap | compiles, run failed: no wgpu_native here |
| tour/mouse (host) | `use pointer; circle(mouse_x, mouse_y, 3, if mouse_down then red else blue)` | lib function over host words | lib/pointer.wap | runs (headless: PNGs) |
| tour/gpu_map, guide/gpu | `gpu { sum(xs.map(x => x * x)) }` | block parameter | lib/acceleration.wap | runs (14) |
| tour/system_values (host) | `use system; on change dark_mode {…}; if online …` | lib signals fed by the host | lib/system.wap (missing: dark_mode, online as Signal) | refused: no module system |
| tour/on_exit | `use frames; on exit { print "bye" }` | enum + block parameter | lib/frames.wap | runs ✗output (bye never printed) |
| tour/task_beside | `use tasks; go { sleep(100ms); print "late" }` | lib function | lib/tasks.wap: finished() runs the tasks nobody awaited | runs ✗output (late never printed) |
| tour/tab_channels (host) | `on message_from("chat") { … it.text }; send({text: "hi"}, to: "chat")` | lib function + block parameter | lib/channels.wap: message_from(name), send(value, to:) | refused: `${it.text}` in a block |
| tour/markup_page, expert/web_pages, primer/pages (1st) | `html { h2 { "Alice" }; p { … }; ul { li { "reading" }; li { "hiking" } } }` | lib functions with a trailing block | lib/markup.wap | refused: no h2 takes (text): a brace block holding one text is not taken as the block |
| tour/page_events, tour/element_events | `global count = signal(0); button { on click { count += 1 }; "+1" }; p { "count: ${count}" }` | lib + enum PageEvent + block | lib/markup.wap, lib/signals.wap | refused inside lib/markup.wap line 88: no Handler takes (PageEvent, function) |
| tour/fine_updates, tour/styles | `style({".done": {color: "green"}}); p(class: derived { if done then "done" else "open" }) { "state" }` | lib; CORE: a named argument before a trailing block | lib/markup.wap | refused: wap does not lower this form yet |
| tour/components | `Counter(label: text, start: int): Element := { count = signal(start); div { button { on click { count += 1 }; "+" }; … } }` | function returning Element | lib/markup.wap | refused: this could change the Local count (a write to a signal from a block is read as a rebind) |
| tour/cleanup | `Fruit(name: text): Element := span { on mount {…}; on cleanup {…}; name + " " }; if pears { Fruit("pears") }` | enum PageEvent {mount, cleanup} + block | lib/markup.wap | refused inside lib/markup.wap line 88 (Handler) |
| tour/keyed_list, tour/transitions | `ul { for todo in todos { li(key: todo.id, transition: "…") { todo.text } } }` | lib; CORE: named argument before a trailing block | lib/markup.wap | refused: wap does not lower this form yet |
| tour/form_binding | `name = signal("Ann"); label { ["Name ", input(bind: name)] }` | lib; CORE: named arguments gathered into a map parameter | lib/markup.wap | refused: no input has parameters of these names |
| tour/routes, tour/forms, guide/servers, primer/pages (2nd) | `route "/users/:id" { … users#int(it.id) … }; post "/items" { items += [it.body.item] }; get "/api/users" { users }` | lib function + block (the request is it) | lib/router.wap | refused: named argument before a block; `it.body` in a block |
| guide/web_pages | `b(class: "fat") { "hello" }; p { ["Fresh ", b { "pears" }, " today"] }; for fruit in fruits { li { fruit } }; input(bind: who)` | lib; CORE as above | lib/markup.wap | refused: wap does not lower this form yet |
| tour/wasm_modules (host) | `use "rust_demo.wasm" as demo; demo.fib(50)` | host/extension: a wasm module's exports as words | – | refused: nothing defines this name |
| tour/c_libraries (host) | `use c; use "zlib.wasm"` | host + fixture | lib/c.wap | refused: cannot read zlib.wasm |
| guide/hello_world, expert/hello_world | `use uniscript; "Hello, ${entity("world")}"` | lib function | lib/uniscript.wap: entity(name: text) | refused: no entity takes (text) |
| guide/conditions | `if now.hour < 12 then "morning" else "later"` | class field | lib/time.wap: Instant.hour | refused: nothing defines hour … of Instant |
| guide/loops | `3 times { print "hi" }` | operator overload: infix times(n: int, body: block); CORE: an operator's block operand | wap/types (proposal) | refused: a list's items are of one type |
| guide/wap_reads_wap | `evaluate(n: Node): int := match n { data($a + $b) => … }; evaluate(parse("2 + 3 * 4"))` | sugar: code patterns; parse gives a Node | – | refused: nothing defines this name |
| guide/wap_reads_itself | `if code is Key(left, op, right) then "(${op} ${shown(left)} ${shown(right)})" else text(code)` | sugar: `is` with an enum-case pattern on Node | – | refused: nothing defines this name |
| guide/closures | `sort([8 3 1 5 2], { $0 > $1 })` | CORE: $0, $1 positional block parameters | – | refused: nothing defines this name |
| guide/errors, expert/errors, primer/errors | `try 1 / 0 catch e { e.message }`; `r: number? = f(-1)`; `q = try 10 / 0; q failed` | CORE: division by zero raises; an Error fits an optional place; bare try as a value | – | refused: this gives Error or number, the name holds number?; expert runs ✗value (∞); primer refused: nothing defines try |
| guide/modules | `max(√2, arc_cosine(π / 4))` → √2 | CORE/types: exact roots | – | compiles, run failed: no exact roots |
| guide/lists | `data [Alf, Bob]`; `[x² for x in [1 2 3 4]]`; `sort(words, { it.length })` | CORE (data keyword); suffix operator ² (wap/types proposal); lib (sort by key block) | – | refused: nothing defines this name (Alf) |
| expert/lists, primer/lists | `[x² for x in [1 2 3 4] where x > 2]`; `xs#(2…3)`; `[1 2 3 4] where it > 2` | suffix operator ²; operator overloads #(xs, r: Range), infix where(xs, keep: block) | wap/types (proposal) | refused: nothing defines this name (x²) |
| guide/objects, expert/objects, primer/data, guide+expert/types_and_classes | `{name: "Ada" age: 36}`; `class Point { x: int y: int }; Point{x: 1 y: 2}.x`; `person.address.city` | CORE (reader): entries separated by blanks; a path through nested maps | – | refused: nothing defines this name (age) |
| guide/matching (1st, 2nd), expert/matching | `match age { 0 to 12 => …; other => … }`; `match day { Saturday \| Sunday => … }`; guards; map patterns | sugar: match patterns; enum Weekday, today.weekday | lib/time.wap: today, Weekday | refused: wap matches literals, names and _ so far; nothing defines today |
| guide/data_and_storage, expert/data_and_storage | `visits = stored("visits", 0); visits += 1`; `people = table(Person); people.where { it.age > 18 }#1.name`; `write("shopping.txt", "milk")` | lib class + block parameter | lib/storage.wap: stored, table, where; lib/file.wap | refused: `it.age` in a block: nothing defines this name |
| guide/values_that_follow | `x = signal(1); whenever x > 2 { print "big" }; x = 3` | lib + block parameter | lib/signals.wap | runs |
| guide/paint (host) | `use draw; canvas(200, 120); …; show()`; `image("samples/graphics/photo.jpg")…show()` | lib | lib/draw.wap, lib/image.wap | first part runs (PNG); the photo is not beside the program |
| guide/shaders | `stripes(x: float, y: float) := [sine(x / 4), sine(y / 4), 1]; paint(stripes, 64, 32)` | lib overload: paint of a function (CPU) | lib/image.wap | runs |
| guide/notes_and_chords | `play(chord(A3, minor), 1s); help("sound"); play(scale(D4, dorian), 150ms)` | CORE: a bare enum case where its enum is expected; lib help(module: text) | lib/sound.wap | refused: minor is a case of each of ChordKind, Scale |
| guide/rhythm, guide/songs | `play([C4 E4 G4 E4], beat(1/2))`; `bass = go { play([C3 G2 A2 F2], beat(1)) }; await bass` | lib | lib/sound.wap: play(list<Note>, …) | compiles, run failed: pitches_of: no definition takes these values' types |
| guide/music_files | `play "samples/sound/tune.mp3"` | lib overload play(file: text) | lib/sound.wap | refused inside lib/sound.wap (in flux during this run) |
| guide/sound_effects | `wave_shape = square; attack = 20ms; osc(C3, 1s, saw) \| lowpass(900) \| delay(0.25) \| out` | enum Wave; settings as durations; lib functions giving a pipe stage | lib/sound.wap: enum Wave {sine, square, saw …}, lowpass(cutoff), delay(time), out | refused: several functions have this name (out) |
| primer/text | `3 times "ab"`, `"wap"#(2…)` | operator overloads: times(n: int, t: text), #(t: text, r: Range) | wap/types (proposal) | refused: several functions have this name (to) |
| primer/truth_and_conditions | `if x > 9 : "big" else if x > 3 : "mid" else "small"`; `switch 3 { 1: "one" 3: "three" default: "many" }` | sugar: colon branch with else; switch | – | refused: wap does not lower this form yet (switch) |
| primer/loops | `for char in "ab": print it`; `for (a, b) in [(1, 2), (3, 4)] {…}`; `for int in [1, "a", 3] {…}` | sugar: it in a named loop; a pair in a for head; a type as loop variable | – | refused: no place to assign |
| primer/functions | `fib(n) := if n < 2 then n else fib(n - 1) + fib(n - 2)` | CORE: the result type of a function that calls itself is inferred | – | refused: needs its full result type |
| primer/types_and_classes (2nd) | `c = copy(a); [a.balance, c == a]` | lib function copy(x: T): T | wap/types (proposal) | (file refused at the getter above) |
| primer/tasks_and_channels | `global count = 0; jobs.add(go { count += 1 }); await_all(jobs); for v in ch { received += v }` | lib (shared is global, decision 6); CORE: for over a value with next() | lib/tasks.wap, lib/channels.wap | refused: a function value made before reads count, which this changes |
| primer/modules (host) | `import cbrt from "m"; cbrt(27.0)` | extension: a named C import | – | refused: nothing defines this name |
| primer/test_word | `use tests; test square(3) == 9` | lib function | lib/tests.wap | runs ✗output (no summary line seen) |


## (b) What needs the compiler

Each is one general mechanism, never a phrase. The line counts are estimates from reading wap/sugar and
wap/core/analyze, marked as such; the measured size comes with the branch. The order is the order of the work list.

### B1. A block is an argument wherever an argument stands (core, about 20 lines; spec: wiki/block.md, wiki/it.md)

A block after a call's parentheses is its last argument (`a(href: "/x") { "link" }`, `live_loop(4) { … }`); it
reaches the block parameter past defaulted ones (`div { … }` for `div(set = {}, content: block)`); a block whose one
statement is a literal stays a block (`h1 { "hello" }`); a block is the operand of a declared operator
(`3 times { … }`, `xs where { it > 2 }`, unbraced too: `xs where it > 2`); and a block given to a block parameter is
a function of `it` (`on overheat { print it.degrees }`), also where the word has a function overload beside it. Today
only the spaced `f x { … }` and `f { … }` reach a block parameter, and `it` in such a block is an unknown name. A
block after parentheses alone is the first error of at least 23 of the 196 refused programs, every markup sample
among them.

- uses: lib/markup.wap (attributes before a tag's content), wap/types (`times`, `where`), lib/list.wap
  (`sort(words) { it.length }`), lib/tasks.wap (`go { … }` beside named arguments)
- why not plain wap: it is the call form itself; a library can only declare the parameter a block
- test: test/test_block_arguments_wanted.wap

### B2. Gathering, by place and by name (core, about 25 lines; spec: wiki/argument.md "Gathering")

More positional arguments than parameters gather into a last list parameter (`total 1 2 3`); named arguments no
parameter names gather into a last map parameter (`a(href: "/x", class: "quiet")` for `a(attributes: map<text, any>,
content: block)`). The second is the mirror of the first and the same lines of the call's fitting.

- uses: lib/markup.wap (every tag's attributes), lib/shaders.wap (`paint(rings, size: 64)`, `pass.with(which: 1)`),
  lib/events.wap (`emit(overheat, degrees: 97)`), lib/template.wap (`fill(page, name: "Ada")`)
- why not plain wap: a function cannot declare a parameter per HTML attribute or per shader value; a map written
  out (`a({href: "/x"}) { … }`) runs today and stays the fallback
- test: test/test_named_gathering_wanted.wap, test/test_argument_wanted.wap

### B3. A name read through the type's `get` (core, about 8 lines; spec: wiki/SPECIFICATION.md "Indexing", wiki/map.md)

`x.name` on a value whose type has no field `name` is `get(x, "name")`, as a write the type does not hold goes to its
`set` already. wap/types gives `get` for `any` and for `map<text, V>`.

- uses: lib/json.wap (`parsed.name`, `market.question`: samples/objects/json_parser, world/*, errors/try_failed_json),
  lib/storage.wap (`database.score`), lib/markup.wap and lib/router.wap (`it.fields.name`, `it.id`)
- why not plain wap: the field read is resolved by the compiler; a library can only offer `value["name"]`
- test: test/test_dynamic_member_wanted.wap

### B4. A pattern is a place that tests and binds (sugar and core, 120 to 200 lines; spec: wiki/pattern-matching.md, wiki/switch.md, wiki/multi-value.md)

One lowering of a pattern to a test and its bindings, used wherever a pattern stands: a match arm (range,
alternatives `a | b`, guard `n if n < 0`, type `i: int`, list, tuple, map, text pieces, instance, enum case), `is`,
a `for` head (`for (dx, dy) in cells`), the targets of an assignment (`a, b = b, a`, `A[i], A[j] = A[j], A[i]`), a
parameter and a function's clauses (`fib(0) := 0`), `find` and `replace … with`.

- uses: samples/matching/* (6), conditions/control_flow, loops/game_of_life, loops/life_kotlin_ranges,
  algorithms/swap_sort, golf/arabic-to-roman; lib/router.wap (path patterns), lib/json_tools.wap
  (schemas), lib/cli.wap (argument shapes)
- why not plain wap: a pattern binds names in the code after it; a function cannot
- test: test/test_pattern_matching_wanted.wap, test_switch_wanted.wap, test_multi_value_wanted.wap, test_for_wanted.wap

### B5. Names from the expected type (core, about 12 lines; spec: wiki/enum.md)

Where a parameter, a declared variable or a result expects an enum, a bare word is that enum's case, though another
enum has a case of that name: `chord(A3, minor)`. A word that is an enum's case and a function is the function where it is
called or where no enum is expected: `on Key.escape { exit }` beside lib/frames.wap's `Moment.exit`.

- uses: lib/sound.wap (ChordKind and Scale share `minor`), lib/markup.wap and lib/keys.wap (`on input`, `on enter`),
  lib/color.wap
- test: test/test_enum_wanted.wap ("where its enum is expected the bare name is its case")

### B6. Broadcasting as the fallback of dispatch (core, about 20 lines; spec: wiki/broadcasting.md, wiki/all.md)

Where no definition takes a `list<T>` and one takes a `T`, the call maps over the list: `square [1 2 3]`,
`square(all xs)`, `play(notes)`.

- uses: samples/functions/functions, guide "Whole lists at once", lib/sound.wap (a list of notes), lib/math.wap
- test: test/test_broadcasting_wanted.wap

### B7. Quoted code (core and wap/types, 60 to 100 lines; spec: wiki/data.md, wiki/node.md, wiki/dsl.md "Data")

`data e` and a `data` parameter keep code as a Node; the node words read it (`.op`, `.key`, `.value`, `.name`);
`parse(text)` gives the same Node; `data($a + 0)` in a pattern (B4) has holes.

- uses: samples/functions/code_as_data, functions/warp_reads_warp, matching/code_templates, advanced/self_parser,
  text/calculator, math/graph, objects/data_structures; lib/symbolic.wap, lib/sound.wap (a score as data),
  lib/tables.wap (a query as data)
- test: test/test_data_wanted.wap, test_node_wanted.wap, test_dsl_wanted.wap

### B8. Exact numbers (wap/types in plain wap, about 150 lines; spec: wiki/number.md)

An int never overflows (`2 ^ 100`), `/` of two ints is a fraction (`1/3 + 1/6 == 1/2`), `÷ 0` raises, a decimal
literal is exact (`0.1 + 0.2 == 0.3`), `√2 * √2` is 2. Fraction and the big integer are classes of wap/types with
operator overloads, the int operators handing over to them where a result leaves 64 bits.

- uses: guide and primer "Numbers", samples/numbers/factorial, numbers/power, golf/catalan-numbers; lib/fractions.wap,
  lib/exact.wap, lib/money.wap
- test: test/test_number_wanted.wap

### B9. Errors as values (sugar, about 15 lines; spec: wiki/Error.md, wiki/try.md)

A bare `try e` gives e's value or the Error it raised; an Error fits an optional place (`s: int? = f(-1)`).

- uses: guide "Errors", primer "Errors", samples/errors/try_failed_json; lib/json.wap, lib/file.wap, lib/net.wap
- test: test/test_try_wanted.wap, test_errors_wanted.wap

### B10. Class bodies (sugar, 30 to 50 lines; spec: wiki/class.md, wiki/charged.md §2)

A getter entry `speak := "..."` in a class body, overridden in a subclass; `super`; a field without a type; a mixin
as a trait that holds fields.

- uses: tour "classes" and "properties", primer "Types and classes", samples/objects/mixins; lib/markup.wap
  (components), lib/scene.wap
- test: test/test_class_wanted.wap, test_trait_wanted.wap, test_property_wanted.wap

### B11. Every operator has its `op=` (sugar, about 6 lines; spec: wiki/operator.md)

`x max= 10` for a word operator as `x *= 2` for a symbol; `i++` is `i += 1`.

- uses: tour "changing variables", "counting up and down", samples/gpu/julia, graphics/julia_sliders, golf
- test: test/test_operator_wanted.wap, test_assignment_wanted.wap

### B12. Phrase heads (sugar, about 15 lines; spec: wiki/matching.md "The rule", wiki/class.md)

`to greet a full name: …` with a class named by several words.

- uses: samples/hello/phrases; lib/english.wap
- test: test/test_functions_wanted.wap

### B13. A raw block arrives with its holes (core, about 15 lines; spec: wiki/dsl.md "Raw block")

A `$name` in a raw block reads the program's value of that name: the parameter arrives as its text and the map of its
holes. The library then needs no value passed by hand (about 110 `name: name` pairs in nine shader samples).

- uses: lib/shaders.wap (`$mouse`, `$mesh`), lib/tables.wap and lib/storage.wap (`sql { … where id = $id }`),
  lib/markup.wap (`html(page: raw)`)
- why not plain wap: a function sees the block's text, never the caller's names
- test: test/test_dsl_wanted.wap

### B13b. Values that fit as written (core typing, about 15 lines)

A list or map of one item type fits `list<any>` and `map<text, any>` where it is given (`play([C4, E4])`,
`{padding: "8px"}` as attributes); a number list literal widens to the list wanted (`[1.5, 2, 0.25]` as
`list<float>`); `a += 1` on a value read through its type's `get` writes through its `set` (signals, stored values,
page counters).

- uses: lib/sound.wap, lib/markup.wap, lib/signals.wap, lib/storage.wap, lib/shaders.wap

### B13c. The reader: binary literals (core reader, about 4 lines; spec: wiki/int.md, wiki/hex.md)

`0b101`. No other literal is needed: clock times, dates, versions and paths are word and phrase parameters.

### B14. Extensions and hosts (no core line)

Each is a folder of wap/extensions or a host, and waits on nothing above:

- **native**: `@primitive` programs and numerals fitting sized ints (wiki/primitive.md); named C imports
  `import (getenv, strlen) from "c"` (wiki/effects.md): samples/native/*, graphics/raylib_sleep, modules/test_ffi_extended
- **gpu**: the translation of a wap function to WGSL for `paint(f, …)` and for the maps of `gpu { … }`; the window's
  pass pipeline for lib/shaders.wap: samples/gpu/*, graphics/*, acceleration/*
- **page**: the element tree of lib/markup.wap shown in a window and in the playground, its events fed back:
  samples/web/*, the tour's markup examples
- **modules of other worlds**: `use wasm "m.wasm"`, `use js`, `use python`, `use cargo`: samples/wasm/*,
  modules/javascript, python/*, crates/*, modules/rust_crates
- **threads**: tasks that overlap (`go` beside the program); until then a task runs at its await or at the run's end

Proof area, out of scope: laws, `wap verify`, the theory, dependent types, the kernel and the provers (samples/laws/*, the primer's "Laws and tests" law lines, the tour's laws examples, lib/laws.wap, lib/logic.wap, lib/classical.wap, lib/symbolic.wap).

## (c) Dropped: edge cases and spellings plain wap says better

| form | instead | why |
|---|---|---|
| `linear xs = float[512]` | `xs = float[512]` | where a list lives is the compiler's choice, not the program's |
| `shared n = 0` | `global n = 0` | one value every task sees is a global; a second word says nothing more |
| `xs.map(f) @gpu`, `@cpu` | `gpu { xs.map(f) }`, `cpu { … }` | an annotation after an expression is a form of its own; a block word is a function |
| `{ $0 > $1 }` | `(a, b) => a > b`, `{ it … }` | positional names say less than named ones |
| Rust `\|a, b\| a + b`, Swift `-> T`, Kotlin `fun Int.plus`, `extension Int { … }` | `(a, b) => a + b`, `: T`, `plus(n: int, m: int) := …` | a method is a function of its first argument; other languages' spellings are `wap fix`'s work |
| C-style `float sine(float x) { … }`, `if (c) statement` | `sine(x: float): float := { … }`, `if c { … }` | the wiki parks the C-style head |
| `a certainly > b`, `a possibly > b` | `a.certainly_above(b)`, `a.possibly_above(b)` | a word before an operator serves one library |
| `left right = f() g()` | `left, right = await_all([go { f() }, go { g() }])` | two values in parallel are two tasks |
| `stored visits default 0`, `stored people: [Person]` | `visits = stored("visits", 0)`, `people = table(Person)` | a declaration a library keeps is a value with `set` |
| `on change dark mode`, `on message from "chat"` | `on change dark_mode`, `on message_from("chat")` | a name of several words is one name |
| `"Hello, \:world"` | `"Hello, ${entity("world")}"` (lib/uniscript.wap) | an escape per entity table is the reader knowing a library's table |
| `image(./photo.jpg)`, `save x as: ./out.wav` | `image("photo.jpg")`, `save(x, as: "out.wav")` | a path is a text; `./a/b` reads as a division of names elsewhere |
| `help(sound)` | `help("sound")` | a module is no value |
| `for int in [1, "a", 3]` | `for item in xs where it is int` | a loop variable named like a type that filters silently guesses |
| `Z(f) := half(f)(half(f))` with `x(x)` | (kept as the sample's text, expected to be refused) | self-application needs a recursive function type |
| `play { c4 e4 g4 }` | `play [C4, E4, G4]` | a melody is a list of notes |
| `use { memory, table } from "env"` | (host row, kept) | a module's memory is no program value |

### Wiki passages these spellings replace

The wiki is the specification; each of these goes to the interviewer with the old and the new text before a page
changes. Until then the samples under `gaps/` show the new spelling and the wiki keeps the old.

| page | the wiki's spelling | this plan's |
|---|---|---|
| wiki/html.md | `b{class: "fat" "hello"}`, `button{ on click {…} "+" }`, `html{ lang: "en" … }` | `b(class: "fat") { "hello" }`, `button { on click {…}; "+" }`, `html(lang: "en") { … }` |
| wiki/html.md "Elements by id" | `$who`, `who.focus()` | `value_of("who")`, `element("who").focus()` |
| wiki/html.md "Routes" | `get "/square/:n:int" { n * n }` | `get "/square/:n" { int(it.n) ^ 2 }` |
| wiki/signal.md, wiki/keyword.md | `value`, `event` inside a handler | `it` |
| wiki/signal.md | `total := price * count; on change total {…}` | `total = derived { price * count }` |
| wiki/signal.md | `on every 1 second {…}`, `on every day at 9:00 {…}` | `on every(1 second) {…}`, `on every(day, at: "9:00") {…}` |
| wiki/signal.md | `emit alarm{level: 2}` | `emit(alarm, {level: 2})` |
| wiki/keyword.md | `stored visits default 0`, `shared n = 0`, `linear xs = float[8]` | `visits = stored("visits", 0)`, `global n = 0`, `xs = float[8]` |
| wiki/graphics.md "On the GPU" | `@cpu` on a map | `cpu { … }` |
| wiki/significant-whitespace.md | path literals `./file` | a text |
| wiki/for.md | `for friend in […]` filtering by a type's name | `for x in xs where it is friend` |

## (d) The work list, the biggest win first

1. **Land the library of this branch** (no compiler line). lib/markup.wap, lib/shaders.wap, lib/pointer.wap,
   lib/acceleration.wap, lib/plot.wap, lib/tests.wap and the words added to lib/events.wap, lib/signals.wap,
   lib/timers.wap, lib/storage.wap, lib/sound.wap, lib/matrix.wap, lib/text.wap, lib/version.wap, lib/time.wap,
   lib/uncertain.wap, lib/hyperreal.wap, lib/shell.wap: each with its test/test_<area>.wap. Every row of (a) marked
   "runs" is a sample to move into the samples repository as it stands.
2. **wap/types in plain wap** (no rule): the proposals at the end of this plan: `times`, `where`, `#` of a type,
   `walked` of a value with `next`, the plural aliases, `²` `³`, `get` of `any` and of a map.
3. **B1 blocks as arguments** and **B2 gathering**: with them every markup sample and example reads as written
   (the largest family: 25 samples, 14 tour examples).
4. **B3 the type's get**: the JSON and storage samples.
5. **B4 patterns**: the matching family and the loops that take pairs apart.
6. **B5 expected-type names** and **B6 broadcasting**: the sound chapter and "Whole lists at once".
7. **B14 gpu**: `paint(f, …)` on the GPU and the pass pipeline, then the page extension for markup.
8. **B7 quoted code**, then **B8 exact numbers**.
9. **B13 raw holes and fitting values, B9 errors as values, B10 class bodies, B11 op=, B12 phrase heads, binary literals.**
10. **B14 native, modules of other worlds, threads.**

## Proposed for wap/types, in plain wap


### times: a count beside a block, a text or a list (wiki/block.md, wiki/string.md)
```wap
infix operator times(count: int, body: block) := { for round in 1 to count { body() } }
infix operator times(count: int, t: text): text := t * count
infix operator times(count: int, xs: list<T>): list<T> := (1 to count).flat_map(round => xs)
```
Needs: an operator's block operand taken unevaluated, as a function's block parameter is.

### where: a list filtered by a condition of it (wiki/keyword.md)
```wap
infix operator where(xs: list<T>, keep: block): list<T> := xs.filter(item => keep(item))
```
Needs the same block operand; then sugar/data.wap's `$xs where $condition` rule can go.

### # of a type: n zeros (wiki/array.md)
```wap
#(kind: type<int>, count: int): list<int> := (1 to count).map(place => 0)
#(kind: type<float>, count: int): list<float> := (1 to count).map(place => 0.0)
#(kind: type<bool>, count: int): list<bool> := (1 to count).map(place => no)
```
Needs: a type as a value told apart by the type it names (`type<int>`), or one generic `#(kind: type<T>, count: int): list<T>` with `zero(T)`.

### plural type aliases (wiki/alias.md, wiki/plural.md)
```wap
type ints = list<int>
type floats = list<float>
type numbers = list<number>
type texts = list<text>
type bools = list<bool>
```
A class's plural (`notes` for `class note`) is the general rule in typing: a name nothing defines whose singular names a type is the list of that type.

### superscripts as suffix operators (wiki/operator.md)
```wap
suffix operator ²(x: number) := x * x
suffix operator ³(x: number) := x * x * x
```
A superscript run (`2¹⁰`, `2⁻¹`) is the reader's: digits and sign read as the exponent of `^`.

### remainder of floats and the circle constants
```wap
%(a: float, b: float): float := a - floor(a / b) * b
τ := 2 * π
tau := τ
```

### exact numbers (wiki/number.md): fractions and whole numbers of any size
```wap
# a quotient of two whole numbers kept exact; lib/exact.wap holds the arithmetic
/(a: int, b: int): Fraction := fraction(a, b)          # 10 / 4 is 5/2, 1/3 + 1/6 is 1/2; b == 0 raises "divide by zero"
+(a: Fraction, b: Fraction): Fraction := fraction(a.numerator * b.denominator + b.numerator * a.denominator, a.denominator * b.denominator)
==(a: Fraction, b: Fraction): bool := a.numerator == b.numerator and a.denominator == b.denominator
float(x: Fraction): float := float(x.numerator) / float(x.denominator)
# a whole number past 64 bits: the int operators that can overflow give an Integer of limbs when they do
^(base: int, exponent: nat): Integer := power_of(integer(base), exponent)
```
lib/exact.wap's Exact and Magnitude already are these two classes; the proposal is to move them into wap/types and let
the int operators answer with them (an int that fits stays an int).

### the operator a program gives a concrete type beside a generic one
`postfix operator !(n: int) := factorial(n)` beside the prelude's unwrap `!(x: T?)`: the more specific overload is the
program's; today it is refused as taken.

## Every file, today

| file | today | first error |
|---|---|---|
| gaps/playground/expert/data_and_storage.wap | refused | line 5:16: nothing defines this name, neither the program nor the library: people.where { it.age > 18 }#1.name   # => "Bo" |
| gaps/playground/expert/errors.wap | runs |  |
| gaps/playground/expert/events_and_timers.wap | runs |  |
| gaps/playground/expert/hello_world.wap | runs |  |
| gaps/playground/expert/lists.wap | refused | line 1:2: nothing defines this name, neither the program nor the library: [x² for x in [1 2 3 4] where x > 2]   # => [9, 16] |
| gaps/playground/expert/matching.wap | refused | line 2:60: wap matches literals, names and _ so far: match 2 { 1 \| 2 => "small"; 3 to 9 => "medium"; n if n < 0 => "negative"; other  … |
| gaps/playground/expert/numbers.wap | runs |  |
| gaps/playground/expert/objects.wap | refused | line 1:20: nothing defines this name, neither the program nor the library: ada = {name: "Ada" age: 36} |
| gaps/playground/expert/types_and_classes.wap | refused | line 2:47: nothing defines this name, neither the program nor the library: [type(3), "3" is text, "3" as int, Point{x: 1 y: 2}.x]   # => [int, yes, 3, 1] |
| gaps/playground/expert/web_pages.wap | refused | line 3:8: no h1 takes (text): h1(set: map<text, any> = {}, content: function = NOTHING) as Element, line 246 of markup.wap; define h1(a: text) to take them: html { h1 { " |
| gaps/playground/expert/whole_lists_at_once.wap | refused | line 2:2: no square takes (list<int>): square(x: number), line 1 of whole_lists_at_once.wap; define square(a: list<int>) to take them: [square [1 2 3], [1 2 3].map(x => x |
| gaps/playground/guide/closures.wap | refused | line 2:21: nothing defines this name, neither the program nor the library: sort([8 3 1 5 2], { $0 > $1 })   # => [8, 5, 3, 2, 1] |
| gaps/playground/guide/conditions.wap | refused | line 3:7: nothing defines hour, neither as a function nor as a field of Instant: if now.hour < 12 then "morning" else "later" |
| gaps/playground/guide/data_and_storage.wap | refused | line 11:16: nothing defines this name, neither the program nor the library: people.where { it.age > 18 }#1.name   # => "Bo" |
| gaps/playground/guide/errors.wap | refused | line 6:1: this gives Error or number, the name holds number?: r: number? = f(-1) |
| gaps/playground/guide/events_and_timers.wap | runs |  |
| gaps/playground/guide/gpu.wap | runs |  |
| gaps/playground/guide/hello_world.wap | runs |  |
| gaps/playground/guide/lists.wap | refused | line 2:17: nothing defines this name, neither the program nor the library: friends = data [Alf, Bob] |
| gaps/playground/guide/loops.wap | refused | line 2:1: a list's items are of one type: 3 times { print "hi" }   # hi, hi, hi |
| gaps/playground/guide/matching.wap | refused | line 7:7: nothing defines this name, neither the program nor the library: day = today.weekday |
| gaps/playground/guide/modules.wap | compiles | √2 is no whole number, and wap has no exact roots yet: write √2.0 for the float |
| gaps/playground/guide/music_files.wap | compiles | no sound file samples/sound/tune.mp3 |
| gaps/playground/guide/notes_and_chords.wap | refused | line 5:16: minor is a case of each of ChordKind, Scale: write ChordKind.minor or Scale.minor: play(chord(A3, minor), 1s) |
| gaps/playground/guide/numbers.wap | refused | line 7:4: nothing defines this name, neither the program nor the library: 0.1f + 0.2          # => 0.30000000000000004 |
| gaps/playground/guide/objects.wap | refused | line 2:14: nothing defines this name, neither the program nor the library: {name: "Ada" age: 36}   # => {name: "Ada", age: 36} |
| gaps/playground/guide/paint.wap | compiles | cannot read samples/graphics/photo.jpg |
| gaps/playground/guide/rhythm.wap | compiles | pitches_of: no definition takes these values' types |
| gaps/playground/guide/servers.wap | refused | wap does not lower this form yet: a(href: "/square/3") { "try three squared" } |
| gaps/playground/guide/shaders.wap | runs |  |
| gaps/playground/guide/songs.wap | compiles | pitches_of: no definition takes these values' types |
| gaps/playground/guide/sound_effects.wap | refused | line 7:49: several functions have this name: write the function type wanted, 'f: (int) -> text = out': osc(C3, 1s, saw) \| lowpass(900) \| delay(0.25) \| out |
| gaps/playground/guide/types_and_classes.wap | refused | line 3:12: nothing defines this name, neither the program nor the library: Point{x: 1 y: 2}.x   # => 1 |
| gaps/playground/guide/values_that_follow.wap | runs |  |
| gaps/playground/guide/wap_reads_itself.wap | refused | line 2:69: nothing defines this name, neither the program nor the library: shown(code: Node): text := if code is Key(left, op, right) then "(${op} ${shown( … |
| gaps/playground/guide/wap_reads_wap.wap | refused | line 3:2: nothing defines this name, neither the program nor the library: data($a + $b) => evaluate(a) + evaluate(b) |
| gaps/playground/guide/web_pages.wap | refused | wap does not lower this form yet: b(class: "fat") { "hello" } |
| gaps/playground/guide/whole_lists_at_once.wap | refused | line 3:1: no square takes (list<int>): square(x: number), line 2 of whole_lists_at_once.wap; define square(a: list<int>) to take them: square [1 2 3]   # => [1, 4, 9] |
| gaps/playground/primer/data.wap | refused | line 2:24: nothing defines this name, neither the program nor the library: person = { name: "Ada" age: 30 tags: ["math" "code"] address: {city: "London"} } |
| gaps/playground/primer/effects.wap | runs |  |
| gaps/playground/primer/errors.wap | refused | line 5:5: nothing defines try, neither as a function nor as a field of float: t = try 10 / 0 |
| gaps/playground/primer/events_and_reactive_values.wap | refused | line 5:22: nothing defines this name, neither the program nor the library: on alarm { alarms += it.level } |
| gaps/playground/primer/functions.wap | refused | line 2:32: a function that calls itself and gives a value needs its full result type: write 'fib(…): int := …': fib(n) := if n < 2 then n else fib(n - 1) + fib(n - 2) |
| gaps/playground/primer/graphics.wap | refused | line 7:1: no paint takes (Shader, int, int, map<text, int>): paint(shown: Shader, width: int, height: int, values: map<text, any> = {}), line 40 of shaders.wap; paint(sho |
| gaps/playground/primer/lists.wap | refused | line 8:27: nothing defines this name, neither the program nor the library: [[1 2 3 4] where it > 2, [x² for x in 1…4 where x > 2], square [1 2 3]]   # => [ … |
| gaps/playground/primer/loops.wap | refused | line 6:1: no place to assign: a name, a variable, a part or an item: for (a, b) in [(1, 2), (3, 4)] { total += a * b } |
| gaps/playground/primer/modules.wap | refused | line 2:13: nothing defines this name, neither the program nor the library: import cbrt from "m" |
| gaps/playground/primer/numbers.wap | runs |  |
| gaps/playground/primer/pages.wap | refused | line 14:36: nothing defines this name, neither the program nor the library: post "/api/users" { users.add(User(it.body, 0)); count(users) } |
| gaps/playground/primer/tasks_and_channels.wap | refused | line 6:39: a function value made before reads count, which this changes: for k in 1 to 4 { jobs.add(go { count += 1 }) } |
| gaps/playground/primer/test_word.wap | runs |  |
| gaps/playground/primer/text.wap | refused | line 2:68: several functions have this name: write the function type wanted, 'f: (int) -> text = to': ["ab" + "cd", "n=${n}", #"wap", "wap".upper, 3 times "ab", "wap"#(2 |
| gaps/playground/primer/truth_and_conditions.wap | refused | line 7:21: wap does not lower this form yet: switch 3 { 1: "one" 3: "three" default: "many" }   # => "three" |
| gaps/playground/primer/types_and_classes.wap | refused | line 4:52: nothing defines speak, neither as a function nor as a field of Dog: [type(3), "3" is text, "3" as int, Dog{name: "Rex"}.speak]   # => [int, yes, 3,  … |
| gaps/playground/tour/arguments.wap | refused | line 3:23: no sum takes (numbers): sum(xs: list<int>) as int, line 97 of types.wasm; sum(xs: list<float>) as float, line 98 of types.wasm; define sum(a: numbers) to take  |
| gaps/playground/tour/arrays.wap | refused | line 2:6: no # takes (Type, int): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of ty |
| gaps/playground/tour/broadcasting.wap | refused | line 4:2: no square takes (list<int>): square(x: number), line 2 of broadcasting.wap; define square(a: list<int>) to take them: [square [1 2 3], square(all xs)]   # => [[ |
| gaps/playground/tour/c_libraries.wap | refused | cannot read /home/user/wap/gaps/playground/tour/zlib.wasm |
| gaps/playground/tour/changing_variables.wap | refused | line 4:3: the typing stage reads only kernel forms: x max= 10 |
| gaps/playground/tour/classes.wap | refused | line 4:11: nothing defines speak, neither as a function nor as a field of Dog: Dog("Rex").speak   # => "Rex makes a sound: woof" |
| gaps/playground/tour/cleanup.wap | refused | line 88:25: no Handler takes (PageEvent, function): Handler(event: PageEvent, act: (any) -> any), line 19 of markup.wap; define Handler(a: PageEvent, b: function) to take |
| gaps/playground/tour/components.wap | refused | line 6:28: this could change the Local count (line 5:2) or make a new variable here: write 'let count = …' for a new one: div { button { on click { count += 1 }; "+" }; |
| gaps/playground/tour/constants.wap | runs |  |
| gaps/playground/tour/counting_up_and_down.wap | runs |  |
| gaps/playground/tour/derived_signals.wap | refused | line 7:41: nothing defines this name, neither the program nor the library: on change total { print "total is now ${it}" }        # total is now 15 |
| gaps/playground/tour/element_events.wap | refused | line 88:25: no Handler takes (PageEvent, function): Handler(event: PageEvent, act: (any) -> any), line 19 of markup.wap; define Handler(a: PageEvent, b: function) to take |
| gaps/playground/tour/emit_and_on.wap | refused | line 4:42: nothing defines this name, neither the program nor the library: on overheat { print "cooling down from ${it.degrees}" }   # cooling down from 97 |
| gaps/playground/tour/fine_updates.wap | refused | line 9:2: wap does not lower this form yet: p(class: derived { if done then "done" else "open" }) { "state" } |
| gaps/playground/tour/form_binding.wap | refused | line 5:26: no input has parameters of these names: input(set: map<text, any> = {}, content: function = NOTHING) as Element, line 256 of markup.wap: html { label { ["Name  |
| gaps/playground/tour/forms.wap | refused | line 9:3: wap does not lower this form yet: form(method: "post", action: "/items") { input(name: "item"); button { "add" } } |
| gaps/playground/tour/game_of_life.wap | refused | line 8:1: no place to assign: a name, a variable, a part or an item: for (x, y) in [(1, 0), (2, 1), (0, 2), (1, 2), (2, 2)] { |
| gaps/playground/tour/gpu_map.wap | runs |  |
| gaps/playground/tour/keyed_list.wap | refused | wap does not lower this form yet: li(key: (Get todo "id")) { (Get todo "text") } |
| gaps/playground/tour/lazy_ranges.wap | compiles | wap: /tmp/claude-0/-home-user-wap/093f16a0-53af-5d53-ba1d-d94a00a9750c/scratchpad/run/lazy_ranges.8751.wasm passed the memory cap of 12 GB ( |
| gaps/playground/tour/let_and_var.wap | refused | line 3:1: no place to assign: a name, a variable, a part or an item: var count = 1 |
| gaps/playground/tour/listeners.wap | refused | line 5:28: nothing defines this name, neither the program nor the library: on change t { print "t = ${it}" }               # t = 35, then t = 40 |
| gaps/playground/tour/markup_page.wap | refused | line 3:8: no h2 takes (text): h2(set: map<text, any> = {}, content: function = NOTHING) as Element, line 247 of markup.wap; define h2(a: text) to take them: html { h2 { " |
| gaps/playground/tour/matching.wap | refused | line 3:27: nothing defines this name, neither the program nor the library: page find {type: "image", src}   # => ["logo.png", "cat.jpg"] |
| gaps/playground/tour/mouse.wap | compiles | painted 48×24: /tmp/warp-ZMjIZq/paint-85.png |
| gaps/playground/tour/numbers.wap | runs |  |
| gaps/playground/tour/on_exit.wap | runs |  |
| gaps/playground/tour/page_events.wap | refused | line 88:25: no Handler takes (PageEvent, function): Handler(event: PageEvent, act: (any) -> any), line 19 of markup.wap; define Handler(a: PageEvent, b: function) to take |
| gaps/playground/tour/polyglot_calls.wap | refused | line 6:38: nothing defines this name, neither the program nor the library: [add(1, 2), twice(21), [1 2 3].map { $0 * 10 }, plus(all [1 2 3], 10), greet(per … |
| gaps/playground/tour/properties.wap | refused | line 8:1: no fahrenheit takes (Temperature, int): ; define fahrenheit(a: Temperature, b: int) to take them: water.fahrenheit = 212 |
| gaps/playground/tour/routes.wap | refused | line 5:35: wap does not lower this form yet: route "/" { div { h1 { "Users" }; a(href: "/users/2") { "Bo" } } } |
| gaps/playground/tour/shader.wap | refused | line 9:3: no paint takes (Shader, int, int, map<text, float>): paint(shown: Shader, width: int, height: int, values: map<text, any> = {}), line 40 of shaders.wap; paint(s |
| gaps/playground/tour/shader_mouse.wap | compiles | no C function wgpuCreateInstance in this executable or the libraries it links (wgpu_native) |
| gaps/playground/tour/signals_in_lists.wap | refused | line 3:80: nothing defines this name, neither the program nor the library: watch_all(xs: list<Signal>) := for s in xs { on change s { print "changed to ${i … |
| gaps/playground/tour/styles.wap | refused | line 8:2: wap does not lower this form yet: p(class: "card", style: derived { {color: if dark then "white" else "black", bac … |
| gaps/playground/tour/swap.wap | runs |  |
| gaps/playground/tour/system_values.wap | refused | line 3:32: nothing defines this name, neither the program nor the library: on change dark_mode { print(if it then "dark mode on" else "light mode on") } |
| gaps/playground/tour/tab_channels.wap | compiles | text: no record of this value's type has this field |
| gaps/playground/tour/task_beside.wap | runs |  |
| gaps/playground/tour/timer_ticks.wap | refused | line 5:4: wap does not lower this form yet: at 9:00 { print "good morning" } |
| gaps/playground/tour/transitions.wap | refused | wap does not lower this form yet: li(key: (Get todo "id"), starting_style: { opacity: 0 }, transition: "opacity 15 … |
| gaps/playground/tour/wasm_modules.wap | refused | line 3:2: nothing defines this name, neither the program nor the library: [demo.functions, demo.fib(50)]   # => [["fib"], 12586269025] |
| gaps/playground/tour/welcoming_errors.wap | runs |  |
| gaps/samples/acceleration/gpu_arrays.wap | refused | line 7:23: no .* takes (list<float>, list<int>): .*(xs: list<T>, ys: list<T>) as list<T>, line 65 of lists.wap; .*(xs: list<T>, y: T) as list<T>, line 69 of lists.wap; de |
| gaps/samples/acceleration/gpu_f16.wap | refused | line 12:22: this gives float, its place holds f16: halves: list<f16> = [0.25, 1.5, 1000, 0.1] |
| gaps/samples/acceleration/gpu_map.wap | refused | line 9:6: no # takes (Type, int): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of ty |
| gaps/samples/acceleration/gpu_million.wap | refused | line 7:6: no # takes (Type, int): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of ty |
| gaps/samples/advanced/filled_circle.wap | runs |  |
| gaps/samples/advanced/mandelbrot_canvas.wap | runs |  |
| gaps/samples/advanced/neural_net.wap | refused | no place to assign: a name, a variable, a part or an item: (input, target) = (Get held·172 at·172) |
| gaps/samples/advanced/self_parser.wap | compiles | shown: this value is of another shape than the Node wanted at /home/user/wap/gaps/samples/advanced/self_parser.wap:5:1 |
| gaps/samples/algorithms/swap_sort.wap | refused | line 10:18: a list's items are of one type: if A[i] < A[j] { A[i], A[j] = A[j], A[i] } |
| gaps/samples/clustering/emeans.wap | refused | line 89:5: nothing defines this name, neither the program nor the library: if painting_headless_frame { draw_race(1) } |
| gaps/samples/conditions/control_flow.wap | refused | line 29:13: wap matches literals, names and _ so far: n if n < 0 => "negative" |
| gaps/samples/crates/regex_and_sha2.wap | refused | line 5:5: nothing defines this name, neither the program nor the library: use crate "regex@1" |
| gaps/samples/errors/errors.wap | refused | line 5:13: this bracket closes no open bracket: dasf }{SFd][sdaf][]{}{sdfa][fds]a[]as[f][asdf][dasf][fsda][fsda][}{}{]asd[f][asd … |
| gaps/samples/errors/try_failed_json.wap | refused | line 5:9: nothing defines theme, neither as a function nor as a field of any: settings.theme   # light |
| gaps/samples/events/effects.wap | runs |  |
| gaps/samples/events/ticks.wap | runs |  |
| gaps/samples/functions/block_arguments.wap | refused | line 12:1: a list's items are of one type: 3 times { |
| gaps/samples/functions/code_as_data.wap | refused | line 5:2: nothing defines this name, neither the program nor the library: data($a + 0) => a |
| gaps/samples/functions/functions.wap | refused | line 20:10: wap does not lower this form yet: result = square(all numbers) |
| gaps/samples/functions/list_overloads.wap | refused | line 25:21: no # takes (notes): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of type |
| gaps/samples/functions/queens.wap | refused | line 24:38: this gives function, its place holds int: count_queens(n: int): int := place(n times [0], 0, n) |
| gaps/samples/functions/warp_reads_warp.wap | refused | line 7:2: nothing defines this name, neither the program nor the library: data($a + $b) => evaluate(a, bindings) + evaluate(b, bindings) |
| gaps/samples/functions/y_combinator.wap | refused | line 8:46: no * takes (int, ø): *(a: int, b: int) as int, line 46 of prelude.wap; *(a: float, b: float) as float, line 94 of prelude.wap; *(t: text, times: int) as text, |
| gaps/samples/geometry/pga_visual.wap | refused | line 131:56: no sketch takes (int, Color): sketch(x: Multivector, color: Color), line 92 of pga_draw.wap; sketch(s: Sphere, color: Color), line 120 of pga_draw.wap; sketc |
| gaps/samples/golf/arabic-to-roman.short.wap | refused | line 1:34: no place to assign: a name, a variable, a part or an item: use os;for args: {n=int(it);r="";for (v,s) in [(1000,"M"),(900,"CM"),(500,"D"),( … |
| gaps/samples/golf/arabic-to-roman.wap | refused | line 8:2: no place to assign: a name, a variable, a part or an item: for (value, symbol) in symbols { |
| gaps/samples/golf/quine.wap | runs |  |
| gaps/samples/gpu/aquarium.wap | refused | line 249:51: nothing defines this name, neither the program nor the library: if no madai { madai = fish_mesh(read(fish_beside(program_folder()))) } |
| gaps/samples/gpu/fish.wap | refused | line 50:49: nothing defines this name, neither the program nor the library: if no fish { fish = fish_mesh(read(fish_beside(program_folder()))) } |
| gaps/samples/gpu/fish_mesh.wap | refused | line 127:114: this reads as a call of each of #(r: Range) as int, line 45 of types.wasm; #(t: text) as int, line 165 of types.wasm; write the arguments' types or the type |
| gaps/samples/gpu/gpu_visualizer.wap | compiles | [compiles, run failed 124] |
| gaps/samples/gpu/julia.wap | refused | line 10:19: nothing defines this name, neither the program nor the library: z = (x / width - ½) * 3 + (y / height - ½) * 2 * ⅈ |
| gaps/samples/gpu/kaleidoscope.wap | refused | line 65:1: no on_key takes (Moment): on_key(heard: (Key) -> any) as Listener, line 66 of keys.wap; define on_key(a: Moment) to take them: on_key { exit } |
| gaps/samples/gpu/lava_lamp.wap | compiles | show: no show takes this value's type |
| gaps/samples/gpu/manual_3d_object_viewer.wap | refused | line 46:27: no # takes (list<text>, text): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line |
| gaps/samples/gpu/northern_lights.wap | refused | line 73:1: no on_key takes (Moment): on_key(heard: (Key) -> any) as Listener, line 66 of keys.wap; define on_key(a: Moment) to take them: on_key { exit } |
| gaps/samples/gpu/ocean.wap | refused | wap does not lower this form yet: max(curve, 0) . ^ 1.06 .- luminance |
| gaps/samples/gpu/ocean_sunset.wap | refused | wap does not lower this form yet: max(curve, 0) . ^ 1.06 .- luminance |
| gaps/samples/gpu/ringed_planet.wap | refused | line 102:1: no on_key takes (Moment): on_key(heard: (Key) -> any) as Listener, line 66 of keys.wap; define on_key(a: Moment) to take them: on_key { exit } |
| gaps/samples/gpu/rings.wap | refused | line 58:12: no paint takes (Shader, int, int, map<text, Picture>): paint(shown: Shader, width: int, height: int, values: map<text, any> = {}), line 40 of shaders.wap; pai |
| gaps/samples/gpu/scene_3d.wap | refused | line 11:41: no color takes (Placed): color(n: int) as Color, line 51 of color.wap; color(css: text) as Color, line 54 of color.wap; define color(a: Placed) to take them:  |
| gaps/samples/gpu/sdf_scene.wap | refused | line 55:8: nothing defines this name, neither the program nor the library: color .^ (1 / 2.2) |
| gaps/samples/gpu/stripes.wap | runs |  |
| gaps/samples/gpu/voronoi.wap | refused | line 9:9: no floor takes (list<float>): floor(x: float) as float, line 208 of prelude.wap; define floor(a: list<float>) to take them: cell = floor(p) |
| gaps/samples/gpu/warp_compiled_wgsl_shader.wap | refused | line 12:33: nothing defines this name, neither the program nor the library: hue(h) := 0.5 .+ 0.5 .* [cosine(tau * h), cosine(tau * (h + 0.33)), cosine(tau * … |
| gaps/samples/graphics/color_swatches.wap | refused | line 35:1: nothing defines test, neither as a function nor as a field of bool: test bands_hold() |
| gaps/samples/graphics/ez_forest.wap | refused | line 657:5: nothing defines this name, neither the program nor the library: if window_possible() or not ("still" in args) { view = painted(window.width, win … |
| gaps/samples/graphics/finger_paint.wap | refused | line 39:13: this name is read before any value is given to it: if down or was_down { |
| gaps/samples/graphics/fluid_25d.wap | refused | line 57:14: the program changes frame_i after this function is defined: write 'global frame_i' in the function, so it reads frame_i as it is when called: seconds() := fra |
| gaps/samples/graphics/fluid_flame_mouse.wap | refused | line 63:14: the program changes frame_i after this function is defined: write 'global frame_i' in the function, so it reads frame_i as it is when called: seconds() := fra |
| gaps/samples/graphics/function_fields.wap | refused | line 27:1: no on_key takes (Moment): on_key(heard: (Key) -> any) as Listener, line 66 of keys.wap; define on_key(a: Moment) to take them: on_key { exit } |
| gaps/samples/graphics/gaussian_splats.wap | refused | line 53:47: no median takes (list<float32>): median(xs: list<float>) as float, line 129 of list.wap; median(xs: list<int>) as float, line 130 of list.wap; define median(a |
| gaps/samples/graphics/julia_sliders.wap | refused | line 29:2: nothing defines this name, neither the program nor the library: ½ .+ ½ .* cosine([3, 3.6, 4] .+ t * 20) # palette |
| gaps/samples/graphics/load_bmp.wap | compiles | cannot read picture.bmp |
| gaps/samples/graphics/load_jpeg.wap | compiles | cannot read photo.jpg |
| gaps/samples/graphics/make_image.wap | runs |  |
| gaps/samples/graphics/meshlet_grid.wap | refused | line 23:8: no grid_levels takes (int, int, list<int>): grid_levels(cells_x: int, cells_y: int, heights: list<float>) as list<MeshLevel>, line 91 of meshlets.wap; define g |
| gaps/samples/graphics/million_trees.wap | runs |  |
| gaps/samples/graphics/paint_function.wap | runs |  |
| gaps/samples/graphics/paint_text_gpu.wap | refused | line 15:22: nothing defines this name, neither the program nor the library: paper_rgb = channels(blank_color) |
| gaps/samples/graphics/plot_siren.wap | runs |  |
| gaps/samples/graphics/postcard.wap | compiles | cannot read photo.jpg |
| gaps/samples/graphics/raylib_sleep.wap | refused | line 4:8: nothing defines this name, neither the program nor the library: import InitWindow from "raylib" |
| gaps/samples/graphics/shader.wap | compiles | show: no show takes this value's type |
| gaps/samples/graphics/shader_brush.wap | refused | line 36:2: no paint takes (Shader, map<text, list<float>>): paint(shown: Shader, width: int, height: int, values: map<text, any> = {}), line 40 of shaders.wap; paint(show |
| gaps/samples/graphics/shader_fields.wap | compiles | show: no show takes this value's type |
| gaps/samples/graphics/shader_trails.wap | compiles | show: no show takes this value's type |
| gaps/samples/graphics/tree_study.wap | refused | line 214:10: nothing defines this name, neither the program nor the library: folder = program_folder() + "/ez_trees/hero/" |
| gaps/samples/graphics/webgpu.wap | compiles | no C function wgpuCreateInstance in this executable or the libraries it links (wgpu_native) |
| gaps/samples/graphics/window_size.wap | compiles | show: no show takes this value's type |
| gaps/samples/hello/natural.wap | refused | line 60:10: wap does not lower this form yet: result = (numbers where it > 0) |
| gaps/samples/hello/phrases.wap | refused | line 5:7: nothing defines this name, neither the program nor the library: class full name { given: text; family: text } |
| gaps/samples/lists/dot.wap | refused | line 6:6: no # takes (Type, int): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of ty |
| gaps/samples/lists/typed_lists.wap | refused | line 4:1: this gives list<int>, the name holds ints: scores: ints = [90, 75] |
| gaps/samples/loops/game_of_life.wap | refused | no place to assign: a name, a variable, a part or an item: (dx, dy) = (Get held·1076 at·1076) |
| gaps/samples/loops/iterators.wap | refused | line 9:1: no # takes (Countdown): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of ty |
| gaps/samples/loops/life_kotlin_ranges.wap | refused | line 48:2: no place to assign: a name, a variable, a part or an item: for (r, c) in [(0, 1), (1, 2), (2, 0), (2, 1), (2, 2)] { |
| gaps/samples/matching/code_templates.wap | refused | line 25:42: wap does not lower this form yet: print rounds(data(3 times {print 1})) == data(for i in 0..3 {print 1})  # yes |
| gaps/samples/matching/matching.wap | refused | line 18:26: nothing defines this name, neither the program nor the library: describe(v) := match v { i: int => i + 1; t: text => t + "!"; _ => "something el … |
| gaps/samples/matching/pattern_clauses.wap | refused | line 5:5: a parameter is a name, or a name and its type: fib(0) := 0 |
| gaps/samples/matching/pattern_values.wap | refused | line 7:33: nothing defines this name, neither the program nor the library: print page find {type: "image", src} |
| gaps/samples/matching/text_patterns.wap | refused | line 6:2: wap does not lower this form yet: "0x" + h: hex => from_base(h, 16) |
| gaps/samples/matching/tree_patterns.wap | refused | line 16:19: a pattern's builder writes names, holes and groups, not this part yet: pattern Tagged = ["tag", $label, ..] |
| gaps/samples/modules/ask_claude.wap | runs |  |
| gaps/samples/modules/javascript.wap | refused | line 4:5: nothing defines this name, neither the program nor the library: use js Math |
| gaps/samples/modules/packages.wap | refused | cannot read /home/user/wap/gaps/packages/colors/colors.wap |
| gaps/samples/modules/rust_crates.wap | refused | line 6:5: nothing defines this name, neither the program nor the library: use cargo strsim |
| gaps/samples/modules/test_ffi_extended.wap | refused | line 10:8: nothing defines this name, neither the program nor the library: import strcmp from "c" |
| gaps/samples/native/arguments.wap | refused | line 4:13: nothing defines this name, neither the program nor the library: for i in 1..arg_count() { print arg(i) } |
| gaps/samples/native/c_calls.wap | refused | line 6:9: nothing defines this name, neither the program nor the library: import (getenv, strlen) from "c" |
| gaps/samples/native/doubling.wap | runs |  |
| gaps/samples/native/fib.wap | refused | line 5:44: no fib takes (int): fib(n: i64) as i64, line 5 of fib.wap; define fib(a: int) to take them: fib(n: i64) as i64 := if n < 2 then n else fib(n - 1) + fib(n - 2) |
| gaps/samples/native/files.wap | refused | line 4:1: nothing defines write_file, neither as a function nor as a field of text: write_file("greeting.txt", "Hello from a file") |
| gaps/samples/native/structs.wap | refused | line 9:11: no Header takes (int, int, int): Header(len: u32, tag: u8, total: i64), line 5 of structs.wap; define Header(a: int, b: int, c: int) to take them: header = Hea |
| gaps/samples/native/uses.wap | refused | line 4:15: no doubled takes (int): doubled(n: i64) as i64, line 5 of doubling.wap; define doubled(a: int) to take them: print(text_of(doubled(21))) |
| gaps/samples/numbers/bits.wap | refused | line 7:8: nothing defines this name, neither the program nor the library: print 0b101 + 1        # 6 |
| gaps/samples/numbers/dates.wap | refused | line 24:18: nothing defines this name, neither the program nor the library: break_length = 1 hour + 30 minutes |
| gaps/samples/numbers/factorial.wap | refused | line 7:18: ! is a function every program has, which takes these types already: give this one another name, or take a type the program declares, '!(s: Ship) := …': postf |
| gaps/samples/numbers/hyperreals.wap | runs |  |
| gaps/samples/numbers/measurements.wap | runs |  |
| gaps/samples/numbers/power.wap | refused | line 6:8: wap does not lower this form yet: print [2⁻¹, 2⁰, 2¹, 2², 2³, 2⁴, 2⁵, 2⁶, 2⁷, 2⁸, 2⁹, 2¹⁰]   # [1/2, 1, 2, 4, 8, 1 … |
| gaps/samples/numbers/sin.wap | refused | line 13:14: nothing defines this name, neither the program nor the library: x = angle % τ   # folded into [-2π, 2π] |
| gaps/samples/numbers/sine.wap | refused | line 6:14: nothing defines this name, neither the program nor the library: x = angle % τ   # periodic, and the series loses precision the further x leaves  … |
| gaps/samples/numbers/versions.wap | runs |  |
| gaps/samples/objects/data_structures.wap | refused | line 8:23: nothing defines this name, neither the program nor the library: mixed = data [1 "two" three 4.0]   # a word among values is data only after 'dat … |
| gaps/samples/objects/json_parser.wap | refused | line 92:13: nothing defines name, neither as a function nor as a field of any: print parsed.name           # Alice |
| gaps/samples/objects/mixins.wap | refused | line 3:7: nothing defines this name, neither the program nor the library: mixin Walker { steps: int = 0; walk() := name + " walks" } |
| gaps/samples/objects/references.wap | refused | line 17:10: no copy takes (Account): copy(xs: list<T>) as list<T>, line 36 of lists.wap; copy(xs: list<list<T>>) as list<list<T>>, line 38 of lists.wap; copy(m: map<K, V> |
| gaps/samples/physics/usd_bodies.wap | refused | line 35:14: nothing defines lines, neither as a function nor as a field of text: for line in lines(source) { |
| gaps/samples/physics/usd_collisions.wap | refused | line 20:27: nothing defines this name, neither the program nor the library: bodies = bodies_read(read(program_folder() + "/usdcraft.bodies")) |
| gaps/samples/python/numpy_matrix.wap | refused | line 3:5: nothing defines this name, neither the program nor the library: use python numpy |
| gaps/samples/python/python_modules.wap | refused | line 3:5: nothing defines this name, neither the program nor the library: use python math |
| gaps/samples/servers/hosting.wap | refused | line 8:25: nothing defines this name, neither the program nor the library: get "/fib/:n:int" { {n: it.n, fib: fib(it.n)} } |
| gaps/samples/servers/route_headers.wap | runs |  |
| gaps/samples/servers/server.wap | refused | wap does not lower this form yet: a(href: "/users/1") { "the first" } |
| gaps/samples/servers/worker.wap | refused | line 8:28: nothing defines this name, neither the program nor the library: get "/square/:n:int" { {n: it.n, square: it.n * it.n} } |
| gaps/samples/signals/signal_fields.wap | refused | line 7:56: nothing defines this name, neither the program nor the library: watch(p: Person) := on change p.age { print "age now ${it}" } |
| gaps/samples/sound/filters.wap | refused | line 16:16: minor is a case of each of ChordKind, Scale: write ChordKind.minor or Scale.minor: play(chord(A3, minor), bar(1)) |
| gaps/samples/sound/hum_blocks.wap | runs |  |
| gaps/samples/sound/music.wap | compiles | no sound player started: name one in the program, sound_player = "mpv" |
| gaps/samples/sound/rhythm.wap | compiles | pitches_of: no definition takes these values' types |
| gaps/samples/sound/signal_graph.wap | refused | line 18:16: minor is a case of each of ChordKind, Scale: write ChordKind.minor or Scale.minor: play(chord(A3, minor), bar(1)) |
| gaps/samples/sound/sound_features.wap | refused | line 6:7: nothing defines help, neither as a function nor as a field of Recording: print help(sound) |
| gaps/samples/sound/sound_kick_samples.wap | compiles | pitches_of: no definition takes these values' types |
| gaps/samples/sound/sound_patterns.wap | compiles | show: no show takes this value's type |
| gaps/samples/sound/sound_pipes.wap | refused | line 7:49: several functions have this name: write the function type wanted, 'f: (int) -> text = out': osc(C4, 1s, saw) \| lowpass(900) \| delay(0.25) \| out |
| gaps/samples/sound/stereo_sound.wap | runs |  |
| gaps/samples/sound/visualizer.wap | refused | line 24:9: no # takes (Type, int): #(letter: PitchClass, octave: int) as Note, line 140 of sound.wap; #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int |
| gaps/samples/sound/voices.wap | compiles | pitches_of: no definition takes these values' types |
| gaps/samples/storage/orm.wap | refused | line 39:3: this name reached the emitter unbound: bo.team = climbers |
| gaps/samples/storage/orm_transaction.wap | refused | line 17:4: a definition is named by a word, and this name reads as a value (null, yes, a number …): rename it: al.balance -= amount |
| gaps/samples/storage/orm_units.wap | refused | line 11:11: no Run takes (Quantity, text, Quantity): Run(distance: km, note: text, climb: m?), line 7 of orm_units.wap; define Run(a: Quantity, b: text, c: Quantity) to t |
| gaps/samples/storage/store.wap | compiles | this any holds a value of another type than the Stored wanted at /home/user/wap/gaps/samples/storage/store.wap:6:3 |
| gaps/samples/storage/todo_app.wap | refused | line 29:3: wap does not lower this form yet: form(method: "post", action: "/todos") {   # the route it sends to, as the route … |
| gaps/samples/system/crontab.wap | refused | line 47:1: wap does not lower this form yet: html(lang: "en") { |
| gaps/samples/system/unix_commands.wap | runs |  |
| gaps/samples/tasks/async.wap | runs |  |
| gaps/samples/tasks/parallel_let.wap | refused | line 9:2: nothing defines this name, neither the program nor the library: left, right = await_all [go { sum_from(depth - 1, x * 2) }, go { sum_from(depth  … |
| gaps/samples/tasks/threads.wap | refused | line 30:8: no # takes (Type, int): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of t |
| gaps/samples/text/calculator.wap | refused | line 38:46: no % takes (float, float): %(a: int, b: int) as int, line 25 of types.wasm; define %(a: float, b: float) to take them: else if op == "%" { advance(); left = l |
| gaps/samples/text/uniscript_text.wap | runs |  |
| gaps/samples/types/pattern_types.wap | refused | line 10:19: a list pattern fits a list, not Node: area(r: Pair) := r.a * r.b           # read the parts of a Pair by name |
| gaps/samples/types/polymorphism.wap | runs |  |
| gaps/samples/types/reflection.wap | refused | line 11:39: nothing defines methods, neither as a function nor as a field of Point: print "fields ${p.fields}, methods ${p.methods}" |
| gaps/samples/types/return_polymorphism.wap | runs |  |
| gaps/samples/types/return_polymorphism2.wap | runs |  |
| gaps/samples/types/types.wap | refused | line 141:77: nothing defines this name, neither the program nor the library: if path.starts_with(start) { return Rooted(folder, path[byte_count(start) ..]) } |
| gaps/samples/wasm/component_reflection.wap | refused | line 4:5: nothing defines this name, neither the program nor the library: use wasm rust_demo.wasm as demo |
| gaps/samples/wasm/wasm_interop.wap | refused | line 7:7: nothing defines this name, neither the program nor the library: use { memory, table } from "env" |
| gaps/samples/web/collatz_bars.wap | refused | wap does not lower this form yet: div(style: { display: "flex", align_items: "flex-end", height: "360px", border_b … |
| gaps/samples/web/component_binding.wap | refused | line 7:8: no input has parameters of these names: input(set: map<text, any> = {}, content: function = NOTHING) as Element, line 256 of markup.wap: div { input(bind: name, |
| gaps/samples/web/component_totals.wap | refused | line 15:3: wap does not lower this form yet: p(id: "sum") { "sum ${sum(states("count").map(kept => kept.value))}" } |
| gaps/samples/web/computed_tags.wap | refused | wap does not lower this form yet: tagged("h${section.level}") { (Get section "title") } |
| gaps/samples/web/counter.wap | refused | line 11:3: wap does not lower this form yet: p(id: "shown") { "count: ${count}" } |
| gaps/samples/web/form_submit.wap | refused | line 16:3: wap does not lower this form yet: ul(id: "list") { for guest in guests { li { guest } } } |
| gaps/samples/web/hello_div.wap | refused | line 7:8: no h1 takes (text): h1(set: map<text, any> = {}, content: function = NOTHING) as Element, line 246 of markup.wap; define h1(a: text) to take them: html { h1 { " |
| gaps/samples/web/html.wap | refused | line 4:1: wap does not lower this form yet: html(lang: "en") { |
| gaps/samples/web/html_dsl.wap | refused | line 8:8: wap does not lower this form yet: page = html(lang: "en", title: "My Page") { |
| gaps/samples/web/keyed_counters.wap | refused | wap does not lower this form yet: div(id: "all") { 	button { on click { items = reverse(items) }; "Reverse" } 	but … |
| gaps/samples/web/keyframes.wap | refused | line 12:3: wap does not lower this form yet: ul(id: "list") { for item in items { li(key: item, style: {animation: "pop 400ms … |
| gaps/samples/web/leaving_list.wap | refused | line 12:3: wap does not lower this form yet: ul(id: "list") { |
| gaps/samples/web/live_region.wap | refused | line 14:3: wap does not lower this form yet: div(aria_live: "polite") { |
| gaps/samples/web/page_custom_event.wap | refused | line 19:3: wap does not lower this form yet: p(id: "shown") { "saved ${saves} times" } |
| gaps/samples/web/page_elements.wap | refused | line 7:8: wap does not lower this form yet: page = html(title: "Greeter") { |
| gaps/samples/web/select_binding.wap | refused | line 9:22: wap does not lower this form yet: label { ["Fruit ", select(bind: fruit, aria_label: "fruit") { option { "apple" } … |
| gaps/samples/web/typed_form.wap | refused | wap does not lower this form yet: form(id: "plan") { 	label { ["Guests ", input(bind: guests)] } 	label { ["Budget … |
| gaps/samples/world/polymarket_odds.wap | refused | line 8:68: nothing defines question, neither as a function nor as a field of any: print text(round(outcome_prices(market)#1 * 100)) + "%  " + market.question |
| gaps/samples/world/strong_quakes.wap | refused | line 8:13: nothing defines title, neither as a function nor as a field of any: print quake.title + (if quake.tsunami == 1 then "  🌊 tsunami warning" else "") |
| gaps/samples/world/wikipedia_edits.wap | refused | line 9:15: nothing defines bot, neither as a function nor as a field of any: who = if edit.bot then "🤖 " + edit.user else edit.user |
