# The reds of the last Linux suite, by cause and layer  

Source: test/results.txt (last full Linux suite, commit 67bedb7: 1054 ✗ lines, 406 tests, 3194 ✓), read against test/reds.txt as on origin/main 42cb9b3. No compiler was built or run; the causes are read from the error text, the test files and the sources the errors name. Each ✗ is counted once; 1054 lines in all.  

## How to read this  

- A line's test file comes from test/reds.txt (results.txt names only the check). A check name that two files share can be filed under the wrong one; counts per file are therefore ±1.  
- 'Gone on main?' counts lines that no longer have a line in test/reds.txt (green since, or never in the baseline), or whose baseline line left it between 67bedb7 and 42cb9b3. Baseline lines tagged `[Darwin]` but red here on Linux were counted as still red: their tag says only which system recorded them.  
- Most reds are `_wanted` programs: the wiki's specification of what is not built yet. Their reds are the backlog, not regressions. The theory (`wap/test_theory_*`, `test_proof*`, `*_refusals_wanted`, `test_quotient*`) holds 370 of the lines.  
- **One-type-world**: marked TOUCHED where the cause sits in wap/core/analyze (letters, fits, conditions, matching, dispatch, unify, terms) and arises because a script typer feeds the kernel, expected to change when one typer in the kernel's shapes replaces it; 'untouched' where it sits elsewhere. These marks are expectations from reading, not measurements.  

## Summary  

| # | cause | lines | layer | one-type-world | gone on main? |  
|---|-------|------:|-------|----------------|--------------:|  
| 1 | A check that follows a refused statement | 196 | follows its root | untouched | 0 |  
| 2 | A call or place the typing stage finds no fit for | 145 | core typing: wap/core/analyze dispatch.wap, fits.wap, function_values. | TOUCHED | 1 |  
| 3 | A wrong value or output of a feature that runs | 97 | mixed: lib | partly | 10 |  
| 4 | A spelling that reads as a bare undefined name | 65 | sugar/rules + extensions | untouched (reading, not typing) | 0 |  
| 5 | A theory program names a word the types module or typer lacks | 63 | lib | TOUCHED | 0 |  
| 6 | The kernel never refuses what the test wants refused | 55 | core typing | TOUCHED | 1 |  
| 7 | `wap verify` reports a different verdict | 45 | extension: wap/prove | partly | 0 |  
| 8 | A theory program refused by an unrelated gap | 43 | mixed: core typing | partly TOUCHED (quotient and law typing) | 0 |  
| 9 | A declaration form the lowering or reader does not read | 37 | sugar/rules | untouched (shape stage) | 0 |  
| 10 | Platform: Linux lacks a host tool or library | 30 | Linux-only platform / native host | untouched | 14 |  
| 11 | The kernel refuses what the script typer made of a function | 28 | core typing: wap/core/analyze/terms.wap | TOUCHED | 0 |  
| 12 | A refusal of another kind than wanted | 26 | core typing | TOUCHED | 0 |  
| 13 | `type of` / signature shown by the typer is the script type | 23 | core typing: analyze/types.wap, letters.wap | TOUCHED | 0 |  
| 14 | A block, handler or closure's write to an outer name is lost, or the handler never runs | 22 | core typing: analyze/variables.wap and scope.wap | untouched by the typer swap except varia | 0 |  
| 15 | A type word a test uses is not declared | 21 | lib: wap/types | untouched | 0 |  
| 16 | Effect names printed or refused differently | 19 | core typing: analyze/effects.wap | TOUCHED | 0 |  
| 17 | A test program's own summary line | 15 | none: derived line | n/a | 3 |  
| 18 | `shared`, `final`, `var`, `position p =` and `as` before an assignment | 13 | sugar/rules: wap/core/rules/lowering.wap | untouched | 0 |  
| 19 | A definition named by a value word | 12 | core analyze declarations | untouched | 0 |  
| 20 | A block assigns a name that is global | 11 | core typing: analyze/variables.wap | touched only where variables.wap moves | 0 |  
| 21 | Integers past 64 bits are not exact | 11 | types module + emitter | untouched | 0 |  
| 22 | A theory form `wap does not lower this form yet` | 10 | sugar/rules + analyze/inductives.wap | TOUCHED | 0 |  
| 23 | `a type may depend only on values the program computes without acting` | 10 | core typing: analyze/terms.wap, effects.wap, recursion.wap | TOUCHED | 0 |  
| 24 | Image files cannot be read | 10 | native host | untouched | 0 |  
| 25 | `this list has no item at this place` inside wap verify | 10 | extension: wap/prove | untouched | 0 |  
| 26 | An unsolved letter leaks into a message | 10 | core typing: unify.wap, letters.wap | TOUCHED | 0 |  
| 27 | Shown text uses double quotes where the wiki shows single | 7 | lib/format | untouched | 0 |  
| 28 | Axiom lines leak into the shown results | 7 | extension prove / analyze | TOUCHED | 0 |  
| 29 | `->` in a law statement | 5 | sugar/reader: wap/core/type_notation.wap | partly | 0 |  
| 30 | The emitter has no layout for a type | 4 | emitter: wap/core/emit/values.wap | untouched | 0 |  
| 31 | `And.intro` takes its fields by position | 4 | core typing: analyze/data.wap | TOUCHED (constructors in the elaborator) | 0 |  

