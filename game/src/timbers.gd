class_name Timbers
## The thick round timbers of a house (Robin, 2026-12-30: "We need thick round beams so you can actually see them on the edges of the house"): a post for its corners, a beam along the top or the foot of its walls, and
## one that leans with the edge of the roof over a gable. Each stands well proud of the wall it goes with, and they meet as a carpenter would have them: in line one log goes on into the next, at a corner they run through
## each other and their ends stand out, two that lean meet over the middle in one upright cut, a post goes up to the slope over it and down past the edge of the floor to what bears it.
## Where a timber lies for the rest of the game (the points it is held by, what it bears, what is saved) is the line itself: the corner of a wall, the edge of a floor. The log is drawn beside that line: a beam hangs a little
## under it, where the eaves do not hide it and a floor or a roof can lie on it; at the foot of a wall on the ground it lies on it, over a stone wall on top. The logs are tools/sculpt/roundwood.py's, laid out here to the length there is.

const KINDS := ["post", "postS", "beam", "rake", "rakeL"]
const POST := 0.19                               ## half as thick as each; more only beside walls of the big logs, so that it stands out from those too
const BEAM := 0.18
const RAKE := 0.14
const DY := [-0.30, -0.08, 0.10]                 ## how far over its line a beam lies: UNDER it, its SILL, OVER it. Which, a piece's v says
enum {UNDER, SILL, OVER}
const OUT := 0.30                                ## so far an end stands out over a corner
const PAST := 0.14                               ## and past the plate over a wall that is pushed out, where it cannot go on to that wall
const NEAR := 0.0049                             ## (0.07 m) two ends are in one place
enum {GOES_ON, CUT}                              ## how an end is: nothing to be seen of it, or the cut across the log
const KEPT := 200

static var _made := {}                           ## the logs laid out, by what was asked
static var _logs := {}                           ## a log taken apart once: [corners, faces] of its length, of its one end, of its other
static var _kinds := {}

static func knows(k: String) -> bool: return k in KINDS

# ---------------------------------------------------------------- the kinds

## The rules of these pieces are the browser version's but for how thick they are, and where the body lies.
static func set_up(KIND: Dictionary) -> void:
	_kinds = {}
	for k: String in ["post", "postS"]:
		var K: Build.Kind = KIND[k]
		K.box_half[0] = Vector3(POST, K.box_half[0].y, POST)
		K.w[0][4] = POST - 0.03
		K.vars = 3
	for k: String in ["beam", "rake", "rakeL"]:
		var K: Build.Kind = KIND[k]
		var lean := atan2(K.s[1].y - K.s[0].y, K.s[1].x - K.s[0].x)
		var r := BEAM if k == "beam" else RAKE
		K.box_inv = [Transform3D(Basis(Vector3.BACK, lean), (K.s[0] + K.s[1]) / 2.0 + Vector3(0, DY[UNDER], 0)).affine_inverse()]
		K.box_half = PackedVector3Array([Vector3(K.s[0].distance_to(K.s[1]) / 2.0, r, r)])
		K.vars = 3
		if k == "beam": K.legs = 0.5      # the log hangs under its line: so high that is when it lies on the ground
		K.line_a = K.s[0].lerp(K.s[1], 0.2) + Vector3(0, DY[UNDER] / 2.0, 0)
		K.line_b = K.s[0].lerp(K.s[1], 0.8) + Vector3(0, DY[UNDER] / 2.0, 0)
	KIND.post.n = "Round post"
	KIND.postS.n = "Short round post"
	KIND.beam.n = "Round beam"
	KIND.rake.n = "Gable beam"
	KIND.rakeL.n = "Gable beam"

## A beam's body lies where its log does.
static func kind(K: Build.Kind, v: int) -> Build.Kind:
	if K.fam != "B" or v == UNDER: return K
	var key := [K, v]
	if not _kinds.has(key):
		var o := Build.Kind.new()
		for q in K.get_property_list(): if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: o.set(q.name, K.get(q.name))
		o.box_inv = []
		for b in K.box_inv: o.box_inv.append((Transform3D(Basis.IDENTITY, Vector3(0, DY[v] - DY[UNDER], 0)) * b.affine_inverse()).affine_inverse())
		_kinds[key] = o
	return _kinds[key]

## Which of the two that lean he means: the low one where he looks at a low roof, its gable or another such.
static func leaning(at: Snap.Sight) -> String:
	var low := 1.7
	var high := 1.6      # the steep one, where there is neither
	for p in Build.near(at.x, at.z, 3.0):
		if not p.K.fam in ["R", "H", "V", "G", "K", "I"]: continue
		var d := maxf(0.0, Build.dist(p, Vector3(at.x, at.y, at.z)))
		if Fit._pitch(p.k) < 1.0 or p.k in ["gableL", "rakeL"]: low = minf(low, d)
		else: high = minf(high, d)
	return "rakeL" if low < high else "rake"

