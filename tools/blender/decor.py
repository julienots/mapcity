"""Décor : modèles Poly Haven allégés, maisons, chapelle, sceau des Juges, statues, morceaux de prison."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
import cast; from cast import torus,tube,blade
O='/home/user/umna/game/assets/decor/'; os.makedirs(O,exist_ok=True); T='/opt/src/tex/'
def exp(objs,n,fmt='JPEG'):
    sel(*objs); bpy.ops.export_scene.gltf(filepath=O+n+'.glb',export_format='GLB',use_selection=True,export_image_format=fmt,export_jpeg_quality=82,export_yup=True,export_apply=True)
    print('DECOR',n,sum(len(p.vertices)-2 for o in objs for p in o.data.polygons))
def tmat(name,diff,nor=None,rough=None,sc=1,tint=(1,1,1),metal=0,emit=None):
    m,nt,b=mat_nodes(name)
    def t(p,data):
        i=nt.nodes.new('ShaderNodeTexImage'); i.image=bpy.data.images.load(p,check_existing=True)
        if data: i.image.colorspace_settings.name='Non-Color'
        return i
    d=t(diff,False); nt.links.new(d.outputs[0],b.inputs['Base Color'])
    if nor: n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t(nor,True).outputs[0],n.inputs[1]); nt.links.new(n.outputs[0],b.inputs['Normal'])
    b.inputs['Roughness'].default_value=.85 if not isinstance(rough,float) else rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=(*emit,1); b.inputs['Emission Strength'].default_value=1
    return m
def ph(t,n=None,r=.85): return tmat(n or t,f'{T}ph/{t}_diff.jpg',f'{T}ph/{t}_nor_gl.jpg',r)
def flat(n,c,r=.6,m=0.,e=None):
    mt,nt,b=mat_nodes(n); b.inputs['Base Color'].default_value=(*c,1); b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m
    if e: b.inputs['Emission Color'].default_value=(*e,1); b.inputs['Emission Strength'].default_value=1
    return mt
def models():
    L={'mountainside':3500,'namaqualand_cliff_02':3200,'boulder_01':900,'namaqualand_boulder_02':900,'namaqualand_boulder_05':800,'covered_car':2600,'street_lamp_01':1500,'concrete_road_barrier':500,'stone_fire_pit':900,'Barrel_01':700,'dead_quiver_trunk':900,'shrub_03':900,'shrub_04':900,'fern_02':700,'gothic_statue':4500,'moon_rock_01':500,'moon_rock_03':500,'tree_stump_01':900,'wooden_crate_01':500,'large_castle_door':2500}
    for k,lim in L.items():
        reset(); bpy.ops.import_scene.gltf(filepath=f'{T}mod/{k}/{k}.gltf'); ms=[o for o in bpy.data.objects if o.type=='MESH']
        if k in('fern_02','shrub_03','shrub_04','moon_rock_01','moon_rock_03','namaqualand_boulder_02','namaqualand_boulder_05','namaqualand_cliff_02','tree_stump_01','wooden_crate_01','concrete_road_barrier') and len(ms)>1: ms=[max(ms,key=lambda o:len(o.data.polygons) if len(o.data.polygons)<60000 or len(ms)==1 else 60000-1)] if k in('fern_02','shrub_03','shrub_04') else [ms[0]]
        for o in ms: 
            mw=o.matrix_world.copy(); o.parent=None; o.matrix_world=mw
        if len(ms)>1: o=join(ms,k)
        else: o=ms[0]
        o.name=k; sel(o); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
        n=sum(len(p.vertices)-2 for p in o.data.polygons)
        if n>lim: d=o.modifiers.new('D','DECIMATE'); d.ratio=lim/n; bpy.ops.object.modifier_apply(modifier='D')
        c=[v.co for v in o.data.vertices]; mx=(min(v.x for v in c)+max(v.x for v in c))/2; my=(min(v.y for v in c)+max(v.y for v in c))/2; mz=min(v.z for v in c)
        for v in o.data.vertices: v.co-=Vector((mx,my,mz))
        for im in bpy.data.images:
            if im.size[0]>512 and k not in('mountainside','gothic_statue','namaqualand_cliff_02','covered_car'): im.scale(512,512)
        if k.startswith('moon') : 
            s=1/max(o.dimensions); 
            for v in o.data.vertices: v.co*=s
        print(k,n,[round(x,2) for x in o.dimensions]); exp([o],k)
def boxuv(o,sc=2.2):
    """projection cubique à l'échelle du monde"""
    me=o.data; l=me.uv_layers[0] if me.uv_layers else me.uv_layers.new(name='UVMap')
    for p in me.polygons:
        n=p.normal; a=max(range(3),key=lambda i:abs(n[i]))
        for li in p.loop_indices:
            c=me.vertices[me.loops[li].vertex_index].co
            if a==2: u,v=c.x,c.y
            elif a==0: u,v=c.y,c.z
            else: u,v=c.x,c.z
            if a==2 or abs(n.z)<.3: pass
            else:  # pente de toit : v le long de la pente
                v=c.z/max(.2,math.sqrt(1-n.z**2))
            l.data[li].uv=(u/sc,v/sc)
