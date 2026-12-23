class_name Vrille extends MeshInstance3D
## Tentacule du symbiote : jaillit, transperce, revient avec de la vie.
var j:Node3D; var c; var deg:=30.0; var t:=0.0; var fait:=false; var dep:=Vector3.ZERO; var fin:=Vector3.ZERO; var ph:=randf()*6.0; var im:=ImmediateMesh.new()
static var _m:ShaderMaterial
static func jaillir(jo,ci,d:float)->void:
	var v:=Vrille.new(); v.j=jo; v.c=ci; v.deg=d; Jeu.niveau.add_child(v)
func _ready()->void:
	top_level=true; mesh=im; cast_shadow=0; custom_aabb=AABB(Vector3(-5000,-5000,-5000),Vector3(10000,10000,10000))
	if _m==null: _m=ShaderMaterial.new(); _m.shader=load("res://shaders/vrille.gdshader"); _m.set_shader_parameter("bruit",Fx.bruit)
	material_override=_m; var a:=randf()*TAU; dep=Vector3(cos(a)*.25,randf_range(.9,1.7),sin(a)*.25); fin=j.centre()+Vector3(cos(a),randf_range(.1,.8),sin(a))*7
func _process(dt:float)->void:
	if not is_instance_valid(j): queue_free(); return
	t+=dt; if c!=null and is_instance_valid(c): fin=c.centre()
	var k:=smoothstep(0,.16,t)*(1-smoothstep(.42,.75,t))
	if t>.16 and not fait:
		fait=true
		if c!=null and is_instance_valid(c) and c.vivant: c.subir(deg,(j.centre()-c.centre()).normalized()*7+Vector3(0,3,0),j); Fx.impact(fin,Fx.ROUGE,1); j.vie=minf(Jeu.vie_max(),j.vie+deg*.35); Son.ici("coup",fin,-2,.8)
	if t>.8: queue_free(); return
	var a:=j.global_position+dep; var d:=(fin-a); var L:=d.length(); d=d.normalized(); var s:=d.cross(Vector3.UP).normalized(); var u:=s.cross(d); im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var pr:Array=[]
	for i in 13:
		var f:=i/12.0*k; var am:=sin(f*PI)*L*.13; var p:=a+d*L*f+s*sin(f*9+ph+t*16)*am*.7+u*(cos(f*7+ph)*am*.5+sin(f*PI)*L*.10); pr.append(p)
	for i in 12:
		for q in 5:
			for z in [[i,q],[i+1,q],[i+1,q+1],[i,q],[i+1,q+1],[i,q+1]]:
				var an:float=z[1]*TAU/5; var n:=s*cos(an)+u*sin(an); var ra:float=.13*(1-z[0]/12.0)+.012; im.surface_set_normal(n); im.surface_set_uv(Vector2(z[1]/5.0,z[0]/6.0)); im.surface_add_vertex(pr[z[0]]+n*ra)
	im.surface_end()
