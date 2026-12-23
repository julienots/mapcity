"""Bruitages et musiques, entièrement synthétisés. python sons.py [noms…]"""
import numpy as np,sys,subprocess,os
from scipy.signal import butter,sosfilt,fftconvolve,sosfiltfilt
from concurrent.futures import ProcessPoolExecutor
SR=44100; OUT='/home/user/umna/game/assets/sons/'; R=np.random.default_rng(3)
def n(d): return int(round(d*SR))
def T(d): return np.arange(n(d))/SR
def bruit(d): return R.standard_normal(n(d))
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,min(b,SR*.49)],'band',fs=SR,output='sos'),x)
def lp(x,f,o=2): return sosfilt(butter(o,min(f,SR*.49),'low',fs=SR,output='sos'),x)
def hp(x,f,o=2): return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x)
def ex(d,tau,att=.002): t=T(d); return np.minimum(1,t/att)*np.exp(-t/tau)
def balaye(d,f0,f1,k=1.0): t=T(d)/d; f=f0*(f1/f0)**(t**k); return np.sin(2*np.pi*np.cumsum(f)/SR)
def sat(x,g=1.5): return np.tanh(x*g)/np.tanh(g)
def filtre_var(x,f0,f1,k=1.0,q=1.2,typ='band',N=24): # filtre balayé par blocs fondus
    L=len(x); o=np.zeros(L); h=L//N+1; w=np.hanning(2*h)
    for i in range(N+1):
        c=i*h; u=min(1,i/N)**k; f=f0*(f1/f0)**u; a=max(0,c-h); b=min(L,c+h); pre=max(0,a-2000)
        y=(bp(x[pre:b],f/q,f*q) if typ=='band' else lp(x[pre:b],f))[a-pre:]; o[a:b]+=y*w[a-(c-h):a-(c-h)+b-a]
    return o
def modes(d,fs,taus,amps,det=0): 
    t=T(d); o=np.zeros(len(t))
    for f,ta,a in zip(fs,taus,amps): o+=a*np.sin(2*np.pi*f*t+R.uniform(0,6))*np.exp(-t/ta)
    return o*np.minimum(1,t/.0008)
def verre(d,f=2200,k=9,tau=.25): fs=f*np.array([1,1.37,1.83,2.21,2.67,3.14,3.9,4.4,5.3])[:k]; return modes(d,fs*R.uniform(.96,1.04,k),tau*R.uniform(.4,1,k),1/np.arange(1,k+1)**.6)
def eclats(d,nb,f0,f1,t0=0,t1=None,tau=.12):
    o=np.zeros(n(d)); t1=t1 or d*.8
    for _ in range(nb):
        c=n(R.uniform(t0,t1)**1.0); g=verre(min(.6,d),R.uniform(f0,f1),6,tau*R.uniform(.4,1.4))*R.uniform(.2,1); e=min(len(g),len(o)-c); o[c:c+e]+=g[:e]
    return o
def gravats(d,nb,tau,f0=200,f1=2600):
    o=np.zeros(n(d))
    for _ in range(nb):
        c=n(min(d*.95,R.exponential(tau))); l=R.uniform(.02,.12); f=R.uniform(f0,f1); g=bp(bruit(l),f*.6,f*1.5)*ex(l,l*.25)*R.uniform(.2,1); e=min(len(g),len(o)-c); o[c:c+e]+=g[:e]
    return o
def pad(x,d): return np.pad(x,(0,max(0,n(d)-len(x))))[:n(d)] if len(x)<n(d) else x[:n(d)]
def mix(d,*l): # (son,gain[,début])
    o=np.zeros(n(d))
    for s in l: x=s[0]; g=s[1]; c=n(s[2]) if len(s)>2 else 0; e=min(len(x),len(o)-c); o[c:c+e]+=g*x[:e]/(np.abs(x).max()+1e-9)
    return o
_ir={}
def ir(d,b=6000,st=True):
    k=(d,b)
    if k not in _ir:
        r=np.random.default_rng(int(d*100)); t=T(d); x=[]
        for c in range(2):
            z=r.standard_normal(len(t)); hi=z-lp(z,1800); y=lp(z,1800)*np.exp(-t*6.9/d)+hi*np.exp(-t*6.9/(d*.45)); y=lp(hp(y,90),b); y[:n(.012)]*=np.linspace(0,1,n(.012)); x.append(y/np.sqrt((y**2).sum()))
        _ir[k]=np.array(x)
    return _ir[k]
def reverb(x,d=2.0,m=.3,b=6000,stereo=False):
    I=ir(d,b)
    if x.ndim==1 and not stereo: y=fftconvolve(x,I[0]); return pad(x,len(y)/SR)*(1-m*.4)+y*m*1.0
    if x.ndim==1: x=np.array([x,x])
    y=np.array([fftconvolve(x[c],I[c]) for c in(0,1)]); o=y*m; o[:,:x.shape[1]]+=x*(1-m*.4); return o
def fin(x,ms=30): k=n(ms/1000); x=x.copy(); x[...,-k:]*=np.linspace(1,0,k)**2; return x
def coupe(x,s=.0008): # retire la traîne muette
    a=np.abs(x) if x.ndim==1 else np.abs(x).max(0); i=np.nonzero(a>s*a.max())[0]; return x[...,:i[-1]+1]
def mastering(x,k=1.0): # petit haut-parleur : graves traduits en harmoniques, présence relevée
    if x.ndim==2: return np.array([mastering(c,k) for c in x])
    L=lp(x,130); r=np.abs(L).max()+1e-9; return x-.42*L+bp(sat(L/r,5),150,900)*r*.42*k+hp(x,1400)*1.5*k+hp(x,3800)*1.6*k
def ecrit(nom,x,pic=.84,q=4,tail=True):
    x=np.asarray(x)
    if OUT.endswith('sons/') and nom not in('nature','grillons','pluie','clic','essence'): x=mastering(x,.8)
    x=x; x=x/(np.abs(x).max()+1e-9)*pic; 
    if tail: x=fin(coupe(x))
    ch=1 if x.ndim==1 else 2; y=(x if ch==1 else x.T.reshape(-1)); y=(np.clip(y,-1,1)*32767).astype('<i2').tobytes()
    subprocess.run(['ffmpeg','-y','-v','error','-f','s16le','-ar',str(SR),'-ac',str(ch),'-i','-','-c:a','libvorbis','-q:a',str(q),OUT+nom+'.ogg'],input=y,check=True)
def ecrit_brut(nom,x,q):
    y=(np.clip(x*.9,-1,1).T.reshape(-1)*32767).astype('<i2').tobytes(); subprocess.run(['ffmpeg','-y','-v','error','-f','s16le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a',str(q),OUT+nom+'.ogg'],input=y,check=True)
