class_name Meteore extends Node3D
## Pierre appelée du ciel.
var but:Vector3; var rayon:=8.0; var deg:=100.0; var t:=0.0; var du:=1.25; var dep:Vector3; var roc:Node3D; var feu:MeshInstance3D; var camp:=0; var fait:=false
static func appeler(p:Vector3,r:float,d:float,c:=0)->Meteore: var m:=Meteore.new(); m.but=p; m.rayon=r; m.deg=d; m.camp=c; Jeu.niveau.add_child(m); return m
func _ready()->void:
	var a:=randf()*TAU; dep=but+Vector3(cos(a)*45,120,sin(a)*45); global_position=dep; roc=(load("res://assets/decor/moon_rock_03.glb") as PackedScene).instantiate(); add_child(roc); roc.scale=Vector3.ONE*rayon*.42
	var mm:=StandardMaterial3D.new(); mm.albedo_color=Color(.05,.04,.045); mm.emission_enabled=true; mm.emission=Color(1,.13,.03); mm.emission_energy_multiplier=2.2; mm.emission_texture=load("res://assets/tex/bruit.png"); mm.emission_operator=BaseMaterial3D.EMISSION_OP_MULTIPLY; mm.uv1_scale=Vector3(3,3,3); mm.roughness=.9
	for x in roc.find_children("*","MeshInstance3D",true,false): x.material_override=mm
	feu=MeshInstance3D.new(); var c:=CylinderMesh.new(); c.top_radius=.15; c.bottom_radius=1; c.height=1; c.radial_segments=16; c.rings=8; c.cap_bottom=false; c.cap_top=false; c.material=Fx._sm("rayon"); feu.mesh=c; feu.cast_shadow=0; add_child(feu); feu.scale=Vector3(rayon*.30,rayon*4.2,rayon*.30)
	var d:=(but-dep).normalized(); feu.basis=Basis(Quaternion(Vector3.UP,-d)).scaled_local(feu.scale); feu.position=-d*rayon*1.9
	Fx.cercle(but,rayon,du,Fx.ROUGE if camp==0 else Fx.OR); Son.ici("meteore",but,5,1,.03)
func _physics_process(dt:float)->void:
	if camp!=0 and Jeu.temps_fige>0: return
	t+=dt; var k:=clampf(t/du,0,1); global_position=dep.lerp(but,k*k); roc.rotation=Vector3(t*3,t*2,0)
	if k>=1 and not fait:
		fait=true; visible=false; Fx.explosion(but,rayon,Fx.ROUGE if camp==0 else Fx.OR); Fx.fumee(but+Vector3(0,2,0),rayon*.35,Color(.16,.13,.13)); Fx.debris(but,1.8,2.4); Fx.onde(but,rayon*2.6,Fx.BLANC,.9); Fx.lumiere(but+Vector3(0,4,0),Fx.ROUGE,18,rayon*6,.9); Fx.secousse(1.1,.55); Jeu.vibrer(120)
		if camp==0:
			for e in Jeu.proches(but,rayon*1.3+3,0): if e.camp!=2 or e.hostile_ok(): var v:Vector3=e.centre()-but; e.subir(deg*(1.0-.4*clampf(v.length()/rayon,0,1)),v.normalized()*18+Vector3(0,9,0),Jeu.joueur)
			Jeu.niveau.frapper(but,rayon*1.15,deg*4)
		elif Jeu.joueur.global_position.distance_to(but)<rayon: Jeu.joueur.subir(deg,(Jeu.joueur.global_position-but).normalized()*12+Vector3(0,6,0),null)
		if Jeu.niveau.has_method("brulure"): Jeu.niveau.brulure(but,rayon)
	if t>du+1: queue_free()
