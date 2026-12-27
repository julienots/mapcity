"""L'Umna : corps d'obsidienne fêlée, couronne d'éclats, yeux blancs."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from charlib import *
CHAMP={}; FILM='--film' in sys.argv; SIZE=2048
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
    champ=n.math('MAXIMUM',n.math('SUBTRACT',1,n.math('DIVIDE',big,.040),clamp=True),n.math('MULTIPLY',n.math('SUBTRACT',1,n.math('DIVIDE',fin,.05),clamp=True),n.math('MULTIPLY',gate,.80)))
    cf=n.ramp(fin,[(0,(1,1,1)),(.008,(.4,.4,.4)),(.022,(0,0,0))])
    crack=n.math('MAXIMUM',cb,n.math('MULTIPLY',cf,n.math('MULTIPLY',gate,.55)),clamp=True)
    geo=n.add('ShaderNodeSeparateXYZ'); n.link(co,geo.inputs[0]); X,Y,Z=geo.outputs
    def bosse(ax,c,r): return n.math('POWER',n.math('DIVIDE',n.math('SUBTRACT',ax,c),r),2)
    def tache(cx,cy,cz,rx,ry,rz): return n.math('EXPONENT',n.math('MULTIPLY',n.math('ADD',n.math('ADD',bosse(X,cx,rx),bosse(Y,cy,ry)),bosse(Z,cz,rz)),-1))
    foyer=n.math('MAXIMUM',tache(.0,-.14,1.38,.15,.16,.17),tache(0,.14,1.30,.07,.12,.36))
    for sx in(-1,1): foyer=n.math('MAXIMUM',foyer,n.math('MULTIPLY',tache(sx*.66,0,1.45,.13,.3,.3),.75))
    rare=n.ramp(n.noise(3.1,1,vec=co).outputs[0],[(.52,(0,0,0)),(.62,(1,1,1))])
    foyer=n.math('MAXIMUM',foyer,n.math('MULTIPLY',rare,.34),clamp=True); crack=n.math('MULTIPLY',crack,n.math('MULTIPLY',foyer,cracks)); CHAMP[name]=n.math('MULTIPLY',champ,n.math('ADD',.62,n.math('MULTIPLY',foyer,.38)),clamp=True)
    # micro-éclats concentriques
    rip=n.math('SINE',n.math('MULTIPLY',vo.outputs['Distance'],95*scale))
    h=n.math('ADD',n.math('MULTIPLY',facet,17*scale),n.math('MULTIPLY',n.math('MULTIPLY',rip,n.math('SUBTRACT',1,gate,clamp=True)),.0045))
    h=n.math('SUBTRACT',h,n.math('MULTIPLY',crack,.42))
    nrm=None
    if muscle:
        t=n.add('ShaderNodeTexImage'); t.image=bpy.data.images.load(BASE+muscle,check_existing=True); t.image.colorspace_settings.name='Non-Color'
        nm=n.add('ShaderNodeNormalMap'); nm.inputs[0].default_value=1.25; nm.uv_map='UVMap'; n.link(t.outputs[0],nm.inputs[1]); nrm=nm.outputs[0]
    bp=n.bump(h,.85,.012/scale,nrm); n.link(bp,b.inputs['Normal'])
    ro=n.ramp(n.noise(22*scale,5,vec=co).outputs[0],[(.3,(.07,.07,.07)),(.7,(.30,.30,.30))]); ro=n.math('ADD',ro,n.math('MULTIPLY',crack,.4),clamp=True)
    n.link(ro,b.inputs['Roughness'])
    b.inputs['Base Color'].default_value=(.012,.010,.014,1); b.inputs['IOR'].default_value=1.65; b.inputs['Specular IOR Level'].default_value=.8; b.inputs['Coat Weight'].default_value=.6; b.inputs['Coat Roughness'].default_value=.06
    n.link(n.ramp(crack,[(0,(0,0,0)),(.25,(.25,.003,.001)),(.75,(1,.035,.008)),(1,(1,.16,.05))]),b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=9
    nt['crack']=1; m['s']=1
    return m,crack,ro
PLIS=5; ETAGES=6
def facette(o,ratio,seed=0):
    """Taille la plaque comme un silex : peu de faces, arêtes franches."""
    sel(o); m=o.modifiers.new('D','DECIMATE'); m.ratio=ratio
    while o.modifiers[0].name!='D': bpy.ops.object.modifier_move_up(modifier='D')
    bpy.ops.object.modifier_apply(modifier='D')
    for p in o.data.polygons: p.use_smooth=False
    return o
def dehors(o,bvh,m):
    """Aucun point de la plaque ne rentre dans le corps : sommets, milieux d'arêtes et centres de faces."""
    me=o.data
    for tour in range(14):
        mv={}
        def voir(c,vs):
            h=bvh.find_nearest(c)
            if h[0] is None: return
            d=(c-h[0]).dot(h[1])
            if d<m:
                for v in vs: q=h[1]*(m-d+.0006); a=mv.get(v); mv[v]=q if a is None or q.length>a.length else a
        for v in me.vertices: voir(v.co,[v.index])
        for e in me.edges: a,b=e.vertices; voir((me.vertices[a].co+me.vertices[b].co)/2,[a,b])
        for p in me.polygons: voir(p.center,list(p.vertices))
        if not mv: break
        for v,q in mv.items(): me.vertices[v].co+=q*.8
    me.update()
