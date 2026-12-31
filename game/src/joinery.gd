class_name Joinery
## How a wall, a fence or a floor is put together for the room there is (Robin, 2026-12-29: "When you build the same kind of piece next to it, that would cut into it like pic 2, it should blend more naturally so
## it looks better"): the timbers of a piece are laid out anew for its width, whole wheels evenly along its band, whole planks, a brace only where it has room; and where two walls meet stands one post, not two.
## The shapes are taken apart by tools/art/joinery.gd ("joined.<kind>.<n>"), each with a list of its parts; what is put together here is kept, so each width costs its two milliseconds only once.
## Where a piece ends is the middle of the post it shares with the next: x0 and x1 of its cut (fit.gd), -1 and 1 when it is whole.

const KINDS := ["wall", "daub", "half", "window", "door", "elmW", "logs", "logBig", "stoneT", "stoneW", "fence", "wattle", "rail", "floor", "floorS", "floorBig", "floorE"]
const FRAME := ["wall", "daub", "half", "window", "door", "elmW"]     ## these stand between posts
const LOGS := ["logs", "logBig"]                                      ## the ends of their timbers stand out over the corner
const STONES := ["stoneT", "stoneW"]
enum {KEEP, POST, TONGUE, PEG, GONE, SPAN, OUTER, PLANK, BATTEN, STUD, BAY, BRACE, HOLE, PATCH, LINE, WHEEL, POINT, PLAIT, CLIP, STUB, LONG, CLAMP, LEG, BALUSTER, BOARD, NAIL, JOIST}
const ROLES := ["keep", "post", "tongue", "peg", "gone", "span", "outer", "plank", "batten", "stud", "bay", "brace", "hole", "patch", "line", "wheel", "point", "plait", "clip", "stub", "long", "clamp", "leg", "baluster", "board", "nail", "joist"]
## How it ends on either side: OWN: with a post of its own, the ends of its logs free; BARE: against the post or the end of another;
## ROUND: a wall between posts that meets another at a corner where he has laid none: the post they share is a thick round one (timbers.gd), and costs nothing.
enum {OWN, BARE, _TURN, ROUND}
const EAVES := 16            ## added to a ROUND end: it ends under a roof,
const TIED := 32             ## in the beams that cross at its head,
const STOUT := 64            ## is thicker, beside big logs,
const DOWN := 128            ## and goes down past the edge of the floor there, with the floor's own post to what that stands on: so many times 0.05 m
const OPEN := ["rail", "wattle", "stair"]      ## what no wall's post minds
const ON_STONES := 4         ## added to how it ends on the left: it stands on a stone footing, and its sill, or its lowest log, goes down between the stones: a log that only lay on them let a line of daylight in all along the floor
const BOARDED := 8           ## the same: a floor lies on it, and its thick top log, which stands 3 cm over the wall's height, does not come up through the boards
const RUNS := 16             ## added to how the logs of a wall end: they run on past the corner to those of the wall round it, which is pushed out so many steps (dress.gd, `knot`),
const UPTO := 64             ## the rows of them whose middle lies no higher than so many times 0.1 m, and no part of them higher
const CLASPS := 4096         ## and more, what they end in where they do not cross others: log_walls.gd says it
const TWO_BAYS := 1.30       ## a wall narrower than this has no stud in its middle
const POSTS := 0.085         ## half a post
const KEPT := 260            ## so many are kept; what stands keeps its own besides

static var _made := {}       ## what has been put together: its key -> the shape
static var _parts := {}      ## the list of a shape's parts, ten numbers each: from which corner, to which, its role, its number in it, from x, to x, from y, to y, from z, to z

static func knows(k: String) -> bool: return k in KINDS