def box(c,s,mat,name='b',bev=0,rot=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(0,0,rot)); o=bpy.context.object; o.scale=s; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); o.data.materials.append(mat); o.name=name
    if bev: m=o.modifiers.new('B','BEVEL'); m.width=bev; m.segments=2; bpy.ops.object.modifier_apply(modifier='B')
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); return o
def poly(V,F,mat,name='p',smooth=False):
    return new_mesh(name,V,F,mat,smooth)
def house(n,w,d,h,rh,floors,wall,seed,annex=False):
    rng=random.Random(seed); reset(); W=ph(wall,'Mur'); R=ph('clay_roof_tiles_02','Toit'); P=ph('brown_planks_03','Bois'); G=flat('Vitre',(.03,.035,.045),.12,.3,(1,.62,.28)); S=ph('castle_wall_slates','Pierre'); ob=[]
    def body(x,y,w,d,h,rh,ax=0):
        V=[(x-w/2,y-d/2,-1.2),(x+w/2,y-d/2,-1.2),(x+w/2,y+d/2,-1.2),(x-w/2,y+d/2,-1.2),(x-w/2,y-d/2,h),(x+w/2,y-d/2,h),(x+w/2,y+d/2,h),(x-w/2,y+d/2,h),(x-w/2,y,h+rh),(x+w/2,y,h+rh)]
        ob.append(poly(V,[(0,1,5,4),(2,3,7,6),(1,2,6,9,5),(3,0,4,8,7)],W,'mur')); e=.45; t=.16; k=rh/(d/2)
        for s in(-1,1):   # pans de toit épais, faîtage légèrement affaissé
            VV=[];N=6
            for i in range(N+1):
                xx=x-w/2-e+(w+2*e)*i/N; sag=-.10*math.sin(math.pi*i/N)
                for q,zz in((s*(d/2+e),h-k*e),(0,h+rh)):
                    VV+=[(xx,y+q,zz+sag+t),(xx,y+q,zz+sag)]
            FF=[]
            for i in range(N): a=i*4; f=[(a,a+4,a+6,a+2),(a+1,a+3,a+7,a+5),(a,a+1,a+5,a+4)]; FF+=f
            FF+=[(0,2,3,1),(N*4,N*4+1,N*4+3,N*4+2)]; 
            o=poly(VV,FF if s<0 else [q[::-1] for q in FF],R,'toit'); ob.append(o)
        ob.append(box((x,y-d/2-.02,.15),(w+.12,.14,1.0),S,'soub')); ob.append(box((x,y+d/2+.02,.15),(w+.12,.14,1.0),S,'soub'))
        for s in(-1,1): ob.append(box((x+s*(w/2+.02),y,.15),(.14,d+.12,1.0),S,'soub'))
        for sx in(-1,1):
            for sy in(-1,1): ob.append(box((x+sx*w/2,y+sy*d/2,h/2),(.30,.30,h),S,'chaine',.03))
    def win(c,nx,ny,ww=.9,hh=1.2):
        t=(abs(ny)*ww+abs(nx)*.10,abs(nx)*ww+abs(ny)*.10,hh); ob.append(box(c,t,G,'vitre')); q=Vector((nx,ny,0))*.05
        for dz in(-hh/2,0,hh/2): ob.append(box((c[0]+q.x,c[1]+q.y,c[2]+dz),(abs(ny)*(ww+.16)+abs(nx)*.12,abs(nx)*(ww+.16)+abs(ny)*.12,.09 if dz else .05),P,'cadre'))
        for s in(-1,0,1): ob.append(box((c[0]+q.x+abs(ny)*s*ww/2,c[1]+q.y+abs(nx)*s*ww/2,c[2]),(abs(ny)*.09+abs(nx)*.12,abs(nx)*.09+abs(ny)*.12,hh) if s else (abs(ny)*.05+abs(nx)*.12,abs(nx)*.05+abs(ny)*.12,hh),P,'cadre'))
        for s in(-1,1): ob.append(box((c[0]+q.x*1.4+abs(ny)*s*(ww*.5+.27),c[1]+q.y*1.4+abs(nx)*s*(ww*.5+.27),c[2]),(abs(ny)*.42+abs(nx)*.06,abs(nx)*.42+abs(ny)*.06,hh+.06),P,'volet'))
    body(0,0,w,d,h,rh); 
    for f in range(floors):
        z=1.45+f*2.7
        for i in range(int(w//2.4)):
            x=-w/2+1.4+i*(w-2.8)/max(1,int(w//2.4)-1)
            if not(f==0 and abs(x)<1.0): win((x,-d/2-.02,z),0,-1)
            if rng.random()<.8: win((x,d/2+.02,z),0,1)
        for s in(-1,1): win((s*(w/2+.02),rng.uniform(-.8,.8),z),s,0)
    ob.append(box((0,-d/2-.06,1.05),(1.15,.12,2.2),P,'porte',.02)); ob.append(box((0,-d/2-.10,2.22),(1.5,.24,.18),S,'linteau')); ob.append(box((0,-d/2-.5,-.05),(1.7,1.0,.22),S,'seuil',.04))
    ob.append(box((w*.28,.6,h+rh*.9),(.75,.75,rh*1.25),S,'chem')); ob.append(box((w*.28,.6,h+rh*1.55),(.92,.92,.14),S,'chem'))
    if annex: body(w/2+1.7,.6,3.6,d*.62,h*.55,rh*.55)
    for o in ob: boxuv(o,2.4)
    exp([join(ob,n)],n)
def chapel():
    reset(); W=ph('medieval_wall_02','Mur'); R=ph('clay_roof_tiles_02','Toit'); S=ph('castle_wall_slates','Pierre'); P=ph('brown_planks_03','Bois'); G=flat('Vitre',(.05,.04,.03),.2,.3,(1,.7,.35)); g=flat('Or',(.80,.53,.22),.3,1.0); ob=[]
    def pr(x,y,w,d,h,rh):
        V=[(x-w/2,y-d/2,-1.5),(x+w/2,y-d/2,-1.5),(x+w/2,y+d/2,-1.5),(x-w/2,y+d/2,-1.5),(x-w/2,y-d/2,h),(x+w/2,y-d/2,h),(x+w/2,y+d/2,h),(x-w/2,y+d/2,h),(x,y-d/2,h+rh),(x,y+d/2,h+rh)]; ob.append(poly(V,[(0,1,5,8,4),(2,3,7,9,6),(1,2,6,5),(3,0,4,7)],W)); e=.4; k=rh/(w/2)
        for s in(-1,1):
            A=[(x+s*(w/2+e),y-d/2-e,h-k*e),(x+s*(w/2+e),y+d/2+e,h-k*e),(x,y+d/2+e,h+rh),(x,y-d/2-e,h+rh)]; VV=[(a[0],a[1],a[2]+.18) for a in A]+A; FF=[(0,1,2,3),(7,6,5,4),(0,4,5,1),(3,7,4,0),(1,5,6,2)]; ob.append(poly(VV,FF if s>0 else [q[::-1] for q in FF],R))
    pr(0,3,8,14,6,4.6); ob.append(box((0,-5.6,6),(4.6,4.6,15),W)); 
    for z in(4.5,9.2,13.3): ob.append(box((0,-5.6,z),(4.95,4.95,.35),S,'c',.05))
    V=[(-2.6,-8.2,13.4),(2.6,-8.2,13.4),(2.6,-3,13.4),(-2.6,-3,13.4),(0,-5.6,22)]; ob.append(poly(V,[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],R)); ob.append(poly(*torus((0,-5.6,23.0),.75,.09,(0,1,0),32,8),g,'h',True)); ob.append(poly(*blade((0,-5.6,21.6),(0,0,1),2.6,.12,.06),g))
    for s in(-1,1):
        for i in range(4): y=-2.4+i*3.4; ob.append(box((s*4.03,y+.6,3.4),(.12,1.0,3.0),G)); ob.append(box((s*4.35,y-1.1,2.4),(.75,.65,5.6),S,'cf',.06))
    ob.append(box((0,-7.93,1.6),(1.9,.16,3.2),P)); ob.append(poly(*torus((0,-7.95,7.0),1.05,.14,(0,1,0),32,8),S)); ob.append(poly(*torus((0,-7.92,7.0),.55,.5,(0,1,0),24,6,.06),G))
    for i in range(3): ob.append(box((0,-8.3-.35*i,-.12-.16*i),(3+.7*i,.8,.3),S,'m',.03))
    for o in ob: boxuv(o,2.6)
    exp([join(ob,'chapelle')],'chapelle')
def seal():
    """Sceau des Juges : obélisque d'ivoire ceint d'anneaux d'or."""
    reset(); I=tmat('Ivoire',T+'ph/marble_cliff_01_diff.jpg',T+'ph/marble_cliff_01_nor_gl.jpg',.35); g=tmat('Or',T+'acg/Metal049A/Metal049A_1K-JPG_Color.jpg',T+'acg/Metal049A/Metal049A_1K-JPG_NormalGL.jpg',.3,1,(1,1,1),1.0); e=flat('Lueur',(1,.75,.35),.4,0,(1,.7,.3)); ob=[]
    def ngon(z0,z1,r0,r1,n=8,m=I): ob.append(poly(*tube((0,0,z0),(0,0,z1),r0,r1,n),m))
    ngon(-1,.35,3.6,3.4); ngon(.35,.75,2.7,2.5); ngon(.75,1.2,1.8,1.6); ngon(1.2,9.5,1.05,.55,4); ngon(9.5,11.2,.55,.02,4,g); ngon(1.1,1.5,1.35,1.3,8,g); ngon(5.0,5.25,.92,.90,4,g)
    for k in range(4): a=k*math.pi/2+math.pi/4; ob.append(poly(*blade((math.cos(a)*.74,math.sin(a)*.74,2.0),(math.cos(a)*-.04,math.sin(a)*-.04,1),2.6,.10,.03,(-math.sin(a),math.cos(a),0)),e))
    for k in range(8): a=k*math.pi/4; ob.append(poly(*crystal((math.cos(a)*2.95,math.sin(a)*2.95,.5),(math.cos(a)*.18,math.sin(a)*.18,1),1.7,.26,4),I))
    for o in ob: boxuv(o,2.0)
    exp([join(ob,'sceau')],'sceau')
    reset(); g=flat('Or',(.80,.53,.22),.28,1.0); ob=[poly(*torus((0,0,0),2.3,.09,(0,0,1),64,8),g,'h',True)]+[poly(*blade((math.cos(a)*2.3,math.sin(a)*2.3,0),(math.cos(a),math.sin(a),0),.8 if i%3 else 1.5,.08,.03,(0,0,1)),g) for i,a in enumerate([j*math.pi/12 for j in range(24)])]; o=join(ob,'anneau'); boxuv(o); exp([o],'anneau')
    # œil-veilleur
    reset(); g=flat('Or',(.80,.53,.22),.28,1.0); k=flat('Coque',(.05,.045,.05),.35,1.0); e=flat('Lueur',(1,.75,.35),.4,0,(1,.7,.3)); bpy.ops.mesh.primitive_uv_sphere_add(segments=28,ring_count=16,radius=.55); s=bpy.context.object; s.data.materials.append(k); s.data.materials.append(e)
    for p in s.data.polygons: p.use_smooth=True; p.material_index=1 if p.center.y<-.50 else 0
    ob=[s,poly(*torus((0,-.44,0),.33,.06,(0,1,0),36,8),g,'a',True),poly(*torus((0,-.52,0),.19,.03,(0,1,0),30,8),g,'a',True)]+[poly(*blade((math.sin(a)*.5,.0,math.cos(a)*.5),(math.sin(a),.55,math.cos(a)),.75,.09,.03,(math.cos(a),0,-math.sin(a))),g) for a in [i*math.pi/3 for i in range(6)]]; o=join(ob,'oeil'); boxuv(o); exp([o],'oeil')
def heart():
    """Le Cœur : organe-cristal."""
    reset(); random.seed(6); m=flat('Coeur',(.12,.005,.004),.2,0,(1,.05,.02)); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5,radius=1); o=bpy.context.object
    for v in o.data.vertices:
        c=v.co.copy(); r=1+.22*noise.noise(c*1.6)+.10*noise.noise(c*4); x=c.x*r*.82; z=c.z*r*1.05; y=c.y*r*.72
        if z>0: x+=.25*z*(1 if c.x>0 else -.7)*(1-abs(c.x)); z-=.35*math.exp(-(c.x*c.x)*9)*max(0,c.z)
        else: x*=1+.55*z*.8; x+=-.16*z*z
        v.co=(x,y,z)
    o.data.materials.append(m); 
    for p in o.data.polygons: p.use_smooth=True
    ob=[o]
    for p,d,l,r in(((.15,0,.75),(.25,.1,1),.75,.20),((-.28,.05,.72),(-.5,.1,1),.6,.15),((.45,.05,.6),(1,.1,.8),.55,.12),((-.05,.1,.8),(-.1,.5,1),.5,.13)):
        V,F=[],[]; q=Vector(p); dd=Vector(d).normalized(); pts=[]
        for k in range(7): pts.append(q.copy()); dd=(dd+Vector((d[0]*.18,0,.0))).normalized(); q+=dd*l/6
        for k,pp in enumerate(pts):
            for s in range(10): a=6.283*s/10; rr=r*(1-.35*k/6)*(1.18 if k==6 else 1); V.append(pp+dd.to_track_quat('Z','Y')@Vector((math.cos(a)*rr,math.sin(a)*rr,0)))
        for k in range(6):
            for s in range(10): F.append((k*10+s,k*10+(s+1)%10,k*10+10+(s+1)%10,k*10+10+s))
        ob.append(poly(V,F,m,'v',True))
    for i in range(22): u=Vector((random.gauss(0,1),random.gauss(0,1),random.gauss(0,1))).normalized(); ob.append(poly(*crystal((u.x*.72,u.y*.62,u.z*.85),u,random.uniform(.12,.34),random.uniform(.05,.10)),m))
    o=join(ob,'coeur'); uv_box(o); exp([o],'coeur')
def prison():
    """Kit de la prison cosmique : dalles, piliers, arches, chaînes, éclats de coque."""
    D=lambda:tmat('Roche',T+'ph/dark_rock_02_diff.jpg',T+'ph/dark_rock_02_nor_gl.jpg',.55); H=lambda:tmat('Dalle',T+'ph/volcanic_herringbone_01_diff.jpg',T+'ph/volcanic_herringbone_01_nor_gl.jpg',.5); G=lambda:flat('Or',(.55,.36,.15),.35,1.0); E=lambda:flat('Lueur',(1,.7,.3),.4,0,(1,.62,.25))
    def island(n,R,dep,seed,seg=40,top='Dalle'):
        reset(); random.seed(seed); d=D(); h=H(); V=[(0,0,0)]; F=[]; r=[R*(1+.10*noise.noise(Vector((math.cos(a)*2,math.sin(a)*2,seed)))) for a in [6.2832*i/seg for i in range(seg)]]
        for k,(q,z) in enumerate(((.55,0),(.93,0),(1.0,-.35),(1.03,-1.6),(.86,-dep*.25),(.60,-dep*.5),(.32,-dep*.78),(.05,-dep))):
            for i in range(seg): a=6.2832*i/seg; j=0 if k<3 else .16*noise.noise(Vector((math.cos(a)*3,math.sin(a)*3,z*.35+seed))); V.append((math.cos(a)*r[i]*(q+j),math.sin(a)*r[i]*(q+j),z+(0 if k<3 else j*dep*.35)))
        for i in range(seg): F.append((0,1+i,1+(i+1)%seg))
        for k in range(7):
            for i in range(seg): a=1+k*seg+i; b=1+k*seg+(i+1)%seg; F.append((a,a+seg,b+seg,b))
        o=poly(V,F,h,n); o.data.materials.append(d)
        for i,p in enumerate(o.data.polygons): p.material_index=0 if i<seg*2 else 1; p.use_smooth=i>=seg*3
        boxuv(o,5.0); g=G(); rim=poly(*torus((0,0,.02),R*.86,.16,(0,0,1),64,6,.35),g,'rim',True); boxuv(rim); exp([join([rim,o],n)],n)
    island('ile_grande',26,30,3,64); island('ile_moyenne',13,17,5,44); island('ile_petite',6,9,9,30)
    reset(); random.seed(2); d=D(); g=G(); e=E(); ob=[]
    for k in range(5): ob.append(poly(*tube((0,0,k*2.6),(0,0,k*2.6+2.45),1.15-.06*k,1.08-.06*k,8),d)); ob.append(poly(*tube((0,0,k*2.6+2.4),(0,0,k*2.6+2.65),1.2-.06*k,1.2-.06*k,8),g))
    ob+=[poly(*crystal((math.cos(a)*.5,math.sin(a)*.5,12.8),(math.cos(a)*.5,math.sin(a)*.5,1),2.4,.35,5),d) for a in(0,1.6,3.1,4.7)]; ob.append(poly(*tube((0,0,-.4),(0,0,.5),1.7,1.45,8),d))
    for k in range(4): a=k*1.5708; ob.append(poly(*blade((math.cos(a)*1.05,math.sin(a)*1.05,1.0),(0,0,1),4.0,.05,.03,(-math.sin(a),math.cos(a),0)),e))
    for o in ob: boxuv(o,3)
    exp([join(ob,'pilier')],'pilier')
    reset(); d=D(); g=G(); e=E(); ob=[]; N=22
    for i in range(N):
        a=math.pi*i/(N-1); c=(math.cos(a)*6,0,math.sin(a)*7.5); o=box((0,0,0),(1.5,2.0,1.15),d,'v',.06); o.rotation_euler=(0,-a+math.pi/2,0); o.location=c; sel(o); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); ob.append(o)
    ob.append(poly([Vector((v[0],v[1],v[2]*1.25)) for v in torus((0,0,0),5.1,.10,(0,1,0),40,6,1,(0,math.pi))[0]],torus((0,0,0),5.1,.10,(0,1,0),40,6,1,(0,math.pi))[1],e))
    for s in(-1,1): ob.append(box((s*6,0,-1),(2.2,2.6,2.6),d,'b',.1))
    for o in ob: boxuv(o,3)
    exp([join(ob,'arche')],'arche')
    reset(); g=flat('Fer',(.10,.09,.09),.4,1.0); ob=[poly(*[(lambda V,F:([Vector((v[0],v[1],v[2]*1.55)) for v in V],F))(*torus((0,0,i*2.0*1.0/1.55),.62,.16,(1,0,0) if i%2 else (0,1,0),14,6))][0],g,'m',True) for i in range(10)]; o=join(ob,'chaine'); boxuv(o); exp([o],'chaine')
    # sarcophage : coque d'obsidienne qui éclate
    reset(); random.seed(12); m=flat('Obsidienne',(.012,.01,.014),.12,0.); ob=[]
    for i in range(46):
        a=i*2.39996; z=.05+2.75*(i/46); r=.62*math.sin(min(1,.25+(z/2.8)*1.2)*1.57)*(1 if z<2 else 1-(z-2)*.55)+.12; p=Vector((math.cos(a)*r,math.sin(a)*r*.8,z)); V,F=crystal(p,(math.cos(a)*.6+random.uniform(-.2,.2),math.sin(a)*.6+random.uniform(-.2,.2),random.uniform(.25,1.1)),random.uniform(.55,1.05),random.uniform(.20,.34),5); o=poly(V,F,m,f'e{i:02d}'); boxuv(o); sel(o); bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY'); ob.append(o)
    exp(ob,'coque')
def lame():
    """Lame d'obsidienne qui pousse du bras."""
    reset(); random.seed(3); m=flat('Obsidienne',(.012,.01,.014),.12); e=flat('Lueur',(1,.07,.02),.4,0,(1,.06,.02)); ob=[poly(*blade((0,0,-.15),(0,0,1),1.75,.115,.026,(1,0,0),curve=-.09),m),poly(*blade((.012,0,.05),(0,0,1),1.35,.012,.031,(1,0,0),curve=-.085),e)]
    for k in range(5): z=.10+.22*k; ob.append(poly(*crystal((-.07-.01*k,0,z),(-.7,0,1),.26-.03*k,.035,4),m))
    o=join(ob,'lame'); boxuv(o); exp([o],'lame')
def trone():
    """Trône de Juge : monolithe de roche noire, dossier en lames, couronne d'or."""
    reset(); random.seed(8); d=tmat('Roche',T+'ph/dark_rock_02_diff.jpg',T+'ph/dark_rock_02_nor_gl.jpg',.5); g=flat('Or',(.62,.42,.18),.32,1.0); e=flat('Lueur',(1,.7,.3),.4,0,(1,.66,.28)); ob=[]
    for k,(r,z0,z1) in enumerate(((4.6,-1.5,.7),(3.9,.7,1.5),(3.2,1.5,2.4))): ob.append(poly(*tube((0,.3,z0),(0,.3,z1),r,r-.18,10),d)); ob.append(poly(*torus((0,.3,z1-.03),r-.22,.07,(0,0,1),40,6),g,'g',True))
    ob.append(box((0,.2,3.3),(3.0,2.6,1.9),d,'s',.12))
    for x in(-1,1): ob.append(box((x*1.75,.1,3.9),(.65,2.9,3.1),d,'a',.12)); ob.append(poly(*crystal((x*1.75,-1.35,5.5),(0,-.5,1),.9,.24,5),g))
    for k in range(-4,5): a=abs(k); ob.append(poly(*blade((k*.44,1.55+.04*a,2.2),(k*.055,.10,1),11.5-a*1.25-(a%2)*.9,.34,.16,(1,0,0)),d)); ob.append(poly(*blade((k*.44,1.36+.04*a,4.8),(k*.055,.10,1),5.6-a*.7,.045,.05,(1,0,0)),e if a%2==0 else g))
    ob.append(poly(*torus((0,1.75,8.9),2.9,.13,(0,1,-.1),64,8),g,'h',True)); ob.append(poly(*torus((0,1.75,8.9),3.35,.05,(0,1,-.1),64,6),g,'h',True))
    for i in range(18): a=i*math.pi/9; ob.append(poly(*blade((math.cos(a)*3.3,1.75,8.9+math.sin(a)*3.3),(math.cos(a),0,math.sin(a)),1.5 if i%3==0 else .7,.09,.04,(0,1,0)),g))
    for o in ob: boxuv(o,3)
    exp([join(ob,'trone')],'trone')
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]
    for f in a or ['models','houses','chapel','seal','heart','prison']:
        if f=='houses':
            house('maison_a',8.5,6.2,3.2,2.6,1,'plastered_stone_wall',1); house('maison_b',9.5,7,5.7,2.8,2,'medieval_wall_02',2); house('maison_c',7.2,6,3.0,2.7,1,'medieval_wall_02',3,True)
        else: globals()[f]()
