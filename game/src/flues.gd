class_name Flues
## Where the smoke of his fire goes when no ridge is over it (Robin, 2026-12-31: "We need to make it possible to build a fire/fireplace/firebed indoors. But it needs to follow some rules so it doesnt get "smoky" inside. Maybe a
## chimney should be added automatically in the roof above?"). A fire with a roof anywhere over it has its way out by itself, and he never has to think of it:
## under a slope a mouth of clay hangs below the straw and a chimney stands on the roof over it; under a floor a hood hangs over the fire and a flue goes up from it through every storey and the roof. By a wall it goes up along that.
## What is in its way it goes round, to one side or with a knee; it goes through floors and roofs and through nothing else, never through a ridge, a beam, a stair, before a door or a window. Only where there is no way at all the fire will
## not stand there, and why.gd says what is in the way of its chimney.
##
## Nothing of it is saved: the way is worked out from what stands and from nothing else, the same whatever was laid first, whenever anything has been laid or taken (hearths.gd asks, a fire a frame). It is drawn as a part of the fire
## (Build.Piece.trim) and stops him as a post does (stops), so it goes when the fire goes. The shapes are tools/sculpt/flues.py.
##
## Main calls: Flues.find(mouth) -> Way, Flues.dress(way, look, fire) -> where the smoke comes out, Flues.hinders(ghost) -> why a piece will not stand for a chimney's sake, or "".

enum {AIR, OUT, SHUT}       ## there is nothing over it; it has a way; there is none

const HALF := 0.27          ## half as broad as a flue,
const CLEAR := 0.03         ## so much air round it
const LEAN := 1.45          ## a wall whose face is no farther than this from the middle of a fire: its flue goes up along it
const ASIDE := 1.15         ## so far aside from over the fire a hood leads at the most,
const OPEN := 1.6           ## and the mouth under a slope
const KNEE := 1.05          ## and one knee
const BENT := 0.8           ## which it would rather do without by so much
const STEP := 0.25
const MOUTH := 0.90         ## the mouth hangs so far under the top of the straw there
const WIDE := 0.50          ## and is so wide each way
const HOOD := 0.72          ## so high is a hood,
const NECK := 2.55          ## and its neck so high over the floor at the most
const BUILT := 2.30         ## the same where it is built on the fireplace itself,
const BACK := 0.13          ## whose neck lies so far behind its middle
const RING := 0.50          ## the roof is even so far round a chimney
const UP := 1.0             ## on a floor without a roof over it yet the chimney begins so high
const HEAD := 1.45          ## and it stands so high over the roof, with its lid
const MARGIN := 0.60        ## a hood reaches so far past the middle of its fire
const LONG := 3.6           ## and is no longer than this: over a longer row there are more
const SLIT := 0.80          ## between a flue and a wall one goes through this and no less

const PASS := ["F", "f", "R", "r", "H", "V"]
const NAMES := ["flueClay0", "flueClay1", "flueStone0", "flueStone1", "flueHoodClay", "flueHoodStone", "flueMouth", "flueHeadClay0", "flueHeadClay1", "flueHeadStone0", "flueHeadStone1", "flueCollar", "flueFrame"]

## One or more fires that smoke together.
class Mouth:
	var at := Vector3.ZERO      ## their middle, on what they stand on
	var a := 0.0                ## square with the boards or the wall: x along the row
	var half := Vector2.ZERO    ## from there to the middle of the farthest fire, along x and z
	var own: Array = []
	var built := false          ## a fireplace, with a hood of its own at its back (-z)
	var stone := false          ## it is of stone itself

class Way:
	var kind := AIR
	var m: Mouth
	var stone := false                 ## of the kind of the house
	var legs := PackedVector3Array()   ## the middle line of the flue, from the neck of its hood to where its head stands
	var floors := PackedVector3Array() ## where it goes through a floor,
	var roofs: Array = []              ## and through a roof: [where, how that rises along the world's x and z, whether it is of sod, how it is turned]
	var on_deck := false               ## it ends over a floor: there is no roof there yet
	var hood: Array = []               ## the hood under a floor: [the middle of its mouth, half of that along x and z]
	var mouth := Vector3.INF           ## the mouth under a slope
	var joins := false                 ## another's flue goes up there: only the hood is its own,
	var up: Way                        ## and that is its
	var what: Build.Piece              ## SHUT: what is in its way,
	var low := false                   ## or that the roof comes down on the fireplace itself

	func top() -> Vector3: return legs[-1] + Vector3(0, Flues.HEAD, 0) if legs.size() else Vector3.INF

static var ways := {}           ## the fire that has it -> its ways out, as they are drawn

# ---------------------------------------------------------------- what is there

class Col:
	var x := 0.0
	var z := 0.0
	var cuts: Array = []        ## what it would go through, from below: [how high, whether that is a roof, how it rises, sod, turned]
	var bars: Array = []        ## and what it may not: [from, to, the piece]

	func bar(y0: float, y1: float) -> Array:
		var o: Array = []
		for b: Array in bars: if b[0] < y1 and b[1] > y0 and (o.is_empty() or b[0] < o[0]): o = b
		return o

static var _bars: Array = []    ## [into its own axes, half its size, whether it stands upright, the piece, whether that is only the room it needs, its middle's x and z, how far it reaches from there, how far a flue reaches from its own middle toward it]
static var _walls: Array = []   ## those of them that are walls
static var _decks: Array = []       ## the floors over it: [the piece, its x and z, how far it reaches, squared]
static var _slopes: Array = []      ## and the roofs, the same
static var _cells := {}             ## and of all these what matters in one square metre: [bars, floors, roofs]
static var _cols := {}
static var _from := Vector3.ZERO
static var _a := 0.0
static var _soft := 0

