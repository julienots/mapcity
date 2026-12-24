import re,glob
# ligne « if/elif/for A: …; if B: … » suivie d'un elif/else de même retrait : le else s'accroche au if intérieur
def nus(l): return re.sub(r'"(\\.|[^"\\])*"','""',l).split('#')[0]
for p in sorted(glob.glob('scripts/*.gd')+glob.glob('outils/*.gd')):
    L=open(p).read().split('\n')
    for i in range(1,len(L)):
        m=re.match(r'(\t*)(elif|else)\b',L[i])
        if not m: continue
        a=L[i-1]; 
        if len(a)-len(a.lstrip('\t'))!=len(m[1]): continue
        n=nus(a).strip(); k=re.match(r'(if|elif|else|for|while)\b',n)
        if not k: continue
        # if intérieur en position d'instruction
        if re.search(r'(:|;)\s*(if|for|while)\s[^;]*:',n[len(k[1]):]): print(f'{p}:{i}: {a.strip()[:230]}\n      → {L[i].strip()[:110]}')
