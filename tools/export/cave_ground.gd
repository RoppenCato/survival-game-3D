extends SceneTree
## Where the cave's spiders and centipedes go about: pieces of the rock's own face, each a net of triangles that know their neighbours, so that whatever lives there can walk on it any way it likes
## (src/cave_vermin.gd). Taken from the finished rock of data/cave.res; tools/world/cave.sh calls it after tools/export/cave.gd. By itself:
##   engine/Godot_v4.8-stable_win64_console.exe --path game --headless --script "<repo>/tools/export/cave_ground.gd" -- res://data/cave.res
## Out: cave_ground.res beside it, meta "ground": [{k: 1 a centipede's, at, tight: by a low roof, V, S: how it looks out at each corner, N: and each triangle, T: three corners each, E: the triangle over each edge or -1, holes: [triangle, ...] where the rock folds in, over: [triangle, ...] under which it is open}]

const WIDE := 1.45          ## how far from its middle a piece goes
const TIGHT := 1.9          ## the roof lower than this: he goes bent (Cave.BENT)
const EACH := 1.15          ## in the tight places one each so many metres of the way

var V: Array[PackedVector3Array] = []
var I: Array[PackedInt32Array] = []
var skins: Array[TriangleMesh] = []
var boxes: Array[AABB] = []
var cells := {}                 ## half metres of space -> the triangles in them, part * 2^24 + number
var plain := {}
var bits: PackedByteArray
var clear: PackedByteArray
var way: PackedFloat32Array
var high: PackedFloat32Array
var rng := RandomNumberGenerator.new()

func _init() -> void:
	var from: String = OS.get_cmdline_user_args()[0]
	var res: Resource = load(from)
	plain = res.get_meta("plain")
	bits = res.get_meta("bits")
	clear = res.get_meta("clear")
	way = res.get_meta("way")
	high = res.get_meta("height")
	rng.seed = 5
	for m: ArrayMesh in res.get_meta("rock"):
		var A := m.surface_get_arrays(0)
		V.append(A[Mesh.ARRAY_VERTEX])
		I.append(A[Mesh.ARRAY_INDEX])
		skins.append(m.generate_triangle_mesh())
		boxes.append(m.get_aabb())
	var o := []
	var seen: Array[Vector3] = []
	for q: Array in _bent():
		var p := _piece(q[0], q[1], 0, true)
		if p:
			o.append(p)
			seen.append(p.at)
	for c: Dictionary in plain.get("crawl", []):
		if seen.any(func(s: Vector3) -> bool: return s.distance_to(c.at) < 0.9): continue
		var p := _piece(c.at, c.t[0][1][0], int(c.k), false)
		if p: o.append(p)
	var out := Resource.new()
	out.set_meta("ground", o)
	var to := from.get_base_dir() + "/cave_ground.res"
	print("cave: ", ResourceSaver.save(out, to, ResourceSaver.FLAG_COMPRESS), ", ", o.size(), " pieces of ground for small things, ", o.filter(func(q): return q.tight).size(), " of them where he goes bent; ",
		o.reduce(func(n, q): return n + q.T.size() / 3, 0), " triangles, ", FileAccess.get_file_as_bytes(to).size() / 1e6, " MB")
	quit()

func _at(A: Variant, x: float, z: float) -> float:
	var F: Dictionary = plain.floor
	return A[clampi(roundi((z - F.z) / F.s), 0, int(F.h) - 1) * int(F.w) + clampi(roundi((x - F.x) / F.s), 0, int(F.w) - 1)]

func rock(p: Vector3) -> bool:
	var C: Dictionary = plain.cells
	var i := roundi((p.x - C.o[0]) / C.h)
	var j := roundi((p.y - C.o[1]) / C.h)
	var k := roundi((p.z - C.o[2]) / C.h)
	if i < 0 or j < 0 or k < 0 or i >= int(C.n[0]) or j >= int(C.n[1]) or k >= int(C.n[2]): return true
	var o := i + j * int(C.n[0]) + k * int(C.n[0]) * int(C.n[1])
	return (bits[o >> 3] >> (o & 7)) & 1 == 1

