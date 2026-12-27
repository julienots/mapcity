class_name Menus extends CanvasLayer
## Titre, pause, pouvoirs, carte, réglages, générique. Dessin immédiat : chaque image dessine et déclare ses zones tactiles.
signal choix(k:String)
const TITRE:=preload("res://assets/polices/titre.ttf"); const TEXTE:=preload("res://assets/polices/texte.ttf"); const GRAS:=preload("res://assets/polices/gras.ttf"); const ROUGE:=Color("ff2a1a"); const BL:=Color("f4f1ea"); const OR:=Color("e0b566"); const CENDRE:=Color("a8a29b")
var z:=Control.new(); var ecran:="":
	set(v):
		ecran=v; age=0.0
		if Jeu.hud: Jeu.hud.z.visible=v=="" or v=="titre"
		appui=-1; defile=0.0; visible=v!=""; zones.clear()
var pile:Array=[]; var age:=0.0; var t:=0.0; var W:=1280.0; var H:=720.0; var ga:=Rect2(); var zones:Array=[]; var appui:=-1; var cur:=""; var dep:=Vector2.ZERO; var bouge:=false; var defile:=0.0; var tex:={}; var sel:="regard"; var confirme:=""; var fond_a:=.80
var czoom:=1.0; var cpos:=Vector2.ZERO; var doigts:={}; var csel:=-1; var avis:=""; var avis_t:=0.0; var vit:=0.0
func _ready()->void: layer=12; process_mode=PROCESS_MODE_ALWAYS; add_child(z); z.set_anchors_preset(Control.PRESET_FULL_RECT); z.mouse_filter=Control.MOUSE_FILTER_IGNORE; z.draw.connect(_dessine); visible=false
func T(n:String)->Texture2D:
	if not tex.has(n): tex[n]=load("res://assets/%s.png"%n)
	return tex[n]
func ic(n:String)->Texture2D: return T("ui/ic_"+n)
func ouvrir(e:String)->void:
	if ecran!="": pile.append(ecran)
	ecran=e; confirme=""; Son.joue("clic",-3)
	if e=="carte": czoom=1.6; csel=-1; var j=Jeu.joueur; cpos=Vector2(j.global_position.x,j.global_position.z) if is_instance_valid(j) else Vector2.ZERO
func retour()->void:
	Son.joue("clic",-5,.85); if confirme!="": confirme=""; return
	if pile.is_empty(): choix.emit("fermer")
	else: ecran=pile.pop_back()
func fermer()->void: pile.clear(); ecran=""
func _process(dt:float)->void:
	var r:=dt/maxf(.05,Engine.time_scale); age+=r; t+=r; avis_t=maxf(0,avis_t-r); if absf(vit)>1 and appui<0: defile=clampf(defile+vit*r,0,defmax); vit*=exp(-r*4)
	if visible: z.queue_redraw()
var defmax:=0.0
# --- entrées
func _input(e:InputEvent)->void:
	if not visible: return
	if e is InputEventScreenTouch:
		if e.pressed:
			doigts[e.index]=e.position
			if appui<0:
				appui=e.index; dep=e.position; bouge=false; cur=""; vit=0
				for i in range(zones.size()-1,-1,-1): if zones[i][1].has_point(e.position): cur=zones[i][0]; break
				if cur.begins_with("g:"): _glissiere(e.position)
		else:
			doigts.erase(e.index)
			if e.index==appui: appui=-1; if not bouge and cur!="" and not cur.begins_with("g:"): _clic(cur); cur=""
		get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag:
		var av:Vector2=doigts.get(e.index,e.position); var deux:=doigts.size()>1
		if deux and ecran=="carte":
			var o:=Vector2.ZERO
			for k in doigts: if k!=e.index: o=doigts[k]
			var a:=av.distance_to(o); var b:float=e.position.distance_to(o); if a>10: czoom=clampf(czoom*b/a,1.0,5.0); bouge=true
		doigts[e.index]=e.position; if e.position.distance_to(dep)>16: bouge=true
		if cur.begins_with("g:") and e.index==appui: _glissiere(e.position)
		elif ecran=="carte" and not deux and bouge: cpos-=e.relative/_kc()
		elif bouge: defile=clampf(defile-e.relative.y,0,defmax); vit=-e.velocity.y*.6
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and e.pressed and ecran=="carte":
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: czoom=minf(5,czoom*1.15)
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE and ecran!="titre": retour(); get_viewport().set_input_as_handled()
func _zone(k:String,r:Rect2)->void: zones.append([k,r.grow(maxf(0,(48-minf(r.size.x,r.size.y))*.5))])
func _glissiere(p:Vector2)->void:
	for q in zones: if q[0]==cur: var v:float=clampf((p.x-q[1].position.x-10)/(q[1].size.x-20),0,1); var k:=cur.substr(2); Jeu.reglages[k]=lerpf(.4,2.0,v) if k=="sensibilite" else v; Jeu.appliquer_reglages(); if randf()<.12: Son.joue("clic",-8)
