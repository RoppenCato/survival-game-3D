class_name Flight
extends RefCounted
## What flies: where the mark points, how it is let go so that it comes there, how sure his hand is, what stops it and how it comes to rest. The numbers of each thing are fight.gd's (BOW, CROSS, THROW).
## Until 2026-12-29 whatever was let go was aimed to come down 90 m off when nothing but the sky or a far hill lay under the mark: an arrow rose in a bow, and an axe flew 100 m (Robin: "it flew across
## the map, very far"). Now each is sent true only as far as it can be (`sure`) and falls short beyond that.

const SEE := 120.0               ## so far along the mark it is looked for what lies under it
const HIGH := 3.0                ## what he threw does not stay higher than this over the ground: he could not come to it
const TREES := ["pine", "birch", "oak", "elm", "oldPine"]
const STONES := ["rock", "rockFormation", "boulder", "cairn", "varde", "trailStone", "runestone", "hearth", "campfire", "quern", "well", "graveMound", "graveThorgunna", "altar"]

static var shaky := 0.0          ## 0: his hand is still; 1: he goes as fast as he can with the bow up, more in the air

# ---------------------------------------------------------------- how sure his hand is

const WIDE := 2.4                ## degrees it strays at the most as he goes with it drawn, 0 standing (Robin, 2026-12-29: "Aim should be worse when moving and shooting")
const SLACK := 0.8               ## and so much with the bow hardly drawn
const AIR := 1.8                 ## times as much with his feet off the ground
const SETTLES := 0.5             ## seconds until it is still again after he has stopped,
const STIRS := 0.22              ## and until it is at its worst after he has set off

static func steady(h: Hero, dt: float) -> void:
	var go := Vector2(h.v.x, h.v.z).length() if h.ground else 0.0
	var to := AIR if not h.ground and not h.swim and h.fixed == null else clampf(go / float(Hero.MOVE.guard), 0.0, AIR)
	shaky = move_toward(shaky, to, dt / (STIRS if to > shaky else SETTLES))

## How far off the mark it may go, in radians.
static func spread(drawn := 1.0) -> float:
	return deg_to_rad(WIDE * shaky + SLACK * (1.0 - drawn))

## A way made unsure: anywhere within the spread, oftener near the middle.
static func strayed(way: Vector3, drawn := 1.0) -> Vector3:
	var most := spread(drawn)
	if most < 0.0005: return way
	var u := way.normalized()
	var side := u.cross(Vector3.UP)
	side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	var a := randf() * TAU
	return (u + (side * cos(a) + side.cross(u) * sin(a)) * tan(most * pow(randf(), 0.7))).normalized() * way.length()

# ---------------------------------------------------------------- where the mark points

## The first thing under the middle of the picture: a beast, a tree, a stone, a wall, the ground. Never nearer than a step before him, so that nothing is ever thrown back over his shoulder.
static func mark(h: Hero) -> Vector3:
	var c: Camera3D = Main.it.cam
	var d := -c.global_basis.z
	var o := c.global_position
	var past := maxf(0.0, (h.p + Vector3(0, 1.3, 0) - o).dot(d)) + 0.75      # what stands between the eye and him is not what he aims at
	var a := o + d * past
	var to := o + d * SEE
	while past < SEE:
		var b := o + d * (past + 5.0)
		var m: Variant = Beasts.met(a, b, 0.1)
		var s := hits(a, b)
		if m and (s.is_empty() or m.t < s.t):
			to = a.lerp(b, m.t)
			break
		if not s.is_empty():
			to = s.at
			break
		a = b
		past += 5.0
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw)) if absf(d.y) > 0.98 else Vector3(d.x, 0, d.z).normalized()
	var gap := (to - h.p).dot(f)
	if gap < 1.3:
		to = h.p + f * 1.3
		to.y = minf(h.p.y + 0.9, floor_under(to.x, to.z, h.p.y + 1.0)) if d.y < 0.3 else h.p.y + 3.0
	return to

