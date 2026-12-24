# Faults of part rest-1

19 FAULT groups, 34 checks: 12 groups are fixed, 3 in part (`fs#1(0)`, `is`, maps with number keys) and 4 not, on four branches. 23 red lines leave `test/reds.txt`: 22 of this part and one more. "Lines" are net lines in wap/core and wap/sugar, comments counted.

## FIXED

### Branch `fix-spaced-calls` (5 fixes, 6 red lines gone)

| fault | lines | checks turned green |
|---|---|---|
| A comparison after a spaced call was swallowed as a number: `fact 5 == 120` gave 1. A call without brackets no longer takes a yes or no as a number, so the other reading wins. | 2 | `a hex value equals its number` |
| The same inside a condition: `if double 3 == 6 {…}` took the wrong branch, `if count xs > 1 {…}` was refused. | 2 | new check in `test_calls_spaced.wap` |
| A method call without parentheses took no argument: `grown.add 4`, `xs.map { it * 10 }`. | 2 | the 2 of the group, and `it belongs to the innermost block` |
| A minus before a spaced call: `-sin 0.0`. | 2 | `a minus before a call negates it` |
| An item that is a function could not be called at once: `fs#1(0)`. The block check of this group is still red, see NOT DONE. | 2 (sugar) | `a function made in a loop keeps that iteration's value` |

What changes for programs: `double true` is now refused, `double(true)` still gives 2.

### Branch `wip-fix-conversions` (3 fixes, 6 red lines gone)

Pushed as `fix-conversions`; 19 seconds later the same commit stood as `wip-fix-conversions`, and the first name was deleted. I left that as it is. Its base is main at 0e339dd; a rebase onto 2faf324 has no conflict.

| fault | lines | checks turned green |
|---|---|---|
| `as!` was read as "as not". It is an operator now; each type's rule is a plain function, `forced_byte`, `forced_i32`, `forced_i64`. A type without one refuses `as!`. | 2 (sugar), 7 in types/ | all 4 |
| `is` between types: `int is number` and `B is A` said no. `type(0) is number` is now refused instead of a silent no, see BIGGER. | 3 | new check in `test_types.wap` |
| `! Pure` on a function without types is checked at the types it is called with. | 0 | both |

### Branch `fix-collections` (4 fixes, 5 red lines gone)

| fault | lines | checks turned green |
|---|---|---|
| Quoted data was counted and indexed as its letters. | 0, 4 in nodes.wap | both |
| A map with number keys can be written, `{1: 2, 3: 4}`. The two red lines stay, see ASK. | 1, 6 in types/ | new check in `test_maps_page.wap` |
| A character of a text is replaced in place, `t#2 = 'β'`. | 2, 6 in types/ | both |
| `count graphemes of:` a text. | 0 | 1 |

### Branch `fix-classes` (4 fixes, 6 red lines gone)

| fault | lines | checks turned green |
|---|---|---|
| `constructor`, `__init__`, `initialize` and `__construct` were never run; they are `init` now. The wiki's note naming `init` is not printed. | 3 (sugar) | both |
| A field given a value with `:`, `name: "?"`, for texts and numbers. | 3 (sugar) | both |
| `canvas.width = 100` makes a new canvas. | 0, 4 in lib/draw.wap | 1 |
| `try X except Y` given straight to a function. | 2 (sugar) | 1 |

### Tests

- The three other branches stand on main at 2faf324. Each branch built, said hello and passed its areas on 0e339dd, before its last rebase. The rebased branches were not built one by one, but all four merged on 2faf324 were: hello and 66 test files, 1660 ✓.
- All four together on main at 0e339dd, the whole suite with the theory areas: 5517 ✓, 443 ✗. No new red comes from these branches. The reds that `test/reds.txt` does not know:
  - red on main too, tried: the `T? beats T` line of `test_calls.wap`;
  - this machine has no network, sound library, static wasmtime or Mac libm: `test_world_alone`, `test_uniscript`, 2 lines of `test_native.sh`;
  - `test_universe_refusals_wanted.wap`, 2 lines: wap refuses both programs, on main in the same words, but not in the words the test looks for;
  - `test_samples.sh`, 2 lines: the 318 samples compile as with main's compiler of this morning, where the two were compared (about 246), and `proofs/helpers.wap` compiles now; the kept texts were not compared with main;
  - not tried on main: `test_branch_review.sh` (its checks pass, but it prints no check line) and 2 lines of `test_dev_wanted.wap`, which your sorted file already lists as new reds on Linux.
- Merging the branches one after the other gives a conflict in `test/reds.txt` only: each removes lines next to another's. Drop the lines of both.

## BIGGER

No line counts here: none of these has a complete diff that works.

1. **An index and a position are mixed up** (3 checks, a wrong value without a word). `tens = [10 20 30]; tens[tens.index_of(20)]` gives 30. The finding words would give a `position`, and brackets would convert it. What stands in the way: `index_of` and `find` give 0 for "not there", and 0 is no position, so every caller that compares with 0 must change too.
2. **`3 is i32` says no.** Asking the word's own maker is 2 lines and turns the check green, but then `(1 + 2) as i32` no longer compiles: `as` keeps a value that already is of the type, and an int is not stored as an i32. Tried and taken back. It needs i32 to be `word(32)`, as the TODO in types/words.wap says.
3. **`type(0) is number`.** The compiler does not carry the type a call of `type(x)` gives. Refused for now.
4. **`made(1) == made(1)` says no.** Refusing it is 1 line, but `made(1) == made(2)` is a green check in `test_equality_page.wap` that expects no, and it would be refused too. Tried and taken back. An idea: two function values of the same code with equal captured values are equal.
5. **A list of any values cannot be sorted.** An overload `sorted(xs: list<any>)` makes it work in 2 lines, but it also takes a list of a class without an order, which then loses its refusal "Ship is not Comparable" (`test_functions.wap`). Tried and taken back. The bound `T is Comparable` has to hold for an any whose value has an order.
6. **`double 2 < 5 and yes`** is refused, as `count xs > 1 and yes` already was; by function.md both should read as `(…) and yes`. Only the last operator's other reading is tried.
7. **A one-line `def` with `;`** (2 checks). `def f(): print "a"; print "b"` prints b when the program starts, without a word: only the first statement is the body. A sugar rule for the row was tried and never matched, because the reader takes `=` before `:`.

## ASK

- `{1:2 3:4}` without commas (2 red lines) also reads as clock times. With a comma it works now. Should the test line get its comma?

## NOT DONE

- `code a+1` as a block that runs (1 check, the second half of the group on calling an item).
