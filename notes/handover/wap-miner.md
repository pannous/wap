# wap-miner handover

Role: walk checker. On each landing notice run `bash data/s7-walk-map/run.sh <landed merge> <its first parent>` and
reply "lost / new" for walks, rejections and term-less keeps to the integrator; the supervisor and author when a site is
lost or a meter rises.

- Worktree: none; tools in the main checkout's data/s7-walk-map/ (ignored; no commits). Main checkout is clean.
- Interrupted (rerun): `bash data/s7-walk-map/run.sh de62d338a b21e4ca13`, stopped by the reboot prep.
- Changed just before: patch.py keeps the tree's own hold-back in term_of (`fact is Error or empty_root or by_effect → ø`)
  and says each held-back site KEPT with its bucket (empty root / by effect / error fact, no meter); aggregate.py
  checks KEPT as a third meter. Runs now live in runs/patch-<patch.py hash>/<revision>/, so every base is re-measured
  once (old runs in runs/<revision>/ were measured with the stale patch, which counted empty roots, by-effect and error
  facts as rejected and read them with form_term).
- Waiting on me (for wap-supervisor): on de62d338a, the 9 term-less sites by vitals bucket, written to
  data/s7-walk-map/de62d338a-buckets.md, plus the number of "error fact, no meter" sites in the self-compile and two
  example sites. The supervisor then picks an owner for a vitals line "error facts N" or for counting them as rejected.
- Old-patch site list on de62d338a (REJECTED 9): terms.wap:1640:48 Try, types.wap:579:35 Case ×2 (unbound local),
  types.wap:663:79 If ×2 (unbound local), emit/lists.wap:27:62 Call #, emit/primitives.wap:137:68 Call #,
  emit/values.wap:264:68 Block, type_notation.wap:127:35 Block.
- Next: rerun the line above, then
  `grep -E '^(WHY|KEPT|REJECTED) ' data/s7-walk-map/runs/patch-*/de62d338a/self.visits`, and write and send the summary.
