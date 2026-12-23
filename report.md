# Playground memory limit  

Branch `land-cloud-playground-memory`, three commits on `main` 252f8ea.  

## In short  

- **Likely culprit: `shader_trails`.** Any shader that reads `$previous` made one canvas-size texture a frame and never  
  destroyed it; they waited for a garbage collection that seldom came. In a 1226×346 pane its GPU process took 1.85 GB in  
  45 s, the whole browser 2.99 GB (3.11 GB over 90 s). Fixed: 156 MB and 1.39 GB, flat over 90 s. It is the only menu sample  
  that passed 2 GB here, and the fault was in `host-gpu.js`. What it takes in a full-size window on a Mac is not measured; the  
  textures grow with the pane, so it should be several times more.  
- `fluid_flame_mouse` and `fluid_25d` had a second fault: after the pane's first resize they showed no picture, and the GPU  
  process of `fluid_flame_mouse` grew some 4.5 MB a second (652 MB after 100 s). Fixed: they paint, at about 175 MB, flat over 60 s.  
- A program over 2 GB is stopped as by Stop, and the page says `stopped: the program used 2.31 GB of memory, over the limit  
  of 2.00 GB`.  
- **Not covered: a program that never sleeps, paints or ends.** It can fill the garbage-collected heap to Chrome's 4 GB and  
  crash the page within the 10 s run limit (tried twice, crashed twice). No browser API sees it coming.  

## Built  

**In the page** (`host-memory.js`, 41 lines, holds the constant `MEMORY_LIMIT`)  
- Every GPU buffer and texture is made by one counting function in `host-gpu.js`. The page's shader canvases and the raylib  
  and SDL windows count too. An allocation over the budget is refused before it is made, and the page stops the program.  
- The heap is measured with `measureUserAgentSpecificMemory()`. The browser answers only while a Worker pauses, and wap's  
  sleeps waited busily, so it never answered for an animation. Where the browser can suspend a program (JSPI) and measure,  
  a sleep now gives the thread back, and so does a painted frame, at most ten times a second.  
- `?memory_limit=<MB>` sets another limit for a page; the test uses it.  

**Given back after each run**  
- Fields, previous frames, depth targets, the atlas, grown answer buffers, kept paintings, and the download links and sound  
  files of the run before.  
- A playground page left behind: Chrome kept it, with its Workers, for the Back button, and while it was kept did not  
  measure the next page. Back now loads it anew, with the code it had.  
- Ten GPU runs in one page: GPU process 94 → 303 MB before, 142 MB at the end after.  

**In `test_in_browser.py`**  
- One run on a machine at a time; a second one waits (`--beside-others`: it does not).  
- `ps` reads the browser's whole process tree every second and after each sample, on macOS too. Over 3 GB the browser is  
  killed, the sample named with the largest processes, and the sweep goes on in a fresh browser.  
- Seen working in `--examples`, `--samples` and the loop of `--tests` (limits of that: below).  

Lines, added and removed: page 251 / 41, test runner 175 / 69, `test_playground.sh` 4 / 0. Nothing in `wap/`, `build.sh` or  
the existing tests' assertions. `run_sample` is unchanged.  

## The ten hungriest samples  

All 262 menu samples ran alone in a fresh browser for 14 s under a 4.5 GB cgroup cap (on the `main` of the start, shaders  
painting through pixels): none passed 1.6 GB. The 26 hungriest and most suspect then ran 45 s in a 1728×1000 window at  
device scale 2, on SwiftShader, painting into the page's real canvas. Sizes are resident MB summed over all processes; **an  
idle page is already about 1000 of them**, partly shared pages counted more than once.  

