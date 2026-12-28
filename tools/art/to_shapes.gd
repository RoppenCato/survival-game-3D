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
			var n: String = mi.mesh.resource_name if mi.mesh.resource_name.contains(".") else ""
			if p.ends_with(".far.glb"): n = p.get_file().get_basename()
			var bare := n.ends_with(".far") and not n.begins_with("pine")
			if bare: o[Mesh.ARRAY_CUSTOM1] = _twigs(o)
			var uv = s[Mesh.ARRAY_TEX_UV]      # a card the shader cuts needles out of: how far along it, and across (out.py, sprigs)
			if uv is PackedVector2Array and uv.size() and not bare:
				var h := PackedByteArray()
				h.resize(uv.size() * 4)
				for i in uv.size():
					h.encode_half(i * 4, uv[i].x)
					h.encode_half(i * 4 + 2, uv[i].y)
				o[Mesh.ARRAY_CUSTOM1] = h
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR | (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT if bare else Mesh.ARRAY_CUSTOM_RG_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT if o[Mesh.ARRAY_CUSTOM1] != null else 0) | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			if n == "": n = "%s.%d" % [p.get_file().get_basename(), sc.find_children("*", "MeshInstance3D", true, false).find(mi)]
			ResourceSaver.save(m, a[1].path_join(n + ".res"), ResourceSaver.FLAG_COMPRESS)
			print("SHAPE ", n, "  ", col.size(), " corners")
		sc.free()
	quit()

## Where the corners of a farthest tree's lumps go in winter (CUSTOM1, as tools/export/twigs.gd gives the nearer shapes): each lump of six corners closes to one twig, wide enough to be seen from 165 m.
func _twigs(o: Array) -> PackedByteArray:
	var p: PackedVector3Array = o[Mesh.ARRAY_VERTEX]
	var c: PackedByteArray = o[Mesh.ARRAY_CUSTOM0]
	var wood := PackedVector3Array()
	var x: PackedInt32Array = o[Mesh.ARRAY_INDEX]
	for t in range(0, x.size(), 3):
		if c[x[t] * 4 + 3] < 30:
			for k in 6: wood.append(p[x[t]].lerp(p[x[t + 1]], k / 5.0) if k % 2 else p[x[t]].lerp(p[x[t + 2]], k / 5.0))
	var out := PackedByteArray()
	out.resize(p.size() * 8)
	var r := RandomNumberGenerator.new()
	r.seed = 7
	# a lump is what hangs together by its faces
	var lump := range(p.size())
	for turn in 6:
		for t in range(0, x.size(), 3):
			var l := mini(lump[x[t]], mini(lump[x[t + 1]], lump[x[t + 2]]))
			for k in 3: lump[x[t + k]] = l
	var lumps := {}
	for i in p.size():
		if c[i * 4 + 3] < 30: continue
		if not lumps.has(lump[i]): lumps[lump[i]] = []
		lumps[lump[i]].append(i)
	for L: Array in lumps.values():
		var mid := Vector3.ZERO
		for i: int in L: mid += p[i] / L.size()
		var a := mid
		var best := 1e9
		for q in wood:
			if q.distance_squared_to(mid) < best and q.y < mid.y + 0.3:
				best = q.distance_squared_to(mid)
				a = q
		var way := (mid - a).normalized()
		L.sort_custom(func(u: int, v: int) -> bool: return (p[u] - mid).dot(way) < (p[v] - mid).dot(way))
		var tip: Vector3 = mid + way * (p[L[-1]] - mid).dot(way) * 0.9
		var own := r.randf_range(0.05, 1.0)
		for i: int in L:
			var side := p[i] - mid
			side = (side - way * side.dot(way)).normalized()
			var to := a if i == L[0] else tip if i == L[-1] else a.lerp(tip, 0.35) + side * 0.055
			for h in 3: out.encode_half(i * 8 + h * 2, (to - p[i])[h])
			out.encode_half(i * 8 + 6, own)
	print("  lumps ", lumps.size(), " of corners ", lumps.values().map(func(L): return L.size()).max())
	return out
