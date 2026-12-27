class_name Hud extends CanvasLayer
## Interface de jeu : tout est dessiné dans un seul Control, multi-touch géré à la main.
const CARTE:=preload("res://assets/ui/carte_p.png"); const TITRE:=preload("res://assets/polices/titre.ttf"); const TEXTE:=preload("res://assets/polices/texte.ttf"); const GRAS:=preload("res://assets/polices/gras.ttf")
const ROUGE:=Color("ff2a1a"); const BL:=Color("f4f1ea"); const OR:=Color("e0b566"); const CENDRE:=Color("9a948d")
var z:=Control.new(); var fond:=ColorRect.new(); var W:=1280.0; var H:=720.0; var ga:=Rect2(); var boutons:={}; var doigts:={}; var pos_d:={}; var joy_id:=-1; var joy_c:=Vector2.ZERO; var joy_p:=Vector2.ZERO; var vue_id:=-1; var visible_jeu:=false; var icones:={}; var galets:=[]; var t:=0.0
var toasts:Array=[]; var st_qui:=""; var st_txt:=""; var st_a:=0.0; var vie_v:=1.0; var vie_r:=1.0; var ene_v:=1.0; var flash:=0.0; var titre_l:=""; var titre_s:=""; var titre_t:=99.0; var inter:={}; var essence_v:=0.0; var masque:={}; var lettre:=0.0; var passer:=false; var passer_cb:Callable; var tuto:=""; var tuto_a:=0.0; var choix_actif:=false; var choix:Array=[]; var choix_q:=""; var choix_r:=-1; var jauge:=-1.0; var jauge_txt:=""; var marque_v:=0.0; var tap_total:=0
signal choisi(i:int)
signal carte_demandee
signal pause_demandee
signal tape
func ic(n:String)->Texture2D:
	if not icones.has(n): icones[n]=load("res://assets/ui/ic_%s.png"%n)
	return icones[n]
func _ready()->void:
	layer=5; process_mode=PROCESS_MODE_ALWAYS; Jeu.hud=self; add_child(z); z.set_anchors_preset(Control.PRESET_FULL_RECT); z.mouse_filter=Control.MOUSE_FILTER_IGNORE; z.draw.connect(_dessine)
	var cl:=CanvasLayer.new(); cl.layer=20; add_child(cl); cl.add_child(fond); fond.set_anchors_preset(Control.PRESET_FULL_RECT); fond.color=Color(0,0,0,0); fond.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for n in ["galet_a","galet_b","galet_c"]: galets.append(load("res://assets/ui/%s.png"%n))
	Son.sous_titre.connect(_st); Jeu.message.connect(_msg)
	Jeu.niveau_gagne.connect(func(n): toasts.append(["Niveau %d"%n,"Vie, énergie et force augmentent.",0.0,3.0]); Son.joue("niveau",0)); get_viewport().size_changed.connect(_taille); _taille()
func _st(q:String,x:String)->void:
	if x=="": st_fin=true
	else: st_qui=q; st_txt=x; st_fin=false
func _msg(a:String,b:String,d:float)->void:
	for q in [":","?","!",";","»"]: a=a.replace(" "+q,"\u00a0"+q); b=b.replace(" "+q,"\u00a0"+q) # pas de signe seul en début de ligne
	if a!="" and d>=3: toasts.append([a,b,0.0,d])
	else: petit=[a if b=="" else b,0.0,d]
var st_fin:=true; var petit:=["",9.0,0.0]
func _taille()->void:
	var v:=get_viewport().get_visible_rect().size; W=v.x; H=v.y; var s:=DisplayServer.get_display_safe_area(); var ws:=DisplayServer.window_get_size(); var k:=W/maxf(1,ws.x); ga=Rect2(20,14,W-40,H-28)
	if OS_android() and s.size.x>0: ga=Rect2(maxf(20,s.position.x*k+10),maxf(14,s.position.y*k+6),0,0); ga.size=Vector2(minf(W-20,(s.position.x+s.size.x)*k-10)-ga.position.x,minf(H-14,(s.position.y+s.size.y)*k-6)-ga.position.y)
	_poser()
