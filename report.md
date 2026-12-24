# Three tools of wap: eval, wap app and wap dev, wap --sandbox

No line of core or kernel was changed. No agent's name is in a commit. The wiki was not pushed; the lines to change stand under WIKI.

## FIXED

### `wap --sandbox program.wap`, branch `sandbox`

A program run so may compute, print, read its standard input, and use the clock and random numbers. Everything else ends the run with status 1 and one line, for example:

    wap: capability denied: path_open needs the file capability, which wap --sandbox does not grant

- The native wap decides, where it links the words a program's module asks for. A list names the words allowed: 10 WASI words, 7 math functions, and one word that tells a program its options (it gets none). Any other word is refused, also one that nobody has thought of. What the compiler says about effects is never asked.
- As a second wall, the program's run is given no folder and no environment at all.
- A program can also be a module made by hand. I attacked it that way and found four ways to crash the native wap itself (an allowed math function declared with 60 numbers, with an address, or with a reference as its result; a `main` that is no function). All four are closed: an allowed C function takes at most 8 plain numbers and gives one, and wap checks that what it calls is a function. These have checks too.
- The compile is closed too. Otherwise `embedded("secret.txt")` or `use "/some/file"` could read a file while the program is built. The compiler gets the program's text and can open only wap's own folder and an empty one.
- So a sandboxed program is one file: it cannot `use` a file beside it. See ASK 1.
- `try` does not catch a refusal. The run ends.
- Library changes: `process` asks for the process first, before it makes temporary files, and `fetch` first tells the host that it wants the network. Without these two the refusal would name the wrong ability. They only make the message right; without them everything is still refused.
- `--sandbox` runs programs only: before `build`, `verify`, `test` or the console it is refused.
- Size: 150 lines added and 19 removed, without the test and the notes.
- Checks: 1 line leaves `test/reds.txt` (`wap --sandbox refuses a process`). New: `test/wap/test_sandbox.wap`, 20 checks, all green: a file read, a file write, a folder listing, a process, a network request, the environment, a C function, an unknown C function, `embedded`, compiled and hand-made modules, and that plain programs run.

### `wap dev`, `wap build --site` and `--page-steps`, branch `wap-dev`

- `wap build --site[=<folder>] page.wap` writes the page as a static site (`lib/site/command.wap`, plain wap).
- `wap dev page.wap [port]` serves it. A changed file reloads the page. A file that does not compile shows the compiler's error on the page, and the last good version stays.
- Tried in Chromium on Linux: the page loads, two clicks count to 2, a change to the file shows, an error shows, the repaired file shows again.
- `--page-steps` does what a visitor does (click, type, submit) before a page program prints its page.
- I left out `--dev`: a site for `wap dev` is the same as any other.
- A seed now carries the page's scripts in `lib/site` (`scripts/lib/wap-beside.sh`). `wap dev` needs a seed made after this lands.
- Size: 136 lines added and 21 removed, without the test: 115 more than before.
- Checks: new `test/wap/test_site.wap`, 12 checks, all green. The 6 checks on `test/reds.txt` for `wap app` and `wap dev` stay red, for reasons that are not in these tools: see BIGGER 2 and 3.

## BIGGER

### 1. `eval`, branch `wip-eval`: done and tested, but longer than you named

You named 40 to 80 lines. It is 134 lines added and 15 removed in the library, the tool and the native wap; about 100 of the added ones are code, the rest comments. The reason: the text runs inside the program's own run, so that lists and other values go in and out as they are and `try` catches what the text raises. That needs a part in the native wap (`evaluation.wap`, 50 lines) beside the tool (`eval.wap`, 43 lines). A shorter way would start a second wap and read its printed answer back, but then a value could come back as a wrong one.

- `eval("x*2", with: {x: 5})` is 10, without any `use`. It goes the way `parse` goes: `eval.wasm` lies beside the compiler, and only a program that uses `eval` loads it.
- The text knows only the names in `with:`. A text that does not compile, a `raise` in it and a failure like a missing list item are all caught by `try`. `effects of` says `Eval`.
- The guardrails test gains one red line, `boxed-any`: `eval`'s values can truly be anything, but its list of exceptions says never to add one. Allowed or not is yours to say (ASK 3).
- `interpret` and `lib/interpret.warp` are gone. 8 lines leave `test/reds.txt`. `test/test_eval.wap` has 13 checks, all green.
- One rewrite rule, in `lib/extra/evaluated.wap`: it hands the text's last value back where a program would print it. A function cannot do that, because only a rule sees which statement is the last.
- Each `eval` takes about half a second, the time of one compile.
- Limits: a class value or an object that only the text knows cannot be printed by the caller (wap says "no show takes this value's type"). It works in the native wap only, not on the playground page.
- In a sandbox `eval` is refused.

### 2. "700000001 is no handle of this run": the library is read twice

This hid the real error of a failed `command(...)`. `command` itself keeps its message; I checked it. The fault is in how modules are found, in core: a program inside wap's own folder that says both `use lib.app.command` and `use os` gets the library twice, once from the tree and once from the compiler's folder. A C pointer noted in one copy is unknown in the other. "reads EPOCH_FIELDS before the statement that gives it its value" comes from the same place. A program outside wap's folder never meets it.

    use test.wap.scripted
    use lib.site.command
    print real_folder("lib")

