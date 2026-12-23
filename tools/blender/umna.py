"""L'Umna : corps d'obsidienne fêlée, couronne d'éclats, yeux blancs."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
FILM='--film' in sys.argv; SIZE=2048
def obsidian(name,cracks=1.0,scale=1.0,muscle=None):
    m,nt,b=mat_nodes(name); n=N(nt)
    co=n.add('ShaderNodeTexCoord').outputs['Object']
    w=n.noise(3.2*scale,4,vec=co); wv=n.add('ShaderNodeVectorMath',operation='MULTIPLY_ADD'); n.link(w.outputs['Color'],wv.inputs[0]); wv.inputs[1].default_value=(.10/scale,)*3; n.link(co,wv.inputs[2]); v=wv.outputs[0]
    # facettes conchoïdales : plans inclinés par cellule
    vo=n.voro(15*scale,'F1',v); cell=n.add('ShaderNodeVectorMath',operation='SUBTRACT'); n.link(v,cell.inputs[0]); n.link(vo.outputs['Position'],cell.inputs[1])
    rnd=n.add('ShaderNodeVectorMath',operation='SUBTRACT'); n.link(vo.outputs['Color'],rnd.inputs[0]); rnd.inputs[1].default_value=(.5,.5,.5)
    dot=n.add('ShaderNodeVectorMath',operation='DOT_PRODUCT'); n.link(cell.outputs[0],dot.inputs[0]); n.link(rnd.outputs[0],dot.inputs[1]); facet=dot.outputs['Value']
    # grandes fêlures + réseau fin
    big=n.voro(5.2*scale,'DISTANCE_TO_EDGE',v).outputs[0]; fin=n.voro(17*scale,'DISTANCE_TO_EDGE',v).outputs[0]
    gate=n.ramp(n.noise(2.6*scale,3,vec=co).outputs[0],[(.50,(0,0,0)),(.66,(1,1,1))])
    var=n.ramp(n.noise(4.5*scale,2,vec=co).outputs[0],[(.36,(3.6,3.6,3.6)),(.66,(1,1,1))])
    big=n.math('MULTIPLY',big,var)
    cb=n.ramp(big,[(0,(1,1,1)),(.0045,(.8,.8,.8)),(.013,(.10,.10,.10)),(.05,(0,0,0))])
    cf=n.ramp(fin,[(0,(1,1,1)),(.008,(.4,.4,.4)),(.022,(0,0,0))])
    crack=n.math('MAXIMUM',cb,n.math('MULTIPLY',cf,n.math('MULTIPLY',gate,.55)),clamp=True)
    if cracks<1: crack=n.math('MULTIPLY',crack,cracks)
    # micro-éclats concentriques
    rip=n.math('SINE',n.math('MULTIPLY',vo.outputs['Distance'],95*scale))
    h=n.math('ADD',n.math('MULTIPLY',facet,17*scale),n.math('MULTIPLY',n.math('MULTIPLY',rip,n.math('SUBTRACT',1,gate,clamp=True)),.0045))
    h=n.math('SUBTRACT',h,n.math('MULTIPLY',crack,.42))
    nrm=None
    if muscle:
        t=n.add('ShaderNodeTexImage'); t.image=bpy.data.images.load(BASE+muscle,check_existing=True); t.image.colorspace_settings.name='Non-Color'
        nm=n.add('ShaderNodeNormalMap'); nm.inputs[0].default_value=1.25; nm.uv_map='UVMap'; n.link(t.outputs[0],nm.inputs[1]); nrm=nm.outputs[0]
    bp=n.bump(h,.85,.012/scale,nrm); n.link(bp,b.inputs['Normal'])
    ro=n.ramp(n.noise(22*scale,5,vec=co).outputs[0],[(.3,(.10,.10,.10)),(.7,(.34,.34,.34))]); ro=n.math('ADD',ro,n.math('MULTIPLY',crack,.4),clamp=True)
    n.link(ro,b.inputs['Roughness'])
    b.inputs['Base Color'].default_value=(.012,.010,.014,1); b.inputs['IOR'].default_value=1.65; b.inputs['Specular IOR Level'].default_value=.8; b.inputs['Coat Weight'].default_value=.6; b.inputs['Coat Roughness'].default_value=.06
    n.link(n.ramp(crack,[(0,(0,0,0)),(.25,(.25,.003,.001)),(.75,(1,.035,.008)),(1,(1,.16,.05))]),b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=9
    nt['crack']=1; m['s']=1
    return m,crack,ro
def build(low=True):
    reset(); random.seed(4)
    arm,body,ex=base('Male'); eyes=ex[0]
    # silhouette : plus grand torse, tête lissée (visage de pierre), mains griffues
    for v in body.data.vertices:
        c=v.co
        if c.z>1.05 and abs(c.x)<.3: k=min(1,(c.z-1.05)/.25)*(1 if c.z<1.5 else max(0,1-(c.z-1.5)/.1)); c.x*=1+.07*k; c.y=.02+(c.y-.02)*(1+.06*k)
    m,crack,ro=obsidian('Obsidienne',muscle='T_Superhero_Male_Normal.png')
    body.data.materials.clear(); body.data.materials.append(m)
    ms,cs,rs=obsidian('Eclats',cracks=.8,scale=1.25)
    parts=[]
    def sh(bone,p,d,l,r,**k):
        v,f=crystal(p,d,l,r,**k); o=new_mesh('e',v,f,ms); bind(o,arm,bone); parts.append(o)
    H=bpos(arm,'Head',1)
    # couronne : éclats rayonnants penchés vers l'arrière
    for i,(a,l,r) in enumerate([(-78,.17,.026),(-52,.25,.030),(-26,.33,.033),(0,.27,.030),(26,.35,.034),(52,.24,.030),(78,.18,.026)]):
        a=math.radians(a); p=Vector((math.sin(a)*.082,.045,1.745+math.cos(a)*.050)); sh('Head',p,(math.sin(a)*.95,.62,math.cos(a)*.95+.15),l,r,bend=(0,.10,0.05))
    for s in (-1,1):
        sh('Head',(s*.076,-.01,1.66),(s*.55,.85,.25),.16,.02); sh('Head',(s*.055,-.045,1.592),(s*.35,-.15,-1),.055,.014)
        S='l' if s>0 else 'r'
        for k,(dx,dz,l,r,dy) in enumerate([(.20,.055,.26,.050,.02),(.255,.045,.34,.052,.055),(.30,.035,.22,.042,.03),(.225,.05,.17,.036,-.04)]):
            sh(f'upperarm_{S}' if k!=0 else f'clavicle_{S}',(s*dx,.065+dy-.02,1.475+dz),(s*(.35+.25*k),.30+dy*3,1),l,r,bend=(s*.12,.06,0))
        for k in range(4):
            t=.18+.21*k; p=bpos(arm,f'lowerarm_{S}',t)+Vector((0,.045,.012)); sh(f'lowerarm_{S}',p,(s*-.75,.95,.35),.20-.022*k,.026)
        for k in range(3):
            p=bpos(arm,f'calf_{S}',.10+.22*k)+Vector((s*.045,-.02,0)); sh(f'calf_{S}',p,(s*.75,.25,.95),.12-.02*k,.022)
        sh(f'calf_{S}',bpos(arm,f'calf_{S}',.0)+Vector((0,-.075,.02)),(0,-.55,1),.12,.032)
        for f in ('index','middle','ring','pinky','thumb'):
            b=arm.data.bones[f'{f}_03_{S}']; d=(b.tail_local-b.head_local).normalized(); sh(f'{f}_03_{S}',b.tail_local-d*.012,d,.050,.0085,sides=4)
    for k in range(7):
        t=k/6; z=1.52-.52*t; y=.115+.045*math.sin(t*3.1)+(.02 if k<3 else 0); bone='spine_03' if z>1.32 else ('spine_02' if z>1.18 else ('spine_01' if z>1.07 else 'pelvis'))
        sh(bone,(0,y,z),(0,1,.75),.24-.13*t,.034-.010*t,bend=(0,0,.12))
    for s in (-1,1):
        for k in range(3): sh('pelvis',(s*(.09+.035*k),-.055+.045*k,1.0-.01*k),(s*.35,-.35+.3*k,-1),.24-.03*k,.040,sides=5)
        for k in range(2): sh('spine_03',(s*(.075+.055*k),-.125+.012*k,1.43+.012*k),(s*.55,-.75,.55),.075,.024)
    sharp=join(parts,'Eclats')
    if not low: return arm,body,eyes,sharp,m,ms,crack,cs
    uv_box(sharp)
    # partage d'atlas : corps à gauche 80 %, éclats bande de droite
    for u in body.data.uv_layers[0].data: u.uv=(u.uv[0]*.80,u.uv[1])
    # la carte de muscles doit garder ses UV d'origine : seconde couche
    uv2=body.data.uv_layers.new(name='UVold')
    for a,b_ in zip(uv2.data,body.data.uv_layers['UVMap'].data): a.uv=(b_.uv[0]/.80,b_.uv[1])
    [x for x in m.node_tree.nodes if x.type=='NORMAL_MAP'][0].uv_map='UVold'
    um=m.node_tree.nodes.new('ShaderNodeUVMap'); um.uv_map='UVold'; ti=[x for x in m.node_tree.nodes if x.type=='TEX_IMAGE'][0]; m.node_tree.links.new(um.outputs[0],ti.inputs[0])
    for u in sharp.data.uv_layers[0].data: u.uv=(.805+u.uv[0]*.19,u.uv[1])
    sharp.data.uv_layers.new(name='UVold')
    o=join([sharp,body],'Umna'); o.data.uv_layers.active=o.data.uv_layers['UVMap']; o.data.uv_layers['UVMap'].active_render=True; skin(o,arm)
    # coupe nette des normales : obsidienne = arêtes
    return arm,o,eyes,m,ms,crack,cs,ro,rs
if __name__=='__main__':
    arm,o,eyes,m,ms,crack,cs,ro,rs=build()
    print('TRIS',sum(len(p.vertices)-2 for p in o.data.polygons))
    if '--look' in sys.argv:
        e,nt,b=mat_nodes('Oeil'); b.inputs['Emission Color'].default_value=(1,.97,.93,1); b.inputs['Emission Strength'].default_value=14; eyes.data.materials.clear(); eyes.data.materials.append(e)
        preview(WORK+'umna.png'); 
        c=bpy.context.scene.camera; c.location=(.35,-1.0,1.62); c.rotation_euler=(Vector((0,0,1.62))-c.location).to_track_quat('-Z','Y').to_euler(); bpy.context.scene.render.filepath=WORK+'umna_face.png'; bpy.ops.render.render(write_still=True); sys.exit()
    nI=image('n',SIZE,col=(.5,.5,1,1)); bake(o,'NORMAL',nI,4); save(nI,'umna_n.png')
    cI=image('c',SIZE); emit_bake(o,{'Obsidienne':crack,'Eclats':cs},cI); rI=image('r',SIZE); emit_bake(o,{'Obsidienne':ro,'Eclats':rs},rI)
    aI=image('a',SIZE); bake(o,'AO',aI,24)
    save(pack(cI,rI,aI,'umna_m',SIZE),'umna_m.png')
    o.data.uv_layers.remove(o.data.uv_layers['UVold'])
    o.data.materials.clear(); a,_,_=mat_nodes('Corps'); o.data.materials.append(a)
    for p in o.data.polygons: p.material_index=0
    e,_,_=mat_nodes('Yeux'); eyes.data.materials.clear(); eyes.data.materials.append(e); eyes.name='Yeux'
    export([o,eyes],arm,'umna.glb')
