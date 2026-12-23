"""Traitement des voix : timbre, matière et espace propres à chaque personnage, puis normalisation."""
import numpy as np,soundfile as sf,sys,os; from scipy.signal import resample_poly,fftconvolve; from fractions import Fraction
import sons; from sons import lp,hp,bp,sat,ir,SR; from script_voix import L
SRC='/opt/src/voix/raw/'; OUT='/home/user/umna/game/assets/voix/'; os.makedirs(OUT,exist_ok=True)
def ton(x,k): # rejoue plus lentement : k<1 = plus grave et plus lent
    f=Fraction(1/k).limit_denominator(60); return resample_poly(x,f.numerator,f.denominator)
def etire(x,k): # change la durée sans toucher la hauteur (recouvrement calé)
    W=2048; H=512; o=np.zeros(int(len(x)*k)+W*2); g=np.zeros_like(o); w=np.hanning(W); p=0; x=np.pad(x,(0,W*3)); pos=0; prec=None
    while p+W<len(o) and pos/k+W+400<len(x):
        a=int(pos/k)
        if prec is not None and a>400: 
            ref=x[prec+H:prec+H+W:4]; c=[np.dot(ref,x[a+d:a+d+W:4]) for d in range(-400,400,8)]; a=a-400+8*int(np.argmax(c))
        o[p:p+W]+=x[a:a+W]*w; g[p:p+W]+=w; prec=a; p+=H; pos+=H
    return (o/np.maximum(g,.3))[:int((len(x)-W*3)*k)]
def rv(x,d,m,b=5200): y=np.stack([fftconvolve(np.pad(x,(0,int(SR*d*.6))),ir(d,b)[c])[:len(x)+int(SR*d*.6)] for c in(0,1)]).mean(0); y=y/(np.abs(y).max()+1e-9)*np.abs(x).max(); return np.pad(x,(0,len(y)-len(x)))+y*m
def serre(x,s=.12,r=3.5): # compression
    e=np.sqrt(lp(x*x,18).clip(1e-9)); g=np.where(e>s,(e/s)**(1/r-1),1); return x*g
def traite(q,x):
    x=x/np.abs(x).max()*.8
    if q=='umna':
        a=etire(ton(x,.83),.93); b=etire(ton(x,.52),.58); N=min(len(a),len(b)); a=a[:N]; b=lp(b[:N],900); y=serre(a+b*.42+lp(a,190)*.8); y=.75*y+.25*sat(y,5)*.35; return rv(y,2.2,.20)
    if q=='coeur': y=serre(x); c=np.interp(np.arange(len(y))+140+60*np.sin(np.arange(len(y))/SR*2.4),np.arange(len(y)),y); return rv(y*.9+c*.45+hp(y,3000)*.35,2.8,.26,7500)
    if q=='korvane': a=etire(ton(x,.90),.95); return rv(serre(.8*a+.35*sat(bp(a,300,3000),7)*.35+lp(a,160)*.5),1.2,.15)
    if q=='iskara': y=serre(x); d=np.concatenate([np.zeros(int(.021*SR)),y])[:len(y)]; return rv(y+d*.22+hp(y,3800)*.4,1.3,.14,8000)
    if q=='othmar': a=etire(ton(x,.78),.90); b=lp(etire(ton(x,.5),.58),600); N=min(len(a),len(b)); return rv(serre(a[:N]+b[:N]*.5+lp(a[:N],150)*.7),2.6,.22,3600)
    if q=='vespre': y=serre(x); return rv(y+hp(y,3200)*.5+etire(ton(x,1.12),1.12)[:len(y)].__add__(0)*.0,1.0,.12,9000) if False else rv(y+hp(y,3200)*.5,1.0,.12,9000)
    if q=='tanhel': a=etire(ton(x,.94),.97); return rv(serre(a+lp(a,170)*.4),3.0,.24,5000)
    if q=='vhorr':
        a=etire(ton(x,.80),.86); b=etire(ton(x,.60),.645); c=x; N=min(len(a),len(b),len(c)); t=np.arange(N)/SR; y=a[:N]+.7*lp(b[:N],1600)+.30*hp(c[:N],1800)*(1+.7*np.sin(2*np.pi*37*t)); y=.7*y+.35*sat(y,6)*.3; return rv(serre(y),1.8,.26,4200)
    if q=='soldat': y=bp(x,380,3300,3); y=sat(y/np.abs(y).max(),3); return serre(y)+sons.bruit(len(y)/SR)[:len(y)]*.004*(np.abs(lp(np.abs(y),20))>.0)
    y=serre(x); return rv(y,.5,.06,7000)
def fait(i,q):
    sons.R=np.random.default_rng(5); x,r=sf.read(SRC+i+'.wav'); x=x if x.ndim==1 else x.mean(1); x=resample_poly(x,SR//300,r//300); x=hp(x,65); a=np.abs(x); k=np.nonzero(a>.018*a.max())[0]; x=x[max(0,k[0]-900):k[-1]+2600]; x[:400]*=np.linspace(0,1,400); x[-1200:]*=np.linspace(1,0,1200)
    y=traite(q,x); y=y/np.sqrt((y[np.abs(y)>.02*np.abs(y).max()]**2).mean())*.17; y=np.tanh(y*1.15)/1.05; k=np.nonzero(np.abs(y)>.004)[0]; y=y[:k[-1]+1]; f=min(3000,len(y)); y[-f:]*=np.linspace(1,0,f)**1.5
    sons.OUT=OUT; sons.ecrit(i,y,np.abs(y).max(),4,False); return i,len(y)/SR,float(np.abs(y).max())
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    w=sys.argv[1:]
    with ProcessPoolExecutor(3) as e: r=list(e.map(fait,*zip(*[(i,q) for i,q,_ in L if not w or i in w])))
    print(len(r),'voix',round(sum(x[1] for x in r)),'s, pic max',max(x[2] for x in r))