## 1. A check that follows a refused statement  

**Cause.** The line is only the fallout: an earlier statement of the same test program was refused (or read as a bare name), so the later `check(…)` names something never defined: `nothing defines this name…`. It disappears with its root cause, which is one of the 'spelling' causes below (mostly the statement list of `n_stmt`, `n_assign`, `n_form`).  

**Count.** 196 of 1054. Gone on main? 0.  

**Test files.** `test_keyword_wanted.wap` 25, `test_operator_wanted.wap` 10, `test_errors_wanted.wap` 8, `test_number_wanted.wap` 7, `test_data_wanted.wap` 6, `test_node_wanted.wap` 6 …  

**Examples.**  
- `test_agnostic_wanted.wap: an indented block after a colon is the braced one` → `got nothing defines this name, neither the program nor the library: check("an indented block after a colon is the braced one", example.field, 1), expected it compiles`  
- `test_alias_wanted.wap: a type alias of a list type` → `got nothing defines f, neither as a function nor as a field of list<int>: check("a type alias of a list type", f([0x00, 0x61, 0x73, 0x6D]), 4), expected it compiles`  

**Layer of the fix.** follows its root; no fix of its own (edge: none)  

**One-type-world.** untouched  

## 2. A call or place the typing stage finds no fit for  

**Cause.** Overload dispatch and fit refuse a call the wiki says works: scalar words broadcasting over a list or map, a name or `&f` used as a function value, `|`/`&` between functions, `#` of a Type, Channel or class, a declared `i64`/class/alias parameter given an int, `this gives X, the place holds Y`, labelled arguments, class fields given by position. Partial split of the 145: broadcast over list/map 15, `this gives X, place holds Y` 13, value called as function 10, several functions have this name 10, `#` of a non-list 8, `&`/`|` between functions 6, labels 5, `i64` parameter from int 5, class fields 4, the rest one-off words (`sum`, `join`, `date`, `await`, `set`, `count`).  

**Count.** 145 of 1054. Gone on main? 1.  

**Test files.** `test_keyword_wanted.wap` 10, `test_lists_wanted.wap` 7, `test_fast_ints_wanted.wap` 6, `test_operator_wanted.wap` 6, `test_broadcasting_wanted.wap` 5, `test_number_wanted.wap` 5 …  

**Examples.**  
- `test_alias_wanted.wap: f(b: Bytes) := #b` → `got no # takes (Bytes): #(xs: list) as int, line 8 of list_items.wap; #(xs: list<T>, at: int) as T, line 14 of list_items.wap; #(r: Range) as int, line 45 of types.wasm; #(r: Range, at: int)`  
- `test_ampersand_wanted.wap: & between two functions composes them in reading order` → `got no & takes (function, function): &(a: int, b: int) as int, line 53 of prelude.wap; define &(a: function, b: function) to take them: check("& between two functions composes them in readin`  

**Layer of the fix.** core typing: wap/core/analyze dispatch.wap, fits.wap, function_values.wap, calls.wap; broadcasting is a lib/types overload or one general rule (card), the `&`/`|` forms are libs of plain wap first  

**One-type-world.** TOUCHED: dispatch, fits, function_values and unify are what the one typer replaces; re-measure these after it lands, most `no X takes` lines are fit failures of the script typer  

## 3. A wrong value or output of a feature that runs  

**Cause.** The program compiles and runs but the value differs from the wiki: `0, expected 3`, `"5", expected "color 5"`, a text upper-casing, `⌊x⌋` needing `math`, `1/0` trapping instead of raising, `x.upper!` not writing back, a pipe `(f|g)(x)`, Unicode `ß`, wap check/help/format outputs, `wap check` text, overload ambiguity. No single cause: each is its own gap in a lib, the CLI, or an extension.  

**Count.** 97 of 1054. Gone on main? 10.  

**Test files.** `(file unknown)` 10, `test_number_wanted.wap` 7, `test_switch_wanted.wap` 6, `test_keyword_wanted.wap` 5, `wap/test_cli_wanted.wap` 4, `wap/test_overloading_wanted.wap` 4 …  

**Examples.**  
- `test_alias_wanted.wap: a subtype's printing joins a text: "" + (5 as Color)` → `got "5", expected "color 5"`  
- `test_channels_wanted.wap: send v to ch is ch.send(v)` → `got receive on a channel no task sends to: every task has ended, expected it runs`  

**Layer of the fix.** mixed: lib (types), extensions, native host CLI (wap/extensions/native); several are edge cases to drop (`upper knows all of Unicode`, `x7`, `a counter counts each value`)  

**One-type-world.** partly: only the typing-visible ones (`this gives …`, pipe, overload ambiguity, `subtype list<nat>`)  

## 4. A spelling that reads as a bare undefined name  

**Cause.** A statement the wiki spells (`go { … }`, `await x`, `on change x { … }`, `emit`, `data { … }`, `to kill a dog { }`, `after done return …`, `try … finally`, `x like y`, `$0`, `<-`, `def f(n, i=2)`, `inc := add_two(1, _)`, `✅`, `10·byte`) is read as an expression naming an undefined word. No rule or declaration for the spelling exists; the compiler cannot read it two ways, it simply has no reading.  

