class_name Colonne extends MeshInstance3D
## Colonne de lumière qui tombe et s'éteint.
var t:=0.0; var r:=2.0; var du:=.55
static var _m:CylinderMesh
static func jaillir(p:Vector3,ra:float,c:=Fx.OR,d:=.55)->void:
	if _m==null: _m=CylinderMesh.new(); _m.top_radius=1; _m.bottom_radius=1; _m.height=1; _m.radial_segments=20; _m.rings=10; _m.cap_top=false; _m.cap_bottom=false; _m.material=Fx._sm("rayon")
	var x:=Colonne.new(); x.mesh=_m; x.r=ra; x.du=d; x.cast_shadow=0; Jeu.niveau.add_child(x); x.global_position=p+Vector3(0,30,0); x.scale=Vector3(ra,60,ra); x.set_instance_shader_parameter("teinte",c); Fx.lumiere(p+Vector3(0,2,0),c,7,ra*4,.4)
func _process(dt:float)->void: t+=dt; var k:=t/du; var e:=r*(1.0-k*k); scale=Vector3(maxf(.02,e),60,maxf(.02,e)); set_instance_shader_parameter("force",1.4*(1-k)); if k>=1: queue_free()
