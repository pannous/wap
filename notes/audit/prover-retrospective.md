# Prover integration: a retrospective  

Read-only audit of main e78d6b248 (2026-12-04): notes/coc-plan.md, notes/theory.md, the coc-* step notes, git history  
since the kernel's first commit (06a261fa0, 2026-11-24) and the code under wap/kernel, wap/core/analyze and  
wap/prove. Nothing was built or run; every number is quoted from a commit message or counted with `wc -l`.  
Two figures (i64's +24% falling to +1.7%, the FFI refusal) come from the task brief and data/audits/my-opinion.md;  
their fixes sit on the unlanded branch origin/exact-int-1d and were not re-measured here.  

## 1. Verdict  

The kernel itself is the part that worked: about 2,000 lines of Lean 4's rules (terms, compute, equal, typing,  
inductive, recursors) written in ten days, with a Lean export that an installed Lean accepts. What went wrong is  
everything around it. The plan promised a prover that "only `wap check` and proofs load" (notes/coc-plan.md:15) and  
a compile that stays cheap; what landed puts kernel declarations, inductive checks, obligation computing and a linear  
arithmetic prover on the path of every compile (wap/compiler.wap:79), and the self-compile went from 179 G to 670 G  
instructions in eight days. The cause is one decision taken to the limit, "dependent types are the core's own types"  
(coc-plan.md 5.5), combined with a standing rule that theory steps have no size or speed limit (coc-plan.md:1741).  
The typer did not become the elaborator: it kept its own Node-level types and gained a second, Term-level reading  
beside them, so there are still two typers, now in one folder. A rebuild keeps the kernel and the Lean export, moves  
all proving off the compile path behind a cached `wap verify`, and uses Lean as the judge of record rather than as a  
replacement for wap's own small evaluator.  

## 2. What went wrong  

### 2.1 Cost on ordinary compiles  

The self-compile ceiling (test/wap/test_self.sh), as the landing commits recorded it:  

| date | commit | instructions | what it names |  
|---|---|---|---|  
| 11-27 | 017becf7f | 179.1 G → 186.5 G (+4.1%) | "every compile checks the two product blocks" |  
| 11-27 | 948bf09f7 | 192.0 G (+3.0%) | "every compile enters the program's and its library's enums as kernel blocks" |  
| 11-28 | 183716f2e | 199.97 G (+6.8%) | unify-typers |  
| 11-28 | 82117fbcd | 266.4 G (+33.1%) | the theory stack |  
| 11-30 | 1f088e1c4 | 359.6 G (+14.8%) | "three theory steps, which have no speed limit" |  
| 12-01 | 6cc361f2f | 556.7 G (+36%) | measured recursion |  
| 12-01 | 5357f4d0b | 609.2 G (+4.2%) | Q1 quotients |  
| 12-02 | 81f823c50 | 709.8 G (+20.7%) | exact-int-1a, open obligations |  
| 12-02 | 6a62d1bfd | 743.5 G | exact-int-1a alone +15.4% on a same-seed pair |  
| 12-04 | ee1058766 | 670.6 G | after the overload fix 3bdddb05a |  

A factor of 3.7. Not all of it is theory (list-any's +4.6%, 2e599d171, is in there), but every row above 10% names a  
theory step. Episodes:  

- **The provers are linked into the plain compiler.** wap/compiler.wap:46 uses prove.measures and :79 sets  
  `TYPES.prove = measure_answer`; measures.wap:4-5 pulls in goals.wap and linear.wap (463 lines), which pulls in  
  prove/integers/ (1,040 lines of int and count laws, declared once per compile before the first goal,  
  3af5ecd78). The plan's decision said the opposite (coc-plan.md:15, :404, :653, decision list after :1673).  
- **Every `while` asks a prover.** wap/core/analyze/loops.wap:39-53 (`loop_ends`) builds a checker, reads the round as  
  kernel terms and calls `measure_proved` twice per loop (terms.wap:562), so that Div is the same in a build as in  
  verify (measures.wap:1-3). The effect system thereby depends on proof search.  
- **Every subtype use computes in the kernel.** terms.wap:883-904 (`obligation_entered`) translates the argument,  
  unfolds the condition and runs `decided` with a 100,000-step budget (:869, :926); `past_word` (:933-942) makes a  
  second checker and computes the argument again only to learn whether the result is a Large.  
- **i64 as a subtype.** wap/types/words.wap:15 states `type i64 = int where smallest(64) <= it and it <= largest(64)`  
  with `largest(bits) := 2 ^ (bits - 1) - 1` (:9), so each int-to-i64 check computed 2^63 twice until e66b805dc wrote  
  the bounds as numbers, and the kernel's own term hash paid two such checks per mix until 6126bfae2 (both on  
  origin/exact-int-1d). A kernel that hashes through the refinement it defines is the hot-path problem in one line.  