func dire(s:String)->void: avis=s; avis_t=2.6
# --- actions
func _clic(k:String)->void:
	if k=="retour": retour(); return
	if k.begins_with("e:"): ouvrir(k.substr(2)); return
	if k.begins_with("p:"): sel=k.substr(2); Son.joue("clic",-4,1.2); return
	if k.begins_with("r:"): _regle(k.substr(2)); return
	if k.begins_with("s:"): _emplacement(int(k.substr(2))); return
	if k.begins_with("v:"): csel=int(k.substr(2)); Son.joue("clic",-4,1.2); return
	match k:
		"acheter": _acheter()
		"voyager":
			var l:Array=Jeu.niveau.voyages(); if csel>=0 and csel<l.size(): choix.emit("voyage:%d"%csel)
		"nouvelle":
			Son.joue("clic")
			if Jeu.a_partie(): confirme="nouvelle"
			else: choix.emit("nouvelle")
		"non": confirme=""; Son.joue("clic",-5,.85)
		"oui": var c:=confirme; confirme=""; Son.joue("clic"); choix.emit(c)
		"quitter": confirme="quitter"; Son.joue("clic")
		"vide": pass
		_: Son.joue("clic"); choix.emit(k)
func _regle(k:String)->void:
	Son.joue("clic",-3); var r:Dictionary=Jeu.reglages
	match k:
		"q0","q1","q2": r.qualite=int(k[1])
		"i30","i60": r.ips=int(k.substr(1))
		_: r[k]=not r[k]; if k=="vibration" and r[k]: Input.vibrate_handheld(40)
	Jeu.appliquer_reglages()
func _acheter()->void:
	var pv:=Jeu.POUVOIRS.has(sel); var B:Dictionary=Jeu.POUVOIRS[sel] if pv else Jeu.PASSIFS[sel]; var d:Dictionary=Jeu.d.pouvoirs if pv else Jeu.d.passifs; var n:=int(d[sel])
	if n>=B.prix.size() or (pv and n==0): return
	var c:int=B.prix[n]
	if Jeu.d.essence<c: Son.joue("refus"); dire("Il manque %d essence."%(c-int(Jeu.d.essence))); return
	Jeu.d.essence-=c; d[sel]=n+1; Son.joue("niveau"); Jeu.essence_change.emit(); Jeu.sauver(); Jeu.vibrer(40)
func _emplacement(i:int)->void:
	if not Jeu.POUVOIRS.has(sel) or Jeu.rang(sel)==0: Son.joue("refus",-4); return
	var e:Array=Jeu.d.emplacements; var a:=e.find(sel)
	if a==i: e[i]="" if e.count("")<3 else sel
	else: var v=e[i]; e[i]=sel; if a>=0: e[a]=v
	Son.joue("clic",0,1.3); Jeu.sauver()
# --- outils de dessin
func txt(p:Vector2,s:String,ta:int,c:Color,al:=0,f:Font=TEXTE,om:=.75)->void:
	var w:=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; p.x-=w*(.5 if al==1 else (1.0 if al==2 else 0.0)); if om>0: z.draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,maxi(3,ta/6),Color(.02,.01,.02,om*c.a))
	z.draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,c)
func para(p:Vector2,s:String,ta:int,l:float,c:Color,al:=0)->float:
	var y:=p.y; for q in Jeu.hud.lignes(s,ta,l): txt(Vector2(p.x,y),q,ta,c,al,TEXTE,0); y+=ta*1.28
	return y
