class_name Perch
extends RefCounted
## What is narrow of what he has built can be stood on too (Robin, 2026-12-29: "I tried making a wall and jumping on top of the wall, but it doesnt seem to allow me to do that"): the tops of walls, half walls and fences, posts, beams,
## gables, chests, tables and barrels. And an edge his leap does not clear, but his chest reaches, he pulls himself up on: a wall's top, a floor, the eaves of a roof. All numbers are mine.
## The broad pieces are Build.deck's; Build.footing is both, and his alone.

const REACH := 1.62         ## so far over his feet he still gets hold of an edge, his hands at the height of his brow: with the leap 2.9 m from where he stands, and a wall is 2.8 (Robin leapt at one he had made)
const LEAST := 0.35          ## what is lower than this he comes up on of himself
const FEET := 0.15           ## so far past the edge of a narrow top his foot still finds it
const NARROW := 0.2          ## half as wide as this at the most, and he keeps his balance along its middle
const THINGS := ["table", "elmTable", "chest", "barrel", "bench", "butch", "elmBench", "anvil"]
const THICK := {"logs": 0.14}      ## those whose top is broader than what stops a man at them

class Ledge:
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var u := Vector2.ZERO    ## from a to b
	var long := 0.0
	var ya := 0.0
	var yb := 0.0
	var half := 0.0
	var thing := false       ## a table, a chest
	var low := false         ## a fence: he who leaps over it does not come to stand on it
	func over(x: float, z: float) -> Vector2:      ## how far along it, and how far aside
		var q := Vector2(x, z) - a
		return Vector2(q.dot(u), q.cross(u))
	func high(t: float) -> float: return ya if long < 0.01 else lerpf(ya, yb, clampf(t / long, 0.0, 1.0))

static var _cells := {}      ## squares of 2 m: the ledges that reach into them
static var _of := {}         ## a piece: its ledges
static var up := {}          ## he pulls himself up: {t, long, from, to, yaw}
static var holds := false    ## the key that brought him up is still down: he does not walk off the other side of it
static var _air := false
static var _from := 0.0      ## and how high it was there
static var _aimed := false   ## his leap goes onto what stands before him
static var _run := 0.0       ## how long he had run when he left the ground

static func start() -> void:
	_cells = {}
	_of = {}
	up = {}
	holds = false
	_air = false
	_aimed = false
	_run = 0.0

# ---------------------------------------------------------------- what there is

static func learn(p: Build.Piece) -> void:
	var L: Array[Ledge] = []
	var K := p.K
	if K.fam in ["W", "E", "P"] or p.k in THINGS:
		for w: Array in K.w: L.append(_ledge(p, Vector3(w[0], w[3], w[5]), Vector3(w[1], w[3], w[6]), maxf(w[4], THICK.get(p.k, 0.0))))
		for l in L:
			l.low = K.fam == "E"
			l.thing = K.thing != ""
	elif K.fam in ["G", "K"]:      # up along the slope
		var hi := K.s[0]
		var lo := K.s[0]
		for s: Vector3 in K.s:
			if s.y > hi.y: hi = s
			if s.y < lo.y or s.y == lo.y and absf(s.x - hi.x) > absf(lo.x - hi.x): lo = s
		if K.fam == "K":      # on the log itself
			lo.y += Timbers.DY[Timbers.UNDER] + Timbers.RAKE
			hi.y += Timbers.DY[Timbers.UNDER] + Timbers.RAKE
		if K.cut == null: L.append(_ledge(p, lo, hi, 0.09))
	elif K.fam == "B":
		var h: Vector3 = K.box_half[0]
		var c: Vector3 = K.box_inv[0].affine_inverse().origin
		L.append(_ledge(p, c + Vector3(-h.x, h.y, 0), c + Vector3(h.x, h.y, 0), h.z))
	elif p.k == "slip": L.append(Shipyard.ledge(p))
	if L.is_empty(): return
	_of[p] = L
	for l in L: for k in _reach(l): _cells[k] = _cells.get(k, []) + [l]

static func forget(p: Build.Piece) -> void:
	for l: Ledge in _of.get(p, []): for k in _reach(l): (_cells[k] as Array).erase(l)
	_of.erase(p)

