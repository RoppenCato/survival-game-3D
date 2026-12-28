extends SceneTree
## Puts every leaf's own middle beside its corners (Brush.whole) in the near shape of each low plant, so that nothing of it is worked out while the game starts.
## Run after shapes.gd; what has it already is left alone:
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "C:/dev/SG 3D/tools/export/leaves.gd"

func _init() -> void:
	var brush: GDScript = load("res://src/brush.gd")
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/home/shapes.json"))
	var n := 0
	for name: String in list:
		var s: Dictionary = list[name]
		if s.mat != "plant" and (s.mat != "fir" or s.has("far")) or name.begins_with("elm"): continue
		var f := "res://shapes/%s.0.res" % name
		var m: ArrayMesh = load(f)
		if m.surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM1: continue
		ResourceSaver.save(brush.whole(m), f, ResourceSaver.FLAG_COMPRESS)
		n += 1
	print("leaves ", n)
	quit()