func tient(k:String)->bool: return appui>=0 and cur==k and not bouge
func plaque(k:String,r:Rect2,s:String,ico:="",actif:=true,ta:=27,plein:=false)->void:
	var h:=tient(k); var e:=.965 if h else 1.0; var q:=Rect2(r.get_center()-r.size*.5*e,r.size*e); z.draw_texture_rect(T("ui/plaque_large") if r.size.x>330 else T("ui/plaque"),q,false,Color(1,1,1,1) if actif else Color(.6,.6,.6,.7)); if h or plein: z.draw_texture_rect(T("ui/plaque_large") if r.size.x>330 else T("ui/plaque"),q,false,Color(2.6,.35,.22,.85))
	var x:=q.position.x+24; if ico!="": z.draw_texture_rect(ic(ico),Rect2(Vector2(x-2,q.get_center().y-17),Vector2(34,34)),false,Color(BL if h or plein else ROUGE.lightened(.25),1.0 if actif else .4)); x+=44
	var c:=Color(BL,1.0 if actif else .45); if ico=="": txt(Vector2(q.get_center().x,q.get_center().y+ta*.34),s,ta,c,1,GRAS,.3)
	else: txt(Vector2(x,q.get_center().y+ta*.34),s,ta,c,0,GRAS,.3)
	if actif: _zone(k,r)
func fissure(a:Vector2,b:Vector2,c:Color,l:=2.0)->void:
	if a.distance_to(b)<4: return
	var n:=22; var pts:=PackedVector2Array(); var d:=b-a; var o:=d.normalized().orthogonal(); for i in n+1: pts.append(a+d*float(i)/n+o*(sin(i*2.7)*3.4+sin(i*5.1)*2.2)*(1.0 if i%n!=0 else 0.0))
	z.draw_polyline(pts,Color(c.r,c.g,c.b,c.a*.28),l*3.4,true); z.draw_polyline(pts,c,l,true)
func tete(s:String,sous:="")->void:
	z.draw_rect(Rect2(0,0,W,H),Color(.030,.022,.028,fond_a*smoothstep(0,.18,age))); txt(ga.position+Vector2(74,46),s,44,BL,0,TITRE); if sous!="": txt(Vector2(ga.end.x,ga.position.y+42),sous,25,BL,2,GRAS)
	var r:=Rect2(ga.position+Vector2(0,2),Vector2(56,56)); z.draw_texture_rect(T("ui/galet_c"),r,false,Color(2.2,.4,.3) if tient("retour") else Color.WHITE); var c:=r.get_center(); z.draw_polyline(PackedVector2Array([c+Vector2(6,-12),c+Vector2(-7,0),c+Vector2(6,12)]),BL,4.0,true); _zone("retour",r); fissure(ga.position+Vector2(74,64),Vector2(ga.position.x+74+(ga.size.x-74)*smoothstep(0,.5,age),ga.position.y+64),Color(ROUGE,.8))
func _dessine()->void:
	zones.clear(); W=Jeu.hud.W; H=Jeu.hud.H; ga=Jeu.hud.ga; 
	if has_method("_e_"+ecran): call("_e_"+ecran)
	if confirme!="": _confirme()
	if avis_t>0: var a:=minf(1,avis_t*2); txt(Vector2(W*.5,ga.end.y-14),avis,25,Color(1,.72,.62,a),1,GRAS)
func _confirme()->void:
	zones.clear(); z.draw_rect(Rect2(0,0,W,H),Color(.02,.01,.015,.78)); _zone("vide",Rect2(0,0,W,H)); var S:Dictionary={"nouvelle":["Tout recommencer ?","Ta partie actuelle sera effacée. Tes réglages restent.","Effacer et commencer"],"quitter":["Revenir au titre ?","Ta progression est sauvegardée.","Revenir au titre"]}; var q=S[confirme]
	txt(Vector2(W*.5,H*.36),q[0],44,BL,1,TITRE); txt(Vector2(W*.5,H*.36+48),q[1],25,CENDRE,1); plaque("oui",Rect2(W*.5-330,H*.54,320,78),q[2],"",true,25); plaque("non",Rect2(W*.5+10,H*.54,320,78),"Annuler","",true,25)