func OS_android()->bool: return OS.get_name()=="Android"
func _poser()->void:
	var r:=ga.end; boutons={
	"attaque":{"p":Vector2(r.x-88,r.y-92),"r":66.0,"ic":"attaque","g":0},"saut":{"p":Vector2(r.x-206,r.y-52),"r":44.0,"ic":"saut","g":1},"esquive":{"p":Vector2(r.x-44,r.y-212),"r":44.0,"ic":"esquive","g":1},"descente":{"p":Vector2(r.x-304,r.y-44),"r":38.0,"ic":"descente","g":2},
	"p0":{"p":Vector2(r.x-216,r.y-156),"r":42.0,"ic":"","g":1},"p1":{"p":Vector2(r.x-150,r.y-238),"r":42.0,"ic":"","g":1},"p2":{"p":Vector2(r.x-314,r.y-138),"r":38.0,"ic":"","g":2},"p3":{"p":Vector2(r.x-248,r.y-250),"r":38.0,"ic":"","g":2},
	"verrou":{"p":Vector2(r.x-52,r.y-314),"r":36.0,"ic":"verrou","g":2},"fusion":{"p":Vector2(r.x-150,r.y-336),"r":46.0,"ic":"fusion","g":0},
	"pause":{"p":Vector2(r.x-34,ga.position.y+36),"r":34.0,"ic":"pause","g":2},"carte":{"p":Vector2(r.x-112,ga.position.y+36),"r":34.0,"ic":"carte","g":2},"interagir":{"p":Vector2(W*.5+150,r.y-150),"r":46.0,"ic":"parler","g":0}}
func montre(b:bool)->void: visible_jeu=b; if not b: relacher()
func relacher()->void:
	for k in boutons: if boutons[k].get("id",-1)!=-1: boutons[k]["id"]=-1; _action(k,false)
	joy_id=-1; vue_id=-1; doigts.clear(); if is_instance_valid(Jeu.joueur) and Jeu.joueur is Joueur: Jeu.joueur.entree=Vector2.ZERO; Jeu.joueur.saut_tenu=false; Jeu.joueur.descente=false; Jeu.joueur.regard_tenu=false
func voile(a:float,du:float)->void:
	var tw:=create_tween().set_ignore_time_scale(true); tw.tween_property(fond,"color:a",a,du); await tw.finished
func titre(a:String,b:="")->void: titre_l=a; titre_s=b; titre_t=0.0; Son.joue("titre",0)
func demander(q:String,op:Array)->int: # [[icone,titre,effet],…]
	relacher(); choix_q=q; choix=op; choix_actif=true; choix_r=-1; choix_t=0.0; var i:int=await choisi; choix_actif=false; return i
var choix_t:=0.0
# --- quels boutons sont là
func dispo(k:String)->bool:
	var j=Jeu.joueur
	if masque.get(k,false): return false
	match k:
		"p0","p1","p2","p3": return Jeu.d.emplacements[int(k[1])]!=""
		"descente": return is_instance_valid(j) and j is Joueur and j.etat==Joueur.VOL
		"fusion": return Jeu.d.symbiote
		"carte": return Jeu.d.chapitre==3 and Jeu.niveau is Monde
		"interagir": return not inter.is_empty()
	return true
func _input(e:InputEvent)->void:
	if e is InputEventScreenTouch:
		if e.pressed: _appui(e.index,e.position)
		else: _leve(e.index)
	elif e is InputEventScreenDrag: _glisse(e.index,e.position,e.relative)
	elif e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and _joue(): Jeu.niveau.camr.tourner(e.relative)
	elif e is InputEventKey and not e.echo: _clavier(e)
func _joue()->bool: return visible_jeu and not Jeu.en_cine and not get_tree().paused and not choix_actif and is_instance_valid(Jeu.niveau) and Jeu.niveau is Niveau and is_instance_valid(Jeu.niveau.joueur)
func _appui(i:int,p:Vector2)->void:
	if doigts.has(i): _leve(i)
	pos_d[i]=p; tape.emit(); tap_total+=1
	if choix_actif:
		for k in choix.size(): if _rect_choix(k).has_point(p) and choix_t>.35: Son.joue("clic"); choisi.emit(k); return
		return
	if passer and Jeu.en_cine and Rect2(ga.end.x-190,ga.position.y,190,64).has_point(p): if passer_cb.is_valid(): Son.joue("clic"); passer_cb.call()
	if not _joue(): return
	var best:=""; var bd:=INF
	for k in boutons:
		if not dispo(k): continue
		var d:float=p.distance_to(boutons[k].p); if d<boutons[k].r+10 and d<bd: bd=d; best=k
	if best!="": boutons[best]["id"]=i; doigts[i]=best; boutons[best]["a"]=1.0; _action(best,true); return
	_pose(i,p)
