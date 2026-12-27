class_name Projectile extends Node3D
## Projectiles des deux camps, en réserve. Le temps figé arrête ceux des ennemis.
const T:={
"eclat":{"r":.55,"vie":2.6,"guide":7.5,"grav":0.0,"col":Color(1,.10,.04)},
"or":{"r":.55,"vie":3.2,"guide":.9,"grav":0.0,"col":Color(1,.62,.22)},
"balle":{"r":.35,"vie":1.4,"guide":0.0,"grav":0.0,"col":Color(1,.8,.5)},
"aiguille":{"r":.6,"vie":2.4,"guide":1.6,"grav":0.0,"col":Color(1,.74,.34)},
"roquette":{"r":.8,"vie":3.4,"guide":1.5,"grav":0.0,"col":Color(1,.5,.2)},
"roc":{"r":1.8,"vie":6.0,"guide":0.0,"grav":-17.0,"col":Color(1,.6,.25)}}
static var libres:={}; static var actifs:Array=[]
var type:=""; var vel:=Vector3.ZERO; var camp:=0; var deg:=0.0; var cible:Node3D; var auteur=null; var age:=0.0; var actif:=false; var tr:Array[Vector3]=[]; var im:ImmediateMesh; var mt:MeshInstance3D; var corps:MeshInstance3D; var tour:=0.0
static func lancer(t:String,pos:Vector3,v:Vector3,c:int,d:float,ci=null,au=null)->Projectile:
	if actifs.size()>70: actifs[0]._finir()
	var p:Projectile
	if libres.get(t,[]).size()>0: p=libres[t].pop_back()
	else: p=Projectile.new(); p.type=t; Fx.rac.add_child(p); p._monter()
	p.global_position=pos; p.vel=v; p.camp=c; p.deg=d; p.cible=ci; p.auteur=au; p.age=0; p.actif=true; p.visible=true; p.tr.clear(); p.tour=randf()*6; actifs.append(p); p._oriente(); return p
static func tout_effacer()->void: for p in actifs.duplicate(): p._finir()
static var _mats:={}
static func _lum(c:Color,e:float)->StandardMaterial3D: var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color=Color(c.r*e,c.g*e,c.b*e); return m
func _monter()->void:
	var c:Color=T[type].col; corps=MeshInstance3D.new(); corps.cast_shadow=0; add_child(corps)
	match type:
		"eclat": corps.mesh=Fx.eclat_mesh(); corps.rotation.x=-PI/2; corps.scale=Vector3(1.5,2.4,1.5)
		"or","aiguille":
			var s:=SphereMesh.new(); s.radius=.09 if type=="or" else .05; s.height=1.7 if type=="or" else 2.3; s.radial_segments=6; s.rings=4; s.material=_lum(c,3.2); corps.mesh=s; corps.rotation.x=PI/2
		"balle": var s:=SphereMesh.new(); s.radius=.016; s.height=1.3; s.radial_segments=5; s.rings=3; s.material=_lum(c,4); corps.mesh=s; corps.rotation.x=PI/2
		"roquette": var s:=CapsuleMesh.new(); s.radius=.09; s.height=.8; s.radial_segments=8; s.rings=2; var m:=StandardMaterial3D.new(); m.albedo_color=Color(.2,.22,.18); s.material=m; corps.mesh=s; corps.rotation.x=PI/2
		"roc":
			var g:Node3D=(load("res://assets/decor/moon_rock_01.glb") as PackedScene).instantiate(); add_child(g); g.scale=Vector3.ONE*3.0; corps.visible=false; tour=1
	if type!="balle":
		im=ImmediateMesh.new(); mt=MeshInstance3D.new(); mt.mesh=im; mt.top_level=true; mt.cast_shadow=0; var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo=true; m.cull_mode=BaseMaterial3D.CULL_DISABLED; mt.material_override=m; mt.custom_aabb=AABB(Vector3(-5000,-5000,-5000),Vector3(10000,10000,10000)); add_child(mt)
func _oriente()->void:
	if vel.length()>.1: basis=Basis.looking_at(vel.normalized(),Vector3.UP if absf(vel.normalized().y)<.98 else Vector3.RIGHT)