## The way it must leave p so that it comes to the place aimed at, at that speed. Further off than sure it is sent as if to a place so far off, and falls short.
static func toward(p: Vector3, to: Vector3, speed: float, drop: float, sure: float) -> Vector3:
	var way := to - p
	if way.length() > sure: way = way.normalized() * sure
	var t := way.length() / speed
	for i in 4: t = (way + Vector3(0, drop * t * t * 0.5, 0)).length() / speed
	return (way + Vector3(0, drop * t * t * 0.5, 0)).normalized() * speed

# ---------------------------------------------------------------- what stops it

## The ground, the ice, the boards under a place, for something that comes from the height y.
static func floor_under(x: float, z: float, y: float) -> float:
	return maxf(Frost.bed(x, z), Build.deck(x, z, y - 0.5))

static var _skins := {}
static func _skin(n: String) -> TriangleMesh:
	if not _skins.has(n): _skins[n] = Data.mesh(n, 0).generate_triangle_mesh() if Data.shapes().has(n) else null
	return _skins[n]

static func _kin(n: String) -> String:
	return n.get_slice("_", 0).get_slice(".", 0)

## The first thing met on the way from a to b: {t: how far on the way, at, n: the way its face looks, what: "ground", "wood", "stone", "roof", mid: the middle of what it is}, or {}.
static func hits(a: Vector3, b: Vector3) -> Dictionary:
	var best := {"t": 1.0001}
	var u := b - a
	var L := u.length()
	if L < 1e-5: return {}
	# the ground, felt every quarter of a metre
	var n := maxi(1, ceili(L / 0.25))
	var was := a
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n)
		if _in_it(q, was.y + 0.05):
			var free := was
			var y0 := was.y + 0.05
			for j in 6:
				var m := free.lerp(q, 0.5)
				if _in_it(m, y0): q = m
				else: free = m
			var under := q.y < floor_under(q.x, q.z, y0)
			best = {"t": (free - a).length() / L, "at": free, "n": _up(free) if under else _off_rock(free, -u / L), "what": "ground" if under else "stone"}
			if under and Cave.inside() and (best.n.y < 0.6 or _wall_foot(free)):      # where the floor of the cave runs up into its wall
				best.what = "stone"
				best.n = _off_rock(free, -u / L)
			break
		was = q
	_solids(a, u, L, best)
	if not Cave.inside():
		_walls(a, u, L, best)
		_roofs(a, b, best)
		var far := Build.sight(a, u / L, L, 0.02, true) if Build.pieces is Array and not Build.pieces.is_empty() else L
		if far < L and far / L < best.t:
			var q := a + u * (far / L)
			var lies := absf(Build.deck(q.x, q.z, q.y) - q.y) < 0.15
			best = {"t": far / L, "at": q, "n": Vector3.UP if lies else Vector3(-u.x, 0.0, -u.z).normalized(), "what": "ground" if lies and u.y < 0.0 else "wood", "built": true}
	return best if best.has("at") else {}

## In the ground, or in the rock of the cave. The rock is kept in cells and stands a hand over the floor one goes on; there the floor counts.
static func _in_it(q: Vector3, from: float) -> bool:
	var y := floor_under(q.x, q.z, from)
	if q.y < y: return true
	return Cave.inside() and (q.y > y + 0.4 or _wall_foot(q)) and Cave.rock(q.x, q.y, q.z)

static func _wall_foot(q: Vector3) -> bool: return Cave._wide_at(q.x, q.z) < 0.25 and Cave.deck(q.x, q.z) == -INF

static func _up(q: Vector3) -> Vector3:
	return Vector3.UP if absf(Land.height(q.x, q.z) - q.y) > 0.3 else Land.normal(q.x, q.z)

