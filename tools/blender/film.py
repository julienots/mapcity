"""Prologue « Le Procès », calculé image par image. blender -b -P film.py -- <plan> [--test]"""
import sys,os,math,random; sys.path.insert(0,'/home/user/umna/tools/blender')
import umna; from umna import *
A=sys.argv[sys.argv.index('--')+1:]; PLAN=A[0]; TEST='--test' in A; FPS=12; ASS='/home/user/umna/game/assets/'; SORTIE='/opt/src/film/'
DUR=dict(vide=7.6,proces=9.0,iskara=1.9,othmar=2.1,vespre=3.0,tanhel=5.2,coeur=6.8,prison=7.6,pensee=9.0,icone=.1)[PLAN]; NF=int(DUR*FPS)
src=open('/home/user/umna/tools/blender/anims.py').read().split('\n'); POSEUR='\n'.join(src[4:41])
class Marionnette:
    def __init__(s,arm):
        s.g=dict(globals()); s.g.update(arm=arm,PB=arm.pose.bones,REST={b.name:b.matrix_local.copy() for b in arm.data.bones},LAST={},FPS=FPS); exec(POSEUR,s.g)
    def cle(s,p,f): s.g['key'](p,f)
def mm(a,**k): return {**a,**k}
CR=dict(tors=(0,-.05,1),ch=(0,-.10,1),nk=(0,-.75,1),hd=(.75,0,0),ua=(1,.12,.30),la=(1,-.02,.42),ha=(1,-.1,-.4),fi=.55,th=(.05,-.04,-1),ca=(.02,.18,-1),ft=(.06,-.45,-1))
CL=mm(CR,nk=(0,.15,1),hd=(-.05,0,0),ch=(0,.18,1)); DO=mm(CR,nk=(0,.55,1),hd=(-.65,0,0),ch=(0,.55,1),tors=(0,.12,1),fi=1.1,th=(.10,.10,-1))
FL=dict(tors=(0,-.04,1),ch=(0,.16,1),nk=(0,-.10,1),ua=(.62,.06,-.8),la=(.42,-.38,-.82),ha=(.30,-.45,-.8),fi=.22,roll=.5,thl=(.10,-.28,-1),cal=(.05,.42,-.9),thr=(.08,.10,-1),car=(.03,.42,-1),ft=(.08,-.62,-1),pel=(0,0,0))
ID=dict(tors=(0,.0,1),ch=(0,.12,1),nk=(0,-.10,1),hd=(.10,0,0),ua=(.36,.06,-1),la=(.20,-.22,-1),ha=(.14,-.22,-1),fi=.5,th=(.10,-.03,-1),ca=(.04,.10,-1))
JG=mm(ID,uar=(.30,-.9,.05),lar=(.05,-1,.18),har=(0,-1,.1),fir=.25)
sc=None
def heros(emi=9.0,yeux=0.0):
    global sc
    arm,body,eyes,sharp,m,ms,crack,cs=umna.build(low=False); sc=bpy.context.scene
    e,nt,b=mat_nodes('Oeil'); b.inputs['Base Color'].default_value=(0,0,0,1); b.inputs['Emission Color'].default_value=(1,.97,.93,1); b.inputs['Emission Strength'].default_value=yeux; eyes.data.materials.clear(); eyes.data.materials.append(e)
    for c_ in range(umna.PLIS): # la cape ondule en apesanteur
        for j in range(umna.ETAGES):
            pb=arm.pose.bones[f'cape_{c_}_{j}']; pb.rotation_mode='XYZ'
            for k_,am in((0,.09),(2,.05)):
                f_=pb.driver_add('rotation_euler',k_).driver; f_.expression=f'{am*(1+j*.35):.3f}*sin(frame*{.11+.013*c_:.3f}-{j*.8+c_*.9+k_*1.7:.2f})'
    B=[x.node_tree.nodes['Principled BSDF'] for x in (m,ms)]
    for x in B: x.inputs['Emission Strength'].default_value=emi
    s=body.modifiers.new('sub','SUBSURF'); s.levels=1; s.render_levels=1
    try: bpy.context.view_layer.objects.active=body; bpy.ops.object.modifier_move_to_index(modifier='sub',index=0)
    except Exception as ex: print(ex)
    return arm,b.inputs['Emission Strength'],[x.inputs['Emission Strength'] for x in B]
