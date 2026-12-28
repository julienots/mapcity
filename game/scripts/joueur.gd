class_name Joueur extends CharacterBody3D
## L'Umna. Marche, vol, corps à corps, pouvoirs. Le sol est analytique (niveau.sol), les murs sont physiques.
signal change
signal mort
enum {SOL,AIR,VOL}
var camp:=0; var rayon:=.55; var vivant:=true; var perso:Perso; var vis:=Node3D.new(); var camr:CameraJeu
var vie:=120.0; var energie:=100.0; var etat:=SOL; var entree:=Vector2.ZERO; var saut_tenu:=false; var descente:=false; var regard_tenu:=false
var action:=0.0; var bloque:=0.0; var invul:=0.0; var combo:=0; var fenetre:=0.0; var tampon:=0.0; var recharges:={}; var peut_voler:=false; var actif:=true
var arbre:AnimationTree; var bt:AnimationNodeBlendTree; var act_i:=0; var vit_loco:=0.0; var lame:Node3D; var lame_e:=0.0; var ray:MeshInstance3D; var ray2:MeshInstance3D; var boost:=0.0; var fusion:=0.0; var fusion_j:=0.0; var hors_combat:=9.0
var _frappes:Array=[]; var trainee:Trainee; var dash_t:=0.0; var dash_v:=Vector3.ZERO; var dash_cd:=0.0; var pas:=0.0; var _tilt:=Vector3.ZERO; var noeud_lumiere:OmniLight3D; var _en_ray:=false; var _tick:=0.0; var cible_v:Node3D; var _tir_cible:=0.0; var fige_mort:=0.0
func _ready()->void:
	collision_layer=2; collision_mask=1; motion_mode=MOTION_MODE_FLOATING; var cs:=CollisionShape3D.new(); var c:=CapsuleShape3D.new(); c.radius=.5; c.height=2.2; cs.shape=c; cs.position.y=1.15; add_child(cs)
	add_child(vis); perso=Perso.creer("umna",1.22); vis.add_child(perso); for m in perso.maillages: m.layers=2
	_arbre()
	var at:=perso.attache("hand_r"); lame=(load("res://assets/decor/lame.glb") as PackedScene).instantiate(); at.add_child(lame); lame.rotation_degrees=Vector3(-90,0,0) ; lame.position=Vector3(0,.10,0); lame.visible=false
	for m in lame.find_children("*","MeshInstance3D",true,false): m.cast_shadow=0; _mat_lame(m)
	trainee=Trainee.new(); add_child(trainee); trainee.top_level=true; var os_m:=perso.sk.find_bone("hand_r")
	trainee.source=func(): var t:Transform3D=perso.sk.global_transform*perso.sk.get_bone_global_pose(os_m)*lame.transform; return [t*Vector3(0,1.58,0),t*Vector3(0,.30,0),_lame_t>-.05 or boost>.6]
	var cy:=CylinderMesh.new(); cy.top_radius=.10; cy.bottom_radius=.10; cy.height=1; cy.radial_segments=14; cy.rings=10; cy.cap_top=false; cy.cap_bottom=false; cy.material=Fx._sm("rayon")
	for i in 2: var r:=MeshInstance3D.new(); r.mesh=cy; r.visible=false; r.top_level=true; r.cast_shadow=0; add_child(r); if i==0: ray=r 
	else: ray2=r
	noeud_lumiere=OmniLight3D.new(); noeud_lumiere.light_color=Color(1,.12,.05); noeud_lumiere.omni_range=7; noeud_lumiere.light_energy=1.4; noeud_lumiere.light_cull_mask=1; noeud_lumiere.position=Vector3(0,1.2,0); vis.add_child(noeud_lumiere)
	vie=Jeu.vie_max(); energie=Jeu.energie_max(); Jeu.joueur=self; apparence()
func _mat_lame(m:MeshInstance3D)->void:
	for i in m.mesh.get_surface_count():
		var o:StandardMaterial3D=m.mesh.surface_get_material(i); if o and "Lueur" in o.resource_name: o=o.duplicate(); o.emission_energy_multiplier=6; m.set_surface_override_material(i,o)
func apparence()->void:
	perso.p_umna("coeur",1.0 if Jeu.d.coeur else 0.0); perso.p_umna("symbiote",.52 if Jeu.d.symbiote else 0.0); perso.p_umna("energie",1.35 if Jeu.d.coeur else .85); peut_voler=Jeu.d.coeur
