extends Node
## État global : progression, sauvegarde, réglages, registre des êtres vivants.
signal essence_change
signal niveau_gagne(n:int)
signal message(titre:String,texte:String,duree:float)
signal quete_change
const VERSION:=1
const FICHIER:="user://umna.sav"
const SECOURS:="user://umna.bak"
const POUVOIRS:={
"regard":{"nom":"Regard blanc","desc":"Un rayon sort des yeux et coupe tout ce qu'il touche. Se garde appuyé.","cout":9.0,"recharge":0.4,"prix":[0,140,420],"icone":0},
"singularite":{"nom":"Singularité","desc":"Ouvre un trou noir qui aspire puis écrase.","cout":34.0,"recharge":7.0,"prix":[0,180,520],"icone":1},
"eclats":{"nom":"Éclats","desc":"Une volée d'éclats d'obsidienne qui cherchent leur cible.","cout":20.0,"recharge":2.6,"prix":[120,220,560],"icone":2},
"onde":{"nom":"Onde de choc","desc":"Tout ce qui est debout autour de toi ne l'est plus.","cout":26.0,"recharge":4.0,"prix":[0,200,540],"icone":3},
"meteore":{"nom":"Météore","desc":"Appelle une pierre du ciel. Rase un immeuble.","cout":48.0,"recharge":11.0,"prix":[260,480,900],"icone":4},
"temps":{"nom":"Arrêt du temps","desc":"Le monde se fige. Pas toi.","cout":44.0,"recharge":15.0,"prix":[300,520,980],"icone":5},
"vrilles":{"nom":"Vrilles de Vhorr","desc":"Le symbiote jaillit, transperce et te rend la vie.","cout":28.0,"recharge":5.0,"prix":[0,420,980],"icone":6},
"legion":{"nom":"Appel des fidèles","desc":"Tes envoûtés surgissent autour de toi et chargent.","cout":38.0,"recharge":18.0,"prix":[220,460,860],"icone":7}}
const PASSIFS:={
"force":{"nom":"Poing de pierre","desc":"+18 % de dégâts au corps à corps par rang.","prix":[90,210,430,800]},
"vie":{"nom":"Cœur dense","desc":"+30 vie par rang.","prix":[90,210,430,800]},
"flux":{"nom":"Flux","desc":"L'énergie revient 20 % plus vite par rang.","prix":[90,210,430,800]},
"voix":{"nom":"Voix de l'Umna","desc":"+3 fidèles à tes côtés par rang, ensorcellement plus rapide.","prix":[120,280,560]}}
var d:={}; var reglages:={"qualite":1,"clarte":.5,"sensibilite":1.0,"musique":.8,"effets":1.0,"voix":1.0,"vibration":true,"soustitres":true,"inverser":false,"ips":60}
var etres:Array=[]; var joueur:Node3D; var niveau:Node; var hud:Node; var cam:Camera3D
var temps_fige:=0.0; var en_cine:=false; var pause_jeu:=false
var voix:={}
func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS; voix=JSON.parse_string(FileAccess.get_file_as_string("res://data/voix.json")); neuf(); charger(); appliquer_reglages()
func neuf()->void:
	d={"version":VERSION,"chapitre":0,"essence":0,"xp":0,"niv":1,"pouvoirs":{"regard":0,"singularite":0,"eclats":0,"onde":0,"meteore":0,"temps":0,"vrilles":0,"legion":0},"passifs":{"force":0,"vie":0,"flux":0,"voix":0},"emplacements":["","","",""],"coeur":false,"symbiote":false,
	"etape":0,"sceaux":[],"camps":[],"failles":[],"souvenirs":[],"coffres":[],"villages":{},"juges":[],"envoutes":0,"fideles":[],"detruits":[],"heure":.36,"pos":[],"fin":"","temps":0.0,"tues":0,"faille_max":0,"intro_vue":d.get("intro_vue",false),"film_vu":d.get("film_vu",false)}
func a_partie()->bool: return d.chapitre>0
func sauver()->void:
	d["reglages"]=reglages
	if joueur and is_instance_valid(joueur) and d.chapitre==3 and joueur.is_inside_tree() and not en_cine: d.pos=[joueur.global_position.x,joueur.global_position.y,joueur.global_position.z]
	var t:=JSON.stringify(d); var f:=FileAccess.open(FICHIER+".tmp",FileAccess.WRITE)
	if f==null: return
	f.store_line(t.sha256_text()); f.store_string(t); f.close()
	var dir:=DirAccess.open("user://")
	if FileAccess.file_exists(FICHIER) and _lire(FICHIER)!=null: dir.copy(FICHIER,SECOURS)
	dir.rename(FICHIER+".tmp",FICHIER)
