"""Distribution : Juges, gardes, soldats, colosse. Usage : blender -b --python cast.py -- nom [--look]"""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
INFO={}; CLASSE={}
def M(name,kind,col=(.5,.5,.5),scale=1.0,muscle=None,glow=0,orn=0.0):
    m,nt,b=mat_nodes(name); n=N(nt); co=n.add('ShaderNodeTexCoord').outputs['Object']; metal=0.0; nrm=None
    if muscle:
        t=n.add('ShaderNodeTexImage'); t.image=bpy.data.images.load(BASE+muscle,check_existing=True); t.image.colorspace_settings.name='Non-Color'
        u=n.add('ShaderNodeUVMap'); u.uv_map='UVold'; n.link(u.outputs[0],t.inputs[0]); nm=n.add('ShaderNodeNormalMap'); nm.uv_map='UVold'; n.link(t.outputs[0],nm.inputs[1]); nrm=nm.outputs[0]
    dark=lambda k:tuple(c*k for c in col); lite=lambda k:tuple(min(1,c*k) for c in col)
    big=n.noise(4*scale,6,vec=co).outputs[0]; fin=n.noise(38*scale,6,vec=co).outputs[0]; em=0.0
    if kind in('gold','iron','bronze'):
        metal=1.0; v=n.voro(26*scale,'DISTANCE_TO_EDGE',co).outputs[0]
        a=n.ramp(big,[(.3,dark(.45)),(.55,col),(.8,lite(1.25))]); r=n.ramp(fin,[(.3,(.2,)*3),(.7,(.52,)*3)])
        h=n.math('ADD',n.math('MULTIPLY',fin,.35),n.math('MULTIPLY',big,.8))
        if orn:   # gravures : bandes et entrelacs
            wv=n.add('ShaderNodeTexWave',wave_type='RINGS',rings_direction='Z',wave_profile='SIN'); wv.inputs['Scale'].default_value=9*scale; wv.inputs['Distortion'].default_value=7; wv.inputs['Detail'].default_value=1; wv.inputs['Detail Scale'].default_value=1.6; n.link(co,wv.inputs['Vector'])
            g=n.ramp(wv.outputs[1],[(.0,(0,0,0)),(.08,(1,1,1)),(.92,(1,1,1)),(1,(0,0,0))]); h=n.math('ADD',h,n.math('MULTIPLY',g,orn)); a=n.mix(g,dark(.18),a)
        bp=n.bump(h,.6,.006/scale,nrm)
    elif kind=='ivory':
        v=n.voro(6*scale,'DISTANCE_TO_EDGE',n.noise(3,3,vec=co).outputs['Color']).outputs[0]; ck=n.ramp(v,[(0,(1,1,1)),(.012,(0,0,0))])
        a=n.mix(ck,n.ramp(big,[(.3,dark(.7)),(.7,col)]),dark(.12)); r=n.ramp(fin,[(.3,(.16,)*3),(.7,(.34,)*3)]); bp=n.bump(n.math('SUBTRACT',n.math('MULTIPLY',big,.4),n.math('MULTIPLY',ck,.5)),.5,.006,nrm)
    elif kind=='cloth':
        w1=n.add('ShaderNodeTexWave',bands_direction='X'); w1.inputs['Scale'].default_value=150; w2=n.add('ShaderNodeTexWave',bands_direction='Z'); w2.inputs['Scale'].default_value=150; n.link(co,w1.inputs[0]); n.link(co,w2.inputs[0])
        fo=n.noise(5*scale,5,vec=co,dist=1.6).outputs[0]; a=n.ramp(n.math('ADD',n.math('MULTIPLY',fo,.7),n.math('MULTIPLY',fin,.3)),[(.3,dark(.45)),(.5,col),(.72,lite(1.35))]); r=n.ramp(fin,[(.2,(.72,)*3),(.8,(.95,)*3)])
        h=n.math('MULTIPLY',fo,2.2); bp=n.bump(h,.7,.012,nrm)
        if orn:
            z=n.add('ShaderNodeSeparateXYZ'); n.link(co,z.inputs[0]); s=n.math('FRACT',n.math('MULTIPLY',z.outputs[2],orn)); g=n.ramp(s,[(0,(1,1,1)),(.10,(1,1,1)),(.13,(0,0,0))]); a=n.mix(g,a,(.62,.42,.16)); metal=g
    elif kind=='stone':
        v=n.voro(7*scale,'DISTANCE_TO_EDGE',co).outputs[0]; ck=n.ramp(v,[(0,(1,1,1)),(.03,(0,0,0))]); a=n.mix(ck,n.ramp(n.math('ADD',n.math('MULTIPLY',big,.6),n.math('MULTIPLY',fin,.4)),[(.3,dark(.4)),(.52,col),(.72,lite(1.5))]),dark(.2)); r=n.ramp(fin,[(.2,(.7,)*3),(.8,(.95,)*3)])
        bp=n.bump(n.math('SUBTRACT',n.math('ADD',n.math('MULTIPLY',big,1.6),n.math('MULTIPLY',fin,.5)),ck),.9,.022,nrm)
        if glow: em=n.math('MULTIPLY',n.ramp(v,[(0,(1,1,1)),(.012,(0,0,0))]),glow)
    elif kind=='skin':
        a=n.ramp(big,[(.3,dark(.75)),(.7,col)]); r=n.ramp(fin,[(.2,(.42,)*3),(.8,(.62,)*3)]); bp=n.bump(fin,.25,.003,nrm)
    elif kind=='glow': a=col; r=.4; em=1.0; bp=None
    if isinstance(a,tuple): b.inputs['Base Color'].default_value=(*a,1)
    else: n.link(a,b.inputs['Base Color'])
    if isinstance(r,float): b.inputs['Roughness'].default_value=r
    else: n.link(r,b.inputs['Roughness'])
    if isinstance(metal,float): b.inputs['Metallic'].default_value=metal
    else: n.link(metal,b.inputs['Metallic'])
    if bp is not None: n.link(bp,b.inputs['Normal'])
    b.inputs['Emission Color'].default_value=(1,.72,.32,1)
    if isinstance(em,float): b.inputs['Emission Strength'].default_value=em*7
    else: n.link(n.math('MULTIPLY',em,7),b.inputs['Emission Strength'])
    INFO[m.name]=(a,r,metal,em); CLASSE[m.name]=.15 if name=='Maille' else MAT[kind]; return m
