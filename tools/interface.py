"""Icônes, boutons, logo, icône d'appli. Tout est dessiné ici, motif commun : l'éclat d'obsidienne et la fêlure."""
import numpy as np, math, random, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
from scipy.ndimage import gaussian_filter as G, distance_transform_edt as EDT
O='/home/user/umna/game/assets/ui/'; PO='/home/user/umna/game/assets/polices/'; os.makedirs(O,exist_ok=True); S=512
def toile(): im=Image.new('L',(S,S),0); return im,ImageDraw.Draw(im)
def P(d,pts,v=255): d.polygon([(x*S,y*S) for x,y in pts],fill=v)
def L(d,pts,w,v=255):
    q=[(x*S,y*S) for x,y in pts]; d.line(q,fill=v,width=int(w*S),joint='curve')
    for x,y in q: r=w*S/2; d.ellipse((x-r,y-r,x+r,y+r),fill=v)
def C(d,x,y,r,v=255): d.ellipse(((x-r)*S,(y-r)*S,(x+r)*S,(y+r)*S),fill=v)
def eff(d,a,b,w,v=255): # trait effilé
    (x0,y0),(x1,y1)=a,b; dx,dy=x1-x0,y1-y0; l=math.hypot(dx,dy); n=(-dy/l*w/2,dx/l*w/2); m=(x0+dx*.35,y0+dy*.35); P(d,[a,(m[0]+n[0],m[1]+n[1]),b,(m[0]-n[0],m[1]-n[1])],v)
def arc(d,x,y,r,a0,a1,w,v=255): L(d,[(x+math.cos(math.radians(a))*r,y+math.sin(math.radians(a))*r) for a in np.linspace(a0,a1,40)],w,v)
def eclat(d,x,y,l,w,a,v=255):
    c,s=math.cos(a),math.sin(a); f=lambda u,t:(x+c*u-s*t,y+s*u+c*t); P(d,[f(-l*.38,0),f(-l*.08,-w/2),f(l*.62,0),f(0,w/2)],v); 
    L(d,[f(-l*.30,0),f(l*.5,0)],.008,0)
I={}
def ic(n):
    def k(f): im,d=toile(); r=f(d); im=r if r is not None else im; I[n]=im; return f
    return k
@ic('regard')
def _(d):
    P(d,[(.06,.40),(.26,.25),(.50,.20),(.74,.25),(.94,.40),(.74,.53),(.50,.57),(.26,.53)]); P(d,[(.16,.40),(.32,.30),(.5,.27),(.68,.30),(.84,.40),(.68,.475),(.5,.50),(.32,.475)],0); C(d,.5,.385,.095); C(d,.5,.385,.035,0)
    for x in(-.17,0,.17): eff(d,(.5+x*.9,.60),(.5+x*1.5,.94-abs(x)*.5),.055)
@ic('singularite')
def _(d):
    C(d,.5,.5,.20)
    for k,(r,w) in enumerate(((.33,.035),(.43,.022))): arc(d,.5,.5,r,20+k*70,160+k*70,w); arc(d,.5,.5,r,200+k*70,330+k*70,w)
    for a in range(4): t=math.radians(45+a*90); eff(d,(.5+math.cos(t)*.47,.5+math.sin(t)*.47),(.5+math.cos(t+.35)*.24,.5+math.sin(t+.35)*.24),.05)
@ic('eclats')
def _(d):
    for x,y,l,w,a in((.42,.62,.62,.13,-.9),(.62,.55,.50,.10,-1.25),(.30,.42,.42,.09,-.55),(.74,.70,.30,.07,-1.0)): eclat(d,x,y,l,w,a)
@ic('onde')
def _(d):
    P(d,[(.5,.12),(.58,.40),(.5,.66),(.42,.40)]); 
    for r,w in((.20,.05),(.32,.04),(.44,.028)):
        pts=[(.5+math.cos(t)*r,.72+math.sin(t)*r*.42) for t in np.linspace(-.35,math.pi+.35,40)]; L(d,pts,w)
