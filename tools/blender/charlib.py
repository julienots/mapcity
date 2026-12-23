"""Atelier de personnages : base CC0 (Quaternius) + sculpture procédurale, armures, étoffes, cuisson de textures."""
import bpy,bmesh,math,random,os
from mathutils import Vector,Matrix,noise,Quaternion
BASE='/opt/src/raw/base/'; OUT='/home/user/umna/game/assets/chars/'; WORK='/opt/src/work/'
os.makedirs(OUT,exist_ok=True); os.makedirs(WORK,exist_ok=True)

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
def sel(*o):
    bpy.ops.object.select_all(action='DESELECT')
    for x in o: x.select_set(True)
    bpy.context.view_layer.objects.active=o[-1]
def base(sex='Male',keep=('Eyes',)):
    old=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=f'{BASE}Superhero_{sex}_FullBody.gltf'); fresh=[o for o in bpy.data.objects if o not in old]
    arm=[o for o in fresh if o.type=='ARMATURE'][0]; body=None; extra=[]
    for o in fresh:
        if o.type!='MESH': continue
        n=o.name.lower()
        if n.startswith('superhero'): body=o
        elif any(k.lower() in n for k in keep): extra.append(o)
        else: bpy.data.objects.remove(o)
    arm.name='Armature'; body.name='Body'
    while len(body.data.uv_layers)>1: body.data.uv_layers.remove(body.data.uv_layers[-1])
    body.data.uv_layers[0].name='UVMap'
    for e in extra:
        while len(e.data.uv_layers)>1: e.data.uv_layers.remove(e.data.uv_layers[-1])
        e.data.uv_layers[0].name='UVMap'
    return arm,body,extra
def bpos(arm,b,t=0.0):
    x=arm.data.bones[b]; return x.head_local.lerp(x.tail_local,t)
def new_mesh(name,verts,faces,mat=None,smooth=False):
    me=bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts],[],faces); me.update()
    o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o)
    if mat: me.materials.append(mat)
    for p in me.polygons: p.use_smooth=smooth
    return o
def bind(o,arm,weights=None):
    """weights : nom d'os, ou fonction(co)->{os:poids}"""
    for i,v in enumerate(o.data.vertices):
        w={weights:1.0} if isinstance(weights,str) else weights(v.co)
        for b,x in w.items():
            if x<=0: continue
            g=o.vertex_groups.get(b) or o.vertex_groups.new(name=b); g.add([i],x,'REPLACE')
    skin(o,arm)
def skin(o,arm):
    for m in list(o.modifiers):
        if m.type=='ARMATURE': o.modifiers.remove(m)
    m=o.modifiers.new('Armature','ARMATURE'); m.object=arm; o.parent=arm
def crystal(p,d,l,r,sides=5,rng=random,twist=0.0,bend=None):
    """Éclat d'obsidienne : prisme irrégulier effilé, base en p, direction d."""
    d=Vector(d).normalized(); q=d.to_track_quat('Z','Y'); vs=[];fs=[]
    rings=[(-0.12,0.55),(0.12,1.0),(0.5,0.62),(0.82,0.25)]
    ang=[2*math.pi*(i+rng.uniform(-.28,.28))/sides for i in range(sides)]; rad=[rng.uniform(.7,1.15) for _ in range(sides)]
    for (t,s) in rings:
        off=Vector((0,0,0)) if bend is None else Vector(bend)*t*t*l
        for i in range(sides):
            a=ang[i]+twist*t; vs.append(Vector(p)+q@Vector((math.cos(a)*r*s*rad[i],math.sin(a)*r*s*rad[i]*.62,t*l+rng.uniform(-.03,.03)*l))+off)
    vs.append(Vector(p)+q@Vector((0,0,l))+(Vector(bend)*l if bend is not None else Vector((0,0,0))))
    vs.append(Vector(p)+q@Vector((0,0,-.2*l)))
    n=sides
    for k in range(len(rings)-1):
        for i in range(n):
            a,b=k*n+i,k*n+(i+1)%n; fs.append((a,b,b+n,a+n))
    top=len(vs)-2;bot=len(vs)-1;k=(len(rings)-1)*n
    for i in range(n): fs.append((k+i,k+(i+1)%n,top)); fs.append(((i+1)%n,i,bot))
    return vs,fs
def merge_lists(parts):
    V=[];F=[]
    for v,f in parts:
        o=len(V); V+=v; F+=[tuple(i+o for i in t) for t in f]
    return V,F
def join(objs,name):
    sel(*objs); bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=name; return o
def uv_box(o,scale=1.0):
    sel(o); bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=0.006); bpy.ops.object.mode_set(mode='OBJECT'); o.data.uv_layers[0].name='UVMap'
