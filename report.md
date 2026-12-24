# Faults of part proof-1

Four branches from main 2faf324. "Core" counts net lines in core, kernel and sugar. Each fix is one commit with its test.

## FIXED

| Branch | What was wrong | Now | core | red lines gone |
|---|---|---|---|---|
| `fix-endless-recursion-not-pure` | `f(n: nat): int := if n == 0 then 0 else f(n + 1) + 1` never ends, and `wap verify` called it Pure | Div | 1 | 0 |
| `fix-lists-of-other-items` | a `list<Cat>` given as a `list<Animal>` made a broken module | works, both hold one list | 3 | 2 |
| same | a `list<int>` was taken as a list of a subtype without a check | refused, naming `as list<nat>` | 2 | 1 |
| same | a hypothesis of two parts joined by `and` was not used | both parts count | 0 | 1 |
| `fix-propositions-joined` | `by a, b` read its first step as a value | names both steps | 0 | 3 |
| same | `type of` a law's call kept the letter `a` | says the statement at the value given | 1 | 1 |
| same | `exists n: nat where …` was not read | read with `use logic` | 0 | 0 |
| same | `and`, `implies`, `not` between propositions of families were refused | join them, with `use logic` | 1 | 1 |
| same | `law one: Even(0)` and laws stated with `Equal(…)` were left Untested | Proved | 0 | 1 |
| `fix-types-reading-values` | a type that reads an earlier list failed in a generic function | works | 1 | 1 |
| same | `Light.recursor(…)` took the type as an argument | works | 1 | 2 |
| same | `x: i64 = 9223372036854775808` was refused only by the run | refused while compiling | 0 | 0 |
| same | an axiom with its statement on the next line lost its name | `axioms of baz` is `[baz]` | 1 | 0 |
| same | **found on the way:** `type digit = 0 to 9` tested nothing, `d: digit = 12` was accepted; and it could not be a field's type | every value tested | 3 | 0 |

A price of the first fix: a recursion over `nat` that does end, `f(n - 1)`, is now also shown as Div. Main could not tell the two apart and called both Pure.

**Data read out of a proof** (2 checks): `fix-proof-reading` of the other agent refuses it. I had the same fix in `fix-proofs-give-no-data`. **Do not merge that branch, please delete it:** this session may not delete branches (403).

**When merging:** `fix-proofs-by-laws` and `fix-propositions-joined` change the same line of `prove/laws.wap` for the same reason; keep the line of `fix-proofs-by-laws`. `fix-refused-forms` meets two of these branches in `core/analyze/scope.wap`; I did not try that merge.

## BIGGER

**Recursion over `nat` seen to end** (9 checks; `double`, `fact`, `fib`). I built most of it, and it is in no branch.
- Idea: while a recursion is compiled for the kernel, a call of itself stands for its promised value, so the falling argument's own check can be proved there.
- Counted from the diff: 3 net lines in core (`analyze/terms.wap`) and 29 in `prove/`. The core part alone would fit the limit.
- Works: `double(n - 1)` is Pure and computes in a law, `f(n + 1)` is Div.
- Does not yet: `fact` stays Fail and takes 43 s to check; `doubled` runs out of stack; `match n { zero … successor(k) … }` keeps Fail from its added last arm, and a missing case is not seen.

**`or` between two statements of families**, `Equal(nat, 1, 2) or Equal(nat, 2, 2)`: "nothing defines held·1". `or` keeps its left side under a name, and the statement then names something no law knows. `Or(…, …)` written as a call is Proved. Not counted, I built nothing for it.

**Adding to a list of a subtype** (4 checks), `xs.add(k)`: the letter T is bound to int again by the item. The compiler has to know that `add` changes the list before it picks T, and it learns that only after typing. More than 3 lines; no diff.

**`True.intro`** (2 checks): the kernel has the case and gives programs no name for it. It needs a change of the kernel's list of names. Every kernel change also makes the shipped proof certificates out of date. Untried.

## ASK

- `type of f` prints `function` for a definition and `(int) -> int` for a value, the checks want `nat -> nat`. Which spelling is right? Not changed.
- A function that reads data out of a proof: one check wants the rule's name `elimination`, another `value type`, for the same program. One of the two checks has to change.
- `print count(xs)` in the check "a list<int> given where a list of a subtype is wanted, with no as": the library has its own `count(x: T)`, which takes the call and rightly prints 2. The check needs another name.

## NOT DONE

- A function that tells equal values of a quotient apart is still accepted. It needs a proof that the function respects the quotient; a plain build has no provers, and the provers cannot show it for ordinary functions such as `sign`.
- `And`, `Or`, `exists` without `use logic`: belongs to the session about library words without `use`. `not Equal(…)` and `And(1 == 1, 2 == 2)` as laws are still Untested.
- `if exists … { }` without brackets: the condition takes the braces.
- A law without a written proof called as a function; an axiom over any proposition used in a proof; the letter `n` of `vector(int, n)` as a value; a case's value keeping its test inside a law; an optional subtype sharing a letter with a plain value; a loop reading a list by position; a sum of nats said to fail. I read the code for these and built nothing; the last two I did not try at all.
- A new type's own text joined with `+`, `"" + (5 as Color)`: `+` takes the Color as an int. The clean way is one `+` for text and any type, which would also accept every class beside a text.
- `x: i64 = 2 ^ 70`, computed and not written out, is refused only by the run.

## Checked

The four branches, together with the one not to merge, in one tree on main 2faf324: hello and the 68 test programs of the touched areas, all theory tests among them, no new red line. Each branch also compiles alone and runs a small program. The other 342 programs of `test/` ran on that tree too. Five lines are red there that `test/reds.txt` lacks, none from these fixes: `T? beats T` in `test_calls` (red on a branch that touches only effects, so probably main's own), two in `test_dev_wanted` (red on the older main too), `test_uniscript` and `test_world_alone` (this machine lacks a C library and network access). Not run: the census and the scripts and programs of `test/wap/` outside the touched areas.

