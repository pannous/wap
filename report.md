# Dropped forms: tests and wiki lines

Branch `wip-dropped-forms`, two commits, only `test/` changed. 81 lines left `test/reds.txt`; 80 are checks or statements the sorted files list, one (`class Pair5 …`) only served the `∀` checks. No check that is green was removed. Three checks that say something must be refused stay, because wap accepts it (next section).

**Runs (Linux).** On `main` d72d39b, where the branch stands now: hello is green, and the 18 changed test files show no red that `test/reds.txt` lacks. Before that rebase I ran the whole areas around them, 33 files, with the same result. Not run: the full suite, and anything on a Mac.

## FAULTS: wap accepts what must be refused

**1. A build reads data out of a proof and prints a wrong value.** Old check, left in place: `wap/test_kernel_pitfalls_wanted.wap: a two-case type in any sort gives no data`.

```wap
enum Two: Prop { one, two }
pick(t: Two): bool := match t { one => yes; two => no }
print pick(Two.one)      // yes
print pick(Two.two)      // yes, wrong: the arm says no
```

The build says nothing. The theory's door is silent too while `pick` is only defined; it refuses it (`refused by argument type: … Two.recursor takes a Two -> Prop`) once something calls it. The same cause as the groups "a value read out of a proof is accepted" (reds-proof-2) and "`wap verify` is silent about a function that reads data out of a proof" (reds-proof-1).

**2. A law about a function that prints or reads the clock is Proved.** Old check, left in place: `wap/test_theory_effects.wap: a law of a function into a computation type named by a definition is never proved`.

```wap
say(n: nat): nat := { print n; n }
law l: say(0) == say(0) := refl       // l: Proved, rests on say
```

```wap
use time
law same: now() == now() := refl      // same: Proved, with nothing it rests on
```

`now` has the effect IO, and nothing promises two reads of a clock are equal. Functions with the effect State are refused rightly (`random`, a counter in a global: "a statement is computed without acting"). So the refusal looks for State and misses IO.

**3. A law about a function that may never end is Proved.** Old check, left in place: `wap/test_theory_effects.wap: a law of a computation is never proved`.

```wap
away(n: nat): nat := if n == 0 then 1 else away(n + 1)
law same: away(0) == away(0)          // same: Proved; with := refl it adds "rests on away(int)"
```

wiki/effect.md says of such a function "it proves nothing". I found no false statement proved this way: `away(1) == 5 := refl` is refused and `away(0) == 5` is FAILED.

## DONE

| form | checks | what else went |
|---|---|---|
| meta keys, `use comments` | 12 | test_meta_wanted.wap, whole |
| the comment of quoted data | 2 | |
| prepositions as labels in a head | 8 | |
| extra arguments into a last list | 2 | R's `c(1, 2, 3)` stays |
| a value turned into a class | 3 | `use units` in that file |
| `image like photo` | 4 | test_like_wanted.wap, whole |
| `use strict`, `warning(…)`, `--warnings=severe`, `--no-hints` | 4 | test_strict_wanted.wap, whole |
| the value of `while` | 1 | |
| `x /= 2` on a declared int | 2 | |
| `add 3 to xs` | 2 | |
| `∀` over a type without a name | 8 | |
| glyphs for kinds of functions | 5 | |
| the old compiler's inside | 28 | test_theory_quotients_wanted.wap and quotients_made.wap, whole |

Refusals now said in plain wap, each run and green:

| the check | plain wap | wap |
|---|---|---|
| half is not two thirds | `law wrong: same_value(fraction(1, 2), fraction(2, 3)) := refl` | refused by value type |
| a bottom of zero | `broken: fraction = fraction(1, 0)` | refused by condition |
| two letters are no char | `letters: char = "ab"` | refused by condition, when it runs |
| not injective | `law zero_injective(x: nat, y: nat, same: zero(x) == zero(y)): x == y := refl` | refused by value type |
| a choice nothing decides | `axiom riddle: Prop`, then `if riddle then yes else no` | refused, without a rule's name |
| a type that needs itself in a proof | `enum Loop { stop, wrap(same: Equal(Loop, Loop.stop, Loop.stop)) }` | refused, without a rule's name |

The last two new lines only say "refused", since wap's words there are poor (see ASK).

Two refusals went without a new line:
- **a class with fields that extends a number**: in plain wap, `type Meters < int` with `law rebuilt(m: Meters): m == Meters(0)`, is Untested, so not proved. The green check "a law equating any two values of a subtype is not proved" already says it.
- **a proposition two declarations decide**: plain wap has no declaration that an `if` would ask, so there is nothing to be in conflict.

