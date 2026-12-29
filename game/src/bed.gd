class_name Bed
## What he builds on besides the ground, and what a piece may not stand in (Robin, 2026-12-29: "You can build inside rocks and some other stuff, the building should be added on top of it, not inside it.
## Disclaimer, there should be some leeway to make it easier to build"). A rock, a stump, a table, a wreck: each by its real shape. A tree, a post, a fire: nothing stands on it, and nothing in it.
## Small things that lie about (loose stones, plants) stop nobody and give way as they always did (Things.cover).

const NONE := -1e9
const CELL := 4.0
const LOW := 2.5                 ## a nameless solid no higher than this over the ground can be built upon
const POKES := 0.12              ## so far into a rock counts for nothing: it lies uneven, and nobody has to fit a floor to it by the inch
## and so much of a piece's body may be farther in than that, by family
const MAY := {"F": 0.22, "f": 0.22, "W": 0.30, "E": 0.45, "P": 0.60, "B": 0.40, "K": 0.40, "S": 0.40, "R": 0.28, "r": 0.28, "H": 0.28, "V": 0.28, "G": 0.34, "I": 0.4, "": 0.24}
const FIRES := ["campfire", "hearth", "forge", "saltPan"]

class Lump:
	var name := ""
	var no := -1
	var x := 0.0
	var z := 0.0
	var r := 0.0                 ## how far it reaches
	var top := 0.0
	var bottom := 0.0
	var at := Transform3D.IDENTITY
	var inv := Transform3D.IDENTITY
	var skin: TriangleMesh       ## null: a round post
	var bears := true            ## a piece can be set on it

static var _cells := {}          ## square of 4 m: [Things.turn when it was looked up, its bodies]
static var _skins := {}

static func clear() -> void: _cells = {}

static func skin_of(n: String) -> TriangleMesh:
	if not _skins.has(n):
		var m := Data.mesh(n, 0)
		_skins[n] = m.generate_triangle_mesh() if m else null
	return _skins[n]

## What stands whole or in part in the square round a place. (Read it only.)
static func bodies(x: float, z: float) -> Array:
	var i := floori(x / CELL)
	var j := floori(z / CELL)
	var k := i * 65536 + j
	var had: Variant = _cells.get(k)
	if had != null and had[0] == Things.turn: return had[1]
	var L := []
	for a in range(-2, 3):
		for b in range(-2, 3):
			for q: Array in Things._cells.get((i + a) * 65536 + j + b, []):
				var s := _body(q)
				if s != null and absf(s.x - (i + 0.5) * CELL) < s.r + CELL / 2.0 and absf(s.z - (j + 0.5) * CELL) < s.r + CELL / 2.0: L.append(s)
	if _cells.size() > 400: _cells.clear()
	_cells[k] = [Things.turn, L]
	return L

static func _body(q: Array) -> Lump:
	if q.size() > 7 and q[7] is Build.Piece: return null
	var s := Lump.new()
	s.x = q[0]
	s.z = q[1]
	s.r = q[2]
	s.top = q[3]
	s.bottom = maxf(q[4], Land.height(q[0], q[1]) - 0.5)
	if q.size() > 6 and q[5] is String and Things.kinds.has(q[5]):
		s.name = q[5]
		s.no = int(q[6])
		var kind: Things.Kind = Things.kinds[s.name]
		var g := Things.index(s.name, s.no)
		if g >= 0 and Things.off[g] != 0 and not kind.tree: return null      # broken or taken; of a tree its stump is left
		s.bears = not kind.tree and not Things._is(s.name, FIRES)
		if g >= 0 and not kind.tree:
			s.skin = skin_of(s.name)
			if s.skin != null:
				s.at = Things.xf(g)
				s.inv = s.at.affine_inverse()
				var b := Things.box(s.name)
				s.r = 0.0
				s.top = -1e9
				for i in 8:
					var w: Vector3 = s.at * Vector3(b[i & 1][0], b[(i >> 1) & 1][2], -b[(i >> 2) & 1][1])
					s.r = maxf(s.r, Vector2(w.x - s.x, w.z - s.z).length())
					s.top = maxf(s.top, w.y)
	else: s.bears = s.top - Land.height(s.x, s.z) < LOW and s.top > s.bottom
	return s

## How high one body is over a place, NONE where it is not.
static func high(s: Lump, x: float, z: float) -> float:
	var dx := x - s.x
	var dz := z - s.z
	if dx * dx + dz * dz > s.r * s.r: return NONE
	if s.skin == null: return s.top
	var from := s.inv * Vector3(x, s.top + 0.1, z)
	var way := s.inv.basis * Vector3.DOWN
	var hit := s.skin.intersect_ray(from, way.normalized())
	return (s.at * (hit.position as Vector3)).y if hit else NONE