**Count.** 65 of 1054. Gone on main? 0.  

**Test files.** `test_keyword_wanted.wap` 7, `test_matching_wanted.wap` 5, `test_async_wanted.wap` 4, `test_data_wanted.wap` 3, `test_for_wanted.wap` 3, `test_functions_wanted.wap` 3 …  

**Examples.**  
- `test_agnostic_wanted.wap: example:` → `got nothing defines this name, neither the program nor the library: example:, expected it compiles`  
- `test_alias_wanted.wap: type Bytes = list of byte` → `got nothing defines this name, neither the program nor the library: type Bytes = list of byte, expected it compiles`  

**Layer of the fix.** sugar/rules + extensions (a table row or `rewrite` rule first; features come from the user), or a library function where plain wap says it (`on`, `go`, `await`)  

**One-type-world.** untouched (reading, not typing)  

## 5. A theory program names a word the types module or typer lacks  

**Cause.** Theory test programs (laws, proofs, quotients) use words (`Equal`, `And`, `Exists`, `refl`, `recursor`, `check` at a type of level, `char`, `vector`, `do`, `rational`, `fraction`, `lift`, …) that are unknown (`refused by unknown name`), already claimed by a function every program has, or take no `Type`-argument (`no recursor takes (Type)`, `no check takes (text, Type(1), Type(2))`). The vocabulary lives in wap/types plain wap and is typed by the script typer which cannot take types as arguments.  

**Count.** 63 of 1054. Gone on main? 0.  

**Test files.** `test_proof_wanted.wap` 12, `test_quotient_wanted.wap` 10, `wap/test_theory_elaborate.wap` 8, `wap/test_theory_subtypes.wap` 7, `wap/test_effects_refusals_wanted.wap` 4, `wap/test_theory_recursors_wanted.wap` 3 …  

**Examples.**  
- `test_proof_wanted.wap: law swap(a: int, b: int): a + b + 0 == b + a := by add_zero, add_commutes` → `got nothing defines this name, neither the program nor the library: law swap(a: int, b: int): a + b + 0 == b + a := by add_zero, add_commutes, expected it compiles`  
- `test_proposition_wanted.wap: True has its proof` → `got nothing defines intro, neither as a function nor as a field of Node: check("True has its proof", type of True.intro, True), expected it compiles`  

**Layer of the fix.** lib (wap/types vocabulary: nat, Equal, And, Exists, quotient, vector) plus core typing (types as values, universe levels in call fits)  

**One-type-world.** TOUCHED: types as ordinary arguments and levels are exactly what one type world provides; most of these are expected to go with it  

## 6. The kernel never refuses what the test wants refused  

**Cause.** `got "", expected "refused by value type / pattern / statement / set again / undecidable condition / unproved condition / effect / argument type / cannot find / quotients"`: the program compiles silently. A refusal the theory specifies is not made at all (a proof of the wrong type, a non-covering match, an `if` on an undecidable proposition, a type reading the world, a unit or length mismatch, `--strict` with unproved conditions).  

**Count.** 55 of 1054. Gone on main? 1.  

**Test files.** `wap/test_theory_elaborate.wap` 14, `wap/test_proposition_refusals_wanted.wap` 4, `wap/test_theory_subtypes.wap` 4, `wap/test_type_wanted.wap` 4, `wap/test_kernel_pitfalls_wanted.wap` 3, `wap/test_proof_refusals_wanted.wap` 3 …  

**Examples.**  
- `wap/test_kernel_pitfalls_wanted.wap: a type depends on no reading of the world` → `got "", expected "refused by effect"`  
- `wap/test_proof_refusals_wanted.wap: a wrong proof is refused` → `got "", expected "refused by value type"`  

**Layer of the fix.** core typing (analyze/conditions, laws, inductives, matching coverage, effects) feeding the kernel's checks; the kernel/elaborator must be called for these programs  

**One-type-world.** TOUCHED: these refusals come from kernel terms; with one typer in the kernel's shapes most are expected to be produced. Likely stay red until the elaborator covers laws (parked theory forms)  

## 7. `wap verify` reports a different verdict  

**Cause.** `Untested` where `Proved` is wanted, `Assumed`/`Proved` swapped, a counterexample line missing: the prover (wap/prove) does not decide refl, induction, hypothesis or `by` steps the test gives, or the property tester finds nothing to try.  

**Count.** 45 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_verify.wap` 13, `wap/test_theory_connectives.wap` 7, `wap/test_proof_refusals_wanted.wap` 4, `wap/test_theory_induction.wap` 4, `wap/test_theory_verify_wanted.wap` 3, `wap/test_quotient_refusals_wanted.wap` 2 …  

**Examples.**  
- `wap/test_proof_refusals_wanted.wap: a fold computes in a law as in a run` → `got "folded: folded.wap a definition is named by a word, and this name reads as a value (null, yes, a number …): rename it: law folded: [1, 2, 3].fold(0, (total, x) => total * 10 + x) == 123`  
- `wap/test_proposition_refusals_wanted.wap: refl proves a == a for any number` → `got "same.wap the kernel refuses what typing made of this function: refused by value type: 163#1 same (int where (Call >= it 0)) -> statement is declared a (n: nat) -> 145#56 == (int, int) -`  

