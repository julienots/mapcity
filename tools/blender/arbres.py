"""Arbres morts réalistes : ramification récursive, brindilles rendues en carte, feuilles sèches éparses. Remplace chêne et arbre mort de vegetation.py."""
import sys; sys.path.insert(0,'/home/user/umna/tools/blender')
from vegetation import *
import vegetation as vg
PH='/opt/src/tex/ph/'
def pousse(rng,tb,p,d,L,r,n,out,tips):
    """rameau récursif, coudé comme du vrai bois : la branche dévie à chaque départ"""
    p=Vector(p); d=Vector(d).normalized(); seg=5
    for k in range(seg):
        q=p+d*L/seg; out.append((p.copy(),q.copy(),r*(1-.13*k),r*(1-.13*(k+1)))); p=q; side=rng.choice((-1,1)); an=rng.uniform(.45,.95)*side
        d=(d+Vector((rng.gauss(0,.13)-an*.10,rng.gauss(0,.10),rng.gauss(.03,.10)))).normalized()
        if n>0 and (k>0 or n<3) and rng.random()<.86:
            c,s=math.cos(an),math.sin(an); e=Vector((d.x*c-d.z*s,d.y+rng.gauss(0,.22),d.x*s+d.z*c)); pousse(rng,tb,p,e,L*rng.uniform(.42,.68),r*(1-.13*k)*.58,n-1,out,tips)
    tips.append((p,d))
def carte():
    rng=random.Random(9); reset(); tb=__import__('cast').tube; br,nt,bb=mat_nodes('br'); bb.inputs['Base Color'].default_value=(.105,.082,.068,1); bb.inputs['Roughness'].default_value=.9; seg=[]; tips=[]
    for a in (-.62,-.30,.02,.36,.70): pousse(rng,tb,(0,rng.uniform(-.02,.02),.0),(math.sin(a),0,math.cos(a)),rng.uniform(.52,.74),.0088,3,seg,tips)
    V,F=[],[]
    for a,b,r0,r1 in seg:
        v,f=tb(tuple(a),tuple(b),max(r0,.0026),max(r1,.0023),5); i=len(V); V+=list(v); F+=[tuple(x+i for x in q) for q in f]
    new_mesh('bois',V,F,br); print('SEG',len(seg),len(tips))
    m=leafmat('f',get('tree_small_02','tree_small_02_leaves_diff_1k.jpg'),get('tree_small_02','tree_small_02_leaves_alpha_1k.jpg'),(.62,.34,.17)); LV=[];LF=[];LU=[]
    lf=[(.05,.02,.24,.14),(.27,.03,.46,.13),(.06,.17,.26,.29),(.05,.31,.26,.42),(.26,.36,.45,.46),(.24,.50,.44,.60)]
    for p,d in tips:
        if rng.random()>.24: continue
        dn=Vector((rng.gauss(0,.5),rng.gauss(0,.8),-1)).normalized(); h=rng.uniform(.022,.038); sd=dn.cross(Vector((rng.gauss(0,.6),1,rng.gauss(0,.4)))).normalized(); quad(LV,LF,LU,p,dn,sd,h*.9,h*1.5,rng.choice(lf),h*rng.uniform(-.6,.6))
    mk('f',LV,LF,LU,m); ortho(OUTV+'rameau.png',0,.5,1,1,1024,48,1.15); bleed(OUTV+'rameau.png')