def anime(sock,*c):
    for t,v in c: sock.default_value=v; sock.keyframe_insert('default_value',frame=t*FPS)
def importe(f):
    o=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f); return [x for x in bpy.data.objects if x not in o]
def juge(n,loc=(0,0,0),rz=0,e=1.0,glow=5.0):
    fr=importe(ASS+f'chars/{n}.glb'); arm=[o for o in fr if o.type=='ARMATURE'][0]
    m,nt,b=mat_nodes('J_'+n); q=N(nt)
    def tx(s,nc):
        t=q.add('ShaderNodeTexImage'); t.image=bpy.data.images.load(ASS+f'chars/{n}_{s}.png'); 
        if nc: t.image.colorspace_settings.name='Non-Color'
        return t.outputs[0]
    al=tx('a',0); q.link(al,b.inputs['Base Color']); nm=q.add('ShaderNodeNormalMap'); q.link(tx('n',1),nm.inputs[1]); q.link(nm.outputs[0],b.inputs['Normal']); sp=q.add('ShaderNodeSeparateColor'); q.link(tx('m',1),sp.inputs[0]); q.link(sp.outputs[1],b.inputs['Roughness']); b.inputs['Metallic'].default_value=.35
    b.inputs['Emission Color'].default_value=(1,.56,.16,1); q.link(q.math('MULTIPLY',sp.outputs[0],glow),b.inputs['Emission Strength'])
    for o in fr:
        if o.type=='MESH': o.data.materials.clear(); o.data.materials.append(m)
        if o.type=='MESH' and 'yeux' in o.name.lower(): o.data.materials.clear(); y,_,by=mat_nodes('Yj'); by.inputs['Emission Color'].default_value=(1,.8,.45,1); by.inputs['Emission Strength'].default_value=12; o.data.materials.append(y)
    r=bpy.data.objects.new('r',None); sc.collection.objects.link(r); 
    for o in fr:
        if o.parent is None: o.parent=r
    r.location=loc; r.rotation_euler=(0,0,rz); r.scale=(e,)*3; return arm,r
def lum(loc,vers,e,col,t=1.0,typ='AREA'):
    l=bpy.data.lights.new('l',typ); l.energy=e; l.color=col
    if typ=='AREA': l.size=t
    else: l.shadow_soft_size=t
    o=bpy.data.objects.new('l',l); sc.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(vers)-Vector(loc)).to_track_quat('-Z','Y').to_euler(); return o,l
def etoiles(neb=(.35,.02,.02),neb2=(.02,.03,.08),f=1.0,dens=1.0):
    w=bpy.data.worlds.new('W'); sc.world=w; w.use_nodes=True; nt=w.node_tree; n=N(nt); bg=nt.nodes['Background']; g=n.add('ShaderNodeTexCoord').outputs['Generated']
    s=None
    for sc_,th,k in ((180,.045,2.2),(70,.022,6.0),(340,.06,.9)):
        v=n.voro(sc_,'F1',g); d=n.ramp(v.outputs[0],[(0,(1,1,1)),(th,(0,0,0))]); sp=n.add('ShaderNodeSeparateColor'); n.link(v.outputs['Color'],sp.inputs[0]); a=n.math('MULTIPLY',n.math('MULTIPLY',d,n.math('POWER',sp.outputs[0],5)),k*dens); s=a if s is None else n.math('ADD',s,a)
    no=n.noise(1.7,9,.62,g,.6).outputs[0]; no2=n.noise(2.6,9,.6,g,1.2).outputs[0]
    a=n.ramp(no,[(.46,(0,0,0)),(.62,tuple(x*.18*f for x in neb)),(.78,tuple(x*f for x in neb))]); b=n.ramp(no2,[(.42,(0,0,0)),(.75,tuple(x*f for x in neb2))])
    ad=n.add('ShaderNodeVectorMath',operation='ADD'); n.link(a,ad.inputs[0]); n.link(b,ad.inputs[1]); ad2=n.add('ShaderNodeVectorMath',operation='ADD'); n.link(ad.outputs[0],ad2.inputs[0]); n.link(s,ad2.inputs[1]); n.link(ad2.outputs[0],bg.inputs[0]); bg.inputs[1].default_value=1
