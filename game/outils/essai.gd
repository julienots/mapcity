extends SceneTree
## Banc d'essai scénarisé : gvk --fixed-fps 30 -s outils/essai.gd -- niv:prison set:etape=1 w:2 s:vue1 …
var J; var H; var N; var O=(OS.get_environment("UMNA_VUES") if OS.has_environment("UMNA_VUES") else "/tmp/umna_vues")+"/"
func _init(): f.call_deferred()
func f():
	DirAccess.make_dir_recursive_absolute(O)
	var T0=Time.get_ticks_msec(); J=root.get_node("Jeu"); J.neuf(); var HS=load("res://scripts/hud.gd")
	if HS==null or not HS.can_instantiate(): print("SCRIPT KO"); quit(); return
	H=HS.new(); root.add_child(H); root.size=Vector2i(960,540); H.fond.color.a=0
	for c in OS.get_cmdline_user_args():
		var k=c.get_slice(":",0); var v=c.substr(k.length()+1)
		match k:
			"taille": root.size=Vector2i(int(v.get_slice("x",0)),int(v.get_slice("x",1)))
			"set": var a=v.get_slice("=",0); var b=v.substr(a.length()+1); J.d[a]=JSON.parse_string(b)
			"niv":
				J.d.chapitre={"pensee":1,"prison":2,"monde":3,"tribunal":4}[v]; N=load("res://scripts/%s.gd"%v).new(); root.add_child(N); var t=Time.get_ticks_msec(); await N.construire(); print("construire ",Time.get_ticks_msec()-t," ms"); N.demarrer(); N.termine.connect(func(x): print("TERMINE ",x)); H.montre(true)
			"w": var t=0.0; while t<float(v): await process_frame; t+=1.0/30.0
			"s": await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(O+"e_"+v+".png"); print("vue ",v," à ",(Time.get_ticks_msec()-T0)/1000.0,"s pos ",(J.joueur.global_position if is_instance_valid(J.joueur) else null)," fps ",Engine.get_frames_drawn())
			"skip": if H.passer_cb.is_valid(): H.passer_cb.call()
			"tp": var p=v.split_floats(","); J.joueur.global_position=Vector3(p[0],p[1] if p[1]>-900 else J.niveau.sol(Vector3(p[0],500,p[2])),p[2]); J.niveau.camr.poser()
			"a": H._action(v,true); await process_frame; H._action(v,false)
			"h": H._action(v,true)
			"r": H._action(v,false)
			"joy": var p=v.split_floats(","); J.joueur.entree=Vector2(p[0],p[1])
			"cam": var p=v.split_floats(","); N.camr.lacet=p[0]; N.camr.tangage=p[1]
			"lib": var p=v.split_floats(","); N.camr.libre=false; N.camr.cam.global_position=Vector3(p[0],p[1],p[2]); N.camr.cam.look_at(Vector3(p[3],p[4],p[5]))
			"suivre": N.camr.libre=true
			"bot": await bot(float(v))
			"parler":
				var pc=null; for e in J.etres: if e.camp==2 and e.vivant and (pc==null or e.global_position.distance_to(J.joueur.global_position)<pc.global_position.distance_to(J.joueur.global_position)): pc=e
				if pc: J.joueur.global_position=pc.global_position+Vector3(2.2,.1,0); N.camr.poser(); N.call_deferred("_parler",pc)
				else: print("personne")
			"immortel": J.joueur.invul=9999
			"hud": H.visible=v!="0"
			"appel": # appel:methode ou appel:methode=<json>
				var q=v.split("=")
				if q.size()>1: N.call_deferred(q[0],JSON.parse_string(q[1]))
				else: N.call_deferred(q[0])
			"repere": var r=N.repere; if r!=Vector3.INF: J.joueur.global_position=Vector3(r.x+9,0,r.z); J.joueur.global_position.y=N.sol(r+Vector3(9,3,0)); N.camr.poser()
			"ennemi": # se place à <v> m de l'ennemi le plus proche, face à lui
				var pr=null; for e in J.etres: if is_instance_valid(e) and e.vivant and e.camp==1 and (pr==null or e.global_position.distance_to(J.joueur.global_position)<pr.global_position.distance_to(J.joueur.global_position)): pr=e
				if pr:
					var q=pr.global_position+Vector3(float(v),0,.4); q.y=N.sol(q+Vector3(0,3,0)); J.joueur.global_position=q; var d=pr.global_position-q; N.camr.lacet=atan2(-d.x,-d.z)+.18; N.camr.tangage=-.08; N.camr.poser(); print("ennemi ",pr.get("type")," ",pr.global_position)
				else: print("aucun ennemi")
			"tue": for e in J.etres.duplicate(): if is_instance_valid(e) and e.vivant and e.camp==1: e.subir(999999,Vector3.ZERO,J.joueur)
			"cache": # mesure du coût d'une famille : detail, litiere, gens, maisons, arbres
				match v:
					"detail": for l in N.terre.det.lots: l[0].hide()
					"litiere": for l in N.terre.lit: l.scale=Vector3.ONE*.0001; l.queue_free()
					"gens": for e in J.etres: e.hide()
					"maisons": for l in N.terre.maisons: l.n.hide()
					"arbres": for l in N.terre.proches_a: l.hide()
					"brins": for l in N.terre.pre: l.queue_free()
				if v=="litiere": N.terre.lit=[]
				if v=="brins": N.terre.pre=[]
			"x": var ex=Expression.new(); ex.parse(v,["J","H","N","j"]); print("x ",ex.execute([J,H,N,J.joueur]),ex.get_error_text())
	print("perf ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," prims ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," appels"); quit()