def cape(arm):
    """Cape déchirée : 5 lés de 6 os, bord rongé. Les os sont animés dans le jeu (ressorts)."""
    rng=random.Random(11); NX,NZ=36,30
    def pt(u,t): # u -1..1, t 0 haut .. 1 bas
        w=.205+.20*t+.05*math.sin(t*3); a=u*1.05*(1-.45*t); x=math.sin(a)/math.sin(1.05*(1-.45*t))*w*(1 if abs(u)<=1 else 1)
        y=.212+.27*t*t+.02*t-(1-math.cos(a))*(.17+.10*t)+.018*math.sin(u*15)*min(1,t*3); return Vector((x,y,1.505-1.36*t-.03*abs(u)*(1-t)))
    bpy.context.view_layer.objects.active=arm; bpy.ops.object.mode_set(mode='EDIT'); E=arm.data.edit_bones
    for c in range(PLIS):
        u=-0.8+1.6*c/(PLIS-1); par=E['spine_03']
        for j in range(ETAGES):
            e=E.new(f'cape_{c}_{j}'); e.head=pt(u,j/ETAGES); e.tail=pt(u,(j+1)/ETAGES); e.parent=par; e.use_connect=False; par=e
    bpy.ops.object.mode_set(mode='OBJECT')
    long_=[1-.17*(abs(math.sin(i*1.3+.7))**1.5)-.06*rng.random()-(.12 if i%7 in(0,) else 0) for i in range(NX+1)]
    V=[];uv=[];W=[]
    for j in range(NZ+1):
        for i in range(NX+1):
            u=-1+2*i/NX; t=j/NZ*long_[i]; V.append(pt(u,t)); uv.append((i/NX,1-t)); W.append((u,t))
    F=[]
    for j in range(NZ):
        for i in range(NX):
            q=j*(NX+1)+i
            if i%7==6 and j/NZ>.70+.10*math.sin(i*1.7): continue # fentes entre les lés
            F.append((q,q+1,q+NX+2,q+NX+1))
    o=new_mesh('Cape',V,F,None,True); l=o.data.uv_layers.new(name='UVMap')
    for p in o.data.polygons:
        for k in p.loop_indices: l.data[k].uv=uv[o.data.loops[k].vertex_index]
    for k,(u,t) in enumerate(W):
        c=(u+.8)/1.6*(PLIS-1); c=min(max(c,0),PLIS-1.001); j=min(max(t*ETAGES-.5,0),ETAGES-1.001); ci,ji=int(c),int(j)
        for a_,wa in((ci,1-c+ci),(ci+1,c-ci)):
            for b_,wb in((ji,1-j+ji),(ji+1,j-ji)):
                w=wa*wb
                if w>.01: (o.vertex_groups.get(f'cape_{a_}_{b_}') or o.vertex_groups.new(name=f'cape_{a_}_{b_}')).add([k],w,'REPLACE')
    skin(o,arm); m,nt,b=mat_nodes('Nuit'); b.inputs['Base Color'].default_value=(.004,.003,.005,1); b.inputs['Roughness'].default_value=.85; b.inputs['Specular IOR Level'].default_value=.12; o.data.materials.append(m)
    # même bord rongé que cape.gdshader, pour le film
    n=N(nt); sp=n.add('ShaderNodeSeparateXYZ'); n.link(n.add('ShaderNodeTexCoord').outputs['UV'],sp.inputs[0]); t=n.math('SUBTRACT',1,sp.outputs[1]); bo=n.math('SUBTRACT',n.noise(9,6).outputs[0],n.math('MULTIPLY',n.ramp(t,[(.45,(0,0,0)),(1,(1,1,1))]),.62))
    n.link(n.math('GREATER_THAN',bo,0),b.inputs['Alpha']); b.inputs['Emission Color'].default_value=(1,.10,.03,1); n.link(n.math('MULTIPLY',n.ramp(bo,[(0,(1,1,1)),(.03,(.25,.25,.25)),(.09,(0,0,0))]),7),b.inputs['Emission Strength']); return o
