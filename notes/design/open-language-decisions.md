# Decisions worth making before formalization

The following choices are recommendations for discussion. The linked programs isolate consequences. Adopting a recommendation requires agreeing on the observable behavior first. Many choices can be settled from the counterexample alone.

## 1. Which statements permit rewriting?

**Recommendation.** Keep overloaded Boolean comparison. Permit arbitrary substitution only with homogeneous identity. Permit a weaker relation under an operation proved to respect it.

[Spelling](ideal/types/spelling.wap) compares two differently cased words. [Unsafe rewrite](ideal/types/unsafe-rewrite.wap) attempts to deduce equal spellings. Giving every overloaded comparison a substitution principle makes these programs incompatible. Forcing all user comparisons to be identity would instead require a separately named comparison for case folding. Preserve both capabilities and show which relation a rewrite needs.

## 2. Can every bool be split constructively?

**Recommendation.** Keep one source bool and an explicit requirement for decisions when eliminating an arbitrary proposition into cases. A type query on a comparison prints bool. In an evidence position the statement supplies a proof type in Prop.

Run [the decision](ideal/logic/decision-in-hand.wap) and [its missing counterpart](ideal/logic/missing-decision.wap) through the same generic identity function. If both succeed constructively, a finite two-case rule can silently introduce excluded middle. An alternative is to quantify explicitly over executable decisions whenever enumeration is intended. In either design, [a finite outer loop](ideal/logic/finite-outer-loop.wap) still needs an executable body.

## 3. What can an unverified build assume?

**Recommendation.** Separate detached claims from evidence that authorizes a data operation. Retain runtime guards whenever possible. Require a checked interface for an operation with no possible local guard. If the language instead permits conditional builds with unchecked assumptions, mark them and prevent unqualified export as verified modules.

Compare a detached unproved number-theory law with a false assumption used to project a rational numerator. The first need not affect code. The second can distinguish 1/2 from 2/4. Decide which declared axioms are authorized at this boundary. The conservative default admits no user assumption for eliminating a safety check.

## 4. Which effects survive optimization?

**Recommendation.** Evaluate explicit strict arguments in source order, then omitted defaults in declaration order. Preserve checks at their original positions. [Guard](ideal/systems/guard.wap) requires trace 131. [Wire order](ideal/systems/wire_order.wap) requires 1243. A separate debug-only assertion could be removable if its result cannot justify a later operation.

## 5. What can inference change?

**Recommendation.** Use expected result types, including destinations of nested calls. Refuse an unresolved tie. Inferred and written return annotations carry equal priority. Consider explicit static refinements in overload selection. Additional proofs alone cannot change it.

A single candidate that omits its result type might be convenient as a default. It makes a documentary annotation change execution. Compare [home](ideal/types/home.wap) with [ambiguous ticket](ideal/types/ambiguous-ticket.wap). The same stability argument favors explicit grouping where an imported overload could move parentheses.

## 6. What remains true after a write?

**Recommendation.** Preserve read-only widening, snapshot explicit element conversions and invalidate facts at possible writes to their dependencies. Restore a dynamic check where possible. Refuse a write to a widened alias that can break the owner's invariant. A more restrictive design forbids all mutation while dependent facts are in scope. It simplifies reasoning at a cost to ordinary programs.

Compare [copy](ideal/types/separate-copy.wap), [borrowed write](ideal/types/borrowed-write.wap), [stale position](ideal/systems/stale_position.wap) and [freshness](ideal/systems/fresh.wap).

## 7. Are exact and fast builds the same language?

**Recommendation.** Make machine arithmetic depend on the chosen operation. A fast build can use a narrow representation when results are equivalent. If users want a global wrapping dialect, give it distinct interfaces and prevent silent reuse of exact proofs. [Sequence](ideal/systems/sequence.wap) distinguishes widening before and after overflow.

## 8. What counts as a missing value?

**Recommendation.** Preserve zero, false and a present null. Preserve a returned error through an absence-only fallback. Keep raised failures on the handler path. Decide if the convenience word default should collapse multiple cases. [Keep zero](ideal/everyday/keep-zero.wap), [merge](ideal/everyday/merge-settings.wap) and [careful](ideal/systems/careful.wap) isolate the choices.

## 9. Which unit does an index count?

**Recommendation.** Give list index_of a zero-based result. Distinguish origin, unit and bound. Use code points for ordinary text traversal and request bytes or graphemes explicitly. An alternative grapheme default simplifies labels at a cost to random access and stable indexing under concatenation. Compare [station](ideal/types/station.wap), [offsets](ideal/systems/offsets.wap) and [short label](ideal/everyday/short-label.wap).

## Review sequence

Resolve 1–3 together because they define the trust boundary. Resolve 4–7 before treating build, verify and imported execution as interchangeable. Resolve 8–9 with library authors. For each choice, keep one example that must succeed and one that would expose the rejected interpretation. Record the competing reading, the wiki rule and the reason for the final outcome.
