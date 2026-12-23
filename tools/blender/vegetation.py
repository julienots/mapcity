"""Végétation mobile : cartes de branches rendues depuis les atlas Poly Haven, arbres ~600 tris, imposteurs pour le lointain."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
import charlib
from charlib import *
import urllib.request
OUTV='/home/user/umna/game/assets/veg/'; os.makedirs(OUTV,exist_ok=True); T='/opt/src/tex/mod/'
def get(k,f):
    p=f'{T}{k}/{f}'; os.makedirs(os.path.dirname(p),exist_ok=True)
    if not os.path.exists(p):
        r=urllib.request.Request(f'https://dl.polyhaven.org/file/ph-assets/Models/jpg/1k/{k}/{f}',headers={'User-Agent':'curl/8'}); open(p,'wb').write(urllib.request.urlopen(r,timeout=60).read())
    return p
def leafmat(name,diff,alpha,tint=(1,1,1),flat=False):
    m,nt,b=mat_nodes(name); n=N(nt); a=n.add('ShaderNodeTexImage'); a.image=bpy.data.images.load(diff); c=n.add('ShaderNodeTexImage'); c.image=bpy.data.images.load(alpha); c.image.colorspace_settings.name='Non-Color'
    n.link(c.outputs[0],b.inputs['Alpha']); col=n.mix(1.0,a.outputs[0],tint); nt.nodes[-1].blend_type='MULTIPLY'; n.link(col,b.inputs['Base Color']); b.inputs['Roughness'].default_value=.7; return m
def quad(V,F,U,p,up,side,w,h,uv,bend=0):
    i=len(V); p=Vector(p); up=Vector(up).normalized(); side=Vector(side).normalized(); nn=up.cross(side)
    for t in(0,.5,1):
        for s in(-1,1): V.append(p+up*h*t+side*w*.5*s+nn*bend*t*t); U.append((uv[0]+(uv[2]-uv[0])*(s+1)/2,uv[1]+(uv[3]-uv[1])*t))
    F+=[(i,i+1,i+3,i+2),(i+2,i+3,i+5,i+4)]
def mk(name,V,F,U,mat,smooth=True):
    o=new_mesh(name,V,F,mat,smooth); l=o.data.uv_layers.new(name='UVMap')
    for p in o.data.polygons:
        for li in p.loop_indices: l.data[li].uv=U[o.data.loops[li].vertex_index]
    return o
def ortho(path,cx,cz,w,h,res,samples=24,light=1.0,cam_y=-20,flat=True):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=samples; s.cycles.use_denoising=False; s.render.film_transparent=True; s.view_settings.view_transform='Standard'; s.cycles.transparent_max_bounces=32
    s.render.resolution_x=res; s.render.resolution_y=int(res*h/w); s.render.image_settings.color_mode='RGBA'
    c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=max(w,h); co=bpy.data.objects.new('c',c); s.collection.objects.link(co); s.camera=co; co.location=(cx,cam_y,cz); co.rotation_euler=(math.pi/2,0,0)
    if s.world is None: s.world=bpy.data.worlds.new('w')
    s.world.use_nodes=True; s.world.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1); s.world.node_tree.nodes['Background'].inputs[1].default_value=light
    s.render.filepath=path; bpy.ops.render.render(write_still=True); bpy.data.objects.remove(co)
def bleed(path):
    """Étale la couleur sous l'alpha : pas de liseré noir."""
    import subprocess
    subprocess.run(['/opt/tts/bin/python','-I',os.path.join(os.path.dirname(os.path.abspath(__file__)),'bleed.py'),path],check=True)
