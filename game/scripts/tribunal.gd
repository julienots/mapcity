class_name Tribunal extends Niveau
## Chapitre 4. La salle où tout a commencé : cinq trônes, une lumière, le Premier Juge. Puis le choix.
const C:=Vector3.ZERO; const R:=33.0; const TERRE:=Vector3(0,-250,-760)
var etape:=0; var ciel_m:ShaderMaterial; var planete:MeshInstance3D; var pm:ShaderMaterial; var dm:ShaderMaterial; var trones:Array=[]; var anneaux:Array=[]; var cols:Array=[]; var tan_:Juge; var rocs:MultiMeshInstance3D; var coeur:Node3D; var colere:=0.0
func ressources()->Array:
	var r:=["res://assets/anims/anims.res"]; for n in ["ile_grande","pilier","trone","anneau","coeur","gothic_statue","lame","moon_rock_01","moon_rock_03","chaine"]: r.append("res://assets/decor/%s.glb"%n)
	for n in ["umna","tanhel","sentinelle"]: r.append("res://assets/chars/%s.glb"%n); r.append("res://assets/chars/%s_n.png"%n); r.append("res://assets/chars/%s_m.png"%n); if n!="umna": r.append("res://assets/chars/%s_a.png"%n)
	return r
func construire()->void:
	mus_calme=""; mus_combat="tribunal"; mus_boss="tribunal"; ciel_m=ciel("ciel_tribunal"); env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color(.40,.38,.42); env.ambient_light_energy=.50; env.fog_enabled=true; env.fog_light_color=Color(.040,.030,.030); env.fog_density=.0024; env.fog_sky_affect=0
	soleil=DirectionalLight3D.new(); soleil.light_color=Color(1,.78,.56); soleil.light_energy=1.15; soleil.rotation_degrees=Vector3(-38,180+14,0); cinema.rais(soleil.basis.z,Color(1,.62,.32),.6); cinema.brume(Color(.20,.155,.11),.8,1.0); cinema.ton(Vector3(-.006,.0,.018),Vector3(1.05,.98,.90),1.30,.90,.52); soleil.shadow_enabled=true; soleil.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL; soleil.directional_shadow_max_distance=52; soleil.shadow_opacity=.9; add_child(soleil)
	var f:=DirectionalLight3D.new(); f.light_color=Color(.40,.58,.80); f.light_energy=.50; f.rotation_degrees=Vector3(-22,-20,0); add_child(f)
	Decor.pose(self,"ile_grande",C,0,1.42); var pl:=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2(70,70); pl.mesh=p; dm=Fx._sm("dalle"); pl.material_override=dm; pl.position.y=.035; pl.cast_shadow=0; add_child(pl)
	for i in 5: var a:=(i-2)*.52; var q:=Vector3(sin(a)*43,-1.2+(3.4 if i==2 else 0.0),-cos(a)*43); var t:=Decor.pose(self,"trone",q,PI-a+PI,1.25 if i!=2 else 1.75,Vector3.ZERO,2.2 if i==2 else .12); trones.append(t); if i!=2: var il:=Decor.pose(self,"ile_petite",q+Vector3(0,-.1,0),i,1.15); il.name="socle%d"%i
	Decor.pose(self,"ile_moyenne",trones[2].position+Vector3(0,-.2,0),0,.8)
	for i in 10: var a:=i*TAU/10+.314; if absf(wrapf(a-PI*1.5,-PI,PI))>.95: var q:=Vector3(cos(a)*31.5,0,sin(a)*31.5); cols.append(Decor.pose(self,"pilier",q,a,1.15,Vector3(3,14,3),2.4))
	for k in 3: var a:=Decor.pose(self,"anneau",Vector3(0,26,0),0,13.0+k*1.6,Vector3.ZERO,1.0); a.rotation=Vector3(.08*k,k,.06*k); anneaux.append(a)
	var r:=RandomNumberGenerator.new(); r.seed=9; var tr:=[]
	for i in 130: var a:=r.randf()*TAU; var d:=r.randf_range(75,330); var e:=r.randf_range(3,20)*(.5+d/260.0); tr.append(Transform3D(Basis.from_euler(Vector3(r.randf()*6,r.randf()*6,r.randf()*6)).scaled(Vector3(e,e*r.randf_range(.7,1.6),e)),Vector3(cos(a)*d,r.randf_range(-110,70)-(30 if sin(a)<-.5 else 0),sin(a)*d)))
	var mr:=StandardMaterial3D.new(); mr.albedo_texture=load("res://assets/tex/dark_rock_02_diff.jpg"); mr.normal_enabled=true; mr.normal_texture=load("res://assets/tex/dark_rock_02_nor_gl.jpg"); mr.uv1_triplanar=true; mr.uv1_scale=Vector3.ONE*1.5; mr.roughness=.7; mr.albedo_color=Color(.55,.52,.52); rocs=Decor.semis(self,Decor.maillage("moon_rock_01"),tr); rocs.material_override=mr
	planete=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=430; s.height=860; s.radial_segments=96; s.rings=60; planete.mesh=s; pm=Fx._sm("planete"); planete.material_override=pm; planete.position=TERRE; planete.cast_shadow=0; add_child(planete)
	Decor.patiner(self,{"flaque":.8,"cendre":Color(.22,.19,.16),"gain":1.3,"ciel":Vector3(.42,.31,.19)},"t")
	creer_joueur(Vector3(0,0,22)); camr.lacet=0; camr.cam.far=1700