## How a beam lies there, by what is beside it: as the one it goes on from, on the foot of a wall close to the ground, over the top of a stone wall, else under its line.
static func height(K: Build.Kind, X: Transform3D, R: Array[Build.Piece], but: Build.Piece = null) -> int:
	var best: Build.Piece = null
	for q in R:
		if q == but or q.K.fam != "B" or absf(q.y - X.origin.y) > 0.06: continue
		var meet := false
		for s: Vector3 in [K.s[0], K.s[1]]: for t: Vector3 in [q.K.s[0], q.K.s[1]]: meet = meet or _flat(X * s, q.X * t) < NEAR
		if not meet: continue
		if best == null or absf(sin(q.a - X.basis.get_euler().y)) < 0.1: best = q
	if best: return best.v
	var mid := X * ((K.s[0] + K.s[1]) / 2.0)
	var foot := false
	for q in R:
		if q.K.fam == "W":
			if not _along(q, mid, X.basis.x): continue
			if absf(q.y + q.K.s[2].y - mid.y) < 0.06: return OVER if q.k in Joinery.STONES else UNDER
			if absf(q.y - mid.y) < 0.06: foot = true
		elif q.K.fam in ["F", "f"] and absf(q.y - mid.y) < 0.06: foot = true
	return SILL if foot and mid.y - Build.ground_at(mid.x, mid.z) < 0.30 else UNDER

## The beams of a save from before they were round.
static func settle(L: Array[Build.Piece]) -> void:
	for p in L:
		p.v = height(p.K, p.X, Build.near(p.x, p.z, 3.2), p)
		p.K = kind(p.K, p.v)
		Build._fit_boxes(p)

## Whether a wall goes along that way through a place.
static func _along(q: Build.Piece, at: Vector3, way: Vector3) -> bool:
	if absf(q.X.basis.x.dot(way)) < 0.99: return false
	var l := q.inv * at
	return absf(l.z) < 0.08 and l.x > q.K.s[0].x - 0.06 and l.x < q.K.s[1].x + 0.06

static func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length_squared()

# ---------------------------------------------------------------- how thick, how long, and how it ends

## Half as thick as it is, by the walls it goes with; a post by every wall that ends there, at whatever height, so that posts on top of each other are one tree.
static func radius(p: Build.Piece, R: Array[Build.Piece]) -> float:
	if p.K.fam == "K":
		var mid := p.X * ((p.K.s[0] + p.K.s[1]) / 2.0)
		for q in R: if q.k in Joinery.LOGS and _along(q, mid, p.X.basis.x) and mid.y > q.y - 1.1 and mid.y < q.y + q.K.s[2].y + 0.6: return q.K.box_half[0].z + 0.05
		return RAKE
	var r := POST if p.K.fam == "P" else BEAM
	var more := 0.05 if p.K.fam == "P" else 0.04
	for q in R:
		if q.K.fam != "W" or not q.k in Joinery.LOGS: continue
		if p.K.fam == "P":
			if Joinery.ends(q).all(func(e: Vector3) -> bool: return _flat(e, p.at) > NEAR): continue
		elif not (absf(q.y - p.y) < 0.06 or absf(q.y + q.K.s[2].y - p.y) < 0.06) or not _along(q, p.X * ((p.K.s[0] + p.K.s[1]) / 2.0), p.X.basis.x): continue
		r = maxf(r, q.K.box_half[0].z + more)
	return r

## How a timber lies: [half its thickness, from, to (along it, from its middle or its foot), how it ends there and there, and how the far end is cut askew: so much longer for each metre along its own second and third axis].
static func lie(p: Build.Piece) -> PackedFloat32Array:
	var R := Build.near(p.x, p.z, 2.4)
	var r := radius(p, R)
	match p.K.fam:
		"P": return _post(p, R, r)
		"B": return _beam(p, R, r)
	return _rake(p, R, r)

static func _goes_on(q: Build.Piece, r: float) -> bool: return radius(q, Build.near(q.x, q.z, 2.4)) > r - 0.004