# --- titre
var _dg:GradientTexture2D
func _degrade()->Texture2D:
	if _dg==null: var g:=Gradient.new(); g.set_color(0,Color(.02,.008,.012,.88)); g.set_color(1,Color(.02,.008,.012,0)); g.add_point(.5,Color(.02,.008,.012,.58)); _dg=GradientTexture2D.new(); _dg.gradient=g; _dg.width=256; _dg.height=4
	return _dg
func _e_titre()->void:
	var a:=smoothstep(.2,1.6,age); var l:=T("ui/logo"); var lw:=minf(W*.44,600); var x:=ga.position.x+30; var y:=H*.10; z.draw_texture_rect(_degrade(),Rect2(0,0,W*.62,H),false)
	z.draw_texture_rect(l,Rect2(x-lw*.06,y,lw,lw*460/1300),false,Color(1,1,1,a)); txt(Vector2(x+6,y+lw*.36+18),"Le Cœur d'Obsidienne",29,Color(BL,a*.9),0,TEXTE); var by:=H*.50; var L:=[]
	if Jeu.a_partie(): L.append(["continuer","Continuer","coeur"])
	L.append(["nouvelle","Nouvelle partie","regard"]); L.append(["e:reglages","Réglages","reglages"]); L.append(["e:credits","Générique","souvenir"]); var h:=minf(74,(ga.end.y-by-10)/L.size()-8)
	for i in L.size():
		var d:=smoothstep(.7+i*.12,1.2+i*.12,age); if d<=0: continue
		z.draw_set_transform(Vector2((1-d)*-60,0)); plaque(L[i][0],Rect2(x-6,by+i*(h+8),340,h),L[i][1],L[i][2],true,28); z.draw_set_transform(Vector2.ZERO)
	if Jeu.a_partie(): txt(Vector2(x+352,by+h*.5-2),"Niveau %d"%Jeu.d.niv,23,Color(BL,a),0,GRAS); txt(Vector2(x+352,by+h*.5+24),_lieu()+"  ·  "+_duree(),20,Color(CENDRE.lightened(.35),a),0)
func _lieu()->String: return ["","La Pensée","La Prison","La Terre","Le Tribunal"][clampi(int(Jeu.d.chapitre),0,4)]
func _duree()->String: var s:=int(Jeu.d.temps); return "%d h %02d"%[s/3600,(s/60)%60] if s>=3600 else "%d min"%(s/60)
# --- pause
func _e_pause()->void:
	tete("Pause",_lieu()); var m:=Jeu.niveau is Monde and int(Jeu.d.chapitre)==3; var L:=[["retour","Reprendre","saut"],["e:pouvoirs","Pouvoirs","pouvoirs"]]; if m: L.append(["e:carte","Carte","carte"])
	L.append(["e:reglages","Réglages","reglages"]); L.append(["quitter","Revenir au titre","esquive"]); var y0:=ga.position.y+92; var h:=minf(82,(ga.end.y-y0)/L.size()-10); for i in L.size(): plaque(L[i][0],Rect2(ga.position.x+20,y0+i*(h+10),370,h),L[i][1],L[i][2])
	var x:=ga.position.x+450; var y:=y0+24; txt(Vector2(x,y),"Objectif",21,ROUGE.lightened(.2),0,GRAS,0); y=para(Vector2(x,y+34),Jeu.niveau.objectif if is_instance_valid(Jeu.niveau) and "objectif" in Jeu.niveau and Jeu.niveau.objectif!="" else "Aucun. Fais ce que tu veux.",28,ga.end.x-x-10,BL)+18
	var S:=[["Niveau",str(Jeu.d.niv)],["Essence",str(int(Jeu.d.essence))],["Vaincus",str(int(Jeu.d.tues))],["Temps",_duree()]]; if m: S+=[["Âmes ensorcelées",str(int(Jeu.d.envoutes))],["Juges tombés","%d sur 3"%Jeu.d.juges.size()],["Camps rasés","%d sur 8"%Jeu.d.camps.size()],["Failles refermées",str(maxi(Jeu.d.failles.size(),int(Jeu.d.faille_max)))],["Souvenirs","%d sur 8"%Jeu.d.souvenirs.size()],["Coffres","%d sur 24"%Jeu.d.coffres.size()]]
	fissure(Vector2(x,y-6),Vector2(ga.end.x-10,y-6),Color(CENDRE,.35),1.4); y+=30; var co:=minf((ga.end.x-x)/2,430.0); for i in S.size(): var p:=Vector2(x+(i%2)*co,y+(i/2)*44); txt(p,S[i][0],22,CENDRE,0,TEXTE,0); txt(p+Vector2(co-70,0),S[i][1],25,BL,2,GRAS,0)
