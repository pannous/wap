# Specification contradictions and unresolved interactions

The source of each reference is the [Wap wiki](https://github.com/pannous/wap/wiki) at `d0683b84587d5e422d5207cdf7c8a837440fee6b` unless a repository path is given. Use the source Markdown for line numbers. Test names ending in wanted express goals. This is a specification audit. No entry claims a reproduced compiler defect.

Read the first four cases below before resolving notation. Identical surface expressions can ask for a truth value, a proof or a runtime decision. Also compare the independent observations about substitution under types, numbers and syntax. They share one proposed rule in [Minimal Wap](minimal-wap.md). Cross-cutting issues intentionally appear in more than one context.

## Logic and computation

These are specification conflicts or missing rules. The examples distinguish designs without claiming a compiler failure.

### 1. What does `type of (1 == 1)` print?

[universe.md:3–13](https://github.com/pannous/wap/wiki/universe) says `Prop`. [proposition.md:3,18–20,50–53](https://github.com/pannous/wap/wiki/proposition) says `bool` for equations and uses a proposition as a type when asking for evidence. Both answers have acceptance examples in `test/test_universe_wanted.wap:8` and `test/test_proposition_wanted.wap:4–5`. The latter also expects `Prop` for an explicitly formed dependent function type at line 21.

**Proposed rule.** A bare comparison has type `bool`, true or false. As a proof requirement, the same statement denotes its evidence type in `Prop`. A dependent function type returning evidence belongs to `Prop`. The query must give the same answer when a value has been named, passed through identity or placed in a list. A literal alias between the two classifiers would require a decision about finite elimination below.

### 2. Can two Boolean cases silently derive excluded middle?

[bool.md:1](https://github.com/pannous/wap/wiki/bool) and [decidability.md:11–20,30](https://github.com/pannous/wap/wiki/decidability) make bool finite. [proposition.md:156–162](https://github.com/pannous/wap/wiki/proposition) requires an explicit classical dependency for general excluded middle.

**Counterexample.** By the two cases, prove `∀ b: bool, b or not b`. Instantiate with an arbitrary proposition `P`. If both steps are unrestricted in constructive mode, the proof derives excluded middle without naming the axiom. An implementation checking only for calls named `excluded_middle` cannot detect this.

**Proposed rule.** Finite elimination requires a decision for its subject. If a proof uses Boolean cases on an arbitrary proposition, mark the classical dependency at elimination. Carry a required decision through generic instantiation and module interfaces. Under `use constructive`, accept a case split on a computed comparison, refuse the arbitrary instance, and reach the same verdict through an identity function. Alternatively restrict the domain of finite quantification explicitly to decidable values. Unify the surface predicate notation either way.

### 3. Enumeration and decision are independent

[decidability.md:11–26](https://github.com/pannous/wap/wiki/decidability) promises executable finite quantifiers and denies algorithms for all quantifiers over naturals. [effect.md:50–53](https://github.com/pannous/wap/wiki/effect) propagates noncomputability from callees. Take `∀ b: bool, P` for a noncomputable P independent of b. Enumerating two inputs still requires deciding P. Conversely `∀ n: nat, n == n` has the constant decision yes by reflexivity. A subtype of a finite type may lack a decision for membership.

**Proposed rule.** The default enumerator needs a finite enumeration and executable membership and predicate tests. Otherwise require a separate algorithm with a checked equivalence or report that this expression has no executable decision available. A verifier's search budget governs effort only. Preserve an explicit negative test for noncomputable predicates inside finite loops.

### 4. A mathematical conditional versus an executable branch

[decidability.md:24–26,33–40](https://github.com/pannous/wap/wiki/decidability) both refuses an `if` on a noncomputable condition and gives precisely such a definition. Compare `test/wap/test_effects.wap:92,94`, which expects refusal even for an unused ordinary loop and acceptance for an explicitly noncomputable definition.

**Proposed rule.** A logical conditional with a total meaning can occur inside an explicitly noncomputable mathematical definition. Infer and propagate dependencies, requiring an explicit boundary where the program would otherwise demand a decision. Refuse an ordinary executable branch, fold or print that requires this value. Decide whether an unused, unannotated, mathematically total conditional infers this boundary automatically. A divergent loop cannot acquire a logical meaning simply by annotation.

### 5. A check that supplies evidence must survive optimization

[proposition.md:180–181](https://github.com/pannous/wap/wiki/proposition) says assertions disappear in optimized builds. [decidability.md:58–66](https://github.com/pannous/wap/wiki/decidability) uses their success as evidence, and [type.md:203–219](https://github.com/pannous/wap/wiki/type) gives failed checks an observable failure. Try `n = read_number()`, then `assert(n > 0)`, then a call requiring a positive argument. Input zero must stop before the call in both builds.

**Proposed rule.** Erase evidence freely once validated. Eliminate a guard only if its success follows independently and evaluating it could cause no observable effect. Preserve the order of necessary checks relative to other arguments. If debug assertions are desired, they cannot discharge a type obligation.

### 6. A smaller measure can still descend forever

[effect.md:42–49](https://github.com/pannous/wap/wiki/effect) permits any whole-number expression and requires descent. [proof.md:156–165](https://github.com/pannous/wap/wiki/proof) rejects divergent evidence. Consider `f(n: int): False := f(n - 1)` with measure n. Each new integer is smaller. There is no lower bound. Conversely a machine word can wrap.

**Proposed rule.** Each recursive call decreases in a well-founded order. For integer measures, prove a lower bound along recursive paths and use exact arithmetic for the measure. Require the decrease of the actual successor state under the program's arithmetic. The example stays Div and supplies no evidence. A descent guarded by `n > 0` with a terminating base case qualifies.

### 7. A program with proof result can still diverge

[proof.md:158–165](https://github.com/pannous/wap/wiki/proof) allows a looping program returning False. [decidability.md:44–45,81–83](https://github.com/pannous/wap/wiki/decidability) erases proofs. In `loop(): False := loop()` followed by a call to `loop()` before printing 1, dropping the call changes termination. A similar example using a failing proof-valued computation permits a finite test.

**Proposed rule.** Erase the result representation for proof types. Dropping the computation additionally requires a checked total, effect-free derivation. A checked proof argument can disappear. A call whose result type happens to be a proposition may still need evaluation. Alternatively bar effectful computations from returning proof types, at the cost of the documented looping example.

### 8. Builds need a hard boundary for missing proofs

[proof.md:1–6,102–115,171–172](https://github.com/pannous/wap/wiki/proof) permits a run with open proofs. [quotient.md:18–29](https://github.com/pannous/wap/wiki/quotient) requires evidence before lifting and [type.md:209–215](https://github.com/pannous/wap/wiki/type) permits discharge by proved laws. Suppose an open lemma asserts that equal fractions have identical numerators. Using it to admit `top` on rationals makes the answer for one half depend on its representative.

**Proposed rule.** Detached laws may be open. Any proof authorizing an otherwise unavailable program operation must be checked, obtained from a trusted matching certificate or replaced by an equivalent runtime guard. Where no guard exists, refuse the operation. Refuse a lift justified only by an open lemma, including across module imports. Specify which explicit axioms the executable profile trusts.

### 9. Two verification orders

[law.md:29–37,45–47](https://github.com/pannous/wap/wiki/law) calls for testing first. [decidability.md:14–18](https://github.com/pannous/wap/wiki/decidability) calls for reasoning first and limits fallback by cardinality. The law examples also use sampled counterexamples over unbounded integers.

**Proposed rule.** Check provided proofs first and report an invalid proof even if all samples pass. For an unattended law, try reasoning, bounded exhaustive evaluation, then optional deterministic sampling for larger domains. Trials alone yield Tested or FAILED. Only a checked argument for coverage and success gives Proved. A run limit caps work without changing a statement's computability. Keep independent kernel versus execution comparisons as a separate audit mode.

### 10. Comparison cannot always license substitution

[equality.md:3–4,28–43](https://github.com/pannous/wap/wiki/equality) allows an overloaded soft comparison. [proposition.md:87–100](https://github.com/pannous/wap/wiki/proposition) licenses substitution. Consider records compared only by a shared id with different payloads. Rewriting the record in a payload projection proves unequal integers equal. Likewise, replacing 3 by 3.0 in `type(3) == int` changes the answer.

**Proposed rule.** Reflection of a comparison proves that comparison. General rewriting requires homogeneous identity or a checked bridge to it. A quotient permits rewriting through operations proved invariant on representatives. An overloaded comparison can be computed without automatically authorizing a rewrite.

## Types and overloads

### 1. User-defined comparison does not imply substitution

**Soundness risk.** `trait.md:71–77` lets a class compare words ignoring case. `equality.md:30–43` gives the class control over `==`. `proposition.md:95–100` allows equality to rewrite in every value, type and proof. With the wiki's own class, `word("Hi") == word("hi")` holds while their spelling fields differ. The discrepancy persists even if the comparison is reflexive, symmetric and transitive.

**Decision.** Preserve overloaded comparison. A proof of it permits transport only after a checked implication into kernel equality or a proof that this particular observer respects the relation. A quotient restricts observers by construction. Require the spelling comparison to run and the generic spelling transport theorem to fail verification. This is a specification hazard, not a demonstrated kernel exploit.

### 2. Two distinct integer maps

**Missing distinction.** `subtype.md:9` describes a bounded subtype, `quotient.md:43–44` describes residues, and `conversion.md:95–104` defines checked and forced narrowing. `number.md:138–145` specifies wrapping arithmetic. A residue class has a canonical signed representative but integer addition on those representatives need not stay in range.

**Decision.** Name the maps in the specification. An in-range integer maps to its word by checked narrowing. Any integer maps to its residue by forced narrowing. Widening returns the canonical signed representative. For maximum signed word m, require `int(m) + 1` to equal 2^63 and `int(m + 1)` to equal −2^63. Widening preserves values, with no law that it distributes over wrapped addition.

### 3. Inferred result as hidden priority

**Contradiction.** `polymorphism.md:57–68` selects the overload without a declared result when context is absent. `function.md:167–169` refuses precisely this case. If `issue(n: int) := Ticket(n)` competes with `issue(n: int) as text := text(n)`, adding a redundant Ticket annotation changes whether `issue(7)` is legal under the former rule.

**Decision.** Refuse both bare calls. Accept a declared Ticket destination or an explicit text result. Overload selection cannot depend on whether an already inferred result is written down.

### 4. Index origins cannot live in bounds alone

**Missing representation rule.** `type.md:89–95` and `subtype.md:144–150` encode positions and indices by natural-number intervals. `indexing.md:18–25` requires automatic base conversion and negative offsets. For three items, 1 belongs to both intervals. Converting that bare integer cannot decide whether the first or second item was intended.

**Decision.** Track base and element unit independently of range evidence. An index of 1 in position syntax must still select the second item. A position of 1 in index syntax must select the first. Normalize a bare negative integer relative to the collection before checking bounds. An explicit conversion to int discards coordinate information.

### 5. A hidden counter is observable

**Contradiction if read literally.** `type.md:114–117` permits a private global cache solely because no other function touches it. `effect.md:75–85,98–101` treats global reads as State. A private counter incremented and returned by a single function satisfies the first criterion yet produces different results on repeated calls. It cannot safely occur in a dimension.

**Decision.** Default private mutable state to State. Permit memoization of pure functions as an implementation technique. Any source-level exemption needs an invariant ensuring the returned value and observable effects are independent of cache history.

### 6. A subtype test can change overloads unless dispatch is fixed

**Interaction.** `function.md:98–106` gives an int to its int overload regardless of value. `subtype.md:29–31` passes over inapplicable refinements. `type.md:205–215` allows proving predicates using available laws. If proving an extra fact makes a narrower overload win, importing a proof changes execution.

**Decision.** Rank overloads on declared or explicitly narrowed types. Discharge obligations for a selected signature separately. In a function taking int, calling `kind(n)` must keep its int meaning even if an arithmetic prover discovers `n < 10`. A named refined binding can request the narrower meaning.

### 7. Structural extension needs a coherence rule

**Policy collision.** `trait.md:49–56` promises retroactive conformance for a type written elsewhere. `function.md:174–177` limits extensions to library words for locally defined types. If two packages each define an ordering for the same external record, an unrelated import must not change a sort.

**Decision.** Allow automatic conformance when the module owns the operation or the type. Admit other implementations as explicit arguments or locally named adapters. Two equally applicable explicit imports must produce an ambiguity with both origins.

### 8. Literal types disagree

**Contradiction.** `type-inference.md:4–8` shows nat for an unannotated 9. `function.md:32` shows nat for a boxed 3. `type.md:61–68` and `number.md:138–141` give whole literals int in the absence of a context.

**Decision.** Use int in both unconstrained examples. Permit the expected nat to refine a compatible literal. Test a literal directly, through a local and through an any parameter.

### 9. An alias and a copy make different promises

**Rule priority.** `conversion.md:91–92` says a value already fitting its destination stays itself under `as`. `subtype.md:101–118` distinguishes a shared widening from an explicit widening copy. If the identity shortcut follows fitting, a writable wider alias can invalidate the original list.

**Decision.** Apply identity only for the same element type and representation. Make an explicit element-type change copy the list before exposing a writable destination. Require the two sums in the copy example to differ and refuse the corresponding write through the implicit view.

## Runtime semantics

These are specification questions. Each outcome is a suggested test, independent of how the current compiler behaves.

### 1. Erasing a guard can invalidate a proof

**Conflict.** `proposition.md:180–181` says an assertion disappears in optimized builds. `decidability.md:59–65` uses that assertion to justify a subtype conversion. `Error.md:43–44` gives failure observable behavior.

```wap
first(xs: list<int>) := { assert #xs > 0 else "empty"; xs#1 }
try { first([]) } catch e { e.message }
```

A missing check could turn “empty” into an index error or an unchecked read. Require “empty” in every build. Erase evidence independently of the check. Eliminate a check only when its success and absence of observable effects follow independently.

### 2. A proved index can expire

**Gap.** `subtype.md:145–150` promises check-free access. `list.md:247–249` allows sharing and shrinking. The relevant premise is a fact about the list at a particular time.

```wap
a = [1]
p: position(a) = 1
b = a
b.pop()
try a#p else -1
```

Keep the integer. Invalidate the bound after a possible shrink through any alias and recheck at use, yielding −1. A write to an element alone preserves length. Require a fresh proof at a use that forbids failure. Test this even when the removal happens inside a callback.

### 3. Cached construction can manufacture aliases

**Gap.** `effect.md:37–38` ignores Allocation for memoization. `charged.md:120–137` both shares a named constant and allows caching pure calls. `list.md:248–249` makes sharing observable.

```wap
make() := [0]
a = make()
b = make()
a[0] = 9
b[0]
```

Require 0. Sharing the two fresh results gives 9. Memoization must preserve the observable alias graph, including any deliberate alias to an input. An unconditional deep copy also fails for an identity function. Use immutable results, a fresh reconstruction, or skip this optimization.

### 4. Handling a failure versus returning a value

**Conflict.** `effect.md:10–12` includes constructing an error in Fail and says try removes it. `Error.md:6–15,83–87,135–142` distinguishes returned values and escaping raises, including selective catches.

```wap
rejected(): int or error := error "bad"
escape() := try { raise 5 } catch (e: text) { 0 }
```

A caller of the former can inspect a normal result. The latter still raises 5. Treat Fail as the possibility of escaping a handler. Track returned errors in the type and charge a conversion that forces one with Fail. A partial catch discharges only covered failures.

### 5. Arithmetic changes under a build flag

**Conflict.** `fast.md:1` and `int.md:4–5` switch whole numbers to wrapping arithmetic. `proof.md:152–154` requires agreement with evaluation. `overflow.md:3` already provides explicit wrapping types.

```wap
up(n: int): int := n + 1
law grows(n: int): up(n) > n
up(9223372036854775807)
```

Exact arithmetic gives 9223372036854775808. Signed wrapping gives −9223372036854775808. Preserve the source type in optimized builds, exploiting machine arithmetic where a range proof permits it. If wrapping builds are retained as a distinct language mode, qualify proofs and imported declarations by that mode.

### 6. The meaning of index_of

**Conflict.** `list.md:182` assigns a one-based position to `xs.index_of(x)`. `indexing.md:18–22` assigns a zero-based index. Implicit bracket conversion hides the disagreement.

```wap
[10, 20].index_of(20) as int
```

Choose 1 for a list. Test the numeric observation as well as a lookup. Keep character positions and byte offsets explicit for text, where `indexing.md:36–40` already defines separate operations.

### 7. Named arguments can reorder effects

**Gap.** `argument.md:54–63` allows reordered labels, and `charged.md:109–111,140–141` requires per-call defaults and strict evaluation. The order of explicit arguments relative to defaults remains open.

```wap
global trace = 0
tick(n) := { trace = 10 * trace + n; n }
f(a, b = tick(2), c = tick(3)) := a + b + c
f(c: tick(4), a: tick(1))
trace
```

Require 412. Evaluate explicit arguments once in written order, then defaults in parameter order. Arrange the resulting values by label. The first failure cancels all remaining evaluations.

### 8. Task copying has an observable unit

**Gap.** `async.md:35–39` copies task arguments. `list.md:248–249` shares objects between local names. Two separate deep copies differ from copying the entire call graph once.

```wap
patch(a, b) := { a[0] = 9; b[0] }
xs = [1]
job = go patch(xs, xs)
[await job, xs[0]]
```

Require `[9, 1]`. Copy arguments and explicit closure captures as one graph at launch, preserving aliases inside the task. This also pins the semantics of deferred scheduling.

## Everyday programs as specification probes

References identify lines of the Wap wiki snapshot. The resolutions are proposals for discussion.

### 1. Which fallback catches an error?

`Error.md:33–38` evaluates `r or 0` to 0 for a returned error. `optional.md:69–80` reserves `or` for absence and treats it as an alias of `??`. `keyword.md:106,186` gives `default` a broader role but only explicitly mentions raised errors and absence. Reformatting `r ?? 0` as `r or 0` must preserve behavior.

**Proposed resolution.** On an optional, both `??` and an unambiguous `or` replace only ø. A returned error survives and a raised error propagates. Let `default` cover all three cases explicitly. For `bool?`, require `??` to preserve an explicit no. Test a fallback with an observable side effect so eagerness cannot pass unnoticed. Example programs include keep-zero and port-number.

### 2. A missing key and a null entry carry different instructions

`map.md:26` says null entries disappear. `library-json-tools.md:3,24–26` uses an entry whose value is ø to delete the theme. Dropping that entry would keep the theme intact.

**Proposed resolution.** A map retains an explicitly supplied ø. Use membership to distinguish an absent key from a present null, even when both optional lookups produce ø. An omitted class field can still take its declared default. The paired patches in merge-settings expose the difference with the same starting object.

### 3. A one-entry map can change meaning when its key changes

`map.md:30–37,100–106` gives a bare single key such as `body` a markup interpretation. Other keys yield a pair usable as a map. Removing an unrelated second field from a payload can change the meaning of the whole expression.

**Proposed resolution.** Choose markup by an explicit construction or a statically expected markup context. Keep an unqualified data literal stable under key renaming and field deletion. Test `payload = {body: "news"}` and its JSON rendering against the same value with a quoted key. A compatibility route keeps legacy markup with a formatter hint for ambiguous cases.

### 4. Name the unit of a text offset

`indexing.md:36–43,54–57`, `char.md:35–47` and `string.md:6–8,21–23` mix character slices, a byte-level bracket write, and a Unicode bracket assignment. For `s = "aβc"`, a byte at index 1 is only the first byte of β. Replacing it with an ASCII character would corrupt UTF-8.

**Proposed resolution.** Plain `s[i]` and `s#p` address code points with different origins. Require `s.bytes` for byte offsets and `s.graphemes` for display clusters. A replacement through a text index preserves valid text regardless of width. Test a multibyte replacement and a title containing a skin-tone modifier, as in short-label.

### 5. Which state does a task inherit?

`async.md:35–39,130–142` distinguishes a fresh program instance from lexical captures. It leaves a choice for a free top-level name in a task block. Does `n = 1` followed by `n = 2`, `job = go { n }`, `n = 3` and `await job` yield 1, 2 or 3?

**Proposed resolution.** A by-value capture takes a snapshot at spawn, giving 2. An uncaptured global read by an independently called named function uses its own instance. Explicit shared state retains its documented rules. Require scheduling-independent outcomes for ordinary snapshots. Keep a second test with a list mutated after launch to distinguish copying the value from copying only its handle.

### 6. Resource ownership when a task fails

`async.md:35–38,55–67` promises that a task nobody awaits finishes, and that failures surface at await. It leaves the exit result of an unobserved, failed task unclear. A script that starts two archive writes and awaits only one can look successful after a failed write.

**Proposed resolution.** Join outstanding children at scope exit or program exit, as specified for their owner. Surface unobserved failures exactly once in launch order, with an explicit opt-out only if a real use calls for it. Test two deterministic failures that complete in either order. The simpler alternative requires an explicit await or cancellation for a potentially failing child.

## Notation, binding and rewriting

The first five cases have competing instructions. The others need a tie-breaker or an additional invariant. Filenames refer to the wiki.

1. **A glyph has two answers.** `operator.md:67–68` lists `≡` under both `==` and `===`. By `equality.md:38–43`, `3 ≡ 3.0` yields yes under one reading and no under the other. Give `≡` one alias, preferably strict comparison, or refuse the glyph with both alternatives. Formatting must preserve the answer.
2. **The underscore binds a value and opens a parameter.** `it.md:21–23` says it is always an ordinary name. `function.md:41–55` makes `add(1, _)` a function. With `_ = 5`, that expression could also give 6. Reserve a complete argument slot for a hole. Refuse an ordinary binding called `_` in code, while retaining wildcard patterns and literal data. An explicit lambda avoids the feature altogether.
3. **A bare function alias can be illegal.** `lambda.md:21–28` rejects `f = floor`. `assignment.md:8–10` and `charged.md:83–87` allow `h = square`. Let a known nonzero-arity name denote the function. Require an expected signature or an explicit lambda for unresolved overloads. A zero-argument getter remains distinguishable via `&f`.
4. **Spaced braces can change the number of expressions.** `significant-whitespace.md:6–8` makes `style {a: 1}` two items. `dsl.md:55–65` makes `query {select: [name]}` one call. Freeze how a declaration reads its argument before overload resolution. A declared data reader consumes a spaced brace group. Preserve the ordinary spaced map rule elsewhere and recommend `f({a: 1})` for an evaluated map.
5. **User-defined brackets.** `operator.md:9` reserves circumfix operators to built-ins, while `operator.md:265–273` allows user pairs. Permit paired declarations where the delimiters have a unique tokenization and reject conflicting pairs when imported. Test `⟬finish .- start⟭` in the taxi example. The underlying function must remain callable.
6. **A syntactic equality can bind on just one side.** `pattern-matching.md:258–271` gives `x == data($a + 1)` a pattern meaning, while reversal splices a value. `equality.md:3–4` describes a comparison of values. With `x = data(3 + 1)` and `a = 9`, the readings disagree. Use `is` and `match` for patterns. Let `==` compare evaluated operands symmetrically. This removes a binding form from the proof language.
7. **An overload can move a parenthesis.** `precedence.md:14–17` permits `area circle * 2` to mean `area(circle) * 2` when scaling a shape is undefined. Defining shape scaling later gives `area(circle * 2)`. For a square of side 3 that changes 18 to 36. Require parentheses at a type-dependent boundary in published source or reject both viable readings for this category. Preserve the documented wide reading of ordinary numeric calls where possible. Measure compatibility before changing the default.
8. **A syntax transformation can double an effect.** The example in `cli.md:41–45` rewrites `x * 2` to `x + x` on type alone. `Footguns.md:407–415` protects names, and `Normalization.md:52–53` expects style edits to preserve behavior. For a stateful `draw()` returning consecutive integers from 1, the original gives 2 and the rewrite gives 3. For automatic fixes, require preserved evaluation count, order and scope, e.g. bind the draw once to a fresh name. A user-directed structural edit can deliberately change behavior.
9. **One list lookup has two origins.** `list.md:178–182` calls `index_of` a one-based position. `indexing.md:18–22` calls it a zero-based index. Ask for the bare value of `[10, 20].index_of(20)` because conversion at a subscript can conceal the disagreement. Prefer 1 and reserve `position_of` for 2. Keep the text-specific units in `indexing.md:36–40` explicit.
10. **Runtime annotations break unrestricted equality substitution.** `meta.md:40–46` ignores annotations in equality but permits ordinary field access to fall back to metadata. `proposition.md:95–100` allows substitution everywhere. Two points with identical coordinates and different `@source` compare equal, yet reading `source` distinguishes them. Keep annotation lookup explicit. Either mark observable provenance outside the logical projection or include it in the equality used for rewriting. Merely requiring `.@source` leaves the logical issue intact.

## Numerical decisions that change programs

1. **Spacing and units.** `number.md:112–116` interprets `5 m` as a quantity. `unit.md:17,55` makes it a list. Prefer glued units only. Keep `5m` and `5 * m` explicit and test `5 m` with and without a local m.
2. **A proof that division is safe.** `effect.md:10–12` assigns Fail to a nonliteral divisor while `effect.md:42–49` uses guarded Euclidean recursion and `proof.md:158–164` excludes failures. In Bézout's nonzero branch, discharge the divisor obligation for both `a % b` and `a ÷ b`. Require the check when the branch fact is absent. Leave machine-word overflow as its own question.
3. **The wrong exhaustive search.** `decidability.md:11–20,24–26` and `proposition.md:112–115,175` conflate finite iteration with computability. A finite list of non-executable predicates can still be non-executable. An unbounded question like `∃ a,b : nat, 4a + 7b = n` has the decision `7*((-n)%4) <= n`. Treat Noncomputable as lack of an executable implementation along this path. Allow a proven equivalent algorithm while retaining the original statement.
4. **Substitution is stronger than comparison.** `equality.md:24–43` allows user comparisons and mixed-type equalities, whereas `proposition.md:95–100` permits rewriting everywhere. From `3 == 3.0`, substitution into `x === 3` would turn yes into no. Restrict transport to typed identity or a certified congruence for the actual observer. The projective-line sample requires its lift to respect a quotient.
5. **The generating function's starting position.** `math.md:17` gives 1/89 without specifying the Fibonacci convention. With F₀ = 0 and F₁ = 1, summing Fₖ / 10ᵏ gives 10/89. Use Fₖ / 10^(k+1) for 1/89. The finite identity in fib-digits.wap keeps the place value testable beyond the first two-digit Fibonacci number.
