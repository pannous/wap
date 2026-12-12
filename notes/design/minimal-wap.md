# Minimal Wap

A candidate language design for review against the [example collection](README.md). Every choice here is provisional. The scope is expression meaning through execution and verification. Host interfaces, package distribution, binary encodings and a complete standard library lie outside this sketch.

## One program, three observations

```wap
positive(n: int): bool := n > 0
type Positive = int where positive(it)
take(n: Positive): int := n

law five: positive(5) := refl
test take(5) == 5
```

The call, the proposition and the subtype refer to the same predicate. Reading a program determines what declaration each occurrence names. Type inference chooses the same operation in all uses given the same arguments and expected type. A proof can eliminate a redundant check. It cannot change which operation ran. A successful test observes one execution. The kernel checks the evidence offered for a statement.

| Question | Observable answer |
| --- | --- |
| What does the expression mean? | Its chosen declaration, type, arguments and effects |
| What happens when evaluated? | A value, observable effects, failure or divergence |
| What is established? | Evidence under stated assumptions, or an explicit reason evidence is absent |

An expression can be meaningful in a mathematical statement without an executable implementation. Conversely a program can perform effects that a proof cannot use to establish a timeless fact. This distinction belongs in the rules for each use.

## Notation, names and rules

This proposed reading gives flexible notation one explicit spelling at every point where a decision is needed. A formatter can expose that spelling. Reading formatted code again must preserve meaning, effects and binding.

### Groups and calls

A script evaluates its statements in order and yields its final expression. In code, parentheses group an expression or delimit a call, square brackets make a list, and braces with field entries make an object. In a list or call, commas establish item boundaries. A run of simple items may omit commas where the boundaries are unique. Braces containing statements form a sequence. Their evaluation time depends on the surrounding construct.

The explicit call is `f(x, y)`. A method call `x.f(y)` uses the same dispatch with `x` first. The receiver runs once. A label ends in a colon and identifies a parameter independently of its position. Evaluate explicit strict arguments once, in source order. Bind their results to their parameters and supply omitted defaults per call in declaration order. A block parameter receives delayed code. A missing required argument never borrows a local with the same spelling.

A spaced call normally takes the expression to its right, so `square 3 * 3` means `square(3 * 3)`. A comma, label, closing delimiter or statement boundary ends an argument. Nested application `sin cos 0` reads from the inside out. Where two spaced calls compete across an operator, give both explicit readings and ask the author to choose. In `area 3 + area 4` the choices give 25 and 361 for square area. Where only a shorter reading typechecks, print its grouping when formatting. A stricter alternative requires explicit grouping at every type-dependent boundary.

### Operators and functions

Declare an operator with a spelling, position and binding strength. The operator table and imported declarations determine grouping. An overload supplies an implementation for the same grouping. A declared pair of brackets applies one function to the enclosed expression. Reject conflicting declarations of binding strength or delimiter pairing at their point of combination. Use parentheses for operators with no relative order if both readings fit.

A pipe taking data to a function applies the function. A pipe between functions builds their composition in written order. Thus `depth | safe` names the predicate `x => safe(depth(x))`. When the first operand itself is a function and the next function could consume it as data, give both readings and require explicit application or a lambda.

A complete argument `_` in a call reserves a parameter slot. Bind supplied strict arguments once when the partial function is formed. Each hole becomes a parameter in source order. An explicit lambda expresses repeated evaluation of the supplied expressions. In patterns `_` discards a match.

### Scope and timing

`x = expr` evaluates once. A getter `x := expr` reads its expression on every use. A definition with parameters evaluates its body at application. Braces after a bare `:=` hold a block until called. A lambda or function reference binds the function itself. Use `&f` for a function whose bare name would invoke it.

Names resolve at their written scope. Mutable free variables follow the capture rules. Each loop iteration gives closures a fresh item binding. In a block with an implicit argument, `it` is the innermost such parameter. Name the outer argument to use it inside another implicit block.

### Code, data and expansion

A declaration fixes how its arguments are read. A word parameter takes one token, a phrase takes delimited text, a raw block preserves foreign text with explicit interpolation, a data parameter takes syntax, and a block parameter takes lexically bound code. Overloads sharing a spelling and argument position must agree on the reader or use an explicit delimiter that selects it. A declared brace reader takes priority over ordinary space-separated map syntax.

`data` preserves structure. A pattern under `match` or `is` binds holes. A template splices syntax or a computed value. Compare two values with `==` regardless of which side holds the template. An unknown name in data is a symbol. An unbound name in code is an error.