@ic('meteore')
def _(d):
    P(d,[(.18,.62),(.30,.50),(.46,.52),(.54,.66),(.46,.82),(.30,.88),(.17,.78)]); L(d,[(.26,.60),(.36,.70),(.33,.84)],.014,0); L(d,[(.36,.70),(.50,.68)],.012,0)
    for a,b,w in(((.40,.48),(.90,.08),.075),((.55,.60),(.92,.32),.055),((.28,.46),(.62,.10),.05)): eff(d,a,b,w)
@ic('temps')
def _(d):
    P(d,[(.24,.10),(.76,.10),(.72,.19),(.28,.19)]); P(d,[(.24,.90),(.76,.90),(.72,.81),(.28,.81)]); P(d,[(.31,.23),(.69,.23),(.53,.48),(.47,.48)]); P(d,[(.47,.52),(.53,.52),(.69,.77),(.31,.77)]); P(d,[(.38,.27),(.62,.27),(.51,.42),(.49,.42)],0); L(d,[(.12,.32),(.20,.44),(.13,.56),(.21,.70)],.022); L(d,[(.88,.32),(.80,.44),(.87,.56),(.79,.70)],.022)
@ic('vrilles')
def _(d):
    for a,k,l in((-2.75,.9,.021),(-2.05,-1,.023),(-1.45,1,.025),(-.85,-1,.022),(-.2,1,.020),(2.5,1,.013),(.75,-1,.013)):
        x,y=.5+.06*math.cos(a),.62+.06*math.sin(a); t=a
        for i in range(30): f=i/29; r=.066*(1-f)**.9+.006; C(d,x,y,r); x+=math.cos(t)*l; y+=math.sin(t)*l; t+=k*.115*math.sin(f*6.0)
    C(d,.5,.62,.13); P(d,[(.40,.62),(.5,.575),(.60,.62),(.5,.665)],0); P(d,[(.485,.585),(.515,.585),(.51,.655),(.49,.655)])
@ic('legion')
def _(d):
    for x,y,s in((.24,.40,.8),(.76,.40,.8),(.5,.30,1.1)): 
        P(d,[(x-.15*s,y+.52*s),(x-.17*s,y+.22*s),(x-.07*s,y+.11*s),(x+.07*s,y+.11*s),(x+.17*s,y+.22*s),(x+.15*s,y+.52*s)]); C(d,x,y,.095*s); L(d,[(x-.045*s,y),(x-.02*s,y)],.02,0); L(d,[(x+.02*s,y),(x+.045*s,y)],.02,0)
@ic('attaque')
def _(d):
    P(d,[(.86,.08),(.90,.20),(.44,.70),(.32,.66),(.34,.56)]); L(d,[(.82,.18),(.40,.62)],.014,0); P(d,[(.22,.56),(.46,.80),(.40,.86),(.16,.62)]); L(d,[(.28,.74),(.13,.89)],.075)
@ic('saut')
def _(d): P(d,[(.5,.10),(.82,.46),(.66,.44),(.5,.28),(.34,.44),(.18,.46)]); P(d,[(.5,.38),(.76,.68),(.62,.66),(.5,.54),(.38,.66),(.24,.68)]); eff(d,(.5,.64),(.5,.94),.09)
@ic('vol')
def _(d):
    for s in(-1,1): P(d,[(.5+s*.03,.44),(.5+s*.28,.16),(.5+s*.46,.14),(.5+s*.40,.30),(.5+s*.43,.31),(.5+s*.33,.43),(.5+s*.36,.45),(.5+s*.22,.56),(.5+s*.05,.60)])
    P(d,[(.5,.30),(.56,.56),(.5,.92),(.44,.56)])
@ic('esquive')
def _(d):
    P(d,[(.50,.16),(.90,.50),(.50,.84),(.60,.50)]); P(d,[(.28,.26),(.54,.50),(.28,.74),(.36,.50)]); P(d,[(.10,.36),(.27,.50),(.10,.64),(.15,.50)])
@ic('descente')
def _(d): P(d,[(.5,.90),(.82,.54),(.66,.56),(.5,.72),(.34,.56),(.18,.54)]); eff(d,(.5,.58),(.5,.08),.11)
@ic('verrou')
def _(d):
    for a in range(4): arc(d,.5,.5,.36,a*90+18,a*90+72,.045); t=math.radians(a*90); eff(d,(.5+math.cos(t)*.47,.5+math.sin(t)*.47),(.5+math.cos(t)*.18,.5+math.sin(t)*.18),.06)
    C(d,.5,.5,.06)
