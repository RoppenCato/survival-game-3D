class_name Points
## The points a piece can be held by (Robin, 2026-12-29: "Building pieces should have snapping points like in valheim, shifting with Q"): its corners, the middles of its edges, its middle, foot and top.
## Of itself a piece finds its place (snap.gd). The first press of Q takes it by hand: from then on the point he holds it by goes to that point of what stands which is nearest to where he looks, however
## he has turned it with the wheel; Q goes on to the next point, Shift and Q back. R, or another kind of piece, and it finds its place by itself again.
## By hand a piece is always whole: nothing is cut to fit. The marks on the glass: src/ui/points.gd.

const NEAR := 1.25               ## so far from where he looks a point of what stands may be, and the piece goes to it
const STAYS := 0.14              ## the point it is at keeps it until another is so much nearer

static var pick := -1            ## which of its points; -1: it finds its place by itself
static var goes: Variant = null  ## where that point has been brought to, null: to no piece
static var to: Build.Piece       ## the piece it was brought to
static var _of := {}             ## Kind: its points

# ---------------------------------------------------------------- which points there are

## The points of a kind of piece, in the order Q goes through them: round its edge, then its middle.
static func of(K: Build.Kind) -> PackedVector3Array:
	if not _of.has(K): _of[K] = _make(K)
	return _of[K]

static func _make(K: Build.Kind) -> PackedVector3Array:
	var s := K.s
	var o := PackedVector3Array()
	match K.fam:
		"W": o = _round([s[0], s[1], s[3], s[2]])
		"E":
			var up := Vector3(0, K.box_half[0].y * 2.0, 0)
			o = PackedVector3Array([s[0], (s[0] + s[1]) / 2.0, s[1], s[1] + up, (s[0] + s[1]) / 2.0 + up, s[0] + up])
		"F", "f":
			o = _round([s[3], s[2], s[1], s[0]])
			o.append((s[0] + s[2]) / 2.0)
			for i in range(4, s.size()): o.append(s[i])
		"R", "r": o = _round([s[0], s[1], s[3], s[2]])
		"H", "V": o = _round([s[0], s[1], s[2], s[3]])
		"G": o = _round([s[0], s[1], s[2]])
		"I", "B": o = PackedVector3Array([s[0], (s[0] + s[1]) / 2.0, s[1]])
		"K": o = PackedVector3Array([s[0], (s[0] + s[1]) / 2.0, s[1]])
		"P": o = PackedVector3Array([Vector3.ZERO, s[1] / 2.0, s[1]])
		"S": o = PackedVector3Array([s[0], s[4], s[1], s[3], s[5], s[2]])
		_:       # a thing: its foot, and the middle of its top
			var h := K.box_half[0]
			o = PackedVector3Array([Vector3.ZERO])
			o.append_array(_round([Vector3(-h.x, 0, h.z), Vector3(h.x, 0, h.z), Vector3(h.x, 0, -h.z), Vector3(-h.x, 0, -h.z)]))
			o.append(Vector3(0, h.y * 2.0, 0))
	return o