func _prend_joy(i:int,p:Vector2)->void: joy_id=i; joy_c=Vector2(maxf(p.x,ga.position.x+RAYON),minf(p.y,ga.end.y-RAYON)); joy_p=p; doigts[i]="joy"; _maj_joy()
func _leve(i:int)->void:
	var k:String=doigts.get(i,""); doigts.erase(i); pos_d.erase(i)
	if vue_id==i: vue_id=-1
	if joy_id==i: joy_id=-1
	match k:
		"": pass
		"vue": pass
		"joy":
			if is_instance_valid(Jeu.joueur) and "entree" in Jeu.joueur: Jeu.joueur.entree=Vector2.ZERO
		_:
			boutons[k]["id"]=-1; _action(k,false)
func _glisse(i:int,p:Vector2,r:Vector2)->void:
	var av:Vector2=pos_d.get(i,p-r); pos_d[i]=p
	if not _joue(): return
	if not doigts.has(i): _pose(i,p) # doigt resté posé pendant une scène ou une pause : il reprend la main sans se relever
	if doigts[i]=="joy": joy_p=p; _maj_joy()
	else: Jeu.niveau.camr.tourner(p-av) # tout autre doigt tourne la vue, même parti d'un bouton
func _pose(i:int,p:Vector2)->void: # bas gauche : joystick ; partout ailleurs : regard
	if p.x<W*.38 and p.y>H*.30 and joy_id==-1: _prend_joy(i,p)
	else: vue_id=i; doigts[i]="vue"
const RAYON:=54.0
func _maj_joy()->void: # petite course du pouce, base qui suit le doigt : changer de sens répond aussitôt
	var v:=(joy_p-joy_c)/RAYON; var l:=v.length()
	if l>1: v/=l; joy_c=joy_p-v*RAYON; l=1
	v=Vector2.ZERO if l<.10 else v/l*pow((l-.10)/.90,.7)
	if is_instance_valid(Jeu.joueur) and "entree" in Jeu.joueur: Jeu.joueur.entree=v
func _action(k:String,b:bool)->void:
	var j=Jeu.joueur
	if not is_instance_valid(j) or not is_instance_valid(Jeu.niveau): return
	match k:
		"pause": if b: Son.joue("clic"); pause_demandee.emit()
		"carte": if b: Son.joue("clic"); carte_demandee.emit()
		"interagir": if b and not inter.is_empty(): Jeu.niveau.interagir(inter)
		"attaque": if b: j.attaquer(); boutons.attaque["tenu"]=b
		"saut": j.sauter(b)
		"descente": j.descente=b
		"esquive": if b: j.esquiver()
		"fusion": if b: j.fusionner()
		"verrou": if b: _verrou()
		_: j.pouvoir(Jeu.d.emplacements[int(k[1])],b)
func _verrou()->void:
	var c:CameraJeu=Jeu.niveau.camr
	if c.verrou: c.verrou=null; Son.joue("clic",-6,.8); return
	c.verrou=Jeu.cible(Jeu.joueur.centre(),c.avant(),60); Son.joue("clic",-4,1.3)
const TOUCHES:={KEY_J:"attaque",KEY_SPACE:"saut",KEY_SHIFT:"esquive",KEY_CTRL:"descente",KEY_1:"p0",KEY_2:"p1",KEY_3:"p2",KEY_4:"p3",KEY_F:"fusion",KEY_TAB:"verrou",KEY_E:"interagir",KEY_M:"carte",KEY_ESCAPE:"pause"}
func _clavier(e:InputEventKey)->void:
	if choix_actif:
		if e.pressed and e.keycode>=KEY_1 and e.keycode<KEY_1+choix.size(): choisi.emit(e.keycode-KEY_1)
		return
	if e.pressed: tape.emit()
	if e.pressed and Jeu.en_cine and passer and e.keycode==KEY_ESCAPE and passer_cb.is_valid(): passer_cb.call(); return
	if not _joue(): return
	if TOUCHES.has(e.keycode) and dispo(TOUCHES[e.keycode]): _action(TOUCHES[e.keycode],e.pressed)
	var v:=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))); if joy_id==-1 and e.physical_keycode in [KEY_W,KEY_A,KEY_S,KEY_D]: Jeu.joueur.entree=v.normalized()
