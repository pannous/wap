# My opinion (wap-int-split), written before reading the two audits  

Grounded in this session's exact-int work (profiles, the condition-folded trace) rather than a full read of the tree.  

## 1. How to simplify the existing architecture  

Verdict: the main structural cost is that wap has two typers. Core types Nodes with its own notion of a type (TypeTerms in  
core/type_notation.wap: ~25 global maps), and the kernel types Terms. Every typing feature is built twice and glued: a  
subtype is both a Node lambda (TYPES.conditions) and a kernel declaration (condition_name), and `narrows`, `subsets`,  
`failures` and `declared` keep them in sync. Most of the bugs I met this week sit on that seam.  

Ranked simplifications:  
1. One type representation. Core's type facts become kernel Terms, and type_notation's maps become kernel environment  
   entries. A subtype is one declaration: its condition is a kernel term, and the emitter lowers that term. That removes  
   the Node/Term duplication of conditions, narrowings and failures. It is the biggest single cut and the hardest step.  
2. Lower a type's condition once, where it is declared. Today each check re-binds it (core/rules/typed.wap  
   written_bound → struct.new + call per check, and the DEBT in core/analyze/shapes.wap:8). Declared once, the condition  
   becomes one function per type, and the checks inline it (card condition-inlined) or call it. This also gives  
   condition-folded (b) for free: closed calls are computed where the function is declared.  
3. Proofs off the ordinary compile path. Measure proofs (analyze/loops.wap loop_ends), law instances and kernel  
   computing run on every compile, and the i64 rows and axioms alone cost ~2% of self-compile. Compile should check  
   types and leave obligations to the run. Proving should be a separate mode (`wap prove`, or a flag), cached per  
   declaration hash.  
4. Effects as a fact computed from the kernel's view, not a second walker. effects.wap has its own walk with special  
   cases (foreign values, memos, captures). It just refused every module constant read in a type condition as FFI, a  
   bug a typed reading would not have.  
5. Fewer global maps. TYPES is a god object; split it by stage, each stage owning what it writes (stage.wap already  
   says "a stage writes facts on nodes").  

What I'd leave alone: the pipeline order, the seed scheme, and the plain-wap-first rule. They are sound and cheap.  

## 2. Prover integration: what went wrong, what we learned, from scratch, and Lean  

What went wrong (as I saw it):  
- The prover sits on the hot path. Ordinary programs and self-compile pay for laws, axioms and measure proofs they  
  never asked for: i64 cost +24% until hand-tuned, and every cheapness trick (literal bounds, an int-only hash) was a  
  workaround for that.  
- The kernel's numbers are i64 (6.7), while the language's int is exact. So the kernel cannot compute 2^63 and  
  refuses arithmetic the program does fine; the two worlds disagree on basic arithmetic.  
- Two typers, as above: the elaborator (core/analyze/terms.wap) translates Nodes into Terms after core has already  
  typed them, so each feature is typed twice and a mismatch shows up as "a statement is computed without acting" style  
  refusals far from the cause.  
- Scope grew step by step (coc-t2 … t8, v1–v3, tm). Each step parked forms and left red tests, so the theory work cost  
  the rest of the language its stability for a long time.  

Lessons I'd keep:  
- The trust base is the kernel alone, small and reviewable (the ~3.6k-line kernel is fine).  
- Obligations a closed computation decides (`5 as nat`) are cheap and worth doing on every compile. Open  
  obligations are not.  
- The kernel's numbers must match the language's: exact ints from the start.  
- Measure the cost of each theory step on self-compile before it lands, not after.  

From scratch:  
- Compile: parse → one typer producing kernel terms → lower terms to wasm. Each subtype is checked at run time unless  
  a closed computation settles it.  
- `wap prove`, on demand: collects the open obligations (types, laws, termination), runs tactics in wap (rewriting,  
  induction) and produces proof terms. The kernel checks them, and the results are cached by declaration hash.  
- Termination: structural recursion is accepted syntactically; anything else is `Div` unless `wap prove` gives a  
  measure. Div stays an effect, as today.  
- Size: kernel ~3k, elaborator merged into the one typer, provers ~2–3k as an extension, none of it on the compile path.  

Rely completely on Lean? No, not completely; yes, as a second checker.  
- Against Lean-only: it is a heavy external toolchain (elan, Mathlib-scale builds) for a language that compiles  
  itself to one wasm file; type-checking latency in a REPL or compile loop; users would write Lean, not wap, for every  
  non-trivial proof; and the compile-time facts the compiler needs every run (closed obligations, effects, subtype  
  narrowing) cannot wait for an external process.  
- For Lean as a checker: export the kernel's declarations and proof terms to Lean (notes/OLD/lean-import.md, the "Lean  
  export checks" T-scope rule). Lean then independently confirms the kernel is sound and gives access to Mathlib  
  statements as axioms. That is cheap and valuable, and it runs off the hot path (CI, `wap prove --lean`).  
- Recommendation: keep a small wap kernel for what the compiler needs every compile, move all open proving to an  
  on-demand mode, and use Lean as an optional external checker and a statement library, never as a required dependency.  