func _lire(p:String):
	if not FileAccess.file_exists(p): return null
	var f:=FileAccess.open(p,FileAccess.READ); if f==null: return null
	var s:=f.get_line(); var t:=f.get_as_text(); f.close(); var i:=t.find("{")
	if i>0: t=t.substr(i)
	if t.sha256_text()!=s: return null
	var j=JSON.parse_string(t); return j if j is Dictionary and j.has("version") else null
func charger()->void:
	var j=_lire(FICHIER)
	if j==null: j=_lire(SECOURS)
	if j==null: return
	for k in j: # fusion : une ancienne sauvegarde ne casse pas une nouvelle version
		if j[k] is Dictionary and d.has(k) and d[k] is Dictionary: d[k].merge(j[k],true)
		else: d[k]=j[k]
	if d.has("reglages"): reglages.merge(d.reglages,true)
	for k in ["chapitre","essence","xp","niv","etape","envoutes","tues","faille_max"]: d[k]=int(d[k])
	for k in d.pouvoirs: d.pouvoirs[k]=int(d.pouvoirs[k])
	for k in d.passifs: d.passifs[k]=int(d.passifs[k])
func appliquer_reglages()->void:
	for k in [["Musique","musique",-6.0],["Effets","effets",-2.0],["Voix","voix",2.0]]:
		var i:=AudioServer.get_bus_index(k[0]); if i>=0: AudioServer.set_bus_volume_db(i,k[2]+linear_to_db(maxf(.0001,reglages[k[1]]))); AudioServer.set_bus_mute(i,reglages[k[1]]<.01)
	Engine.max_fps=int(reglages.ips); var v:=get_viewport(); var q:=int(reglages.qualite)
	v.scaling_3d_scale=[.6,.77,1.0][q]; v.msaa_3d=Viewport.MSAA_DISABLED; v.screen_space_aa=[Viewport.SCREEN_SPACE_AA_DISABLED,Viewport.SCREEN_SPACE_AA_SMAA,Viewport.SCREEN_SPACE_AA_SMAA][q]; # pas de MSAA : le moteur mobile rend alors une profondeur vide (ombres de contact, brume)
	v.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR
	RenderingServer.directional_shadow_atlas_set_size([1024,2048,2048][q],true)
	if niveau and is_instance_valid(niveau) and niveau.has_method("qualite"): niveau.qualite(q)
# --- progression
func gagner(n:int)->void:
	d.essence+=n; d.xp+=n; essence_change.emit()
	while d.xp>=palier(d.niv): d.xp-=palier(d.niv); d.niv+=1; niveau_gagne.emit(d.niv)
func palier(n:int)->int: return int(90+55*n+7*n*n)
func rang(p:String)->int: return int(d.pouvoirs[p])
func debloquer(p:String)->void:
	if rang(p)>0: return
	d.pouvoirs[p]=1
	for i in 4:
		if d.emplacements[i]=="": d.emplacements[i]=p; break
	message.emit(POUVOIRS[p].nom,POUVOIRS[p].desc,5.0); quete_change.emit()
func vie_max()->float: return 120.0+30.0*d.passifs.vie+8.0*(d.niv-1)+(60.0 if d.coeur else 0.0)+(80.0 if d.symbiote else 0.0)
func energie_max()->float: return 100.0+3.0*(d.niv-1)+(30.0 if d.coeur else 0.0)
func force()->float: return (1.0+.18*d.passifs.force)*(1.0+.045*(d.niv-1))*(1.25 if d.coeur else 1.0)*(1.25 if d.symbiote else 1.0)
func fideles_max()->int: return 5+3*int(d.passifs.voix)
# --- registre
func proches(pos:Vector3,r:float,camp_exclu:=-1)->Array:
	var o:=[]; var r2:=r*r
	for e in etres:
		if e.vivant and e.camp!=camp_exclu and e.global_position.distance_squared_to(pos)<r2: o.append(e)
	return o
func cible(pos:Vector3,avant:Vector3,r:float,camp_exclu:=0)->Node3D:
	var b=null; var bs:=INF
	for e in etres:
		if not e.vivant or e.camp==camp_exclu or e.camp==2: continue
		var v:Vector3=e.centre()-pos; var dist:=v.length(); if dist>r: continue
		var s:=dist*(1.6-avant.dot(v/maxf(dist,.01)))
		if s<bs: bs=s; b=e
	return b
func vibrer(ms:int)->void: if reglages.vibration: Input.vibrate_handheld(ms)
func _notification(w:int)->void:
	if w==NOTIFICATION_APPLICATION_PAUSED or w==NOTIFICATION_WM_CLOSE_REQUEST or w==NOTIFICATION_APPLICATION_FOCUS_OUT:
		if d.has("chapitre") and d.chapitre>0 and is_inside_tree(): sauver()