def cam(cles,foc,dof=None,fst=2.0):
    c=bpy.data.cameras.new('c'); o=bpy.data.objects.new('c',c); sc.collection.objects.link(o); sc.camera=o; c.clip_end=4000; c.clip_start=.01; n=len(cles)
    P=max(1,NF-1)
    for f in range(NF):
        u=f/P*(n-1); i=min(int(u),n-2); t=u-i; 
        if n==2: t=t*t*(3-2*t)*.6+t*.4
        a=[Vector(cles[i][k]).lerp(Vector(cles[i+1][k]),t) for k in (0,1)]; bruit=Vector((math.sin(f*.21),math.sin(f*.17+2),math.sin(f*.13+4)))*.0028*(a[1]-a[0]).length
        o.location=a[0]; q=(a[1]+bruit-a[0]).to_track_quat('-Z','Y'); o.rotation_mode='QUATERNION'; o.rotation_quaternion=q; o.keyframe_insert('location',frame=f); o.keyframe_insert('rotation_quaternion',frame=f); c.lens=foc[0]+(foc[1]-foc[0])*u/(n-1); c.keyframe_insert('lens',frame=f)
        if dof: c.dof.focus_distance=(Vector(dof)-a[0]).length; c.dof.keyframe_insert('focus_distance',frame=f)
    if dof: c.dof.use_dof=True; c.dof.aperture_fstop=fst
def emis(n,col,f):
    m,nt,b=mat_nodes(n); b.inputs['Base Color'].default_value=(0,0,0,1); b.inputs['Emission Color'].default_value=(*col,1); b.inputs['Emission Strength'].default_value=f; return m,b
def fils(c,m,r=.006): # liens de lumière : du poignet vers le lointain
    for a,b in c:
        a=Vector(a); b=Vector(b); d=b-a; bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=d.length,vertices=8,location=(a+b)/2,rotation=d.to_track_quat('Z','Y').to_euler()); bpy.context.object.data.materials.append(m)
        for k in range(int(d.length/.11)):
            if k>70: break
            bpy.ops.mesh.primitive_torus_add(major_radius=.045,minor_radius=.009,major_segments=14,minor_segments=6,location=a+d.normalized()*(.05+.11*k),rotation=(d.to_track_quat('X','Y')@Quaternion((1,0,0),k*1.57)).to_euler()); bpy.context.object.data.materials.append(m); bpy.context.object.scale=(1.35,.8,1)
def poussiere(n,R,m,c=(0,0,1),v=(0,0,.1),t=.004):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1); me=bpy.context.object.data; me.materials.append(m); bpy.data.objects.remove(bpy.context.object)
    for i in range(n):
        o=bpy.data.objects.new('p',me); sc.collection.objects.link(o); p=Vector([random.uniform(-1,1)*R for _ in range(3)])+Vector(c); s=t*random.uniform(.4,1.8); o.scale=(s,s,s); o.location=p; o.keyframe_insert('location',frame=0); o.location=p+Vector(v)*DUR*random.uniform(.4,1.6)+Vector([random.uniform(-.1,.1) for _ in range(3)]); o.keyframe_insert('location',frame=NF)
def glb(f,loc,rz=0,e=1.0):
    fr=importe(ASS+f'decor/{f}.glb'); r=bpy.data.objects.new('r',None); sc.collection.objects.link(r)
    for o in fr:
        if o.parent is None: o.parent=r
    r.location=loc; r.rotation_euler=(0,0,rz); r.scale=(e,)*3 if not isinstance(e,tuple) else e; return r,fr
