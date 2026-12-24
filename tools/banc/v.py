import subprocess,re,os
R=os.path.realpath(os.path.join(os.path.dirname(os.path.realpath(__file__)),'../../game'))+'/'
subprocess.run('godot --headless --import',shell=True,cwd=R,capture_output=True,timeout=300)
for it in range(40):
    o=subprocess.run('timeout 60 godot --headless -s outils/verif.gd',shell=True,cwd=R,capture_output=True,text=True); t=o.stdout+o.stderr; ch=False
    for m in re.finditer(r'Cannot infer the type of "(\w+)" variable.*\n\s+at: GDScript::reload \(res://(\S+):(\d+)\)',t):
        p=R+m[2]; L=open(p).read().split('\n'); i=int(m[3])-1; n=L[i].replace(f'var {m[1]}:=',f'var {m[1]}=')
        if n!=L[i]: L[i]=n; open(p,'w').write('\n'.join(L)); ch=True; print('fix',m[2],m[3],m[1])
    if not ch: break
print('\n'.join([l for l in t.split('\n') if re.search(r'ERROR|KO|VERIF|at: GDS',l) and 'Failed to load' not in l][:30]))