func _arbre()->void:
	arbre=AnimationTree.new(); perso.racine.add_child(arbre); arbre.root_node=NodePath(".."); arbre.anim_player=arbre.get_path_to(perso.ap); bt=AnimationNodeBlendTree.new()
	var an:=func(n:String)->AnimationNodeAnimation: var a:=AnimationNodeAnimation.new(); a.animation=n; return a
	var l:=AnimationNodeBlendSpace1D.new(); l.min_space=0; l.max_space=2; l.sync=true # cycles captés, tous de 1 s, même pied au même instant
	for x in [["Mo_Marche",0],["Mo_Course",1],["Mo_Sprint",2]]: l.add_blend_point(an.call(x[0]),x[1])
	var v:=AnimationNodeBlendSpace1D.new(); v.min_space=0; v.max_space=2
	for x in [["Vol_Stat",0],["Vol_Avant",1],["Vol_Boost",2]]: v.add_blend_point(an.call(x[0]),x[1])
	bt.add_node("loco",l); bt.add_node("tl",AnimationNodeTimeScale.new()); bt.connect_node("tl",0,"loco"); bt.add_node("repos",an.call("Mo_Repos")); bt.add_node("marche",AnimationNodeBlend2.new()); bt.connect_node("marche",0,"repos"); bt.connect_node("marche",1,"tl"); bt.add_node("vol",v); bt.add_node("air",an.call("Jump"))
	var t:=AnimationNodeTransition.new(); t.input_count=3; t.xfade_time=.22; bt.add_node("etat",t); bt.connect_node("etat",0,"marche"); bt.connect_node("etat",1,"air"); bt.connect_node("etat",2,"vol")
	var prec:="etat"
	for k in ["hA","hB","aA","aB"]:
		bt.add_node("n"+k,an.call("Punch_Jab")); bt.add_node("s"+k,AnimationNodeTimeScale.new()); bt.connect_node("s"+k,0,"n"+k); var o:=AnimationNodeOneShot.new(); o.fadein_time=.09; o.fadeout_time=.22
		if k[0]=="h":
			o.filter_enabled=true
			for b in perso.sk.get_bone_count():
				var bn:=perso.sk.get_bone_name(b); if not(bn in ["root","pelvis"] or "thigh" in bn or "calf" in bn or "foot" in bn or "ball" in bn): o.set_filter_path(NodePath("Armature/Skeleton3D:"+bn),true)
		bt.add_node(k,o); bt.connect_node(k,0,prec); bt.connect_node(k,1,"s"+k); prec=k
	bt.connect_node("output",0,prec); arbre.tree_root=bt; arbre.active=true
func anim(n:String,vit:=1.0,haut:=false)->float:
	act_i=1-act_i; var k:=("h" if haut else "a")+("A" if act_i==0 else "B"); var a:=("h" if haut else "a")+("B" if act_i==0 else "A")
	(bt.get_node("n"+k) as AnimationNodeAnimation).animation=n; arbre.set("parameters/s"+k+"/scale",vit); arbre.set("parameters/"+k+"/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE); arbre.set("parameters/"+a+"/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT); return perso.duree(n)/vit