@ic('fusion')
def _(d):
    P(d,[(.5,.90),(.16,.54),(.12,.34),(.24,.18),(.40,.18),(.5,.32),(.60,.18),(.76,.18),(.88,.34),(.84,.54)]); L(d,[(.5,.32),(.44,.46),(.55,.56),(.46,.70),(.5,.88)],.030,0); L(d,[(.44,.46),(.28,.42)],.018,0); L(d,[(.55,.56),(.72,.50)],.018,0)
@ic('parler')
def _(d):
    P(d,[(.5,.10),(.80,.22),(.90,.44),(.78,.64),(.54,.70),(.34,.90),(.36,.68),(.18,.58),(.10,.38),(.24,.20)]); C(d,.32,.41,.045,0); C(d,.5,.41,.045,0); C(d,.68,.41,.045,0)
@ic('pause')
def _(d): P(d,[(.28,.18),(.42,.14),(.42,.86),(.28,.82)]); P(d,[(.58,.14),(.72,.18),(.72,.82),(.58,.86)])
@ic('carte')
def _(d):
    P(d,[(.08,.22),(.34,.12),(.34,.78),(.08,.88)]); P(d,[(.38,.12),(.62,.22),(.62,.88),(.38,.78)]); P(d,[(.66,.22),(.92,.12),(.92,.78),(.66,.88)]); C(d,.5,.48,.06,0)
@ic('pouvoirs')
def _(d):
    for k in range(6): t=math.radians(k*60-90); eff(d,(.5+math.cos(t)*.08,.5+math.sin(t)*.08),(.5+math.cos(t)*.46,.5+math.sin(t)*.46),.17)
    C(d,.5,.5,.10); C(d,.5,.5,.045,0)
@ic('juge')
def _(d):
    for k in range(11): t=math.radians(-200+k*22); eff(d,(.5+math.cos(t)*.26,.52+math.sin(t)*.26),(.5+math.cos(t)*(.48 if k%2 else .40),.52+math.sin(t)*(.48 if k%2 else .40)),.05)
    P(d,[(.34,.40),(.5,.32),(.66,.40),(.64,.66),(.5,.84),(.36,.66)]); L(d,[(.40,.52),(.47,.54)],.03,0); L(d,[(.60,.52),(.53,.54)],.03,0)
