# Detaching the prover from core

Core grew from 9,969 lines (c56c2d19c) to 20,120, and the kernel from 2,663 to 4,213. Most of the growth is the
kernel-term builder, which sits inside core. The type stage calls it on every node, even in a plain build with no law
or proof.

## Where the lines are

| class | lines | what |
| --- | --- | --- |
| plain build | ~13k | parse, rules, emit, scope, flow, dispatch, most of calls and types |
| proving only | ~4.0k | terms, recursion, inductives, statements, courses, loops, erasure (~3.1k whole files); ~0.9k in type_notation, types, calls, fits, dispatch, letters, holes |
| mixed | ~3k | type_notation (types are kernel terms), effects (a language feature whose Div and in-place checks feed the kernel), holes and unify |

A plain build pays for the following on every function:
- `typed_form` (types.wap:415) wraps each node in `termed`, which builds a term whenever the function has a Γ.
- `gamma_opened` opens a Γ for every function whose parameters fit the kernel.
- After typing, types.wap:344 runs `instance_entered` for each of the program's own instances (`definition_of`, the kernel's `declared`).
- `word_of` and `kernel_named` (recursion.wap:342) scan all functions on each miss.

## The detach, within "typed once"

1. Core declares a `TermWriter` on TYPES, like `TYPES.prove`. It has about 6 hooks: `opened` (Γ of a function),
   `formed` (one node's term), `bound` (a let, loop or premise entering Γ), `entered` (a function pulled into the kernel),
   `obligation` and `theorem`. That is ~40 lines in core, and every hook does nothing when the prover isn't loaded.
2. wap/prove, its own layer beside core and kernel, implements the hooks. Typing still forms each term once, as the node is typed, so there is no
   second reading.
3. The kernel is pulled on demand, only for what a law, proof, `effects of`, `verify` or a module export reaches (R2).
4. terms, recursion, inductives, statements, courses and loops (~3.0k), plus ~0.6k of scattered hooks, move to
   wap/prove. The kernel's counting, equality and logic files (~760 lines) follow. Core ends at ~16.5k.

## Risks

- Soundness: the effects refusals (in place, Div, Noncomputable) must still run in a plain build. With the prover
  loaded, every function a proof or a type reads gets its term. A missing term is refused loudly, never assumed.
- Census and module carriage: modules carry kernel entries only in verify builds, so the census's defined and assumed
  counts change meaning.
- Seed rule: wap/types/words.wap, sugar/laws.wap and sugar/definitions.wap use core.analyze.terms, so a seed refresh
  goes between the interface step and the file move.
- Ordering: `termed` runs inside typing's waiting and postponed machinery, and `held_term`, `settled_term` and
  `kernel_called` (calls, fits, dispatch) become optional.

The laws split (lib/x.wap, laws/x.wap, proofs/x.wap) goes with this: a plain build then reads no law and pulls no term.
