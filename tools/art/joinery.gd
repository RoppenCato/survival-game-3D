extends SceneTree
## The walls, fences and floors he builds with, taken apart into their timbers, so that the game can put one together for any width (game/src/joinery.gd): each part (a post, a plank with its cracks and knots, a wheel of
## the band) is a run of corners that follow one another in the shape, and the shape bears a list of them (meta "parts"). What was nailed on one face only is nailed on both, but for a patch.
## Reads game/shapes/piece.<kind>.<n>.0.res, writes assets/models/shapes/joined.<kind>.<n>.0.res and lays the same into game/shapes:
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script ../tools/art/joinery.gd [-- wall daub]

const J := preload("res://src/joinery.gd")
const FRAME := ["wall", "daub", "half", "window", "door", "elmW"]
const LOGS := ["logs", "logBig"]
const COLOUR := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

class Bit:
	var v := PackedInt32Array()      ## its corners as they are numbered in the shape it comes from
	var i := PackedInt32Array()      ## its triangles
	var lo := Vector3.ZERO
	var hi := Vector3.ZERO
	var n := 0                       ## the corners of the timber itself, without its cracks
	var role := 0
	var g := 0
	var back := false                ## the same once more, on the other face

func _init() -> void:
	var want := OS.get_cmdline_user_args()
	var out := ProjectSettings.globalize_path("res://").path_join("../assets/models/shapes")
	for f in DirAccess.get_files_at("res://shapes"):
		if not f.begins_with("piece.") or not f.ends_with(".0.res"): continue
		var k := f.get_slice(".", 1)
		if not k in J.KINDS or want and not k in want: continue
		var m := _made(k, load("res://shapes/" + f))
		var name_ := "joined" + f.trim_prefix("piece")
		ResourceSaver.save(m, out.path_join(name_), ResourceSaver.FLAG_COMPRESS)
		ResourceSaver.save(m, "res://shapes/" + name_, ResourceSaver.FLAG_COMPRESS)
	quit()

func _made(k: String, m: ArrayMesh) -> ArrayMesh:
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var C: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var L := _bits(V, a[Mesh.ARRAY_INDEX])
	for q in L: _role(k, q)
	if k.begins_with("floor"): _rows(L)
	var both: Array[Bit] = []
	for q in L: if q.back: both.append(q)
	L.sort_custom(func(x: Bit, y: Bit) -> bool: return x.role < y.role or x.role == y.role and x.v[0] < y.v[0])
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedByteArray()
	var idx := PackedInt32Array()
	var parts := PackedFloat32Array()
	for face in 2:
		for q: Bit in (L if face == 0 else both):
			var from := v.size()
			var no := {}
			for i in q.v:
				no[i] = v.size()
				v.append(V[i] if face == 0 else V[i] * Vector3(1, 1, -1))
				n.append(N[i] if face == 0 else N[i] * Vector3(1, 1, -1))
				c.append_array(C.slice(i * 4, i * 4 + 4))
			for t in range(0, q.i.size(), 3):
				idx.append(no[q.i[t]])
				idx.append(no[q.i[t + 1 if face == 0 else t + 2]])
				idx.append(no[q.i[t + 2 if face == 0 else t + 1]])
			parts.append_array([from, v.size(), q.role, q.g, q.lo.x, q.hi.x, q.lo.y, q.hi.y, q.lo.z if face == 0 else -q.hi.z, q.hi.z if face == 0 else -q.lo.z])
	var o := []
	o.resize(Mesh.ARRAY_MAX)
	o[Mesh.ARRAY_VERTEX] = v
	o[Mesh.ARRAY_NORMAL] = n
	o[Mesh.ARRAY_CUSTOM0] = c
	o[Mesh.ARRAY_INDEX] = idx
	var r := ArrayMesh.new()
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o, [], {}, COLOUR)
	r.set_meta("parts", parts)
	var said := {}
	for q in L: said[J.ROLES[q.role]] = said.get(J.ROLES[q.role], 0) + 1
	print("%-10s %5d corners %3d parts, %d on both faces: %s" % [k, v.size(), L.size(), both.size(), said])
	return r

## What hangs together, in the order it was made; a crack or a knot belongs to the timber it lies on.
func _bits(V: PackedVector3Array, I: PackedInt32Array) -> Array[Bit]:
	var up := PackedInt32Array()
	up.resize(V.size())
	for i in V.size(): up[i] = i
	var by := {}
	for i in V.size():
		var k := (V[i] * 2000.0).round()
		if by.has(k): up[_root(up, i)] = _root(up, by[k])
		else: by[k] = i
	for t in range(0, I.size(), 3):
		up[_root(up, I[t + 1])] = _root(up, I[t])
		up[_root(up, I[t + 2])] = _root(up, I[t])
	var of := {}
	var L: Array[Bit] = []
	for i in V.size():
		var r := _root(up, i)
		if not of.has(r):
			of[r] = Bit.new()
			of[r].lo = V[i]
			of[r].hi = V[i]
			L.append(of[r])
		var b: Bit = of[r]
		b.v.append(i)
		b.n += 1
		b.lo = b.lo.min(V[i])
		b.hi = b.hi.max(V[i])
	for t in range(0, I.size(), 3): (of[_root(up, I[t])] as Bit).i.append_array([I[t], I[t + 1], I[t + 2]])
	var out: Array[Bit] = []
	for b in L:
		var home: Bit = null
		if b.n < 17 or b.n == 25 or b.n == 35:
			for j in range(out.size() - 1, maxi(-1, out.size() - 6), -1):
				var h := out[j]
				if (b.lo - h.lo + Vector3.ONE * 0.02).min_axis_index() >= 0 and _in(b, h):
					home = h
					break
		if home:
			home.v.append_array(b.v)
			home.i.append_array(b.i)
		else: out.append(b)
	return out