static func _ledge(p: Build.Piece, a: Vector3, b: Vector3, half: float) -> Ledge:
	var l := Ledge.new()
	var s := p.X * a
	var e := p.X * b
	l.a = Vector2(s.x, s.z)
	l.b = Vector2(e.x, e.z)
	l.long = l.a.distance_to(l.b)
	l.u = (l.b - l.a) / l.long if l.long > 0.01 else Vector2.RIGHT
	l.ya = s.y
	l.yb = e.y
	l.half = half
	return l

static func _key(x: float, z: float) -> int: return floori(x / 2.0) * 65536 + floori(z / 2.0)

static func _reach(l: Ledge) -> Array:
	var o := []
	var r := Vector2.ONE * (l.half + FEET)
	var lo := ((l.a.min(l.b) - r) / 2.0).floor()
	var hi := ((l.a.max(l.b) + r) / 2.0).floor()
	for i in range(int(lo.x), int(hi.x) + 1): for j in range(int(lo.y), int(hi.y) + 1): o.append(i * 65536 + j)
	return o

## The highest narrow top under a place that is no more than `by` over y; -1e9: none.
static func top(x: float, z: float, y: float, by := 0.5) -> float:
	var m := -1e9
	for l: Ledge in _cells.get(_key(x, z), []):
		var q := l.over(x, z)
		var r := l.half + FEET
		if q.x < -r or q.x > l.long + r or absf(q.y) > r: continue
		var h := l.high(q.x)
		if h > m and h <= y + (0.05 if l.low and _air else by): m = h
	return m

## The ledge he stands on: of several that meet there the one that goes his way.
static func at(p: Vector3, way := Vector2.ZERO) -> Ledge:
	var best: Ledge = null
	var m := -1.0
	for l: Ledge in _cells.get(_key(p.x, p.z), []):
		var q := l.over(p.x, p.z)
		var r := l.half + FEET
		if q.x < -r or q.x > l.long + r or absf(q.y) > r or absf(l.high(q.x) - p.y) > 0.06: continue
		var on := l.u.dot(way)
		var left := l.long - q.x if on > 0.0 else q.x      # how much of it lies before him
		var e := absf(on) + (0.5 if left > 0.3 else 0.0) + 0.01
		if e > m:
			m = e
			best = l
	return best

# ---------------------------------------------------------------- each frame

static func busy() -> bool: return not up.is_empty()

static func tick(dt: float) -> void:
	if Main.it == null or Main.it.hero == null or dt <= 0.0: return
	var h: Hero = Main.it.hero
	if busy(): return _pull(h, dt)
	if h.fixed != null or h.down or h.swim:
		holds = false
		_air = false
		return
	var way := _way(h)
	var leaps := not h.ground and not _air
	_air = not h.ground
	if h.ground: _from = h.p.y
	if h.ground: _run = _run + dt if h.got > 3.4 else 0.0
	if way == Vector2.ZERO: holds = false
	if h.ground:
		if _aimed: holds = way != Vector2.ZERO
		_aimed = false
		_balance(h, way, dt)
	elif leaps and h.jumped and way != Vector2.ZERO and _run < 0.35 and _aim(h, way): _aimed = true
	elif leaps and holds and h.jumped:      # off it again with a leap, the way he looks to go
		h.still = false
		h.v.x = way.x * float(Hero.MOVE.run)
		h.v.z = way.y * float(Hero.MOVE.run)
		holds = false
	else: _grasp(h, way)

## The way his keys point, in the world.
static func _way(h: Hero) -> Vector2:
	var I: Hands = Main.it.hands
	var fwd := (1.0 if I.k.w or I.auto else 0.0) - (1.0 if I.k.s else 0.0)
	var side := (1.0 if I.k.d else 0.0) - (1.0 if I.k.a else 0.0)
	var a: float = Main.it.view.yaw
	return Vector2(sin(a) * fwd - cos(a) * side, cos(a) * fwd + sin(a) * side).normalized()

