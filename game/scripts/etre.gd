class_name Etre extends Node3D
## Tout ce qui vit à part l'Umna : gardes célestes, soldats, civils, fidèles. Sans physique : hauteur analytique.
signal meurt(e)
signal touche_par(e)
enum E {REPOS,PATROUILLE,CHASSE,ATTAQUE,TOUCHE,PROJETE,MORT,PARLE,FUITE,GENOUX}
const T:={
"civil_h1":{"m":"civil_h1","pv":45,"vit":4.6,"deg":7,"por":1.7,"ess":2,"ech":1.0,"r":.45,"civil":true,"att":["Punch_Cross","Punch_Jab"]},
"civil_h2":{"m":"civil_h2","pv":45,"vit":4.4,"deg":7,"por":1.7,"ess":2,"ech":1.0,"r":.45,"civil":true,"att":["Punch_Cross","Melee_Hook"]},
"civil_f1":{"m":"civil_f1","pv":45,"vit":4.7,"deg":7,"por":1.7,"ess":2,"ech":1.0,"r":.45,"civil":true,"att":["Punch_Jab","Melee_Hook"]},
"civil_f2":{"m":"civil_f2","pv":45,"vit":4.5,"deg":7,"por":1.7,"ess":2,"ech":1.0,"r":.45,"civil":true,"att":["Punch_Cross","Punch_Jab"]},
"soldat":{"m":"soldat","pv":62,"vit":4.8,"deg":4.5,"por":27.0,"ess":11,"ech":1.02,"r":.5,"tir":"balle","att":["Pistol_Shoot"]},
"roquettier":{"m":"soldat","pv":80,"vit":4.0,"deg":22,"por":38.0,"ess":18,"ech":1.08,"r":.5,"tir":"roquette","att":["Pistol_Shoot"],"teinte":Color(.75,.62,.52)},
"sentinelle":{"m":"sentinelle","pv":88,"vit":6.4,"deg":12,"por":2.9,"ess":16,"ech":1.16,"r":.65,"att":["Sword_Regular_A","Sword_Regular_B","Sword_Attack"]},
"lancier":{"m":"sentinelle","pv":70,"vit":4.6,"deg":13,"por":26.0,"ess":18,"ech":1.12,"r":.65,"tir":"or","att":["OverhandThrow"],"teinte":Color(1.5,1.1,.7)},
"elite":{"m":"sentinelle","pv":310,"vit":6.8,"deg":21,"por":3.7,"ess":60,"ech":1.5,"r":.85,"att":["Sword_Regular_C","Sword_Heavy_Combo","Ecrase"],"teinte":Color(1.7,.72,.55),"tenace":true,"masse":2.0},
"veilleur":{"m":"","pv":48,"vit":7.5,"deg":10,"por":24.0,"ess":14,"ech":1.0,"r":.9,"tir":"or","att":[""],"vol":true},
"colosse":{"m":"colosse","pv":760,"vit":4.2,"deg":34,"por":6.4,"ess":120,"ech":2.3,"r":2.0,"att":["Ecrase","Melee_Hook"],"tenace":true,"masse":5.0,"lourd":true}}
var type:=""; var K:Dictionary; var camp:=1; var vivant:=true; var pv:=50.0; var pv_max:=50.0; var rayon:=.5; var masse:=1.0; var menace:=0.0; var portee_menace:=3.0; var alerte:=false; var origine:=Vector3.ZERO; var perso:Perso; var corps:Node3D; var etat:=E.REPOS
var cible; var vel:=Vector3.ZERO; var tps:=0.0; var recharge:=0.0; var pens:=0.0; var but:=Vector3.ZERO; var tv:=0.0; var frappes:Array=[]; var suit:=false; var ephemere:=0.0; var ombre_:=false; var inactif:=false; var force_:=1.0; var vue:=30.0; var rang_suite:=0; var neuf_vie:=0.0; var barre:=0.0; var bourdon:=0.0; var tick_i:=0; var nom:=""; var hostile:=false; var fixe:=false; var dist_j:=999.0; var _haut:=0.0; var cendre:=-1.0; var village:=""; var _phase:=randf()*10
static func creer(t:String,c:=1)->Etre:
	var e:=Etre.new(); e._init_type(t,c); return e