**Layer of the fix.** extension: wap/prove (decision of laws), with kernel normalisation  

**One-type-world.** partly: it reads the typed law terms, so a better typer feeds it; the prover step itself is its own work  

## 8. A theory program refused by an unrelated gap  

**Cause.** The residue of the theory suites: `axioms of x names no definition`, `emitter has no value layout for the type And(a, b)`, quotient `fraction` vs `quotient[u]` mismatch, `==` on functions, effect handlers, `a by names a law …`, rational/set data. Each a single gap.  

**Count.** 43 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 12, `wap/test_theory_verify.wap` 5, `test_quotient_wanted.wap` 4, `wap/test_theory_subtypes.wap` 4, `test_proof_wanted.wap` 3, `wap/test_effects_refusals_wanted.wap` 3 …  

**Examples.**  
- `test_proof_wanted.wap: a by names a law the program does not define` → `got this name reached the typing stage unbound: check("a by names a law the program does not define", type of swapped, type of a …, expected it compiles`  
- `test_proposition_wanted.wap: a statement over every n is a proposition` → `got (Call == (Call + n n) (Call * 2 n)) is no type: check("a statement over every n is a proposition", type of ((n: nat) -> n + n == …, expected it compiles`  

**Layer of the fix.** mixed: core typing (quotients, unify), emitter (layouts of proof-typed values), prove extension  

**One-type-world.** partly TOUCHED (quotient and law typing)  

## 9. A declaration form the lowering or reader does not read  

**Cause.** `to move piece from a to b := …`, `shifted(x, from a, to b)` (prepositions in the head), `?:` and `eval` (`the typing stage reads only kernel forms`), `class aged { age as int }`, `class Order { id: int, email }`, `numbered = {1:2 3:4}`, `match` guards and `or` keys, `ø` as a name, `...rest`: the shape rules leave a form the later stages refuse by name.  

**Count.** 37 of 1054. Gone on main? 0.  

**Test files.** `test_argument_wanted.wap` 6, `test_switch_wanted.wap` 4, `test_fields_wanted.wap` 3, `test_iteration_wanted.wap` 3, `test_keyword_wanted.wap` 3, `test_return_wanted.wap` 3 …  

**Examples.**  
- `test_argument_wanted.wap: to move piece from a to b := piece + a - b` → `got wap does not lower this form yet: to move piece from a to b := piece + a - b, expected it compiles`  
- `test_crystal_wanted.wap: numbered = {1:2 3:4}` → `got a map's keys are words or texts: numbered = {1:2 3:4}, expected it compiles`  

**Layer of the fix.** sugar/rules (shape and declaration rules) in wap/sugar/records.wap, wap/core/rules/lowering.wap; keys of the parser for maps  

**One-type-world.** untouched (shape stage); lowering errors `the typing stage reads only kernel forms` are the script typer's boundary and move with it  

## 10. Platform: Linux lacks a host tool or library  

**Cause.** `wasmtime`, `lean`, `/usr/bin/time` not on PATH; SDL3 for WAV decoding; MIDI not built on Linux; `libwarp_wasmtime.so` missing for `wap build`; `warp verify is not in warp yet` (native host verb); sample folder; guard scripts in test/wap/test_guardrails (one-fit, long-file, repeated-code, …) fail where the script needs a tool or path. None is a language bug.  

**Count.** 30 of 1054. Gone on main? 14.  

**Test files.** `(file unknown)` 14, `wap/test_guardrails.wap` 7, `wap/test_proof_refusals_wanted.wap` 3, `wap/test_cli_wanted.wap` 2, `wap/test_proposition_refusals_wanted.wap` 2, `wap/test_native.sh` 1 …  

**Examples.**  
- `wap/test_cli_wanted.wap: wap build makes an executable that runs without wap` → `got "./app: error while loading shared libraries: libwarp_wasmtime.so: cannot open shared object file: No such file or directory", expected "hi"`  
- `wap/test_guardrails.wap: one-fit` → ``  

**Layer of the fix.** Linux-only platform / native host (wap/extensions/native), and CI image packages  

**One-type-world.** untouched  

## 11. The kernel refuses what the script typer made of a function  

**Cause.** `the kernel refuses what typing made of this function: refused by value type: 163#2 r …`: a function with a block-local name, a range walk (`for`), an `if` without `else`, a nested loop, a `match` over mutually named enums or a text/list item read is typed by the script typer in shapes the kernel does not accept as a term.  

**Count.** 28 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_statements.wap` 17, `wap/test_theory_measures.wap` 4, `wap/test_theory_elaborate.wap` 3, `wap/test_theory_subtypes.wap` 3, `test_proof_wanted.wap` 1  

**Examples.**  
- `test_proof_wanted.wap: law double_three: double(3) == 6 := refl` → `got the kernel refuses what typing made of this function: refused by value type: 159#5 double_three () -> statement is declared a 141#52 == (int, int) -> bool(159#1 double(int) (int) -> int `  
- `wap/test_theory_elaborate.wap: a match takes apart one of two enums that name each other` → `got "mutual_match.wap the kernel refuses what typing made of this function: refused by value type: 163#18 two () -> statement is declared a 145#56 == (int, int) -> bool(163#17 length (forest`  

