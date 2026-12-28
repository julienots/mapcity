class_name Perso extends Node3D
## Corps animé. Tous les humanoïdes partagent le même squelette et la même bibliothèque d'animations.
const HANCHE_REF:=1.0
const MASQUE:={"civil_h1":true,"civil_h2":true,"civil_f1":true,"civil_f2":true,"maelle":true,"soldat":true}
static var _mats:={}
static var _lib:AnimationLibrary
var nom:=""; var racine:Node3D; var sk:Skeleton3D; var ap:AnimationPlayer; var maillages:Array[MeshInstance3D]=[]
var courante:=""; var mat_umna:ShaderMaterial; var mat_cape:ShaderMaterial; var ressorts:SpringBoneSimulator3D; var corps:Vie
static func lib()->AnimationLibrary:
	if _lib==null:
		_lib=load("res://assets/anims/anims.res")
		for x in [["Civ_Parle","Idle_Talking"],["Civ_Bras","Idle_FoldArms"],["Civ_Tel","Idle_TalkingPhone"],["Civ_Non","Idle_No"]]: if not _lib.has_animation(x[0]): _lib.add_animation(x[0],_greffe(x[1]))
	return _lib
const HUMAIN:={"Idle":"Mo_Repos","Idle_Talking":"Civ_Parle","Idle_FoldArms":"Civ_Bras","Idle_TalkingPhone":"Civ_Tel","Idle_No":"Civ_Non"} # les gens se tiennent debout, pas en garde de combat
static func _greffe(haut:String)->Animation: # jambes et bassin de la capture de mouvement, buste et bras du geste
	var b:Animation=_lib.get_animation("Mo_Repos"); var h:Animation=_lib.get_animation(haut); var o:=Animation.new(); o.length=h.length; o.loop_mode=Animation.LOOP_LINEAR
	for src in [b,h]:
		for i in src.get_track_count():
			var os:String=str(src.track_get_path(i)).get_slice(":",1); var bas:=false; for k in ["root","pelvis","spine_01","thigh","calf","foot","ball"]: if os.begins_with(k): bas=true
			if bas!=(src==b): continue
			var n:=o.add_track(src.track_get_type(i)); o.track_set_path(n,src.track_get_path(i)); var kf:float=o.length/src.length
			for q in src.track_get_key_count(i): o.track_insert_key(n,src.track_get_key_time(i,q)*kf,src.track_get_key_value(i,q),src.track_get_key_transition(i,q))
	return o
static func creer(n:String,echelle:=1.0)->Perso:
	var p:=Perso.new(); p.nom=n; p.name=n.capitalize(); p._monter(echelle); return p
static func materiau(n:String)->ShaderMaterial:
	if _mats.has(n): return _mats[n]
	var m:=ShaderMaterial.new(); var c:="res://assets/chars/"
	m.shader=load("res://shaders/perso.gdshader"); m.set_shader_parameter("bruit",load("res://assets/tex/bruit.png"))
	m.set_shader_parameter("ta",load(c+n+"_a.png")); m.set_shader_parameter("tn",load(c+n+"_n.png"))
	if MASQUE.has(n): m.set_shader_parameter("civil",true); m.set_shader_parameter("camo",n=="soldat")
	else: m.set_shader_parameter("tm",load(c+n+"_m.png"))
	_mats[n]=m; return m
func _monter(e:float)->void:
	racine=(load("res://assets/chars/%s.glb"%nom) as PackedScene).instantiate(); add_child(racine); racine.rotation.y=PI; scale=Vector3.ONE*e
	sk=racine.find_children("*","Skeleton3D",true,false)[0]
	for m in racine.find_children("*","MeshInstance3D",true,false):
		maillages.append(m); m.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
		if nom=="umna":
			if "Yeux" in m.name: m.material_override=yeux()
			elif "Cape" in m.name:
				mat_cape=ShaderMaterial.new(); mat_cape.shader=load("res://shaders/cape.gdshader"); mat_cape.set_shader_parameter("bruit",load("res://assets/tex/bruit.png")); m.material_override=mat_cape; m.extra_cull_margin=2.0
			else:
				mat_umna=ShaderMaterial.new(); mat_umna.shader=load("res://shaders/umna.gdshader"); mat_umna.set_shader_parameter("roche",load("res://assets/tex/dark_rock_02_nor_gl.jpg"))
				for k in [["tn","umna_n"],["tm","umna_m"]]: mat_umna.set_shader_parameter(k[0],load("res://assets/chars/%s.png"%k[1]))
				mat_umna.set_shader_parameter("bruit",load("res://assets/tex/bruit.png")); m.material_override=mat_umna; m.mesh=_repos(m.mesh)
		else: m.material_override=materiau(nom)
	sk.motion_scale=sk.get_bone_rest(sk.find_bone("pelvis")).origin.length()
	ap=AnimationPlayer.new(); racine.add_child(ap); ap.root_node=NodePath(".."); ap.add_animation_library("",lib()); ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	if MASQUE.has(nom): corps=Vie.new(); corps.leger=true; corps.allure=1.0; sk.add_child(corps)
	if nom=="umna": corps=Vie.new(); sk.add_child(corps); _cape() # la vie du corps d'abord, la cape suit
