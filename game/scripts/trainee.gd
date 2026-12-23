class_name Trainee extends MeshInstance3D
## Ruban lumineux derrière la lame, lissé entre les images.
var im:=ImmediateMesh.new(); var pts:Array=[]; const DUREE:=.17; const N:=6
static var _m:ShaderMaterial
func _ready()->void:
	mesh=im; cast_shadow=0; custom_aabb=AABB(Vector3(-5000,-5000,-5000),Vector3(10000,10000,10000))
	if _m==null: _m=ShaderMaterial.new(); _m.shader=load("res://shaders/trainee.gdshader"); _m.set_shader_parameter("bruit",Fx.bruit)
	material_override=_m
func avancer(a:Vector3,b:Vector3,on:bool,dt:float)->void:
	for p in pts: p[2]+=dt
	while pts.size()>0 and pts[0][2]>DUREE: pts.pop_front()
	if on: pts.append([a,b,0.0])
	im.clear_surfaces(); var n:=pts.size(); if n<3: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in n-1:
		var p0=pts[maxi(0,i-1)]; var p1=pts[i]; var p2=pts[i+1]; var p3=pts[mini(n-1,i+2)]
		for k in N:
			var f:=float(k)/N; var v:float=1.0-lerpf(p1[2],p2[2],f)/DUREE; im.surface_set_uv(Vector2(v,0)); im.surface_add_vertex(p1[0].cubic_interpolate(p2[0],p0[0],p3[0],f)); im.surface_set_uv(Vector2(v,1)); im.surface_add_vertex(p1[1].cubic_interpolate(p2[1],p0[1],p3[1],f))
	im.surface_end()
