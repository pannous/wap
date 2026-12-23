finished: 318 samples, 245 ok, 71 fail, 0 endless, 2 slow

# Commits

- wap 88a776440244c33856bc74db3a4bfc741ff56740 (2026-12-22T23:21:51+00:00) chore: wap full suite wap tests: 4613 ✓, 889 ✗ in 471 tests, census failed: no census.out written at 202ca43 in 192 min
- samples e7403c8238a9243d15760868d269d7f93961c60d (2026-12-23T00:20:44+01:00) fix: the visualizer uses the shader words and sleeps for a duration

# The ten causes with the most samples

1. **no GPU library (wgpu-native) on the box**: 19, needs `box`: acceleration/gpu_f16.wap, gpu/gpu_visualizer.wap, gpu/kaleidoscope.wap, gpu/lava_lamp.wap, gpu/northern_lights.wap, gpu/ringed_planet.wap, gpu/rings.wap, graphics/fluid_25d.wap, graphics/fluid_flame_mouse.wap, graphics/function_fields.wap, graphics/gaussian_splats.wap, graphics/meshlet_grid.wap, graphics/million_trees.wap, graphics/paint_text_gpu.wap, graphics/shader_brush.wap, graphics/shader_fields.wap, graphics/shader.wap, graphics/shader_trails.wap, graphics/webgpu.wap
2. **use <language> <module> (js, python, cargo, crate) missing**: 5, needs `core`: crates/regex_and_sha2.wap, modules/javascript.wap, modules/rust_crates.wap, python/python_modules.wap, python/numpy_matrix.wap
3. **window library opened under --no-window**: 4, needs `box`: graphics/raylib_circle.wap, graphics/raylib_mouse_circle.wap, graphics/raylib_sleep.wap, graphics/sdl_red_square.wap
4. **shared … = … and the parallel let without use tasks**: 4, needs `sample`: laws/kitchensink.wap, tasks/async.wap, tasks/parallel_let.wap, tasks/threads.wap
5. **host outside the box's network**: 4, needs `box`: web/live_region.wap, world/polymarket_odds.wap, world/strong_quakes.wap, world/wikipedia_edits.wap
6. **words of @primitive files missing (arg_count, write_file, text_of)**: 3, needs `library`: native/arguments.wap, native/files.wap, native/uses.wap
7. **use graphics: no such module**: 2, needs `sample`: gpu/manual_3d_object_viewer.wap, gpu/scene_3d.wap
8. **no GPU: paint falls back to the CPU and one frame takes over 150 s**: 2, needs `box`: gpu/ocean.wap, gpu/ocean_sunset.wap
9. **EZ Tree meshes not fetched (not in git)**: 2, needs `box`: graphics/ez_forest.wap, graphics/tree_study.wap
10. **x ∈ ℚ in an axiom or law of a program that is run**: 2, needs `unclear`: proofs/helpers.wap, proofs/√2_irrational.wap

26 causes have one sample each; causes.tsv lists every one.

# Counts per needs

- box: 36
- sample: 8
- library: 7
- core: 16
- unclear: 6

# How the needs were decided

Besides the logs and the sample lines, small probe programs were run with the same wap (none is in this branch):

- `use tasks` makes `shared n = 0` and `a b = f(1) g(2)` run; the four samples have no `use tasks`. In parallel_let.wap the next refusal then shows in the probe of the same shape: a recursive function needs its result type.
  test/test_thread_wanted.wap, red, wants `shared done = false` without `use tasks`: if that stands, `shared` is `core` instead of `sample`.
- @primitive words: `library` is a judgement from their names; test/test_primitive_wanted.wap, red, wants @primitive functions, so the compiler may need work too.
- `use graphics`: with that line taken out, both samples stop at a later line (scene_3d 24:2, `var nearest = 1e9;`; manual_3d_object_viewer 47:26, `.filter(word => word)`).
- measurements: `(5m ± 1cm) * 2.0` prints 10.000 ± 0.020m, `* 2` is refused.
- todo_app: the same `input{…}` compiles alone and in `form{…}`; inside `form post "/todos" {…}` it is refused.
- html: `input{ id: pwd type: password }` alone gives the same internal message; with the values quoted and a line of its own it stops with `typing holds no definition for this record: the pipeline lost it`.
- gpu_visualizer_warp: `window_open()` is known with `use lib.host.native.window`, not with `use window` or `use frames`.
- music: `play { C4 E4 G4 [C4 G4] }` runs, `play { c4 }` is refused. Whether that belongs in lib/ or in the compiler was not found.
- aquarium: the parts of `shade` tried one by one all ran, `shade` as a whole raises the `<` error, so the place was not found.
- ocean, ocean_sunset: each compiles in 24 s and 23 s; the frame they paint without a window was not done after 180 s. lib/wgsl.wap says of paint: "on the CPU where no graphics card can". They count as `box` for that reason; the logs hold only hints.
- `core` also covers wap/extensions, which the five words of `needs` do not name. The red tests of test/*_wanted.wap ask for some of these forms (map patterns, time literal, quoted code's column, `all numbers`).
- server.wap, component_totals.wap and the two proofs: the logs show the refusal, not where the fix belongs.

# Files the samples wrote in the checkout

`git status --short` in samples: graphics/postcard.bmp, sound/kick.wav (untracked). Ignored files: graphics/evening.bmp, graphics/sunset.bmp, sound/tune.mid, storage/orm.database.sqlite, storage/orm_transaction.database.sqlite, storage/orm_units.database.sqlite, storage/store.database.sqlite, wasm/rust_demo-14624ecf9a1b31.cwasm. No tracked file changed.

# Done differently from the steps

- PARALLEL was 4 at the start. The kernel killed five wap processes for memory (about 4.2 GB each), so the running xargs was told to go down to 3; no kill followed.
- Those five were run again alone: apps/settings_cli, geometry/pga_ray_plane, geometry/pga_point_line_distance and clustering/emeans are ok; acceleration/gpu_f16 fails for the GPU library. census.tsv holds these results and `slow` for the two timeouts. logs/ is the first run (empty or hints only for the five), logs/alone/ the second.
- census.sh ran unchanged, so the .args files beside some samples were not used, and the four raylib and SDL samples stop because `--no-window` refuses their window. They were not tried without it, as this box has no display.