static func _round(q: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in q.size():
		o.append(q[i])
		o.append((q[i] + q[(i + 1) % q.size()]) / 2.0)
	return o

## What such a point is called by one who looks that way (yaw): "top left corner", "foot", "far edge".
static func word(K: Build.Kind, i: int, a: float, yaw: float) -> String:
	var L := of(K)
	if i >= L.size(): return ""
	var lo := L[0]
	var hi := L[0]
	for q in L:
		lo = lo.min(q)
		hi = hi.max(q)
	var p := L[i] - (lo + hi) / 2.0
	var half := (hi - lo) / 2.0
	var tall := half.y > 0.2
	var up := "" if not tall else "top" if p.y > half.y * 0.6 else "foot" if p.y < -half.y * 0.6 else "middle"
	# how it lies to him who looks: to the right, and away
	var turn := Basis(Vector3.UP, a)
	var right := Vector3(-cos(yaw), 0, sin(yaw))
	var away := Vector3(sin(yaw), 0, cos(yaw))
	var w := turn * Vector3(p.x, 0, p.z)
	var wide := absf((turn * Vector3(half.x, 0, 0)).dot(right)) + absf((turn * Vector3(0, 0, half.z)).dot(right))
	var deep := absf((turn * Vector3(half.x, 0, 0)).dot(away)) + absf((turn * Vector3(0, 0, half.z)).dot(away))
	var side := "" if wide < 0.2 or absf(w.dot(right)) < wide * 0.4 else "right" if w.dot(right) > 0.0 else "left"
	var far := "" if deep < 0.2 or absf(w.dot(away)) < deep * 0.4 or tall and wide > deep else "far" if w.dot(away) > 0.0 else "near"
	if up == "middle" and (side or far): up = ""
	var words := [up, far, side].filter(func(x: String) -> bool: return x != "")
	if words.is_empty(): return "middle"
	var corner := (1 if far else 0) + (1 if side else 0) + (1 if up == "top" or up == "foot" and half.x + half.z > 0.3 else 0) > 1
	if words == ["foot"] or words == ["top"] or words == ["middle"]: return words[0]
	if K.fam in ["B", "I", "K", "P"]: return " ".join(words) + " end"
	return " ".join(words) + (" corner" if corner else " end" if wide > 0.2 and deep < 0.2 and not tall else " edge")

# ---------------------------------------------------------------- Q

static func auto() -> void:
	pick = -1
	goes = null
	to = null

## He takes it by hand as it stands now: by a point of it that lies at a point of what stands, the one nearest his look (o, d) if there are several.
static func begin(g: Snap.Ghost, o := Vector3.ZERO, d := Vector3.DOWN) -> void:
	var K: Build.Kind = Build.KIND[g.k]
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	var L := of(K)
	var m := INF
	pick = 0
	goes = null
	to = null
	for i in L.size():
		var w := X * L[i]
		var aside := ((w - o) - d * (w - o).dot(d)).length() * 0.02      # it says only which of those that meet
		for p in Build.near(w.x, w.z, 3.0):
			for q in of(p.K):
				var e := (p.X * q).distance_to(w)
				e = (0.0 if e < 0.02 else e) + aside
				if e < m:
					m = e
					pick = i
					goes = p.X * q
					to = p
	if m > 0.3:
		goes = null
		to = null

static func next(K: Build.Kind, by: int) -> void: pick = posmod(pick + by, of(K).size())

# ---------------------------------------------------------------- where it goes

## The ghost of a piece held by that point.
static func aim(K: Build.Kind, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, a: float) -> Snap.Ghost:
	var L := of(K)
	pick = mini(pick, L.size() - 1)
	var off := Basis(Vector3.UP, a) * L[pick]
	var best: Variant = null
	var who: Build.Piece = null
	var e := NEAR
	for p in Build.near(at.x, at.z, 3.4):
		if p.at.distance_squared_to(him) > 196.0: continue
		for q in of(p.K):
			var w := p.X * q
			var v := w - o
			var t := v.dot(d)
			if t < 0.5: continue
			var m := sqrt(maxf(0.0, v.length_squared() - t * t)) + maxf(0.0, t - at.t - 0.3) * 0.6 + maxf(0.0, at.t - 0.6 - t) * 0.3
			if p == at.p: m -= 0.10
			if goes != null and w.distance_squared_to(goes) < 0.0025: m -= STAYS
			if m < e:
				e = m
				best = w
				who = p
	goes = best
	to = who
	if best == null:
		# nothing to go to: the point lies over where he looks, and it stands there as it would by itself
		var s := Snap.Sight.new()
		for q in ["x", "y", "z", "t", "ground", "air", "p"]: s.set(q, at.get(q))
		s.x -= off.x
		s.z -= off.z
		if s.ground: s.y = Build.bed_at(s.x, s.z)
		return Snap._in_the_open(K, s, d, him, a, true)
	var g := Snap._ghost(K.k, best - off, a, 0.0)
	g.held = true
	g.e = maxf(0.0, e)
	return g

## The marks on the glass: {"mine": the points of the piece in hand, "now": which of them, "theirs": those of the piece it goes to, "goes": where to, or null}; {} when it finds its place by itself.
static func marks(X: Transform3D, K: Build.Kind) -> Dictionary:
	if pick < 0: return {}
	var mine := PackedVector3Array()
	for q in of(K): mine.append(X * q)
	var theirs := PackedVector3Array()
	if to != null and Build.of(to) != null: for q in of(to.K): theirs.append(to.X * q)
	return {"mine": mine, "now": mini(pick, mine.size() - 1), "theirs": theirs, "goes": goes}