MAT={'gold':.14,'iron':.14,'bronze':.14,'ivory':.13,'cloth':.11,'stone':.12,'skin':.13,'glow':.16}
def put(o,mat): o.data.materials.clear(); o.data.materials.append(mat); return o
def lathe(name,arm,mat,rings,seg=40,folds=9,famp=.0,weights='pelvis',center=(0,0),gap=None,thick=0,seed=1,jag=0):
    """rings : (z, rx, ry, plis, yoff). Étoffe à plis."""
    rng=random.Random(seed); ph=[rng.uniform(0,6.28) for _ in range(4)]; V=[];F=[]; K=len(rings)
    a0,a1=(0,2*math.pi) if gap is None else gap
    for k,(z,rx,ry,f,yo) in enumerate(rings):
        for i in range(seg+(gap is not None)):
            a=a0+(a1-a0)*i/seg; w=1+famp*f*(math.sin(a*folds+ph[0]+.6*math.sin(z*5))+.45*math.sin(a*folds*1.7+ph[1]-z*3)); zz=z-(jag*rng.random() if k==K-1 else 0)
            V.append((center[0]+math.sin(a)*rx*w,center[1]+yo-math.cos(a)*ry*w,zz))
    s=seg+(gap is not None)
    for k in range(K-1):
        for i in range(seg if gap is None else seg):
            j=(i+1)%s if gap is None else i+1; F.append((k*s+i,(k+1)*s+i,(k+1)*s+j,k*s+j))
    o=new_mesh(name,V,F,mat,True)
    if thick:
        sel(o); m=o.modifiers.new('S','SOLIDIFY'); m.thickness=thick; bpy.ops.object.modifier_apply(modifier='S')
    bind(o,arm,weights); return o
def leg_w(c):
    s=max(0,min(1,.5+c.x/.30)); t=max(0,min(1,(.98-c.z)/.42)); k=max(0,min(1,(.52-c.z)/.4)); p=1-.62*t
    return {'pelvis':p,'thigh_l':(1-p)*s*(1-.55*k),'thigh_r':(1-p)*(1-s)*(1-.55*k),'calf_l':(1-p)*s*.55*k,'calf_r':(1-p)*(1-s)*.55*k}
def back_w(c):
    t=max(0,min(1,(1.45-c.z)/.55)); return {'spine_03':1-t,'spine_01':t*(1-t)+.0,'pelvis':t*t+.0001}
def skirt(arm,mat,hem=.03,r=.42,seed=1,famp=.10,folds=9,gap=None,jag=.04,top=1.03,rt=.185):
    R=[]
    for t,f in ((0,0),(.05,.25),(.18,.5),(.38,.8),(.6,1.05),(.8,1.25),(1,1.4)):
        q=t**.85; R.append((top+(hem-top)*t,rt+(r-rt)*q,rt*.80+(r*1.0-rt*.80)*q,f*min(1,(top-hem)*1.3),.02+.05*t))
    return lathe('Jupe',arm,mat,R,54,folds,famp,leg_w,gap=gap,seed=seed,jag=jag)
def cape(arm,mat,w0=.24,w1=.5,hem=.04,seed=2,z0=1.50,folds=7,cols=26,rows=16,y0=.10,jag=.08):
    rng=random.Random(seed); V=[];F=[]
    for r in range(rows+1):
        t=r/rows; z=z0+(hem-z0)*t; w=w0+(w1-w0)*t**.8
        for c in range(cols+1):
            u=c/cols*2-1; fo=.012+.055*t; y=y0+.10*math.sin(t*1.7)+.16*t+fo*math.sin(u*folds*2.2+seed)-.10*(u*u)*(1-t*.6); V.append((u*w,y,z-(rng.random()*jag if r==rows else 0)+.045*(1-abs(u))*(1-t)))
    for r in range(rows):
        for c in range(cols): a=r*(cols+1)+c; F.append((a,a+1,a+cols+2,a+cols+1))
    o=new_mesh('Cape',V,F,mat,True); bind(o,arm,back_w); return o
def sleeve(arm,mat,s,r0=.062,r1=.17,ext=.10):
    S='l' if s>0 else 'r'; p0=bpos(arm,f'lowerarm_{S}',-.25); p1=bpos(arm,f'hand_{S}',0)+Vector((s*ext,0,0)); V=[];F=[];K=8;n=22
    for k in range(K+1):
        t=k/K; c=p0.lerp(p1,t); r=r0+(r1-r0)*t**1.8
        for i in range(n):
            a=6.283*i/n; d=1+.6*t*max(0,-math.cos(a)); V.append(c+Vector((0,math.sin(a)*r*.7*(1+.08*t*math.sin(a*5)),math.cos(a)*r*d)))
    for k in range(K):
        for i in range(n): j=(i+1)%n; q=(k*n+i,k*n+j,(k+1)*n+j,(k+1)*n+i); F.append(q if s>0 else q[::-1])
    o=new_mesh('Manche',V,F,mat,True); bind(o,arm,lambda c:{f'lowerarm_{S}':1} if abs(c.x)>.46 else {f'upperarm_{S}':.7,f'lowerarm_{S}':.3}); return o
def torus(c,R,r,normal=(0,1,0),seg=48,sec=8,flat=1.0,arc=(0,6.2832),wob=0):
    q=Vector(normal).to_track_quat('Z','Y'); V=[];F=[]; full=abs(arc[1]-arc[0]-6.2832)<.01; n=seg if full else seg+1
    for i in range(n):
        a=arc[0]+(arc[1]-arc[0])*i/seg; RR=R*(1+wob*math.sin(a*7))
        for j in range(sec): b=6.2832*j/sec; V.append(Vector(c)+q@Vector((math.cos(a)*(RR+r*math.cos(b)),math.sin(a)*(RR+r*math.cos(b)),r*flat*math.sin(b))))
    for i in range(seg):
        for j in range(sec): i2=(i+1)%n; F.append((i*sec+j,i2*sec+j,i2*sec+(j+1)%sec,i*sec+(j+1)%sec))
    return V,F