static func _bar(X: Transform3D, h: Vector3, q: Build.Piece, room := false) -> void:
	var up := X.basis.y.y > 0.999
	var c := X.affine_inverse().origin
	var g := HALF * (absf(X.basis.x.x * cos(_a) - X.basis.z.x * sin(_a)) + absf(X.basis.x.x * sin(_a) + X.basis.z.x * cos(_a))) if up else HALF
	var b := [X, h, up, q, room, c.x, c.z, (Vector2(h.x, h.z).length() if up else h.length()) + 0.45, g]
	_bars.append(b)
	if not room and q.K.fam in ["W", "G"]: _walls.append(b)

## What stands about a fire. extra: a piece not laid yet. soft: for a fire that stands already and has no way left, when he has built or taken away round it: 1 what lies and hangs about loose is no hindrance; 2 nor is the room before a
## door, a window, a stair, and half through the edge of a floor will do; 3 nor anything but walls and roofs. So its smoke never stays in the house.
static func _gather(m: Mouth, extra: Build.Piece, soft: int) -> void:
	_bars = []
	_walls = []
	_decks = []
	_slopes = []
	_cells = {}
	_cols = {}
	_from = m.at
	_a = m.a
	_soft = soft
	var r := OPEN + KNEE + 0.4 + maxf(m.half.x, m.half.y)
	var L := Build.near(m.at.x, m.at.z, r + 1.5)
	if extra != null: L.append(extra)
	for q in L:
		if q in m.own or Vector2(q.x - m.at.x, q.z - m.at.z).length() > r + minf(q.K.r, 4.0): continue
		var K := q.K
		if K.fam in PASS:
			if q.y + maxf(maxf(K.dy0, K.dy1), K.up) > m.at.y + 1.2: (_decks if K.fam in ["F", "f"] else _slopes).append([q, q.x, q.z, pow(maxf(K.r, 1.5) + 0.15 + maxf(maxf(q.past.x, q.past.y), maxf(q.past.z, q.past.w)), 2.0)])
			continue
		if K.fam == "U" or q.k == "slip" or q.k in Build.FLAT or Build.tall(q).y < m.at.y + 0.6: continue
		if soft > 2 and K.fam != "W": continue
		if soft and (K.thing != "" or K.fam == "N" or q.k in Build.HUNG or Decor.knows(q.k)): continue
		for i in q.bi.size(): _bar(q.bi[i], K.box_half[i], q)
		if soft > 1: continue
		if q.k == "gate": _room(q, Vector3(0, 1.2, 0), Vector3(1.5, 1.2, 1.7))
		elif K.leaf: _room(q, Vector3(0, 1.1, 0), Vector3(0.62, 1.1, 1.15))
		elif q.k == "window": _room(q, Vector3(0, 1.5, 0), Vector3(0.55, 0.62, 0.75))
		elif K.fam == "S":      # who goes up it, and where he sets out and comes to
			_room(q, Vector3(0, 2.4 - q.foot / 2.0, 0), Vector3(0.62, 2.4 + q.foot / 2.0, 1.2))
			_room(q, Vector3(0, 1.0 - q.foot, 1.65 + q.far), Vector3(0.55, 1.0, 0.45))
			_room(q, Vector3(0, 3.8, -1.65), Vector3(0.55, 1.0, 0.45))
	for p: Build.Piece in ways:      # and the chimneys that were there before it
		if p in m.own or m.own[0].id > 0 and p.id > m.own[0].id or absf(p.x - m.at.x) > r + 2.0 or absf(p.z - m.at.z) > r + 2.0 or Build.of(p) != p: continue
		for w: Way in ways[p]:
			for t: Array in _posts(w): _bar(Transform3D(Basis(Vector3.UP, w.m.a), Vector3(t[0], (t[2] + t[3]) / 2.0, t[1])).affine_inverse(), Vector3(HALF, (t[3] - t[2]) / 2.0, HALF), p)
			if w.hood: _bar(Transform3D(Basis(Vector3.UP, w.m.a), w.hood[0] + Vector3(0, HOOD / 2.0, 0)).affine_inverse(), Vector3(w.hood[1].x, HOOD / 2.0, w.hood[1].y), p)

static func _cell(x: float, z: float) -> Array:
	var key := Vector2i(floori(x), floori(z))
	if _cells.has(key): return _cells[key]
	var o := [[], [], []]
	var cx := key.x + 0.5
	var cz := key.y + 0.5
	for b: Array in _bars:
		var dx: float = b[5] - cx
		var dz: float = b[6] - cz
		var r: float = b[7] + 1.4      # (and what a slit is to it)
		if dx * dx + dz * dz < r * r: o[0].append(b)
	for i in 2: for e: Array in [_decks, _slopes][i]:
		var dx: float = e[1] - cx
		var dz: float = e[2] - cz
		var r: float = sqrt(e[3]) + 0.72
		if dx * dx + dz * dz < r * r: o[i + 1].append(e)
	_cells[key] = o
	return o

static func _room(q: Build.Piece, at: Vector3, half: Vector3) -> void: _bar((q.face() * Transform3D(Basis.IDENTITY, at)).affine_inverse(), half, q, true)

## From where to where an upright line goes through one, made wider by r; x over y: it does not.
static func _span(b: Array, x: float, z: float, r: float) -> Vector2:
	var X: Transform3D = b[0]
	var o := X * Vector3(x, 0, z)
	var h: Vector3 = b[1]
	if b[2]:
		return Vector2(1, -1) if absf(o.x) > h.x + r or absf(o.z) > h.z + r else Vector2(-h.y - o.y, h.y - o.y)
	var d := X.basis.y
	var t := Vector2(-1e9, 1e9)
	for i in 3:
		if absf(d[i]) < 1e-6:
			if absf(o[i]) > h[i] + r: return Vector2(1, -1)
			continue
		var u := (-h[i] - r - o[i]) / d[i]
		var v := (h[i] + r - o[i]) / d[i]
		t = Vector2(maxf(t.x, minf(u, v)), minf(t.y, maxf(u, v)))
	return t