func sol(p:Vector3)->float: return 0.0 if Vector2(p.x,p.z).length()<36.0 or p.y<-8 else -60.0
func demarrer()->void:
	actif=true; var j:=joueur; j.actif=false; tan_=Juge.naitre("tanhel"); add_child(tan_); tan_.global_position=C+Vector3(0,0,-12); tan_.origine=tan_.global_position; tan_.centre_arene=C; tan_.rayon_arene=30; tan_.rotation.y=PI; tan_.meurt.connect(_mort_etre); tan_.vaincu.connect(_victoire); tan_.phase_change.connect(_phase); boss=tan_
	if Jeu.d.get("tribunal_vu",false): Jeu.hud.voile(0,1.0); _combat(); return
	var e:float=tan_.B.ech; var h:=tan_.global_position+Vector3(0,1.75*e+.9,0); var jt:=j.global_position+Vector3(0,1.95,0); Jeu.hud.fond.color=Color(1,.96,.9,1); var k:=Cine.lancer(self); Jeu.hud.voile(0,2.2); Son.boucle("vent",-14,.6); Son.joue("titre",0,.7)
	await k.plan(Vector3(30,13,68),Vector3(0,9,-30),Vector3(9,8,45),Vector3(0,7,-40),6.0,62,52); k.dire("j01"); await k.plan(tan_.global_position+Vector3(5,.6,9),h-Vector3(0,2,0),tan_.global_position+Vector3(2.4,2.8,6.6),h,6.8,46,36)
	k.dire("j02"); await k.plan(jt+Vector3(1.5,-.4,-4.2),jt,jt+Vector3(.8,0,-2.9),jt+Vector3(0,.05,0),5.4,40,33); k.dire("j03"); await k.plan(Vector3(-20,2.2,2),trones[1].position+Vector3(0,8,0),Vector3(-6,4,-2),h+Vector3(0,1,0),5.6,54,42); k.dire("j04"); await k.plan(jt+Vector3(-.9,.15,-2.1),jt+Vector3(0,.05,0),jt+Vector3(-.55,.08,-1.5),jt+Vector3(0,.08,0),3.8,34,28)
	k.dire("j05"); tan_.perso.jouer("Juge_Pointe",.2,.8); Fx.onde(tan_.global_position+Vector3(0,.4,0),34,Fx.OR,1.6); Son.joue("rugissement",-3,.7); Fx.secousse(.8,.8); await k.plan(tan_.global_position+Vector3(-4,.8,9),h-Vector3(0,1,0),tan_.global_position+Vector3(-2,1.6,6.6),h,3.8,48,40); k.fin(); Jeu.d["tribunal_vu"]=true; Jeu.sauver(); _combat()