def tube(p0,p1,r0,r1,n=12,cap=True):
    d=(Vector(p1)-Vector(p0)); q=d.to_track_quat('Z','Y'); V=[];F=[]
    for p,r in ((p0,r0),(p1,r1)):
        for i in range(n): a=6.2832*i/n; V.append(Vector(p)+q@Vector((math.cos(a)*r,math.sin(a)*r,0)))
    for i in range(n): j=(i+1)%n; F.append((i,j,n+j,n+i))
    if cap: F+= [tuple(range(n))[::-1],tuple(range(n,2*n))]
    return V,F
def blade(p,d,l,w,t,side=(1,0,0),curve=0):
    """Lame losange effilée."""
    d=Vector(d).normalized(); s=Vector(side); s=(s-d*s.dot(d)).normalized(); u=d.cross(s); V=[];F=[]; K=7
    for k in range(K):
        x=k/(K-1); ww=w*(.55+.45*math.sin(min(1,x*2.2)*1.57))*(1-x**2.6)+.002; c=Vector(p)+d*l*x+s*curve*l*x*x
        V+=[c+s*ww,c+u*t*(1-x*.7),c-s*ww,c-u*t*(1-x*.7)]
    for k in range(K-1):
        for i in range(4): j=(i+1)%4; F.append((k*4+i,k*4+j,k*4+4+j,k*4+4+i))
    F+=[(3,2,1,0),tuple(range((K-1)*4,K*4))]; return V,F
def boxe(c,s,haut=1.0):
    """pavé centré ; haut : resserrement du dessus"""
    c=Vector(c); V=[c+Vector((a*s[0]*(haut if d>0 else 1),e*s[1]*(haut if d>0 else 1),d*s[2])) for a in(-1,1) for e in(-1,1) for d in(-1,1)]; return V,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
def fusil(h):
    """fusil d'assaut dans l'axe -Y, dessus +Z"""
    B=lambda c,s,k=1.0:boxe(h+Vector(c),s,k); L=lambda a,b,r,r2=None,n=12:tube(h+Vector(a),h+Vector(b),r,r2 or r,n); w=[B((0,-.02,.052),(.0155,.105,.024)),B((0,-.02,.030),(.0135,.085,.016)),B((0,.005,-.012),(.0125,.017,.040),1.0),B((0,-.045,.006),(.0040,.030,.0030))]
    w+=[B((0,-.250,.056),(.0185,.125,.021),.86),L((0,-.36,.058),(0,-.560,.058),.0085),L((0,-.555,.058),(0,-.615,.058),.0125,.0115),L((0,-.44,.058),(0,-.455,.058),.0135)]
    for i in range(22): w.append(B((0,.075-.0205*i,.080 if i<9 else .0795),(.0095,.0055,.0045)))
    for s in(-1,1):
        for i in range(9): w.append(B((s*.0205,-.145-.0255*i,.056),(.0025,.0065,.0075)))
    for k in range(6): a=.05*k*k/6; w.append(B((0,-.082-.010*k*.45-a*.10,-.004-.024*k),(.0105,.0275,.0140)))
    w+=[L((0,.085,.056),(0,.235,.056),.0145),B((0,.225,.040),(.0155,.060,.030),.9),B((0,.288,.032),(.0165,.006,.054)),B((0,.10,.024),(.004,.012,.012))]
    w+=[B((0,-.035,.098),(.013,.036,.006)),L((0,-.075,.121),(0,.010,.121),.0175,.0165,16),L((0,-.090,.121),(0,-.075,.121),.0205,.0175,16),B((0,-.055,.104),(.007,.007,.010)),B((0,-.350,.096),(.003,.004,.020)),L((-.026,-.30,.056),(-.026,-.235,.056),.0095)]
    return merge_lists(w)
def add(arm,bone,mat,*parts,smooth=False,name='P'):
    v,f=merge_lists(parts); o=new_mesh(name,v,f,mat,smooth); bind(o,arm,bone); return o
def mask(body,arm,mat_,off=.012,sm=26,cut=-.005):
    o=put(region_shell(body,arm,('Head',),off,'Masque',.5,.006,sm,lambda c:c.y<cut and c.z>1.575 and abs(c.x)<.085),bpy.data.materials.get('Masque') or M('Masque','gold',(.86,.62,.30),scale=.8))
    for v in body.data.vertices:   # le visage recule sous le masque : rien ne perce
        c=v.co
        if c.z>1.575 and abs(c.x)<.10 and c.y<cut+.03:
            k=max(0,min(1,(cut+.03-c.y)/.04)); v.co=c.lerp(Vector((0,.03,1.67))+(c-Vector((0,.03,1.67)))*.80,k)
    return o
def colle(o,sur,ec=.0025):
    """plaque une fente lumineuse sur le masque"""
    from mathutils.bvhtree import BVHTree
    t=BVHTree.FromPolygons([v.co[:] for v in sur.data.vertices],[p.vertices[:] for p in sur.data.polygons]); y0=min(v.co.y for v in o.data.vertices)
    for v in o.data.vertices:
        h=t.ray_cast(Vector((v.co.x,-1,v.co.z)),Vector((0,1,0)))
        if h[0]: v.co.y=h[0].y-ec+min(.004,(v.co.y-y0)*.3)
    return o
def oreilles(body):
    for v in body.data.vertices:
        if v.co.z>1.6 and abs(v.co.x)>.071: v.co.x=math.copysign(.071+(abs(v.co.x)-.071)*.15,v.co.x)
