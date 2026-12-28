extends "res://scripts/niveau.gd"
func construire()->void:
	we=WorldEnvironment.new(); env=Environment.new(); we.environment=env; env.background_mode=1; env.background_color=Color(.42,.44,.48); env.ambient_light_source=2; env.ambient_light_color=Color(.8,.85,.95); env.ambient_light_energy=1.6; env.tonemap_mode=3; add_child(we)
	soleil=DirectionalLight3D.new(); soleil.rotation_degrees=Vector3(-40,60,0); soleil.light_energy=3.0; add_child(soleil); var m:=MeshInstance3D.new(); var p:=PlaneMesh.new(); p.size=Vector2(400,400); m.mesh=p; add_child(m); m.position.y=-.01
	Jeu.d.symbiote=true; creer_joueur(Vector3.ZERO); actif=true; joueur.actif=true; Jeu.en_cine=false
func _musique()->void: pass