func _init_type(t:String,c:int)->void:
	type=t; K=T[t]; camp=c; pv=K.pv*(1.0+.09*(Jeu.d.niv-1) if c==1 else 1.0+.14*(Jeu.d.niv-1)); if c==0: pv*=2.2
	pv_max=pv; rayon=K.r; masse=K.get("masse",1.0); force_=(1.0+.055*(Jeu.d.niv-1)) if c==1 else 1.3+.17*(Jeu.d.niv-1); recharge=randf_range(.4,1.8)
func _ready()->void:
	Jeu.etres.append(self); tick_i=randi()%8
	if K.m!="":
		perso=Perso.creer(K.m,K.ech); corps=perso; add_child(perso); perso.jouer("Idle"); perso.ap.advance(randf()*2)
		if K.has("teinte"): _teinter(K.teinte)
		if type=="colosse": perso.ap.speed_scale=.7
	else: corps=(load("res://assets/decor/oeil.glb") as PackedScene).instantiate(); add_child(corps)
	if perso: perso.param("juges",1.0 if camp==1 else 0.0)
	if camp==0: _envouter_visuel(1.0)
func _exit_tree()->void: Jeu.etres.erase(self)
static var _teintes:={}
func _teinter(c:Color)->void:
	if not _teintes.has(type):
		var m:ShaderMaterial=Perso.materiau(K.m).duplicate(); m.set_shader_parameter("teinte",c); _teintes[type]=m
		if type=="elite": m.set_shader_parameter("lueur",Color(1,.35,.12)); m.set_shader_parameter("energie",1.8)
	for m in perso.maillages: m.material_override=_teintes[type]
func _envouter_visuel(v:float)->void: if perso: perso.param("envoute",v)
func centre()->Vector3: return global_position+Vector3(0,(1.05*K.ech if K.m!="" else 0.0),0)
func hostile_ok()->bool: return hostile
func entree()->void:
	cendre=1.0; if perso: perso.param("cendre",1.0)
	Fx.etincelles(global_position+Vector3.UP,Fx.OR if camp==1 else Fx.ROUGE,.7)
func calmer()->void: etat=E.REPOS; alerte=false; cible=null; menace=0; frappes.clear(); pv=pv_max; vel=Vector3.ZERO; global_position=Vector3(origine.x,global_position.y,origine.z); _jouer("Idle")
func _jouer(a:String,f:=.2,v:=1.0,force:=false)->float:
	if perso: return perso.jouer(a,f,v,force)
	return .6/v
func _physics_process(dt:float)->void:
	tick_i+=1
	if tick_i%6==0 and is_instance_valid(Jeu.joueur):
		dist_j=global_position.distance_to(Jeu.joueur.global_position); var loin:=dist_j>(150.0 if type!="colosse" else 260.0) and not alerte
		if loin!=inactif: inactif=loin; visible=not loin; if perso: perso.ap.active=not loin
		if perso and not loin: perso.ombre(dist_j<28)
	if inactif: return
	if perso and dist_j>45 and vivant: # animation à cadence réduite au loin
		if perso.ap.callback_mode_process!=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL: perso.ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		if tick_i%4==0 and not(Jeu.temps_fige>0 and camp!=0): perso.ap.advance(dt*4)
	elif perso and perso.ap.callback_mode_process!=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE: perso.ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	if cendre>=0:
		if vivant: cendre-=dt*1.6; if cendre<=0: cendre=-1.0
		if perso: perso.param("cendre",maxf(0,cendre))
	if tv>0: tv=maxf(0,tv-dt*5); if perso: perso.param("touche",tv)
	barre=maxf(0,barre-dt)
	var fg:=Jeu.temps_fige>0 and camp!=0
	if fg!=_fige: _fige=fg; if perso: perso.ap.speed_scale=0.0 if fg else 1.0; perso.param("fige",1.0 if fg else 0.0)
	if fg and etat!=E.MORT: return
	if ephemere>0: ephemere-=dt; if ephemere<=0 and vivant: _mourir(Vector3.ZERO)
	recharge-=dt; tps-=dt; menace=maxf(0,menace-dt)
	for i in range(frappes.size()-1,-1,-1):
		frappes[i][0]-=dt
		if frappes[i][0]<=0: var f=frappes[i]; frappes.remove_at(i); f[1].call()
	penser(dt); _bouger(dt)
