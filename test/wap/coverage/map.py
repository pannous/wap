import re, sys
current=None; ids={}; first={}
lines=open(sys.argv[1]).read().split("\n")
for i,l in enumerate(lines):
    m=re.match(r' \(func (\$"(?:[^"\\]|\\.)*"|\$\S+)',l)
    if m: current=m.group(1); continue
    if 'call $log_execution' in l:
        n=int(re.search(r'i32.const (\d+)',l+lines[i+1]).group(1))
        ids[n]=current; first.setdefault(current,n)
with open(sys.argv[2],"w") as f:
    for fn,n in first.items(): f.write(f"{n}\t{fn}\n")
print(len(first))