A rule introduces fresh local bindings. Splices retain their original scope, and template references resolve in the defining library with eligible extensions. A structural rule may introduce control flow. A rewrite advertised as preserving behavior must additionally preserve observable effects, including their order and number. If repeated expansion fails to settle, report the responsible rules and source locations.

## Types and calls

### Types as values

A type denotes the values a place can hold. A type expression can use earlier parameters and pure computations. Two type expressions that compute to the same type are interchangeable. An equation proved separately can justify transport between types without changing which expressions compute to the same form.

An alias names the same type. A refinement `T where P(it)` restricts the values of T. An explicitly distinct type can preserve a unit or coordinate system even when two types accept the same underlying values. For example, on a three-element list the number 1 is in range for both an index and a position. Its origin determines which item it selects. Translate a known origin at the access site. Interpret an ordinary integer according to the bracket syntax.

### Inferring arguments

A declaration binds its parameter names from left to right. A type mentioning an earlier argument refers to that value as evaluated once at the call. A free single-letter name in a signature introduces an implicit parameter unless it already has a declaration. Each call gets fresh unknowns for implicit parameters.

```wap
type Row(T, n: nat) = list<T> where #it == n
framed(left: T, cells: Row(T, n), right: T) as Row(T, n + 2) :=
	[left] + cells + [right]
```

The arguments in `framed("[", ["w", "a", "p"], "]")` supply text and 3. The result has length 5. A destination asking for length 4 fails at that assignment. When a callback depends on an unknown parameter, solve constraints from the other arguments before asking for an annotation. If the remaining solutions differ observably, ask the programmer to specify the missing type or value.

An unconstrained whole literal is an exact int. A known expected numeric type can take a literal that fits. Inference never introduces `any` as a remedy for an unresolved constraint. An untyped parameter permits specialization at the call. An explicit `any` accepts a dynamic value whose use at a narrower type needs a runtime check.

### Selecting a definition

Resolve the name in scope and collect applicable signatures. A method call supplies the receiver as its first argument. A field projection reads a field when one exists. Put named arguments in correspondence with parameters while preserving source evaluation order.

Prefer an exact fit to widening or conversion. Among equally fitting alternatives, prefer a signature at least as specific in every argument and strictly more specific in one. If one overload wins on the first argument and another on the second, neither dominates. Name both candidates in the diagnostic.

For variants distinguished by result alone, use the expected result from a declaration, parameter, enclosing result or explicit `as`. Without it, refuse a genuinely ambiguous call. An inferred result has the same priority as a written result.

Select refinement overloads using the argument's static type. Extra prover success may discharge a check but cannot change a callee. A union may dispatch on runtime alternatives. Every reachable alternative needs an applicable definition.

A structural requirement names the operations a value must supply, including their input types, results and permitted effects. A read-only structural parameter can accept a larger record with compatible fields. Choose operations by the same rules as ordinary calls. Report conflicting implementations by origin.

### Obligations and aliases

Check a required predicate by computing it, consulting scoped facts or proving it. Refuse a known false condition. If the condition is unresolved and executable, an ordinary program may check it at runtime, acquiring the Fail effect. Proofs and strict verification require all such checks discharged.

A widened list view shares storage and permits reads. Reject mutation through the view, including escape to a consumer that may write. An explicit change of list element type with `as` creates a fresh list and checks each item when narrowing. Facts about lengths or elements expire when a possible write invalidates them.

### Equality and conversion

A class may supply a Boolean comparison. Its affirmative result proves that comparison. Substituting operands in an arbitrary expression requires kernel equality. Substituting them under a particular observation requires only that the observation respect the relation. A quotient enforces this requirement for every operation exposing its representatives.

Checked narrowing to a signed machine word enforces the representable range. Forced narrowing selects the signed representative modulo the word size's power of two. Widening returns that representative as an exact integer. The arithmetic operation is selected before its result is widened.

## Collections, text and structured data

### Traversal

A list orders its items. A range describes a sequence by its bounds. Either can supply the items of a loop. Evaluate the source once. Bind a fresh local for each item in traversal order. A guard runs once per item. Only an accepted item reaches the body. A comprehension collects those results in order, preserving duplicates. A raised error stops the traversal at that item.

```wap
readings = [0, -5, -6, 2, -5]
cold = [t for t in readings if t <= -5]
test cold == [-5, -6, -5]
```