var _fige:=false
func _bouger(dt:float)->void:
	var p:=global_position; var s:float=Jeu.niveau.sol(p)
	if K.get("vol",false):
		p+=vel*dt; s=Jeu.niveau.sol(p); if etat!=E.MORT and etat!=E.PROJETE: var h:=s+4.2+sin(Time.get_ticks_msec()*.0016+_phase)*.7; p.y=lerpf(p.y,maxf(h,(cible.centre().y+1.5) if cible!=null and is_instance_valid(cible) else h),minf(1,dt*1.8))
		else: vel.y-=20*dt; p.y=maxf(p.y,s+.3)
		global_position=p; return
	if etat==E.PROJETE or (etat==E.MORT and p.y>s+.05):
		vel.y-=22*dt; p+=vel*dt; s=Jeu.niveau.sol(p); if p.y<=s: p.y=s; _retombe()
		if s<-60 and p.y<origine.y-22 and vivant: global_position=p; subir(99999,Vector3.ZERO,Jeu.joueur); return
	else:
		p.x+=vel.x*dt; p.z+=vel.z*dt; if tick_i%2==0: p=Jeu.niveau.pousser(p,rayon)
		s=Jeu.niveau.sol(p); if s<-40: # ne tombe pas dans le vide
			p=global_position; vel=Vector3.ZERO; s=Jeu.niveau.sol(p)
		p.y=lerpf(p.y,s,minf(1,dt*14)) if absf(p.y-s)<2.5 else s
	global_position=p
func _retombe()->void:
	var v:=vel.length(); vel=Vector3.ZERO
	if etat==E.PROJETE:
		if v>19: subir((v-17)*2.2,Vector3.ZERO,Jeu.joueur,true)
		if not vivant: return
		Fx.fumee(global_position,.5); etat=E.TOUCHE; tps=.95; _jouer("LayToIdle",.12,1.7,true)
func aspirer(p:Vector3,f:float,dt:float)->void:
	if not vivant: return
	if masse>3: vel=vel.lerp((p-centre()).normalized()*f*.3,dt*4); return
	if etat!=E.PROJETE: etat=E.PROJETE; menace=0; frappes.clear(); _jouer("Hit_Knockback",.1,.6)
	var v:Vector3=(p-centre()); vel=vel.lerp(v.normalized()*minf(maxf(f,0)+3,v.length()*7)+v.cross(Vector3.UP).normalized()*5,minf(1,dt*7)); vel.y+=22*dt; if perso: perso.rotation.x+=dt*4
# --- cerveau
func _ennemi(o)->bool: return o!=null and is_instance_valid(o) and o.vivant and (o.camp!=camp) and not(o.camp==2)
func chercher()->void:
	cible=null; var bd:=vue*(1.7 if alerte else 1.0); var b=null
	if camp==1:
		var j=Jeu.joueur
		if is_instance_valid(j) and j.vivant and j.actif and not Jeu.en_cine: var d:=global_position.distance_to(j.global_position); if d<bd: b=j; bd=d*.8
	for e in Jeu.etres:
		if e==self or not _ennemi(e) or e.inactif: continue
		var d:=global_position.distance_to(e.global_position); if d<bd: bd=d; b=e
	if camp==0 and b!=null and (suit or ephemere>0) and b.global_position.distance_to(Jeu.joueur.global_position)>34: b=null
	cible=b
	if b!=null and not alerte:
		alerte=true; if camp==1 and not fixe:
			for e in Jeu.proches(global_position,18,-1): if e.camp==1: e.alerte=true
			if type=="soldat" and randf()<.5: Son.parfois(["t10","c16","t11"].pick_random(),45)
