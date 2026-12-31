extends "res://tests/tries_test.gd"
## No timber ends in the air (three blind judges, 2026-12-31: "the fault that most says 'game pieces' and not 'carpentry'"): every beam, post, rail, stud and brace that is drawn in the ten builds and the castle, and whether each of its two ends lies in or on
## something that bears: another timber, a wall of stone or logs, a floor, the ground, the thatch. A list of those that do not:
##   GODOT="--fixed-fps 60" LIGHT=1 T=170 sh tools/run.sh --headless ground=build bot=rests_test only=hut,cottage out=C:/folder most=160

const LONG := 0.36          ## shorter is a peg, a wedge, a foot
const THIN := 0.036         ## a board, a batten: no timber,
const BOARD := 0.07         ## and what is no thicker is none whose end one looks at
const LOW := 0.8            ## so near the ground nobody sees the under side of a floor
const NEAR_END := 0.24      ## what an end stands out past what bears it
const SLACK := 0.02
const NO := ["R", "r", "H", "V", "I", "E", "S"]      ## roofs (their rafters lie in them), railings, stairs

class Stick:
	var p: Build.Piece
	var of := ""
	var X: Transform3D            ## its middle, x along it
	var half: Vector3
	var box: AABB

func play() -> void:
	main.building(false)
	var all := 0
	for n: String in str(main.args.get("only", "hut,long,loft,farm,cross,tower,smithy,slope,keep,cottage")).split(","):
		build(n)
		stand_all()
		Build._see_openings(true)
		await step(2)
		all += list_of(n)
	want(all == 0, "%d ends in the air" % all)

func list_of(n: String) -> int:
	var S := sticks()
	var by := {}
	var cells := {}
	for i in S.size():
		var a := ((S[i].box.position - Vector3.ONE * 0.3) / 1.0).floor()
		var b := ((S[i].box.end + Vector3.ONE * 0.3) / 1.0).floor()
		for x in range(int(a.x), int(b.x) + 1): for y in range(int(a.y), int(b.y) + 1): for z in range(int(a.z), int(b.z) + 1):
			var c := Vector3i(x, y, z)
			if not cells.has(c): cells[c] = []
			cells[c].append(i)
	var c := 0
	for i in S.size():
		var s: Stick = S[i]
		if s.half.x * 2.0 < LONG or minf(s.half.y, s.half.z) < BOARD / 2.0 or s.half.x < maxf(s.half.y, s.half.z) * 2.5: continue
		for e: float in [-1.0, 1.0]:
			if rests(s, e, i, S, cells): continue
			c += 1
			var at := s.X * Vector3(e * s.half.x, 0, 0) - O
			var way := s.X.basis.x * e
			var l := s.p.X.affine_inverse() * (s.X * Vector3(e * s.half.x, 0, 0))
			var m := s.p.X.affine_inverse() * s.X.origin
			var key := "%s %s: %.2f long %.2f x %.2f, middle (%.2f %.2f %.2f) end (%.2f %.2f %.2f)" % [s.p.k + ("" if s.p.skin == "" else "/" + s.p.skin) + (" out %d" % s.p.out if s.p.out else ""), s.of, s.half.x * 2, s.half.y * 2, s.half.z * 2, m.x, m.y, m.z, l.x, l.y, l.z]
			if not by.has(key): by[key] = []
			by[key].append("%s v%d ends %s at %s to %s, off %.2f" % ["" if s.p.K0.cut == null else "cut ", s.p.v, s.p.ends, at.snapped(Vector3.ONE * 0.01), way.snapped(Vector3.ONE * 0.1), gap(s, e, i, S, cells)])
	say("%s: %d timbers, %d ends in the air" % [n, S.size(), c])
	var K := by.keys()
	K.sort()
	for k: String in K:
		say("   %d x %s" % [by[k].size(), k])
		say("        %s" % [by[k][0]])
	return c

## All that is drawn, in its own pieces of wood.
func sticks() -> Array[Stick]:
	var o: Array[Stick] = []
	for p in Build.parts:
		if p.K.thing != "" or p.k in ["hung", "hood", "pier"] or p.k in Build.HUNG or Decor.knows(p.k): continue
		var roof: bool = p.K.fam in NO
		if not roof and p.mesh != null and not Masonry.is_(p): _of(o, p, p.mesh, p.face() * Fit.stretch(p.K), "own")
		if p.K.fam in ["R", "r", "H", "V", "I"]: continue
		for q: Array in p.lean.more: if q[0] is ArrayMesh and not q[0].get_surface_count() == 0: _of(o, p, q[0], p.X * (q[1] as Transform3D), "beside")
	return o

