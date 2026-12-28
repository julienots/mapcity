extends SceneTree
# bande de poses de l'Umna : repos, marche, course, sprint, arrêt, vues de côté et de trois quarts. -- [cote|face] ; sortie /tmp/umna_vues/bande.png
func _init(): f.call_deferred()
var J; var N; var cam:Camera3D
func f():
	var vue:String="cote"; var a:=OS.get_cmdline_user_args(); if a.size(): vue=a[0]
	root.size=Vector2i(260,440); J=root.get_node("Jeu"); J.neuf();
	N=load("res://outils/_piste.gd").new(); root.add_child(N); J.niveau=N; await N.construire(); await create_timer(.5).timeout
	cam=Camera3D.new(); root.add_child(cam); cam.fov=34; var P=[["stat",0.0,8,.4],["vol",.6,8,.2],["coup",0.0,8,.12],["boost",1.0,8,.12]] if a.size()>1 else [["repos",0.0,8,.55],["marche",.30,8,.13],["course",.62,8,.09],["sprint",1.0,8,.08]]; var o:=Image.create(260*8,440*4,false,Image.FORMAT_RGB8)
	for l in P.size():
		var j=J.joueur
		if P[l][0]=="stat": j.peut_voler=true; j.sauter(true); await create_timer(1.0).timeout; j.sauter(false)
		if P[l][0]=="coup": j.descente=true; await create_timer(2.5).timeout; j.descente=false
		if P[l][0]=="arret": j.entree=Vector2(0,-1); await create_timer(1.5).timeout; j.entree=Vector2.ZERO
		else: j.entree=Vector2(0,-P[l][1]); await create_timer(1.6).timeout
		if P[l][0]=="coup": j.attaquer()
		if P[l][0]=="boost": j.entree=Vector2.ZERO; j.sauter(true); await create_timer(1.0).timeout; j.sauter(false); j.entree=Vector2(0,-1); await create_timer(2.2).timeout
		for k in P[l][2]:
			var t:=0.0
			while t<P[l][3]: await process_frame; t+=1.0/60.0; _c(vue)
			await RenderingServer.frame_post_draw; var im:=root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); o.blit_rect(im,Rect2i(0,0,260,440),Vector2i(k*260,l*440))
	o.save_png("/tmp/umna_vues/bande_%s%s.png"%[vue,"_v" if a.size()>1 else ""]); quit()
func _c(v:String): var p:Vector3=J.joueur.global_position+Vector3(0,1.25,0); cam.global_position=p+(Vector3(5.6,.2,0) if v=="cote" else Vector3(3.0,.5,-4.8)); cam.look_at(p); cam.current=true
