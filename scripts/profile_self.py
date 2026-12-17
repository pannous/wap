"""profile_self.py <sample.txt> <perf.map>: the self time of a /usr/bin/sample of a wasmtime run, by wasm function.
Reads the call graph of the thread that ran the guest (the one with wasm frames), takes each frame's self count (its count
less its children's), names a JIT address by the perf map's range, and prints `share% count name`, the runtime's own
frames (the GC above all) grouped as `wasmtime: <function>`. Idle threads are skipped. Names after the two files are
looked for, each printed as `inclusive` with the share of the samples whose stack holds it (an outer match counts once).
`profile_self.py --compare <before folder> <after folder>`: every function's self samples added between two
runs, then the inclusive samples added, the most first."""
import bisect, re, sys

TOP = 40
INCLUSIVE_TOP = 300
FRAME = re.compile(r"^([ +!:|]*?)(\d+) (.*)$")
ADDRESS = re.compile(r"\[(0x[0-9a-f]+)\]\s*$")

def perf_map(path):
    starts, entries = [], []
    for line in open(path, encoding="utf-8", errors="replace"):
        parts = line.rstrip("\n").split(" ", 2)
        if len(parts) == 3:
            entries.append((int(parts[0], 16), int(parts[1], 16), parts[2]))
    entries.sort()
    return [e[0] for e in entries], entries

def named(frame, starts, entries):
    found = ADDRESS.search(frame)
    if found and "unknown binary" in frame:
        address = int(found.group(1), 16)
        at = bisect.bisect_right(starts, address) - 1
        if at >= 0 and address < entries[at][0] + entries[at][1]:
            return entries[at][2]
        return "wasm: unnamed"
    name = frame.split("  (in ")[0].strip()
    return "wasmtime: " + re.sub(r"^_R\w*?\d+(\w+)$", r"\1", name)[:90]

def threads(lines):
    """the call graph's threads: (header, [(depth, count, frame)])"""
    graph = []
    for line in lines:
        if line.startswith("Total number in stack") or line.startswith("Sort by top of stack"):
            break
        graph.append(line)
    result, current = [], None
    for line in graph:
        if re.match(r"^    \d+ Thread_", line):
            current = (line.strip(), [])
            result.append(current)
        elif current is not None:
            found = FRAME.match(line)
            if found:
                depth = len(found.group(1))
                current[1].append((depth, int(found.group(2)), found.group(3)))
    return result

def inclusive(frames, starts, entries, wanted, total):
    for word in wanted:
        count, outer = 0, None
        for depth, samples, frame in frames:
            if outer is not None and depth > outer:
                continue
            outer = None
            if word in named(frame, starts, entries):
                count += samples
                outer = depth
        print(f"inclusive {100 * count / total:5.1f}% {count:6d} {word}")

def inclusive_counts(frames, starts, entries):
    """every function's inclusive samples, a function recursing into itself counted once per stack"""
    counts, stack = {}, []
    for depth, samples, frame in frames:
        while stack and stack[-1][0] >= depth:
            stack.pop()
        name = named(frame, starts, entries)
        if all(name != above for _, above in stack):
            counts[name] = counts.get(name, 0) + samples
        stack.append((depth, name))
    return counts

def inclusive_table(frames, starts, entries, total):
    counts = inclusive_counts(frames, starts, entries)
    for name, count in sorted(counts.items(), key=lambda item: -item[1])[:TOP]:
        print(f"inclusive {100 * count / total:5.1f}% {count:6d} {name}")

def guest_inclusive(folder):
    """the inclusive samples of the thread that ran the guest"""
    starts, entries = perf_map(f"{folder}/perf.map")
    for header, frames in threads(open(f"{folder}/sample.txt", encoding="utf-8", errors="replace").read().splitlines()):
        if any("unknown binary" in frame for _, _, frame in frames):
            return inclusive_counts(frames, starts, entries)
    return {}

def self_totals(sample, perf):
    """each wasm function's (and runtime function's) self samples in the thread that ran the guest, and their total"""
    starts, entries = perf_map(perf)
    totals, total = {}, 0
    for header, frames in threads(open(sample, encoding="utf-8", errors="replace").read().splitlines()):
        if not any("unknown binary" in frame for _, _, frame in frames):
            continue
        # each frame's self count: its count less its direct children's, a child subtracted as it is read
        own, stack = [count for _, count, _ in frames], []
        for index, (depth, count, frame) in enumerate(frames):
            while stack and frames[stack[-1]][0] >= depth:
                stack.pop()
            if stack:
                own[stack[-1]] -= count
            stack.append(index)
        for (depth, count, frame), self_count in zip(frames, own):
            if self_count > 0:
                name = named(frame, starts, entries)
                totals[name] = totals.get(name, 0) + self_count
                total += self_count
    return totals, total

def main(sample, perf, wanted):
    starts, entries = perf_map(perf)
    totals, total = self_totals(sample, perf)
    for name, count in sorted(totals.items(), key=lambda item: -item[1])[:TOP]:
        print(f"{100 * count / total:5.1f}% {count:6d} {name}")
    print(f"total {total} samples")
    for header, frames in threads(open(sample, encoding="utf-8", errors="replace").read().splitlines()):
        if any("unknown binary" in frame for _, _, frame in frames):
            inclusive(frames, starts, entries, wanted, total)
            inclusive_table(frames, starts, entries, total)

def compare(before_folder, after_folder):
    """the self samples each function added between two runs (sample.txt and perf.map in each folder), as a share of
    the whole growth, the functions that grew most first; samples are taken at one rate, so they stand for time"""
    before, before_total = self_totals(f"{before_folder}/sample.txt", f"{before_folder}/perf.map")
    after, after_total = self_totals(f"{after_folder}/sample.txt", f"{after_folder}/perf.map")
    growth = after_total - before_total
    print(f"samples: before {before_total}, after {after_total}, growth {growth} ({100 * growth / before_total:+.1f}%)")
    print(f"{'delta':>7} {'growth%':>7} {'before':>7} {'after':>7}  function")
    for name in sorted(set(before) | set(after), key=lambda name: before.get(name, 0) - after.get(name, 0)):
        delta = after.get(name, 0) - before.get(name, 0)
        print(f"{delta:>7} {100 * delta / growth:6.1f}% {before.get(name, 0):>7} {after.get(name, 0):>7}  {name}")
    before, after = guest_inclusive(before_folder), guest_inclusive(after_folder)
    print("--- inclusive, the functions whose stacks grew most")
    for name in sorted(set(before) | set(after), key=lambda name: before.get(name, 0) - after.get(name, 0))[:INCLUSIVE_TOP]:
        delta = after.get(name, 0) - before.get(name, 0)
        print(f"{delta:>7} {100 * delta / growth:6.1f}% {before.get(name, 0):>7} {after.get(name, 0):>7}  {name}")

if sys.argv[1] == "--compare":
    compare(sys.argv[2], sys.argv[3])
else:
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
