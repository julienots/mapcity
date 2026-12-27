extends SceneTree
## Construit anims.res (bibliothèque commune) et les maillages de bâtiments pré-fracturés.
const DIMS=[Vector2(18,18),Vector2(19,18),Vector2(18,20),Vector2(20,20),Vector2(16,20),Vector2(20,18)]
const TUILE=[18.0,19.0,19.0,30.0,26.0,34.0]
const ETAGES=[5,7,9,12,16,21]
func _init():
	var quoi=OS.get_cmdline_user_args()
	if quoi.is_empty() or "anims" in quoi: anims()
	if quoi.is_empty() or "bat" in quoi: batiments()
	quit()
func anims():
	var lib=AnimationLibrary.new(); var infos={}
	for f in ["ual1","ual2","perso_anims","mocap"]:
		var s=load("res://outils/src/%s.glb"%f).instantiate(); var ap:AnimationPlayer=s.find_children("*","AnimationPlayer",true,false)[0]
		var sk:Skeleton3D=s.find_children("*","Skeleton3D",true,false)[0]
		var repos=sk.get_bone_rest(sk.find_bone("pelvis")).origin
		for n in ap.get_animation_list():
			if n in ["A_TPose","RESET"]: continue
			var a:Animation=ap.get_animation(n).duplicate(true)
			for i in range(a.get_track_count()-1,-1,-1):
				var p=a.track_get_path(i); var os=String(p.get_concatenated_subnames()); var t=a.track_get_type(i)
				var garder= t==Animation.TYPE_ROTATION_3D or (t==Animation.TYPE_POSITION_3D and os=="pelvis")
				if os=="root" or "leaf" in os: garder=false
				if not garder: a.remove_track(i); continue
				a.track_set_path(i,NodePath("Armature/Skeleton3D:"+os))
				if t==Animation.TYPE_POSITION_3D:   # stocké pour une hanche de 1 m : motion_scale remet à l'échelle
					for k in a.track_get_key_count(i): a.track_set_key_value(i,k,a.track_get_key_value(i,k)/repos.length())
			a.loop_mode=Animation.LOOP_LINEAR if (a.loop_mode==Animation.LOOP_LINEAR or n in ["Vol_Stat","Vol_Avant","Vol_Boost","Crucifie","Puissance","Genoux","Hante","Juge_Flotte","Mo_Repos","Mo_Marche","Mo_Course","Mo_Sprint"]) else Animation.LOOP_NONE
			a.compress()
			lib.add_animation(n,a); infos[n]=snappedf(a.length,.01)
		s.free()
	ResourceSaver.save(lib,"res://assets/anims/anims.res",ResourceSaver.FLAG_COMPRESS); print(infos)
func batiments():
	for t in 6:
		for e in ETAGES:
			var d=DIMS[t]; var h=e*3.2; var m=fracture(d.x,d.y,h,TUILE[t],t*100+e); ResourceSaver.save(m,"res://assets/batiments/b%d_%d.res"%[t,e],ResourceSaver.FLAG_COMPRESS)
			ResourceSaver.save(boite(d.x,d.y,h,TUILE[t]),"res://assets/batiments/l%d_%d.res"%[t,e],ResourceSaver.FLAG_COMPRESS)
	print("batiments ok ",load("res://assets/batiments/b0_21.res").surface_get_array_len(0))
var V:PackedVector3Array;var N:PackedVector3Array;var U:PackedVector2Array;var C:PackedFloat32Array;var K:PackedColorArray;var T4:PackedFloat32Array
func quad(a,b,c,d,n,uv:Array,centre,kind,rnd,tan):
	for q in [[a,uv[0]],[b,uv[1]],[c,uv[2]],[a,uv[0]],[c,uv[2]],[d,uv[3]]]:
		V.append(q[0]);N.append(n);U.append(q[1]);C.append_array([centre.x,centre.y,centre.z,rnd]);K.append(Color(kind,0,0,1));T4.append_array([tan.x,tan.y,tan.z,1.0])