## How high something stands there that a piece may be set on; NONE: nothing.
static func top(x: float, z: float) -> float:
	var m := NONE
	for s: Lump in bodies(x, z): if s.bears and s.top > m: m = maxf(m, high(s, x, z))
	return m

## What his look meets first of all that stands about: [how far along, the body], or [].
static func ray(o: Vector3, d: Vector3, t0: float, t1: float) -> Array:
	var best := t1
	var who: Lump = null
	var seen := {}
	var t := t0
	while true:
		for s: Lump in bodies(o.x + d.x * t, o.z + d.z * t):
			if not s.bears or seen.has(s): continue
			seen[s] = true
			var v := Vector3(s.x, (s.top + s.bottom) / 2.0, s.z) - o
			var reach := s.r + (s.top - s.bottom) / 2.0
			var along := v.dot(d)
			if v.length_squared() - along * along > reach * reach: continue
			var h := best
			if s.skin != null:
				var hit := s.skin.intersect_ray(s.inv * (o + d * t0), (s.inv.basis * d).normalized())
				if hit.is_empty(): continue
				h = (s.at * (hit.position as Vector3) - o).dot(d)
			else:      # a low round post: its top alone
				if d.y >= -0.01: continue
				h = (s.top - o.y) / d.y
				if Vector2(o.x + d.x * h - s.x, o.z + d.z * h - s.z).length() > s.r: continue
			if h > t0 and h < best:
				best = h
				who = s
		if t >= t1: break
		t = minf(t1, t + CELL / 2.0)
	return [best, who] if who else []

# ---------------------------------------------------------------- what a piece may not stand in

static var _grids := {}          ## Kind: points all through its body

## Points through the body of a kind of piece, as many in each part as it is large.
static func _points(K: Build.Kind) -> PackedVector3Array:
	if _grids.has(K): return _grids[K]
	var o := PackedVector3Array()
	if K.corner:
		for i in 5:
			for j in 5:
				var u := K.ox + (i - 2) * 0.4 * K.dx
				var v := K.oz + (j - 2) * 0.4 * K.rz
				o.append(Vector3(u, K.roof_at(u, v) + 0.05, v))
	else:
		for b in K.box_half.size():
			var h := K.box_half[b]
			var back := K.box_inv[b].affine_inverse()
			if K.fam == "F" and K.k == "found": h.y = 0.08      # the footing's courses swallow what is under it; only its face must be free
			var n := Vector3i(clampi(ceili(h.x / 0.22), 1, 5), clampi(ceili(h.y / 0.3), 1, 5), clampi(ceili(h.z / 0.22), 1, 5))
			for x in n.x:
				for y in n.y:
					for z in n.z:
						var p := back * Vector3(h.x * ((x + 0.5) / n.x * 2.0 - 1.0), h.y * ((y + 0.5) / n.y * 2.0 - 1.0), h.z * ((z + 0.5) / n.z * 2.0 - 1.0))
						if K.k == "found": p.y = -0.08
						o.append(p)
	_grids[K] = o
	return o

## The body a piece would stand in, or null: with too much of itself in a rock, or a tree in the midst of it.
static func in_way(p: Build.Piece) -> Lump:
	var K := p.K
	if K.k == "slip": return null
	var L := []
	var seen := {}
	for o: Vector2 in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		for s: Lump in bodies(p.x + o.x * K.r * 0.7, p.z + o.y * K.r * 0.7):
			if seen.has(s): continue
			seen[s] = true
			if Vector2(s.x - p.x, s.z - p.z).length() < s.r + K.r and s.top > p.y - 1.0: L.append(s)
	if L.is_empty(): return null
	var P := _points(K)
	for s: Lump in L:
		if s.skin == null:
			var y := maxf(p.y - 0.5, s.bottom)
			while y < minf(p.y + WALL_TOP, s.top):
				if Build.dist(p, Vector3(s.x, y, s.z)) < s.r * 0.5: return s
				y += 0.25
			continue
		var n := 0
		var most := P.size() * float(MAY.get(K.fam, 0.3))
		for q in P:
			var w := p.X * q
			if w.y < s.top - POKES and w.y < high(s, w.x, w.z) - POKES:
				n += 1
				if n > most: return s
	return null

const WALL_TOP := 2.9

## Whether what a piece was set on is there yet.
static func stands(name: String, no: int) -> bool:
	var g := Things.index(name, no)
	return g >= 0 and Things.off[g] == 0
