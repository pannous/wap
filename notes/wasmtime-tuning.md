# Tuning wasmtime for wap  
What a wasmtime setting, a patch of our library or a change of the emitter gives wap, ranked by gain. Instructions are  
retired instructions (`/usr/bin/time -l`), one run each, compared over the same wap modules.  

## How to measure  
- `probes/wasmtime/lab.sh`: a lab is a copy of the native wap with one library; `measure` writes a line per run to  
  `data/lab/results.tsv`. `finals.py` makes every leaf type of a module final, `casts.py` counts casts, `profile.sh`  
  profiles a run by function.  
- warp's branch `wasmtime-tuning`: `probes/variants.sh <name> <patch>…` builds a library with prototype patches; the  
  `PROTO` settings there are for measuring only.  
- A run counts only right after `build` of the same lab and settings: machine code of other settings is refused and  
  compiled again within the run, about 47 G more. With epoch checks a self-compile's count varies by 6% with the load.  
- Baseline: wap a50f9447b, wasmtime 50.0.0 as warp b88a8ad88 patches it.  

## Results  
| Change | Self-compile | test_records | Machine code | Kind | Upstream |  
|---|---|---|---|---|---|  
| Baseline | 963 G | 20.9 G, 1624 MB | 52.9 G, 19.6 MB | | |  
| No epoch checks | −19% | −20% | −6%, −5% size | setting and wap's native driver | no change needed |  
| Smaller objects (12-byte header, 8-byte alignment) | −4% | −1%, −22% memory | 0 | patch, 23+ 21− lines | yes |  
| Collector's copy loop inline | −2% | 0 | 0 | patch, 307 lines | yes |  
| Element address without the array's whole size | −2% | −4% | −1% | patch, shorter than before | yes |  
| Final types: a type that extends another and that no type extends | −2%, −5% without epochs | −2% | −11%, −7% size | emitter, 3 lines | no change needed |  
| Final classes, on top of final types | 0 | 0 | 0, −1% size | not worth it: a class final in one module and open in another is two types | |  
| One cast per matched case, on top of final types (`probes/wasmtime/cast-once.patch`) | −2% without epochs | −4% | −3%, −3% size | emitter, 15 lines: too many for the gain | no change needed |  
| Inlining across functions (`inlining=gc`), on top of all | −2%, collatz 0 | −3% | +8%, 2.2 GB instead of 0.5 | setting | no change needed |  
| No unwind tables | – | 0 | 0, −4% size | setting | no change needed |  
| No address map | – | −1% | −1%, −9% size, a trap names no place | setting | no change needed |  
| No symbols, no threads | – | 0 | 0, −7% size | setting | no change needed |  
| Optimized for size | – | 0 | 0 | setting | no change needed |  
| Epochs, objects, copy loop, element address and every leaf type final, together | −34% | −30%, −22% memory | −19%, −14% size | | |  

An uncached hello takes 3.64 G, 2.67 G with those together; a cached hello 0.08 G.  

## What costs what  
- An epoch check is a load, a compare and a branch at each function's entry and each loop's head. wap's functions are  
  small, so the checks are a fifth of what runs. They are needed only where wap goes on after a time cap: a law and a  
  console line. Any other run ends with its process, which a watchdog thread does (native `main.c`, `time_cap_set`).  
- A cast to a final type is one comparison; to an open one a lookup in the store's subtype display.  
- An object's header is 12 bytes of data in 16; wasmtime aligns objects to 16. Most of wap's objects are small nodes and  
  texts, so four bytes less and an alignment of 8 save a fifth of the memory a compile allocates.  
- In a self-compile 17% of the time is the collector's and 10% the comparison of two texts.  
- In a run-heavy program (`samples/numbers/collatz.wap`) two thirds of the time is in helpers of a few instructions  
  (`list_item`, `position_of_index`, `#(xs, at)`), yet inlining across functions gives it nothing.  