## ASK

**Left in place, as your list does not name their spelling.** Twelve red checks stand in the same groups. I would drop the first ten:
- test_theory_overloads.wap, five: `count(list.empty(nat))`, `count(nat, list.empty(nat))`, `int.of_nat(2) + int.of_nat(3)`, `convert(int.of_nat(1))`, `g(nat, 0)` for a letter
- test_theory_elaborate.wap, two: `Point.Point(nat.zero, nat.zero)`, and the letter of its own `Equal`
- test_theory_effects.wap, three: `Unit.unit`, and `t := nat ! IO` as a value (two)
- test_theory_logic.wap, two: `type of And.intro` and `type of and_swap`. These I would keep: both are names a program may write.

**The check "a choice by a bool computes"** (test_theory_elaborate.wap, a TEST group) still starts with the program's own `Decidable`; its corrected line in reds-proof-2 does without.

**wiki/universe.md** (20, 68, 74) teaches `Sort(u)` and `identity[1](int, 3)`. I took your drop to mean the proof checks only and propose no change there.

**`--strict`**: warning.md, strict.md, typing.md, cli.md and uniscript.md say it makes warnings errors. In the source only `wap verify --strict` reads it. You did not drop it, so its lines stay below.

**reference.md 34**, `a[id=1]{…}` is `a{@id:1 …}`, rests on meta keys. Should it go with them?

**A law over a few values, proved by running it** (wiki/decidability.md 13 to 16). With the `∀` checks the only test of it left. In plain wap `law one_neutral(z: Z5): z * 1 == z := refl` is refused (`refl` does not run through the five values); without `:= refl` it is Proved. Either wap should run it, or the page should say to leave the proof out.

**A dropped form accepted without a word:**
- `p = @source("gps") point{x:1 y:2}`: the point is made and the tag is lost. This should be refused.

**A dropped form refused with confusing words:**

| form | wap says |
|---|---|
| `v = while …` | "this value's type is not settled yet where a function without a written result type takes it: write its type, `xs: list<int> = []`" |
| `add 3 to xs` | "no Range takes (int, list<int>)"; it should name `xs.add(3)` |
| `∀ nat: …`, `p.@source`, `enum Sized: nat -> Type {…}` | "wap does not lower this form" |
| `point{x:1 y:2 @source:"gps"}` | "nothing defines source" |
| `image like photo` | "nothing defines like …; did you mean alike?" |
| `use strict` | "no module strict: neither strict.wap nor strict.warp beside the program …" |
| `measured(d: Length)` under `use units` | "nothing defines Length …; did you mean length?" |
| `nat ↣ nat` | "this gives function, the function says it gives where(int, (Call => it (Call >= it 0))) ↣ …" |
| `Equal[1](…)` | "nothing defines (Item Equal 1)" |
| `enum Two: Sort(u) {…}` | "refused by level count: Two takes 1 level and is given 0", four times, no line |
| `class Meters < int {…}` | "nothing defines Meters …; did you mean meters?" |
| `if riddle then …`, riddle a proposition | "nothing defines And, neither as a function nor as a field of Prop" |
| a case asking for `Equal(Loop, Loop.stop, Loop.stop)` | "stop has no constructor in the kernel", no line |

Clear today: a label in a head, `base_x({x: 3})`, `total 1 2 3`, `x /= 2`. The refusal of `fraction(1, 0)` is clear too, but the door prints a stray "this list has no item at this place" before it.

## WIKI LINES

Line numbers are of wap.wiki at 870e5dd. Nothing is pushed.

**argument.md**
- 37 to 48, "Gathering" with its example: remove. (`use R` in standard-library.md 777 still promises gathering for `c`.)
- 61 to 72, from "A parameter written after a preposition" to "with a colon".": remove.

**broadcasting.md 59**, "See also [[argument#Gathering]], its mirror: …": remove.

**function.md**
- 150, old: ``- a preposition kewyord labelling an argument takes a colon `move 1 from: 2 to: 3`.`` New: ``- A parameter may be named by a preposition: `move(piece, from, to)` is called `move(1, from: 2, to: 3)`.``
- 162 and 163, "A call with more arguments than parameters …": remove.

**class.md 58 and 59**, "for a class extending none, also an instance or map …" and "what a conversion to the class makes …": remove. In 57 the `;` at the end becomes `.`. New line after it: ``Anything else is written out: `f(A{x: 3})`, `{x: 3} as A`.``