## Which way the rock of the cave looks there: to where it is free.
static func _off_rock(q: Vector3, back: Vector3) -> Vector3:
	var s := back * 0.5
	for d: Vector3 in [Vector3.UP, Vector3.DOWN, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		if not Cave.rock(q.x + d.x * 0.6, q.y + d.y * 0.6, q.z + d.z * 0.6): s += d
	return s.normalized() if s.length() > 0.1 else back

## Trunks and posts as round pillars, a trunk thinner the higher it is; stones and what else has a shape by that shape itself.
static func _solids(a: Vector3, u: Vector3, L: float, best: Dictionary) -> void:
	var seen := {}
	for i in maxi(1, ceili(L / 3.5)) + 1:
		var c := a + u * minf(1.0, i * 3.5 / L)
		for w: Array in Things.near(c.x, c.z):
			if seen.has(w): continue
			seen[w] = true
			var flat := Vector2(u.x, u.z)
			var from := Vector2(a.x - w[0], a.z - w[1])
			var k := clampf(-from.dot(flat) / maxf(1e-6, flat.length_squared()), 0.0, 1.0)
			var gap := (from + flat * k).length()
			if gap > w[2] * 1.7 + 0.4: continue
			var name: String = w[5] if w.size() > 5 and w[5] is String else ""
			var kin := _kin(name)
			var stone := kin in STONES
			if name != "" and not kin in TREES:
				var t: Things.Thing = Things.thing([name, int(w[6])]) if w.size() > 6 else null
				var skin := _skin(name) if t else null
				if skin:
					var X := t.at.affine_inverse()
					var hit := skin.intersect_segment(X * a, X * (a + u))
					if hit.is_empty(): continue
					var at: Vector3 = t.at * (hit.position as Vector3)
					var far := (at - a).length() / L
					if far < best.t:
						var face: Vector3 = (X.basis.transposed() * (hit.normal as Vector3)).normalized()
						_take(best, far, at, -face if face.dot(u) > 0.0 else face, "stone" if stone else "wood", Vector3(w[0], 0, w[1]))
					continue
			var r: float = w[2] * 0.8
			if kin in TREES: r *= 1.0 - 0.6 * clampf((a.y + u.y * k - Land.height(w[0], w[1]) - 1.5) / 12.0, 0.0, 1.0)
			if gap > r: continue
			var back := sqrt(maxf(0.0, r * r - gap * gap)) / maxf(1e-4, flat.length())
			var t0 := maxf(0.0, -from.dot(flat) / maxf(1e-6, flat.length_squared()) - back)
			var q := a + u * t0
			if q.y > w[3] or q.y < w[4]:
				# not into its side: down on its top
				if a.y <= w[3] or u.y >= 0.0: continue
				t0 = (w[3] - a.y) / u.y
				q = a + u * t0
				if t0 > 1.0 or Vector2(q.x - w[0], q.z - w[1]).length() > r: continue
				if t0 < best.t: _take(best, t0, q, Vector3.UP, "stone" if stone else "wood", Vector3(w[0], 0, w[1]))
			elif t0 < best.t: _take(best, t0, q, Vector3(q.x - w[0], 0, q.z - w[1]).normalized(), "stone" if stone else "wood", Vector3(w[0], 0, w[1]))

static func _take(best: Dictionary, t: float, at: Vector3, n: Vector3, what: String, mid: Variant = null) -> void:
	best.clear()
	best.merge({"t": t, "at": at, "n": n, "what": what})
	if mid != null: best.mid = mid

## Walls and fences: long boxes on the ground.
static func _walls(a: Vector3, u: Vector3, L: float, best: Dictionary) -> void:
	var seen := {}
	for i in maxi(1, ceili(L / 3.5)) + 1:
		var c := a + u * minf(1.0, i * 3.5 / L)
		for w: Array in Things.walls_near(c.x, c.z):
			if seen.has(w) or w.size() > 8: continue      # his own window: its boxes say where the hole is (Build.sight)
			seen[w] = true
			var e := Vector2(w[2] - w[0], w[3] - w[1])
			var long := e.length()
			if long < 0.01: continue
			e /= long
			var side := Vector2(-e.y, e.x)
			var o := Vector2(a.x - w[0], a.z - w[1])
			var d := Vector2(u.x, u.z)
			var thick: float = w[4] + 0.05
			var lo := 0.0
			var hi := 1.0
			var face := Vector3.ZERO
			for q: Array in [[o.dot(e), d.dot(e), -thick, long + thick, Vector3(e.x, 0, e.y)], [o.dot(side), d.dot(side), -thick, thick, Vector3(side.x, 0, side.y)], [a.y, u.y, w[6] if w.size() > 6 else -99.0, w[5], Vector3.UP]]:
				if absf(q[1]) < 1e-7:
					if q[0] < q[2] or q[0] > q[3]: hi = -1.0
					continue
				var t0: float = (q[2] - q[0]) / q[1]
				var t1: float = (q[3] - q[0]) / q[1]
				if minf(t0, t1) > lo:
					lo = minf(t0, t1)
					face = q[4] * -signf(q[1])
				hi = minf(hi, maxf(t0, t1))
			if hi < lo or lo <= 0.0 or lo >= best.t: continue
			_take(best, lo, a + u * lo, face, "wood", Vector3((w[0] + w[2]) / 2.0, 0, (w[1] + w[3]) / 2.0))

## A house's roof, from above or from under it.
static func _roofs(a: Vector3, b: Vector3, best: Dictionary) -> void:
	if Houses.room_at(a.x, a.z) == null and Houses.room_at(b.x, b.z) == null and (b - a).length() < 2.0: return
	var L := (b - a).length()
	var n := maxi(1, ceili(L / 0.25))
	var was := a
	var over := a.y - Houses.roof_over(a.x, a.z)
	for i in range(1, n + 1):
		var t := float(i) / n
		if t >= best.t: return
		var q := a.lerp(b, t)
		var roof := Houses.roof_over(q.x, q.z)
		if roof < INF:
			var now := q.y - roof
			if over > -INF and (now < 0.0) != (over < 0.0) or over == -INF and now < 0.0 and now > -0.4 and b.y < a.y:
				var dx := Houses.roof_over(q.x + 0.05, q.z)
				var dz := Houses.roof_over(q.x, q.z + 0.05)
				var up := Vector3(-(dx - roof) / 0.05 if dx < INF else 0.0, 1.0, -(dz - roof) / 0.05 if dz < INF else 0.0).normalized()
				_take(best, maxf(0.0, t - 1.0 / n), was, up if now < 0.0 and over >= 0.0 or over == -INF else -up, "roof", null)
				return
			over = now
		else: over = -INF
		was = q

# ---------------------------------------------------------------- how it comes to rest

## Thrown off what it cannot stay in: back a little, away from the middle of what it struck, and it turns over as it falls.
static func bounce(o: Dictionary, s: Dictionary) -> void:
	var v: Vector3 = o.v
	var n: Vector3 = s.n
	var first: bool = not o.has("spent")
	var back := (v.bounce(n) * (0.13 if first else 0.35)).limit_length(2.4)
	var out := Vector3(n.x, 0, n.z)
	if out.length() < 0.35 and s.get("mid") != null: out = Vector3(s.at.x - s.mid.x, 0, s.at.z - s.mid.z)      # down on its top: off it, to the side it came to
	out = out.normalized() if out.length() > 0.01 else Vector3(-v.x, 0, -v.z).normalized()
	o.v = back + out * (1.1 if first else 0.9) + Vector3(0, 1.0 if n.y > -0.3 else -0.2, 0)
	o.p = s.at + n * 0.06 + out * 0.03
	let_fall(o)

## From now on it falls and turns over.
static func let_fall(o: Dictionary) -> void:
	if not o.has("spent"):
		o.B = (o.m as Node3D).global_basis.orthonormalized()
		var side := (o.v as Vector3).cross(Vector3.UP)
		o.round = side.normalized() if side.length() > 0.05 else Vector3.RIGHT
	o.spent = true
	o.g = 14.0
	o.t = 0.0
	o.spins = clampf((o.v as Vector3).length() * 2.6, 2.0, 7.0)

## How it lies on the ground there, turned as near as may be to how it came: its middle on the ground, flat on its side.
static func lies(at: Vector3, B: Basis, mid: float) -> Transform3D:
	var up := _up(at)
	var y := B.y - up * B.y.dot(up)
	y = y.normalized() if y.length() > 0.1 else up.cross(Vector3.RIGHT).normalized()
	# over a hump or a hollow: from end to end; by a step or a ledge along it, not across it
	var a := Vector3.ZERO
	var b := Vector3.ZERO
	var least := INF
	var best := y
	for turn: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, PI / 2]:
		var w := y.rotated(up, turn)
		var c := _down(at - w * mid * 0.9, at.y)
		var d := _down(at + w * mid * 0.9, at.y)
		var wry := absf(d.y - c.y) + absf((c.y + d.y) / 2.0 - _down(at, at.y).y) * 2.0
		if wry < least - 0.15:
			least = wry
			best = (d - c).normalized()
			a = c
			b = d
		if least < mid * 0.8: break
	y = best
	var x := up.cross(y).normalized()
	if x.dot(B.x) < 0.0: x = -x      # flat on the side it came down on; an axe's edge lies to one side
	return Transform3D(Basis(x, y, x.cross(y)), Vector3(at.x, maxf((a.y + b.y) / 2.0, floor_under(at.x, at.z, at.y + 0.6)) + 0.03, at.z) - y * mid)