func _combat()->void:
	joueur.actif=true; camr.lacet=0; camr.tangage=.05; tan_.reveiller(); objectif="Fais taire la loi."; repere=Vector3.INF; Jeu.hud.montre(true); Jeu.hud.titre("Tanhel","Premier Juge")
func _phase(n:int)->void:
	colere=n/3.0; create_tween().tween_method(func(x): ciel_m.set_shader_parameter("colere",x); dm.set_shader_parameter("force",.4+x*1.2); dm.set_shader_parameter("fend",x); soleil.light_color=Color(1,.88,.70).lerp(Color(1,.42,.26),x),colere-.33,colere,2.5); Fx.secousse(1,1.2); Son.joue("effondrement",2,.8)
	var i:int=[1,0,4][clampi(n-1,0,2)]; var t:Node3D=trones[i]; var w:=t.create_tween().set_parallel(); w.tween_property(t,"rotation:x",.7,2.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); w.tween_property(t,"position:y",t.position.y-60,3.4).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).set_delay(.4); Fx.explosion(t.position+Vector3(0,4,0),12,Fx.OR); w.chain().tween_callback(func(): t.visible=false)
	if cols.size()>2: var c:Node3D=cols[(n*2)%cols.size()]; var v:=Vector3(c.position.x,0,c.position.z).normalized(); var ax:=Vector3.UP.cross(v); c.create_tween().tween_method(func(x): c.basis=Basis(ax,x*1.75).scaled(Vector3.ONE*1.15); c.position.y=-x*x*22,0.0,1.0,2.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); Fx.fumee(c.position,3)
	await get_tree().create_timer(1.6).timeout; if is_inside_tree(): Son.dire(["j06","c03","c14"][clampi(n-1,0,2)],true)
func reprise()->void:
	super(); if is_instance_valid(tan_) and tan_.vivant: tan_.reveiller()
func _process(dt:float)->void:
	super(dt); for i in anneaux.size(): anneaux[i].rotate_object_local(Vector3.UP,dt*(.10+.05*i)*(1 if i%2==0 else -1))
	if planete: planete.rotate_y(dt*.004)
	if rocs: rocs.rotation.y+=dt*.003
# --- chute du Premier Juge, puis le choix
func _victoire()->void:
	actif=false; Son.musique("",1.2); objectif=""; var b:=tan_; joueur.invul=9999; await get_tree().create_timer(1.6,true,false,true).timeout; if not is_inside_tree(): return
	var k:=Cine.lancer(self); var p:=b.global_position; var f:=b.avant(); var e:float=b.B.ech; k.dire("j07"); await k.plan(p+f*6+Vector3(2,1.2,0),p+Vector3(0,1.6,0),p+f*4.4+Vector3(1.3,1.5,0),p+Vector3(0,1.7,0),6.4,46,36); var j:=joueur; j.etat=Joueur.SOL; j.global_position=Vector3(p.x,0,p.z)+f*6; j.vis.rotation.y=atan2(-(-f.x),-(-f.z)); var jt:=j.global_position+Vector3(0,1.95,0); k.dire("j08"); await k.plan(jt-f*2.6+Vector3(.8,.1,0),jt,jt-f*2.1+Vector3(.5,.1,0),jt,2.8,36,32)
	b.cendres(); Son.joue("cendres",3); Fx.explosion(p+Vector3(0,2*e*.5,0),14,Fx.OR); await k.plan(p+f*9+Vector3(-5,2,0),p+Vector3(0,1.4*e,0),p+f*12+Vector3(-7,6,0),p+Vector3(0,1.8*e,0),3.6,52,60)
	boss=null; b.visible=false; Jeu.gagner(500); j.global_position=Vector3(0,0,-26); j.vis.rotation.y=0; pm.set_shader_parameter("soleil",Vector3(-.6,.35,.7)); var dj:=j.global_position; for i in [2]: trones[i].visible=false; var il:=get_children().filter(func(x): return x is Node3D and x.position.distance_to(trones[2].position)<1.0); for x in il: x.visible=false
	k.dire("j09"); await k.plan(dj+Vector3(3.4,2.6,9.5),dj+Vector3(0,-6,-60),dj+Vector3(1.3,2.2,5.2),dj+Vector3(0,-12,-80),9.4,58,50)
	k.saute=false; Jeu.hud.passer=false; var r:int=await Jeu.hud.demander("La Terre est à tes pieds.",[["coeur","La briser","Reprendre l'éclat. Le Cœur sera entier. Il ne restera rien."],["couronne","Régner","Laisser l'éclat. Elle vit, et elle t'appartient."]]); if not is_inside_tree(): return
	k.saute=false; Jeu.hud.passer=true; 
	if r==0: await _briser(k)
	else: await _regner(k)
	if not is_inside_tree(): return
	Jeu.d.fin="briser" if r==0 else "regner"; Jeu.d.chapitre=3; Jeu.d.etape=10; Jeu.d.erase("tribunal_vu"); Jeu.d.pos=[]; Jeu.en_cine=false; Jeu.hud.passer=false; Jeu.hud.fond.color=Color(0,0,0,1); Jeu.sauver(); termine.emit("fin")
