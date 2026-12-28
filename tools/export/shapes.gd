extends SceneTree
## Makes Godot's own packed meshes (game/shapes/<name>.<0, 1 or far>.res) of the raw shapes tools/export/home.js wrote, and their list (game/data/home/shapes.json).
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "C:/dev/SG 3D/tools/export/shapes.gd" -- "C:/dev/SG 3D/build/raw/home" [part of parts, e.g. 0/6]

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var dir: String = a[0]
	var part := 0
	var parts := 1
	if a.size() > 1:
		part = int(a[1].get_slice("/", 0))
		parts = int(a[1].get_slice("/", 1))
	var index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/shapes.json"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shapes"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://data/home"))
	var files := {}
	var out := {}
	var names := index.keys()
	for k in names.size():
		var n: String = names[k]
		var q: Dictionary = index[n]
		var o := {"mat": q.mat, "n": q.lods.size()}
		if q.has("box"): o.box = q.box
		if q.has("land"): o.land = q.land
		if q.has("far"): o.far = 1
		out[n] = o
		if k % parts != part: continue
		for i in q.lods.size(): _save(files, dir, q.lods[i], "%s.%d" % [n, i])
		if q.has("far"): _save(files, dir, q.far, n + ".far")
	if part == 0:
		var f := FileAccess.open("res://data/home/shapes.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(out))
	print("shapes ", names.size(), " part ", part)
	quit()

func _save(files: Dictionary, dir: String, s: Dictionary, name: String) -> void:
	var fi := int(s.f)
	if not files.has(fi): files[fi] = FileAccess.open("%s/shapes_%d.bin" % [dir, fi], FileAccess.READ)
	var f: FileAccess = files[fi]
	var n := int(s.nv)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	f.seek(int(s.p))
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array()
	f.seek(int(s.n))
	a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
	f.seek(int(s.c))
	a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4)
	f.seek(int(s.i))
	a[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.ni) * 4).to_int32_array()
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, COLOUR | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	ResourceSaver.save(m, "res://shapes/" + name + ".res", ResourceSaver.FLAG_COMPRESS)
