extends SceneTree
## Rend les personnages dans le moteur pour contrôle visuel : godot -s outils/galerie.gd -- nom anim t sortie
func _init(): lancer.call_deferred()
func lancer():
	var a=OS.get_cmdline_user_args(); var n=0; var W=Node3D.new(); root.add_child(W); root.size=Vector2i(1280,720)
	var we=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_COLOR; e.background_color=Color(.03,.03,.04); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(.4,.4,.5); e.ambient_light_energy=.5; e.glow_enabled=true; e.glow_intensity=.7; e.tonemap_mode=Environment.TONE_MAPPER_AGX; we.environment=e; W.add_child(we)
	var sky=Sky.new(); var ps=ProceduralSkyMaterial.new(); sky.sky_material=ps; e.sky=sky; e.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	for l in [[Vector3(-40,30,0),1.6,Color(1,.95,.88)],[Vector3(-20,200,0),1.4,Color(1,.35,.25)]]:
		var d=DirectionalLight3D.new(); d.rotation_degrees=l[0]; d.light_energy=l[1]; d.light_color=l[2]; d.shadow_enabled=n==0; W.add_child(d); n+=1
	var x=0; var N=a.size()/2
	for i in range(0,N):
		var p=load("res://scripts/perso.gd").creer(a[i*2]); W.add_child(p); p.position.x=(i-(N-1)/2.0)*1.5; p.rotation.y=PI+.25; p.jouer(a[i*2+1]); p.ap.advance(.6 if a[i*2+1]!="Cri" else 1.1)
	var c=Camera3D.new(); W.add_child(c); c.position=Vector3(0,1.35,1.4+N*.75); c.look_at(Vector3(0,1.0,0)); c.fov=50
	for i in 6: await process_frame
	root.get_texture().get_image().save_png("/tmp/umna_vues/gal.png"); quit()