## He leaps from where he stood, and a table, a chest or a low stone wall is right before him: no farther than onto it. At a run he goes over it as over a fence.
static func _aim(h: Hero, way: Vector2) -> bool:
	var a := -1.0
	var b := 0.0
	var top_y := 0.0
	for i in range(2, 19):
		var s := i * 0.1
		var t := -1e9
		for l: Ledge in _cells.get(_key(h.p.x + way.x * s, h.p.z + way.y * s), []):
			var q := l.over(h.p.x + way.x * s, h.p.z + way.y * s)
			if (l.thing or l.low and l.half > NARROW) and q.x > -l.half and q.x < l.long + l.half and absf(q.y) < l.half: t = maxf(t, l.high(q.x))
		if t > _from + LEAST and t < _from + 1.25:
			if a < 0.0:
				if s > 1.3: return false
				a = s
				top_y = t
			b = s
		elif a >= 0.0: break
	if a < 0.0: return false
	var g: float = Hero.MOVE.g
	var fall := (h.v.y + sqrt(maxf(0.0, h.v.y * h.v.y - 2.0 * g * (top_y - h.p.y)))) / g
	var pace := clampf(minf((a + b) / 2.0, a + 0.4) / fall, 0.6, float(Hero.MOVE.run))
	h.still = false
	h.v.x = way.x * pace
	h.v.z = way.y * pace
	return true

## On a narrow top he goes along its middle, unless he means to go off it; and he stays on it as long as the key that brought him up is held.
static func _balance(h: Hero, way: Vector2, dt: float) -> void:
	if h.step != null and h.step.has("perch"): h.step = null
	var l := at(h.p, way)
	if l == null:
		holds = false
		return
	var q := l.over(h.p.x, h.p.z)
	var along := absf(l.u.dot(way))
	if way != Vector2.ZERO and (along < 0.77 or l.thing and holds):
		if holds: h.step = {"x": 0.0, "z": 0.0, "t": 0.0, "perch": true}
		return
	if l.half > NARROW or absf(q.y) < 0.004: return
	var to := q.y * exp(-(9.0 if way != Vector2.ZERO else 6.0) * dt)
	var c := l.a + l.u * q.x + Vector2(-l.u.y, l.u.x) * -to
	h.p.x = c.x
	h.p.z = c.y

## In the air, with an edge before him that his leap does not clear.
static func _grasp(h: Hero, way: Vector2) -> void:
	if way == Vector2.ZERO or h.v.y > 4.0 or h.heavy or not h.dash.is_empty() or not h.one.is_empty() or Main.it.hands.aim: return
	for s: float in [0.30, 0.45, 0.60]:
		var q := Vector2(h.p.x, h.p.z) + way * s
		var t := maxf(Build.built(q.x, q.y, h.p.y + REACH - 0.5), top(q.x, q.y, h.p.y + REACH - 0.5))      # (what is his own: a town's wall is climbed with a rope)
		var d := t - h.p.y
		if d < 0.02 or h.v.y > 1.2 and d > 0.5: continue      # he clears it, or is still on his way up
		var l := at(Vector3(q.x, t, q.y), way)
		if l == null and (d < LEAST or h.p.y - maxf(Build.ground_at(h.p.x, h.p.z), Build.footing(h.p.x, h.p.z, h.p.y)) < 0.5): continue      # up a stair he comes by his feet
		if l and l.low and d < LEAST: continue
		if l:
			var k := l.over(q.x, q.y)
			if l.low or l.half <= NARROW: q = l.a + l.u * clampf(k.x, minf(0.15, l.long / 2.0), maxf(l.long - 0.15, l.long / 2.0))
		else: q += way * 0.12
		if not _room(q, t, h): continue
		var beyond := q + way * 0.9
		var runs := _run > 0.35 and t - maxf(Build.ground_at(beyond.x, beyond.y), Build.footing(beyond.x, beyond.y, t)) < 1.7      # he came running, and it is no wall to fall from: up and over it in one go
		up = {"t": 0.0, "long": 0.20 + 0.26 * d, "from": h.p, "to": Vector3(q.x, t, q.y), "yaw": atan2(way.x, way.y), "hp": Play.S.hp, "runs": runs}
		h.v = Vector3.ZERO
		Snd.say("jump", 0.45, 0.85)
		return _pull(h, 0.0)

