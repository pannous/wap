# Red-line triage, 12-18  

Source: test/reds.txt on main (1176 lines in 187 files) against a whole-suite cloud run of main 8709aa7 (3966 ✓, 1002 ✗), each group probed on the Mac. Details per batch follow below (parts A–E, A = theory/proof files).  

## Counts  

| batch | lines | easy | medium | hard | stale (green now) | held |  
|---|---|---|---|---|---|---|  
| A theory/proof | 348 | 38 | 161 | 126 | 23 | |  
| B | 207 | 27 | 131 | 31 | 18 | |  
| C | 206 | 26 | 123 | 15 | 42 | |  
| D | 207 | 40 | 92 | 31 | 31 | 13 matching (sprint-b) |  
| E | 208 | 36 | 114 | 26 | 30 | 2 variants (sprint-b) |  
| **all** | **1176** | **167** | **621** | **229** | **144** | **15** |  

Of the 167 easy lines, about 60 are tests that look wrong (retired words, wrong expected spelling, a test's own variable shadowing a word): those are listed for the user, not fixed here (see "Test looks wrong").  

## Easy groups, in order  

1. **Stale reds.txt lines (144):** green in the cloud and on the Mac; out of reds.txt after a Mac run confirms each file ([Darwin] lines judged on the Mac). Also: switch's `describe(v)` line twice ([Darwin] + [Linux] → untagged), test_traits' [Darwin] line red on Linux too, two test_meta lines that name no check.  
2. **Harness, refusal with no line (≈35 hidden lines):** a refusal naming no program line (inside a library or no place) ends a whole `_wanted` file; hides 15 test_trait_wanted, 3 test_optional_wanted, 16 test_type_wanted, 1 test_subtype_wanted. Fix in test/wap/scripted.wap `wanted_ran` (drop the statement by bisecting) or make the refusal name the program's call site.  
3. **Harness, `use "check.wap"` (3 files):** test_strict_wanted, test_pattern_matching_wanted, test_meta_wanted stop at line 2; run.sh copies check.wap into test/, not beside the program. Fix the harness copy (turns up ~40 real pattern-matching reds).  
4. **Certificates notice in compared output (5):** `wap verify` prints "certificates: … not signed / kernel changed" into test output (proof_refusals_wanted 4, test_native 1); likely gone with 1a1234af0 — recheck.  
5. **`var` / `final` declaration keywords (5):** test_constant_wanted 3, test_final_wanted 2: a rule beside `let`/`const` in wap/sugar/definitions.wap.  
6. **`↑` / `↓` (4):** operator rows without definitions (test_operator_wanted 2, test_number_wanted 2): plain wap in wap/types.  
7. **`??` aliases (4):** `default`, `otherwise`, `failing`, `except`, `rescue` (test_errors_wanted).  
8. **NO-SHOW final value (4):** a run ending on an optional, a task or a class holding a function stops at its end (test_cli_wanted, test_thread_wanted …): a show overload in the library.  
9. **`i32` (4):** an int refinement beside i64 in wap/types (test_conversion_wanted 2, test_words_wanted 1, +1).  
10. **keyword spellings (9):** `is greater than` / `is at least` / `is an` rules (3), `div` / `nand` / `contains` as infix operator words (3), truth glyphs ✅ ❌ ⊤ ✓ as aliases of yes/no (3) (test_keyword_wanted).  

Then, one or two lines each, all plain wap / library: `clone`, `letters(t)`, `random(xs)`, `warn(text)`, `twice`/`thrice`, `exec(text, text)`, `log(x, base)`, `+(text, T)`, `text#2 = char` (set), `for v in channel`, constructor aliases + `new`, `===` calling the class's `==` (wap/types/prelude.wap:280), `~` via `similar`, `.*` on two numbers, a `word` parameter keeping a text's quotes (lib/version.wap), `xs#(range)`, negative index from the end, `block` parameter typed block, prefix `&f`, `?:` row, `dir` of an instance, Range shown as written, Kotlin/Java type aliases, `init` with untyped parameters (sugar/records.wap:42), an optional field defaulting to ø, `x.f!`, `cpu { … }`, `wap format` dropping `ø` and `xs#(#xs)` parentheses, `wap format <file>` leaving a file unchanged, guardrail rows in notes/agents/wap-owner.md.  

## Wrong values instead of refusals (refuse, never guess) — first among medium  

- `def f(): global x; x*x` crashes the compiler ("this list has no item at this place").  
- `x: i64 = 2^70` gives 0; `(2^63) as i64` wraps (ints wrap at 64 bits: 13 lines share this).  
- `print(sq 2 == 4)` with an untyped `sq` prints 0.  
- bare `xs.sort!` is a silent no-op; `channel "chat"` becomes a list; `"./a.txt" is path` answers yes with no `path` defined; a subtype's own `text()` is skipped when it joins a text.  
- an int division gives a float instead of an exact fraction (6 lines).  

## Big medium/hard families  

- theory/proof (wap-finish): accepted where a refusal is wanted (43), no proof stays Untested (21), kernel rejects typing's term for refl (17), recursors, Even, quotients, finite ∀, effects.  
- a block assigning a main-level variable is refused without `global` (14) — the wiki disagrees with itself (block.md, signal.md vs charged.md §3): interviewer.  
- functions broadcasting over a list (11); `type of` a function prints `function` (9); `Name[1](…)` read as a list item (7); `not` of a Prop picks bool's `not` (6); test_python `value[key]` on an `any` narrowed to a map (8).  
- test/wap/test_samples.sh is one line for ~130 failing samples: split per sample.  

## Test looks wrong (candidates for the user; never edited to go green)  

- retired theory prelude words (Unit, Not, Subset, int.of_nat, pure) in 6 theory lines; `nat` expected for a numeral (3); `bool.yes` (3); enum cases named yes/no (4); `And`/`Or` without `use logic` (5); `Stack(nat)` vs `Stack<nat>`; `said_of` where `elaborated` is meant (3); test_proposition_page compares a Type to a text (2).  
- test_graphs: 5 lines expect single-quoted one-character texts (wiki/char.md: double quotes).  
- test_truthiness names a variable `absent` (an alias of ø); test_subtype expects `true` (a bool prints yes); test_switch_wanted's own `i = 0` makes `i: int` read two ways; test_signal watches plain variables where the wiki writes `signal(0)`.  
- test_universe_refusals_wanted: a plain build refuses both, in the typer's words; test_fast_ints_wanted expects a law checked at run time in a plain build.  
- conflicts: test_theory_elaborate_wanted "a pattern inside a pattern is refused" vs test_theory_elaborate "computes"; test_effects: a list-building function Allocation vs Pure.  
- full lists in each part's "Unpinned or edge cases".  

## Duplicates (user grant: removable, one commit each)  

- test_unit_wanted "as picks the unit shown" = test_units_wanted:5–6 (both red: keep one).  
- test_keyword_wanted "whenever wx>1 {hits+=1}" and "hits" = test_signal_wanted:6, :11; "warn \"careful\"" = wap/test_warning_wanted:5–6.  
- test_type_wanted "dot(a: vector(number, n), …)", "one-letter names are found from the arguments", "a parameter's type names the parameter before it" = test_subtype_wanted:31–35 (green).  
- test_functions_wanted "total(xs: numbers) := sum(xs)", "more arguments than parameters gather…" = test_argument_wanted:6–7.  
- test_subtype_wanted "a subtype may give its own text" = test_alias_wanted:9.  
- test_theory_elaborate_wanted "a call that nothing tells the letter of says which" = wap/test_theory_elaborate.wap:59.  
- test_quotient_wanted "i64 wraps around" = test_number_wanted:35.  
- test_try_wanted "assert … else raises its text" = test_errors_wanted:13; test_block_wanted "a block runs by a call" = test_variable_wanted:17–20.  

## Environment (cloud only, green on the Mac)  

no network (earthquakes, world, wikipedia), no SDL3 (sound), no headless Chrome (playground), no `#embed` in the cloud's C compiler (native).  

## Held by wap-sprint-b  

test_matching_wanted.wap (13), test_variants_wanted.wap (2).  


---  

# Red-line triage, batch A (theory and proof files)  

Source: data/sprint/reds/rows.tsv (whole-suite cloud run of main, 2026-12-18). Probes: data/sprint/reds/probes/ (door probes run  
wap/prove/verify.wasm --tree, as scripted.wap elaborated/verified do; program probes via data/sprint/probe.sh).  
[Linux]/[Darwin] twins of one line are counted as rows (two reds.txt lines), not duplicates.  
Held by wap-sprint-b: none in this batch (test_variants_wanted.wap and test_matching_wanted.wap are not listed in batch-A.txt).  

## The easy ones first (61 lines)  

- 23 green now (✓ in the cloud run, two re-probed green locally): stale reds.txt lines; the 2 in _wanted files  
  (proof_refusals_wanted "a wrong proof is refused", subtypes_wanted "a value narrowed by an if statement …") can move out of _wanted.  
- 4 certs: `wap verify` puts a certificates notice in the compared output (Linux: "certificates: … 291 kernel changed",  
  Darwin: "the 135 certificate files … are not signed"); wap/prove/certificates.wap lookups_said and the seed's  
  certificates: refresh and sign them with the seed (scripts/refresh-seed.sh), or keep notices out of verdicts_said.  
- 4 yes/no case names (BOOL `enum Truth { no, yes }`, `enum True: Prop { yes }`): test rewrite; probed, `other` computes with `intro`.  
- 3 `bool.yes`/`bool.no` and 6 retired theory-prelude words (Unit, Not, Subset, int.of_nat, pure): test rewrites.  
- 3 `nat` expected for a numeral: numerals are int; 1 Stack(nat) expected where show.wap and wiki/type.md write Stack<nat>.  
- 5 And/Or named without `use logic` (connectives moved to lib/logic): test adds the use; probed, then found.  
- 3 test_theory.wap level lines read `said_of`, which now prints `num: Axiom`; `elaborated` drops it.  
- 2 wordings ("is a Stack<nat>" vs "this gives Stack<nat>"; "this name" vs the name), 1 `each` redefined, 2 test_proposition_page  
  (compares `type of` to a text, so the file does not compile).  
- 1 `Side 181 2:6`: core/type_notation.wap type_text shows a shared-name record by its key (file number); a one-line decision.  
- guardrails: 1 stale allowlist count to lower, 2 rails need notes/agents/wap-owner.md rows (68 in-tree, 16 one-owner files).  

Near-easy (medium, small): `not` of a Prop picks the prelude's untyped bool `not(x)` over `not(p: Prop)` (6 lines,  
wap/types/prelude.wap:169-171, overload choice); `type of` a function prints `function` (9 lines, type_text FUNCTION_WORD);  
`Name[1](…)` read as an item (7 lines); `by` cannot see laws/types/prelude.wap (3 lines, prove/laws.wap).  

## wap/test_theory_elaborate.wap (69)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_elaborate.wap | 16 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a call no declaration of its operator fits is refused |  
| test_theory_elaborate.wap | 10 | green in today's cloud run (✓) and in a local probe: a stale test/reds.txt line | easy: drop the reds.txt line | - | - | a function a call gives, called, computes |  
| test_theory_elaborate.wap | 5 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a match takes apart one of two enums that name each other |  
| test_theory_elaborate.wap | 4 | the test's enum names a case yes or no, which reads as a value and names no definition (logic's Decidable was renamed is_true/is_false for this) | easy: test rewrite, cases renamed (probe: `other` computes with intro) | - | enum.md | `other` stands for the cases left out |  
| test_theory_elaborate.wap | 4 | a law reading a top-level value proves nothing by refl: the kernel only assumes the value (s, carrier), so it cannot compute it | hard | wap-finish | type.md "Optional values and unions", law.md | a call on a union of a bool takes the bool's declaration |  
| test_theory_elaborate.wap | 4 | the typing stage refuses kernel spellings the test writes: a type argument given explicitly (list.item(nat, …), count(nat, …), g(nat, 0)) or an equation between types ((nat or nat) == nat) | hard | wap-finish | type.md | a count is a number |  
| test_theory_elaborate.wap | 4 | the test matches `any` by the cases of the retired theory prelude's enum any (empty, truth, number, words, items); any is the language's dynamic type now | hard (a language decision: how a match takes apart an any) | wap-finish | type.md (any holds every value; no case names) | any holds a list of anys |  
| test_theory_elaborate.wap | 3 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a call no declaration fits names why each does not, a refusal inside an argument included |  
| test_theory_elaborate.wap | 3 | an enum whose case holds a function-typed proposition (Decidable's is_false(h: Not(p))) is not lowered: wap does not lower this form | hard | wap-finish | proposition.md | a choice by a bool computes |  
| test_theory_elaborate.wap | 3 | other theory forms: a program's own Equal at one argument, a class built as Point.Point, shift's refl with a hole, a law named by its statement prints no verdict, a proof equal to another, a choice by comparison | hard | wap-finish | universe.md, proof.md | a class is an enum of one case |  
| test_theory_elaborate.wap | 2 | a function value given where an arrow type is wanted is typed `function` and refused: this gives function, the function says it gives Type -> Type | medium | wap-finish | universe.md, proposition.md | a function's binder takes its type from the one wanted |  
| test_theory_elaborate.wap | 2 | a pattern inside a pattern does not compute (its functions are not typed before the result is read) | hard | wap-finish | enum.md | a pattern inside a pattern computes |  
| test_theory_elaborate.wap | 2 | a lowercase one-letter name in a declaration's types (n, k) is not taken as an implicit letter: nothing defines n | medium | wap-finish | type.md (a one-letter name nothing defines) | a proof by cases on its subject |  
| test_theory_elaborate.wap | 2 | a family whose case's index names a letter (Even.step(e: Even(n)): Even(successor(successor(n)))) is refused where a proof calls it: no Even takes (Even(nat.zero)) | hard | wap-finish | proof.md "By induction" | a proof by induction |  
| test_theory_elaborate.wap | 1 | the test names a word of the retired theory prelude (Unit, Not, Subset, int.of_nat, pure) that no library declares | easy: test rewrite to the language's words (may then meet a hard group) | - | none | a call on a union has the type its declarations give |  
| test_theory_elaborate.wap | 1 | a recursor called with its parameters and motives written (nat.recursor(motive, …), Stack.recursor(T, …)) is not found: no recursor takes (Type) | hard | wap-finish | enum.md "The recursor" | a recursor called takes its motive from the type wanted |  
| test_theory_elaborate.wap | 1 | a refusal's wording differs from the test's ('this gives Stack<nat>' vs 'is a Stack<nat>'; 'nothing defines add_zreo' vs 'nothing defines this name') | easy: test text (or one message line) | - | none | a refusal shows a list type as a program writes it, Stack<nat> |  
| test_theory_elaborate.wap | 1 | the test expects Stack(nat); kernel/show.wap writes a type former applied as Stack<nat>, as wiki/type.md does | easy: test stale | - | type.md | an enum's parameter is found from its cases |  
| test_theory_elaborate.wap | 1 | a type whose name another module declares too is shown by its key with a file number, `Side 181 2:6` | easy (decision): core/type_notation.wap type_text shows TYPES.shared words by word_key; `type of` wants the name | - | none (notes/theory.md) | two modules that each declare the same name are both accepted |  

## wap/test_theory_verify.wap (42)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_verify.wap | 10 | green in today's cloud run (✓) and in a local probe: a stale test/reds.txt line | easy: drop the reds.txt line | - | - | a law computes a generic function called at an optional type |  
| test_theory_verify.wap | 8 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | a broken law shows its counterexample |  
| test_theory_verify.wap | 5 | a proof's rests-on list or a refused-function count is wrong (misses an axiom, names a refused callee 0 times, a run law proved from its list) | medium | wap-finish | proof.md "What a proof rests on" | a proof that uses an axiom is Proved and names what it rests on |  
| test_theory_verify.wap | 5 | proof forms not read: a by in a let, a by over And without use logic, a proof that is a function (Fn (h) h), assume … then not not p | hard | wap-finish | proof.md | a proposition implies itself by the function giving its proof |  
| test_theory_verify.wap | 4 | the int laws wiki/proof.md names for `by` and chain (add_zero, add_commutes, add_commutative, equal_congruent) are declared nowhere a program sees; `chain` is not lowered | medium: laws + proofs in laws/types/prelude.wap, chain lowering | wap-finish | proof.md "By steps", "By a chain of steps" | a law is proved by rewriting both sides with earlier laws that shrink them |  
| test_theory_verify.wap | 3 | a `by` cannot name the language's own laws: laws/types/prelude.wap (euclidean_identity, remainder_*) is not found by `by`, and a `by` naming a lib law (and_swap) gives the kernel no term | medium: wap/prove/laws.wap laws_used / unproved_refused (the key a laws/ module's law gets) | wap-finish | proof.md "By a library law" | a dividend is its Euclidean quotient times the divisor plus its remainder |  
| test_theory_verify.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a law rebuilding a class that extends a number is not proved |  
| test_theory_verify.wap | 2 | a family whose case's index names a letter (Even.step(e: Even(n)): Even(successor(successor(n)))) is refused where a proof calls it: no Even takes (Even(nat.zero)) | hard | wap-finish | proof.md "By induction" | a law with its proof is Proved |  
| test_theory_verify.wap | 1 | truncated_quotient lives in wap/types/floats.wap, which a program must `use` though it is part of the types module | medium (or test adds use floats) | wap-finish | Footguns.md | a dividend is its truncated quotient times the divisor plus its remainder |  
| test_theory_verify.wap | 1 | a refusal's wording differs from the test's ('this gives Stack<nat>' vs 'is a Stack<nat>'; 'nothing defines add_zreo' vs 'nothing defines this name') | easy: test text (or one message line) | - | none | a law whose by is refused is no axiom another law rests on |  
| test_theory_verify.wap | 1 | a function value given where an arrow type is wanted is typed `function` and refused: this gives function, the function says it gives Type -> Type | medium | wap-finish | universe.md, proposition.md | a bool implies itself by the function giving its proof |  

