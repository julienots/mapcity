"""Montage du prologue : images calculées → 24 i/s, lueur, titre, voix, musique, bruitages → .ogv + sous-titres."""
import subprocess as sp,os,sys,glob,json,shutil,numpy as np,soundfile as sf
from PIL import Image,ImageFilter
S='/opt/src/film/'; G='/home/user/umna/game/'; A=G+'assets/'; T='/opt/src/film/mont/'; os.makedirs(T,exist_ok=True); FPS=24; W,H=1120,468
PL=[('vide',7.6),('proces',9.0),('iskara',1.9),('othmar',2.1),('vespre',3.0),('tanhel',5.2),('coeur',6.8),('prison',7.6),('pensee',9.0)]; FIN=6.4
def sh(*a): r=sp.run(a,capture_output=True,text=True); assert r.returncode==0,(a,r.stderr[-900:])
def plan(n,d):
    o=T+n+'.mkv'; f=sorted(glob.glob(S+n+'/[0-9]*.png')); k=[int(os.path.basename(x)[:-4]) for x in f]; att=int(d*12); pas=1 if len(k)>=att else 2; l=[S+n+f'/{i:04d}.png' for i in range(0,att,pas)]; l=[x for x in l if os.path.exists(x)]; assert len(l)>=(att+pas-1)//pas,(n,len(l),att)
    if os.path.exists(o) and os.path.getmtime(o)>max(os.path.getmtime(x) for x in l) and not '-f' in sys.argv: return o
    q=T+n+'_i/'; shutil.rmtree(q,ignore_errors=True); os.makedirs(q); l=l+[l[-1]]  # une image tampon pour la fin de l'interpolation
    for i,x in enumerate(l): os.symlink(x,q+f'{i:04d}.png')
    fr=12//pas; nf=int(round(d*FPS))
    vf=f"[0:v]format=yuv444p,minterpolate=fps={FPS}:mi_mode=mci:mc_mode=aobmc:me_mode=bidir:vsbmc=1:scd=none,tpad=stop_mode=clone:stop_duration=1,format=gbrp,split=3[a][b][c];[b]curves=all='0/0 .45/0 1/1',gblur=sigma=9[g];[c]curves=all='0/0 .6/0 1/1',gblur=sigma=34[h];[a][g]blend=all_mode=screen:all_opacity=.55[d];[d][h]blend=all_mode=screen:all_opacity=.45,vignette=PI/5.5,noise=alls=5:allf=t,format=yuv444p[v]"
    sh('ffmpeg','-y','-framerate',str(fr),'-i',q+'%04d.png','-filter_complex',vf,'-map','[v]','-frames:v',str(nf),'-c:v','ffv1',o); return o
def titre():
    o=T+'titre.mkv'; q=T+'titre_i/'; shutil.rmtree(q,ignore_errors=True); os.makedirs(q); L=Image.open(A+'ui/logo.png').convert('RGBA'); n=int(FIN*FPS)
    for i in range(n):
        t=i/FPS; e=.62*(1+.018*t); l=L.resize((int(1300*e),int(460*e)),Image.LANCZOS); a=np.clip((t-.7)/.10,0,1)*np.clip((FIN-.2-t)/1.2,0,1); fl=np.exp(-max(0,t-.75)*2.6)*(t>.7); f=Image.new('RGB',(W,H)); x,y=(W-l.width)//2,(H-l.height)//2-12; g=Image.new('RGB',(W,H)); g.paste(l,(x,y),l); g2=g.filter(ImageFilter.GaussianBlur(26)); r=np.asarray(g,float)*(1+1.6*fl)+np.asarray(g2,float)*(.5+3.2*fl); Image.fromarray(np.clip(r*a,0,255).astype(np.uint8)).save(q+f'{i:04d}.png')
    sh('ffmpeg','-y','-framerate',str(FPS),'-i',q+'%04d.png','-c:v','ffv1','-pix_fmt','yuv444p',o); return o
