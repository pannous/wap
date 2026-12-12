# Removable complexity

Prefer a smaller set of decisions per expression. Retain useful surface spellings. A reduction is successful when it deletes a special case and the outcome examples retain their meaning. No percentage target justifies deleting a distinction that changes a program.

## First reductions to try

| Remove or consolidate | Replacement | What would falsify the reduction? |
| --- | --- | --- |
| Result annotations as an overload priority | Use the expected type and explicit candidate specificity. | Adding the inferred annotation changes [a ticket call](ideal/types/ambiguous-ticket.wap). |
| Separate dispatch on a method and a free function | Normalize receiver position and share candidate selection. | [Gallery](ideal/notation/gallery.wap) changes price or evaluates a receiver twice. |
| Special one-entry maps keyed by markup words | Require an expected markup context or explicit reader. | An ordinary JSON field called body cannot round-trip unchanged. Measure legacy markup before changing any default. |
| Repeated collection machinery for every mathematical binder | Use an ordered traversal with a guard, a reduction and optional early exit. | A failed guard evaluates a partial term or a bounded existential reads past its first witness. |
| Ad hoc treatment of individual measurement suffixes | Use a unit registry and dimension arithmetic. | The [projectile](ideal/math/projectile.wap) accepts adding speed to length. |
| Alternative equality meanings selected by left/right position | Use match for binding and comparisons for evaluating two operands. | Reversing a comparison changes the set of locally bound names. |
| Encoding obligations with displayed warnings | Keep one scoped ID for the actual use. Render messages from its record. | Two calls on the same line accidentally share a discharge. |
| Separate representations of a predicate for code and laws | Keep one elaborated predicate with explicit evidence and decision requirements. | A comparison in an imported law names a different overload from the program. |

## Prefer three ordinary definitions before adding syntax

**Derivatives.** A pair with overloaded addition and multiplication runs a derivative. A second implementation can use a polynomial algebra. No derivative form is needed in the compiler.

**Constrained search.** The [stamp decision](ideal/math/coins.wap), [tablet restoration](ideal/lab/tablet.wap) and [action discovery](ideal/lab/affordance.wap) each ask which inputs satisfy a predicate. Use filter for all answers, find for the first answer and any for existence. A proven arithmetic shortcut can implement one of these predicates without altering the general traversal.

**Stream processing.** [Meter increments](ideal/everyday/meter-resets.wap), [a frost alert](ideal/everyday/alerts.wap) and [eclipse edges](ideal/lab/eclipse.wap) all compare neighbors. A pairwise iterator handles the interior. Let callers decide whether to synthesize boundary samples. An implicit sentinel would create a spurious first alert for some inputs.

## Preserve these distinctions

1. **Evaluation versus evidence.** A disappearing proof can have a necessary check. Test [the first failure](ideal/logic/first-failure.wap) alongside [the successful path](ideal/logic/checked-evidence.wap).
2. **Live value versus snapshot.** A getter evaluated on demand and a partial application capturing a strict argument can differ in the number of clock reads.
3. **Provenance versus value.** A recorded source location can be observable without belonging to a mathematical value. Restrict observers explicitly or include provenance in the relevant equality.
4. **Reachable mutation versus allocation.** Two calls to a pure constructor may need independent allocations. Memoizing a shared mutable object changes execution.
5. **Choosing overloads versus solving obligations.** Extra facts may remove a check. They must never silently select an alternative algorithm.

## Experiments before changing core

Expand one derived spelling by hand. Compare both spellings on a normal input, a failing argument and an expression with a visible side effect. Compare the inferred result, diagnostics, check order and proof assumptions. Include a second module importing both spellings and check the formatted round trip. If equivalence fails, retain the difference as a named design decision.

For each successful reduction, record which branch, rule or independent lookup disappears. Check self-compilation and the existing outcomes before deleting it. Keep language policy separate from the [post-S8 engineering work](../audit/post-s8-elaboration.md).
