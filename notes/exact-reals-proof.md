# Why wap's exact reals are right

lib/exact.wap and lib/reals.wap compute in ℚ(√π, ℯ)′: fractions of sums of terms c·√r·π^(p/2)·ℯ^q, with c rational
and r a squarefree whole number. This note gives the proof that `==` decides real equality and that + − × ÷ give the
real results. The Lean twin is ~/dev/script/lean4/hyper (Hyper/ExactFraction.lean, ComputableFractionAttempt.lean,
PiEFieldIndependence.lean, PiERadicalField.lean). wap's `lean(x)` writes a Real as that project's `Fraction` source, so
Lean can check wap's results.

## The chain

1. **Fractions of whole numbers** (lib/exact.wap). An Exact is n/d in lowest terms with d > 0. This normal form is
   unique, so structural equality is equality in ℚ. Each operation reduces by gcd. That is the textbook ℚ, and Lean's
   `Rat` is the same construction.

2. **Sums of terms** (`summed`). A sum is a finite map from monomials (r, p, q) to nonzero rationals. `summed` merges
   alike terms and drops zeros, so it computes the free ℚ-module on monomials. `times` multiplies monomials:
   π and ℯ exponents add, and √a·√b = g·√(ab/g²) with g = gcd(a, b), which keeps radicands squarefree. Lean:
   PiEFieldDomain.lean proves this for the π, ℯ part (`toAlg_simplify`, a ring hom into ℚ[ℚ×ℚ], no axioms).

3. **The field of fractions** (`fraction`, `==`). A Real is above/below. a/b = c/d is decided as a·d = c·b on sums.
   In any integral domain this is the fraction field: equal fractions cross-multiply to the same sum, and
   cross-multiplication is an equivalence. Lean: ExactFraction.lean, `Rep.Equivalent` and `Field (Frac P)`, no axioms.
   `fraction` only picks a nicer representative: a single term below is divided in, and a rational multiple of the sum
   below becomes that rational. Neither step changes the class.

4. **The meaning in ℝ.** The map sending each monomial to √r·π^(p/2)·ℯ^q is a ring hom from the formal ring into ℝ.
   It is injective exactly when the reals √r·π^(p/2)·ℯ^q of distinct monomials are linearly independent over ℚ. Two
   facts give that:
   - π and ℯ are algebraically independent over ℚ. Lean: the axiom `pi_e_algebraically_independent`, with the
     external proof cited in its doc comment. Then √π and ℯ are too, and also over ℚ̄, because an algebraic extension
     keeps transcendence degree. So the π^(p/2)·ℯ^q are linearly independent over ℚ̄.
   - Besicovitch (1940): the √r of distinct squarefree r are linearly independent over ℚ.

   Lean states the conclusion as its one axiom, `radical_monomials_linearIndependent` (Hyper/PiERadicalField.lean):
   Mathlib has no Besicovitch yet. Given Σ c·√r·π^(p/2)·ℯ^q = 0, group the sum by (p, q). Each group's coefficient Σ c·√r lies in ℚ̄, so by the first
   fact each group sums to 0. By Besicovitch, each c is then 0.

5. **So `==` is decided.** By step 4 a formal sum is 0 exactly when its real value is 0, and step 3 makes `==` exact
   for fractions. `in ℚ` asks whether the class holds a rational, and `rational(x)` finds every one: if
   above = k·below with k rational, the leading terms give k.

6. **Order is not formal.** `<` compares floats after `==` has said the two values differ. A nonzero gap shows at
   finite precision, but a float can still misread one that is too small. `digits` gives exact decimals, so `order`
   could refine with `digits` instead of refusing. That is an open card.

## What stays outside

- A root of a sum, √(1 + √2), or of an odd power of ℯ. That needs the algebraic closure of the field
  (Q(π,e)′ in full). `√` refuses these.
- ℝ itself: `x ∈ ℝ` is yes for every Real. ℝ is the theory's name for the reals, never computed.