static func _post(p: Build.Piece, R: Array[Build.Piece], r: float) -> PackedFloat32Array:
	var top := p.K.s[1].y
	var o := PackedFloat32Array([r, 0.0, top, CUT, CUT, 0.0, 0.0])
	var down := 0.0
	var up := 0.0
	var gap := p.y - Build.ground_at(p.x, p.z)
	if gap < 0.7: down = maxf(0.0, gap) + 0.15
	var roof := INF
	for q in R:
		if q == p: continue
		match q.K.fam:
			"P":
				if _flat(q.at, p.at) > NEAR: continue
				if absf(q.y + q.K.s[1].y - p.y) < 0.06:
					o[3] = GOES_ON if _goes_on(q, r) else CUT
					down = -1.0
				if absf(p.y + top - q.y) < 0.06: o[4] = GOES_ON if _goes_on(q, r) else CUT
				var over := q.y + q.K.s[1].y - p.y
				if over > 0.06 and q.y < p.y - 0.06 and over < top:      # they overlap: the upper one begins where the lower ends
					up = over
					o[3] = GOES_ON
			"F", "f":
				var l := q.inv * p.at
				if absf(l.x - q.K.ox) > q.K.dx + 0.1 or l.z < minf(q.K.dz0, q.K.dz1) - 0.1 or l.z > maxf(q.K.dz0, q.K.dz1) + 0.1: continue
				if absf(q.y - p.y) < 0.1 and down >= 0.0:      # past the edge of the floor, and with the floor's own post to what that stands on
					down = maxf(down, 0.20)
					for i in q.deep.size(): if q.k == "floorP" and _flat(q.X * Build.corner(q.K.cut, i), p.at) < NEAR: down = maxf(down, q.deep[i])
				if absf(q.y - p.y - top) < 0.06 and is_inf(roof): o[2] = top - 0.05
			"B":
				if absf(q.y - p.y - top) < 0.06 and q.v == UNDER and (absf((q.inv * p.at).z) < 0.07 and (q.inv * p.at).x > q.K.s[0].x - 0.07 and (q.inv * p.at).x < q.K.s[1].x + 0.07): roof = -INF
				if absf(q.y - p.y) < 0.06 and down >= 0.0 and _flat(q.X * Vector3(clampf((q.inv * p.at).x, q.K.s[0].x, q.K.s[1].x), 0, 0), p.at) < NEAR: down = maxf(down, 0.20)
			"R", "r", "H", "V":
				var l := q.inv * p.at
				if absf(l.x - q.K.ox) > q.K.dx + 0.12 or absf(l.z - q.K.oz) > (q.K.rz if q.K.corner == 3 else 1.0) + 0.12: continue
				var h := Snap._rise(q, p.at) - p.y
				if absf(h - top) > 0.45 or h > roof + 0.05: continue
				var b := p.X.basis
				var lean := Vector2(Snap._rise(q, p.at + b.x * 0.1) - Snap._rise(q, p.at - b.x * 0.1), Snap._rise(q, p.at + b.z * 0.1) - Snap._rise(q, p.at - b.z * 0.1)) / 0.2
				if h > roof - 0.05 and lean.distance_to(Vector2(o[6], o[5])) > 0.1:      # two slopes meet over it
					o[2] = h - r * 0.7
					o[5] = 0.0
					o[6] = 0.0
				else:
					o[2] = h - 0.10      # under the rafters and the boards along the edge
					o[5] = snappedf(lean.y, 0.01)      # UPRIGHT: its second axis lies along z
					o[6] = snappedf(lean.x, 0.01)
				roof = h
	o[1] = up if up > 0.0 else -maxf(0.0, down)
	if roof == -INF and o[4] == CUT:      # the beams that cross at its head hide it
		o[2] = top + DY[UNDER]
		o[5] = 0.0
		o[6] = 0.0
	return o