A loop can perform an action for each item. A comprehension expresses the same traversal when the caller wants a list. A predicate such as `any` may stop as soon as the answer follows. A reduction such as `sum` consumes the source directly. Iterating over a range requires storage for the bounds and current value alone.

The [frost alert](ideal/everyday/alerts.wap) traverses days to detect crossings. The [meter](ideal/everyday/meter-resets.wap) traverses adjacent pairs. A pair pattern in a comprehension binds the same fields as in an ordinary match. A failed binding must be reported unless the programmer explicitly requests filtering.

### Ranges and coordinates

Three questions determine a slice. What unit is being counted? Where does counting start? Is the upper endpoint included?

`a to b` includes b. `a..b` excludes b. Both ascend by one and give an empty sequence if b precedes a. With equal bounds the first gives one item and the second gives none. Use `down to` for descending traversal.

Brackets read a plain integer as a zero-based index. An attached `#` reads one as a one-based position. A leading `#` counts items. All four slices below select exactly the middle two items.

```wap
xs = [10, 20, 30, 40]
test xs[1..3] == [20, 30]
test xs[1 to 2] == [20, 30]
test xs#(2..4) == [20, 30]
test xs#(2 to 3) == [20, 30]
```

For direct item access, negative integers count backwards from the end in both conventions. Thus `xs[-1]` and `xs#-1` select 40. Position zero is invalid. The exclusive boundary immediately beyond the final item is a valid slice endpoint. Reading or overwriting an item beyond the sequence raises a bounds error.

A typed index or position identifies the same item in either notation. Convert its origin once. Adding a distance preserves the coordinate kind. Subtracting two coordinates in the same unit gives a distance. Adding two coordinates has no meaning.

### Text

Ordinary text iteration, indexing and length count Unicode code points. A character is a text of one code point. A replacement through either indexing convention replaces a whole code point and preserves valid text. Byte offsets belong to `t.bytes`. User-visible clusters belong to `t.graphemes`.

```wap
t = "a👍🏽b"
test #t == 4
test byte_size(t) == 10
test t.graphemes == ["a", "👍🏽", "b"]
test t[3] == t#4
test t.byte_index_of("b") == 9
```

Changing the origin of a byte offset preserves its unit. Finding the corresponding code point requires the original text and a boundary check. The [short label](ideal/everyday/short-label.wap) truncates at grapheme boundaries. The [address book](ideal/everyday/address-book.wap) normalizes a comparison key and preserves the original spelling.

### Maps and objects

A map associates each key with at most one value. A class declares a named set of fields and their types. A literal in a data context remains data when a field is dropped or renamed. In particular, a lone key called `body` does not silently select markup. Request markup through an explicit constructor or an expected markup type.

For a map, `m["name"]` selects an entry by key. The field spelling `m.name` provides convenient access to named entries. Use `count(m)` to count entries even when the map contains a key called `count`. A conversion from parsed data to a class checks field names and types recursively and reports the path of a bad field. Missing required fields fail. An omitted field with a default takes that default.

### Optional values and key presence

An optional can be absent, written ø. A supplied zero, empty list, empty text or no remains a supplied value. Evaluate the right side of `x ?? fallback` only for absence. A failed conversion keeps its diagnostic. Use an explicit error handler to recover from it. The [settings example](ideal/everyday/keep-zero.wap) distinguishes silence requested by the caller from an omitted preference.

```wap
patch = {theme: ø, size: 16}
test patch.has("theme")
test not patch.has("font")
```

Presence belongs to the map. A lookup returning an optional may give ø for either key, while membership distinguishes the two. The [merge example](ideal/everyday/merge-settings.wap) uses a present null to delete a preference and an absent key to preserve one. The patch library assigns that meaning. Ordinary maps simply retain both the key and the supplied value.

## Numerical expressions and quantities

### What a numeral determines

A whole literal without an expected type denotes an unbounded `int`. A parameter can supply the expected type of a literal. For a quantity such as a count, `nat` means an integer constrained to be nonnegative. Subtracting two counts can produce a negative integer. Assigning that difference back to a count requires proof or a check.

A selected machine-word operation retains its width. A separately typed `int` operand combined with a word in ordinary arithmetic widens the word first. Checked narrowing with `as` requires a representable value. Forced narrowing with `as!` to a word chooses the representative modulo its width's power of two. See [the word boundary](ideal/types/word-boundary.wap).

