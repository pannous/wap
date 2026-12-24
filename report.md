# Quotients in proofs, and the helpers of √2

**No false statement was proved in any attempt.** Two ways to tell equal values of a quotient apart were open on main, and both are closed.

## Decide first

1. **The wiki's `sign` example is now refused.** Its proof (a·d = c·b gives a·b and c·d one sign) is beyond wap's provers. Two lines of `test_quotient_wanted.wap` that are green on main go red: `sign(q: rational): int := …` and `a lifted function gives one answer for joined values`. I left them out of `test/reds.txt`, so the run names them.
2. **A build refuses every lift until `wap verify` has certified the program.** The wiki says a build searches no proof, and no run can check this one. So `wap app.wap` with a lift asks for `wap verify app.wap` once, and again after each change. The playground has no certificate, so it refuses every lift. The other way is to put the provers into the compiler, which was taken apart from them on purpose.
3. **Do not merge the samples branch before `wip-quotient-used-laws`.** With main's wap the √2 proof is refused there.

## Branches

| branch | what | based on |
|---|---|---|
| `wip-quotient-respect` | 1: lift wants its proof; `carrier` hidden | main |
| `wip-quotient-laws` | 2: quotients in laws | `wip-quotient-respect`, which it needs |
| `wip-quotient-used-laws` | a `by` finds a used module's law with a hypothesis | main |
| `wip-helpers-proved` (pannous/samples) | 3: helpers proved | samples main |

Tests: the three wap branches together, on main 2faf324, ran hello and 20 more test files: 530 green, and the only new reds are the two `sign` lines above. The branches were not run one by one on that main. On an older main, `wip-quotient-respect` ran 37 files and `wip-quotient-laws` 38 (every quotient and theory area), with the same two reds. In the combined run the system killed one test process; every test's output still reached its end. The √2 proof was verified with this combined wap. Census, instruction counts and the full suite were not run.

## FIXED

**1. `lift` without a proof** (`wip-quotient-respect`)
- `top(q: rational): int := q.lift(f => f.top)` is refused by `wap verify` and by a build, called or not.
- `wap verify` finds the proof itself (`p.lift(n => 5 * (n % 2) + 1)` over parity), or takes it from a law with a proof stated before the lift.
- Cause: the proof was asked while typing, which proves nothing; the refusal was dropped and the call became an assumed function.
- Core: 2 more code lines.
- A law marked `unproven` also counts as the proof, as everywhere in wap; the program's verdicts name it.

**A second way past it, not in the brief:** `carrier(half).top` gave the same two answers without any lift, as programs saw the library's word `carrier`. It now stands in `types/carriers.wap`, which programs do not see. `prim as_is(q)` still does it, as `prim` is unchecked by design, and so does a program that writes `use types.carriers`.

**2. Quotients in laws** (`wip-quotient-laws`, 73 more code lines without comments, 6 of them in core, more than the usual 3)
- `half: rational = fraction(1, 2)` and `law halves: half == fraction(2, 4)`: Proved, resting on nothing.
- Two sets equal in another order: Proved, written with `quotient.of([…])`.
- A lift of a made value computes: `rest(7) == 1` and, for every n, `rest(n) == n % 2`.
- `law same: add_one == one_more := by auto`, or `by function_extensionality`: `Proved, rests on quotient_sound`.
- No kernel rule was added. `quotient_sound` is the only axiom, Lean's `Quot.sound`. Lean 4 accepts the exported file with the theorem.

**A choice to check: `quotient_sound` cannot be named or found by a proof; only function_extensionality uses it.** A quotient's `==` is its relation, and wap does not ask that the relation be an equivalence. With `close(a, b) := abs(a - b) <= 1`, 1 and 2 are joined and 2 and 3 are, but `1 == 3` is no. From the open axiom a law `alike(1, 3) == alike(2, 3)` would be proved, and the run says no.

**3. A `by` that names a law of a used module** (`wip-quotient-used-laws`, 0 more core lines): found when the law has no hypothesis, "nothing defines" when it has one. The helpers need it.

**4. The helpers of √2** (`wip-helpers-proved`): `√2_irrational.wap` is unchanged.
- Before: Proved, rests on Real, reduced_fraction, squaring, multiplication, two_x_is_even, even_square, definition_of_even, cancellation, even_divisor, common_factor.
- After, with the fix above: Proved, rests on Real, reduced_fraction, squaring, multiplication, definition_of_even, regrouping, common_factor.
- Now laws: two_x_is_even, even_square, even_divisor, substitution, cancellation.
- `cancellation` rests on a new axiom, `regrouping`: a·(b·c) = a·b·c. It is true, but it is an axiom that was not there before.
- Checking the file took 100 s here, most of it in the helpers' own proofs.