static func _beam(p: Build.Piece, R: Array[Build.Piece], r: float) -> PackedFloat32Array:
	var o := PackedFloat32Array([r, p.K.s[0].x, p.K.s[1].x, CUT, CUT, 0.0, 0.0])
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var at := p.X * p.K.s[i]
		var way := p.X.basis.x * side
		var tip := at + way * OUT + Vector3(0, DY[p.v] + r, 0)
		var on := false          # another goes on from it,
		var corner := false      # one goes off to the side there,
		var post := false
		var tee := false         # it comes up against the middle of another,
		var shut := false        # and there is no room for its end to stand out
		var bay := 0.0           # the wall it came up to has been pushed out from there: so far it goes on, into that wall where the slope over it leaves it room, else through the plate over the opening
		for q in R:
			if q == p: continue
			match q.K.fam:
				"B":
					if absf(q.y - p.y) > 0.06: continue
					var line := absf(q.X.basis.x.dot(way)) > 0.99
					if minf(_flat(q.X * q.K.s[0], at), _flat(q.X * q.K.s[1], at)) < NEAR:
						if not line: corner = true
						elif (q.at - at).dot(way) > 0.0:
							if q.v == p.v and _goes_on(q, r): on = true
							else: shut = true
					elif not line:
						var l := q.inv * at
						if absf(l.z) < 0.08 and l.x > q.K.s[0].x and l.x < q.K.s[1].x: tee = true
				"P":
					if _flat(q.at, at) < NEAR and q.y < p.y + 0.06 and q.y + q.K.s[1].y > p.y - 0.06: post = true
				"W", "G", "K":
					if q.out and absf(q.X.basis.z.dot(way)) > 0.99 and q.X.basis.z.dot(way) * q.out > 0.0 and absf(q.y + q.K0.s[2].y - p.y) < 0.06:
						var l := q.inv * at
						if absf(l.z) < 0.08 and l.x > q.K0.s[0].x + 0.1 and l.x < q.K0.s[1].x - 0.1:
							var b := Dress.bay(q, Build.near(q.x, q.z, 3.6))
							bay = absf(b.deep) - 0.04 if absf(b.deep) < 0.45 and not b.roof else PAST
					if absf(q.y - p.y) > 0.06 and (q.K.fam != "W" or absf(q.y + q.K.s[2].y - p.y) > 0.06): continue
					if minf(_flat(q.X * q.K.s[0], at), _flat(q.X * q.K.s[1], at)) > NEAR: continue
					if absf(q.X.basis.x.dot(way)) < 0.99: corner = true
					elif q.K.fam == "W" and (q.X * ((q.K.s[0] + q.K.s[1]) / 2.0) - at).dot(way) > 0.0: shut = true
				"R", "r", "H", "V":
					var l := q.inv * tip
					if absf(l.x - q.K.ox) > q.K.dx + 0.02 or absf(l.z) > 1.4: continue
					l.z = clampf(l.z, -1.0, 1.1)
					var h := Snap._rise(q, q.X * l) - 0.01
					if tip.y > h and tip.y < h + 1.0: shut = true
		var e := 0.0
		if on or tee: o[3 + i] = GOES_ON
		elif post or corner:
			if not shut: e = OUT
			elif post: o[3 + i] = GOES_ON
			else: e = BEAM
		elif bay > 0.0: e = bay
		o[1 + i] += e * side
	return o

static func _rake(p: Build.Piece, R: Array[Build.Piece], r: float) -> PackedFloat32Array:
	var half := p.K.s[0].distance_to(p.K.s[1]) / 2.0
	var tan_ := (p.K.s[1].y - p.K.s[0].y) / (p.K.s[1].x - p.K.s[0].x)
	var o := PackedFloat32Array([r, -half, half, CUT, CUT, tan_, 0.0])
	var foot := p.X * p.K.s[0]
	var head := p.X * p.K.s[1]
	var way := p.X.basis.x
	var some := false
	var tied := false
	for q in R:
		if q == p: continue
		if q.K.fam == "K" and q.X.basis.x.dot(way) > 0.99:
			if (q.X * q.K.s[1]).distance_squared_to(foot) < NEAR: o[3] = GOES_ON
			if (q.X * q.K.s[0]).distance_squared_to(head) < NEAR and q.k == p.k:
				o[4] = GOES_ON
				o[5] = 0.0
		elif q.K.fam == "B" and absf(q.y - foot.y) < 0.06 and absf(q.X.basis.x.dot(way)) > 0.99 and minf(_flat(q.X * q.K.s[0], foot), _flat(q.X * q.K.s[1], foot)) < NEAR: tied = true
		elif q.K.fam in ["W", "P", "G", "R", "B"]:
			for s in q.K.s: some = some or (q.X * s).distance_squared_to(foot) < NEAR
	if tied: o[3] = GOES_ON
	elif some and o[3] == CUT: o[1] -= OUT + 0.06
	return o

# ---------------------------------------------------------------- the log laid out

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if p.lie.is_empty(): p.lie = lie(p)
	return mesh(p.k, p.v, p.lie, _no(p.at))

## Which of the logs, and how it is rolled: by its place, no two side by side alike.
static func _no(at: Vector3) -> int: return posmod(roundi(at.x * 2.0) + roundi(at.z * 2.0) * 3 + roundi(at.y), 7) % 6

## The piece by itself, for the board and for what falls.
static func shape(k: String, v := 0) -> ArrayMesh:
	var K: Build.Kind = Build.KIND[k]
	if K.fam == "P": return mesh(k, 0, PackedFloat32Array([POST, 0.0, K.s[1].y, CUT, CUT, 0.0, 0.0]), v)
	var half := K.s[0].distance_to(K.s[1]) / 2.0
	return mesh(k, UNDER, PackedFloat32Array([BEAM if K.fam == "B" else RAKE, -half, half, CUT, CUT, 0.0, 0.0]), v)