func _process(dt:float)->void:
	var r:=dt/maxf(Engine.time_scale,.05); t+=r; titre_t+=r; choix_t+=r; st_a=move_toward(st_a,0.0 if st_fin else 1.0,r*4); flash=maxf(0,flash-r*2.2); lettre=lerpf(lettre,1.0 if Jeu.en_cine else 0.0,minf(1,r*5)); petit[1]+=r; tuto_a=move_toward(tuto_a,1.0 if tuto!="" and titre_t>4.0 else 0.0,r*3)
	if toasts.size()>0: toasts[0][2]+=r; if toasts[0][2]>toasts[0][3]: toasts.pop_front()
	for k in boutons: boutons[k]["a"]=maxf(0,boutons[k].get("a",0.0)-r*5) if boutons[k].get("id",-1)==-1 else 1.0
	if _joue():
		var j:Joueur=Jeu.joueur; var v:=clampf(j.vie/Jeu.vie_max(),0,1); if v<vie_v-.001: flash=minf(1,flash+(vie_v-v)*4)
		vie_v=lerpf(vie_v,v,minf(1,r*14)); vie_r=maxf(vie_v,vie_r-r*.28); ene_v=lerpf(ene_v,clampf(j.energie/Jeu.energie_max(),0,1),minf(1,r*12)); essence_v=lerpf(essence_v,Jeu.d.essence,minf(1,r*6)); if absf(essence_v-Jeu.d.essence)<1: essence_v=Jeu.d.essence
		if boutons.attaque.get("id",-1)!=-1 and j.action<.05: j.attaquer()
		inter={}; var bd:=INF
		for x in Jeu.niveau.interactions(): var d:float=x.pos.distance_to(j.global_position); if d<x.rayon and d<bd: bd=d; inter=x
	z.queue_redraw()
# --- dessin
func txt(p:Vector2,s:String,ta:int,c:Color,al:=HORIZONTAL_ALIGNMENT_LEFT,f:Font=TEXTE,om:=.8)->void:
	var w:=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; if al==HORIZONTAL_ALIGNMENT_CENTER: p.x-=w*.5
	elif al==HORIZONTAL_ALIGNMENT_RIGHT: p.x-=w
	if om>0: z.draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,maxi(3,ta/5),Color(.02,.01,.02,om*c.a))
	z.draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,c)
