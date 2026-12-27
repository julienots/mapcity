extends Node
## Chef d'orchestre : intro, chargement, titre, film, chapitres, pause.
const LIEUX:={1:"pensee",2:"prison",3:"monde",4:"tribunal"}; const FILM:="res://assets/film/prologue.ogv"
var hud; var menus:Menus; var intro:Intro; var ci:CanvasLayer; var niv:Node; var vit:Node3D; var occupe:=false; var film:VideoStreamPlayer; var film_t:=0.0; var film_b:=0.0; var film_d:=0.0; var film_q:=-1.0; var film_p:Label; var garde:Array=[]; var ech:=1.0; var moy:=1.0/60; var ech_t:=0.0; signal film_fini
func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS; get_tree().auto_accept_quit=true; get_tree().quit_on_go_back=false; DisplayServer.screen_set_keep_on(true)
	hud=load("res://scripts/hud.gd").new(); add_child(hud); hud.montre(false); menus=Menus.new(); add_child(menus); ci=CanvasLayer.new(); ci.layer=15; add_child(ci); intro=Intro.new(); ci.add_child(intro); hud.pause_demandee.connect(pause); hud.carte_demandee.connect(func(): pause("carte")); menus.choix.connect(_choix); process_priority=-10
	intro.studio(); await intro.finie; intro.charge(true); await _charger(["res://assets/chars/umna.glb","res://assets/chars/umna_n.png","res://assets/chars/umna_m.png","res://assets/anims/anims.res","res://assets/decor/ile_moyenne.glb","res://assets/decor/pilier.glb","res://assets/tex/bruit.png","res://assets/sons/mus_titre.ogg","res://assets/ui/panneau.png","res://assets/monde/carte.png"]+_ui()); _vitrine(); await get_tree().create_timer(.4).timeout; intro.prog=1.0; intro.pret=true; await intro.finie; _titre()
func _ui()->Array:
	var r:=[]; for k in ["attaque","coeur","couronne","regard","reglages","souvenir","pouvoirs","carte","vol"]: r.append("res://assets/ui/ic_%s.png"%k)
	return r
func _charger(l:Array)->void: # une ressource à la fois : plusieurs chargements parallèles peuvent figer le moteur (tous les fils occupés pendant la compilation d'un matériau)
	var f:=l.filter(func(c): return ResourceLoader.exists(c)); var tot:=maxi(1,f.size()); var n:=0; var t:=Time.get_ticks_msec()
	for c in f:
		if ResourceLoader.has_cached(c): garde.append(load(c))
		elif ResourceLoader.load_threaded_request(c)==OK:
			while true:
				var p:=[]; var s:=ResourceLoader.load_threaded_get_status(c,p); if s!=ResourceLoader.THREAD_LOAD_IN_PROGRESS: break
				intro.prog=(n+(p[0] if p.size()>0 else 0.0))/tot*.86; await get_tree().process_frame
			var r=ResourceLoader.load_threaded_get(c); if r: garde.append(r)
		n+=1; intro.prog=float(n)/tot*.86
		if Time.get_ticks_msec()-t>40: await get_tree().process_frame; t=Time.get_ticks_msec()
	intro.prog=maxf(intro.prog,.86)
func _vitrine()->void: if not is_instance_valid(vit): vit=Vitrine.new(); add_child(vit)
func _titre()->void:
	_vitrine(); hud.montre(false); menus.fermer(); menus.ecran="titre"; intro.visible=false; hud.fond.color=Color(0,0,0,1); hud.voile(0,1.4); Son.musique("titre",2.0); occupe=false
func _nettoie()->void:
	get_tree().paused=false; Engine.time_scale=1.0; Jeu.en_cine=false; Jeu.temps_fige=0; Son.silence(); Son.couper_boucles(); hud.montre(false); hud.masque={}; hud.tuto=""; hud.jauge=-1; hud.passer=false; hud.choix_actif=false; hud.inter={}
	if is_instance_valid(niv): var v:=niv; niv=null; remove_child(v); v.queue_free()
	if is_instance_valid(vit): vit.queue_free(); vit=null
	Jeu.joueur=null; Jeu.niveau=null; Jeu.etres.clear()