# --- pouvoirs
func _e_pouvoirs()->void:
	tete("Pouvoirs"); z.draw_texture_rect(ic("souvenir"),Rect2(ga.end.x-190,ga.position.y+10,38,38),false,ROUGE.lightened(.15)); txt(Vector2(ga.end.x-144,ga.position.y+42),str(int(Jeu.d.essence)),32,BL,0,GRAS)
	var y0:=ga.position.y+88; var gw:=ga.size.x*.56; var c:=minf(gw/4,(ga.end.y-y0-34)/3.0); var i:=0; var L:=Jeu.POUVOIRS.keys()+Jeu.PASSIFS.keys()
	for k in L:
		var pv:bool=i<8; var B:Dictionary=Jeu.POUVOIRS[k] if pv else Jeu.PASSIFS[k]; var n:=int(Jeu.d.pouvoirs[k] if pv else Jeu.d.passifs[k]); var mx:=3 if pv else int(B.prix.size()); var p:=Vector2(ga.position.x+(i%4+.5)*gw/4,y0+(i/4+.5)*c+(8 if i>7 else 0)-10); var r:=c*.335*(1.09 if sel==k else 1.0)*(.95 if tient("p:"+k) else 1.0); var ok:=not pv or n>0
		z.draw_texture_rect(T("ui/galet_"+["a","b","c"][i%3]),Rect2(p-Vector2(r,r),Vector2(r,r)*2),false,Color(1,1,1,1) if ok else Color(.5,.5,.5,.55)); if sel==k: _pointe(p,r+5)
		var im:Texture2D=ic(k) if pv else ic({"force":"attaque","vie":"coeur","flux":"onde","voix":"parler"}[k]); z.draw_texture_rect(im,Rect2(p-Vector2(r,r)*.55,Vector2(r,r)*1.1),false,Color(BL if ok else CENDRE,1.0 if ok else .35)); for q in mx: z.draw_circle(p+Vector2((q-(mx-1)*.5)*15,r+10),5,ROUGE if q<n else Color(.35,.32,.33)); 
		var nom:String=B.nom; txt(p+Vector2(0,r+34),nom,18,Color(BL if ok else CENDRE,.95 if ok else .5),1,TEXTE,.4); _zone("p:"+k,Rect2(p-Vector2(gw/8-3,c*.42),Vector2(gw/4-6,c*.92))); i+=1
	var x:=ga.position.x+gw+34; var w:=ga.end.x-x; var pv2:=Jeu.POUVOIRS.has(sel); var B2:Dictionary=Jeu.POUVOIRS[sel] if pv2 else Jeu.PASSIFS[sel]; var n2:=int(Jeu.d.pouvoirs[sel] if pv2 else Jeu.d.passifs[sel]); var mx2:=3 if pv2 else int(B2.prix.size()); var y:=y0+22
	txt(Vector2(x,y),B2.nom,33,BL,0,TITRE); y+=30; txt(Vector2(x,y),("Rang %d sur %d"%[n2,mx2]) if n2>0 or not pv2 else "Pas encore éveillé",21,ROUGE.lightened(.25),0,GRAS,0); y=para(Vector2(x,y+34),B2.desc,23,w,BL)+4
	if pv2: y=para(Vector2(x,y+2),"Coûte %d énergie. Revient en %s s."%[B2.cout,str(snappedf(B2.recharge*(1.0-.12*maxi(0,n2-1)),.1)).replace(".",",")],20,w,CENDRE); if n2>0 and n2<3: y=para(Vector2(x,y),_gain(sel),20,w,OR)
	var bas:=ga.end.y-(150 if pv2 else 40)
	if pv2 and n2==0: para(Vector2(x,minf(y+20,bas-60)),{"eclats":"Donné par la Légion de Kerban.","legion":"Donné quand tu ensorcelles tes premières âmes.","temps":"Pris à Iskara, la Balance.","meteore":"Pris à Othmar, le Poids.","vrilles":"Donné par Vhorr, le symbiote."}.get(sel,"S'éveille dans la Prison."),22,w,CENDRE)
	elif n2<mx2:
		var pr:int=B2.prix[n2]; var yb:=minf(y+8,bas-84); plaque("acheter",Rect2(x-8,yb,minf(w,330),72),"Améliorer  ·  %d"%pr,"souvenir",true,26); if Jeu.d.essence<pr: txt(Vector2(x,yb+94),"Il manque %d essence."%(pr-int(Jeu.d.essence)),18,CENDRE,0,TEXTE,0)
	else: txt(Vector2(x,y+34),"Au maximum.",24,OR,0,GRAS,0)
	if pv2:
		txt(Vector2(x,ga.end.y-116),"Touche une place pour y mettre ce pouvoir" if n2>0 else "Tes quatre places",19,CENDRE,0,TEXTE,0); var g:=minf(92,w/4); 
		for s in 4:
			var q:=Vector2(x+g*(s+.5),ga.end.y-54); var rr:=40.0 if not tient("s:%d"%s) else 37.0; var e:String=Jeu.d.emplacements[s]; z.draw_texture_rect(T("ui/galet_b"),Rect2(q-Vector2(rr,rr),Vector2(rr,rr)*2),false,Color(1,1,1) if e!=sel else Color(2.4,.5,.35)); if e!="": z.draw_texture_rect(ic(e),Rect2(q-Vector2(21,21),Vector2(42,42)),false,BL)
			_zone("s:%d"%s,Rect2(q-Vector2(g*.5,42),Vector2(g,84)))