## One upright line where a flue could go up.
static func _col(x: float, z: float) -> Col:
	var key := Vector2i(roundi(x * 50.0), roundi(z * 50.0))
	if _cols.has(key): return _cols[key]
	var c := Col.new()
	_cols[key] = c
	c.x = x
	c.z = z
	var N := _cell(x, z)
	for b: Array in N[0]:
		var dx: float = b[5] - x
		var dz: float = b[6] - z
		if dx * dx + dz * dz > b[7] * b[7]: continue
		var s := _span(b, x, z, b[8] + CLEAR - 0.005)
		if s.x < s.y and s.y > _from.y + 0.6: c.bars.append([s.x, s.y, b[3]])
	var at := Vector3(x, 0, z)
	var floors: Array = []
	var roofs: Array = []
	for e: Array in N[1]:
		if (e[1] - x) * (e[1] - x) + (e[2] - z) * (e[2] - z) > e[3]: continue
		var h := Build._top(e[0], at, 0.03, 0.02)
		if h > _from.y + 1.2 and not floors.any(func(f: Array) -> bool: return absf(f[0] - h) < 0.12): floors.append([h, e[0]])
	for e: Array in N[2]:
		if (e[1] - x) * (e[1] - x) + (e[2] - z) * (e[2] - z) > e[3]: continue
		var q: Build.Piece = e[0]
		var h := _lies(q, at, 0.03)
		if h < _from.y + 1.2: continue
		var by: Array = []
		for f: Array in roofs: if absf(f[0] - h) < 0.7: by = f
		if by.is_empty(): roofs.append([h, q])
		elif h > by[0]:
			by[0] = h
			by[1] = q
	var u := Vector3(cos(_a), 0, -sin(_a))
	var w := Vector3(sin(_a), 0, cos(_a))
	for f: Array in floors:
		var whole := true
		for i in 4: whole = whole and _floored(at + (u * (1 if i & 1 else -1) + w * (1 if i & 2 else -1)) * (HALF - 0.02), f[0])
		if whole or _soft > 1: c.cuts.append([f[0], false, Vector2.ZERO, false, f[1]])
		else: c.bars.append([f[0] - 0.3, f[0] + 0.1, f[1]])      # over the edge of a stair's opening, half in a gallery
	for f: Array in roofs:
		var q: Build.Piece = f[1]
		u = q.X.basis.x
		w = q.X.basis.z
		var h := PackedFloat32Array()
		for d: Vector3 in [u, -u, w, -w]: h.append(_roofed(at + d * RING, f[0]))
		if h[0] < -1e8 or h[1] < -1e8 or h[2] < -1e8 or h[3] < -1e8 or absf(h[0] + h[1] - 2.0 * f[0]) > 0.09 or absf(h[2] + h[3] - 2.0 * f[0]) > 0.09: c.bars.append([f[0] - 1.0, f[0] + 1.6, q])      # over a ridge, a hip, the roof's end
		else:
			var g := (u * (h[0] - h[1]) + w * (h[2] - h[3])) / (2.0 * RING)
			c.cuts.append([f[0], true, Vector2(g.x, g.z), Hearths._of_sod(q), q])
	c.cuts.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	return c

static func _floored(at: Vector3, y: float) -> bool:
	for e: Array in _cell(at.x, at.z)[1]: if (e[1] - at.x) * (e[1] - at.x) + (e[2] - at.z) * (e[2] - at.z) < e[3] and absf(e[0].y + e[0].K.dy0 - y) < 0.12 and Build._top(e[0], at, 0.05, 0.03) > -1e8: return true
	return false

## How high the straw of a piece of roof lies over a place. (What one walks on is reckoned a little steeper from piece to piece, with a step of a hand's breadth where one goes on in the next.)
static func _lies(q: Build.Piece, at: Vector3, r: float) -> float:
	var h := Build._top(q, at, r, 0.02) if q.eaves <= 0 else Build._over_the_edge(q, at)
	if h < -1e8: return h
	var K := q.K
	if K.corner: return h + 0.20
	return h + (K.dy1 - K.dy0 - (K.dz0 - K.dz1) * Fit._pitch(q.k)) * (1.0 - clampf(((q.inv * at).z - K.dz0) / (K.dz1 - K.dz0), 0.0, 1.0))

static func _roofed(at: Vector3, y: float) -> float:
	var m := -1e9
	for e: Array in _cell(at.x, at.z)[2]:
		if (e[1] - at.x) * (e[1] - at.x) + (e[2] - at.z) * (e[2] - at.z) > e[3]: continue
		var h := _lies(e[0], at, 0.04)
		if absf(h - y) < 1.2: m = maxf(m, h)
	return m

## Whether a body so wide has no room round a point: what is there.
static func _at(p: Vector3, r: float, rooms := true) -> Build.Piece:
	for b: Array in _cell(p.x, p.z)[0]:
		if b[4] and not rooms: continue
		var dx: float = b[5] - p.x
		var dz: float = b[6] - p.z
		if dx * dx + dz * dz > b[7] * b[7]: continue
		var q := (((b[0] as Transform3D) * p).abs() - (b[1] as Vector3)).max(Vector3.ZERO)
		if q.length_squared() < r * r: return b[3]
	return null

## A wall between two places: it is not led through one.
static func _walled(a: Vector3, b: Vector3) -> Build.Piece:
	for c: Array in _walls:
		var o := (c[0] as Transform3D) * a
		var d := (c[0] as Transform3D) * b - o
		var h: Vector3 = c[1]
		var t := Vector2(0, 1)
		for i in 3:
			if absf(d[i]) < 1e-6:
				if absf(o[i]) >= h[i]: t.y = -1.0
				continue
			var u := (-h[i] - o[i]) / d[i]
			var v := (h[i] - o[i]) / d[i]
			t = Vector2(maxf(t.x, minf(u, v)), minf(t.y, maxf(u, v)))
		if t.y - t.x > 0.001: return c[3]
	return null

