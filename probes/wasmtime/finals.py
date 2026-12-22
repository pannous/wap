#!/usr/bin/env python3
"""finals.py <module.wasm> <out.wasm>: the module with every type that extends another and has no subtype marked final,
so a cast to it is one comparison. Through text (wasm-tools), which keeps every index."""
import re, subprocess, sys
source, out = sys.argv[1:3]
text = subprocess.run(["wasm-tools", "print", source], capture_output=True, text=True, check=True).stdout
extended = set(re.findall(r"\(sub (\d+) \(", text))
count = 0
def final(m):
    global count
    if m[2] in extended: return m[0]
    count += 1
    return m[1] + "(sub final " + m[3] + " ("
text = re.sub(r"(\(type (?:\$\S+ )?\(;(\d+);\) )\(sub (\d+) \(", final, text)
subprocess.run(["wasm-tools", "parse", "-", "-o", out], input=text, text=True, check=True)
print(count, "types final;", len(extended), "extended")