- **Core declares proof vocabulary at every start.** core_environment (wap/core/type_notation.wap:167 ff.) checks  
  literals, products, Equal, the logic and the quotient constants before the first line of a program; kernel/counting.wap  
  (333), equality.wap (137) and logic.wap (86) exist for that.  
- **The speed gate was written and then waived.** coc-plan.md:897 and :979 cap a step at a fifth more self-build time,  
  "else it goes to the user"; :1741 lets a T step land "with no OK for its core lines, census rise or speed". Four  
  steps passed a fifth under the second sentence. Each speedup was carded for later (6cc361f2f: "its speedup is  
  wap-t4e-port's next card").  

### 2.2 Two typers, never unified  

- The plan's first design ran a second elaborator in wap/extensions/theory: 11,916 lines added and 11,943 deleted  
  between 11-24 and 11-28 (`git log --numstat`), a whole typer written and thrown away in five days. unify-typers  
  (183716f2e) deleted it and listed eight groups of tests it left red.  
- After unification the typer still types Nodes with its own tables (class TypeTerms, type_notation.wap:158: terms,  
  places, declared, names, shared, narrows, functions, conditions and more), and terms.wap (944 lines) then translates  
  the typed Nodes into kernel Terms (`term_of`, `instances_entered`). A subtype is a Node condition and a kernel  
  declaration `<word>holds` (terms.wap:944) kept in step by hand; 8a41cb112 ("a subtype is keyed by its condition as  
  written, so a declaration read before and after lowering ... is one type") is that seam failing.  
- The five analyze files the plan deletes (coc-plan.md 5.3: letters, fits, conditions, matching, dispatch, 983 lines)  
  are all still there and larger: 341 + 362 + 211 + 231 + 338 = 1,483.  
- LCF was the stated rule ("the kernel never re-checks a finished term", coc-plan.md section 2). In practice the  
  elaborator builds terms freely and the kernel checks each declaration whole, and a function it cannot translate  
  silently becomes an axiom (notes/coc-unify-axioms.md "The general home"), so "typed" and "known to the kernel" are  
  two different sets that the census has to count separately.  

### 2.3 Scope: nine features at once, on a moving compiler  

- The request was the full list (coc-plan.md section 1: universes, mutual and nested inductives, quotients, K,  
  eta, proof irrelevance). All of K1 to K6 were built before one program needed quotients or nested recursion; the  
  uses that arrived were `char`, `nat`, i64 and counting loops, which need subset types, computing and linear  
  arithmetic.  
- 39 step notes (notes/coc-*.md, 6,500 lines) and a 1,806-line plan in ten days; the plan's own cost table  
  (coc-plan.md "What each open step costs now") lists 36 open steps. wap/kernel has 230 commits, 73 of them on  
  11-28; kernel 6,289 lines added for 3,634 standing, prove 6,211 added for 3,083 standing.  
- Size against the plan (coc-plan.md 5.3, target 16,891 lines): core 15,497 (target 11,123 for reader, typing, emit  
  and rest), kernel 3,634 (target 2,553), types 2,399, sugar 464: about 22,000 with compiler.wap and nodes.wap,  
  30% over, with the provers' 3,083 outside the count.  
- "A small language first" (coc-plan.md:1633) let theory steps park forms and leave reds: test/reds.txt had 837  
  lines before unify-typers and has 1,199 now, 384 of them naming theory, law, proof, verify, subtype or quotient.  
- Built and dropped: the second checker and its JSON export, 1,339 lines parked the day unify-typers landed  
  (3ce965be0), replaced by 166 lines writing Lean source (wap/prove/lean.wap); int in three cases, then  
  two, with a mixed state where "every compile failed" (2d2d1a45c); the provers as a compiled module, landed and  
  backed out the same day for +0.5% (669b30413, 4e2681808, four reverts); a soundness fix for refused laws reverted  
  (d110dd747).  

### 2.4 Wrong layer  

- **Proofs written as term builders.** counting.wap, equality.wap, logic.wap and prove/integers/*.wap  
  build each theorem's proof term by wap code (`theorem_declared(b.e, NAME, [], binders, motive(v), induced(...))`,  
  notes/kernel-length.md "Copies"). The plan's layer 3 was "the vocabulary in plain wap ... whatever they define or  
  prove passes the kernel" (coc-plan.md section 2). About 1,600 lines of proofs are compiler code because the surface  
  could not state them when they were needed.  
- **The kernel holds library.** "No library word" (notes/theory.md "Rules every file keeps") stands beside `·count`,  
  `·at_most`, int's meanings and the difference function in wap/kernel/counting.wap, declared with a `·` mark so  
  programs cannot name them.  
- **Termination proofs live in core** (wap/core/analyze/loops.wap, recursion.wap 310, courses.wap 160): core, which  
  "knows no library word by name", names BELOW, NOT_ABOVE, SUBTRACTED and SUM (loops.wap:31, :50, :102-103).  
- **Effects are a second walker** (effects.wap, 421 lines) that knows nothing of the kernel's view. Its rule that a  
  subtype's condition may only compute (effects.wap:26-28, :404-410, from eb9107946) refused a module's constant  
  read in a condition as FFI: the walker sees a foreign name, the kernel would have seen a value.  

### 2.5 Two arithmetics  

- int is exact and unbounded by decision (coc-plan.md:1664). The kernel's shortcuts stop at i64:  
  numbers.wap:245-249 returns ø past WHOLE_LARGEST and falls back to magnitude; compute.wap:77 refuses a host row  
  whose result passes i64 (ROW_OVERFLOW). The plan contradicts itself on it: 5.3 "the kernel has no unbounded  
  arithmetic" (:407), 6.7 "i64 with an overflow check" (:576), 13 "unbounded counts live in the kernel" (:1678), and  
  kernel/magnitude.wap (123 lines) plus `Large` (terms.wap:103) are there.  
- The trust table says so itself: a host row "computes what the meaning does, below the wrap" (notes/theory.md "The  
  run trust base"). So the kernel proves about exact int, the build runs wrapping i64, and `past_word` exists to keep  
  the run check where they part. i64's sums are three axioms (words.wap:25-27): what the machine does is believed, not  
  derived.  

### 2.6 Process  

- Workers landed unbuilt code and said so in the commit ("(UNBUILT)" 3bdddb05a, "GUESS: not built" 3ce965be0); with  
  one heavy job on the machine, a theory step's cost was learned after it landed, by bisect (1f088e1c4's body).  
- Batched stacks (fd231fb81 "the theory stack", 63 new reds in 82117fbcd) made each regression a hunt.  
- The trust claim is thinner than the plan states: the kernel is 3.6k lines of a language whose compiler changed  
  under it daily, compiled by itself (coc-plan.md 10.2), with one outside check, a Lean test over small programs that  
  leaves out every declaration holding a text literal (notes/theory.md:310).  

## 3. What we learned: rules to keep  

1. **A small kernel with Lean's rules is affordable and right.** One rule set with a model and outside checkers  
   (coc-plan.md 13, last paragraph). Keep terms carrying their hash, `same` over `==`, counted steps, refusals that  
   name their rule (notes/theory.md "Rules every file keeps", "Costs").  
2. **Untrusted provers, checked terms.** A wrong prover proves nothing (prove/prove.wap:1-4). Holes as  
   closed functions of their binders (notes/elaborate.md) is the one elaboration idea that needed no rework.  
3. **Compile decides only what computing decides.** A closed obligation under a small budget (`5 as nat`,  
   terms.wap:926) earns its place on every compile. Anything with a free variable is a run check until someone asks  
   for proof.  
4. **Proof search never changes what a build means.** An effect, an overload or a refusal that depends on whether a  
   prover found something makes the compile as slow and as unpredictable as the prover.  
5. **One arithmetic.** The kernel's numbers are the language's numbers from the first day, exact at any size; a machine  
   word is a representation chosen after typing, never a refinement checked at each use.  
6. **One type representation.** Either the typer's types are kernel terms or the kernel is a library beside the  
   typer. Translating after typing gives two typers and a seam.  
7. **Vocabulary and its proofs are source in the surface language**, checked once and carried compiled (the decision  
   "a checked library carried once", coc-plan.md 13). If the surface cannot state a proof yet, the proof waits; it is  
   not written as compiler code.  
8. **Lean source as the export format** beat an own second checker by 1,339 lines to 166.  
9. **A speed gate that theory steps cannot waive.** Measure each step on its branch against a same-seed pair before  
   it lands; "no limits" bought a factor of 3.7.  
10. **Build by demand.** A kernel feature enters when a program in samples/ or the wiki needs it; quotients, nested  
    inductives and universe polymorphism could have followed subtypes and laws by months.  

## 4. From scratch  

Principle: the compile path holds an evaluator; proving is a command with a cache.  

| component | holds | trusted | runs | lines |  
|---|---|---|---|---|  
| **kernel** (wap/kernel) | terms, levels, environment, compute, equal, typing, inductive blocks, recursors; exact numerals of any size as the one literal arithmetic | yes | library, called by the two below | about 2,000 (today's nine files are 2,039) |  
| **typer** (core/analyze) | one typer whose types are kernel terms; a pure function's body is its term as it is typed, not translated afterwards; subset types as one declaration whose condition is a term the emitter lowers | no | every compile | today's analyze less the Node-side tables and terms.wap's translation: about 6,500 against 8,072 |  
| **obligations** | each use of a subtype: closed ones computed under a budget, yes drops the check, no refuses; open ones recorded with their statement and kept as run checks | no | every compile | about 100 |  
| **effects** | read off the typed term; a `while` and a non-structural recursion are Div unless a certificate says otherwise; structural recursion accepted by the typer's own match-to-recursor reading | no | every compile | about 300 |  
| **checked library** | nat, int, list, Equal, the logic, int's laws: wap source with laws and proofs, checked when the types module is built, carried as declarations | checked once | at seed or module build | source in wap/types, no compiler lines |  
| **verify** (prove) | the door; provers (computing, facts, rewriting, cases, induction); goals; verdicts | no | `wap verify` only | about 1,500 |  
| **arithmetic** | linear arithmetic over int | no | `wap verify` only | Lean's `omega` through the bridge below, or today's linear.wap (463) |  
| **certificates** | per declaration: a hash of its statement and of what it rests on, the verdict, who judged it | - | written by verify, read by compile | about 150 |  
| **Lean bridge** | export of the environment as Lean source; optional import of proof terms (notes/OLD/lean-import.md) | Lean's kernel | verify --lean, CI | 170 export, 400 to 700 import |  

Data flow:  

```
compile:  source → reader → typer (kernel terms; closed obligations computed) → effects → emit
                               ↑ reads certificates: a proved obligation loses its run check, a proved measure its Div
verify:   the same front → open obligations, laws, measures → provers → proof terms → kernel checks → certificates
verify --lean:  the environment and the goals as Lean source → Lean → certificates marked "Lean <version>"
```

Boundaries that differ from today:  

- The compiler binary links no prover. compiler.wap:79 goes; `--proved` (compiler.wap:63-64, :142-144) already is  
  the certificate door in small and becomes the only way a proof reaches a build.  
- A build's meaning does not depend on verify having run: without certificates checks stay and loops are Div. With  
  them the same program is faster and purer, and a stale certificate (hash mismatch) is ignored loudly.  
- core_environment declares nothing a program did not ask for: Equal, the logic, products and quotients come from  
  the checked library when a declaration names them.  
- No `·` words: the kernel's count is the library's nat bound by the `numbers` statement (which the kernel already  
  has, numbers.wap), and int is library source over it.  
- Machine words: the emitter picks i64 where the typer's range fact allows, else the big number; `i64` the type is  
  a declared wrapping type with its operations defined by `wrapped`, so its laws are theorems, not axioms.  
- Kernel features arrive by demand: K1 to K4 first (functions, inductives, numbers, structures); quotients, nested  
  types and universe polymorphism each with the first library file that uses them.  

Rough size: 2,000 trusted, about 400 added to the compile path outside the typer, about 2,300 on demand; against  
today's 3,634 kernel + 3,083 provers + about 1,600 of terms.wap, loops.wap, recursion.wap and courses.wap on the  
compile path.  

## 5. Lean only?  

The question: drop wap's kernel and provers, write obligations and terms out for Lean, and believe what Lean says.  

**What it gains**  
- Trust. Lean's kernel has independent re-implementations and a decade of use; wap's is ten days old and compiled by  
  itself. Lean is already the more credible judge of the two.  
- Automation for free: `omega`, `simp`, `decide`, `induction`, Mathlib. linear.wap and integers/ (1,500 lines) exist  
  to do a fraction of `omega`.  
- Deleted code, if complete: the 3,083 lines of provers, and of the kernel everything but what the typer needs.  

**What it costs**  
- A toolchain. Lean 4 is several hundred MB, Mathlib several GB with its cache; neither runs in the playground's  
  wasm. "wap builds and runs with no Lean install" (coc-plan.md section 1, condition 2) ends for anyone who wants a  
  verdict.  
- Latency. A Lean process start is a large fraction of a second before any import, seconds with Mathlib, against a  
  350 ms warm compile (coc-plan.md 10.5). Tolerable for `wap verify`, impossible per compile. (Estimates, not  
  measured here.)  
- The translation becomes the trust base. Lean checks what was exported, not what runs: int to Int, i64 to Int64,  
  texts, effects, erasure. That gap exists today (notes/theory.md "The run trust base") and Lean does not close it.  
- The hard part stays. Turning wap functions, matches, loops and measures into terms is the elaborator, and it is  
  needed whoever checks the result. Exporting Lean surface syntax instead (`def` with patterns, `termination_by`)  
  hands that work to Lean's elaborator but ties wap to Lean's surface, which changes between releases, and errors  
  come back about generated code.  
- What users write. Either wap's `by f, g` steps mapped onto tactics (thin and leaky) or Lean text inside wap  
  programs (two languages, against "nothing of Lean itself is used", coc-plan.md:29).  
- It cannot serve the typer. `char` as `text where #it == 1`, `vector(int, n + 1)`, a closed obligation: these need  
  terms compared by computing inside the compile. That evaluator is most of the kernel's 2,000 lines, so "Lean only"  
  deletes the provers but not the kernel.  

**Partial options**  

| option | wap keeps | Lean does | cost |  
|---|---|---|---|  
| A. today | kernel, provers, everything | checks a test's export | no dependency; all the cost of section 2 |  
| B. Lean as judge of record | kernel as the typer's evaluator, provers for small goals | re-checks every exported environment in CI and on `verify --lean`; a mismatch is a kernel bug | Lean on CI machines only; export must cover texts |  
| C. Lean as prover | kernel, the cheap provers | finds proofs (`omega`, `simp`) for goals wap's provers give up on; the verdict is cached as a certificate, or the term comes back through lean4export and wap's kernel checks it (notes/OLD/lean-import.md) | Lean where proofs are made; 400 to 700 lines of import; linear.wap and integers/ can go |  
| D. Lean only | the typer's evaluator, untrusted | every law, obligation and measure | Lean for every verdict; no proofs in the playground; wap's own laws about int become Lean's |  

**Recommendation.** Not D: it gives up proofs wherever Lean is absent and still needs the evaluator. Take B now and C  
next. B is nearly free (lean.wap and test_lean_export.wap exist; widen the export to texts and run it over the whole  
types module nightly) and turns the weakest claim, "only the kernel is trusted", into a checked one. C replaces the  
1,500 lines of hand-built arithmetic with Lean's and brings Mathlib, with certificates so that neither a compile nor  
a plain `wap verify` needs Lean: without it, such laws read Tested, as an unproved law does today. int already has  
Lean's shape for exactly this (notes/OLD/unify-provers.md, opening). In both, the first step is the one section 4 asks  
for anyway: take proving off the compile path.  

## Open points for the owner  

- Whether Div may differ between a build with certificates and one without (section 4), or whether counting loops  
  keep a syntactic rule in the typer so a plain build calls them ending.  
- The arithmetic row past i64: with exact numerals in the kernel, compute.wap:77's refusal and terms.wap `past_word`  
  both go; the user's approval of big literals covers the literals, the rows need the same word.  
- origin/exact-int-1d's two perf commits (e66b805dc, 6126bfae2) are workarounds for i64 being a refinement checked  
  at each use; they are worth landing, and worth removing once i64 is a declared type.  
