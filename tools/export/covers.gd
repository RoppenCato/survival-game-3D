extends SceneTree
## What stands out of doors with a roof of its own and no walls: stalls, awnings, lean-tos, sheds for wood. How high the roof is over every quarter metre under it goes into data/home/covers.json, so that neither snow nor rain lies
## on what is kept there (Lights._map, weatherOn in common.gdshaderinc). Run again when such a shape is made or changed:
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "C:/dev/SG 3D/tools/export/covers.gd" [-- all]      (all: only tells which shapes have a roof)
## {shape: [x0, z0, how many in x, [heights in cm, row by row in z; -9999: none]]}

const STEP := 0.25
const KINDS := ["city_stall_", "city_awning_", "city_pent_", "city_quayRoof", "city_covered_", "city_wardShed", "city_shed_1_", "city_shed_2_", "city_well_", "stall_", "woodshed"]

func _init() -> void:
	var list: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/home/shapes.json"))
	var all := OS.get_cmdline_user_args().has("all")
	var out := {}
	for n: String in list:
		if list[n].mat in ["tree", "fir", "laden", "plant", "rock", "floor"]: continue
		if not all and not KINDS.any(func(b: String) -> bool: return n.begins_with(b)): continue
		var f := "res://shapes/%s.0.res" % n
		if not ResourceLoader.exists(f): continue
		var c := _cover(load(f))
		if c.is_empty(): continue
		var m := 0
		for v: int in c[3]: m += int(v > -9999)
		if all: print(n, "  ", m * STEP * STEP, " m2")
		elif m >= 6: out[n] = c
	if not all:
		var w := FileAccess.open("res://data/home/covers.json", FileAccess.WRITE)
		w.store_string(JSON.stringify(out, "", true) + "\n")
		print(out.size(), " shapes with a roof of their own: ", ", ".join(PackedStringArray(out.keys())))
	quit()

func _cover(m: ArrayMesh) -> Array:
	var a := m.surface_get_arrays(0)
	var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var b := m.get_aabb()
	if b.size.x > 14.0 or b.size.z > 14.0 or b.size.y < 0.4: return []
	var x0 := floorf(b.position.x / STEP) * STEP
	var z0 := floorf(b.position.z / STEP) * STEP
	var nx := ceili((b.end.x - x0) / STEP)
	var nz := ceili((b.end.z - z0) / STEP)
	var h: Array[PackedFloat32Array] = []
	for i in nx * nz: h.append(PackedFloat32Array())
	for t in range(0, ix.size(), 3):      # how high everything is over each square, by points laid over every face
		var u := p[ix[t]]
		var v := p[ix[t + 1]] - u
		var w := p[ix[t + 2]] - u
		var k := clampi(ceili(maxf(v.length(), maxf(w.length(), (v - w).length())) / (STEP * 0.45)), 1, 60)
		for i in k + 1:
			for j in k + 1 - i:
				var q := u + v * (float(i) / k) + w * (float(j) / k)
				h[clampi(floori((q.z - z0) / STEP), 0, nz - 1) * nx + clampi(floori((q.x - x0) / STEP), 0, nx - 1)].append(q.y)
	var out := []
	var foot := minf(0.0, b.end.y - 2.75) if b.position.y < -1.5 else 0.0      # an awning hangs from its wall: its own nought is up there
	for l in h:
		l.sort()
		l.reverse()
		var low := -1.0
		if l.size():
			low = l[0]                    # down through the thickness of what lies uppermost
			var i := 1
			while i < l.size() and l[i] > low - 0.24:
				low = l[i]
				i += 1
		out.append(roundi(low * 100.0) if l.size() and low > foot + 1.5 else -9999)
	return [x0, z0, nx, out]