def hood(body,arm,mat,off=.040): return put(region_shell(body,arm,('Head','neck_01','spine_03','clavicle_l','clavicle_r'),off,'Capuche',.45,.010,22,lambda c:(c.y>-.035 or c.z>1.735) and c.z>1.44 and abs(c.x)<.2),mat)
def plates(body,arm,mat,which,off=.02,thick=.012):
    R=[]
    D={'torse':(('spine_02','spine_03','clavicle_l','clavicle_r'),lambda c:c.z>1.19 and c.z<1.485 and abs(c.x)<.19),'ventre':(('spine_01','spine_02'),lambda c:c.z<1.21 and c.z>1.03),
       'bassin':(('pelvis',),lambda c:c.z>.90 and c.z<1.05),'casque':(('Head',),lambda c:c.z>1.60 or c.y>-.02)}
    for w in which:
        if w in D: g,k=D[w]; R.append(put(region_shell(body,arm,g,off,w,.4,thick,8,k),mat)); continue
        for S in 'lr':
            g,k={'bras':((f'upperarm_{S}',f'clavicle_{S}'),lambda c:abs(c.x)>.17 and abs(c.x)<.36),'avantbras':((f'lowerarm_{S}',),lambda c:abs(c.x)>.50 and abs(c.x)<.69),'cuisse':((f'thigh_{S}',),lambda c:c.z<.84 and c.z>.58),'tibia':((f'calf_{S}',),lambda c:c.z<.50 and c.z>.12),'pied':((f'foot_{S}',f'ball_{S}'),lambda c:c.z<.10),'main':((f'hand_{S}',),lambda c:abs(c.x)>.70)}[w]
            R.append(put(region_shell(body,arm,g,off,w+S,.5,thick,6,k),mat))
    return R
def pauldron(arm,mat,s,R=.13,layers=3,off=(0,0,0)):
    S='l' if s>0 else 'r'; parts=[]
    for k in range(layers):
        c=Vector((s*(.215+.05*k)+s*off[0],.062+off[1],1.468-.022*k+off[2])); r=R*(1-.12*k); V=[];F=[];n=16;m=6
        for j in range(m+1):
            b=1.5*j/m
            for i in range(n+1): a=math.pi*i/n-math.pi/2; V.append(c+Vector((s*(math.sin(b)*r*.55+.035*j/m),math.sin(a)*math.cos(b*.55)*r*1.02,math.cos(a)*r*(1.0-.30*(j/m)**2)-.02*j/m)))
        for j in range(m):
            for i in range(n): q=j*(n+1)+i; t=(q,q+1,q+n+2,q+n+1); F.append(t if s<0 else t[::-1])
        parts.append((V,F))
    v,f=merge_lists(parts); o=new_mesh('Epauliere',v,f,mat,True); sel(o); md=o.modifiers.new('S','SOLIDIFY'); md.thickness=.012; bpy.ops.object.modifier_apply(modifier='S'); bind(o,arm,lambda c:{f'upperarm_{S}':.65,f'clavicle_{S}':.35}); return o
def deci(o,r):
    sel(o); m=o.modifiers.new('D','DECIMATE'); m.ratio=r
    while o.modifiers[0].name!='D': bpy.ops.object.modifier_move_up(modifier='D')
    bpy.ops.object.modifier_apply(modifier='D'); return o
def cutbody(body,keep):
    bm=bmesh.new(); bm.from_mesh(body.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep(v.co)],context='VERTS'); bm.to_mesh(body.data); bm.free()
def shape(body,arm,fn):
    for v in body.data.vertices: v.co=fn(v.co)
# ------------------------------------------------------------------ PERSONNAGES
GOLD=(.80,.53,.22)
def korvane():
    arm,b,_=base(keep=()); iron=M('Fer','iron',(.075,.07,.072),orn=.5); rust=M('Rouille','bronze',(.22,.11,.055)); skin=M('Peau','stone',(.17,.16,.165),muscle='T_Superhero_Male_Normal.png'); glow=M('Braise','glow',(1,.7,.3)); cl=M('Toile','cloth',(.075,.04,.032))
    shape(b,arm,lambda c:Vector((c.x*(1.14 if abs(c.x)<.25 and c.z>.9 else 1),c.y*1.15,c.z))); P=plates(b,arm,iron,('torse','ventre','bassin','bras','avantbras','cuisse','tibia','pied'),.030,.016); put(b,skin); P+=[pauldron(arm,iron,s,.185,4,(.0,0,.035)) for s in(-1,1)]
    # cage autour de la tête
    bars=[torus((0,.0,1.60),.145,.013,(0,0,1)),torus((0,.0,1.70),.140,.010,(0,0,1)),torus((0,0,1.795),.085,.012,(0,0,1))]
    for i in range(12): a=6.2832*i/12; bars+= [tube((math.sin(a)*.145,-math.cos(a)*.145,1.58),(math.sin(a)*.140,-math.cos(a)*.140,1.71),.0085,.0085,6),tube((math.sin(a)*.140,-math.cos(a)*.140,1.71),(math.sin(a)*.082,-math.cos(a)*.082,1.80),.0085,.006,6)]
    P.append(add(arm,'Head',rust,*bars,smooth=True)); P.append(add(arm,'Head',iron,*[crystal((math.sin(a)*.10,-math.cos(a)*.10,1.79),(math.sin(a)*.5,-math.cos(a)*.5,1),.17,.018,4) for a in [i*1.0472 for i in range(6)]]))
    P.append(add(arm,'Head',glow,torus((.034,-.093,1.672),.007,.006,(0,1,0),10,6),torus((-.034,-.093,1.672),.007,.006,(0,1,0),10,6)))
    # chaînes en écharpe
    ch=[]
    for d in (1,-1):
        for i in range(26):
            a=6.2832*i/26; c=Vector((math.sin(a)*.225,.02-math.cos(a)*.185,1.25+d*.17*math.sin(a))); t=Vector((math.cos(a),math.sin(a),d*.5*math.cos(a))).normalized(); s=t.cross(Vector((math.sin(a),-math.cos(a),0))) if i%2 else Vector((math.sin(a),-math.cos(a),0)); ch.append(torus(c,.026,.0075,s,10,5))
    v,f=merge_lists(ch); o=new_mesh('Chaines',v,f,rust,True); bind(o,arm,lambda c:{'spine_02':.6,'spine_03':.4} if c.z>1.25 else {'spine_01':.6,'spine_02':.4}); P.append(o)
    P.append(skirt(arm,cl,.34,.40,3,.12,8,jag=.18,rt=.25)); P.append(cape(arm,cl,.24,.42,.25,5,jag=.3))
    # clé-hache
    h=Vector(bpos(arm,'hand_r',1.4))+Vector((0,-.02,-.03)); ax=Vector((0,-1,0)); w=[tube(h-ax*.75,h+ax*1.05,.021,.021,10),torus(h-ax*.86,.115,.026,(1,0,0),20,8),torus(h-ax*.86,.05,.018,(1,0,0),14,6)]
    for k,(l,t) in enumerate(((.42,.62),(.30,.80),(.42,.98))): w.append(blade(h+ax*t,(0,-.12,1),l,.075,.022,(0,1,0))); w.append(blade(h+ax*t,(0,-.12,-1),l*.55,.06,.02,(0,1,0)))
    P.append(add(arm,'hand_r',iron,*w,smooth=False,name='Arme')); return arm,[b]+P