func aller(ch:int)->void:
	if occupe and is_instance_valid(niv)==false and intro.visible: return
	occupe=true; 
	if hud.fond.color.a<.99: await hud.voile(1,.45)
	menus.fermer(); intro.charge(); _nettoie(); garde.clear(); hud.fond.color=Color(0,0,0,0); Son.musique("",.8); await get_tree().process_frame; await get_tree().process_frame
	var s:Niveau=load("res://scripts/%s.gd"%LIEUX[ch]).new(); await _charger(s.ressources()); intro.prog=.90; await get_tree().process_frame; await get_tree().process_frame; niv=s; add_child(s); s.process_mode=PROCESS_MODE_PAUSABLE; await s.construire(); intro.prog=.98; s.qualite(int(Jeu.reglages.qualite)); s.termine.connect(_suite); Jeu.appliquer_reglages(); for i in 6: await get_tree().process_frame # compile les matériaux derrière l'écran
	intro.prog=1.0; await get_tree().create_timer(.35).timeout; hud.fond.color=Color(0,0,0,1); intro.visible=false; hud.montre(true); occupe=false; ech_t=-4; s.demarrer(); if ch!=1 and ch!=4: hud.voile(0,1.2)
func _suite(x)->void:
	if x is String and x=="fin":
		occupe=true; hud.montre(false); await get_tree().create_timer(.6).timeout; _nettoie(); hud.fond.color=Color(0,0,0,0); menus.ouvrir("credits"); await menus.choix; occupe=false; await aller(3); Jeu.message.emit("La Terre d'avant" if Jeu.d.fin=="briser" else "Ton royaume","Tu la retrouves entière, avec tout ce que tu as gagné." if Jeu.d.fin=="briser" else "Les Failles se rouvrent. Tes fidèles t'attendent.",6.0)
	else: aller(int(x))
func pause(e:="")->void:
	if occupe or not is_instance_valid(niv) or menus.ecran!="" or intro.visible or Jeu.en_cine: return
	hud.relacher(); get_tree().paused=true; menus.pile.clear(); menus.ecran="pause"; if e!="": menus.ouvrir(e)
	Jeu.sauver()
func _choix(k:String)->void:
	if k.begins_with("voyage:"):
		var l:Array=niv.voyages(); var i:=int(k.get_slice(":",1)); if niv.en_combat>0 or niv.occupe: Son.joue("refus"); menus.dire("Pas pendant un combat."); return
		menus.fermer(); get_tree().paused=false; await niv.voyager(l[i][1]); return
	match k:
		"fermer":
			if menus.ecran=="credits": menus.fermer()
			elif is_instance_valid(niv): menus.fermer(); get_tree().paused=false; if is_instance_valid(Jeu.joueur) and Jeu.joueur.has_method("apparence"): Jeu.joueur.apparence()
			Jeu.sauver()
		"continuer": if not occupe: aller(clampi(int(Jeu.d.chapitre),1,4))
		"nouvelle": if not occupe: _nouvelle()
		"quitter": occupe=true; Jeu.sauver(); await hud.voile(1,.4); _nettoie(); _titre()
func _nouvelle()->void:
	occupe=true; Jeu.neuf(); await hud.voile(1,.6); menus.fermer(); await _film(); Jeu.d.chapitre=1; Jeu.d.etape=0; Jeu.d["film_vu"]=true; Jeu.sauver(); hud.fond.color.a=1; occupe=false; aller(1)