func _gain(k:String)->String: return "Rang suivant : plus fort, recharge plus courte."
func _pointe(p:Vector2,r:float)->void: for k in 3: var a:=t*.7+k*TAU/3; var u:=Vector2(cos(a),sin(a)); var o:=u.orthogonal(); z.draw_colored_polygon(PackedVector2Array([p+u*(r-7),p+u*(r+7)+o*7,p+u*(r+7)-o*7]),ROUGE)
# --- réglages
func _e_reglages()->void:
	tete("Réglages"); var r:Dictionary=Jeu.reglages; var x:=ga.position.x+30; var co:=ga.size.x*.5; var y:=ga.position.y+104; var pas:=minf(86,(ga.end.y-y)/6.0)
	var seg:=func(px:float,py:float,nom:String,L:Array)->void:
		txt(Vector2(px,py+26),nom,24,BL,0,TEXTE,0); var w:=(co-230)/L.size(); for i in L.size(): plaque("r:"+L[i][0],Rect2(px+170+i*w,py-8,w-6,54),L[i][1],"",true,21,L[i][2])
	seg.call(x,y,"Image",[["q0","Légère",r.qualite==0],["q1","Belle",r.qualite==1],["q2","Ultra",r.qualite==2]]); seg.call(x,y+pas,"Fluidité",[["i30","30 i/s",int(r.ips)==30],["i60","60 i/s",int(r.ips)==60]])
	var gl:=func(px:float,py:float,nom:String,k:String,v:float)->void:
		txt(Vector2(px,py+26),nom,24,BL,0,TEXTE,0); var q:=Rect2(px+170,py-6,co-240,48); var l:=q.size.x-20; var c:=q.position+Vector2(10,24); z.draw_line(c,c+Vector2(l,0),Color(.42,.38,.39),6); fissure(c,c+Vector2(l*v,0),ROUGE,5); var p:=c+Vector2(l*v,0); var e:=15.0 if cur!="g:"+k or appui<0 else 19.0; z.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-e*1.25),p+Vector2(e*.8,-e*.1),p+Vector2(e*.1,e*1.25),p+Vector2(-e*.8,e*.1)]),BL); zones.append(["g:"+k,q])
	gl.call(x,y+pas*2,"Caméra","sensibilite",inverse_lerp(.4,2.0,r.sensibilite)); var bas:=func(px:float,py:float,nom:String,k:String)->void:
		txt(Vector2(px,py+26),nom,24,BL,0,TEXTE,0); var v:bool=r[k]; plaque("r:"+k,Rect2(px+co-206,py-8,136,54),"Oui" if v else "Non","",true,22,v)
	bas.call(x,y+pas*3,"Inverser haut et bas","inverser"); bas.call(x,y+pas*4,"Sous-titres","soustitres"); var x2:=x+co; gl.call(x2,y,"Musique","musique",r.musique); gl.call(x2,y+pas,"Effets","effets",r.effets); gl.call(x2,y+pas*2,"Voix","voix",r.voix); bas.call(x2,y+pas*3,"Vibrations","vibration"); gl.call(x2,y+pas*4,"Luminosité","clarte",r.clarte)
	para(Vector2(x2,y+pas*5-4),"Si l'image saccade ou si le téléphone chauffe, choisis « Légère » ou 30 i/s.",20,co-70,CENDRE)
