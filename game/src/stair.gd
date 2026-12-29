class_name Stair
extends Cave
## The Stair: the caves under Skuggaby (docs/state/north.md).

func _fill() -> void: pass
func _entered() -> void: Play.did("seen:stair")