def trou(c,R,vers): # trou noir : sphère d'encre, disque d'accrétion, anneau de lumière courbée
    noir,_,b=mat_nodes('Noir'); b.inputs['Base Color'].default_value=(0,0,0,1); b.inputs['Specular IOR Level'].default_value=0; bpy.ops.mesh.primitive_uv_sphere_add(radius=R,location=c,segments=64,ring_count=32); bpy.context.object.data.materials.append(noir)
    def disque(nom,r0,r1,rot,force,serre,fl):
        V=[];F=[];K=160;Q=10
        for i in range(K):
            for j in range(Q+1): a=6.28318*i/K; r=r0+(r1-r0)*j/Q; V.append((math.cos(a)*r,math.sin(a)*r,0))
        for i in range(K):
            for j in range(Q): i2=(i+1)%K; F.append((i*(Q+1)+j,i2*(Q+1)+j,i2*(Q+1)+j+1,i*(Q+1)+j+1))
        o=new_mesh(nom,V,F,smooth=True); o.location=c; o.rotation_mode='QUATERNION'; o.rotation_quaternion=rot; m=bpy.data.materials.new(nom); m.use_nodes=True; nt=m.node_tree; n=N(nt); nt.nodes.clear(); out=n.add('ShaderNodeOutputMaterial'); em=n.add('ShaderNodeEmission'); tr=n.add('ShaderNodeBsdfTransparent'); ad=n.add('ShaderNodeAddShader'); n.link(em.outputs[0],ad.inputs[0]); n.link(tr.outputs[0],ad.inputs[1]); n.link(ad.outputs[0],out.inputs[0])
        g=n.add('ShaderNodeTexCoord').outputs['Object']; ln=n.add('ShaderNodeVectorMath',operation='LENGTH'); n.link(g,ln.inputs[0]); r=n.math('DIVIDE',n.math('SUBTRACT',ln.outputs['Value'],r0),r1-r0); sx=n.add('ShaderNodeSeparateXYZ'); n.link(g,sx.inputs[0]); an=n.math('ARCTAN2',sx.outputs[1],sx.outputs[0]); cb=n.add('ShaderNodeCombineXYZ'); tw=n.math('ADD',an,n.math('MULTIPLY',r,2.4)); val=n.add('ShaderNodeValue').outputs[0]; val.default_value=0; val.keyframe_insert('default_value',frame=0); val.default_value=.5; val.keyframe_insert('default_value',frame=NF); tw=n.math('ADD',tw,val)
        n.link(n.math('MULTIPLY',n.math('COSINE',tw),1.1),cb.inputs[0]); n.link(n.math('MULTIPLY',n.math('SINE',tw),1.1),cb.inputs[1]); n.link(n.math('MULTIPLY',r,serre),cb.inputs[2]); no=n.noise(1.6,8,.62,cb.outputs[0]).outputs[0]
        pr=n.ramp(r,[(0,(0,0,0)),(.05,(1,1,1)),(.28,(.42,.42,.42)),(1,(0,0,0))]); band=n.ramp(no,[(.34,(.03,.03,.03)),(.66,(1,1,1))]); dop=n.math('ADD',1.0,n.math('MULTIPLY',n.math('COSINE',n.math('ADD',an,fl)),.55)); fo=n.math('MULTIPLY',n.math('MULTIPLY',n.math('MULTIPLY',pr,band),dop),force); n.link(fo,em.inputs[1]); n.link(n.ramp(r,[(0,(1,.80,.60)),(.18,(1,.38,.12)),(.6,(.75,.07,.025)),(1,(.2,.01,.01))]),em.inputs[0]); o.data.materials.append(m)
    disque('Disque',R*1.35,R*4.6,Quaternion((1,0,0),math.radians(9))@Quaternion((0,1,0),math.radians(-7)),13,9,0.4); q=(Vector(vers)-Vector(c)).to_track_quat('Z','Y'); disque('Arc',R*1.04,R*1.75,q,8,3,2.2)
