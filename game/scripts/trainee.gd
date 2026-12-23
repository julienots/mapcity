class_name Trainee extends MeshInstance3D
## Ruban lumineux derrière la lame.
var im:=ImmediateMesh.new(); var pts:Array=[]; const DUREE:=.20
func _ready()->void:
	mesh=im; cast_shadow=0; var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo=true; m.cull_mode=BaseMaterial3D.CULL_DISABLED; m.no_depth_test=false; material_override=m; custom_aabb=AABB(Vector3(-5000,-5000,-5000),Vector3(10000,10000,10000))
func avancer(a:Vector3,b:Vector3,on:bool,dt:float)->void:
	for p in pts: p[2]+=dt
	while pts.size()>0 and pts[0][2]>DUREE: pts.pop_front()
	if on: pts.append([a,b,0.0])
	im.clear_surfaces(); if pts.size()<2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in pts: var k:float=1.0-p[2]/DUREE; im.surface_set_color(Color(3.2*k,.35*k,.12*k,k*.75)); im.surface_add_vertex(p[0]); im.surface_set_color(Color(1.2*k,.05*k,.02*k,k*.1)); im.surface_add_vertex(p[1])
	im.surface_end()