def son(total):
    SR=44100; N=int(total*SR); m,sr=sf.read(A+'sons/mus_film.ogg'); x=np.zeros((N,2)); k=min(N,len(m)); x[:k]=m[:k]*.62; duc=np.ones(N); v=json.load(open(G+'data/voix.json')); st=[]
    def pose(p,t,g,voix=False,r=1.0):
        a,s=sf.read(p); a=a if a.ndim==2 else np.stack([a,a],1); s*=r
        if s!=SR: z=np.arange(int(len(a)*SR/s))*s/SR; a=np.stack([np.interp(z,np.arange(len(a)),a[:,c]) for c in (0,1)],1)
        i=int(t*SR); n=min(len(a),N-i); x[i:i+n]+=a[:n]*g
        if voix: duc[max(0,i-3000):i+n]=.55
        return n/SR
    V=[('f01',2.0),('f02',8.0),('f03',17.0),('f04',18.9),('f05',21.0),('f06',23.9),('f07',29.8),('f08',36.7),('f09',44.2)]; w=np.hanning(9001); w/=w.sum(); y=x; durs=[]
    for i,t in V: durs.append(sf.info(A+f'voix/{i}.ogg').duration); duc[int((t-.15)*SR):int((t+durs[-1])*SR)]=.58
    from scipy.signal import fftconvolve
    duc=fftconvolve(np.pad(duc,4500,mode='edge'),w,'valid')[:N]; x*=duc[:,None]
    for (i,t),d in zip(V,durs): pose(A+f'voix/{i}.ogg',t,1.0); st.append([t-.1,t+d+.25,v[i]['texte']])
    E=A+'sons/'
    for n,t,g,r in (('yeux',4.4,.5,.8),('coeur_battement',.6,.6,.8),('coeur_battement',2.2,.45,.8),('onde',7.6,.35,.6),('impact_sol',16.9,.5,.8),('impact_sol',18.8,.6,.6),('esquive',20.7,.4,.8),('charge',27.6,.4,.7),('fusion',29.0,.5,.8),('sceau_brise',30.7,.5,.7),('coeur_battement',31.2,.8,.9),('coeur_battement',32.4,.7,.85),('coeur_battement',33.7,.55,.8),('pierre_monte',34.6,.5,.7),('effondrement',36.0,.35,.6),('eclat',42.9,.4,.6),('coeur_battement',45.6,.5,.7),('coeur_battement',48.6,.6,.75),('yeux',50.6,.6,.7),('explosion',52.9,.5,.7),('eclat',52.95,.4,.6)): pose(E+n+'.ogg',t,g,r=r)
    f=int(1.4*SR); x[-f:]*=np.linspace(1,0,f)[:,None]**1.5; x=np.tanh(x*.95)/np.tanh(1.0)*.92; sf.write(T+'son.wav',x,SR); json.dump(st,open(G+'data/film.json','w'),ensure_ascii=False); print('son',round(np.abs(x).max(),2),'rms',round(float(np.sqrt((x**2).mean())),3))
if __name__=='__main__':
    c=[plan(*p) for p in PL if not [a for a in sys.argv[1:] if a[0]!='-'] or p[0] in sys.argv]
    if len(c)<len(PL): sys.exit()
    c.append(titre()); total=sum(d for _,d in PL)+FIN; open(T+'l.txt','w').write(''.join(f"file '{x}'\n" for x in c)); son(total); os.makedirs(A+'film',exist_ok=True)
    sh('ffmpeg','-y','-f','concat','-safe','0','-i',T+'l.txt','-i',T+'son.wav','-vf',f"fade=t=in:d=1.2,fade=t=out:st=7.35:d=0.25:enable='lt(t,7.6)',format=yuv420p",'-c:v','libtheora','-q:v','8','-g','48','-c:a','libvorbis','-q:a','5','-shortest',A+'film/prologue.ogv'); print('film',os.path.getsize(A+'film/prologue.ogv')/1e6,'Mo')