def iskara():
    arm,b,_=base('Female',()); g=M('Or','gold',GOLD,orn=.6); iv=M('Ivoire','ivory',(.82,.78,.70),muscle='T_Superhero_Female_Normal.png'); cl=M('Robe','cloth',(.62,.58,.52)); ck=M('Voile','cloth',(.10,.085,.10)); glow=M('Lueur','glow',(1,.8,.5)); put(b,iv); oreilles(b); P=[mask(b,arm,g,.010,30)]
    H=1.0; P+=plates(b,arm,g,('torse','ventre','bassin','avantbras'),.012,.008); P+=[put(region_shell(b,arm,(f'upperarm_{S}',f'lowerarm_{S}',f'clavicle_{S}'),.022,'Bras'+S,.5,.004,3,lambda c:abs(c.x)>.165 and abs(c.x)<.60),ck) for S in 'lr']; P.append(skirt(arm,cl,-.02,.50,6,.13,11,top=1.02,rt=.165)); P.append(cape(arm,ck,.20,.46,-.02,7,z0=1.46)); P+=[sleeve(arm,ck,s) for s in(-1,1)]
    P.append(add(arm,'Head',g,torus((0,.06,1.66),.19,.007,(0,1,0),64,6),torus((0,.07,1.66),.235,.004,(0,1,0),64,6),*[blade((math.sin(a)*.19,.06,1.66+math.cos(a)*.19),(math.sin(a),0,math.cos(a)),.10+.10*(i%2==0),.012,.005,(math.cos(a),0,-math.sin(a))) for i,a in enumerate([j*.3927 for j in range(-5,6)])],smooth=True)); 
    P.append(colle(add(arm,'Head',glow,blade((0,-.115,1.61),(0,0,1),.13,.004,.004)),P[0]))
    # fléau de balance dans le dos
    y=.30; w=[tube((-.62,y,1.52),(.62,y,1.52),.012,.012,8),tube((0,y,1.30),(0,y,1.72),.016,.006,8),torus((0,y,1.52),.05,.012,(0,1,0),20,6)]
    for s in(-1,1):
        w+=[tube((s*.62,y,1.52),(s*.62+dx,y+dy,1.10),.003,.003,5) for dx,dy in((.13,0),(-.07,.11),(-.07,-.11))]
        V=[];F=[]
        for j in range(5):
            for i in range(20): a=6.2832*i/20; r=.145*math.sin(1.57*(j+.3)/4.3); V.append((s*.62+math.cos(a)*r,y+math.sin(a)*r,1.10-.055*math.cos(1.57*(j+.3)/4.3)))
        for j in range(4):
            for i in range(20): i2=(i+1)%20; F.append((j*20+i,j*20+i2,j*20+20+i2,j*20+20+i))
        w.append((V,F)); w.append((V,[t[::-1] for t in F]))
    P.append(add(arm,'spine_03',g,*w,smooth=True)); return arm,[b]+P
def othmar():
    arm,b,_=base(keep=()); st=M('Pierre','stone',(.24,.215,.19),muscle='T_Superhero_Male_Normal.png',glow=.55); g=M('Or','gold',(.55,.36,.15),orn=.8); cl=M('Robe','cloth',(.13,.105,.085)); random.seed(8)
    def f(c):
        k=max(0,min(1,(c.z-.8)/.5)); r=1+.30*k*(1 if c.z<1.5 else max(0,1-(c.z-1.5)/.08)); y=.03+(c.y-.03)*(1+.38*k*(1 if c.z<1.5 else 0))
        if abs(c.x)>.22: d=1.38; return Vector((c.x*1.07,.066+(c.y-.066)*d,1.456+(c.z-1.456)*d))
        return Vector((c.x*r,y,c.z))
    shape(b,arm,f); put(b,st); glow=M('Lueur','glow',(1,.72,.35)); P=[mask(b,arm,g,.018,14)]; V=[]; P.append(colle(add(arm,'Head',glow,*[blade((x*.012,-.128,1.668),(x,.42,-.10),.055,.0050,.004,(0,0,1)) for x in(-1,1)]),P[0],.0060)); P.append(add(arm,'Head',g,*[blade((x*.022*k,-.100+.012*k,1.592+.006*k),(x*.10*k,-.18,-1),.17-.028*k,.013,.007) for k in range(4) for x in ((-1,1) if k else (1,))],*[blade((x*(.02+.03*k),-.085+.03*k,1.735+.006*(2-k)),(x*.28*k,.25,1),.10+.03*(2-k),.013,.007) for k in range(3) for x in(-1,1)]))
    def rock(p,r,bone):
        o=bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=p); o=bpy.context.object; bpy.ops.object.transform_apply(location=True)
        for v in o.data.vertices:
            d=(v.co-Vector(p)); v.co=Vector(p)+d*(1+.55*noise.noise(d*2.2/r+Vector(p)*7))
        put(o,st); bind(o,arm,bone); return o
    for p,r,bn in(((0,.26,1.50),.22,'spine_03'),((.20,.22,1.55),.17,'spine_03'),((-.21,.22,1.54),.18,'spine_03'),((.10,.30,1.30),.16,'spine_02'),((-.12,.29,1.28),.16,'spine_02'),((.33,.07,1.53),.12,'upperarm_l'),((-.33,.07,1.53),.12,'upperarm_r'),((.62,.07,1.50),.085,'lowerarm_l'),((-.62,.07,1.50),.085,'lowerarm_r'),((0,.33,1.72),.14,'spine_03'),((.16,.32,1.76),.10,'spine_03')): P.append(rock(p,r,bn))
    P.append(add(arm,'spine_03',g,torus((0,.24,1.62),.42,.022,(0,1,0),40,8,arc=(-.9,3.9)),torus((0,.24,1.62),.50,.012,(0,1,0),40,8,arc=(.2,2.7)),smooth=True)); P.append(skirt(arm,cl,.02,.44,9,.12,7,top=1.02,rt=.24)); P+=plates(b,arm,g,('avantbras','bassin','tibia'),.03,.018); return arm,[b]+P