**Layer of the fix.** core typing: wap/core/analyze/terms.wap (term building) from the script typer's output; statements→lets  

**One-type-world.** TOUCHED: this is the core of the one-type-world change; all of these are expected to move  

## 12. A refusal of another kind than wanted  

**Cause.** `refused by unknown name` or `value type` where `condition`, `effect`, `argument type`, `unproved condition` or nothing refused is wanted: the program is refused early by name resolution before the check the test pins can run.  

**Count.** 26 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_arithmetic.wap` 6, `wap/test_theory_subtypes.wap` 4, `wap/test_kernel_pitfalls_wanted.wap` 3, `wap/test_theory_effects.wap` 2, `wap/test_theory_logic.wap` 2, `wap/test_theory_prelude_checked.wap` 2 …  

**Examples.**  
- `wap/test_kernel_pitfalls_wanted.wap: the witness of an exists is not projected` → `got "refused by argument type", expected "refused by elimination"`  
- `wap/test_theory_arithmetic.wap: a name's value is known while the block reads on` → `got "refused by value type", expected ""`  

**Layer of the fix.** core typing (order of checks; scope before laws)  

**One-type-world.** TOUCHED: the order and kind of refusal follow the typer's phases; recheck after the rewrite  

## 13. `type of` / signature shown by the typer is the script type  

**Cause.** The elaborator shows `function`, `int`, `bool`, `Type` where the wiki shows `nat -> nat`, `nat`, `Prop`; calls through `any`/unions are refused (`this calls size(any)`); `the typing stage reads only kernel forms: type of count(nat, …)`.  

**Count.** 23 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 8, `wap/test_theory_overloads.wap` 6, `wap/test_theory_statements.wap` 3, `wap/test_theory_untyped.wap` 3, `wap/test_theory_logic.wap` 2, `wap/test_theory_connectives.wap` 1  

**Examples.**  
- `wap/test_theory_connectives.wap: a choice by a comparison is a choice of data` → `got "function", expected "nat -> bool"`  
- `wap/test_theory_elaborate.wap: a function's binder takes its type from the one wanted` → `got "int\nint: Axiom\nzero: Axiom\nf: twice.wap refused by value type: this gives function, the function says it gives () -> Type: f: (x: Type) -> Type := x => x", expected "int"`  

**Layer of the fix.** core typing: analyze/types.wap, letters.wap (letters and type display), unify.wap  

**One-type-world.** TOUCHED: letters, fits, unify, terms — directly the script typer's output being replaced  

## 14. A block, handler or closure's write to an outer name is lost, or the handler never runs  

**Cause.** `0, expected 3`: `repeats 3 { n += 1 }`, `whenever`/`on change`/`once` handlers, `go` tasks, `for … { total += x }` in handlers leave the counter at 0 or run no round. Together with `n_global` (the refusal `this could change the Global x … write let x = …`) it is one story: a block parameter writing the caller's variable.  

**Count.** 22 of 1054. Gone on main? 0.  

**Test files.** `test_keyword_wanted.wap` 6, `test_signal_wanted.wap` 6, `test_block_wanted.wap` 5, `test_async_wanted.wap` 2, `test_for_wanted.wap` 2, `test_variable_wanted.wap` 1  

**Examples.**  
- `test_async_wanted.wap: once a task finishes its handler runs` → `got 0, expected 7`  
- `test_block_wanted.wap: a parameter declared block takes a block` → `got 0, expected 1`  