## The rock in that direction: [where, which way it looks], or [].
func _hit(from: Vector3, to: Vector3) -> Array:
	var best := []
	var m := INF
	for j in skins.size():
		if not boxes[j].grow(0.1).intersects_segment(from, to): continue
		var q := skins[j].intersect_segment(from, to)
		if q and from.distance_to(q.position) < m:
			m = from.distance_to(q.position)
			var n: Vector3 = q.normal
			best = [q.position, n if n.dot(from - to) > 0.0 else -n]
	return best

## Along the way and what leads off it, wherever the roof is low: walls, roof and the foot of the wall by turns.
func _bent() -> Array:
	var L := []
	var n := 0
	for P: Array in [plain.path]:
		var left := 0.0
		for i in range(1, P.size()):
			var a := Vector2(P[i - 1][0], P[i - 1][1])
			var b := Vector2(P[i][0], P[i][1])
			var l := a.distance_to(b)
			var u := (b - a) / l
			var t := 0.0
			while t < l:
				var q := a.lerp(b, t / l)
				t += 0.1
				left -= 0.1
				if q.y < 6.0 or left > 0.0: continue
				var low := false
				for e: float in [-1.6, -0.8, 0.0, 0.8, 1.6]:
					var w := q + u * e
					if _at(way, w.x, w.y) > 0.0 and _at(clear, w.x, w.y) / 51.0 < TIGHT: low = true
				if not low: continue
				# round about: 0 to the left, a quarter turn straight up; never the middle of the floor
				var turn: float = [0.25, 2.7, 1.25, 3.3, 0.7, 2.2, -0.25, 1.75][n % 8] + rng.randf_range(-0.2, 0.2)
				n += 1
				var from := Vector3(q.x, _at(high, q.x, q.y) + 0.75, q.y)
				var out := Vector3(-u.y * cos(turn), sin(turn), u.x * cos(turn))
				var h := _hit(from, from + out * 4.0)
				if h.is_empty(): continue
				L.append(h)
				left = EACH * rng.randf_range(0.8, 1.25)
	return L

const UNIT := 0.5

func _grid(c: Vector3) -> void:      # the triangles about a place, read once
	for j in V.size():
		if not boxes[j].grow(0.05).intersects(AABB(c - Vector3.ONE * WIDE, Vector3.ONE * 2.0 * WIDE)) or cells.has(j): continue
		cells[j] = true
		var P := V[j]
		var T := I[j]
		for t in range(0, T.size(), 3):
			var m := (P[T[t]] + P[T[t + 1]] + P[T[t + 2]]) / 3.0
			var key := Vector3i((m / UNIT).floor())
			var L: PackedInt64Array = cells.get(key, PackedInt64Array())
			L.append(j << 24 | t)
			cells[key] = L

