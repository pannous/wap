
## test_check:8 (an if's condition spares the check), 2026-12-10 night
- subset_found reads the condition under holds_only; int's `>` (152#58) is typed (done) but not in the kernel, so `n > 0` reads as ø.
- Letting holds_only enter done instances (data/sk/enter-done-under-reading.patch) breaks the types module itself, even with the
  narrowing result switched off: entering `<`, `<=`, `>`, `==`, truncated_remainder … mid-typing makes maps.wap reslotted's
  `for at in (0) .. #slots { slots[at] = 0 }` lose its binder's DEFINER fact (stage.wap VALUE_NAMED). Repro: wap0 of that patch on
  `m: map<text, int> = {}; m["a"] = 1; print m[k]`. Lead: once the comparisons are kernel constants, something typed later
  (settled_term / an obligation settled) rewrites the generic body's loop and drops the fact.
- data/sk/w0.sh <other tree> <probes…> builds that tree's wap0 with this tree's tools and runs probes with it (~8 min).