static var _apart := {}
func _of(o: Array[Stick], p: Build.Piece, m: ArrayMesh, X: Transform3D, of: String) -> void:
	if not _apart.has(m):
		var a := m.surface_get_arrays(0)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var L := []
		for l: Array in Shades._lumps(V, a[Mesh.ARRAY_INDEX]):
			var P := PackedVector3Array()
			for i: int in l[0]: P.append(V[i])
			if P.size() < 8: continue
			var F := _box(P)
			if F: L.append(F)
		_apart[m] = L
	for F: Array in _apart[m]:
		var s := Stick.new()
		s.p = p
		s.of = of
		s.X = X * (F[0] as Transform3D)
		var g := s.X.basis.get_scale()
		s.half = F[1] * g
		s.X.basis = s.X.basis.orthonormalized()
		s.box = s.X * AABB(-s.half, s.half * 2.0)
		o.append(s)

## The box round a lump of corners, x along it.
static func _box(P: PackedVector3Array) -> Array:
	var c := Vector3.ZERO
	for v in P: c += v
	c /= P.size()
	var far := Vector3.ZERO
	for v in P: if (v - c).length() > far.length(): far = v - c
	if far.length() < 0.06: return []
	var x := far.normalized()
	for turn in 8:      # the way most of it goes
		var n := Vector3.ZERO
		for v in P: n += (v - c) * (v - c).dot(x)
		x = n.normalized()
	for a: Vector3 in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]: if absf(x.dot(a)) > 0.985: x = a * signf(x.dot(a))
	var y := Vector3.UP if absf(x.y) < 0.9 else Vector3.BACK
	y = (y - x * x.dot(y)).normalized()
	var B := Basis(x, y, x.cross(y))
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for v in P:
		var l := B.transposed() * v
		lo = lo.min(l)
		hi = hi.max(l)
	return [Transform3D(B, B * ((lo + hi) / 2.0)), (hi - lo) / 2.0]

func rests(s: Stick, e: float, i: int, S: Array[Stick], cells: Dictionary) -> bool:
	if s.p.k == "floorP" and absf(s.X.basis.x.y) > 0.9: return true      # its posts: the card makes them as long as they have to be
	if Opening.knows(s.p.k) and absf(s.X.basis.x.y) > 0.9 and s.half.x < 0.45: return true      # a shutter
	if s.X.origin.y < Build.ground_at(s.X.origin.x, s.X.origin.z) + LOW and s.p.K.deck: return true
	if s.p.K0.cut != null and s.p.K.fam in ["W", "P"]:      # what stands up over the slope that cut it is not drawn
		var l := s.p.X.affine_inverse() * (s.X * Vector3(e * s.half.x, 0, 0))
		if l.y > s.p.K0.cut.high(l.x) - 0.02: return true
	if s.p.K.askew and s.p.K.deck and Build._top(s.p, s.X * Vector3(e * (s.half.x - 0.05), 0, 0), 0.0, 0.0) < -1e8: return true      # the card cuts it off along a round wall
	var up := s.half.y * absf(s.X.basis.y.y) + s.half.z * absf(s.X.basis.z.y) + 0.02
	for d: float in [0.02, 0.0, -0.08, -0.16, -NEAR_END]:
		var w := s.X * Vector3(e * (s.half.x + d), 0, 0)
		if held(w, s, i, S, cells) or absf(s.X.basis.x.y) < 0.5 and (held(w - Vector3(0, up, 0), s, i, S, cells) or held(w + Vector3(0, up, 0), s, i, S, cells)): return true
	return false

func gap(s: Stick, e: float, i: int, S: Array[Stick], cells: Dictionary) -> float:
	for k in 24:
		var d := 0.05 + k * 0.05
		if held(s.X * Vector3(e * (s.half.x + d), 0, 0), s, i, S, cells): return d
	return 99.0

func held(w: Vector3, s: Stick, i: int, S: Array[Stick], cells: Dictionary) -> bool:
	if w.y < Build.ground_at(w.x, w.z) + 0.06: return true
	for j: int in cells.get(Vector3i(w.floor()), []):
		var q := S[j]
		if j == i or q.half.x * 2.0 < 0.30 or q.half.y < THIN / 2.0 or q.half.z < THIN / 2.0: continue
		var l := q.X.affine_inverse() * w
		var r := Vector3.ONE * SLACK
		if absf(l.x) < q.half.x + r.x and absf(l.y) < q.half.y + r.y and absf(l.z) < q.half.z + r.z: return true
	for q in Build.near(w.x, w.z, 3.4):
		if q == s.p: continue
		if q.K.fam in ["F", "f", "R", "r", "H", "V", "S", "I"] or Masonry.is_(q) or Opening.like(q) in Joinery.LOGS or q.k in ["gate", "found"]: if Build._by(q, w, 0.10): return true
	return false