func stop_anim()->void: for k in ["hA","hB","aA","aB"]: arbre.set("parameters/"+k+"/request",AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
func centre()->Vector3: return global_position+Vector3(0,1.35,0)
func avant()->Vector3: return -vis.global_basis.z
func direction()->Vector3:
	if entree.length()<.08: return Vector3.ZERO
	if etat==VOL: # caméra à peu près à plat = vol à plat ; il faut vraiment lever ou baisser les yeux pour monter ou piquer
		var t:=camr.tangage; var pv:=t-.12 if t>.12 else (t+.45 if t<-.45 else 0.0); return camr.avant_plat()*cos(pv)*-entree.y+Vector3.UP*sin(pv)*-entree.y+camr.droite()*entree.x
	return (camr.avant_plat()*-entree.y+camr.droite()*entree.x)
func orienter(v:Vector3,dt:float,k:=11.0)->void: if Vector2(v.x,v.z).length()>.05: vis.rotation.y=lerp_angle(vis.rotation.y,atan2(-v.x,-v.z),minf(1,dt*k))
func _physics_process(dt:float)->void:
	if not is_instance_valid(camr): return
	for k in recharges: recharges[k]=maxf(0,recharges[k]-dt)
	hors_combat+=dt; invul=maxf(0,invul-dt); dash_cd=maxf(0,dash_cd-dt); fenetre-=dt; tampon-=dt
	if fenetre<=0: combo=0
	if vivant and actif:
		energie=minf(Jeu.energie_max(),energie+dt*(7.5 if hors_combat<4 else 14.0)*(1+.2*Jeu.d.passifs.flux)*(2.2 if fusion>0 else 1.0)*(0.0 if _en_ray else 1.0))
		if hors_combat>5 or fusion>0: vie=minf(Jeu.vie_max(),vie+dt*Jeu.vie_max()*(.055 if fusion<=0 else .10))
	if fusion>0:
		fusion-=dt; if fusion<=0: _fin_fusion()
	action=maxf(0,action-dt); bloque=maxf(0,bloque-dt)
	_tenu=_tenu+dt if saut_tenu else 0.0
	if etat==AIR and peut_voler and _tenu>.28 and vivant and actif and bloque<=0: decoller() # garder le saut appuyé suffit
	for i in range(_frappes.size()-1,-1,-1):
		_frappes[i][0]-=dt
		if _frappes[i][0]<=0: var f=_frappes[i]; _frappes.remove_at(i); f[1].call()
	var dir:=direction() if actif and vivant and bloque<=0 else Vector3.ZERO; var sol:float=Jeu.niveau.sol(global_position) if Jeu.niveau else 0.0; var force_:=clampf(entree.length(),0,1)
	if tampon>0 and action<=0 and actif: tampon=0; attaquer()
	boost=move_toward(boost,1.0 if (etat==VOL and force_>.85 and action<=0) else 0.0,dt*(.65 if etat==VOL else 3))
	if dash_t>0:
		dash_t-=dt; velocity=dash_v; if dash_t<=0: velocity*=.35; perso.visible=true
	else: match etat:
		SOL,AIR:
			var vmax:=(8.6 if force_>.80 else 1.0+4.4*force_) if action<=0 else 2.6
			var but:=dir.normalized()*vmax if force_>.08 else Vector3.ZERO; var h:=Vector3(velocity.x,0,velocity.z).lerp(but,minf(1,dt*(11 if etat==SOL else 3.2))); velocity.x=h.x; velocity.z=h.z; velocity.y-=26*dt if velocity.y>-46 else 0.0
			if etat==AIR and saut_tenu and not peut_voler and velocity.y<-3: velocity.y=lerpf(velocity.y,-3,dt*8)
		VOL:
			var vm:=lerpf(17.0,46.0,boost*boost)*(1.25 if Jeu.d.juges.has("vespre") else 1.0)*(1.35 if fusion>0 else 1.0); var but:=dir*vm*force_; if saut_tenu: but.y+=12
			if descente: but.y-=16
			velocity=velocity.lerp(but,minf(1,dt*(4.2 if action<=0 else 5.0)))
			if action>0: velocity*=pow(.2,dt)
	if bloque>0 and etat!=VOL: velocity.x*=pow(.02,dt); velocity.z*=pow(.02,dt)
	move_and_slide(); sol=Jeu.niveau.sol(global_position) if Jeu.niveau else 0.0
	if global_position.y<=sol+.04:
		var ch:=-velocity.y; global_position.y=sol
		if etat==AIR: _atterrir(ch)
		elif etat==VOL and (descente or dir.y<-.25 or velocity.y<-7) and not saut_tenu: _atterrir(ch)
		if velocity.y<0: velocity.y=0
	elif etat==SOL:
		if global_position.y<sol+1.0 and velocity.y<=.1: global_position.y=lerpf(global_position.y,sol,minf(1,dt*24)); velocity.y=maxf(velocity.y,-2)
		else: etat=AIR
	if Jeu.niveau and Jeu.niveau.has_method("limites"): Jeu.niveau.limites(self)
	if action<=0 or dash_t>0: orienter(velocity if etat!=VOL or boost>.1 else (dir if dir!=Vector3.ZERO else velocity*0),dt,14.0 if etat!=VOL else 9.0)
	_rayon(dt); _visuel(dt,force_)
func _atterrir(ch:float)->void:
	etat=SOL; camr.dist=3.5; stop_anim() if action<=0 else null
	if ch>20: anim("Ecrase",1.5); (arbre.get("parameters/aA/active")); bloque=.35; Fx.onde(global_position,7,Fx.ROUGE); Fx.debris(global_position,.9); Fx.fumee(global_position,1.6); Fx.secousse(.5); Son.ici("impact_sol",global_position,3); _zone(global_position,6,24,9); Jeu.vibrer(40)
	elif ch>6: Son.ici("pas",global_position,2,.8); Fx.fumee(global_position,.5)
	velocity.y=0
func _visuel(dt:float,f:float)->void:
	var vh:=Vector2(velocity.x,velocity.z).length(); var b:=0.0
	b=clampf((vh-2.2)/2.4,0,1)+clampf((vh-4.6)/2.8,0,1) # marche, course, sprint
	vit_loco=lerpf(vit_loco,b,minf(1,dt*7)); arbre.set("parameters/loco/blend_position",vit_loco); _mv=lerpf(_mv,clampf(vh/.9,0,1),minf(1,dt*10)); arbre.set("parameters/marche/blend_amount",_mv)
	var fo:=lerpf(1.77,2.67,minf(vit_loco,1))+.55*maxf(0,vit_loco-1); cadence=clampf(vh/(fo*(1.10+.20*maxf(0,vit_loco-1))),.45,2.25); arbre.set("parameters/tl/scale",cadence)
	arbre.set("parameters/vol/blend_position",clampf(velocity.length()/17.0,0,1)+boost)
	var e:="state_0" if etat==SOL else ("state_1" if etat==AIR else "state_2")
	if arbre.get("parameters/etat/current_state")!=e: arbre.set("parameters/etat/transition_request",e)
	var t:=Vector3.ZERO
	if etat==VOL: var lv:=vis.global_basis.inverse()*velocity; t.x=-clampf(-lv.z/15.0,-.4,1.0)*(.95+.42*boost)+clampf(velocity.y/40.0,-1.1,1.1)*(.3+.7*boost); t.z=clampf(-lv.x/16.0,-.6,.6)
	else: # le corps se penche dans l'accélération et dans les virages
		var ac:=vis.global_basis.inverse()*((velocity-_vp)/maxf(dt,.001)); _ac=_ac.lerp(ac.limit_length(60),minf(1,dt*7)); t.x=clampf(_ac.z*.0085,-.22,.20)-.05*clampf(vh/8.0,0,1); t.z=clampf(-_ac.x*.010,-.24,.24)
	if arbre.active:
		var libre:bool=etat==SOL and vivant and not arbre.get("parameters/aA/active") and not arbre.get("parameters/aB/active"); perso.corps.sol=1.0 if libre else 0.0; perso.corps.allure=_mv; perso.corps.loco=vit_loco
		perso.corps.vol=1.0 if etat==VOL and vivant and not _en_ray and not arbre.get("parameters/aA/active") and not arbre.get("parameters/aB/active") else 0.0; perso.corps.avance=clampf(velocity.length()/13.0,0,1); perso.corps.pousse=boost
		var ae:Vector3=vis.global_basis.inverse()*((velocity-_vp)/maxf(dt,.001)); _ae=_ae.lerp(ae.limit_length(45),minf(1,dt*9)); perso.corps.elan=Vector3(-_ae.x,0,-_ae.z); _regard(dt)
	_vp=velocity; perso.vent(-velocity*(.055 if etat==VOL else .075)+Vector3(sin(Time.get_ticks_msec()*.0011)*.35,0,cos(Time.get_ticks_msec()*.0007)*.35)-avant()*.25)
	_tilt=_tilt.lerp(t,minf(1,dt*6)); perso.rotation=Vector3(_tilt.x,0,_tilt.z); perso.position=Vector3(0,1.1,0)-Basis.from_euler(perso.rotation)*Vector3(0,1.1,0)
	if etat==SOL and vh>1.2 and action<=0:
		pas+=vh*dt; if pas>vh/maxf(cadence,.1)*.5: pas=0; Son.ici("pas",global_position,-7 if vh<5 else -2,.92); if vh>8: Fx.etincelles(global_position,Fx.ROUGE,.25)
	Son.boucle("vent",-60.0 if etat!=VOL else -30+clampf(velocity.length()*.55,0,22),.8+velocity.length()*.008)
	lame_e=move_toward(lame_e,1.0 if (_lame_t>0) else 0.0,dt*(9 if _lame_t>0 else 3.5)); _lame_t-=dt; lame.visible=lame_e>.02; lame.scale=Vector3(1,1,lame_e)*1.0+Vector3(0,0,.001)
	_tr-=dt
	touche_v=maxf(0,touche_v-dt*4); perso.p_umna("touche",touche_v)
	if perso._yx: perso.regard(5.0+(22.0 if _en_ray else 0.0))
var _ae:=Vector3.ZERO; var _rt:=0.0; var _rv
func _regard(dt:float)->void: # la tête suit l'ennemi proche, sinon l'endroit que tu regardes, avec des coups d'œil de côté
	_rt-=dt
	if _rt<0:
		_rt=.35; _rv=null; var dm:=484.0
		for e in Jeu.etres:
			if is_instance_valid(e) and e.vivant and e.camp==1 and e.global_position.distance_squared_to(global_position)<dm: dm=e.global_position.distance_squared_to(global_position); _rv=e
	var d:=camr.avant(); if is_instance_valid(_rv): d=(_rv.centre()-(global_position+Vector3(0,1.9,0))).normalized()
	var l:=vis.global_basis.inverse()*d; var y:=atan2(-l.x,-l.z); var te:=Time.get_ticks_msec()*.001
	if absf(y)>2.0: y=signf(y)*.55 # derrière lui : il regarde par-dessus l'épaule
	if not is_instance_valid(_rv): y+=(.42*sin(te*.37)*maxf(0,sin(te*.23))+.10*sin(te*1.1))*(1.0-_mv)
	perso.corps.regard=Vector2(y,asin(clampf(l.y,-1,1))*.6)
var _mv:=0.0; var cadence:=1.0; var _vp:=Vector3.ZERO; var _ac:=Vector3.ZERO; var _lame_t:=0.0; var _tr:=0.0; var touche_v:=0.0
# --- ACTIONS
func sauter(p:bool)->void:
	saut_tenu=p
	if not p or not vivant or not actif or bloque>0: return
	if etat==SOL: velocity.y=12.5; etat=AIR; anim("Jump_Start",2.2); Son.joue("saut",-6); Fx.fumee(global_position,.5)
	elif etat==AIR and peut_voler: decoller()
	elif etat==VOL and Time.get_ticks_msec()-_ts<320 and Time.get_ticks_msec()-_tv>900: etat=AIR; velocity.y=minf(velocity.y,-4); Son.joue("saut",-10,.7)
	_ts=Time.get_ticks_msec()
var _ts:=0; var _tv:=0; var _tenu:=0.0
func decoller()->void: etat=VOL; _tv=Time.get_ticks_msec(); velocity.y=maxf(velocity.y,9); Fx.onde(global_position,3.5,Fx.ROUGE,.5); Son.joue("envol",-4); camr.dist=4.1; boost=0; stop_anim()
func esquiver()->void:
	if not vivant or not actif or dash_cd>0 or bloque>.2: return
	var d:=direction(); if d==Vector3.ZERO: d=-avant() if etat!=VOL else avant()
	d=d.normalized(); dash_cd=.55 if not Jeu.d.juges.has("vespre") else .36; dash_t=.17; invul=.42; action=0; _frappes.clear(); _en_ray=false; dash_v=d*(52.0 if etat!=VOL else 74.0); if etat!=VOL: dash_v.y=0
	Fx.etincelles(centre(),Fx.ROUGE,1.1,-d); Fx.boule(centre(),1.1,Fx.ROUGE,.3); perso.visible=false; Son.joue("esquive",-2); anim("Vol_Avant" if etat==VOL else "Slide_Start",2.0); Jeu.vibrer(15); orienter(d,1,99)
	# esquive parfaite : le monde ralentit
	for e in Jeu.etres:
		if e.vivant and e.camp!=0 and e.menace>0 and e.menace<.42 and e.global_position.distance_to(global_position)<e.portee_menace+2.5: Jeu.temps_fige=maxf(Jeu.temps_fige,.0); ralenti(); break
func ralenti()->void: Fx.secousse(.15); Son.joue("ralenti"); energie=minf(Jeu.energie_max(),energie+22); Engine.time_scale=.35; Jeu.message.emit("","Esquive parfaite",1.0); await get_tree().create_timer(.65,true,false,true).timeout; Engine.time_scale=1.0
func viser(r:float)->Node3D: 
	if camr.verrou and is_instance_valid(camr.verrou) and camr.verrou.vivant: return camr.verrou
	return Jeu.cible(centre(),camr.avant() if direction()==Vector3.ZERO else direction().normalized(),r)
func attaquer()->void:
	if not vivant or not actif or bloque>0 or _en_ray: return
	if action>.10: tampon=.35; return
	hors_combat=0; var c:=viser(9.0 if etat!=VOL else 16.0); var d:=avant()
	if c:
		d=(c.centre()-centre()); var dd:=d.length(); d=d.normalized(); orienter(d,1,99); if dd>2.4+c.rayon and dd<16: velocity=d*minf(34,(dd-1.6-c.rayon)*7.5); if etat!=VOL: velocity.y=0
	elif direction()!=Vector3.ZERO: orienter(direction(),1,99); d=direction().normalized(); velocity=d*8
	_lame_t=.9; var f:=Jeu.force()*(1.8 if fusion>0 else 1.0)
	if etat==AIR and global_position.y-Jeu.niveau.sol(global_position)>3: # plongeon
		anim("Ecrase",1.25); velocity=Vector3(d.x*6,-42,d.z*6); action=.4; combo=0; return
	var L:=[["Mo_A",1.85,.21,22.0,3.3,.40],["Mo_B",1.85,.21,24.0,3.3,.40],["Mo_C",1.70,.24,30.0,3.6,.46],["Mo_D",2.0,.38,52.0,5.4,.72]]
	if etat==VOL: L[3]=["Deux_Mains",1.3,.24,48.0,5.0,.7]
	var a=L[combo]; anim(a[0],a[1]); action=a[5]; _tr=a[5]; fenetre=a[5]+.55; Son.ici("lame",centre(),-3,1.0-.05*combo); var fin:=combo==3; combo=(combo+1)%4
	_frappes.append([a[2],func():
		var p:=centre()+avant()*(1.5 if not fin else 2.0); var n:=_zone(p,a[4],a[3]*f,5.0 if not fin else 13.0,not fin)
		if fin: Fx.onde(Vector3(p.x,global_position.y,p.z),6,Fx.ROUGE); Fx.debris(p-Vector3(0,1,0),.9); Son.ici("impact_sol",p,2); Fx.secousse(.35)
		if n>0: Fx.arret(45 if not fin else 95); Fx.secousse(.14 if not fin else .42,.18); Jeu.vibrer(18 if not fin else 45)])
func _zone(p:Vector3,r:float,deg:float,recul:float,avant_seul:=false)->int:
	var n:=0
	for e in Jeu.proches(p,r+3.5,0):
		if e.camp==2 and not e.hostile_ok(): continue
		if e.global_position.distance_to(p)>r+e.rayon+1.2 and e.centre().distance_to(p)>r+e.rayon: continue
		if avant_seul and avant().dot((e.centre()-centre()).normalized())<-.1: continue
		var v:Vector3=e.centre()-centre(); v.y=maxf(v.y,.6); e.subir(deg,v.normalized()*recul,self); Fx.impact(e.centre()-v.normalized()*e.rayon*.6,Fx.ROUGE if e.type!="civil" else Color(.6,.1,.1),1.0); n+=1
	if Jeu.niveau.has_method("frapper"): if Jeu.niveau.frapper(p,r,deg): n+=1
	if n>0: Son.ici("coup",p,0); hors_combat=0; energie=minf(Jeu.energie_max(),energie+3.0*n)
	return n
func pret(k:String)->bool: return Jeu.rang(k)>0 and recharges.get(k,0.0)<=0 and energie>=Jeu.POUVOIRS[k].cout and vivant and actif
func pouvoir(k:String,appui:=true)->void:
	if k=="": return
	if k=="regard": regard_tenu=appui; return
	if not appui or not vivant or not actif or action>.15 or bloque>0: return
	if not pret(k): Son.joue("refus",-8); return
	energie-=Jeu.POUVOIRS[k].cout; recharges[k]=Jeu.POUVOIRS[k].recharge*(1.0-.12*(Jeu.rang(k)-1)); hors_combat=0; _en_ray=false
	var c:=viser(60); var d:=camr.avant(); if c: d=(c.centre()-centre()).normalized()
	orienter(d,1,99); call("_p_"+k,c,d,Jeu.rang(k),Jeu.force()*(1.6 if fusion>0 else 1.0)); change.emit(); Jeu.vibrer(30)
func _p_singularite(c,d:Vector3,r:int,f:float)->void:
	action=anim("Deux_Mains",1.1)*.7; Son.parfois("c04"); var but:Vector3=c.centre() if c else centre()+d*16; but.y=maxf(but.y,Jeu.niveau.sol(but)+2.2)
	_frappes.append([.3,func(): Singularite.ouvrir(but,4.5+1.8*r,(26+16*r)*f,2.6+.4*r)])
func _p_eclats(c,d:Vector3,r:int,f:float)->void:
	action=anim("OverhandThrow",2.0)*.6; var n:=5+3*r
	for i in n: _frappes.append([.16+i*.035,func():
		var cc=c if c and is_instance_valid(c) and c.vivant else viser(50); var a:=(i-(n-1)/2.0)/n; var p:=centre()+Vector3(0,.6,0)+vis.global_basis*Vector3(a*2.6,absf(a)*-.4+.9,-.3); var dd:=(d+vis.global_basis.x*a*1.1+Vector3(0,.25,0)).normalized(); Projectile.lancer("eclat",p,dd*34,0,(13+4*r)*f,cc,self); Son.ici("eclat",p,-6,1.2,.2)])
func _p_onde(_c,_d,r:int,f:float)->void:
	action=anim("Cri",1.9)*.62; bloque=.3; Son.parfois("c01"); var R:=8.0+3.0*r
	_frappes.append([.42,func(): var p:=global_position; Fx.onde(p,R*1.25,Fx.ROUGE,.8); Fx.onde(centre(),R,Fx.BLANC,.5); Fx.boule(centre(),R*.55,Fx.ROUGE,.5); Fx.debris(p,1.2); Fx.fumee(p,2); Fx.secousse(.75,.4); Fx.lumiere(centre(),Fx.ROUGE,12,R*2,.6); Son.ici("onde",p,5); _zone(p+Vector3(0,1,0),R,(34+18*r)*f,20.0); Jeu.vibrer(70)])
func _p_meteore(c,d:Vector3,r:int,f:float)->void:
	action=anim("Ciel",1.15)*.8; bloque=.5; Son.parfois("c06"); var but:Vector3
	if c: but=c.global_position
	else:
		but=centre()+d*34; for i in 40: var q:=centre()+d*(i*3.0); if q.y<Jeu.niveau.sol(q)+.3: but=q; break
	if c==null or c.global_position.y-Jeu.niveau.sol(c.global_position)<9: but.y=Jeu.niveau.sol(but)
	_frappes.append([.35,func(): Meteore.appeler(but,7.0+2.0*r,(80+45*r)*f)])
func _p_temps(_c,_d,r:int,_f)->void:
	action=.45; anim("Chest_Open",2.4,true); Son.parfois("c07"); Son.joue("temps",2); Jeu.temps_fige=3.0+1.2*r; Fx.onde(centre(),60,Color(.8,.78,.85),1.2); Fx.boule(centre(),14,Color(.6,.58,.7),.8); Fx.secousse(.3)
func _p_vrilles(_c,_d,r:int,f:float)->void:
	action=anim("Cri",2.1)*.6; Son.parfois("v09"); var l:=Jeu.proches(centre(),13+3*r,0); l.sort_custom(func(a,b): return a.global_position.distance_squared_to(global_position)<b.global_position.distance_squared_to(global_position)); var n:=0
	for e in l:
		if e.camp==2: continue
		n+=1; if n>4+2*r: break
		_frappes.append([.3+n*.04,func(): if is_instance_valid(e) and e.vivant: Vrille.jaillir(self,e,(38+16*r)*f)])
	if n==0: for i in 4: _frappes.append([.3+i*.05,func(): Vrille.jaillir(self,null,0)])
	_frappes.append([.28,func(): Son.ici("vrilles",centre(),3); Fx.onde(global_position,6,Fx.NOIR)])
func _p_legion(_c,_d,r:int,_f)->void:
	action=anim("Ciel",1.3)*.6; Son.parfois("c08"); if Jeu.niveau.has_method("appeler_fideles"): Jeu.niveau.appeler_fideles(3+2*r)
	Fx.onde(global_position,9,Fx.ROUGE,.9); Son.joue("envoute",0)
func _rayon(dt:float)->void:
	var veut:=regard_tenu and vivant and actif and Jeu.rang("regard")>0 and energie>(6.0 if not _en_ray else .5) and dash_t<=0 and bloque<=0 and (action<=0 or _en_ray)
	if veut and not _en_ray: Son.parfois("c03",40); _tick=0; anim("Rayon",1.0,true)
	_en_ray=veut; ray.visible=veut; ray2.visible=veut; Son.boucle("rayon",-4.0 if veut else -60.0,1.0)
	if not veut: return
	hors_combat=0; energie-=dt*(17.0-2.0*Jeu.rang("regard"))
	if int(Time.get_ticks_msec()/600)!=int((Time.get_ticks_msec()-dt*1000)/600): anim("Rayon",1.0,true)
	var o:=perso.os_pos("Head",Vector3(0,.085,.10)); var c:=viser(75); var d:=camr.avant(); if c: d=(c.centre()-o).normalized()
	else: d=(camr.cam.global_position+camr.avant()*60-o).normalized()
	orienter(d,dt,14); var L:=75.0; var fin:=o+d*L; var touche:Node3D=null
	for i in 38: var q:=o+d*(i*2.0); if q.y<Jeu.niveau.sol(q): L=i*2.0; fin=q; break
	var rq:=PhysicsRayQueryParameters3D.create(o,fin,1); var h:=get_world_3d().direct_space_state.intersect_ray(rq); if h: fin=h.position; L=o.distance_to(fin)
	for e in Jeu.etres:
		if not e.vivant or e.camp==0 or e.camp==2: continue
		var v:Vector3=e.centre()-o; var pr:=v.dot(d); if pr>0 and pr<L and (v-d*pr).length()<e.rayon+.55: L=pr; touche=e; fin=o+d*pr
	for k in 2: var r:MeshInstance3D=[ray,ray2][k]; var s:=vis.global_basis.x*(.040 if k==0 else -.040); var a:=o+s; var m:=(a+fin)*.5; var y:=(fin-a); r.global_transform=Transform3D(Basis(Quaternion(Vector3.UP,y.normalized()) if absf(y.normalized().dot(Vector3.DOWN))<.999 else Quaternion(Vector3.RIGHT,PI)).scaled_local(Vector3(1.0+.35*Jeu.rang("regard"),y.length(),1.0+.35*Jeu.rang("regard"))),m)
	_tick-=dt
	if _tick<=0:
		_tick=.10; Fx.etincelles(fin,Fx.ROUGE,.7,-d); Fx.lumiere(fin,Fx.ROUGE,5,8,.12); var dg:=(6.0+2.6*Jeu.rang("regard"))*Jeu.force()
		if touche: touche.subir(dg,d*1.2,self,true)
		elif Jeu.niveau.has_method("frapper"): Jeu.niveau.frapper(fin,1.5,dg*1.5)
		Fx.secousse(.05,.1)
# --- FUSION
func fusion_prete()->bool: return Jeu.d.symbiote and fusion_j>=100 and fusion<=0 and vivant and actif
func fusionner()->void:
	if not fusion_prete(): return
	fusion=16.0; fusion_j=0; anim("Cri",1.4); bloque=1.0; invul=1.6; vie=Jeu.vie_max(); energie=Jeu.energie_max(); Son.dire("v07" if randf()<.4 else "c18",false); Son.joue("fusion",3); create_tween().tween_method(func(v): perso.p_umna("symbiote",v),.52,1.0,.7); create_tween().tween_property(perso,"scale",Vector3.ONE*1.5,.7); perso.p_umna("energie",2.6)
	await get_tree().create_timer(.55).timeout; Fx.onde(global_position,18,Fx.ROUGE,1.0); Fx.boule(centre(),8,Fx.NOIR,.8); Fx.debris(global_position,1.4,1.4); Fx.secousse(1,.6); _zone(centre(),14,80*Jeu.force(),18)
func _fin_fusion()->void: create_tween().tween_method(func(v): perso.p_umna("symbiote",v),1.0,.52,.8); create_tween().tween_property(perso,"scale",Vector3.ONE*1.22,.6); perso.p_umna("energie",1.35)
# --- DÉGÂTS
func subir(deg:float,recul:=Vector3.ZERO,_de=null,_leger:=false)->void:
	if not vivant or invul>0 or Jeu.en_cine or not actif: return
	hors_combat=0; if fusion>0: deg*=.35
	if is_instance_valid(Jeu.niveau) and Jeu.niveau.boss!=null: deg*=Jeu.niveau.clemence
	vie-=deg; touche_v=1.0; change.emit(); Fx.secousse(clampf(deg*.012,.05,.5),.2); Jeu.vibrer(int(clampf(deg,10,60)))
	if deg>1.5: Son.ici("touche",centre(),-3)
	if deg>=24 and bloque<=0 and fusion<=0 and etat!=VOL: anim("Hit_Knockback" if deg>=40 else "Hit_Chest",1.3); bloque=.32; action=0; _frappes.clear(); velocity+=recul
	elif recul.length()>6: velocity+=recul*.6
	if vie<=0: _mourir()
func _mourir()->void:
	vivant=false; vie=0; _en_ray=false; ray.visible=false; ray2.visible=false; if fusion>0: fusion=0; _fin_fusion()
	anim("Mort_Avant",1.0); Son.joue("mort",2); Fx.debris(centre(),1); mort.emit()
func ressusciter(p:Vector3)->void: global_position=p; vie=Jeu.vie_max(); energie=Jeu.energie_max(); vivant=true; velocity=Vector3.ZERO; etat=SOL; invul=2.5; bloque=0; action=0; stop_anim(); anim("Cri",1.4); camr.poser()