func vider(): V=[];N=[];U=[];C=[];K=[];T4=[]
func finir()->ArrayMesh:
	var a=[];a.resize(Mesh.ARRAY_MAX);a[Mesh.ARRAY_VERTEX]=V;a[Mesh.ARRAY_NORMAL]=N;a[Mesh.ARRAY_TEX_UV]=U;a[Mesh.ARRAY_CUSTOM0]=C;a[Mesh.ARRAY_COLOR]=K;a[Mesh.ARRAY_TANGENT]=T4
	var s=SurfaceTool.new(); s.create_from_arrays(a); 
	var m=ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var s2=SurfaceTool.new(); s2.create_from(m,0); s2.index(); return s2.commit(null,Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
## kind (COLOR.r) : 0 façade, .5 béton intérieur, 1 toit
func boite(w,d,h,tu)->ArrayMesh:
	vider(); var z=Vector3(0,h*.5,0)
	for s in 4:
		var L=w if s%2==0 else d; var D=d if s%2==0 else w; var ax=Vector3(1,0,0).rotated(Vector3.UP,s*PI/2); var n=Vector3(0,0,1).rotated(Vector3.UP,s*PI/2)
		var p=n*D/2; var u0=s*.37; quad(p-ax*L/2,p-ax*L/2+Vector3(0,h,0),p+ax*L/2+Vector3(0,h,0),p+ax*L/2,n,[Vector2(u0,h/tu),Vector2(u0,0),Vector2(u0+L/tu,0),Vector2(u0+L/tu,h/tu)],z,0.0,0.,ax)
	quad(Vector3(-w/2,h,d/2),Vector3(-w/2,h,-d/2),Vector3(w/2,h,-d/2),Vector3(w/2,h,d/2),Vector3.UP,[Vector2(0,0),Vector2(0,3),Vector2(3,3),Vector2(3,0)],z,1.0,0.,Vector3.RIGHT)
	return finir()
func fracture(w,d,h,tu,seed)->ArrayMesh:
	vider(); var r=RandomNumberGenerator.new(); r.seed=seed; var ny=int(round(h/4.4)); var ep=.9
	var grilles=[]
	for s in 4:
		var L=w if s%2==0 else d; var D=d if s%2==0 else w; var nx=4; var ax=Vector3(1,0,0).rotated(Vector3.UP,s*PI/2); var n=Vector3(0,0,1).rotated(Vector3.UP,s*PI/2); var g=[]
		for j in ny+1:
			var li=[]
			for i in nx+1:
				var jx=r.randf_range(-.85,.85) if i>0 and i<nx else 0.0; var jy=r.randf_range(-1.2,1.2) if j>0 and j<ny else 0.0
				li.append(Vector2(clampf(i*L/nx+jx,0,L),j*h/ny+jy))
			g.append(li)
		for j in ny:
			for i in nx:
				var q=[g[j][i],g[j+1][i],g[j+1][i+1],g[j][i+1]]; var P=[];var B=[];var uv=[];var c=Vector3.ZERO; var u0=s*.37
				for k in q:
					var p=n*D/2+ax*(k.x-L/2)+Vector3(0,k.y,0); P.append(p); B.append(p-n*ep-ax*(k.x-L/2)*.02); uv.append(Vector2(u0+k.x/tu,(h-k.y)/tu)); c+=p-n*ep*.5
				c/=4; var rn=r.randf(); quad(P[0],P[1],P[2],P[3],n,uv,c,0.0,rn,ax)
				var iuv=[Vector2(0,0),Vector2(0,1),Vector2(1,1),Vector2(1,0)]; quad(B[3],B[2],B[1],B[0],-n,iuv,c,.5,rn,-ax)
				for e in 4:
					var f=(e+1)%4; var nn=((P[f]-P[e]).cross(n)).normalized(); quad(P[e],B[e],B[f],P[f],-nn,[Vector2(0,0),Vector2(.2,0),Vector2(.2,1),Vector2(0,1)],c,.5,rn,n)
	# planchers et toit brisés
	var niv=[h-.02]; var y=h*.5
	niv.append(y)
	for k in niv.size():
		var yy=niv[k]; var m=4
		var g2=[]
		for j in m+1:
			var li=[]
			for i in m+1: li.append(Vector2(-w/2+i*w/m+(r.randf_range(-.8,.8) if i>0 and i<m else 0.0),-d/2+j*d/m+(r.randf_range(-.8,.8) if j>0 and j<m else 0.0)))
			g2.append(li)
		for j in m:
			for i in m:
				var q=[g2[j+1][i],g2[j][i],g2[j][i+1],g2[j+1][i+1]]; var P=[];var B=[];var c=Vector3.ZERO;var uv=[]
				for a in q: P.append(Vector3(a.x,yy,a.y));B.append(Vector3(a.x,yy-.7,a.y));c+=Vector3(a.x,yy-.35,a.y);uv.append(a/6.0)
				c/=4; var rn=r.randf(); quad(P[0],P[1],P[2],P[3],Vector3.UP,uv,c,1.0 if k==0 else .5,rn,Vector3.RIGHT); quad(B[3],B[2],B[1],B[0],Vector3.DOWN,uv,c,.5,rn,Vector3.RIGHT)
	# acrotère et édicules : silhouette moins cubique
	for s in 4:
		var L=(w if s%2==0 else d)+.5; var D=(d if s%2==0 else w)+.5; var ax=Vector3(1,0,0).rotated(Vector3.UP,s*PI/2); var n=Vector3(0,0,1).rotated(Vector3.UP,s*PI/2); var c=n*D/2+Vector3(0,h+.3,0)
		boite3(c-n*.3,ax*L/2,Vector3(0,.75,0),n*.3,1.0,r.randf())
	for k in 3+r.randi()%3: boite3(Vector3(r.randf_range(-w*.3,w*.3),h+1.0,r.randf_range(-d*.3,d*.3)),Vector3(r.randf_range(.8,2.4),0,0),Vector3(0,r.randf_range(.8,2.2),0),Vector3(0,0,r.randf_range(.8,2.0)),1.0,r.randf())
	if h>45: boite3(Vector3(1,h+7,1),Vector3(.12,0,0),Vector3(0,7,0),Vector3(0,0,.12),1.0,.5)
	return finir()
func boite3(c,x,y,z,kind,rn):
	for f in [[x,y,z],[-x,y,-z],[z,y,-x],[-z,y,x]]:
		var a=f[0];var n=f[2]; quad(c-a-y+n,c-a+y+n,c+a+y+n,c+a-y+n,n.normalized(),[Vector2(0,.3),Vector2(0,0),Vector2(.6,0),Vector2(.6,.3)],c,kind,rn,a.normalized())
	quad(c-x+y+z,c-x+y-z,c+x+y-z,c+x+y+z,Vector3.UP,[Vector2(0,0),Vector2(0,.5),Vector2(.5,.5),Vector2(.5,0)],c,kind,rn,Vector3.RIGHT)
