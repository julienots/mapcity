extends SceneTree
func _init(): lancer.call_deferred()
func lancer():
	var W=Node3D.new(); root.add_child(W); root.size=Vector2i(1600,1000)
	var we=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_COLOR; e.background_color=Color(.10,.10,.12); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(.5,.5,.6); e.ambient_light_energy=.6; e.glow_enabled=true; e.tonemap_mode=Environment.TONE_MAPPER_AGX; we.environment=e; W.add_child(we)
	var d=DirectionalLight3D.new(); d.rotation_degrees=Vector3(-40,30,0); d.light_energy=1.8; W.add_child(d)
	var fs=[]; for f in DirAccess.get_files_at("res://assets/decor"): if f.ends_with(".glb"): fs.append(f)
	var a=OS.get_cmdline_user_args(); if a.size()>0: fs=Array(a).map(func(x): return x+".glb")
	var n=0; var C=8
	for f in fs:
		var s=load("res://assets/decor/"+f).instantiate(); var bb=AABB(); var pr=true; var tris=0
		for m in s.find_children("*","MeshInstance3D",true,false):
			var b=m.transform*m.get_aabb(); bb=b if pr else bb.merge(b); pr=false
			for i in m.mesh.get_surface_count(): tris+=m.mesh.surface_get_array_index_len(i)/3
		print(f," ",bb.position.snapped(Vector3.ONE*.01)," ",bb.size.snapped(Vector3.ONE*.01)," tris ",tris)
		var h=Node3D.new(); W.add_child(h); h.add_child(s); var k=1.7/max(bb.size.x,max(bb.size.y,bb.size.z)); h.scale=Vector3.ONE*k; h.position=Vector3((n%C-(C-1)/2.0)*2.1,-(n/C)*2.1+3.6,0)-bb.get_center()*k; n+=1
	var c=Camera3D.new(); W.add_child(c); c.projection=1; c.size=11.5; c.position=Vector3(0,2.6,20); c.look_at(Vector3(0,0,0))
	for i in 5: await process_frame
	root.get_texture().get_image().save_png("/opt/src/work/dec.png"); quit()