## The shape of a piece of this kind, as much of it as there is room for.
## of: the wall with a hole in it that it is drawn from, instead of the whole one (opening.gd).
static func shape(k: String, v: int, c: Fit.Cut = null, l := OWN, r := OWN, of := "") -> ArrayMesh:
	var side := 0.5 if k == "floorS" else 1.0
	var x0 := -side
	var x1 := side
	var z0 := -side
	var z1 := side
	if c != null:
		x0 = snappedf(maxf(x0, c.x0), 0.01)
		x1 = snappedf(minf(x1, c.x1), 0.01)
		z0 = snappedf(maxf(z0, c.z0), 0.01)
		z1 = snappedf(minf(z1, c.z1), 0.01)
	var low := (k in FRAME or k in LOGS) and l & ON_STONES != 0
	var under := k in LOGS and l & BOARDED != 0
	var posts := [l & ~ON_STONES if l & 3 == ROUND else 0, r if r & 3 == ROUND else 0]
	var goes := [l / CLASPS, r / CLASPS] if k in LOGS else [0, 0]      # log on log over the joint, or an upright round them (log_walls.gd)
	if k in LOGS:
		l %= CLASPS
		r %= CLASPS
	var on := PackedFloat32Array()
	if k in LOGS and (l >= RUNS or r >= RUNS): on = PackedFloat32Array([x0, (l / RUNS & 3) * Dress.STEP, l / UPTO * 0.1, x1, (r / RUNS & 3) * Dress.STEP, r / UPTO * 0.1])
	l = BARE if posts[0] else l & 3
	r = BARE if posts[1] else r & 3
	if k in LOGS: pass
	elif not k in FRAME:
		l = OWN
		r = OWN
	if k == "daub" and v == 2 and x1 - x0 < TWO_BAYS: v = 1      # no room for the bare patch in the clay: the same without it
	var name_ := "joined.%s.%d" % [k, v] if of == "" else of
	var key := "%s %d %d %d %d %d %d %s%s" % [name_, roundi(x0 * 100), roundi(x1 * 100), roundi(z0 * 100), roundi(z1 * 100), l, r, low, " under" if under else ""]
	if goes[0] or goes[1]: key += " %d %d" % goes + (" %.2f %.2f %.2f %.2f" % [c.high(x0), c.high(x0 + 0.3), c.high(x1 - 0.3), c.high(x1)] if c and (goes[0] > 4 or goes[1] > 4) else "")
	if posts[0] or posts[1]: key += " %s %.2f %.2f" % [posts, c.high(x0) if c else 9.0, c.high(x1) if c else 9.0]
	if on: key += str(on)
	var m: ArrayMesh = _made.get(key)
	if m != null: return m
	var src := Shades.mesh(name_) if of == "" else Opening.source(of)
	if src == null: return Shades.mesh("piece.%s.%d" % [k, v])
	if _made.size() > KEPT: _made.erase(_made.keys()[0])
	var logs := []
	for i in 2: if posts[i]: logs.append(_round_post(k, c, x0 if i == 0 else x1, posts[i]))
	m = _put_together(src, name_, _lay_out(k, name_, src, Vector4(x0, x1, z0, z1), side, l, r, low), logs, on, [k, x0, x1, goes, c, low])
	if under: m = Masonry._under_boards(m)
	_made[key] = m
	return m

static var _arrays := {}      ## the corners and faces of a shape, asked of the card once

static func parts(src: ArrayMesh, name_: String) -> PackedFloat32Array:
	if not _parts.has(name_): _parts[name_] = src.get_meta("parts")
	return _parts[name_]

## Every part has a stretch and a shift along each axis; those that go are drawn together into one point, so the triangles stay as they are.
## on: from which end how far its rows run on, and how high up: left and right. goes: what the logs of a wall end in (log_walls.gd).
static func _put_together(src: ArrayMesh, name_: String, L: PackedVector3Array, logs := [], on := PackedFloat32Array(), goes := []) -> ArrayMesh:
	if not _arrays.has(name_): _arrays[name_] = src.surface_get_arrays(0)
	var a: Array = _arrays[name_].duplicate()
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var P := parts(src, name_)
	var out := PackedVector3Array()
	var from := 0                    # what has not been moved goes over in one piece
	for i in P.size() / 10:
		var s := L[i * 3]
		var o := L[i * 3 + 1]
		var clip := L[i * 3 + 2]
		if s == Vector3.ONE and o == Vector3.ZERO and clip == Vector3.ZERO: continue
		var v0 := int(P[i * 10])
		var v1 := int(P[i * 10 + 1])
		if v0 > from: out.append_array(V.slice(from, v0))
		from = v1
		var some := Transform3D(Basis.from_scale(s), o) * V.slice(v0, v1)
		if clip != Vector3.ZERO: for j in some.size(): some[j].x = clampf(some[j].x, clip.x, clip.y)
		out.append_array(some)
	if from < V.size(): out.append_array(V.slice(from))
	for e in on.size() / 3:
		var x := on[e * 3]
		if on[e * 3 + 1] == 0.0: continue
		var s := -1.0 if e == 0 else 1.0
		for i in P.size() / 10:
			if (P[i * 10 + 6] + P[i * 10 + 7]) / 2.0 > on[e * 3 + 2]: continue
			for j in range(int(P[i * 10]), int(P[i * 10 + 1])):
				var far := (out[j].x - x) * s + 0.35      # its last foot is drawn out: a window's frame stays where it is
				if far <= 0.0: continue
				out[j].x += s * on[e * 3 + 1] * minf(far / 0.35, 1.0)
				if far > 0.30: out[j].y = minf(out[j].y, on[e * 3 + 2] + 0.07)
	a[Mesh.ARRAY_VERTEX] = out
	if goes and (goes[3][0] or goes[3][1]): LogWalls.lay(a, name_, goes[0], P, L, goes[1], goes[2], goes[3], goes[4], goes[5])
	if logs:
		var o := [out, a[Mesh.ARRAY_NORMAL].duplicate(), a[Mesh.ARRAY_CUSTOM0].duplicate(), a[Mesh.ARRAY_INDEX].duplicate()]
		for q: Array in logs: Timbers.log_into(o, q[0], q[1], q[2])
		for i in 4: a[[Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_INDEX][i]] = o[i]
		a[Mesh.ARRAY_TANGENT] = null      # a packed shape gives some, and nothing reads them
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	return m