def build(low=True):
    reset(); random.seed(4)
    arm,body,ex=base('Male')
    for x in ex: bpy.data.objects.remove(x)
    # silhouette : torse en V, taille fine, tête plus petite, avant-bras forts
    for v in body.data.vertices:
        c=v.co; ax=abs(c.x)
        if c.z>1.05 and ax<.3: k=min(1,(c.z-1.05)/.25)*(1 if c.z<1.5 else max(0,1-(c.z-1.5)/.1)); c.x*=1+.13*k; c.y=.02+(c.y-.02)*(1+.12*k)
        if .92<c.z<1.2 and ax<.25: k=math.sin((c.z-.92)/.28*math.pi); c.x*=1-.09*k
        if c.z>1.56: k=min(1,(c.z-1.56)/.06); q=Vector((0,.01,1.60)); c.xyz=q+(c-q)*(1-.07*k)
    M=dict(muscle='T_Superhero_Male_Normal.png')
    m,crack,ro=obsidian('Obsidienne',**M); ms,cs,rs=obsidian('Eclats',cracks=.9,scale=.8)
    body.data.materials.clear(); body.data.materials.append(m)
    from mathutils.bvhtree import BVHTree
    peau=BVHTree.FromPolygons([v.co.copy() for v in body.data.vertices],[tuple(p.vertices) for p in body.data.polygons]); parts=[]
    def pl(nom,groupes,off,keep,ratio=.30,thick=.014,smooth=5,thr=.3):
        o=region_shell(body,arm,groupes,off,nom,thr=thr,thick=thick,smooth=smooth,keep=keep); o.data.materials.append(ms); facette(o,ratio); dehors(o,peau,.011 if nom=='masque' else .0045); parts.append(o); return o
    T=['spine_01','spine_02','spine_03','clavicle_l','clavicle_r','pelvis','neck_01','upperarm_l','upperarm_r']
    pl('ceinture',T+['thigh_l','thigh_r'],.015,lambda c:.955<c.z<1.02 and abs(c.x)<.24,ratio=.30,smooth=6)
    masque=pl('masque',['Head'],.010,lambda c:c.y<.055 and c.z>1.555,ratio=.16,smooth=26,thick=.010)
    for s in(-1,1):
        S='l' if s>0 else 'r'; f=lambda c,s=s:c.x*s
        pl('pec',T,.016,lambda c:.016+.10*max(0,1.42-c.z)<f(c)<.20 and c.y<.0 and 1.27<c.z<1.50)
        for z0,z1 in((1.175,1.255),(1.085,1.165),(.99,1.075)): pl('abdo',T,.010,lambda c,z0=z0,z1=z1:.012<f(c)<.125 and c.y<.01 and z0<c.z+f(c)*.18<z1,thick=.010,smooth=3,ratio=.4)
        pl('flanc',T,.010,lambda c:f(c)>.135 and 1.03<c.z<1.24 and f(c)<.3,ratio=.3)
        pl('omoplate',T,.014,lambda c:.034<f(c)<.24 and c.y>.045 and 1.24<c.z<1.50)
        pl('lombes',T,.010,lambda c:.026<f(c)<.17 and c.y>.03 and 1.0<c.z<1.225)
        pl('cuisse',[f'thigh_{S}'],.016,lambda c:.50<c.z<.86 and c.y<.055,ratio=.22)
        pl('ischio',[f'thigh_{S}'],.012,lambda c:.52<c.z<.84 and c.y>.065,ratio=.25)
        pl('tibia',[f'calf_{S}'],.016,lambda c:.13<c.z<.46 and c.y<.075,ratio=.22)
        pl('mollet',[f'calf_{S}'],.012,lambda c:.18<c.z<.45 and c.y>.085,ratio=.25)
        pl('pied',[f'foot_{S}',f'ball_{S}'],.008,lambda c:c.z>.035 and c.y<.06,ratio=.18)
        e,w=bpos(arm,f'lowerarm_{S}').x*s,bpos(arm,f'hand_{S}').x*s; h=bpos(arm,f'upperarm_{S}').x*s
        pl('avantbras',[f'lowerarm_{S}'],.018,lambda c:e+.045<f(c)<w-.012,ratio=.22)
        pl('biceps',[f'upperarm_{S}'],.011,lambda c:h+.135<f(c)<e-.035,ratio=.25)
        pl('epaule',[f'upperarm_{S}',f'clavicle_{S}'],.042,lambda c:h-.035<f(c)<h+.125 and c.z>1.40,ratio=.22,thick=.022,smooth=8)
    def sh(bone,p,d,l,r,**k):
        v,f=crystal(p,d,l,r,**k); o=new_mesh('e',v,f,ms); bind(o,arm,bone); parts.append(o)
    # couronne : cinq lames balayées vers l'arrière, asymétrie légère
    for a,l,r,h in((-46,.30,.027,.0),(-24,.42,.032,.012),(0,.34,.030,.022),(24,.46,.033,.012),(46,.31,.027,.0)):
        q=math.radians(a); sh('Head',(math.sin(q)*.075,.020,1.695+math.cos(q)*.040+h*.4),(math.sin(q)*.62,.80,.72+h),l,r,bend=(math.sin(q)*.05,.12,-.16))
    for s in(-1,1):
        S='l' if s>0 else 'r'; h=bpos(arm,f'upperarm_{S}').x
        sh('Head',(s*.070,.0,1.61),(s*.42,.95,.10),.20,.020,bend=(s*.02,.05,.06)) # joues
        for dx,dz,l,r,dy in((-.01,.075,.25,.050,.045),(.045,.070,.33,.052,.02),(.095,.045,.21,.042,.035)): sh(f'upperarm_{S}' if dx>0 else f'clavicle_{S}',(h+s*dx,dy,1.475+dz-.03),(s*(.55+2*dx),.62,.80),l,r,bend=(s*.05,.10,-.05))
        for k in range(3):
            p=bpos(arm,f'lowerarm_{S}',.22+.24*k)+Vector((0,.050,.015)); sh(f'lowerarm_{S}',p,(s*-.85,.70,.22),.21-.035*k,.027)
        sh(f'calf_{S}',bpos(arm,f'calf_{S}',.02)+Vector((0,-.080,.02)),(0,-.40,1),.13,.034)
        for f in('index','middle','ring','pinky','thumb'):
            b=arm.data.bones[f'{f}_03_{S}']; d=(b.tail_local-b.head_local).normalized(); sh(f'{f}_03_{S}',b.tail_local-d*.014,d,.046,.0085,sides=4)
        for k in range(3): sh('pelvis',(s*(.085+.040*k),-.07+.05*k,1.0-.012*k),(s*.30,-.30+.3*k,-1),.27-.045*k,.046,sides=5) # tassettes
    # pagne : cinq lames qui se chevauchent sous la ceinture
    for x,l,r,y,dz in((0,.36,.052,-.118,.0),(-.050,.29,.044,-.108,.004),(.050,.29,.044,-.108,.004),(-.022,.20,.036,-.130,.012),(.022,.20,.036,-.130,.012)): sh('pelvis',(x,y,1.005+dz),(x*1.2,-.13,-1),l,r,sides=5)
    # yeux : deux fentes posées sur le masque
    from mathutils.bvhtree import BVHTree
    bpy.context.view_layer.update(); bt=BVHTree.FromPolygons([v.co for v in masque.data.vertices],[tuple(p.vertices) for p in masque.data.polygons]); V=[];F=[]
    for s in(-1,1):
        o0=len(V); n=9
        for k in range(n):
            t=k/(n-1); x=s*(.0145+.034*t); z=1.6335+.015*t+.004*math.sin(t*3.14); e=.0062*math.sin(math.pi*min(1,t*.86+.07))**.8
            for d in(-.75,1):
                h=bt.ray_cast(Vector((x,-1,z+e*d)),Vector((0,1,0))); y=h[0].y if h[0] else -.09; V.append((x,y-.0035,z+e*d))
        for k in range(n-1): q=o0+2*k; F.append((q,q+1,q+3,q+2) if s<0 else (q,q+2,q+3,q+1))
    eyes=new_mesh('Yeux',V,F,None,True); eyes.data.uv_layers.new(name='UVMap'); bind(eyes,arm,'Head')
    ca=cape(arm)
    sharp=join(parts,'Eclats')
    if not low: return arm,body,eyes,sharp,m,ms,crack,cs
    uv_box(sharp)
    # atlas : le corps, presque caché, à gauche (40 %) ; les plaques à droite
    for u in body.data.uv_layers[0].data: u.uv=(u.uv[0]*.40,u.uv[1])
    uv2=body.data.uv_layers.new(name='UVold')
    for a,b_ in zip(uv2.data,body.data.uv_layers['UVMap'].data): a.uv=(b_.uv[0]/.40,b_.uv[1])
    [x for x in m.node_tree.nodes if x.type=='NORMAL_MAP'][0].uv_map='UVold'
    um=m.node_tree.nodes.new('ShaderNodeUVMap'); um.uv_map='UVold'; ti=[x for x in m.node_tree.nodes if x.type=='TEX_IMAGE'][0]; m.node_tree.links.new(um.outputs[0],ti.inputs[0])
    for u in sharp.data.uv_layers['UVMap'].data: u.uv=(.405+u.uv[0]*.59,u.uv[1])
    while len(sharp.data.uv_layers)>1: sharp.data.uv_layers.remove(sharp.data.uv_layers[-1])
    sharp.data.uv_layers.new(name='UVold')
    o=join([sharp,body],'Umna'); o.data.uv_layers.active=o.data.uv_layers['UVMap']; o.data.uv_layers['UVMap'].active_render=True; skin(o,arm)
    return arm,o,eyes,m,ms,crack,cs,ro,rs
