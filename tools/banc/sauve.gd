extends SceneTree
func _init(): f.call_deferred()
func f():
	var J=root.get_node("Jeu"); J.neuf(); var a=OS.get_cmdline_user_args(); for c in a: var k=c.get_slice("=",0); J.d[k]=JSON.parse_string(c.substr(k.length()+1))
	J.sauver(); print("sauvé ch ",J.d.chapitre); quit()
