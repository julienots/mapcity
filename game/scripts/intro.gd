class_name Intro extends Control
## Intro Super Essence Studio (2,35 s) puis écran de chargement propre au jeu.
signal finie
const TEXTE:=preload("res://assets/polices/texte.ttf"); const GRAS:=preload("res://assets/polices/gras.ttf"); const BL:=Color("fefefe"); const JA:=Color("fccc24")
const LORE:=["Avant la première étoile, il y avait l'Umna.","Cinq Juges. Une sentence. Cent cinquante milliards d'années.","L'obsidienne n'est pas une pierre. C'est un cri qui a refroidi.","Iskara pèse. Vespre pique. Othmar écrase. Tanhel décide.","Le Cœur bat encore, quelque part au-dessus de la prison.","Vhorr a faim depuis plus longtemps que le temps.","Sur Terre, on prie encore ceux qui t'ont condamné.","Korvane n'a jamais eu le droit de partir, lui non plus.","Un homme ensorcelé ne ment plus. Il n'a plus peur, non plus."]
var STUDIO:FontVariation; var mode:="studio"; var t:=0.0; var prog:=0.0; var prog_v:=0.0; var pret:=false; var phrase:=0; var tp:=0.0; var W:=1280.0; var H:=720.0; var mot:Texture2D; var point:Texture2D; var logo:Texture2D; var attend:=false; var sons:=0; var doux:=false
func _ready()->void:
	set_anchors_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; process_mode=PROCESS_MODE_ALWAYS; STUDIO=FontVariation.new(); STUDIO.base_font=load("res://assets/polices/studio.ttf"); STUDIO.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):800}; logo=load("res://assets/ui/logo.png"); phrase=randi()%LORE.size()
	if ResourceLoader.exists("res://assets/studio/super-essence-mot.png"): mot=load("res://assets/studio/super-essence-mot.png"); point=load("res://assets/studio/super-essence-point.png")
func studio()->void: mode="studio"; t=0; sons=0; visible=true
func charge(avec_bouton:=false)->void: mode="charge"; t=0; prog=0; prog_v=0; pret=false; attend=avec_bouton; visible=true; phrase=(phrase+1)%LORE.size(); tp=0; modulate.a=1
func _process(dt:float)->void:
	if not visible: return
	var r:=minf(dt/maxf(.05,Engine.time_scale),.05); t+=r; tp+=r; W=get_viewport_rect().size.x; H=get_viewport_rect().size.y; prog_v=lerpf(prog_v,prog,minf(1,r*7))
	if mode=="studio":
		if t>.15 and sons==0: sons=1; Son.joue("clic",0,.7)
		if t>.95 and sons==1: sons=2; Son.joue("essence",2,1.2)
		if t>2.75: mode="noir"; Jeu.d["intro_vue"]=true; finie.emit()
	if tp>4.2: tp=0; phrase=(phrase+1)%LORE.size()
	queue_redraw()
func _input(e:InputEvent)->void:
	if not visible or not (e is InputEventScreenTouch or e is InputEventKey) or not e.pressed: return
	if mode=="studio" and Jeu.d.get("intro_vue",false) and t>.3: mode="noir"; finie.emit()
	elif mode=="charge" and pret and attend and t>.3: attend=false; Son.joue("clic"); finie.emit()
func _c(p:Vector2,s:String,ta:int,c:Color,f:Font)->void: draw_string(f,p-Vector2(f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x*.5,0),s,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,c)
static func rebond(x:float)->float: x=clampf(x,0,1); return 1+2.70158*pow(x-1,3)+1.70158*pow(x-1,2)
func _draw()->void:
	draw_rect(Rect2(0,0,W,H),Color.BLACK); if mode=="noir": return
	if mode=="studio": _studio()
	else: _charge()