## test_proof_wanted.wap (27)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_proof_wanted.wap | 8 | a law over every value of a finite type or class, `∀ Z5: …`, is not lowered, nor a class whose fields are of it | hard | wap-finish | proposition.md, decidability.md | a for over a type without a name binds it |  
| test_proof_wanted.wap | 5 | the int laws wiki/proof.md names for `by` and chain (add_zero, add_commutes, add_commutative, equal_congruent) are declared nowhere a program sees; `chain` is not lowered | medium: laws + proofs in laws/types/prelude.wap, chain lowering | wap-finish | proof.md "By steps", "By a chain of steps" | a chain of steps proves its statement, each step by its own law |  
| test_proof_wanted.wap | 3 | a lowercase one-letter name in a declaration's types (n, k) is not taken as an implicit letter: nothing defines n | medium | wap-finish | type.md (a one-letter name nothing defines) | a call's proof may name a letter its arguments' types give |  
| test_proof_wanted.wap | 3 | a family indexed by an int sum (Even(n + 2)): step's values give one letter two types | hard | wap-finish | proof.md | a law's proof is a function giving a proof for each value |  
| test_proof_wanted.wap | 2 | proof forms not read: a by in a let, a by over And without use logic, a proof that is a function (Fn (h) h), assume … then not not p | hard | wap-finish | proof.md | a by in a let proves the statement its name is declared |  
| test_proof_wanted.wap | 2 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a law calling a function of a case's shape with a value of that case is proved by refl |  
| test_proof_wanted.wap | 1 | a recursor called with its parameters and motives written (nat.recursor(motive, …), Stack.recursor(T, …)) is not found: no recursor takes (Type) | hard | wap-finish | enum.md "The recursor" | a recursor called through its type is that type's, with another enum's in scope |  
| test_proof_wanted.wap | 1 | `axioms of X` where X's own declaration failed to compile: X names no definition | hard (follows its law's group) | wap-finish | proof.md | an i64 law proved through i64_add_wraps without a `by` |  
| test_proof_wanted.wap | 1 | the test names And/Or without `use logic`; the connectives moved to the opt-in lib/logic | easy: test adds `use logic` (probe: with it And/Or are found) | - | proposition.md | law swapped(a: Prop, b: Prop, h: And(a, b)): And(b, a) := by and_swap |  
| test_proof_wanted.wap | 1 | the file's own 'compiled and ran' line: it runs once every statement above compiles | hard (follows the groups above) | - | - | test_proof_wanted.wap compiled and ran |  

## wap/test_proof_refusals_wanted.wap (16)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_proof_refusals_wanted.wap | 4 | a family indexed by an int sum (Even(n + 2)): step's values give one letter two types | hard | wap-finish | proof.md | wap verify: a law with its proof is Proved |  
| test_proof_refusals_wanted.wap | 4 | `wap verify` prints a certificates notice into the output the check compares: 'certificates: … kernel changed' (Linux, stale certificate hashes) and 'not signed by the key' (Darwin) | easy: certificates refreshed and signed with the seed (scripts/refresh-seed.sh), or the notice kept out of the compared stream (test/wap/scripted.wap verdicts_said) | - | law.md | wap verify: an unproven law shows as Unproven |  
| test_proof_refusals_wanted.wap | 3 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | wap verify: a by in a recursive proof's arm is answered |  
| test_proof_refusals_wanted.wap | 1 | the int laws wiki/proof.md names for `by` and chain (add_zero, add_commutes, add_commutative, equal_congruent) are declared nowhere a program sees; `chain` is not lowered | medium: laws + proofs in laws/types/prelude.wap, chain lowering | wap-finish | proof.md "By steps", "By a chain of steps" | a theorem proved by a chain of steps is Proved |  
| test_proof_refusals_wanted.wap | 1 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a match that misses a case proves nothing |  
| test_proof_refusals_wanted.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a tested law proves nothing |  
| test_proof_refusals_wanted.wap | 1 | green in today's cloud run (✓) and in a local probe: a stale test/reds.txt line | easy: drop the reds.txt line | - | - | a wrong proof is refused |  
| test_proof_refusals_wanted.wap | 1 | a law over every value of a finite type or class, `∀ Z5: …`, is not lowered, nor a class whose fields are of it | hard | wap-finish | proposition.md, decidability.md | an axiom is reported |  