```wap
300 as! byte       // 44
(-7) ÷ 3           // -3
(-7) % 3           // 2
(-7) / 3           // exact rational
```

For integer a and positive integer b, the unique pair q and r with a = bq + r and 0 ≤ r < b gives `a ÷ b` and `a % b`. This makes the left neighbor of position zero in [a periodic row](ideal/math/wave.wap) index n − 1. A proof that n is positive establishes both the validity of the divisor and the index bound. In [Bézout's algorithm](ideal/math/bezout.wap) the same remainder bound proves that the recursive argument decreases.

### Exactness and powers

Division of exact integers by a nonzero integer gives an exact rational, represented mathematically by a reduced numerator and positive denominator. A denominator of one gives an integer value. Division by zero in exact arithmetic fails. A guard or refinement proving the divisor nonzero discharges that particular failure obligation.

Ordinary decimal literals default to binary floating point. An exact decimal literal such as `0.1l` denotes the rational one tenth. An explicitly selected floating operation rounds its inputs to the chosen format. A later conversion to a rational can recover the rounded value exactly. It cannot infer the original decimal intent.

**Proposed rule.** A lexical exact-number mode changes the interpretation of literals in its scope. Importing a compiled function preserves the arithmetic selected in its definition. This lets a numerical library promise a floating approximation even in a caller that uses exact fractions.

A natural exponent denotes repeated multiplication in the selected algebra. Exponent zero gives its multiplicative identity, including `0^0 == 1` for integer powers. A superscript square and `^2` have the same meaning. Evaluate the base once. The square of a value obtained by a read must never perform a second read.

**Proposed rule.** A negative integral exponent over exact rationals requires a nonzero base and yields the reciprocal of the corresponding positive power. Other powers require an operation supplied by the selected numeric type. Exactness alone promises neither a symbolic solution for every root nor a decision procedure for every real equality.

[Dual numbers](ideal/math/dual-cubic.wap) and [infinitesimals](ideal/math/infinitesimal.wap) illustrate why multiplication belongs to the algebra. Both evaluate the same cubic. One multiplication rule discards second-order terms. The other preserves them. For the cubic at 2 the slope is 13 in both computations.

### Quantities

**Proposed spelling.** Glue a unit to a numeral. With `m` denoting the metre, `5m` and `5 * m` express the same length. In a space-separated list `5 m` contributes two elements. A local variable named m can change the explicit product while the glued suffix still denotes the unit.

Represent a multiplicative quantity by its magnitude and a dimension vector. Units supply scale factors. Addition and comparison require equal dimensions after conversion. Multiplication adds dimension vectors and a square doubles the vector. In [projectile motion](ideal/math/projectile.wap) both terms of the height have dimension length. Substituting velocity for either term fails before evaluation. Absolute temperatures need separate rules for points and differences.

### Selecting an algorithm for a statement

[The stamp problem](ideal/math/coins.wap) asks whether natural numbers a and b satisfy 4a + 7b = n. An implementation needs just one remainder and one comparison. Every possible b is congruent to −n modulo four. Let r be the least nonnegative representative. A solution forces 7r ≤ n. Conversely, when that inequality holds, b = r and a = (n − 7r) ÷ 4 supply a solution.

The code calls the finite decision explicitly. A general law states its agreement with the existential question. **Proposed optimization.** Automatic substitution requires checked agreement for all admitted inputs, preservation of observable effects and a decision that runs without consulting erased evidence. A successful test on finitely many inputs cannot authorize the substitution.

## Evaluation, values and effects

### When an expression runs

A block of statements runs in written order and yields its last result. An ordinary binding `v = e` evaluates the right side once. A getter `v := e` evaluates its expression at each read. A block bound by `v := { e }` runs on a call to `v()`. A function definition delays its body until application. An `if` evaluates its condition exactly once and then evaluates only the selected branch. Boolean conjunction and disjunction short circuit.

Evaluate the callee first. Evaluate explicit arguments once in written order, including named arguments. A parameter declared `block` receives delayed code. Fill missing defaults once per call in declaration order. Bind each value to its named or positional parameter. A default may depend on earlier parameters. A failure stops the sequence immediately. Argument rearrangement, specialization and proof erasure must preserve this order.

### Sharing, copying and facts

Assignment of a list, map or object shares the object. Rebinding one name leaves other names alone. A write through a shared name is visible through every alias. A slice gives the caller independent slots. It can share storage internally while no write is visible across the slice boundary. A deep copy also isolates nested mutable objects, preserving internal sharing. A deep constant forbids changes through any path. Reject a write if its destination might be protected by such a constant.

A function can construct a fresh mutable result on every call and remain pure. Caching must preserve freshness and the sharing of a result with its inputs. For example, two calls to `blank() := [0]` yield independent lists, whereas `identity(xs) := xs` returns the input itself.

A fact about mutable storage lives as long as its premises. An element write can invalidate facts about the element while preserving a bound on the length. A possible shrink invalidates an index bound unless another invariant implies it. Include indirect writes through aliases, callbacks and imported functions. When a use lacks a proof, check the condition at that use if runtime checking is permitted. Otherwise refuse the use and name the missing premise.

### Errors and effects

Returning an Error delivers data to a caller whose result type admits it. Raising transfers control to the nearest matching handler. A checked operation that forces an Error raises it. Optional fallback preserves a present zero or false. A typed catch handles only matching payloads. An unmatched raise continues outward. A handler can itself raise.

An effect limit constrains the behavior of a call. Infer that behavior from its body, including calls through function values. Mutation of a caller's object counts as State even through a local alias. Mutation confined to a fresh local object can remain pure. Report allocation separately from observable effects. A possible escaping raise contributes Fail. A loop without an established termination argument may execute but cannot justify a proof by computation.

Launching a task takes a snapshot of its arguments and closure captures. Copy the whole graph once, preserving sharing within the snapshot. A task sees its own initial globals. Awaiting copies a successful result back or raises the task's error in the waiting computation.

### Checks and execution

A proof parameter carries no runtime data. An expression that computes the evidence may still perform an observable check. Evaluate the check in place. After a successful assertion the continuation may rely on the asserted fact while its premises hold. A failed assertion enters the ordinary error mechanism. Omit a check only when success follows independently and no observable behavior is lost.

An `int` operation computes an exact integer. A selected `i32` or `i64` addition, subtraction or multiplication wraps at its width. Widening the result preserves the signed value that operation produced. For instance, adding one to the maximum signed 32-bit word then widening gives −2147483648. Widening first and adding as integers gives 2147483648. Optimization preserves this distinction. A typed Wasm export and a source call to the same overload agree on the result, failure and externally visible effects.

## Propositions, decisions and proofs

### One predicate

A proposition is an expression of type `bool`. A predicate takes arguments and returns a proposition. An expression can have a truth value even when the program has no way to compute it.

```wap
positive(n: int): bool := n > 0
law five: positive(5) := refl
```

The definition of `positive` also serves an `if`, a subtype condition and a hypothesis. The comparison `positive(0)` has type `bool` and computes to no. Claiming it by `refl` fails.

Each use asks a distinct question.

| Use | Required result |
| --- | --- |
| `type of positive(5)` | `bool` |
| `h: positive(n)` | Evidence that the answer is yes for this n |
| `if positive(n)` | An executable decision with the effects permitted here |

In a position asking for a type of evidence, a proposition denotes its proof type. That type belongs to `Prop`. This interpretation preserves the structure of the statement. A proof of `A implies B` takes evidence of A to evidence of B. A proof of `for x: T` followed by `P(x)` gives evidence for every x. An existential proof supplies a witness and evidence within the proof.

### Universes

`Prop` is `Sort(0)`, `Type` is `Sort(1)` and `Type(u)` is `Sort(u + 1)`. The type of `Sort(u)` is `Sort(u + 1)`. Levels do not include one another implicitly. A definition can abstract over a level.

If A belongs to `Sort(u)` and B(x) to `Sort(v)`, the dependent function type `(x: A) -> B(x)` belongs to `Sort(0)` when v is zero and to `Sort(max(u,v))` otherwise. Thus a proposition may quantify over any universe. Data constructors must respect the declared universe of their type. Recursively defined families must pass strict positivity.

### Decisions and classical reasoning

An executable decision returns yes with evidence of P or no with evidence of its negation. A branch receives the corresponding fact about the values it tested. A mutation invalidates facts that depend on the changed state. An effectful test supplies a fact about its observed result only. Repeating an effectful call can give another result.

A finite search needs a complete enumeration and executable tests for membership and the predicate. A bound on the number of inputs says nothing about the cost of each test. A different algorithm may decide the same statement if its correctness is established for every input. An unavailable decision gives a `Noncomputable` dependency wherever the answer is required. Generic calls, aliases and imports preserve this requirement.

Classical proofs can use excluded middle and choice. Their reports name these dependencies transitively. Under `use constructive`, a proof that needs either principle is refused. Splitting a computed bool into cases is constructive. Splitting an arbitrary proposition requires a decision or a classical principle, even through a polymorphic helper. For example, a two-case argument for `b or not b` cannot be applied constructively to an arbitrary statement without supplying a decision.

### Equality and erasure

Computation can prove a comparison by reducing it to yes. General substitution requires identity at a common type. A custom comparison licenses substitution only where a proof relates it to identity or the receiving operation respects the relation. A quotient lift must respect its defining relation.

All proofs of a given proposition are interchangeable. An executable result cannot depend on which disjunct was proved or which witness was used in an existential proof. A program needing a witness computes it as data. Equality transport, elimination of contradiction and recursion justified by a decreasing measure preserve this restriction.

Evidence has no runtime representation. Erasure preserves every observable effect of obtaining it, including failure, divergence and the order of checks. A successful `assert` supplies evidence on the continuing path. Removing the check requires an independent justification of its success and preservation of its effects.

### Verification

A proof must terminate without observable effects. A recursive proof descends in a well-founded order. Decrease in unbounded signed integers alone is insufficient. A computation that may diverge or fail supplies no proof merely by declaring a proposition as its result.

An explicit proof must check. A theorem requires evidence. An open proof remains visible in every dependent verdict. Tests can refute a law. Successful samples alone never discharge an obligation. A detached law can remain open while the program runs. A proof authorizing omission of a required check or admission of a quotient lift must be validated before that operation is admitted.

### Decisions for review

- Should an unannotated mathematical conditional on a noncomputable proposition infer `Noncomputable`, or require an explicit boundary?
- Which declared axioms, if any, may authorize erasing runtime guards?
- Should a verified decision algorithm be selected automatically or called explicitly? Begin with explicit calls to make cost and choice visible.

## Declarations, imports and the boundary of trust

A module exports names with signatures, effects and any conditions a caller needs. An imported declaration retains its own bindings and numeric choices. A local extension may add a new operation in its importing scope. When two unrelated extensions would supply different implementations of the same required operation, ask for a qualification. Import order carries no priority. A compiled interface must preserve enough information to make the same selection as source.

A public assumption has a name. Its uses survive imports, specialization and proof reuse in the dependency report. A cached proof stands for checking the same statement with the same dependencies. Changing the definition of a called function invalidates that justification unless the proof depends solely on an unchanged opaque contract. A failed trial publishes no declaration.

### Executable checks

A build may translate ordinary code without running a prover. For an obligation whose decision can run, retain the guard unless a trusted justification is present. For a representation change requiring a universal proof, such as a function out of a quotient, no finite check of the current representative suffices. Require a validated declaration at this boundary or keep the operation unavailable. This is the proposed conservative answer to an open policy question. An ordinary detached theorem with an unfinished proof may coexist with runnable code.

Consider two equal fractions, 1/2 and 2/4. The sign of a fraction respects cross multiplication with nonzero denominators. A function returning the numerator does not. A declaration claiming otherwise and marked unproven must never silently admit that function as a representation-independent observation.

### Preserving program meaning

A translation must preserve which arguments run and in what order. In [guard](ideal/systems/guard.wap), the trace of the successful and failing calls together is 131. Erasing the proof slot leaves the guard at its original place. Moving the guard before the first argument yields 13. Dropping it yields 1313. These three traces distinguish concrete translations even when two final values look right.

For closed, pure, executable data, compare the kernel's computation with the decoded Wasm result at the same type. Compare a function by applying it. Compare a quotient through permitted observations. Handle floating values using the chosen representation and NaN rules. A theorem about an exact integer computation cannot justify changing it to wrapping arithmetic. An optimized build preserves the same observations.

## What the library owns

Ranges, maps, folds, numerical algorithms and problem-specific deciders are ordinary definitions wherever possible. A finite sum needs a binder, traversal and an additive identity. A dual number needs a record and two overloads. A proof that a decision agrees with an existential statement needs a theorem. None requires a new kernel rule for a particular mathematical object.

A new primitive needs a precise observation that ordinary definitions fail to express. For a proposed rewrite, check free names, evaluation count, argument order, source locations and failure behavior. For an optimization, include the case where a proof is missing. For an extension, include two unrelated imports that might both define it. Record the smallest example that distinguishes the alternatives before settling the rule.