func _ouvre_mains()->void:
	joueur.set_physics_process(false); joueur.arbre.active=false; joueur.perso.jouer("Mo_Repos" if joueur.etat==Joueur.SOL else "Libre",.6,.6)
func _briser(k:Cine)->void:
	var j:=joueur; var dj:=j.global_position; Son.musique("fin",2); j.etat=Joueur.VOL; j.set_physics_process(false); j.arbre.active=false; j.perso.jouer("Vol_Stat",.5); create_tween().tween_property(j,"global_position:y",3.0,5.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); k.dire("z01"); await k.plan(dj+Vector3(-2.2,1.2,-4.6),dj+Vector3(0,1.75,0),dj+Vector3(-1.2,4.3,-3.2),dj+Vector3(0,4.85,0),5.4,42,36)
	_ouvre_mains(); Son.joue("charge",3,.6); create_tween().tween_method(func(x): pm.set_shader_parameter("fend",x),0.0,.8,6.0).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); Son.boucle("rayon",-6,.5); await k.plan(dj+Vector3(2.6,4.6,8),dj+Vector3(0,-10,-80),dj+Vector3(1.4,4.2,6),dj+Vector3(0,-14,-90),4.6,54,48); Fx.secousse(1,3)
	Son.joue("effondrement",5,.5); await k.plan(TERRE+Vector3(-420,330,760),TERRE+Vector3(0,90,0),TERRE+Vector3(-300,280,640),TERRE+Vector3(0,60,0),3.6,56,50); create_tween().tween_method(func(x): pm.set_shader_parameter("fend",x),.8,2.4,1.6)
	# éclatement
	var mor:=[]; var rr:=RandomNumberGenerator.new(); rr.seed=3; var me:=Decor.maillage("moon_rock_03"); var mm:=ShaderMaterial.new(); mm.shader=load("res://shaders/planete.gdshader"); mm.set_shader_parameter("bruit",Fx.bruit); mm.set_shader_parameter("fend",.7)
	await k.plan(TERRE+Vector3(-300,280,640),TERRE+Vector3(0,60,0),TERRE+Vector3(-280,270,620),TERRE+Vector3(0,60,0),1.5,50,46); Jeu.hud.fond.color=Color(1,.93,.86,0); Son.couper_boucles(); Son.joue("explosion",6,.4); await Jeu.hud.voile(1,.14); planete.visible=false
	for i in 70: var v:=Vector3(rr.randfn(),rr.randfn(),rr.randfn()).normalized(); var m:=MeshInstance3D.new(); m.mesh=me; m.material_override=mm; m.cast_shadow=0; add_child(m); var ec:=rr.randf_range(70,230); m.scale=Vector3(ec,ec*rr.randf_range(.6,1.3),ec); m.position=TERRE+v*rr.randf_range(120,360); m.rotation=v*6; var t:=m.create_tween().set_parallel(); t.tween_property(m,"position",m.position+v*rr.randf_range(260,900),22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO); t.tween_property(m,"rotation",m.rotation+v*2.5,22); mor.append(m)
	coeur=Decor.pose(self,"coeur",TERRE+Vector3(0,40,0),0,30); var cm:=Fx._sm("coeur"); for m in coeur.find_children("*","MeshInstance3D",true,false): m.material_override=cm
	Jeu.hud.voile(0,2.6); await k.plan(TERRE+Vector3(-300,260,900),TERRE+Vector3(0,40,0),TERRE+Vector3(-180,140,620),TERRE+Vector3(0,40,0),6.0,58,44); Son.joue("coeur_battement",5); var fx:=coeur.create_tween().set_parallel(); coeur.global_position=dj+Vector3(0,9,-40); coeur.scale=Vector3.ONE*2.2; fx.tween_property(coeur,"global_position",dj+Vector3(0,4.4,-.7),4.6).set_trans(Tween.TRANS_SINE); fx.tween_property(coeur,"scale",Vector3.ONE*.24,4.6)
	await k.plan(dj+Vector3(4,3.6,4.6),dj+Vector3(0,4.6,-2),dj+Vector3(3.0,4.4,-3.6),dj+Vector3(0,4.5,0),4.7,48,38); coeur.visible=false; Fx.explosion(dj+Vector3(0,4.4,0),12); Son.joue("fusion",4); k.dire("z02"); await k.plan(dj+Vector3(-1.5,4.6,-3.6),dj+Vector3(0,4.7,0),dj+Vector3(-9,16,-46),dj+Vector3(0,3,0),10.5,38,52); await k.noir(1,1.8)