def vespre():
    arm,b,_=base(keep=()); bl=M('Noir','cloth',(.035,.032,.040),muscle='T_Superhero_Male_Normal.png'); g=M('Or','gold',(.85,.60,.28),orn=.3,scale=1.4); cl=M('Queue','cloth',(.05,.045,.055)); glow=M('Lueur','glow',(1,.8,.45))
    shape(b,arm,lambda c:Vector((c.x*(.86 if abs(c.x)<.2 else 1),.02+(c.y-.02)*.84,c.z)) if abs(c.x)<.2 else Vector((c.x-math.copysign(.028,c.x),.066+(c.y-.066)*.80,1.456+(c.z-1.456)*.80))); put(b,bl); P=[mask(b,arm,g,.012,34)]
    P.append(colle(add(arm,'Head',glow,blade((0,-.112,1.60),(0,0,1),.17,.0035,.004)),P[0])); P.append(add(arm,'Head',g,*[blade((s*.05,.02+.02*k,1.70+.02*k),(s*(.35+.25*k),.55+.3*k,1-.2*k),.30-.05*k,.018,.006,(s,0,0)) for s in(-1,1) for k in range(3)]))
    P+=plates(b,arm,g,('avantbras','tibia','pied'),.010,.006); P+=[pauldron(arm,g,s,.095,2) for s in(-1,1)]
    P.append(skirt(arm,cl,.12,.36,12,.10,8,gap=(.75,5.53),top=1.04,rt=.165,jag=.22)); P.append(add(arm,'spine_03',g,*[blade((s*.05,.10,1.40-.07*k),(s*(1-.12*k),.55,.35-.35*k),.55-.08*k,.020,.005,(0,0,1)) for s in(-1,1) for k in range(4)]))
    h=Vector(bpos(arm,'hand_r',1.4))+Vector((0,-.02,-.03)); P.append(add(arm,'hand_r',g,blade(h+Vector((0,-.10,0)),(0,-1,0),1.75,.020,.009,(0,0,1)),tube(h+Vector((0,.35,0)),h+Vector((0,-.12,0)),.012,.014,8),torus(h+Vector((0,.42,0)),.055,.010,(1,0,0),18,6),name='Arme')); return arm,[b]+P
def tanhel():
    arm,b,_=base(keep=()); g=M('Or','gold',GOLD,orn=.7); iv=M('Robe','cloth',(.70,.66,.58)); ck=M('Bure','cloth',(.42,.33,.20)); glow=M('Lueur','glow',(1,.85,.55)); sk=M('Peau','ivory',(.72,.66,.56),muscle='T_Superhero_Male_Normal.png'); put(b,sk); oreilles(b); hd=hood(b,arm,iv); P=[mask(b,arm,g,.012,30),hd]
    P.append(put(region_shell(b,arm,('spine_01','spine_02','spine_03','clavicle_l','clavicle_r','upperarm_l','upperarm_r','lowerarm_l','lowerarm_r','pelvis','neck_01'),.022,'Tunique',.4,.008,14,lambda c:c.z<1.575 and abs(c.x)<.62),iv)); P.append(skirt(arm,iv,-.06,.55,21,.12,13,rt=.20)); P.append(cape(arm,ck,.27,.62,-.06,22)); P+=[sleeve(arm,iv,s,.07,.21,.12) for s in(-1,1)]
    P+=plates(b,arm,g,('bassin',),.040,.012); P+=[pauldron(arm,g,s,.15,3,(0,0,.02)) for s in(-1,1)]
    P.append(lathe('Etole',arm,g,[(1.50,.12,.115,0,.0),(1.44,.20,.15,0,.0),(1.38,.215,.165,0,.0)],36,1,0,'spine_03',thick=.012))
    ha=[torus((0,.16,1.70),R,r,(0,1,0),72,6) for R,r in((.34,.012),(.40,.005),(.55,.008))]+[blade((math.sin(a)*.40,.16,1.70+math.cos(a)*.40),(math.sin(a),0,math.cos(a)),.16+.20*(i%3==0),.018,.006,(math.cos(a),0,-math.sin(a))) for i,a in enumerate([j*.2618 for j in range(24)])]
    P.append(add(arm,'spine_03',g,*ha,smooth=False)); P.append(colle(add(arm,'Head',glow,*[blade((x*.016,-.118,1.664),(x,.30,.34),.036,.0042,.004,(0,0,1)) for x in(-1,1)],blade((0,-.121,1.690),(0,.25,1),.055,.0032,.004)),P[0],.0060))
    P.append(add(arm,'spine_03',g,*[blade((s*.10,.20,1.46-.05*k),(s*(1-.10*k),.35,.75-.45*k),1.05-.14*k,.055,.010,(0,0,1),curve=.12) for s in(-1,1) for k in range(4)])); return arm,[b]+P