## A flue so near a wall and not at it leaves a slit nobody goes through; one in the middle of a passage shuts it.
static func _slit(x: float, z: float, y: float) -> float:
	var sides := {}
	var cost := 0.0
	for b: Array in _cell(x, z)[0]:
		var q: Build.Piece = b[3]
		if b[4] or q.K.fam != "W" or absf(q.y - y) > 0.5 or q.K.leaf or not b[2]: continue
		var l := (b[0] as Transform3D) * Vector3(x, y + 1.0, z)
		var h: Vector3 = b[1]
		if absf(l.y) > h.y or absf(l.x) > h.x + HALF: continue
		var gap := absf(l.z) - h.z - HALF
		if gap < 0.12 or gap > SLIT: continue
		cost = maxf(cost, 0.35)
		var n: Vector3 = q.X.basis.z * signf(l.z)
		var k := Vector2i(roundi(n.x), roundi(n.z))
		sides[k] = true
		if sides.has(-k): return 2.0
	return cost

## One in a strait: he can stand on two sides of it and not get from the one to the other round it.
static func _strait(x: float, z: float, y: float) -> float:
	if _soft or _cols.size() > 20: return 0.0      # (where every place is one, as in a small tower, it is not asked for ever)
	var n := 0
	var was := false
	var first := false
	for i in 13:
		var p := Vector3(x + sin(i * TAU / 12.0) * (HALF + 0.32), y, z + cos(i * TAU / 12.0) * (HALF + 0.32))
		var on := first if i == 12 else _floored(p, y) and _at(p + Vector3(0, 1.1, 0), 0.22, false) == null
		if i == 0: first = on
		elif on and not was: n += 1
		was = on
	return 2.4 if n > 1 else 0.0

# ---------------------------------------------------------------- the way

## The way out for some fires. extra: a piece that is about to be laid.
static func find(m: Mouth, extra: Build.Piece = null, soft := 0) -> Way:
	_gather(m, extra, soft)
	var w := Way.new()
	w.m = m
	w.stone = m.stone if m.built else _of_stone(m.at)
	var mid := _col(m.at.x, m.at.z)
	var first := 1e9      # what is over it, and whether that is a slope
	var slope := false
	for c: Array in mid.cuts + mid.bars.filter(func(b: Array) -> bool: return b[2].K.fam in PASS).map(func(b: Array) -> Array: return [b[1] - 0.1, false] if b[2].K.fam in ["F", "f"] else [b[0] + 1.0, true]):
		if c[0] < first:
			first = c[0]
			slope = c[1] and not m.built
	if first > 1e8 and not m.built:      # (one that has a hood of its own has its chimney in the open too)
		w.kind = AIR
		return w
	if not slope and not m.built and _joins(w, minf(m.at.y + NECK, first - 0.12)): return w
	# where it can begin, the nearest first: [cost, x, z, line, how many it has gone through, how high it has come, whence, its knee, whether it is now asked for knees, whether it begins with a mouth under a slope]
	var Q: Array = []
	for s: Vector4 in (_starts_open(m) if slope else _starts(m)): Q.append([s.y, s.x, s.z, null, 0, s.w, null, null, false, slope])
	Q.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var been := {}
	var begun := {}
	var asked: Array[Vector3] = []
	var edge := false      # past the end of what is over it is the open sky, near enough
	for go in 1200:
		if Q.is_empty(): break
		var s: Array = Q.pop_front()
		var c: Col = s[3]
		if c == null:
			var on := Vector3i(roundi(s[1] * 50.0), roundi(s[2] * 50.0), roundi(s[5] * 10.0))
			if begun.has(on): continue
			begun[on] = true
			c = _col(s[1], s[2])
			var no: Build.Piece = null
			if not m.built and c.cuts.is_empty():      # nothing is over it there: no flue stands in the open by itself
				if not c.bars.any(func(b: Array) -> bool: return b[2].K.fam in PASS): edge = edge or _walled(m.at + Vector3(0, 1.8, 0), Vector3(c.x, m.at.y + 1.8, c.z)) == null
				continue
			s[9] = slope or s[5] > 8.0 and c.cuts.size() > 0 and c.cuts[0][1]      # (beside the edge of a loft it goes up in the open and hangs under the straw there)
			if s[9]:
				if c.cuts.is_empty() or not c.cuts[0][1] or c.cuts[0][0] < m.at.y + 1.75:
					if w.what == null and c.bars.size(): w.what = c.bars[0][2]
					continue
				s[5] = c.cuts[0][0] - MOUTH
				no = _at(Vector3(c.x, s[5] + 0.05, c.z), WIDE)
				if no == null: no = _walled(m.at + Vector3(0, minf(s[5] - m.at.y, 2.2), 0), Vector3(c.x, minf(s[5], m.at.y + 2.2), c.z))
				var low := m.at.y + 2.0 - float(s[5])
				if low > 0.0: s[0] += low * 1.5
			else:
				s[5] += m.at.y
				var over: float = c.cuts[0][0] if c.cuts.size() else 1e9
				if m.built: no = c.cuts[0][4] if over < s[5] + 0.1 else null
				else:
					s[5] = minf(s[5], over - 0.12)
					if s[5] < m.at.y + 2.1: no = c.cuts[0][4]
				if no != null:
					if m.built: w.low = true
				else:
					var b := c.bar(s[5] - (0.5 if m.built else 0.25), s[5])
					no = b[2] if b.size() else _walled(Vector3(m.at.x, s[5] - 0.3, m.at.z), Vector3(c.x, s[5] - 0.3, c.z))
			if no != null:
				if w.what == null: w.what = no
				continue
			s[3] = c
			if Q.size() and s[0] > Q[0][0]:
				_put(Q, s)
				continue
		if s[8]:
			if asked.any(func(q: Vector3) -> bool: return q.y == s[4] and Vector2(q.x - s[1], q.z - s[2]).length() < 0.45): continue      # one near it has looked there already
			asked.append(Vector3(s[1], s[4], s[2]))
			_knees(Q, been, s)
			continue
		var key := Vector3i(roundi(c.x * 50.0), roundi(c.z * 50.0), s[4])
		if been.has(key): continue
		been[key] = true
		if s[4] >= c.cuts.size():
			var y: float = s[5] + (UP if c.cuts.size() and not c.cuts[-1][1] else 0.0)
			var b := c.bar(s[5], y + HEAD + 0.2)
			if b.is_empty(): b = _over(c, s[5])      # the tip of a roof or its ridge is over it: there it may not end
			if b.is_empty():
				_goes(w, s, y, s[9])
				return w
			if w.what == null: w.what = b[2]
			if not (s[9] and s[4] == 0) and b[2].K.fam in PASS: _put(Q, [s[0] + BENT + 0.3, c.x, c.z, c, s[4], s[5], s, null, true, s[9]])
			continue
		var next: Array = c.cuts[s[4]]
		var b := c.bar(s[5], next[0] + 0.12)
		if b.is_empty(): _put(Q, [s[0] + (0.0 if next[1] else _slit(c.x, c.z, next[0]) + _strait(c.x, c.z, next[0])), c.x, c.z, c, s[4] + 1, next[0], s, null, false, s[9]])
		elif w.what == null: w.what = b[2]
		if not (s[9] and s[4] == 0): _put(Q, [s[0] + BENT + 0.3, c.x, c.z, c, s[4], s[5], s, null, true, s[9]])      # asked for later, if nothing goes straight up
	w.kind = AIR if edge else SHUT
	return w

