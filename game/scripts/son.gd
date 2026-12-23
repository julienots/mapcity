extends Node
## Bruitages en réserve, musique à fondu, file de voix sous-titrée.
signal sous_titre(qui:String,texte:String)
const NOMS:={"umna":"L'UMNA","coeur":"LE CŒUR","korvane":"KORVANE","iskara":"ISKARA","othmar":"OTHMAR","vespre":"VESPRE","tanhel":"TANHEL","vhorr":"VHORR","maelle":"CDT KERBAN","villageois":"UN HOMME","villageoise":"UNE FEMME","soldat":"SOLDAT"}
var p2:Array[AudioStreamPlayer]=[]; var p3:Array[AudioStreamPlayer3D]=[]; var i2:=0; var i3:=0
var mus:Array[AudioStreamPlayer]=[]; var mi:=0; var piste:=""; var vx:AudioStreamPlayer; var file:Array=[]; var cache:={}; var dernier:={}; var boucles:={}; var en_voix:=""; var cool:={}
func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS
	for i in 14: var a:=AudioStreamPlayer.new(); a.bus="Effets"; add_child(a); p2.append(a)
	for i in 22: var a:=AudioStreamPlayer3D.new(); a.bus="Effets"; a.unit_size=9.0; a.max_distance=130.0; a.attenuation_filter_cutoff_hz=9000; add_child(a); p3.append(a)
	for i in 2: var a:=AudioStreamPlayer.new(); a.bus="Musique"; add_child(a); mus.append(a)
	vx=AudioStreamPlayer.new(); vx.bus="Voix"; add_child(vx); vx.finished.connect(_fin_voix)
func flux(n:String)->AudioStream:
	if not cache.has(n): var c:="res://assets/sons/%s.ogg"%n; cache[n]=load(c) if ResourceLoader.exists(c) else null
	return cache[n]
func joue(n:String,vol:=0.0,ton:=1.0,varie:=.06)->void:
	var s:=flux(n); if s==null: return
	var t:=Time.get_ticks_msec(); if t-dernier.get(n,-999)<35: return
	dernier[n]=t; var a:=p2[i2]; i2=(i2+1)%p2.size(); a.stream=s; a.volume_db=vol; a.pitch_scale=ton*randf_range(1-varie,1+varie); a.play()
func ici(n:String,pos:Vector3,vol:=0.0,ton:=1.0,varie:=.08)->void:
	var s:=flux(n); if s==null: return
	var t:=Time.get_ticks_msec(); if t-dernier.get(n,-999)<35: return
	dernier[n]=t; var a:=p3[i3]; i3=(i3+1)%p3.size(); a.stream=s; a.global_position=pos; a.volume_db=vol; a.pitch_scale=ton*randf_range(1-varie,1+varie); a.play()
func boucle(n:String,vol:float,ton:=1.0)->void: # vol <= -60 : coupe
	var a:AudioStreamPlayer=boucles.get(n)
	if a==null:
		if vol<=-60: return
		a=AudioStreamPlayer.new(); a.bus="Effets"; var s=flux(n); if s==null: return
		s=s.duplicate(); s.loop=true; a.stream=s; a.volume_db=-60; add_child(a); boucles[n]=a
	a.volume_db=lerpf(a.volume_db,vol,.12); a.pitch_scale=ton
	if vol<=-60 and a.volume_db<-50: a.stop()
	elif not a.playing: a.play()
func couper_boucles()->void:
	for k in boucles: boucles[k].stop(); boucles[k].volume_db=-60
func musique(n:String,fondu:=2.0,vol:=0.0)->void:
	if n==piste: return
	piste=n; var va:=mus[mi]; mi=1-mi; var vi:=mus[mi]; var tw:=create_tween().set_parallel(true); tw.tween_property(va,"volume_db",-60.0,fondu); tw.chain().tween_callback(va.stop)
	if n!="":
		var s=flux("mus_"+n); if s==null: return
		s.loop=true; vi.stream=s; vi.volume_db=-50; vi.play(); create_tween().tween_property(vi,"volume_db",vol,fondu*.6)
func dire(id:String,urgent:=false)->float: # rend la durée
	if not Jeu.voix.has(id): return 0.0
	var c:="res://assets/voix/%s.ogg"%id; var s:AudioStream=load(c) if ResourceLoader.exists(c) else null; var du:float=s.get_length() if s else 1.0+Jeu.voix[id].texte.length()*.06
	if urgent: file.clear(); vx.stop(); en_voix=""
	if en_voix!="" : file.append(id); return du
	_lance(id,s,du); return du
func _lance(id:String,s:AudioStream,du:float)->void:
	en_voix=id; var v=Jeu.voix[id]; vx.bus="Echo" if v.qui in ["umna","coeur","vhorr","tanhel","othmar"] else "Voix"; sous_titre.emit(v.qui,v.texte)
	if s: vx.stream=s; vx.play()
	else: get_tree().create_timer(du).timeout.connect(_fin_voix)
func _fin_voix()->void:
	en_voix=""; sous_titre.emit("","")
	if file.size()>0: var id:String=file.pop_front(); await get_tree().create_timer(.25).timeout; if en_voix=="": dire(id)
func parfois(id:String,delai:=14.0)->void: # phrase de combat, sans se répéter
	var t:=Time.get_ticks_msec()/1000.0
	if en_voix!="" or t-cool.get("tout",-99.0)<6.0 or t-cool.get(id,-99.0)<delai: return
	cool["tout"]=t; cool[id]=t; dire(id)
func silence()->void: file.clear(); vx.stop(); en_voix=""; sous_titre.emit("","")