func penser(dt:float)->void:
	match etat:
		E.MORT:
			if tps<0: cendre=(0.0 if cendre<0 else cendre)+dt*.75; if perso: perso.param("cendre",cendre)
			if cendre>=1.0: queue_free()
			elif not perso and tps<-.1: queue_free()
			return
		E.TOUCHE: vel=vel.lerp(Vector3.ZERO,dt*6); if perso: perso.rotation.x=lerp_angle(perso.rotation.x,0,minf(1,dt*12))
		E.PROJETE: return
		E.PARLE: vel=Vector3.ZERO; _face(Jeu.joueur.global_position,dt); return
		E.GENOUX: vel=Vector3.ZERO; return
		E.ATTAQUE:
			vel=vel.lerp(Vector3.ZERO,dt*7); if _ennemi(cible) and menace>.12: _face(cible.global_position,dt*(.55 if type=="colosse" else 1.0))
	if (etat==E.TOUCHE or etat==E.ATTAQUE):
		if tps<=0: etat=E.CHASSE if alerte else E.REPOS
		return
	pens-=dt
	if pens<=0:
		pens=randf_range(.25,.5); if camp!=2 or hostile: chercher()
	elif cible!=null and not _ennemi(cible): cible=null; pens=0
	if camp==2 and not hostile: _vie_civile(dt); return
	if cible==null:
		if camp==0 and (suit or ephemere>0): _suivre(dt)
		else: _patrouille(dt)
		return
	_combat(dt)
func _face(p:Vector3,dt:float)->void: var v:=p-global_position; if Vector2(v.x,v.z).length()>.1: rotation.y=lerp_angle(rotation.y,atan2(-v.x,-v.z),minf(1,dt*8)); if not perso: corps.rotation.x=lerp_angle(corps.rotation.x,atan2(v.y,Vector2(v.x,v.z).length()),minf(1,dt*6))
func _aller(p:Vector3,v:float,dt:float)->void:
	var d:=p-global_position; d.y=0; var L:=d.length(); if L<.25: vel=vel.lerp(Vector3.ZERO,dt*8)
	else:
		d/=L; if tick_i%3==0: # écartement
			_ec=Vector3.ZERO
			for e in Jeu.etres: if e!=self and e.vivant: var q:Vector3=global_position-e.global_position; q.y=0; var l:=q.length(); if l<rayon+e.rayon+.8 and l>.01: _ec+=q/l*(1.0-l/(rayon+e.rayon+.8))
		vel=vel.lerp((d+_ec*1.4).normalized()*v,minf(1,dt*6)); _face(global_position+vel,dt)
	_marche()
var _ec:=Vector3.ZERO
func _marche()->void:
	if not perso: return
	var v=Vector2(vel.x,vel.z).length()/K.ech
	if v<.35: _jouer("Zombie_Idle" if camp==0 and K.get("civil",false) and not suit else ("Pistol_Idle" if type in ["soldat","roquettier"] and alerte else "Idle"),.25,.8 if type=="colosse" else 1.0)
	elif v<2.4: _jouer("Mo_Marche",.25,clampf(v/1.45,.55,1.6)) # vitesse / foulée : les pieds ne glissent pas
	elif v<4.9: _jouer("Mo_Course",.25,clampf(v/2.19,1.0,2.1))
	else: _jouer("Mo_Sprint",.25,clampf(v/2.55,1.2,2.4))
func _patrouille(dt:float)->void:
	if fixe: vel=vel.lerp(Vector3.ZERO,dt*6); _marche(); return
	if tps<=0: tps=randf_range(3,8); but=origine+Vector3(randf_range(-9,9),0,randf_range(-9,9)) if randf()<.6 else global_position
	_aller(but,1.6*K.ech,dt); if alerte and tps<-0: alerte=false
	if global_position.distance_to(but)<1: but=global_position
func _suivre(dt:float)->void:
	var j=Jeu.joueur; var a:=rang_suite*2.4; var r:=3.4+rang_suite*.55; var p:Vector3=j.global_position+Vector3(cos(a),0,sin(a))*r; var d:=global_position.distance_to(p)
	if d>55: # rattrape l'Umna quand il vole
		var s:float=Jeu.niveau.sol(p); if j.global_position.y-s<30: p.y=s; global_position=p; Fx.etincelles(p+Vector3.UP,Fx.ROUGE,.6); return
	if d>1.6: _aller(p,clampf(d*1.1,1.4,K.vit*1.6+4),dt)
	else: vel=vel.lerp(Vector3.ZERO,dt*7); _marche()