def boucle(x,f=1.0): k=n(f); w=np.linspace(0,1,k); y=x[...,k:].copy(); y[...,-k:]=y[...,-k:]*np.cos(w*np.pi/2)+x[...,:k]*np.sin(w*np.pi/2); return y
def grave(d,f0,f1,tau): return balaye(d,f0,f1,.5)*ex(d,tau)
def souffle(d,f0,f1,k=1,q=1.6,mont=.3): x=filtre_var(bruit(d),f0,f1,k,q); t=T(d)/d; return x*np.minimum(1,t/mont)**1.5*np.minimum(1,(1-t)/(1-mont))**1.6
def voc(d,f0,forme,vib=.0,rauque=.0): # source glottique + formants
    t=T(d); f=f0(t/d) if callable(f0) else f0*np.ones(len(t)); f=f*(1+vib*np.sin(2*np.pi*5.3*t)+rauque*lp(bruit(d),40)*3); p=np.cumsum(f)/SR%1; s=(1-p)**2*np.minimum(1,p*18)-.25+.12*bruit(d)*(.3+rauque*4); o=0
    for a,b,g in forme: o=o+g*bp(s,a*.86,a*1.16+b,1)
    return o
S={}
def s(f): S[f.__name__[2:]]=f; return f
@s
def s_pas(): return mix(.32,(lp(bruit(.2),260)*ex(.2,.035),1),(bp(bruit(.2),900,3200)*ex(.2,.022),.30,.006),(grave(.3,110,52,.05),.9),(gravats(.3,10,.05,1500,5000),.14,.02))
@s
def s_impact_sol(): return reverb(mix(1.2,(grave(1.0,120,32,.22),1),(lp(bruit(.6),700)*ex(.6,.09),.8),(gravats(1.1,60,.22),.5,.02)),1.4,.22)
@s
def s_saut(): return mix(.4,(souffle(.35,300,1600,1,1.8,.25),.7),(grave(.25,150,60,.05),.7))
@s
def s_envol(): return reverb(mix(1.3,(souffle(1.2,180,2600,.6,1.7,.12),1),(grave(.9,140,36,.25),1),(balaye(1.0,60,240,1.4)*ex(1.0,.35,.1),.25)),1.6,.25)
@s
def s_esquive(): return mix(.34,(souffle(.3,700,3600,.7,1.7,.2),1),(souffle(.3,250,700,1,1.8,.3),.5))
@s
def s_ralenti(): return reverb(mix(1.6,(balaye(1.4,420,48,.6)*ex(1.4,.6,.02),.9),(filtre_var(bruit(1.4),5000,160,.7,1.6)*ex(1.4,.5,.01),.7),(modes(1.4,[220,331,442],[.6,.5,.4],[1,.5,.4]),.25)),2.2,.35)
@s
def s_lame(): return mix(.42,(souffle(.32,1100,4200,.8,1.5,.35),1),(verre(.35,3100,5,.10),.22,.09),(souffle(.3,300,900,1,1.7,.4),.5))
@s
def s_swing(): return mix(.42,(souffle(.36,420,1500,.9,1.8,.4),1),(bruit(.3)*0+lp(bruit(.3),200)*ex(.3,.1,.08),.3))
@s
def s_coup(): return mix(.55,(grave(.4,170,48,.075),1),(lp(bruit(.2),1600)*ex(.2,.020),.75),(sat(bp(bruit(.2),1800,5200),3)*ex(.2,.012),.42),(eclats(.5,7,1800,4200,.01,.16,.05),.26),(gravats(.5,22,.09,500,3000),.35))
@s
def s_touche(): return mix(.5,(grave(.4,130,45,.10),1),(lp(bruit(.2),900)*ex(.2,.03),.8),(eclats(.45,5,1500,3000,.01,.1,.06),.3))
@s
def s_refus(): return mix(.32,(modes(.3,[146,155,293],[.09,.09,.05],[1,.8,.3]),1),(lp(bruit(.1),500)*ex(.1,.02),.3))
@s
def s_clic(): return mix(.16,(modes(.14,[820,1310,2140],[.03,.022,.012],[1,.6,.4]),1),(bp(bruit(.05),2000,6000)*ex(.05,.004),.5))
@s
def s_titre(): return reverb(mix(3.4,(grave(2.6,92,28,.8),1),(lp(bruit(1.4),420)*ex(1.4,.3),.6),(modes(3.2,[73.4,110,146.8,220,311],[1.6,1.3,1.1,.7,.5],[1,.7,.5,.3,.2]),.7),(eclats(2,26,1200,4400,.0,.7,.16),.22)),3.2,.45,stereo=True)
@s
def s_eclat(): return mix(.75,(souffle(.35,900,5200,.6,1.5,.15),.7),(eclats(.7,16,1900,5600,0,.22,.10),.9),(grave(.3,190,70,.05),.5))
@s
def s_onde(): return reverb(mix(2.0,(grave(1.6,150,26,.42),1),(filtre_var(bruit(1.5),3200,130,.45,1.8)*ex(1.5,.32),.95),(gravats(1.8,90,.4,200,1900),.42,.05),(balaye(.9,900,60,.4)*ex(.9,.12),.35)),2.0,.30)
@s
def s_explosion(): return reverb(mix(2.8,(grave(2.0,110,24,.50),1),(sat(lp(bruit(2.4),900),3)*ex(2.4,.30),.95),(bp(bruit(.4),1200,6000)*ex(.4,.03),.55),(lp(bruit(2.6),160)*ex(2.6,.8,.05),.8),(gravats(2.7,130,.7,250,2600),.38,.08)),2.4,.30)
@s
def s_effondrement(): 
    d=5.6; g=np.zeros(n(d)); t=T(d); env=np.minimum(1,t/.5)*np.exp(-np.maximum(0,t-2.2)/1.0); g=lp(bruit(d),130)*env; e2=np.convolve(R.random(n(d)//900+1)**5,[1,.6,.3],'same').repeat(900)[:n(d)]
    return reverb(mix(d,(g,1),(bp(bruit(d),180,1100)*env*lp(e2,25),.75),(gravats(d,420,1.7,150,2400),.55,.1),(sum(np.roll(pad(grave(1.0,95,30,.22)*R.uniform(.5,1),d),n(x)) for x in(.15,.7,1.15,1.7,2.3)),.8),(verre(1,2600,8,.3),.10,.3)),2.4,.28)
@s
def s_essence(): return reverb(mix(.6,(modes(.5,[1174,1760,2637],[.16,.12,.08],[1,.6,.35]),1),(balaye(.18,700,1500)*ex(.18,.06),.3)),1.0,.25)
@s
def s_coffre(): return reverb(mix(1.6,(eclats(.9,22,1600,4600,0,.25,.14),.7),*[(modes(1.2,[f,f*2.01,f*3.02],[.5,.3,.16],[1,.4,.2]),.7,i*.085) for i,f in enumerate([587,698,880,1174])]),2.0,.35)
@s
def s_souvenir(): return reverb(mix(3.0,*[(modes(2.4,[f,f*2.003,f*2.99,f*4.2],[1.2,.7,.4,.2],[1,.4,.2,.1]),.6,i*.22) for i,f in enumerate([293.7,440,587.3,698.5,880])],(souffle(2.6,400,1600,1,1.7,.5),.22)),3.4,.5)
@s
def s_niveau(): return reverb(mix(2.6,(grave(1.6,140,36,.4),.8),(souffle(1.0,300,4200,1.3,1.7,.85),.5),*[(modes(1.9,[f,f*1.5,f*2.005,f*3],[1.0,.7,.6,.3],[1,.5,.5,.25]),.6,.45+i*.06) for i,f in enumerate([146.8,220,293.7,440])]),2.6,.4)
@s
def s_victoire(): return reverb(mix(3.6,(grave(1.4,120,34,.35),.9),*[(voix_corde(f,2.6,.05),.5,i*.02) for i,f in enumerate([73.4,146.8,220,293.7,349.2,440])],(eclats(1.4,18,1800,5000,0,.5,.18),.2)),3.0,.42)
@s
def s_mort(): return reverb(mix(3.0,(grave(2.2,150,24,.6),1),(eclats(1.8,46,900,3800,0,.6,.2),.55),(filtre_var(bruit(2.4),2600,90,.5,1.7)*ex(2.4,.6),.6),(voc(1.6,lambda u:88-34*u,[(420,80,1),(900,120,.5),(2300,200,.2)],0,.03)*ex(1.6,.5,.03),.6)),3.0,.42)
@s
def s_mort_garde(): return reverb(mix(1.3,(modes(1.1,[210,347,520,811,1290],[.3,.25,.2,.12,.08],[1,.8,.6,.5,.4]),.7),(gravats(1.2,55,.3,600,3600),.6,.04),(grave(.6,140,44,.12),.8),(filtre_var(bruit(.9),2800,300,.6,1.7)*ex(.9,.25),.4)),1.3,.25)
@s
def s_mort_civil(): return reverb(mix(.9,(voc(.6,lambda u:230-90*u,[(650,90,1),(1150,120,.7),(2600,200,.3)],.0,.02)*ex(.6,.18,.02),1),(lp(bruit(.3),400)*ex(.3,.05),.5,.35)),1.0,.2)
@s
def s_mort_juge(): return reverb(mix(4.4,(grave(3,130,22,.9),1),(eclats(3.4,90,700,4200,.0,1.6,.3),.6),(modes(4,[110,164.8,220,329.6,554],[1.8,1.5,1.2,.9,.6],[1,.8,.6,.5,.3]),.6),(filtre_var(bruit(3.4),4200,120,.5,1.7)*ex(3.4,.8),.6)),3.6,.45)
@s
def s_cendres(): t=T(2.8); return reverb(mix(3.0,(bp(bruit(2.8),1400,7500)*np.minimum(1,t/.5)*np.exp(-np.maximum(0,t-.8)/.6)*(.5+.5*lp(np.abs(bruit(2.8)),14)*2.2),1),(gravats(2.8,160,.9,1600,6000),.4),(lp(bruit(2.8),220)*np.exp(-t/.8),.4)),2.0,.3)
@s
def s_charge(): t=T(1.4); return reverb(mix(1.5,(balaye(1.4,70,340,1.6)*(t/1.4)**1.5,.6),(balaye(1.4,105,512,1.6)*(t/1.4)**2*np.sign(np.sin(2*np.pi*31*t))*.5,.3),(filtre_var(bruit(1.4),300,5200,1.3,1.5)*(t/1.4)**2,.8)),1.0,.25)
@s
def s_pilier(): return reverb(mix(1.9,(grave(1.2,160,30,.30),1),(modes(1.6,[196,294,441,662,990],[.7,.5,.4,.25,.15],[1,.7,.6,.4,.3]),.55),(filtre_var(bruit(1.2),700,6000,.4,1.6)*ex(1.2,.22),.8),(gravats(1.6,60,.35,300,2400),.35,.04)),1.8,.3)
@s
def s_pierre_monte(): t=T(2.6); e=np.minimum(1,t/.4)*np.minimum(1,(2.6-t)/.5); return reverb(mix(2.8,(lp(bruit(2.6),190)*e*(.6+.4*np.sin(2*np.pi*11*t)),1),(bp(bruit(2.6),300,1500)*e*np.abs(lp(bruit(2.6),18))*3,.6),(gravats(2.6,120,1.2,300,2400),.4),(grave(.6,90,34,.15),1,2.05)),1.8,.25)
@s
def s_sceau_brise(): return reverb(mix(4.0,(grave(2.4,120,24,.6),1),(eclats(3,110,500,4200,0,1.2,.28),.75),(modes(3.6,[98,147,233,311,466,739],[1.6,1.3,1,.8,.6,.4],[1,.9,.7,.6,.4,.3]),.7),(sat(lp(bruit(2),1200),3)*ex(2,.25),.8),(gravats(3.4,150,.8,200,2600),.45)),3.4,.42)
@s
def s_singularite(): t=T(3.0); w=(t/3.0); return reverb(mix(3.6,(balaye(3.0,190,30,.8)*np.minimum(1,t/.2)*(1-.3*w),1),(filtre_var(bruit(3.0),180,3200,2.2,1.6)*w**2,.8),(np.sin(2*np.pi*np.cumsum(46+9*np.sin(2*np.pi*(1+5*w)*t))/SR)*.8,.9),(grave(.8,170,24,.22),1.2,2.85),(sat(lp(bruit(.7),1400),3)*ex(.7,.12),.8,2.86)),2.4,.32)
@s
def s_meteore(): t=T(2.2); w=t/2.2; return reverb(mix(2.4,(filtre_var(bruit(2.2),2600,320,1.0,1.8)*w**1.6,1),(lp(bruit(2.2),170)*w**1.2,1),(balaye(2.2,620,150,1.2)*w**2*.5,.3)),2.0,.3)
@s
def s_temps(): 
    k=[(modes(.5,[1900,2870,4100],[.06,.04,.03],[1,.7,.4]),.35*(1-i*.10),.0+.17*i*(1+i*.12)) for i in range(7)]; return reverb(mix(3.0,(balaye(1.8,520,34,.5)*ex(1.8,.7,.01),1),(filtre_var(bruit(2.0),6000,120,.6,1.5)*ex(2.0,.6),.6),(modes(2.6,[146.8,220.5,311,466],[1.4,1.1,.9,.6],[1,.7,.6,.4]),.45),*k),3.0,.42)
@s
def s_vrilles(): t=T(1.1); return reverb(mix(1.4,(filtre_var(bruit(1.1),260,1900,.8,1.4)*np.abs(np.sin(2*np.pi*(9+14*t)*t))*ex(1.1,.4,.03),1),(voc(1.0,lambda u:62+46*u,[(300,60,1),(760,90,.8),(1900,200,.3)],0,.06)*ex(1.0,.4,.03),.8),*[(souffle(.22,600,3600,.7,1.5,.3),.5,.08+.13*i) for i in range(4)],(grave(.5,150,42,.09),.8,.05)),1.2,.25)
@s
def s_fusion(): t=T(4.2); w=t/4.2; return reverb(mix(5.0,(lp(bruit(4.2),240)*(.3+w)*(.5+.5*np.sin(2*np.pi*(2+7*w)*t)),1),(filtre_var(bruit(4.2),200,2600,1.4,1.4)*w*np.abs(np.sin(2*np.pi*(5+12*w)*t)),.8),(voc(4.2,lambda u:48+60*u,[(260,60,1),(620,90,.9),(1500,200,.4)],0,.06)*w,.9),(grave(1.2,190,22,.35),1.3,3.7),(sat(lp(bruit(1),1600),3)*ex(1,.2),.9,3.7)),3.0,.4)
@s
def s_rugissement(): 
    d=2.4; e=np.minimum(1,T(d)/.12)*np.exp(-np.maximum(0,T(d)-1.0)/.42); a=sum(voc(d,(lambda k:(lambda u:k*(62+34*np.sin(np.pi*min(1,1)*u)-14*u)))(k),[(380,90,1),(820,140,.9),(1500,260,.55),(2800,500,.3)],0,.07) for k in(1,.51,1.498)); return reverb(mix(2.8,(sat(a*e/np.abs(a).max(),4),1),(lp(bruit(d),150)*e,.8),(bp(bruit(d),900,4200)*e,.22)),2.8,.4)
@s
def s_grogne(): d=.9; return reverb(mix(1.0,(sat(voc(d,lambda u:74-18*u,[(340,70,1),(720,110,.8),(1900,260,.3)],0,.08)*ex(d,.32,.05),3),1),(lp(bruit(d),160)*ex(d,.3,.05),.4)),1.2,.25)
@s
def s_envoute(): t=T(1.8); return reverb(mix(2.2,(filtre_var(bruit(1.8),500,3400,.7,1.35)*np.sin(np.pi*t/1.8)**2*(.6+.4*np.sin(2*np.pi*7*t)),.8),*[(modes(1.7,[f,f*2.01],[.9,.5],[1,.3])*np.minimum(1,T(1.7)/.25),.45,i*.11) for i,f in enumerate([220,277.2,329.6,466.2])],(voc(1.7,lambda u:110+8*np.sin(6*u),[(500,80,1),(900,90,.6),(2500,200,.35)],.01,.01)*np.sin(np.pi*T(1.7)/1.7),.6)),2.6,.48)
@s
def s_murmure():
    d=1.1; o=0; e=np.convolve(R.random(9)**1.4,[1],'same').repeat(n(d)//9+1)[:n(d)]; e=lp(e,14)
    for a,g in((700,1),(1300,.8),(2600,.7),(4200,.35)): o=o+g*bp(bruit(d),a*.8,a*1.25)
    return reverb(o*e*np.sin(np.pi*T(d)/d)**.5,1.8,.4)
@s
def s_yeux(): return reverb(mix(2.6,(filtre_var(bruit(1.0),300,7000,1.6,1.5)*(T(1.0))**2,.6),(grave(1.4,130,30,.4),1,.95),(modes(1.6,[880,1318,1976,2960],[.8,.6,.4,.2],[1,.7,.4,.3]),.5,.95),(bp(bruit(.4),2500,9000)*ex(.4,.05),.6,.95)),2.6,.4)
@s
def s_coeur_battement(): b=lambda a:mix(.5,(grave(.45,78,34,.09),1),(lp(bruit(.3),220)*ex(.3,.04),.5)); return reverb(mix(1.1,(b(1),1),(b(1),.7,.27)),1.4,.22)
@s
def s_tir(): return reverb(mix(.5,(sat(bruit(.25),3)*ex(.25,.016,.0004),1),(lp(bruit(.3),700)*ex(.3,.04),.8),(grave(.2,210,60,.03),.8)),.9,.25)
@s
def s_lance(): return reverb(mix(.8,(souffle(.5,1400,3800,.6,1.5,.12),.8),(modes(.6,[523,784,1175],[.15,.12,.08],[1,.7,.4]),.6),(grave(.3,160,60,.05),.5)),1.0,.25)
@s
def s_roquette(): t=T(1.2); return reverb(mix(1.3,(filtre_var(bruit(1.2),2400,500,.7,1.9)*np.minimum(1,t/.03)*np.exp(-t/.5),1),(lp(bruit(1.2),240)*np.exp(-t/.35),.8)),1.2,.22)
def l_rayon():
    d=4.0; t=T(d); f=np.round(np.array([55,110,165.0,220.5,331])*3)/3; o=sum(np.sin(2*np.pi*a*t+2.2*np.sin(2*np.pi*(a/2 if a>60 else a)*t))*g for a,g in zip(f,[1,.7,.5,.35,.2])); return boucle(mix(d,(sat(o/3,2),.8),(bp(bruit(d),1500,6500)*(.75+.25*np.sin(2*np.pi*24*t)),.30),(lp(bruit(d),200),.4)),1.0)
def l_vent():
    d=9.0; m=lambda k:.5+.5*np.sin(2*np.pi*k*T(d)/8.0+R.uniform(0,6)); return boucle(np.array([mix(d,(bp(bruit(d),160,620)*(.4+.6*m(1)),1),(bp(bruit(d),700,1500,1)*(.2+.8*m(2))*m(1),.4),(lp(bruit(d),120)*(.5+.5*m(1)),.7)) for _ in(0,1)]),1.0)
def l_pluie(): 
    d=7.0; return boucle(np.array([mix(d,(bp(bruit(d),1800,9000),.8),(bp(bruit(d),350,1300),.5),(gravats(d,900,3.0,1800,6500)+np.roll(gravats(d,900,3.0,1800,6500),n(3.2)),.5)) for _ in(0,1)]),1.0)
def l_nature():
    d=17.0; o=[]
    chants=[(R.uniform(.5,15),R.uniform(2300,4300),R.integers(2,6),R.uniform(.05,.11),R.uniform(-.8,.8),R.uniform(.25,1)) for _ in range(17)]
    b=[np.zeros(n(d)) for _ in(0,1)]
    for t0,f,k,l,p,g in chants:
        for i in range(k):
            u=T(l)/l; c=np.sin(2*np.pi*np.cumsum(f*(1+.22*np.sin(np.pi*u*(1+i%2))-.12*u))/SR)*np.sin(np.pi*u)**1.4*g; a=n(t0+i*l*1.5)
            for q in(0,1): z=c*(1-abs(p-(1 if q else -1))*.4); e=min(len(z),n(d)-a); b[q][a:a+e]+=z[:e]
    r=reverb(np.array(b),1.6,.45)[:,:n(d)]; v=np.array([bp(bruit(d),240,1300,1)*(.6+.4*np.sin(2*np.pi*T(d)/8+c)) for c in(0,1.7)]); return boucle(r/np.abs(r).max()*.55+v/np.abs(v).max()*.45,1.0)
def l_grillons():
    d=9.0; t=T(d); o=np.zeros((2,n(d)))
    for i in range(9): f=R.uniform(3900,5200); r=R.integers(9,15); p=R.uniform(0,1); g=np.clip(np.sin(2*np.pi*(r+p*0)*t+p*6),0,1)**2*(np.sin(2*np.pi*(R.integers(4,9)/8)*t+p*6)>-.2); g=lp(g*1.0,60); s_=np.sin(2*np.pi*f*t)*g*R.uniform(.2,1); q=R.uniform(0,1); o[0]+=s_*q; o[1]+=s_*(1-q)
    v=np.array([lp(bruit(d),420) for _ in(0,1)]); return boucle(o/np.abs(o).max()*.7+v/np.abs(v).max()*.25,1.0)
BOUCLES=dict(rayon=l_rayon,vent=l_vent,pluie=l_pluie,nature=l_nature,grillons=l_grillons)
# ------------------------------------------------------------------ musique
def f(m): return 440*2**((m-69)/12)
_tb={}
def table(fr,kind):
    k=(round(np.log2(fr)*4),kind)
    if k in _tb: return _tb[k]
    N=2048; H=int(min(180,15000/fr)); h=np.arange(1,H+1); fh=h*fr; a=1.0/h
    if kind=='choeur': a=a**.7*sum(g*np.exp(-((fh-c)/w)**2) for c,w,g in((560,170,1),(900,190,.75),(2550,420,.22),(3400,600,.10)))+.05/h*(fh<700)
    elif kind=='choeurf': a=a**.6*sum(g*np.exp(-((fh-c)/w)**2) for c,w,g in((650,190,1),(1080,200,.7),(2900,600,.45),(4200,900,.2)))+.10*(h==1)
    elif kind=='cordes': a=a**.88*(1+1.4*np.exp(-((fh-1100)/700)**2)+.6*np.exp(-((fh-2700)/900)**2))/(1+(fh/5200)**3)
    elif kind=='sombre': a=a/(1+(fh/520)**2.2)
    elif kind=='cuivre': a=a*np.exp(-((fh-650)/900)**2)*1.4+a**.9*.34/(1+(fh/5200)**4)
    elif kind=='feutre': a=a**1.5/(1+(fh/900)**2)
    ph=R.uniform(0,6.28,H) if kind!='cuivre' else np.zeros(H); x=np.zeros(N); th=2*np.pi*np.arange(N)/N
    for i in range(H): x+=a[i]*np.sin(h[i]*th+ph[i])
    x/=np.sqrt((x**2).mean())*3; _tb[k]=np.append(x,x[0]); return _tb[k]
def osc(tb,fr,L,vib=0,dr=0): 
    t=np.arange(L)/SR; w=fr*(1+dr); w=w*np.ones(L) if vib==0 else w*(1+vib*np.sin(2*np.pi*R.uniform(4.6,5.8)*t+R.uniform(0,6))*np.minimum(1,t/.6)); p=(np.cumsum(w)/SR+R.random())%1*2048; i=p.astype(np.int32); q=p-i; return tb[i]*(1-q)+tb[i+1]*q
def nappe(m,d,kind='choeur',vx=4,att=.8,rel=1.2,vib=.004,det=.004):
    L=n(d+rel); o=np.zeros((2,L)); fr=f(m); tb=table(fr,kind)
    for v in range(vx): p=(v+.5)/vx; x=osc(tb,fr,L,vib,R.normal(0,det)); o[0]+=x*np.sqrt(1-p); o[1]+=x*np.sqrt(p)
    t=np.arange(L)/SR; e=np.clip(t/att,0,1)**1.3*np.clip((d+rel-t)/rel,0,1)**1.6; return o*e/np.sqrt(vx)
def pique(m,d=.22,kind='cordes',g=1.0,vx=3): 
    L=n(d*2.2); fr=f(m); a=table(fr,kind); b=table(fr,'sombre'); t=np.arange(L)/SR; o=np.zeros((2,L)); e1=np.exp(-t/(d*.35)); e=np.minimum(1,t/.006)*np.exp(-t/(d*.6))
    for v in range(vx): dr=R.normal(0,.003); p=(v+.5)/vx; x=osc(a,fr,L,0,dr)*e1+osc(b,fr,L,0,dr)*.8; o[0]+=x*np.sqrt(1-p); o[1]+=x*np.sqrt(p)
    z=bp(bruit(.03),1500,6000)*ex(.03,.006); o[:,:len(z)]+=z*.12; return o*e*g/np.sqrt(vx)
def cuivre(m,d,g=1.0,montee=.12):
    L=n(d+.5); fr=f(m); a=table(fr,'cuivre'); b=table(fr,'sombre'); t=np.arange(L)/SR; br=np.clip(t/montee,0,1)*np.exp(-np.maximum(0,t-montee)/(d*.9)); o=np.zeros((2,L))
    for v in range(4): dr=R.normal(0,.0035); p=(v+.5)/4; x=osc(a,fr,L,.002,dr)*br**1.3*1.3+osc(b,fr,L,.002,dr)*.7; o[0]+=x*np.sqrt(1-p); o[1]+=x*np.sqrt(p)
    e=np.clip(t/.03,0,1)*np.clip((d+.5-t)/.5,0,1)**1.5; return np.tanh(o*e*g*.8)
def cloche(m,d=3.0,g=1.0): fr=f(m); x=modes(d,fr*np.array([1,2.0,3.01,4.2,5.43]),d*np.array([.42,.26,.16,.09,.06]),[1,.5,.28,.16,.10]); p=R.uniform(.3,.7); return np.array([x*(1-p),x*p])*g
def feutre(m,d=2.6,g=1.0): 
    fr=f(m); L=n(d); t=np.arange(L)/SR; x=osc(table(fr,'feutre'),fr,L,0,.0006)+osc(table(fr,'feutre'),fr,L,0,-.0007); x=x*np.minimum(1,t/.004)*np.exp(-t/(d*.30)); z=lp(bruit(.06),900)*ex(.06,.012); x[:len(z)]+=z*.20; p=np.clip(.5+(m-60)*.012,.2,.8); return np.array([x*(1-p),x*p])*g
def taiko(g=1.0,f0=92,tau=.28): x=mix(1.2,(balaye(1.1,f0,f0*.48,.35)*ex(1.1,tau),1),(lp(bruit(.3),520)*ex(.3,.035),.55),(bp(bruit(.1),1200,3800)*ex(.1,.008),.22)); p=R.uniform(.4,.6); return np.array([x*(1-p),x*p])*2*g
def peau(g=1.0,f0=190): x=mix(.4,(balaye(.35,f0,f0*.6,.4)*ex(.35,.06),1),(bp(bruit(.2),700,3200)*ex(.2,.02),.5)); p=R.uniform(.2,.8); return np.array([x*(1-p),x*p])*2*g
def metal(g=1.0,b=310): x=modes(2.2,b*np.array([1,1.47,2.09,2.56,3.39,4.1,5.2]),[.9,.7,.5,.4,.3,.2,.14],[1,.9,.8,.6,.5,.4,.3])+pad(bp(bruit(.2),2000,7000)*ex(.2,.02),2.2)*.6; p=R.uniform(.2,.8); return np.array([x*(1-p),x*p])*.35*g
def sub(m,d,g=1.0): L=n(d+.2); t=np.arange(L)/SR; x=np.tanh(1.6*np.sin(2*np.pi*f(m)*t))*np.clip(t/.05,0,1)*np.clip((d+.2-t)/.2,0,1); return np.array([x,x])*g*.5
def montee(d,g=1.0): x=filtre_var(bruit(d),260,7000,1.6,1.6)*(T(d)/d)**2.4; y=filtre_var(bruit(d),260,7000,1.6,1.6)*(T(d)/d)**2.4; return np.array([x,y])/np.abs(x).max()*g
def voix_corde(fr,d,att): m=69+12*np.log2(fr/440); x=nappe(m,d*.6,'cuivre',3,att,d*.4); return x.mean(0)
class Piste:
    def __init__(s,bpm,mes,temps=4): s.b=60/bpm; s.L=mes*temps*s.b; s.sec=np.zeros((2,n(s.L)+n(9))); s.rev=np.zeros_like(s.sec)
    def __call__(s,x,t,g=1.0,r=.3): a=n(t*s.b); e=min(x.shape[1],s.sec.shape[1]-a); s.sec[:,a:a+e]+=x[:,:e]*g*(1-r*.5); s.rev[:,a:a+e]+=x[:,:e]*g*r
    def fin(s,d=3.4,m=1.0,b=7500):
        y=np.array([fftconvolve(s.rev[c],ir(d,b)[c])[:s.sec.shape[1]] for c in(0,1)])*m*1.6; x=s.sec+y; N=n(s.L); o=x[:,:N].copy(); q=x[:,N:]; o[:,:q.shape[1]]+=q; o=np.array([hp(c,28) for c in o]); o/=np.sqrt((o**2).mean())*7.2; return np.tanh(o*1.05)
M={}
def mu(fn): M[fn.__name__[2:]]=fn; return fn
def drone(p,nts,mes,g=.5,kind='sombre',tps=4): 
    for i,ac in enumerate(nts):
        for m in ac: p(nappe(m,mes*tps*p.b,kind,3,1.6,2.6,.002),i*mes*tps,g,.35)
@mu
def m_titre():
    p=Piste(58,16); ac=[(38,50,57,62,65),(34,46,58,62,65),(36,48,55,60,64),(33,45,57,61,64)]
    for i,a in enumerate(ac):
        t=i*16; p(sub(a[0]-12,15*p.b),t,.8,.1); [p(nappe(m,15*p.b,'choeur',5,2.4,3),t,.34,.6) for m in a[1:]]; p(nappe(a[2]+12,15*p.b,'choeurf',4,3.5,3),t,.13,.8); [p(taiko(1,70,.5),t+x,g,.5) for x,g in((0,.9),(6,.35),(7,.5),(14.5,.4))]; p(metal(1,140),t,.25,.9)
    for t,m,d in((2,74,2),(4,77,3),(8,76,2),(10,74,2),(12,69,4),(18,70,2),(20,74,3),(24,77,2),(26,76,4),(34,72,2),(36,76,3),(40,79,2),(42,77,2),(44,76,4),(50,73,2),(52,76,3),(56,81,6)): p(nappe(m,d*p.b,'choeurf',4,.3,1.6),t,.24,.8); p(cloche(m-12,4),t,.16,.8)
    return p.fin(4.2)
@mu
def m_pensee():
    p=Piste(54,12); ac=[(38,57,62,64),(38,58,62,65),(36,55,60,64),(33,57,60,64),(34,53,62,65),(33,52,61,64)]
    for i,a in enumerate(ac): t=i*8; [p(nappe(m,8*p.b,'choeur',4,2.2,3.4,.003,.006),t,.26,.75) for m in a]; p(sub(a[0]-12,7.6*p.b),t,.6,.1)
    for k in range(12): p(np.array([s_coeur_battement()[:n(1.1)]]*2),k*4,.55,.35)
    r=[74,69,76,77,69,81,74,72]; 
    for k in range(48): 
        if k%8 in(0,2,3,5,7): p(feutre(r[(k*5+k//8)%8]-(12 if k%3==0 else 0),3.4),k+.02*(k%3),.30*(.6+.4*((k*7)%5)/4),.8)
    for k in(6,19,33,43): p(montee(3.2,.25),k-3,1,.6)
    return p.fin(5.0,1.2)
def rythme(p,mes,pat,ins,g=1.0,r=.3,deb=0,tps=4):
    for m in range(mes):
        for x,v in pat: p(ins(v),deb+m*tps+x,g,r)
@mu
def m_prison():
    p=Piste(66,16); drone(p,[(26,38,45),(26,38,44),(24,36,43),(25,37,44)],4,.55); 
    for i,a in enumerate([(50,57,62),(50,56,62),(48,55,60),(49,56,61)]): [p(nappe(m,15*p.b,'choeur',4,3,3),i*16,.22,.7) for m in a]
    for m in range(16): p(taiko(1,64,.45),m*4,.75,.5); p(taiko(.5,80,.2),m*4+2.5,.5,.5); 
    for m in range(0,16,2): p(metal(1,[98,131,117,87][m//2%4]),m*4+3,.35,.9)
    for t,mm in((1,62),(3,65),(6,64),(17,62),(19,68),(22,65),(33,60),(35,63),(38,62),(49,61),(51,64),(54,56)): p(cloche(mm+12,4.5),t,.26,.85)
    return p.fin(4.6)
OST=[0,0,12,0,7,0,12,3, 0,0,12,0,8,7,3,2]
def combat(bpm,rac,mes,vio=1.0,ost=OST,choeur=True,tribal=True):
    p=Piste(bpm,mes)
    for m in range(mes):
        a=rac[m*len(rac)//mes]; mi=a[1]
        for k in range(8): x=ost[(m%2)*8+k]; x=x if x not in(3,8) else (x if mi else x+1); p(pique(a[0]+12+x,.20,'cordes',1.0 if k%4 else 1.3),m*4+k*.5,.42,.22); p(pique(a[0]+x,.22,'cordes',1.0),m*4+k*.5,.38,.18)
        p(sub(a[0]-12,3.7*p.b),m*4,.65,.05); p(cuivre(a[0],3.2*p.b,1.2,.25),m*4,.34*vio,.35); p(cuivre(a[0]+7,3.2*p.b,1.1,.25),m*4,.22*vio,.35)
        for x,g in((0,1),(1.5,.55),(2,.8),(3,.5),(3.5,.7)): p(taiko(g),m*4+x,.72,.3)
        if tribal: [p(peau(.5+.5*((k*3)%4==0),170+20*(k%3)),m*4+k*.25,.17,.25) for k in range(16)]
        if m%4==3: [p(taiko(.6+.1*k,110-6*k,.14),m*4+3+k*.25,.7,.3) for k in range(4)]
        if m%4==0: p(metal(1,190),m*4,.40,.6)
        if choeur and m>=mes//4: t3=3 if mi else 4; [p(nappe(a[0]+24+x,3.6*p.b,'choeur',4,.18,.8),m*4,.22,.55) for x in(0,t3,7)]
    return p
@mu
def m_combat():
    p=combat(132,[(38,1),(34,0),(41,0),(36,0),(38,1),(34,0),(31,1),(33,0)],16); 
    for t,m,d in((32,69,3),(35,70,1),(36,69,2),(38,65,2),(40,67,3),(43,65,1),(44,64,4),(48,74,3),(51,72,1),(52,70,2),(54,69,2),(56,67,3),(59,69,1),(60,73,4)): p(cuivre(m,d*p.b*.95,1.1,.08),t,.36,.45); p(nappe(m+12,d*p.b*.9,'choeurf',3,.08,.5),t,.16,.6)
    return p.fin(2.4,.8,7000)
@mu
def m_boss():
    p=combat(146,[(37,1),(37,1),(38,0),(37,1),(33,0),(34,0),(36,1),(32,0)],16,1.25,[0,1,0,7,0,1,0,8,0,12,1,0,10,8,7,1])
    for m in range(16): 
        if m%2==0: [p(cuivre(q,1.3*p.b,1.5,.04),m*4+x,.42,.45) for q in(49 if m%8<4 else 46,56) for x in(0,1.5)]
    for t,m,d in((32,73,2),(34,74,2),(36,73,4),(40,68,2),(42,69,2),(44,73,4),(48,76,2),(50,77,2),(52,76,2),(54,73,2),(56,75,3),(59,73,1),(60,72,4)): [p(nappe(m+q,d*p.b*.9,'choeur' if q<0 else 'choeurf',4,.10,.6),t,.24,.6) for q in(-12,0)]
    return p.fin(2.6,.85,7000)
@mu
def m_coeur():
    p=Piste(60,16); ac=[(38,57,62,65),(34,58,62,65),(41,57,60,65),(36,55,60,64)]*2
    for i,a in enumerate(ac): t=i*8; [p(nappe(m,7.6*p.b,'cordes' if i>3 else 'sombre',5,1.4,2.2),t,.22+.02*i,.6) for m in a]; [p(nappe(m+12,7.6*p.b,'choeurf',4,1.8,2.2),t,.05+.03*i,.8) for m in a[1:]]; p(sub(a[0]-12,7.5*p.b),t,.5,.1); [p(np.array([s_coeur_battement()]*2),t+k*2,.7,.3) for k in range(4)]
    for t,m,d in((8,69,3),(11,70,1),(12,74,4),(16,72,3),(19,69,1),(20,65,4),(24,67,3),(27,64,1),(28,67,4),(32,74,3),(35,76,1),(36,77,4),(40,77,3),(43,74,1),(44,70,4),(48,72,3),(51,77,1),(52,81,4),(56,79,3),(59,76,1),(60,72,4)): p(nappe(m,d*p.b*.95,'cordes',5,.22,.9,.006),t,.34,.6)
    return p.fin(4.0)
@mu
def m_evasion():
    p=combat(160,[(38,1),(41,0),(36,0),(43,1),(34,0),(41,0),(33,0),(33,0)],16,1.1,[0,7,12,7,15,12,7,12,0,7,12,14,15,14,12,7])
    for t,m,d in((0,74,4),(4,77,4),(8,76,3),(11,74,1),(12,72,4),(16,70,4),(20,74,4),(24,73,4),(28,76,4),(32,81,4),(36,77,4),(40,79,3),(43,77,1),(44,76,4),(48,74,4),(52,77,4),(56,81,4),(60,85,4)): p(cuivre(m-12,d*p.b*.95,1.2,.1),t,.36,.45); p(nappe(m,d*p.b*.95,'choeurf',4,.12,.7),t,.26,.6)
    return p.fin(2.6,.8,7000)
@mu
def m_terre():
    p=Piste(72,16); ac=[(38,57,62,65),(36,55,60,64),(34,53,58,62),(41,53,60,65),(43,55,58,62),(38,57,62,65),(34,53,58,62),(33,57,61,64)]
    for i,a in enumerate(ac):
        t=i*8; [p(nappe(m,7.8*p.b,'sombre',4,1.6,2.4),t,.30,.5) for m in a]; [p(nappe(m+12,7.8*p.b,'choeurf',3,2.2,2.6),t,.07,.8) for m in a[1:]]
        ar=[a[1],a[2],a[3],a[2]+12,a[3],a[2],a[1]+12,a[3]]; [p(feutre(ar[k%8],2.6,.8+.2*(k%4==0)),t+k,.30,.55) for k in range(8)]; p(taiko(.6,70,.4),t,.4,.5); p(taiko(.4,70,.3),t+5.5,.3,.5)
    for t,m,d in((16,74,3),(19,72,1),(20,70,4),(24,69,3),(27,72,1),(28,77,4),(32,74,2),(34,70,2),(36,67,4),(40,69,3),(43,65,1),(44,62,4),(48,65,3),(51,67,1),(52,70,4),(56,69,3),(59,67,1),(60,64,4)): p(nappe(m,d*p.b*.95,'cordes',4,.3,1.0,.006),t,.22,.6)
    return p.fin(3.6)
@mu
def m_terre_nuit():
    p=Piste(60,14); ac=[(38,57,60,64),(34,57,62,65),(43,55,58,62),(33,55,61,64),(38,57,60,64),(41,56,60,63),(33,55,58,61)]
    for i,a in enumerate(ac): t=i*8; [p(nappe(m,7.8*p.b,'choeur' if i%2 else 'sombre',4,2.4,3),t,.24,.65) for m in a]; p(sub(a[0]-12,7*p.b),t,.4,.1); [p(cloche(q,4),t+x,.17,.8) for q,x in((a[3]+12,1),(a[1]+12,3.5),(a[2]+12,5))]; p(feutre(a[1],3.4),t,.32,.6); p(feutre(a[2],3.4),t+2,.25,.6)
    return p.fin(4.6,1.1)
@mu
def m_symbiote():
    p=Piste(76,16); drone(p,[(25,37,38),(25,37,43),(24,36,42),(25,37,38)],4,.6)
    for m in range(16):
        for k in range(8): p(pique(37+[0,1,0,6,0,1,8,7][k],.24,'sombre'),m*4+k*.5,.34+.012*m,.3)
        p(taiko(1,58,.5),m*4,.8,.4); p(taiko(.6,58,.3),m*4+.75,.5,.4)
        if m>=8: [p(peau(.7,140),m*4+k*.5,.3,.3) for k in range(8)]; [p(nappe(q,3.8*p.b,'choeur',4,.4,1),m*4,.18+.015*(m-8),.6) for q in(49,55,56 if m%2 else 61)]
        if m%4==2: p(metal(1,77),m*4,.5,.9)
    return p.fin(3.4)
@mu
def m_tribunal():
    p=combat(120,[(38,1),(37,0),(41,1),(40,0),(34,0),(33,0),(31,1),(33,0)],16,1.1,[0,12,7,12,15,12,7,12,0,12,8,12,14,12,8,12])
    for i,a in enumerate([(62,65,69),(61,65,68),(60,65,68),(59,64,68),(58,62,65),(57,61,64),(55,58,62),(57,61,64)]): [p(nappe(m+q,7.6*p.b,'choeur' if q==0 else 'choeurf',4,.3,1.2),i*8,.24,.6) for m in a for q in(0,12)]
    for k in range(8): p(metal(1.2,110),k*8,.5,.8)
    return p.fin(3.2,.9,6500)
@mu
def m_fin():
    p=Piste(56,16); ac=[(38,57,62,65),(43,58,62,67),(34,58,62,65),(33,57,61,64),(38,57,62,66),(43,59,62,67),(40,59,64,67),(38,57,62,66)]
    for i,a in enumerate(ac): t=i*8; [p(nappe(m,7.8*p.b,'cordes',5,1.2,2.4),t,.22,.6) for m in a]; [p(nappe(m+12,7.8*p.b,'choeurf',4,1.6,2.4),t,.12,.8) for m in a[1:]]; p(sub(a[0]-12,7.6*p.b),t,.5,.1); p(taiko(1,64,.6),t,.6,.6); [p(feutre(a[1+k%3]+12*(k//3%2),3),t+k,.24,.6) for k in range(8)]
    for t,m,d in((0,69,3),(3,74,5),(8,70,3),(11,74,5),(16,77,3),(19,74,5),(24,76,3),(27,73,5),(32,78,3),(35,74,5),(40,79,3),(43,78,5),(48,76,3),(51,79,5),(56,74,7)): p(cuivre(m-12,d*p.b*.95,.9,.3),t,.26,.6); p(nappe(m,d*p.b*.95,'cordes',4,.3,1.2,.006),t,.26,.6)
    return p.fin(4.4)
@mu
def m_film(): # 57 s, calé sur le montage
    p=Piste(60,16); 
    for t,d,ac in((0,8,(26,38,50)),(7.5,10,(26,38,45,50)),(17,7,(25,37,44,49)),(24,5.5,(26,38,45,53)),(29,8,(34,46,53,58)),(36,9,(26,38,45,50)),(44.5,10,(24,36,43,51))): [p(nappe(m,d,'sombre' if m<44 else 'choeur',5,1.4,2.4),t,.44,.5) for m in ac]
    p(montee(3.6,.5),.9,1,.5); p(taiko(1.4,70,.7),4.5,1,.6); p(metal(1,98),4.5,.6,.9); [p(np.array([s_coeur_battement()]*2),t,.8,.3) for t in(0.6,1.9,3.1)]
    for t in(7.6,9.6,11.6,13.6,15.6): p(taiko(1.1,66,.5),t,.8,.5); p(cuivre(38,1.7,1.4,.15),t,.36,.5)
    for t,m in((16.9,150),(18.8,120),(20.9,170)): p(metal(1.6,m),t,.8,.8); p(taiko(1.4,64,.6),t,1,.6)
    [p(nappe(m,4.8,'choeur',5,.8,1.6),24,.3,.7) for m in(57,62,65)]; p(montee(2.2,.8),28.4,1,.5)
    p(taiko(1.7,64,.8),30.7,1.1,.6); p(cuivre(34,3.4,1.6,.08),30.7,.5,.5); [p(nappe(m,5.4,'choeurf',5,.15,2),30.7,.28,.7) for m in(65,70,74,77)]; [p(np.array([s_coeur_battement()]*2),t,1.0,.4) for t in(31.6,32.7,33.9,35.4)]
    [p(nappe(m,7,'cordes',5,2.2,2.4,.006),36.2,.22,.6) for m in(57,62,69)]; [p(cloche(m,5),t,.3,.8) for t,m in((38,69),(40,65),(42,62))]; [p(nappe(m,7,'choeur',4,3,2),45,.16,.7) for m in(55,60,63)]; p(np.array([s_coeur_battement()]*2),51.4,1.2,.4); p(np.array([s_coeur_battement()]*2),52.4,1.5,.4); p(montee(1.6,.5),51.2,1,.4); p(taiko(2,60,1.0),53.1,1.4,.7); p(metal(1.6,73),53.1,.9,.9); [p(nappe(m,4,'choeur',5,.05,3),53.1,.34,.7) for m in(38,50,57,62)]
    return p.fin(4.0)
def fait(k):
    try: return _fait(k)
    except Exception as x: import traceback; return 'ERREUR %s %s'%(k,traceback.format_exc()[-300:])
def _fait(k):
    global R; R=np.random.default_rng(abs(sum(map(ord,k)))+7)
    if k in S: ecrit(k,S[k]())
    elif k in BOUCLES: ecrit(k,BOUCLES[k](),.75,3,False)
    elif k[4:] in M and k.startswith('mus_'): x=M[k[4:]](); x=mastering(x,.8); x/=np.sqrt((x**2).mean())*6.6; ecrit_brut(k,np.tanh(x),4)
    else: return '?? '+k
    return k
if __name__=='__main__':
    T_=sys.argv[1:] or list(S)+list(BOUCLES)+['mus_'+k for k in M]
    with ProcessPoolExecutor(3) as e:
        for k in e.map(fait,T_): print(k,end=' ',flush=True)
