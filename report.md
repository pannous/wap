# Faults fixed, part rest-2

Built on origin/main a250910. "Core lines" counts wap/core, wap/kernel and wap/sugar, net. Five branches, each commit one fix;
their lines have left test/reds.txt.

## FIXED

| fault | branch | core lines | checks green |
|---|---|---|---|
| `-2^2` was 4, is -4 (also `-2 ^ 2`, `-2²`, `-2.0^2`) | fix-numbers | 3 | 1 |
| `3½` was 1.5, is 3.5 (`2¾`, `-1¼` too) | fix-numbers | 2 | 1 |
| `yes & no` was 0, is no; `\|` too | fix-numbers | 0 | 1 |
| i32 adds, subtracts and multiplies as the 32-bit word, wrapping; a numeral beside one takes its type, `x * 2`. No kernel file is touched: a new row there would void every certificate | fix-numbers | 2 | 3 |
| `x.upper!` and `xs.sort!` on a line of their own did nothing, now change x | fix-forms | 2 | 2 |
| `(1 2; 3 4)` lost its first row | fix-forms | 3 | 1 |
| arms on one line: `match x { 1: 'one' _: 'many' }` | fix-forms | 3 (sugar) | 2 |
| `on ring { … }`, an event named like a library word | fix-forms | 3 | 2 |
| a block after a call goes to the last parameter: `p { "hello" }` | fix-blocks | 2 | 5 |
| `sort(words, {it.length})` | fix-blocks | 0 | 1 |
| `xs.map { it * 10 }` | fix-blocks | 3 (sugar) | 1 |
| `steps + [square]`, a written list beside a list of functions | fix-patterns | 2 | 2 |
| `((a: nat) => a + 1)(2)`; the cause was wider: an untyped parameter beside one with a condition | fix-patterns | 0 | new line in test_lambda_page |
| `[a, [b, [c]]]` on `[1, [2, [3]]]` | fix-patterns | 3 | 1 |
| `xs find [1, x]` | fix-patterns | 3 (sugar) | 1 |
| found on the way: `[[1], [2, "a"]]` stopped at run time and `[[1, 2], [3, [1, 5]]]` was refused, by the order of the rows | fix-patterns | 0 | new line in test_lists |
| the language server: go to definition and hover | fix-language-server | 0 | 3 |

## BIGGER

- **Arms with arrows on one line**, `match 7 { 1 => 'one' _ => 'many' }`, still compile and stop at run time ("no case for _").
  The arrow takes the rest of the line, so the second arm is an argument of the first, the same shape as `1 => xs.map x => x + 1`.
  Only a refusal is clean: an arm's result followed by another arrow, naming `;`. Not tried as a diff.
- **`xs.filter { it > 1 }.map { it + 1 }`** is refused (nothing defines it): the reader glues `.map` to the braces before it, so the
  dot takes the block alone. `core/parse/operators.wap` would have to let a method follow a block's call. Not tried as a diff.
- **The language server's diagnostics** (1 check stays red): it runs `wap compile <file>`, and the native wap has no command that
  only compiles. That is a new command, so your word first.

## ASK

- `(a b; c d)`, rows that start with a word, still give only the last row, as each may be a call. Refuse them, or read them as rows?
- `(1;2;3)` gives 3. list.md says in one place that round brackets keep every item, in another that a block's value is its last.
- `x.upper!` as the last line of a block keeps its value (`f(n) := { …; n.fact! }` must stay a value), so there it changes nothing.
- The check "a binder a∈ℕ is a: nat" stays red: ℕ is defined nowhere and `a: nat` says the same. Drop it, with the "element colon"
  sentence of operator.md?
- `-3.abs` is still 3, as the wiki only speaks of powers; `-x.abs` is -(x.abs).
- `f { "x" }` now goes to a definition whose last parameter is a block, also where another one takes a text there.

## NOT DONE

- A function of a `nat` both called directly and handed to `map` in one program is refused ("the typing stage typed no function for
  this value"): `f(a: nat) := a + 1`, `g = f`, `g(2)`, `[1].map(f)`. Main has it too; it is about functions as values, not looked into.
- `[square] + steps`, the written list on the left, is still refused: the left side is typed before the right one is known.

## CHECKED

Each branch builds and says hello, and its own areas have no red that test/reds.txt does not name, except that the numbers and
theory areas ran on one tree holding all five branches together. An earlier state of that tree also ran all 362 programs of
test/; the i32 operators and the numeral rule were rewritten after it, and their areas run again. That run had four reds the
list does not name, and unchanged main has the same four on this box: two of test_dev_wanted, test_uniscript (a C library is
missing here) and test_world_alone (a web service this box cannot reach). Four listed checks are green on main without these
branches (test_for_wanted two, test_template, test_try_wanted); their lines were left alone. test_self and the census were not run.

The branches touch neighbouring lines of test/reds.txt: when they meet there, drop the lines of both sides.