## How high the first thing over a fire is that keeps its smoke in; 1e9: nothing.
static func _first_over(p: Build.Piece) -> float: return Build.ceiling(p.x, p.z, p.y + 0.3)

## The lowest floor or roof over a height that it cannot go through there.
static func _over(c: Col, y: float) -> Array:
	var o: Array = []
	for b: Array in c.bars: if b[2].K.fam in PASS and b[1] > y + 0.2 and (o.is_empty() or b[0] < o[0]): o = b
	return o

## Where it can go on with a knee: under what is over it, to one side.
static func _knees(Q: Array, been: Dictionary, s: Array) -> void:
	var c: Col = s[3]
	var next: Array = c.cuts[s[4]] if s[4] < c.cuts.size() else [_over(c, s[5])[0] + 1.0, true]
	var b := c.bar(s[5], next[0] + 0.12)
	for i in range(-4, 5): for j in range(-4, 5):
		var d := Vector2(i, j) * STEP
		if (i + j) % 2 or d.length() < 0.3 or d.length() > KNEE: continue
		var x := c.x + cos(_a) * d.x + sin(_a) * d.y
		var z := c.z - sin(_a) * d.x + cos(_a) * d.y
		if Vector2(x - _from.x, z - _from.z).length() > 2.4: continue
		var e := _col(x, z)
		var k := 0
		while k < e.cuts.size() and e.cuts[k][0] < s[5] + 0.05: k += 1
		if k >= e.cuts.size() or been.has(Vector3i(roundi(x * 50.0), roundi(z * 50.0), k)) or absf(e.cuts[k][0] - next[0]) > d.length() * 1.2 + 0.2: continue
		var top: float = minf(e.cuts[k][0], next[0]) - (0.55 if next[1] else 0.24)
		if b.size() and b[0] < top: top = b[0] - 0.02      # round what is over it, before it comes there
		var foot := top - maxf(0.45, d.length() * 0.95)
		if foot < s[5] - 0.01 or c.bar(s[5], foot).size() or e.bar(top, e.cuts[k][0] + 0.12).size(): continue
		var clear := true
		for t: float in [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]: clear = clear and _at(Vector3(lerpf(c.x, x, t), lerpf(foot, top, t), lerpf(c.z, z, t)), HALF + 0.02) == null
		if clear: _put(Q, [s[0] - 0.3 + d.length(), x, z, e, k, top, s[6], [Vector3(c.x, foot, c.z), Vector3(x, top, z)], false, s[9]])

static func _put(Q: Array, s: Array) -> void: Q.insert(Q.bsearch_custom(s, func(a: Array, b: Array) -> bool: return a[0] < b[0], false), s)

## Where the mouth under a slope can hang: straight over the fire, or as near that as there is room. (x, cost, z, -)
static func _starts_open(m: Mouth) -> Array:
	var o := []
	var n := ceili(OPEN / STEP)
	for i in range(-n, n + 1): for j in range(-n, n + 1):
		var d := Vector2(i, j) * STEP
		if d.length() <= OPEN: o.append(Vector4(m.at.x + cos(m.a) * d.x + sin(m.a) * d.y, d.length(), m.at.z - sin(m.a) * d.x + cos(m.a) * d.y, 0))
	return o

## Where a hood can lead to: up along a wall near by, which bears it, or else over the fire, under the boards there, however high they are. (x, cost, z, how high over the fire its neck is)
static func _starts(m: Mouth) -> Array:
	var o := []
	if m.built:
		for i in range(-3, 4): for fore: float in [0.0, 0.12, 0.24]:      # (he can have set it a little into the wall)
			var p := m.at + Vector3(cos(m.a), 0, -sin(m.a)) * (i * STEP) - Vector3(sin(m.a), 0, cos(m.a)) * (BACK - fore)
			o.append(Vector4(p.x, absf(i * STEP) + fore * 0.8, p.z, BUILT))
		return o
	var by := false
	for q in Build.near(m.at.x, m.at.z, 3.0):
		if q.K.fam != "W" or q.k == "half" or q in m.own or q.y > m.at.y + 0.7 or q.y + q.K0.s[2].y < m.at.y + 2.2: continue
		var l := q.face().affine_inverse() * m.at
		var thick := 0.0
		for i in q.K0.box_half.size(): thick = maxf(thick, q.K0.box_half[i].z)
		var off := absf(l.z) - thick
		var n := q.face().basis.z
		var row := absf(n.dot(Vector3(cos(m.a), 0, -sin(m.a)))) * m.half.x + absf(n.dot(Vector3(sin(m.a), 0, cos(m.a)))) * m.half.y      # so far it is from their middle to the fire nearest to that wall
		if off > LEAN + row or off < 0.1 or l.x < q.K0.s[0].x - 0.6 or l.x > q.K0.s[1].x + 0.6: continue
		by = true
		for i in range(-4, 5): for away: float in [0.0, 0.12, 0.25]:
			var p := q.face() * Vector3(l.x + i * STEP, 0, signf(l.z) * (thick + CLEAR + HALF + away))
			o.append(Vector4(p.x, absf(i * STEP) * 0.9 + away * 0.6 + maxf(0.0, off - row - HALF) * 0.25, p.z, NECK))
	var k := ceili(ASIDE / STEP)
	for i in range(-k, k + 1): for j in range(-k, k + 1):
		var d := Vector2(i, j) * STEP
		if d.length() <= ASIDE: o.append(Vector4(m.at.x + cos(m.a) * d.x + sin(m.a) * d.y, d.length() + (0.6 if by else 0.0), m.at.z - sin(m.a) * d.x + cos(m.a) * d.y, 9.0))
	return o