def cuire(o,crack,cs,ro,rs):
    nI=image('n',SIZE,col=(.5,.5,1,1)); bake(o,'NORMAL',nI,4); save(nI,'umna_n.png')
    cI=image('c',SIZE); emit_bake(o,CHAMP,cI); rI=image('r',SIZE); emit_bake(o,{'Obsidienne':ro,'Eclats':rs},rI)
    aI=image('a',SIZE//2); bake(o,'AO',aI,12,4); aI.scale(SIZE,SIZE)
    save(pack(cI,rI,aI,'umna_m',SIZE),'umna_m.png')
if __name__=='__main__':
    arm,o,eyes,m,ms,crack,cs,ro,rs=build()
    print('TRIS',sum(len(p.vertices)-2 for p in o.data.polygons))
    if '--look' in sys.argv:
        e,nt,b=mat_nodes('Oeil'); b.inputs['Emission Color'].default_value=(1,.97,.93,1); b.inputs['Emission Strength'].default_value=14; eyes.data.materials.clear(); eyes.data.materials.append(e)
        for S,q in(('l',-1.05),('r',1.05)): pb=arm.pose.bones['upperarm_'+S]; pb.rotation_mode='QUATERNION'; R_=arm.data.bones['upperarm_'+S].matrix_local.to_quaternion(); pb.rotation_quaternion=R_.inverted()@Quaternion((0,1,0),-q)@R_
        vues={'umna':((1.5,-2.9,1.3),(0,0,1.02),50,(520,900)),'umna_dos':((-1.2,3.2,1.6),(0,0,1.02),50,(520,900)),'umna_face':((.35,-1.0,1.62),(0,0,1.62),50,(700,900))}
        k=sys.argv[sys.argv.index('--look')+1]; l,t,f,r=vues[k]; preview(WORK+k+'.png',t,l,f,r,16,(.05,.055,.07)); sys.exit()
    if '--geo' not in sys.argv: cuire(o,crack,cs,ro,rs)
    o.data.uv_layers.remove(o.data.uv_layers['UVold'])
    o.data.materials.clear(); a,_,_=mat_nodes('Corps'); o.data.materials.append(a)
    for p in o.data.polygons: p.material_index=0
    e,_,_=mat_nodes('Yeux'); eyes.data.materials.clear(); eyes.data.materials.append(e); eyes.name='Yeux'
    ca=bpy.data.objects['Cape']
    export([o,eyes,ca],arm,'umna.glb')
