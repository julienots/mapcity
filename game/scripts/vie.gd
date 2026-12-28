class_name Vie extends SkeletonModifier3D
## Couche de vie posée sur les captures, avant la cape : garde de prédateur, souffle, poids qui passe d'une jambe à l'autre,
## contre-rotation des épaules, balancier des bras, buste qui plonge à la course, tête qui suit le regard.
## Repère du squelette : +Z devant, +X gauche, +Y haut.
var leger:=false       # habitants : souffle, balancement et regard seulement
var sol:=1.0           # 1 au sol sans action en cours, 0 en vol ou pendant un coup
var vol:=0.0; var avance:=0.0; var pousse:=0.0 # en vol : 1 ; part de la vitesse de croisière ; accélération maintenue
var allure:=0.0        # 0 immobile, 1 en mouvement
var loco:=0.0          # 0 marche, 1 course, 2 sprint
var regard:=Vector2.ZERO # lacet et tangage voulus de la tête, repère du corps
var elan:=Vector3.ZERO # accélération, repère du squelette
var graine:=0.0
var _s:=0.0; var _t:=0.0; var _r:=Vector2.ZERO; var _p:=Vector2.ZERO; var _pv:=Vector2.ZERO; var _bal:=0.0; var _tic:=0.0; var _tp:=5.0; var _tc:=1.0; var _b:={}; var _doigts:=[]; var _lj:=.82; var _w:=1.0; var _m:=0.0; var _l:=0.0; var effort:=0.0
func _ready()->void: graine=randf()*50.0
func _prep(k:Skeleton3D)->void:
	for n in ["pelvis","spine_01","spine_02","spine_03","neck_01","Head","clavicle_l","clavicle_r","upperarm_l","upperarm_r","lowerarm_l","lowerarm_r","hand_l","hand_r","thigh_l","thigh_r","calf_l","calf_r","foot_l","foot_r"]: _b[n]=k.find_bone(n)
	for c in ["_l","_r"]:
		for f in ["index","middle","ring","pinky"]:
			for j in [1,2,3]: var i:=k.find_bone("%s_0%d%s"%[f,j,c]); if i>=0: _doigts.append([i,c,j,["index","middle","ring","pinky"].find(f)])
func _tourne(k:Skeleton3D,n:String,e:Vector3)->void: # rotation dans le repère du squelette, autour de l'os : x plonge, y lacet, z roulis
	var i:int=_b[n]; if i<0 or e.length_squared()<1e-8: return
	var g:=k.get_bone_global_pose(i); g.basis=Basis.from_euler(e)*g.basis; k.set_bone_global_pose(i,g)
func _coude(k:Skeleton3D,c:String,a:float)->void: # plie le coude dans son propre plan, la main monte devant
	var u:=k.get_bone_global_pose(_b["upperarm"+c]).origin; var i:int=_b["lowerarm"+c]; var g:=k.get_bone_global_pose(i); var h:=k.get_bone_global_pose(_b["hand"+c]).origin
	var d:=(h-g.origin).normalized(); var ax:=(g.origin-u).normalized().cross(d); ax=(ax+d.cross(Vector3(0,.25,1))*.35).normalized(); if ax.length()<.5: return
	g.basis=Basis(ax,a)*g.basis; k.set_bone_global_pose(i,g)
func _jambe(k:Skeleton3D,c:String,cible:Transform3D,sens:Vector3,forcer:float)->void: # deux os : le pied reste où il doit, le genou plie vers l'avant
	var it:int=_b["thigh"+c]; var ic:int=_b["calf"+c]; var ip:int=_b["foot"+c]; var gt:=k.get_bone_global_pose(it); var gc:=k.get_bone_global_pose(ic); var a0:=k.get_bone_global_pose(ip).origin
	var h:=gt.origin; var g0:=gc.origin; var l1:=h.distance_to(g0); var l2:=g0.distance_to(a0); var v:=cible.origin-h; var d:=clampf(v.length(),absf(l1-l2)+.02,(l1+l2)*.997); var n:=v.normalized()
	var pli:=(g0-h)-n*(g0-h).dot(n); pli=(pli.normalized()*minf(1.0,pli.length()/.06)+sens.normalized()*.55).lerp(sens.normalized(),forcer); pli=(pli-n*pli.dot(n)).normalized()
	var x:=(l1*l1-l2*l2+d*d)/(2.0*d); var g1:=h+n*x+pli*sqrt(maxf(0.0,l1*l1-x*x)); var q:=Quaternion((g0-h).normalized(),(g1-h).normalized())
	gt.basis=Basis(q)*gt.basis; k.set_bone_global_pose(it,gt); var bas:=h+n*d; var dc:=q*(a0-g0); var q2:=Quaternion(dc.normalized(),(bas-g1).normalized())
	k.set_bone_global_pose(ic,Transform3D(Basis(q2*q)*gc.basis,g1)); k.set_bone_global_pose(ip,Transform3D(cible.basis,bas))