func lignes(s:String,ta:int,l:float,f:Font=TEXTE)->PackedStringArray:
	var o:=PackedStringArray(); var c:=""
	for m in s.split(" "):
		var e:=m if c=="" else c+" "+m
		if f.get_string_size(e,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x>l and c!="": o.append(c); c=m
		else: c=e
	if c!="": o.append(c)
	return o
func barre(p:Vector2,l:float,h:float,v:float,c:Color,rest:=-1.0)->void: # barre biseautée fendue
	if not p.is_finite() or maxf(absf(p.x),absf(p.y))>6000.0 or l<h*2.4: return
	var b:=h*.8; var f:=func(a:float,e:float,m:float)->PackedVector2Array: return PackedVector2Array([p+Vector2(a*l+m,m),p+Vector2(e*l-m,m),p+Vector2(e*l-b*.7-m,h-m),p+Vector2(a*l+(b*.35 if a==0 else -b*.7)+m,h-m)])
	z.draw_colored_polygon(f.call(0,1,-2.0),Color(.03,.02,.03,.78)); if rest>v+.004 and rest*l>h*1.6: z.draw_colored_polygon(f.call(0,rest,0),Color(1,.9,.8,.45))
	if v*l>h*1.6: z.draw_colored_polygon(f.call(0,v,0),c); z.draw_line(p+Vector2(3,2.5),p+Vector2(v*l-3,2.5),Color(1,1,1,.32),2)
func _dessine()->void:
	if visible_jeu and is_instance_valid(Jeu.joueur) and Jeu.joueur is Joueur and is_instance_valid(Jeu.niveau) and Jeu.niveau is Niveau and lettre<.9: _jeu(1-lettre)
	if lettre>.01: var h:=H*.105*lettre; z.draw_rect(Rect2(0,0,W,h),Color.BLACK); z.draw_rect(Rect2(0,H-h,W,h+1),Color.BLACK)
	if Jeu.en_cine and passer: txt(Vector2(ga.end.x-8,ga.position.y+40),"Passer  ›",24,Color(BL,.55+.2*sin(t*2)),HORIZONTAL_ALIGNMENT_RIGHT,GRAS)
	if titre_t<4.4: _titre()
	if st_a>.01 and (Jeu.reglages.soustitres or choix_actif) and st_txt!="":
		var l:=lignes(st_txt,27,minf(W*.56,820)); var y:=H-(34 if lettre>.4 else 40)-l.size()*31; if lettre<.4: y-=0
		var cq:=OR if st_qui in ["korvane","iskara","othmar","vespre","tanhel"] else (ROUGE if st_qui in ["umna","coeur","vhorr"] else CENDRE); txt(Vector2(W*.5,y-4),Son.NOMS.get(st_qui,""),19,Color(cq.lightened(.25),st_a),HORIZONTAL_ALIGNMENT_CENTER,GRAS)
		for i in l.size(): txt(Vector2(W*.5,y+26+i*31),l[i],27,Color(BL,st_a),HORIZONTAL_ALIGNMENT_CENTER,TEXTE,.95)
	if choix_actif: _choix()
	if jauge>=0: var p:=Vector2(W*.5-170,H*.72); barre(p,340,16,jauge,ROUGE); txt(p+Vector2(170,-12),jauge_txt,24,BL,HORIZONTAL_ALIGNMENT_CENTER,GRAS)
func _titre()->void:
	var a:=smoothstep(0,.5,titre_t)*(1-smoothstep(3.4,4.3,titre_t)); var e:=1.0+titre_t*.012; var ta:=int(76*e); var w:=TITRE.get_string_size(titre_l,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; txt(Vector2(W*.5,H*.36),titre_l,ta,Color(BL,a),HORIZONTAL_ALIGNMENT_CENTER,TITRE,.7)
	var l:=(w*.5+60)*smoothstep(.1,1.1,titre_t); fissure(Vector2(W*.5-l,H*.36+26),Vector2(W*.5+l,H*.36+26),Color(ROUGE,a),3.0); if titre_s!="": txt(Vector2(W*.5,H*.36+64),titre_s,27,Color(BL,a*.86),HORIZONTAL_ALIGNMENT_CENTER)
func fissure(a:Vector2,b:Vector2,c:Color,l:float)->void:
	var n:=22; var pts:=PackedVector2Array(); var d:=(b-a); var o:=d.normalized().orthogonal()
	for i in n+1: var f:=float(i)/n; pts.append(a+d*f+o*(sin(i*2.7)*3.4+sin(i*5.1)*2.2)*(1 if i%n!=0 else 0))
	z.draw_polyline(pts,Color(c.r,c.g,c.b,c.a*.28),l*3.4,true); z.draw_polyline(pts,c,l,true)
func ecran(p:Vector3)->Vector2: return Jeu.cam.unproject_position(p)*(W/float(get_viewport().get_visible_rect().size.x))
func _jeu(a:float)->void:
	z.modulate=Color.WHITE; var j:Joueur=Jeu.joueur; var n:Niveau=Jeu.niveau; var o:=ga.position
	# vie basse / coup reçu : bords rouges
	var bas:=clampf((.32-vie_v)*3,0,1)*(.65+.35*sin(t*5)); var vg:=maxf(flash,bas); if vg>.01: _vignette(Color(.75,.02,.0,vg*.62*a))
	if j.fusion>0: _vignette(Color(.02,0,.01,.55*a))
	barre(o+Vector2(4,6),320,20,vie_v,ROUGE.darkened(.1),vie_r); barre(o+Vector2(4,33),248,11,ene_v,Color("e9e2d6")); if Jeu.d.symbiote: barre(o+Vector2(4,50),196,8,(j.fusion/16.0 if j.fusion>0 else j.fusion_j/100.0),Color("7d1026") if j.fusion_j<100 else ROUGE.lightened(.2))
	txt(o+Vector2(8,82 if Jeu.d.symbiote else 72),"Niv. %d"%Jeu.d.niv,20,BL,HORIZONTAL_ALIGNMENT_LEFT,GRAS); z.draw_texture_rect(ic("souvenir"),Rect2(o+Vector2(84,65 if Jeu.d.symbiote else 55),Vector2(20,20)),false,ROUGE.lightened(.2)); txt(o+Vector2(108,82 if Jeu.d.symbiote else 72),str(int(essence_v)),20,BL,HORIZONTAL_ALIGNMENT_LEFT,GRAS)
	if n.objectif!="":
		var ls:=lignes(n.objectif,21,330); var y0:=o.y+(112 if Jeu.d.symbiote else 102); z.draw_line(Vector2(o.x+6,y0-16),Vector2(o.x+6,y0-16+ls.size()*25),Color(ROUGE,a*.9),3)
		for i in ls.size(): txt(Vector2(o.x+17,y0+i*25),ls[i],21,Color(BL,.94))
	_reperes(n,j); _barres_vie(n)
	if n.boss and is_instance_valid(n.boss) and n.boss.vivant and n.boss.alerte: var b=n.boss; var p:=Vector2(W*.5-250,o.y+36); txt(p+Vector2(250,-10),b.nom,25,OR,HORIZONTAL_ALIGNMENT_CENTER,TITRE); barre(p,500,15,clampf(b.pv/b.pv_max,0,1),OR.darkened(.1)); for q in b.seuils: z.draw_line(p+Vector2(500*q,0),p+Vector2(500*q-5,15),Color.BLACK,3)
	# boutons
	if joy_id!=-1 or true: var c:=joy_c if joy_id!=-1 else Vector2(o.x+118,ga.end.y-118); var al:=.75 if joy_id!=-1 else .34; z.draw_texture_rect(galets[0],Rect2(c-Vector2(78,78),Vector2(156,156)),false,Color(1,1,1,al*.75)); var v:=(joy_p-c).limit_length(54) if joy_id!=-1 else Vector2.ZERO; z.draw_texture_rect(galets[2],Rect2(c+v-Vector2(36,36),Vector2(72,72)),false,Color(1.8,1.6,1.6,al+.2))
	for k in boutons: if dispo(k): _bouton(k,boutons[k],j)
	if tuto_a>.01 and tuto!="": var ls:=lignes(tuto,24,600); var h:=ls.size()*30+22; var r:=Rect2(W*.5-330,H*.17,660,h); z.draw_colored_polygon(PackedVector2Array([r.position+Vector2(10,0),r.position+Vector2(r.size.x,4),r.end-Vector2(12,0),r.position+Vector2(0,h-3)]),Color(.03,.02,.03,.80*tuto_a)); fissure(r.position+Vector2(6,h),r.end-Vector2(8,-1),Color(ROUGE,tuto_a),2.2); for i in ls.size(): txt(Vector2(W*.5,r.position.y+33+i*30),ls[i],24,Color(BL,tuto_a),HORIZONTAL_ALIGNMENT_CENTER,TEXTE,0)
	if petit[1]<petit[2]: var f:=smoothstep(0,.15,petit[1])*(1-smoothstep(petit[2]-.4,petit[2],petit[1])); txt(Vector2(W*.5,H*.30),petit[0],26,Color(BL,f),HORIZONTAL_ALIGNMENT_CENTER,GRAS)
	if toasts.size()>0 and titre_t>3.5:
		var q=toasts[0]; var f:=smoothstep(0,.35,q[2])*(1-smoothstep(q[3]-.5,q[3],q[2])); var ls:=lignes(q[1],22,430); var x:=W*.5; var y:=H*.19; if tuto_a>.05: y+=(lignes(tuto,24,600).size()*30+48)*minf(1.0,tuto_a*2)
		txt(Vector2(x,y),q[0],36,Color(BL,f),HORIZONTAL_ALIGNMENT_CENTER,TITRE); fissure(Vector2(x-150*f,y+13),Vector2(x+150*f,y+13),Color(ROUGE,f),2.2); for i in ls.size(): txt(Vector2(x,y+42+i*27),ls[i],22,Color(BL,f*.92),HORIZONTAL_ALIGNMENT_CENTER)
static var _vt:Texture2D
func _vignette(c:Color)->void:
	if _vt==null: var g:=Gradient.new(); g.set_color(0,Color(1,1,1,0)); g.set_color(1,Color(1,1,1,1)); g.add_point(.52,Color(1,1,1,.04)); g.add_point(.78,Color(1,1,1,.38)); var x:=GradientTexture2D.new(); x.gradient=g; x.fill=GradientTexture2D.FILL_RADIAL; x.fill_from=Vector2(.5,.5); x.fill_to=Vector2(1.08,.5); x.width=128; x.height=128; _vt=x
	z.draw_texture_rect(_vt,Rect2(0,0,W,H),false,c)
func _bouton(k:String,b:Dictionary,j:Joueur)->void:
	var r:float=b.r*(1.0-.09*b.get("a",0.0)); var c:Vector2=b.p; var n:String=b.ic; var pr:=1.0; var cd:=0.0; var ok:=true
	if k[0]=="p" and k!="pause": var pw:String=Jeu.d.emplacements[int(k[1])]; n=pw; cd=j.recharges.get(pw,0.0); pr=cd/Jeu.POUVOIRS[pw].recharge; ok=j.energie>=Jeu.POUVOIRS[pw].cout*(1.0 if pw!="regard" else .4)
	if k=="saut": n="vol" if j.peut_voler and j.etat!=Joueur.SOL else "saut"
	if k=="fusion": ok=j.fusion_prete() or j.fusion>0
	if k=="verrou": ok=Jeu.niveau.camr.verrou!=null or true
	if k=="interagir": n=inter.get("ic","parler")
	var br=1.0+b.get("a",0.0)*1.3; if k=="fusion" and j.fusion_prete(): br=1.6+.5*sin(t*6)
	if k=="interagir": br=1.4+.3*sin(t*4)
	z.draw_texture_rect(galets[b.g],Rect2(c-Vector2(r,r)*1.08,Vector2(r,r)*2.16),false,Color(br,br,br,.92 if k!="pause" and k!="carte" else .7)); var t_:=r*1.05
	z.draw_texture_rect(ic(n),Rect2(c-Vector2(t_,t_)*.5,Vector2(t_,t_)),false,Color(BL,1.0 if ok and cd<=0 else .32) if not(k=="verrou" and Jeu.niveau.camr.verrou) else ROUGE.lightened(.2))
	if cd>.05 and pr>0: z.draw_arc(c,r*.86,-PI/2,-PI/2+TAU*(1-pr),28,Color(ROUGE,.95),5,true); txt(c+Vector2(0,9),("%.0f"%ceilf(cd)),25,BL,HORIZONTAL_ALIGNMENT_CENTER,GRAS)
	if k=="interagir": txt(c+Vector2(-r-14,9),inter.texte,25,BL,HORIZONTAL_ALIGNMENT_RIGHT,GRAS)
func _reperes(n:Niveau,j:Joueur)->void:
	if n.repere==Vector3.INF or titre_t<4.0 or not is_instance_valid(Jeu.cam): return
	var p=n.repere+Vector3(0,2.5,0); var d=p.distance_to(j.global_position); if d<7: return
	var der:=Jeu.cam.is_position_behind(p); var e:=Jeu.cam.unproject_position(p); var m:=Rect2(ga.position+Vector2(60,110),ga.size-Vector2(120,300))
	if der: e=Vector2(W-e.x,H*.8)
	var hors:=der or not m.has_point(e); if hors: var c:=Vector2(W,H)*.5; var v:=(e-c); if v.length()<1: v=Vector2.DOWN
	if hors: var c2:=m.get_center(); var v2:=(e-c2).normalized(); var k:=minf(m.size.x*.5/maxf(absf(v2.x),.001),m.size.y*.5/maxf(absf(v2.y),.001)); e=c2+v2*k; var o:=v2.orthogonal(); z.draw_colored_polygon(PackedVector2Array([e+v2*30,e+v2*16+o*8,e+v2*16-o*8]),ROUGE)
	var s:=13+2*sin(t*3); z.draw_colored_polygon(PackedVector2Array([e+Vector2(0,-s),e+Vector2(s*.62,0),e+Vector2(0,s),e+Vector2(-s*.62,0)]),Color(ROUGE,.92)); z.draw_colored_polygon(PackedVector2Array([e+Vector2(0,-s*.5),e+Vector2(s*.3,0),e+Vector2(0,s*.5),e+Vector2(-s*.3,0)]),Color(BL,.95)); txt(e+Vector2(0,34),("%d m"%int(d)) if d<1000 else ("%.1f km"%(d/1000)),19,BL,HORIZONTAL_ALIGNMENT_CENTER,GRAS)
func _barres_vie(n:Niveau)->void:
	var c:=0
	for e in Jeu.etres:
		if not e.vivant or e==n.boss or (e.barre<=0 and n.camr.verrou!=e): continue
		var p:Vector3=e.centre()+Vector3(0,1.25*e.K.get("ech",1.0)+.2,0); if Jeu.cam.is_position_behind(p) or p.distance_to(Jeu.cam.global_position)>60: continue
		c+=1; if c>10: break
		var q:=Jeu.cam.unproject_position(p); var l:=62.0 if not e.K.get("tenace",false) else 110.0; barre(q-Vector2(l*.5,0),l,6,clampf(e.pv/e.pv_max,0,1),ROUGE if e.camp==0 else OR)
	var v=n.camr.verrou
	if v and is_instance_valid(v) and not Jeu.cam.is_position_behind(v.centre()): var q:=Jeu.cam.unproject_position(v.centre()); var s:=30+3*sin(t*5); for k in 3: var a:=t*.8+k*TAU/3; var u:=Vector2(cos(a),sin(a)); var o:=u.orthogonal(); z.draw_colored_polygon(PackedVector2Array([q+u*s*.6,q+u*s+o*7,q+u*s-o*7]),Color(ROUGE,.95))
func _rect_choix(k:int)->Rect2: var l:=minf(330,(ga.size.x-40)/maxi(1,choix.size())-16); var tot:=choix.size()*(l+16)-16; return Rect2(W*.5-tot*.5+k*(l+16),H*.56,l,150)
var _omb:GradientTexture2D
func _ombre()->Texture2D: # voile dégradé vers le bas : le visage reste visible au-dessus des choix
	if _omb==null: var g:=Gradient.new(); g.set_color(0,Color(.02,.01,.015,0)); g.set_color(1,Color(.02,.01,.015,.86)); g.add_point(.35,Color(.02,.01,.015,.62)); _omb=GradientTexture2D.new(); _omb.gradient=g; _omb.width=4; _omb.height=256; _omb.fill_from=Vector2(0,0); _omb.fill_to=Vector2(0,1)
	return _omb
func _choix()->void:
	var a:=smoothstep(0,.3,choix_t); z.draw_texture_rect(_ombre(),Rect2(0,H*.36,W,H*.53),false,Color(1,1,1,a)); txt(Vector2(W*.5,H*.525),choix_q,34,Color(BL,a),HORIZONTAL_ALIGNMENT_CENTER,TITRE)
	for k in choix.size():
		var r:=_rect_choix(k); r.position.y+=(1-smoothstep(.05*k,.3+.07*k,choix_t))*40; z.draw_texture_rect(CARTE,r,false,Color(1,1,1,a)); z.draw_texture_rect(ic(choix[k][0]),Rect2(r.position+Vector2(18,24),Vector2(44,44)),false,Color(ROUGE.lightened(.25),a)); txt(r.position+Vector2(74,55),choix[k][1],25,Color(BL,a),HORIZONTAL_ALIGNMENT_LEFT,GRAS,0)
		var ls:=lignes(choix[k][2],20,r.size.x-40); for i in ls.size(): txt(r.position+Vector2(20,94+i*24),ls[i],20,Color(CENDRE.lightened(.35),a),HORIZONTAL_ALIGNMENT_LEFT,TEXTE,0)