static var _rp:ArrayMesh
static func _repos(me:Mesh)->ArrayMesh: # position de repos gardée dans CUSTOM0 : le grain de la pierre reste collé au corps quand il bouge
	if _rp: return _rp
	var a:Array=me.surface_get_arrays(0); var f:=PackedFloat32Array(); f.resize(a[0].size()*3); var i:=0
	for v in a[0]: f[i]=v.x; f[i+1]=v.y; f[i+2]=v.z; i+=3
	a[Mesh.ARRAY_CUSTOM0]=f; _rp=ArrayMesh.new(); var fo:int=(me.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)|(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); _rp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},fo); return _rp
func _cape()->void: # cinq lés de six os, pilotés par des ressorts ; le dos et les jambes les repoussent
	var r:=SpringBoneSimulator3D.new(); ressorts=r; sk.add_child(r); r.setting_count=5
	for c in 5:
		r.set_root_bone_name(c,"cape_%d_0"%c); r.set_end_bone_name(c,"cape_%d_5"%c); r.set_extend_end_bone(c,true); r.set_end_bone_length(c,.2); r.set_radius(c,.035)
		r.set_stiffness(c,.55); r.set_drag(c,.34); r.set_gravity(c,.9); r.set_gravity_direction(c,Vector3.DOWN); r.set_enable_all_child_collisions(c,true)
	for x in [["spine_02",.17,.62,Vector3(0,.02,-.0)],["pelvis",.16,.46,Vector3(0,-.02,-.0)],["thigh_l",.105,.56,Vector3(0,.22,0)],["thigh_r",.105,.56,Vector3(0,.22,0)],["calf_l",.08,.50,Vector3(0,.2,0)],["calf_r",.08,.50,Vector3(0,.2,0)]]:
		var k:=SpringBoneCollisionCapsule3D.new(); r.add_child(k); k.radius=x[1]; k.height=x[2]; k.bone_name=x[0]; k.position_offset=x[3]
func vent(v:Vector3)->void: # force extérieure, repère monde
	if ressorts: ressorts.external_force=v
var _yx:ShaderMaterial
func yeux()->ShaderMaterial:
	_yx=ShaderMaterial.new(); _yx.shader=load("res://shaders/yeux.gdshader"); return _yx
func regard(v:float)->void: if _yx: _yx.set_shader_parameter("force",v)
func jouer(a:String,fondu:=.2,vitesse:=1.0,force:=false)->float:
	if corps and not corps.leger: corps.sol=1.0 if a=="Mo_Repos" else 0.0; corps.vol=1.0 if a=="Vol_Stat" else 0.0; corps.allure=0; corps.loco=0; corps.avance=0; corps.pousse=0; corps.elan=Vector3.ZERO; corps.regard=Vector2.ZERO # scène jouée : la posture ne s'ajoute qu'aux attentes
	if MASQUE.has(nom): a=HUMAIN.get(a,a)
	if a==courante and not force and ap.is_playing(): ap.speed_scale=vitesse; return duree(a)
	courante=a; ap.speed_scale=vitesse; if corps and corps.leger: corps.allure=0.0 if a=="Mo_Repos" or a.begins_with("Civ_") else 1.0
	if force and ap.current_animation==a: ap.stop(true)
	ap.play(a,fondu); return duree(a)/maxf(.01,vitesse)
func duree(a:String)->float: return lib().get_animation(a).length
func os_pos(n:String,dec:=Vector3.ZERO)->Vector3: return sk.global_transform*(sk.get_bone_global_pose(sk.find_bone(n))*dec)
func attache(n:String)->BoneAttachment3D:
	var b:=BoneAttachment3D.new(); b.bone_name=n; sk.add_child(b); return b
func param(k:String,v)->void:
	for m in maillages: m.set_instance_shader_parameter(k,v)
func p_umna(k:String,v)->void:
	if mat_umna: mat_umna.set_shader_parameter(k,v)
	if mat_cape and k in ["energie","symbiote","apparition","touche"]: mat_cape.set_shader_parameter(k,v)
func ombre(o:bool)->void:
	for m in maillages: m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
