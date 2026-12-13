# Open decisions

## `return` before an if/else: which way does `else` bind?
`pick(a: int?, b: bool) as int := { x = a ?? return if b then 1 else 2; x + 10 }` with `pick(ø, no)` gives ø (a type error at run time); expected 2.
The reader takes `else 2` outside the `return` (`(a ?? return if b then 1) else 2`). The wiki says nothing on it.
- (a) recommended: `return` takes the whole expression to its right, the if/else included (wiki line + test; reader fix of a few lines, core).
- (b) refuse the form with a fix-it naming both readings (core, a few lines).
Found by int-split (termed lane, now written as a plain `if`); nobody fixes it until decided.