func _piece(at: Vector3, out: Vector3, k: int, tight: bool) -> Dictionary:
	_grid(at)
	# its corners by their place, for the parts of the rock share none
	var id := {}
	var P := PackedVector3Array()
	var T := PackedInt32Array()
	var r := ceili(WIDE / UNIT)
	var c0 := Vector3i((at / UNIT).floor())
	for x in range(-r, r + 1): for y in range(-r, r + 1): for z in range(-r, r + 1):
		for e: int in cells.get(c0 + Vector3i(x, y, z), PackedInt64Array()):
			var j := e >> 24
			var t := e & 0xFFFFFF
			var q := [V[j][I[j][t]], V[j][I[j][t + 1]], V[j][I[j][t + 2]]]
			if ((q[0] + q[1] + q[2]) / 3.0).distance_to(at) > WIDE: continue
			var w := []
			for p: Vector3 in q:
				var key := Vector3i((p * 1000.0).round())
				if not id.has(key):
					id[key] = P.size()
					P.append(p)
				w.append(id[key])
			if w[0] == w[1] or w[1] == w[2] or w[0] == w[2]: continue
			T.append_array(w)
	if T.size() < 90: return {}
	var over := {}
	for t in T.size():
		var a := T[t]
		var b := T[t - 2 if t % 3 == 2 else t + 1]
		over[Vector2i(a, b)] = t / 3
	var first := 0
	var m := INF
	for t in T.size() / 3:
		var d := ((P[T[t * 3]] + P[T[t * 3 + 1]] + P[T[t * 3 + 2]]) / 3.0).distance_to(at)
		if d < m:
			m = d
			first = t
	# only what hangs together with the middle of it, and is not the other wall of a crack
	var keep := {first: 0}
	var todo := [first]
	while todo:
		var t: int = todo.pop_back()
		for e in 3:
			var n: int = over.get(Vector2i(T[t * 3 + (e + 1) % 3], T[t * 3 + e]), -1)
			if n < 0 or keep.has(n): continue
			keep[n] = keep.size()
			todo.append(n)
	if keep.size() < 30: return {}
	var Q := PackedVector3Array()
	var new := {}
	var F := PackedInt32Array()
	var E := PackedInt32Array()
	var L := keep.keys()
	for t: int in L:
		for e in 3:
			var v := T[t * 3 + e]
			if not new.has(v):
				new[v] = Q.size()
				Q.append(P[v])
			F.append(new[v])
			var n: int = over.get(Vector2i(T[t * 3 + (e + 1) % 3], T[t * 3 + e]), -1)
			E.append(keep[n] if keep.has(n) else -1)
	# which way is out: Godot's faces go round the other way, so ask the ray that found it; then all are set to go round it
	if (Q[F[1]] - Q[F[0]]).cross(Q[F[2]] - Q[F[0]]).dot(out) < 0.0:
		for t in range(0, F.size(), 3):
			var v := F[t + 1]
			F[t + 1] = F[t + 2]
			F[t + 2] = v
			var e := E[t]
			E[t] = E[t + 2]
			E[t + 2] = e
	var N := PackedVector3Array()
	var S := PackedVector3Array()
	S.resize(Q.size())
	for t in F.size() / 3:
		var n := (Q[F[t * 3 + 1]] - Q[F[t * 3]]).cross(Q[F[t * 3 + 2]] - Q[F[t * 3]])
		N.append(n.normalized() if n.length() > 1e-9 else out)
		for e in 3: S[F[t * 3 + e]] += n
	for i in S.size(): S[i] = S[i].normalized()
	# where the rock folds in on itself a small thing can be gone: the deepest folds, half a metre apart
	var deep := []
	var hang := PackedInt32Array()
	for t in N.size():
		var c := (Q[F[t * 3]] + Q[F[t * 3 + 1]] + Q[F[t * 3 + 2]]) / 3.0
		var fold := 0.0
		for e in 3:
			var n := E[t * 3 + e]
			if n < 0: continue
			var d := (Q[F[n * 3]] + Q[F[n * 3 + 1]] + Q[F[n * 3 + 2]]) / 3.0 - c
			fold += d.normalized().dot(N[t])
		deep.append([fold, t, c])
		if N[t].y < -0.5 and not rock(c + Vector3.DOWN * 0.3) and not rock(c + Vector3.DOWN * 0.7) and not rock(c + Vector3.DOWN * 1.0): hang.append(t)
	deep.sort_custom(func(a, b): return a[0] > b[0])
	var holes := []
	for q: Array in deep:
		if holes.size() >= 5: break
		if holes.any(func(h): return h[2].distance_to(q[2]) < 0.5): continue
		holes.append(q)
	var under := PackedInt32Array()
	for i in range(0, hang.size(), maxi(1, hang.size() / 8)): under.append(hang[i])
	return {"k": k, "at": at, "tight": tight, "V": Q, "S": S, "N": N, "T": F, "E": E, "holes": PackedInt32Array(holes.map(func(h): return h[1])), "over": under}
