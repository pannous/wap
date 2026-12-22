# reached.py <built compiler folder>: every function of its compiler and tools by name, one line each: hit when a run entered it, else not
import codecs, glob, os, re, sys, warnings
warnings.simplefilter("ignore")
folder, hits, names = sys.argv[1], set(), {}
for f in glob.glob(f"{folder}/bin/hits/*"):
    hits |= {l.strip() for l in open(f, errors="replace") if re.fullmatch(r"[a-z]\d+\n", l)}
for ids in glob.glob(f"{folder}/cov/*.ids.tsv"):
    tag = os.path.basename(ids)[0]
    for l in open(ids):
        n, fn = l.rstrip("\n").split("\t", 1)
        fn = codecs.escape_decode(re.sub(r"\\([0-9a-f]{2})", r"\\x\1", fn[2:-1] if fn.startswith('$"') else fn[1:]).encode())[0].decode("utf-8", "replace")
        names[fn] = names.get(fn, False) or tag + n in hits
print(f"{len(glob.glob(f'{folder}/bin/hits/*'))} runs, {len(hits)} hits, {sum(names.values())} of {len(names)} functions")
for fn, hit in sorted(names.items()): print(("hit" if hit else "not") + "\t" + fn.replace("\n", " "))