func _vie_civile(dt:float)->void:
	var j=Jeu.joueur
	if etat==E.FUITE:
		if tps<=0: etat=E.REPOS; tps=0
		else: _aller(global_position+(global_position-but).normalized()*6,K.vit*1.35,dt)
		return
	if dist_j<11 and is_instance_valid(j) and (j.velocity.length()<16) and tick_i%2==0 and not _vu: _vu=true; _jouer("Idle_Talking",.3); tps=2.5; Son.parfois(["t03","t04","t20"].pick_random(),90)
	if _vu and dist_j<9: vel=Vector3.ZERO; _face(j.global_position,dt); return
	if dist_j>22: _vu=false
	if tps<=0: tps=randf_range(4,11); but=origine+Vector3(randf_range(-10,10),0,randf_range(-10,10)) if randf()<.62 else global_position; _pose=["Idle_Talking","Idle_FoldArms","Idle_TalkingPhone","Idle","Idle"].pick_random()
	if global_position.distance_to(but)<.6: vel=vel.lerp(Vector3.ZERO,dt*8); _jouer(_pose,.3)
	else: _aller(but,1.35,dt)
var _vu:=false; var _pose:="Idle"
func fuir(de:Vector3)->void: if camp==2 and etat!=E.MORT and etat!=E.PARLE: etat=E.FUITE; but=de; tps=randf_range(4,8)
func _combat(dt:float)->void:
	var d:float=global_position.distance_to(cible.global_position); var dh:float=absf(cible.global_position.y-global_position.y); var pm:float=K.por+cible.rayon
	if K.has("tir"):
		var ideal:float=K.por*.6
		if d>pm: _aller(cible.global_position,K.vit,dt)
		elif d<ideal*.4 and not K.get("vol",false): _aller(global_position+(global_position-cible.global_position).normalized()*4,K.vit*.8,dt)
		else:
			if bourdon<=0: bourdon=randf_range(1.2,3.0); _cote=[-1.0,1.0,0.0].pick_random()
			bourdon-=dt; var v:Vector3=(cible.global_position-global_position).normalized(); vel=vel.lerp(v.cross(Vector3.UP)*_cote*K.vit*.42,dt*4); vel.y=0; _face(cible.global_position,dt)
			if perso: _jouer("Pistol_Aim_Neutral" if type!="lancier" and absf(_cote)<.1 else ("Walk" if absf(_cote)>.1 else "Idle"),.25)
		if recharge<=0 and d<pm*1.1: _tirer(d)
		return
	if d>pm*.92 or dh>4.5*K.ech:
		if dh>5 and d<pm+dh+1: # cible en l'air : lance ou attend
			vel=vel.lerp(Vector3.ZERO,dt*5); _face(cible.global_position,dt); _marche()
			if recharge<=0 and type!="soldat": _lancer_arme()
			return
		if type=="colosse" and recharge<=0 and d>14 and d<60: _roc(); return
		_aller(cible.global_position,K.vit*(1.0 if d>5 else .75),dt)
	else:
		vel=vel.lerp(Vector3.ZERO,dt*8); _face(cible.global_position,dt)
		if recharge<=0 and _jeton(): _frapper()
		else: _marche()
var _cote:=0.0
func _jeton()->bool: # trois assaillants au plus frappent l'Umna en même temps
	if cible!=Jeu.joueur: return true
	var n:=0
	for e in Jeu.etres: if e!=self and e.etat==E.ATTAQUE and e.cible==Jeu.joueur: n+=1
	return n<3
