"""Génère la Terre du jeu : 2048 m, relief érodé, biomes, routes, cité, villages, semis. Sortie : game/assets/monde/"""
import numpy as np, json, math, os, sys
from scipy.ndimage import gaussian_filter as G, zoom, map_coordinates, distance_transform_edt as EDT
from PIL import Image
O='/home/user/umna/game/assets/monde/'; os.makedirs(O,exist_ok=True); N=1025; S=2.0; rng=np.random.default_rng(77)
ax=(np.arange(N)-512)*S; X,Z=np.meshgrid(ax,ax)
def fbm(f,oc=6,seed=0,ridge=False,g=.5):
    r=np.random.default_rng(seed); o=np.zeros((N,N)); a=1;s=0
    for k in range(oc):
        n=int(f*2**k)+3; L=r.random((n+3,n+3)); c=np.linspace(1,n,N); V=map_coordinates(L,np.meshgrid(c,c,indexing='ij'),order=3,mode='reflect'); V=V*2-1
        if ridge: V=1-np.abs(V)*1.6; V=V*V*np.sign(V)
        o+=a*V;s+=a;a*=g
    return o/s
def sm(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def D(x,z): return np.hypot(X-x,Z-z)
wx=fbm(3,4,1)*160; wz=fbm(3,4,2)*160
base=14+18*fbm(4,6,3)+7*fbm(14,4,4); r=np.hypot(X*.98,Z*1.0)+fbm(3,5,5)*170; coast=sm(1000,760,r)
mn=sm(520,150,np.hypot((X-20+wx)*.62,(Z+690+wz*.6)*1.15)); h=base+mn*(150+215*np.maximum(0,fbm(6,7,6,True))+40*fbm(9,4,7))
hw=sm(360,60,np.hypot(X+640+wx*.5,Z+200)); h+=hw*(30+46*fbm(6,5,8))
ds=sm(420,120,np.hypot((X-420+wx*.4)*.8,Z-640)); h+=ds*(34+80*np.maximum(-.1,fbm(5,6,9,True)))
h=h*coast+(1-coast)*(-26)
lac=sm(110,30,np.hypot((X+270+wx*.25),(Z+190+wz*.25)*1.2)); h=h*(1-lac)-7*lac
def erode(h,it=260):
    w=np.zeros_like(h);s=np.zeros_like(h);fl=[np.zeros_like(h) for _ in range(4)];dt=.02;l=2.;A=20;h=h.copy()
    sh=[(0,1),(0,-1),(1,1),(1,-1)]
    for i in range(it):
        w+=dt*.9; H=h+w; 
        for k,(axk,d) in enumerate(sh):
            nb=np.roll(H,-d,axk); fl[k]=np.maximum(0,fl[k]+dt*A*9.8*(H-nb)/l)
        T=sum(fl)*dt; K=np.minimum(1,w*l*l/np.maximum(T,1e-9)); fl=[f*K for f in fl]
        inn=sum(np.roll(fl[k],d,axk) for k,(axk,d) in enumerate(sh)); out=sum(fl); w2=np.maximum(0,w+dt*(inn-out)/(l*l)); u=(fl[0]-fl[1]+np.roll(fl[0],1,0)-np.roll(fl[1],-1,0))/2; v=(fl[2]-fl[3]+np.roll(fl[2],1,1)-np.roll(fl[3],-1,1))/2; wm=np.maximum(.02,(w+w2)/2); sp=np.minimum(9,np.hypot(u,v)/(l*wm)); w=w2
        gy,gx=np.gradient(h,l); sl=np.hypot(gx,gy); sl=np.maximum(.03,sl/np.sqrt(1+sl*sl)); C=.42*sl*sp; e=np.where(C>s,.16*(C-s),0); de=np.where(C<s,.24*(s-C),0); h+=(de-e)*1.0; s+=e-de
        adv=.5*dt*sp; s=s*(1-.15)+.15*sum(np.roll(s,d,a) for a,d in((0,1),(0,-1),(1,1),(1,-1)))/4; w*=(1-.02)
        if i%6==0:   # éboulis
            for a,d in((0,1),(0,-1),(1,1),(1,-1)):
                df=h-np.roll(h,d,a); m=np.maximum(0,df-2.1)*.12; h-=m; h+=np.roll(m,-d,a)
    return h
h=erode(h); h=np.where(np.abs(X)+0>1010,-26,h)
# --- lieux
CITE=(470,90,250); VIL={'Valombre':(-150,150,58),'Hautepierre':(230,-330,54),'Port-Cendre':(-430,560,56),'Brumelande':(-660,190,52),'Clairval':(150,410,56)}
P=dict(arrivee=(-40,20),iskara=(40,-660),vespre=(-690,-230),othmar=(560,640),comete=(-60,690))
def flat(x,z,r,y=None,soft=.7):
    global h
    d=D(x,z); y=float(np.mean(h[d<r])) if y is None else y; y=max(y,4.5); k=sm(r*(1+soft),r*.92,d); h=h*(1-k)+(y+.25*(h-y)*0)*k; return y
Y={}; Y['cite']=flat(*CITE,y=13,soft=.35)
for k,(x,z,r) in VIL.items(): Y[k]=flat(x,z,r,soft=.9)
for k,rr in(('iskara',62),('vespre',54),('othmar',66)): Y[k]=flat(*P[k],rr,soft=.55)
# cratère de la comète et point de chute
def crater(x,z,r,dp):
    global h
    d=D(x,z)/r; h+=np.where(d<1.9,(-dp*(1-sm(.35,1.0,d))+dp*.42*np.exp(-((d-1.08)/.26)**2)),0)
flat(*P['comete'],100,soft=.6); crater(*P['comete'],66,15); crater(*P['arrivee'],15,3.6)
# --- routes : plus court chemin peu pentu
from heapq import heappush,heappop
def route(a,b):
    q=8; hh=h[::q,::q]; n=hh.shape[0]; i0=tuple(int(round((c/S+512)/q)) for c in(a[1],a[0])); i1=tuple(int(round((c/S+512)/q)) for c in(b[1],b[0])); Q=[(0,i0)]; dist={i0:0}; pr={}
    while Q:
        c,u=heappop(Q)
        if u==i1: break
        if c>dist[u]: continue
        for dy in(-1,0,1):
            for dx in(-1,0,1):
                v=(u[0]+dy,u[1]+dx)
                if (dy or dx) and 0<=v[0]<n and 0<=v[1]<n:
                    L=math.hypot(dx,dy); sl=abs(hh[v]-hh[u])/(L*q*S); cc=c+L*(1+sl*sl*160+(60 if hh[v]<2.5 else 0))
                    if cc<dist.get(v,1e9): dist[v]=cc; pr[v]=u; heappush(Q,(cc,v))
    p=[i1]
    while p[-1]!=i0: p.append(pr[p[-1]])
    p=np.array(p[::-1],float)*q; k=np.linspace(0,len(p)-1,len(p)*10); y=np.interp(k,range(len(p)),p[:,0]); x=np.interp(k,range(len(p)),p[:,1]); y=G(y,13,mode='nearest'); x=G(x,13,mode='nearest'); return np.stack([y,x],1)
C=lambda k:VIL[k][:2]; CI=(CITE[0]-240,CITE[1]); R=[route(C('Valombre'),CI),route(C('Valombre'),C('Brumelande')),route(C('Valombre'),C('Clairval')),route(C('Clairval'),C('Port-Cendre')),route(C('Hautepierre'),(CITE[0]-60,CITE[1]-235)),route(C('Clairval'),P['othmar']),route(C('Hautepierre'),P['iskara']),route(C('Brumelande'),P['vespre']),route(C('Clairval'),P['comete']),route(P['arrivee'],C('Valombre'))]
mk=np.ones((N,N)); hr=np.zeros((N,N)); wt=np.zeros((N,N))
for p in R:
    yy=np.clip(p[:,0],0,N-1);xx=np.clip(p[:,1],0,N-1); hs=G(map_coordinates(h,[yy,xx],order=1),22,mode='nearest'); a=np.round(yy).astype(int);b=np.round(xx).astype(int); mk[a,b]=0; hr[a,b]=hs
dr,idx=EDT(mk,return_indices=True); dr*=S; hn=G(hr[idx[0],idx[1]],1.5); k=sm(11,3.2,dr); h=h*(1-k)+np.maximum(hn,1.8)*k; road=sm(4.2,2.4,dr)
h=G(h,.6)
# --- biomes
gy,gx=np.gradient(h,S); slope=np.hypot(gx,gy); no=fbm(22,4,31); n2=fbm(7,4,32)
foret=np.clip(sm(430,240,np.hypot(X+600,Z+60)+n2*160)+sm(.05,.4,n2)*.75*(h>6)*(Z>-520)*(1-ds),0,1); sec=np.clip(ds*1.1+sm(260,120,D(*P['comete'])),0,1); urb=sm(CITE[2]*1.06,CITE[2]*.97,np.maximum(np.abs(X-CITE[0]),np.abs(Z-CITE[1]))*1.0+0*no)
vil=np.zeros((N,N))
for k,(x,z,r) in VIL.items(): vil=np.maximum(vil,sm(r*.95,r*.35,D(x,z)+no*14)*.8)
neige=sm(120,175,h+no*28)*sm(1.35,.75,slope)*(Z<-250)
bur=np.maximum(sm(1.35,.75,D(*P['comete'])/66+no*.2),sm(2.0,1.0,D(*P['arrivee'])/15+no*.3))
bio=np.stack([foret*(1-urb),np.clip(sec,0,1),np.clip(np.maximum(road,vil),0,1),np.clip(urb,0,1)],-1); Image.fromarray((bio*255).astype(np.uint8)).save(O+'biomes.png')
nx,nz=-gx,-gy; l=np.sqrt(nx*nx+nz*nz+1); ao=np.clip(1-(G(h,5)-h)*.055,.35,1); Image.fromarray((np.stack([nx/l*.5+.5,nz/l*.5+.5,neige,bur*1.0],-1)*255).astype(np.uint8)).save(O+'relief.png'); Image.fromarray((ao*255).astype(np.uint8)).save(O+'ao.png')
h.astype('<f4').tofile(O+'hauteur.bin'); print('h',h.min(),h.max(),Y)
H=lambda x,z:float(map_coordinates(h,[[z/S+512],[x/S+512]],order=1)[0]); I=lambda A,x,z:A[int(round(z/S+512)),int(round(x/S+512))]
# --- cité : trame de rues, tours au centre, ronds de verdure
bat=[]; occ=[]; T=[(18,18),(24,18),(20,28),(26,26),(16,22),(30,20)]; pas=56; c0=CITE
rg=np.random.default_rng(5)
for i in range(-4,5):
    for j in range(-4,5):
        bx,bz=c0[0]+i*pas,c0[1]+j*pas
        if i==0 and j==0: continue           # place centrale
        dd=max(abs(i),abs(j)); 
        if (i,j) in((-2,2),(2,-2),(3,3),(-3,-1)): occ.append(('parc',bx,bz)); continue
        for sx in(-1,1):
            for sz in(-1,1):
                if rg.random()<.06+.05*(dd==4): continue
                t=int(rg.integers(0,6)); hh=[1,.82,.62,.46,.30][dd]*rg.uniform(.65,1.25); et=max(4,int(hh*22)); bat.append([round(bx+sx*11.2,1),round(bz+sz*11.2,1),t,et,int(rg.integers(0,4)),round(float(rg.random()),2)])
print('bat',len(bat))
# --- villages
mais=[]
for k,(x,z,r) in VIL.items():
    n=0; mais.append([x,z-r*.16 if k!='Hautepierre' else z,3,0.0,k]); pts=[(x,z)]
    for ring,(rr,cn) in enumerate(((r*.46,8),(r*.80,12))):
        for q in range(cn):
            a=q*2*math.pi/cn+ring*.3+rg.uniform(-.12,.12); px,pz=x+math.cos(a)*rr*rg.uniform(.94,1.06),z+math.sin(a)*rr*rg.uniform(.94,1.06)
            if I(dr,px,pz)<7.5 or min(math.hypot(px-u,pz-v) for u,v in pts)<12: continue
            pts.append((px,pz)); mais.append([round(px,1),round(pz,1),int(rg.integers(0,3)),round(math.atan2(px-x,pz-z),2),k])
# --- semis d'arbres (disques de Poisson approchés) et rochers
def semis(n,dens,dmin,seed):
    r=np.random.default_rng(seed); g={}; out=[]
    for _ in range(n):
        x,z=r.uniform(-960,960,2)
        if r.random()>I(dens,x,z): continue
        c=(int(x//dmin),int(z//dmin))
        if any(math.hypot(x-u,z-v)<dmin for a in(-1,0,1) for b in(-1,0,1) for u,v in g.get((c[0]+a,c[1]+b),[])): continue
        g.setdefault(c,[]).append((x,z)); out.append((x,z))
    return out
libre=(h>3.2)*(slope<.85)*(dr>8)*(1-np.clip(urb*3,0,1))
for k,(x,z,r) in VIL.items(): libre=libre*(D(x,z)>r*1.02)
for k,rr in(('iskara',66),('vespre',58),('othmar',72),('comete',85),('arrivee',26)): libre=libre*(D(*P[k])>rr)
arb=[]
for x,z in semis(90000,libre*np.clip(foret*1.0+.035,0,1)*(1-np.clip(sec*1.4,0,1))*(neige<.6),5.4,3):
    hh=H(x,z); s=rg.random(); f=I(foret,x,z); t=(0 if s<.5 else 1) if (hh>62 or x<-430 and s<.8) else (2 if s<.55 else 3); arb.append([round(x,1),round(z,1),t,round(float(rg.uniform(.75,1.35)),2)])
for x,z in semis(9000,libre*np.clip(sec,0,1)*.5,14,4): arb.append([round(x,1),round(z,1),4,round(float(rg.uniform(.7,1.3)),2)])
roc=[]
for x,z in semis(26000,(h>1.0)*(dr>6)*(1-np.clip(urb*3,0,1))*np.clip(.05+sm(.35,.9,slope)*.8+sec*.35,0,1)*(np.min([D(v[0],v[1])/v[2] for v in VIL.values()],0)>1.05)*(np.min([D(*P[k]) for k in('iskara','vespre','othmar','comete')],0)>74),13,6): 
    s=float(rg.uniform(1.2,3.4)); 
    if I(slope,x,z)>.7: s*=1.7
    roc.append([round(x,1),round(z,1),int(rg.integers(0,2)),round(s,2)])
# --- points d'intérêt
def cherche(cx,cz,rad,n,dm,seed,cond=lambda x,z:True):
    r=np.random.default_rng(seed); o=[]
    for _ in range(9000):
        a=r.uniform(0,6.28); q=rad*math.sqrt(r.random()); x,z=cx+math.cos(a)*q,cz+math.sin(a)*q
        if abs(x)>930 or abs(z)>930 or I(h,x,z)<4 or I(slope,x,z)>.32 or I(urb,x,z)>.02 or I(dr,x,z)<10 or not cond(x,z): continue
        if min([math.hypot(x-v[0],z-v[1])-v[2] for v in VIL.values()])<34 or min([math.hypot(x-P[k][0],z-P[k][1]) for k in('iskara','vespre','othmar','comete')])<100: continue
        if o and min(math.hypot(x-u,z-v) for u,v in o)<dm: continue
        o.append((round(x,1),round(z,1)))
        if len(o)==n: break
    return o
sc={'iskara':cherche(120,-420,330,3,120,1),'vespre':cherche(-560,-60,300,3,120,2),'othmar':cherche(420,560,320,3,120,3)}
camp=cherche(0,0,900,8,190,4); fai=cherche(0,0,920,6,240,5); souv=cherche(0,0,940,8,220,6); cof=cherche(0,0,950,24,95,7)
print({k:len(v) for k,v in sc.items()},len(camp),len(fai),len(souv),len(cof),'arbres',len(arb),'rocs',len(roc),'maisons',len(mais))
json.dump(dict(cite=CITE,villages={k:list(v) for k,v in VIL.items()},points=P,sceaux=sc,camps=camp,failles=fai,souvenirs=souv,coffres=cof,batiments=bat,maisons=mais,arbres=arb,rochers=roc,parcs=[[a,b] for _,a,b in occ],pas=pas),open(O+'monde.json','w'),separators=(',',':'))
# --- carte dessinée
from PIL import ImageDraw,ImageFont
li=np.clip((-nx*.55-nz*.65+.75)/l,0,1.2)[...,None]; col=np.array([58,54,50])*np.ones((N,N,1)); 
def mx(c,a): 
    global col; col=col*(1-a[...,None])+np.array(c)*a[...,None]
mx((52,58,46),np.clip(foret,0,1)*.9); mx((98,72,52),np.clip(sec,0,1)*.8); mx((150,146,140),np.clip(neige,0,1)*.8); mx((70,66,66),urb); mx((140,112,74),road*.9); col=col*(.35+.85*li); sea=h<0; col[sea]=np.array([15,16,22])+np.clip(h[sea,None]+26,0,26)*np.array([.5,.55,.7]); cn=np.abs(((h/16)%1)-.5)<.03*np.clip(slope*2,.5,3); col[cn&~sea]*=.8; ed=(G((h>0).astype(float),1.2)); col[(np.abs(ed-.5)<.2)]=np.array([150,60,40]); Image.fromarray(col.clip(0,255).astype(np.uint8)).save(O+'carte.png')