def sentinelle():
    arm,b,_=base(keep=()); d=M('Acier','iron',(.16,.145,.135),orn=.4); g=M('Or','gold',(.70,.46,.19)); u=M('Maille','iron',(.05,.048,.052),scale=3,muscle='T_Superhero_Male_Normal.png'); glow=M('Lueur','glow',(1,.75,.35)); cl=M('Toile','cloth',(.30,.26,.21)); deci(b,.42); P=plates(b,arm,d,('torse','avantbras','tibia','cuisse','bassin','pied'),.020,.010); cutbody(b,lambda c:c.z<1.60); put(b,u)
    b2=base(keep=())  # tête pour le casque
    a2,bb,_=b2; oreilles(bb); put(bb,u); hlm=put(region_shell(bb,arm,('Head',),.022,'Casque',.5,.008,22,lambda c:c.z>1.575),d); bpy.data.objects.remove(bb); bpy.data.objects.remove(a2)
    for e in list(bpy.data.objects):
        if e.name.startswith('Eyes'): bpy.data.objects.remove(e)
    P.append(hlm); P.append(add(arm,'Head',glow,blade((0,-.128,1.62),(0,0,1),.10,.006,.005),blade((-.055,-.118,1.672),(1,0,0),.11,.006,.005,(0,0,1)))); P.append(add(arm,'Head',g,blade((0,.02,1.79),(0,.45,1),.20,.05,.008,(0,1,0)),torus((0,.0,1.60),.118,.010,(0,0,1),24,6)))
    P+=[pauldron(arm,g if s>0 else d,s,.125,2) for s in(-1,1)]; P.append(skirt(arm,cl,.50,.29,3,.09,7,gap=(.62,5.66),jag=.10,rt=.215))
    h=Vector(bpos(arm,'hand_r',1.4))+Vector((0,-.02,-.03)); P.append(add(arm,'hand_r',g,tube(h+Vector((0,.55,0)),h+Vector((0,-.75,0)),.014,.014,7),blade(h+Vector((0,-.74,0)),(0,-1,0),.48,.055,.012,(0,0,1)),blade(h+Vector((0,-.72,.0)),(0,-.5,1),.18,.03,.01,(0,1,0)),name='Arme'))
    for o in P: 
        if len(o.data.polygons)>900: deci(o,.5)
    return arm,[b]+P
def colosse():
    arm,b,_=base(keep=()); st=M('Pierre','stone',(.13,.12,.125),muscle='T_Superhero_Male_Normal.png',glow=1.0,scale=.8); g=M('Or','gold',(.45,.30,.13)); random.seed(31); deci(b,.6)
    def f(c):
        if abs(c.x)>.2: return Vector((c.x*1.06,.066+(c.y-.066)*1.75,1.456+(c.z-1.456)*1.75))
        k=max(0,min(1,(c.z-.85)/.4)); return Vector((c.x*(1+.42*k*(c.z<1.52)),.03+(c.y-.03)*(1.1+.5*k*(c.z<1.52)),c.z-(.05 if c.z>1.55 else 0)))
    shape(b,arm,f)
    for v in b.data.vertices: v.co+=v.normal*.035*noise.noise(v.co*9)
    put(b,st); P=[]; cr=[]
    for bn,p,d,l,r in [('spine_03',(random.uniform(-.24,.24),.18,random.uniform(1.25,1.55)),(random.uniform(-.8,.8),1,random.uniform(.2,1.2)),random.uniform(.2,.45),random.uniform(.05,.10)) for _ in range(16)]+[(f'upperarm_{S}',(s*random.uniform(.24,.36),.07,1.54),(s*.6,random.uniform(-.3,.5),1),random.uniform(.15,.34),.07) for S,s in(('l',1),('r',-1)) for _ in range(4)]+[(f'lowerarm_{S}',(s*random.uniform(.5,.68),.07,1.53),(s*.5,.3,1),.18,.05) for S,s in(('l',1),('r',-1)) for _ in range(3)]+[('Head',(random.uniform(-.06,.06),0,1.72),(random.uniform(-.7,.7),.3,1),.14,.035) for _ in range(5)]: P.append(add(arm,bn,st,crystal(p,d,l,r)))
    P.append(add(arm,'spine_03',g,torus((0,.02,1.33),.30,.03,(0,0,1),28,8),smooth=True)); return arm,[b]+P
def soldat():
    arm,b,_=base(keep=()); un=M('Treillis','cloth',(.085,.095,.07),scale=2.2); kv=M('Gilet','cloth',(.055,.058,.05),scale=3); sk=M('Peau','skin',(.55,.36,.26),muscle='T_Superhero_Male_Normal.png'); bt=M('Cuir','cloth',(.03,.026,.022),scale=2); mt=M('Metal','iron',(.03,.031,.033)); vz=M('Visiere','iron',(.02,.02,.022))
    shape(b,arm,lambda c:Vector((c.x*(.93 if abs(c.x)<.2 else 1),c.y*.93,c.z))); deci(b,.5)
    P=[put(region_shell(b,arm,('spine_01','spine_02','spine_03','clavicle_l','clavicle_r','upperarm_l','upperarm_r','lowerarm_l','lowerarm_r','neck_01'),.024,'Veste',.4,0,12,lambda c:c.z<1.545 and abs(c.x)<.69 and c.z>.96),un),put(region_shell(b,arm,('pelvis','thigh_l','thigh_r','calf_l','calf_r','spine_01'),.032,'Pantalon',.4,0,14,lambda c:c.z<1.05 and c.z>.17),un)]
    P+=[put(region_shell(b,arm,(f'calf_{S}',f'foot_{S}',f'ball_{S}'),.016,'Botte',.5,0,8,lambda c:c.z<.27),bt) for S in 'lr']; P+=plates(b,arm,kv,('torse','ventre'),.036,.02)
    P.append(put(region_shell(b,arm,('Head',),.042,'Casque',.5,.008,45,lambda c:c.z>1.695 or (c.y>.01 and c.z>1.635)),kv)); P.append(put(region_shell(b,arm,('Head',),.020,'Lunettes',.5,.006,10,lambda c:c.y<-.02 and c.z>1.645 and c.z<1.70),vz)); P.append(put(region_shell(b,arm,('Head',),.014,'Foulard',.4,0,10,lambda c:c.y<.06 and c.z<1.652),bt))
    pk=[]
    for x,y,z,sx,sy,sz in((-.10,-.155,1.10,.036,.022,.05),(0,-.165,1.10,.036,.022,.05),(.10,-.155,1.10,.036,.022,.05),(0,.19,1.30,.12,.065,.17)):
        V=[(x+a*sx*(1-.12*(d>0)),y+c*sy*(1-.2*(d>0)),z+d*sz) for a in(-1,1) for c in(-1,1) for d in(-1,1)]; pk.append((V,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]))
    o=add(arm,'spine_02',kv,*pk); sel(o); m=o.modifiers.new('B','BEVEL'); m.width=.012; m.segments=2
    while o.modifiers[0].name!='B': bpy.ops.object.modifier_move_up(modifier='B')
    bpy.ops.object.modifier_apply(modifier='B'); P.append(o)
    h=Vector(bpos(arm,'hand_r',1.35))+Vector((0,-.03,-.035)); F0=Vector((0,-1,0)); U=Vector((0,0,1))
    def boxp(c,s): V=[(c[0]+a*s[0],c[1]+e*s[1],c[2]+d*s[2]) for a in(-1,1) for e in(-1,1) for d in(-1,1)]; return V,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
    P.append(add(arm,'hand_r',mt,boxp(h+Vector((0,-.09,.055)),(.018,.17,.032)),tube(h+Vector((0,-.25,.06)),h+Vector((0,-.52,.06)),.011,.010,8),tube(h+Vector((0,-.50,.06)),h+Vector((0,-.57,.06)),.016,.016,8),boxp(h+Vector((0,.18,.04)),(.014,.10,.035)),boxp(h+Vector((0,-.13,-.03)),(.012,.028,.075)),boxp(h+Vector((0,-.05,.105)),(.012,.06,.016)),name='Arme'))
    for v in P[-1].data.vertices: q=v.co-h; v.co=h+Vector((q.y,-q.z,-q.x))   # canon dans l'axe du bras, dessus côté pouce
    
    cutbody(b,lambda c:c.z>1.52 or abs(c.x)>.67); put(b,sk); return arm,[b]+P