# --- carte
func _kc()->float: return (ga.end.y-ga.position.y-84)/2048.0*czoom
func _e_carte()->void:
	tete("La Terre"); var R:=Rect2(ga.position+Vector2(0,78),Vector2(ga.size.x-330,ga.size.y-78)); var k:=_kc(); var dm:=R.size/k*.5; cpos=Vector2(clampf(cpos.x,-1024+minf(dm.x,1024),1024-minf(dm.x,1024)),clampf(cpos.y,-1024+minf(dm.y,1024),1024-minf(dm.y,1024))); var c:=R.get_center(); var E:=func(x:float,y:float)->Vector2: return c+(Vector2(x,y)-cpos)*k
	z.draw_rect(R,Color(.05,.07,.08)); var tl:=(R.position-c)/k+cpos+Vector2(1024,1024); var src:=Rect2(tl/2048.0*2050,R.size/k/2048.0*2050); var full:=Rect2(0,0,2050,2050); var s2:=src.intersection(full); var ech:=R.size/src.size; z.draw_texture_rect_region(T("monde/carte"),Rect2(R.position+(s2.position-src.position)*ech,s2.size*ech),s2,Color(.92,.86,.84)); _zone("vide",R)
	var n:Monde=Jeu.niveau as Monde; if n==null: return
	var pt:=func(x:float,y:float,i:String,col:Color,g:float)->void:
		var p:Vector2=E.call(x,y); if R.grow(-g*.4).has_point(p): z.draw_circle(p,g*.62,Color(.03,.02,.03,.72)); z.draw_texture_rect(ic(i),Rect2(p-Vector2(g,g)*.5,Vector2(g,g)),false,col)
	var I:Dictionary=n.info; for i in I.camps.size(): if not Jeu.d.camps.has(i): pt.call(I.camps[i][0],I.camps[i][1],"camp",OR,24)
	for i in I.failles.size(): if n.failles_n[i].visible and int(Jeu.d.etape)>=2: pt.call(I.failles[i][0],I.failles[i][1],"faille",Color(.95,.45,1.0).lerp(BL,.35),24)
	for i in I.souvenirs.size(): if not Jeu.d.souvenirs.has(i) and Jeu.d.get("vu_s%d"%i,false): pt.call(I.souvenirs[i][0],I.souvenirs[i][1],"souvenir",ROUGE.lightened(.3),24)
	for q in n.sceaux: if not n.sceaux[q].mort and int(Jeu.d.etape)>=4: pt.call(n.sceaux[q].p.x,n.sceaux[q].p.z,"sceau",OR,26)
	for q in ["iskara","vespre","othmar"]: if not Jeu.d.juges.has(q) and int(Jeu.d.etape)>=4: pt.call(I.points[q][0],I.points[q][1],"juge",Color(1,.85,.55),34)
	pt.call(I.cite[0],I.cite[1],"cite",BL,34); var V:=n.voyages(); for v in I.villages: var a=I.villages[v]; pt.call(a[0],a[1],"village",ROUGE.lightened(.35) if int(Jeu.d.villages.get(v,0))>=8 else BL,32); var p:Vector2=E.call(a[0],a[1]); if R.has_point(p): txt(p+Vector2(0,36),v,19,BL,1,GRAS)
	if n.repere!=Vector3.INF: var p:Vector2=E.call(n.repere.x,n.repere.z); p=p.clamp(R.position+Vector2(20,20),R.end-Vector2(20,20)); _pointe(p,20+3*sin(t*4)); z.draw_circle(p,5,ROUGE)
	for i in V.size(): var p:Vector2=E.call(V[i][1].x,V[i][1].z); if R.has_point(p): _zone("v:%d"%i,Rect2(p-Vector2(26,26),Vector2(52,52))); if csel==i: _pointe(p,26)
	if is_instance_valid(Jeu.joueur): var g:Vector3=Jeu.joueur.global_position; var p:Vector2=E.call(g.x,g.z); var a=-Jeu.niveau.camr.lacet; var u:=Vector2(sin(a),-cos(a)); var o:=u.orthogonal(); if R.has_point(p): z.draw_circle(p,17,Color(0,0,0,.5)); z.draw_colored_polygon(PackedVector2Array([p+u*17,p-u*11+o*11,p-u*5,p-u*11-o*11]),BL)
	# cadre brut et volet de voyage
	for q in [[R.position,Vector2(R.end.x,R.position.y)],[Vector2(R.position.x,R.end.y),R.end],[Vector2(R.end.x,R.position.y),R.end]]: fissure(q[0],q[1],Color(CENDRE,.7),2.2)
	var x:=R.end.x+22; var w:=ga.end.x-x; var y:=R.position.y+20; txt(Vector2(x,y),"Voyage",30,BL,0,TITRE); y+=16
	if V.is_empty(): para(Vector2(x,y+22),"Visite un village ou fais tomber un Juge : tu pourras y revenir d'ici.",21,w,CENDRE)
	var h:=minf(58,(R.end.y-y-88)/maxi(1,V.size())-6); for i in V.size(): plaque("v:%d"%i,Rect2(x-6,y+i*(h+6),w+6,h),V[i][0],V[i][2],true,21,csel==i)
	if csel>=0: plaque("voyager",Rect2(x-6,R.end.y-72,w+6,70),"Y aller","vol",true,26)
	elif not V.is_empty(): para(Vector2(x,R.end.y-34),"Choisis un lieu connu.",20,w,CENDRE)
