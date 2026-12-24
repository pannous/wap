# A proof uses only functions that are pure and end

Branch `wip-pure-proofs`, two commits on main 2faf324 (1104a33 the rule, 016af79 gcd). Not landed: it waits to be read.

## FIXED

**The cause.** A function with State gets no constant in the kernel, so no statement can name it. A function with IO or Div gets a constant that computes nothing, and `f(0) == f(0)` holds of any constant. The compiler knew the effect all along; the prover never asked.

**The rule.** `acting_in` (wap/prove/bodies.wap) goes through every function a statement or proof names, and through the type and value of everything those name. The first one with an effect other than Allocation, Fail or Noncomputable (an axiom, which the verdict names anyway) is named. The allowed effects are listed, not the refused ones, so a new effect is refused by itself.

- A law with a proof is refused: `same: refused by effect: now has IO, and a proof uses only functions that are pure and end`.
- A law without a proof goes to the run: at most Tested.
- A function the kernel took in as a definition does end, so Div is looked for in its value, not in its run-time body. Without this `2 ^ 63 == …` was no longer Proved: the proof uses the kernel's own power, the body of `^` is another one.
- A written `by` is refused the same way.
- A type's condition is no longer taken as proved when it asks a function that acts. This was a second hole: in `if say(k) > 5 then taking(say(k)) else 1` the check of the second `say(k)` was left out as proved, though the second call may give another value. It is now checked when the program runs. With a name, `x = say(k); if x > 5 then taking(x)`, it is still proved.
- A condition may still ask a function that may not end: it is met wherever the code gets to it. Three green checks in test_theory_effects.wap need this.

Lines: kernel 0, core +3 (wap/core/analyze/effects.wap; one comment in terms.wap reworded), wap/prove +20.

**Checks:** 15 new lines in test/wap/test_theory_effects.wap, all green. Hello is green. 53 areas (all theory areas, and those of laws, proofs, effects, types, subtypes and math): no line red that test/reds.txt does not have. The whole suite, the census and the instruction count were not run. The two old checks named in faults-drops (`away` with `Eff[1]`, `say` with `nat ! IO`) stay red: they are written in dropped forms.

## WAYS TRIED TO GET PAST IT

| way | result |
|---|---|
| a function given as a value, `once(say, 1)`, and a global that is another name for it | refused |
| a function value whose call is made and dropped, `n => { x = say(n); 5 }` | refused |
| a trait's operation, `heard(Dog(1))` | refused; the pure class beside it stays Proved |
| a class field holding a function | refused |
| a default value, of a parameter and of a field | refused; `Box(4).size == 4`, which never uses the default, stays Proved |
| a generic function | refused |
| functions that call each other and may not end | refused |
| a function that keeps its results in a map | refused, as before (State) |
| a law by another law, with and without a proof | refused |
| an axiom about a printing function, used by a law | refused; the axiom itself still reads Axiom |
| a premise, `h: say(n) == 1` | refused with a proof, Tested without |
| a function inside a function, a function of another file | refused |
| a foreign function | refused, `has FFI` |
| a proof argument, `nonzero: b != 0 = by auto` over `say(k)` | refused |
| a type whose condition may not end, `int where away(it)` | refused, `away has Div` |
| quoted code, `!code` | refused already on main: it gives the kernel no term |

## PROOFS NO LONGER PROVED

I ran `wap verify` on each law and proof file of lib/, wap/laws, wap/proofs, samples/laws and samples/proofs, with main a250910 and with the branch. samples/laws/kitchensink.wap gave no verdicts either time: both refuse it over lib/host/native/gpu.wap line 1688. Without the second commit one verdict changes: `lcm_zero` in lib/math.laws.wap, Proved to Tested. `lcm` calls `gcd`, and wap did not see that `gcd` ends.

Neither the rule nor the law changed for it. The second commit writes `gcd` over a divisor that is a nat, with `@decreasing(b)`, so wap sees it end. It gives the same values for the ten pairs I compared, negative and zero ones among them, and `lcm_zero` is Proved again. If you do not want that change, drop the commit: `lcm_zero` is then Tested.

## ASK

**1. Library functions that end, but wap does not see it.** The rule goes by the effect wap finds, and wap finds Div for some library functions that surely end. No proof in the tree is lost by this, but these two were Proved on main and are refused now:

```wap
law a(n: int): Equal(text, text(n), text(n)) := Equal.refl(text, text(n))                          // digits has Div
law b(xs: list<int>): Equal(list<int>, xs.sorted, xs.sorted) := Equal.refl(list<int>, xs.sorted)   // sorted has Div
```

I kept the rule as you wrote it. The way out I would take is the one used for `gcd`: give each such function a measure wap can follow. The other way is to take the library's word that it ends, as a build does; that is shorter, but then a proof rests on an ending nobody checked.

**2. The wiki's own `gcd` is still Div** (wiki/effect.md, "A recursion ends where a measure falls"; a known red, "gcd falls in the measure @decreasing names"). With `a: nat` wap does not see it end, with `a: int, b: nat` it does. I did not touch this.

## WIKI LINES

Of wap.wiki at 85dea1e. Nothing is pushed.

**proof.md**, 169 and 170, "A proof computes and ends"
- old: A proof must be a value: a function that may run forever, raise an error or act on the world proves nothing, and is refused where a proof is wanted ([[effect]]):
- new: A proof must be a value: a function that may run forever, raise an error or act on the world proves nothing, and is refused where a proof is wanted ([[effect]]). What a proof speaks of is held to the same: a law with a proof is refused if its statement, its proof or a law it uses reaches a function that acts or may not end, naming that function and its effect; without a proof such a law is at most Tested. A function that may raise can be spoken of:

and in the example below it, a new last line
- new: `law same: now() == now() := refl    // refused by effect: now has IO`

**effect.md**, 50
- old: A function that may not end (Div) still runs, by its body as written; it proves nothing.
- new: A function that may not end (Div) still runs, by its body as written; it proves nothing, and no proof speaks of it.

**type.md**, after 217, "Proved or checked"
- new: A condition that asks a function that acts, `taking(say(k))`, is checked when the program runs, even after `if say(k) > 5`: the second call may give another value. Give the value a name, `x = say(k)`, and the `if` proves it.
