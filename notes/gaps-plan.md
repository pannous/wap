# The gaps plan: every place the playground and the samples wait on, closed by example

notes/warp-to-wap.md lists each place where a tour example, a guide or primer snippet or a sample waits on a feature.
This plan is the specification by example for closing them: each row gives the telling line of the place as it reads
in wap as designed and the mechanism that makes it run. A place is named by its path in the samples repository, or as
tour/, guide/, expert/ or primer/ and its name for a playground example or the snippets of a guide chapter. The whole
programs, the library designs the rows name (lib/markup.wap, lib/shaders.wap, lib/tests.wap and the words they add to
other libraries) and the wanted lines of the general mechanisms are kept with the tag archive/fable-gaps; each lands
with its own test.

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

Each row is one place or one family of places.

### Language, numbers, objects, text, modules (samples)

| place | the wap written (the telling line) | mechanism |
|---|---|---|
| advanced/neural_net.wap | `use matrix; hidden_weights = random_matrix(INPUTS, HIDDEN)`; `hidden, output = forward(input)`; `for (input, target) in examples { … }` | lib function (matrix words) + sugar rule (a for head is an assignment target; several values assigned) |
| advanced/self_parser.wap | `shown(code: Node): text := match code { Key(left, op, right) => "(${op} …)"; _ => text(code) }` | CORE (parse gives the Node enum; enum-case patterns on it) |
| algorithms/swap_sort.wap | `A[i], A[j] = A[j], A[i]` | sugar rule (several values assigned, items as targets) |
| errors/try_failed_json.wap | `settings = try parse("{ not json") else {theme: "light"}; settings.theme` | CORE (a field read on a dynamic value goes to its `#(x, name)`) |
| functions/block_arguments.wap | `repeats 3 { … }`; `3 times { … }`; `twice(body: block) := 2 times body` | block parameter + operator overload (times, wap/types proposal) |
| functions/functions.wap | `square := it * it`; `square(all numbers).filter(x => x > 5)`; `… \| filter(_, x => x > 5) \| sum`; `increment := plus(1, _)`; `nonlocal count` | CORE (broadcasting with all); the rest plain |
| functions/queens.wap | `is_safe(queens: list<int>, row: int, col: int): bool := …`; `place(n times [0], 0, n)` | operator overload (times of a list, wap/types proposal) |
| functions/list_overloads.wap | `play(xs: notes) := "playing ${count xs} notes"`; `total(xs: ints) := sum xs` | CORE (a plural type word is the list of its type) + type aliases ints, texts (wap/types proposal) |
| functions/code_as_data.wap | `simplify(code) := match code { data($a + 0) => a … }` | CORE (code patterns, parse as Node) |
| functions/warp_reads_warp.wap | `data($a + $b) => evaluate(a, bindings) + evaluate(b, bindings)` | CORE (code patterns, parse as Node) |
| functions/y_combinator.wap | unchanged: `half(f: function) := x => f(v => x(x)(v))` | drop candidate |
| golf/arabic-to-roman.wap | `symbols = [(1000, "M"), (900, "CM"), …]; for (value, symbol) in symbols { … }` | plain list of pairs + sugar rule (for head as target) |
| golf/arabic-to-roman.short.wap | `for (v,s) in [(1000,"M"),…]: while n>=v: {r+=s;n-=v}` | same |
| golf/quine.wap | `print format(template, [newline, …, quote, template, quote, newline])` | lib function |
| hello/phrases.wap | `class full name { … }`; `to greet a full name: …`; `(render "hello") as pdf` | sugar rule (to-phrases, wiki/matching.md) + drop candidate (multi-word class names) |
| hello/natural.wap | `result = (numbers where it > 0).sort(by: it => abs(it)).slice(0, 10)` | operator overload with a block operand (where, wap/types proposal) |
| objects/references.wap | `use tests; test ours.balance == mine.balance; backup = copy(mine)` | lib function (test) + CORE (copy of an instance: one generic copy over any class) |
| types/polymorphism.wap | `use tests; test combine(1.1, 2.2) == 3.3` | lib function |
| types/return_polymorphism2.wap | `use tests; test oki2 == "Integer 2"` | lib function |
| types/return_polymorphism.wap | `sample(): int := 7; sample(): text := "seven"; "hi " + (sample() as text)` | plain (variants by result type, with their parentheses) |
| types/types.wap | `class Person { … email: text? = ø }; enum Color { red, green, blue, rgb(r: int, g: int, b: int) }; class Stack<T> { … }; type Predicate<T> = T -> bool` | class / enum (plain) |
| types/pattern_types.wap | `pattern Pair = [$a: int, $b: int]; area(r: Pair) := r.a * r.b` | CORE (named patterns as types) |
| types/reflection.wap | `p.fields`, `p.methods`, `area.params`, `area.signature`, `area.body` | CORE (reflection words) |
| lists/typed_lists.wap | `scores: ints = [90, 75]`; `mixed: list<any> = [1]`; `line = 5 times "-="` | type alias + operator overload (wap/types proposal) |
| lists/dot.wap | `use matrix; xs = float[n]; d1 = xs ∘ ys` | operator overload (∘) + overload of # for a type (wap/types proposal) |
| loops/game_of_life.wap | `global grid: list<bool> = (width * height) times [no]`; `for (dx, dy) in [(1, 0), …]` | sugar rule (for head as target) + times |
| loops/life_kotlin_ranges.wap | `for (r, c) in [(0, 1), …] {` | sugar rule (for head as target) |
| loops/iterators.wap | `class Countdown { n: int; next() := … }; for x in Countdown(3) { print x }` | CORE (a for loop over any value with next(), until ø) |
| matching/code_templates.wap | `data($a - $b) => data($b - $a)`; `rules { … }` | CORE (code patterns and templates) |
| matching/matching.wap | `0 to 12 => …; Saturday \| Sunday => …; i: int => …; [first, ...rest] => …; {status: 301 \| 302} => …` | sugar rule (match arms are patterns, wiki/pattern-matching.md) |
| matching/pattern_clauses.wap | `fib(0) := 0; fib(n) := …; total([first, ...rest]) := …` | sugar rule (clauses lower to one match) |
| matching/pattern_values.wap | `page find {type: "image", src}` | sugar rule (find / replace with patterns) |
| matching/text_patterns.wap | `"0x" + h: hex => from_base(h, 16)` | sugar rule (text patterns) |
| matching/tree_patterns.wap | `pattern Tagged = ["tag", $label, ..]`; `page replace {…} with {…}` | sugar rule (patterns) |
| conditions/control_flow.wap | `n if n < 0 => "negative"` | sugar rule (guards in match arms) |
| objects/data_structures.wap | `colors = data [red green blue]`; `mixed = data [1 "two" three 4.0]` | CORE (data keeps words as symbols) |
| objects/json_parser.wap | `obj: map<text, any> = {}`; `parse_json(source: text): any`; `print parsed.name` | CORE (field read on a dynamic value); the parser itself plain |
| objects/mixins.wap | `mixin Walker { steps: int = 0; walk() := name + " walks" }; class Duck with Walker, Swimmer { name: text }` | sugar rule (mixin: its fields and methods copied into the class) |
| numbers/bits.wap | `use bits; print binary(5)`; `0b101 + 1`; `7 modulo 3`; `3 is not 4` | lib function (binary) + CORE (reader: 0b literals) + alias rows (modulo, is not) |
| numbers/dates.wap | `use time; noon = date 2024-07-01T12:00Z`; `leap_day = date 2024-02-29`; `zoned(date(2030-07-01T09:30), "America/New_York")` | phrase parameter; zoned, fields (.year, .weekday, .day_of_year) and spaced units `1 hour` are library work left |
| numbers/factorial.wap | `postfix operator !(n: int) := factorial(n); test factorial(1000) > 10 ^ 2500; 5!` | operator overload (a program's overload for int beats the generic unwrap) + CORE (unbounded ints) |
| numbers/hyperreals.wap | `print ε < 0.0001; print ω - 1000 < ω` | operator overload (compare of a Hyperreal with a float) |
| numbers/measurements.wap | `use units; use uncertain; use measured; length = 6.0m ± 0.3m; area.certainly_above(10 * 1m²)` | operator overload (± of quantities) + class Measured + methods |
| numbers/power.wap | `print [2⁻¹, 2⁰, 2¹, …, 2¹⁰]; use tests; test pow(2, 10) == 2 ^ 10` | CORE (reader: a superscript run is a power) + lib function (test) |
| numbers/sin.wap | `sine(angle: float): float := { x = angle % τ; if x >= π { x = x - τ } … }` | plain function |
| numbers/sine.wap | `sine(angle: float): float := { if angle < 0 { return -sine(-angle) } … }; sine(π / 2) ≈ 1` | plain function |
| numbers/versions.wap | `use version; print version 1.2.3 < version 1.10.0` | word parameter + operator overload |
| text/calculator.wap | `parse_expr(): float := …; apply(name: text, arg: float): float; raise "Unknown function: " + name` | plain functions |
| text/uniscript_text.wap | `use uniscript; print uniscript("<:alpha/> <:fracture A/> <:infinity/>")`; `"${entity("alpha")} + ${entity("beta")}"` | lib function + class Style |
| system/unix_commands.wap | `use shell; count(ls("~"))`; `(sh uname -s)#1`; `profile = "~/.profile"` | lib function + phrase parameter (sh) |
| world/polymarket_odds.wap, world/strong_quakes.wap, world/wikipedia_edits.wap | `market.question`; `quake.title`; `edit.bot` | CORE (field read on a dynamic value) |
| physics/usd_bodies.wap, physics/usd_collisions.wap | `b = Body{ name: w#2, … }`; `World{ bodies: bodies, … }` | class (brace construction glued to the name) |
| modules/ask_claude.wap | `use agent; summary = try agent("Summarize …: ${notes}") else "no answer …"` | lib function; typed answers `agent("33/3", int)` take the type as a value |
| native/fib.wap, native/structs.wap, native/uses.wap | `@primitive; fib(n: i64) as i64 := …; fib 30` | extension (primitive files; a numeral takes the sized int type its parameter names) |
| native/arguments.wap, native/files.wap | `arg_count()`, `arg(i)`; `write_file`, `read_file` | host (words of a primitive program) |
| native/c_calls.wap, modules/test_ffi_extended.wap | `import (getenv, strlen) from "c"`; `import strcmp from "c"` | extension (named foreign imports, wiki/effects.md) |
| modules/rust_crates.wap, crates/regex_and_sha2.wap | `use cargo strsim`; `use crate "regex@1"` | host (crates as wasm modules) |
| modules/javascript.wap | `use js Math` | host (browser) |
| modules/packages.wap | `use "../../packages/colors/colors.wap"` | host (the package folder is not beside the project) |
| python/numpy_matrix.wap, python/python_modules.wap | `use python numpy` | host |
| wasm/component_reflection.wap, wasm/wasm_interop.wap | `use wasm rust_demo.wasm as demo`; `use { memory, table } from "env"` | host / extension |
| errors/errors.wap | unchanged: deliberate parse errors | expected failure |

### Events, signals, timers, tasks, storage, sound (samples)

| place | the wap written (the telling line) | mechanism |
|---|---|---|
| samples/events/effects.wap | `enum Ask { tax_rate }; price(net: float): float := net * (1 + emit tax_rate); on tax_rate { 0.2 }` | enum + lib function (emit gives the last handler's value); `effects of f` stays the language's reflection |
| samples/events/ticks.wap | `global ticks = 0; on every(200ms) { ticks += 1; … }` | lib function + block parameter |
| samples/signals/signal_fields.wap | `class Person { name: text; age: Signal }; watch(p: Person) := on change p.age { print "age now ${it}" }` | class + block parameter; the handler's `it` is the value written |
| samples/tasks/async.wap | `user = go { fetch_user(7) }; print await_all(jobs); await_any([slow, quick]); parallel([1, 2, 3], square); counted = after { done } { count }; global done = no` | lib functions + block parameters (go, after), `shared` is `global` |
| samples/tasks/parallel_let.wap | `left, right = await_all [go { sum_from(depth - 1, x * 2) }, go { sum_from(depth - 1, x * 2 + 1) }]` | lib function; taking the list apart is the language's multi-value assignment (sugar) |
| samples/tasks/threads.wap | `a = go { work(500ms) }; total = await(a) + await(b) + await(c); hits = int[1]` | lib functions; `int[n]` an overload of # for a type (wap/types) |
| samples/storage/store.wap | `a = stored("a", 1); a += 1; print a` | class Stored with get/set (a value whose writes persist) |
| samples/storage/orm.wap | `people = table(Person); people.add(Person("Ann", 7)); grown = people where it.age > 18; people.row(bo); people.save(bo)` | class Table + lib functions; `where` an overload for Table |
| samples/storage/orm_transaction.wap | `transfer(amount: int) := transaction { al.balance -= amount; … accounts.save(al) }` | block parameter (transaction) + class Table |
| samples/storage/orm_units.wap | `class Run { distance: km; note: text; climb: m? }; runs = table(Run); runs where it.distance > 5km` | class Table; unit-typed fields are the language's (wiki/unit.md) |
| samples/clustering/emeans.wap | `on Key.escape { exit() }; on Key.space { round_number += 1; new_round() }` | enum Key + overload of on |
| samples/sound/filters.wap | `wave_shape = sawtooth; filter = Filter.lowpass; play([A2, C3, E3, A3], beat(1/2)); play(chord(A3, minor), bar(1))` | enums Wave, Filter; settings are the module's globals |
| samples/sound/signal_graph.wap | `delay_time = beat(3/8); play(chord(A3, minor), bar(1))` | as filters.wap |
| samples/sound/hum_blocks.wap | `hum(block: list<float>, t: float) := for i in 1 to #block { block#i = … }; play(hum, 3s)` | lib overload of play for a block-filling function |
| samples/sound/stereo_sound.wap | `two_tones(left: list<float>, right: list<float>, t: float) := { … }; play(two_tones, 3s)` | lib overload of play (two blocks: stereo); `linear` dropped |
| samples/sound/music.wap | `play [C4, D4, E4, F4, G4]; play(220Hz, 300ms, square); play "c4 e4 g4 [c4 g4]"` | lib function; music as data is the text notation play reads already |
| samples/sound/rhythm.wap | `play([C4, E4, G4, B4.flat], beat(1/2)); play(F3.sharp + A3 + C4.sharp, beat(1)); play(A3 + C4 + E4, beats(2))` | lib functions sharp, flat (a method of Note) |
| samples/sound/sound_features.wap | `print help(sound); for word in dir(sound) { print help(word); print word.definition }` | extension: a module as a value with its words and their comments (reflection, wiki/reflection.md) |
| samples/sound/sound_kick_samples.wap | `save(sound, "kick.wav"); kick = sample("kick.wav"); play(kick, 2)` | lib functions; paths are texts |
| samples/sound/sound_patterns.wap | `offbeat() := play([rest, G4, rest, G4 ~ 1/2, G4 ~ 1/2], beat(1)); bass_voice = live_loop 4 { bass() }` | operator overload ~ (tie), rest a nullary word, block parameter (live_loop) |
| samples/sound/sound_pipes.wap | `osc(C4, 1s, saw) \| lowpass(900) \| delay(0.25) \| out; hall = bus() \| reverb(0.5); osc(C4, 0.5s) \| hall` | class Stage + operator overload \| (signal \| stage, bus \| stage, signal \| bus) |
| samples/sound/visualizer.wap | `tune = [C4, E4, G4, [C4, E4, G4], …]; song = melody_samples(tune, 0.25); shown = float[bands]` | lib overload melody_samples(notes, seconds); `float[n]` (wap/types) |
| samples/sound/voices.wap | `3 times { bass = go { play([C3, G2, A2, F2], beat(1)) }; …; await bass }` | infix operator times with a block (wap/types) + lib go |
| playground: system values | `use system; on change dark_mode { … }; if online { … }` | lib signals written by the host's exports |
| playground: channels | `on message_from("chat") { print it.text }; send({text: "hi"}, to: "chat")` | class Named + overload of on, lib function send |
| playground: timers | `at 9:00 { … }; on every(friday, at: "17:00") { … }; on every(weekdays, at: "9:00") { … }` | word parameter (the clock time), enum Day |
| playground: emit and on, listeners | `enum Machine { ping, overheat }; on ping { … }; emit ping; emit(overheat, {degrees: 97}); h = on ping { … }; remove h; #listeners(ping)` | enum + generic lib functions on, emit, listeners, remove, once_on |
| playground: signals | `total = derived { price * count }; whenever total > 10 { … }; on change total { print it }` | lib function derived (tracks the signals its block reads) |
| playground: tasks | `go { sleep(100ms); print "late" }` | lib: the tasks nobody awaited finish in `export finished()` |
| playground: on key | `on key { if it == Key.space { … } }` | enum Keyboard { key } + overload of on |

### Markup and servers (samples)

| place | the wap written | mechanism |
|---|---|---|
| samples/web/hello_div.wap | `html { h1 { "hello" }; p { "…" } }` | lib function (tag) + block parameter |
| samples/web/counter.wap | `button { on click { count += 1 }; "+1" }; p(id: "shown") { "count: ${count}" }` | block parameter + enum PageEvent + overload of on |
| samples/web/form_submit.wap | `form { on submit { guests += ["${it.name} (${it.age})"] }; input(name: "name", …) }` | block parameter (handler's `it` = the fields), named arguments |
| samples/web/page_elements.wap | `element(page, "who")`, `value_of("who")`, `focus(element(page, "who"))` | lib function |
| samples/web/component_totals.wap | `count = state(start, "count")`; `states("count")#1.value = 0` | lib function (a component is a function giving an Element; state kept by place) |
| samples/web/keyed_counters.wap | `for item in items { keyed(item) { Counter(item) } }` | lib function + block parameter |
| samples/web/component_binding.wap | `input(bind: name, aria_label: "name")` | named arguments gathered into a map parameter |
| samples/web/computed_tags.wap | `tagged("h${section.level}") { section.title }` | lib function |
| samples/web/collatz_bars.wap | `bars = [div(style: {width: "1px", …}) for steps in lengths]`; `div(style: {…}) { bars }` | lib function (elements are values; a list a block ends in is its content) |
| samples/web/html.wap | `style({".form-group": {margin: "8px 0"}})`; `label(for: "email") { … }`; `button(class: ["btn", "btn-info"])` | lib function, style sheet as a map |
| samples/web/html_dsl.wap | `html(lang: "en", title: "My Page") { header { h1 { "Welcome" }; nav { a(href: "/") { "Home" } } } }` | lib function + named arguments |
| samples/web/keyframes.wap | `li(key: item, style: {animation: "pop 400ms"}, leave: "pop 400ms reverse") { item }` | lib function; nested map as CSS |
| samples/web/leaving_list.wap | `li(key: todo.id, starting_style: {opacity: 0}, style: {transition: "…"}) { todo.text }` | lib function |
| samples/web/live_region.wap | `go { people = parse(fetch(url)) }`; `div(aria_live: "polite") { if people is empty { … } else { ul { … person.login … } } }` | lib function; the live region is an attribute the program writes |
| samples/web/page_custom_event.wap | `enum Notice { saved }`; `emit(saved, {count: saves})`; `script { "…" }` | enum + lib function emit |
| samples/web/select_binding.wap | `select(bind: fruit, aria_label: "fruit") { option { "apple" }; … }` | lib function (bind takes a signal) |
| samples/web/typed_form.wap | `global guests = signal(2)`; `input(bind: guests)` (the field's kind from the value's type) | lib function |
| samples/servers/hosting.wap | `get "/fib/:n:int" { {n: it.n, fib: fib(it.n)} }` | block parameter, the path's parameters its `it` |
| samples/servers/route_headers.wap | `get "/teapot" { status 418; header "X-Wap" "brewed"; "short and stout" }` | lib function + block parameter |
| samples/servers/worker.wap | `get "/square/:n:int" { {n: it.n, square: it.n * it.n} }` | block parameter with `it` |
| samples/servers/server.wap | `users = table(User)`; `route "/users/:id:int" { div { h1 { "User ${users#(it.id).name}" } } }`; `page_at("/")` | lib function (table, route), class |
| samples/storage/todo_app.wap | `todos = table(Todo)`; `todos.where { not it.done }`; `form(method: "post", action: "/todos") { … }` | lib function, class, block parameter |
| samples/system/crontab.wap | `jobs = [line for line in (sh crontab -l).split("\n") if is_job(line)]`; `td(class: "when", title: …) { timing(job) }` | phrase parameter (sh), lib function (tags), style sheet as a map |

### GPU, graphics, acceleration (samples)

| place | the wap written (the telling line) | mechanism |
|---|---|---|
| gpu/kaleidoscope, lava_lamp, ringed_planet, northern_lights | `lamp = shader { …WGSL… }; on frame { paint(lamp) }; on Key.escape { exit }` (any key: `on_key { exit }`) | raw parameter + class Shader + block parameter + enum Key |
| gpu/rings | `paint(rings, window.width, window.height, {channel0: noise, channel1: tint})` | raw parameter, values as a map, `window` as a function giving a Frame |
| gpu/gpu_visualizer | `paint(tunnel, width, height, {bass: bass, kick: kick, levels: levels, tone: tone, treble: treble})` | raw parameter, values as a map |
| gpu/scene_3d | `mesh = scene_triangles(placed); paint(render, size, size, {angle: angle, colors: colors, corners: corners, eye: eye, mesh: mesh, size: [size, size]})` | raw parameter, values as a map; `[vec3]` annotations dropped (the library's lists are GPU lists) |
| graphics/shader, shader_trails, webgpu | `rings = shader { … }; on frame { paint(rings) }` | raw parameter |
| graphics/shader_fields | `on frame { paint({ink: ink, spread: spread}, show) }` (fields as a map name → shader, then the shader shown; a body without `fn` is a fragment shader's) | raw parameter + overload paint(map<text, Shader>, Shader) |
| graphics/shader_brush | `on click { ripple = [mouse_down_x, mouse_down_y, 0.0] }; paint(brush, {ripple: ripple})` | enum Pointing {click} + block parameter; values map |
| graphics/paint_text_gpu | `paint(picture, width, height, {glyph: glyph, glyph_size: glyph_size, …})` | raw parameter, values map |
| graphics/meshlet_grid | `paint(grid_shader, 160, 90, {vertices: vertices, indices: indices, depth: 1, compute: LOD_INDEX, …})` | raw parameter, values map |
| graphics/ez_forest, million_trees, tree_study, gaussian_splats | `woods_values(): map<text, any> := {centre: centre, eye: eye, …}; paint(woods.with(woods_values()), {depth: 1})` | raw parameter, method with(Shader, map), values map |
| gpu/stripes, voronoi, sdf_scene, ocean, ocean_sunset, warp_compiled_wgsl_shader, julia, fish, aquarium, manual_3d_object_viewer; graphics/julia_sliders | `stripes(x, y) := [sin x, cos y, 1]; paint(stripes, 64, 32)` | library overload paint(f: (float, float) -> list<float>, width, height) (CPU; the WGSL translation and shader_of(f) are an extension) |
| graphics/paint_function | `ink(column: int, row: int): Color := …; paint(ink, width, height)` | library overload paint(ink: (int, int) -> Color, width, height) |
| graphics/color_swatches | `for named in named_colors { swatches += channels(named.color) }; test bands_hold(); paint(ink, width, swatch_height)` | library function named_colors() over class NamedColor; test of lib/tests |
| graphics/function_fields | `ink = field(1, columns, rows); paint({ink: dabbed}, show)` | overload paint(map<text, function>, function): needs functions translated to passes |
| graphics/fluid_25d, fluid_flame_mouse | `on click { mode = 3 - mode }; on_key { if it == Key.q { exit } … }; on frame { paint({detail: octaves, velocity: drift, …}, show) }` (only the event lines and mouse words rewritten; the 300 lines of passes kept) | enum Pointing, Key, block parameters; passes of functions: extension |
| graphics/finger_paint | `on Key.space { clear(paper); show() }; on Key.s { save(canvas, "painting.png") }; on frame { down = mouse_down … }` | enum Key + block parameter; pointer functions |
| graphics/window_size | `window(640, 360); canvas(320, 180); label(4, 74, "window ${window.width}×${window.height}", ink)` | functions window(): Frame / window(width, height), as draw's canvas |
| graphics/plot_siren | `use plot; plot(siren, 0, π/100); play(siren, 2s)` | library function plot(f, from, step) |
| graphics/load_bmp, load_jpeg, postcard, make_image | `evening = mirrored(picture).tinted(rgb(255, 120, 60), 0.3); save(evening, "evening.bmp"); paint(evening)` | library functions, paths as texts |
| graphics/raylib_sleep | `import InitWindow from "raylib"` kept | extension: named C imports (wiki/effects.md) |
| acceleration/gpu_arrays, gpu_map, gpu_million | `totals = gpu { prices .* counts }; on_cpu = cpu { sum(xs.map(heavy)) }` | block parameter: gpu(body: block), cpu(body: block) set the device of the block's maps |
| acceleration/gpu_f16 | `doubling = shader { enable f16; … }; halves: list<f16> = [0.25, 1.5, 1000, 0.1]; doubled = computed(doubling, halves, 1)` | raw parameter + library function computed(kernel, arrays, workgroups) |
| geometry/pga_visual | `use pga; use pga_draw; use pointer; use frames; global last_x = mouse_x; on frame { if mouse_down { … } }` | pointer functions, block parameter |
| advanced/filled_circle | `surface = [(y - center.y) ^ 2 + (x - center.x) ^ 2 < radius ^ 2 for y in 0..height for x in 0..width]; paint(surface, width, height)` | library overload paint(marks: list<bool>, width, height); window() |
| advanced/mandelbrot_canvas | `paint([inked(col, row) for row in 0..height for col in 0..width], width, height)` | the same overload |

### Playground: tour, guide, expert guide, primer

| place | the wap written | mechanism |
|---|---|---|
| tour/numbers, guide/numbers, expert/numbers, primer/numbers | `2 ^ 100`, `10 / 4` → 5/2, `1/3 + 1/6` → 1/2, `0.1 + 0.2 == 0.3`, `√2 * √2`, `0.1f + 0.2` | CORE/types: the number tower (unbounded int, exact fraction, exact decimal and root literals, the suffix f) |
| tour/constants | `pi = 4` is refused | CORE: a library constant is no place to assign |
| tour/changing_variables | `x max= 10` | CORE: op= for every operator, word operators too |
| tour/counting_up_and_down | `i += 1; i -= 1` | plain |
| tour/let_and_var | `var count = 1` | sugar: var declares a variable |
| tour/swap | `a, b = b, a` | sugar: several places assigned at once, right side first |
| tour/lazy_ranges | `[count r, sum r, r#123456789]` of 1..10^12 | lib function: sum(r: Range) in closed form |
| tour/arrays | `xs = int[5]` | operator overload: #(kind: Type, count: int) |
| tour/matching, guide/matching (3rd) | `page find {type: "image", src}` | sugar: find with a pattern |
| tour/arguments | `total(xs: numbers) := sum(xs); total(1, 2, 3)` | CORE: gathering into a last list parameter; type word numbers |
| tour/polyglot_calls | `add = (a, b) => a + b; twice = { it * 2 }; [1 2 3].map { $0 * 10 }; plus(all [1 2 3], 10)` | plain + CORE ($0 positional block parameters, all) |
| tour/broadcasting, guide+expert/whole_lists_at_once, primer/lists (3rd item) | `square(x: number) := x * x; square [1 2 3]; square(all xs)` | CORE: a scalar parameter broadcasts over a list |
| tour/classes, primer/types_and_classes | `class Animal { name: text; speak := … }; class Dog extends Animal { speak := super.speak + … }`; `name = "?"` | sugar: getters in a class body, super; a field default gives its type |
| tour/properties | `set fahrenheit(f: float) := {…}; water.fahrenheit = 212; class Box<T> { item: T }; squared(n: int) := n * n; 3.squared()` | sugar: set accessor; class + function |
| tour/welcoming_errors | `say(x) := x; say 3 == 3` is refused naming both readings | CORE: refusal of a two-way call of an untyped parameter |
| tour/derived_signals | `price = signal(3); total = derived { price * count }; whenever total > 10 {…}; on change total { … ${it} }` | lib function + block parameter |
| tour/listeners | `alarm = whenever t > 30 {…}; remove alarm; count(listeners(t))` | lib function (a watch is a value) |
| tour/signals_in_lists | `watch_all(xs: list<Signal>) := for s in xs { on change s {…} }` | lib function |
| tour/emit_and_on, guide+expert/events_and_timers, primer/events_and_reactive_values | `enum Machine { overheat }; on overheat { … it.degrees }; emit(overheat, {degrees: 97})`; `on ping { print "pong" }; emit ping` | enum + block parameter |
| primer/effects | `enum Ask { tax_rate }; price(net: float) := net * (1 + emit tax_rate); on tax_rate { 0.2 }` | enum + lib function (emit gives the handler's value) |
| tour/timer_ticks | `on every(1 second) {…}; at 9:00 {…}` | block + word parameter |
| tour/game_of_life | `global cells = int[width * height]; for (x, y) in [(1, 0), …] {…}; on every(500ms) {…}; paint(ink(cells), width, height)` | sugar (pair in a for head) + lib |
| tour/shader, primer/graphics | `gradient = shader { … $blue … }; paint(gradient, 64, 32, {blue: frame / 20})` | raw parameter + lib function |
| tour/shader_mouse | `ripples = shader { … $mouse … $time … }; paint(ripples, 64, 32)` | raw parameter + lib |
| tour/mouse (host) | `use pointer; circle(mouse_x, mouse_y, 3, if mouse_down then red else blue)` | lib function over host words |
| tour/gpu_map, guide/gpu | `gpu { sum(xs.map(x => x * x)) }` | block parameter |
| tour/system_values (host) | `use system; on change dark_mode {…}; if online …` | lib signals fed by the host |
| tour/on_exit | `use frames; on exit { print "bye" }` | enum + block parameter |
| tour/task_beside | `use tasks; go { sleep(100ms); print "late" }` | lib function |
| tour/tab_channels (host) | `on message_from("chat") { … it.text }; send({text: "hi"}, to: "chat")` | lib function + block parameter |
| tour/markup_page, expert/web_pages, primer/pages (1st) | `html { h2 { "Alice" }; p { … }; ul { li { "reading" }; li { "hiking" } } }` | lib functions with a trailing block |
| tour/page_events, tour/element_events | `global count = signal(0); button { on click { count += 1 }; "+1" }; p { "count: ${count}" }` | lib + enum PageEvent + block |
| tour/fine_updates, tour/styles | `style({".done": {color: "green"}}); p(class: derived { if done then "done" else "open" }) { "state" }` | lib; CORE: a named argument before a trailing block |
| tour/components | `Counter(label: text, start: int): Element := { count = signal(start); div { button { on click { count += 1 }; "+" }; … } }` | function returning Element |
| tour/cleanup | `Fruit(name: text): Element := span { on mount {…}; on cleanup {…}; name + " " }; if pears { Fruit("pears") }` | enum PageEvent {mount, cleanup} + block |
| tour/keyed_list, tour/transitions | `ul { for todo in todos { li(key: todo.id, transition: "…") { todo.text } } }` | lib; CORE: named argument before a trailing block |
| tour/form_binding | `name = signal("Ann"); label { ["Name ", input(bind: name)] }` | lib; CORE: named arguments gathered into a map parameter |
| tour/routes, tour/forms, guide/servers, primer/pages (2nd) | `route "/users/:id" { … users#int(it.id) … }; post "/items" { items += [it.body.item] }; get "/api/users" { users }` | lib function + block (the request is it) |
| guide/web_pages | `b(class: "fat") { "hello" }; p { ["Fresh ", b { "pears" }, " today"] }; for fruit in fruits { li { fruit } }; input(bind: who)` | lib; CORE as above |
| tour/wasm_modules (host) | `use "rust_demo.wasm" as demo; demo.fib(50)` | host/extension: a wasm module's exports as words |
| tour/c_libraries (host) | `use c; use "zlib.wasm"` | host + fixture |
| guide/hello_world, expert/hello_world | `use uniscript; "Hello, ${entity("world")}"` | lib function |
| guide/conditions | `if now.hour < 12 then "morning" else "later"` | class field |
| guide/loops | `3 times { print "hi" }` | operator overload: infix times(n: int, body: block); CORE: an operator's block operand |
| guide/wap_reads_wap | `evaluate(n: Node): int := match n { data($a + $b) => … }; evaluate(parse("2 + 3 * 4"))` | sugar: code patterns; parse gives a Node |
| guide/wap_reads_itself | `if code is Key(left, op, right) then "(${op} ${shown(left)} ${shown(right)})" else text(code)` | sugar: `is` with an enum-case pattern on Node |
| guide/closures | `sort([8 3 1 5 2], { $0 > $1 })` | CORE: $0, $1 positional block parameters |
| guide/errors, expert/errors, primer/errors | `try 1 / 0 catch e { e.message }`; `r: number? = f(-1)`; `q = try 10 / 0; q failed` | CORE: division by zero raises; an Error fits an optional place; bare try as a value |
| guide/modules | `max(√2, arc_cosine(π / 4))` → √2 | CORE/types: exact roots |
| guide/lists | `data [Alf, Bob]`; `[x² for x in [1 2 3 4]]`; `sort(words, { it.length })` | CORE (data keyword); suffix operator ² (wap/types proposal); lib (sort by key block) |
| expert/lists, primer/lists | `[x² for x in [1 2 3 4] where x > 2]`; `xs#(2…3)`; `[1 2 3 4] where it > 2` | suffix operator ²; operator overloads #(xs, r: Range), infix where(xs, keep: block) |
| guide/objects, expert/objects, primer/data, guide+expert/types_and_classes | `{name: "Ada" age: 36}`; `class Point { x: int y: int }; Point{x: 1 y: 2}.x`; `person.address.city` | CORE (reader): entries separated by blanks; a path through nested maps |
| guide/matching (1st, 2nd), expert/matching | `match age { 0 to 12 => …; other => … }`; `match day { Saturday \| Sunday => … }`; guards; map patterns | sugar: match patterns; enum Weekday, today.weekday |
| guide/data_and_storage, expert/data_and_storage | `visits = stored("visits", 0); visits += 1`; `people = table(Person); people.where { it.age > 18 }#1.name`; `write("shopping.txt", "milk")` | lib class + block parameter |
| guide/values_that_follow | `x = signal(1); whenever x > 2 { print "big" }; x = 3` | lib + block parameter |
| guide/paint (host) | `use draw; canvas(200, 120); …; show()`; `image("samples/graphics/photo.jpg")…show()` | lib |
| guide/shaders | `stripes(x: float, y: float) := [sine(x / 4), sine(y / 4), 1]; paint(stripes, 64, 32)` | lib overload: paint of a function (CPU) |
| guide/notes_and_chords | `play(chord(A3, minor), 1s); help("sound"); play(scale(D4, dorian), 150ms)` | CORE: a bare enum case where its enum is expected; lib help(module: text) |
| guide/rhythm, guide/songs | `play([C4 E4 G4 E4], beat(1/2))`; `bass = go { play([C3 G2 A2 F2], beat(1)) }; await bass` | lib |
| guide/music_files | `play "samples/sound/tune.mp3"` | lib overload play(file: text) |
| guide/sound_effects | `wave_shape = square; attack = 20ms; osc(C3, 1s, saw) \| lowpass(900) \| delay(0.25) \| out` | enum Wave; settings as durations; lib functions giving a pipe stage |
| primer/text | `3 times "ab"`, `"wap"#(2…)` | operator overloads: times(n: int, t: text), #(t: text, r: Range) |
| primer/truth_and_conditions | `if x > 9 : "big" else if x > 3 : "mid" else "small"`; `switch 3 { 1: "one" 3: "three" default: "many" }` | sugar: colon branch with else; switch |
| primer/loops | `for char in "ab": print it`; `for (a, b) in [(1, 2), (3, 4)] {…}`; `for int in [1, "a", 3] {…}` | sugar: it in a named loop; a pair in a for head; a type as loop variable |
| primer/functions | `fib(n) := if n < 2 then n else fib(n - 1) + fib(n - 2)` | CORE: the result type of a function that calls itself is inferred |
| primer/types_and_classes (2nd) | `c = copy(a); [a.balance, c == a]` | lib function copy(x: T): T |
| primer/tasks_and_channels | `global count = 0; jobs.add(go { count += 1 }); await_all(jobs); for v in ch { received += v }` | lib (shared is global); CORE: for over a value with next() |
| primer/modules (host) | `import cbrt from "m"; cbrt(27.0)` | extension: a named C import |
| primer/test_word | `use tests; test square(3) == 9` | lib function |


## (b) What needs the compiler

Each is one general mechanism, never a phrase. The line counts are estimates. The order is the order of the work list.

### B1. A block is an argument wherever an argument stands (core, about 20 lines; spec: wiki/block.md, wiki/it.md)

A block after a call's parentheses is its last argument (`a(href: "/x") { "link" }`, `live_loop(4) { … }`); it
reaches the block parameter past defaulted ones (`div { … }` for `div(set = {}, content: block)`); a block whose one
statement is a literal stays a block (`h1 { "hello" }`); a block is the operand of a declared operator
(`3 times { … }`, `xs where { it > 2 }`, unbraced too: `xs where it > 2`); and a block given to a block parameter is
a function of `it` (`on overheat { print it.degrees }`), also where the word has a function overload beside it. Every
markup sample needs it.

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
  out (`a({href: "/x"}) { … }`) stays the fallback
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

## (d) The work list, the biggest win first

1. **wap/types in plain wap** (no rule): the proposals at the end of this plan: `times`, `where`, `#` of a type,
   `walked` of a value with `next`, the plural aliases, `²` `³`, `get` of `any` and of a map.
2. **B1 blocks as arguments** and **B2 gathering**: with them every markup sample and example reads as written
   (the largest family: 25 samples, 14 tour examples).
3. **B3 the type's get**: the JSON and storage samples.
4. **B4 patterns**: the matching family and the loops that take pairs apart.
5. **B5 expected-type names** and **B6 broadcasting**: the sound chapter and "Whole lists at once".
6. **B14 gpu**: `paint(f, …)` on the GPU and the pass pipeline, then the page extension for markup.
7. **B7 quoted code**, then **B8 exact numbers**.
8. **B13 raw holes and fitting values, B9 errors as values, B10 class bodies, B11 op=, B12 phrase heads, binary literals.**
9. **B14 native, modules of other worlds, threads.**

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
program's.
