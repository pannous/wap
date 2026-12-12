# Systems programs

These are independent design examples. Each file uses its last expression as the result, except for one intended compile-time refusal. “Wiki” identifies the source of the intended behavior. “Proposal” selects a rule where the language needs a decision. None of the rows claims compiler support.

| Program | Expected outcome | What determines it |
| --- | --- | --- |
| [packet](packet.wap) | `[65, 66, 67]` | Wiki [indexing](https://github.com/pannous/wap/wiki/indexing) and [Error](https://github.com/pannous/wap/wiki/Error). Check bounds before reading and slice off the header. |
| [leb128](leb128.wap) | `[229, 142, 38]`, law proved | Wiki [effect](https://github.com/pannous/wap/wiki/effect). Infer that division shrinks the natural and that each octet fits. |
| [sample_mix](sample_mix.wap) | `[30000, 32767, -32768]` | Wiki [number](https://github.com/pannous/wap/wiki/number). Exact accumulation makes cancellation independent of input order. Clipping is an ordinary function. |
| [sequence](sequence.wap) | `[-2147483648, 2147483648]` | Wiki [overflow](https://github.com/pannous/wap/wiki/overflow). Proposal — the selected overload fixes arithmetic before the outer conversion. An external Wasm call to the typed export at the maximum signed input must agree. |
| [energy](energy.wap) | `333338333350000` | Proposal — give a [range](https://github.com/pannous/wap/wiki/range) the same left fold as a list, without materializing it. Measure peak live storage separately from the value test. |
| [watermark](watermark.wap) | `[3, 7, 9]`, accepted as pure | Wiki [effect](https://github.com/pannous/wap/wiki/effect). A private growing buffer is compatible with purity. Short circuiting and the guard make the last-item read safe. |
| [fresh](fresh.wap) | `[0, 0]` | Proposal — [memoization](https://github.com/pannous/wap/wiki/charged) must preserve freshness of mutable results. |
| [window](window.wap) | `[[9, 2, 3, 4], [1, 8]]` | Wiki [list](https://github.com/pannous/wap/wiki/list). Ordinary assignment shares, a slice isolates edits to its slots. |
| [stale_position](stale_position.wap) | `-1` | Proposal — invalidate a [position](https://github.com/pannous/wap/wiki/subtype) bound after a possible shrink and restore a catchable bounds check at use. |
| [unfreeze](unfreeze.wap) | Refuse `row[0] = 7`, identify `lut` | Proposal — enforce [deep const](https://github.com/pannous/wap/wiki/constant) through nested aliases. |
| [fork](fork.wap) | `[9, 2]` | Proposal — [task copying](https://github.com/pannous/wap/wiki/async) preserves aliases within one argument graph and isolates that graph from the caller. |
| [wire_order](wire_order.wap) | `[21, 43, 1243]` | Proposal — evaluate explicit [arguments](https://github.com/pannous/wap/wiki/argument) in source order, then missing defaults in declaration order. |
| [guard](guard.wap) | `[6, -1, 131]` | Proposal — [proof erasure](https://github.com/pannous/wap/wiki/decidability) preserves the exact place of a failing assertion, including in optimized builds. The failed call records its tag but never its trailer. |
| [rescue](rescue.wap) | `[8, 0, 42]` | Wiki [typed catches](https://github.com/pannous/wap/wiki/Error). Proposal — preserve Fail on the inner function until the escaping payload is handled. |
| [careful](careful.wap) | `[0, 80]` | Wiki [optional fallback](https://github.com/pannous/wap/wiki/Error). An optional containing zero has a value. Proposal — a returned Error alone adds no throwing effect. |
| [offsets](offsets.wap) | `[3, 3, 3]` | Wiki [indexing](https://github.com/pannous/wap/wiki/indexing). The third character begins at zero-based UTF-8 byte offset three. |

## Second inputs worth keeping

- **packet** — `[0, 0]` yields an empty payload. `[0]` raises “missing header” before either indexed read. `[0, 2, 9]` raises “bad length”.
- **leb128** — zero encodes as `[0]`. At 127, 128 and 16384 the answers are `[127]`, `[128, 1]` and `[128, 128, 1]`.
- **fork** — replace the second argument with a deep copy. The result changes to `[1, 2]`.
- **offsets** — replace π with 中. The answer changes to `[3, 4, 3]`. Replace it with x and obtain `[3, 2, 3]`.
