extends SceneTree
# planche de contact du mobilier : -- nom nom ... (12 au plus) ; sortie /tmp/umna_vues/mobilier.png
func _init(): f.call_deferred()
func f():
	var a:=OS.get_cmdline_user_args(); root.size=Vector2i(1600,1000); var D=load("res://scripts/decor.gd"); var w:=WorldEnvironment.new(); var e:=Environment.new(); e.background_mode=Environment.BG_COLOR; e.background_color=Color(.10,.11,.13); e.ambient_light_source=2; e.ambient_light_color=Color(.6,.65,.75); e.ambient_light_energy=1.2; e.tonemap_mode=3; w.environment=e; root.add_child(w)
	var s:=DirectionalLight3D.new(); s.rotation_degrees=Vector3(-40,-40,0); s.light_energy=3.2; s.shadow_enabled=true; root.add_child(s); var c:=Camera3D.new(); root.add_child(c); c.projection=1; c.size=5.0; c.position=Vector3(0,3.0,10); c.rotation_degrees=Vector3(-16,0,0); c.current=true; var i:=0
	for n in a: var m:=MeshInstance3D.new(); m.mesh=D.maillage(n); root.add_child(m); var b:AABB=m.mesh.get_aabb(); var k:float=1.35/maxf(b.size.length()*.72,.01); m.scale=Vector3.ONE*k; m.position=Vector3((i%5-2)*1.58,1.62-(i/5)*1.62-(b.position.y+b.size.y*.5)*k,0); m.rotation.y=.5; i+=1
	for k in 8: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("/tmp/umna_vues/mobilier.png"); quit()