def rendu():
    s=sc; s.render.engine='CYCLES'; s.cycles.device='CPU'; s.cycles.samples=14 if TEST else 14; s.cycles.use_adaptive_sampling=True; s.cycles.adaptive_threshold=.07; s.cycles.use_denoising=True; s.cycles.denoiser='OPENIMAGEDENOISE'; s.cycles.max_bounces=5; s.cycles.diffuse_bounces=2; s.cycles.glossy_bounces=3; s.cycles.caustics_reflective=False; s.cycles.caustics_refractive=False; s.cycles.sample_clamp_indirect=4; s.render.use_persistent_data=True
    s.render.resolution_x,s.render.resolution_y=(640,268) if TEST else (1120,468); s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Base Contrast'; s.render.fps=FPS; s.frame_start=0; s.frame_end=NF-1; s.frame_step=int(os.environ.get('PAS','1')); s.render.image_settings.file_format='PNG'
    
    if PLAN=='icone': s.render.resolution_x=s.render.resolution_y=864; s.cycles.samples=30
    d=SORTIE+PLAN+('_t/' if TEST else '/'); os.makedirs(d,exist_ok=True); s.render.use_overwrite=False
    if TEST:
        for u in (.08,.5,.95): s.frame_set(int(u*(NF-1))); s.render.filepath=d+f'{int(u*100):03d}'; s.render.use_overwrite=True; bpy.ops.render.render(write_still=True)
    else: s.render.filepath=d+'####'; bpy.ops.render.render(animation=True)
random.seed(7)
if PLAN=='vide':
    arm,yx,em=heros(3,0); M=Marionnette(arm)
    for t,p in ((0,FL),(3,mm(FL,nk=(0,-.45,1),hd=(.35,0,0))),(5.0,mm(FL,nk=(0,.0,1),hd=(0,0,0),ch=(0,.24,1))),(7.6,mm(FL,nk=(0,.05,1),pel=(0,0,.04)))): M.cle(p,t*FPS)
    etoiles((.30,.012,.012),(.012,.016,.045),.9,.7); anime(yx,(0,0),(4.2,0),(4.7,26),(5.1,14),(7.6,17)); [anime(e,(0,.4),(4.0,1.0),(4.9,14),(7.6,9)) for e in em]
    lum((2.2,2.4,3.2),(0,0,1.4),420,(1,.22,.12),1.2); lum((-2.6,1.6,2.0),(0,0,1.4),260,(.55,.68,1),1.0); lum((0,-3,.2),(0,0,1.5),16,(1,.5,.4),2); poussiere(260,2.2,emis('Br',(1,.25,.1),5)[0],(0,.3,1.4),(0,0,.10),.0035)
    cam([((.9,-5.2,.45),(0,0,1.15)),((.45,-2.2,1.34),(0,0,1.60)),((.10,-1.02,1.68),(0,-.02,1.745))],(38,56))
elif PLAN=='icone':
    arm,yx,em=heros(9,17); M=Marionnette(arm); M.cle(mm(FL,nk=(0,.02,1),hd=(.10,0,0)),0); etoiles((.22,.008,.006),(.05,.006,.006),.5,.0)
    lum((1.6,1.6,2.6),(0,0,1.6),420,(1,.16,.07),1.0); lum((-1.9,1.2,2.2),(0,0,1.6),260,(1,.34,.16),.8); lum((-1.2,-2.0,2.4),(0,0,1.62),70,(.62,.75,1),1.2); lum((0,-1.6,.6),(0,0,1.6),26,(1,.25,.14),1.2)
    cam([((.16,-1.9,1.56),(0,0,1.775)),((.16,-1.9,1.56),(0,0,1.775))],(112,112))
