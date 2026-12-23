class_name OndeSol extends MeshInstance3D
## Onde rasante : saute, vole ou esquive.
var t:=0.0; var R:=25.0; var d:=10.0; var au; var fait:=false; const V:=19.0
static var _m:PlaneMesh
static func partir(p:Vector3,ra:float,deg:float,a)->void:
	if _m==null: _m=PlaneMesh.new(); _m.size=Vector2(2,2); var s:=ShaderMaterial.new(); s.shader=load("res://shaders/onde_sol.gdshader"); s.set_shader_parameter("bruit",Fx.bruit); _m.material=s
	var x:=OndeSol.new(); x.mesh=_m; x.R=ra; x.d=deg; x.au=a; x.cast_shadow=0; Jeu.niveau.add_child(x); x.global_position=Vector3(p.x,Jeu.niveau.sol(p)+.35,p.z); x.scale=Vector3(ra,1,ra)
func _physics_process(dt:float)->void:
	if Jeu.temps_fige>0: return
	t+=dt; var r:=t*V; set_instance_shader_parameter("t",r/R); var j=Jeu.joueur
	if not fait and is_instance_valid(j) and j.vivant:
		var v:Vector3=j.global_position-global_position; var h:=v.y; v.y=0
		if absf(v.length()-r)<1.0 and h<1.2: fait=true; j.subir(d,v.normalized()*9+Vector3(0,6,0),au)
	if r>R: queue_free()