## False statements tried, all refused

- **lift:** `f.top`; `n => n` and `n ÷ 2` over parity; at the top level; through a named function, a function parameter, a generic function, a `try` and `l = lift`; with a law that covers only equal numbers.
- **`==` of made values:** 1/2 == 1/3 and [1, 2] against [2, 3] as sets FAILED; a fraction changed after the rational was made of it is not computed; a value taken out of a list is left Untested.
- **lift computing:** `rest(7) == 0` FAILED.
- **equal functions:** `add_one == two_more`; two joined values equal through function_extensionality; the relation that is no equivalence, above.
- **used laws:** a false law of a used module, and one without a proof, prove nothing.
- **helpers:** coprime(2, 4); common_factor without 2 ∣ b; cancellation without c ≠ 0; even(x) gives even(x + 1); 1 == 2 from coprime(0, 0). Not tried: coprime(0, 0) together with reduced_fraction.

## BIGGER

- **Lists of quotient values** are refused, on main too: `print(#[four, six])` over parity gives "the level u is no level parameter of this declaration". So `list<rational>` does not work at all.
- **A law about every value of a quotient**, `law own(a: rational): seven(a) == 7`, stays Untested: no prover uses the kernel's `quotient.induct`.
- **`function_extensionality(n => add_commutes(n, 1))` as a call:** plain wap can state neither the theorem nor the axiom today, so it is a step of `by` only.
- **An explicit proof of a quotient's `==`**, `law halves: half == fraction(2, 4) := refl`, is refused; without `:=` it is Proved.

## ASK

- `quotient.of(a) == quotient.of(b)` and `quotient.of(a).lift(…)` do not say which relation is meant, so the wiki's laws `joined` and `lift_of` stay refused as written. Through a typed function they are Proved (below).
- `joined` then rests on nothing, not on `quotient_sound`, as `==` is the relation itself. The red line in `test_quotient_refusals_wanted.wap` expects the axiom.
- Should `quotient(T, r)` want a proof that r is an equivalence?

## NOT DONE

- **definition_of_even** stays an axiom: no spelling proves an `Exists`. `Exists.witness(k, h)` gives "this gives Exists(int, p)", and `by auto` finds none.
- **common_factor** and `coprime` stay axioms: coprime defined by Bézout proves common_factor inside one file, but a used module's function that gives a Prop is only assumed.
- **regrouping:** `by induction` and `by auto` do not find it, and a proof cannot recurse over nat.

## Wiki lines (not pushed)

`quotient.md`, "Functions out of a quotient":
- old: ``sign(q: rational): int := q.lift(f => sign(f.top * f.bottom))     // fine: 1/2 and 2/4 have one sign``
- new, after `type parity = quotient(int, same_rest)` and `same_rest(a: int, b: int) := a % 2 == b % 2`: ``rest(p: parity): int := p.lift(n => n % 2)     // fine: joined numbers have one rest``
- old: "It cannot be checked when the program runs, so without it the function is refused."
- new: "It cannot be checked when the program runs, so without it the function is refused. `wap verify` finds the proof, or takes it from a law stated before the function; a build looks for none and takes a program that `wap verify` certified."
- old: ``law lift_of(a: fraction): quotient.of(a).lift(f => sign(f.top * f.bottom)) == sign(a.top * a.bottom) := refl``
- new: ``law rest_of(n: int): rest(n) == n % 2 := refl``

`quotient.md`, "Equal functions":
- old: ``law same: add_one == one_more := function_extensionality(n => add_commutes(n, 1))`` and ``axioms of function_extensionality     // [quotient_sound]``
- new: ``law same: add_one == one_more := by function_extensionality`` and ``axioms of same     // [quotient_sound]``
- old: "`quotient_sound` is the one axiom of quotients: values the relation joins give equal quotient values, so `law joined(a: fraction, b: fraction, h: same_value(a, b)): quotient.of(a) == quotient.of(b)` rests on `[quotient_sound]`."
- new: "`quotient_sound` is the one axiom of quotients: values the relation joins give equal quotient values. The `==` of two made values is the relation itself, so with `ratio(a: fraction): rational := a` the law `joined(a: fraction, b: fraction, h: same_value(a, b)): ratio(a) == ratio(b)` rests on no axiom."