func _process_modification_with_delta(dt:float)->void:
	var k:=get_skeleton(); if k==null: return
	if _b.is_empty(): _prep(k)
	dt=minf(dt,.05); _t+=dt*(1.0+.5*effort); effort=move_toward(effort,1.0 if _l>.9 and _m>.5 else 0.0,dt*(.5 if _l>.9 else .16)); var t:=_t+graine
	_w=lerpf(_w,sol,minf(1,dt*(14.0 if sol<_w else 6.0))); _m=lerpf(_m,allure,minf(1,dt*(9.0 if allure>_m else 5.0))); _l=lerpf(_l,loco,minf(1,dt*8))
	var ampl:=1.0+.9*effort; var sf:=sin(t*1.75); var so:=(sf+.28*sin(t*3.5+.6))*ampl # souffle, plus fort après l'effort
	if leger: _leger(k,dt,t,so); return
	var r:=_w*(1.0-_m); var mv:=_w*_m; var ma:=mv*clampf(1.0-_l,0,1); var sp:=mv*clampf(_l-1.0,0,1); var co:=mv*clampf(_l,0,1)
	# phase du pas lue sur les pieds : +1 pied gauche devant
	var pl:=k.get_bone_global_pose(_b.foot_l); var pr:=k.get_bone_global_pose(_b.foot_r); var ec:=clampf((pl.origin.z-pr.origin.z)/lerpf(.55,.80,co),-1.2,1.2); _s=lerpf(_s,ec*_m,minf(1,dt*22))
	_cote=lerpf(_cote,clampf((_s-_sp)/maxf(dt,.001)*.16,-1,1)*_m,minf(1,dt*12)); _sp=_s # le bassin se porte au-dessus du pied d'appui, celui qui recule
	# buste monté sur ressort : il part en retard, dépasse et revient
	var vise:=Vector2(clampf(elan.z*.011,-.30,.30),clampf(elan.x*.008,-.2,.2))*maxf(_w,_v); _pv+=((vise-_p)*95.0-_pv*9.5)*dt; _p+=_pv*dt
	_r=_r.lerp(Vector2(clampf(regard.x,-1.05,1.05),clampf(regard.y,-.45,.45)),minf(1,dt*(3.6+4.0*absf(sin(t*.31)))))
	# il change d'appui toutes les quelques secondes ; de temps en temps il roule la nuque et serre les poings
	_tc-=dt; if _tc<0: _tc=randf_range(2.6,5.2); _bal=-signf(_bal+.01)*randf_range(.55,1.0)
	_tp-=dt; if _tp<0: _tp=randf_range(7,13); _tic=1.0
	_tic=maxf(0,_tic-dt/1.9); var ti:=sin(PI*(1.0-_tic))*r if _tic>0 else 0.0; var ts:=sin(TAU*(1.0-_tic))*r if _tic>0 else 0.0; _app=lerpf(_app,_bal,minf(1,dt*1.5)); var ap:=(_app+.10*sin(t*.83))*r
	_v=lerpf(_v,vol,minf(1,dt*(12.0 if vol<_v else 5.0))); _a=lerpf(_a,avance,minf(1,dt*4)); _pu=lerpf(_pu,pousse,minf(1,dt*4))
	if _v>.01: _voler(k,t,so)
	if _w<.01: return
	# bassin
	var g:=k.get_bone_global_pose(_b.pelvis); g.origin+=Vector3(ap*.070-_cote*(.035*ma+.02*co),-.085*r-.030*ma-.050*co-.035*sp+.006*so*r,-.015*r); g.basis=Basis.from_euler(Vector3(.05*r+.05*co+.10*sp,-.20*r-_s*(.13*ma+.16*co),-ap*.075+_s*.045*mv))*g.basis; k.set_bone_global_pose(_b.pelvis,g)
	# colonne : voûtée au repos, plongeante à la course, épaules opposées au bassin
	var pen:=.17*r+.13*ma+.24*co+.24*sp; var lac:=_s*(.24*ma+.30*co+.06*sp); var ro:=ap*.075-_s*.05*mv
	_tourne(k,"spine_01",Vector3(pen*.40+_p.x*.45,lac*.35+.06*r,ro*.5+_p.y*.4)); _tourne(k,"spine_02",Vector3(pen*.34+_p.x*.35+.012*so*_w,lac*.40+.07*r+_r.x*.10*_w,ro*.4+_p.y*.3)); _tourne(k,"spine_03",Vector3(pen*.26-.030*so*_w-.05*ti,lac*.45+.05*r+_r.x*.14*_w,ro*.3))
	# tête : regard tenu malgré le buste
	var rx:=-_r.y*_w; var leve:=pen+_p.x*.8; _tourne(k,"neck_01",Vector3(-leve*.30+rx*.35+.10*r+.10*co,-lac*.55+_r.x*.26*_w-.05*r,-ro*.4+.10*ts)); _tourne(k,"Head",Vector3(-leve*.52+rx*.6+.05*ti,-lac*.55+_r.x*.38*_w-.04*r+.018*sin(t*2.3)*r,-ro*.4+.24*ts+.05*sin(t*.47)*r))
	for c in ["_l","_r"]:
		var s:=1.0 if c=="_l" else -1.0; var ph:=_s*s # >0 : pied du même côté devant, donc bras derrière
		_tourne(k,"clavicle"+c,Vector3(0,-s*(.10*r+.06*mv),s*(.045*so*_w+.09*ti-.04*r)))
		_tourne(k,"upperarm"+c,Vector3(ph*(.56*ma+.46*co+.10*sp)-(.10 if s>0 else -.06)*r+.05*sin(t*.9+s)*r+.16*co,s*.12*r,s*((.31+.03*so)*r+.15*ma+.12*co+.10*sp-.03*absf(ph)*mv)))
		_coude(k,c,(.30 if s>0 else .44)*r+.05*so*r+.35*ti+(.30-.26*ph)*ma+(.02-.10*ph)*co)
	for d in _doigts: # griffes qui s'ouvrent et se referment en vague
		var s:=1.0 if d[1]=="_l" else -1.0; var fl:float=(.13*sin(t*1.35+d[3]*.55+s)+.55*ti)*r-.14*r; var gd:=k.get_bone_global_pose(d[0]); var f:=(k.get_bone_global_pose(_b["hand"+d[1]]).basis*k.get_bone_global_rest(_b["hand"+d[1]]).basis.inverse()*Vector3(0,0,s)).normalized(); gd.basis=Basis(f,-fl*(1.0 if d[2]<3 else .7))*gd.basis; k.set_bone_global_pose(d[0],gd)
	# jambes : au repos pieds écartés, le droit en retrait ; en mouvement on garde les appuis captés, foulée un peu plus longue
	var tl:=pl; var tr:=pr; var all:=1.0+.10*ma+.10*co+.20*sp
	tl.origin.z=lerpf(tl.origin.z,tl.origin.z*all,mv); tr.origin.z=lerpf(tr.origin.z,tr.origin.z*all,mv)
	tl.origin+=Vector3(.095,0,.13)*r; tr.origin+=Vector3(-.115,0,-.19)*r; tl.basis=Basis(Vector3.UP,.16*r)*tl.basis; tr.basis=Basis(Vector3.UP,-.52*r)*tr.basis
	_jambe(k,"_l",tl,Vector3(.05+.33*r,0,1),r); _jambe(k,"_r",tr,Vector3(-.05-.75*r,0,1),r)