@ic('sceau')
def _(d): arc(d,.5,.5,.38,0,360,.04); P(d,[(.5,.18),(.78,.66),(.22,.66)]); P(d,[(.5,.32),(.68,.61),(.32,.61)],0); C(d,.5,.52,.055)
@ic('camp')
def _(d): P(d,[(.24,.10),(.32,.10),(.32,.92),(.24,.92)]); P(d,[(.32,.14),(.84,.20),(.70,.36),(.84,.54),(.32,.52)]); L(d,[(.46,.34),(.62,.34)],.03,0)
@ic('faille')
def _(d): P(d,[(.52,.04),(.62,.34),(.56,.44),(.68,.60),(.50,.96),(.40,.66),(.47,.54),(.34,.36)]); L(d,[(.52,.14),(.50,.40),(.56,.56),(.50,.84)],.025,0)
@ic('souvenir')
def _(d): P(d,[(.5,.08),(.74,.40),(.5,.92),(.26,.40)]); L(d,[(.5,.10),(.5,.90)],.014,0); L(d,[(.28,.40),(.5,.50),(.72,.40)],.014,0)
@ic('coffre')
def _(d): P(d,[(.12,.44),(.20,.24),(.80,.24),(.88,.44),(.88,.80),(.12,.80)]); L(d,[(.12,.48),(.88,.48)],.025,0); C(d,.5,.52,.08); C(d,.5,.52,.03,0)
@ic('village')
def _(d): P(d,[(.08,.56),(.30,.32),(.52,.56),(.52,.86),(.08,.86)]); P(d,[(.50,.42),(.66,.14),(.82,.42),(.92,.42),(.92,.86),(.56,.86),(.56,.52)]); P(d,[(.24,.66),(.36,.66),(.36,.86),(.24,.86)],0)
@ic('comete')
def _(d): C(d,.30,.70,.18); [eff(d,(.36+x,.62+y),(.92-y,.10+x),w) for x,y,w in((0,0,.14),(-.10,-.06,.07),(.08,.10,.07))]
@ic('cite')
def _(d): [P(d,[(x,y+.05),(x+w*.6,y),(x+w,y+.07),(x+w,.9),(x,.9)]) for x,y,w in((.08,.46,.18),(.29,.22,.20),(.52,.10,.17),(.72,.38,.20))]
@ic('reglages')
def _(d): [(L(d,[(.14,y),(.86,y)],.05),C(d,x,y,.10),C(d,x,y,.045,0)) for x,y in((.36,.26),(.66,.5),(.44,.74))]
@ic('coeur')
def _(d): P(d,[(.5,.93),(.16,.54),(.14,.36),(.26,.20),(.41,.22),(.5,.34),(.59,.22),(.74,.20),(.86,.36),(.84,.54)]); P(d,[(.36,.24),(.32,.06),(.42,.05),(.46,.28)]); P(d,[(.55,.28),(.62,.04),(.70,.07),(.65,.24)]); L(d,[(.5,.34),(.44,.50),(.56,.62),(.49,.90)],.03,0); L(d,[(.44,.50),(.24,.44)],.022,0); L(d,[(.56,.62),(.76,.52)],.022,0)
@ic('couronne')
def _(d): P(d,[(.14,.84),(.10,.34),(.28,.56),(.36,.20),(.44,.52),(.5,.06),(.56,.52),(.64,.20),(.72,.56),(.90,.34),(.86,.84)]); L(d,[(.16,.72),(.84,.72)],.03,0); P(d,[(.5,.74),(.54,.79),(.5,.84),(.46,.79)],0)
@ic('fidele')
def _(d): P(d,[(.24,.92),(.20,.60),(.36,.46),(.64,.46),(.80,.60),(.76,.92)]); C(d,.5,.28,.17); L(d,[(.41,.28),(.46,.28)],.035,0); L(d,[(.54,.28),(.59,.28)],.035,0); L(d,[(.5,.52),(.46,.66),(.54,.76),(.49,.90)],.022,0)
for n,im in I.items():
    im=im.resize((128,128),Image.LANCZOS); o=Image.new('RGBA',(128,128),(255,255,255,0)); o.putalpha(im); o.save(O+f'ic_{n}.png')