## A flue from under it goes up through this room, near enough: the smoke goes into that.
static func _joins(w: Way, neck: float) -> bool:
	var m := w.m
	var most := ASIDE + 0.2
	var at := Vector3.INF
	for p: Build.Piece in ways:
		if p in m.own or m.own[0].id > 0 and p.id > m.own[0].id or Build.of(p) != p: continue
		for o: Way in ways[p]:
			if o.kind != OUT or o.joins: continue
			for i in o.legs.size() - 1:
				var a := o.legs[i]
				var b := o.legs[i + 1]
				var off := Vector2(a.x - m.at.x, a.z - m.at.z).length()
				if off >= most or absf(a.x - b.x) + absf(a.z - b.z) > 0.01 or a.y > neck - HOOD or b.y < neck + 0.2 or _walled(Vector3(m.at.x, neck, m.at.z), Vector3(a.x, neck, a.z)) != null: continue
				most = off
				at = Vector3(a.x, neck, a.z)
				w.stone = o.stone
				w.up = o
	if at == Vector3.INF: return false
	w.kind = OUT
	w.joins = true
	_hood(w, at)
	return true

## The way as it was found, from its last step back to its first.
static func _goes(w: Way, last: Array, y: float, slope: bool) -> void:
	w.kind = OUT
	var P: Array[Vector3] = [Vector3(last[1], y, last[2])]
	var s := last
	while s != null:
		if s[7] != null:
			P.push_front(s[7][1])
			P.push_front(s[7][0])
		var c: Col = s[3]
		if s[6] != null and s[7] == null:
			var cut: Array = c.cuts[s[4] - 1]
			var at := Vector3(c.x, cut[0], c.z)
			if cut[1]: w.roofs.push_front([at, cut[2], cut[3], (cut[4] as Build.Piece).a])
			else: w.floors.insert(0, at)
		if s[6] == null: break
		s = s[6]
	w.on_deck = w.roofs.is_empty() or w.roofs[-1][0].y < y - 0.5
	P.push_front(Vector3(s[1], s[5], s[2]))
	w.legs = PackedVector3Array(P)
	if slope: w.mouth = w.roofs[0][0]
	elif not w.m.built: _hood(w, P[0])

## Its mouth: over the fires and up to the neck, and no farther than the walls.
static func _hood(w: Way, neck: Vector3) -> void:
	var m := w.m
	var X := Transform3D(Basis(Vector3.UP, m.a), m.at)
	var n := X.affine_inverse() * neck
	var g := MARGIN + clampf((neck.y - m.at.y - NECK) * 0.2, 0.0, 0.4)      # wider the higher it hangs
	var lo := Vector2(minf(-m.half.x - g, n.x - HALF), minf(-m.half.y - g, n.z - HALF))
	var hi := Vector2(maxf(m.half.x + g, n.x + HALF), maxf(m.half.y + g, n.z + HALF))
	var y := neck.y - HOOD * 0.5 - m.at.y
	for b: Array in _walls:
		if not b[2]: continue
		var B := b[0] as Transform3D
		var h: Vector3 = b[1]
		if h.x < 0.4 or h.y < 0.4: continue
		var l := B * (X * Vector3(0, y, 0))
		if absf(l.y) > h.y: continue
		var to := X.basis.inverse() * (B.basis.inverse() * Vector3(0, 0, -signf(l.z)))      # from the fire square to that wall
		var off := absf(l.z) - h.z - 0.02
		if absf(to.x) > 0.95 and absf(l.x) < h.x + m.half.y + 0.4:
			if to.x > 0.0: hi.x = minf(hi.x, maxf(off, n.x + HALF))
			else: lo.x = maxf(lo.x, minf(-off, n.x - HALF))
		elif absf(to.z) > 0.95 and absf(l.x) < h.x + m.half.x + 0.4:
			if to.z > 0.0: hi.y = minf(hi.y, maxf(off, n.z + HALF))
			else: lo.y = maxf(lo.y, minf(-off, n.z - HALF))
	var c := (lo + hi) / 2.0
	w.hood = [X * Vector3(c.x, neck.y - HOOD - m.at.y, c.y), (hi - lo) / 2.0, neck]

## Whether the house is of stone: most of the walls about the fire are.
static func _of_stone(at: Vector3) -> bool:
	var n := 0
	for q in Build.near(at.x, at.z, 5.0):
		if q.K.fam != "W" or absf(q.y - at.y) > 1.5: continue
		var like := Opening.like(q) if Opening.knows(q.k) else q.k
		n += 1 if q.K.stuff == "stone" or like in Joinery.STONES else -1
	return n > 0

# ---------------------------------------------------------------- how it is drawn

