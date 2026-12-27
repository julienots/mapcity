#!/usr/bin/env python3
"""Comble les texels jamais cuits (noir pur dans _a ET _m) par leur plus proche voisin : plus d'éclat noir, bords propres au loin.
usage : combler.py nom [nom...]   (à lancer après cast.py)"""
import sys,os,numpy as np
from PIL import Image
def voisin(v):
    """indices du texel plein le plus proche (propagation par sauts)"""
    h,w=v.shape; Y,X=np.mgrid[0:h,0:w].astype(np.int32); y=np.where(v,-9999,Y); x=np.where(v,-9999,X); d=np.where(v,1<<30,0).astype(np.int64); p=max(h,w)//2
    while p:
        for a in(-p,0,p):
            for b in(-p,0,p):
                if a or b:
                    sy=slice(max(0,a),h+min(0,a)); sx=slice(max(0,b),w+min(0,b)); ty=slice(max(0,-a),h+min(0,-a)); tx=slice(max(0,-b),w+min(0,-b))
                    ny=y[sy,sx].copy(); nx=x[sy,sx].copy(); e=(ny-Y[ty,tx]).astype(np.int64)**2+(nx-X[ty,tx]).astype(np.int64)**2; e[ny<0]=1<<30; m=e<d[ty,tx]
                    d[ty,tx][m]=e[m]; y[ty,tx][m]=ny[m]; x[ty,tx][m]=nx[m]
        p//=2
    return y,x
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../game/assets/chars/')
for n in sys.argv[1:]:
    f={k:R+f'{n}_{k}.png' for k in 'amn'}; f={k:p for k,p in f.items() if os.path.exists(p)}
    if 'a' not in f or 'm' not in f: print(n,'sans texture cuite'); continue
    I={k:np.array(Image.open(p)) for k,p in f.items()}
    if len({i.shape[:2] for i in I.values()})>1: print(n,'tailles différentes'); continue
    v=(I['a'][...,:3].max(-1)==0)&(I['m'][...,:3].max(-1)==0)
    if not v.any(): print(n,'rien'); continue
    y,x=voisin(v)
    for k,p in f.items(): Image.fromarray(I[k][y,x]).save(p,optimize=True)
    print(n,'comblé %.1f %%'%(100*v.mean()))