## The round post at a corner of the house, by what its end says of it: [where, how it lies, which log].
static func _round_post(k: String, c: Fit.Cut, x: float, how: int) -> Array:
	var high: float = Build.KIND[k].s[2].y
	if c: high = minf(high, c.high(x))
	high -= 0.30 if how & TIED else 0.10 if how & EAVES else 0.0
	return [Transform3D(Timbers.UPRIGHT, Vector3(x, 0, 0)), PackedFloat32Array([Timbers.POST - 0.005 + (0.04 if how & STOUT else 0.0), -0.05 * (how / DOWN), high, Timbers.CUT, Timbers.CUT, 0.0, 0.0]), 1 if x < 0.0 else 4]

# ---------------------------------------------------------------- where each part goes

## Three vectors for each part: its stretch, its shift, and between which x it is cut off (nought: nowhere).
static func _lay_out(k: String, name_: String, src: ArrayMesh, box: Vector4, side: float, l: int, r: int, low := false) -> PackedVector3Array:
	var P := parts(src, name_)
	var x0 := box.x
	var x1 := box.y
	var w := x1 - x0
	var mid := (x0 + x1) / 2.0
	var h := w / 2.0
	var full := w > 1.97 * side and box.w - box.z > 1.97 * side
	var out := PackedVector3Array()
	var n := P.size() / 10
	out.resize(n * 3)
	# the planks of each row it has room for, and where they would lie: [how many, from, to]
	var rows := {}
	for role: int in [PLANK, BOARD]:
		var a := 2 if role == BOARD else 0
		for i in n:
			if P[i * 10 + 2] != role: continue
			var g := int(P[i * 10 + 3]) if role == PLANK else 0
			if not rows.has(g): rows[g] = []
			var lo := P[i * 10 + 4 + a * 2]
			var hi := P[i * 10 + 5 + a * 2]
			if role == BOARD and rows[g].any(func(q: Vector2) -> bool: return absf(q.x + q.y - lo - hi) < 0.12): continue
			rows[g].append(Vector2(lo, hi))
	var take := {}
	for g: int in rows:
		var L: Array = rows[g]
		L.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x + p.y < q.x + q.y)
		var room := w if not k.begins_with("floor") else box.w - box.z
		var some := clampi(roundi(L.size() * room / (2.0 * side)), 1, L.size())
		take[g] = Vector3(some, L[0].x, L[some - 1].y)
	var band0 := x0 + POSTS + 0.015
	var band1 := x1 - POSTS - 0.015
	var W := band1 - band0
	var wheels := clampi(roundi(W / 0.45), 1, 4) if W > 0.26 else 0
	for i in n:
		var role := int(P[i * 10 + 2])
		var g := int(P[i * 10 + 3])
		var lo := Vector3(P[i * 10 + 4], P[i * 10 + 6], P[i * 10 + 8])
		var hi := Vector3(P[i * 10 + 5], P[i * 10 + 7], P[i * 10 + 9])
		var at := (lo.x + hi.x) / 2.0
		var s := Vector3.ONE
		var o := Vector3.ZERO
		var clip := Vector3.ZERO
		var gone := false
		var end := x0 if at < 0.0 else x1           # the end it is at,
		var how := l if at < 0.0 else r             # how that one ends,
		var off := end - (-side if at < 0.0 else side)      # and how far it has moved
		match role:
			KEEP:
				gone = not full
				if k == "floorP" and lo.y < -0.2 and x0 > -0.51 and x1 < 0.51:      # half a floor stands on posts of its own (Build.corner)
					gone = false
					o = Vector3(end - signf(at), 0, (box.z if lo.z + hi.z < 0.0 else box.w) - signf(lo.z + hi.z))
			GONE: gone = true
			POST:
				gone = how != OWN
				s.x = 2.0 * POSTS / (hi.x - lo.x)
				o.x = end - at * s.x
			PEG:
				gone = how != OWN
				o.x = end - at
			TONGUE:
				gone = how != OWN
				o.x = off
			SPAN:
				var a := x0 + (lo.x + 1.0) * 0.4 if k in FRAME else mid + lo.x * h
				var b := x1 - (1.0 - hi.x) * 0.4 if k in FRAME else mid + hi.x * h
				s.x = (b - a) / (hi.x - lo.x)
				o.x = a - lo.x * s.x
			OUTER:
				if at < 0.0:
					s.x = (hi.x - x0 - 0.04) / (hi.x - lo.x)
					o.x = hi.x - hi.x * s.x
				else:
					s.x = (x1 - 0.04 - lo.x) / (hi.x - lo.x)
					o.x = lo.x - lo.x * s.x
			PLANK, BATTEN:
				var q: Vector3 = take[g]
				s.x = (w - 0.08) / (q.z - q.y)
				o.x = x0 + 0.04 - q.y * s.x
				gone = at > q.z - 0.03 if role == BATTEN else at > q.z
			STUD:
				o.x = mid - at
				gone = w < TWO_BAYS
			BAY, BRACE:
				if g < 2 and w < TWO_BAYS:
					gone = g == 1
					s.x = w
					o.x = x1
				else:
					s.x = h
					o.x = mid
				if role == BRACE and s.x < 0.55: gone = true
				if role == BAY and k == "daub" and hi.x - lo.x > 0.5 and hi.y - lo.y < 0.3:      # a rail goes on into the post, whosever it is: it ended 4 cm short of it (three judges, 2026-12-31)
					var a := lo.x * s.x + o.x
					var b := hi.x * s.x + o.x
					if at < 0.0 or w < TWO_BAYS: a = x0 + 0.03
					if at > 0.0: b = x1 - 0.03
					s.x = (b - a) / (hi.x - lo.x)
					o.x = a - lo.x * s.x
			HOLE, LINE:
				s.x = h
				o.x = mid
			PATCH:
				o.x = mid + 0.205 - 0.205 * h
				gone = w < 0.95
			WHEEL:
				gone = g >= wheels
				if not gone: o.x = band0 + (g + 0.5) * W / wheels - (-0.63 + 0.42 * g)
			POINT:
				gone = g > maxi(wheels, 0)
				var to := mid if wheels == 0 else band0 + 0.02 + g * (W - 0.04) / wheels
				if wheels and W / wheels < 0.29: gone = true
				o.x = to - (-0.84 + 0.42 * g)
			PLAIT:
				var m := clampi(roundi(W / 0.215), 1, 8)
				s.x = W / (m * 0.21)
				o.x = band0 + 0.84 * s.x
				clip = Vector3(band0 - 0.02, band1 + 0.02, 0)
			CLIP:
				if full: pass
				else:
					var m := clampi(roundi(w / 0.287), 1, 7)
					var u := w / (m * 0.287)
					if hi.x - lo.x < 0.12:      # a stake
						gone = at > -1.0 + m * 0.287
						o.x = x0 + (at + 1.0) * u - at
					else:
						s.x = u
						o.x = x0 + u
						clip = Vector3(x0 - 0.02, x1 + 0.02, 0)
			STUB:
				gone = how == BARE
				o.x = off
			LONG:
				var out_ := (l if g == 0 else r) == OWN
				var a := x0 + (lo.x + 1.0 if g == 0 and out_ else 0.0)
				var b := x1 + (hi.x - 1.0 if g == 1 and out_ else 0.0)
				s.x = (b - a) / (hi.x - lo.x)
				o.x = a - lo.x * s.x
			CLAMP:
				var a := maxf(lo.x, x0)
				var b := minf(hi.x, x1)
				if lo.x < -0.95 and x0 < -0.99: a = lo.x
				if hi.x > 0.95 and x1 > 0.99: b = hi.x
				if b - a < 0.02: gone = true
				elif a != lo.x or b != hi.x:
					s.x = (b - a) / (hi.x - lo.x)
					o.x = a - lo.x * s.x
			LEG:
				if w < 1.25:
					gone = at > 0.0
					o.x = mid + 0.605
				else: o.x = mid + (-0.605 if at < 0.0 else 0.605) * (h - 1.0)
			BALUSTER:
				o.x = mid + at * h - at
				gone = w < 1.1 and i % 2 == 1
			BOARD, NAIL, JOIST:
				# across its boards whole rows, along them each as far as there is room
				if role == JOIST:
					if absf(at) > 0.5 * side:
						o.x = off
						gone = w < 0.5 * side and at > 0.0
					else:
						o.x = mid
						gone = w < 1.1 * side
					s.z = (box.w - box.z) / (2.0 * side)
					o.z = (box.z + box.w) / 2.0
				else:
					var q: Vector3 = take[0]
					gone = g >= int(q.x)
					var u := (box.w - box.z) / (q.z - q.y)
					if role == BOARD:
						if not full:
							s.z = u
							o.z = box.z - q.y * u
						var a := maxf(lo.x, x0)
						var b := minf(hi.x, x1)
						if b - a < 0.03: gone = true
						elif a != lo.x or b != hi.x:
							s.x = (b - a) / (hi.x - lo.x)
							o.x = a - lo.x * s.x
					else:
						var z := (lo.z + hi.z) / 2.0
						if not full: o.z = box.z + (z - q.y) * u - z
						if absf(at) > 0.6 * side: o.x = off
						elif at < x0 + 0.05 or at > x1 - 0.05: gone = true
						if w < 0.4 * side and at > 0.0: gone = true
		if low and lo.y < 0.03 and hi.y < (0.45 if k in LOGS else 0.3) and hi.y - lo.y > 0.05:
			s.y = (hi.y - lo.y + 0.09) / (hi.y - lo.y)
			o.y = hi.y - hi.y * s.y
		if gone:
			s = Vector3.ZERO
			o = Vector3(clampf(mid, x0, x1), minf(0.3, hi.y), (box.z + box.w) / 2.0 if role >= BOARD else 0.0)
			clip = Vector3.ZERO
		out[i * 3] = s
		out[i * 3 + 1] = o
		out[i * 3 + 2] = clip
	return out

