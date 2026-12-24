# Sentences: definitions with several parameters, and four small forms

## FIXED

**1. A definition written as a sentence takes several parameters**: branch `fix-sentences`

```wap
to assign a photo to a contact: contact.image = photo
assign "me.png" to ann
to join number a to number b as number: a+b
join 1 to 2                     // 3, and join(1, 2) too
to get value of coin in cents: …
get value of Dime in cents      // 10
to scaled number a, number b as number: a * b
```

- A head is parted at commas and at the wiki's prepositions (`to of from with in into at by for on`). In each part the
  last word names the parameter, as it did for one parameter.
- A word that stands alone in its part and that the body never reads belongs to the function's name. So
  `to get value of coin in cents` defines `get-value-cents(coin)`.
- The prepositions stand in the calls. The definition leaves one rewrite rule for its own calls, so they also work in
  another file that uses the module, and with overloads.
- It replaces the reader for one parameter; heads with one parameter go the same way now.
- Lines: 30 net, comments included, all in `wap/extensions/phrases.wap` (where the one-parameter reader was). None in
  core, kernel or sugar.
- 11 checks green: 8 of matching, 2 of signature, 1 of argument. One new check in `test_functions_page.wap`.

**2. Small forms**: branch `fix-word-forms`, one commit each

| form | lines | checks |
|---|---|---|
| `val v = 8`, `final k = 3` | 1 net in sugar | 2 green, 1 new |
| `3 is an int`, `3 is a number` | 2 in sugar | 2 green (`is a asks the type only` of equality too), 1 new |
| `p.class` | 1, a function beside `type(x)` in the types module | 1 green |
| `add 3 to xs` | dropped | its check and its line removed |

All of these stayed within one or two lines, so nothing else was dropped. The article counts only before a type: with a
variable `a`, `x is a` still compares with it.

## BIGGER

Nothing.

## ASK

- `test_return_wanted.wap`, `to calculate number a, number b as real:` stays red, with the check after it, for two reasons
  that are not the head's. `real` is a type only after `use reals`. And the check calls `calculate 1, 2.0` without
  brackets inside another call's arguments, where the comma reads as the outer call's.
  With `as float`, `calculate(1, 2.0)` and `calculate 1 2.0` both give 5. Proposal: change the check and the page so.
- `argument.md` and the new form disagree. The page says `move 1 from 10 to 3` is refused with "from labels an argument
  of move with a colon". After `to move piece from a to b := …` it is now a call and gives 8. The labelled call
  `move 1 from: 10 to: 3` is not built and stays red. The new text is below.
- `to join a to b: a+b` (matching.md) is refused without types: every program has a `join` of its own. With `number a`
  it works.

## WIKI LINES (old → new)

matching.md, "The rule", after the `plus` example:
- new: `The prepositions stand in the calls too: plus 1.5 to 2, assign "me.png" to c. Commas part a head as well: to scaled number a, number b: a * b.`
- new: `A word alone in its part that the body never reads belongs to the function's name: to get value of coin in cents is called get value of Dime in cents.`
- old: `Standing alone it is a name: to join a to b: a+b.`
- new: `Standing alone it is a name: to blend a to b: a+b.`

argument.md:
- old: `Without its colon the word keeps its own meaning, 1 to 5 a range, for x in xs a loop; move 1 from 10 to 3 says "from labels an argument of move with a colon".`
- new: `Without its colon the word keeps its own meaning, 1 to 5 a range, for x in xs a loop. A function defined as a sentence is called as one: after to move piece from a to b := …, move 1 from 10 to 3 is 8.`

return.md:
- old: ``<!-- planned: the phrase form (card phrase-typed-params) and `a as int` parameters (card param-as-type); the other forms work. -->``
- new: ``<!-- planned: `a as int` parameters (card param-as-type); the other forms work. -->``
- old: `to calculate number a, number b as real:`
- new: `to calculate number a, number b as float:`

keyword.md:
- old: `| val | | a variable (Kotlin) | val v = 8; v → 8 |`
- new: `| val | | never reassigned, as const (Kotlin) | val v = 8; v → 8 |`
- old: `| add … to | | append | xs = [1, 2]; add 3 to xs; xs → [1 2 3] |`
- new: the row goes; `xs.add(3)` says it.

`final`, `p.class` and `is a` / `is an` need no change: keyword.md, final.md, reflection.md and equality.md say it already.

## NOT DONE

- `to foo of int: it + it; foo 3` (matching.md, "A lone type word is also `it`") is still refused, as before: no `it` is
  made for a parameter without a name. It has no check.

## TESTED

- `fix-sentences`: hello and 15 areas (matching, return, signature, argument, functions, polymorphism, rules, modules,
  class, format and their `_wanted` files): no line red that main does not have red. After the last rebase: hello,
  matching_wanted, signature_wanted and functions_page, all green. `hello/phrases.wap` and `laws/kitchensink.wap` of the
  samples print the same as before.
- `fix-word-forms`: hello and 55 areas, all theory areas among them: no new red. After the last rebase hello and five areas
  again: no new red.
- Not run: test_self, the census and the full suite.
- The two branches meet only in `test/reds.txt`, where both take out lines next to each other: the second one merged gets a
  conflict there, and the answer is to take out both sets.
