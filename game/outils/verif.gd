extends SceneTree
## Compile chaque script et signale les erreurs.
func _init(): f.call_deferred()
func f():
	var ko=0
	for n in DirAccess.get_files_at("res://scripts"):
		if n.ends_with(".gd"):
			var s=ResourceLoader.load("res://scripts/"+n,"",ResourceLoader.CACHE_MODE_REUSE)
			if s==null or not s.can_instantiate(): ko+=1; print("KO ",n)
	print("VERIF ko=",ko); quit()
