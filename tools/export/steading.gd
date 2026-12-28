extends SceneTree
## Packs what tools/export/steading.js wrote, house by house: game/shapes/steading.burnt.<house>.0.res as the raid left it, steading.<house>.0.res as Arnor has mended it
## (a thatched one's further shape is .1.res, what throws its shadow steading.shade.0.res), and game/data/home/steading.json.
##   sh tools/export/steading.sh

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
const FILES := {"steading.hall.far": "steading.hall.1", "steading.hut.far": "steading.hut.1", "steading.burnt.hut.far": "steading.burnt.hut.1", "steading.hall.shade": "steading.shade.0"}

func _init() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/steading.json"))
	var f := FileAccess.open(dir + "/shapes.bin", FileAccess.READ)
	for n: String in J.shapes:
		var s: Dictionary = J.shapes[n]
		var count := int(s.nv)
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		f.seek(int(s.p))
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(count * 12).to_vector3_array()
		f.seek(int(s.n))
		a[Mesh.ARRAY_NORMAL] = f.get_buffer(count * 12).to_vector3_array()
		f.seek(int(s.c))
		a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(count * 4)
		f.seek(int(s.i))
		a[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.ni) * 4).to_int32_array()
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, COLOUR | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		ResourceSaver.save(m, "res://shapes/%s.res" % FILES.get(n, n + ".0"), ResourceSaver.FLAG_COMPRESS)
		print("steading: ", n, " ", count, " points")
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/home/shapes.json"))   # the steading all in one, as home.js once wrote it
	if list.erase("steading.0"): FileAccess.open("res://data/home/shapes.json", FileAccess.WRITE).store_string(JSON.stringify(list))
	J.erase("shapes")
	var o := FileAccess.open("res://data/home/steading.json", FileAccess.WRITE)
	o.store_string(JSON.stringify(J))
	quit()
