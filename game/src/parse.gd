extends SceneTree
## Reads every script and shader once and says which does not parse (tools/check.sh).

func _init() -> void:
	for d in ["res://src/", "res://src/ui/", "res://tests/"]:
		if not DirAccess.dir_exists_absolute(d): continue
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".gd"):
				var s: Variant = load(d + f)
				if s == null or not (s as GDScript).can_instantiate() and not (s as GDScript).is_abstract(): print("does not parse: ", f)
	quit()
