#!/usr/bin/env python3
"""Règle l'import des textures 3D : compression GPU partout, tailles bornées. À lancer après un import de nouveaux modèles,
puis relancer `godot --headless --import`. Sans ça, Godot laisse les textures des .glb non compressées en mémoire vidéo."""
import glob,re,os
G=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../game/assets/'); n=0
def met(s,k,v): return re.sub(r'(?m)^'+re.escape(k)+r'=.*$',f'{k}={v}',s)
for p in glob.glob(G+'decor/*.import')+glob.glob(G+'chars/*_m.png.import'):
    s=o=open(p).read(); f=os.path.basename(p)
    if 'importer="texture"' not in s: continue
    if '/chars/' in p: s=met(s,'process/size_limit',1024)
    else:
        if 'compress/mode=0' in s:
            nor='_nor' in f; s=met(s,'compress/mode',2); s=met(s,'mipmaps/generate','true'); s=met(s,'compress/normal_map',1 if nor else 2); s=met(s,'roughness/mode',1); s=met(s,'detect_3d/compress_to',0)
        s=met(s,'process/size_limit',512 if '_arm' in f else 1024)
    if s!=o: open(p,'w').write(s); n+=1
print(n,'réglages changés')