var _app:=0.0; var _cote:=0.0; var _v:=0.0; var _a:=0.0; var _pu:=0.0; var _sp:=0.0
func _voler(k:Skeleton3D,t:float,so:float)->void: # rien ne le porte : tout flotte, traîne et ondule
	var h:=_v*(1.0-_a); var f:=_v*_a; var b:=f*_pu; var on:=t*(2.6+1.6*_pu)
	var g:=k.get_bone_global_pose(_b.pelvis); g.origin+=Vector3(.05*sin(t*.7)*h,.075*sin(t*1.45)*h+.02*sin(on*1.3)*f,.03*sin(t*.9)*h); g.basis=Basis.from_euler(Vector3(-.05*h+.03*sin(on)*f,.14*sin(t*.5)*h,.06*sin(t*.7)*h+.05*sin(on*.6)*f))*g.basis; k.set_bone_global_pose(_b.pelvis,g)
	var j:=0
	for n in ["spine_01","spine_02","spine_03"]: _tourne(k,n,Vector3(.045*h-(.10+.05*_pu)*f+.030*sin(on-j*.7)*f+.010*so*_v+_p.x*.4,(.05*sin(t*.5-j*.5))*h+_r.x*.10*_v,.03*sin(t*.7-j*.6)*h+_p.y*.35)); j+=1
	_tourne(k,"neck_01",Vector3(.05*h-(.12+.14*_pu)*f-_r.y*.3*_v,_r.x*.26*_v,0)); _tourne(k,"Head",Vector3(.10*h-(.12+.20*_pu)*f-_r.y*.5*_v,_r.x*.36*_v,.06*sin(t*.47)*h))
	var tr:=clampf(_p.x*1.5,-.5,.6) # les jambes partent en retard quand il accélère ou freine
	_tourne(k,"thigh_l",Vector3((-.62+.12*sin(t*.9))*h+(.06+.09*sin(on*1.15))*f+tr,.12*h,.10*h+.04*f)); _tourne(k,"calf_l",Vector3((.95+.14*sin(t*.9-.9))*h+(.18+.12*sin(on*1.15-.9))*f+tr*.4,0,0)); _tourne(k,"foot_l",Vector3(.45*_v,0,0))
	_tourne(k,"thigh_r",Vector3((.10-.10*sin(t*.8+1.0))*h+(-.30+.22*_pu+.08*sin(on*1.15+2.2))*f+tr,-.16*h,-.13*h-.04*f)); _tourne(k,"calf_r",Vector3((.42+.12*sin(t*.8))*h+(.80-.50*_pu+.12*sin(on*1.15+1.3))*f+tr*.4,0,0)); _tourne(k,"foot_r",Vector3(.45*_v,0,0))
	for c in ["_l","_r"]:
		var s:=1.0 if c=="_l" else -1.0
		_tourne(k,"clavicle"+c,Vector3(0,s*.10*_v,s*.05*so*_v)); _tourne(k,"upperarm"+c,Vector3((.26+.09*sin(t*1.1+s))*h+(.42+.05*sin(on+s*1.3))*f-tr*.5,0,s*((.52+.08*sin(t*1.45-.5))*h+(.30-.10*_pu+.05*sin(on*.9+s))*f))); _coude(k,c,(.45 if s>0 else .30)*h+.18*f+.05*so*h)
