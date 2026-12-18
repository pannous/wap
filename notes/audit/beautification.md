# Lower-level beautification audit  

The useful reductions in this pass replace manual collection loops with existing operations and remove a redundant text conversion. The review did not establish any safely deletable definitions. Similar-looking parser and prover code often has different evaluation order or metadata effects, so visual similarity alone is insufficient grounds for merging it.  

This report covers native command handling, the dead-code scanner, term-shape predicates, and a bounded review of parsing and rewrite machinery. It supplements the [architecture audit](2026-12-18.md). Landing status below is checked against main `31102dc44`; a branch implementation is explicitly distinguished from a landed change.  

## Findings and decisions  

| Area | Finding | Decision and status |  
|---|---|---|  
| [Native command lookup](../../wap/extensions/native/commands.wap) | `row_doing` uses the existing `find` operation and optional fallback. | Landed in `a24a8e143`. First-match behavior, fallback and one evaluation of `commands()` are preserved. |  
| [Native help formatting](../../wap/extensions/native/commands.wap) | `listed` creates a mutable accumulator, loops over rows and appends the same formatting expression before joining. | Same commit replaces it with `map(...).join("\n")`. Row order and exact formatting are preserved. Together the two changes remove five source lines. |  
| [Dead-code scanner](../../scripts/dead-code.sh) | `definitions` removes comments directly from the original text, then splits once. | Implemented on `codex/cleanup-scanner`, card `cleanup-scanner-text`; cloud validation and landing pending. Removes two lines and the redundant split/join conversion without changing line boundaries. |  
| [Linear prover](../../wap/prove/linear.wap) | `negated_of` repeats the arity-and-head predicate already expressed by [made_by](../../wap/kernel/compute.wap). | Small safe reuse candidate, held until the typing worker's current change lands. This is a tiny reduction, not a separate mechanism or a measured speedup. |  
| [Integer proof construction](../../wap/prove/integers/proofs.wap) | `operands` looks like another use of `made_by`, but constructs its expected head through `named(b, function)`. | Reject the direct substitution: function arguments would construct that term before the arity guard, adding lookup/allocation on an early failure. The existing short-circuit order matters. |  
| [Integer difference prover](../../wap/prove/integers/difference.wap) | A similar predicate already holds the argument list locally. | Keep the local reuse. Replacing it with a helper that reads the arguments again would introduce redundant traversal. |  
| [Rewrite templates](../../wap/core/rules/templates.wap) | `forms_built` maps call arguments before `head_built`, then can traverse them again through `with_parts` when no head matches. | Inspection lead only. A change must preserve called-node recursion and metadata. No quick replacement established; no change queued. |  
| Parser and rewrite branches | Several bracket and phrase paths resemble one another. | Keep them separate where grouping, metadata or effects differ. The bounded review found no justified larger pure shrink. |  

No public names or signatures need changing for the approved cleanup slices. The native `command_of` loop stays as it is: replacing it did not produce a clear simplification of its refusal and fallback behavior.  

## Dead-code and duplication checks  

The dead-code scan over `wap/core/emit` and `wap/prove` reported zero candidate definitions and zero removable lines. The repeated-code scan over tracked parsing, rule and types sources reported no exact matches. These are bounded scanner results, not proof that the repository contains no dead or duplicated code.  

The scanner uses textual reachability and conservative roots. Any proposed deletion still needs review of callers, generated or exported uses and actual program outcomes. No definitions were deleted during this pass.  

Manual review found semantic reuse opportunities that an exact-text scan misses, especially the native collection loops. Conversely, it rejected apparent duplicates where extracting a helper would change evaluation order or repeat work.  

## Validation  

For native cleanup `f654948c1`, landed as `a24a8e143`:  

- Baseline hello: **9/9 passed**.  
- Baseline native area: **115 passed, one unrelated failure**. The heap-exhaustion case produced empty output instead of the expected diagnostic before any cleanup edit. It is recorded on `cleanup-native-commands`.  
- After the change: **hello 9/9 and all seven focused CLI outcomes passed**. These cover exact help output against the baseline, help aliases, default and explicit execution, the REPL, and unknown-option text and exit status.  
- Seed, format, compiler-growth and repeated-code checks passed. Independent review approved the first-match, fallback, formatting and ordering semantics.  

Existing assertions and comments are preserved. The report makes no timing, instruction-count or node-count claim. Five fewer lines describe the native source reduction, not a benchmark result.  

Cloud B owns the scanner's exact before/after comparison of real whole-tree CLI stdout, stderr and exit status on the same source checkout, syntax validation and the normal smoke check. These checks are pending; no scanner validation result is claimed. Local workers do not start duplicate heavy runs.  

## Scope kept separate  

TermMaker lifecycle, imported-theorem provenance and certificate handling remain with their current owners. The kernel path split remains parked. This pass does not reopen those changes or turn soundness assumptions into cleanup work.  

The checked soundness dossier and Lean supplement are already on main under [wap/proofs](../../wap/proofs/soundness.md). Diagnostic Wap proof attempts are separate source material: a refusal or an empty axiom report does not establish a proof.  

## Completion criteria  

The native change is complete on main. The scanner implementation has its own main-based worktree and is complete when its cloud results are reviewed and its source is landed. No additional implementation fleet is needed. The tiny prover predicate reuse can be batched with suitable work after its owner is free; rejected candidates remain unchanged.  