## Whether what stands or lies there, its haft along y, is still in something or on something: a felled tree or a torn wall lets it fall.
static func holds(at: Vector3, y: Vector3) -> bool:
	if not hits(at - y * 0.35, at + y * 2.0).is_empty(): return true
	for i in 4:
		var q := at + y * (i * 0.45 - 0.2)
		if q.y - floor_under(q.x, q.z, q.y + 0.6) < 0.25 or not hits(q + Vector3(0, 0.12, 0), q - Vector3(0, 0.2, 0)).is_empty(): return true
	return false

static func _down(q: Vector3, y: float) -> Vector3: return Vector3(q.x, floor_under(q.x, q.z, y + 0.6), q.z)

## A place he can come to, as near as may be to p on the way back to where it was thrown from: not down in the abyss, not out at sea, not on a crag.
static func within_reach(p: Vector3, from: Vector3) -> Vector3:
	if _open(p): return p
	for i in range(1, 25):
		var q := p.lerp(from, i / 24.0)
		q.y = Cave.stands(q.x, q.z) if Cave.inside() else floor_under(q.x, q.z, from.y + 1.0)
		if _open(q): return q
	return Vector3(from.x, Cave.stands(from.x, from.z) if Cave.inside() else floor_under(from.x, from.z, from.y), from.z)

