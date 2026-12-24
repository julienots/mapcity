"""Prépare les textures du jeu et écrit les réglages d'import (ETC2/ASTC + mipmaps)."""
import os,sys,glob,numpy as np
from PIL import Image
G='/home/user/umna/game/'; T='/opt/src/tex/'
def I(p,s=1024): return Image.open(p).convert('RGB').resize((s,s),Image.LANCZOS)
def layers():
    L=['aerial_grass_rock','forest_ground_04','rock_face_03','dry_ground_01','snow_02','grass_path_2','asphalt_02','coast_sand_01']; s=1024; A=Image.new('RGBA',(s,s*8)); B=Image.new('RGBA',(s,s*8))
    for i,l in enumerate(L):
        d,n,r,h,a=[I(f'{T}ph/{l}_{k}.jpg',s) for k in('diff','nor_gl','rough','disp','ao')]; g=lambda x:x.convert('L'); hh=np.asarray(g(h)).astype(float); hh=(hh-hh.min())/(max(1,hh.max()-hh.min()))*255
        d=Image.merge('RGBA',(*d.split(),Image.fromarray(hh.astype(np.uint8)))); nn=n.split(); A.paste(d,(0,i*s)); B.paste(Image.merge('RGBA',(nn[0],nn[1],g(r),g(a))),(0,i*s))
    A.save(G+'assets/tex/sol_a.png'); B.save(G+'assets/tex/sol_n.png')
def masque(i,r,w): # vert = vitre ; sur 021A et 025A le métal est l'allège, la vitre est le reste sombre
    q=np.asarray(Image.merge('RGB',(r,Image.fromarray(w.astype(np.uint8)),Image.fromarray(w.astype(np.uint8)))).resize((512,512))).copy()
    if i in(3,5): v=((np.maximum(q[...,0],q[...,1])<76)*255).astype(np.uint8); q[...,1]=v; q[...,2]=v
    Image.fromarray(q).save(G+f'assets/tex/fac{i}_m.png')
def facades():
    for i,f in enumerate(['018A','019A','020A','021A','006','025A']):
        p=f'{T}acg/Facade{f}/Facade{f}_1K-JPG_'; c=I(p+'Color.jpg'); r=I(p+'Roughness.jpg').convert('L') if os.path.exists(p+'Roughness.jpg') else Image.new('L',(1024,1024),160); m=I(p+'Metalness.jpg').convert('L') if os.path.exists(p+'Metalness.jpg') else None
        # vitres = zones lisses : elles s'allument la nuit
        rr=np.asarray(r).astype(float); w=np.clip((110-rr)/50,0,1)*255 if m is None else np.asarray(m).astype(float); c.save(G+f'assets/tex/fac{i}_a.jpg',quality=88); I(p+'NormalGL.jpg').save(G+f'assets/tex/fac{i}_n.jpg',quality=88); masque(i,r,w); print(f,w.mean())
def divers():
    for n in('concrete_pavement_02','rock_boulder_cracked','dark_rock_02','volcanic_herringbone_01','marble_cliff_01','moon_04','herringbone_pavement_02','burned_ground_01'):
        for k in('diff','nor_gl'): I(f'{T}ph/{n}_{k}.jpg').save(G+f'assets/tex/{n}_{k}.jpg',quality=88)
    for a,b in(('Onyx013','onyx'),('Marble016','marbre'),('Metal049A','or')):
        for k,q in(('Color','diff'),('NormalGL','nor_gl')):
            p=f'{T}acg/{a}/{a}_1K-JPG_{k}.jpg'
            if os.path.exists(p): I(p).save(G+f'assets/tex/{b}_{q}.jpg',quality=88)
    # bruits tuilables : R nuage, G cellules (distance au bord), B bruit fin, A cellules id
    from scipy.ndimage import gaussian_filter as g
    from scipy.spatial import cKDTree
    r=np.random.default_rng(2); s=512
    def tn(sc,o):
        q=sum(g(r.standard_normal((s,s)),sc/2**k,mode='wrap')*(sc/2**k)*.6**k for k in range(o)); q=(q-q.min())/(q.max()-q.min()); return q
    pts=r.random((90,2))*s; pp=np.concatenate([pts+np.array([i,j])*s for i in(-1,0,1) for j in(-1,0,1)]); yy,xx=np.mgrid[:s,:s]; d,ix=cKDTree(pp).query(np.stack([yy.ravel(),xx.ravel()],1),k=2); ed=((d[:,1]-d[:,0])/34).clip(0,1).reshape(s,s); cid=((ix[:,0]%90)/90).reshape(s,s)
    Image.fromarray((np.stack([tn(40,5),ed,tn(7,3),cid],-1)*255).astype(np.uint8)).save(G+'assets/tex/bruit.png')
def imports():
    n=0
    for p in glob.glob(G+'assets/**/*',recursive=True):
        e=p.rsplit('.',1)[-1].lower(); b=os.path.basename(p); q=p+'.import'; old=open(q).read() if os.path.exists(q) else ''
        if e in('png','jpg') and '/ui/' not in p and '/studio/' not in p:
            if b.startswith('sol_'): s='[remap]\n\nimporter="2d_array_texture"\ntype="CompressedTexture2DArray"\n\n[deps]\n\n[params]\n\ncompress/mode=2\ncompress/high_quality=false\ncompress/lossy_quality=0.7\ncompress/hdr_compression=1\ncompress/channel_pack=1\nmipmaps/generate=true\nmipmaps/limit=-1\nslices/horizontal=1\nslices/vertical=8\n'
            else:
                nm=1 if ('_n.' in b or 'nor' in b.lower()) and not b.startswith('bruit') else 2; raw=b in('bruit.png','relief.png','biomes.png','ao.png','carte.png')
                s=f'[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\n[params]\n\ncompress/mode={0 if raw else 2}\ncompress/high_quality=false\ncompress/normal_map={nm}\ncompress/channel_pack=0\nmipmaps/generate={"true" if b!="carte.png" else "false"}\nmipmaps/limit=-1\nroughness/mode=1\nprocess/fix_alpha_border=true\nprocess/size_limit=0\ndetect_3d/compress_to=0\n'
            if 'compress/mode=2' in old and 'valid=false' not in old and 'detect_3d/compress_to=0' in old: continue
            if b.startswith('sol_') and '2d_array_texture' in old: continue
            if 'detect_3d/compress_to=0' in old: continue
            open(q,'w').write(s); n+=1
    print('imports',n)
if __name__=='__main__':
    if len(sys.argv)>1: [globals()[a]() for a in sys.argv[1:]]
    else: layers(); facades(); divers(); imports()
