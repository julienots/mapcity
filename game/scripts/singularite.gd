class_name Singularite extends Node3D
## Trou noir de poche : aspire, broie, puis s'effondre.
var rayon:=6.0; var deg:=30.0; var duree:=3.0; var t:=0.0; var tick:=0.0; var q:MeshInstance3D; var tire_joueur:=false; var lum:OmniLight3D
static func ouvrir(pos:Vector3,r:float,d:float,du:float,contre_joueur:=false)->Singularite: var s:=Singularite.new(); s.rayon=r; s.deg=d; s.duree=du; s.tire_joueur=contre_joueur; Jeu.niveau.add_child(s); s.global_position=pos; return s
func _ready()->void:
	q=MeshInstance3D.new(); var m:=QuadMesh.new(); m.size=Vector2(2,2); m.material=Fx._sm("trou"); q.mesh=m; q.cast_shadow=0; add_child(q); q.scale=Vector3.ONE*.01; q.custom_aabb=AABB(Vector3.ONE*-2,Vector3.ONE*4)
	if tire_joueur: (m.material as ShaderMaterial).set_shader_parameter("couleur",Color(1,.6,.2))
	lum=OmniLight3D.new(); lum.light_color=Fx.ROUGE if not tire_joueur else Fx.OR; lum.omni_range=rayon*2; lum.light_energy=0; add_child(lum); Son.ici("singularite",global_position,4,1.0,.03)
func _physics_process(dt:float)->void:
	t+=dt; var e:=smoothstep(0,.4,t)*(1.0-smoothstep(duree,duree+.22,t)); q.scale=Vector3.ONE*maxf(.01,rayon*.62*e*(1+.03*sin(t*22))); q.set_instance_shader_parameter("vie",clampf(e*1.2,0,1)); lum.light_energy=e*5
	tick-=dt; var frappe:=tick<=0; if frappe: tick=.32
	if t<duree:
		for o in Jeu.proches(global_position,rayon*2.1,(0 if not tire_joueur else 1)):
			if o.camp==2 or tire_joueur: continue
			var v:Vector3=global_position-o.centre(); var dd:=v.length(); o.aspirer(global_position,(1.0-dd/(rayon*2.3))*(26.0/o.masse),dt)
			if frappe and dd<rayon: o.subir(deg*.16,Vector3.ZERO,null,true)
		if tire_joueur and Jeu.joueur.vivant:
			var j=Jeu.joueur; var v:Vector3=global_position-j.centre(); var dd:=v.length()
			if dd<rayon*2.2: j.velocity+=v.normalized()*(1-dd/(rayon*2.3))*62*dt
			if frappe and dd<rayon*.5: j.subir(deg*.2,Vector3.ZERO,null,true)
		if frappe: Fx.etincelles(global_position+Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))*rayon*.6,Fx.ROUGE,.6); Fx.secousse(.06,.1)
	elif t-dt<duree:
		var p:=global_position; Fx.explosion(p,rayon*.9,Fx.ROUGE if not tire_joueur else Fx.OR); Jeu.vibrer(60)
		if not tire_joueur:
			for o in Jeu.proches(p,rayon*1.5,0): if o.camp!=2: o.subir(deg,(o.centre()-p).normalized()*13+Vector3(0,7,0),Jeu.joueur)
			if Jeu.niveau.frapper(p,rayon,deg*2): Jeu.vibrer(80)
		elif Jeu.joueur.centre().distance_to(p)<rayon*1.2: Jeu.joueur.subir(deg,(Jeu.joueur.centre()-p).normalized()*14,null)
	if t>duree+.25: queue_free()