pl=Image.new('RGB',(128*8,128*((len(I)+7)//8)),(20,16,18)); [pl.paste(Image.open(O+f'ic_{n}.png'),(i%8*128,i//8*128),Image.open(O+f'ic_{n}.png')) for i,n in enumerate(I)]; pl.save('/opt/src/work/ic.png')
# --- galets d'obsidienne : boutons
def voro(N,n,seed,W=1,H=1):
    r=np.random.default_rng(seed); p=r.random((n,2))*[W,H]; y,x=np.mgrid[0:int(N*H),0:int(N*W)]/N; dm=np.full(x.shape,9.);d2=np.full(x.shape,9.);i=np.zeros(x.shape,int)
    for k,(a,b) in enumerate(p): q=np.hypot(x-a,y-b); c=q<dm; d2=np.where(c,dm,np.minimum(d2,q)); i=np.where(c,k,i); dm=np.where(c,q,dm)
    return i,d2-dm
def galet(nom,W,H,seed,poly,lum=1.0):
    k=3; w,h=W*k,H*k; m=Image.new('L',(w,h),0); ImageDraw.Draw(m).polygon([(x*w,y*h) for x,y in poly],fill=255); m=np.array(m.filter(ImageFilter.GaussianBlur(k*1.2)),float)/255; m=np.clip((m-.5)*3+.5,0,1)
    N=h; i,e=voro(N,int((4 if W>300 else 11)*W/H)+3,seed,W/H,1); i=i[:h,:w]; e=e[:h,:w]; 
    if i.shape!=(h,w): i=np.array(Image.fromarray(i.astype(np.int32)).resize((w,h),0)); e=np.array(Image.fromarray(e.astype(np.float32)).resize((w,h)))
    r=np.random.default_rng(seed+1); T=r.random((900,3)); dist=EDT(m>.5)/k; yy=np.linspace(0,1,h)[:,None]
    f=.05+.09*T[i,0]*lum+.05*(1-yy); bv=np.exp(-dist/3.0); f=f+bv*.22*(1-yy)+.05*np.exp(-((e-.012)/.012)**2)*(T[i,1]>.4)
    rgb=np.stack([f*1.05,f*.95,f*1.02],-1); bord=np.exp(-((dist-2.2)/1.1)**2); cr=np.exp(-(e/.006)**2)*(dist<16*(H/128))*np.clip(1-dist/(16*H/128),0,1); gl=np.clip(bord*.75+cr*.9,0,1)[...,None]
    rgb=rgb*(1-gl)+np.array([1,.17,.09])*gl; a=np.clip(m*(.74+.26*np.clip(bord+bv,0,1)),0,1); im=Image.fromarray((np.clip(np.dstack([rgb,a]),0,1)*255).astype(np.uint8)).resize((W,H),Image.LANCZOS); im.save(O+nom+'.png')
def roc(n,seed,ir=.06): r=random.Random(seed); return [(.5+.47*(1-r.random()*ir*2)*math.cos(t),.5+.47*(1-r.random()*ir*2)*math.sin(t)) for t in [2*math.pi*(i+r.uniform(-.2,.2))/n for i in range(n)]]
galet('galet_a',192,192,3,roc(11,4)); galet('galet_b',160,160,9,roc(9,8)); galet('galet_c',128,128,14,roc(8,2))
def plaque(seed,c=.05,cy=.22): r=random.Random(seed); return [(c*r.uniform(.6,1.2),.04),(.42,.02+.03*r.random()),(1-c*r.uniform(.4,1),.05),(.992,cy+.2*r.random()),(1-c*r.uniform(.5,1.4),.96),(.55,.985),(c*.8,.95),(.008,.62)]
galet('plaque',420,88,21,plaque(5)); galet('plaque_large',760,96,25,plaque(9,.03)); galet('panneau',900,560,31,[(.02,.03),(.3,.008),(.72,.02),(.985,.012),(.995,.4),(.98,.975),(.6,.992),(.25,.98),(.012,.99),(.004,.5)],.55); galet('carte_p',300,150,41,plaque(12,.05,.3),.8)
# --- logo : lettres d'obsidienne fêlées
def fissure(d,x,y,a,l,w,rg,n=0):
    for i in range(int(l/14)):
        nx,ny=x+math.cos(a)*14,y+math.sin(a)*14; d.line((x,y,nx,ny),fill=255,width=max(1,int(w))); x,y=nx,ny; a+=rg.uniform(-.55,.55); w*=.965
        if n<3 and rg.random()<.16: fissure(d,x,y,a+rg.choice((-1,1))*rg.uniform(.5,1.2),l*.45,w*.7,rg,n+1)
def logo(nom,W,H,taille,txt='UMNA',col=True,seed=8):
    F=ImageFont.truetype(PO+'titre.ttf',taille); m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m); b=d.textbbox((0,0),txt,font=F); d.text(((W-b[2]-b[0])/2,(H-b[3]-b[1])/2),txt,font=F,fill=255,stroke_width=int(taille*.022),stroke_fill=255)
    rg=random.Random(seed); fi=Image.new('L',(W,H),0); df=ImageDraw.Draw(fi)
    for k in range(9): fissure(df,rg.uniform(.05,.95)*W,rg.choice((.12,.88))*H,rg.uniform(-3.1,3.1),H*.9,taille*.022,rg)
    ma=np.array(m)/255.; fa=np.array(fi.filter(ImageFilter.GaussianBlur(1)))/255.*ma; i,e=voro(H,46,seed,W/H,1); i=i[:H,:W]; e=e[:H,:W]; T=np.random.default_rng(3).random((900,2)); dist=EDT(ma>.5); yy=np.linspace(0,1,H)[:,None]
    f=.10+.20*T[i,0]*(1.2-yy)+.55*np.exp(-dist/(taille*.012))*(1-yy*.6)+.12*np.exp(-((e-.01)/.008)**2); rgb=np.stack([f,f*.94,f*.97],-1); g=G(fa,taille*.012)*3.2; g2=G(fa,taille*.05)*4
    rgb=rgb+np.stack([g*1.0+g2*.8,g*.13+g2*.07,g*.06+g2*.03],-1); rgb=np.where(fa[...,None]>.35,np.array([1,.86,.78]),rgb); halo=G(ma,taille*.05)*.55+g2*.4; al=np.clip(ma+halo*(1-ma)*.8,0,1); base=np.array([.85,.07,.03]); rgb=rgb*ma[...,None]+base*(1-ma[...,None])
    im=Image.fromarray((np.clip(np.dstack([rgb,al]),0,1)*255).astype(np.uint8)); im.save(O+nom+'.png'); return im
logo('logo',1300,460,320)
# --- icône : le visage de pierre, deux yeux blancs
def icone(N=1024):
    y,x=np.mgrid[0:N,0:N]/N; i,e=voro(N,60,12); T=np.random.default_rng(4).random((900,2)); r=np.hypot(x-.5,y-.5); f=.03+.085*T[i,0]*(1.25-y)
    face=np.array(Image.new('L',(N,N),0)); fm=Image.new('L',(N,N),0); d=ImageDraw.Draw(fm); d.polygon([(a*N,b*N) for a,b in((.5,.10),(.66,.15),(.77,.30),(.78,.50),(.70,.70),(.60,.86),(.5,.92),(.40,.86),(.30,.70),(.22,.50),(.23,.30),(.34,.15))],fill=255); fm=np.array(fm)/255.; di=EDT(fm>.5)/N; f=f*(.35+.65*fm)+fm*(.10*T[i,1]*(1.1-y)+.16*np.exp(-di/.012)*(1-y))
    rg=random.Random(21); fi=Image.new('L',(N,N),0); df=ImageDraw.Draw(fi); 
    for a in(-2.6,-2.0,-1.1,-.5,.4,1.2,2.0,2.7): fissure(df,N*.5+math.cos(a)*30,N*.52+math.sin(a)*30,a,N*.55,11,rg)
    fa=np.array(fi.filter(ImageFilter.GaussianBlur(1.2)))/255.*(.45+.55*fm); g=G(fa,9)*2.2; g2=G(fa,40)*2.4; rgb=np.stack([f+g+g2*.9,f*.92+g*.12+g2*.05,f*.96+g*.05+g2*.02],-1); rgb=np.where(fa[...,None]>.4,np.array([1,.62,.45]),rgb)
    ey=Image.new('L',(N,N),0); d=ImageDraw.Draw(ey)
    for s in(-1,1): d.polygon([((.5+s*a)*N,b*N) for a,b in((.055,.485),(.13,.425),(.205,.425),(.165,.475),(.10,.500))],fill=255)
    ea=np.array(ey)/255.; rgb=rgb+(G(ea,14)*1.1+G(ea,50)*1.3)[...,None]*np.array([1,.9,.85]); rgb=np.where(ea[...,None]>.5,1,rgb); rgb*=np.clip(1.25-r*1.1,0,1)[...,None]**.6; return Image.fromarray((np.clip(rgb,0,1)*255).astype(np.uint8))
ic1=icone(); ic1.resize((512,512),Image.LANCZOS).save(O+'icone.png'); ic1.resize((192,192),Image.LANCZOS).save(O+'icone_192.png'); a=Image.new('RGB',(432,432),(11,10,13)); q=ic1.resize((320,320),Image.LANCZOS)
fg=ic1.resize((432,432),Image.LANCZOS).convert('RGBA'); fg.save(O+'icone_av.png'); Image.new('RGB',(432,432),(11,10,13)).save(O+'icone_ar.png')
sh=Image.new('RGB',(1300,900),(60,50,48)); x=0
for n in('galet_a','galet_b','galet_c','plaque'): t=Image.open(O+n+'.png'); sh.paste(t,(x,0),t); x+=t.width+10
t=Image.open(O+'logo.png').resize((720,276)); sh.paste(t,(0,210),t); sh.paste(ic1.resize((380,380)),(740,200)); t=Image.open(O+'panneau.png').resize((480,300)); sh.paste(t,(0,590),t); t=Image.open(O+'carte_p.png'); sh.paste(t,(500,600),t); t=Image.open(O+'plaque_large.png'); sh.paste(t,(500,780),t); sh.save('/opt/src/work/ui.png')