var bt=0.0; var bmorts=0; var bl=""; var bv=-1.0; var der=Vector3.ZERO; var imm=0.0
func bot(du):
	var t=0.0; var dt=1.0/60.0; J.message.connect(func(a,b,_d): print("  [%.0f] msg "%t,a," — ",b.left(50))); N.termine.connect(func(x): bl="FIN"; print("  [%.0f] TERMINE %s"%[t,x]))
	var pv=null
	while t<du and bl!="FIN":
		await physics_frame; t+=dt; bt+=dt; var j=J.joueur; if not is_instance_valid(j) or not is_instance_valid(N): continue
		if N.objectif!=pv: pv=N.objectif; print("  [%.0f] objectif: %s | niv %d ess %d vie %.0f"%[t,pv,J.d.niv,J.d.essence,j.vie])
		if H.choix_actif: 
			if bt>1.0: bt=0; H.choisi.emit(_choix())
			continue
		if J.en_cine: 
			if bt>1.0 and H.passer and H.passer_cb.is_valid(): H.passer_cb.call(); bt=0
			continue
		if not j.vivant: if bv>0: bmorts+=1; bv=-1; print("  [%.0f] MORT à %s boss %.2f"%[t,j.global_position,N.boss.pv/N.boss.pv_max if N.boss and is_instance_valid(N.boss) else -1]) 
		if fmod(t,20.0)<dt and N.boss and is_instance_valid(N.boss): print("  [%.0f] boss %s pv %.2f etat %s cible %s dist %.1f | joueur %s vie %.0f etat %s"%[t,N.boss.global_position,N.boss.pv/N.boss.pv_max,str(N.boss.get('etape_att')),N.boss.cible!=null,N.boss.global_position.distance_to(j.global_position),j.global_position,j.vie,j.etat])
		if not j.vivant: continue
		bv=j.vie; if N.has_method("bot"): N.bot(j,t); continue
		var c=null; var bd=(60.0 if N.boss==null else 160.0)
		for e in J.etres: if e.vivant and e.camp==1 and (e.alerte or e.global_position.distance_to(j.global_position)<25): var d=e.global_position.distance_to(j.global_position); if d<bd: bd=d; c=e
		var fr=Engine.get_physics_frames()
		if not N.interactions().is_empty() and fr%40==0:
			for i in N.interactions(): if i.pos.distance_to(j.global_position)<i.rayon: N.interagir(i); break
		if J.d.symbiote and j.fusion_prete(): j.fusionner()
		if c:
			var v=c.centre()-j.centre(); N.camr.lacet=atan2(-v.x,-v.z); N.camr.tangage=clampf(atan2(v.y,Vector2(v.x,v.z).length()),-.9,.9); var dev=j.global_position+Vector3(v.x,0,v.z).normalized()*3; j.entree=Vector2(0,-1) if bd>3.5 and (j.etat==2 or N.sol(dev)>-50) else Vector2.ZERO
			if v.y>4 and j.etat!=2: if fr%30==0: j.sauter(true)
			if fr%30==15: j.saut_tenu=false
			if c.menace>0 and c.menace<.3 and c.cible==j and randf()<.35: j.entree=Vector2(1,0); j.esquiver()
			elif bd<12: j.attaquer()
			if fr%50==0: var k=J.d.emplacements[(fr/50)%4]; if k!="" and k!="regard": j.pouvoir(k,true)
			if J.rang("regard")>0: j.regard_tenu=bd>9 or v.y>5
		else:
			j.regard_tenu=false; var r=N.repere
			if r==Vector3.INF: j.entree=Vector2.ZERO; continue
			var v=r-j.global_position; var vh=Vector3(v.x,0,v.z); N.camr.lacet=atan2(-v.x,-v.z); N.camr.tangage=clampf(atan2(v.y+(12 if vh.length()>40 and j.etat==2 else 0),vh.length()),-1,1); j.entree=Vector2(0,-1) if vh.length()>2 else Vector2.ZERO
			var dv=j.global_position+vh.normalized()*2.6
			if j.etat==0 and (N.sol(dv)<j.global_position.y-3 or (j.peut_voler and vh.length()>50)):
				var meil=null; var md=INF # vise la prochaine pierre
				if "sols" in N:
					for s in N.sols: var q=s[0]-j.global_position; q.y=0; if q.length()>3.0 and q.length()<15.0 and q.normalized().dot(vh.normalized())>.1 and s[0].distance_to(r)<j.global_position.distance_to(r)-1 and s[0].distance_to(r)<md+0 : 
						if md==INF or q.length()<md: md=q.length(); meil=s[0]
				if meil!=null: var q=meil-j.global_position; N.camr.lacet=atan2(-q.x,-q.z); saut_c=meil
				if fr%12==0: j.sauter(true)
			elif j.etat==1:
				if saut_c!=null: var q=saut_c-j.global_position; N.camr.lacet=atan2(-q.x,-q.z); q.y=0; j.entree=Vector2(0,-1) if q.length()>1.0 else Vector2.ZERO
				if j.peut_voler and fr%20==0: j.sauter(true)
			else: saut_c=null; j.saut_tenu=false
			if j.etat==2: j.descente=vh.length()<14 and v.y<-3
			if "sceaux" in N and vh.length()<9:
				for k in N.sceaux: if not N.sceaux[k].mort and N.sceaux[k].p.distance_to(j.global_position)<9: j.attaquer(); j.regard_tenu=J.rang("regard")>0
			if fr%45==0: # coincé : contourner
				if vh.length()>3 and j.global_position.distance_to(der2)<.6: cote=1.2; cs=-cs if randf()<.4 else cs
				der2=j.global_position
			if cote>0: cote-=dt; j.entree=Vector2(cs,-.25)
			if fr%300==0:
				if j.global_position.distance_to(der)<2: imm+=5; print("  [%.0f] immobile à %s but %s sol %.1f etat %d"%[t,j.global_position,r,N.sol(j.global_position),j.etat])
				der=j.global_position
	print("BOT fini t=%.0f morts=%d niv=%d ess=%d tues=%d objectif=%s"%[t,bmorts,J.d.niv,J.d.essence,J.d.tues,N.objectif if is_instance_valid(N) else ""])
var saut_c=null; var der2=Vector3.ZERO; var cote=0.0; var cs=1.0

func _choix():
	if H.choix.size()==4:
		for e in J.etres: if is_instance_valid(e) and e.etat==7: return {"peur":0,"fier":1,"croyant":2}[e.get_meta("temp","peur")]
	return 0