# --- film
func _film()->void:
	if not ResourceLoader.exists(FILM): return
	_nettoie(); Son.musique("",.5); var st:=load(FILM); film=VideoStreamPlayer.new(); film.stream=st; film.expand=true; film.bus="Film" if AudioServer.get_bus_index("Film")>=0 else "Master"; var cl:=CanvasLayer.new(); cl.layer=16; add_child(cl); var n:=ColorRect.new(); n.color=Color.BLACK; n.set_anchors_preset(Control.PRESET_FULL_RECT); cl.add_child(n); cl.add_child(film); var s:=get_viewport().get_visible_rect().size; var r:=1120.0/468; var w:=minf(s.x,s.y*r); film.size=Vector2(w,w/r); film.position=(s-film.size)*.5; film_p=Label.new(); film_p.text="Passer  ›"; film_p.add_theme_font_override("font",load("res://assets/polices/gras.ttf")); film_p.add_theme_font_size_override("font_size",26); film_p.modulate.a=0; cl.add_child(film_p); film_p.position=Vector2(hud.ga.end.x-130,hud.ga.position.y+10); var stt:=Label.new(); stt.add_theme_font_override("font",load("res://assets/polices/texte.ttf")); stt.add_theme_font_size_override("font_size",27); stt.add_theme_constant_override("outline_size",7); stt.add_theme_color_override("font_outline_color",Color.BLACK); stt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; stt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; cl.add_child(stt); stt.size=Vector2(s.x*.7,80); stt.position=Vector2(s.x*.15,s.y-86)
	var ST=JSON.parse_string(FileAccess.get_file_as_string("res://data/film.json")) if FileAccess.file_exists("res://data/film.json") else []; film.finished.connect(func(): film_fini.emit()); film.play(); film_t=0; film_b=0; film_d=0; film_q=-1.0; hud.fond.color.a=0; film.set_process(true); var h:=func()->void:
		var q:=film.stream_position; var x:=""
		if Jeu.reglages.soustitres: for l in ST: if q>=l[0] and q<l[1]: x=l[2]
		stt.text=x
	get_tree().process_frame.connect(h); await film_fini; get_tree().process_frame.disconnect(h); film.stop(); cl.queue_free(); film=null
func _input(e:InputEvent)->void:
	if film==null: return
	if (e is InputEventScreenTouch or e is InputEventKey) and e.pressed:
		if film_p.modulate.a>.5 and (e is InputEventKey or e.position.x>get_viewport().get_visible_rect().size.x*.66 and e.position.y<150): film_fini.emit()
		else: film_t=4.0
		get_viewport().set_input_as_handled()
func _process(dt:float)->void:
	if film:
		film_t=maxf(0,film_t-dt); film_p.modulate.a=move_toward(film_p.modulate.a,.9 if film_t>0 else 0.0,dt*4)
		film_b=film_b+minf(dt,.1) if is_equal_approx(film.stream_position,film_q) else 0.0; film_q=film.stream_position
		film_d+=minf(dt,.1); if film_b>3.0 or film_d>film.get_stream_length()+4.0: film_b=0; film_d=-99; film_fini.emit() # lecture figée : on n'enferme jamais le joueur dans le film
		return
	# résolution dynamique : garde la fluidité quand le téléphone fatigue
	if occupe or get_tree().paused or not is_instance_valid(niv): ech_t=0; return
	moy=lerpf(moy,dt/maxf(.05,Engine.time_scale),.04); ech_t+=dt/maxf(.05,Engine.time_scale)
	if ech_t>2.5:
		var but:=1.0/float(Jeu.reglages.ips); var q:float=[.6,.77,1.0][int(Jeu.reglages.qualite)]; var a:=ech
		if moy>but*1.16: ech=maxf(.62,ech-.10)
		elif moy<but*1.03 and ech<1.0 and ech_t>12: ech=minf(1.0,ech+.06)
		if a!=ech or ech_t>12: ech_t=0; get_viewport().scaling_3d_scale=q*ech
func _notification(w:int)->void:
	match w:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if film: film_t=4.0; return
			if menus and menus.ecran!="":
				if menus.ecran=="titre" and menus.confirme=="": get_tree().quit()
				else: menus.retour()
			elif Jeu.en_cine and hud.passer and hud.passer_cb.is_valid(): hud.passer_cb.call()
			else: pause()
		NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT: if menus and OS.get_name()=="Android": pause()
