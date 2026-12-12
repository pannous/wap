# Which ideas can share a rule?

Start from the programs. Two forms can share an implementation when they resolve to the same operation, preserve the order and number of effects, and allow the same observations. A difference in spelling alone is cheap. A hidden difference in what can be proved is expensive.

## Candidates and counterexamples

| Pair | Shared mechanism | Smallest reason to keep information |
| --- | --- | --- |
| Function, method, value pipe | Apply a function with a distinguished first argument. [Gallery](ideal/notation/gallery.wap) gives 192 three ways. | When a function itself is data, a pipe can mean composition or application. Preserve explicit calls. |
| Predicate, program condition, proposition | A single function to bool. [Positive](ideal/logic/same-question.wap) works as a claim and as a comparison. | A branch demands a decision. A hypothesis supplies evidence. An arbitrary proposition may lack both. |
| Predicate and subtype | Check a predicate at introduction and reuse evidence while valid. | A write through an alias can invalidate an index. Track the storage a premise mentions. |
| Generic and dependent parameter | Infer implicit arguments with the same constraints as written parameters. [Frame](ideal/types/fit-the-frame.wap) infers an element type and a length. | The length may be runtime data. An erased proof cannot supply it. |
| Protocol and proposition | Both generate requirements at use sites. | A protocol can supply competing implementations that return different data. Proof irrelevance cannot choose one. |
| Loop, comprehension, bounded quantifier | Traverse once with a binder and an optional guard. | A quantifier may stop early. A map evaluates its body for each item. Effects distinguish them. |
| Match and destructuring | Bind fields via constructor elimination. | A refutable binding needs a failure policy. An existential proof cannot expose its witness as ordinary data. |
| Missing result, returned error, raised error | Each has a success continuation and an alternative. | Zero, a present null and an absent key require different operations. A raised error also skips intervening code. |
| Block, closure, macro | All can parameterize an operation by an expression. | A syntax argument can contain unbound names. A delayed block captures bindings. A strict argument has already executed. |
| Test, law, theorem | Share statement elaboration, source location and reporting. | One passing run, exhaustive coverage and a checked proof warrant different claims. |
| Alias, subtype, quotient | All can reuse a representation. | Aliasing adds no obligation. A subtype restricts inputs. A quotient restricts observers. |
| Record and module | Provide named members and qualified lookup. | Importing syntax can change how a file is read. Reading a record field must have no such power. |

## Two ways of differentiating the same polynomial

Compare [dual-cubic](ideal/math/dual-cubic.wap) with [infinitesimal](ideal/math/infinitesimal.wap). Both contain the same expression.

```wap
curve(x) := x * x * x + x
```

At 2 the constant value is 10. For dual numbers the perturbation squares to zero. The coefficient of the perturbation is 13. For a nonzero infinitesimal the secant is 13 + 6ε + ε². Taking the constant part yields the same derivative. Treating every small quantity as nilpotent destroys two coefficients. Share the polynomial, its overload resolution and the ability to prove an identity. Let each algebra define its product.

## Five ways to ask whether a number is a square

Take `ideal/math/perfect-square.wap`. A caller supplies natural numbers and expects one Boolean for each, in order. Fix the driver for every design.

```wap
print([0, 1, 2, 15, 16].map(decide_square))
# [yes, yes, no, no, yes]
```

All five designs must handle zero and arbitrarily large natural numbers exactly. The examples below are alternative source designs. A named lemma or imported procedure represents work for its library author. Each alternative has the same mathematical obligation, including on inputs outside the sample.

### 1. Minimal language

```wap
decide_square(n: nat): bool := (0 to n).any(k => k * k == n)
```

A range and a higher-order library function suffice. The range includes both endpoints. For a positive root, `k ≤ k²`, so the search cannot miss a witness. Zero is its own witness. The programmer supplies this bound, which matters even for such a short definition. A streaming implementation uses at most `n + 1` comparisons and stores only the running candidate and a few integers.

### 2. Mathematical notation

```wap
is_square(n: nat): bool ! Noncomputable := exists k: nat where k² == n
decide_square(n: nat): bool := exists k in 0 to n where k² == n
```

The two lines expose the precise difference between the question and this search. A bounded existential can expand to the same `any` call as above. It needs a binding rule for the candidate and a decision for each body. In particular, a finite outer range cannot rescue an undecidable inner predicate. The library still owns iteration and early exit. Merely providing the first line supplies no executable algorithm.

### 3. Everyday programming

```wap
use squares
decide_square(n: nat): bool := n.is_square()
```

Readers see the intent immediately. The module supplies a total predicate, with the method spelling resolving to its ordinary function. No syntax for roots or quantified propositions is needed at the call site. The cost is a public contract covering exactness, zero, termination and resource use. Changing from exhaustive search to integer square root is a library update. A one-line wrapper alone promises no speed.

### 4. Verification first

```wap
square_exists(n: nat): bool ! Noncomputable := exists k: nat where k² == n
decide_square(n: nat): bool := (0 to n).any(k => k² == n)
law agreement(n: nat): decide_square(n) == square_exists(n)
```

This is the original division of labor. Prove the forward direction by reusing the search witness. For the reverse direction, split on zero and apply the positive-root bound. A library lemma connects `any` to existence in a range. The language needs ordinary proof checking and erasure. Acceptance requires a checked proof with reviewed dependencies. The declaration alone and a successful run of the five examples leave that obligation open. Runtime work matches the minimal variant.

### 5. Performance first

```wap
use math
decide_square(n: nat): bool := {
	r = isqrt(n)
	r * r == n
}
```

Binary search maintains `lo² ≤ n < hi²`, starting at 0 and `n + 1`, until the endpoints differ by one. Return the lower endpoint. This requires logarithmically many comparisons, each operating on potentially large integers. Exact integer arithmetic avoids floating-point rounding near large squares. The invariant also proves the negative answer. No compiler recognition of square roots is necessary.

### Recommendation

Publish the everyday interface backed by the integer-root implementation and the verification contract. Retain the minimal search as an independent test oracle on small inputs. Compare all results through 1,024 and separately test `m² - 1`, `m²` and `m² + 1` for `m = 2^80`, expecting no, yes, no. The large cases distinguish an exact implementation from a floating-point shortcut. Keep bounded quantifier notation as reusable sugar for iterable domains. Defer automatic replacement of existential statements until other libraries demonstrate a need for common selection rules.
