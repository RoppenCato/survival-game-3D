extends SceneTree
## Turns pieces made as .glb (tools/sculpt/pieces_glb.py: a mesh `<name>.0` near and `<name>.1` far, COLOR_0's alpha the wind) into the game's packed shapes, the same as tools/export/shapes.gd makes.
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --audio-driver Dummy --script "<root>/tools/art/to_shapes.gd" -- <folder of .glb, or one> <folder for the .res>
## To put them in the game: give res://shapes as the second. Run it again after tools/export has made the shapes anew.

const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var list: Array[String] = []
	if a[0].ends_with(".glb"): list.append(a[0])
	else:
		for f in DirAccess.get_files_at(a[0]):
			if f.ends_with(".glb"): list.append(a[0].path_join(f))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(a[1]))
	for p in list:
		var d := GLTFDocument.new()
		var st := GLTFState.new()
		if d.append_from_file(p, st) != OK:
			print("cannot read ", p)
			continue
		var sc := d.generate_scene(st)
		for q in sc.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = q
			var s := mi.mesh.surface_get_arrays(0)
			var col: PackedColorArray = s[Mesh.ARRAY_COLOR]
			var c := PackedByteArray()
			c.resize(col.size() * 4)
			for i in col.size():
				var k := col[i].linear_to_srgb()
				c[i * 4] = clampi(roundi(k.r * 255.0), 0, 255)
				c[i * 4 + 1] = clampi(roundi(k.g * 255.0), 0, 255)
				c[i * 4 + 2] = clampi(roundi(k.b * 255.0), 0, 255)
				c[i * 4 + 3] = clampi(roundi(col[i].a * 255.0), 0, 255)
			var o := []
			o.resize(Mesh.ARRAY_MAX)
			o[Mesh.ARRAY_VERTEX] = s[Mesh.ARRAY_VERTEX]
			o[Mesh.ARRAY_NORMAL] = s[Mesh.ARRAY_NORMAL]
			o[Mesh.ARRAY_CUSTOM0] = c
			o[Mesh.ARRAY_INDEX] = s[Mesh.ARRAY_INDEX]
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			var n: String = mi.mesh.resource_name if mi.mesh.resource_name.contains(".") else ""
			if n == "": n = "%s.%d" % [p.get_file().get_basename(), sc.find_children("*", "MeshInstance3D", true, false).find(mi)]
			ResourceSaver.save(m, a[1].path_join(n + ".res"), ResourceSaver.FLAG_COMPRESS)
			print("SHAPE ", n, "  ", col.size(), " corners")
		sc.free()
	quit()