# --- générique
const GEN:=[["UMNA","t"],["Le Cœur d'Obsidienne",""],["",""],["Idée et direction","g"],["Super Essence Studio",""],["",""],["Conçu, modelé, animé et programmé avec","g"],["Godot Engine, Blender, Claude Code",""],["",""],["Voix","g"],["Voix de synthèse Qwen3-TTS (Apache 2.0)",""],["",""],["Musique et bruitages","g"],["Synthèse originale",""],["",""],["Matières et objets","g"],["Poly Haven (CC0), ambientCG (CC0)",""],["",""],["Corps et mouvements de base","g"],["Quaternius, Universal Base Characters et Animation Library (CC0)",""],["",""],["Mouvements captés","g"],["100STYLE, Mason, Starke et Komura (CC BY 4.0)",""],["CMU Graphics Lab Motion Capture Database",""],["",""],["Polices","g"],["Uncial Antiqua, Barlow, Baloo 2 (licence OFL)",""],["",""],["",""],["Aucune étoile n'a été blessée.",""],["Sauf la première.",""]]
func _e_credits()->void:
	z.draw_rect(Rect2(0,0,W,H),Color(.02,.012,.016,.9*smoothstep(0,.4,age))); var y:=H*.92-age*46
	for g in GEN:
		var ta:int={"t":80,"g":24,"":30}[g[1]]; if y>-60 and y<H+60 and g[0]!="": var a:=smoothstep(0,120,y)*smoothstep(H,H-120,y); txt(Vector2(W*.5,y),g[0],ta,Color(ROUGE.lightened(.25) if g[1]=="g" else BL,a),1,TITRE if g[1]=="t" else (GRAS if g[1]=="g" else TEXTE),.3)
		y+=ta*1.6
	_zone("retour",Rect2(0,0,W,H)); txt(Vector2(ga.end.x,ga.end.y-6),"Toucher pour fermer",20,Color(CENDRE,.7),2); if y<0: retour()