func _regner(k:Cine)->void:
	var j:=joueur; var dj:=j.global_position; Son.musique("fin",2); k.dire("z03"); await k.plan(dj+Vector3(-1.4,2.0,-3.6),dj+Vector3(0,1.95,0),dj+Vector3(-.8,2.1,-2.5),dj+Vector3(0,2.0,0),4.2,38,32); _ouvre_mains(); Son.joue("envoute",3,.6); create_tween().tween_method(func(x): pm.set_shader_parameter("emprise",x),0.0,1.0,4.5); await k.plan(dj+Vector3(2.8,3.0,7),dj+Vector3(0,-10,-80),dj+Vector3(1.6,2.8,5),dj+Vector3(0,-14,-90),5.4,54,48)
	pm.set_shader_parameter("soleil",Vector3(-.9,.25,-.1)); await k.plan(TERRE+Vector3(560,240,700),TERRE+Vector3(0,60,0),TERRE+Vector3(300,200,660),TERRE+Vector3(0,80,0),6.4,54,46)
	# le trône du Premier Juge a changé d'occupant
	var tp:=_assis(); k.dire("z04"); Son.joue("yeux",2); await k.plan(tp+Vector3(5,-4,17),tp+Vector3(0,2.4,0),tp+Vector3(2.4,2.4,9.4),tp+Vector3(0,3.1,0),6.8,52,38); await k.plan(tp+Vector3(2.4,2.4,9.4),tp+Vector3(0,3.1,0),tp+Vector3(0,7,36),tp+Vector3(0,3.8,0),4.0,38,50); await k.noir(1,1.8)
func _assis()->Vector3:
	var j:=joueur; j.set_physics_process(false); j.arbre.active=false; var t:Node3D=trones[2]; t.visible=true; t.position=Vector3(0,0,-20); t.rotation.y=0; var tp:=Vector3(0,6.25,-17.7); j.global_position=tp-Vector3(0,.82,0); j.vis.scale=Vector3.ONE*3.3; j.vis.rotation.y=PI; j.vis.position=Vector3.ZERO; j.perso.jouer("Sitting_Idle",0); for q in [[Vector3(4.6,6.4,6.4),Color(1,.86,.70),7.0],[Vector3(-5.0,4.6,3.6),Color(1,.22,.10),5.0]]: var lu:=OmniLight3D.new(); lu.light_color=q[1]; lu.light_energy=q[2]; lu.omni_range=14; add_child(lu); lu.global_position=tp+q[0]
	return tp