## All that is drawn of a way, beside the fire that has it. Gives where the smoke comes out.
static func dress(w: Way, L: Eaves.Look, by: Build.Piece) -> Array:
	if w.kind != OUT: return []
	var of := "Stone" if w.stone else "Clay"
	var B := Basis(Vector3.UP, w.m.a)
	if w.hood:
		var m := hood_mesh("flueHoodStone" if w.stone and _by_wall(w) else "flueHoodClay", w.hood[1], (B.inverse() * (w.hood[0] - w.hood[2] + Vector3(0, HOOD, 0))))
		Hearths._add(L, by, m, Transform3D(B, w.hood[2] - Vector3(0, HOOD, 0)))
	if w.joins: return []
	if w.m.built:
		var aside := B.inverse() * (w.legs[0] - w.m.at)
		wear(by, leaned(Build.mesh_of(by), aside.x, aside.z + BACK))
	if w.mouth != Vector3.INF: Hearths._add(L, by, Shades.mesh("flueMouth"), Transform3D(Basis(Vector3.UP, w.roofs[0][3]), w.mouth - Vector3(0, MOUTH, 0)))
	var end := w.legs[-1]
	var no := by.id
	for i in w.legs.size() - 1:
		var a := w.legs[i]
		var b := w.legs[i + 1]
		if i == w.legs.size() - 2 and not w.on_deck: b.y -= 0.35      # there its head begins
		if b.y - a.y < 0.02 or w.mouth != Vector3.INF and i == 0 and w.roofs.size() < 2: continue
		var n := maxi(1, roundi(b.y - a.y))
		for j in n:
			var up := (b - a) / n
			Hearths._add(L, by, Shades.mesh("flue%s%d" % [of, (no + j) % 2]), Transform3D(Basis(B.x, up, B.z), a + up * j))
	for f in w.floors: Hearths._add(L, by, Shades.mesh("flueFrame"), Transform3D(B, f))
	for r: Array in w.roofs:
		var S := Basis(Vector3.UP, r[3])
		var g := Vector3(r[1].x, 0, r[1].y)
		Hearths._add(L, by, Shades.in_sod("flueCollar") if r[2] else Shades.mesh("flueCollar"), Transform3D(Basis(S.x + Vector3.UP * S.x.dot(g), Vector3.UP, S.z + Vector3.UP * S.z.dot(g)), r[0]))
	var turn := Basis(Vector3.UP, w.roofs[-1][3]) if w.roofs else B
	Hearths._add(L, by, Shades.mesh("flueHead%s%d" % [of, no % 2]), Transform3D(turn, end))
	return [w.top()]

## Whether its flue goes up along a wall, which can bear a hood of stone.
static func _by_wall(w: Way) -> bool:
	var n: Vector3 = w.hood[2]
	for b: Array in _walls:
		if not b[2]: continue
		var l := ((b[0] as Transform3D) * n).abs() - (b[1] as Vector3)
		if l.y < 0.2 and l.x < 0.0 and l.z > 0.0 and l.z < HALF + 0.35: return true
	return false

const PLAIN := 0.62        ## the hood is made with a mouth so wide each way from its middle
static var _bent := {}

## A hood with its mouth so large and so far aside from its neck: every corner moved between the two by how high it is.
static func hood_mesh(n: String, half: Vector2, off: Vector3) -> ArrayMesh:
	var q := [n, snappedf(half.x, 0.02), snappedf(half.y, 0.02), snappedf(off.x, 0.02), snappedf(off.z, 0.02)]
	if not _bent.has(q): _bent[q] = _bend(Shades.mesh(n), func(v: Vector3) -> Array:
		var t := clampf(v.y / HOOD, 0.0, 1.0)
		var now := lerpf(PLAIN, HALF, t)
		var by := (HALF - PLAIN) / HOOD if t > 0.0 and t < 1.0 else 0.0      # how fast it draws in as one goes up
		var kx := lerpf(q[1], HALF, t) / now
		var kz := lerpf(q[2], HALF, t) / now
		var along := 1.0 / HOOD if t > 0.0 and t < 1.0 else 0.0
		return [Vector3(v.x * kx + q[3] * (1.0 - t), v.y, v.z * kz + q[4] * (1.0 - t)), kx, kz, v.x * ((HALF - q[1]) * along - kx * by) / now - q[3] * along, v.z * ((HALF - q[2]) * along - kz * by) / now - q[4] * along])
	return _bent[q]

const DRAWS := 1.32        ## over its beam a fireplace's own hood begins to lead aside
## A fireplace whose flue goes up so far to one side of it, and so far before its place.
static func leaned(src: ArrayMesh, aside: float, fore := 0.0) -> ArrayMesh:
	if absf(aside) < 0.02 and absf(fore) < 0.02: return src
	var q := [src, snappedf(aside, 0.02), snappedf(fore, 0.02)]
	if not _bent.has(q): _bent[q] = _bend(src, func(v: Vector3) -> Array:
		var t := clampf((v.y - DRAWS) / (BUILT - DRAWS), 0.0, 1.0)
		var goes := 1.0 / (BUILT - DRAWS) if t > 0.0 and t < 1.0 else 0.0
		return [Vector3(v.x + q[1] * t, v.y, v.z + q[2] * t), 1.0, 1.0, q[1] * goes, q[2] * goes])
	return _bent[q]

## A shape with every corner moved: to(corner) -> [where to, how much wider it is there along x and z, how fast x and z go aside as one goes up].
static func _bend(src: ArrayMesh, to: Callable) -> ArrayMesh:
	if src == null: return null
	var a := src.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for i in V.size():
		var r: Array = to.call(V[i])
		var n := N[i]
		V[i] = r[0]
		N[i] = Vector3(n.x / r[1], n.y - r[3] * n.x / r[1] - r[4] * n.z / r[2], n.z / r[2]).normalized()
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_TANGENT] = null
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	return m

## A piece that stands gets another shape.
static func wear(p: Build.Piece, m: ArrayMesh) -> void:
	if m == null or p.mesh == m: return
	p.mesh = m
	RenderingServer.instance_set_base(p.rid, m.get_rid())

# ---------------------------------------------------------------- what it stops, and what would stop it