**meta.md**
- 26 to 41 and 45 to 46, "Meta keys on objects": remove. 43 ("In data, `@` inside a word is just text …") stays.
- 48 to 61, "Comments as meta": remove.

**keyword.md**
- 254, the row `meta`: remove.
- 213, the row `add … to`: remove.
- 110, remove "an error under `use strict`; ", so that it reads "(levels: [[warning]])".

**data.md**
- 51, old: "Quoted code remembers where it was written and the comment above it, or the one ending its line:" New: "Quoted code remembers where it was written:"
- 57 to 61, `settings = data {` to `settings#1.comment // how many`: remove; the closing fence in 62 stays.
- 64 to 70, the second example: remove.

**like.md**: remove the page. **welcoming.md**
- 29, old: "a photo, or a value of a type declared `like photo`" New: "a photo, or a value of a class extending it"
- 31, end: remove ", an error under `use strict`".
- 32, old: "compile error that teaches the keyword: "image is not a photo; fix: declare `image like photo` to use it as one"" New: "compile error naming the definitions there are: "no area takes (image)""
- 98, remove "`--no-hints`, "; 99 and 100, remove "`--warnings=<level>` and" and "(`use strict` is a numbers and JSON mode, core/passes/modes.data)".

**strict.md**
- 3 and 4, new: "Strict mode turns warnings into errors: run the program with `wap --strict`."
- 6 to 9, the example with `use strict`: remove.

**warning.md**
- 24 to 31, "Showing fewer" with its two options: remove. 33, the playground's select: stays, without "the same choice as its".
- 37, old: "`use strict` in the program, or `wap --strict`, makes warnings from normal up errors:" New: "`wap --strict` makes warnings from normal up errors."
- 39 to 42, the example: remove.

**async.md 33**, **string.md 117**: remove "an error under `use strict`" (string.md: the whole bracket).

**uniscript.md 119**, old: "Warnings can be made errors: `use strict` in wap source, `wap --strict` on the command line," New: "Warnings can be made errors: `wap --strict` on the command line,"

**cli.md**
- 92, old: "`--no-hints`, `--warnings=<level>` and `--strict[=<level>]` choose which warnings show and which fail: [[warning]]." New: "`--strict[=<level>]` chooses which warnings fail: [[warning]]."
- 98: remove "`--no-hints`, ".

**Normalization.md 98 to 100**, "Hint Modes": remove.

**switch.md 89**, "A while loop's value is its last body value …": remove.

**number.md 159 and 160**, old: "`x /= y` is exactly `x = x / y`, and an `x: int` keeps a whole number (`x: int = 7; x /= 2` gives 3). A fraction reaching a declared int result is an error: declare number, or truncate with `as int`." New: "`x /= y` is exactly `x = x / y`. A fraction reaching a declared int is an error (`x: int = 7; x /= 2`): declare number, truncate with `as int`, or divide whole with `x ÷= 2`, which gives 3."

**alias.md 108 to 112**, the comment "check It works, even on these keywords" and `alias trust => :unproven`, `alias believe => :unproven`: remove. Without the colon the alias works (tried in reds-proof-2).

**function-kinds.md**: remove the page. **subtype.md 11 to 13**: end the paragraph after "fits in 32 bits." **equality.md 35**, "Equivalence ≃ and": leaves with the page, and 36 ("Isomorphism ≅") beside it.

**proposition.md 82 and 83**, old: "Without a name the item is `it`, as in `for 1..10: print it`; `∀` is another word for `for`: `law zero_added: ∀ nat: it + 0 == it`" New: "Without a name the item of a loop is `it`, as in `for 1..10: print it`. A law names its parameter: `law zero_added(n: nat): n + 0 == n`." Line 69, `∀` with a name, stays.

**decidability.md 15 and 16**, new: "`law one_neutral(z: Z5): z * 1 == z := refl` (`refl` proves what computes, [[proposition]] "Equality"), while `law zero_added(n: nat): n + 0 == n` is proved by reasoning and never run. One statement, both worlds." (`nat` in place of `i64`, whose law is Untested today. See ASK for the first.)

No page writes `Subset.intro`, `quotient.of[1]`, `Eff[1]`, `Decidable`, `wrapped` or `enum …: nat -> Type`, so nothing goes for them. reds-rest-1 also names a comment in samples/hello/comments.wap that speaks of the comments of data; samples are not in this checkout, so I did not look at it.

## NOT DONE

- The three checks under FAULTS and the twelve under ASK are still in `test/reds.txt`.
- The faults were found, not fixed: this task changes `test/` only.
