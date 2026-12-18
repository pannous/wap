# Red tests that look wrong (red-test triage 12-18)  

Each group: the test lines, what they expect, the recommendation. Nothing here was edited; the full rows are in  
data/sprint/reds-easy.md (parts A–E, "Unpinned or edge cases").  

## A. Words the language no longer has: rewrite to today's words (recommended)  
- wap/test_theory_elaborate.wap "any holds a number / a text / a list of anys / nothing" (4): matches `any` by the retired  
  theory prelude's case names (empty, truth, number, words, items); wiki/type.md names no cases. → rewrite with today's  
  `any` cases or drop as unpinned.  
- wap/test_theory_elaborate.wap "a call on a union has the type its declarations give" + 3 union-law siblings: use  
  `Unit` (wiki: Unit means physical units only). → rewrite with a declared one-case enum.  
- wap/test_theory_overloads.wap "a conversion's / an operator's second declaration…" (2): `int.of_nat`, no page names it.  
  → rewrite with `as int`.  
- wap/test_theory_logic.wap "Not is a function to False": `Not` (lib/logic has `not`). → rewrite to `not`.  
- wap/test_theory_prelude_checked.wap "a text of one code point is a char": `Subset.intro[1]`. → rewrite with the  
  char subtype as wiki/char.md writes it.  
- wap/test_theory_effects_wanted.wap (1): a retired prelude word (`pure`). → rewrite to the effect word `Pure`.  
- wap/test_theory_connectives.wap (3), wap/test_theory_logic.wap "Equal at a level", wap/test_theory.wap "yes is not no":  
  write `bool.yes` / `bool.no`; no page writes the values qualified. → plain `yes` / `no`.  
- wap/test_theory_elaborate.wap (4 lines): an enum names a case `yes`/`no`, which reads as the bool value. → rename  
  the cases.  
- wap/test_theory_connectives.wap (5 lines): `And`/`Or` without `use logic` (they live in the opt-in lib/logic). →  
  add `use logic`.  
- wap/test_theory.wap (3): reads `said_of`, which now prints each axiom's verdict as well; `elaborated` gives what the  
  lines expect. → switch to `elaborated`.  

## B. Expected spelling differs from what wap prints (canonical output): fix the expectation (recommended)  
- wap/test_theory_untyped.wap (2), wap/test_theory_overloads.wap "an operator declared for two types…": expect `nat`  
  for a numeral; numerals are `int`. → expect int.  
- wap/test_theory_elaborate.wap "an enum's parameter is found from its cases": expects `Stack(nat)`; wap and  
  wiki/type.md write `Stack<nat>`. → expect Stack<nat>.  
- wap/test_theory_elaborate.wap, wap/test_theory_verify.wap (1 each): refusal wording ("is a Stack<nat>" vs "this gives  
  Stack<nat>"; "nothing defines t…" vs "nothing defines add_zreo"). → expect today's wording.  
- test_graphs.wap (5 lines: cheapest path, A*, breadth first, depth first, minimum spanning tree): expect `'b'`;  
  wiki/char.md shows every text in double quotes. → expect "b".  
- wap/test_subtype_wanted.wap "a type holds a sized list of itself": expects "true"; a bool prints yes (bool.md); the  
  program already gives yes. → expect yes.  
- test_unit_wanted.wap "a glued unit wins over a variable": expects "3 m"; quantities print glued ("3m", the line above  
  says "2.5km"). → expect 3m.  
- test_type_wanted.wap "type reports a list's inferred element type": expects "list of exact"; canonical is  
  `list<…>` (the same file's L64). → expect list<…>.  
- wap/test_type_wanted.wap "two vectors of different lengths": refused already; the line pins only the refusal's  
  category (condition vs argument type). → accept today's refusal.  

## C. The test's own names collide with words: rename in the test (recommended)  
- test_truthiness_wanted.wap "absent: int? = ø", "or gives a default for a missing value": the variable `absent` is an  
  alias of ø; renamed, the probe passes. → rename to `missed`.  
- test_switch_wanted.wap "describe(v) := …", "a type word as key tests and names the value": the file's own `i = 0`  
  makes the arm `i: int` read two ways; the refusal is right. → rename the variable.  
- test_type_wanted.wap "two enums name each other" and the dot lines: the case names `number`, `show`, `block` shadow  
  library words (wiki type.md:136 uses the same names). → rename the cases in test and wiki (interviewer).  
- wap/test_effects_refusals_wanted.wap "a block parameter's condition reads the list before it": the program redefines  
  the prelude's `each`. → rename.  
- test_signal_wanted.wap whenever / on change / on set / once lines: watch plain variables where signal.md writes  
  `x = signal(0)`. → rewrite with signal(…).  

## D. A plain build asked for what only wap verify does (recommended: move to a verify line or drop)  
- wap/test_universe_refusals_wanted.wap (2): wants the kernel's `refused by …` from a plain build; the typer already  
  refuses both, and test_theory.wap:14-15 checks the kernel's refusal through wap verify. → drop as covered.  
- test_fast_ints_wanted.wap "a law over i64 is violated where the square wraps": expects a law checked at run time in  
  a plain build. → a wap verify line.  
- test_proposition_page.wap (2): compares `type of …` (a Type) to a text, so the file does not compile. → compare  
  text(type of …).  

## E. Unpinned or edge cases (no wiki page promises the form; recommended: drop, unless the user wants the form)  
- test_python_wanted.wap (4 checks, 8 lines): Python interop, no wiki page (the cause, `any` map item dispatch, is a  
  real bug and stays carded).  
- test_lsp_wanted.wap (4): the language server, no wiki page.  
- test_wasm_wanted.wap (4): load / wasm_call / wasm_exports, no wiki page.  
- test_storage_wanted.wap "stored_save(…)", "a stored table gives its rows back as instances": no wiki page.  
- test_maps_wanted.wap "a single entry in braces is a pair": only in a map.md comment marked "not yet".  
- test_lists_wanted.wap "Python's fromkeys gives each key one value": the wiki has `fromkeys(ks, value)` only.  
- test_fields_wanted.wap `email optional`: field.md and optional.md promise only `email?`.  
- test_truthiness_wanted.wap "and gives its first operand when it is falsy": `0 and "hi"` mixes int and text.  
- test_operator_wanted.wap "yes ≈ 2": a bool ≈ an int, only in an HTML comment of operator.md:71.  
- test_try_wanted.wap "try … else gives a missing value's fallback to the name": a text fallback for a map of ints.  
- test_kotlin_wanted.wap "⋁ and ∧ are or and and, ∧ binding tighter": ints as truth values (kotlin.md lists it: keep?).  
- wap/test_words_wanted.wap "a word's remainder is Euclidean": `-7 as i64 % 3` relies on `as` binding tighter than  
  `%`, which no page states. → parenthesize.  
- wap/test_effects.wap "! Pure on an untyped function nothing calls…": uncalled functions are never typed (edge).  
- wap/test_theory_elaborate.wap "a word of the language … the theory refused is refused naming its file": pins a  
  refusal of the types module's own π (edge).  
- test_errors_wanted.wap "effects of a function that can fail name Fail, try removes it": Error.md marks it "not yet";  
  the untyped never-called `guarded(x)` is refused by design. → type x.  
- test_number_wanted.wap `x7` / `x7 /= 2`: number.md says an int keeps a whole number after `/=` and also that a  
  fraction reaching an int is an error. → wiki decides (interviewer).  
