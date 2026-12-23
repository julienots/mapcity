"""Animations maison : poses décrites par directions de membres, interpolées en Bézier, exportées pour le squelette commun."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
FPS=30; reset(); arm,body,_=base(keep=()); bpy.context.scene.render.fps=FPS; PB=arm.pose.bones; REST={b.name:b.matrix_local.copy() for b in arm.data.bones}
CH={'pelvis':'spine_01','spine_01':'spine_02','spine_02':'spine_03','spine_03':'neck_01','neck_01':'Head','clavicle':'upperarm','upperarm':'lowerarm','lowerarm':'hand','hand':'middle_01','thigh':'calf','calf':'foot','foot':'ball'}
D0=dict(pel=(0,0,0),py=0,tors=(0,0,1),ch=(0,.12,1),nk=(0,-.12,1),hd=(0,0,0),cl=(1,.05,.02),ua=(.28,.06,-1),la=(.14,-.22,-1),ha=(.06,-.15,-1),th=(.07,-.02,-1),ca=(.02,.10,-1),ft=(.12,-1,-.45),fi=.35,roll=0,twist=0)
def R(n): return REST[n].to_quaternion()
def solve(p):
    P={**D0,**p}; G={}; H={}   # rotations globales
    def side(k,s):
        v=P.get(k+('l' if s>0 else 'r')); 
        if v is None: v=P[k]; return Vector((v[0]*s,v[1],v[2]))
        return Vector((v[0]*s,v[1],v[2]))
    def setb(n,parent,dirn,twist=0.0,axis=None):
        c=CH.get(n) or (CH[n[:-2]]+n[-2:]); rd=(arm.data.bones[c].head_local-arm.data.bones[n].head_local).normalized(); base_=G[parent] if parent else Quaternion(); d=Vector(dirn).normalized()
        q=(base_@rd).rotation_difference(d); g=q@base_
        if twist: g=Quaternion(d,twist)@g
        G[n]=g
    yaw=Quaternion((0,0,1),P['py']); G['root']=yaw; t=yaw@Vector(P['tors']); setb('pelvis','root',yaw@Vector(P.get('hip',(P['tors'][0]*.4,P['tors'][1]*.4,1)))); setb('spine_01','pelvis',t); setb('spine_02','spine_01',t,P['twist']*.5); setb('spine_03','spine_02',(t.normalized()+yaw@Vector((P['ch'][0],P['ch'][1],0))),P['twist']*.5); 
    setb('neck_01','spine_03',yaw@Vector(P['nk'])); hx,hy,hz=P['hd']; G['Head']=Quaternion((0,0,1),hz)@Quaternion((1,0,0),hx)@Quaternion((0,1,0),hy)@yaw@(Quaternion((0,0,0,1)) if False else Quaternion())
    for s,S in((1,'_l'),(-1,'_r')):
        setb('clavicle'+S,'spine_03',G['spine_03']@side('cl',s)); setb('upperarm'+S,'clavicle'+S,yaw@side('ua',s)); setb('lowerarm'+S,'upperarm'+S,yaw@side('la',s)); setb('hand'+S,'lowerarm'+S,yaw@side('ha',s),(P.get('roll'+('l' if s>0 else 'r'),P['roll']))*s)
        setb('thigh'+S,'pelvis',yaw@side('th',s)); setb('calf'+S,'thigh'+S,yaw@side('ca',s)); setb('foot'+S,'calf'+S,yaw@side('ft',s)); G['ball'+S]=G['foot'+S]
        f=P.get('fi'+('l' if s>0 else 'r'),P['fi']); 
        for k,fn in enumerate(('index','middle','ring','pinky')):
            q=G['hand'+S]; ax=Vector((0,1,0))*s
            for j in(1,2,3): q=q@Quaternion(ax,f*(1.35 if j==2 else 1.0)*(1+.06*k)) ; G[f'{fn}_0{j}{S}']=q
        q=G['hand'+S]
        for j in(1,2,3): q=q@Quaternion(Vector((0,.3,1)).normalized()*-s,f*.35); G[f'thumb_0{j}{S}']=q
    return G,Vector(P['pel'])
def key(p,fr):
    G,off=solve(p)
    for b in arm.data.bones:
        n=b.name; pb=PB[n]; pb.rotation_mode='QUATERNION'
        if n not in G or n=='root': pb.rotation_quaternion=(1,0,0,0); pb.keyframe_insert('rotation_quaternion',frame=fr); continue
        pg=G.get(b.parent.name,Quaternion()) if b.parent else Quaternion(); rl=(R(b.parent.name).inverted()@R(n)) if b.parent else R(n)
        want=G[n]@R(n); par=pg@R(b.parent.name) if b.parent else Quaternion(); q=rl.inverted()@(par.inverted()@want)
        if fr>0 and n in LAST and LAST[n].dot(q)<0: q=-q
        LAST[n]=q.copy(); pb.rotation_quaternion=q; pb.keyframe_insert('rotation_quaternion',frame=fr)
    pb=PB['pelvis']; pb.location=R('pelvis').inverted()@off; pb.keyframe_insert('location',frame=fr)
LAST={}; ACT=[]
def clip(name,keys):
    LAST.clear(); a=bpy.data.actions.new(name); arm.animation_data_create(); arm.animation_data.action=a
    for t,p in keys: key(p,round(t*FPS))
    for fc in a.fcurves if hasattr(a,'fcurves') else []:
        for k in fc.keyframe_points: k.interpolation='BEZIER'; k.handle_left_type=k.handle_right_type='AUTO_CLAMPED'
    tr=arm.animation_data.nla_tracks.new(); tr.name=name; tr.strips.new(name,0,a); arm.animation_data.action=None; ACT.append(name)
def m(a,**k): return {**a,**k}
FL=dict(tors=(0,-.04,1),ch=(0,.16,1),nk=(0,-.10,1),ua=(.62,.06,-.8),la=(.42,-.38,-.82),ha=(.30,-.45,-.8),fi=.22,roll=.5,thl=(.10,-.28,-1),cal=(.05,.42,-.9),thr=(.08,.10,-1),car=(.03,.42,-1),ft=(.08,-.62,-1),pel=(0,0,0))
clip('Vol_Stat',[(0,FL),(1.2,m(FL,pel=(0,0,.055),ua=(.70,.02,-.74),la=(.50,-.36,-.76),thl=(.11,-.22,-1),car=(.03,.5,-.9))),(2.4,FL)])
FA=dict(tors=(0,.02,1),ch=(0,.10,1),nk=(0,.35,1),hd=(-.75,0,0),ua=(.42,.34,-1),la=(.24,.22,-1),ha=(.14,.12,-1),fi=.5,th=(.06,.06,-1),ca=(.03,.16,-1),ft=(.05,-.12,-1))
clip('Vol_Avant',[(0,FA),(.7,m(FA,ua=(.46,.38,-1),thl=(.08,.0,-1),thr=(.06,.16,-1),pel=(0,0,.02))),(1.4,FA)])
FB=m(FA,uar=(.16,-.12,1),lar=(.02,-.08,1),har=(0,-.05,1),fir=1.25,ual=(.30,.45,-1),lal=(.22,.35,-1),fil=1.2,th=(.04,.05,-1),ca=(.02,.05,-1),twist=.15)
clip('Vol_Boost',[(0,FB),(.4,m(FB,twist=.10,pel=(0,0,.015))),(.8,FB)])
CR=dict(tors=(0,-.05,1),ch=(0,-.10,1),nk=(0,-.75,1),hd=(.75,0,0),ua=(1,.12,.30),la=(1,-.02,.42),ha=(1,-.1,-.4),fi=.55,th=(.05,-.04,-1),ca=(.02,.18,-1),ft=(.06,-.45,-1))
clip('Crucifie',[(0,CR),(2,m(CR,ch=(0,-.05,1),pel=(0,0,.008),nk=(0,-.70,1))),(4,CR)])
SQ=dict(tors=(0,-.45,1),ch=(0,-.35,1),nk=(0,-.7,1),hd=(.55,0,0),ua=(.45,-.55,-.7),la=(-.35,-.65,.55),ha=(-.2,-.3,.9),fi=1.2,th=(.16,-.62,-1),ca=(.04,.60,-1),pel=(0,.05,-.16))
SC=dict(tors=(0,.16,1),ch=(0,.42,1),nk=(0,.45,1),hd=(-.70,0,0),ua=(1,.28,-.22),la=(.92,-.10,.36),ha=(.8,-.1,.7),fi=.12,roll=-.6,th=(.30,-.10,-1),ca=(.10,.24,-1),pel=(0,-.02,-.05))
ID=dict(tors=(0,.0,1),ch=(0,.16,1),nk=(0,-.02,1),hd=(.05,0,0),ua=(.42,.10,-1),la=(.26,-.22,-1),ha=(.14,-.22,-1),fi=.62,th=(.16,-.03,-1),ca=(.06,.10,-1))
clip('Cri',[(0,ID),(.45,SQ),(.62,m(SQ,pel=(0,.05,-.19))),(.82,SC),(1.05,m(SC,pel=(0,-.02,-.02),nk=(0,.52,1))),(1.3,m(SC,pel=(0,-.02,-.04))),(1.55,m(SC,pel=(0,-.02,-.02))),(1.8,m(SC,pel=(0,-.02,-.05))),(2.5,ID)])
clip('Libre',[(0,CR),(.5,m(CR,nk=(0,-.5,1),ch=(.05,.05,1))),(.9,m(CR,nk=(0,.1,1),hd=(-.1,0,0),ch=(0,.25,1))),(1.2,SQ),(1.45,SC),(1.8,m(SC,pel=(0,-.02,-.02))),(2.2,SC),(3.0,ID)])
clip('Puissance',[(0,ID),(1.6,m(ID,ch=(0,.22,1),ua=(.48,.10,-1),pel=(0,0,.008),nk=(0,.03,1))),(3.2,ID)])
W=m(ID,tors=(0,.10,1),twist=.25,ua=(.55,.55,-.35),la=(.30,-.55,.35),ha=(.2,-.6,.7),fi=.5,thl=(.18,-.30,-1),cal=(.05,.22,-1),thr=(.2,.25,-1),car=(.05,.3,-1),pel=(0,.05,-.06))
T=m(ID,tors=(0,-.20,1),ch=(0,.05,1),nk=(0,.1,1),ua=(.30,-1,.05),la=(-.08,-1,.12),ha=(.1,-.45,1),fi=.10,thl=(.16,-.55,-1),cal=(.04,.20,-1),thr=(.2,.42,-1),car=(.06,.42,-1),pel=(0,-.10,-.12))
clip('Deux_Mains',[(0,ID),(.20,W),(.34,T),(.75,m(T,pel=(0,-.08,-.11),la=(-.06,-1,.18))),(1.05,ID)])
clip('Rayon',[(0,ID),(.15,m(ID,nk=(0,-.35,1),hd=(.1,0,0),ch=(0,.05,1),ua=(.62,.25,-.8),la=(.4,-.3,-.7),fi=1.2,th=(.24,-.15,-1),ca=(.06,.25,-1),pel=(0,0,-.05))),(.8,m(ID,nk=(0,-.42,1),hd=(.1,0,0),ch=(0,.02,1),ua=(.66,.28,-.8),la=(.42,-.3,-.7),fi=1.2,th=(.24,-.16,-1),ca=(.06,.26,-1),pel=(0,0,-.055)))])
CI=m(ID,tors=(0,.12,1),ch=(0,.3,1),nk=(0,.4,1),hd=(-.6,0,0),uar=(.28,-.1,1),lar=(.05,-.1,1),har=(.1,-.1,1),fir=.1,ual=(.6,.1,-.8),thl=(.2,-.15,-1),thr=(.22,.15,-1))
CD=m(ID,tors=(0,-.35,1),ch=(0,-.1,1),nk=(0,.1,1),uar=(.2,-.9,-.35),lar=(0,-.8,-.7),har=(0,-.7,-.7),fir=1.2,ual=(.6,.5,-.6),thl=(.18,-.7,-1),cal=(.04,.4,-1),thr=(.2,.35,-1),car=(.05,.5,-1),pel=(0,-.06,-.18))
clip('Ciel',[(0,ID),(.35,CI),(.85,m(CI,pel=(0,0,.03),lar=(.02,-.05,1))),(1.05,CD),(1.35,m(CD,pel=(0,-.06,-.19))),(1.75,ID)])
E1=m(ID,tors=(0,.25,1),ch=(0,.4,1),nk=(0,.2,1),ua=(.35,.15,1),la=(-.15,.25,1),ha=(-.1,.2,1),fi=1.3,th=(.15,.05,-1),ca=(.05,.35,-1),pel=(0,0,.10))
E2=m(ID,tors=(0,-.85,1),ch=(0,-.4,1),nk=(0,-.2,1),hd=(.1,0,0),ua=(.25,-.7,-.8),la=(-.10,-.35,-1),ha=(0,-.1,-1),fi=1.3,thl=(.22,-1,-.45),cal=(.04,.15,-1),thr=(.18,.12,-1),car=(.05,1,-.35),pel=(0,.02,-.42))
clip('Ecrase',[(0,ID),(.30,E1),(.42,E1),(.55,E2),(.95,m(E2,pel=(0,.02,-.43))),(1.35,ID)])
EV=m(ID,ch=(0,.10,1),twist=-.2,nk=(0,-.15,1),hd=(.05,0,0),uar=(.18,-1,-.05),lar=(-.05,-1,.18),har=(.0,-.8,.6),fir=.28,ual=(.5,.35,-.9),fil=.8,thl=(.18,.15,-1),thr=(.16,-.25,-1))
clip('Envoute',[(0,ID),(.35,EV),(1.0,m(EV,lar=(-.05,-1,.24),fir=.48)),(1.7,m(EV,fir=.75)),(2.2,ID)])
KN=dict(tors=(0,-.55,1),ch=(0,-.35,1),nk=(0,-.6,1),hd=(.6,0,0),ua=(.35,-.75,-.8),la=(-.25,-.8,-.25),ha=(-.3,-.8,.3),fi=.3,th=(.14,-.22,-1),ca=(.03,1,-.02),ft=(.0,.65,-.75),pel=(0,.05,-.485))
clip('Genoux',[(0,KN),(1.4,m(KN,tors=(0,-.95,1),nk=(0,-.8,1),pel=(0,.09,-.50))),(2.8,KN)])
EN=dict(tors=(.06,-.05,1),ch=(-.05,.02,1),nk=(.22,-.12,1),hd=(.1,.32,0),ua=(.22,.02,-1),la=(.12,-.12,-1),ha=(.06,-.1,-1),fi=.25,th=(.08,-.02,-1))
clip('Hante',[(0,EN),(1.5,m(EN,tors=(-.05,-.05,1),nk=(.16,-.12,1),hd=(.1,.24,.05))),(3.0,EN)])
F1=m(SQ,twist=.5,ual=(.2,-.9,.3),hd=(.4,.3,.3)); F2=m(SC,twist=-.4,uar=(.5,.4,.8),hd=(-.6,-.3,-.2)); F3=m(SQ,twist=-.5,hd=(.6,-.3,-.3),pel=(0,.05,-.3),th=(.2,-.95,-1),ca=(.04,.85,-1))
clip('Fusion',[(0,ID),(.35,F1),(.6,F2),(.8,F3),(1.05,F2),(1.3,F1),(1.6,F3),(1.95,m(F3,pel=(0,.05,-.33))),(2.3,SC),(2.7,m(SC,pel=(0,-.02,.0))),(3.1,m(SC,pel=(0,-.02,-.03))),(3.8,ID)])
CO=m(ID,uar=(.25,-1,-.25),lar=(-.1,-1,.35),har=(-.05,-.9,.6),fir=.45,nk=(0,-.45,1),hd=(.25,0,0)); CP=m(ID,uar=(.45,-.55,-.7),lar=(-1,-.42,.42),har=(-1,.05,.12),fir=.3,nk=(0,-.6,1),hd=(.4,0,0),tors=(0,-.2,1),ch=(0,-.1,1))
clip('Coeur',[(0,ID),(.8,CO),(1.8,m(CO,lar=(-.12,-1,.45))),(2.4,CP),(3.0,m(CP,pel=(0,.02,-.05),th=(.18,-.2,-1),ca=(.05,.2,-1))),(3.3,SQ),(3.6,SC),(4.3,m(SC,pel=(0,-.02,-.02))),(5.0,ID)])
JF=dict(tors=(0,.03,1),ch=(0,.15,1),nk=(0,-.12,1),hd=(.08,0,0),ua=(.72,-.10,-.72),la=(.40,-.85,-.10),ha=(.45,-.85,.10),fi=.25,roll=1.4,th=(.06,.02,-1),ca=(.02,.16,-1),ft=(.05,-.4,-1))
clip('Juge_Flotte',[(0,JF),(1.8,m(JF,pel=(0,0,.07),ua=(.80,-.08,-.62),la=(.45,-.8,.0))),(3.6,JF)])
JV=m(JF,ua=(.65,.05,.75),la=(.20,-.1,1),ha=(.15,.1,1),nk=(0,.3,1),hd=(-.4,0,0),ch=(0,.35,1),roll=0); JW=m(JF,tors=(0,-.35,1),ua=(.45,-1,-.25),la=(.05,-1,-.3),ha=(0,-.6,.5),roll=0,nk=(0,-.05,1))
clip('Juge_Verdict',[(0,JF),(.55,JV),(1.0,m(JV,pel=(0,0,.08))),(1.2,JW),(1.6,JW),(2.1,JF)])
JP=m(JF,uar=(.15,-1,.05),lar=(0,-1,.08),har=(0,-1,.02),fir=.12,rollr=0,twist=-.3,ual=(.6,.4,-.7),lal=(.5,.1,-.8))
clip('Juge_Pointe',[(0,JF),(.35,JP),(1.0,JP),(1.4,JF)])
JB=m(JF,ua=(1,.1,.1),la=(1,-.15,.25),ha=(1,-.1,.4),roll=.8,ch=(0,.4,1),nk=(0,.25,1),hd=(-.35,0,0)); 
clip('Juge_Ouvre',[(0,JF),(.5,m(SQ,pel=(0,0,0),th=(.1,-.3,-1),ca=(.02,.5,-1))),(.8,JB),(1.7,m(JB,pel=(0,0,.05))),(2.2,JF)])
M1=dict(KN,tors=(0,-.1,1),ch=(0,.1,1),nk=(0,.25,1),hd=(-.3,0,0),ua=(.4,.1,-1),la=(.25,-.3,-1),ha=(.1,-.2,-1)); M2=dict(tors=(0,-1,-.06),hip=(0,-1,.05),ch=(0,-.05,-.1),nk=(0,-1,.05),hd=(1.35,0,.5),ua=(.8,-.7,-.12),la=(.35,-1,-.05),ha=(.1,-1,0),fi=.3,th=(.16,1,-.12),ca=(.05,1,.02),ft=(.0,.8,-.4),pel=(0,.1,-.80))
clip('Mort_Juge',[(0,JF),(.4,m(JF,ch=(0,-.35,1),nk=(0,-.6,1),tors=(.1,-.3,1))),(.9,M1),(1.9,m(M1,nk=(0,.35,1))),(2.5,M2),(3.2,M2)])
clip('Mort_Avant',[(0,ID),(.25,m(ID,ch=(0,.35,1),nk=(0,.4,1),tors=(0,.15,1),ua=(.8,.4,-.4))),(.65,M1),(1.0,M1),(1.4,M2),(2.0,M2)])
sel(arm); bpy.data.objects.remove(body)
bpy.ops.export_scene.gltf(filepath='/opt/src/raw/perso_anims.glb',export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_optimize_animation_size=True)
print('CLIPS',len(ACT))
