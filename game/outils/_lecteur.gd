extends SkeletonModifier3D
var cb:Callable
func _process_modification_with_delta(_d:float)->void: if cb.is_valid(): cb.call()