func _frapper()->void:
	etat=E.ATTAQUE; var i:int=randi()%K.att.size(); var a:String=K.att[i]; var v:=1.0; var h:=.45; var r:float=K.por
	match a:
		"Sword_Regular_A": v=.85; h=.36
		"Sword_Regular_B": v=.85; h=.38
		"Sword_Attack": v=.9; h=.42
		"Sword_Regular_C": v=.95; h=.62; r+=.8
		"Sword_Heavy_Combo": v=.95; h=.75; r+=1.0
		"Ecrase": v=.62 if type=="colosse" else .85; h=1.05 if type=="colosse" else .72; r+=2.6 if type=="colosse" else 2.0
		"Melee_Hook": v=.55 if type=="colosse" else 1.0; h=.75 if type=="colosse" else .4
		_: v=1.0; h=.34
	var du:=_jouer(a,.12,v,true); tps=minf(du,h+.75); menace=h; portee_menace=r; recharge=h+randf_range(.9,2.1)*(1.5 if camp==0 else 1.0)
	if a=="Ecrase": Fx.cercle(global_position+avant()*(r*.45),r*.82,h,Fx.OR if camp==1 else Fx.ROUGE)
	elif camp==1 and cible==Jeu.joueur: Fx.boule(centre()+avant()*.6+Vector3(0,.5*K.ech,0),.28,Fx.OR,.22)
	if K.has("lourd") or type=="elite": Son.ici("grogne",global_position,2,.8 if type=="colosse" else 1.1)
	frappes.append([h,func():
		if not vivant: return
		Son.ici("lame" if K.m=="sentinelle" else "swing",centre(),-5,.8); var z:=global_position+avant()*(r*.45)
		if a=="Ecrase": Fx.onde(z,r,Fx.OR if camp==1 else Fx.ROUGE); Fx.debris(z,1.1); Fx.fumee(z,1.4); Son.ici("impact_sol",z,3); Fx.secousse(clampf(1.4-dist_j*.04,0,.7)); if type=="colosse": Jeu.niveau.frapper(z,r,60)
		for o in ([Jeu.joueur] if camp==1 else [])+Jeu.proches(global_position,r+2.5,camp):
			if not _ennemi(o): continue
			var q:Vector3=o.global_position-global_position; if absf(q.y)>r+1.4: continue
			q.y=0; var hors:bool=(o.global_position.distance_to(z)>r*.9+o.rayon) if a=="Ecrase" else (q.length()>r+o.rayon or avant().dot(q.normalized())<.25)
			if hors: continue
			o.subir(K.deg*force_,q.normalized()*(4.0 if K.r<.8 else 11.0)+Vector3(0,2 if K.r<.8 else 6,0),self); if o!=Jeu.joueur: Fx.impact(o.centre(),Fx.OR if camp==1 else Fx.ROUGE,.6)])
func _bouche()->Vector3: 
	if type in ["soldat","roquettier"] and perso: return perso.os_pos("hand_r")+avant()*.55+Vector3(0,.08,0)
	return centre()+avant()*.9+Vector3(0,.5 if perso else 0,0)
func _tirer(d:float)->void:
	var t:String=K.tir; var n:=1; var h:=.5; portee_menace=999.0; etat=E.ATTAQUE
	match type:
		"soldat": n=5; h=.35; tps=1.1; recharge=randf_range(1.8,3.2); _jouer("Pistol_Aim_Neutral",.12)
		"roquettier": h=.8; tps=1.3; recharge=randf_range(3.6,5.0); _jouer("Pistol_Aim_Neutral",.12)
		"lancier": h=.62; tps=1.2; recharge=randf_range(2.2,3.8); _jouer("OverhandThrow",.12,.95,true); Fx.boule(centre()+Vector3(0,.9,0),.35,Fx.OR,.5)
		"veilleur": h=.7; n=3; tps=1.1; recharge=randf_range(2.4,4.0); Fx.boule(centre()+avant()*.7,.7,Fx.OR,.7)
	menace=h if type!="soldat" else 0.0; if menace>0: portee_menace=d+5
	for i in n: frappes.append([h+i*.10,func():
		if not vivant or not _ennemi(cible): return
		var b:=_bouche(); var vv:float={"balle":88.0,"or":27.0,"roquette":26.0}[t]; var pr:Vector3=cible.centre()+(cible.velocity if cible is Joueur else cible.vel)*clampf(b.distance_to(cible.centre())/vv,0,.8)*.55; var dd:=(pr-b).normalized(); var disp:=.055 if t=="balle" else .02; dd=(dd+Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))*disp).normalized()
		if type=="veilleur": dd=dd.rotated(Vector3.UP,(i-1)*.13)
		Projectile.lancer(t,b,dd*vv,camp,K.deg*force_,cible,self); Fx.lumiere(b,Projectile.T[t].col,2.0,5,.08) if i%2==0 else null; Son.ici({"balle":"tir","or":"lance","roquette":"roquette"}[t],b,-3)])