| sample | whole browser, before | GPU process, before | whole browser, after | what holds it |  
|---|---|---|---|---|  
| shader_trails | **2992** | **1847** | 1387 | GPU: `$previous` textures never destroyed (fixed) |  
| fluid_25d | 1734 | 302 | 1636 | GPU: work piling up (fixed), fields |  
| fluid_flame_mouse | 1719 | 280, growing | 1630 | GPU: work piling up (fixed), fields |  
| gaussian_splats | 1504 | 147 | 1439 | page process |  
| julia_sliders | 1502 | 170 | 1489 | page process; its 1600×900 canvas |  
| ocean_sunset | 1462 | 148 | 1404 | page process |  
| warp_compiled_wgsl_shader | 1459 | 156 | 1499 | page process |  
| shader_fields | 1455 | 188 | 1426 | GPU fields, page process |  
| webgpu | 1435 | 144 | 1462 | page process |  
| manual_3d_object_viewer | 1429 | 134 | 1471 | page process |  

"Page process" is mostly not the program's data: the heap the browser measured was 16 to 57 MB in every sample. The rest is  
compiled code, the Workers and, for an animation, the standby Worker with a second compiler. No sample is held by linear  
memory. Differences of some 50 MB between before and after are noise.  

The others named in the brief, before / after: ringed_planet 1404 / 1405, million_trees 1428 / 1352, ocean 1413 / 1396,  
northern_lights 1406 / 1396, voronoi 1285 / 1329, sound_patterns 1258 / 1241, uniscript_text 1225 / 1225. ez_forest does not  
compile (`nothing defines window_width`), so its memory is unknown.  

## Unwatched  

- **Firefox and Safari have no such API: the heap and linear memory of a program are not watched there at all.** Only GPU  
  buffers, textures and canvases are counted. The same holds for a Chrome page that is not cross-origin isolated.  
- In Chrome: a program that never pauses (above), and raylib or SDL loops, whose frame wait is still busy.  
- The browser takes some 15 to 25 s to answer, so a fast program can pass 2 GB by far before it is stopped. The process can  
  hold two to four times what is measured (0.8 GB measured, 2.0 GB resident), as garbage does not count.  
- Compiled code is in no count. Built sites (`site.js`) refuse GPU memory over the budget, but watch no heap.  
- On macOS `ps` does not count compressed memory, so the runner's guard may act late there.  
- Safari's pages are not children of `safaridriver`: the runner does not see them.  

## Tests  

- New check in the tour and `test_playground.sh`: a program growing without end is stopped with the message, then the next  
  program and `fizzbuzz` run in the same page.  
- The whole tour in headless Chromium: 326 of 357 entries pass, and the 31 that fail also failed in a tour of `main` taken  
  earlier the same evening (blocked hosts, missing fonts and meshes, samples that do not compile, slow frames).  
- After that tour only `host-gpu.js` changed; the 63 samples that draw and all page checks then ran again. The one new red,  
  "picking examples in the menu keeps the page", also fails on `main` when the check run just before it is the same.  
- Slow first frames (`julia_sliders`, `ocean`, the `finger_paint` check) time out on a busy machine, on `main` alike.  
- `test_playground.sh` itself was not run as a whole; its new check was, through the test runner.  

## Not checked  

- The last rebase brought in compiler and library changes from `main`; everything above was measured on `main` e26c9f6 or  
  earlier. The landing suite of this push is the first run on the final base.  
- A real GPU, macOS, Firefox and Safari: only headless Chromium on SwiftShader, on Linux.  
- `agent-browser` could not be installed (npm is blocked), so a small stand-in drove the browser.  
- `--samples` and `--tests` cannot start in this repository: `test/samples.txt` is missing, and `--tests` calls `warp`'s test  
  commands. The guard ran in `--samples` with an empty list in its place, and in `cases_ran` called directly.  
- `page_programs.mjs` fails here on `main` too (`unreachable`, Node 22), so its checks say nothing about this change.  
- That `shader_trails` filled the 32 GB Mac is likely, not proven.  

`MEMORY_HUNGRY_SAMPLES` still keeps ringed_planet, uniscript_text and sound_patterns out of the tour. With the guard in place  
they could go back in.  