def arbre(seed,H,nu):
    """nu : 0 garde des brindilles partout, 1 squelette presque nu"""
    rng=random.Random(seed); V=[];F=[];U=[];LV=[];LF=[];LU=[]; r0=H*.034
    def limb(p,d,L,r,seg,curve,sides,wob,racine=False):
        i=len(V); d=Vector(d).normalized(); pts=[]; q=Vector(p); ds=[]; fin=.30
        for k in range(seg+1):
            t=k/seg; pts.append(q.copy()); ds.append(d.copy()); rr=r*(1-t*(1-fin)); qq=Vector((0,0,1)).rotation_difference(d); rep=max(1,round(r*7))
            for s in range(sides+1):
                a=6.2832*(s%sides)/sides; fl=1.0
                if racine: fl=1+math.exp(-t*seg*1.1)*(.55+.55*max(0,math.sin(a*2.5+seed)))+.10*math.sin(a*3+seed)
                V.append(pts[-1]+qq@Vector((math.cos(a)*rr*fl,math.sin(a)*rr*fl,0))); U.append((s/sides*rep,t*L/max(6.283*r/rep,.25)))
            d=(d+Vector(curve)/seg+Vector((rng.gauss(0,wob),rng.gauss(0,wob),rng.gauss(0,wob*.6)))).normalized(); q=q+d*L/seg
        for k in range(seg):
            for s in range(sides): a=i+k*(sides+1)+s; F.append((a,a+1,a+sides+2,a+sides+1))
        return pts,ds,r*fin
    def brin(p,d,s):
        for k in range(2):
            u=Vector((rng.gauss(0,1),rng.gauss(0,1),rng.gauss(0,1))) if k==0 else sd.cross(d); sd=Vector(d).cross(u).normalized(); quad(LV,LF,LU,Vector(p)-Vector(d)*s*.04,d,sd,s,s,(0,0,1,1),rng.uniform(-.05,.10)*s)
            if nu and k==0: break
    pts,ds,re=limb((0,0,-.1),(rng.uniform(-.07,.07),rng.uniform(-.07,.07),1),H*.40,r0,7,(rng.uniform(-.25,.25),rng.uniform(-.2,.2),.1),10,.05,True)
    n=6 if not nu else 5; a0=rng.random()*6
    for i in range(n):
        a=a0+2.4*i+rng.uniform(-.3,.3); k=min(7,3+i) if i<n-1 else 7; t=i/(n-1); L=H*rng.uniform(.38,.50)*(1-.12*t); el=.35+1.0*t+rng.uniform(-.1,.2); r1=r0*(.60-.12*t)
        P,D,rr=limb(pts[k],(math.cos(a),math.sin(a),el),L,r1*.72,6,(rng.uniform(-.3,.3),rng.uniform(-.3,.3),.55),6,.15)
        brin(P[-1],D[-1],H*rng.uniform(.17,.22))
        for j in (2,3,4,5):
            if rng.random()<(.95 if not nu else .7):
                s=rng.choice((-1,1)); b=D[j].cross(Vector((0,0,1))).normalized()*s; e=(D[j]*.75+b*rng.uniform(.6,1.1)+Vector((0,0,rng.uniform(-.1,.55)))).normalized(); Q,E,_=limb(P[j],e,L*rng.uniform(.34,.52)*(1.1-.08*j),r1*.30,3,(0,0,.35),4,.17); brin(Q[-1],E[-1],H*rng.uniform(.15,.21))
                if not nu or rng.random()<.5:
                    for w in ((1,2) if not nu else (2,)): c=E[w].cross(Vector((rng.gauss(0,1),rng.gauss(0,1),rng.gauss(0,1)))).normalized(); brin(Q[w],(E[w]*.7+c*.8).normalized(),H*rng.uniform(.12,.17))
            if not nu: brin(P[j],(D[j]+Vector((rng.gauss(0,.8),rng.gauss(0,.8),rng.uniform(.1,.7)))).normalized(),H*rng.uniform(.10,.15))
    return V,F,U,LV,LF,LU
def bati():
    for name,seed,H,nu in [('chene_a',21,10.5,0),('chene_b',47,8.6,0),('mort_a',33,8.4,1)]:
        reset(); V,F,U,LV,LF,LU=arbre(seed,H,nu); bark,nt,b=mat_nodes('Ecorce'); ti=nt.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(PH+'bark_brown_02_diff.jpg'); nt.links.new(ti.outputs[0],b.inputs[0]); t=mk('Tronc',V,F,U,bark)
        lm,nt2,b2=mat_nodes('Feuilles'); ti=nt2.nodes.new('ShaderNodeTexImage'); ti.image=bpy.data.images.load(OUTV+'rameau.png'); nt2.links.new(ti.outputs[0],b2.inputs[0]); nt2.links.new(ti.outputs[1],b2.inputs['Alpha']); l=mk('Feuillage',LV,LF,LU,lm); obs=[t,l]
        c=Vector((0,0,H*.5)); l.data.normals_split_custom_set_from_vertices([((v.co-c)*.7+Vector((0,0,H*.12))).normalized() for v in l.data.vertices])
        print('ARBRE',name,sum(len(o.data.polygons)*2 for o in obs),'cartes',len(LF)//2)
        for o in obs:
            ca=o.data.color_attributes.new('Col','BYTE_COLOR','POINT')
            for i,v in enumerate(o.data.vertices): r=math.hypot(v.co.x,v.co.y); ca.data[i].color=(min(1,max(0,v.co.z/H)**1.5),min(1,r/(H*.3)) if o.name.startswith('Feu') else 0,.45+.55*min(1,(r/(H*.3)+max(0,v.co.z/H-.3))),1)
        zz=max(v.co.z for o in obs for v in o.data.vertices); W=max(zz*1.02,2*max(abs(v.co.x) for o in obs for v in o.data.vertices)*1.04)
        sel(*obs); bpy.ops.export_scene.gltf(filepath=OUTV+name+'.glb',export_format='GLB',use_selection=True,export_materials='PLACEHOLDER',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_tangents=True)
        for mm in (bark,lm):
            q=mm.node_tree; pb=q.nodes['Principled BSDF']; tx=[x for x in q.nodes if x.type=='TEX_IMAGE'][0]; q.links.new(tx.outputs[0],pb.inputs['Emission Color']); pb.inputs['Emission Strength'].default_value=1; pb.inputs['Specular IOR Level'].default_value=0
            for lk in list(pb.inputs['Base Color'].links): q.links.remove(lk)
            pb.inputs['Base Color'].default_value=(0,0,0,1)
        ortho(OUTV+name+'_far.png',0,W/2,W,W,512,40,0,cam_y=-60); bleed(OUTV+name+'_far.png'); print('FAR',name,W)
if __name__=='__main__':
    if '--carte' in sys.argv: carte()
    bati()
