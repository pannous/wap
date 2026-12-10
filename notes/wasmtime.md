# wasmtime: how wap's compiler runs, and what it costs

The compiler (a Wasm GC module) runs inside the native wap (wap/extensions/native) on wasmtime, through warp's
library libwarp_wasmtime (built and released in the warp repo, installed in ~/dev/bin/lib). Machine code is
Cranelift's, compiled ahead of time once per compiler and heap size and kept beside it as `wap-<hash>.cwasm`.
The engine settings live in wap/extensions/native/run.wap (`engine_settings`, the config calls after
`wasmtime_config_wasm_gc_set`).

## Memory settings bound every memory, and below 4 GB they cost bounds checks
- `memory_reservation` sets the address space reserved for every memory of the store: the GC heap when no GC heap
  setting is made, and every linear memory too.
- Cranelift leaves a load or store unchecked only while reservation + guard covers the whole 32-bit index space
  (4 GB; cranelift `bounds_checks.rs`). A reservation of 2–3 GB with the default guard makes every load and store
  carry an explicit bounds check: about +28–30% instructions for a self compile, with the same page counts; the guard
  below takes a self compile in a 3 GB heap from 812.9 G instructions to 677.5 G.
- So a fixed heap below 4 GB needs `wasmtime_config_memory_guard_size_set(config, 4 GB + 32 MB)` beside it (in warp's
  C API). The guard is address space only: it costs no memory, and the heap stays one fixed size.
- `memory_reservation_for_growth` 0 and `memory_may_move` 0 keep the heap where it starts: it never grows or moves.

## Garbage collection
- wasmtime collects the GC heap with its copying collector (`CopyingHeap`): it uses half the heap at a time, so live
  data above half the heap traps with "GC heap out of memory" after collecting.
- GC is about 23% of a warm self compile in 3 GB (sampled: copying GC 19%, its memmove/memset 4.5%, compiled code 69%,
  WASI file opens 6%). WASI opens every folder of a path in turn, so a file probe costs by the path's depth: a compile
  lists each source folder once (core/paths.wap listed_in) instead of probing a file per `use`, -4.8%. A self compile
  allocates about 43 GB in total and touches the whole heap (peak footprint = heap size).
- The heap size is the lever: `--heap-mb <n>` (2048 by default; wap's own builds run in 3 GB). A self compile retires
  972 G instructions in 1.5 GB, 850 G in 2 GB, 780 G in 3 GB and 743 G in 4 GB; 6 GB is 4 GB again, as a 32-bit GC heap
  holds no more. A collection copies the live data, so its cost is live data × collections: hello compiles in a 64 MB
  heap, so the live data is the program's own trees and facts, kept from reading to emitting (at most 0.63 GB).
- The null collector is no option: a self compile allocates far more than any heap holds.
- Programs control collection with `use collector`: `collect()` and `collecting(no)` / `collecting(yes)`; the native
  wap's `--no-gc` leaves the collector out.

## Ahead-of-time native code without wasmtime: not possible
- wasm2c (wabt 1.0.42) translates no GC module, with or without `--enable-gc` / `--enable-all` ("wasm2c currently
  only supports a limited set of features"; plain: "unexpected type form (got 0x5e/0x5f)"); even
  function-references (call_ref) is refused. wat2wasm cannot parse `struct.new` either. Upstream tracking issue
  wabt#1257 is open with no work on it; the only C-emitting GC effort is Wastrel (Whippet GC), not usable.
- The compiler holds 31,807 struct.get, 11,875 ref.cast, 8,554 struct.new, 3,313 ref.test, 4,353 return_call and
  36 try_table, so GC is everywhere.
- wap's native mode (values in linear memory, what `wap build` uses for programs via wasm2c + cc) refuses the
  compiler: it holds no `any`, and Node's `Number(value: number)` (number = int|float, typed any) and `Data(value: any)`
  sit on every error path. Native mode does have maps and text catches; what blocks it is any, number and enum cases
  holding them. Behind it: about 80 any-typed sites and 300 `map<` sites in wap/.
- Making either work means a GC runtime for wasm2c output (layouts, subtype checks for ref.cast/ref.test, a precise
  collector, as C hides the roots) or a second value model in core/emit with its own collector: weeks, and core growth.
- The gain would be small: the .cwasm already is native Cranelift code. A C build could win at most the GC share minus
  its own memory management, and perhaps 10–30% on the 59% spent in code.
- Speed comes instead from the heap settings above and from allocating less in the compiler. A single-file binary
  already exists: `--standalone` bundles the seed with the native wap.
- Probes and the full report: data/native-compiler/.
