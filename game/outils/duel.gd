extends SceneTree
## Mesure le duel contre Korvane : godot --headless --fixed-fps 60 -s outils/duel.gd -- [niveau] [graine]
## Joueur moyen : il frappe au contact, n'esquive qu'une attaque annoncée sur trois, ne vole pas, n'utilise aucun pouvoir.
func _init(): f.call_deferred()
func f():
	var a=OS.get_cmdline_user_args(); var niv=int(a[0]) if a.size()>0 else 4; seed(int(a[1]) if a.size()>1 else 1)
	var J=root.get_node("Jeu"); J.neuf(); var H=load("res://scripts/hud.gd").new(); root.add_child(H); J.d.niv=niv; J.d.etape=5; J.d.chapitre=1
	var N=load("res://scripts/prison.gd").new(); root.add_child(N); await N.construire(); N.demarrer(); await create_timer(.5).timeout
	var j=J.joueur; j.global_position=N._p(5)+Vector3(0,.2,12); var t=0.0; var garde=0
	while N.korv==null or not N.korv.actif_ or J.en_cine:
		await physics_frame; garde+=1
		if J.en_cine and H.passer and H.passer_cb.is_valid() and garde%60==0: H.passer_cb.call()
		if garde>3600: print("DUEL jamais commencé"); quit(); return
	var k=N.korv; var morts=0; var pris=0.0; var pv=j.vie; var vu=false; var coups=0; var premier=-1.0
	while k.vivant and t<240 and is_instance_valid(k):
		await physics_frame; t+=1.0/60
		if J.en_cine: continue
		if j.vie<pv: pris+=pv-j.vie; coups+=1
		if not j.vivant:
			if pv>0: morts+=1; if premier<0: premier=t
			pv=0; continue
		pv=j.vie; var v=k.global_position-j.global_position; v.y=0; N.camr.lacet=atan2(-v.x,-v.z); j.entree=Vector2(0,-1) if v.length()>3.6 else Vector2.ZERO
		if k.menace>0 and not vu: vu=true; if randf()<.33: j.esquiver()
		if k.menace<=0: vu=false
		if v.length()<5 and Engine.get_physics_frames()%24==0: j.attaquer()
	print("DUEL niv %d  %s en %.0f s  morts %d (1re à %.0f s)  dégâts reçus %.0f en %d coups (%.1f/s)  vie max %.0f  pv boss %.0f"%[niv,"gagné" if not k.vivant else "pas fini, reste %.0f%%"%(100*k.pv/k.pv_max),t,morts,premier,pris,coups,pris/t,J.vie_max(),k.pv_max]); quit()