## wap/test_effects_refusals_wanted.wap (15)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_effects_refusals_wanted.wap | 4 | `emit name` of an event no declaration names is refused as unknown; an unhandled emit neither warns nor refuses | medium | - | effect.md | a function names the events it emits |  
| test_effects_refusals_wanted.wap | 4 | effects of names the used library's effects (State, Fail, Div, FFI) beyond the one the test expects; sin is Fail | medium | - | effect.md | a function of a C library brought in with use is FFI |  
| test_effects_refusals_wanted.wap | 2 | an effect the test expects is not reported (a list literal's Allocation; no Pure past an unknown function value) | medium | - | effect.md | a function value it is given is called with effects nothing knows: no Pure is claimed past it |  
| test_effects_refusals_wanted.wap | 2 | a recursion on n ÷ 2 under a guard, or one @decreasing names, is not proved to end: Div | medium | wap-finish | effect.md | a recursion on a number divided by 2 under a guard ends |  
| test_effects_refusals_wanted.wap | 1 | the test defines `each`, which every program has with these types already | easy: test renames its function (may then meet the condition feature) | - | none | a block parameter's condition reads the list before it |  
| test_effects_refusals_wanted.wap | 1 | `i += 1` on an i32 gives int: the name holds i32 | medium | wap-memory | number.md | a while stepping a machine word may wrap and run on: Div |  
| test_effects_refusals_wanted.wap | 1 | no library word interpret(code: text) | medium (an evaluator in a library) | - | effect.md | running code given at run time is Eval |  

## test_quotient_wanted.wap (16)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_quotient_wanted.wap | 10 | `type rational = quotient(fraction, same_value)` names no type: a quotient spelled as a call is no type, so the file stops (types/quotients.wap line 9 too) and its checks never run | hard | wap-finish | quotient.md | a lifted function gives one answer for joined values |  
| test_quotient_wanted.wap | 4 | quotient laws are not stated or proved (quotient_sound unknown in the program; lift's statement computed; == between functions; .induct) | hard | wap-finish | quotient.md | a bool relation's quotient is the one its joined proposition makes |  
| test_quotient_wanted.wap | 2 | set([1, 2, 2]) is read as set's type parameter: set's T is a type, and this is a value | medium | wap-memory | quotient.md | a set is a list up to order and repeats |  

## wap/test_theory_subtypes_wanted.wap (12)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_subtypes_wanted.wap | 5 | the function kinds ↣ ↠ ⤖ ≃ are not read (-> writes a function type; nothing defines ⤖, ≃), and an injection is not checked | medium | wap-finish | function-kinds.md | a function giving different results for different arguments is an injection |  
| test_theory_subtypes_wanted.wap | 3 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a recursive function over a subtype computes |  
| test_theory_subtypes_wanted.wap | 1 | a type over a subtype whose condition the kernel only assumes: refused by effect, odd(it) not computed without acting | hard | wap-finish | subtype.md | a function over a subtype whose condition the kernel only assumes computes |  
| test_theory_subtypes_wanted.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | an append of two vectors is no vector of another length |  
| test_theory_subtypes_wanted.wap | 1 | green in today's cloud run (✓) and in a local probe: a stale test/reds.txt line | easy: drop the reds.txt line | - | - | a value narrowed by an if statement computes where a return gives it to the subtype |  
| test_theory_subtypes_wanted.wap | 1 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a parameter's condition proves the value made of it |  

## wap/test_theory_connectives.wap (11)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_connectives.wap | 4 | the test names And/Or without `use logic`; the connectives moved to the opt-in lib/logic | easy: test adds `use logic` (probe: with it And/Or are found) | - | proposition.md | and joins two propositions nothing decides |  
| test_theory_connectives.wap | 3 | the test writes bool.yes / bool.no; no page writes the bool's values qualified and the compiler finds no field yes of Type | easy: test rewrite to yes / no | - | none | a goal stated with not is proved by a law concluding False |  
| test_theory_connectives.wap | 2 | other theory forms: a program's own Equal at one argument, a class built as Point.Point, shift's refl with a hole, a law named by its statement prints no verdict, a proof equal to another, a choice by comparison | hard | wap-finish | universe.md, proof.md | the page's square law, its x a whole number, is Proved |  
| test_theory_connectives.wap | 1 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a choice by a comparison is a choice of data |  
| test_theory_connectives.wap | 1 | `not` of a Prop picks the prelude's untyped `not(x) as bool` over `not(p: Prop) as Prop`: x -> no refused, (Call not A) is no type, type bool | medium: overload choice, a typed Prop declaration over an untyped one (wap/types/prelude.wap:169-171) | wap-memory | proposition.md | not of a proposition is a proposition |  

## wap/test_theory_subtypes.wap (10)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_subtypes.wap | 4 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | - | proof.md, enum.md (per test's Source line) | a name a function's body sets is no constant, a set inside a branch too |  
| test_theory_subtypes.wap | 3 | a subtype or position form is not read (overload chosen by its condition; position(xs) as a parameter type; a count kept for a shrunk list; a name both branches set) | medium | wap-finish | subtype.md, Dependent.md | an overload whose condition computes to no does not fit |  
| test_theory_subtypes.wap | 1 | `it == 1` with it a nat: no == takes (nat, int) | medium | wap-memory | subtype.md | a condition written with operators |  
| test_theory_subtypes.wap | 1 | `type of` a name that is a type the program or library defines by a condition or a call (one_only, rational, set[1](nat)) falls to an unknown word type_of | medium | wap-finish | type.md, subtype.md | a definition whose condition names it is a type |  
| test_theory_subtypes.wap | 1 | green in today's cloud run (✓) and in a local probe: a stale test/reds.txt line | easy: drop the reds.txt line | - | - | an arm's computed value is proved from its condition |  

## wap/test_theory_logic.wap (10)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_logic.wap | 2 | lib/logic's `exists n: T where …` rule does not fire: nothing defines n | medium | wap-finish | proposition.md | an exists is proved by its witness and a proof for it |  
| test_theory_logic.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a recursor's computing is refl's to prove: a wrong value is refused |  
| test_theory_logic.wap | 1 | a case named without its fields as a value (`type of And.intro`, `Odd.next`, `True.intro`) is refused: intro takes a value for each of its fields | medium | wap-finish | enum.md, proposition.md | And.intro takes both proofs |  
| test_theory_logic.wap | 1 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | Equal at a level |  
| test_theory_logic.wap | 1 | `not` of a Prop picks the prelude's untyped `not(x) as bool` over `not(p: Prop) as Prop`: x -> no refused, (Call not A) is no type, type bool | medium: overload choice, a typed Prop declaration over an untyped one (wap/types/prelude.wap:169-171) | wap-memory | proposition.md | not is a function to a proposition |  
| test_theory_logic.wap | 1 | the test names a word of the retired theory prelude (Unit, Not, Subset, int.of_nat, pure) that no library declares | easy: test rewrite to the language's words (may then meet a hard group) | - | none | Not is a function to False |  
| test_theory_logic.wap | 1 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a law's statement is its type |  
| test_theory_logic.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | Exists eliminates into Prop only: its witness stays inside proofs |  

## wap/test_theory_effects.wap (10)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_effects.wap | 3 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | - | proof.md, enum.md (per test's Source line) | a law of a function into a computation type named by a definition is never proved |  
| test_theory_effects.wap | 3 | a type with effects, `nat ! IO, FFI`, is not read: nothing defines IO; an effect word in another case gets no got-it alias | medium | - | effect.md | a type with effects is a type |  
| test_theory_effects.wap | 2 | a let holding a numeral is int, so passing it to a nat parameter adds a run-time check: effects of says Fail beside Div | medium | wap-finish | effect.md | a computation reading a let's name runs inside the let |  
| test_theory_effects.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a law of a computation is never proved |  

## wap/test_theory.wap (9)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory.wap | 3 | the test reads said_of, which now prints each axiom's verdict too (num: Axiom); elaborated drops them | easy: test harness, said_of → elaborated | - | universe.md | a definition's levels are found where it is used |  
| test_theory.wap | 2 | a case named without its fields as a value (`type of And.intro`, `Odd.next`, `True.intro`) is refused: intro takes a value for each of its fields | medium | wap-finish | enum.md, proposition.md | an enum's case is declared under its type's name |  
| test_theory.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a proof is never taken apart into data |  
| test_theory.wap | 1 | a proof's rests-on list or a refused-function count is wrong (misses an axiom, names a refused callee 0 times, a run law proved from its list) | medium | wap-finish | proof.md "What a proof rests on" | the axioms a law rests on |  
| test_theory.wap | 1 | other theory forms: a program's own Equal at one argument, a class built as Point.Point, shift's refl with a hole, a law named by its statement prints no verdict, a proof equal to another, a choice by comparison | hard | wap-finish | universe.md, proof.md | two proofs of one proposition are equal |  
| test_theory.wap | 1 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | yes is not no |  

## wap/test_theory_statements.wap (8)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_statements.wap | 3 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | - | proof.md, enum.md (per test's Source line) | a block ending with a value given to a name gives no value |  
| test_theory_statements.wap | 3 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a block's names are lets |  
| test_theory_statements.wap | 1 | a subtype or position form is not read (overload chosen by its condition; position(xs) as a parameter type; a count kept for a shrunk list; a name both branches set) | medium | wap-finish | subtype.md, Dependent.md | a name both parts give is seen after the choice |  
| test_theory_statements.wap | 1 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a part of a value is never given a value as if it were a name |  

## wap/test_theory_overloads.wap (8)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_overloads.wap | 2 | the typing stage refuses kernel spellings the test writes: a type argument given explicitly (list.item(nat, …), count(nat, …), g(nat, 0)) or an equation between types ((nat or nat) == nat) | hard | wap-finish | type.md | a call giving every binder, the found ones too, leaves a function result alone |  
| test_theory_overloads.wap | 2 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a chain of twelve overloaded operators is read as the one type they keep |  
| test_theory_overloads.wap | 2 | the test names a word of the retired theory prelude (Unit, Not, Subset, int.of_nat, pure) that no library declares | easy: test rewrite to the language's words (may then meet a hard group) | - | none | a conversion's second declaration is chosen by the type wanted |  
| test_theory_overloads.wap | 1 | a subtype or position form is not read (overload chosen by its condition; position(xs) as a parameter type; a count kept for a shrunk list; a name both branches set) | medium | wap-finish | subtype.md, Dependent.md | a prelude function finds the type of the list it is given |  
| test_theory_overloads.wap | 1 | the test expects nat for a numeral; numerals are int (nat a refinement of int) | easy: test stale, expected becomes int | - | number.md | an operator declared for two types is chosen by the values given: nat |  

## wap/test_theory_recursors_wanted.wap (7)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_recursors_wanted.wap | 2 | an indexed family over a type parameter (enum vector(T): nat -> Type) or one with a level (Exists(T: Sort(u))) is refused or not lowered | hard | wap-finish | enum.md, universe.md | False, And, Or and Exists are accepted with their recursors |  
| test_theory_recursors_wanted.wap | 2 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | a proof of Equal computes by K |  
| test_theory_recursors_wanted.wap | 2 | a recursor called with its parameters and motives written (nat.recursor(motive, …), Stack.recursor(T, …)) is not found: no recursor takes (Type) | hard | wap-finish | enum.md "The recursor" | list's recursor takes the parameter first |  
| test_theory_recursors_wanted.wap | 1 | a lowercase one-letter name in a declaration's types (n, k) is not taken as an implicit letter: nothing defines n | medium | wap-finish | type.md (a one-letter name nothing defines) | Even and Odd name each other: one block, each recursor taking both motives |  

## wap/test_guardrails.wap (7)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_guardrails.wap | 4 | new code debt over the allowlist: one-fit 27, long-file 34, copied-growth 33, same-shape 20 (incl. a few stale lines to lower) | hard (refactors in core/analyze, core/emit), or the user grants a new allowlist | - | none | copied-growth |  
| test_guardrails.wap | 2 | files missing from notes/agents/wap-owner.md's tree and owner rows (in-tree 68, one-owner 16) | easy: wap-owner.md rows | - | none | in-tree |  
| test_guardrails.wap | 1 | guardrails allowlist says more than the tree has: 'lower it in test/wap/guardrails_allowed.txt' | easy: lower the counts | - | none | repeated-code |  

## wap/test_theory_elaborate_wanted.wap (6)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_elaborate_wanted.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a call that nothing tells the letter of says which |  
| test_theory_elaborate_wanted.wap | 2 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a law computes a list's item at a position |  
| test_theory_elaborate_wanted.wap | 1 | a lowercase one-letter name in a declaration's types (n, k) is not taken as an implicit letter: nothing defines n | medium | wap-finish | type.md (a one-letter name nothing defines) | a family over a program's function of a nat is read, Even(z(n)) |  
| test_theory_elaborate_wanted.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a pattern inside a pattern is refused |  

## wap/test_proposition_refusals_wanted.wap (6)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_proposition_refusals_wanted.wap | 3 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a proof decides no data |  
| test_proposition_refusals_wanted.wap | 2 | `not` of a Prop picks the prelude's untyped `not(x) as bool` over `not(p: Prop) as Prop`: x -> no refused, (Call not A) is no type, type bool | medium: overload choice, a typed Prop declaration over an untyped one (wap/types/prelude.wap:169-171) | wap-memory | proposition.md | excluded middle needs no use |  
| test_proposition_refusals_wanted.wap | 1 | a proof's rests-on list or a refused-function count is wrong (misses an axiom, names a refused callee 0 times, a run law proved from its list) | medium | wap-finish | proof.md "What a proof rests on" | False has no proof |  

## wap/test_theory_prelude_checked.wap (5)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_prelude_checked.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a text of two code points is no char: refused |  
| test_theory_prelude_checked.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a bottom of zero is refused |  
| test_theory_prelude_checked.wap | 1 | `type of` a name that is a type the program or library defines by a condition or a call (one_only, rational, set[1](nat)) falls to an unknown word type_of | medium | wap-finish | type.md, subtype.md | a rational, a set and a map are data |  
| test_theory_prelude_checked.wap | 1 | the test names a word of the retired theory prelude (Unit, Not, Subset, int.of_nat, pure) that no library declares | easy: test rewrite to the language's words (may then meet a hard group) | - | none | a text of one code point is a char |  

## wap/test_theory_induction.wap (5)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_induction.wap | 4 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | fact(n) > 0 alone stays Tested |  
| test_theory_induction.wap | 1 | a recursor called with its parameters and motives written (nat.recursor(motive, …), Stack.recursor(T, …)) is not found: no recursor takes (Type) | hard | wap-finish | enum.md "The recursor" | a law over a number is proved by induction, its step by an earlier law and the hypothesis |  

## wap/test_kernel_pitfalls_wanted.wap (5)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_kernel_pitfalls_wanted.wap | 3 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a host operation does not unfold in a proof |  
| test_kernel_pitfalls_wanted.wap | 2 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a two-case type in any sort gives no data |  

## wap/test_theory_verify_wanted.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_verify_wanted.wap | 1 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | a parameter of a family over a computed index reads its index with the program's functions |  
| test_theory_verify_wanted.wap | 1 | the function kinds ↣ ↠ ⤖ ≃ are not read (-> writes a function type; nothing defines ⤖, ≃), and an injection is not checked | medium | wap-finish | function-kinds.md | an implication in unicode proves a bound widened by one, as the named hypothesis does |  
| test_theory_verify_wanted.wap | 1 | a proof's rests-on list or a refused-function count is wrong (misses an axiom, names a refused callee 0 times, a run law proved from its list) | medium | wap-finish | proof.md "What a proof rests on" | by runs the laws it names as steps, one after the other |  
| test_theory_verify_wanted.wap | 1 | a lowercase one-letter name in a declaration's types (n, k) is not taken as an implicit letter: nothing defines n | medium | wap-finish | type.md (a one-letter name nothing defines) | a case's field may name the fields before it |  

## wap/test_theory_untyped.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_untyped.wap | 2 | the test expects nat for a numeral; numerals are int (nat a refinement of int) | easy: test stale, expected becomes int | - | number.md | an untyped function called with two kinds is one version per kind |  
| test_theory_untyped.wap | 1 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | a law's for line is its parameter |  
| test_theory_untyped.wap | 1 | `type of` a function value prints `function`, not its arrow type | medium: core/type_notation.wap type_text returns FUNCTION_WORD for a function value's key | - | type.md | a whole number is an integer where one is wanted |  

## wap/test_theory_quotients_wanted.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_quotients_wanted.wap | 2 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | the quotients are declared once |  
| test_theory_quotients_wanted.wap | 1 | quotient laws are not stated or proved (quotient_sound unknown in the program; lift's statement computed; == between functions; .induct) | hard | wap-finish | quotient.md | induct proves a property of every value from the made ones |  
| test_theory_quotients_wanted.wap | 1 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | lift on a made value computes: refl proves it |  

## wap/test_theory_nested.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_nested.wap | 2 | a recursor called with its parameters and motives written (nat.recursor(motive, …), Stack.recursor(T, …)) is not found: no recursor takes (Type) | hard | wap-finish | enum.md "The recursor" | a nested type takes its parameters first |  
| test_theory_nested.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a block nested under a container whose index lies in the block is refused |  
| test_theory_nested.wap | 1 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | the recursor computes through the children: a node with one leaf counts two |  

## wap/test_theory_measures.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_measures.wap | 4 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a recursion choosing by an operator's comparison toward its bound computes |  

## wap/test_quotient_refusals_wanted.wap (4)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_quotient_refusals_wanted.wap | 3 | quotient laws are not stated or proved (quotient_sound unknown in the program; lift's statement computed; == between functions; .induct) | hard | wap-finish | quotient.md | wap verify: a word's sum is the exact sum up to multiples of 2^64 |  
| test_quotient_refusals_wanted.wap | 1 | the compiler accepts a program the test says it refuses: the refusal's check is missing | medium (one check each) | wap-finish | proof.md, enum.md (per test's Source line) | a function that tells joined values apart is refused |  

## wap/test_theory_prelude_checked_wanted.wap (3)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_prelude_checked_wanted.wap | 1 | set([1, 2, 2]) is read as set's type parameter: set's T is a type, and this is a value | medium | wap-memory | quotient.md | a set equal to itself in another order |  
| test_theory_prelude_checked_wanted.wap | 1 | a law reading a top-level value proves nothing by refl: the kernel only assumes the value (s, carrier), so it cannot compute it | hard | wap-finish | type.md "Optional values and unions", law.md | half is two quarters: 1/2 == 2/4 |  
| test_theory_prelude_checked_wanted.wap | 1 | `Name[level](…)` on a definition with levels is read as a list item: (Item Equal 1) unknown, no # takes (Type, int) | medium: core reader of Item on a levelled definition (type_of_typed already reads it) | wap-finish | universe.md | the largest i64 plus one is the smallest |  

## wap/test_theory_connectives_wanted.wap (3)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_connectives_wanted.wap | 2 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | fact(n) > 0 is Proved with its helper law first, both Proved |  
| test_theory_connectives_wanted.wap | 1 | `not` of a Prop picks the prelude's untyped `not(x) as bool` over `not(p: Prop) as Prop`: x -> no refused, (Call not A) is no type, type bool | medium: overload choice, a typed Prop declaration over an untyped one (wap/types/prelude.wap:169-171) | wap-memory | proposition.md | a proposition a function gives is read as its call inside a type |  

## wap/test_theory_arithmetic.wap (3)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_arithmetic.wap | 2 | a law written without a proof stays Untested: the door's provers (computing, hypothesis, earlier laws, symmetry, induction, arithmetic, counterexample search) do not answer it | hard | wap-finish | proof.md ("wap verify tries auto on a law written with no proof"), law.md | a bound no hypothesis gives is not Proved |  
| test_theory_arithmetic.wap | 1 | a subtype or position form is not read (overload chosen by its condition; position(xs) as a parameter type; a count kept for a shrunk list; a name both branches set) | medium | wap-finish | subtype.md, Dependent.md | a list whose type says it holds an item has a position in range |  

## wap/test_theory_layouts.wap (2)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_layouts.wap | 2 | a program's own runs(…) is not refused by layout (unknown name or accepted) | medium | wap-finish | none | a program's own runs(…) is refused: only the prelude says how the host runs |  

## wap/test_theory_excluded_middle_wanted.wap (2)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_excluded_middle_wanted.wap | 1 | proof forms not read: a by in a let, a by over And without use logic, a proof that is a function (Fn (h) h), assume … then not not p | hard | wap-finish | proof.md | a law resting on excluded middle is Proved |  
| test_theory_excluded_middle_wanted.wap | 1 | `not` of a Prop picks the prelude's untyped `not(x) as bool` over `not(p: Prop) as Prop`: x -> no refused, (Call not A) is no type, type bool | medium: overload choice, a typed Prop declaration over an untyped one (wap/types/prelude.wap:169-171) | wap-memory | proposition.md | excluded middle written a or not a is an axiom |  

## wap/test_theory_effects_wanted.wap (2)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_effects_wanted.wap | 1 | the test names a word of the retired theory prelude (Unit, Not, Subset, int.of_nat, pure) that no library declares | easy: test rewrite to the language's words (may then meet a hard group) | - | none | the other branch runs no computation: it is the computation of its value alone |  
| test_theory_effects_wanted.wap | 1 | the kernel refuses what typing made of a value or law proved by refl over a computed function (typing's term does not compute to its statement) | hard | wap-finish | proof.md, enum.md, subtype.md | a loop that returns early computes without acting, so a law reads its function's value |  

## test_proposition_wanted.wap (2)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_proposition_wanted.wap | 1 | a case named without its fields as a value (`type of And.intro`, `Odd.next`, `True.intro`) is refused: intro takes a value for each of its fields | medium | wap-finish | enum.md, proposition.md | True has its proof |  
| test_proposition_wanted.wap | 1 | a statement with a binder as a type, `(n: nat) -> n + n == 2 * n`, is no type | medium | wap-finish | proposition.md | a statement over every n is a proposition |  

## test_proposition_page.wap (2)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_proposition_page.wap | 2 | the test compares `type of …` (a Type) to a text: no check takes (text, Prop, text), so the file does not compile | easy: test rewrite (expected as a type or "${type of …}") | - | proposition.md | a implies b between propositions is proved by a function from a's proofs to b's |  

## wap/test_theory_statements_wanted.wap (1)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_theory_statements_wanted.wap | 1 | refused, but not as the test says: by another reason (often an unknown or retired name met first) or with a message lacking the part the test looks for | medium | wap-finish | per test's Source line | a part of a value written with a type is never given a value as if it were a name |  
## Unpinned or edge cases  

- wap/test_theory_elaborate.wap, any holds a number / a text / a list of anys / nothing: match on `any` by case names empty, truth, number, words, items of the retired theory prelude; wiki/type.md names no cases.  
- wap/test_theory_elaborate.wap, a call on a union has the type its declarations give (and its 3 union-law siblings): `Unit` is no wap type (wiki: Unit means physical units only).  
- wap/test_theory_elaborate.wap, an enum's parameter is found from its cases: expects Stack(nat); show.wap and wiki/type.md write Stack<nat> (test looks wrong).  
- wap/test_theory_elaborate_wanted.wap, a pattern inside a pattern is refused: contradicts test_theory_elaborate.wap "a pattern inside a pattern computes" / "falls to the next arm" (test looks wrong, one of the two goes).  
- wap/test_theory_untyped.wap, an untyped function's type is found from its call; an untyped function called with two kinds…: expect nat for numerals; numerals are int (test looks wrong).  
- wap/test_theory_overloads.wap, an operator declared for two types is chosen by the values given: nat: same, `2 + 3` is int.  
- wap/test_theory_overloads.wap, a conversion's second declaration… / an operator's second declaration…: `int.of_nat`, no page names it.  
- wap/test_theory_logic.wap, Not is a function to False: `Not` is no word of wap (lib/logic has `not`); no page writes Not(.  
- wap/test_theory_prelude_checked.wap, a text of one code point is a char: `Subset.intro[1]`, a theory-prelude word (wiki only in lean.md).  
- wap/test_theory_connectives.wap, not of a bool is a bool; an overload taking the value's own type wins…; a goal stated with not…: `bool.yes`/`bool.no`, no page writes them.  
- wap/test_theory_logic.wap, Equal at a level; wap/test_theory.wap, yes is not no: `bool.yes` inside `Equal[1](…)` (the level form is wiki/universe.md's, keep).  
- wap/test_effects_refusals_wanted.wap, a block parameter's condition reads the list before it: the program redefines the prelude's `each`.  
- wap/test_theory_elaborate.wap, a word of the language every program gets whose statement the theory refused is refused naming its file: pins a refusal of the types module's own π (edge).  
- test_proposition_page.wap, a implies b between propositions…: compares a Type to a text, which check cannot take.  

## Duplicates  

- wap/test_theory_elaborate_wanted.wap, a call that nothing tells the letter of says which: same line as wap/test_theory_elaborate.wap:59.  
- test_quotient_wanted.wap, i64 wraps around: same assertion as test_number_wanted.wap:35.  

Totals, batch A (348 red lines): easy 61, medium 161, hard 126.  

---  

# Red-test triage, batch B  

36 files, 207 red lines (rows.tsv). Probes: data/sprint/reds/probes/<stem>-<n>.wap.  
Held by wap-sprint-b: neither test_variants_wanted.wap nor test_matching_wanted.wap is in batch B.  
wap/test_law_runs.wap: no red line left (its lines left test/reds.txt in e597f7f5e).  
"stale": the file ran to its end in the cloud run, none of its own lines failed (green now; stale reds.txt line).  

## test_keyword_wanted.wap (66)  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_keyword_wanted.wap | 3 | `is greater than`, `is at least` and `is an` have no rewrite. Probe: `rule ($a is greater than $b) => $a > $b` and the same for `is an` both work | easy: 1 rule each in sugar/types.wap beside `is not` | - | keyword.md | 5 is greater than 3 |  
| test_keyword_wanted.wap | 3 | `div`, `nand` and `contains` are not operator words. Probe: `infix operator nand(a: bool, b: bool) := not (a and b)` works | easy: wap/types/operators.wap gets Alias("div", "÷", Infix) plus Operator rows for nand and contains; nand(a, b) goes in prelude.wap | - | keyword.md | true nand true |  
| test_keyword_wanted.wap | 3 | The multi-word operators `down to`, `divided by` and `same as` meet `to` and `by`, which are operators already, and `same`, which nothing defines. A rule cannot match them | medium | - | keyword.md | 8 divided by 2 |  
| test_keyword_wanted.wap | 3 | The truth glyphs ✅ ❌ ⊤ ✓ are not aliases of yes and no (`print(⊤)` fails too) | easy: Alias rows in wap/types/operators.wap `aliases` | - | keyword.md | ticked = ✅ |  
| test_keyword_wanted.wap | 1 | `var x = …` is refused as "no place to assign". Probe: `rule (var $x = $v) => $x = $v` works | easy: sugar/definitions.wap beside `let` | - | keyword.md | var x2 = 1 |  
| test_keyword_wanted.wap | 1 | `warn` / `warning` is not defined. Probe: `warning(t: text) := eprint("warning: " + t)` works | easy: a library function plus the word alias warn→warning | - | keyword.md, warning.md | warn "careful" |  
| test_keyword_wanted.wap | 1 | An `init` with untyped parameters is not taken as the constructor: `Doubling(3)` fills field x (3, not 6). The rule matches only `init(($p: $T)...)` | easy: a second rule for untyped parameters in sugar/records.wap:42 | - | keyword.md, class.md | Doubling(3).x |  
| test_keyword_wanted.wap | 6 | A block given to a function cannot assign a variable of the program: refused as "this could change the Global …". Wrong values follow from it. With `global x = 0` the same unless call runs | medium: core scope rule, or the wiki examples change | - | keyword.md, charged.md | whenever wx>1 {hits+=1} |  
| test_keyword_wanted.wap | 9 | Events named by a bare word (`on alarm {…}`, `emit alarm{level: 3}`, `count alarm.listeners`, it/event inside the handler) are not built. lib/events.wap only takes text names | medium | - | keyword.md, signal.md | on alarm {level=event.level} |  
| test_keyword_wanted.wap | 4 | try is not built. `1 /! 0` is a wasm trap that try cannot catch, so `try … else` and `try {…} catch {…}` trap, and a bare `try x` is undefined | medium | - | keyword.md, Error.md | tried = try 1 /! 0 else 0 |  
| test_keyword_wanted.wap | 2 | `failed` written after its operand (`r failed`) is refused: "several functions have this name". `failed(r)` works | medium | wap-memory | keyword.md, Error.md | if neg failed then 1 else 2 |  
| test_keyword_wanted.wap | 1 | `x default y` is not built (y when x raises or is ø) | medium | - | keyword.md | empty_map["a"] default 0 |  
| test_keyword_wanted.wap | 3 | data quoting is not built: `data expr` and a parameter typed `data` do not keep their code as a Node, so the quoted names (n, x, cube) are looked up | hard | - | keyword.md, node.md, charged.md, dsl.md | quoted = data(n + 1) |  
| test_keyword_wanted.wap | 1 | `interpret` (data or a block run as code while the program runs) is not built | hard | - | keyword.md, charged.md | interpret held_code |  
| test_keyword_wanted.wap | 1 | `elif` is unknown. A rule `(if $c $a elif $d $b else $e)` does not match | medium | - | keyword.md | if ex < 3 {'a'} elif … |  
| test_keyword_wanted.wap | 2 | `while … do … end` blocks are not read | medium | - | keyword.md | while dx < 2 do dx += 1 end |  
| test_keyword_wanted.wap | 2 | The switch/match form with `k: v` cases and `_` or `default:` is not lowered (the `=>` form works, test_switch_page.wap) | medium | - | keyword.md, switch.md | switch sx { 1: 'one' … } |  
| test_keyword_wanted.wap | 2 | `record Pair(a: int, b: int)` is not lowered: a class whose fields are written as header parameters | medium | - | keyword.md | record Pair(a: int, b: int) |  
| test_keyword_wanted.wap | 2 | `trait` with `class … implements …` is not built | medium | - | keyword.md, trait.md | class Square implements Shaped … |  
| test_keyword_wanted.wap | 3 | `mixin` and `class … with Mixin` are not built | medium | - | keyword.md | mixin Walker{…} |  
| test_keyword_wanted.wap | 1 | An `operator +(o)` declared in a class body does not define + for that class | medium | - | keyword.md, operator.md | (V(1) + V(2)).x |  
| test_keyword_wanted.wap | 1 | The implicit name `result` (the value of the statement before) is not built | medium | - | keyword.md | result |  
| test_keyword_wanted.wap | 2 | `x or= y` stops at typing ("reads only kernel forms"): the `⊛=` expansion misses `or` | medium | - | keyword.md | ob or= yes |  
| test_keyword_wanted.wap | 3 | The reflection words `.methods`, `.params` and `.signature` are not built | medium | - | keyword.md | sf.signature |  
| test_keyword_wanted.wap | 2 | `add x to xs` reads `x to xs` as a range first, so no rule can match | medium | - | keyword.md | add 3 to xs |  
| test_keyword_wanted.wap | 1 | `all xs` as an argument (map the call over the items) is not built | medium | - | keyword.md, broadcasting.md | added(all [1, 2], 10) |  
| test_keyword_wanted.wap | 2 | The soft checks `test cond` and `expect V C` and their end-of-run summary are not built | medium | - | keyword.md | test 1 + 1 == 2 |  
| test_keyword_wanted.wap | 1 | stale | - | - | - | test_keyword_wanted.wap compiled and ran |  

## Other files  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_time_wanted.wap | 4 | The date literal `date 2024-01-31` is read as `date(2024 - 1 - 31)`. The checks of d follow from it | medium | - | time.md | d = date 2024-01-31 |  
| test_time_wanted.wap | 1 | `1day in h` gives a float, because lib/units.wap `in` gives a float. time.md shows 24h, a Quantity | medium | - | time.md | a duration in another unit |  
| test_time_wanted.wap | 1 | `x as <unit>` calls the unit as a function: "h: Quantity is no function to call". An `as(q: Quantity, target: Quantity)` overload is not reached | medium | wap-memory | time.md, unit.md | as converts a duration too |  
| test_time_wanted.wap | 1 | Calendar durations (`month`) and comparing them "on every date" are not built | medium | - | time.md | durations compare …: a month and days |  
| test_time_wanted.wap | 2 | The lowercase kinds `instant` and `date` name no type (lib/time.wap has Instant and Date, and date() is a function) | medium | - | time.md | now is an instant |  
| test_time_wanted.wap | 2 | Instant literals and zones (`date …T12:00Z`, `t in "Europe/Berlin"`) are not built | hard | - | time.md | in places an instant in a zone |  
| test_time_wanted.wap | 1 | The local time literal `15:00` is not lowered | medium | - | time.md | 15:00 is a local time |  
| test_time_wanted.wap | 1 | stale | - | - | - | test_time_wanted.wap compiled and ran |  
| test_indexing_wanted.wap | 3 | Position and index are not distinct types: index_of/find give a position, and brackets and a declared `index` do not convert it | medium | - | indexing.md | a position meeting brackets is converted to an index |  
| test_indexing_wanted.wap | 2 | `xs#(range)` has no overload | easy: `#(xs: list<T>, r: Range)` in wap/types/list_items.wap | - | indexing.md | a range of positions takes a slice |  
| test_indexing_wanted.wap | 4 | A declaration with the type first, `position p = …` / `index i = …`, is "no place to assign". Its checks follow from it | medium | - | indexing.md | position p = find "b" in: "abc" |  
| test_indexing_wanted.wap | 2 | A negative index or position raises "this list has no item at this place" instead of counting from the end | easy: `#` and `[ ]` in wap/types/list_items.wap add #xs when the place is below 0 | - | indexing.md | a negative position counts from the end |  
| test_indexing_wanted.wap | 1 | stale | - | - | - | test_indexing_wanted.wap compiled and ran |  
| test_charged_wanted.wap | 3 | The compiler crashes on `def f(): global x; x*x` (a colon body with a `;`) with "this list has no item at this place". The braced body works. The cloud run stopped there, so the two later lines are NOT IN RESULTS | medium | - | charged.md | global reads the variable as it is when called |  
| test_charged_wanted.wap | 1 | `fs#1(0)` reads as `fs#(1(0))`. Probe: `f1 = fs#1; f1(0)` gives 0 | medium | - | charged.md | a function made in a loop keeps that iteration's value |  
| test_charged_wanted.wap | 1 | data quoting is not built: `data expr` and a parameter typed `data` do not keep their code as a Node, so the quoted names (n, x, cube) are looked up | hard | - | charged.md | data keeps a call as a list |  
| test_charged_wanted.wap | 2 | A recursive function written untyped with `def f(n): …` is refused until it gets a result type. Probe: `fib(n): int := …` gives 55 | medium | wap-memory | charged.md | def with a colon defines |  
| test_charged_wanted.wap | 1 | `interpret` (data or a block run as code while the program runs) is not built | hard | - | charged.md | interpret runs a block fully |  
| test_charged_wanted.wap | 2 | A brace literal that mixes `s1: …` (data) and `s2 := …` (a getter) is refused as "a statement is computed without acting" | medium | - | charged.md | o = {s1: a+b, s2 := a+b} |  
| test_charged_wanted.wap | 1 | A block given to a function cannot assign a variable of the program: refused as "this could change the Global …". Wrong values follow from it | medium | - | charged.md | unless(no, {set_by_block = 5}) |  
| test_node_wanted.wap | 6 | data quoting is not built: `data expr` and a parameter typed `data` do not keep their code as a Node, so the quoted names (n, x, cube) are looked up | hard | - | node.md | pair = data (x: 3) |  
| test_node_wanted.wap | 2 | `bracketed(xs, "(")` and `separated(xs, ";")` (a Node built from a list) are not defined | medium | - | node.md | a built list equals the written one: bracketed |  
| test_node_wanted.wap | 1 | stale | - | - | - | test_node_wanted.wap compiled and ran |  
| test_python_wanted.wap | 8 | `value[key]` on an `any` narrowed by `value is map` finds no definition when the program runs ("#: no definition takes these values' types"). python_start → python_object of the keyword map hits it. 4 lines × [Darwin]/[Linux]. Probe: probes/python-11.wap | medium | wap-speed | none | a Python expression's value |  
| test_subtype_lists_wanted.wap | 4 | `xs.add(k)` on a list of a subtype is refused ("shared as a list<int>, which may only be read"). The wiki says the int is checked and added. The 3 wrong values follow from it | medium | wap-memory | subtype.md | positives.add(k) |  
| test_subtype_lists_wanted.wap | 2 | A list<Cat> passed as list<Animal> makes invalid wasm ("type mismatch: expected (ref null $type)") | medium | wap-memory | subtype.md | rename_all(cats as list<Animal>) |  
| test_subtype_lists_wanted.wap | 1 | `any as positive?` gives positive?, and check(text, positive?, int) does not match | medium | wap-memory | subtype.md | an any's value as an optional subtype is the value |  
| test_dsl_wanted.wap | 2 | A raw block (`shader { … }` with `$mouse` and `//` inside) is not kept as text, so `$mouse` is looked up | medium | - | dsl.md | glow = shader { |  
| test_dsl_wanted.wap | 4 | data quoting is not built: `data expr` and a parameter typed `data` do not keep their code as a Node, so the quoted names (n, x, cube) are looked up | hard | - | dsl.md | query(q: data) := q |  
| test_dsl_wanted.wap | 1 | stale | - | - | - | test_dsl_wanted.wap compiled and ran |  
| wap/test_subtype_wanted.wap | 2 | A list<int> passed where a list of a subtype (list<nat>, list<positive>) is wanted is accepted without a check. The wiki says it is refused with an `as list<…>` fix-it | medium | wap-memory | subtype.md | a list<int> given where a list<nat> is wanted … |  
| wap/test_subtype_wanted.wap | 1 | `x: i64 = 2^70` compiles and gives 0, a silent wrong value | medium | - | number.md | a literal that does not fit its declared word … |  
| wap/test_subtype_wanted.wap | 1 | The run-time refusal shows the condition as written, `#it == 1`, not with the value, `#"ab" == 1` | medium | - | subtype.md | a failed run-time check names the condition |  
| wap/test_subtype_wanted.wap | 1 | The program prints `yes`. The test expects `true`, but a bool prints as yes (bool.md) | easy: test expectation | - | bool.md | a type holds a sized list of itself |  
| wap/test_subtype_wanted.wap | 1 | A parameter's type that reads an earlier parameter, `i: position(xs)`, does not take a call | hard | wap-finish | subtype.md, Dependent.md | a parameter's type reads an earlier parameter … |  
| test_router_wanted.wap | 6 | A route's `:name` / `:n:int` path parts are not bound as names in its block (or as it.name) | medium | - | html.md | get "/greet/:who" { "hi ${who}" } |  
| wap/test_overloading_wanted.wap | 2 | The refusals have the wrong wording. The ambiguity one says "reads as a call of each of", not "is ambiguous". The `case none` one shows `()` and does not say "language word … choose another name" | easy: the two messages in core | - | function.md | a call two functions fit equally is refused as ambiguous … |  
| wap/test_overloading_wanted.wap | 2 | A program that redefines a language word (`refl(): int := 3`, `True := 0`) is accepted | medium | - | function.md | a program's own True := 0 … |  
| wap/test_overloading_wanted.wap | 1 | `print(sq 2 == 4)` with an untyped sq prints 0, a silent wrong value. The wiki says it is refused with both readings | medium | - | function.md | a braceless call before a comparison reads two ways … |  
| test_like_wanted.wap | 4 | `image like photo` (one type standing for another) is not built | medium | - | like.md, welcoming.md | image like photo |  
| test_like_wanted.wap | 1 | stale | - | - | - | test_like_wanted.wap compiled and ran |  
| test_array_wanted.wap | 4 | `int[3]` (a type with a length gives that many zeros) is read as `#(Type, int)` | medium | - | array.md | zeroed = int[3] |  
| test_array_wanted.wap | 1 | stale | - | - | - | test_array_wanted.wap compiled and ran |  
| test_unit_wanted.wap | 2 | `x as <unit>` calls the unit as a function: "h: Quantity is no function to call". An `as(q: Quantity, target: Quantity)` overload is not reached | medium | wap-memory | unit.md | as converts a temperature |  
| test_unit_wanted.wap | 1 | With `m = 4`, `3m` reads as 3 × m (gives 12). The test also expects "3 m" though quantities print glued ("3m") | medium | - | unit.md | a glued unit wins over a variable |  
| test_unit_wanted.wap | 1 | stale | - | - | - | test_unit_wanted.wap compiled and ran |  
| test_lsp_wanted.wap | 4 | A program cannot use `parse` of a text as a word (it fails when the program runs: "another shape than the Node wanted"), and the native wap has no compile-only command | hard | - | none | hover shows the definition's line |  
| test_dev_wanted.wap | 4 | The native wap lacks the build options `--dev --site` | hard | - | cli.md | the program is built into a version |  
| wap/test_operators_wanted.wap | 1 | format writes `as int` for `: int` and does not bracket `(square of 3) + "a"` inside a call's brackets | medium | - | operator.md | format brackets the reading taken … |  
| wap/test_operators_wanted.wap | 1 | A parameter's kind `type` does not take a type: no f takes (Type) | medium | - | operator.md | a parameter of kind type takes a type … |  
| wap/test_operators_wanted.wap | 1 | `type kind = Type` gives Type(1), not the universe Type (universe levels) | hard | wap-finish | alias.md | a type named after a universe is that universe |  
| test_truthiness_wanted.wap | 2 | The test names its variable `absent`, which is an alias of ø (operators.wap). Renamed to `missed`, the probe passes | easy: rename the variable in the test | - | truthiness.md | absent: int? = ø |  
| test_truthiness_wanted.wap | 1 | `0 and "hi"` gets type `bool or text` (it should be int or text), and check(text, bool or text, int) does not match | medium | wap-memory | truthiness.md | and gives its first operand when it is falsy |  
| test_primitive_wanted.wap | 2 | `x * x` on i32 gives int, so an `@primitive` function typed i32 is refused | medium | wap-memory | primitive.md | @primitive sq(x: i32) as i32 := x * x |  
| test_primitive_wanted.wap | 1 | stale | - | - | - | test_primitive_wanted.wap compiled and ran |  
| test_meta_wanted.wap | 1 | The test writes `use "check.wap"`. The harness copies it to data/wap-tests/<n>/, where it cannot read check.wap, so none of its checks run | easy: `use test.check` in the test | - | meta.md | test_meta_wanted.wap compiled and ran |  
| test_meta_wanted.wap | 2 | Not checks: reds.txt lines naming "" and the file's comment line | easy: drop from reds.txt | - | - | (empty name) |  
| test_function_pointer_wanted.wap | 2 | Prefix `&f` is not an operator (`&` is only the infix bit_and) | easy: a prefix entry for & in wap/types/operators.wap, plus `&(f)` giving f | - | function-pointer.md | pointed = &square |  
| test_function_pointer_wanted.wap | 1 | stale | - | - | - | test_function_pointer_wanted.wap compiled and ran |  
| test_agnostic_wanted.wap | 2 | `name:` followed by a block (an indented block, or `{…}` in do.md) defines nothing | medium | - | agnostic.md, do.md | example: |  
| test_agnostic_wanted.wap | 1 | stale | - | - | - | test_agnostic_wanted.wap compiled and ran |  
| wap/test_do_wanted.wap | 1 | `name:` followed by a block (an indented block, or `{…}` in do.md) defines nothing | medium | - | do.md | a block named with a colon is called by do |  
| wap/test_do_wanted.wap | 1 | `do f` does not call the block f. A plain `do(b: block)` gets f's result, ø, not the block | medium | - | do.md | do runs a block, as test() does |  
| test_syntax_wanted.wap | 1 | The constructor does not take a call that leaves out a class's optional (`T?`) fields | medium | - | syntax.md, null.md | a class's optional fields may be left out |  
| test_syntax_wanted.wap | 1 | stale | - | - | - | test_syntax_wanted.wap compiled and ran |  
| test_graphics_wanted.wap | 1 | `cpu { … }` is not defined. Probe: `cpu(body: block) := body()` works | easy: lib/draw.wap | - | graphics.md | cpu { … } keeps a map exact |  
| test_graphics_wanted.wap | 1 | `gpu { … }` (a map run on the GPU) is not defined | hard | - | graphics.md | gpu { … } runs a map on the graphics card |  
| test_app_wanted.wap | 2 | The native wap lacks the build option `--page-steps`, so `wap app check` prints the help | hard | - | cli.md | a page is read in the web view |  
| wap/test_tasks.wap | 1 | The program ends without waiting for a task nobody awaits ("faster" only) | medium | - | async.md, task.md | a task runs while the program goes on … |  
| wap/test_raise.wap | 1 | A raise prints its message without the line and column ("boom", not "boom at 2:1") | medium | - | Error.md | a raise names its line and column |  
| test_world.wap | 1 | It passes on the Mac. The cloud cannot reach stream.wikimedia.org ("the event stream … failed") | easy: tag the reds.txt line [Linux], or give the cloud network access | - | world.md | test_world.wap compiled and ran |  
| test_type_inference_wanted.wap | 1 | stale | - | - | - | test_type_inference_wanted.wap compiled and ran |  
| test_shell.wap | 1 | stale | - | - | - | test_shell.wap compiled and ran |  
| test_R_wanted.wap | 1 | Gathering is not built: extra arguments do not gather into a last list parameter (`c(1, 2, 3)` with `c(xs: list<T>)`) | medium | wap-speed | argument.md | c gathers its arguments into a list |  
| test_mutability_wanted.wap | 1 | `x.f!` (call and write back) is not built. Probe: `rule ($x.$f!) => ($x = $x.$f)` works | easy: 1 rule in sugar/calls.wap | - | mutability.md | a call ending in ! changes its value in place … |  
| test_enum_wanted.wap | 1 | stale | - | - | - | test_enum_wanted.wap compiled and ran |  
| test_as_wanted.wap | 1 | stale | - | - | - | test_as_wanted.wap compiled and ran |  

## Unpinned or edge cases  

- test_python_wanted.wap, all 4 checks (8 lines with both OS tags): no wiki page promises Python interop. The promise is lib/native/python.wap's own. The cause (`any` map item dispatch) is general, though, and worth fixing.  
- test_lsp_wanted.wap, all 4 lines: no wiki page describes the language server (lib/lsp).  
- test_truthiness_wanted.wap "and gives its first operand when it is falsy": `0 and "hi"` mixes an int and a text, an edge case of the `"x" * yes` kind. truthiness.md does show `7 and "hi"`.  
- test_truthiness_wanted.wap "absent: int? = ø" and "or gives a default for a missing value": the test looks wrong. Its variable name `absent` is an alias of ø.  
- wap/test_subtype_wanted.wap "a type holds a sized list of itself": the test looks wrong. It expects "true", but a bool prints yes (bool.md). The program already gives yes.  
- test_unit_wanted.wap "a glued unit wins over a variable": the expected "3 m" (spaced) looks wrong. Quantities print glued, "3m", as "2.5km" in the line above.  
- test_meta_wanted.wap "" and "# the forms wiki/meta.md shows …": these are not checks; the reds.txt lines are garbage.  

## Duplicates  

- test_unit_wanted.wap "as picks the unit shown": test_units_wanted.wap:5 has the same check, `text(2500m as km)` → "2.5km".  
- test_keyword_wanted.wap "whenever wx>1 {hits+=1}": test_signal_wanted.wap:6 has the same assertion (whenever with a bare `+=` in its block).  
- test_keyword_wanted.wap "hits": test_signal_wanted.wap:11 has the same assertion (the count of times the condition became true).  
- test_keyword_wanted.wap "warn \"careful\"": wap/test_warning_wanted.wap:5-6 runs `warn "careful"; 1` and checks its output too.  

Totals, batch B: 207 lines = easy 27, medium 131, hard 31, stale 18 (16 "compiled and ran" lines green now plus 2 non-check reds.txt lines).  

---  

# Red-line triage, batch C  

All 206 rows of batch C were probed on this Mac (tree 0d54f99fa). The probes and the driver live in data/sprint/reds/probes/C and data/sprint/reds/probes/Cp. The driver, probes/C/drive.sh, is run.sh's wanted_ran in its own folder, plus a bisect step for refusals that name no program line.  
Rows tagged [Linux] were judged from the cloud results; rows tagged [Darwin] from this Mac.  
test_variants_wanted.wap and test_matching_wanted.wap are not in batch C, so nothing is held by wap-sprint-b.  
"stale" = the line no longer fails: green now? (stale reds.txt line).  

| file | lines | cause (one sentence: what the compiler does wrong or lacks) | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_type_wanted.wap | 2 | `type of` on a list holding `list<int>` is refused for its universe level ("Type is a Type(1), and list takes a Type") and the refusal names no source line, so the whole file stops: this is the cloud's "compiled and ran" red | medium | wap-finish | type.md, universe.md | type of a value; test_type_wanted.wap compiled and ran |  
| test_type_wanted.wap | 16 | stale: these lines pass once the file gets past L29; the cloud never reached them. One row names a statement no longer in the file (`at(…, i: index(xs))`) | stale | - | - | a class takes type arguments; paired.first = 2 |  
| test_type_wanted.wap | 2 | a definition head written without parentheses (`to f x := …`, `f number := …`) is not lowered | medium | - | syntax.md, assignment.md, Home.md | a parameter named like a type is of that type |  
| test_type_wanted.wap | 3 | `to kill a person {…}` (a `to` head with an article and a class noun) is not lowered, so no dispatch on the class | medium | - | matching.md | to … a class dispatches on the class |  
| test_type_wanted.wap | 1 | a `?` field still has to be given to the maker (`Tree(v: 3)` with `left: Tree?`) | medium | - | type.md | an optional field may be left out |  
| test_type_wanted.wap | 2 | an instance with a `call` method can't be called or piped into (`adder(2)`, `2 \|> adder`) | medium | - | type.md, sound.md | an instance with call is called like a function |  
| test_type_wanted.wap | 1 | Kotlin/Java type names (`Int`, `Long`, `Double`, …) are not aliases. Fix: alias declarations in wap/types | easy | - | type.md | Kotlin's Int is int |  
| test_type_wanted.wap | 2 | the file's own `enum Expression { number(n: int), … }` shadows the type `number`, so `vector(number, n)` breaks. The same dot lines are green in test_subtype_wanted. Fix: drop as duplicates | easy | - | type.md | one-letter names are found from the arguments |  
| test_type_wanted.wap | 3 | a type built by a call is not computed: `vector(int, 2 + 1)` and `3 * char` reach typing as raw calls. `type of append(…)` prints a wrong raw call (a plausible wrong value) | hard | wap-finish | type.md | a result type computed from the arguments' types |  
| test_type_wanted.wap | 1 | a parameter typed by an earlier parameter (`p: position(xs)`) is not instantiated: no call fits, or the emitter meets list<T> | hard | wap-finish | subtype.md, type.md | a parameter's type names the parameter before it |  
| test_type_wanted.wap | 3 | `int[]` and `[int]` are not read as type spellings of list<int> | medium | - | type.md | int[] and [int] spell list of int |  
| test_type_wanted.wap | 3 | two enums naming each other fail: list<Statement> has no layout, and cases `show`/`block` collide with library words | medium | wap-memory | type.md | two enums name each other |  
| test_type_wanted.wap | 1 | `text(type([1/2, 3/4]))` gives "list<float>", but the test wants "list of exact" | medium | - | none | type reports a list's inferred element type |  
| test_functions_wanted.wap | 2 | `_` in call arguments (`add_two(1, _)`) is not made into a function | medium | - | function.md | a _ leaves an argument open and makes a new function |  
| test_functions_wanted.wap | 2 | a method call without parentheses (`grown.add 4`) drops its argument | medium | - | function.md | a method call needs no parentheses |  
| test_functions_wanted.wap | 1 | a function of one number is not broadcast over a list or a map's values | medium | wap-speed | broadcasting.md | a declared scalar parameter broadcasts over a list |  
| test_functions_wanted.wap | 1 | a name with several definitions, used as a value, is refused instead of being its overload set | medium | wap-memory | function.md | a name with several definitions used as a value is its overload set |  
| test_functions_wanted.wap | 2 | a plural type word (`numbers`, `texts`) is not read as a list of that type, and extra arguments do not gather into a last list parameter | medium | - | list.md, argument.md, array.md | more arguments than parameters gather into the last, a list |  
| test_functions_wanted.wap | 2 | a definition written with `=` after a call head (`f(n)=…`, `def f(…) = …`) reaches the binding stage unlowered | medium | - | function.md, variable.md | a definition written with = after a head |  
| test_functions_wanted.wap | 3 | a definition head written without parentheses (`to f x := …`, `f number := …`) is not lowered | medium | - | syntax.md, assignment.md, Home.md | after to a definition head needs no parentheses |  
| test_functions_wanted.wap | 2 | the English `To f a number: return it times it` is not lowered | medium | - | inventions.md | an English To definition, as to defines |  
| test_functions_wanted.wap | 1 | stale | stale | - | - | test_functions_wanted.wap compiled and ran |  
| test_lists_wanted.wap | 1 | `(1 2; 3 4)` is not read as rows | medium | - | list.md, grouping.md | a semicolon parts the rows of a matrix |  
| test_lists_wanted.wap | 2 | a function of one number is not broadcast over a list or a map's values (`square := it*it` given a list) | medium | wap-speed | broadcasting.md | a function of a number given a list maps over it |  
| test_lists_wanted.wap | 1 | `dict` names nothing, so `dict.fromkeys(…)` fails | medium | - | standard-library.md (names it only as Python's) | Python's fromkeys gives each key one value |  
| test_lists_wanted.wap | 2 | a plural type word (`numbers`, `texts`) is not read as a list of that type, and extra arguments do not gather into a last list parameter | medium | - | list.md, argument.md, array.md | a plural type name is a list of it |  
| test_lists_wanted.wap | 1 | the types module has no `first(xs: list<T>)`, only `first(map)`. Fix: one line in wap/types/lists.wap | easy | - | standard-library.md | the first item of a split text |  
| test_lists_wanted.wap | 2 | `byte` is a type with no value side: an int literal does not narrow into a byte place, and `byte` as a value (`as! byte`, `10·byte`, `for each byte`) is undefined | medium | wap-memory | list.md, conversion.md, inventions.md | 10·byte is ten initialized bytes |  
| test_lists_wanted.wap | 2 | `int list` (English order) is read as `int(list)` | medium | - | list.md | int list is [int] in English order |  
| test_lists_wanted.wap | 2 | nothing defines `clone`. Fix: `clone(x) := copy(x)` (or an alias) in wap/types | easy | - | list.md, reference.md | cloned = clone(cloned_from) |  
| test_lists_wanted.wap | 1 | stale | stale | - | - | test_lists_wanted.wap compiled and ran |  
| test_argument_wanted.wap | 4 | a plural type word (`numbers`, `texts`) is not read as a list of that type, and extra arguments do not gather into a last list parameter | medium | - | list.md, argument.md, array.md | extra texts gather into a last list of texts |  
| test_argument_wanted.wap | 2 | a definition head written without parentheses (`to f x := …`, `f number := …`) is not lowered (here with prepositions: `to move piece from a to b`) | medium | - | argument.md | after to, a preposition in the head labels an argument |  
| test_argument_wanted.wap | 6 | a preposition-labelled parameter (`from a`, `for duration`, `as file`) is refused: "a parameter is a name, or a name and its type" | medium | - | argument.md | labelled arguments come in any order |  
| test_argument_wanted.wap | 1 | stale | stale | - | - | test_argument_wanted.wap compiled and ran |  
| test_variable_wanted.wap | 1 | dot access on a map with mixed values (`{a: 4, b: {a: 5}}.b.a`) fails on the union value type | medium | - | variable.md | a map inside a map keeps its own a |  
| test_variable_wanted.wap | 1 | nothing defines `sort!`. The bare `xs.sort!` compiles to a silent no-op (a plausible wrong value), while `xs.sort!()` is refused. Fix: `sort!(xs)` in wap/types/lists.wap | easy | - | variable.md, block.md | a method's ! changes the receiver in place |  
| test_variable_wanted.wap | 2 | a definition written with `=` after a call head (`f(n)=…`, `def f(…) = …`) reaches the binding stage unlowered | medium | - | function.md, variable.md | def takes a default parameter |  
| test_variable_wanted.wap | 2 | the prelude words `twice`/`thrice` over a value are missing. Fix: plain wap in wap/types | easy | - | variable.md | twice repeats a value |  
| test_variable_wanted.wap | 2 | `y:2` at main level does not bind y | medium | - | variable.md | y:2 at main level binds y |  
| test_variable_wanted.wap | 2 | a block given as an argument can't write the caller's names: refused as "Global or new variable?" | medium | - | variable.md, dsl.md | a block given as an argument writes the caller's names |  
| test_variable_wanted.wap | 1 | stale | stale | - | - | test_variable_wanted.wap compiled and ran |  
| test_conversion_wanted.wap | 3 | `byte` is a type with no value side: an int literal does not narrow into a byte place, and `byte` as a value (`as! byte`, `10·byte`, `for each byte`) is undefined | medium | wap-memory | conversion.md | a list of ints is repacked as bytes, the same items |  
| test_conversion_wanted.wap | 3 | `as!` is read as `as !T`: the lossy cast has no operator | medium | - | conversion.md, Footguns.md | as! wraps 2^63 into an i64 |  
| test_conversion_wanted.wap | 2 | the types module declares no `i32` (i64 and nat exist). Fix: an int refinement in wap/types beside i64 | easy | - | conversion.md, number.md | an int is made an i32 as written |  
| test_conversion_wanted.wap | 1 | `(2 ^ 63) as i64` wraps silently instead of raising (a plausible wrong value) | medium | - | Footguns.md | 2^63 as an i64 raises, an error that can be caught |  
| test_conversion_wanted.wap | 1 | stale | stale | - | - | test_conversion_wanted.wap compiled and ran |  
| test_script_wanted.wap | 7 | lib/script.wap has no `path` type: unquoted `./a.txt`, `as path` and `p: path` all fail. `"./a.txt" is path` answers yes although nothing defines path (a plausible wrong value) | medium | - | script.md | a path written without quotes is a path |  
| test_script_wanted.wap | 1 | stale | stale | - | - | test_script_wanted.wap compiled and ran |  
| test_iteration_wanted.wap | 5 | the statement forms `each xs: …` and `all xs > 2: …` are not lowered; 2 of the lines are runtime cascades | medium | - | iteration.md | each and all walk a list as for does |  
| test_iteration_wanted.wap | 1 | a function of one number is not broadcast over a list or a map's values | medium | wap-speed | broadcasting.md | a function of a number given a map maps its values |  
| test_iteration_wanted.wap | 1 | `all xs are > 1` (an operator after `are`) does not parse; `are even` works | medium | - | all.md (general rule only) | all are puts the item left of an operator |  
| test_iteration_wanted.wap | 1 | stale | stale | - | - | test_iteration_wanted.wap compiled and ran |  
| test_string_wanted.wap | 2 | `byte` is a type with no value side: an int literal does not narrow into a byte place, and `byte` as a value (`as! byte`, `10·byte`, `for each byte`) is undefined | medium | wap-memory | inventions.md | for each byte walks the UTF-8 bytes |  
| test_string_wanted.wap | 1 | `3 times "ab"` has no word `times` taking (int, text) as an infix call | medium | - | string.md, keyword.md | 3 times a text repeats it |  
| test_string_wanted.wap | 1 | `upper` in wap/types has no full Unicode case mapping (ß → SS); the table lives in lib/uniscript.wap | medium | - | standard-library.md | upper knows all of Unicode |  
| test_string_wanted.wap | 1 | nothing defines `letters(t)`. Fix: a plain wap filter in wap/types/characters.wap | easy | - | string.md | letters of a text are its Unicode letters |  
| test_string_wanted.wap | 1 | a function of one number is not broadcast over a list or a map's values (here `upper` over texts) | medium | wap-speed | string.md, broadcasting.md | names.upper is upper names |  
| test_string_wanted.wap | 1 | stale | stale | - | - | test_string_wanted.wap compiled and ran |  
| test_broadcasting_wanted.wap | 6 | a function of one number is not broadcast over a list or a map's values | medium | wap-speed | broadcasting.md | abs broadcasts over a list |  
| test_broadcasting_wanted.wap | 1 | stale | stale | - | - | test_broadcasting_wanted.wap compiled and ran |  
| test_storage_wanted.wap | 2 | lib/storage.wap has no `stored_save`/`stored_table` (they need a class's fields read by name) | medium | - | none (only stored_value) | a stored table gives its rows back as instances |  
| test_storage_wanted.wap | 3 | the declaration `stored visits default 0` is not built; 1 of the lines is a runtime cascade | medium | - | keyword.md | a stored variable keeps its value |  
| test_storage_wanted.wap | 1 | stale | stale | - | - | test_storage_wanted.wap compiled and ran |  
| test_channels_wanted.wap | 2 | `send 5 to ch` reads `5 to ch` as a Range; 1 of the lines is a runtime cascade | medium | - | async.md | send v to ch is ch.send(v) |  
| test_channels_wanted.wap | 3 | `channel "chat"` silently makes a list [channel, "chat"] (a plausible wrong value); there is no machine-wide named channel | medium | - | async.md, Footguns.md | channel "chat" is the machine-wide channel… |  
| test_channels_wanted.wap | 1 | stale | stale | - | - | test_channels_wanted.wap compiled and ran |  
| test_maps_wanted.wap | 1 | `(a:1)` is read as a named argument, not a pair | medium | - | map.md (only in a "not yet" comment) | a single entry in braces is a pair |  
| test_maps_wanted.wap | 2 | `set "a" of: m to: 1` resolves `set` to the generic type maker ("set takes 1 arguments, T"); 1 of the lines is a runtime cascade | medium | - | map.md | set … of: … to: writes an entry |  
| test_maps_wanted.wap | 1 | stale | stale | - | - | test_maps_wanted.wap compiled and ran |  
| test_assignment_wanted.wap | 2 | `f \| g` on two functions has no composition overload. Fix: a library `\|` overload in wap/types | easy | wap-memory | assignment.md | := with a pipe of functions binds their composition |  
| test_assignment_wanted.wap | 2 | R's `x <- 3` is read as `x < -3` | medium | - | assignment.md | R's <- assigns |  
| test_assignment_wanted.wap | 1 | stale | stale | - | - | test_assignment_wanted.wap compiled and ran |  
| test_wasm_wanted.wap | 4 | lib/<x>.warp has no .wap port: `use x` reads warp source wap cannot compile. Here wasm.warp needs host wasm loading (std_io), which the native wap lacks | hard | - | none (cargo.md shows another form) | an exported function is called |  
| test_subtype_wanted.wap | 1 | `type Port < int where …` (a subtype with a condition) is not declared | medium | - | subtype.md | < with a condition makes a new type of the values that meet it |  
| test_subtype_wanted.wap | 1 | a subtype's own `text(c)` is ignored when the value joins a text (a plausible wrong value) | medium | - | alias.md | a subtype may give its own text |  
| test_subtype_wanted.wap | 1 | a parameter typed by an earlier parameter (`p: position(xs)`) is not instantiated: no call fits, or the emitter meets list<T>. Here the refusal sits in list_items.wap with no program line, so the file stops (the cloud's "compiled and ran") | hard | wap-finish | subtype.md, type.md | test_subtype_wanted.wap compiled and ran |  
| test_subtype_wanted.wap | 1 | stale (it was hidden behind the stop) | stale | - | - | a letter is filled by the first argument whose length it is |  
| test_interpret_wanted.wap | 4 | lib/<x>.warp has no .wap port: `use x` reads warp source wap cannot compile. Here interpret.warp stands on `eval`, which is not built | hard | - | full-evaluation.md | interpret runs a text as code |  
| test_constant_wanted.wap | 3 | `var`/`final` declaration keywords have no sugar rule (`let`/`const` have one). Fix: a rule line in wap/sugar/definitions.wap, or the alias mechanism | easy | - | constant.md, mutable.md | a var name may change inside |  
| test_constant_wanted.wap | 1 | stale | stale | - | - | test_constant_wanted.wap compiled and ran |  
| wap/test_effects.wap | 1 | [Darwin] a function whose callee is typed after `effects of` is asked reports Fail (f(n: nat): nat := g(n) + 1) | medium | - | effect.md | a function whose effects are asked early is still computed by a law |  
| wap/test_effects.wap | 1 | a list literal written in the function is not reported as Allocation | medium | - | effect.md | a function changing a list it made itself stays pure |  
| wap/test_effects.wap | 1 | an uncalled untyped function's `! Pure` claim is refused, asking for types, instead of being checked at each type its body takes | medium | - | effect.md (says "called with") | ! Pure on an untyped function nothing calls is checked at each type its body takes |  
| test_strict_wanted.wap | 1 | `use "check.wap"` names a file the harness does not put beside the program (run.sh copies check.wap into test/), so the file stops at line 2. Fix: `use test.check`. Behind it, `use strict` (no module) and `warning(…)` are red too | easy | - | - | test_strict_wanted.wap compiled and ran |  
| test_strict_wanted.wap | 2 | [Darwin] stale: old artifact names ("" and the header comment) from a line-1 refusal | stale | - | - | (empty name) |  
| test_pattern_matching_wanted.wap | 1 | `use "check.wap"` names a file the harness does not put beside the program (run.sh copies check.wap into test/), so the file stops at line 2. Fix: `use test.check`. That hides about 40 refusals: list/record/class patterns, `pattern` with `$x`/`..`, `fib(0) :=` heads, `find`/`replace` patterns | easy | - | pattern-matching.md | test_pattern_matching_wanted.wap compiled and ran |  
| test_pattern_matching_wanted.wap | 1 | [Darwin] the pattern builder refuses `$label` and `..` in `pattern Tagged = ["tag", $label, ..]` | medium | - | pattern-matching.md | pattern Tagged = ["tag", $label, ..] |  
| test_pattern_matching_wanted.wap | 1 | [Darwin] stale (green with the header fixed) | stale | - | - | a pattern names a function with an inverse… |  
| test_list_join_wanted.wap | 2 | a list literal on the right of `+` does not take the left list's item type (list<function> vs list<(int) -> int>) | medium | wap-memory | list.md | a written list of a function joins a list of functions |  
| test_list_join_wanted.wap | 1 | stale | stale | - | - | test_list_join_wanted.wap compiled and ran |  
| test_final_wanted.wap | 2 | `var`/`final` declaration keywords have no sugar rule (`let`/`const` have one). The check then binds a library `kept` (map<text, Signal>), which leaks into program names | easy | - | final.md, constant.md | a final name reads its value, as a const one does |  
| test_final_wanted.wap | 1 | stale | stale | - | - | test_final_wanted.wap compiled and ran |  
| wap/test_usage.sh | 1 | [Darwin] `wap apply style.wap` writes the flattened if's condition in parentheses (`if (x > 1): …`). Fix: the printer of a rule's hole, or style.wap | easy | - | cli.md | apply of style.wap flattens a one-statement if block, the comment kept |  
| wap/test_usage.sh | 1 | apply of a typed rule misses a site the compiler read as other code (`s == ø` read as missing(s)) | medium | - | cli.md | apply of a typed rule replaces the whole site… |  
| wap/test_optimize_wanted.wap | 2 | `wap optimize` does not strip uses nothing reaches | medium | - | cli.md | optimize says each use nothing reaches |  
| wap/test_c.wap | 1 | [Linux] a struct of over 16 bytes given by value reaches C as garbage on x86-64 (SysV passes it in memory); green on the Mac | medium | - | none found | a C struct given by value |  
| wap/test_c.wap | 1 | [Linux] stale | stale | - | - | test_c.wap ran to its end |  
| test_random_wanted.wap | 1 | lib/random.wap has no `random(xs: list<T>)`. Fix: plain wap | easy | - | random.md | random of a list picks an item |  
| test_random_wanted.wap | 1 | `random bool` (random of a type value) has no overload taking a Type | medium | - | random.md | random bool is a bool |  
| test_evaluation_wanted.wap | 1 | `eval(text, with:)` is not built (a separate program compiled at run time) | hard | - | evaluation.md, full-evaluation.md | eval runs its text as a separate program, values given explicitly |  
| test_evaluation_wanted.wap | 1 | stale | stale | - | - | test_evaluation_wanted.wap compiled and ran |  
| wap/test_words_wanted.wap | 1 | the types module declares no `i32` (i64 and nat exist). Also, `-7 as i64 % 3` reads as `-7 as (i64 % 3)` and fails with an internal "typing stage reads only kernel forms" message, not a two-readings refusal. With the line parenthesized, only i32 stays red | easy | - | number.md, conversion.md | test_words_wanted.wap compiled and ran |  
| wap/test_subtype_laws.sh | 1 | [Linux] stale | stale | - | - | test_subtype_laws.sh exited 1 |  
| wap/test_playground.sh | 1 | [Linux] headless Chrome does not load the page in the cloud (green on the Mac); environment. Fix: skip (⊘) where there is no browser. The test's own `ls samples/*/*.wap` also fails when run outside the tree root | easy | - | - | the page loads |  
| wap/test_indexing_wanted.wap | 1 | [Darwin] untyped `find "b" in: "abc"` gives "no find has parameters of these names" instead of the ambiguity error between index and position (return-type overloads) | medium | wap-memory | indexing.md | an untyped find is an ambiguity error naming both readings |  
| test_wikipedia.wap | 1 | [Linux] the cloud cannot reach stream.wikimedia.org (green on the Mac); environment. Fix: skip (⊘) when offline | easy | - | world.md | test_wikipedia.wap compiled and ran |  
| test_template.wap | 1 | stale | stale | - | - | test_template.wap compiled and ran |  
| test_runtime_wanted.wap | 1 | an int literal past 64 bits is refused; ints are not unbounded at run time | hard | - | runtime.md, Footguns.md | a whole number past 64 bits stays exact |  
| test_property_wanted.wap | 1 | [Linux] stale | stale | - | - | test_property_wanted.wap compiled and ran |  
| test_multi_value_wanted.wap | 1 | [Linux] stale | stale | - | - | test_multi_value_wanted.wap compiled and ran |  
| test_each_wanted.wap | 1 | `each [1, 2, 3] {it * 10}` used as a value compiles to something `show` cannot take; it fails at run time instead of being refused or mapping | medium | - | each.md | each used as a value maps |  

## Harness notes  
- A refusal with no program line ends a whole _wanted file as "compiled and ran" and hides every later line. Such refusals are raised inside a library body (types.wasm/lists.wap, list_items.wap, lib/*.warp) or carry no location at all (test_type L29). In this batch that hid 16 + 1 lines.  
  Fix, easy: the compiler names the program's call site too. Or wanted_ran bisects the statement, as probes/C/drive.sh does.  
- Hidden reds that reds.txt does not list yet: test_type_wanted `boxed(x) := {…}` and "a nested function's value is its own in each instance", and about 40 in test_pattern_matching_wanted behind its header.  

## Unpinned or edge cases  
- test_type_wanted.wap, "type reports a list's inferred element type": no wiki page says "list of exact", and the canonical output elsewhere is `list<…>` (L64 of the same file expects "list<int>").  
- test_type_wanted.wap, "two enums name each other": the case names `number`, `show` and `block` shadow library words. `number` breaks L42 in the same file. The wiki's example (type.md:136) uses the same names.  
- test_lists_wanted.wap, "Python's fromkeys gives each key one value": the wiki has `fromkeys(ks, value)`; `dict.fromkeys` appears only as the Python original it mirrors.  
- test_maps_wanted.wap, "a single entry in braces is a pair": `{a:1} == (a:1)` appears only inside a wiki comment marked "not yet" (map.md:100).  
- test_storage_wanted.wap, "stored_save(…)" and "a stored table gives its rows back as instances": no wiki page names stored_save or stored_table (the comment names warp's storage.warp).  
- test_wasm_wanted.wap, all 4 lines: no wiki page promises load/wasm_call/wasm_exports.  
- wap/test_effects.wap, "a function changing a list it made itself stays pure": the name says pure but the test expects "Allocation", and L65 expects "Pure" for a function that writes `[]`. The two lines look inconsistent.  
- wap/test_effects.wap, "! Pure on an untyped function nothing calls…": effect.md checks such a claim "for every type it is called with", and nothing calls this function. It is an edge case: uncalled functions are never typed.  
- wap/test_words_wanted.wap, "a word's remainder is Euclidean": `-7 as i64 % 3` relies on `as` binding tighter than `%`, which no wiki page states. It should be parenthesized, or the reading refused with both readings.  

## Duplicates  
- test_type_wanted.wap, "dot(a: vector(number, n), …)" and "one-letter names are found from the arguments": covered by test_subtype_wanted.wap:34-35 (same code, 32; green there).  
- test_type_wanted.wap, "a parameter's type names the parameter before it": covered by test_subtype_wanted.wap:31-32 (same `at(xs: list<T>, p: position(xs))`).  
- test_functions_wanted.wap, "total(xs: numbers) := sum(xs)" and "more arguments than parameters gather into the last, a list": covered by test_argument_wanted.wap:6-7 (identical code and value).  
- test_subtype_wanted.wap, "a subtype may give its own text": covered by test_alias_wanted.wap:9 (`"" + (5 as Color)` is "color 5").  

Totals (206 lines): easy 26, medium 123, hard 15, stale (green now) 42; held by wap-sprint-b 0.  

---  

# Reds triage, batch D  

Source: rows.tsv (cloud run of main, 12-18), every `_wanted` file re-run locally with a private copy of run.sh's  
`wanted_ran` (probes/stage-D; no other local differences), probes in data/sprint/reds/probes/.  
Held by wap-sprint-b, not triaged: test_matching_wanted.wap (13 lines); test_variants_wanted.wap is not in this batch.  

Stale lines (green in the cloud run and locally; the reds.txt line goes): every `<file> compiled and ran` line of this  
batch's `_wanted` files except markup and repl (alias, async, char, class, constructor, crystal, declaration, equality,  
examples, fields, kotlin, laws, number, pair, pipe, reflection, return, signature, switch, units, unsigned, world,  
[Linux] sound, [Linux] possessive = 24), `test_number_wanted.wap ran to its end`, alias `type Bytes = list of byte`,  
number `(9223372036854775807 as i64) + 1`, pipe `plus_one(x) := x + 1`, wap/test_native.sh `wap check and wap trust  
are wap verify, with a note` [Linux], `wap format prints the program in canonical spelling`, `wap format check lists  
each line that would change and exits 1` (both ✓ in the cloud and with the installed wap here) = 31 lines.  
Not stale though rows.tsv says NOT IN RESULTS: wap/test_library.sh `lib/logic.wap verifies` and `laws/logic.wap  
verifies` are red (their result lines have no `, expected`, so join.py missed them).  
Tag fixes: switch `describe(v) := …` is in reds.txt twice, [Darwin] and [Linux]: one untagged line. wap/test_traits.wap's  
[Darwin] line is red on Linux too: untagged.  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_number_wanted.wap | 8 | an int is a 64-bit word at run time, not unbounded: sums, products, shifts and powers past 2^63 wrap (card exact-int-run) | hard | - | number.md | an int sum past the largest word is exact |  
| test_number_wanted.wap | 6 | a division of ints gives a float, not an exact quotient: numerator/denominator see a float, 1/0 gives ∞ instead of raising, 2/3 prints as 0.666… | hard | wap-finish | number.md | divisions of integers are exact |  
| test_number_wanted.wap | 1 | no `decimal` type for `as decimal` | medium | - | number.md | text((1/3) as decimal) |  
| test_number_wanted.wap | 1 | the overline repeating-decimal literal `0.3̅` is not read | medium | - | number.md | 0.3̅ * 3 |  
| test_number_wanted.wap | 1 | the float suffix `0.1f` is not read | medium | - | Footguns.md | 0.1f + 0.2 ≈ 0.30000000000000004 |  
| test_number_wanted.wap | 1 | element-wise `.*` has no overload for two plain numbers | easy: `.*(a: number, b: number)` in wap/types | - | number.md | 3 .* 3 |  
| test_number_wanted.wap | 2 | ⌊ ⌋ ⌈ ⌉ live in math; the program has no `use math` (with it, ⌊2.7⌋ is 2) | easy: test adds `use math`, or the circumfix moves to wap/types | - | number.md | ⌊2.7⌋ |  
| test_number_wanted.wap | 2 | `x /= 2` on an `x: int` gives a float and is refused | medium | - | number.md | x7 /= 2 |  
| test_number_wanted.wap | 2 | postfix percent `10%` and `% of` are not read | medium | - | number.md | 50 % of 200 |  
| test_number_wanted.wap | 1 | number words `one plus two` are not read | medium | - | number.md | one plus two |  
| test_number_wanted.wap | 2 | `↑` (power) and `↓` (log) are not defined | easy: two operator rows + functions in wap/types (or lib/math) | - | number.md | 2 ↑ 3 |  
| test_number_wanted.wap | 1 | the vulgar-fraction literal `3½` is not read | medium | - | number.md | 3½ |  
| test_number_wanted.wap | 1 | i32 is no type `is` and `as` know (types/words.wap card t8b-words; i64 works) | medium | wap-finish | number.md | i32 wraps as the machine does |  
| test_number_wanted.wap | 1 | unary minus binds tighter than ^: -2^2 gives 4 | easy: precedence row in wap/types/operators.wap | - | Footguns.md | a unary minus binds weaker than ^: -2^2 |  
| test_fast_ints_wanted.wap | 5 | an int is a 64-bit word at run time, not unbounded: sums, products, shifts and powers past 2^63 wrap (card exact-int-run) | hard | - | number.md | 24! is exact: factorial(24) |  
| test_fast_ints_wanted.wap | 1 | a law over i64 is not checked at run time, so `try … else "violated"` gets the wrapped value | hard | wap-finish | Footguns.md | a law over i64 is violated where the square wraps: square_word(3037000500) |  
| test_switch_wanted.wap | 2 | no `switch value { key: … }` word (a map body; number keys also hit "a map's keys are words or texts") | easy: a `switch(value, cases: map)` library function, once number-keyed maps read | - | switch.md | switch picks the case of the value's key |  
| test_switch_wanted.wap | 1 | `case` before a match arm is not lowered | medium | - | switch.md | case may stand before a case |  
| test_switch_wanted.wap | 4 | several keys for one arm (`1 \| 2`, `1 or 2`, `1, 2`, `0 or text`) are not matched | medium | - | switch.md | or lists several keys for one case |  
| test_switch_wanted.wap | 2 | a range as a match key (`0 to 12`, `13...19`, `65..`) is read as an enum case | medium | - | switch.md | a range as key takes every value in it |  
| test_switch_wanted.wap | 2 | a guard `n if n < 0` in an arm is refused as a parameter | medium | - | switch.md | if after a key adds a condition |  
| test_switch_wanted.wap | 3 | a type-word arm `i: int =>` is refused as two readings, because the test's own top-level `i = 0` (line 20) is a variable around the match | easy: test renames its `i` (then the form itself shows) | - | switch.md | a type word as key tests and names the value |  
| test_switch_wanted.wap | 1 | a while loop has no value (show finds no overload) | medium | - | switch.md | a while loop's value is its last body value |  
| test_switch_wanted.wap | 1 | Kotlin's `when x { 1 -> …; else -> … }` is not read as a match | medium | - | switch.md | Kotlin's when is a match |  
| test_async_wanted.wap | 2 | a task in a place typed as a value is not awaited (`awaited: int = go {…}`) | medium | - | async.md | a task put into a place typed as a value is awaited |  
| test_async_wanted.wap | 2 | `once task finishes: …` is not read | medium | - | async.md | once a task finishes its handler runs |  
| test_async_wanted.wap | 2 | a Channel cannot be iterated by `for v in ch` (no next()/#) | easy: next() on Channel in lib/tasks.wap or lib/channels.wap | - | async.md | a channel hands values from one task to another until it is closed |  
| test_async_wanted.wap | 7 | `shared x = …` is no declaration (the tasks and awaits after it follow) | hard | - | async.md | a shared array is reached by every task, adding atomically |  
| test_async_wanted.wap | 2 | `go for` is not read | medium | - | async.md | go for runs each iteration as a task and ends when all did |  
| test_class_wanted.wap | 1 | an instance has no positional read `Spot(2, 3)#1` | medium | - | class.md | an instance built by position reads by position |  
| test_class_wanted.wap | 2 | a field `name: "?"` is read as a type, not a default | medium | - | class.md | a field given a value declares its default |  
| test_class_wanted.wap | 1 | a member `double := v * 2` without parentheses is no getter | medium | - | class.md | a body definition without parentheses is a getter |  
| test_class_wanted.wap | 1 | a map with all the fields does not fit a class extending none | medium | - | class.md | a map with all the fields fits a class extending none |  
| test_class_wanted.wap | 1 | lib/units declares no dimension types (`Length`, `length`) | easy: `type length = Quantity where …` in lib/units.wap | - | unit.md | measured(d: Length) := d |  
| test_class_wanted.wap | 1 | a number does not convert into a class-typed place (5 → 5m) | medium | - | class.md | a conversion to the class fits a place typed by it |  
| test_class_wanted.wap | 4 | a type name of several words (`full name`, `unsigned int`, `long long`) is not one name | medium | - | class.md | a class name of several words is one name |  
| test_constructor_wanted.wap | 2 | init does not run for an instance written in braces, so its fields lack values | medium | - | constructor.md | init runs for an instance written in braces |  
| test_constructor_wanted.wap | 2 | the other languages' constructor names (`constructor`, `__init__`) are no aliases of init, and init's rule wants typed parameters | easy: alias + untyped-parameter rule in wap/sugar/records.wap `constructed` | - | constructor.md | JavaScript's constructor names the init |  
| test_constructor_wanted.wap | 1 | `new` before a class call is not read | easy: one rule dropping `new` | - | constructor.md | new before a class call builds what the call builds |  
| test_constructor_wanted.wap | 1 | an optional (`T?`) field left out of a braced instance is refused instead of being ø | easy: ø default for `T?` fields in wap/sugar/records.wap member_as | - | optional.md | an optional field may be left out |  
| test_fields_wanted.wap | 1 | an optional (`T?`) field left out of a braced instance is refused instead of being ø | easy: ø default for `T?` fields in wap/sugar/records.wap member_as | - | optional.md | an optional field may be left out |  
| test_fields_wanted.wap | 2 | a field `age as int` is refused (a class member is `name: type`) | easy: member rule for `as` in wap/sugar/records.wap | - | field.md | as gives a field its type |  
| test_fields_wanted.wap | 2 | a bare field named like a type (`email`) is not of that type | medium | - | field.md | a field named like a type is of that type |  
| test_fields_wanted.wap | 2 | `email optional` is no field spelling | medium | - | none | optional marks a field as ? does: it may be left out |  
| test_equality_wanted.wap | 1 | function equality (`made(1) == made(1)`) is not decided by proof | hard | wap-finish | equality.md | functions are equal when they give equal results for every argument |  
| test_equality_wanted.wap | 2 | i32 is no type `is` and `as` know (types/words.wap card t8b-words; i64 works) | medium | wap-finish | equality.md | an int is of a type it can become |  
| test_equality_wanted.wap | 1 | `is` between two type values is no subtype test (`type(0) is number` gives no) | medium | - | equality.md | is between types is the subtype test |  
| test_equality_wanted.wap | 1 | `~` has no generic overload calling the class's similar | easy: `~(a: T, b: T) := a.similar(b)` in wap/types/equality.wap | - | equality.md | ~ asks the class's similar |  
| test_equality_wanted.wap | 1 | `===` calls `==`, so a class's own == answers it | easy: wap/types/prelude.wap:280 `===` uses equals(a, b) | - | equality.md | === leaves the class's own == out |  
| test_equality_wanted.wap | 1 | `==(a: T, b: T)` takes an int and a text as one T and says yes (`1 == "1"`) | medium | wap-memory | Footguns.md | a number never equals the text spelling it |  
| test_equality_wanted.wap | 1 | `x is > 5` (is before an operator) is not read | medium | - | equality.md | is puts its left value before an operator |  
| test_equality_wanted.wap | 1 | `is a number` reads `a number` as a call | easy: a rule dropping the article after is, wap/sugar | - | equality.md | is a asks the type only |  
| test_return_wanted.wap | 4 | a union result type `as int or text` is not lowered (def and :=) | medium | - | return.md | a union result type with or, in a def |  
| test_return_wanted.wap | 2 | `def f(…) -> float { return … }` reaches typing unlowered | medium | - | function.md | -> keeps working for the result type |  
| test_return_wanted.wap | 2 | a phrase head `to verb type a, type b as T:` is not declared | medium | - | return.md | a phrase head names its result type after as |  
| test_signature_wanted.wap | 2 | a phrase head `to verb type a, type b as T:` is not declared (here also named like library join) | medium | - | signature.md | a phrase head with types and a result type |  
| test_reflection_wanted.wap | 2 | `dir` lists no fields and methods of an instance, nor keys of a map | easy: dir() over fields()/keys in wap/types (methods need more) | - | reflection.md | dir(p) |  
| test_reflection_wanted.wap | 1 | an instance has no `.class` | medium | - | reflection.md | p4.class == Point4 |  
| test_reflection_wanted.wap | 1 | a function has no `.dump` / `.body` (both checks share the reds name `\`) | hard | - | reflection.md | \"${area3.dump}\" |  
| test_reflection_wanted.wap | 2 | a function has no `.doc` from its leading text or comment | medium | - | reflection.md | twice.doc |  
| test_reflection_wanted.wap | 1 | a function value has no `.name` | medium | - | reflection.md | f.name |  
| test_alias_wanted.wap | 2 | numerals in a list<byte> place are refused, and list<byte> has no value layout | medium | - | alias.md | a type alias of a list type |  
| test_alias_wanted.wap | 1 | `"" + x` of a subtype ignores the subtype's own text() | medium | - | alias.md | a subtype's printing joins a text: "" + (5 as Color) |  
| test_pipe_wanted.wap | 1 | piping into an overloaded library word (`\|root`) finds no overload | medium | - | pipe.md | piping into the library words: 2\|square\|root is root(square(2)) |  
| test_pipe_wanted.wap | 1 | `(f\|g)` of two functions reads as a union type, not a composition | medium | - | pipe.md | (f\|g)(x) is g(f(x)) |  
| test_examples_wanted.wap | 1 | a map of mixed values (int or map) cannot read a path `.c.d` | medium | - | examples.md | a tree of maps reads a path of keys |  
| test_examples_wanted.wap | 2 | an overloaded operator passed bare (`fold +`) is refused as several functions | medium | - | examples.md | fold + makes a sum |  
| test_char_wanted.wap | 2 | `text#2 = char` has no set(text, text, int) | easy: set() in wap/types/texts.wap | - | char.md | # sets a character safely |  
| test_char_wanted.wap | 1 | `count graphemes of: text` is not read (count takes no function) | medium | - | char.md | count graphemes of a text counts the characters a reader sees |  
| test_units_wanted.wap | 1 | `as km` reads the unit as a function | medium | - | unit.md | as picks the unit shown |  
| test_units_wanted.wap | 1 | lib/units declares no dimension types (`Length`, `length`) | easy: `type length = Quantity where …` in lib/units.wap | - | unit.md | a quantity's name is its type |  
| test_unsigned_wanted.wap | 4 | a type name of several words (`full name`, `unsigned int`, `long long`) is not one name | medium | - | unsigned.md | unsigned int is C's uint32 |  
| test_pair_wanted.wap | 2 | a named tuple `(a:1 b:2 c:3)` reaches typing unlowered | medium | - | pair.md | a group of pairs in round brackets is a named tuple |  
| test_crystal_wanted.wap | 2 | a map literal with number keys is refused (keys are words or texts) | medium | - | crystal.md | a map with number keys needs no commas |  
| test_laws_wanted.wap | 2 | a recursive function without a result type is refused (wiki writes `fact(n) := …` bare) | medium | - | laws.md | a law of a recursive function leaves the program's value alone |  
| test_world_wanted.wap | 1 | a field read on an `any` (a feed's JSON event, `.title`) is refused | medium | - | world.md | an edit is a map with a title |  
| test_kotlin_wanted.wap | 1 | `0 ⋁ 0 ∧ 1` gives no, not 0: `and` with a falsy int left side gives a bool | medium | - | kotlin.md | ⋁ and ∧ are or and and, ∧ binding tighter |  
| test_declaration_wanted.wap | 1 | `do x` of a charged block finds no `do` (the block already ran) | medium | - | do.md | do runs a block as a call does |  
| test_markup_wanted.wap | 1 | a tag call with named arguments and a block (`a(href: …) { … }`) is not lowered, and that refusal carries no line, so the harness cannot drop the statement and the whole file is red | medium (the line on core/rules/lowering.wap not_lowered: easy) | - | html.md | test_markup_wanted.wap compiled and ran |  
| test_repl_wanted.wap | 1 | lib/repl exists only as repl.warp and needs eval of a text (`compile`), which wap lacks | hard | - | none | test_repl_wanted.wap compiled and ran |  
| test_draw_wanted.wap | 1 | writing `canvas.width` keeps the default 640×480 canvas: no property setter | medium | - | graphics.md | writing canvas.width and canvas.height makes a canvas of that many pixels |  
| test_graphs.wap | 5 | the test expects one-character texts shown in single quotes; wap shows every text in double quotes | easy: test rewrite (wiki/char.md) | - | char.md | breadth first |  
| test_version.wap | 1 | a `word` parameter given a quoted text keeps its quotes, so lib/version.wap reads `"1` as a part | easy: lib/version.wap takes `written: text` (or the word parameter strips quotes) | - | function.md | test_version.wap compiled and ran |  
| wap/test_native.sh | 1 | [Linux] the standalone native wap does not build: the cloud's C compiler has no `#embed` | easy: a fallback (xxd -i) in the native build script | - | cli.md | a standalone wap runs a program and verifies a file with no seed folder beside it |  
| wap/test_native.sh | 1 | [Linux] wap verify prints a `certificates: …` line the check does not expect | easy: the line only with an option, or the check drops it | wap-finish | cli.md | wap verify gives each axiom and law its verdict, from any folder |  
| wap/test_native.sh | 1 | with --no-gc a growing list traps `allocation size too large`, not `GC heap out of memory` (also here) | easy: extensions/native/run.wap said_vector names that trap too, or the check greps it | - | cli.md | a run without a collector stops once it has allocated its heap |  
| wap/test_library.sh | 1 | lib/logic.wap `Prop(b: bool): Prop := b == yes` is refused by value type | medium | wap-finish | proof.md | lib/logic.wap verifies |  
| wap/test_library.sh | 1 | proofs/logic.wap reads `h.right` of an And, which has no such field | medium | wap-finish | proof.md | laws/logic.wap verifies |  
| wap/test_samples.sh | 1 | [Darwin] about 130 of the 227 headless samples fail (missing forms, `@gpu`, `on frame`, golf one-liners, lib/pga.warp gone) | hard (one line over many causes: split into per-sample cards; pga.warp → pga.wap is easy) | - | none | every headless sample compiles |  
| wap/test_modules.wap | 1 | a compiled module and the program using it hold separate copies of a file both use | medium | - | use.md | a compiled module and the program using it share the values of a file both use |  
| wap/test_traits.wap | 1 | a failed generic trial leaks a refusal without a line ("line ø of") instead of answering no | medium | wap-memory | trait.md | a type a generic word's trial cannot type does not do the trait, and the trial leaves no hint |  
| wap/test_frames_wanted.wap | 1 | frames' finished() is not called at the run's end for a program using frames (calling it by hand prints bye) | medium | - | signal.md | on exit runs once the run ends |  
| wap/test_universe_refusals_wanted.wap | 2 | a plain build does refuse both programs, but in the typer's words ("this gives Type(1)…", "no box takes (Type)"), not the kernel's `refused by …` that refused_by reads | easy: test rewrite, or drop (see below) | wap-finish | universe.md | a universe never holds itself |  

## Unpinned or edge cases  

- test_fields_wanted.wap, `class Card { id: int, email optional }` and `optional marks a field as ? does: it may be left out`: no wiki page writes `x optional`; field.md and optional.md promise only `email?`.  
- test_graphs.wap, all 5 lines (`the cheapest path`, `A* with a heuristic finds the same path`, `breadth first`, `depth first`, `the minimum spanning tree`): the test looks wrong; it pins one-character texts shown as `'b'`, while wiki/char.md says texts show in double quotes whatever their length.  
- test_switch_wanted.wap, `describe(v) := …` and `a type word as key tests and names the value`: the test looks wrong; its own later `i = 0` makes the arm `i: int` read two ways, and the compiler rightly refuses.  
- wap/test_universe_refusals_wanted.wap, both lines: the test looks wrong; it asks a plain build for the kernel's `refused by …` wording, but a plain build proves nothing. The plain typer already refuses both programs, and test_theory.wap:14-15 checks the kernel's refusal through wap verify.  
- test_fast_ints_wanted.wap, `a law over i64 is violated where the square wraps`: the test looks wrong; it expects a law to be checked at run time in a plain build (`try … else "violated"`), and plain builds run no law checks.  
- test_kotlin_wanted.wap, `⋁ and ∧ are or and and, ∧ binding tighter`: an edge case (ints used as truth values under ⋁/∧), though wiki/kotlin.md lists it.  
- test_number_wanted.wap, `x7` / `x7 /= 2`: possibly contradicts wiki/number.md itself. It says an `x: int` keeps a whole number after `/=` but also that "a fraction reaching a declared int result is an error".  

## Duplicates  

- test_units_wanted.wap, `as picks the unit shown`: test_unit_wanted.wap:6 has the same line (same name, code and expected value).  

Totals (batch D, 194 lines without matching's 13): easy 40, medium 92, hard 31, stale 31 (wap-sprint-b holds test_matching_wanted.wap: 13).  

---  

# Red-test triage, batch E  

Sources: rows.tsv (today's cloud run of main) and Mac runs of this tree (reds-sprint = origin/main) on a private stage:  
probes/wanted-E.sh (run.sh's wanted_ran, private folder) → probes/run-E.txt; probes/scripts-E.sh (one_run for  
test/wap scripts) → probes/scripts-E*.txt; single-form probes probes/E-*.wap. `[Darwin]` lines were judged on the Mac.  

Shared causes (same sentence wherever they occur):  
- **GLOBAL-IN-BLOCK**: a block written at a call site that assigns a main-level variable is refused as an outer-variable write needing `global`, though wiki/block.md (`c = 0; twice { c += 1 }; c # 2`) and wiki/signal.md (`n = 0; whenever x > 5 { n += 1 }`) write it bare (wiki/charged.md §3 says the opposite; with `global c` it runs: probes/E-block-1.wap).  
- **NO-SHOW**: the run's last value has no show (an optional, a task, a class holding a function, a trait box), so the run stops at its end (probes/E-show-1/3/4.wap).  
- **OVERLOAD-AS-VALUE**: an overloaded function name passed as a value (`xs.map(area)`) is refused as ambiguous instead of dispatching per argument; `xs.map(x => area(x))` works (probes/E-trait-1/2.wap).  
- **BLOCK-OF-IT**: a block using `it` is not read as a one-parameter lambda: "nothing defines it" (`words.map {it.length}`, probes/E-it-1.wap).  
- **LINELESS-REFUSAL**: a refusal printed without a source line (`line ø`) cannot be dropped by the _wanted harness, so the whole file stops and its other lines go unjudged.  
- **CLOUD-ENV**: the cloud lacks something the Mac has (network: curl CONNECT 403; SDL3); green on the Mac.  
- **GREEN**: not red on the Mac today (and not in the cloud's fails): green now? (stale reds.txt line).  

| file | lines | cause | difficulty | owner | wiki | example check name |  
|---|---|---|---|---|---|---|  
| test_trait_wanted.wap | 4 | OVERLOAD-AS-VALUE | medium (core: an ambiguous name in value position eta-expanded to a dispatching lambda) | wap-memory | trait.md "Dispatch" | a list of a trait holds values of different classes |  
| test_trait_wanted.wap | 10 | a value boxed into `list<shape>`/`list<Comparable>` is mistyped (the box's word field: "this gives function, the field holds (any) -> any: (Fn (v: any) perimeter(value))") and its box has no show; the later checks and the `perimeter` lines only follow from it | medium | wap-memory | trait.md | shapes: list<shape> = [square(2), circle(1)] |  
| test_trait_wanted.wap | 2 | LINELESS-REFUSAL: `hum(x: T) := x.volume` gets instantiated at any and refused as "this calls hum(any) (line ø of )"; the whole file stops (with that line blanked the file runs: probes/trait/) | medium | wap-memory | trait.md | hum(x: T) := x.volume |  
| test_trait_wanted.wap | 3 | GREEN once the hum line is dropped (glow, "a generic word does a trait's word…", "a call that asks that answer…") | - | - | trait.md | a call that asks that answer gives the no value |  
| test_signal_wanted.wap | 8 | GLOBAL-IN-BLOCK (whenever, on change, on set, once, and their 4 checks); the test also watches plain variables where the wiki writes `x = signal(0)` (with signal + `global` all four run: probes/E-signal-5.wap) | medium | - | signal.md "Variable listeners" | whenever runs each time the condition becomes true |  
| test_signal_wanted.wap | 6 | a change listener's block gets neither `it` nor `value` (lib/signals.wap `act` takes no argument; BLOCK-OF-IT), and a `:=` getter is no signal its listeners watch | medium | - | signal.md | it is the new value in a change listener |  
| test_signal_wanted.wap | 1 | `on every day at 9:00 {…}`: "wap does not lower this form" (lib/timers.wap has no calendar phrase) | medium | - | signal.md | on every day at 9:00 { morning = 2 } |  
| test_signal_wanted.wap | 3 | a signal named by an unquoted phrase (`emit stop the machine` / `on stop the machine`) is not read: "nothing defines the" | medium | - | signal.md | a signal's type is its name, unquoted |  
| test_signal_wanted.wap | 1 | GREEN (compiled and ran) | - | - | signal.md | test_signal_wanted.wap compiled and ran |  
| test_errors_wanted.wap | 4 | `default`, `otherwise`, `failing`, `except`, `rescue` are no aliases of `??` ("nothing defines default") | easy (wap/types/operators.wap: alias rows of `??`) | - | Error.md | default gives a fallback for a missing key |  
| test_errors_wanted.wap | 1 | `assert c else "text"` is not read: "nothing defines else" | medium (a sugar rule `assert $c else $m` → `assert($c, $m)`) | - | Error.md, try.md | assert … else raises the text after else |  
| test_errors_wanted.wap | 4 | `try X finally Y` is not built ("nothing defines finally"), its checks follow | medium | - | Error.md | r = try 10/2 finally n = 7 |  
| test_errors_wanted.wap | 2 | a bare `try 10 ÷ 0` without else/catch is not built ("nothing defines try … field of int") | medium | - | Error.md | quotient = try 10 ÷ 0 |  
| test_errors_wanted.wap | 1 | `effects of` an untyped function nothing calls is refused ("write their types, guarded(x: int)"); the wiki passage is marked `not yet` | medium | wap-finish | Error.md "Failing functions" | effects of a function that can fail name Fail, try removes it |  
| test_errors_wanted.wap | 2 | an Error assigned to an `int?` variable is refused ("this gives Error or int, the name holds int?") | medium | wap-memory | Error.md "Errors are values" | held_negative: int? = negative_refused(0 - 1) |  
| test_errors_wanted.wap | 1 | the postfix test `r failed` reads `failed` as a value, ambiguous between failed(Error) and failed(T); `failed(r)` works (probes/E-failed-2/3.wap) | medium | - | Error.md | an Error held in a failable variable is tested by failed |  
| test_errors_wanted.wap | 1 | `10 ÷ 0` traps (wasm integer divide by zero) instead of raising a catchable Error | easy (wap/types/prelude.wap: ÷ and % raise on a zero divisor) | - | Error.md | an integer divided by zero raises, as any error |  
| test_errors_wanted.wap | 1 | GREEN (compiled and ran) | - | - | Error.md | test_errors_wanted.wap compiled and ran |  
| test_operator_wanted.wap | 2 | `↑` and `↓` have operator rows but no definitions ("nothing defines ↑ … field of int") | easy (wap/types/numbers.wap: ↑(x, n), ↓(x, b)) | - | operator.md, number.md | 2↑3 |  
| test_operator_wanted.wap | 2 | no `log(x, base)` (nor its list form) | easy (wap/types/numbers.wap) | - | operator.md | log(1000, 10) |  
| test_operator_wanted.wap | 1 | `⊼` has no operator row nor definition | easy (wap/types/operators.wap + prelude) | - | operator.md, keyword.md | yes ⊼ yes |  
| test_operator_wanted.wap | 1 | `yes & no` is the int bit-and (`&(int, int)`), so the check gets an int | easy (wap/types/prelude.wap: &(bool, bool) with the `and` hint) | - | operator.md, &.md | yes & no |  
| test_operator_wanted.wap | 1 | no `≈` of a bool and an int | easy (wap/types) | - | operator.md (HTML comment only) | yes ≈ 2 |  
| test_operator_wanted.wap | 2 | no general `+(text, T)` / `+(T, text)` showing the other side | easy (wap/types/texts.wap) | - | operator.md "Operator overloading" | a text plus a float shows the float |  
| test_operator_wanted.wap | 1 | `length of characters in "hello"`: "no # takes (function)" in lists.wap | medium | - | operator.md, iteration.md | length of characters in "hello" |  
| test_operator_wanted.wap | 2 | a field's plural on a list (`people.names`, `names of people2`) is not the field of each item | medium | wap-memory | operator.md | people.names |  
| test_operator_wanted.wap | 1 | a binder `(a∈ℕ) => …` is refused: "a parameter is a name, or a name and its type" | medium (sugar rule ∈ in a binder → `a: nat`) | - | operator.md "element colon" | a binder a∈ℕ is a: nat |  
| test_operator_wanted.wap | 1 | GREEN (compiled and ran) | - | - | operator.md | test_operator_wanted.wap compiled and ran |  
| test_data_wanted.wap | 10 | the quoting form `data (…)`, `data {…}`, `data […]` is not built: data reads as an undefined name (no node, line, column, kept comments, symbols) | hard | - | data.md | quoted code remembers its line |  
| test_data_wanted.wap | 1 | `parse("(1 2")` gives the text back instead of raising an Error try catches | medium | - | data.md | a text that does not parse is an error try catches |  
| test_data_wanted.wap | 1 | `parse` gives an any, so the node words (`parsed.op`) are not found | medium | wap-memory | data.md | the node words read parsed data |  
| test_data_wanted.wap | 1 | GREEN (compiled and ran) | - | - | data.md | test_data_wanted.wap compiled and ran |  
| test_block_wanted.wap | 6 | GLOBAL-IN-BLOCK (if_not, repeats, twice and their checks) | medium | - | block.md | a block runs by a call |  
| test_block_wanted.wap | 3 | a parameter named `block` is not typed block: "block: int is no function to call" | easy (core: the parameter typing reads the name block as the type block) | - | block.md | again(n: int, block) := { for i in 1 to n { block() } } |  
| test_block_wanted.wap | 1 | no `times(n, body: block)` (Mac today: "nothing defines times"; the cloud ran it once); also needs GLOBAL-IN-BLOCK | easy (wap/types: times(n: int, body: block)) | - | block.md, keyword.md | times runs a block a number of times |  
| test_block_wanted.wap | 1 | the prefix `code` does not keep its expression as a block: `code_items#2()` is "2: int is no function to call" | medium | - | block.md | code before an expression keeps it as a block |  
| test_block_wanted.wap | 1 | GREEN (compiled and ran) | - | - | block.md | test_block_wanted.wap compiled and ran |  
| test_thread_wanted.wap | 7 | `shared x = …`, `after x return …`, `await`, `cancel` are not built ("no place to assign … shared done = false") | hard | - | thread.md | await of a cancelled task gives the fallback |  
| test_thread_wanted.wap | 1 | NO-SHOW (a task as the run's last value) | easy (wap/types: show of a task) | - | cli.md | go { sleep 1s; done = true } |  
| test_thread_wanted.wap | 1 | GREEN (compiled and ran) | - | - | thread.md | test_thread_wanted.wap compiled and ran |  
| test_for_wanted.wap | 2 | `it` is not bound to the loop variable in a `for x in xs` body | medium | - | for.md, it.md | in for x in xs the variable is also it |  
| test_for_wanted.wap | 2 | Ruby's `for x in xs; …; end` is not read | medium | - | for.md | Ruby's for … end works too |  
| test_for_wanted.wap | 2 | `for x in xs where cond: …` is not read ("nothing defines x") | medium | - | for.md | for x in xs where it is friend takes only the friends |  
| test_for_wanted.wap | 2 | a loop variable named like a class (`for friend in …`): "the emitter reads and sets parameters, locals and globals, not a function" | medium | - | for.md | a loop variable named like a type takes every item |  
| test_for_wanted.wap | 1 | GREEN (compiled and ran) | - | - | for.md | test_for_wanted.wap compiled and ran |  
| test_hex_wanted.wap | 6 | `hex`, `binary`, `bin` are no int subtypes that show as 0x…/0b… (`hex(n)` is a text function giving "ff"; `as hex` names no type) | medium (needs a subtype's own show) | wap-memory | hex.md | x as hex is the same |  
| test_hex_wanted.wap | 1 | the literal `0b101` is not read ("nothing defines b101") | easy (wap/core/parse/atoms.wap number_read: hex_read generalized to a radix) | - | hex.md | binary literals are written with 0b |  
| test_hex_wanted.wap | 1 | GREEN (compiled and ran) | - | - | hex.md | test_hex_wanted.wap compiled and ran |  
| test_it_wanted.wap | 3 | `it` at the top level is not the last statement's value | medium | - | it.md | it is the last statement's value |  
| test_it_wanted.wap | 1 | BLOCK-OF-IT (nested `it` blocks) | medium | - | it.md, block.md | it belongs to the innermost block |  
| test_it_wanted.wap | 2 | `$0`, `$1` are no positional block parameters | medium | - | it.md | $0 and $1 are a block's positional parameters |  
| test_it_wanted.wap | 1 | GREEN (compiled and ran) | - | - | it.md | test_it_wanted.wap compiled and ran |  
| wap/test_type_wanted.wap | 1 | two vectors of different lengths are refused, but as "refused by condition", not by argument type | medium | wap-finish | type.md, Dependent.md | two vectors of different lengths |  
| wap/test_type_wanted.wap | 1 | `3m + 2s` is not refused when compiling (it raises DimensionError at run, test_units.wap:22) | medium | wap-memory | type.md, unit.md | a unit mismatch is found when compiling |  
| wap/test_type_wanted.wap | 1 | `p: int \| text = [1]` is accepted (a union type does not refuse a list) | medium | wap-memory | type.md | a list is no int or text |  
| wap/test_type_wanted.wap | 1 | `wap check` in debug mode prints its certificates report, not the obligations left to the run (cloud result; on the Mac `wap check` ran >9 min on this 2-line program) | hard | wap-finish | type.md "Proved or checked" | in debug mode wap check lists the obligations left to the run |  
| wap/test_type_wanted.wap | 1 | a name given another type inside a loop is refused ("y is given a value of another type in this loop") | medium | - | type.md | a loop that gives a name another type: each round reads what the round before gave it |  
| wap/test_type_wanted.wap | 1 | `char[3]` is no vector of chars ("this gives list<text>, the name holds (Item where …)") | medium | wap-memory | type.md:110 | a type with a length in brackets is a vector of it |  
| wap/test_cli_wanted.wap | 1 | no `exec(text, text)` (lib/os.wap has exec(words: list<text>)) | easy (lib/os.wap overload) | - | cli.md | exec runs a command and gives what it printed |  
| wap/test_cli_wanted.wap | 1 | `wap --sandbox` does not refuse a process ("capability denied" never said) | medium (native host) | - | cli.md | wap --sandbox refuses a process |  
| wap/test_cli_wanted.wap | 1 | a whole-number run value is not the exit status (0, not 42) | medium (native driver) | - | cli.md | a whole-number result is the exit status |  
| wap/test_cli_wanted.wap | 1 | `wap format <file>` leaves the file unchanged (a folder is rewritten, test_cli.wap:24) | easy (CLI format: a file argument written in place like a folder's files) | - | cli.md | wap format writes a file's canonical layout in place |  
| wap/test_cli_wanted.wap | 1 | NO-SHOW (a class holding a function as the run's value, status 1) | easy (wap/types show) | - | cli.md | a run whose value is a class holding a function ends well |  
| wap/test_cli_wanted.wap | 1 | an error in the debug build mode does not name `file.wap:line:` | medium | - | cli.md "Build modes" | an error in the debug build mode names its file and line |  
| test_effects_wanted.wap | 3 | `emit name` with an `on name {…}` handler giving its value is not built ("nothing defines tax_rate") | hard | - | effect.md | an emit gets the value of the program's handler, however deep the call |  
| test_effects_wanted.wap | 2 | `f(x): int ! Pure := x * 2` with an untyped parameter types x as float ("this gives float"); typed `x: int` works (probes/E-effects-1.wap) | medium | - | effect.md "Limits" | ! Pure stands in the signature after the result type |  
| test_effects_wanted.wap | 1 | GREEN (compiled and ran) | - | - | effect.md | test_effects_wanted.wap compiled and ran |  
| test_try_wanted.wap | 1 | `assert c else "text"` is not read: "nothing defines else" | medium (a sugar rule `assert $c else $m` → `assert($c, $m)`) | - | Error.md, try.md | assert … else raises its text |  
| test_try_wanted.wap | 1 | the statement `try item = m[k] else fallback` types item by the map (int), not the union with the fallback | medium | - | try.md | try … else gives a missing value's fallback to the name |  
| test_try_wanted.wap | 2 | `return` inside try and inside catch emits invalid wasm ("type mismatch: expected i64 but nothing on stack") | medium (emit) | - | try.md | return inside try and inside catch leaves the function with its value |  
| test_try_wanted.wap | 1 | GREEN (compiled and ran) | - | - | try.md | test_try_wanted.wap compiled and ran |  
| test_elvis_wanted.wap | 2 | `?:` has no operator row ("the typing stage reads only kernel forms") | easy (wap/types/operators.wap: `?:` row as coalesce, beside `??`) | - | elvis.md | ?: keeps a value that is there |  
| test_elvis_wanted.wap | 1 | `{a: 1}?.a` reads `?.` as a part to call ("int is no function to call") | medium | - | elvis.md | ?. reads the property of a value that is there |  
| test_elvis_wanted.wap | 1 | NO-SHOW (an `int?` as the run's last value) | easy (wap/types: show of T?) | - | cli.md, optional.md | present: int? = 3 |  
| test_elvis_wanted.wap | 1 | GREEN (compiled and ran) | - | - | elvis.md | test_elvis_wanted.wap compiled and ran |  
| wap/test_warning_wanted.wap | 1 | no `warn(text)` word | easy (wap/types: warn prints "warning: …" and runs on) | - | warning.md, keyword.md | warn prints a warning and the program runs on |  
| wap/test_warning_wanted.wap | 2 | the native wap has no `--warnings=<level>` / `--no-hints` options | medium | - | warning.md, cli.md | --no-hints shows warnings from weak up |  
| wap/test_warning_wanted.wap | 1 | a zero-parameter `:=` getter with effects gets no got-it warning at its definition | medium | - | charged.md §3 | a getter whose body has effects gets a got-it warning at its definition (wiki/charged.md) |  
| test_use_wanted.wap | 2 | `version 1.10.0` is read as the float 1.10 and `.0` ("nothing defines 0 … field of float") | medium (reader) | - | use.md | versions compare part by part |  
| test_use_wanted.wap | 1 | a standard module's class (`Color`) is not found without its `use`, as its functions are | medium | - | use.md | a standard module's class works without its use |  
| test_use_wanted.wap | 1 | GREEN (compiled and ran) | - | - | use.md | test_use_wanted.wap compiled and ran |  
| test_optional_wanted.wap | 2 | LINELESS-REFUSAL: a plain result type whose body returns ø is refused ("this gives ø, the function says it gives int: ()"), not read as optional with a warning; the refusal has no line, so the file stops | medium | - | optional.md | a plain result type that can answer ø is read as optional, with a warning |  
| test_optional_wanted.wap | 2 | GREEN once lines 4–5 are dropped (probes/opt/); the `first_word(… t.split(" ").first or return ø …)` line no longer exists in the file (rewritten to spaced_word) | - | - | optional.md | or runs its right side only when the left is missing |  
| test_earthquakes_wanted.wap | 2 | [Linux] CLOUD-ENV: no network (curl CONNECT 403) | easy (cloud setup or [Darwin] tag) | - | world.md | a day's quakes are listed with their place |  
| test_earthquakes_wanted.wap | 1 | [Darwin] the run stops at `<`/`>=` on values held as any: "<: no definition takes these values' types" (lib/earthquakes.wap quakes_now) | medium | wap-speed | world.md | a day's quakes are listed with their place |  
| test_earthquakes_wanted.wap | 1 | [Darwin] GREEN | - | - | world.md | the first quake of the feed has a magnitude |  
| wap/test_sound.sh | 1 | CLOUD-ENV: no SDL3 ("decoding a WAV needs SDL3"); green on the Mac | easy (cloud image: libsdl3-0) | - | sound.md | a saved sound reads back as a sample of its rate, channels and frames |  
| wap/test_sound.sh | 2 | GREEN on both (Mac probe: probes/sound/) | - | - | sound.md | every playing word compiles |  
| test_unicode_wanted.wap | 1 | `\infinity` is not read as its symbol | medium (reader) | - | unicode.md | a backslash name enters its symbol |  
| test_unicode_wanted.wap | 1 | `‖-2‖` after `×` is read as a function ("no * takes (int, function)"); alone it works (test_operators.wap:8) | medium | - | unicode.md, operator.md | the norm bars ‖x‖ give an absolute value |  
| test_unicode_wanted.wap | 1 | GREEN (compiled and ran) | - | - | unicode.md | test_unicode_wanted.wap compiled and ran |  
| test_reference_wanted.wap | 2 | a node literal `a{ b: 2; c{ parent=$a } }` with a back reference: "wap does not lower this form" | hard | - | reference.md | a node refers back to an enclosing node by name with $ |  
| test_reference_wanted.wap | 1 | GREEN (compiled and ran) | - | - | reference.md | test_reference_wanted.wap compiled and ran |  
| test_null_wanted.wap | 2 | a constructor call may not leave out an optional field (`contact("Ann")`: "no contact takes (text)") | medium | wap-memory | null.md | an optional field left out is missing |  
| test_null_wanted.wap | 1 | GREEN (compiled and ran) | - | - | null.md | test_null_wanted.wap compiled and ran |  
| test_lambda_wanted.wap | 1 | BLOCK-OF-IT | medium | - | lambda.md | sort by a block of it orders by its value |  
| test_lambda_wanted.wap | 2 | GREEN ([Darwin] "a lambda giving a list of ints…" passes; [Linux] compiled and ran) | - | - | lambda.md | a lambda giving a list of ints fits a function giving a list of any |  
| test_ampersand_wanted.wap | 1 | no `&` of two functions (composition) | easy (wap/types: &(f, g) := x => g(f(x))) | - | &.md | & between two functions composes them in reading order |  
| test_ampersand_wanted.wap | 1 | prefix `&f` is read as a binary & ("no & takes (Type, function)") | medium | - | &.md, function-pointer.md | &f passes a function |  
| test_ampersand_wanted.wap | 1 | GREEN (compiled and ran) | - | - | &.md | test_ampersand_wanted.wap compiled and ran |  
| wap/test_format_wanted.wap | 2 | `wap format` drops a rule pattern's leading `ø` and the parentheses of `xs#(#xs)` (gives `xs##xs`) | easy (wap/core/format.wap) | - | syntax.md | wap format keeps the parentheses of a count used as a position |  
| test_variants_wanted.wap | 2 | held by wap-sprint-b | - | - | - | - |  
| test_julia_wanted.wap | 1 | `length each words` is read as count(function, list) | medium | - | Julia.md | each applies a function to every item |  
| test_julia_wanted.wap | 1 | GREEN (compiled and ran) | - | - | Julia.md | test_julia_wanted.wap compiled and ran |  
| test_call_wanted.wap | 1 | `-sin 0.0` negates the function `sin` before the call ("no - takes (function)") | medium (parser precedence) | - | call.md | a minus before a call negates it |  
| test_call_wanted.wap | 1 | GREEN (compiled and ran) | - | - | call.md | test_call_wanted.wap compiled and ran |  
| wap/test_trait_wanted.wap | 1 | the type `Comparable list` is no list<Comparable>: "no sorted takes (Comparable list)" | medium | wap-memory | trait.md:117 | a parameter asks for a list of values that conform to a trait |  
| wap/test_records.wap | 1 | [Darwin] fields run together (`{ x: int y: int }`) are refused as an int call, without the fix `x: int; y: int` | medium | - | class.md | fields run together are refused, the fix separating them |  
| wap/test_modules_wanted.wap | 1 | a list pattern inside a rest part (`Run(first, [Text(word)])`) is read as a rest: "[Text(word)] before `...` is no pattern" | medium | - | pattern-matching.md | a pattern's rest part is matched by a list pattern |  
| wap/test_check_wanted.wap | 1 | [Darwin] `wap check app.wap out.wasm` gives the verify report, not the module without proved checks; the provers prove no obligation | hard | wap-finish | cli.md "Proofs", type.md | wap check app.wap out.wasm writes the program without the checks the provers proved |  
| wap/test_check_wanted.wap | 1 | [Darwin] a proof of another statement passed in a function's body is not refused (got "") | hard | wap-finish | type.md "Proved or checked" | a proof of another statement is refused where a function's body passes it |  
| test_universe_wanted.wap | 1 | `type of (1 == 1)` is bool, not Prop | hard | wap-finish | universe.md | the type of a proposition is Prop |  
| test_significant_whitespace_wanted.wap | 1 | GREEN (both checks pass on the Mac) | - | - | significant-whitespace.md | test_significant_whitespace_wanted.wap compiled and ran |  
| test_range_wanted.wap | 1 | a Range shows as its record (`Range{from: 1, last: 4}`), not as written (`1..5`) | easy (wap/types: text/show of Range) | - | range.md | a range shows as written |  
| test_polymarket.wap | 1 | [Linux] CLOUD-ENV: no network (curl CONNECT 403); green on the Mac | easy (cloud setup or [Darwin] tag) | - | world.md | test_polymarket.wap compiled and ran |  
| test_errors.wap | 1 | `"ab"#3` gives "" instead of raising index out of range | easy (wap/types/texts.wap: text # checks its bounds) | - | Footguns.md:470, list.md | a text's place past its end raises, and try catches it |  
| test_collections.wap | 1 | a one-letter text held in a list of any shows as `"a"`, not as the char `'a'` | medium | wap-memory | library-collections.md | a counter counts each value |  

## Unpinned or edge cases  
- test_operator_wanted.wap, "yes ≈ 2": a bool ≈ an int; promised only inside an HTML comment of operator.md:71 (edge).  
- test_signal_wanted.wap, whenever / on change / on set / once lines: the test watches plain variables (`edged = 0`) where signal.md writes `x = signal(0)`; looks wrong, rewrite to signal(…) (GLOBAL-IN-BLOCK stays).  
- test_try_wanted.wap, "try … else gives a missing value's fallback to the name": the fallback is a text for a map of ints (try.md uses a case name); odd type mix.  
- test_for_wanted.wap, "a loop variable named like a type takes every item": a loop variable shadowing a class name (edge; for.md has it, so keep).  
- test_errors_wanted.wap, "effects of a function that can fail name Fail, try removes it": Error.md marks the passage `not yet`, and the untyped never-called `guarded(x)` is refused by design with a fix-it; the test could type x.  
- wap/test_type_wanted.wap, "two vectors of different lengths": it is refused; the line pins only the refusal's category (condition vs argument type).  

## Duplicates  
- test_try_wanted.wap, "assert … else raises its text": same shape and outcome as test_errors_wanted.wap:13 (`try { assert c else "t" } catch e { e.message }`).  
- test_block_wanted.wap, "a block runs by a call" (`twice(body: block) := { body(); body() }; twice { c += 1 }` → 2): same as test_variable_wanted.wap:17–20 (repeat_twice … written → 2); keep one.  

## Side findings  
- On the Mac, `wap verify` says the 135 certificate files of wap-store/wap1-6006eaafda2cabe4 are not signed by allowed_signers, so their proofs are searched; `wap check` on a 2-line program ran >9 min (cloud: seconds).  
- LINELESS-REFUSAL hides 18 lines from every run (15 of test_trait_wanted.wap, 3 of test_optional_wanted.wap).  
- `3 times {…}`: the cloud ran the block once, the Mac today says "nothing defines times".  

Totals (208 lines): easy 36, medium 114, hard 26, green/stale 30, held by wap-sprint-b 2.  