The place is `modules_found` in `wap/core/analyze/declarations.wap`: `use os` should take the library of the tree the file stands in, as a file inside `lib/` already does. There are two ways, and both change what `use` finds, so the choice is yours: `lib.x` always means the compiler's own library, or `use os` in a folder that has its own `lib/` means that one. Neither was tried or counted.

### 3. `p { "x" }` with a blank before the block

wap says "no p takes (text)"; `p{ "x" }` works. The two checks in `test_app_wanted.wap` are written with the blank, so they stay red until this known fault (9 lines of `test_markup_wanted.wap` in `test/reds.txt`) is fixed.

## ASK

1. May a sandboxed program `use` its own files beside it? I chose no, the safe side: a program in your downloads folder could otherwise read what lies next to it.
2. The wiki says a sandboxed program may use the network and may write in its own folder. You asked for neither, so I built neither. The wiki lines below say so.

3. May `eval` stand on the guardrails' list of exceptions (`test/wap/guardrails_allowed.txt`, rule `boxed-any`)?

## MERGING

All branches stand on main at 2faf324. Two pairs meet in neighbouring lines, and both sides stay in each place:
- `sandbox` with `wip-eval`: `store_made` in `wap/extensions/native/run.wap`. Keep `opened_folders()` and the `said` line for stderr.
- `sandbox` with `wap-dev`: the option table in `commands.wap`, and the options loop in `driver.wap`.

## TESTS

Each branch: hello, its own checks and the command line tests, green on the commit pushed. Before the last move to main also the areas c, os, files, callbacks, foreign, process, net, library, native and guardrails (`sandbox`), effects, native, library and guardrails (`wip-eval`), markup, app, dev, native, library and guardrails (`wap-dev`). No line is red that main does not have red, but for `boxed-any` above. Two red checks of `test_native.sh` and two of `test_dev_wanted.wap` are not in `test/reds.txt`, but they are red on main on Linux as well.

## NOT DONE, NOT RUN

- `wap app page.wap` in a window of its own: not written; on the branch below it says so and names `wap app check` and `wap dev`. The library calls an option `--app-window`, which needs new code in three places that only a Mac can try.
- `wap app check page.wap`, branch `wip-app-window` (on top of `wap-dev`): the command is there, and the page and its steps are right on Linux. Reading the text in the Mac's web view has been run by nobody.
- Nothing here was run on a Mac.

## WIKI

`evaluation.md`
- old: `* `x()` runs a block once ([[full-evaluation]] runs it fully). `x!` runs nothing:`
- new: `* `x()` runs a block. `x!` runs nothing:`
- add at the end: `A text that does not compile, or that fails, is a failure `try` catches: `try eval("(1 + ") else 0`.`

`full-evaluation.md`: remove the page. Its line about `eval(text)` is in `evaluation.md` already. Links to it: `block.md`, `charged.md`, `evaluation.md`.

`block.md` line 36
- old: `` `interpret x` runs a block fully, including nested blocks ([[full-evaluation]]). ``
- new: (remove)

`charged.md`
- old: ``| **`x()` / `interpret x`** | run a block (once / fully, [[full-evaluation]]); `x!` only unwraps an [[optional]] |``
- new: ``| **`x()`** | run a block; `x!` only unwraps an [[optional]] |``
- old: `Running data (`interpret d`) is allowed but gets a got-it warning ("running data as code").`
- new: `A text is run as code by `eval` ([[evaluation]]).`
- old: ``removed. `interpret x` evaluates fully, including nested blocks ([[full-evaluation]]).``
- new: `removed.`
- line 5 also links `[[full-evaluation]]`: remove the link.

`effect.md`
- old: ``- **Eval**: running code given at run time (`interpret`)``
- new: ``- **Eval**: running code given at run time (`eval`)``

`keyword.md`
- old: ``| interpret | | run data as code at run time | `y = data 6*7; interpret y` → `42` |``
- new: (remove)

`cli.md`, Sandbox
- old: `` `wap --sandbox program.wap` runs a program you do not trust, as hosted programs run: it reaches the network (`fetch`), but writes files only inside the state folder (the working directory, `..` and symbolic links refused) and starts no process, sound player, MIDI sender or C library. A refused word is the error "capability denied", naming the flag: ``
- new: `` `wap --sandbox program.wap` runs a program you do not trust. It may compute, print, read its standard input, and use the clock and random numbers. It is refused files, processes, the network, the environment and C libraries. It is one file: a file it names in a `use` is not read. A refused word ends the run with "capability denied" and names the ability it needs; `try` does not catch it: ``
- old: `exec("sh", "echo hi")      // os.exec needs the process capability, which wap --sandbox does not grant`
- new: `exec("sh", "echo hi")      // process_environment needs the process capability, which wap --sandbox does not grant`
- old: `write(../x.txt, "a")       // writing ../x.txt through ..: … only inside the state folder`
- new: `write("x.txt", "a")        // path_open needs the file capability, which wap --sandbox does not grant`

`cli.md`, Options: add `` `--page-steps <steps>` (what a visitor does before a page program prints its page) `` and `` `--sandbox` `` to the list.

The lines of `cli.md` about `wap build --site` and `wap dev` are right as they stand.
