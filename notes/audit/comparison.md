# Audits compared: architecture-simplify.md, prover-retrospective.md, my-opinion.md  

## Where all three agree  
1. Two typers: core types Nodes with its own tables, and the kernel types Terms; core/analyze/terms.wap translates one  
   into the other afterwards. Fixing that is the biggest and riskiest simplification.  
2. Proving sits on the path of every compile. The provers are linked into the plain compiler (compiler.wap:46, :79),  
   every `while` asks a prover (analyze/loops.wap), and every pure function is entered into the kernel  
   (types.wap:274-277). Self-compile ceiling: 179G → 671G between 11-27 and 12-04 (retrospective).  
3. Settle on every compile only what a closed computation decides (`5 as nat`). Everything open goes to an on-demand  
   `wap verify`/`prove`, cached by declaration hash; the existing `--proved` door is that mechanism in small.  
4. A subtype's condition becomes one function declared once (hoisted at lowering), not code re-bound at every check:  
   written_bound and the shapes.wap:8 DEBT go (architecture: about −120 lines).  
5. Effects are a separate walker with special cases; that is where the FFI refusal of module constants came from.  
6. Lean only: no. Lean as an external checker of record: yes.  

## Where they differ  
- Arithmetic. The retrospective and I: one arithmetic, kernel ints exact, since the kernel's i64 stop  
  (numbers.wap:245, compute.wap:77) contradicts exact int. The architecture audit says leave the kernel's numbers alone.  
  The user's approval of big literals in the kernel settles this toward exact.  
- Loops and Div. The architecture audit offers a language choice: every `while` is Div unless proved, which removes the  
  prover from the build. The retrospective keeps Div decided only with a certificate and asks whether Div may differ  
  with and without certificates. I'd take "Div unless `wap verify` proves a measure": it is simpler, and the effect is  
  honest.  
- Lean's role. The retrospective goes further: Lean is the judge of record now (a nightly export of the whole types  
  module), and later a prover whose terms are re-imported, which would let linear.wap and integers/ (~1.5k lines) go. I  
  had Lean as an optional checker only. Its argument (no in-house arithmetic prover to maintain) is stronger than mine.  
- Extra items only the architecture audit found:  
  - four ways a proved condition reaches a build (keep one, about −85 lines);  
  - two unifiers (letters.wap:206 and unify.wap);  
  - the emitter re-infers layouts instead of reading TYPE facts (−150 to −250 lines);  
  - the warm state and a module's wap section are one packed unit with two writers;  
  - TYPES has 23 fields plus extensions injected three ways.  

## Recommended order (cheap and safe first)  
1. Land exact-int-1d (in progress) and condition-folded B (1 core line: a module's value reads as pure).  
2. Subtype condition declared once as a function (+ condition-inlined); about −120 lines, a speed win.  
3. Provers out of the plain build: `while` is Div unless verified, or int's laws carried pre-checked. A user decision.  
4. Elaboration and effects pulled on demand instead of pushed for every function.  
5. Kernel ints exact (big literals, approved), so the kernel computes what programs compute.  
6. Lean export as judge of record, nightly.  
7. Larger merges, each its own project: one packed unit, the emitter reading TYPE facts, then one type world and one  
   unifier (high risk, in steps).  

## Housekeeping found on the way (architecture audit)  
- notes/backbone.md is retired to notes/OLD, but 27 files still cite it, AGENTS.md among them.  
- notes/coc-plan.md 5.3 and notes/kernel-length.md counts are stale.  
- notes/OLD/extension-hooks.md describes warp's hooks, which wap/ does not have.  
- kernel/forms.wap:6 has a `(user 2026-11-17 …)` tag, against the no-history-in-comments rule.  