func _finir()->void:
	if not actif: return
	actif=false; visible=false; actifs.erase(self); auteur=null; cible=null; if im: im.clear_surfaces()
	if not libres.has(type): libres[type]=[]
	libres[type].append(self)
func _physics_process(dt:float)->void:
	if not actif: return
	if Jeu.temps_fige>0 and camp!=0: return
	age+=dt; var K=T[type]
	if age>K.vie: _finir(); return
	if K.guide>0 and is_instance_valid(cible) and cible.vivant and age>.12:
		var v:Vector3=(cible.centre()-global_position).normalized()*vel.length(); vel=vel.slerp(v,minf(1,dt*K.guide*(1.0 if camp==0 else clampf(1.6-age,0,1)))) if vel.normalized().dot(v.normalized())>-.98 else vel.lerp(v,dt*K.guide)
	vel.y+=K.grav*dt; var a:=global_position; var b:=a+vel*dt; _oriente()
	if type=="roc": rotation.x=age*3.0
	# êtres
	var touche=null
	if camp!=0:
		var j=Jeu.joueur
		if is_instance_valid(j) and j.vivant and _pres(a,b,j.centre())<K.r+.6: touche=j
	if touche==null:
		for e in Jeu.etres:
			if not e.vivant or e.camp==camp or (e.camp==2 and camp==0) or e==auteur: continue
			if e.global_position.distance_squared_to(b)>400: continue
			if _pres(a,b,e.centre())<K.r+e.rayon: touche=e; break
	if touche: global_position=b; _impact(touche); return
	var s:float=Jeu.niveau.sol(b) if is_instance_valid(Jeu.niveau) else -99.0
	if b.y<s: global_position=Vector3(b.x,s,b.z); _impact(null); return
	if type!="balle" or Engine.get_physics_frames()%2==0:
		var q:=PhysicsRayQueryParameters3D.create(a,b,1); var h:=get_world_3d().direct_space_state.intersect_ray(q)
		if h: global_position=h.position; _impact(null); return
	global_position=b; _trainee()
func _pres(a:Vector3,b:Vector3,p:Vector3)->float: return Geometry3D.get_closest_point_to_segment(p,a,b).distance_to(p)
func _impact(e)->void:
	var c:Color=T[type].col; var p:=global_position
	match type:
		"roc":
			Fx.explosion(p,5,c); _zone(p,5.5)
		"roquette": Fx.explosion(p,4,c); _zone(p,4.5)
		"balle":
			if e: e.subir(deg,vel.normalized()*.4,auteur,true)
			Fx.etincelles(p,Color(1,.42,.12),.35)
		_:
			if e: e.subir(deg,vel.normalized()*4.0,auteur,type!="aiguille")
			elif camp==0: Jeu.niveau.frapper(p,1.2,deg)
			Fx.impact(p,c,.8); Son.ici("eclat",p,-5,.8)
	_finir()
func _zone(p:Vector3,r:float)->void:
	var j=Jeu.joueur
	if camp!=0 and j.vivant and j.centre().distance_to(p)<r+.6: j.subir(deg,(j.centre()-p).normalized()*9+Vector3(0,4,0),auteur)
	for e in Jeu.proches(p,r+2,camp): if e.camp!=2 and e.centre().distance_to(p)<r+e.rayon: e.subir(deg,(e.centre()-p).normalized()*8,auteur)
func _trainee()->void:
	if im==null: return
	tr.append(global_position); if tr.size()>9: tr.pop_front()
	im.clear_surfaces(); if tr.size()<3 or not is_instance_valid(Jeu.cam): return
	var c:Color=T[type].col; var l:=.10 if type!="roc" else .8; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in tr.size():
		var d:=(tr[mini(i+1,tr.size()-1)]-tr[maxi(i-1,0)]).normalized(); var w:=d.cross(Jeu.cam.global_position-tr[i]).normalized()*l*float(i)/tr.size(); var k:=float(i)/tr.size(); im.surface_set_color(Color(c.r*2.2,c.g*2.2,c.b*2.2,k*.7)); im.surface_add_vertex(tr[i]+w); im.surface_set_color(Color(c.r*2.2,c.g*2.2,c.b*2.2,k*.7)); im.surface_add_vertex(tr[i]-w)
	im.surface_end()