elif PLAN in('proces','coeur'):
    arm,yx,em=heros(9,14); M=Marionnette(arm); or_,ob=emis('Or',(1,.42,.09),2.2); etoiles((.16,.05,.015),(.02,.025,.05),.7,.6)
    if PLAN=='proces':
        for t,p in ((0,CR),(3.5,mm(CR,nk=(0,-.45,1),hd=(.35,0,0))),(6,CL),(9,mm(CL,ch=(0,.22,1)))): M.cle(p,t*FPS)
        for i,(n,e) in enumerate((('iskara',3.3),('othmar',3.1),('tanhel',4.3),('vespre',3.2),('korvane',3.0))):
            a=math.radians((-62,-32,0,32,62)[i]); d=7.4 if n!='tanhel' else 8.2; ar,r=juge(n,(math.sin(a)*d,-math.cos(a)*d,-2.2),math.pi-(-a) if False else math.pi+a,e,7); J=Marionnette(ar); J.cle(ID,0); J.cle(mm(ID,ch=(0,.18,1),pel=(0,0,.01)),4*FPS); J.cle(ID,9*FPS)
            lum((math.sin(a)*(d+2.5),-math.cos(a)*(d+2.5),7),(math.sin(a)*d,-math.cos(a)*d,3),1500,(1,.66,.30),2.0); lum((math.sin(a)*(d-3.2),-math.cos(a)*(d-3.2),-1.0),(math.sin(a)*d,-math.cos(a)*d,2.5),240,(1,.62,.30),1.6)
        bpy.ops.mesh.primitive_cylinder_add(radius=11,depth=.3,location=(0,-1,-2.4),vertices=96); fl,nt,b=mat_nodes('Sol'); n=N(nt); co=n.add('ShaderNodeTexCoord').outputs['Object']; b.inputs['Base Color'].default_value=(.015,.013,.012,1); n.link(n.ramp(n.noise(3,6,vec=co).outputs[0],[(.3,(.08,)*3),(.7,(.32,)*3)]),b.inputs['Roughness']); bpy.context.object.data.materials.append(fl)
        for R,r in ((10.2,.05),(6.2,.03),(3.0,.03)): bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=128,location=(0,-1,-2.24)); bpy.context.object.data.materials.append(or_)
        lum((0,2.6,3.6),(0,0,1.3),520,(1,.35,.2),1.0); lum((-2.4,1.0,1.2),(0,0,1.2),130,(.6,.72,1),.8)
        cam([((2.4,5.2,-1.5),(-.2,-2.5,2.5)),((1.5,4.4,-.4),(-.1,-4.0,3.1)),((.75,3.7,.5),(0,-6,3.6))],(22,27))
    else:
        for t,p in ((0,CL),(1.0,mm(CL,ch=(0,.25,1))),(1.7,DO),(2.6,mm(DO,pel=(0,-.03,.03))),(3.6,DO),(5.0,mm(CR,nk=(0,-.55,1))),(6.8,CR)): M.cle(p,t*FPS)
        anime(yx,(0,14),(1.6,30),(3.4,24),(5.2,0)); [anime(e,(0,9),(1.6,26),(3.0,20),(5.6,0.0)) for e in em]
        r,fr=glb('coeur',(0,-.12,1.32),0,.085); hm,nt,b=mat_nodes('Coeur'); n=N(nt); fz=n.add('ShaderNodeLayerWeight'); fz.inputs[0].default_value=.4; b.inputs['Base Color'].default_value=(.02,.004,.004,1); b.inputs['Roughness'].default_value=.12; b.inputs['Emission Color'].default_value=(1,.05,.02,1); n.link(n.math('ADD',n.math('MULTIPLY',n.math('POWER',fz.outputs[1],2.0),2.6),n.math('MULTIPLY',n.ramp(n.noise(5,4).outputs[0],[(.52,(0,0,0)),(.60,(1,1,1))]),1.1)),b.inputs['Emission Strength'])
        for o in fr:
            if o.type=='MESH': o.data.materials.clear(); o.data.materials.append(hm)
        for t,p,s in ((0,(0,-.10,1.30),.02),(1.5,(0,-.12,1.31),.03),(2.3,(0,-.42,1.36),.10),(4.2,(.02,-.80,1.42),.115),(6.8,(.05,-1.30,1.62),.12)): r.location=p; r.scale=(s,)*3; r.rotation_euler=(0,0,t*.5); [r.keyframe_insert(k,frame=t*FPS) for k in('location','scale','rotation_euler')]
        o,l=lum((0,-.5,1.36),(0,0,1.3),0,(1,.09,.04),.12,'POINT'); 
        for t,e,p in ((0,0,-.3),(1.5,4,-.35),(2.3,46,-.55),(4.2,30,-.92),(6.8,26,-1.4)): l.energy=e; l.keyframe_insert('energy',frame=t*FPS); o.location.y=p; o.keyframe_insert('location',frame=t*FPS)
        lum((1.8,2.4,3.0),(0,0,1.3),330,(1,.62,.32),1.2); lum((-2.2,1.6,1.6),(0,0,1.3),160,(1,.55,.25),1.0); lum((0,-2.6,3.6),(0,0,1.3),95,(1,.7,.45),1.6); poussiere(320,1.6,emis('Br',(1,.12,.05),6)[0],(0,-.4,1.4),(0,-.10,.16),.0032)
        cam([((.85,-2.5,1.20),(0,0,1.50)),((.40,-2.75,1.36),(0,-.1,1.52)),((-.55,-3.2,1.55),(0,-.2,1.52))],(42,38))
    fils([((s*.80,0,1.66),(s*5.2,.8*k,3.4 if k else 1.7)) for s in(-1,1) for k in(0,1)]+[((s*.10,.02,.10),(s*1.6,.4,-2.3)) for s in(-1,1)],or_)