func _leger(k:Skeleton3D,dt:float,t:float,so:float)->void: # gens ordinaires : ils respirent, se balancent, regardent autour d'eux
	if _m>.98 or Jeu.cam==null or Jeu.cam.global_position.distance_squared_to(k.global_position)>1600: return
	_r=_r.lerp(regard,minf(1,dt*2.5)); _tc-=dt; if _tc<0: _tc=randf_range(3,7); _bal=-signf(_bal+.01)*randf_range(.4,1.0)
	regard=Vector2(.55*sin(t*.41)*maxf(0,sin(t*.17)),.10*sin(t*.29)); _app=lerpf(_app,_bal,minf(1,dt*1.2)); var r:=_w*(1.0-_m); var a:=(_app+.12*sin(t*.9))*r; var pl:=k.get_bone_global_pose(_b.foot_l); var pr:=k.get_bone_global_pose(_b.foot_r)
	var g:=k.get_bone_global_pose(_b.pelvis); g.origin+=Vector3(a*.045,-.012*r,0); g.basis=Basis.from_euler(Vector3(0,a*.05,-a*.06))*g.basis; k.set_bone_global_pose(_b.pelvis,g)
	_tourne(k,"spine_01",Vector3(.02*r,-a*.03,a*.05)); _tourne(k,"spine_03",Vector3((.05-.016*so)*r,_r.x*.18*r,a*.02)); _tourne(k,"neck_01",Vector3(0,_r.x*.3*r,0)); _tourne(k,"Head",Vector3((-.04+.02*sin(t*.6))*r-_r.y*.5*r,_r.x*.42*r,.04*sin(t*.43)*r))
	_tourne(k,"clavicle_l",Vector3(0,0,.022*so*r)); _tourne(k,"clavicle_r",Vector3(0,0,-.022*so*r)); _jambe(k,"_l",pl,Vector3(.15,0,1),r*.7); _jambe(k,"_r",pr,Vector3(-.15,0,1),r*.7)
