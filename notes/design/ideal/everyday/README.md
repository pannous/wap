# Everyday Wap

Twenty independent design examples. Each embeds its input and ends in observable `test` expectations. No live clock, disk, server or command line is required. These are candidate programs for a future runner. They have not been executed with Wap.

Start with [the first cold night](alerts.wap), [a CSV import that reports every bad row](bad-rows.wap) and [a file edit safe to retry](archive.wap). Each asks how much of a real task fits in ordinary calls and expressions.

The last column describes the smallest change worth considering. **Compose** means the example combines documented language ideas or available library operations. **Decide** marks a rule needing agreement. **Library** names a proposed reusable API.

| Program | Expected outcome | Design choice |
|---|---|---|
| [First cold night](alerts.wap) | Alert on days 3 and 6 when the temperature first falls to −5 °C or lower after a warmer day. | **Compose** position indexing and a filtered comprehension. A second cold night produces no new alert. |
| [Split the bill](split-bill.wap) | Ada and Bea owe EUR 16.67 each, Cal EUR 16.66. The shares add to EUR 50.00. | **Compose** exact money, stable ties and zip. |
| [Station totals](station-totals.wap) | Hasloh totals 13 minutes and Hamburg, Hbf totals 12. | **Compose** RFC-style quoting, grouping and an explicit conversion at the CSV boundary. |
| [Address book](address-book.wap) | Keep the first spellings Straße and Café. | **Library** add stable `unique_by` with a key function. Preserve the original value alongside the normalized key. |
| [Short label](short-label.wap) | Widths 4, 3 and 0 produce `Go👍🏽…`, `Go👍🏽` and empty text for the respective inputs. | **Compose** graphemes and list operations. Width here counts perceived characters rather than terminal columns. |
| [Keep zero](keep-zero.wap) | Explicit zero and no survive. Absent fields give 3 and yes. | **Decide** absence alone triggers `??`, including for an optional bool. |
| [Merge settings](merge-settings.wap) | Both patches set size 16. The first preserves the theme. The second removes it, keeps Mono and leaves the original at 12. | **Decide** retain explicit null keys in maps so a patch can express deletion. |
| [Port number](port-number.wap) | Missing gives 8080, 443 stays 443, “eight” gives “expected a port number”, and 0 gives “port out of range”. | **Decide** absence, conversion failure and failed validation each have a separate path. |
| [CLI files](cli-files.wap) | Keep `-draft` and `book.md` after the end-of-options marker. Limit zero gives an empty list. | **Compose** a plain option spec with an explicit argument list. |
| [Upgrade](upgrade.wap) | Choose 1.10.0 for ^1.8.0 and return ø for ^3.0.0. | **Compose** version precedence, prerelease exclusion and an optional answer. |
| [First free slot](first-free.wap) | The first two-hour opening is [14, 16). | **Compose** subtraction of merged half-open intervals. Overlapping bookings count once. |
| [Rename preview](rename-preview.wap) | Only `trip/sun.webp` collides. Its sources are sun.png then sun.jpg in trip. | **Compose** paths and a stable group. No file is touched. |
| [Meter resets](meter-resets.wap) | Increments are 2, 0, 3, 1, 3. Total 9 assumes a reset to zero between samples. | **Decide** allow the existing fixed-list pattern as a comprehension binder. A single pair parameter and two positions also suffice. |
| [Invoice gaps](invoice-gaps.wap) | Outstanding invoices are A-3 then A-1. No payment is unmatched. | **Library** `subtract_each` consumes one matching occurrence per item and retains input order. |
| [Parallel counts](parallel-counts.wap) | HTTP failures per log are 2, 0, 1. Total 3. | **Compose** two comprehensions to launch first and collect in input order. No timing assumption. |
| [Archive](archive.wap) | The first edit saves “final” above “summary” with a trailing newline. Reapplying fails and the saved value remains intact. | **Library** add `memory_folder` and an `update` callback that commits its result only after success, with the same interface as file-backed storage. |
| [Bad rows](bad-rows.wap) | Keep 36 and 0. Data rows 2 and 3 report “expected digits” and “negative age” in order. | **Library** `collect_results` runs each converter once and retains one-based input positions with the raised diagnostics. |
| [Signal spikes](signal-spikes.wap) | Three medians are all 11. The original middle sample remains 89. | **Compose** overlapping windows with a numeric reducer. |
| [Preview links](preview-links.wap) | On example.org over HTTPS keep `/books/index.html`, `/books/vol1/notes.html` and `/help` in order. | **Compose** URL resolution before deduplication. No network request. |
| [Digitize a catalog](digitize-catalog.wap) | Shelf B2 remains to scan. Item 42 has 12 pages. Indexing repeated scan 51 fails. | **Library** `index_by` checks uniqueness to prevent a later record silently replacing an earlier one. |

## Keep the compiler small

Three operations differ only in how they handle repeated keys. `unique_by` retains the first value, `group` retains every value and `index_by` reports a duplicate. Implement these as library functions over one traversal and a map. Keep each policy visible at the call site. The same choice matters for address books, file names and catalog identifiers.

For batch imports, catch errors at the row boundary and retain the original position. For file updates, let a failed transformation escape before committing. These examples test how far a library can go using existing error handling and callbacks.

Useful wiki references include [optional](https://github.com/pannous/wap/wiki/optional), [errors](https://github.com/pannous/wap/wiki/Error), [JSON tools](https://github.com/pannous/wap/wiki/library-json-tools), [text](https://github.com/pannous/wap/wiki/char), [tasks](https://github.com/pannous/wap/wiki/async) and [inline tests](https://github.com/pannous/wap/wiki/keyword#tests-in-a-program).