elif PLAN in('iskara','othmar','vespre','tanhel'):
    reset(); sc=bpy.context.scene; etoiles((.20,.06,.02),(.02,.03,.06),.7,.5); ar,r=juge(PLAN,(0,0,0),0,1,6); M=Marionnette(ar); K=dict(iskara=(ID,mm(ID,hd=(.02,0,-.10))),othmar=(mm(ID,hd=(.25,0,0)),mm(ID,hd=(.05,0,0))),vespre=(mm(ID,hd=(.1,.22,.25)),mm(ID,hd=(.0,-.16,-.05),nk=(0,-.22,1))),tanhel=(mm(ID,hd=(.20,0,0),nk=(0,-.2,1)),mm(ID,hd=(-.06,0,0),nk=(0,.02,1),ch=(0,.2,1))))[PLAN]; M.cle(K[0],0); M.cle(K[1],DUR*FPS*(.8 if PLAN!='tanhel' else .5)); 
    dg=bpy.context.evaluated_depsgraph_get(); h=(ar.matrix_world@ar.data.bones['Head'].head_local); T=h+Vector((0,-.02,.07)); print('TETE',h)
    lum(T+Vector((1.1,1.3,.9)),T,95,(1,.62,.28),.8); lum(T+Vector((-1.3,.9,.2)),T,60,(.62,.74,1),.7); lum(T+Vector((-.9,-1.5,.9)),T,26,(1,.82,.62),.9); lum(T+Vector((.5,-1.2,-1.0)),T,9,(1,.55,.25),.6); poussiere(110,1.3,emis('Br',(1,.6,.2),4)[0],T,(0,0,.06),.0025)
    d={'iskara':((.42,-1.25,-.02),(.28,-.98,.02),(52,60)),'othmar':((-.62,-1.55,-.52),(-.38,-1.25,-.40),(42,48)),'vespre':((-.40,-1.15,.05),(-.12,-.88,.03),(50,58)),'tanhel':((.10,-2.5,-.62),(.0,-1.65,-.40),(38,46))}[PLAN]; cam([(T+Vector(d[0]),T),(T+Vector(d[1]),T+Vector((0,0,-.0 if PLAN!='tanhel' else -.04)))],d[2],T+Vector((0,-.09,0)),2.8)