ALL=dict(korvane=korvane,iskara=iskara,othmar=othmar,vespre=vespre,tanhel=tanhel,sentinelle=sentinelle,colosse=colosse,soldat=soldat)
def finish(arm,objs,name,size=1024,look=False,cam=None):
    for o in list(bpy.data.objects):
        if o.type=='MESH' and o not in objs: bpy.data.objects.remove(o)
    for o in objs:   # UV d'origine gardées pour la carte de muscles, balancement d'étoffe en couleur de sommet
        me=o.data
        if not me.uv_layers: me.uv_layers.new(name='UVMap')
        me.uv_layers[0].name='UVold'; c=me.color_attributes.new('Col','BYTE_COLOR','POINT') if 'Col' not in me.color_attributes else me.color_attributes['Col']
        sw=1 if o.name.startswith('Cape') else (.7 if o.name.startswith('Jupe') else 0)
        for i,v in enumerate(me.vertices):
            k=sw*max(0,min(1,((1.35 if sw==1 else .95)-v.co.z)/1.2)); c.data[i].color=(k,0,0,1)
    o=join(objs,name.capitalize()); skin(o,arm)
    # même nom de modificateur unique
    mods=[m for m in o.modifiers if m.type=='ARMATURE']; [o.modifiers.remove(m) for m in mods[1:]]
    o.data.uv_layers.new(name='UVMap'); o.data.uv_layers.active=o.data.uv_layers['UVMap']; o.data.uv_layers['UVMap'].active_render=True
    sel(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.1,island_margin=.003); bpy.ops.object.mode_set(mode='OBJECT')
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.to_mesh(o.data); bm.free()
    print('TRIS',name,sum(len(p.vertices)-2 for p in o.data.polygons))
    if look: preview(WORK+name+'.png',*(cam or ((0,0,1.0),(1.5,-3.6,1.25),46,(560,760),16))); return
    K=[s.material.name for s in o.material_slots]; nI=image('n',size,col=(.5,.5,1,1)); bake(o,'NORMAL',nI,2,8); save(nI,name+'_n.png')
    aI=image('a',size,data=False); emit_bake(o,{k:INFO[k][0] for k in K},aI); rI=image('r',size); emit_bake(o,{k:INFO[k][1] for k in K},rI); mI=image('mt',size); emit_bake(o,{k:INFO[k][2] for k in K},mI); eI=image('e',size); emit_bake(o,{k:INFO[k][3] for k in K},eI); oI=image('o',size); bake(o,'AO',oI,12,4)
    save(pack(eI,rI,oI,'m',size),name+'_m.png')
    import numpy as np
    A=np.empty(size*size*4,np.float32); aI.pixels.foreach_get(A); Q=np.empty_like(A); mI.pixels.foreach_get(Q); A[3::4]=.02+.98*Q[0::4]; fi=bpy.data.images.new('fa',size,size,alpha=True); fi.alpha_mode='CHANNEL_PACKED'; fi.pixels.foreach_set(A); fi.filepath_raw=OUT+name+'_a.png'; fi.file_format='PNG'; fi.save()
    me=o.data; me.uv_layers.remove(me.uv_layers['UVold']); u2=me.uv_layers.new(name='R1'); u3=me.uv_layers.new(name='R2')
    for p in me.polygons:
        c=CLASSE[K[p.material_index]]*10
        for li in p.loop_indices: v=me.vertices[me.loops[li].vertex_index].co; u2.data[li].uv=(v.x,v.z); u3.data[li].uv=(v.y,c)
    me.uv_layers.active=me.uv_layers['UVMap']; me.uv_layers['UVMap'].active_render=True; o.data.materials.clear(); a,_,_=mat_nodes('Corps'); o.data.materials.append(a)
    for p in o.data.polygons: p.material_index=0
    sel(o,arm); bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',export_format='GLB',use_selection=True,export_animations=False,export_materials='PLACEHOLDER',export_tangents=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True)
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; look='--look' in a
    for k in [x for x in a if not x.startswith('-')] or ALL:
        reset(); INFO.clear(); random.seed(5); arm,objs=ALL[k](); finish(arm,objs,k,2048,look)
