# Mathematics in twenty-one small programs

Each file stands alone. The table gives the single intended printed answer. Read every `law` as a mathematical goal for independent verification. A successful print never settles the general case. The scripts use the vocabulary of the [Wap wiki](https://github.com/pannous/wap/wiki), with proposals marked below. No row implies a successful compiler run.

## Three starting points

- [Coins](coins.wap) asks an unbounded existential question and implements its decision with one remainder and one comparison. Write `4a + 7b = n`. Then `b ≡ −n (mod 4)`. The smallest admissible b works whenever any b works.
- [Dual cubic](dual-cubic.wap) and [infinitesimal](infinitesimal.wap) run the same polynomial over two algebras. One discards higher powers of the perturbation at every product. The other preserves all powers until the final projection. Both give slope 13 at 2.
- [Goodstein](goodstein.wap) demonstrates why a base change must visit exponents. The first step sends 4 to 26. The finite prefix requires only ordinary natural recursion. Proving termination for arbitrary starting values is a separate problem.

## Outcomes and smallest mechanisms

**Wiki** uses documented forms. **Library** identifies a helper or module. **Proposal** marks additional notation, an inference rule or a verification requirement. Output lists use conventional spacing.

| Script | Output | Design basis |
| --- | --- | --- |
| [Odd squares](odd-squares.wap) | `10000` | Wiki · Sum a mapped half-open range. Its empty sum must give 0. |
| [Oriented area](oriented-area.wap) | `12` | Wiki · Overload subtraction on a class. A polynomial identity checks cyclic symmetry. |
| [Pell](pell.wap) | `[3363, 2378, 1]` | Proposal · Fold a range without building a list. A two-field class suffices for this quadratic ring. |
| [Bézout](bezout.wap) | `[2, -9, 47]` | Proposal · A guard discharges the nonzero-divisor obligation on both remainder and quotient. The displayed law checks the linear combination. |
| [Coins](coins.wap) | `[1, 2, 3, 5, 6, 9, 10, 13, 17]` | Wiki · One Boolean type and Euclidean remainder. Explicitly call the finite predicate in data code. |
| [Perfect square](perfect-square.wap) | `[yes, yes, no, no, yes]` | Library · Search a bounded range, including zero. Run this predicate and the [integer square root version](../lab/square.wap) on `[0, 1, 2, 15, 16]`. |
| [Dice](dice.wap) | `[1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1]` | Library · Filter a range. Exact fractions give total mass 1. |
| [Vandermonde](vandermonde.wap) | `495` | Proposal · A finite sum binder expands to a fold. The guarded recursion assigns zero to oversized committees. |
| [Fibonacci digits](fib-digits.wap) | `1529` | Wiki · Integer division with `/` preserves exact fractions. The finite tail identity tests the indexing of the generating function for 1/89. |
| [Finite difference](finite-difference.wap) | `[5, -6, 6, 6]` | Wiki · Prove function equality pointwise. Applying the functions at zero needs no comparison of closures. |
| [Bernstein](bernstein.wap) | `[0, 3, 4, 3, 0]` | Wiki · Exact interpolation in the rationals. A reversal law holds even outside the unit interval. |
| [Projectile](projectile.wap) | `20m` | Wiki · Units compose under multiplication and division. Reject a term of velocity added directly to a height. |
| [Periodic wave](wave.wap) | `[-2, 1, 0, 0, 1]` | Proposal · Infer index bounds from Euclidean remainder with positive divisor. Mapping the range preserves length. |
| [Projective line](projective.wap) | `[no, yes, yes]` | Wiki · Lift through a quotient. Convert the rotated representative to the quotient *inside* the lift so its result is independent of scale. |
| [Newton](newton.wap) | `[577, 408]` | Proposal · Prove the positive denominator and result bounds from the input refinement. Three rational steps, no floating-point tolerance. |
| [Modulus](modulus.wap) | `[10, 3, 0]` | Wiki · Floor an exact fraction. Strict inequality makes the reciprocal-integer boundary significant. |
| [Dual cubic](dual-cubic.wap) | `[10, 13]` | Wiki · Specialize the same untyped polynomial at integers and jets. The two overloads implement the product rule. |
| [Infinitesimal](infinitesimal.wap) | `[13, 6, 1]` | Library · Use `hyperreal` and extract coefficients with `part`. Only division by a monomial is needed. |
| [Goodstein](goodstein.wap) | `[4, 26, 41, 60, 83]` | Proposal · Filtered sum and a scan including its seed. Skip zero digits before evaluating a new power. |
| [Oscillator](oscillator.wap) | `[0, 1, 0, -1, 0, 1, 0, -1]` | Proposal · A formal series is a coefficient function. Differentiate by shifting and scaling. Series equality is coefficientwise. |
| [Euler tail](euler-tail.wap) | `yes` | Proposal · The improper integral lives in proof-only mathematics. Evaluate the omitted term exactly in rational arithmetic. |

## Three reusable additions

1. Lower `∑ k in range where guard: body` to a left fold with the additive identity. The optional guard scopes the body and its proof obligations. Include both endpoints for `to` and exclude the upper endpoint for `..`. The empty sum has the result type's zero. A scan returns the initial accumulator followed by each updated accumulator.
2. Keep `formal_series` in a library. Given coefficients a, the coefficient of degree n of its derivative is `(n + 1) * a(n + 1)`. The oscillator can be verified one coefficient at a time, without limits or infinite arrays.
3. Give `analysis` a mathematical real type, an improper integral with convergence obligations, and the usual exponential. The Euler bound follows by integrating the finite geometric remainder `(-x*t)^n / (1 + x*t)` against `exp(-t)` on the positive half-line. The check uses only `10! / 10^10`. No numerical integration can establish the bound for all x and n.