static func mesh(k: String, v: int, L: PackedFloat32Array, no: int) -> ArrayMesh:
	var key := "%s %d %d" % ["post" if k == "postS" else k, v if k == "beam" else 0, no]
	for q in L: key += " %d" % roundi(q * 100.0)
	var m: ArrayMesh = _made.get(key)
	if m != null: return m
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	var K: Build.Kind = Build.KIND[k]
	var o := [PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()]
	if K.fam == "P": log_into(o, Transform3D(UPRIGHT, Vector3.ZERO), L, no)
	else:
		var along := (K.s[1] - K.s[0]).normalized()
		log_into(o, Transform3D(Basis(along, Vector3.BACK.cross(along), Vector3.BACK), (K.s[0] + K.s[1]) / 2.0 + Vector3(0, DY[v if k == "beam" else UNDER], 0)), L, no)
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = o[0]
	a[Mesh.ARRAY_NORMAL] = o[1]
	a[Mesh.ARRAY_CUSTOM0] = o[2]
	a[Mesh.ARRAY_INDEX] = o[3]
	m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

const UPRIGHT := Basis(Vector3.UP, Vector3.BACK, Vector3.RIGHT)      ## a log on end

## One log added to [corners, normals, colours, faces]: X says where its middle or its foot is and which way it goes (its x), L how it lies (see lie). As many logs end to end as it takes, each much as long as it was made.
static func log_into(o: Array, X: Transform3D, L: PackedFloat32Array, no: int) -> void:
	var r := L[0]
	var lo := L[1]
	var hi := L[2] + r * (absf(L[5]) + absf(L[6]))
	var askew := L[5] != 0.0 or L[6] != 0.0
	var some := maxi(1, roundi((hi - lo) / 2.7))
	var long := (hi - lo) / some
	for i in some:
		var short := long < 2.35
		var half := 1.0 if short else 1.4
		var logs := _apart("round%s%d" % ["A" if short else "B", (no + i) % 3], half)
		var mid := lo + long * (i + 0.5)
		var turn := (no / 3 * 7 + i * 5) * TAU / 18.0      # the same log rolled over, by whole steps of its corners
		var c := cos(turn)
		var s := sin(turn)
		for part in 3:
			if part == 1 and (i > 0 or L[3] == GOES_ON) or part == 2 and (i < some - 1 or L[4] == GOES_ON): continue
			var q: Array = logs[part]
			var push := mid + (0.0 if part == 0 else long / 2.0 - half if part == 2 else half - long / 2.0)
			var stretch := long / 2.0 / half if part == 0 else 1.0
			var n: int = o[0].size()
			var V := PackedVector3Array()
			for w: Vector3 in q[0]:
				var a := (w.y * c - w.z * s) * r / 0.16
				var b := (w.y * s + w.z * c) * r / 0.16
				var t := w.x * stretch + push
				V.append(Vector3(minf(t, L[2] + a * L[5] + b * L[6]) if askew else t, a, b))
			o[0].append_array(X * V)
			o[1].append_array(Transform3D(X.basis * Basis(Vector3.RIGHT, turn), Vector3.ZERO) * (q[1] as PackedVector3Array))
			o[2].append_array(q[2])
			for j: int in q[3]: o[3].append(n + j)

## A log's length and its two ends, each with corners, normals, colours and faces of its own.
static func _apart(name_: String, half: float) -> Array:
	if _logs.has(name_): return _logs[name_]
	var a := Shades.mesh(name_).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var o := []
	for part in 3: o.append([PackedVector3Array(), PackedVector3Array(), PackedByteArray(), PackedInt32Array()])
	var of := PackedInt32Array()
	var no := PackedInt32Array()
	for i in V.size():
		var part := 2 if V[i].x > half + 0.0004 else 1 if V[i].x < -half - 0.0004 else 0
		of.append(part)
		no.append(o[part][0].size())
		o[part][0].append(V[i])
		o[part][1].append(a[Mesh.ARRAY_NORMAL][i])
		o[part][2].append_array((a[Mesh.ARRAY_CUSTOM0] as PackedByteArray).slice(i * 4, i * 4 + 4))
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for t in range(0, I.size(), 3):
		var part := of[I[t]]
		if of[I[t + 1]] == part and of[I[t + 2]] == part: for j in 3: o[part][3].append(no[I[t + j]])
	_logs[name_] = o
	return o