static func _open(p: Vector3) -> bool:
	if Cave.inside(): return Cave._wide_at(p.x, p.z) > 0.6 or Cave.deck(p.x, p.z) > -INF      # (the bottom of the abyss too: he can go down there and up again)
	if Land.coast(p.x, p.z) < -9.0 and Ice.at(p.x, p.z) <= 0.0: return true      # (out at sea it floats, and is washed in: Lying._settle)
	for w: Array in Things.near(p.x, p.z):
		if Vector2(w[0] - p.x, w[1] - p.z).length() < w[2] - 0.6 and p.y < w[3] - 0.3 and p.y > w[4] - 0.5: return false
	return p.y - floor_under(p.x, p.z, p.y + 0.6) < HIGH

## Whether what sticks there is in his reach as he walks by.
static func in_reach(p: Vector3) -> bool:
	if not Cave.inside(): return p.y - floor_under(p.x, p.z, p.y - 0.3) < HIGH
	for i in 9:
		var c := Vector2(sin(i * 0.785), cos(i * 0.785)) * (0.0 if i == 8 else 0.9)
		var y := Cave.stands(p.x + c.x, p.z + c.y)
		if Cave._wide_at(p.x + c.x, p.z + c.y) > 0.25 and p.y - y < HIGH and p.y - y > -1.2: return true
	return false
