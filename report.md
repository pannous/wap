# Cloud landing suite: land-cloud-json-objects-2

## Setup warnings
none

- Branch: land-cloud-json-objects-2 @ ef4e96bf2 "chore: cloud run of json-objects on main"; first parent 25b6383d0; main f468a201d
- Areas: hello json json_class yaml router class_page class_init class_wanted keyword_page generic_fields storage markup library self
- Baseline: f468a201d (35 min old) full suite: 5136 ✓, 702 ✗, 8 skipped in 472 tests
- This run: 290 ✓, 51 ✗, 1 skipped in 18 tests, 1474 s
- Native wap: built/hello green (11 ✓). Compiler packed: yes (/tmp/build.tar.xz, 5.0M). Setup 24 s; run ~25 min.

## Newly failing (31 by name; cause below)
Root cause: lib/json.wap line 29:1 declares `field_values`, which the prelude (prelude.wap line 223) already defines as `field_values(value: any): map<text, any>` -> the compiler refuses. Every program that imports json (router, markup, web, net, wagi, ... 'compiles alone') fails with it:
- test_json.wap, test_json_class.wap, test_markup.wap, test_router.wap compiled and ran
- use markup, use router, class Box { v: int; double := v * 2 }, 5 route tests (get "/greet/:who", "/hello/:who", "/square/:n:int", route parameter tests)
- 18 lib/*.wap 'compiles alone' (agent, app/command, dev/command, earthquakes, extra/netbase, feeds, host/native, host/native/webview, json, lsp/lsp, markup, net, polymarket, router, script, wagi, web, wikipedia)
- wap/test_self.sh: "wap1 compiles wap's compiler in under two minutes": got 134 s CPU (possibly load; likely not from the branch)

## Newly passing
Not comparable: baseline is a full suite, this was an areas run (680 baseline reds not in these areas). NEW lines: none identified.
