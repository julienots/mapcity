"""Vraies captures de mouvement -> squelette commun. Boucles sans couture, pas calés (pied gauche devant à t=0), cycles ramenés à 1 s.
Sources (voir LICENCES.md) : 100STYLE (CC BY 4.0) et CMU Graphics Lab Motion Capture Database."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
from bvh import Bvh
import numpy as np, json
SRC=sys.argv[sys.argv.index('--')+1]; FPS=30; reset(); arm,body,_=base(keep=()); bpy.context.scene.render.fps=FPS; PB=arm.pose.bones
REST={b.name:np.array(b.matrix_local.to_3x3()) for b in arm.data.bones}; HEAD={b.name:np.array(b.head_local) for b in arm.data.bones}
S=lambda a,b:{**a,**{k+'_l':v.format('Left') for k,v in b.items()},**{k+'_r':v.format('Right') for k,v in b.items()}}
M1=S(dict(pelvis='Hips',spine_01='Chest',spine_02='Chest2',spine_03='Chest4',neck_01='Neck',Head='Head'),dict(clavicle='{}Collar',upperarm='{}Shoulder',lowerarm='{}Elbow',hand='{}Wrist',thigh='{}Hip',calf='{}Knee',foot='{}Ankle',ball='{}Toe'))
M2=S(dict(pelvis='Hips',spine_01='LowerBack',spine_02='Spine',spine_03='Spine1',neck_01='Neck1',Head='Head'),dict(clavicle='{}Shoulder',upperarm='{}Arm',lowerarm='{}ForeArm',hand='{}Hand',thigh='{}UpLeg',calf='{}Leg',foot='{}Foot',ball='{}ToeBase'))
CH={'upperarm':'lowerarm','lowerarm':'hand','hand':'middle_01','thigh':'calf','calf':'foot'}
def entre(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b);v=np.cross(a,b);c=a@b;K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def q_de(R): return np.array([list(Matrix(r).to_quaternion()) for r in R])
def lisse(a,n):
    k=np.exp(-.5*(np.arange(-3*n,3*n+1)/n)**2);k/=k.sum(); p=np.pad(a,((3*n,3*n),)+((0,0),)*(a.ndim-1),mode='edge'); return np.stack([np.convolve(p[:,i],k,'valid') for i in range(a.shape[1])],1)
CACHE={}
def clip(nom,fich,t0,L,boucle=0,cycle=False,doigts=.35,tete=0.0,buste=0.0,cap=None,ample=1.0,nivele=True):
    """boucle : durée du raccord (s) ; cycle : phase calée et durée 1 s ; tete/buste : redresse (rad) ; cap : direction de face forcée"""
    if fich not in CACHE:
        r=Bvh(f'{SRC}/{fich}.bvh'); CACHE[fich]=r
    b=CACHE[fich]; st=max(1,round(1/60/b.dt)); mp=M1 if 'Chest4' in b.ix else M2; dt=b.dt*st; G=b.G[::st];P=b.P[::st]
    i0=round(t0/dt); n=round(L/dt); nb=round(boucle/dt); a=max(0,i0-nb); G=G[a:i0+n+1].copy();P=P[a:i0+n+1].copy(); nb=i0-a
    ech=(HEAD['pelvis'][2]-HEAD['foot_l'][2])/(b.R0[b.ix[mp['pelvis']],2]-b.R0[b.ix[mp['foot_l']],2])
    lat=G[:,0]@np.array([1.,0,0]); ya=np.unwrap(np.arctan2(lat[:,1],lat[:,0]))
    if cycle: # face à la trajectoire
        d=P[-1,0,:2]-P[0,0,:2]; ya=np.full(len(G),np.arctan2(d[1],d[0])+np.pi/2)
    else: ya=np.full(len(G),(np.median(ya) if cap is None else ya[0]+cap))
    c,s=np.cos(-ya),np.sin(-ya); Z=np.zeros((len(G),3,3)); Z[:,0,0]=c;Z[:,0,1]=-s;Z[:,1,0]=s;Z[:,1,1]=c;Z[:,2,2]=1
    G=Z[:,None]@G; X=np.einsum('fij,fkj->fki',Z,P-P[:1,:1]*[1,1,0])*ech; rac=X[:,0].copy()
    if cycle: t=np.arange(len(G)); lin=np.polyfit(t,rac[:,:2],1); vit=float(np.linalg.norm(lin[0])/dt); rac[:,:2]-=t[:,None]*lin[0]+lin[1]
    else: rac[:,:2]-=rac[:,:2].mean(0); rac[:,:2]*=ample; vit=0
    rac[:,2]-=b.R0[0,2]*ech; 
    T={}
    for o,sn in mp.items():
        k=o.split('_')[0]; g=G[:,b.ix[sn]]
        if k in CH and o[-2:] in('_l','_r'):
            fils=CH[k]+o[-2:]; si=b.ix[mp[fils]] if fils in mp else [j for j,q in enumerate(b.par) if q==b.ix[sn]][0]
            g=g@entre(HEAD[fils]-HEAD[o],b.R0[si]-b.R0[b.ix[sn]])
        T[o]=g@REST[o]
    rx=lambda a:np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]])
    for o,a_ in(('spine_02',buste*.5),('spine_03',buste),('neck_01',buste+tete*.5),('Head',buste+tete)):
        if a_: T[o]=rx(a_)@T[o]
    av=np.median((T['Head']@REST['Head'].T)@np.array([0,-1.,0]),axis=0); pi_=float(np.arctan2(av[2],-av[1])) # regard ramené à l'horizontale
    if nivele:
        for o,k in(('neck_01',.45),('Head',1.0)): T[o]=rx(pi_*k)@T[o]
    print('   tête',nom,'%.2f rad'%pi_)
    # quaternions locaux
    Q={}
    for bo in arm.data.bones:
        o=bo.name
        if o not in T: continue
        if bo.parent and bo.parent.name in T: p=T[bo.parent.name]; rl=REST[bo.parent.name].T@REST[o]
        else: p=np.broadcast_to(np.eye(3),T[o].shape); rl=REST[o]
        q=q_de(rl.T@(np.swapaxes(p,1,2)@T[o]))
        for i in range(1,len(q)):
            if q[i]@q[i-1]<0: q[i]=-q[i]
        Q[o]=q
    def raccord(v): # fond la fin dans ce qui précède le début : boucle parfaite
        w=v[nb:].copy(); N=len(w)-1
        for i in range(nb+1):
            k=i/max(nb,1); k=k*k*(3-2*k); x=v[i]; y=w[N-nb+i]
            if v.shape[1]==4 and x@y<0: x=-x
            w[N-nb+i]=y*(1-k)+x*k
        return w/np.linalg.norm(w,axis=1,keepdims=True) if v.shape[1]==4 else w
    if boucle: Q={o:raccord(q) for o,q in Q.items()}; rac=raccord(rac); X=X[nb:]
    N=len(rac)-1; dec=0
    if cycle:
        dec=int(np.argmin((X[:,b.ix[mp['foot_l']],1]-X[:,b.ix[mp['foot_r']],1])[:N])); cyc=lambda v:np.concatenate([v[dec:N],v[:dec+1]]); Q={o:cyc(q) for o,q in Q.items()}; rac=cyc(rac)
        for q in Q.values():
            for i in range(1,len(q)):
                if q[i]@q[i-1]<0: q[i]=-q[i]
    duree=1.0 if cycle else N*dt; K=round(duree*FPS)+1; tt=np.linspace(0,N,K)
    ech_=lambda v:np.stack([np.interp(tt,np.arange(N+1),v[:,j]) for j in range(v.shape[1])],1)
    act=bpy.data.actions.new(nom); arm.animation_data_create(); arm.animation_data.action=None; PO=[]
    for bo in arm.data.bones: PB[bo.name].rotation_mode='QUATERNION'; PB[bo.name].rotation_quaternion=(1,0,0,0); PB[bo.name].location=(0,0,0)
    RP=REST['pelvis'].T; Q={o:ech_(q) for o,q in Q.items()}; rac=ech_(rac); zs=[]
    for f in range(K):
        for o,q in Q.items(): PB[o].rotation_quaternion=q[f]/np.linalg.norm(q[f])
        PB['pelvis'].location=RP@rac[f]
        for s_,S_ in((1,'_l'),(-1,'_r')):
            fi=doigts if not isinstance(doigts,tuple) else doigts[0 if s_>0 else 1]
            for k,fn in enumerate(('index','middle','ring','pinky','thumb')):
                for j in(1,2,3):
                    o=f'{fn}_0{j}{S_}'; ax=(np.array([0,1.,0])*s_ if fn!='thumb' else -s_*np.array([0,.287,.958])); an=fi*((1.35 if j==2 else 1)*(1+.06*k) if fn!='thumb' else .35)
                    PB[o].rotation_quaternion=Quaternion(REST[o].T@ax,an)
        bpy.context.view_layer.update(); zs.append(min(PB[o].head.z-HEAD[o][2] for o in('ball_l','ball_r','foot_l','foot_r')))
        PO.append({o.name:o.rotation_quaternion.copy() for o in PB})
    zs=np.array(zs); bas=np.percentile(zs,8) # pose les pieds au sol
    arm.animation_data.action=act
    for f in range(K):
        for o,q in PO[f].items(): PB[o].rotation_quaternion=q; PB[o].keyframe_insert('rotation_quaternion',frame=f)
        PB['pelvis'].location=RP@(rac[f]-np.array([0,0,bas if zs[f]>=bas else zs[f]])); PB['pelvis'].keyframe_insert('location',frame=f)
    tr=arm.animation_data.nla_tracks.new(); tr.name=nom; tr.strips.new(nom,0,act); tr.mute=True; arm.animation_data.action=None
    print('MO',nom,'durée %.2f'%duree,'foulée %.2f m'%(vit*N*dt),'sol',round(float(bas),3)); return vit*N*dt
F={}
F['repos']=clip('Mo_Repos','st/Angry_ID',17.6,5.0,boucle=1.0,doigts=.42)
F['marche']=clip('Mo_Marche','st/Proud_FW',11.45,1.233,boucle=.3,cycle=True,doigts=.4)
F['course']=clip('Mo_Course','cm/16_35',.30,.80,boucle=.2,cycle=True,doigts=.7)
F['sprint']=clip('Mo_Sprint','cm/09_01',.40,.75,boucle=.2,cycle=True,doigts=.55)
for n,f,t,av,ap in(('Mo_A','cm/02_08',6.85,.42,.62),('Mo_B','cm/02_09',4.20,.42,.55),('Mo_C','cm/02_09',2.13,.42,.60),('Mo_D','cm/02_07',1.55,.80,.75)): clip(n,f,t-av,av+ap,doigts=(1.15 if n=='Mo_D' else .8,1.25),ample=.6)
if '--vue' in sys.argv: bpy.ops.wm.save_as_mainfile(filepath='/opt/src/work/mocap.blend')
for t in arm.animation_data.nla_tracks: t.mute=False
sel(arm); bpy.ops.export_scene.gltf(filepath='/opt/src/raw/mocap.glb',export_format='GLB',use_selection=True,export_animations=True,export_animation_mode='NLA_TRACKS',export_force_sampling=True,export_optimize_animation_size=True)
json.dump(F,open('/opt/src/work/foulees.json','w'))
