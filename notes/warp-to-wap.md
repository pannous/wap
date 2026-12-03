# warp to wap: what the playground port changes

The playground is warp's page on wap's compiler. Its texts (tour examples, guides, primer) and the samples are
written in today's wap. Each row is one place, warp's spelling beside wap's; a missing feature or host word gives what
it needs instead, and stays visibly off in the page. "Places" counts tour examples and guide or primer snippets; "samples"
counts sample files.

| kind | places | samples |
|---|---|---|
| syntax | 28 | 22 |
| renamed word | 16 | 12 |
| semantics | 21 | 0 |
| missing feature | 115 | 155 |
| host | 7 | 10 |
| expected failure | 0 | 1 |

## syntax

| where | warp | wap |
|---|---|---|
| web/playground/examples.js: data: // an object holds named values | `alice = {name: "Alice" age: 30}` | `alice = {name: "Alice", age: 30}` |
| web/playground/examples.js: functions: // a function, called with or without parentheses | `def square(x) = x*x` | `def square(x): x*x` |
| web/playground/examples.js: ambiguity: // when code could mean two things, warp says which one it took | `warp says which one it took` | `wap says which one it took` |
| web/playground/examples.js: shader mouse: // $name in a shader is the warp variable name | `the warp variable name` | `the wap variable name` |
| web/playground/examples.js: forms: // the form sends what you type ... | ``warp serve` puts it on the web` | ``wap serve` puts it on the web` |
| web/playground/examples.js: wasm modules: // a Rust library compiled to WebAssembly | `its exports are warp words` | `its exports are wap words` |
| web/playground/examples.js: constants: // constants such as pi cannot change | `value: pi is a constant at playground.warp:2:1` | `value: pi is a constant at playground.wap:2:1` |
| web/playground/guide.md: Conditions: if 1 > 2 : "yes" else "no" | `if 1 > 2 : "yes" else "no"` | `if 1 > 2 then "yes" else "no"` |
| web/playground/guide.md: Conditions: x = 5 | `if x > 9 : "big" else if x > 3 : "medium" else "small"` | `if x > 9 then "big" else if x > 3 then "medium" else "small"` |
| web/playground/guide.md: Functions: def square(x) = x * x (both snippets) | `def square(x) = x * x` | `def square(x) { x * x }` |
| web/playground/guide.md: Functions: def add(a, b) = a + b | `def add(a, b) = a + b` | `def plus(a, b) { a + b }` |
| web/playground/guide.md: Functions: def fib(n) = … | `def fib(n) = if n < 2 then n else fib(n - 1) + fib(n - 2)` | `def fib(n: int) as int { if n < 2 then n else fib(n - 1) + fib(n - 2) }` |
| web/playground/guide.md: Closures: def adder(k) = x => x + k | `def adder(k) = x => x + k` | `def adder(k) { x => x + k }` |
| web/playground/guide.md: Numbers: 2h + 30min | `2h + 30min` | `use units 2h + 30min` |
| web/playground/guide.md: Text: "1 + 1 = $(1 + 1)" | `"1 + 1 = $(1 + 1)"  and prose `$(…)`` | `"1 + 1 = ${1 + 1}"  and prose `${…}`` |
| web/playground/guide.md: Lists: sum 1 2 3 | `sum 1 2 3` | `sum [1 2 3]` |
| web/playground/guide.md: Data and storage: local["name"] = "Ada" | `local["name"] = "Ada"` | `use storage local["name"] = "Ada"` |
| web/playground/guide.md: Data and storage: database.score = 42 | `database.score = 42 database.score` | `use storage database["score"] = 42 database["score"]` |
| web/playground/guide.md: Data and storage: use json; json('{"age": 36}').age | `.age` | `["age"]` |
| web/playground/guide-expert.md: Numbers: 2h + 30min | `2h + 30min` | `use units; 2h + 30min` |
| web/playground/guide-expert.md: Conditions: x = 5; if x > 9 : … | `if x > 9 : "big" else if x > 3 : "medium" else "small"  and prose `if c : a else b`` | `if x > 9 then "big" else if x > 3 then "medium" else "small"  and prose `if c then a else b`` |
| web/playground/guide-expert.md: Functions: def fib(n) = …; twice := it * 2 | `def fib(n) = if n < 2 then n else fib(n - 1) + fib(n - 2)  and prose `def f(x) = …`` | `def fib(n: int) as int { if n < 2 then n else fib(n - 1) + fib(n - 2) }  and prose `def f(x) { … }`` |
| web/playground/guide-expert.md: Closures: def adder(k) = x => x + k | `def adder(k) = x => x + k` | `def adder(k) { x => x + k }` |
| web/playground/guide-expert.md: Data and storage: prose | ``database.k`` | ``database[k]`` |
| web/playground/primer.md: Numbers prose | `(`//` floors)` | `(`/!` floors)` |
| web/playground/primer.md: Numbers: 2h + 30min | `2h + 30min` | `use units; 2h + 30min` |
| web/playground/primer.md: Numbers: x = 6.0 ± 0.3 | `x = 6.0 ± 0.3; [x.low, x.high]` | `use uncertain; x = 6.0 ± 0.3; [x.low, x.high]` |
| web/playground/primer.md: Loops: print(char in "a1b") | `print(char in "a1b")` | `for char in "a1b": print char` |
| samples/advanced/ascii_raytracer.wap: type Vec3 { x: float, y: float, z: float } | `type Vec3 { … }; Vec3 { x: x, … }; add(a, b) := …; hit_sphere = None; if hit_sphere == None; hit_sphere.center; closest = 1e10; return - 1.0` | `class Vec3 { … }; Vec3{ x: x, … }; add(a: Vec3, b: Vec3) := … (all six vector helpers typed: an untyped add clashes with the prelude's add); hit_sphere: Sphere? = ø; if no hit_sphere; hit_sphere!.center; closest: float = 1e10; return -1.0` |
| samples/advanced/circle.wap: surface = [(y - center)^2 + (x - center)^2 < radius^2 for y in 0..height for x in 0..width] | `surface = [(y - center)^2 + (x - center)^2 < radius^2 for …]; paint(surface, width, height)` | `use image; surface = [if (y - center)^2 + (x - center)^2 < radius^2 then 0xFF000000 else 0xFFFFFFFF for …]; paint(surface, width, height)` |
| samples/advanced/particles.wap: on frame{ | `type Particle: { … color: int }; global particles = []; spawn(x, y, n); moved(p); on frame{` | `use frames; class Particle{ … color: Color }; global particles: list<Particle> = []; spawn(x: float, y: float, n: int); moved(p: Particle); on frame {` |
| samples/apps/inventory_report.wap: t[0..<#t - 2] + "." + t[#t - 2..<#t] | `t[0..<#t - 2] + "." + t[#t - 2..<#t]` | `t[0 ..< #t - 2] + "." + t[#t - 2 ..< #t]` |
| samples/events/arrow_keys.wap: on frame { | `use draw; x = 160; on frame { … if held_key == LEFT { x -= 4 } … "held: " + held_key }` | `use draw; use frames; use keys; global x = 160; on frame { … "held: ${held_key}" }` |
| samples/golf/catalan-numbers.short.wap: use math;for 0…99:print choose(2*it,it)/(it+1) | `for 0…99:print …` | `for 0…99: print …` |
| samples/golf/divisors.short.wap: use math;for 1…100:print divisors(it).join(" ") | `for 1…100:print …` | `for 1…100: print …` |
| samples/golf/fizz-buzz.short.wap: for 1…100:print "Fizz"*(it%3<1)+"Buzz"*(it%5<1)\|\|it | `for 1…100:print …` | `for 1…100: print …` |
| samples/golf/pascals-triangle.short.wap: use math;for r in 0…19:print (0…r).map(k=>choose(r,k)).join(" ") | `for r in 0…19:print …` | `for r in 0…19: print …` |
| samples/golf/leap-years.short.wap: for 1800…2400:it%4<1&&(it%100\|\|it%400<1)&&print it | `for 1800…2400:it%4<1&&…&&print it` | `for 1800…2400: it%4<1&&…&&print(it)` |
| samples/golf/niven-numbers.short.wap: use math;for 1…100:it%digits(it).sum()\|\|print it | `for 1…100:it%digits(it).sum()\|\|print it` | `for 1…100: it%digits(it).sum()\|\|print(it)` |
| samples/golf/pernicious-numbers.short.wap: use math;for 0…50:is_prime(bit_count(it))&&print it | `for 0…50:is_prime(bit_count(it))&&print it` | `for 0…50: is_prime(bit_count(it))&&print(it)` |
| samples/golf/sierpiński-triangle.short.wap: use math;for i in 0…15:print " "*(15-i)+(0…i).map(j=>choose(i,j)%2?"▲":" ").join(" ") | `for i in 0…15:print …map(j=>choose(i,j)%2?"▲":" ")…` | `for i in 0…15: print …map(j=>if choose(i,j)%2 then "▲" else " ")…` |
| samples/golf/collatz.short.wap: for 1…1000:{n=it;s=0;while n>1:{n=n%2?3*n+1:n/2;s++};print s} | `for 1…1000:{…n=n%2?3*n+1:n/2;s++…}` | `for 1…1000: {…n=n%2?3*n+1:n÷2;s+=1…}` |
| samples/golf/look-and-say.short.wap: t="1";for 1…19:{print t;…while j<#t&&t[j]==t[i]:j++;…} | `for 1…19:{…j++…}` | `for 1…19: {…j+=1…}` |
| samples/golf/fibonacci.wap: fibonacci(n) := n < 2 ? n : fibonacci(n - 1) + fibonacci(n - 2) | `fibonacci(n) := …` | `fibonacci(n: int): int := …` |
| samples/golf/rot13.short.wap: use os;for args:print it.chars.map(…).join("") | `for args:print` | `for args: print` |
| samples/hello/comments.wap: greeting: "Hello" | `greeting: "Hello"; person: { … }; factorial(n) := { … }` | `greeting = "Hello"; person = { … }; factorial(n: int): int := { … }` |
| samples/lists/quicksort.wap: return quicksort(left) + middle + quicksort(right) | `quicksort(arr) := { … }; quicksort_partitioned(arr, lo, hi); swap(arr, i, j); random(1000)` | `quicksort(arr: list<int>): list<int> := { … } (all three typed: a function calling itself needs its result type); random_below(1000)` |
| samples/lists/sorting_idiomatic.wap: merge(merge_sort(left), merge_sort(right)) | `insertion_sort(items); merge(left, right) := { merged = [] … if … { next = left[i] … } else { next = right[j] … }; merged.add(next) }; merge_sort(items)` | `insertion_sort(items: list<int>): list<int>; merge(left: list<int>, right: list<int>): list<int> := { merged: list<int> = [] … next = 0 (before the loop) … }; merge_sort(items: list<int>): list<int>` |
| samples/math/common.wap: prefix operator Ø := average | `prefix operator Ø := average` | `prefix operator Ø(xs: list<float>) := mean(xs)` |
| samples/objects/binary_tree.wap: type Tree { | `type Tree { value: int; left?; right? }; node(value) := Tree { value: value }; insert(tree, value) := …; tree = ø` | `class Tree { value: int; left: Tree? = ø; right: Tree? = ø }; node(value: int): Tree := Tree{ value: value }; insert(tree: Tree?, value: int): Tree := … (each recursive function typed); tree: Tree? = ø` |

## renamed word

| where | warp | wap |
|---|---|---|
| web/playground/examples.js: animation: // an animation: each show() draws the next frame | `canvas.resize(32, 16)` | `canvas(32, 16)` |
| web/playground/examples.js: frames: // without a sleep too: each show() replaces the picture of the same size | `canvas.resize(32, 16)` | `canvas(32, 16)` |
| web/playground/examples.js: melody: // notes by name: one after another, then together as a chord | `play([C4 E4 G4], 100ms)` | `melody([C4 E4 G4], 100ms)` |
| web/playground/guide.md: all chapters: the fence word | ````warp` | ````wap` |
| web/playground/guide.md: prose: the language's name (title, Wap reads wap, errors, numbers, servers, shaders, GPU, raylib, WebAssembly, laws) | `warp / Warp, `warp app.warp`, `warp serve app.warp`, `warp deploy`` | `wap / Wap, `wap app.wap`, `wap serve app.wap`, `wap deploy`` |
| web/playground/guide.md: Functions: def add(a, b) = a + b | `add(2, 3)` | `plus(2, 3)` |
| web/playground/guide.md: Data and storage: use json; json('{"age": 36}').age | `json('{"age": 36}')` | `parse('{"age": 36}')` |
| web/playground/guide-expert.md: all chapters: the fence word | ````warp` | ````wap` |
| web/playground/guide-expert.md: prose: the language's name (title, Functions, Servers, Shaders, Raylib) | `warp, `warp serve`, `warp deploy`, native `warp`` | `wap, `wap serve`, `wap deploy`, native `wap`` |
| web/playground/guide-expert.md: Text: ["ab" + "cd", "warp".length, …] | `"warp".length  => 4` | `"wap".length  => 3` |
| web/playground/primer.md: title + intro | `# warp primer / warp is a data notation` | `# wap primer / wap is a data notation` |
| web/playground/primer.md: all snippets: fences | ````warp` | ````wap` |
| web/playground/primer.md: Effects: log(x) := print x | `log(x) := print x [effects of log, effects of square]` | `say(x) := print x [effects of say, effects of square]` |
| web/playground/primer.md: Decided differences: last line | `echoed by `warp file.warp` (as `» value`) after` | `echoed by `wap file.wap` (as its last line) after` |
| web/playground/assistant.json: intro | `You help with warp, a data format …` | `You help with wap, a data format …` |
| web/playground/assistant.json: tasks.completion/comment/chat prompts | `the warp program / Give warp code / a whole ```warp block` | `the wap program / Give wap code / a whole ```wap block` |
| samples/golf/collatz.wap: n = n % 2 == 0 ? n / 2 : 3 * n + 1 | `n = n % 2 == 0 ? n / 2 : 3 * n + 1` | `n = n % 2 == 0 ? n ÷ 2 : 3 * n + 1` |
| samples/golf/99-bottles-of-beer.wap: for n in 99 down to 1: | `for n in 99 down to 1:` | `for n in reverse(1 to 99):` |
| samples/golf/99-bottles-of-beer.short.wap: b(n):=…;for n in 99 down to 1:print … | `for n in 99 down to 1:print` | `for n in reverse(1 to 99): print` |
| samples/golf/diamonds.wap: row(width) := " " * (9 - width) + (1 to width).join("") + (width - 1 down to 1).join("") | `(width - 1 down to 1); for width in size - 1 down to 1:` | `(reverse(1 to width - 1)); for width in reverse(1 to size - 1):` |
| samples/golf/diamonds.short.wap: for s in 1…9:{for w in (1…s)+(s-1 down to 1):print " "*(9-w)+((10^w-1)/9)^2;print ""} | `for s in 1…9:{for w in (1…s)+(s-1 down to 1):print " "*(9-w)+((10^w-1)/9)^2…` | `for s in 1…9: {for w in (1…s)+reverse(1…s-1): print " "*(9-w)+((10^w-1)÷9)^2…` |
| samples/graphics/load_bmp.wap: picture = image(./picture.bmp) | `picture = image(./picture.bmp); evening = mirror picture \|> tint(rgb(255, 120, 60), 0.3); save evening ./evening.bmp; show evening` | `picture = image("picture.bmp"); evening = mirrored(picture).tinted(rgb(255, 120, 60), 0.3); save(evening, "evening.bmp"); paint(evening)` |
| samples/graphics/load_jpeg.wap: photo = image(./photo.jpg) | `photo = image(./photo.jpg); middle = grayed photo \|> blur(1) \|> crop(40, 30, 80, 60); show middle` | `photo = image("photo.jpg"); middle = grayed(photo).blurred(1).cropped(40, 30, 80, 60); paint(middle)` |
| samples/graphics/postcard.wap: photo = image(./photo.jpg) | `photo = image(./photo.jpg); postcard = photo.crop(20, 10, 120, 90).mirror.tint(orange, 0.3); save postcard ./postcard.bmp; show postcard` | `use color; photo = image("photo.jpg"); postcard = photo.cropped(20, 10, 120, 90).mirrored.tinted(orange, 0.3); save(postcard, "postcard.bmp"); paint(postcard)` |
| samples/graphics/make_image.wap: save picture ./sunset.bmp | `save picture ./sunset.bmp; flip picture \|> show` | `save(picture, "sunset.bmp"); paint(flipped(picture))` |
| samples/hello/sample.wap: float64 ratio = 3.14159 | `list numbers = [1, 2, 3]; float64 ratio = 3.14159; fun calculate(a: int, b: real) as float64 {` | `numbers: list<int> = [1, 2, 3]; float ratio = 3.14159; fun calculate(a: int, b: float) as float {` |
| samples/modules/main.wap: #use lib | `#use lib; puts "Hello main.wap"` | `use lib; print "Hello main.wap"` |
| samples/numbers/sum.wap: sum(n) := if n <= 0 then 0 else n + sum(n - 1) | `sum(n) := …; sum(10)` | `sum_to(n: int): int := …; sum_to(10)` |

## semantics

| where | warp | wap |
|---|---|---|
| web/playground/examples.js: closures: // a function remembers the variables around it | `n = 0` | `global n = 0` |
| web/playground/guide.md: Functions: def fib(n) = … | `def fib(n)` | `def fib(n: int) as int` |
| web/playground/guide.md: Errors: raise "boom" | `=> boom at playground.warp:1:1` | `=> boom` |
| web/playground/guide.md: Numbers: 2h + 30min | `=> 2.5h` | `=> 150min` |
| web/playground/guide.md: Numbers: use complex; (3 + 4ⅈ) * (1 + 2ⅈ) | `=> "-5+10ⅈ"` | `=> -5+10i` |
| web/playground/guide.md: Text: "wow🤞🏽".length | `=> 4` | `=> 5` |
| web/playground/guide.md: Types and classes: type(3) | `=> nat` | `=> int` |
| web/playground/guide-expert.md: Text: ["ab" + "cd", "warp".length, …] | `["abcd" 4 "1 + 1 = 2"]` | `["abcd", 3, "1 + 1 = 2"]` |
| web/playground/guide-expert.md: Values that follow: x = 3; y = x * 2; z := x * 2 | `[6 8]` | `[6, 8]` |
| web/playground/guide-expert.md: Truth: [3 > 2, 2 == 3, yes and no, not yes] | `[yes no no no]` | `[yes, no, no, no]` |
| web/playground/guide-expert.md: Lists: xs = [3 1 2]; xs += [4] | `[4 3 10 [1 2 3 4]]` | `[4, 3, 10, [1, 2, 3, 4]]` |
| web/playground/guide-expert.md: Functions: def fib(n) = …; twice := it * 2 | `def fib(n)  => [55 42]` | `def fib(n: int) as int  => [55, 42]` |
| web/playground/primer.md: Numbers: x = 6.0 ± 0.3 | `=> [5.7 6.3]` | `=> [5.7, 6.3]` |
| web/playground/primer.md: Variables: x = 3; y = x * 2; z := x * 2 … | `=> [6 8]` | `=> [6, 8]` |
| web/playground/primer.md: Lists: [[1 2 3].map(x => x * x), …] | `=> [[1 4 9] [2 4 6] [3] [1 2 3]]` | `=> [[1, 4, 9], [2, 4, 6], [3], [1, 2, 3]]` |
| web/playground/primer.md: Lists: ages = {"ann": 31, …} | `=> [42 ["ann" "bob"]]` | `=> [42, ["ann", "bob"]]` |
| web/playground/primer.md: Loops prose: char in s alone | `and `char in s` alone is that loop.` | `(dropped)` |
| web/playground/primer.md: Types and classes prose | ``==` compares values, `===` identity,` | ``==` compares values, `===` strictly, field by field,` |
| web/playground/primer.md: Errors prose | `(`raise`, `1/0`, an index` | `(`raise`, `1 ÷ 0`, an index` |
| web/playground/primer.md: Effects: log(x) := print x | `=> [IO Pure]` | `=> ["IO", "Pure"]` |
| web/playground/primer.md: Modules: use math; [factorial 3, …] | `=> [6 yes 6]` | `=> [6, yes, 6]` |

## missing feature

| where | warp | needs |
|---|---|---|
| web/playground/examples.js: numbers: // whole numbers never overflow | `2 ^ 100` | gives 0: a power past 64 bits wraps; wiki/number.md says ints never overflow (known red test_number_wanted: big: int = 2^70) |
| web/playground/examples.js: constants: // constants such as pi cannot change | `pi = 4` | gives 8: wiki/welcoming.md says pi = … is the compile error 'pi is a constant; fix: another name' |
| web/playground/examples.js: changing variables: // x op= y is x = x op y | `x max= 10` | a word operator's op= (max=): 'the typing stage reads only kernel forms'; *= works. Language feature, no wiki line |
| web/playground/examples.js: counting up and down: // ++ and -- | `i++` | ++/-- (wiki/Footguns.md x=1;x++;x → 2): 'nothing defines this name'. Language feature |
| web/playground/examples.js: let and var: // let binds a name once, var … | `var count = 1` | var (wiki/constant.md, known red test_constant_wanted): 'no place to assign'. Language feature |
| web/playground/examples.js: swap: // several variables assigned at once | `a, b = b, a` | gives [1, 2], not [2, 1]: right side not evaluated first (wiki/multi-value.md, known red test_multi_value_wanted). Language feature |
| web/playground/examples.js: lazy ranges: // a range of a trillion numbers | `[count r, sum r, r#123456789]` | sum of a Range walks it: 10^12 items run out of memory (count and r#i are fine). Library: closed-form sum of a range |
| web/playground/examples.js: linear arrays: // an array of numbers in one block of memory | `linear xs = int[5]` | int[n] (wiki/array.md) and linear (wiki/keyword.md): 'no # takes (Type, int)'. Language feature |
| web/playground/examples.js: matching: // a pattern names the parts it wants; find … | `page find {type: "image", src}` | find with a pattern (wiki/pattern-matching.md): the pattern's name src is unbound. Language feature |
| web/playground/examples.js: arguments: // default values, named arguments, any number of arguments | `def total(xs...) = sum xs` | rest parameters: wap's spelling is gathering into a list parameter, def total(xs: numbers): sum xs (wiki/argument.md), but gathering fails ('no total takes (int, int, int)') and sum takes no numbers. Rest of the line ports as def f(…): … and runs |
| web/playground/examples.js: polyglot calls: // write functions the way you know them from Rust, Swift, Kotlin… | `add = \|a, b\| a + b / { \|x\| x * 2 } / .map { $0 * 10 } / func … -> String / fun Int.plus(n: Int) = this + n` | Rust \|a,b\| lambdas (design note only), Swift $0 blocks (wiki/it.md, unknown name), Swift -> return types, Kotlin extension fun Int.plus. Language features; also [1, 2, 3].map { it * 10 } fails |
| web/playground/examples.js: broadcasting: // a function of one number works on a whole list | `square [1 2 3], square all xs` | broadcasting a number function over a list (wiki/broadcasting.md square [1 2 3] == [1 4 9]): 'no square takes (list<int>)'. Language feature |
| web/playground/examples.js: classes: // classes with methods, inheritance and super | `class animal { name; speak := … } / super.speak` | an untyped field `name;`, getters `speak := …` in a class body (wiki/class.md: not found on the instance) and super. Language features |
| web/playground/examples.js: properties: // computed properties, generic classes, extension methods | `fahrenheit(f) := {…} setter / class Box<T>{item:T} / extension Int { func squared() -> Int {…} }` | class setters and getters, Box<T> glued generics, Swift extension blocks. Language features |
| web/playground/examples.js: welcoming errors: // an unclear line is an error that offers its readings | `say 3 == 3` | gives yes; wiki/function.md says an untyped parameter's call is refused naming both readings. Language feature (refusal) |
| web/playground/examples.js: signals: // whenever and on change react to a value changing | `total := price * count / on change total { … value }` | wap needs use signals and price = signal(3) (wiki/signal.md); a := over signals fails at run ('another shape than the Signal wanted') and value in a handler is unknown (known red test_signal_wanted). Language feature |
| web/playground/examples.js: listeners: // listeners are values | `alarm = whenever t > 30 {…} / remove alarm from listeners of t / count listeners of t` | value in handlers, listener values, listeners of. Language/library feature |
| web/playground/examples.js: signals in lists: // a function can watch every value of a list | `on change s { print "changed to " + value }` | value in handlers; signals need signal(…). Language feature |
| web/playground/examples.js: emit and on: // send your own event with emit, handle it with on | `on overheat {…} / emit overheat{degrees: 97}` | on/emit of named events (wiki/keyword.md; known red test_keyword_wanted); lib/events.wap has only listen/emitted functions. Language feature |
| web/playground/examples.js: events: // click the buttons below the code | `html{ button{ …, on click {…} } … }` | html{…} markup: 'wap does not lower this form yet' (wiki/html.md). Language feature |
| web/playground/examples.js: timers: // a timer ticks every second | `on every 1 second {…} / at 9:00 {…}` | on every / at time (wiki/signal.md): unknown name / not lowered. Language feature |
| web/playground/examples.js: shader: // paint a WGSL fragment shader | `gradient = shader { @fragment fn … }` | shader { WGSL } raw blocks and paint(shader, w, h, values) (wiki/graphics.md): the block is read as wap. Language feature + host |
| web/playground/examples.js: shader mouse: // a shader under the mouse | `ripples = shader { … $mouse … }` | shader raw blocks, $name values, mouse_x/mouse_y host words. Language feature + host |
| web/playground/examples.js: gpu map: // @gpu asks for the graphics card | `sum(xs.map(x => x * x) @gpu)` | @gpu: 'wap does not lower this form yet'. Language feature |
| web/playground/examples.js: game of life: // Conway's Game of Life | `for (x, y) in [(1, 0), …] / on every 500ms {…}` | destructuring for (x, y) in (no wiki line; for [x, y] fails too) and on every timers. Language features |
| web/playground/examples.js: on exit: // on exit runs when the program is done | `on exit { print "bye" }` | compiles but never prints bye (wiki/signal.md: on exit runs once as the run ends). Language feature |
| web/playground/examples.js: tasks: // a task runs beside the program | `go { sleep(100ms); print "late" }` | compiles but late never prints, even with a sleep after (wiki/async.md: the program waits for its tasks). Language feature |
| web/playground/examples.js: markup: // markup inside html{…} shows as a page | `html{ h2{…} p{…} ul{…} }` | html{…} markup not lowered (wiki/html.md). Language feature |
| web/playground/examples.js: element events: // a button with a click handler | `html{ button{ "+1", on click {…} } … }` | html{…} markup and on click. Language feature |
| web/playground/examples.js: fine updates: // after a click only what changed is redrawn | `html{ style{ .done{…} } … }` | html{…} markup, style blocks. Language feature |
| web/playground/examples.js: components: // a component is a function that returns markup | `def Counter(label, start): html {…}` | html-typed functions and markup. Language feature |
| web/playground/examples.js: cleanup: // on mount and on cleanup | `def Fruit(label): html { on mount {…} on cleanup {…} … }` | markup, on mount/cleanup. Language feature |
| web/playground/examples.js: keyed list: // with a key, a list item keeps its element | `ul{ [li{ key: todo.id todo.text } for todo in todos] }` | markup with keys. Language feature |
| web/playground/examples.js: form binding: // bind ties an input to a variable | `input{ bind: name }` | markup and bind. Language feature |
| web/playground/examples.js: styles: // styles are data too | `style{ ".card": {…} } / p{ style: {…} }` | markup styles. Language feature |
| web/playground/examples.js: routes: // each address of the page shows its own block | `route "/" {…} / route "/users/:id:int" {…}` | route blocks: not lowered. Language feature |
| web/playground/examples.js: forms: // the form sends what you type to the route /items | `post "/items" {…} / route "/" { div{ form{…} } }` | post/route blocks and markup. Language feature |
| web/playground/examples.js: transitions: // CSS transitions | `li{ key: … starting-style: {…} transition: … }` | markup transitions. Language feature |
| web/playground/examples.js: wasm modules: // a Rust library compiled to WebAssembly | `use wasm ./test/fixtures/components/rust_demo.wasm as demo` | use of a .wasm by path with `wasm` and `as` (wiki/use.md spells it use "m.wasm"); the fixture test/fixtures/components/rust_demo.wasm does not exist in wap. Language feature + fixture |
| web/playground/examples.js: C libraries: // C functions and zlib, compiled to WebAssembly | `use c / import test/fixtures/wasm/zlib` | use c and the zlib wasm fixture (absent in wap). Library + fixture |
| web/playground/examples.js: kitchen sink: SAMPLES.kitchensink | `(samples/laws/kitchensink.wap)` | the sample fails to compile natively: lib/markup.warp line 53:22: the rule writes $e, which its pattern has no hole for |
| web/playground/guide.md: Conditions: if now < 12h | `if now < 12h : "morning" else "later"` | comparing an Instant with a duration (`now < 12h`: Instant/Quantity are not Comparable); language/library feature. The `:` if-else also needs `then` in wap |
| web/playground/guide.md: Hello, world: "Hello, \:world" | `"Hello, \:world"` | named entities in texts, `\:world` → 🌍 (wiki/uniscript.md); language feature: wap keeps the text as written |
| web/playground/guide.md: Loops: 3 times: print("hi") | `3 times: print("hi")` | `n times` with a block (test_block_wanted: `3 times { … }`); language feature |
| web/playground/guide.md: Wap reads wap: evaluate(n) := match n { data($a + $b) … | `evaluate(n) := match n { 	data($a + $b) => …` | `parse(text)` as the compiler's parser giving a tree (wap's parse("2 + 3 * 4") gives the text back) and `data($a + $b)` patterns; language feature |
| web/playground/guide.md: Closures: sort([8 3 1 5 2], {$0 > $1}) | `sort([8 3 1 5 2], {$0 > $1})` | a block's positional parameters `$0`, `$1` (wiki/it.md, test_it_wanted); language feature. `sort(xs, (a, b) => a > b)` runs today |
| web/playground/guide.md: Errors: 1 / 0 | `1 / 0` | exact integer division raising `divide by zero` (wiki/Footguns.md); wap gives ∞. Language feature (test_number_wanted) |
| web/playground/guide.md: Errors: f(x) := if x < 0 then error …; r: number? = f(-1) | `r: number? = f(-1)` | an Error kept in an optional place (`this gives Error or int, the name holds number?`; int? alike, wiki/Error.md); language feature |
| web/playground/guide.md: Errors: r = try 10/0 | `r = try 10/0` | a bare `try` keeping the raised error as a value, and 10/0 raising (wiki/Exception.md); language feature |
| web/playground/guide.md: Modules: use math; max(√2 arc_cosine(π/4)) | `max(√2 arc_cosine(π/4))` | exact roots `√2` (wap: 'no exact roots yet: write √2.0'); language feature |
| web/playground/guide.md: Numbers: 10 / 4 | `10 / 4  => 5/2` | exact fractions from integer division (wap gives 2.5); language feature (test_number_wanted) |
| web/playground/guide.md: Numbers: 2 ^ 100 | `2 ^ 100  => 1267650600228229401496703205376` | unbounded ints (wap gives 0); language feature (test_number_wanted) |
| web/playground/guide.md: Numbers: 1/3 + 1/6 | `1/3 + 1/6  => 1/2` | exact fractions (wap gives 0.5); language feature |
| web/playground/guide.md: Numbers: 0.1 + 0.2 == 0.3 | `0.1 + 0.2 == 0.3  => yes` | exact decimals (wap gives no); language feature |
| web/playground/guide.md: Numbers: √2 * √2 | `√2 * √2` | exact roots; language feature |
| web/playground/guide.md: Numbers: 0.1f + 0.2 | `0.1f + 0.2` | the float suffix `f` (test_number_wanted); language feature |
| web/playground/guide.md: Lists: friends = data [Alf, Bob] | `friends = data [Alf, Bob]` | `data [...]` keeping words as symbols (wiki/data.md); language feature |
| web/playground/guide.md: Lists: [x² for x in 1 2 3 4] | `[x² for x in 1 2 3 4]` | superscript powers `x²` (test_operator_wanted) and a comprehension over a bare spaced list; language feature |
| web/playground/guide.md: Lists: sort(["banana" "fig" "kiwi"], {it.length}) | `sort(["banana" "fig" "kiwi"], {it.length})` | sort by a key block `{it.length}`; language/library feature |
| web/playground/guide.md: Whole lists at once: square := it * it; square [1 2 3] | `square := it * it square [1 2 3]` | broadcasting a function of one number over a list (wiki/broadcasting.md); language feature |
| web/playground/guide.md: Objects: {name: "Ada" age: 36} | `{name: "Ada" age: 36}` | a map/object literal without commas, `{a: 1 b: 2}` (wiki/list.md: 'not yet without commas'); language feature. With commas it runs today |
| web/playground/guide.md: Matching: match age { 0 to 12 => … } | `match age { 0 to 12 => "child"; 13 to 19 => "teen"; other => "adult" }` | range cases in match (wap: 'matches literals, names and _ so far'); language feature |
| web/playground/guide.md: Matching: day = today.weekday | `day = today.weekday match day { Saturday \| Sunday => … }` | `today.weekday` (time library) and `\|` alternatives in match; library + language feature |
| web/playground/guide.md: Matching: page find {type: "image", src} | `page find {type: "image", src}` | `find` with a map pattern binding its parts; language feature |
| web/playground/guide.md: Types and classes: class Point { x: int y: int } | `class Point { x: int y: int } Point{x: 1 y: 2}.x` | a map/object literal without commas, `{a: 1 b: 2}` (wiki/list.md: 'not yet without commas'); language feature. With commas it runs today; the class's fields also need `;` or `,` (`class Point { x: int; y: int }`, wiki/class.md): then it gives 1 |
| web/playground/guide.md: Data and storage: stored visits default 0 | `stored visits default 0` | `stored` variables (test_storage_wanted); language feature |
| web/playground/guide.md: Data and storage: stored people: [Person] | `stored people: [Person]` | stored tables of a class (test_storage_wanted); language feature |
| web/playground/guide.md: Data and storage: write ./shopping.txt "milk" | `write ./shopping.txt "milk" read ./shopping.txt` | path literals `./file` (wiki/significant-whitespace.md); language feature. `write "shopping.txt" "milk"` runs today |
| web/playground/guide.md: Values that follow: whenever x > 2 : print "big" | `whenever x > 2 : print "big"` | `whenever` (wap does not lower this form yet); language feature |
| web/playground/guide.md: Events and timers: on ping : print "pong" | `on ping : print "pong" emit ping` | `on`/`emit` events (wap does not lower this form yet); language feature |
| web/playground/guide.md: Web pages: html{ p{ "hello" } } (and the four markup snippets after it) | `html{ p{ "hello" } }; html{ b{class:"fat" "hello" } }; html{ h1{…} p{…} }; html{ ul{ li all fruits } }; html{ input… button{ on click … } }` | `html{…}` markup (wap does not lower this form yet); language feature |
| web/playground/guide.md: Servers: route "/" { "hello" } (and the two route snippets after it) | `route "/" { "hello" }; route "/" { b{"bold!"} }; route "/square/:n:int" { n*n }` | `route` (nothing defines route) and markup; library + language feature |
| web/playground/guide.md: Paint: photo = image(./samples/graphics/photo.jpg) | `photo = image(./samples/graphics/photo.jpg)` | path literals `./file`; language feature |
| web/playground/guide.md: Shaders: paint(stripes, 64, 32) | `paint(stripes, 64, 32)` | paint of a function of (x, y) as a shader (no paint takes (function, int, int)); library feature |
| web/playground/guide.md: GPU: total = sum(xs.map(…) @gpu) | `total = sum(xs.map(x => sin(x) * exp(x) + cos(x * 3)) @gpu)` | `@gpu` (wap does not lower this form yet); language feature |
| web/playground/guide.md: Notes and chords: use sound; play C4 … 🎶 | `play(chord(A3, minor), 1s) 🎶` | a bare enum case where its enum is expected (`minor` is refused as ChordKind or Scale though chord takes a ChordKind), and `🎶` (nothing defines it); language feature |
| web/playground/guide.md: Notes and chords: help(sound) | `help(sound)` | `help` listing a module's words; library feature |
| web/playground/guide.md: Notes and chords: play(scale(D4, dorian), 150ms) | `play(scale(D4, dorian), 150ms)` | playing a list<Note> (`pitches_of: no definition takes these values' types`: list<Note> does not reach pitches_of(list<any>)); language feature |
| web/playground/guide.md: Rhythm: play([C4 E4 G4 E4], beat(1/2)) | `play([C4 E4 G4 E4], beat(1/2))` | playing a list<Note>, as above |
| web/playground/guide.md: Songs: bass = go { play([C3 G2 A2 F2], beat 1) } | `play([C3 G2 A2 F2], beat 1)` | playing a list<Note>, as above |
| web/playground/guide.md: Music files: play ./samples/sound/tune.mp3 | `play ./samples/sound/tune.mp3` | path literals `./file`; language feature |
| web/playground/guide.md: Effects: wave_shape = "square"; attack = 20ms | `attack = 20ms … osc(C3, 1s, "saw") \|> lowpass(900) \|> delay(0.25) \|> out` | settings given durations (`attack = 20ms`: sound.wap reads attack as float), `\|>` piping into a call's first argument, and playing a list<Note>; language/library feature |
| web/playground/guide.md: Wap reads itself: shown(code) := if code is key … | `shown(parse("1 + 2 * x"))` | `parse` giving the compiler's tree and `is key` (key names no type); language feature |
| web/playground/guide-expert.md: Hello, world: print "Hi" // printed, not the value | `"Hello, \:world"` | named entities in texts `\:world`; language feature |
| web/playground/guide-expert.md: Numbers: [2 ^ 100, 1/3 + 1/6, 7 mod 2, 10 / 4] | `[2 ^ 100, 1/3 + 1/6, 7 mod 2, 10 / 4]` | unbounded ints and exact fractions (wap: [0, 0.5, 1, 2.5]); language feature. wap also shows lists with commas |
| web/playground/guide-expert.md: Matching: match 2 { 1 \| 2 => … } | `match 2 { 1 \| 2 => "small"; 3 to 9 => "medium"; n if n < 0 => "negative"; other => "big" }` | `\|` alternatives, ranges and guards in match; language feature |
| web/playground/guide-expert.md: Matching: r = {status: 200, …} | `match r { {status: 200, data: {user: {name}}} => name; _ => "?" }` | map patterns in match; language feature |
| web/playground/guide-expert.md: Lists: [x² for x in [1 2 3 4] where x > 2] | `[x² for x in [1 2 3 4] where x > 2]` | superscript powers `x²`; language feature |
| web/playground/guide-expert.md: Whole lists at once: square := it * it; [square [1 2 3], …] | `square [1 2 3]` | broadcasting a function of one number over a list; language feature |
| web/playground/guide-expert.md: Objects: ada = {name: "Ada" age: 36} | `ada = {name: "Ada" age: 36}` | a map/object literal without commas, `{a: 1 b: 2}` (wiki/list.md: 'not yet without commas'); language feature. With commas it runs today |
| web/playground/guide-expert.md: Types and classes: class Point { x: int y: int }; [type(3), …] | `class Point { x: int y: int }; [type(3), "3" is text, "3" as int, Point{x: 1 y: 2}.x]` | a map/object literal without commas, `{a: 1 b: 2}` (wiki/list.md: 'not yet without commas'); language feature. With commas it runs today; the class's fields also need `;`; and `type(3)` is int in wap, shown as such, not `class` |
| web/playground/guide-expert.md: Data and storage: stored people: [Person] | `stored people: [Person]` | stored tables of a class; language feature |
| web/playground/guide-expert.md: Errors: 1 / 0 | `1 / 0  => Error("divide by zero at 1:1")` | integer division raising divide by zero (wap gives ∞); language feature |
| web/playground/guide-expert.md: Events and timers: on ping : print "pong"; emit ping | `on ping : print "pong"; emit ping` | `on`/`emit` events; language feature |
| web/playground/guide-expert.md: Web pages: fruits = ["apple" "pear"]; html{ … } | `html{ h1{"Fruit"} ul{ li all fruits } }` | `html{…}` markup; language feature |
| web/playground/primer.md: Data: person = { name: "Ada" age: 30 … | `person = { name: "Ada" age: 30 tags: ["math" "code"] address: {city: "London"} }` | map entries without commas fail when a space follows the colon: `{a: 1 b:2}.b` is refused (nothing defines b), `{a:1 b: 2}.b` gives 2 (test_examples_page pins `{a:1 b:2}.b`; wiki/data.md); looks like a reader bug, language |
| web/playground/primer.md: Data: person = {name: "Ada", address: …}; person.address.city | `person.address.city` | a dotted path through a map of mixed values (`.city` on text \| map<text,text>); test_examples_wanted `{a:1 b:2 c:{d:3 e:4}}.c.d` is red; language |
| web/playground/primer.md: Numbers: [2^100, 0.1 + 0.2 ≈ 0.3, …] | `[2^100, 0.1 + 0.2 ≈ 0.3, 1/3 + 1/6 == 1/2, 7/2, 7/!2, √4]` | unbounded int: 2^100 gives 0 (and 2^64 gives 0); known red test_number_wanted `big: int = 2^70`; language |
| web/playground/primer.md: Text: n = 7; ["ab" + "cd", …] | `n = 7; ["ab" + "cd", "n=\(n)", #"warp", "warp".upper, 3 times "ab", "warp"#(3…)]` | `3 times "ab"` (red: test_string_wanted, wiki/string.md) and slicing by a range `t#(3…)` (no # takes (text, Range); wiki/indexing.md); language |
| web/playground/primer.md: Truth and conditions: x = 5 / size = if x > 9 : "big" … | `size = if x > 9 : "big" else if x > 3 : "mid" else "small"` | `if cond : a else b` (wiki/syntax.md `if it<2 : 1 else …`): `else` after `if c : v` is read as an unknown name; `then` and braces work; language |
| web/playground/primer.md: Truth and conditions: switch 3 { … } | `switch 3 { 1: "one" 3: "three" default: "many" }` | switch: "wap does not lower this form yet" (red: test_keyword_wanted, test_switch_wanted); language |
| web/playground/primer.md: Lists: xs = [3 1 2]; xs.add(4); … | `[#xs, xs#1, sort xs, sum xs, xs#(2…3)]` | slice by a range `xs#(2…3)` (no # takes (list<int>, Range); wiki/indexing.md); language |
| web/playground/primer.md: Lists: square := it * it; [[1 2 3 4] where it > 2, …] | `square := it * it; [[1 2 3 4] where it > 2, [x² for x in 1…4 where x > 2], square [1 2 3]]` | comprehensions `[x² for x in … where …]` (wiki/keyword.md for … if), postfix ² (wiki/operator.md), and a function of a number broadcasting over a list (red: test_broadcasting_wanted); language |
| web/playground/primer.md: Loops: for i in 1 to 3 { print i } | `for char in "ab": print it` | `it` as the item of a named loop `for x in xs` (wiki/for.md: "the variable is also it"); language |
| web/playground/primer.md: Loops: total = 0; for (a, b) in [(1, 2), (3, 4)] … | `for (a, b) in [(1, 2), (3, 4)] { total += a * b }` | destructuring a pair in a for loop (`for (a, b) in` refused: no place to assign; `for a, b in` binds b to the pair); language |
| web/playground/primer.md: Loops: sum = 0; for int in [1, "a", 3] … | `for int in [1, "a", 3] { sum += int }` | a type name as loop variable matching by type: runs, then fails "this any holds a value of another type than the int wanted"; language |
| web/playground/primer.md: Functions: fib(n) := if n < 2 then n else … | `fib(n) := if n < 2 then n else fib(n - 1) + fib(n - 2)` | a recursive function's inferred result type: refused "needs its full result type: write fib(…): int" (red: test_type_wanted fibonacci); language |
| web/playground/primer.md: Types and classes: class Animal { name: "?"; speak := "..." } | `class Animal { name: "?"; speak := "..." } class Dog extends Animal { speak := name + " barks" }` | a field default taking its type (`name: "?"`, red test_class_wanted) and getters `speak := …` overridden in a subclass (red: a body definition without parentheses is a getter); also type(3) shows "int"; language |
| web/playground/primer.md: Types and classes: class Account { owner: text; balance: int } | `c = copy(a) [a.balance, c === a, c == a]` | copy(x) of an instance (no copy takes (Account); wiki/reference.md `copy(a)`); its expectation `c === a` is no follows warp's identity reading, wap's === would give yes; language |
| web/playground/primer.md: Errors: r = try { [1]#5 } else { "caught" } | `s = f(-1) t = try 10/0` | bare `try X` as a value ("nothing defines try", even wiki/Error.md's `r = try 10 ÷ 0`), and an error value held untyped (`s: int? = f(-1)` refused: Error or int is no int?); language |
| web/playground/primer.md: Effects: price(net) := net * (1 + emit tax_rate) | `price(net) := net * (1 + emit tax_rate) on tax_rate { 0.2 }` | effect handlers emit/on (red: test_effects_wanted; wiki/effects.md); language |
| web/playground/primer.md: Events: alarms = 0; on alarm { … } | `alarms = 0; on alarm { alarms += event.level }; emit alarm{level: 2} … whenever t > 30 { waves += 1 }` | emit/on events and whenever (red: test_keyword_wanted, test_signal_wanted); language |
| web/playground/primer.md: Tasks and channels: job = go { 6 * 7 } | `shared count = 0 … ch = channel() …` | shared values, go/await, channels (red: test_async_wanted, test_channels_wanted); language |
| web/playground/primer.md: Pages: fruits = ["apple" "pear"]; div{ … } | `div{ h1{"Fruit"} ul{ li all fruits } }` | tags as values / `li all xs` ("wap does not lower this form yet", wiki/html.md); language |
| web/playground/primer.md: Laws and tests: square(x) := x * x; law …; test … | `test square(3) == 9` | the `test` keyword (wiki/keyword.md `test square(3) == 9`): nothing defines test; `law` alone runs; language |
| samples/advanced/filled_circle.wap: surface = int[height * width] | `height=window.height; surface = int[height * width]; paint(surface)` | int[n] as n zeros (wiki/array.md, red in test_array_wanted); reading window.height / window.width (wiki/graphics.md names window.width as a setter only); paint(list) of a 0/nonzero ink list without width and height |
| samples/advanced/mandelbrot_canvas.wap: pixels = int[width * height] | `pixels = int[width * height]; pixels[…] = steps == max_iter or steps % 2 == 1; paint(pixels, width, height)` | int[n] as n zeros (wiki/array.md, red in test_array_wanted); paint of a bool / 0-1 ink list (wap's paint takes 0xAARRGGBB ints) |
| samples/advanced/neural_net.wap: hidden_weights = matrix(2, 4, weight) | `hidden_weights = matrix(2, 4, weight)` | lib/matrix.wap names matrix(r, c, f), filled_matrix, zeros, ones, random_matrix, rows, cols, shape, … in its header but defines none of them (library gap). Also syntax on the way (partial/advanced/neural_net.wap): global a, b → one global per line; (hidden, output) = f() → hidden, output = f(); for (input, target) in xs → for input, target in xs; taking pairs apart in a for head (for (input, target) in examples) is missing too |
| samples/advanced/self_parser.wap: shown(code) := if code is key then "(" + code.op + … | `shown(code) := if code is key then "(" + code.op + " " + shown(code.key) + …` | a parsed node's parts as wiki/node.md promises (code.op, code.key, code.value on parse(text)'s Node; Node has no field op) and a test 'is key' for a key node |
| samples/acceleration/gpu_arrays.wap: totals = (prices .* counts) @gpu | `totals = (prices .* counts) @gpu` | the @gpu annotation (wiki/graphics.md 'On the GPU'); also .* of a float list by an int list ([1.5, 2, 0.25] .* [4, 3, 8]: .* takes list<T> × list<T> only) |
| samples/acceleration/gpu_f16.wap: halves: [f16] = [0.25, 1.5, 1000, 0.1] | `halves: [f16] = [0.25, 1.5, 1000, 0.1]; gpu_compute(doubling, halves, 1)` | the f16 element type for GPU lists (a float list literal does not become [f16]); gpu_compute exists only as a host word in lib/host/native_host/gpu.wap |
| samples/acceleration/gpu_map.wap: on_cpu = sum(xs.map(x => sin(x) * exp(x) + cos(x * 3)) @cpu) | `xs = float[n]; … xs.map(…) @cpu / @gpu` | the @cpu / @gpu annotations on a map (wiki/graphics.md 'On the GPU'); float[n] zeros (wiki/array.md, red in test_array_wanted) |
| samples/acceleration/gpu_million.wap: doubled = xs.map(x => x * 2) @gpu | `xs = float[n]; doubled = xs.map(x => x * 2) @gpu` | the @gpu annotation on a map (wiki/graphics.md 'On the GPU'); float[n] zeros (wiki/array.md, red in test_array_wanted) |
| samples/algorithms/swap_sort.wap: if A[i] < A[j] { A[i], A[j] = A[j], A[i] } | `A[i], A[j] = A[j], A[i]` | several values assigned to list items at once (wiki/multi-value.md gives x, y = y, x for names; with items as targets wap reads the left side as a list literal: 'a list's items are of one type') |
| samples/errors/try_failed_json.wap: settings.theme | `settings = try json.parse("{ not json") else { theme: "light" }; settings.theme` | a field read on a dynamic value (json.parse gives any; .theme, and settings["theme"] fails at run time with '#: no definition takes these values' types') |
| samples/events/effects.wap: price(net) := net * (1 + emit tax_rate) | `price(net) := net * (1 + emit tax_rate); on tax_rate { 0.2 }; price.effects; effects of total` | effect handlers: emit / on <name> { … } and the effects of a function (wiki/effects.md 'Effect handlers') |
| samples/events/ticks.wap: on every 200 ms { | `ticks = 0; on every 200 ms {` | the spaced timer phrase 'on every 200 ms { … }' (wiki/signal.md writes 'on every 1 second {…}'; lib/timers.wap only takes every(200ms)); rewritten it compiles, but natively the timer never fires: the run prints 'main done …' and ends with no tick |
| samples/functions/block_arguments.wap: 3 times{ | `repeats(n: int, block) := { … block() }; repeats 3{ … }; 3 times{ … }; twice(body: block) := 2 times body` | the count word 'n times { … }' (wiki/block.md: `3 times { print "Hi" }`; even alone wap answers 'a list's items are of one type'). On the way (partial/functions/block_arguments.wap): a glued 'repeats 3{' is refused as 'does not lower this form' (needs 'repeats 3 {'), and an untyped parameter named block is ø (needs 'body: block') |
| samples/functions/functions.wap: result = (square all numbers) | `def square := it * it; result = (square all numbers).filter(…).reduce(…)` | broadcasting a one-item function over a list with 'all' (wiki/all.md); further down the sample: pipes, partial application, closures with captured counters |
| samples/functions/queens.wap: board = n times [0] | `fn is_safe(queens, row, col) { … }; for r in range(row); board = n times [0]` | repeating a list with 'n times [0]' (the sample's own comment names it; wap types it list<function or int or list<int>>). On the way (partial/functions/queens.wap): fn f(a) { … } → f(a: T) := { … } with typed parameters, range(n) → 0..n |
| samples/functions/list_overloads.wap: play(xs: notes) = "playing \(count xs) notes" | `play(xs: notes) = …; total(xs: ints) = sum xs` | plural type words as list types (notes = list<note>, ints = list<int>; wiki/array.md, wiki/alias.md) |
| samples/functions/code_as_data.wap: data($a + 0) => a | `simplify(code) := match code { data($a + 0) => a … }` | code patterns with $holes in a match (data($a + 0) => a; wiki/pattern-matching.md) |
| samples/functions/warp_reads_warp.wap: data($a + $b) => evaluate(a, bindings) + evaluate(b, bindings) | `evaluate(n, bindings) := match n { data($a + $b) => … }` | code patterns with $holes in a match (wiki/pattern-matching.md) on parse(text)'s nodes |
| samples/functions/y_combinator.wap: fact = Z(self => n => if n < 2 then 1 else n * self(n - 1)) | `half(f: function) := x => f(v => x(x)(v)); Z(f) := half(f)(half(f))` | self-application of an untyped lambda (x(x)): wap's typer gives self(n - 1) the type ø ('no * takes (int, ø)'); a recursive function type or a dynamic function call is needed |
| samples/geometry/pga_visual.wap: last_x = mouse_x | `last_x = mouse_x; on frame { if mouse_down { … } }` | the pointer words mouse_x, mouse_y, mouse_down for programs (wiki/graphics.md 'Input and frames'; they exist only inside lib/host/native_host/window.wap, which a program cannot use). Also on frame needs 'use frames' besides 'use pga_draw' |
| samples/golf/arabic-to-roman.wap: symbols = [1000: "M", 900: "CM", 500: "D", …] | `symbols = [1000: "M", 900: "CM", …]; for entry in symbols: … entry.key … entry.value` | an ordered list of number: text pairs ([1000: "M", …], read as entry.key / entry.value); wap's maps take word or text keys only ('a map's keys are words or texts') |
| samples/golf/arabic-to-roman.short.wap: use os;for args:{n=int(it);r="";for v,s in [1000:"M",900:"CM",…]:while n>=v:{r+=s;n-=v};print r} | `for v,s in [1000:"M",900:"CM",…]:` | an ordered list of number: text pairs with number keys (as arabic-to-roman.wap); also 'for args:{' needs a blank after the colon |
| samples/golf/quine.wap: print format(template, [newline, newline, …, quote, template, quote, newline]) | `use text; print format(template, [ … ])` | format(template, values): '{}' holes filled in order from a list (lib/text has no format; only time's format(Instant/Duration)) |
| samples/gpu/kaleidoscope.wap: kaleidoscope = shader { | `kaleidoscope = shader { … WGSL … }; on frame: paint(kaleidoscope)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame |
| samples/gpu/lava_lamp.wap: var field = 0.0; | `lamp = shader { … WGSL … }; on frame{paint(lamp)}` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame |
| samples/gpu/ringed_planet.wap: var color = vec3f(0.004, 0.006, 0.015) + … | `planet = shader { … WGSL … }; on frame: paint(planet)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame |
| samples/gpu/rings.wap: var color = mix(from1 * 0.28, from0, on_ring); | `rings = shader { … WGSL … }; on frame{paint(rings, shown_width(), shown_height(), {channel0: noise, channel1: tint})}` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame; channels of images bound to the shader |
| samples/gpu/northern_lights.wap: let hues = array<vec3f, CURTAINS>(vec3f(.1, 1, .45), … | `lights = shader { … WGSL … }; on frame: paint(lights)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame (without the shader word the WGSL is read as wap) |
| samples/gpu/gpu_visualizer.wap: var travelled = 0.0; | `tunnel = shader { … WGSL … }; paint(tunnel, width, height)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame |
| samples/gpu/scene_3d.wap: use graphics | `use graphics; use scene; … shader { … }; paint(render, size, size, {size: [size, size]})` | the module graphics (no graphics.wap in wap's lib); the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) / shown_frames painting it each frame |
| samples/gpu/fish.wap: use graphics | `use graphics; use "fish_mesh.wap"; paint(fish_color, frame_width, frame_height)` | the module graphics (no graphics.wap in wap's lib); paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints); fish_mesh.wap's gaps |
| samples/gpu/manual_3d_object_viewer.wap: use graphics | `use graphics; paint(viewer, size, size)` | the module graphics (no graphics.wap in wap's lib); paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/fish_mesh.wap: corners: [vec3] = float[3 * #kept * #times] | `global fish_corners, fish_colors, …; class FishPose { corners: list; colors: list }; corners: [vec3] = float[…]` | GPU lists of vec3 ([vec3]) made as float[n] zeros (wiki/graphics.md 'GPU-first', wiki/array.md); a class field of a bare 'list' type. Syntax on the way: 'global a, b, c' → one global per line |
| samples/gpu/aquarium.wap: use "fish_mesh.wap" | `use "fish_mesh.wap"; paint(aquarium_color, view_width, view_height)` | fish_mesh.wap's gaps ([vec3] GPU lists, float[n]); paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/julia.wap: z = (x / width - ½) * 3 + (y / height - ½) * 2 * ⅈ | `c = -.8 + .16ⅈ; z = (x / width - ½) * 3 + …; ‖z‖; z²; n++; paint(julia, width, height)` | the imaginary unit ⅈ and complex literals (.16ⅈ), the vulgar fraction ½ as a number, n++; paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/stripes.wap: paint(stripes, 64, 32) | `stripes(x, y) := [sin x, cos y, 1]; paint(stripes, 64, 32)` | paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/voronoi.wap: paint(voronoi, width, height) | `paint(…, width, height) of a wap function` | paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/sdf_scene.wap: color .^ (1 / 2.2) | `render(x, y) := { … color .^ (1 / 2.2) }; paint(render, width, height)` | the element-wise power .^ of a list by a number; paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/ocean.wap: max(curve, 0) . ^ 1.06 .- luminance | `… .^ 1.06 .- luminance …; paint(ocean, width, height)` | the element-wise operators .^ and .- of a list by a number; paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/ocean_sunset.wap: max(curve, 0) . ^ 1.06 .- luminance | `… .^ 1.06 .- luminance …; paint(ocean, width, height)` | the element-wise operators .^ and .- of a list by a number; paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/gpu/warp_compiled_wgsl_shader.wap: hue(h) := 0.5 .+ 0.5 .* [cosine(tau * h), …] | `hue(h) := 0.5 .+ 0.5 .* [cosine(tau * h), …]; paint(swirl, width, height)` | the element-wise .+ of a number and a list; paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/graphics/finger_paint.wap: on key { | `on key { … }; mouse_x / mouse_y / mouse_down; on frame {` | the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit); the pointer words mouse_x, mouse_y, mouse_down for programs (wiki/graphics.md; only inside lib/host/native_host/window.wap); on frame also needs 'use frames' |
| samples/graphics/function_fields.wap: on key { | `ink = field(1, columns, rows); ink(x, y); on key { exit() }; on frame { paint([ink: drop, show]) }` | the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit); passes of wap functions reading a field at a cell, ink(x, y) (wiki/graphics.md 'Fields and passes'; lib/gpu_passes takes WGSL passes) |
| samples/graphics/fluid_25d.wap: on frame { | `on click { … }; on key { … }; on frame { paint([detail: octaves, velocity: drift, …]) }` | the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit); on frame needs 'use frames'; passes of wap functions over fields (wiki/graphics.md 'Fields and passes') |
| samples/graphics/fluid_flame_mouse.wap: on frame { | `on click { … }; on frame { paint([…]) }` | the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit); the pointer words mouse_x, mouse_y, mouse_down for programs (wiki/graphics.md; only inside lib/host/native_host/window.wap); passes of wap functions over fields (wiki/graphics.md 'Fields and passes') |
| samples/graphics/julia_sliders.wap: n++ | `c_re = slider(-1 to 1, -.8); c = c_re + c_im * ⅈ; n++; last_x = mouse_x; paint(julia, width, height)` | n++ (wiki/operators.md); the imaginary unit ⅈ; slider in lib/ui natively; the pointer words mouse_x, mouse_y, mouse_down for programs (wiki/graphics.md; only inside lib/host/native_host/window.wap); paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/graphics/paint_function.wap: paint(ink, width, height) | `ink(column, row) := …; paint(ink, width, height)` | paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/graphics/color_swatches.wap: band_count = #named_colors | `band_count = #named_colors; for pair in named_colors { … channels(pair[0]) }; paint(ink, width, height)` | named_colors (lib/color.wap keeps NAMED_COLORS as NamedColor records, no named_colors word); paint(f, width, height) of a wap function f(x, y) compiled to one WGSL fragment shader (wiki/graphics.md; wap's paint takes passes, a Picture or 0xAARRGGBB ints) |
| samples/graphics/paint_text_gpu.wap: picture = shader { | `picture = shader { @fragment fn main(…) { …  … } }; paint(picture)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) |
| samples/graphics/webgpu.wap: use shaders | `use shaders; demo = shader { … }; paint(demo)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) (use shaders reaches the unported lib/shaders.warp, which wap does not compile: 'nothing defines dark_mode … painted_grays') |
| samples/graphics/shader.wap: on frame{ | `… = shader { … }; on frame{ paint(…) }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader); on frame needs 'use frames' and a blank before { |
| samples/graphics/shader_fields.wap: on frame:	paint([ink, spread, show]) | `ink = shader { … }; spread = shader { … }; on frame:	paint([ink, spread, show]); on escape: exit` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader); on escape / on key events (the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit)); on frame needs 'use frames' |
| samples/graphics/shader_trails.wap: on escape:	exit | `… = shader { … }; on escape:	exit; on frame: paint(…)` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader); on escape (the event words on key { … } and on click { … } (wiki/graphics.md 'Input and frames'; lib/frames.wap knows only frame and exit)) |
| samples/graphics/shader_brush.wap: @fragment fn main(@builtin(position) at: vec4f) -> @location(0) vec4f { | `brush = shader { @fragment fn main(…) … }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) |
| samples/graphics/meshlet_grid.wap: @vertex fn grid(@builtin(vertex_index) index: u32) -> @builtin(position) vec4f { | `… shader { @vertex fn grid(…) … }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) (vertex shaders, meshlets drawn by lib/meshlets) |
| samples/graphics/ez_forest.wap: const SLENDER = array<f32, 4>(0.30, 0.58, 0.40, 0.56); | `… shader { const SLENDER = array<f32, 4>(…); … }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) (lib/forest, lib/meshlets drawing) |
| samples/graphics/million_trees.wap: const SLENDER = array<f32, 4>(0.30, 0.58, 0.40, 0.56); | `… shader { const SLENDER = array<f32, 4>(…); … }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) (lib/forest drawing) |
| samples/graphics/tree_study.wap: let bits = select(select(bitcast<u32>(v.x), … | `… shader { … bitcast<u32>(v.x) … }` | the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) |
| samples/graphics/gaussian_splats.wap: if not gpu_paints() { raise "gaussian_splats: no GPU …" } | `if not gpu_paints() { … }; … shader { … }` | gpu_paints() for programs (only gpu_drawing in lib/host/native_host/window.wap); the shader word: a WGSL raw block made a Shader (wiki/dsl.md 'Raw block', wiki/graphics.md; warp's lib/shaders.warp is not ported to wap, and wap has no shader word) and paint(shader) |
| samples/native/fib.wap: fib(n: i64) as i64 := if n < 2 then n else fib(n - 1) + fib(n - 2) | `@primitive; fib(n: i64) as i64 := …; fib 30` | @primitive files (wiki/primitive.md): wap does not lower them; its own example 'fib(n: i64) as i64 := …; fib 30' is refused ('no fib takes (int)': a numeral does not become an i64 at the call) |
| samples/native/structs.wap: header = Header(len: 0, tag: 7, total: 0) | `@primitive; struct Header { len: u32; tag: u8; total: i64 }; Header(len: 0, tag: 7, total: 0)` | @primitive files (wiki/primitive.md): wap does not lower them; its own example 'fib(n: i64) as i64 := …; fib 30' is refused ('no fib takes (int)': a numeral does not become an i64 at the call); numerals given to u32 / u8 / i64 fields |
| samples/native/uses.wap: print(text_of(doubled(21))) | `@primitive; use "doubling.wap"; doubled(21)` | @primitive files (wiki/primitive.md): wap does not lower them; its own example 'fib(n: i64) as i64 := …; fib 30' is refused ('no fib takes (int)': a numeral does not become an i64 at the call) |
| samples/native/arguments.wap: for i in 1..arg_count() { print arg(i) } | `@primitive; for i in 1..arg_count() { print arg(i) }` | host words arg_count() / arg(i) for a primitive program (wiki/primitive.md); wap's lib/os has args only |
| samples/native/files.wap: write_file("greeting.txt", "Hello from a file") | `@primitive; write_file(…); read_file(…)` | host words write_file / read_file for a primitive program (WASI calls answered by libc); wap's lib/file has neither |
| samples/native/c_calls.wap: import (getenv, strlen) from "c" | `import (getenv, strlen) from "c"; import hypot from "m"` | named FFI imports 'import f from "lib"' / 'import (f, g) from "c"' (wiki/effects.md names 'import f from lib'; wap takes only 'import raylib' whole); @primitive |
| samples/graphics/raylib_sleep.wap: import InitWindow from "raylib" | `import InitWindow from "raylib" (one per function)` | named FFI imports 'import f from "lib"' / 'import (f, g) from "c"' (wiki/effects.md names 'import f from lib'; wap takes only 'import raylib' whole) |
| samples/modules/test_ffi_extended.wap: import strcmp from "c" | `import strcmp from "c"` | named FFI imports 'import f from "lib"' / 'import (f, g) from "c"' (wiki/effects.md names 'import f from lib'; wap takes only 'import raylib' whole) |
| samples/hello/phrases.wap: class full name { given: text; family: text } | `class full name { … }; to greet a full name: …; to render text as pdf: …` | multi-word class names and 'to …' phrase definitions (wiki/class.md 'class full name', wiki/phrases) |
| samples/hello/natural.wap: result = (numbers where it > 0) | `result = (numbers where it > 0).sort(by: it => abs(it)).slice(0, 10)` | the filter word 'where' with an it-condition (xs where it > 0) |
| samples/laws/kitchensink.wap: for (a, b) in [(1, 2), (3, 4)] { products += a * b } | `for (a, b) in [(1, 2), (3, 4)] { … }; test …; use markup; div { p{"x"} }; once ping { … }; emit ping; on set level { … }` | the test word for programs ('test x == y', wiki/keyword.md: a soft check, counted, the run ending with the summary); tuple patterns in a for head; the markup module (lib/markup.warp unported: its rules do not compile); once / emit / on set events (wiki/signal.md, wiki/effects.md) |
| samples/objects/references.wap: test ours.balance == mine.balance | `test ours.balance == mine.balance; test mine === ours` | the test word for programs ('test x == y', wiki/keyword.md: a soft check, counted, the run ending with the summary) |
| samples/types/polymorphism.wap: test combine(1.1, 2.2) == 3.3 | `test combine(1.1, 2.2) == 3.3` | the test word for programs ('test x == y', wiki/keyword.md: a soft check, counted, the run ending with the summary) |
| samples/types/return_polymorphism2.wap: test oki2 == "Integer 2" | `test oki2 == "Integer 2"` | the test word for programs ('test x == y', wiki/keyword.md: a soft check, counted, the run ending with the summary) |
| samples/lists/typed_lists.wap: scores: ints = [90, 75] | `scores: ints = [90, 75]; line = 5 times "-="; print 3 times "ab"` | plural type words as list types (ints = list<int>; wiki/array.md, wiki/alias.md); the count word 'n times x' repeating a text (wiki/block.md) |
| samples/lists/dot.wap: d1 = xs ∘ ys | `xs = float[n]; d1 = xs ∘ ys` | float[n] zeros (wiki/array.md, red in test_array_wanted); the dot operator ∘ on two lists |
| samples/loops/game_of_life.wap: for (dx, dy) in [(1, 0), (2, 1), (0, 2), (1, 2), (2, 2)] { | `for (dx, dy) in [(1, 0), …] {` | taking a pair apart in a for head: for (dx, dy) in [(1, 0), …] (for dx, dy in … is refused too, or gives each name the whole pair) |
| samples/loops/life_kotlin_ranges.wap: for (r, c) in [(0, 1), (1, 2), (2, 0), (2, 1), (2, 2)] { | `for (r, c) in [(0, 1), …] {` | taking a pair apart in a for head: for (dx, dy) in [(1, 0), …] (for dx, dy in … is refused too, or gives each name the whole pair) |
| samples/loops/iterators.wap: for x in Countdown(3) { print x } | `class Countdown { n: int; next() := … }; for x in Countdown(3)` | the iterator protocol: a for loop over an object whose class has next(), until ø |
| samples/matching/code_templates.wap: print rounds(data(3 times {print 1})) == data(for i in 0..3 {print 1}) | `swap(c) := match c { data($a - $b) => data($b - $a) … }; $rest...; $(expr) splices` | code patterns and templates with $holes, $xs... rests and $(expr) splices in match (wiki/pattern-matching.md); wap's match takes literals, names and _ only so far (wiki/pattern-matching.md) |
| samples/matching/matching.wap: describe(v) := match v { i: int => i + 1; t: text => t + "!"; _ => "something else" } | `match age { 0 to 12 => …; 65.. => … }; Saturday \| Sunday => …; i: int => …; [first, ...rest] => …` | match cases by range, alternatives (a \| b), type (i: int) and list shape ([first, ...rest]); wap's match takes literals, names and _ only so far (wiki/pattern-matching.md) |
| samples/matching/pattern_clauses.wap: fib(0) := 0 | `fib(0) := 0; fib(n) := …; total([first, rest...]) := …; simplify(data($a * 1)) := a` | functions defined by pattern clauses (literal, list and code patterns as parameters) |
| samples/matching/pattern_values.wap: print page find {type: "image", src} | `page find {type: "image", src}; find_matches(page, image); replace_matches(…)` | tree patterns as values: the infix find, find_matches, replace_matches |
| samples/matching/text_patterns.wap: "0x" + h: hex => from_base(h, 16) | `"0x" + h: hex => …; "/users/" + id: int + "/posts/" + post: int => …` | text patterns in match: pieces and typed holes; wap's match takes literals, names and _ only so far (wiki/pattern-matching.md) |
| samples/matching/tree_patterns.wap: pattern Tagged = ["tag", $label, ..] | `page find {…}; page replace {…} with {…}; pattern Pair = [_, _]; pattern Tagged = ["tag", $label, ..]; pattern Config = {port: int, …}` | find / replace … with … on nested data, named patterns with $holes and .. rests, schema patterns |
| samples/conditions/control_flow.wap: n if n < 0 => "negative" | `match value { 0 => "zero"; n if n < 0 => "negative"; n if n > 100 => "large"; _ => "other" }` | guards in match cases (n if n < 0 => …); wap's match takes literals, names and _ only so far |
| samples/modules/rust_crates.wap: use cargo strsim | `use cargo strsim; strsim.levenshtein(…)` | use cargo <crate>: a crate built as a wasm module and linked (lib/crates holds warp shims only) |
| samples/crates/regex_and_sha2.wap: use crate "regex@1" | `use crate "regex@1"; use crate "sha2@0.10"` | use crate "name@version": Rust crate shims run under warp-host |
| samples/modules/ask_claude.wap: use agent | `use agent; x: T = agent "…"` | the agent module: lib/agent.warp is unported and its rewrite rule does not compile in wap ('the rule writes $name, which its pattern has no hole for') |
| samples/math/graph.wap: data graph={a:b b:c c:d a:d} | `data graph={a:b b:c c:d a:d}; data directed_graph={a→b b→c c→d a→d}` | the quoting word data (data [red green blue], data (x: 3), data {a: b}: wiki/data.md, wiki/node.md; even the wiki's own examples are refused); arrows a→b as data |
| samples/objects/data_structures.wap: mixed = data [1 "two" three 4.0] | `mixed = data [1 "two" three 4.0]` | the quoting word data (data [red green blue], data (x: 3), data {a: b}: wiki/data.md, wiki/node.md; even the wiki's own examples are refused) |
| samples/numbers/bits.wap: print 0b101 + 1        # 6 | `print 0b101 + 1; print 5 as binary; print 7 modulo 3; print 3 is not 4` | binary literals 0b101 (wiki/int.md, wiki/hex.md) and 'as binary'; word spellings modulo, is not |
| samples/numbers/dates.wap: noon = 2024-07-01T12:00Z | `start = now; noon = 2024-07-01T12:00Z; leap_day = 2024-02-29; zoned(noon, "Europe/Berlin")` | date and instant literals (2024-07-01T12:00Z, 2024-02-29; wiki/time.md); the date type is parked in the wiki |
| samples/numbers/factorial.wap: postfix operator !(n: int) := factorial(n) | `postfix operator !(n: int) := factorial(n); test factorial(1000) > 10 ^ 2500; 5!` | overloading postfix ! for int (wap's prelude has a ! for int already: 'give this one another name'); the test word (wiki/keyword.md) |
| samples/numbers/hyperreals.wap: print ε < 0.0001       # yes | `print ε < 0.0001; print ω - 1000 < ω` | comparison of hyperreals (lib/hyperreal.wap has no compare(a: Hyperreal, b: Hyperreal): 'Hyperreal is not Comparable'; wiki/hyperreals.md) |
| samples/numbers/measurements.wap: length = 6.0m ± 0.3m | `length = 6.0m ± 0.3m; area certainly > 10m²; area possibly > 14m²` | intervals with ± and the words certainly / possibly (wiki/library-numeric.md) |
| samples/numbers/power.wap: print [2⁻¹ 2⁰ 2¹ 2² 2³ 2⁴ 2⁵ 2⁶ 2⁷ 2⁸ 2⁹ 2¹⁰] | `print [2⁻¹ 2⁰ 2¹ …]; test pow(2, 10) == 2 ^ 10` | superscript exponents 2⁻¹ … 2¹⁰ (wiki/operator.md); the test word |
| samples/numbers/sin.wap: float sine(float x){ | `float sine(float x){ … if (x >= π) x = x - τ … }` | C-style function definitions 'float sine(float x){…}' and C-style 'if (c) statement' without braces |
| samples/numbers/sine.wap: if(x < 0) return - sin(-x) | `def sin(x: real): …; if(x < 0) return - sin(-x)` | C-style 'if(c) statement' without braces inside a Python-style 'def f(x: real):' body; the type word real |
| samples/numbers/versions.wap: print 1.2.3 < 1.10.0               # yes | `print 1.2.3 < 1.10.0; print version 1.9 < version 1.10` | version literals 1.2.3 and the word version (wiki/dsl.md 'version 1.10.0') |
| samples/objects/json_parser.wap: print parsed.name           # Alice | `arr = []; obj = {}; … print parsed.name` | a field read on a dynamic value (any): json and parser results read as parsed.name. On the way (partial/objects/json_parser.wap): arr: list<any> = [], obj: map<text, any> = {} (an empty list's type is not settled where an untyped function takes it) |
| samples/objects/mixins.wap: mixin Walker { steps: int = 0; walk() := name + " walks" } | `mixin Walker { … }; class Duck with Walker, Swimmer { name }` | mixins: mixin declarations and class … with A, B |
| samples/world/polymarket_odds.wap: print text(round(outcome_prices(market)#1 * 100)) + "%  " + market.question | `market.question` | a field read on a dynamic value (any): json and parser results read as parsed.name (a fetched JSON market) |
| samples/world/strong_quakes.wap: print quake.title + (if quake.tsunami == 1 then "  🌊 tsunami warning" else "") | `quake.title; quake.tsunami` | a field read on a dynamic value (any): json and parser results read as parsed.name (lib/earthquakes' features) |
| samples/world/wikipedia_edits.wap: who = if edit.bot then "🤖 " + edit.user else edit.user | `edit.bot; edit.user` | a field read on a dynamic value (any): json and parser results read as parsed.name (stream events) |
| samples/clustering/emeans.wap: on key { | `on key {` | key events: `on key { … }` |
| samples/graphics/plot_siren.wap: plot(siren, 0, π/100) | `plot(siren, 0, π/100)` | a `plot(f, from, step)` library word |
| samples/graphics/window_size.wap: on frame{ | `on frame{` | frame events: `on frame { … }` |
| samples/physics/usd_bodies.wap: [1.0, 1.0, 1. … | `[1.0, 1.0, 1. …` | a class made with braces and named fields, `Body { name: …, mass: … }` |
| samples/physics/usd_collisions.wap: [1.0, 1.0, 1. … | `[1.0, 1.0, 1. …` | usd_bodies.wap, which it uses (class made with braces) |
| samples/servers/hosting.wap: fib(n)} } | `fib(n)} }` | server routes: `get "/fib/:n:int" { … }` |
| samples/servers/server.wap: div{ | `div{` | the html markup forms `div{ … }` |
| samples/servers/worker.wap: n * n} } | `n * n} }` | server routes: `get "/square/:n:int" { … }` |
| samples/signals/signal_fields.wap: watch(p) := on change p.age { print "age now " + value } | `watch(p) := on change p.age { print "age now " + value }` | change events on a field: `on change p.age { … }` |
| samples/sound/filters.wap: play(chord(A3, minor), bar 1) | `play(chord(A3, minor), bar 1)` | `minor` naming ChordKind.minor where chord expects it (refused as ambiguous with Scale.minor) |
| samples/sound/gpu_visualizer_warp.wap: hue(h) := 0.5 .+ 0.5 .* [cosine(tau * h), cosine(tau * (h + 0.33)), cosine(tau * … | `hue(h) := 0.5 .+ 0.5 .* [cosine(tau * h), cosine(tau * (h + 0.33)), cosine(tau * …` | the dotted broadcast operators `.+` `.*` |
| samples/sound/hum_blocks.wap: samples, t) := for i in 1 to #block { | `samples, t) := for i in 1 to #block {` | a block parameter typed `samples` (`hum(block: samples, t)` is refused) |
| samples/sound/music.wap: a note name in small letters too, a  … | `a note name in small letters too, a  …` | a block of notes as data: `play { c4 e4 g4 [c4 g4] }` |
| samples/sound/rhythm.wap: play([C4 E4 G4 Bb4], beat(1/2))     # a dominant seventh, a half beat each | `play([C4 E4 G4 Bb4], beat(1/2))     # a dominant seventh, a half beat each` | a list of bare pitches `[C4 E4 G4 Bb4]` and `beat(1/2)` |
| samples/sound/signal_graph.wap: play(chord(A3, minor), bar 1) | `play(chord(A3, minor), bar 1)` | `minor` naming ChordKind.minor where chord expects it |
| samples/sound/sound_features.wap: print help(sound) | `print help(sound)` | a `help(value)` word |
| samples/sound/sound_kick_samples.wap: ./kick.wav | `./kick.wav` | `save sound as: ./kick.wav` (a named argument `as` and a path literal) |
| samples/sound/sound_patterns.wap: offbeat() := play([rest, G4, rest, G4 ~ ½, G4 ~ ½], beat 1) # the offbeat chords … | `offbeat() := play([rest, G4, rest, G4 ~ ½, G4 ~ ½], beat 1) # the offbeat chords …` | `rest` and tied notes `G4 ~ ½` in a melody list |
| samples/sound/sound_pipes.wap: osc(C4, 1s, "saw") \|> lowpass(900) \|> delay(0.25) \|> out | `osc(C4, 1s, "saw") \|> lowpass(900) \|> delay(0.25) \|> out` | `lowpass 800` as a pipe stage (a partial call taking the signal later) |
| samples/sound/stereo_sound.wap: linear left_block = float[512] | `linear left_block = float[512]` | a declaration modifier `linear x = float[512]` and `float[n]` |
| samples/sound/visualizer.wap: song = melody_samples(tune, 0.25) | `song = melody_samples(tune, 0.25)` | melody_samples of a note list without its shape argument |
| samples/sound/voices.wap: 3 times{ | `3 times{` | `3 times { … }` |
| samples/storage/todo_app.wap: div{ | `div{` | the html markup forms `div{ … }` |
| samples/system/crontab.wap: "en" | `"en"` | the html markup forms `html{ … }` |
| samples/system/unix_commands.wap: ${count(ls ~/)}" | `${count(ls ~/)}"` | shell commands as values (`~` of two commands) |
| samples/tasks/async.wap: shared done = false | `shared done = false` | the `shared` declaration for threads |
| samples/tasks/parallel_let.wap: left right = sum(depth - 1, x * 2) sum(depth - 1, x * 2 + 1) | `left right = sum(depth - 1, x * 2) sum(depth - 1, x * 2 + 1)` | parallel binding `left right = f() g()` |
| samples/tasks/threads.wap: shared hits = int[1] | `shared hits = int[1]` | the `shared` declaration and `int[n]` |
| samples/text/calculator.wap: print calc("2 + 3 * 4")           # 14 | `print calc("2 + 3 * 4")           # 14` | calc is refused (a parser over `parse` of an expression text) |
| samples/text/uniscript_text.wap: print uniscript("<:alpha/> <:fracture A/> <:infinity/>")   # α 𝔄 ∞ | `print uniscript("<:alpha/> <:fracture A/> <:infinity/>")   # α 𝔄 ∞` | a `uniscript(text)` library word |
| samples/types/pattern_types.wap: print area(p)                        # 12 | `print area(p)                        # 12` | a list fitting a class parameter by pattern (`area(p)` with p a list) |
| samples/types/reflection.wap: print "fields \(p.fields), methods \(p.methods)" | `print "fields \(p.fields), methods \(p.methods)"` | `value.methods` reflection |
| samples/types/return_polymorphism.wap: print "hi " + (sample as text)   # hi seven | `print "hi " + (sample as text)   # hi seven` | `sample as text` choosing an overload by its result type |
| samples/types/types.wap: { | `{` | generic type declarations `type List[T]: { … }` |
| samples/web/collatz_bars.wap: "display:flex;align-items:flex-end;height:360px;border-bottom:1p … | `"display:flex;align-items:flex-end;height:360px;border-bottom:1p …` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/component_binding.wap: "name" } p{ "Hi " + name } } | `"name" } p{ "Hi " + name } }` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/component_totals.wap: div{ button{ on click { count += 1 }, "+" } p{ "n " + count } } | `div{ button{ on click { count += 1 }, "+" } p{ "n " + count } }` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/computed_tags.wap: section.title } } | `section.title } }` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/counter.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/form_submit.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/hello_div.wap: html{ h1{ "hello" } p{ "html{…} is enough to open the app" } } | `html{ h1{ "hello" } p{ "html{…} is enough to open the app" } }` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/html_dsl.wap: "en" | `"en"` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/html.wap: "en" | `"en"` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/keyed_counters.wap: div{ button{ on click { count += 1 }, name } p{ name + " " + count } } | `div{ button{ on click { count += 1 }, name } p{ name + " " + count } }` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/keyframes.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/leaving_list.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/live_region.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/page_custom_event.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/page_elements.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/select_binding.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |
| samples/web/typed_form.wap: html{ | `html{` | the html markup forms `html{ … }` `div{ … }` with events and binding |

## host

| where | warp | needs |
|---|---|---|
| web/playground/examples.js: mouse: // move the mouse over the canvas | `mouse_x, mouse_y, mouse_down / canvas.resize(48, 24)` | mouse_x/mouse_y/mouse_down (wiki/graphics.md) are defined nowhere in lib/: host words. canvas.resize ports as canvas(48, 24) |
| web/playground/examples.js: system values: // system values like dark mode and online are signals too | `on change dark mode {…} / online` | dark mode / online as signals: unknown names. Host words + language feature |
| web/playground/examples.js: channels: // send a message to every tab listening on a channel | `on message from "chat" {…} / send {text: "hi"} to "chat"` | broadcast channels between tabs: unknown names. Host words + language feature |
| web/playground/guide.md: Paint: use draw; canvas(200, 120) | `use draw canvas(200, 120)…show()` | natively the draw module needs wgpu_native (wgpuCreateInstance missing); a host word, not checkable natively |
| web/playground/primer.md: Modules: import cbrt from "m" | `import cbrt from "m"` | `import f from "lib"` foreign C/Rust calls (wiki/effects.md names it, wiki/use.md: foreign calls); host |
| web/playground/primer.md: Pages: class User … stored users: [User] | `stored users: [User] … get "/api/users" … route "/" { … }` | stored tables, get/post routes and route pages ("does not lower this form yet" at route); host |
| web/playground/primer.md: Graphics: rings = shader { @fragment fn main … } | `rings = shader { … } paint(rings, 64, 64, {size: 64})` | a `shader { WGSL }` block: wap parses its body as wap (-> refused); wiki/graphics.md paint(shader); host |
| samples/modules/javascript.wap: use js Math | `use js Math; Math.floor(2.7); use js crypto; crypto.randomUUID()` | use js <global>: browser globals typed by WebIDL (lib/ecmascript.webidl is there, no 'use js' form natively); a host feature of the browser |
| samples/modules/packages.wap: use "../../packages/colors/colors.warp" | `use "../../packages/colors/colors.warp"` | the package folder packages/colors (warp-packages registry clone) is not beside the project; also a .warp module path |
| samples/python/numpy_matrix.wap: use python numpy | `use python numpy` | the python host: `use python numpy` |
| samples/python/python_modules.wap: use python math | `use python math` | the python host: `use python math` |
| samples/storage/orm_transaction.wap: [Account] | `[Account]` | the storage host: `stored accounts: [Account]` |
| samples/storage/orm_units.wap: [Run] | `[Run]` | the storage host: `stored runs: [Run]` |
| samples/storage/orm.wap: [Team] | `[Team]` | the storage host: `stored teams: [Team]` |
| samples/storage/store.wap: stored a default 1 | `stored a default 1` | the storage host: `stored a default 1` |
| samples/wasm/component_reflection.wap: use wasm rust_demo.wasm as demo | `use wasm rust_demo.wasm as demo` | `use wasm rust_demo.wasm as demo` (a component's exports) |
| samples/wasm/wasm_interop.wap: use { memory, table } from "env" | `use { memory, table } from "env"` | `use { memory, table } from "env"` (host imports) |

## expected failure

| where | warp | wap |
|---|---|---|
| samples/errors/errors.wap: dasf }{SFd][sdaf][]{}{sdfa][fds]a[]… | `the whole file: deliberate parse errors` | `` |