def region_shell(body,arm,groups,off,name,thr=.35,thick=.012,smooth=6,keep=lambda c:True,sub=0,taper=True):
    """Plaque d'armure ou vêtement : extrait la région pilotée par des os, la lisse, la décolle, l'épaissit."""
    o=body.copy(); o.data=body.data.copy(); o.name=name; bpy.context.scene.collection.objects.link(o)
    gi={g.index:g.name for g in o.vertex_groups}; ok=set()
    for v in o.data.vertices:
        w=sum(g.weight for g in v.groups if gi[g.group] in groups)
        if w>=thr and keep(v.co): ok.add(v.index)
    bm=bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index not in ok],context='VERTS')
    bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4)
    # îlots parasites
    seen=set(); isl=[]
    for v in bm.verts:
        if v in seen: continue
        st=[v];seen.add(v);c=[]
        while st:
            x=st.pop();c.append(x)
            for e in x.link_edges:
                y=e.other_vert(x)
                if y not in seen: seen.add(y);st.append(y)
        isl.append(c)
    if isl:
        big=max(len(c) for c in isl)
        bmesh.ops.delete(bm,geom=[v for c in isl if len(c)<max(12,big*.08) for v in c],context='VERTS')
    for _ in range(smooth): bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if not v.is_boundary],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    for _ in range(3):  # bord propre
        mv={}
        for v in bm.verts:
            if v.is_boundary:
                n=[e.other_vert(v) for e in v.link_edges if e.is_boundary]
                if len(n)==2: mv[v]=(n[0].co+n[1].co)/2
        for v,c in mv.items(): v.co=v.co.lerp(c,.6)
    bm.normal_update()
    dist={}
    fr=[v for v in bm.verts if v.is_boundary]
    for v in fr: dist[v]=0
    d=0
    while fr:
        d+=1;nx=[]
        for v in fr:
            for e in v.link_edges:
                y=e.other_vert(v)
                if y not in dist: dist[y]=d;nx.append(y)
        fr=nx
    for v in bm.verts:
        k=min(1,dist.get(v,3)/3) if taper else 1
        v.co+=v.normal*off*(.45+.55*k)
    bm.to_mesh(o.data); bm.free(); o.data.materials.clear()
    if thick:
        sel(o); m=o.modifiers.new('S','SOLIDIFY'); m.thickness=thick; m.offset=1; m.use_rim=True
        while o.modifiers[0].name!='S': bpy.ops.object.modifier_move_up(modifier='S')
        bpy.ops.object.modifier_apply(modifier='S')
    for p in o.data.polygons: p.use_smooth=True
    skin(o,arm); return o
def near_weights(body):
    """Poids copiés du corps le plus proche (étoffes)."""
    from mathutils.kdtree import KDTree
    k=KDTree(len(body.data.vertices)); gi={g.index:g.name for g in body.vertex_groups}
    for v in body.data.vertices: k.insert(v.co,v.index)
    k.balance()
    def f(c):
        w={}
        for co,i,d in k.find_n(c,6):
            for g in body.data.vertices[i].groups: w[gi[g.group]]=w.get(gi[g.group],0)+g.weight/(d+.01)
        s=sum(w.values()); return {b:x/s for b,x in w.items() if x/s>.03}
    return f
