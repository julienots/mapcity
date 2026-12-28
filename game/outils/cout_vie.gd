extends SceneTree
## Coût processeur de la couche de vie (vie.gd), en µs par image et par personnage : godot --headless -s outils/cout_vie.gd
func _init(): f.call_deferred()
func f():
	var P=load("res://scripts/perso.gd"); var W=Node3D.new(); root.add_child(W); var c=Camera3D.new(); W.add_child(c); c.position=Vector3(0,1,5)
	var u=P.creer("umna",1.22); W.add_child(u); u.jouer("Mo_Repos",0); var h=P.creer("civil_h1"); W.add_child(h); h.jouer("Idle",0); await create_timer(.6).timeout
	for q in [["umna repos",u,0.0,1.0,0.0],["umna sprint",u,2.0,1.0,0.0],["umna vol",u,0.0,0.0,1.0],["civil",h,0.0,1.0,0.0]]:
		var v=q[1].corps; v.loco=q[2]; v.sol=q[3]; v.vol=q[4]; v.allure=1.0 if q[2]>0 else 0.0; await create_timer(1.0).timeout
		var t0=Time.get_ticks_usec()
		for i in 500: v._process_modification_with_delta(.016)
		print("COUT ",q[0]," ",(Time.get_ticks_usec()-t0)/500.0," µs")
	quit()
