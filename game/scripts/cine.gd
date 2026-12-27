class_name Cine extends Node
## Mise en scène dans le moteur : plans de caméra, voix, passer.
var n:Niveau; var saute:=false; var cam:Camera3D; var bouge:=.012; var suivi:Node3D
static func lancer(niv:Niveau,passable:=true)->Cine:
	var c:=Cine.new(); c.n=niv; niv.add_child(c); Jeu.en_cine=true; Engine.time_scale=1.0; Jeu.hud.relacher(); Jeu.hud.passer=passable; Jeu.hud.passer_cb=func(): c.saute=true; Son.silence()
	c.cam=niv.camr.cam if niv.camr else Jeu.cam; if niv.camr: niv.camr.libre=false; niv.joueur.velocity=Vector3.ZERO; niv.joueur.entree=Vector2.ZERO
	Projectile.tout_effacer(); return c
func fin(reprend:=true)->void:
	Jeu.en_cine=false; Jeu.hud.passer=false; Jeu.hud.passer_cb=Callable(); if n.camr and reprend: n.camr.libre=true; n.camr.poser()
	if saute: Son.silence()
	queue_free()
## a,b : positions ; ra,rb : points regardés
func plan(a:Vector3,ra:Vector3,b:Vector3,rb:Vector3,du:float,fa:=45.0,fb:=-1.0,doux:=true)->void:
	if fb<0: fb=fa
	if saute: _bout(b,rb,fb); return
	var t:=0.0; var ph:=randf()*9
	while t<du and not saute and is_inside_tree():
		var k:=t/du; if doux: k=k*k*(3-2*k)
		var p:=a.lerp(b,k); var r:=ra.lerp(rb,k); var s:=Vector3(sin(t*1.3+ph),sin(t*1.7+ph*2),sin(t*1.1))*bouge*p.distance_to(r)*.25; cam.fov=lerpf(fa,fb,k); cam.global_position=p+s+Fx.decalage()*.2
		var d:=(r-p); cam.basis=Basis.looking_at(d if d.length()>.01 else Vector3.FORWARD,Vector3.UP if absf(d.normalized().y)<.985 else Vector3.BACK); await get_tree().process_frame; t+=get_process_delta_time()
	if saute and is_inside_tree(): _bout(b,rb,fb)
func _bout(b:Vector3,rb:Vector3,fb:float)->void: # passé : on garde le dernier cadrage
	var d:=rb-b; cam.fov=fb; cam.global_position=b; cam.basis=Basis.looking_at(d if d.length()>.01 else Vector3.FORWARD,Vector3.UP if absf(d.normalized().y)<.985 else Vector3.BACK)
func attendre(du:float)->void:
	var t:=0.0
	while t<du and not saute and is_inside_tree(): await get_tree().process_frame; t+=get_process_delta_time()
func dire(id:String)->float: return 0.0 if saute else Son.dire(id,true)
func voix(id:String,extra:=.3)->void: var d:=dire(id); await attendre(d+extra)
func noir(a:float,du:float)->void:
	if saute: Jeu.hud.fond.color.a=a
	else: await Jeu.hud.voile(a,du)
