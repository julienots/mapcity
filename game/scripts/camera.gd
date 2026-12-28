class_name CameraJeu extends Node3D
## Caméra d'épaule : suit, évite le relief et les murs, encaisse les secousses.
var _geste:=0.0; var _main:=0.0; var cam:=Camera3D.new(); var suivi:Node3D; var lacet:=0.0; var tangage:=-.18; var dist:=3.5; var dist_v:=3.5; var hauteur:=1.78; var fov_v:=60.0; var recul:=0.0; var pres:=.62; var verrou:Node3D; var libre:=true; var _p:=Vector3.ZERO; var _ray:=PhysicsRayQueryParameters3D.new()
func _ready()->void: add_child(cam); cam.fov=60; cam.near=.10; cam.far=2600; cam.current=true; Jeu.cam=cam; _ray.collision_mask=1; process_priority=10
func tourner(v:Vector2)->void:
	var s:float=.0062*float(Jeu.reglages.sensibilite)*(1.0+minf(v.length()/60.0,.6)); lacet-=v.x*s; tangage=clampf(tangage-v.y*s*(-1.0 if Jeu.reglages.inverser else 1.0),-1.25,.95)
	_main=.2; _geste+=absf(v.x); if _geste>40: verrou=null; _geste=0
func avant()->Vector3: return Vector3(-sin(lacet)*cos(tangage),sin(tangage),-cos(lacet)*cos(tangage))
func avant_plat()->Vector3: return Vector3(-sin(lacet),0,-cos(lacet))
func droite()->Vector3: return Vector3(cos(lacet),0,-sin(lacet))
func poser()->void: if suivi: _p=suivi.global_position+Vector3(0,hauteur,0)
func _process(dt:float)->void:
	if not libre or suivi==null or not is_instance_valid(suivi): return
	var r:=dt/maxf(Engine.time_scale,.05)
	if verrou and (not is_instance_valid(verrou) or not verrou.vivant or verrou.global_position.distance_to(suivi.global_position)>70): verrou=null
	_main-=r; var doigt:bool=_main>0 or (Jeu.hud!=null and Jeu.hud.vue_id!=-1) # le doigt commande : tant qu'il est posé, la visée verrouillée ne tire plus la vue
	if not doigt: _geste=maxf(0,_geste-r*50)
	if verrou==null and "entree" in suivi and not doigt: # le joystick tourne aussi la vue
		var e:Vector2=suivi.entree; lacet-=signf(e.x)*pow(minf(1,absf(e.x)),1.5)*(1.0-.55*maxf(0,e.y))*1.7*lerpf(1.0,float(Jeu.reglages.sensibilite),.5)*r
	if verrou and not doigt:
		var v:Vector3=verrou.centre()-suivi.global_position-Vector3(0,1.2,0); lacet=lerp_angle(lacet,atan2(-v.x,-v.z),minf(1,r*5)); tangage=lerpf(tangage,clampf(atan2(v.y,Vector2(v.x,v.z).length())*.6-.14,-.8,.7),minf(1,r*4))
	var vit:float=suivi.velocity.length() if "velocity" in suivi else 0.0
	var c:=suivi.global_position+Vector3(0,hauteur,0); _p=_p.lerp(c,minf(1,r*(20+vit*1.1))); if _p.distance_to(c)>12: _p=c
	recul=lerpf(recul,1.0 if verrou or _combat() else 0.0,minf(1,r*1.8)); dist_v=lerpf(dist_v,dist+recul*.9+clampf(vit*.022,0,1.1),minf(1,r*3.2)); fov_v=lerpf(fov_v,60+clampf((vit-5)*.62,0,17),minf(1,r*3.5)); cam.fov=fov_v
	var b:=Basis.from_euler(Vector3(tangage,lacet,0)); var but:=_p+b*Vector3(pres,.06,dist_v)
	_ray.from=_p; _ray.to=but; var h:=get_world_3d().direct_space_state.intersect_ray(_ray)
	if h: but=_p.lerp(h.position,.90)
	if Jeu.niveau and Jeu.niveau.has_method("sol"): but.y=maxf(but.y,Jeu.niveau.sol(but)+.45)
	cam.global_transform=Transform3D(b,but+b*Fx.decalage()*.35); cam.rotation.z=Fx.decalage().x*.02
var _tc:=0.0; var _cb:=false
func _combat()->bool: # recule un peu quand on est entouré
	_tc-=get_process_delta_time(); if _tc>0: return _cb
	_tc=.25; _cb=false
	if suivi is Joueur:
		for e in Jeu.proches(suivi.global_position,9.0,0): if e.camp!=2 or e.hostile_ok(): _cb=true
	return _cb
