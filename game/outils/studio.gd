extends SceneTree
# portrait du héros dans le moteur : -- <sortie.png> [mode]  (mode : ao, nm, uv)
func _init(): f.call_deferred()
func f():
	var a:=OS.get_cmdline_user_args(); root.size=Vector2i(1500,900); var J=root.get_node("Jeu"); J.neuf(); J.d.coeur=true
	var n=load("res://scripts/niveau.gd").new(); root.add_child(n); n.ciel("ciel_terre"); n.env.ambient_light_source=2; n.env.ambient_light_color=Color(.42,.54,.74); n.env.ambient_light_energy=.8
	var s:=DirectionalLight3D.new(); s.light_energy=2.3; s.rotation_degrees=Vector3(-35,150,0); s.shadow_enabled=true; root.add_child(s); var P=load("res://scripts/perso.gd"); var ch=[]
	for i in 3:
		var p=P.creer("umna",1.22); root.add_child(p); p.position=Vector3(i*2.0-2.0,0,0); p.rotation.y=[PI,PI*.72,.35][i]; p.jouer("Mo_Repos",0); p.p_umna("coeur",1.0); p.p_umna("energie",1.35); p.p_umna("symbiote",float(a[0]) if a.size() else 0.0)
	var c:=Camera3D.new(); root.add_child(c); c.fov=26; c.current=true; Jeu_cam(J,c)
	for v in [["corps",Vector3(0,1.35,6.6),Vector3(0,1.15,0)],["face",Vector3(-1.9,2.15,1.9),Vector3(-1.95,1.95,0)]]:
		c.global_position=v[1]; c.look_at(v[2]); for k in 40: await process_frame
		root.get_texture().get_image().save_png("/tmp/umna_vues/st_%s.png"%v[0])
	quit()
func Jeu_cam(J,c): J.cam=c
