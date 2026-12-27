extends SceneTree
# portraits de la troupe dans le moteur : -- nom nom ... ; sorties tr_<nom>.png (corps à gauche, visage à droite)
func _init(): f.call_deferred()
func f():
	var a:=OS.get_cmdline_user_args(); root.size=Vector2i(800,800); var J=root.get_node("Jeu"); J.neuf(); root.msaa_3d=2
	var n=load("res://scripts/niveau.gd").new(); root.add_child(n); n.ciel("ciel_terre"); n.env.ambient_light_source=2; n.env.ambient_light_color=Color(.42,.48,.60); n.env.ambient_light_energy=1.1
	var s:=DirectionalLight3D.new(); s.light_energy=2.0; s.light_color=Color(1,.90,.80); s.rotation_degrees=Vector3(-30,-35,0); s.shadow_enabled=true; root.add_child(s); var P=load("res://scripts/perso.gd"); var c:=Camera3D.new(); root.add_child(c); c.current=true; J.cam=c
	for nom in a:
		var p=P.creer(nom,1.0); root.add_child(p); p.jouer(OS.get_environment("POSE") if OS.has_environment("POSE") else "Idle",0); p.ap.advance(1.3); for k in 6: await process_frame
		var t:Vector3=p.os_pos("Head"); var im:=Image.create(1600,800,false,Image.FORMAT_RGB8); var i:=0
		p.rotation.y=PI
		for v in [[Vector3(.6,t.y*.62,t.y*2.35),Vector3(0,t.y*.56,0),30.0],[Vector3(t.x+.22,t.y+.10,.92),Vector3(t.x,t.y+.06,0),30.0]]:
			c.fov=v[2]; c.global_position=v[0]; c.look_at(v[1]); for k in 6: await process_frame
			await RenderingServer.frame_post_draw; var g:=root.get_texture().get_image(); g.convert(Image.FORMAT_RGB8); im.blit_rect(g,Rect2i(0,0,800,800),Vector2i(i*800,0)); i+=1
		im.save_png("/tmp/umna_vues/tr_%s.png"%nom); p.queue_free(); await process_frame
	quit()