## Whether he can stand there, and nothing is over him on the way.
static func _room(q: Vector2, t: float, h: Hero) -> bool:
	if minf(Build.ceiling(q.x, q.y, t), Tops.ceiling(q.x, q.y, t)) < t + 1.5 or Build.ceiling(h.p.x, h.p.z, h.p.y) < t + 0.9 or Build.bars(q.x, q.y, t) != null: return false
	for w: Array in Things.walls_near(q.x, q.y):
		if w.size() > 8 or t > w[5] - 0.3 or t + 1.6 < w[6]: continue
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q, Vector2(w[0], w[1]), Vector2(w[2], w[3]))) < w[4] + 0.12: return false
	return Tops.bar(Tops.at(q.x, q.y), q.x, q.y, t, 0.4) <= Tops.NONE

static func _rise(u: float) -> float: return smoothstep(0.0, 0.85, u)

static func _pull(h: Hero, dt: float) -> void:
	if h.down or Play.S.hp < up.hp - 0.01 or h.fixed != null and not h.fixed.has("perch"):      # struck: he lets go
		if h.fixed != null and h.fixed.has("perch"): h.fixed = null
		h.ground = false
		h.rung = false
		h.climbs = false
		up = {}
		return
	up.t += dt
	var u := minf(1.0, up.t / up.long)
	var from: Vector3 = up.from
	var to: Vector3 = up.to
	var over := smoothstep(0.42, 1.0, u)
	h.p = Vector3(lerpf(from.x, to.x, over), lerpf(from.y, to.y, _rise(u)), lerpf(from.z, to.z, over))
	h.rung = true
	h.climbs = true
	if u < 1.0:
		h.fixed = {"x": h.p.x, "y": h.p.y, "z": h.p.z, "yaw": lerp_angle(h.yaw, up.yaw, 1.0 - exp(-18.0 * dt)), "clip": "idle", "k": 14.0, "perch": true}
		return
	h.fixed = null
	h.p = to
	h.v = Vector3.ZERO
	h.ground = true
	h.jumped = false
	h.rung = false
	h.climbs = false
	h.land = 0.35
	holds = not up.runs
	_air = false
	up = {}
	Snd.step(Ears.ground(h, true), 0.8)

## His hands on the edge, then a knee up on it, and he comes up over it: as it lies from his feet now (Hero._pose).
static func pose() -> PackedVector4Array:
	var h: Hero = Main.it.hero
	var u: float = clampf(up.t / up.long, 0.0, 1.0)
	var rest: float = (up.to.y - up.from.y) * (1.0 - _rise(minf(1.0, u + 0.045 / up.long)))      # (a little ahead: the pose comes after what is asked of it)
	var far := Vector2(up.to.x - h.p.x, up.to.z - h.p.z).length()
	var bent := sin(PI * clampf((u - 0.25) / 0.75, 0.0, 1.0))
	var knee := smoothstep(0.30, 0.62, u)
	var hand := func(s: float) -> Dictionary: return {"p": [s * (0.22 + 0.05 * bent), maxf(rest + 0.01, 0.10 + 0.5 * maxf(0.0, u - 0.7)), clampf(far + 0.02, 0.24, 0.44)], "y": [-s * 0.6, 0.1, 0.8], "x": [0, -1, 0], "e": [s * 0.9, 0.1, -0.7]}
	return Body.vec({"h": [0.03 * knee, -0.04 - 0.34 * bent, -0.06 - 0.06 * bent], "hr": [-8.0 * knee * bent, 14.0 + 20.0 * bent, 0], "c": [0, 10.0 + 22.0 * bent, 0], "hd": [0, -14.0 - 10.0 * bent], "R": hand.call(-1.0), "L": hand.call(1.0),
		"fL": [0.13, -0.06 - 0.16 * bent, 6, 34.0 * bent, 0.06 + 0.10 * bent], "fR": [-0.14, lerpf(-0.04, minf(far + 0.06, 0.34), knee), -6, 12.0 * (1.0 - knee), clampf(rest, 0.0, 0.50) * knee + 0.10 * bent * (1.0 - knee)]})
