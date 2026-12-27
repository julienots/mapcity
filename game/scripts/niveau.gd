class_name Niveau extends Node3D
## Base commune des lieux : sol analytique, apparitions, fidèles, récompenses, temps figé.
signal termine(suivant)
var joueur:Joueur; var camr:CameraJeu; var env:Environment; var we:WorldEnvironment; var soleil:DirectionalLight3D; var fini:=false; var actif:=false; var reapparition:=Vector3.ZERO; var fideles:Array=[]; var legion:Array=[]
var cinema:Cinema; var objectif:=""; var repere:Vector3=Vector3.INF; var en_combat:=0.0; var mus_calme:=""; var mus_combat:=""; var mus_boss:=""; var boss=null; var clemence:=1.0; var clem_b:=""
func ressources()->Array: return []
func construire()->void: pass
func demarrer()->void: pass
func sol(_p:Vector3)->float: return 0.0
func frapper(_p:Vector3,_r:float,_d:float)->bool: return false
func pousser(p:Vector3,_r:float)->Vector3: return p
func qualite(_q:int)->void: pass
func interactions()->Array: return []   # [{pos, texte, rayon, id}]
func interagir(_i:Dictionary)->void: pass
func ciel(ch:String)->ShaderMaterial:
	we=WorldEnvironment.new(); env=Environment.new(); we.environment=env; var s:=Sky.new(); var m:=ShaderMaterial.new(); m.shader=load("res://shaders/%s.gdshader"%ch); m.set_shader_parameter("bruit",Fx.bruit); s.sky_material=m; s.radiance_size=Sky.RADIANCE_SIZE_64; s.process_mode=Sky.PROCESS_MODE_INCREMENTAL; env.sky=s; env.background_mode=Environment.BG_SKY; env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_AGX; env.tonemap_white=6.0; env.glow_enabled=true; env.glow_intensity=.55; env.glow_strength=1.0; env.glow_bloom=.02; env.glow_hdr_threshold=1.15; env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN; env.set_glow_level(1,1.0); env.set_glow_level(3,.7); env.set_glow_level(5,.5); env.adjustment_enabled=true; env.adjustment_contrast=1.06; env.adjustment_saturation=1.05
	add_child(we); return m
func creer_joueur(p:Vector3)->void:
	Jeu.niveau=self; joueur=Joueur.new(); add_child(joueur); joueur.global_position=p; camr=CameraJeu.new(); add_child(camr); camr.suivi=joueur; joueur.camr=camr; camr.poser(); reapparition=p; joueur.mort.connect(_mort_joueur)
func _enter_tree()->void:
	Jeu.niveau=self; Jeu.etres.clear(); Jeu.temps_fige=0; Projectile.tout_effacer()
	if cinema==null: cinema=Cinema.new(); add_child.call_deferred(cinema)
func _exit_tree()->void:
	if Jeu.niveau==self: Jeu.niveau=null
	Jeu.etres.clear(); Projectile.tout_effacer(); Fx.nettoyer(); Son.couper_boucles()
func apparait(type:String,p:Vector3,camp:=1,effet:=true)->Etre:
	var e:=Etre.creer(type,camp); add_child(e); p.y=sol(p)+(4.0 if e.K.get("vol",false) else 0.0); e.global_position=p; e.origine=p; e.meurt.connect(_mort_etre); if is_instance_valid(joueur): var v:=joueur.global_position-p; e.rotation.y=atan2(-v.x,-v.z)
	if effet: e.entree()
	return e
func _process(dt:float)->void:
	if Jeu.temps_fige>0: Jeu.temps_fige=maxf(0,Jeu.temps_fige-dt)
	if not actif: return
	Jeu.d.temps+=dt; var chaud:=false
	for e in Jeu.etres:
		if e.camp==1 and e.vivant and e.alerte and e.global_position.distance_squared_to(joueur.global_position)<3600: chaud=true; break
	en_combat=2.5 if chaud else maxf(0,en_combat-dt); _musique()
func _musique()->void:
	if Jeu.en_cine or not joueur.vivant: return
	var m:=mus_calme
	if boss and is_instance_valid(boss) and boss.vivant and boss.alerte: m=mus_boss
	elif en_combat>0 and mus_combat!="": m=mus_combat
	if m!=Son.piste: Son.musique(m,1.6 if m!=mus_calme else 3.5)
func _mort_etre(e)->void:
	if e.camp==1:
		var g:int=e.K.ess; Jeu.d.tues+=1; Jeu.gagner(g); Fx.orbes(e.centre(),clampi(g/5,2,10)); if Jeu.d.symbiote and joueur.fusion<=0: joueur.fusion_j=minf(100,joueur.fusion_j+2.5+g*.18)
		if randf()<.10: Son.parfois(["c02","c01","c05"].pick_random(),40)
	elif e.camp==0:
		fideles.erase(e); legion.erase(e)
func _mort_joueur()->void:
	if boss!=null and is_instance_valid(boss): # chaque défaite contre un même juge émousse un peu ses coups
		clemence=maxf(.45,(clemence if clem_b==boss.type else 1.0)*.84); clem_b=boss.type
	else: clemence=1.0
	Engine.time_scale=.35; await get_tree().create_timer(1.6,true,false,true).timeout; Engine.time_scale=1.0; if not is_inside_tree(): return
	await Jeu.hud.voile(1.0,.6); if not is_inside_tree(): return
	reprise(); joueur.ressusciter(reapparition); Projectile.tout_effacer(); Jeu.sauver(); Son.dire("c15",true); await Jeu.hud.voile(0.0,.9)
func reprise()->void: # ennemis au calme, boss soignés
	for e in Jeu.etres.duplicate():
		if e.camp==1 and is_instance_valid(e) and e.vivant: e.calmer()
func appeler_fideles(n:int)->void:
	for e in legion.duplicate(): if is_instance_valid(e) and e.vivant: e.subir(9999,Vector3.ZERO,null)
	legion.clear()
	for i in n:
		var a:=i*TAU/n; var p:=joueur.global_position+Vector3(cos(a),0,sin(a))*3.2; var t:String="sentinelle" if Jeu.d.niv>=8 and i%3==0 else ("soldat" if i%3==1 else ["civil_h1","civil_f1","civil_h2","civil_f2"][i%4]); var e:=apparait(t,p,0); e.ephemere=22.0+2*n; e.ombre_=true; e.pv*=1.6; legion.append(e)
func sol_bas(_p:Vector3)->bool: return false
