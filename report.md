# Faults of part rest-3, from "an error does not say where" to "seven sample programs"

Four branches are pushed. Each was tested on the areas it touches: nothing is red that main does not have red.

## FIXED

| Group | Branch | Core lines (net) | Checks turned green |
|---|---|---|---|
| a program may silently replace `True` and `refl` | fix-refusals-with-their-fix | 0 (sugar 8) | 3 |
| two fields run together | fix-refusals-with-their-fix | 0 (sugar 3) | 1 |
| an `emit` nobody answers | fix-refusals-with-their-fix | 0 (extension 36) | 2 |
| `wap optimize` keeps a `use` nothing needs | fix-refusals-with-their-fix | 0 (compiler.wap 15) | 2 |
| `wap optimize` is no command of the native wap | fix-optimize-command | 0 (native wap 3) | 1 new |
| apply writes brackets nobody needs (half of the group) | fix-refusals-with-their-fix | 2 | 1 |
| a type given to a function that does not use it (half of the group) | fix-types-and-functions-as-arguments | 1 | 1 new |
| `random bool` | fix-types-and-functions-as-arguments | 0 | 1 |
| a list pattern for the rest of a pattern | fix-types-and-functions-as-arguments | 0 | 1 |
| samples that do not compile: proofs/helpers.wap | fix-types-and-functions-as-arguments | 0 | 1 new |
| the first example of wiki/world.md | fix-feeds-of-maps | 0 (library 6) | 1 new |
| house rules: the allowance for repeated code | fix-feeds-of-maps | 0 | 1 |

What the causes were, where part.md said something else:

- **A type as an argument.** `f(int)` lost its argument only where `f` gives an `int`: it was read as `int.f()`. That the function does not use the type played no part.
- **`random bool`.** `bool` had no list of its cases, so `bool.map(…)` failed too. It now lists `no` and `yes`, as an enum does.
- **proofs/helpers.wap.** One axiom was fine. Two axioms of the same name got an exported function that chooses between them, and that one needs code.
- **`emit`.** An unanswered emit is said in a hint. Computing with it (`1 + emit tax_rate`) is refused. Both stay silent for a program that makes a page with `html`, since the page's script may listen.
- **`True` and `refl`.** Only a definition without parameters is refused: the prover has a function `reflexivity(c, …)`, and `reflexivity` is another word for `refl`.

One more fault, found on the way and fixed in fix-types-and-functions-as-arguments: a function without parameters, given by its name to a block of an open type (`once(act: () -> T)`, `once(three)`), was called instead of passed. No net core line, one new check.

The check in test_world_wanted.wap reads the live feed, which this box may not reach. Its line stays in test/reds.txt; take it out where the network answers. For the same reason test_world_alone.wap is red here, as in main's own run.

## BIGGER

**An error does not say where in the program it happened** (3 checks). Smallest program: `raise "boom"`. The place cannot be put into the message, because `catch` gives that message to the program. Idea: the compiled module carries a table from its code to lines, and the native wap looks up the place when an error ends the run, taking the first place that is in the program and not in the library. No diff tried, so no line count.

**A block whose parameter type names the list beside it** (1 check). Any condition inside a function type fails, also one that names nothing:

```wap
all_of(xs: list<T>, f: (x: T where x > 2) -> U): list<U> := []
print(all_of([1, 2, 3], x => x * 2))
```

Accepting it is the small half. The wiki also says that inside the block `x in xs` holds, so each call of the block must be checked against the list, else something false is accepted. No diff tried, so no line count.

## ASK

1. **`3m + 2s`** (1 check): wiki/type.md says it is refused when compiling, wiki/unit.md only calls it a DimensionError, which it is when it runs. I would change type.md: every quantity has one type, its dimension is a value inside it.
2. **`a: type` and `type kind = Type`** (2 checks): both ask for a second name of `Type`. I would drop them.
3. **test/wap/test_operators_wanted.wap, "format brackets … once"**: it expects the head `square(x: int): int`, but format writes `square(x: int) as int`, so it stays red whatever the brackets do.
4. **The samples check** can never be green: errors/errors.wap is broken on purpose. The test should leave out the folder `errors`.

## NOT DONE

- **format's double brackets**: `print(square of 3 + "a")` still becomes `print(((square of 3) + "a"))`. One try at the place that writes the reading changed nothing, and I did not find the cause.
- **House rules**: `in-tree` needs a line for each of 107 files in notes/agents/wap-owner.md, and `one-owner` is for the supervisor to assign. `long-file`, `copied-growth`, `one-fit` and `same-shape` are real tidying.
- **Other samples**: python/numpy_matrix.wap (`a.dot(a)` of a Python object is read as wap's own `dot`), modules/javascript.wap (there is no module `js`), the two that want Rust crates, and modules/packages.wap (a package folder is missing).
- **Skipped as told**: a variable that changes its type in a loop, `upper` leaves letters that grow, `names.upper` is refused.