func _in(b: Bit, h: Bit) -> bool:
	for i in 3: if b.lo[i] < h.lo[i] - 0.02 or b.hi[i] > h.hi[i] + 0.02: return false
	return true

## A floor's boards and their nails by the row they lie in.
func _rows(L: Array[Bit]) -> void:
	var at: Array[float] = []
	for q in L:
		if q.role != J.BOARD: continue
		var z := (q.lo.z + q.hi.z) / 2.0
		if not at.any(func(o: float) -> bool: return absf(o - z) < 0.06): at.append(z)
	at.sort()
	for q in L:
		if q.role != J.BOARD and q.role != J.NAIL: continue
		var z := (q.lo.z + q.hi.z) / 2.0
		q.g = 0
		for i in at.size(): if absf(at[i] - z) < absf(at[q.g] - z): q.g = i

func _root(up: PackedInt32Array, i: int) -> int:
	while up[i] != i: i = up[i]
	return i

func _role(k: String, q: Bit) -> void:
	var x := (q.lo.x + q.hi.x) / 2.0
	var y := (q.lo.y + q.hi.y) / 2.0
	var z := (q.lo.z + q.hi.z) / 2.0
	var w := q.hi - q.lo
	q.g = 0 if x < 0.0 else 1
	if k in LOGS:
		q.role = J.STUB if absf(x) > 0.95 else J.LONG if q.hi.x > 1.1 or q.lo.x < -1.1 else J.SPAN
		if q.role == J.LONG: q.g = 1 if q.hi.x > 1.1 else 0
	elif k.begins_with("stone"): q.role = J.CLAMP
	elif k == "fence": q.role = J.SPAN if w.x > 1.5 else J.LEG
	elif k == "wattle": q.role = J.CLIP
	elif k == "rail":
		q.role = J.SPAN if w.x > 1.5 else J.TONGUE if absf(x) > 0.9 and w.x > 0.1 else J.LEG if absf(x) > 0.5 and w.y > 0.9 else J.PLAIT if w.x > 1.0 and z > 0.03 else J.SPAN if w.x > 1.0 else J.BALUSTER
		if q.role == J.PLAIT: q.role = J.SPAN
	elif k.begins_with("floor"):
		q.role = J.JOIST if q.hi.y < -0.045 and w.z > 0.9 else J.NAIL if w.x < 0.05 else J.BOARD
	elif k in FRAME: _frame(k, q, x, y, z, w)

func _frame(k: String, q: Bit, x: float, y: float, z: float, w: Vector3) -> void:
	if q.lo.x > 0.85 or q.hi.x < -0.85:
		if minf(absf(q.lo.x), absf(q.hi.x)) > 0.99: q.role = J.GONE
		elif w.y > 1.0: q.role = J.POST
		elif w.x < 0.05: q.role = J.PEG
		else: q.role = J.TONGUE
		return
	if k in ["window", "door"]:
		q.role = J.OUTER if absf(x) > 0.7 and q.hi.z < 0.06 and w.y > 0.35 and (q.lo.x < -0.85 or q.hi.x > 0.85) else J.KEEP
		return
	if k == "elmW" and w.x > 1.0 and w.y < 0.23 and w.y > 0.2 and absf(z) < 0.045 and absf(z) > 0.03:
		q.role = J.PLAIT
		return
	if k == "elmW" and absf(z) > 0.03 and y > 1.33 and y < 1.61 and w.x < 0.30:      # the band's wheels, seven parts each, and the points between them
		var at := (x + 0.84) / 0.42
		q.role = J.POINT if absf(at - roundf(at)) < 0.06 and w.x < 0.04 else J.WHEEL
		q.g = roundi(at) if q.role == J.POINT else floori(at)
		return
	if k == "half" and w.y > 0.9 and w.x > 1.2:
		q.role = J.BRACE
		q.g = 2
		q.back = true
		return
	if w.x > 1.2:
		q.role = J.SPAN
		return
	if absf(x) < 0.03 and w.x < 0.14 and w.y > 0.9 and k in ["daub", "elmW"] and w.z > 0.08:
		q.role = J.STUD
		return
	if k == "wall" and w.y > 1.0 and w.x > 0.8 or k == "wall" and z > 0.07 and (absf(y - 0.38) < 0.03 or absf(y - 1.24) < 0.03):
		q.role = J.BRACE
		q.g = 2
		q.back = true
		return
	if k == "wall" and z > 0.035 and w.y < 0.25:
		q.role = J.PATCH
		return
	if k in ["wall", "half", "elmW"] and w.y > 0.7 and w.x < 0.45:
		if w.x < 0.056:
			q.role = J.BATTEN
			q.back = k == "wall"
		else: q.role = J.PLANK
		q.g = 0 if y < 1.5 or k != "elmW" else 1
		return
	if k in ["daub", "elmW"]:
		q.role = J.BRACE if w.y > 0.6 else J.HOLE if w.x > 0.6 and w.y < 0.03 else J.BAY
		return
	q.role = J.LINE