func _lancer_arme()->void:
	etat=E.ATTAQUE; tps=1.1; recharge=randf_range(2.5,4.5); _jouer("OverhandThrow",.12,1.0,true); menace=.5; portee_menace=60
	frappes.append([.5,func(): if vivant and _ennemi(cible): var b:=centre()+Vector3(0,.9*K.ech,0); Projectile.lancer("or" if type!="colosse" else "roc",b,(cible.centre()-b).normalized()*30+(Vector3(0,6,0) if type=="colosse" else Vector3.ZERO),camp,K.deg*.8*force_,cible,self); Son.ici("lance",b,-2)])
func _roc()->void:
	etat=E.ATTAQUE; tps=1.8; recharge=randf_range(3.5,6); _jouer("OverhandThrow",.2,.6,true); menace=.95; portee_menace=70; Fx.debris(global_position+avant()*2,.7,1.4); Son.ici("grogne",global_position,3,.7)
	frappes.append([.95,func(): if vivant and _ennemi(cible): var b:=centre()+Vector3(0,3.2,0)+avant()*1.5; var c:Vector3=cible.global_position+(cible.velocity if cible is Joueur else cible.vel)*.5; var L:=Vector2(c.x-b.x,c.z-b.z).length(); var ti:=clampf(L/30.0,.5,2.0); var v:=(c-b)/ti; v.y+=.5*17*ti; Projectile.lancer("roc",b,v,camp,K.deg*force_,null,self); Son.ici("swing",b,2,.6)])
func avant()->Vector3: return -global_basis.z
# --- coups reçus
func subir(d:float,recul:=Vector3.ZERO,de=null,leger:=false)->void:
	if not vivant or cendre>.5: return
	if camp==2:
		if de is Joueur or de==null: hostile=false; fuir(global_position-recul)
		d*=1.6
	pv-=d; tv=1.0; barre=3.0; alerte=true; if perso: perso.param("touche",1.0)
	touche_par.emit(de)
	if de!=null and is_instance_valid(de) and _ennemi(de) and cible==null: cible=de
	if pv<=0: _mourir(recul); return
	if leger: return
	recul/=masse
	if K.get("tenace",false) and recul.length()<12:
		if etat!=E.ATTAQUE and masse<4: vel+=recul*.4
		return
	menace=0; frappes.clear()
	if recul.length()>9: etat=E.PROJETE; vel=recul+Vector3(0,3,0); _jouer("Hit_Knockback",.08,1.0,true)
	else: etat=E.TOUCHE; tps=.42; vel=recul; _jouer(["Hit_Chest","Hit_Head"].pick_random(),.07,1.4,true); recharge=maxf(recharge,.7)
	if K.has("vol"): etat=E.TOUCHE
func _mourir(recul:Vector3)->void:
	vivant=false; pv=0; etat=E.MORT; menace=0; frappes.clear(); tps=1.7; if perso: perso.rotation.x=0
	vel=recul.limit_length(20)/masse; if perso: _jouer("Death01",.1,1.15,true)
	else: tps=.05; Fx.explosion(global_position,2.2,Fx.OR)
	if K.get("tenace",false): Fx.explosion(centre(),rayon*2.2,Fx.OR if camp==1 else Fx.ROUGE)
	elif K.m=="sentinelle": Fx.impact(centre(),Fx.OR if camp==1 else Fx.ROUGE,1.2); Fx.debris(centre(),.6,.7)
	Son.ici("mort_garde" if not K.get("civil",false) else "mort_civil",centre(),-3); meurt.emit(self)
# --- ensorcellement
func ensorceler()->void:
	if camp==0 or not vivant: return
	if perso: perso.param("juges",0.0)
	camp=0; hostile=false; alerte=false; cible=null; pv_max=K.pv*2.2*(1.0+.14*(Jeu.d.niv-1)); pv=pv_max; force_=1.3+.17*(Jeu.d.niv-1); etat=E.GENOUX; _jouer("Genoux",.35); create_tween().tween_method(_envouter_visuel,0.0,1.0,1.4); Fx.etincelles(centre(),Fx.ROUGE,.6); Fx.onde(global_position,2.6,Fx.ROUGE,1.0); Son.ici("envoute",centre(),0)
	await get_tree().create_timer(2.1).timeout
	if is_instance_valid(self) and vivant and etat==E.GENOUX: etat=E.REPOS; _jouer("Idle",.4)