## Where a fire's flues stop who goes there: [x, z, from, to], in the world.
static func stops(p: Build.Piece) -> Array:
	var o := []
	for w: Way in ways.get(p, []): o.append_array(_posts(w))
	return o

static func _posts(w: Way) -> Array:
	var o := []
	if w.kind != OUT or w.joins: return o
	for i in w.legs.size() - 1:
		var a := w.legs[i]
		var b := w.legs[i + 1]
		if i == w.legs.size() - 2: b.y += HEAD - 0.1
		if absf(a.x - b.x) + absf(a.z - b.z) < 0.01: o.append([a.x, a.z, a.y, b.y])
		else: for t: float in [0.17, 0.5, 0.83]: o.append([lerpf(a.x, b.x, t), lerpf(a.z, b.z, t), lerpf(a.y, b.y, t - 0.17), lerpf(a.y, b.y, t + 0.17)])
	return o

## The ways of a fire are these from now on.
static func set_ways(p: Build.Piece, L: Array) -> void:
	var was := stops(p)
	if L.is_empty(): ways.erase(p)
	else: ways[p] = L
	if stops(p) == was: return
	Build._unsolid(p)
	Build._solid(p)

static func start() -> void: ways = {}

static func forget() -> void: for p: Build.Piece in ways.keys(): if not p in Build._burning: ways.erase(p)

## Whether a piece would stand in a flue that is there.
static func _stands_in(w: Way, p: Build.Piece) -> bool:
	for i in w.legs.size() - 1:
		var a := w.legs[i]
		var b := w.legs[i + 1] + (Vector3(0, HEAD, 0) if i == w.legs.size() - 2 else Vector3.ZERO)
		var n := maxi(1, ceili((b.y - a.y) / 0.3))
		for j in n + 1: if Build._by(p, a.lerp(b, float(j) / n), HALF - 0.02): return true
	if w.hood and Build._by(p, w.hood[0] + Vector3(0, 0.2, 0), 0.3): return true
	return false

static var _said := []
static var _long := 0              ## how long the last search took, and when it was done
static var _done := 0
static var _asked := []

## Why a piece will not stand there for a chimney's sake; "": it will. A fire that would have no way out, a thing set down in a flue, a wall or a stair that leaves one no other way. (What it can go round it goes round, and through a floor or a roof it goes.)
static func hinders(g: Snap.Ghost, now := true) -> String:
	var hot := g.k in Hearths.HOT
	if not hot and (ways.is_empty() or g.k in Build.FLAT): return ""      # (a rug is laid round it)
	var near := hot
	if not hot: for p: Build.Piece in ways: if absf(p.x - g.x) < 6.0 and absf(p.z - g.z) < 6.0: near = true
	if not near: return ""
	var ask := [g.k, g.at(), g.a, g.out, g.cut, Build.version]
	if _said.size() and _said[0] == ask:
		Why.who = _said[2]
		return _said[1]
	# as long as he moves it, a search that took its time is not made again at once: the last answer holds that long. Where it rests it is asked, and when he has pressed.
	var rests := _asked == ask
	_asked = ask
	if not now and not rests and _long > 3000 and _said.size() and _said[0][0] == g.k and _said[0][5] == Build.version and Time.get_ticks_usec() - _done < 6 * _long:
		Why.who = _said[2]
		return _said[1]
	var t0 := Time.get_ticks_usec()
	var q := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	q.out = g.out
	var no := ""
	if hot: no = _shut(whose(find(Hearths.mouth_of(q))))
	else:
		var goes := q.K.fam in PASS
		var firm := goes or q.K.thing == "" and q.K.fam != "N" and not q.k in Build.HUNG and not Decor.knows(q.k)
		for p: Build.Piece in ways:
			if no != "" or absf(p.x - q.x) > 6.0 or absf(p.z - q.z) > 6.0 or Build.of(p) == null: continue
			for w: Way in ways[p]:
				if w.kind != OUT or no != "": continue
				if goes:
					var touched := false
					for l in w.legs: touched = touched or Vector2(l.x - q.x, l.z - q.z).length() < q.K.r + 0.6
					if touched and find(w.m, q).kind == SHUT: no = Why.say("way", "chimney", _shown(p))
				elif _stands_in(w, q) and (not firm or find(w.m, q).kind == SHUT): no = Why.say("way", "chimney", _shown(p))
	_said = [ask, no, Why.who if no != "" else []]
	_done = Time.get_ticks_usec()
	_long = _done - t0
	return no

## Of a fire that has no way: if it would have one but for something loose, a bench or a bed, that is what he is told of, since that he can take away.
static func whose(w: Way) -> Way:
	if w.kind != SHUT or w.low: return w
	var but := find(w.m, null, 1)
	if but.kind != OUT: return w
	_gather(w.m, null, 0)
	for i in but.legs.size() - 1:
		var n := ceili((but.legs[i + 1].y - but.legs[i].y) / 0.2) + 1
		for j in n:
			var q := _at(but.legs[i].lerp(but.legs[i + 1], float(j) / n), HALF)
			if q != null:
				w.what = q
				return w
	return w

static func _shut(w: Way) -> String:
	if w.kind != SHUT: return ""
	if w.low: return Why.say("low_roof", "", [w.what])
	var of := "another" if w.what != null and w.what.k in Hearths.HOT else str({"wall": "the_wall", "post": "the_post", "beam": "the_beam", "stair": "the_stair", "door": "the_door", "gate": "the_door", "window": "the_window", "bed": "the_bed", "floor": "the_edge", "roof": "the_ridge"}.get(Why.name_of(w.what), "a_thing"))
	return Why.say("flue", of, [w.what] if w.what != null else [])

## The shapes of a chimney, to be lit where it is in the way.
static func _shown(p: Build.Piece) -> Array:
	var o := []
	for q: Array in p.lean.more: if q[0] != null and o.size() < 6 and (p.X * (q[1] as Transform3D)).origin.y > p.y + 0.5: o.append([q[0], p.X * (q[1] as Transform3D)])
	return o
