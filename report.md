UNFINISHED: no verdict — hello failed, whole suite not run

## Setup warnings
none

Branch: land-cloud-text-times-1 bc957804d "chore: cloud run of text-times on main"; first parent 5bb6c1f1c; origin/main 12298b7c3. Areas: whole suite (no cloud-areas line).
Seed: wap-seed-2026-12-24-99fa3dd3.

Hello (test/wap/run.sh --wait hello) exit 1. Full error output (only line):
wap1: types/system.wap line 106:33: split comes from list, which system cannot use: name it otherwise: for line in wasi_environment().split(text_made(1)) { if line.starts_with(entry)  …

So wap1 (seed compiler beside the tree's types module) cannot compile the tree's types/system.wap: seed-rule violation (types source uses a list word 'split' the seed's types module does not give system). Not packed; run not started; no baseline comparison.