elif PLAN in('prison','pensee'):
    arm,yx,em=heros(0,0); M=Marionnette(arm); M.cle(CR,0); et=(.34,.05,.02) if PLAN=='prison' else (.16,.02,.01)
    etoiles(et,(.02,.02,.05),.8,.9)
    for x in ('Obsidienne','Eclats'): # poussière des âges
        nt=bpy.data.materials[x].node_tree; b=nt.nodes['Principled BSDF']; n=N(nt); g=n.add('ShaderNodeNewGeometry'); sx=n.add('ShaderNodeSeparateXYZ'); n.link(g.outputs['Normal'],sx.inputs[0]); co=n.add('ShaderNodeTexCoord').outputs['Object']; k=n.math('MULTIPLY',n.ramp(sx.outputs[2],[(.35,(0,0,0)),(.9,(1,1,1))]),n.ramp(n.noise(14,6,vec=co).outputs[0],[(.38,(0,0,0)),(.62,(1,1,1))])); n.link(n.mix(k,(.012,.010,.014),(.16,.14,.13)),b.inputs['Base Color']); b.inputs['Coat Weight'].default_value=.35
    fe,_,b=mat_nodes('Fer'); b.inputs['Base Color'].default_value=(.09,.08,.075,1); b.inputs['Metallic'].default_value=1; b.inputs['Roughness'].default_value=.42
    if PLAN=='prison':
        C=(-16,95,16); r_,fr=glb('ile_moyenne',(0,0,-.05),.6,.55); [glb('ile_petite',p,a,e) for p,a,e in (((-19,26,-7),1,1.3),((17,34,4),2,1.0),((30,60,-12),0,2.0),((-34,52,9),3,1.4))]
        for s in(-1,1): glb('pilier',(s*3.4,1.2,-.1),s,(.5,.5,.42))
        trou(C,15,(6,-14,2)); fils([((s*.80,0,1.66),(s*3.3,1.1,4.4)) for s in(-1,1)],fe,.012); lum((-10,30,9),(0,0,1.2),9000,(1,.42,.16),9); lum((4,-3,5),(0,0,1.2),90,(.55,.66,1),2); lum((-3,3,2),(0,0,1.2),160,(1,.40,.18),1.2)
        poussiere(300,9,emis('Br',(1,.35,.12),3)[0],(0,2,3),(-.1,.25,.05),.012); cam([((.9,-3.0,1.25),(-.15,2,1.75)),((1.7,-5.6,1.9),(-1.0,20,3.6)),((2.4,-8.6,2.5),(-2.0,40,5.6))],(40,33))
    else:
        fils([((s*.80,0,1.66),(s*3.3,1.1,3.6)) for s in(-1,1)],fe,.012); M.cle(CR,0); H=arm.pose.bones['Head']; bpy.context.view_layer.update(); T=arm.matrix_world@H.head+Vector((0,-.06,.06)); print('TETE',T)
        lum(T+Vector((1.2,1.2,.9)),T,60,(1,.42,.20),.8); lum(T+Vector((-1.3,.5,.7)),T,46,(.6,.7,1),.8); o,l=lum(T+Vector((-.5,-1.3,.5)),T,12,(.85,.85,1),1.0); poussiere(160,.9,emis('Po',(.8,.7,.6),.6)[0],T,(.02,0,-.03),.0018)
        for e in em: anime(e,(0,0),(6.9,0),(7.4,5),(7.7,2.2),(8.3,8),(9,11))
        o2,l2=lum(T+Vector((0,-.45,.25)),T,0,(1,.06,.03),.1,'POINT'); [(setattr(l2,'energy',e),l2.keyframe_insert('energy',frame=t*FPS)) for t,e in ((0,0),(6.9,0),(7.4,1.4),(7.7,.6),(8.3,3),(9,4.5))]
        cam([(T+Vector((.75,-1.55,-.30)),T),(T+Vector((.38,-.95,-.16)),T+Vector((0,0,.01))),(T+Vector((.10,-.62,-.02)),T+Vector((0,0,.055)))],(46,54),T+Vector((0,-.07,0)),3.2)
rendu()