def cards():
    rng=random.Random(3)
    # branche de sapin
    reset(); m=leafmat('s',get('fir_tree_01','fir_tree_01_twig_diff_1k.jpg'),get('fir_tree_01','fir_tree_01_twig_alpha_1k.jpg'),(.62,.80,.62)); V=[];F=[];U=[]
    tw=[(.30,.22,.66,.60),(.65,.17,.98,.55),(.64,.62,.99,.99),(.19,.70,.43,.97)]
    for k in range(150):
        t=rng.random()**.8; y=t*.95; s=rng.choice((-1,1)); an=rng.uniform(.5,1.15)*(1-.45*t); d=(s*math.sin(an),rng.uniform(-.35,.35),math.cos(an)*.9-.1); L=(.16+.26*(1-t))*rng.uniform(.75,1.2); r0=rng.random()*(1-t)*.30; quad(V,F,U,(s*r0*math.sin(an),rng.uniform(-.08,.08),y*.86+r0*.6),d,(math.cos(an),rng.uniform(-.5,.5),-s*math.sin(an)),L*.95,L,rng.choice(tw))
    mk('b',V,F,U,m); br,_,bb=mat_nodes('br'); bb.inputs['Base Color'].default_value=(.10,.065,.04,1); v,f=[],[]
    tb=__import__('cast').tube; new_mesh('st',*tb((0,.02,0),(0,.02,.9),.016,.004,6),br)
    ortho(OUTV+'branche_sapin.png',0,.5,1,1,512); bleed(OUTV+'branche_sapin.png')
    # bouquet de feuilles
    reset(); m=leafmat('f',get('tree_small_02','tree_small_02_leaves_diff_1k.jpg'),get('tree_small_02','tree_small_02_leaves_alpha_1k.jpg'),(.80,.88,.55)); V=[];F=[];U=[]
    lf=[(.05,.02,.24,.14),(.27,.03,.46,.13),(.06,.17,.26,.29),(.05,.31,.26,.42),(.26,.36,.45,.46),(.24,.50,.44,.60),(.07,.78,.24,.88)]
    tb=__import__('cast').tube; br,_,bb=mat_nodes('br'); bb.inputs['Base Color'].default_value=(.11,.08,.055,1)
    for k in range(15):
        a=rng.uniform(-1.25,1.25); L=rng.uniform(.45,.92); e=(math.sin(a)*L*.55,rng.uniform(-.15,.15),.03+math.cos(a)*L); new_mesh('t',*tb((0,0,.02),e,.010,.003,5),br)
        for q in range(26):
            t=rng.uniform(.25,1.08); p=Vector((0,0,.02)).lerp(Vector(e),t); an=rng.uniform(0,6.28); d=(math.cos(an),rng.uniform(-.7,.7),math.sin(an)*.8+.25); sd=Vector(d).cross(Vector((rng.uniform(-.4,.4),1,rng.uniform(-.4,.4)))); h=rng.uniform(.085,.13); quad(V,F,U,p,sd,d,h*1.55,h*.95,rng.choice(lf),0)
    mk('b',V,F,U,m); ortho(OUTV+'bouquet.png',0,.5,1,1,512); bleed(OUTV+'bouquet.png')
    # herbe
    reset(); V=[];F=[];C=[]
    m,nt,b=mat_nodes('h'); n=N(nt); at=n.add('ShaderNodeVertexColor'); at.layer_name='Col'; n.link(at.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.8
    for k in range(170):
        x=rng.gauss(0,.27); 
        if abs(x)>.46: continue
        h=rng.uniform(.35,.93)*(1-.5*abs(x)); w=rng.uniform(.006,.013); le=rng.uniform(-.28,.28)+x*.3; y=rng.uniform(-.2,.2); g=rng.random(); c=(.10+.16*g,.20+.10*g,.045+.02*g) if rng.random()<.8 else (.36,.30,.14); i=len(V)
        for j in range(6):
            t=j/5; ww=w*(1-t**1.6); X=x+le*t*t; V+=[(X-ww,y,h*t),(X+ww,y,h*t)]; k2=.35+.85*t; C+=[(c[0]*k2,c[1]*k2,c[2]*k2,1)]*2
        F+=[(i+2*j,i+2*j+1,i+2*j+3,i+2*j+2) for j in range(5)]
    o=new_mesh('g',V,F,m,True); ca=o.data.color_attributes.new('Col','FLOAT_COLOR','POINT')
    for i,c in enumerate(C): ca.data[i].color=c
    ortho(OUTV+'herbe.png',0,.5,1,1,512,32,1.2); bleed(OUTV+'herbe.png')
def tree(kind,seed,H):
    """retourne V,F,U,mat,vertexcolor : une seule surface feuilles + une surface tronc"""
    rng=random.Random(seed); tb=__import__('cast').tube; parts=[]; V=[];F=[];U=[]; n=9; K=8; r0={'sapin':.24,'chene':.36,'mort':.28}[kind]; lean=Vector((rng.uniform(-.06,.06),rng.uniform(-.06,.06),0)); W=[]
    def limb(p,d,L,r,seg,curve,sides,uvs=1.0):
        i=len(V); d=Vector(d).normalized(); pts=[]; q=Vector(p)
        for k in range(seg+1):
            t=k/seg; pts.append(q.copy()); d=(d+Vector(curve)/seg+Vector((rng.uniform(-.07,.07),rng.uniform(-.07,.07),0))).normalized(); q=q+d*L/seg; rr=r*(1-t*.85); qq=Vector((0,0,1)).rotation_difference(d)
            for s in range(sides+1): a=6.2832*s/sides; fl=1+(.55*math.exp(-t*14) if p[2]<.1 else 0); V.append(pts[-1]+qq@Vector((math.cos(a)*rr*fl,math.sin(a)*rr*fl,0))); U.append((s/sides*uvs*max(1,round(r*6)),t*L*.5))
        for k in range(seg):
            for s in range(sides): a=i+k*(sides+1)+s; F.append((a,a+1,a+sides+2,a+sides+1))
        return pts
    LV=[];LF=[];LU=[]
    if kind=='sapin':
        pts=limb((0,0,0),lean+Vector((0,0,1)),H,r0,8,(0,0,.1),7); z=H*.13
        while z<H*.985:
            t=z/H; R=H*.21*(1-t)**.8+.22; c=max(4,int(6*(1-t)+4)); a0=rng.random()*6
            for i in range(c):
                a=a0+6.2832*i/c+rng.uniform(-.3,.3); L=R*rng.uniform(.8,1.25); d=Vector((math.cos(a),math.sin(a),rng.uniform(-.55,-.05)*(1-t)+.8*t*t)); k=min(7.99,(t+rng.uniform(-.02,.02))*8); k=max(0,k); p=pts[int(k)].lerp(pts[int(k)+1],k%1)
                for ro in(-.62,.62):
                    ro+=rng.uniform(-.2,.2); sd=Vector((-math.sin(a)*math.cos(ro),math.cos(a)*math.cos(ro),math.sin(ro))); quad(LV,LF,LU,p,d,sd,L*1.0,L*1.12,(0,0,1,1),-.12*L)
            z+=H*(.056*(1-t)+.024)
        for k in range(3): a=k*1.05; quad(LV,LF,LU,(pts[-1].x,pts[-1].y,H*.86),(0,0,1),(math.cos(a),math.sin(a),0),H*.10,H*.16,(0,0,1,1))
    else:
        th=H*(.34 if kind=='chene' else .4); pts=limb((0,0,0),lean+Vector((0,0,1)),th,r0,5,(rng.uniform(-.15,.15),0,.1),8); top=pts[-1]; tips=[]
        for i in range(6 if kind=='chene' else 7):
            a=6.2832*i/6+rng.uniform(-.4,.4); el=rng.uniform(.35,1.2); L=H*rng.uniform(.30,.46); bp=limb(pts[rng.choice((-1,-1,-2))],(math.cos(a),math.sin(a),el),L,r0*.42,5,(0,0,.45 if kind=='chene' else rng.uniform(-.2,.4)),5); tips+=[(bp[k],k/5) for k in(2,3,4,5)]
            for j in range(3 if kind=='mort' else 1): b2=limb(bp[rng.choice((2,3))],(math.cos(a+rng.uniform(-1.2,1.2)),math.sin(a+rng.uniform(-1.2,1.2)),rng.uniform(.1,.9)),L*.55,r0*.18,3,(0,0,.2),4); tips+=[(b2[-1],1),(b2[-2],.8)]
        if kind=='chene':
            C=Vector((top.x,top.y,H*.66)); R=Vector((H*.36,H*.36,H*.29))
            lob=[Vector((rng.gauss(0,1),rng.gauss(0,1),rng.gauss(.2,.8))).normalized() for _ in range(9)]
            for j in range(150):
                l=rng.choice(lob); u=(l+Vector((rng.gauss(0,.42),rng.gauss(0,.42),rng.gauss(0,.42)))).normalized(); u.z=max(u.z,-.62); q=rng.uniform(.55,.95); p=C+Vector((u.x*R.x,u.y*R.y,u.z*R.z))*q
                d=(u+Vector((rng.gauss(0,.45),rng.gauss(0,.45),rng.gauss(.25,.45)))).normalized(); s_=H*rng.uniform(.15,.24); quad(LV,LF,LU,p-d*s_*.5,d,d.cross(Vector((rng.gauss(0,1),rng.gauss(0,1),rng.gauss(0,1)))),s_*1.05,s_,(0,0,1,1),.10*s_)
    return V,F,U,LV,LF,LU
def build():
    KS=[('sapin_a','sapin',11,13),('sapin_b','sapin',12,10),('chene_a','chene',21,10),('chene_b','chene',25,8),('mort_a','mort',33,8)]
    for name,kind,seed,H in KS:
        reset(); V,F,U,LV,LF,LU=tree(kind,seed,H); bark,nt,b=mat_nodes('Ecorce'); ti=nt.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(get('fir_tree_01','fir_tree_01_bark_diff_1k.jpg') if kind=='sapin' else get('tree_small_02','tree_small_02_diff_1k.jpg')); nt.links.new(ti.outputs[0],b.inputs[0]); b.inputs['Roughness'].default_value=.9
        t=mk('Tronc',V,F,U,bark); obs=[t]; lm=None
        if LV:
            im=OUTV+('branche_sapin.png' if kind=='sapin' else 'bouquet.png'); lm,nt2,b2=mat_nodes('Feuilles'); ti=nt2.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(im); nt2.links.new(ti.outputs[0],b2.inputs[0]); nt2.links.new(ti.outputs[1],b2.inputs['Alpha']); b2.inputs['Roughness'].default_value=.8
            l=mk('Feuillage',LV,LF,LU,lm); obs.append(l)
            # normales bombées : volume doux
            c=Vector((0,0,H*(.35 if kind=='sapin' else .62))); nn=[]
            for v in l.data.vertices: d=(v.co-c); d.z=d.z*.6+H*.06; nn.append(d.normalized())
            l.data.normals_split_custom_set_from_vertices(nn)
        print('ARBRE',name,sum(len(o.data.polygons)*2 for o in obs))
        for o in obs:
            ca=o.data.color_attributes.new('Col','BYTE_COLOR','POINT')
            for i,v in enumerate(o.data.vertices): r=math.hypot(v.co.x,v.co.y); ca.data[i].color=(min(1,max(0,v.co.z/H)**1.5),min(1,r/(H*.3)) if o.name.startswith('Feu') else 0,.35+.65*min(1,(r/(H*.22)+max(0,v.co.z/H-.3))),1)
        zz=max(v.co.z for o in obs for v in o.data.vertices); W=max(zz*1.02,2*max(abs(v.co.x) for o in obs for v in o.data.vertices)*1.04)
        s=bpy.context.scene
        for mm in (bark,lm):   # imposteur : couleur non éclairée x occlusion, la lumière vient du jeu
            if not mm: continue
            q=mm.node_tree; pb=q.nodes['Principled BSDF']; tx=[x for x in q.nodes if x.type=='TEX_IMAGE'][0]; vc=q.nodes.new('ShaderNodeVertexColor'); vc.layer_name='Col'; sp=q.nodes.new('ShaderNodeSeparateColor'); q.links.new(vc.outputs[0],sp.inputs[0]); mu=q.nodes.new('ShaderNodeVectorMath'); mu.operation='SCALE'; q.links.new(tx.outputs[0],mu.inputs[0]); q.links.new(sp.outputs[2],mu.inputs['Scale']); q.links.new(mu.outputs[0],pb.inputs['Emission Color']); pb.inputs['Emission Strength'].default_value=1; pb.inputs['Specular IOR Level'].default_value=0
            for lk in list(pb.inputs['Base Color'].links): q.links.remove(lk)
            pb.inputs['Base Color'].default_value=(0,0,0,1)
        ortho(OUTV+name+'_far.png',0,W/2,W,W,256,40,0,cam_y=-60); bleed(OUTV+name+'_far.png'); print('FAR',name,W)
        sel(*obs); bpy.ops.export_scene.gltf(filepath=OUTV+name+'.glb',export_format='GLB',use_selection=True,export_materials='PLACEHOLDER',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_tangents=False)
if __name__=='__main__':
    if '--cards' in sys.argv: cards()
    build()
