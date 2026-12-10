"""profile_self.py <sample.txt> <perf.map>: the self time of a /usr/bin/sample of a wasmtime run, by wasm function.
Reads the call graph of the thread that ran the guest (the one with wasm frames), takes each frame's self count (its count
less its children's), names a JIT address by the perf map's range, and prints `share% count name`, the runtime's own
frames (the GC above all) grouped as `wasmtime: <function>`. Idle threads are skipped. Names after the two files are
looked for, each printed as `inclusive` with the share of the samples whose stack holds it (an outer match counts once)."""
import bisect, re, sys

TOP = 40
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

def inclusive_table(frames, starts, entries, total):
    """every function's inclusive share, a function recursing into itself counted once per stack"""
    counts, stack = {}, []
    for depth, samples, frame in frames:
        while stack and stack[-1][0] >= depth:
            stack.pop()
        name = named(frame, starts, entries)
        if all(name != above for _, above in stack):
            counts[name] = counts.get(name, 0) + samples
        stack.append((depth, name))
    for name, count in sorted(counts.items(), key=lambda item: -item[1])[:TOP]:
        print(f"inclusive {100 * count / total:5.1f}% {count:6d} {name}")

def main(sample, perf, wanted):
    starts, entries = perf_map(perf)
    totals, total = {}, 0
    for header, frames in threads(open(sample, encoding="utf-8", errors="replace").read().splitlines()):
        if not any("unknown binary" in frame for _, _, frame in frames):
            continue
        for index, (depth, count, frame) in enumerate(frames):
            children, scan = 0, index + 1
            while scan < len(frames) and frames[scan][0] > depth:
                if frames[scan][0] == depth + 2:
                    children += frames[scan][1]
                scan += 1
            self_count = count - children
            if self_count > 0:
                name = named(frame, starts, entries)
                totals[name] = totals.get(name, 0) + self_count
                total += self_count
    for name, count in sorted(totals.items(), key=lambda item: -item[1])[:TOP]:
        print(f"{100 * count / total:5.1f}% {count:6d} {name}")
    print(f"total {total} samples")
    for header, frames in threads(open(sample, encoding="utf-8", errors="replace").read().splitlines()):
        if any("unknown binary" in frame for _, _, frame in frames):
            inclusive(frames, starts, entries, wanted, total)
            inclusive_table(frames, starts, entries, total)

main(sys.argv[1], sys.argv[2], sys.argv[3:])