# ---------------------------------------------------------------- where two of them meet

## How high a wall stands at one of its ends: from, to. side -1: its left, 1: its right.
static func reach(p: Build.Piece, side: float) -> Vector2:
	var x := p.K.s[0].x if side < 0.0 else p.K.s[1].x
	var high := 0.0 if p.K.fam == "W" else float(p.K.w[0][3])
	for q in p.K.s: if absf(q.x - x) < 0.001: high = maxf(high, q.y)
	return Vector2(p.y, p.y + high)

## The places of its two ends on the ground plan.
static func ends(p: Build.Piece) -> Array[Vector3]: return [p.X * p.K.s[0], p.X * p.K.s[1]]

## How a piece ends on its left and on its right, by what stands there.
static func meets(p: Build.Piece, R: Array[Build.Piece]) -> Vector2i:
	var o := Vector2i(OWN, OWN)
	var its_own := Opening.like(p)      # a window is of the wall it is set in
	var frame := its_own in FRAME
	var logs := its_own in LOGS
	if not frame and not logs: return o      # those of stone: masonry.gd
	var under := BOARDED if logs and R.any(func(q: Build.Piece) -> bool: return q.K.fam in ["F", "f"] and Masonry._covers(q, p)) else 0
	var knots := Vector2i.ZERO
	if logs:
		for i in 2:
			var q := Dress.knot(p, -1.0 if i == 0 else 1.0, R)
			if q != null: knots[i] = RUNS * absi(q.out) + UPTO * Dress.rows_to(q)
			elif p.out: knots[i] = -1
		if p.out: return Vector2i(BARE + LogWalls.OPEN * CLASPS if knots.x < 0 else knots.x, BARE + LogWalls.OPEN * CLASPS if knots.y < 0 else knots.y) + Vector2i(under, 0)      # its cheeks have posts
	var E := ends(p)
	for i in 2:
		var on := 0                  # which joint it is, where the logs go on into the next piece
		var into := 0                # what clasps them
		var at := E[i]
		var mine := reach(p, -1.0 if i == 0 else 1.0)
		var turns := false
		var stout := 0
		for q in R:
			if q == p or absf(q.x - at.x) > 1.3 or absf(q.z - at.z) > 1.3: continue
			if q.k == "found":
				if (frame or logs) and absf(q.y + q.K.dy0 - p.y) < 0.06: o.x |= ON_STONES
				continue
			if q.K.fam == "P":
				if p.out == 0 and (frame or logs) and Vector2(q.x - at.x, q.z - at.z).length_squared() < 0.004 and q.y < mine.x + 0.06 and q.y + float(q.K.w[0][3]) > mine.y - 0.06:
					o[i] = o[i] & ON_STONES | BARE
					into = LogWalls.ROUND
				continue
			if q.K.fam != p.K.fam: continue
			var F := ends(q)
			var j := 0 if Vector2(F[0].x - at.x, F[0].z - at.z).length_squared() < Vector2(F[1].x - at.x, F[1].z - at.z).length_squared() else 1
			if Vector2(F[j].x - at.x, F[j].z - at.z).length_squared() > 0.0036: continue
			if (p.out or q.out) and not Dress.alike(p, q):
				if q.y > mine.y - 0.3 or q.y + q.K0.s[2].y < mine.x + 0.3: continue      # over it or under it
				# one of them stands aside: each has its own post, and a corner of the house its round one
				var across := absf(sin(q.a - p.a)) > 0.1
				turns = turns or p.out == 0 and across
				if logs and not across: o[i] = o[i] & ON_STONES | BARE
				continue
			var other := Opening.like(q)
			if other == "logBig": stout = STOUT
			var its := reach(q, -1.0 if j == 0 else 1.0)
			if its.x > mine.x + 0.06 or its.y < mine.y - 0.06: continue      # it does not cover all of this end
			var line := absf(sin(q.a - p.a)) < 0.1
			turns = turns or not line
			if logs:
				if line or other in FRAME: o[i] = o[i] & ON_STONES | BARE
				if other in FRAME: into = LogWalls.ROUND if not line else maxi(into, LogWalls.SQUARED)
				elif line and Masonry.is_(q): into = into if into else LogWalls.STONE
				elif line and other == its_own and absf(q.y - p.y) < 0.02: on = LogWalls.GOES_ON + LogWalls.joint(p, at, q, F[j])
			elif other in FRAME:
				var both := mine.x <= its.x + 0.06 and mine.y >= its.y - 0.06
				if not both or q.id < p.id: o[i] = o[i] & ON_STONES | BARE      # one post for the two: the taller wall's, or that of the one laid first
		if logs:
			if turns and into: into = LogWalls.ROUND       # the post is the house's corner, a round one
			if o[i] & 3 == BARE: o[i] += (into if into else on if on else LogWalls.OPEN) * CLASPS
		if frame and turns and o[i] & 3 == OWN: o[i] += ROUND + stout + _head_and_foot(at, mine)
	o.x += under
	return o + knots

