class_name Perso extends Node3D
## Corps animé. Tous les humanoïdes partagent le même squelette et la même bibliothèque d'animations.
const HANCHE_REF:=1.0
const MASQUE:={"civil_h1":true,"civil_h2":true,"civil_f1":true,"civil_f2":true,"maelle":true}
static var _mats:={}
static var _lib:AnimationLibrary
var nom:=""; var racine:Node3D; var sk:Skeleton3D; var ap:AnimationPlayer; var maillages:Array[MeshInstance3D]=[]
var courante:=""; var mat_umna:ShaderMaterial
static func lib()->AnimationLibrary:
	if _lib==null: _lib=load("res://assets/anims/anims.res")
	return _lib
static func creer(n:String,echelle:=1.0)->Perso:
	var p:=Perso.new(); p.nom=n; p.name=n.capitalize(); p._monter(echelle); return p
static func materiau(n:String)->ShaderMaterial:
	if _mats.has(n): return _mats[n]
	var m:=ShaderMaterial.new(); var c:="res://assets/chars/"
	m.shader=load("res://shaders/perso.gdshader"); m.set_shader_parameter("bruit",load("res://assets/tex/bruit.png"))
	m.set_shader_parameter("ta",load(c+n+"_a.png")); m.set_shader_parameter("tn",load(c+n+"_n.png"))
	if MASQUE.has(n): m.set_shader_parameter("civil",true)
	else: m.set_shader_parameter("tm",load(c+n+"_m.png"))
	_mats[n]=m; return m
func _monter(e:float)->void:
	racine=(load("res://assets/chars/%s.glb"%nom) as PackedScene).instantiate(); add_child(racine); racine.rotation.y=PI; scale=Vector3.ONE*e
	sk=racine.find_children("*","Skeleton3D",true,false)[0]
	for m in racine.find_children("*","MeshInstance3D",true,false):
		maillages.append(m); m.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
		if nom=="umna":
			if "Yeux" in m.name: m.material_override=yeux()
			else:
				mat_umna=ShaderMaterial.new(); mat_umna.shader=load("res://shaders/umna.gdshader")
				for k in [["tn","umna_n"],["tm","umna_m"]]: mat_umna.set_shader_parameter(k[0],load("res://assets/chars/%s.png"%k[1]))
				mat_umna.set_shader_parameter("bruit",load("res://assets/tex/bruit.png")); m.material_override=mat_umna
		else: m.material_override=materiau(nom)
	sk.motion_scale=sk.get_bone_rest(sk.find_bone("pelvis")).origin.length()
	ap=AnimationPlayer.new(); racine.add_child(ap); ap.root_node=NodePath(".."); ap.add_animation_library("",lib()); ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
var _yx:StandardMaterial3D
func yeux()->StandardMaterial3D:
	_yx=StandardMaterial3D.new(); _yx.albedo_color=Color.BLACK; _yx.emission_enabled=true; _yx.emission=Color(1,.97,.93); _yx.emission_energy_multiplier=5.0; return _yx
func regard(v:float)->void: if _yx: _yx.emission_energy_multiplier=v
func jouer(a:String,fondu:=.2,vitesse:=1.0,force:=false)->float:
	if a==courante and not force and ap.is_playing(): ap.speed_scale=vitesse; return duree(a)
	courante=a; ap.speed_scale=vitesse
	if force and ap.current_animation==a: ap.stop(true)
	ap.play(a,fondu); return duree(a)/maxf(.01,vitesse)
func duree(a:String)->float: return lib().get_animation(a).length
func os_pos(n:String,dec:=Vector3.ZERO)->Vector3: return sk.global_transform*(sk.get_bone_global_pose(sk.find_bone(n))*dec)
func attache(n:String)->BoneAttachment3D:
	var b:=BoneAttachment3D.new(); b.bone_name=n; sk.add_child(b); return b
func param(k:String,v)->void:
	for m in maillages: m.set_instance_shader_parameter(k,v)
func p_umna(k:String,v)->void: if mat_umna: mat_umna.set_shader_parameter(k,v)
func ombre(o:bool)->void:
	for m in maillages: m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if o else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