**Layer of the fix.** core typing: analyze/variables.wap and scope.wap (a block's assignment target), effects for `signal`/`async` runtime libs  

**One-type-world.** untouched by the typer swap except variables.wap; the runtime of signals/tasks is lib  

## 15. A type word a test uses is not declared  

**Cause.** `is: i32 names no type and no test`, and `index`, `position`, `hex`, `binary`, `decimal`, `path`, `km`: the vocabulary of a domain is missing from the types module, so `x as i32` and `is hex` cannot be read.  

**Count.** 21 of 1054. Gone on main? 0.  

**Test files.** `test_conversion_wanted.wap` 4, `test_enum_wanted.wap` 3, `test_keyword_wanted.wap` 3, `test_equality_wanted.wap` 2, `test_hex_wanted.wap` 2, `test_number_wanted.wap` 2 …  

**Examples.**  
- `test_conversion_wanted.wap: as! wraps an int into an i32: 2^40` → `got is: i32 names no type and no test: define a type i32, or i32(x): bool: check("as! wraps an int into an i32: 2^40", 2 ^ 40 as! i32, 0), expected it compiles`  
- `test_enum_wanted.wap: as index counts a case from 0` → `got is: index names no type and no test: define a type index, or index(x): bool: check("as index counts a case from 0", Coin.Dime as index, 2), expected it compiles`  

**Layer of the fix.** lib: wap/types (declare the types as classes or enums; vocabulary is library, never core)  

**One-type-world.** untouched  

## 16. Effect names printed or refused differently  

**Cause.** `(Div Fail)` where `Div`, `Pure` where `Allocation`, `refused by effect` wanted: effects of recursion, loops and handlers are classified coarser or finer than the spec.  

**Count.** 19 of 1054. Gone on main? 0.  

**Test files.** `wap/test_effects_refusals_wanted.wap` 9, `wap/test_theory_effects.wap` 9, `wap/test_theory_measures.wap` 1  

**Examples.**  
- `wap/test_effects_refusals_wanted.wap: a recursion on a number divided by 2 under a guard ends` → `got "Div", expected "Pure"`  
- `wap/test_theory_effects.wap: a function that only computes is Pure` → `got "Fail", expected "Pure"`  

**Layer of the fix.** core typing: analyze/effects.wap  

**One-type-world.** TOUCHED: effects are computed from typing; expect change with the typer  

## 17. A test program's own summary line  

**Cause.** `test_X.wap compiled and ran` or `ran to its end` is red because the program has red checks, or it was cut short by a guard. Duplicates of the reds already counted.  

**Count.** 15 of 1054. Gone on main? 3.  

**Test files.** `(file unknown)` 3, `test_charged_wanted.wap` 1, `test_meta_wanted.wap` 1, `test_optional_wanted.wap` 1, `test_pattern_matching_wanted.wap` 1, `test_rules.wap` 1 …  

**Examples.**  
- `test_charged_wanted.wap: test_charged_wanted.wap compiled and ran` → ``  
- `?: test_cut_short.sh ran to its end` → ``  

**Layer of the fix.** none: derived line (delete from the count)  

**One-type-world.** n/a  

## 18. `shared`, `final`, `var`, `position p =` and `as` before an assignment  

**Cause.** `no place to assign: a name, a variable, a part or an item`: a modifier word before the name makes the left side no place. All the declaration modifiers read the same way.  

**Count.** 13 of 1054. Gone on main? 0.  

**Test files.** `test_async_wanted.wap` 3, `test_as_wanted.wap` 2, `test_indexing_wanted.wap` 2, `test_thread_wanted.wap` 2, `test_constant_wanted.wap` 1, `test_final_wanted.wap` 1 …  

**Examples.**  
- `test_as_wanted.wap: person as text = "Joe"` → `got no place to assign: a name, a variable, a part or an item: person as text = "Joe", expected it compiles`  
- `test_async_wanted.wap: once finishing finishes: handled = 7` → `got no place to assign: a name, a variable, a part or an item: once finishing finishes: handled = 7, expected it compiles`  

**Layer of the fix.** sugar/rules: wap/core/rules/lowering.wap (assignment targets); a declaration table row per modifier (vocabulary is a table row, not a rule per word)  

**One-type-world.** untouched  

## 19. A definition named by a value word  

**Cause.** `a definition is named by a word, and this name reads as a value (null, yes, a number…)`: law or definition names such as `map`, `fold`, `one`, `other` collide with the value words.  

**Count.** 12 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 9, `wap/test_theory_measures_wanted.wap` 2, `wap/test_theory_values.wap` 1  

**Examples.**  
- `wap/test_theory_elaborate.wap: 'other' stands for the cases left out` → `got "match_other.wap a definition is named by a word, and this name reads as a value (null, yes, a number …): rename it: enum True: Prop { yes }", expected "Prop"`  
- `wap/test_theory_measures_wanted.wap: the kernel's map gives the list the run's map gives` → `got "map_kernel.wap a definition is named by a word, and this name reads as a value (null, yes, a number …): rename it: law doubled: Equal(list<int>, map([3, 1, 2], x => x * 2), [6, 2, 4]) :`  

**Layer of the fix.** core analyze declarations (declare stage name check)  

**One-type-world.** untouched  

## 20. A block assigns a name that is global  

**Cause.** `this could change the Global ran … or make a new variable here: write let ran = …` (block, signal, charged tests): the refusal is correct under today's rule; the wiki lets a block parameter write the caller's variable.  

**Count.** 11 of 1054. Gone on main? 0.  

**Test files.** `test_signal_wanted.wap` 4, `test_block_wanted.wap` 3, `test_keyword_wanted.wap` 2, `test_charged_wanted.wap` 1, `test_variable_wanted.wap` 1  

**Examples.**  
- `test_block_wanted.wap: if_not 0>1 { ran = 1 }` → `got this could change the Global ran (line 4:1) or make a new variable here: write 'let ran = …' for a new one, 'global ran = …' for the program's: if_not 0>1 { ran = 1 }, expected it compil`  
- `test_charged_wanted.wap: unless(no, {set_by_block = 5})` → `got this could change the Global set_by_block (line 24:1) or make a new variable here: write 'let set_by_block = …' for a new one, 'global set_by_block = …' for the program's: unless(no, {se`  

**Layer of the fix.** core typing: analyze/variables.wap  

**One-type-world.** touched only where variables.wap moves  

## 21. Integers past 64 bits are not exact  

**Cause.** `12345678901234567890 is too big for an i64`, `2^70` gives 0, `24!` wraps: the int word is i64; the wiki's `int` is unbounded and `i64` the machine word.  

**Count.** 11 of 1054. Gone on main? 0.  

**Test files.** `test_number_wanted.wap` 7, `test_fast_ints_wanted.wap` 3, `test_runtime_wanted.wap` 1  

**Examples.**  
- `test_fast_ints_wanted.wap: a plain int stays exact: 2^62 * 4` → `got "0", expected "18446744073709551616"`  
- `test_number_wanted.wap: (9223372036854775807 as i64) + 1` → `got -9223372036854775808 is too big for an i64: a program computes with whole numbers past 2^63 exactly once its ints are exact when it runs; until then a law states it, or a float holds it `  

**Layer of the fix.** types module + emitter (an exact int kind), not typing  

**One-type-world.** untouched  

## 22. A theory form `wap does not lower this form yet`  

**Cause.** `enum nat: Type { zero: nat, succ(n: nat): nat }`, `enum Decidable(p: Prop): Type { … }`, `law … := calc …`: an inductive declaration with a `Type` result or a proof-term form has no lowering rule.  

**Count.** 10 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_numbers_wanted.wap` 4, `wap/test_theory_elaborate.wap` 3, `test_proof_wanted.wap` 1, `wap/test_effects_refusals_wanted.wap` 1, `wap/test_theory_recursors_wanted.wap` 1  

**Examples.**  
- `test_proof_wanted.wap: law swap_steps(a: int, b: int): a + b + 0 == b + a := chain` → `got wap does not lower this form yet: law swap_steps(a: int, b: int): a + b + 0 == b + a := chain, expected it compiles`  
- `wap/test_effects_refusals_wanted.wap: a head with no result type takes the limit alone` → `got "claim_alone.wap wap does not lower this form yet: greet(name) ! IO := print(name)", expected "x\nIO"`  

**Layer of the fix.** sugar/rules + analyze/inductives.wap (declaration of inductives)  

**One-type-world.** TOUCHED: inductive declarations move with the typer (inductives.wap)  

## 23. `a type may depend only on values the program computes without acting`  

**Cause.** A law's statement calls a function whose effect the analysis cannot prove pure (recursive functions, those with `Div`): `law double_even … Equal(shift(…))` is refused.  

**Count.** 10 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 7, `test_proof_wanted.wap` 1, `wap/test_theory_measures_wanted.wap` 1, `wap/test_theory_values.wap` 1  

**Examples.**  
- `test_proof_wanted.wap: law double_even(n: nat): Even(double(n)) :=` → `got a type may depend only on values the program computes without acting: law double_even(n: nat): Even(double(n)) :=, expected it compiles`  
- `wap/test_theory_elaborate.wap: a proof by induction` → `got "double_even.wap a type may depend only on values the program computes without acting: law double_even(n: nat): Even(double(n)) := match n { zero => Even.zero; success …\ndouble_even.wap`  

**Layer of the fix.** core typing: analyze/terms.wap, effects.wap, recursion.wap (measures)  

**One-type-world.** TOUCHED: purity of a callee is read from the elaborated function  

## 24. Image files cannot be read  

**Cause.** `cannot read …/rgb.png`, `…/color.jpg`: the PNG and JPEG decoders fail on Linux (no SDL3 image backend); the program wrote the file, reading back fails.  

**Count.** 10 of 1054. Gone on main? 0.  

**Test files.** `wap/test_png.wap` 7, `wap/test_jpeg_wanted.wap` 3  

**Examples.**  
- `wap/test_jpeg_wanted.wap: a YCbCr JPEG's size and colors` → `got "cannot read color.jpg", expected "16x8 #fe0000 #0000fe"`  
- `wap/test_png.wap: an RGB PNG's size and colors` → `got "cannot read rgb.png", expected "16x8 red blue"`  

**Layer of the fix.** native host (Linux decoding)  

**One-type-world.** untouched  

## 25. `this list has no item at this place` inside wap verify  

**Cause.** The verification helper of the tests crashes in the property tester (a list read past its end) instead of printing a verdict: `add_zero: this list has no item at this place`. Both `Tested` and `FAILED` lines of test_theory_verify are lost.  

**Count.** 10 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_verify.wap` 8, `wap/test_proof_refusals_wanted.wap` 1, `wap/test_theory_induction.wap` 1  

**Examples.**  
- `wap/test_proof_refusals_wanted.wap: a law whose proof module is left out is Tested` → `got "double_even: this list has no item at this place", expected "double_even: Tested"`  
- `wap/test_theory_induction.wap: a law over a number is proved by induction, its step by an earlier law and the h` → `got "successor_equal: zero_add.wap a type may depend only on values the program computes without acting: law successor_equal(a: nat, b: nat, h: Equal(nat, a, b)): Equal(nat, nat.success …\nz`  

**Layer of the fix.** extension: wap/prove (the tester's list read); a runtime bug on Linux to confirm  

**One-type-world.** untouched  

## 26. An unsolved letter leaks into a message  

**Cause.** `the unknown item type α49 settles to nat …, which it cannot hold`: the unifier's placeholders are shown to the user and a `match`/recursion over `nat` fails to settle `α`.  

**Count.** 10 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 4, `wap/test_theory_recursors_wanted.wap` 2, `wap/test_theory_logic.wap` 1, `wap/test_theory_nested.wap` 1, `wap/test_theory_quotients_wanted.wap` 1, `wap/test_theory_verify.wap` 1  

**Examples.**  
- `wap/test_theory_elaborate.wap: a match computes` → `got "the unknown item type α35 settles to nat match_computes.wap 1:6.zero, which it cannot hold\nthe unknown item type α35 settles to any, which it cannot hold", expected ""`  
- `wap/test_theory_logic.wap: an exists is proved by its witness and a proof for it` → `got "exists_witness.wap refused by value type: this gives Exists(int, _15), the function says it gives exists n: where(where(int, (Call => it (Call >= it 0))), (Call => it (Call == (Call + n`  

**Layer of the fix.** core typing: unify.wap, letters.wap  

**One-type-world.** TOUCHED: letters/unify are what the rewrite replaces  

## 27. Shown text uses double quotes where the wiki shows single  

**Cause.** `got "[\"a\", \"b\"]", expected "['a', 'b']"`: a list of one-character texts is printed with `"` not `'`.  

**Count.** 7 of 1054. Gone on main? 0.  

**Test files.** `test_graphs.wap` 5, `test_collections.wap` 1, `test_subtype_lists_wanted.wap` 1  

**Examples.**  
- `test_collections.wap: a counter counts each value` → `got "[3, \"a\"]", expected "[3, 'a']"`  
- `test_graphs.wap: the cheapest path` → `got "[\"home\", \"b\", \"a\", \"work\"]", expected "[\"home\", 'b', 'a', \"work\"]"`  

**Layer of the fix.** lib/format (shown results); canonical-output decision to confirm  

**One-type-world.** untouched  

## 28. Axiom lines leak into the shown results  

**Cause.** `int: Axiom`, `num: Axiom` printed after the wanted `Type`/`num`: the elaborator lists the prelude's primitives as axioms when a program's own name needs them.  

**Count.** 7 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_elaborate.wap` 4, `wap/test_theory.wap` 3  

**Examples.**  
- `wap/test_theory.wap: one definition at two levels: a value` → `got "num\nnum: Axiom\nthree: Axiom", expected "num"`  
- `wap/test_theory_elaborate.wap: a letter's type is found from the argument` → `got "Type\nint: Axiom", expected "Type"`  

**Layer of the fix.** extension prove / analyze (what an axiom report lists)  

**One-type-world.** TOUCHED: which names are axioms depends on how the typer sees `int`  

## 29. `->` in a law statement  

**Cause.** `-> writes a function type; a function value is written with =>`: Pi types in statements of `injection`, `bijection`, `not` are refused by the reader (type_notation).  

**Count.** 5 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory_subtypes_wanted.wap` 4, `wap/test_theory_connectives.wap` 1  

**Examples.**  
- `wap/test_theory_connectives.wap: not of a proposition is a proposition` → `got "-> writes a function type; a function value is written with =>: '(a, b) => a + b': (Call -> x no)\nnot_prop.wap this calls not (line 160 of prelude.wap), which wap refuses; first: -> wr`  
- `wap/test_theory_subtypes_wanted.wap: a function giving different results for different arguments is an injection` → `got "injection.wap -> writes a function type; a function value is written with =>: '(a, b) => a + b': next: nat ↣ nat := x -> x + 1", expected "injection(nat, nat)"`  

**Layer of the fix.** sugar/reader: wap/core/type_notation.wap  

**One-type-world.** partly: the type is then read by the typer  

## 30. The emitter has no layout for a type  

**Cause.** `the emitter has no value layout for the type ? yet`: `class Animal { name: "?" }`, `Length`, `data` as a parameter type.  

**Count.** 4 of 1054. Gone on main? 0.  

**Test files.** `test_class_wanted.wap` 2, `test_dsl_wanted.wap` 1, `test_script_wanted.wap` 1  

**Examples.**  
- `test_class_wanted.wap: class Animal { name: "?" }` → `got the emitter has no value layout for the type ? yet: class Animal { name: "?" }, expected it compiles`  
- `test_dsl_wanted.wap: query(q: data) := q` → `got the emitter has no value layout for the type data yet: query(q: data) := q, expected it compiles`  

**Layer of the fix.** emitter: wap/core/emit/values.wap  

**One-type-world.** untouched  

## 31. `And.intro` takes its fields by position  

**Cause.** `intro takes a value for each of its fields: left, right`: a constructor of an enum case written as a call.  

**Count.** 4 of 1054. Gone on main? 0.  

**Test files.** `wap/test_theory.wap` 2, `wap/test_theory_logic.wap` 2  

**Examples.**  
- `wap/test_theory.wap: an enum's case is declared under its type's name` → `got "enum_case.wap intro takes a value for each of its fields: left, right: type of And.intro", expected "(a: Prop) -> (b: Prop) -> a -> b -> And(a, b)"`  
- `wap/test_theory_logic.wap: And.intro takes both proofs` → `got "and_intro.wap intro takes a value for each of its fields: left, right: type of And.intro", expected "(a: Prop) -> (b: Prop) -> a -> b -> And(a, b)"`  

**Layer of the fix.** core typing: analyze/data.wap  

**One-type-world.** TOUCHED (constructors in the elaborator)  

## Assumptions  

- Cascades (`n_cascade`) are split from their roots by the shape of the message (a `check(…)` naming an undefined word) and not traced statement by statement; the root forms are in `n_stmt`, `n_assign` and `n_form`.  
- The sub-split of the fit cause is by message pattern and partial; a handful of lines may sit in a neighbouring cause.  
- Where the baseline names a line under a different file than the one that failed here, the first listed file was used.  
