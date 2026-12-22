"""callers.py <profile folder> <function's name start> [<name start to look past>…]: who calls a function in a sampled
run (profile.sh), as shares of the profile's samples, looking past the helpers named, themselves counted once however deep."""
import bisect
import collections
import re
import sys

ROWS = 15
folder, wanted, past = sys.argv[1], sys.argv[2], tuple([sys.argv[2], *sys.argv[3:]])
code = sorted((int(at, 16), int(size, 16), name) for at, size, name in
              (line.rstrip("\n").split(" ", 2) for line in open(f"{folder}/perf.map", errors="replace")))
starts = [entry[0] for entry in code]


def name_at(address):
    at = bisect.bisect_right(starts, address) - 1
    return code[at][2] if at >= 0 and address < code[at][0] + code[at][1] else None


total = int(re.search(r"^total (\d+) samples", open(f"{folder}.txt").read(), re.M)[1])
stack, callers, inside = [], collections.Counter(), None  # inside: how deep the outermost call of the function is
for line in open(f"{folder}/sample.txt", errors="replace"):
    if line.startswith("Total number in stack"):
        break
    frame = re.match(r"([ +!:|]*)(\d+) (.*)", line)
    if not frame:
        continue
    depth, count = len(frame[1]), int(frame[2])
    address = re.search(r"\[(0x[0-9a-f]+)", frame[3])
    name = (name_at(int(address[1], 16)) if address else None) or frame[3][:60]
    while stack and stack[-1][0] >= depth:
        stack.pop()
    if inside is not None and inside >= depth:
        inside = None
    if inside is None and name.startswith(wanted):
        inside = depth
        callers["all of it"] += count
        callers[next((above for _, above in reversed(stack) if not above.startswith(past)), "the start")] += count
    stack.append((depth, name))
for name, count in callers.most_common(ROWS):
    print(f"{100 * count / total:5.1f}% {name[:120]}")