# ---------- matériaux
def mat_nodes(name):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; return m,nt,b
class N:
    """Petit langage de noeuds."""
    def __init__(s,nt): s.t=nt; s.L=nt.links
    def add(s,t,**k):
        n=s.t.nodes.new(t)
        for a,b in k.items(): setattr(n,a,b)
        return n
    def link(s,a,b): s.L.new(a,b)
    def math(s,op,a,b=None,clamp=False):
        n=s.add('ShaderNodeMath',operation=op,use_clamp=clamp)
        for i,x in enumerate((a,b)):
            if x is None: continue
            if isinstance(x,(int,float)): n.inputs[i].default_value=x
            else: s.link(x,n.inputs[i])
        return n.outputs[0]
    def ramp(s,x,stops):
        n=s.add('ShaderNodeValToRGB'); r=n.color_ramp
        while len(r.elements)<len(stops): r.elements.new(.5)
        for e,(p,c) in zip(r.elements,stops): e.position=p; e.color=(*c,1) if len(c)==3 else c
        s.link(x,n.inputs[0]); return n.outputs[0]
    def noise(s,sc,det=6,rough=.55,vec=None,dist=0):
        n=s.add('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=sc; n.inputs['Detail'].default_value=det; n.inputs['Roughness'].default_value=rough; n.inputs['Distortion'].default_value=dist
        if vec is not None: s.link(vec,n.inputs['Vector'])
        return n
    def voro(s,sc,feature='F1',vec=None,rand=1):
        n=s.add('ShaderNodeTexVoronoi',feature=feature); n.inputs['Scale'].default_value=sc; n.inputs['Randomness'].default_value=rand
        if vec is not None: s.link(vec,n.inputs['Vector'])
        return n
    def mix(s,f,a,b):
        n=s.add('ShaderNodeMix',data_type='RGBA')
        for i,x in ((0,f),(6,a),(7,b)):
            if isinstance(x,(int,float)): n.inputs[i].default_value=x
            elif isinstance(x,tuple): n.inputs[i].default_value=(*x,1)
            else: s.link(x,n.inputs[i])
        return n.outputs[2]
    def bump(s,h,st=.5,dist=.01,nrm=None):
        n=s.add('ShaderNodeBump'); n.inputs['Strength'].default_value=st; n.inputs['Distance'].default_value=dist; s.link(h,n.inputs['Height'])
        if nrm is not None: s.link(nrm,n.inputs['Normal'])
        return n.outputs[0]
# ---------- cuisson
def bake_setup(samples=8):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=samples; s.cycles.device='CPU'
    if s.world is None: s.world=bpy.data.worlds.new('w')
def bake(o,kind,img,samples=4,margin=8):
    """kind: NORMAL AO EMIT ; matériaux de o -> img"""
    bake_setup(samples)
    for sl in o.material_slots:
        nt=sl.material.node_tree; n=nt.nodes.get('BAKE') or nt.nodes.new('ShaderNodeTexImage'); n.name='BAKE'; n.image=img; nt.nodes.active=n
        for x in nt.nodes: x.select=False
        n.select=True
    sel(o); r=bpy.context.scene.render.bake; r.margin=margin; r.use_clear=True
    bpy.ops.object.bake(type=kind)
def emit_bake(o,socks,img,samples=1):
    """Cuit une couleur arbitraire : socks = {materiau: socket}"""
    saved=[]
    for sl in o.material_slots:
        nt=sl.material.node_tree; out=[n for n in nt.nodes if n.type=='OUTPUT_MATERIAL'][0]
        old=out.inputs[0].links[0].from_socket; e=nt.nodes.new('ShaderNodeEmission'); s=socks[sl.material.name]
        if isinstance(s,(tuple,list)): e.inputs[0].default_value=(*s,1)
        elif isinstance(s,(int,float)): e.inputs[0].default_value=(s,s,s,1)
        else: nt.links.new(s,e.inputs[0])
        nt.links.new(e.outputs[0],out.inputs[0]); saved.append((nt,out,old,e))
    bake(o,'EMIT',img,samples)
    for nt,out,old,e in saved: nt.links.new(old,out.inputs[0]); nt.nodes.remove(e)
def image(name,s,data=True,col=(0,0,0,1)):
    i=bpy.data.images.new(name,s,s,alpha=False); i.generated_color=col
    if data: i.colorspace_settings.name='Non-Color'
    return i
def save(img,name,fmt='PNG'):
    p=OUT+name; img.filepath_raw=p; img.file_format=fmt; img.save(); return p
def pack(r,g,b,name,size):
    import numpy as np
    a=np.zeros((size*size*4,),np.float32); a[3::4]=1
    for i,im in enumerate((r,g,b)):
        if im is None: continue
        t=np.empty(size*size*4,np.float32); im.pixels.foreach_get(t); a[i::4]=t[0::4]
    o=image(name,size); o.pixels.foreach_set(a); return o
def export(objs,arm,name):
    sel(*objs,arm)
    bpy.ops.export_scene.gltf(filepath=OUT+name,export_format='GLB',use_selection=True,export_animations=False,export_materials='PLACEHOLDER',export_tangents=True,export_yup=True,export_skins=True,export_influence_nb=4)
def preview(path,objs_loc=(0,0,1.0),cam=(1.7,-3.4,1.35),lens=50,res=(700,900),samples=24,world=(.02,.02,.025)):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=samples; s.cycles.use_denoising=True
    s.render.resolution_x,s.render.resolution_y=res; s.view_settings.view_transform='AgX'
    c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); s.collection.objects.link(co); s.camera=co; c.lens=lens
    co.location=cam; co.rotation_euler=(Vector(objs_loc)-Vector(cam)).to_track_quat('-Z','Y').to_euler()
    if s.world is None: s.world=bpy.data.worlds.new('w')
    s.world.use_nodes=True; s.world.node_tree.nodes['Background'].inputs[0].default_value=(*world,1)
    for loc,e,col,sz in (((-2.5,-2,3),220,(1,.93,.85),1.5),((2.5,2.2,2.6),420,(1,.25,.15),1.0),((-2.2,2.4,1.5),260,(.6,.75,1),1.0),((1.5,-3,.4),40,(1,.6,.5),2)):
        l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=sz; l.color=col; o=bpy.data.objects.new('l',l); s.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(objs_loc)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
    s.render.filepath=path; bpy.ops.render.render(write_still=True)
