"""Civils réalistes (MakeHuman/MPFB, CC0) recalés sur le squelette commun UE pour partager toutes les animations."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
import glob,numpy as np
DATA=os.path.expanduser('~/.config/blender/4.5/extensions/.user/user_default/mpfb/data/')
def macro(g,age,mus,wei,h,race):
    r={'asian':.0,'caucasian':.0,'african':.0}; r[race]=1.0
    return {'gender':g,'age':age,'muscle':mus,'weight':wei,'height':h,'proportions':.6,'cupsize':.5,'firmness':.5,'race':r}
P={ # genre, macro, peau, habits, chaussures, cheveux
'civil_h1':(macro(1,.62,.55,.55,.5,'caucasian'),'middleage_caucasian_male','male_casualsuit01','shoes01','short01'),
'civil_h2':(macro(1,.45,.6,.45,.55,'african'),'young_african_male','male_elegantsuit01','shoes03','short03'),
'civil_f1':(macro(0,.58,.45,.5,.7,'caucasian'),'middleage_caucasian_female','female_casualsuit01','shoes02','bob01'),
'civil_f2':(macro(0,.58,.5,.5,.85,'asian'),'middleage_asian_female','female_elegantsuit01','shoes02','long01'),
'maelle':(macro(0,.48,.65,.45,.6,'caucasian'),'young_caucasian_female2','male_worksuit01','shoes06','ponytail01')}
Q={'peau':(0,1024,1024),'habit':(1024,1024,1024),'cheveux':(0,0,1024),'chaussures':(1024,0,512),'yeux':(1536,0,512)}  # x,y(bas),taille
def tex_of(o):
    r={}
    for s in o.material_slots:
        if not s.material: continue
        for n in s.material.node_tree.nodes:
            if n.type=='TEX_IMAGE' and n.image:
                k=(n.label+n.name+n.image.name).lower(); r['normal' if 'norm' in k else ('bump' if 'bump' in k else r.get('x','color') if False else ('color' if 'color' not in r and not any(q in k for q in('rough','spec','sss','ao','transl')) else 'z'))]=n.image
    return r
def one(name):
    from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
    reset(); bpy.ops.preferences.addon_enable(module='bl_ext.user_default.mpfb')
    mac,skin_,suit,shoe,hair=P[name]
    b=H.create_human(macro_detail_dict=mac); H.set_character_skin(DATA+f'skins/{skin_}/{skin_}.mhmat',b,skin_type='GAMEENGINE')
    rig=H.add_builtin_rig(b,'game_engine'); parts={'peau':b}
    for key,kind,fo,n in(('habit','Clothes','clothes',suit),('chaussures','Clothes','clothes',shoe),('cheveux','Hair','hair',hair),('yeux','Eyes','eyes','low-poly')):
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
    # atlas 2048
    S=2048; A=np.zeros((S,S,4),np.float32); A[...,3]=1; Nn=np.zeros((S,S,4),np.float32); Nn[...]=(.5,.5,1,1)
    for o in fin:
        k=o.name; x,y,s=Q[k]
        for key,buf in(('color',A),('normal',Nn)):
            im=tex[k].get(key)
            if not im: continue
            im=im.copy(); im.scale(s,s); a=np.empty(s*s*4,np.float32); im.pixels.foreach_get(a); buf[y:y+s,x:x+s]=a.reshape(s,s,4)
        if k!='cheveux': A[y:y+s,x:x+s,3]=1
        uv=o.data.uv_layers; 
        while len(uv)>1: uv.remove(uv[-1])
        uv[0].name='UVMap'
        for l in uv[0].data: l.uv=((x+min(.998,max(.002,l.uv[0]%1.0001))*s)/S,(y+min(.998,max(.002,l.uv[1]%1.0001))*s)/S)
        T=sum(len(p.vertices)-2 for p in o.data.polygons); lim={'peau':3200,'habit':5200,'cheveux':2200,'chaussures':900,'yeux':300}[k]
        if T>lim: deci=o.modifiers.new('D','DECIMATE'); deci.ratio=lim/T; sel(o); bpy.ops.object.modifier_apply(modifier='D')
        skin(o,arm); o.data.materials.clear(); print(name,k,T,{a:b.name for a,b in tex[k].items()})
        for p in o.data.polygons: p.use_smooth=True
    for a,n,fmt in((A,'_a',1),(Nn,'_n',0)):
        im=bpy.data.images.new(name+n,S,S,alpha=bool(fmt)); im.alpha_mode='CHANNEL_PACKED'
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
