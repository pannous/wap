# Notation by example

These are independent design sketches. Each file has an expected result on its last expression, except the deliberate refusal. Treat the results as targets. No compiler pass is assumed. The wiki topics identify the intended source rules. “Choice” identifies an interpretation to settle before adopting the example.

| Program | Expected outcome | What it buys and what it needs |
| --- | --- | --- |
| [tides.wap](tides.wap) | `[no, yes, yes]` | Compose two pure predicates or transformations with a pipe. Compare with two maps and a comprehension. See pipe and lambda. |
| [gallery.wap](gallery.wap) | `192` | One dispatch rule for a function, its method spelling and a value pipe. See function and pipe. |
| [compass.wap](compass.wap) | `[25, -25]` | Prepositions make two same-typed arguments legible. Choice under argument — permit all arguments to have labels, even the first. |
| [clock.wap](clock.wap) | `[18, 26]` | Choice between function and it — reserve an entire argument `_` as a hole. Capture fixed arguments once when forming the function. |
| [rhythm.wap](rhythm.wap) | `[3, 5, 6, 9, 10, 12, 15]` | Local vocabulary for a predicate. Use the same definition in operator and call position. See operator. |
| [taxi.wap](taxi.wap) | `10` | Define a norm via a local delimiter pair and itemwise subtraction. Choice under operator — accept declared circumfix pairs. |
| [gates.wap](gates.wap) | `[0, 1, 1]` | A closed gate consumes no ticket. Implement control flow as a function taking a block. See block and charged. |
| [sundial.wap](sundial.wap) | `[120, 165, 165]` | Show the difference between binding a snapshot, reading a getter and calling a closure. See charged. |
| [echoes.wap](echoes.wap) | `[[[11, 12], [14]], [[21, 22], [24]]]` | Give the outer argument a name only where the inner block needs it. See it. |
| [railway.wap](railway.wap) | `"007: Hamburg -> Berlin -> Prague"` | Retain leading zeroes and arrow punctuation without quoting by using word and phrase parameters. See dsl. |
| [placard.wap](placard.wap) | `"<b>7</b> works"` | Interpolate one value in a raw fragment, preserving markup. See dsl. A real HTML writer must handle escaping. |
| [catalog.wap](catalog.wap) | `["title", "year"]` | Choice under dsl and significant-whitespace — a declared data reader takes the following map as syntax. The local value 2026 stays out. |
| [restoration.wap](restoration.wap) | `yes` | Normalize a tree of score symbols with bottom-up rules. The example uses its own algebra of scores. See pattern-matching. |
| [stencil.wap](stencil.wap) | `yes` | A template can duplicate inert syntax, including unknown words, without executing anything. See pattern-matching. |
| [shadow.wap](shadow.wap) | `[41, 41, 40, 1]` | A rule introduces a fresh local and evaluates the draw once. The spelling collides with a caller parameter deliberately. See Footguns and cli. |
| [perspective.wap](perspective.wap) | Refuse, offer readings yielding 25 and 361 | A diagnostic should offer both parenthesizations. See operator, “Operators in no order”. |

## Which spelling wins?

Choose by the information the reader needs.

- In the gallery, prefer `price(perimeter(painting))` for two short mathematical functions. The pipe reads better as the workflow grows. Turning every function into a method adds punctuation without improving the formula.
- In the tide table, prefer `readings.map(clearance)` when the test has a reusable name. For a single local use, the comprehension exposes the threshold calculation in one place. Two consecutive maps may allocate a second list and change effect order. Their agreement here relies on purity and totality.
- In the compass example, `turn from: 350 to: 15` carries a direction that `turn(350, 15)` leaves implicit. Named arguments can change position while keeping the result. Their expressions still run in written order.
- In the clock example, an explicit `finish => elapsed(departure, finish)` also works once the departure has been bound. One hole is legible. With two or more, name the arguments if their roles matter.

A useful test for every spelling is to format it twice, then run the original and the formatted program against the same expected result. The refusal must remain a refusal until the author chooses a grouping.
