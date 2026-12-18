# Token usage and prompt-cache reuse of the fleet

Measure with `~/dev/bin/claude-cache-audit.py [--last N] [--tools]` (reads ~/.claude/projects transcripts).

## Where the tokens go
- Cost is (calls) × (context per call). Long fleet sessions make 1-7k calls at an average context of 160-220k:
  0.3-1.2 G cache-read tokens per session. Everything else is noise beside it.
- The compaction window is the big lever: a session that compacts at C averages about C/2 + base.
  Fleet sessions compact at ~367k; at 200k the same work reads ~40% fewer tokens.
- `claude` keeps only the LAST `--settings` flag: claude-remote.sh passes one merged JSON (compaction window,
  telemetry, plugins off). A second `--settings` silently drops the first.
- In ~/.claude/settings.json a per-model `modelSettings.<model>.autoCompactWindow: "auto"` outranks the top-level
  `autoCompactWindow`.
- Tool results are small (Bash ~1.3k chars/call); outliers: Read ~11k/call, RemoteTrigger ~12.5k/call (list output).

## Cross-session cache reuse
- Every new session reads ~20k (main) / ~26k (Opus subagent) of prefix from cache: system prompt + tools are shared.
- CLAUDE.md files and MEMORY.md go into the first user message, past the last shared cache breakpoint: they are
  written fresh (~18-25k) once per session. Making them identical across roles would not make them shared.
- A subagent on another model (Fable, Haiku, Sonnet) starts cold: its whole prefix is written (18-45k).
- So per-session startup costs ~25k tokens once; the instruction files cost their size on EVERY call
  (12.7k × thousands of calls): shrinking them pays per call, reordering them does not.

## Base context of a lean session (claude-remote.sh default: no MCP, no plugins)
26.5k: system prompt 2.3k, tools 8.8k, skills 2.1k, agents 0.5k, memory files 12.7k
(MEMORY.md 5.3k, wap CLAUDE.md 4.7k, ~/.claude/CLAUDE.md 2.3k, ~/CLAUDE.md 0.5k). Role file + procedure.md add ~5k.
