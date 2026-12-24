# Faults of part rest-3, groups 1 to 17 (rest-3a)

## FIXED

Branch `fix-silent-values`, one commit each. "Core lines" are net lines in core, kernel and sugar.

| Group | Core lines | Checks turned green |
|---|---|---|
| a false `! Pure` is accepted | 3 (core) | test_effects_refusals_wanted: a function value it is given is called with effects nothing knows |
| `try x = m[key] else y` loses the fallback | 2 (sugar) | test_try_wanted: try … else gives a missing value's fallback to the name |
| a Node is unequal to the enum case it names | 0 | test_variants: a Node equals the case it names |
| a C struct given by value reads rubbish on Linux | 0 | [Linux] test_c: a C struct given by value |
| `3m` becomes 3 times a variable `m` | 0 (an extension, 21 lines) | none, see ASK; a new line in test_unit_page |

What was wrong:

- **Pure**: calling or passing on a function that is a parameter counted as no effect. It is now refused, also inside a lambda and for a function held in a class's field. Proofs are exempt: they only take functions that compute.
- **Node and case**: the two were compared as texts, and the Node's text came from the enum's generated `text` (`Symbol("red")`), not from its own (`red`). Every place that took a Node as a text had this, not only `==`.
- **C struct**: the calling code for x86-64 was right all along. A missing pair of brackets in a rule pattern of `wap/extensions/c/foreign.wap` meant the struct's size never reached it.
- **`3m`**: the unit now wins and a note names the variable, as wiki/unit.md says. A parameter is still taken as the variable without a word: `f(m) := 3m` gives 6 for `f(2)`, because the reader that glues units sees definitions, not parameters.
- **`try`**: `try y = 10 % x else 5` is still refused, as before ("nothing defines else"): the operator takes `x else 5` as its operand. `(10 % x)` in brackets works, and so does a call or an item.

Tested on Linux x86-64: hello, the whole suite once, and after the last rebase the areas touched again. Nothing is red that plain main does not have red. Twelve lines looked new in the whole suite. Two came from a wrong word in my refusal text, since corrected. Nine are red on plain main on this machine too: test_dev_wanted (2), test_uniscript, test_world_alone (no network), test_branch_review, test_native (2) and test_universe_refusals_wanted (2). The last was test_samples, which had no samples folder.

With the samples linked, test_samples has two red checks, neither from these fixes. Seven samples do not compile, the same seven the part file names. Six print nothing, because this machine lacks wgpu, SDL3, the uniscript library or the tree meshes; a compiler without the fixes fails on the same six.

## BIGGER

1. **`xs.sort!` changes nothing.** Smallest program: `xs = [3, 1, 2]; xs.sort!; print(xs)`. One typed rule, `rule !($f($x: value)) => ($x = $f($x))`, makes it work, but it also catches `x.f!` where f gives an optional, which must stay an unwrap. Telling the two apart took a shape rule, a fallback function and two typed rules, 4 lines, and the two typed rules were refused as "fit equally". A plain field, `tree.left!`, needs a fifth. No sample uses the form.
2. **A list in an `any` against the same list.** The cause is not machine words, as the group says: the Python list holds ints. `==` of two values that are both `any` compares lists only when both have the same layout, so a `list<any>` never equals a `list<int>`. Smallest program, gives `no`:
   ```wap
   same(a: any, b: any) := a == b
   item(i: int): any := i
   got(): any := (1 to 3).map(i => item(i))
   print(same(got(), [1, 2, 3]))
   ```
   Idea: `any_equality_bodied` in `wap/core/emit/equality.wap` compares two lists of unlike layout item by item as `any`. An overload in the types module looks shorter, but its dispatcher only knows the list types of the compile that built the module. Not tried, so not counted.
3. **A compiled module and its program each hold their own `TALLY`.** The module exports only its own file's values. It would have to export those of the source files it uses too, and the program read them from the module. That is `compiled_once`, `module_section` and `module_brought` in `wap/extensions/wasm/modules.wap`. Not tried, so not counted.
4. **Types as values.** `[int, text]` is refused because `list` takes only a small Type in the kernel. `vector(int, 2 + 1) == vector(int, 3)` and `type of append(…)` compare and show the type as written (`==` of types is `text(a) == text(b)`). They need a step that computes a closed type fully, which the kernel does not offer outside its own equality.
5. **Plain arithmetic is said to fail.** Three different causes:
   - `n + 1` as a `nat` is checked when it runs, and a build does not prove that it fits.
   - `double(x) ! Pure := x * 2` is checked for `i64` too, where the written 2 is converted by a word that can fail.
   - `sin` really can fail: `sin(1.0 / 0.0)` stops the program with a wasm trap, and `try` does not catch it.
6. **Library words show their insides as effects.** Needs a declared effect that callers see in place of the body's, plus a claim on each word.
7. **A recursion that ends is called endless.** The prover has nothing for `@decreasing` or for halving under a guard; it only follows a value's own parts.

## ASK

- **Two checks pull apart on function parameters.** test_effects says `effects of apply` is Pure for `apply(g, x) := g(x)`, as the caller who gives g takes its effects. The check I turned green refuses the claim `! Pure` on the same function. Both hold now, so a function can be shown as Pure and still not claim it. If the claim should mean "adds no effects of its own", take commit "an effect claim is refused where a function value nothing knows is used" out; the other four do not depend on it.
- **`3m`**: test_unit_wanted expects `3 m`, but wap writes `3m`, so the line stays red. It should read `"3m"`.
- **`! Pure`**: the text the test wants ends in "write them on its type", but `g: ((int) -> int ! Pure)` is refused today. The advice cannot be followed until function types carry effects.
- **`type of (1 == 1)`**: `bool` is an honest answer too. Either wiki/universe.md changes, or about 3 lines of core.
- **An untyped function nothing calls**: test_effects wants `effects of double` to be Pure, while another line of the same file wants the question refused, naming the types x may have. Both cannot hold.
- **The recursion checks** ask for Pure from a build, but wiki/effect.md says a build proves no ending. They should ask `verified(…)`.

## NOT DONE

- The census did not run, and this machine cannot count instructions, so the cost of the fixes is unmeasured. The compiler does still compile itself (test_self).
- `version`, `as int or text`, a named function inside a function, and the i32 group: left out as told.
