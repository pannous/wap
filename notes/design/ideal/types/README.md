# Types as part of the program

Sixteen independent sketches. Read each file as a fresh script. A value in the outcome column is the final expression. Three scripts ask the compiler to refuse a program, one asks the verifier to refuse a proof. These are proposed outcomes, with no claim about current execution.

**Wiki** means the example combines documented rules. **Proposal** marks a decision or capability the example asks Wap to adopt. Each row identifies the smallest mechanism the example needs.

| Script | Expected outcome | Design basis |
| --- | --- | --- |
| [fit-the-frame](fit-the-frame.wap) | `["[", "w", "a", "p", "]"]` | Wiki · Infer the cell count from the argument. Concatenation adds lengths. |
| [wrong-frame](wrong-frame.wap) | Compile refusal at `sign`, wanted 4 cells, got 5 | Wiki · Keep the inferred dimension when checking the result. |
| [paint](paint.wap) | `["red!", "green!", "blue!"]` | Proposal · A range supplies a bounded callback argument. Bind the input list once and preserve its bounds throughout the traversal. |
| [transcode](transcode.wap) | `42` | Wiki · Solve the generic intermediate type from the first lambda, then check the second against it. |
| [windows](windows.wap) | `37` | Proposal · A structural operation declares its result. A list of unlike panes uses each element's own implementation. |
| [point-of-view](point-of-view.wap) | `[25, 169]` | Wiki · A read-only structural parameter accepts a record with extra fields or a map containing the required ones. |
| [home](home.wap) | `[0, 0, 0]` | Wiki · A declared type or a parameter supplies the expected result of a nested call. |
| [ambiguous-ticket](ambiguous-ticket.wap) | Compile refusal naming `Ticket` and `text` | Proposal · Require a result context when both overloads fit, even if one result is inferred. |
| [station](station.wap) | `["B", "B", "A", "A", "C"]` | Proposal · Distinguish the base in the type of an offset. Translate to the requested base before indexing. Negative integers count from the end. |
| [separate-copy](separate-copy.wap) | `[5, 4]` | Wiki · Explicit element widening creates an independent list. |
| [borrowed-write](borrowed-write.wap) | Compile refusal at `view.add`, suggest `counts as list<int>` | Wiki · Permit reading through a widened alias and prohibit writes. |
| [byte-boundary](byte-boundary.wap) | `[255, -1, 0, 44]` | Wiki · Checked narrowing from an arbitrary integer can fail and be caught. Forced narrowing wraps. |
| [word-boundary](word-boundary.wap) | `[9223372036854775808, -9223372036854775808]` | Wiki · Select exact or machine arithmetic from the typed parameter before evaluating the sum. |
| [spelling](spelling.wap) | `[yes, no, no]` | Wiki · Case-insensitive class comparison coexists with structural comparison and an observable spelling. |
| [unsafe-rewrite](unsafe-rewrite.wap) | Verification refusal at the elimination of `h` | Proposal · A proof that a custom test returned yes gives no generic substitution principle. The preceding example supplies a counterexample. |
| [weekday](weekday.wap) | `[yes, yes]` | Wiki · A quotient eliminates through a function respecting its relation. Euclidean remainder maps −1 to 6. |

## Three experiments

- Swap the two parameters of the generic round trip after its input. Inference must eventually obtain the same intermediate type even when the projection is encountered first.
- Add an explicit result to the first definition of `issue`. The unqualified call must remain ambiguous. Put it in a `Ticket` field to select it.
- Replace `n % 7` inside the weekday lift by `n`. The representatives −1 and 6 show why verification must reject that projection.