func _studio()->void:
	var al:=1-smoothstep(2.35,2.70,t); var k:=clampf((t-.15)/.55,0,1); var e:=lerpf(.62,1.0,rebond(k)); var c:=Vector2(W*.5,H*.48); var a:=smoothstep(0,.35,k)*al; var tp_:=(t-.72)/.55; var chute:=1.0-_bond(clampf(tp_,0,1))
	if mot:
		var w:=minf(W*.55,760); var s:=Vector2(w,w*152/720); draw_set_transform(c,0,Vector2(e,e)); draw_texture_rect(mot,Rect2(-s*.5,s),false,Color(1,1,1,a)); if t>.72: draw_texture_rect(point,Rect2(-s*.5-Vector2(0,chute*H*.5),s),false,Color(1,1,1,al))
	else:
		var ta:=int(minf(W*.092,118)); var f:Font=STUDIO; var l1:=f.get_string_size("Super",HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; var l2:=f.get_string_size("Essence",HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; var r:=ta*.085; var x:=-(l1+l2+r*2.6)*.5; var y:=ta*.32; draw_set_transform(c,0,Vector2(e,e))
		for o in [[Vector2(ta*.045,ta*.05),Color(.23,.23,.23,a),Color(.23,.23,.23,a)],[Vector2.ZERO,Color(BL,a),Color(JA,a)]]: draw_string_outline(f,Vector2(x,y)+o[0],"Super",HORIZONTAL_ALIGNMENT_LEFT,-1,ta,int(ta*.05),o[1]); draw_string(f,Vector2(x,y)+o[0],"Super",HORIZONTAL_ALIGNMENT_LEFT,-1,ta,o[1]); draw_string_outline(f,Vector2(x+l1,y)+o[0],"Essence",HORIZONTAL_ALIGNMENT_LEFT,-1,ta,int(ta*.05),o[2]); draw_string(f,Vector2(x+l1,y)+o[0],"Essence",HORIZONTAL_ALIGNMENT_LEFT,-1,ta,o[2])
		var pp:=Vector2(x+l1+l2+r*1.7,y-r*.9-chute*H*.55); if t>.72: draw_circle(pp+Vector2(ta*.045,ta*.05),r*1.12,Color(.23,.23,.23,al)); draw_circle(pp,r*1.12,Color(JA,al))
		var an:=(t-.98)/.6; if an>0 and an<1: draw_arc(Vector2(pp.x,y-r*.9),r*(1.5+an*7),0,TAU,48,Color(JA,(1-an)*.9*al),lerpf(9,1,an),true)
		var g:=(t-1.05)/.5
		if g>0 and g<1: # reflet : les lettres repassent en blanc sous la bande
			var gx:=lerpf(x-ta,-x+ta,g); var px:=x
			for q in "SuperEssence":
				var cw:=f.get_string_size(q,HORIZONTAL_ALIGNMENT_LEFT,-1,ta).x; var i:=1-smoothstep(0,ta*.75,absf(px+cw*.5-gx)); if i>.01: draw_string(f,Vector2(px,y),q,HORIZONTAL_ALIGNMENT_LEFT,-1,ta,Color(1,1,1,i*.9*al)); 
				px+=cw
	draw_set_transform(Vector2.ZERO); var sa:=smoothstep(1.1,1.5,t)*.72*al; if sa>0: var tx:="STUDIO"; var ta2:=int(minf(W*.022,27)); var pas:=ta2*1.35; for i in 6: _c(c+Vector2((i-2.5)*pas,H*.135),tx[i],ta2,Color(1,1,1,sa),GRAS)
static func _bond(x:float)->float: # rebond au sol
	if x<.3636: return 7.5625*x*x
	if x<.7272: x-=.5454; return 7.5625*x*x+.75
	if x<.909: x-=.8181; return 7.5625*x*x+.9375
	x-=.9545; return 7.5625*x*x+.984
func _charge()->void:
	var a:=smoothstep(0,.4,t); var c:=Vector2(W*.5,H*.40); for i in 5: draw_circle(c,H*(.62-.11*i),Color(.16,.012,.008,.10*a))
	var w:=minf(W*.42,560); draw_texture_rect(logo,Rect2(c-Vector2(w,w*460/1300)*.5,Vector2(w,w*460/1300)),false,Color(1,1,1,a)); var x0:=W*.5-minf(W*.30,400); var x1:=W-x0; var y:=H*.70; var n:=60; var p:=PackedVector2Array(); for i in n+1: p.append(Vector2(lerpf(x0,x1,float(i)/n),y+(sin(i*2.7)*3.2+sin(i*5.1)*2.4)*(1 if i%n!=0 else 0)))
	draw_polyline(p,Color(.30,.26,.27,a),3,true); var m:=clampi(int(prog_v*n),0,n); if m>0: var q:=p.slice(0,m+1); draw_polyline(q,Color(1,.16,.08,.30*a),11,true); draw_polyline(q,Color(1,.22,.12,a),3.6,true); draw_circle(q[-1],4.5,Color(1,.9,.84,a))
	_c(Vector2(W*.5,H*.79),LORE[phrase],24,Color(.90,.87,.83,a*smoothstep(0,.5,tp)*(1-smoothstep(3.7,4.2,tp))),TEXTE)
	if pret and attend: _c(Vector2(W*.5,H*.90),"Toucher pour jouer",30,Color(1,.96,.92,.70+.30*sin(t*3.2)),GRAS)
