extends SceneTree
## Partie réelle pilotée au doigt : main.tscn, touchers simulés, captures.
var O=(OS.get_environment("UMNA_VUES") if OS.has_environment("UMNA_VUES") else "/tmp/umna_vues")+"/"
var J
func _init(): f.call_deferred()
func f():
	DirAccess.make_dir_recursive_absolute(O)
	var T0=Time.get_ticks_msec(); J=root.get_node("Jeu"); root.size=Vector2i(1280,720); var M=null
	for c in OS.get_cmdline_user_args():
		var k=c.get_slice(":",0); var v=c.substr(k.length()+1)
		match k:
			"taille": root.size=Vector2i(int(v.get_slice("x",0)),int(v.get_slice("x",1)))
			"set": var a=v.get_slice("=",0); J.d[a]=JSON.parse_string(v.substr(a.length()+1))
			"go": M=load("res://main.tscn").instantiate(); root.add_child(M)
			"w": var t=0.0; while t<float(v): await process_frame; t+=1.0/30.0
			"pret": while not (M.intro.visible and M.intro.pret): await process_frame
			"jeu": while M.occupe or M.intro.visible or not is_instance_valid(M.niv): await process_frame
			"t": await _tap(v)
			"zone": # touche une zone du menu par son nom
				for q in 3: await process_frame
				var ok=false
				for z in M.menus.zones: if z[0]==v: ok=true; var p=z[1].get_center(); await _tap("%d,%d"%[p.x,p.y]); break
				if not ok: print("ZONE ABSENTE ",v," dans ",M.menus.ecran," ",M.menus.zones.map(func(q): return q[0]))
			"bt": var p=M.hud.boutons[v].p; await _tap("%d,%d"%[p.x,p.y])
			"g": var p=v.split_floats(","); _drag(Vector2(p[0],p[1]),Vector2(p[2],p[3]))
			"skip": if M.hud.passer_cb.is_valid(): M.hud.passer_cb.call()
			"retour": M.notification(1006+1) if false else M._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			"s": await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(O+"e_"+v+".png"); print("vue ",v," à ",(Time.get_ticks_msec()-T0)/1000.0," ecran=",M.menus.ecran," niv=",M.niv.name if is_instance_valid(M.niv) else "-"," pause=",paused)
			"x": var ex=Expression.new(); ex.parse(v,["J","M"]); print("x ",ex.execute([J,M]),ex.get_error_text())
	print("FIN erreurs ci-dessus s'il y en a"); quit()
func _tap(v):
	var p=v.split_floats(","); var e=InputEventScreenTouch.new(); e.index=0; e.position=Vector2(p[0],p[1])*Vector2(root.size)/root.get_visible_rect().size; e.pressed=true; root.push_input(e); await process_frame; await process_frame; var g=e.duplicate(); g.pressed=false; root.push_input(g); await process_frame
func _drag(a,b): pass