## What is at the foot and over the head of a corner's post.
static func _head_and_foot(at: Vector3, tall: Vector2) -> int:
	var o := 0
	var down := 0.0
	var on := false
	for q in Build.near(at.x, at.z, 1.7):
		var l := q.inv * at
		match q.K.fam:
			"F", "f": if absf(q.y - at.y) < 0.1 and absf(l.x - q.K.ox) < q.K.dx + 0.1 and l.z > minf(q.K.dz0, q.K.dz1) - 0.1 and l.z < maxf(q.K.dz0, q.K.dz1) + 0.1:
				down = maxf(down, 0.20)
				for i in q.deep.size(): if q.k == "floorP" and Timbers._flat(q.X * Build.corner(q.K.cut, i), at) < Timbers.NEAR: down = maxf(down, q.deep[i])
			"W": if absf(q.y + q.K.s[2].y - at.y) < 0.1 and ends(q).any(func(e: Vector3) -> bool: return Timbers._flat(e, at) < Timbers.NEAR): on = true
			"B": if absf(q.y - tall.y) < 0.06 and q.v == Timbers.UNDER and absf(l.z) < 0.07 and l.x > q.K.s[0].x - 0.07 and l.x < q.K.s[1].x + 0.07: o |= TIED
			"R", "H", "V": if absf(l.x - q.K.ox) < q.K.dx + 0.12 and absf(l.z - q.K.oz) < (q.K.rz if q.K.corner == 3 else 1.0) + 0.12 and absf(Snap._rise(q, at) - tall.y) < 0.15: o |= EAVES
	return o if on else o + DOWN * ceili(down / 0.05)
