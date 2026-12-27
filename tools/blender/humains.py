"""Civils réalistes (MakeHuman/MPFB, CC0) recalés sur le squelette commun UE pour partager toutes les animations."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
import glob,numpy as np
DATA=os.path.expanduser('~/.config/blender/4.5/extensions/.user/user_default/mpfb/data/')
def macro(g,age,mus,wei,h,race):
    r={'asian':.0,'caucasian':.0,'african':.0}; r[race]=1.0
    return {'gender':g,'age':age,'muscle':mus,'weight':wei,'height':h,'proportions':.6,'cupsize':.5,'firmness':.5,'race':r}
P={ # genre, macro, peau, habits, chaussures, cheveux, sourcils, cils, yeux
'civil_h1':(macro(1,.66,.52,.58,.5,'caucasian'),'middleage_caucasian_male','male_casualsuit01','shoes03','short01','eyebrow009','eyelashes01','grey'),
'civil_h2':(macro(1,.50,.6,.45,.55,'african'),'young_african_male','male_casualsuit05','shoes03','afro01','eyebrow008','eyelashes01','brown'),
'civil_f1':(macro(0,.60,.45,.5,.7,'caucasian'),'middleage_caucasian_female','female_casualsuit01','shoes02','braid01','eyebrow001','eyelashes02','green'),
'civil_f2':(macro(0,.55,.5,.5,.85,'asian'),'middleage_asian_female','female_elegantsuit01','shoes04','ponytail01','eyebrow004','eyelashes02','brown'),
'maelle':(macro(0,.48,.65,.45,.6,'caucasian'),'young_caucasian_female2','male_worksuit01','shoes03','ponytail01','eyebrow012','eyelashes02','blue'),
'soldat':(macro(1,.56,.72,.55,.6,'caucasian'),'middleage_caucasian_male','male_casualsuit05','shoes03',None,'eyebrow009','eyelashes01','brown')}
Q={'visage':(0,1024,1024),'habit':(1024,1024,1024),'cheveux':(0,0,1024),'chaussures':(1024,0,512),'yeux':(1536,0,512),'corps':(1024,512,512),'sourcils':(1536,768,256),'cils':(1792,768,256)}  # x,y(bas),taille
CL={'peau':0,'habit':1,'cheveux':2,'chaussures':3,'yeux':4,'sourcils':5,'cils':6,'toile':7,'metal':8,'verre':9,'gant':10}  # matière lue par le shader
def flou(a,k):
    for ax in (0,1):
        c=np.cumsum(np.concatenate([np.take(a,range(-k-1,0),ax),a,np.take(a,range(0,k),ax)],ax),ax); n=a.shape[ax]; a=(np.take(c,range(2*k+1,2*k+1+n),ax)-np.take(c,range(0,n),ax))/(2*k+1)
    return a
def relief(rgb,f):
    """carte de normales tirée du grain de la photo : rides, lèvres, barbe"""
    l=rgb[...,:3]@np.array([.3,.5,.2],np.float32); h=(l-flou(l,14))*.7+(l-flou(l,3))*.9; gx=(np.roll(h,-1,1)-np.roll(h,1,1))*f; gy=(np.roll(h,-1,0)-np.roll(h,1,0))*f; n=np.stack([-gx,-gy,np.ones_like(gx)],-1); n/=np.sqrt((n*n).sum(-1,keepdims=True)); return np.concatenate([n*.5+.5,np.ones_like(gx)[...,None]],-1).astype(np.float32)
def lire(im,s=None):
    im=im.copy()
    if s: im.scale(s,s)
    w,h=im.size; a=np.empty(w*h*4,np.float32); im.pixels.foreach_get(a); return a.reshape(h,w,4)
def sans_logo(a):
    """le dessin orange du t-shirt et ses liserés prennent la couleur du tissu voisin"""
    m=((a[...,0]>a[...,2]*.92)&(a[...,0]>.25)); b=((a[...,2]>a[...,0]*1.6)&(a[...,2]>.2)); c=np.median(a[b][:,:3],0); g=flou(m.astype(np.float32),3)[...,None].clip(0,1)**.35; z=flou(b.astype(np.float32),60)[...,None]; k=g*(z>.12); l=np.random.default_rng(1).normal(1,.05,a.shape[:2])[...,None]; a[...,:3]=a[...,:3]*(1-k)+c*l*k
    m2=((a[...,:3].max(-1)-a[...,:3].min(-1)<.12)&(a[...,2]>.5)&(z[...,0]>.55))[...,None]; m2=flou(m2.astype(np.float32),2).clip(0,1)**.5; a[...,:3]=a[...,:3]*(1-m2)+c*m2; return a
def tex_of(o):
    r={}
    for s in o.material_slots:
        if not s.material: continue
        for n in s.material.node_tree.nodes:
            if n.type=='TEX_IMAGE' and n.image:
                k=(n.label+n.name+n.image.name).lower(); r['normal' if 'norm' in k else ('bump' if 'bump' in k else r.get('x','color') if False else ('color' if 'color' not in r and not any(q in k for q in('rough','spec','sss','ao','transl')) else 'z'))]=n.image
    return r
def equiper(fin,arm,J):
    """casque à couvre-casque, lunettes relevées, cache-cou, gilet porte-plaques, genouillères, sac, fusil"""
    from cast import tube,torus,boxe
    D={o.name:o for o in fin}; pe=D['peau']; ha=D['habit']; R=[]; ey=D['yeux'].data.vertices; ec=sum((v.co for v in ey),Vector())/len(ey); zt=max(v.co.z for v in pe.data.vertices); ytop=[v.co.y for v in pe.data.vertices if v.co.z>zt-.05]; hc=Vector((0,(min(v.co.y for v in pe.data.vertices if abs(v.co.z-(zt-.05))<.02)+max(v.co.y for v in pe.data.vertices if abs(v.co.z-(zt-.05))<.02))/2+.004,zt-.085))
    def ob(n,V,F,b,sm=True):
        o=new_mesh(n,V,F,None,sm); bind(o,arm,b); R.append(o); return o
    # coque : demi-ellipsoïde dont le bord descend sur la nuque et remonte au-dessus des oreilles
    V=[];F=[];n=40;m=14
    def rim(a): cy=math.cos(a); return -.018-.052*smooth(-.1,-.8,cy)-.030*math.exp(-((abs(math.sin(a))-1)/.10)**2)+.030*smooth(.35,.95,cy)
    for ep in(1.0,.93):
        for j in range(m+1):
            for i in range(n):
                a=6.28318*i/n; b=1.5708*j/m; zr=rim(a); r=math.sin(b)**.82; rr=1+.035*(j==m); V.append(hc+Vector((math.sin(a)*.118*r*ep*rr,-math.cos(a)*.142*r*ep*rr,zr+(.118*ep-zr)*max(0,math.cos(b))**.80+.006*math.sin(a*9+j)*(ep==1)*(.25))))
    for q in range(2):
        for j in range(m):
            for i in range(n): k=(i+1)%n; o0=q*(m+1)*n; f=(o0+j*n+i,o0+j*n+k,o0+(j+1)*n+k,o0+(j+1)*n+i); F.append(f if q else f[::-1])
    e0=m*n; e1=(m+1)*n+m*n
    for i in range(n): k=(i+1)%n; F.append((e0+i,e0+k,e1+k,e1+i))
    ob('toile',V,F,'Head')
    # sangle élastique, lunettes relevées sur le front, rails latéraux, support de vision nocturne
    Hh='Head'; ob('metal',*merge_lists([torus(hc+Vector((0,0,.030)),.128,.0085,(0,.10,1),44,6,flat=1.6)]),Hh)
    for v in R[-1].data.vertices: d=v.co-hc; v.co=hc+Vector((d.x*.93,d.y*1.115,d.z))
    gp=[];gv=[]
    for s in(-1,1): gp.append(torus(hc+Vector((s*.034,-.146,.040)),.030,.008,(s*.30,-1,.25),20,7)); gv.append(torus(hc+Vector((s*.034,-.149,.041)),.0135,.0135,(s*.30,-1,.25),18,6,flat=.35)); gp.append(boxe(hc+Vector((s*.121,-.005,.004)),(.005,.050,.009)))
    gp.append(boxe(hc+Vector((0,-.150,.042)),(.012,.006,.010))); gp.append(boxe(hc+Vector((0,-.139,.078)),(.016,.008,.018))); ob('metal',*merge_lists(gp),Hh); ob('verre',*merge_lists(gv),Hh)
    st=[]
    for s in(-1,1):
        P_=[hc+Vector((s*.108,-.045,-.012)),hc+Vector((s*.082,-.070,-.085)),hc+Vector((s*.040,-.098,-.140)),hc+Vector((0,-.106,-.150))]
        for a,b in zip(P_,P_[1:]): st.append(tube(a,b,.0055,.0055,6))
        st.append(tube(hc+Vector((s*.108,.040,-.045)),P_[1],.0045,.0045,6))
    ob('toile',*merge_lists(st),Hh)
    ck=region_shell(pe,arm,('Head','neck_01','spine_03','clavicle_l','clavicle_r'),.010,'toile',.3,.004,8,lambda c:c.z<ec.z-.050 and c.z>J['neck_01'].z-.12 and abs(c.x)<.14); R.append(ck)
    # gilet : coque du torse, panneaux, sangles MOLLE, poches
    zs=J['spine_03'].z; zp=J['pelvis'].z; gi=region_shell(ha,arm,('spine_01','spine_02','spine_03','clavicle_l','clavicle_r'),.020,'toile',.45,.014,10,lambda c:c.z<zs+.215 and c.z>zp+.10 and abs(c.x)<.175); R.append(gi)
    from mathutils.bvhtree import BVHTree
    bv=BVHTree.FromPolygons([v.co[:] for v in gi.data.vertices],[p.vertices[:] for p in gi.data.polygons])
    def pose(x,z,av=True):
        o=Vector((x,-1 if av else 1,z)); h=bv.ray_cast(o,Vector((0,1 if av else -1,0))); return h[0] if h[0] else Vector((x,-.13 if av else .13,z))
    pk=[];mo=[]
    def poche(x,z,sx,sy,sz,av=True):
        p=pose(x,z,av); d=-1 if av else 1; pk.append(boxe(p+Vector((0,d*sy*.8,0)),(sx,sy,sz),.86)); pk.append(boxe(p+Vector((0,d*sy*.95,sz*.78)),(sx*1.06,sy*1.12,sz*.30),.9)); mo.append(boxe(p+Vector((0,d*sy*2.02,sz*.52)),(sx*.22,.003,sz*.42)))
    zb=zp+.175
    for x in(-.105,-.036,.036,.105): poche(x,zb,.030,.017,.062)
    poche(.085,zs+.10,.036,.013,.034); poche(-.090,zs+.095,.026,.018,.052)
    for z in(zs-.02,zs+.015,zs+.05):
        for x in range(-6,7): p=pose(x*.021,z); mo.append(boxe(p+Vector((0,-.003,0)),(.0095,.003,.0075)))
    b0=pose(0,zs-.02,False); pk.append(boxe(b0+Vector((0,.055,.0)),(.135,.058,.185),.90)); pk.append(boxe(b0+Vector((0,.125,-.055)),(.095,.026,.095),.88)); pk.append(boxe(b0+Vector((0,.060,.175)),(.140,.066,.030),.82))
    for s in(-1,1): pk.append(tube(b0+Vector((s*.05,.145,-.14)),b0+Vector((s*.05,.145,.10)),.006,.006,6)); pk.append(tube(b0+Vector((s*.150,.05,-.13)),b0+Vector((s*.150,.05,.05)),.040,.040,12))
    mo.append(tube(pose(-.090,zs+.15)+Vector((0,-.03,-.02)),pose(-.090,zs+.15)+Vector((-.012,-.02,.20)),.0032,.0018,6))
    def lissé(o,w):
        sel(o); m=o.modifiers.new('B','BEVEL'); m.width=w; m.segments=2; m.limit_method='ANGLE'
        while o.modifiers[0].name!='B': bpy.ops.object.modifier_move_up(modifier='B')
        bpy.ops.object.modifier_apply(modifier='B')
    lissé(ob('toile',*merge_lists(pk),'spine_02'),.007); ob('toile',*merge_lists(mo),'spine_02')
    # ceinture, genouillères, étui
    be=region_shell(ha,arm,('pelvis','spine_01','thigh_l','thigh_r'),.016,'toile',.4,.010,4,lambda c:abs(c.z-(zp+.055))<.030); R.append(be)
    for S,s in(('l',1),('r',-1)):
        k=J[f'calf_{S}']; R.append(region_shell(ha,arm,(f'calf_{S}',f'thigh_{S}'),.018,'metal',.4,.010,5,lambda c,k=k:(c-k).length<.105 and c.y<k.y+.005 and abs(c.z-k.z)<.075)); R[-1]['lisse']=1
    t=J['thigh_r'].lerp(J['calf_r'],.38); ob('metal',*merge_lists([boxe(t+Vector((-.105,0,0)),(.016,.036,.085),.85),boxe(t+Vector((-.105,.012,.090)),(.012,.018,.030))]),'thigh_r'); ob('toile',*merge_lists([torus(t+Vector((-.004,.004,dz)),.094,.007,(0,0,1),24,5,flat=2.2) for dz in(-.05,.05)]),'thigh_r')
    # fusil : boîtier, garde-main à rails, canon, cache-flamme, chargeur courbe, crosse, viseur
    from cast import fusil
    h=Vector(bpos(arm,'hand_r',1.35))+Vector((0,-.03,-.035)); V,F=fusil(h); 
    V=[h+Vector(((v-h).y,-(v-h).z,-(v-h).x)) for v in V]; ob('metal',V,F,'hand_r',False)
    return R
def smooth(a,b,x): t=max(0,min(1,(x-a)/(b-a))); return t*t*(3-2*t)
def one(name):
    from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
    reset(); bpy.ops.preferences.addon_enable(module='bl_ext.user_default.mpfb')
    mac,skin_,suit,shoe,hair,brow,lash,oeil=P[name]
    b=H.create_human(macro_detail_dict=mac); H.set_character_skin(DATA+f'skins/{skin_}/{skin_}.mhmat',b,skin_type='GAMEENGINE')
    rig=H.add_builtin_rig(b,'game_engine'); parts={'peau':b}
    for key,kind,fo,n in(('habit','Clothes','clothes',suit),('chaussures','Clothes','clothes',shoe),('cheveux','Hair','hair',hair),('yeux','Eyes','eyes','low-poly'),('sourcils','Eyebrows','eyebrows',brow),('cils','Eyelashes','eyelashes',lash)):
        if n is None: continue
        f=glob.glob(DATA+f'{fo}/{n}/*.mhclo')
        parts[key]=H.add_mhclo_asset(f[0],b,asset_type=kind,subdiv_levels=0,material_type='GAMEENGINE')
    dg=bpy.context.evaluated_depsgraph_get
    # aligne la pose du squelette MakeHuman sur la pose T du squelette commun
    old=set(bpy.data.objects); arm,bb,_=base(keep=()); bpy.data.objects.remove(bb)
    for o in set(bpy.data.objects)-old-{arm}: bpy.data.objects.remove(o)
    nm={x.name.lower():x.name for x in arm.data.bones}; bpy.context.view_layer.objects.active=rig; rig.select_set(True); bpy.ops.object.mode_set(mode='POSE')
    CH={'clavicle':'upperarm','upperarm':'lowerarm','lowerarm':'hand','hand':'middle_01','thigh':'calf','calf':'foot','foot':'ball'}
    for f in('index','middle','ring','pinky','thumb'): CH[f+'_01']=f+'_02'; CH[f+'_02']=f+'_03'
    def child(n):
        k,s=n[:-2],n[-2:]; return CH[k]+s if k in CH else None
    order=[x.name for x in rig.data.bones if x.name[-2:] in('_l','_r')]
    for n in order:
        c=child(n)
        if not c or c not in rig.pose.bones or n not in arm.data.bones: continue
        bpy.context.view_layer.update(); pb=rig.pose.bones[n]; cur=(rig.pose.bones[c].head-pb.head).normalized(); tgt=(arm.data.bones[c].head_local-arm.data.bones[n].head_local).normalized()
        q=cur.rotation_difference(tgt); M=Matrix.Translation(pb.head)@q.to_matrix().to_4x4()@Matrix.Translation(-pb.head); pb.matrix=M@pb.matrix
    bpy.context.view_layer.update(); J={nm[p.name.lower()]:(rig.matrix_world@p.head).copy() for p in rig.pose.bones if p.name.lower() in nm}; bpy.ops.object.mode_set(mode='OBJECT')
    # fige les maillages
    fin=[]; tex={}
    for k,o in parts.items():
        tex[k]=tex_of(o); 
        for m in o.modifiers:
            if m.type=='SUBSURF': m.show_viewport=False
        e=o.evaluated_get(dg()); me=bpy.data.meshes.new_from_object(e,preserve_all_data_layers=True,depsgraph=dg()); n=bpy.data.objects.new(k,me); bpy.context.scene.collection.objects.link(n); n.matrix_world=o.matrix_world
        for g in o.vertex_groups: n.vertex_groups.new(name=g.name)
        for g in list(n.vertex_groups):
            if g.name.lower() in nm: g.name=nm[g.name.lower()]
        good={nm[x] for x in nm}
        if k=='peau':
            idx={g.index for g in n.vertex_groups if g.name=='body'}; idg={g.index for g in n.vertex_groups if g.name.startswith('Delete')}; bm=bmesh.new(); bm.from_mesh(me); dl=bm.verts.layers.deform.active
            bmesh.ops.delete(bm,geom=[v for v in bm.verts if not any(i in v[dl] for i in idx) or any(i in v[dl] for i in idg)],context='VERTS'); bm.to_mesh(me); bm.free()
        for g in list(n.vertex_groups):
            if g.name not in good: n.vertex_groups.remove(g)
        sel(n); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); fin.append(n)
    # squelette commun aux proportions de l'humain
    sel(arm); bpy.ops.object.mode_set(mode='EDIT')
    for eb in arm.data.edit_bones: eb.use_connect=False
    for eb in arm.data.edit_bones:
        if eb.name in J and eb.name!='root': d=eb.tail-eb.head; eb.head=J[eb.name]; eb.tail=eb.head+d
    for eb in arm.data.edit_bones:
        if 'leaf' in eb.name and eb.parent: d=eb.tail-eb.head; eb.head=eb.parent.tail; eb.tail=eb.head+d
    bpy.ops.object.mode_set(mode='OBJECT')
    if hair in('short04','afro01'):
        hd=[v.co for v in {o.name:o for o in fin}['cheveux'].data.vertices]; hc=sum(hd,Vector())/len(hd)
        for v in {o.name:o for o in fin}['cheveux'].data.vertices: v.co+=(v.co-hc).normalized()*.0055
        if hair=='short04':   # mèches volantes posées à plat sur le front : retirées
            o={o.name:o for o in fin}['cheveux']; ym=min(v.y for v in hd); bm=bmesh.new(); bm.from_mesh(o.data); ul=bm.loops.layers.uv[0]
            bmesh.ops.delete(bm,geom=[f for f in bm.faces if all(l[ul].uv.y<.52 for l in f.loops) and f.calc_center_median().y<ym+.05],context='FACES'); bm.to_mesh(o.data); bm.free()
    # la chaussure s'arrête sous l'ourlet, la peau couverte disparaît : rien ne traverse le tissu
    D={o.name.split('.')[0]:o for o in fin}; ourlet=min(v.co.z for v in D['habit'].data.vertices)
    def oter(o,f):
        bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[v for v in bm.verts if f(v.co)],context='VERTS'); bm.to_mesh(o.data); bm.free()
    if ourlet<.25:
        oter(D['chaussures'],lambda c:c.z>ourlet+.035); oter(D['peau'],lambda c:c.z<ourlet+.55)
        for v in D['habit'].data.vertices:
            if v.co.z<ourlet+.09: k=1.10-.10*(v.co.z-ourlet)/.09; q=J['foot_l'] if v.co.x>0 else J['foot_r']; v.co.x=q.x+(v.co.x-q.x)*k; v.co.y=q.y+(v.co.y-q.y)*k
    if name=='soldat': xm=abs(J['hand_l'].x)-.05; oter(D['peau'],lambda c:c.z<J['spine_03'].z+.10 and abs(c.x)<xm); fin+=equiper(fin,arm,J)
    # atlas 2048 : le visage a son propre carré
    S=2048; A=np.zeros((S,S,4),np.float32); A[...,3]=1; Nn=np.zeros((S,S,4),np.float32); Nn[...]=(.5,.5,1,1)
    zc=J[nm['neck_01']].z-.02
    for o in fin:
        k=o.name.split('.')[0]; uv=o.data.uv_layers
        if k in('toile','metal','verre'):
            u=uv.get('UVMap') or uv.new(name='UVMap')
            for l in u.data: l.uv=(.873,.30)
        else:
            while len(uv)>1: uv.remove(uv[-1])
            uv[0].name='UVMap'; u=uv[0]; src=tex[k].get('color')
            if k=='yeux': src=bpy.data.images.load(DATA+f'eyes/materials/{oeil}_eye.png')
            if k in('sourcils','cils'): src=bpy.data.images.load(glob.glob(DATA+('eyebrows/%s/*.png'%brow if k=='sourcils' else 'eyelashes/%s/*.png'%lash))[0])
            if k=='peau':
                P0=o.data.polygons; tete=[p.index for p in P0 if all(u.data[li].uv[0]>.725 and .275<u.data[li].uv[1]<.725 for li in p.loop_indices)]; st=set(tete); full=lire(src); H,Wd=full.shape[:2]; hn=relief(full,2.6)
                for lab,ids in(('visage',tete),('corps',[p.index for p in P0 if p.index not in st])):
                    if not ids: continue
                    L=[li for i_ in ids for li in P0[i_].loop_indices]; c=np.array([u.data[li].uv[:] for li in L]); lo=c.min(0)-.004; hi=c.max(0)+.004; f=(hi-lo).max(); x,y,sz=Q[lab]; print('UV',lab,lo,hi)
                    g=np.clip(((np.arange(sz)+.5)/sz*f+lo[0])*Wd,0,Wd-1).astype(int); gy=np.clip(((np.arange(sz)+.5)/sz*f+lo[1])*H,0,H-1).astype(int)
                    for buf,im in((A,full),(Nn,hn)): buf[y:y+sz,x:x+sz]=im[np.ix_(gy,g)]
                    A[y:y+sz,x:x+sz,3]=1
                    for li,q in zip(L,c): u.data[li].uv=((x+(q[0]-lo[0])/f*sz)/S,(y+(q[1]-lo[1])/f*sz)/S)
            else:
                x,y,sz=Q[k]; a=lire(src,sz)
                if k=='habit':
                    ao=glob.glob(DATA+f'clothes/{suit}/*_ao.png')
                    if ao: a[...,:3]*=(.35+.65*lire(bpy.data.images.load(ao[0]),sz)[...,:1])
                    if suit=='female_casualsuit01': a=sans_logo(a)
                if k=='cheveux': l=a[...,:3].mean(-1,keepdims=True); a[...,:3]*=np.minimum(1,{'civil_h2':.05,'civil_f2':.09,'civil_f1':.16,'civil_h1':.20}.get(name,.30)/np.maximum(l,1e-3))
                if k=='cheveux' or k in('sourcils','cils'): Nn[y:y+sz,x:x+sz]=relief(a,3.0 if k=='cheveux' else 0)
                else: a[...,3]=1
                nn=tex[k].get('normal')
                if nn: Nn[y:y+sz,x:x+sz]=lire(nn,sz)
                A[y:y+sz,x:x+sz]=a
                for l in u.data: l.uv=((x+min(.998,max(.002,l.uv[0]%1.0001))*sz)/S,(y+min(.998,max(.002,l.uv[1]%1.0001))*sz)/S)
        T=sum(len(p.vertices)-2 for p in o.data.polygons); lim={'peau':9000,'habit':8000,'cheveux':5000,'chaussures':1400,'yeux':600,'sourcils':500,'cils':700}.get(k,99999)
        if T>lim: deci=o.modifiers.new('D','DECIMATE'); deci.ratio=lim/T; sel(o); bpy.ops.object.modifier_apply(modifier='D')
        if k not in('toile','metal','verre'): skin(o,arm)
        if any(len(p.vertices)>4 for p in o.data.polygons):
            bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4]); bm.to_mesh(o.data); bm.free()
        # position de repos et matière : UV2=(x,z), UV3=(y,matière)
        me=o.data; u2=me.uv_layers.new(name='R1'); u3=me.uv_layers.new(name='R2')
        for p in me.polygons:
            c=CL[k]
            if name=='soldat' and k=='peau' and abs(p.center.x)>.3: c=CL['gant']
            for li in p.loop_indices: v=me.vertices[me.loops[li].vertex_index].co; u2.data[li].uv=(v.x,v.z); u3.data[li].uv=(v.y,c*.1)
        me.uv_layers.active=me.uv_layers['UVMap']; me.uv_layers['UVMap'].active_render=True
        o.data.materials.clear(); print(name,k,T)
        for p in o.data.polygons: p.use_smooth=k!='metal' or 'lisse' in o
    for a,n,fmt in((A,'_a',1),(Nn,'_n',0)):
        im=bpy.data.images.new(name+n,S,S,alpha=True); im.alpha_mode='CHANNEL_PACKED'
        if not fmt: im.colorspace_settings.name='Non-Color'
        im.pixels.foreach_set(a.ravel()); im.filepath_raw=OUT+name+n+'.png'; im.file_format='PNG'; im.save()
    o=join(fin,name.capitalize()); mt,nt,bs=mat_nodes('Corps'); o.data.materials.append(mt)
    for p in o.data.polygons: p.material_index=0
    for m in [m for m in o.modifiers if m.type=='ARMATURE'][1:]: o.modifiers.remove(m)
    print('TRIS',name,sum(len(p.vertices)-2 for p in o.data.polygons),'hanche',J['pelvis'].z)
    export([o],arm,name+'.glb')
    ti=nt.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images[name+'_a']; nt.links.new(ti.outputs[0],bs.inputs['Base Color']); nt.links.new(ti.outputs[1],bs.inputs['Alpha']); bs.inputs['Roughness'].default_value=.6
    if '--look' in sys.argv:
        for z in list(bpy.data.objects):
            if z not in(o,arm): bpy.data.objects.remove(z)
        # pose test : anim marche du pack
        old=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath='/opt/src/raw/ual1.glb')
        for z in set(bpy.data.objects)-old: z.hide_render=True
        act=[a for a in bpy.data.actions if a.name.startswith('Idle_Talking')][0]; arm.animation_data_create(); arm.animation_data.action=act; arm.animation_data.action_slot=act.slots[0]; bpy.context.scene.frame_set(20)
        preview(WORK+name+'.png',(0,0,.95),(1.0,-3.2,1.3),46,(480,760),12,(.35,.36,.4))
if __name__=='__main__':
    for n in [a for a in sys.argv[sys.argv.index('--')+1:] if not a.startswith('-')] or P: one(n)
