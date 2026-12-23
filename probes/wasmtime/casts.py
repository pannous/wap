#!/usr/bin/env python3
"""casts.py <module.wat>: which types a module's ref.cast and ref.test name, and how many of those are final or have subtypes"""
import re, sys, collections
text = open(sys.argv[1]).read()
types, order = {}, []
for line in text.split("\n"):
    m = re.match(r"\s*\(type (?:\$(\S+) )?\(;(\d+);\) (.*)", line)
    if m:
        parent = re.match(r"\(sub (?:final )?(?:\$?(\w+) )?\(", m[3])
        types[m[2]] = dict(name=m[1], sub=m[3].startswith("(sub") and not m[3].startswith("(sub final"), parent=parent[1] if parent else None, text=m[3][:90])
    if line.startswith("  (func"): break
parents = {t["parent"] for t in types.values() if t["parent"]}
kinds, by_type = collections.Counter(), collections.Counter()
for op, null, target in re.findall(r"(ref\.cast|ref\.test) \(ref (null )?\$?(\S+?)\)", text):
    t = types.get(target)
    kind = target if not t else "final" if not t["sub"] else "open, has subtypes" if target in parents else "open, no subtypes"
    kinds[op, "nullable" if null else "", kind] += 1
    by_type[op, target, t["text"] if t else ""] += 1
print(len(types), "types,", sum(t["sub"] for t in types.values()), "open,", len(parents), "with subtypes")
for k, n in kinds.most_common(): print(n, *k)
for k, n in by_type.most_common(15): print("  ", n, *k)
