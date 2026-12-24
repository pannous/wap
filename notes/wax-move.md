# From wap to Wax  

The language is called **Wax**. The new project is `/Users/me/dev/angles/wax`: a fresh git repository without wap's history, `pannous/wax` on GitHub. The folder `/Users/me/dev/angles/wap`, its samples and its wiki are only read, never changed.  

## One script, run again and again  
Work goes on in wap while Wax is made. So the move is a script, `scripts/from-wap.sh <wap folder> <wax folder>`, in the Wax repository: it copies what wap, samples and wiki track on their `origin` main branch, renames, and leaves alone what only Wax has. Running it again after new landings gives one commit "update from wap <sha8>". No renamed file is edited by hand; what the rename gets wrong is fixed in the script. Files only Wax has (the icon, the script) are listed at its top.  

## What comes along  
- all tracked files of wap; samples as the plain folder `samples/`; the wiki as the plain folder `wiki/`  
- not: `data/`, `probes/`, `OLD/`, old `.warp` files, logs, build products, stray files whose name ends in a quote (report them)  
- `CLAUDE.md` stays a link to `AGENTS.md`  
- before the first commit: look through the copy for keys, tokens, mail addresses and private paths, and report what you find  

## Names  
- files and folders: `.wap` → `.wax`, `wap/` → `wax/`, `wap.wasm` → `wax.wasm`, `codemirror-wap-mode.js` and the like  
- words: wap → wax, Wap → Wax, WAP → WAX, only as a word or a part between `_`, `-`, `.`, `/`: never in `swap`, `swapped`  
- `github.com/pannous/wap` → `github.com/pannous/wax`; the samples link points into the new repository  
- addresses that exist only under the old name (the site warp.pannous.com, published seeds) stay until the new one works; list them  
- "WebAssembly Programming language" as the reading of the name goes: Wax is a plain name  
- the wiki, README, AGENTS.md and notes are documentation: replaced throughout, in this copy only  

## The first compiler  
The old seed reads only `.wap` files. Build Wax's seed in steps: the renamed source laid out under the old file names, compiled by the old seed, gives a compiler that reads `.wax`; that one compiles the real tree; that result compiles it again, and the last two must be the same bytes. Then the types module and the signed certificates are made anew. Nothing of the old seed stays.  

## The rest of the integration  
- the command `wax` (native host) built and installed as `/Users/me/dev/bin/wax`, beside `wap`, which stays as it is (copy new, then `mv -f`)  
- the host's own words, error texts, cache folders and options: a `wax` run shares no cache or lock with `wap`  
- playground: name, title, examples, share links, editor mode, page icon, workflow  
- Sublime syntax and other editor files  
- test runner, GitHub workflows, seed script  

## Icon  
A candle, drawn as one clean SVG: a wax-coloured candle, a warm flame, readable at 16 pixels and on light and dark ground. From it the page icon, the touch icon and the README's picture. Look at each at its real size before calling it done.  

## Done when  
1. `wax` says hello, runs `samples/` as `wap` does (compare the two lists of failures), and compiles itself to the same bytes twice.  
2. The full suite in the cloud has the same reds as wap at the same commit.  
3. No word `wap` is left in file names or text, except the listed ones and the script.  
4. The playground runs from the new repository.  

GitHub: create `pannous/wax` **private**; it becomes public only after the user has said so. Full suites in the cloud or GitHub Actions, no browser on the Mac.  

## The fleet moves  
`scripts/from-wap.sh` overwrites what it made, so nobody works in Wax before its last run. The order:  
1. wap takes no new task. Each worker finishes the piece in hand, or stops at a safe point, and pushes it.  
2. Finished branches go to wap-integrator as usual. An unfinished one is pushed as `wip-<name>` and comes to Wax as a  
   renamed branch.  
3. Each worker writes its handover, `/Users/me/dev/angles/wax/data/handover/<role>.md`: open branches with tip and  
   state, next step, what it learned that no note says, open questions. Then its session ends.  
4. wap-integrator lands what is ready, waits for a full suite of that main, and ends last of the workers.  
5. The last run of `scripts/from-wap.sh`; Wax's full suite matches wap's by name. wap's main is frozen from then on.  
6. Wax gets the git hooks, the schedules, the cloud notes' repository and the memory of the sessions.  
7. The new fleet starts in Wax as `wax-<role>`: supervisor first, then integrator, then the workers, each reading its  
   handover. wap-supervisor hands over and ends.  

`wean`, `wasm2c-gc`, `clipboard` and `Voynich` are projects of their own and stay.  
