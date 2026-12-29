class_name Critters
extends RefCounted
## The smallest life of the open land (Robin, 2026-12-29: "some more wildlife to the open world. It needs to be obvious that they cant be killed tho, but like small rats around houses (rare) or mice/insects in the
## wild. Crabs by the ocean, fish. Small birds in trees and around houses"): grasshoppers that leap from his feet, bumblebees at the bushes, a few fireflies on summer nights, a mouse that darts through the grass,
## now and then a rat along a house wall, crabs that go sideways into the sea, small fish in the shallows, a squirrel that runs up its tree, a hedgehog at dusk, a robin on a fence, a wagtail on the path.
## All of them flee or hide before he is upon them; nothing in the fight or under E knows of them. What there is of each, and when, is in WHEN; every number is mine. Real ones of Scandinavia, drawn larger than life (SIZE).
## src/wild.gd owns this one and has the larger life (birds in flocks, hares, butterflies, leaping fish); the shapes are tools/sculpt/critters.py's, moved in shaders/critter.gdshaderinc.

## season: when in the year (all of it, if left out); hours: from and to; dry: not in rain or a wind; every: seconds until the next; most: so many at once
const WHEN := {
	"hopper": {"season": ["summer"], "hours": [8.0, 20.5], "dry": true, "every": [0.6, 2.0], "most": 8},
	"bee": {"season": ["spring", "summer"], "hours": [7.5, 20.0], "dry": true, "every": [0.4, 1.4], "most": 8},
	"firefly": {"season": ["summer"], "hours": [21.8, 3.4], "dry": true, "every": [0.8, 2.2], "most": 7},
	"mouse": {"season": ["spring", "summer", "autumn"], "every": [14.0, 38.0], "most": 2},
	"rat": {"every": [60.0, 150.0], "most": 1},
	"crab": {"season": ["spring", "summer", "autumn"], "every": [2.0, 7.0], "most": 9},
	"fry": {"season": ["spring", "summer", "autumn"], "every": [1.5, 4.0], "most": 3},
	"squirrel": {"hours": [4.5, 21.0], "every": [22.0, 60.0], "most": 1},
	"hedgehog": {"season": ["spring", "summer", "autumn"], "hours": [19.0, 5.2], "dry": true, "every": [18.0, 50.0], "most": 1},
	"sparrow": {"hours": [4.8, 20.4], "dry": true, "every": [4.0, 13.0], "most": 1},
	"robin": {"hours": [4.5, 21.0], "dry": true, "every": [6.0, 16.0], "most": 1},
	"wagtail": {"season": ["spring", "summer", "autumn"], "hours": [4.8, 20.8], "dry": true, "every": [6.0, 18.0], "most": 2}}
const SIZE := {"mouse": 1.55, "rat": 1.15, "crab": 2.5, "hedgehog": 1.25, "squirrel": 1.30, "hopper": 2.2, "bee": 1.9, "firefly": 0.30, "fry": 0.17}
const FLEES := {"mouse": 2.8, "rat": 5.0, "crab": 5.2, "fry": 4.0, "squirrel": 8.5, "hedgehog": 2.7, "robin": 3.6, "wagtail": 4.4}      ## how near he comes before they go; half of it if he sneaks
const RAT_BY_NIGHT := 3.0            ## so many times as often after dark
const FLOWERS := {"berry": 0.80, "angelica": 1.25, "flax": 0.70, "roseroot": 0.35, "bush": 1.05}      ## what the bees go to, and how high over the ground

class One:
	var kind := ""
	var p := Vector3.ZERO
	var yaw := 0.0
	var st := ""
	var t := 0.0
	var v := 0.0
	var ph := randf() * TAU
	var go := 0.0
	var nose := 0.0
	var grow := 0.0            ## it comes out of the grass and is gone in it again: 0 to 1
	var own := randf()
	var tint := 0.85 + randf() * 0.3
	var size := 0.9 + randf() * 0.2
	var left := 0.0            ## how far it still runs
	var a := Vector3.ZERO      ## whatever its kind keeps
	var b := Vector3.ZERO
	var c := 0.0
	var gone := false
	var L := []

static var all := {}           ## kind: its Ones
static var _in := {}           ## kind: seconds until the next may come
static var _flowers := []
static var _look := 0.0
static var _mild := true
static var _village := INF     ## how far the nearest house is
static var rows := {}
static var only := ""          ## the tests: this kind and no other

static func start(w: Wild) -> void:
	all = {}
	_in = {}
	_flowers = []
	for k: String in WHEN:
		all[k] = [] as Array[One]
		_in[k] = randf() * minf(12.0, WHEN[k].every[1])
	const OWN := "cull_disabled, skip_vertex_transform"
	var beast := func(k: String, shape: String, most: int, defs: Array, shade := true) -> void:
		rows[k] = w._row("critter_" + k, Data.mesh(shape, 0), most, "critter", OWN, defs, shade)
	beast.call("mouse", "critter_mouse", 2, ["INK .30", "HIP .016", "STEP .012", "TAIL .022"])
	beast.call("rat", "cave_rat", 2, ["INK .35", "HIP .034", "STEP .020", "TAIL .030"])
	beast.call("crab", "critter_crab", 10, ["INK .30", "HIP .015", "STEP .012", "ASIDE"])
	beast.call("hedgehog", "critter_hedgehog", 1, ["INK .30", "HIP .030", "STEP .014"])
	beast.call("rolled", "critter_rolled", 1, ["INK .30"])
	beast.call("squirrel", "critter_squirrel", 1, ["INK .35", "HIP .036", "STEP .030", "TAIL .030"])
	beast.call("squirrel_sit", "critter_squirrel_sit", 1, ["INK .35", "TAIL .012"])
	beast.call("hopper", "critter_hopper", 8, ["INK .15", "LEAP"], false)
	beast.call("bee", "critter_bee", 8, ["INK .10", "WING"], false)
	rows.fry = w._row("critter_fry", Wild._fish_shape(), 30, "wild", OWN, ["FISH", "INK .2"])
	rows.firefly = w._row("critter_firefly", Wild._card(), 8, "critter", "cull_disabled, depth_draw_never, skip_vertex_transform, blend_add", ["GLOW", "INK 0."])
	(rows.firefly as Wild.Row).mat.render_priority = 8

# ---------------------------------------------------------------- when, and where

static func _hour(a: float, b: float) -> bool:
	var h: float = Sky3.hour
	return h >= a and h <= b if a <= b else h >= a or h <= b

static func _may(k: String) -> bool:
	var W: Dictionary = WHEN[k]
	return not Wild.off and (not W.has("season") or Sky3.season in W.season) and (not W.has("hours") or _hour(W.hours[0], W.hours[1])) and (_mild or not W.get("dry", false))

## Whether another of them may come now.
static func _due(k: String, dt: float) -> bool:
	if only and only != k: return false
	_in[k] -= dt * (RAT_BY_NIGHT if k == "rat" and Sky3.now.night > 0.5 else 1.0)
	if _in[k] > 0.0 or all[k].size() >= WHEN[k].most: return false
	_in[k] = 0.16 if k != "rat" else 0.6      # two places are looked at, and two others a moment later: never many in one frame
	return _may(k)

static func _wait(k: String) -> void: _in[k] = randf_range(WHEN[k].every[0], WHEN[k].every[1])

## A place between so and so far from him: ahead of him if he goes, else anywhere round him.
static func _ahead(lo: float, hi: float, wide := 1.1) -> Vector2:
	var a := Wild.yaw + (randf() - 0.5) * 2.0 * wide if Wild.v > 0.5 or randf() < 0.6 else randf() * TAU
	var r := lerpf(lo, hi, randf())
	return Vector2(Wild.p.x + sin(a) * r, Wild.p.z + cos(a) * r)

static func _outside(x: float, z: float) -> bool: return Houses.roof_over(x, z, Land.height(x, z)) > 1e8

static func _grass(s: Vector2, bare := 0.3) -> bool:
	return Land.coast(s.x, s.y) > 6.5 and Land.height(s.x, s.y) > 0.4 and absf(Land.height(s.x, s.y) - Wild.p.y) < 5.0 and Land.kind_at(s.x, s.y) == "" and Land.worn(s.x, s.y) < bare and Land.fresh(s.x, s.y) == null \
		and Wild._open(s.x, s.y, 0.2) and _outside(s.x, s.y)

## Ground a small beast is seen on: the grass is higher than it.
static func _low(s: Vector2) -> bool: return Land.worn(s.x, s.y) > 0.4 or Land.kind_at(s.x, s.y) != "" or Land.coast(s.x, s.y) < 5.5

static func _put(kind: String, at: Vector2) -> One:
	var o := One.new()
	o.kind = kind
	o.p = Vector3(at.x, Land.height(at.x, at.y), at.y)
	o.yaw = randf() * TAU
	all[kind].append(o)
	return o

static func _far(o: One) -> float: return Vector2(o.p.x - Wild.p.x, o.p.z - Wild.p.z).length()

## How near he may come to it just now.
static func _shy(kind: String) -> float: return FLEES[kind] * (0.5 if Wild.sneak else 1.25 if Wild.v > Hero.RUNS else 1.0)

static func _row(k: String, o: One, y := 0.0, c := 0.0) -> void:
	(rows[k] as Wild.Row).put([o.p.x, o.p.y + y, o.p.z, SIZE.get(o.kind, 1.0) * o.size * o.grow, o.yaw, o.nose, 0.0, o.ph, o.go, c, o.tint, o.own])

static func _turn(o: One, to: float, k: float, dt: float) -> void: o.yaw += wrapf(to - o.yaw, -PI, PI) * (1.0 - exp(-k * dt))

## A step on over the ground; false if something stands there.
static func _step(o: One, dt: float, r := 0.08) -> bool:
	var x := o.p.x + sin(o.yaw) * o.v * dt
	var z := o.p.z + cos(o.yaw) * o.v * dt
	if not Wild._open(x, z, r) or Land.height(x, z) < 0.08 or Land.fresh(x, z) != null: return false
	o.p = Vector3(x, Land.height(x, z), z)
	return true

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	_look -= dt
	if _look < 0.0:
		_look = 1.1
		var N := Sky3.now
		_mild = N.rain < 0.05 and N.snow < 0.2 and N.wind < 1.5
		_village = INF
		for r: Dictionary in Houses.rooms: _village = minf(_village, Vector2((r.x0 + r.x1) / 2.0 - Wild.p.x, (r.z0 + r.z1) / 2.0 - Wild.p.z).length())
		_flowers = []
		if _may("bee"):
			for g: Dictionary in Things.grow_near(Wild.p.x, Wild.p.z, 13.0):
				if FLOWERS.has(g.k): _flowers.append(Vector3(g.x, Land.height(g.x, g.z) + FLOWERS[g.k], g.z))
	if Wild.off:
		for k: String in all: all[k].clear()
	else:
		_hopper_comes(dt)
		_bee_comes(dt)
		_firefly_comes(dt)
		_mouse_comes(dt)
		_rat_comes(dt)
		_crab_comes(dt)
		_fry_comes(dt)
		_squirrel_comes(dt)
		_hedgehog_comes(dt)
	for k: String in ["hopper", "bee", "firefly", "mouse", "rat", "crab", "fry", "squirrel", "hedgehog"]:
		var L: Array[One] = all[k]
		if L.is_empty(): continue
		var go: Callable = _go[k]
		for i in range(L.size() - 1, -1, -1):
			go.call(L[i], dt)
			if L[i].gone or _far(L[i]) > 34.0: L.remove_at(i)
	for k: String in rows: (rows[k] as Wild.Row).send()

static var _go := {"hopper": _hopper, "bee": _bee, "firefly": _firefly, "mouse": _mouse, "rat": _rat, "crab": _crab, "fry": _fry, "squirrel": _squirrel, "hedgehog": _hedgehog}

# ---------------------------------------------------------------- the grasshopper: out of the grass before his feet, one long leap, and it is not to be seen again

static func _hopper_comes(dt: float) -> void:
	if Wild.v < 0.7 or not _due("hopper", dt): return
	for i in 3:
		var a := Wild.yaw + (randf() - 0.5) * 2.2
		var r := 0.8 + randf() * 1.3
		var s := Vector2(Wild.p.x + sin(a) * r, Wild.p.z + cos(a) * r)
		if not _grass(s) or Wild.wood > 0.75: continue
		var o := _put("hopper", s)
		o.grow = 1.0
		o.st = "sit"
		_leap(o, a + (randf() - 0.5) * 1.6)
		if randf() < 0.35: continue      # two at once
		break
	_wait("hopper")

static func _leap(o: One, a: float) -> void:
	o.st = "air"
	o.yaw = a
	o.v = 1.9 + randf() * 1.3
	o.c = 2.3 + randf() * 0.9
	o.t = 0.0
	Snd.at("hopper", o.p, 0.35, 0.9 + randf() * 0.25)

static func _hopper(o: One, dt: float) -> void:
	if o.st == "sit" and _far(o) < 0.9 and o.t < 2.8: _leap(o, atan2(o.p.x - Wild.p.x, o.p.z - Wild.p.z) + (randf() - 0.5))
	if o.st == "air":
		o.t += dt
		o.c -= 9.8 * dt
		o.p += Vector3(sin(o.yaw) * o.v, o.c, cos(o.yaw) * o.v) * dt
		o.nose = -atan2(o.c, o.v)
		var g := Land.height(o.p.x, o.p.z) + 0.10      # it lands in the blades, not under them
		if o.p.y <= g and o.c < 0.0:
			o.p.y = g
			o.st = "sit"
			o.nose = -0.25
			o.t = 1.2 + randf() * 3.0
		_row("hopper", o, 0.0, clampf(1.2 - o.t * 1.5, 0.35, 1.0) if o.st == "air" else 0.0)
		return
	o.t -= dt
	if o.t < 0.0:
		o.grow -= dt * 5.0
		o.p.y -= dt * 0.4
		o.gone = o.grow <= 0.0
	_row("hopper", o)

# ---------------------------------------------------------------- the bumblebee: from bush to bush, and a while before each

static func _bee_comes(dt: float) -> void:
	if _flowers.is_empty() or not _due("bee", dt): return
	var f: Vector3 = _flowers.pick_random()
	var o := _put("bee", Vector2(f.x, f.z))
	o.p = f + Wild._any(3.0) + Vector3(0, 0.8, 0)
	o.b = f + Wild._any(0.8)
	o.t = -1.0
	_wait("bee")

static func _bee(o: One, dt: float) -> void:
	o.grow = minf(1.0, o.grow + dt * 3.0)
	var gap := o.b - o.p
	var d := gap.length()
	if o.t < 0.0:      # on its way, in a swinging line
		o.v = lerpf(o.v, minf(2.6, 0.5 + d * 1.6), 1.0 - exp(-4.0 * dt))
		o.p += gap / maxf(d, 0.01) * minf(d, o.v * dt) + Vector3(sin(Sky3.time * 5.1 + o.own * 40.0), sin(Sky3.time * 6.7 + o.own * 90.0), cos(Sky3.time * 4.3 + o.own * 60.0)) * 0.35 * dt
		_turn(o, atan2(gap.x, gap.z), 6.0, dt)
		if d < 0.12: o.t = 0.8 + randf() * 2.6
	else:              # and hangs before the flower, working
		o.t -= dt
		o.p = o.b + Vector3(sin(Sky3.time * 3.1 + o.own * 40.0) * 0.05, sin(Sky3.time * 4.7 + o.own * 70.0) * 0.035, cos(Sky3.time * 2.7 + o.own * 50.0) * 0.05)
		if o.t < 0.0:
			var near := _flowers.filter(func(f: Vector3) -> bool: return f.distance_to(o.b) < 9.0)
			if near.is_empty() or not _may("bee"):
				o.b = o.p + Vector3(randf() - 0.5, 0.35, randf() - 0.5) * 40.0
				o.c = 1.0
			else: o.b = (near.pick_random() as Vector3) + Wild._any(0.9)
			o.t = -1.0
	o.gone = o.c > 0.0 and o.p.y > Land.height(o.p.x, o.p.z) + 5.0
	if _far(o) < 1.8 and randf() < dt * 0.35: Snd.at("bee", o.p, 0.35, 0.92 + 0.16 * o.own)
	_row("bee", o)

# ---------------------------------------------------------------- the firefly: a soft point over the grass that comes and goes, few of them

static func _firefly_comes(dt: float) -> void:
	if not _due("firefly", dt): return
	for i in 2:
		var s := _ahead(4.0, 15.0, 1.6)
		if not _grass(s) or _village < 14.0: continue
		var o := _put("firefly", s)
		o.p.y += 0.35 + randf() * 0.7
		o.a = o.p
		o.t = 14.0 + randf() * 20.0
		_wait("firefly")
		return

static func _firefly(o: One, dt: float) -> void:
	o.t -= dt
	o.c += dt
	var u := fposmod(o.c + o.own * 5.0, 4.6)      # a slow breath of light, and a longer dark
	var k := smoothstep(0.0, 0.7, u) * smoothstep(2.1, 1.1, u)
	o.a += Vector3(sin(Sky3.time * 0.23 + o.own * 40.0), 0, cos(Sky3.time * 0.19 + o.own * 70.0)) * 0.22 * dt
	o.p = o.a + Vector3(sin(o.c * 0.9 + o.own * 9.0) * 0.18, sin(o.c * 0.7 + o.own * 20.0) * 0.16, cos(o.c * 0.8) * 0.18)
	o.go = k * minf(1.0, o.t) * smoothstep(0.8, 2.4, _far(o)) * Sky3.now.night
	o.gone = o.t < 0.0 or not _may("firefly")
	o.grow = 1.0
	if o.go > 0.01: _row("firefly", o)

# ---------------------------------------------------------------- the wood mouse: across the way he goes, a stop, and into the grass

static func _mouse_comes(dt: float) -> void:
	if not _due("mouse", dt): return
	for i in 2:      # over a bare place, from the grass on one side of it to the grass on the other
		var m := _ahead(4.0, 8.0, 0.8)
		if not _low(m) or Land.coast(m.x, m.y) < 5.0 or not _outside(m.x, m.y) or absf(Land.height(m.x, m.y) - Wild.p.y) > 2.0: continue
		var a := atan2(m.x - Wild.p.x, m.y - Wild.p.z) + (PI / 2.0 if randf() < 0.5 else -PI / 2.0) * (0.8 + randf() * 0.3)
		var s := m - Vector2(sin(a), cos(a)) * 1.6
		if not Wild._open(s.x, s.y, 0.15) or Land.fresh(s.x, s.y) != null: continue
		var o := _put("mouse", s)
		o.st = "run"
		o.yaw = a
		o.left = 3.5 + randf() * 3.5
		o.t = 0.5 + randf() * 0.7
		if _far(o) < 6.0 and randf() < 0.6: Snd.at("mouse", o.p, 0.30, 0.95 + randf() * 0.2)
		_wait("mouse")
		return

static func _darts(o: One, dt: float, pace: float, legs: float) -> void:
	var d := _far(o)
	o.t -= dt
	if o.st == "run" and o.t < 0.0 and d > _shy(o.kind):
		o.st = "stop"
		o.t = 0.35 + randf() * 0.9
	elif o.st == "stop" and (o.t < 0.0 or d < _shy(o.kind)):
		o.st = "run"
		o.t = 0.5 + randf() * 0.9
		o.yaw += (randf() - 0.5) * 0.9
	o.v = lerpf(o.v, pace * (1.35 if d < _shy(o.kind) else 1.0) if o.st == "run" else 0.0, 1.0 - exp(-14.0 * dt))
	o.go = clampf(o.v / pace, 0.0, 1.0)
	o.ph += o.v * dt * legs / o.size
	o.nose = lerpf(o.nose, -0.30 if o.st == "stop" else 0.0, 1.0 - exp(-9.0 * dt))
	o.left -= o.v * dt

static func _mouse(o: One, dt: float) -> void:
	if o.left > 0.0:
		o.grow = minf(1.0, o.grow + dt * 7.0)
		if _far(o) < _shy("mouse"): _turn(o, atan2(o.p.x - Wild.p.x, o.p.z - Wild.p.z), 7.0, dt)
	else:
		o.grow -= dt * 6.0
		o.gone = o.grow <= 0.0
	_darts(o, dt, 2.5, 30.0)
	if o.v > 0.05 and not _step(o, dt): o.yaw += 0.8
	_row("mouse", o, 0.02)

# ---------------------------------------------------------------- the rat: along the foot of a wall and in under it

static func _rat_comes(dt: float) -> void:
	if _village > 22.0 or not _due("rat", dt): return
	var L: Array = Things.walls_in(Rect2(Wild.p.x - 14.0, Wild.p.z - 14.0, 28.0, 28.0)).filter(func(q: Array) -> bool: return q[5] - q[6] > 2.5 and q[5] - q[6] < 6.0 and Vector2(q[2] - q[0], q[3] - q[1]).length() > 1.6)
	L.shuffle()
	for q: Array in L.slice(0, 3):
		var a := Vector2(q[0], q[1])
		var b := Vector2(q[2], q[3])
		var m := (a + b) / 2.0
		var him := Vector2(Wild.p.x, Wild.p.z)
		if m.distance_to(him) < 5.0 or m.distance_to(him) > 13.0: continue
		var way := (b - a).normalized()
		var n := Vector2(-way.y, way.x)
		if n.dot(him - m) < 0.0: n = -n
		var off: Vector2 = n * (float(q[4]) + 0.17)
		if randf() < 0.5:
			var c := a
			a = b
			b = c
			way = -way
		a += off - way * 0.4
		b += off + way * 0.4
		if not _outside(a.x, a.y) or not _outside(b.x, b.y) or absf(Land.height(m.x, m.y) - Wild.p.y) > 2.0: continue
		if not [a, m + off, b].all(func(s: Vector2) -> bool: return Wild._open(s.x, s.y, 0.12)): continue
		var o := _put("rat", a)
		o.yaw = atan2(way.x, way.y)
		o.st = "run"
		o.t = 0.4 + randf() * 0.6
		o.left = a.distance_to(b)
		o.c = o.yaw
		o.a = Vector3(-n.x, 0, -n.y)
		Snd.at("rat_run", o.p, 0.55, 1.05)
		_wait("rat")
		return

static func _rat(o: One, dt: float) -> void:
	if o.left > 0.0:
		o.grow = minf(1.0, o.grow + dt * 6.0)
		_turn(o, o.c, 9.0, dt)
	else:
		_turn(o, atan2(o.a.x, o.a.z), 9.0, dt)
		o.grow -= dt * 5.0
		o.gone = o.grow <= 0.0
	_darts(o, dt, 2.3, 17.0)
	o.p += Vector3(sin(o.yaw), 0, cos(o.yaw)) * o.v * dt
	o.p.y = Land.height(o.p.x, o.p.z)
	_row("rat", o)

# ---------------------------------------------------------------- the shore crab: sideways, and into the water

static func _crab_comes(dt: float) -> void:
	if Land.coast(Wild.p.x, Wild.p.z) > 16.0 or not _due("crab", dt): return
	for i in 2:
		var s := _ahead(5.8, 12.0, 1.3)
		var k := Land.coast(s.x, s.y)
		if k < 0.2 or k > 2.0 or Land.height(s.x, s.y) > 1.1 or Land.height(s.x, s.y) < 0.03 or Wild._steep(s.x, s.y) > 0.45 or not Wild._open(s.x, s.y, 0.15): continue
		for j in randi_range(2, 4):
			var at := s + Vector2(randf() - 0.5, randf() - 0.5) * 2.4
			if all.crab.size() >= WHEN.crab.most or Land.height(at.x, at.y) < 0.02 or not Wild._open(at.x, at.y, 0.1): continue
			var o := _put("crab", at)
			o.st = "sit"
			o.t = randf() * 4.0
			o.size = 0.7 + randf() * 0.5
		_wait("crab")
		return

static func _crab(o: One, dt: float) -> void:
	o.t -= dt
	var d := _far(o)
	var want := 0.0
	if o.st != "flee" and (d < _shy("crab") or Wild.loud > 0.0 and d < 14.0):
		o.st = "flee"
		o.t = randf() * 0.25      # they do not all start at once
		if randf() < 0.5: Snd.at(Fight._either("crab", "scuttle"), o.p, 0.35, 1.0 + randf() * 0.3)
	if o.st == "flee":
		if o.t < 0.0:
			var w := Wild._out(o.p.x, o.p.z)
			var by := Vector2(o.p.x - Wild.p.x, o.p.z - Wild.p.z).normalized()
			w = (w + by * 0.45).normalized()
			_aside(o, w, 10.0, dt)
			want = 1.5
	elif o.t < 0.0:
		o.st = "go" if o.st == "sit" else "sit"
		o.t = 0.4 + randf() * 0.7 if o.st == "go" else 1.5 + randf() * 5.0
		o.c = 1.0 if randf() < 0.5 else -1.0
	elif o.st == "go": want = 0.28
	o.v = lerpf(o.v, want, 1.0 - exp(-12.0 * dt))
	o.go = clampf(o.v / 0.5, 0.0, 1.0)
	o.ph += dt * (7.0 + 24.0 * o.go)
	if o.v < 0.01 and o.grow >= 1.0:
		_row("crab", o)
		return
	var x := o.p.x + cos(o.yaw) * o.v * o.c * dt
	var z := o.p.z - sin(o.yaw) * o.v * o.c * dt
	var h := Land.height(x, z)
	if (h > 0.02 or o.st == "flee") and (Wild._open(x, z, 0.08) or o.st == "flee"): o.p = Vector3(x, h, z)
	else: o.c = -o.c
	o.nose = lerpf(o.nose, 0.0, 0.1)
	if d < 1.1 and o.st == "flee" and o.b.x == 0.0:      # under his very feet: it digs itself in
		o.b.x = 1.0
		Bits.burst("dust", o.p + Vector3(0, 0.03, 0), 3)
	if h < Waves.level(x, z) - 0.40 or o.b.x > 0.0: o.grow -= dt * (6.0 if o.b.x > 0.0 else 3.0)
	else: o.grow = minf(1.0, o.grow + dt * 5.0)
	o.gone = o.grow <= 0.0
	_row("crab", o)

## Turned so that one of its sides leads: whichever is nearer.
static func _aside(o: One, w: Vector2, k: float, dt: float) -> void:
	var a := atan2(-w.y, w.x)
	if absf(wrapf(a - o.yaw, -PI, PI)) > PI / 2.0:
		a += PI
		o.c = -1.0
	else: o.c = 1.0
	_turn(o, a, k, dt)

# ---------------------------------------------------------------- small fish in the shallows, of the sea and of the lakes: a shoal that turns as one

static func _fry_comes(dt: float) -> void:
	if not _due("fry", dt): return
	for i in 2:
		var s := _ahead(4.5, 14.0, 1.6)
		var d := Waves.depth(s.x, s.y)
		if d < 0.32 or d > 1.15 or absf(Waves.level(s.x, s.y) - Wild.p.y) > 3.0 or not Wild._open(s.x, s.y, 0.3): continue
		var o := _put("fry", s)
		o.t = 1.0 + randf() * 3.0
		for j in randi_range(6, 10): o.L.append([Vector3((randf() - 0.5) * 0.9, (randf() - 0.5) * 0.16, (randf() - 0.5) * 1.3), randf(), 0.8 + randf() * 0.5, -INF])
		_wait("fry")
		return

static func _fry(o: One, dt: float) -> void:
	o.t -= dt
	var d := _far(o)
	if o.st != "dart" and d < _shy("fry") and Wild.v > 0.3:
		o.st = "dart"
		o.t = 0.5 + randf() * 0.4
		o.c = atan2(o.p.x - Wild.p.x, o.p.z - Wild.p.z) + (randf() - 0.5) * 1.2
	elif o.t < 0.0:
		o.st = ""
		o.t = 1.5 + randf() * 3.0
		o.c = o.yaw + (randf() - 0.5) * 2.4
	if int(o.a.x) % 6 == 0 or o.a.x < 2.0: o.b.y = Waves.depth(o.p.x + sin(o.c) * 0.9, o.p.z + cos(o.c) * 0.9)      # how deep it is ahead: asked now and then
	var deep := o.b.y
	if deep < 0.28 or deep > (3.2 if o.st == "dart" else 1.7): o.c += 2.6 * dt * (1.0 if o.own > 0.5 else -1.0) * (3.0 if o.st == "dart" else 1.0)      # along the shallows, not out of them
	_turn(o, o.c, 9.0 if o.st == "dart" else 2.5, dt)
	o.v = lerpf(o.v, 5.2 if o.st == "dart" else 0.28 + 0.2 * o.own, 1.0 - exp(-(9.0 if o.st == "dart" else 2.0) * dt))
	var nx := o.p.x + sin(o.yaw) * o.v * dt
	var nz := o.p.z + cos(o.yaw) * o.v * dt
	if deep > 0.2 or Waves.depth(nx, nz) > 0.2:
		o.p.x = nx
		o.p.z = nz
	var y := Waves.level(o.p.x, o.p.z)
	if d < 1.2: o.b.x = 1.0      # scattered: nowhere to be seen until the next shoal
	o.grow = minf(1.0, o.grow + dt * 1.5) if o.b.x == 0.0 else o.grow - dt * 3.0
	o.gone = o.grow <= 0.0
	o.ph += dt * (9.0 + o.v * 14.0)
	o.a.x += 1.0
	var nr := 0
	for q: Array in o.L:
		var at := o.p + (q[0] as Vector3).rotated(Vector3.UP, o.yaw) + Vector3(sin(Sky3.time * 0.8 + q[1] * 20.0), 0, cos(Sky3.time * 0.7 + q[1] * 30.0)) * 0.10
		nr += 1
		if q[3] == -INF or (int(o.a.x) + nr) % 8 == 0: q[3] = Land.height(at.x, at.z) + 0.06
		var low: float = q[3]
		at.y = clampf(y - 0.07 - 0.10 * q[1] + q[0].y * 0.5, low, maxf(low, y - 0.05))
		(rows.fry as Wild.Row).put([at.x, at.y, at.z, SIZE.fry * q[2] * o.grow, o.yaw + sin(Sky3.time * 1.3 + q[1] * 40.0) * 0.25, 0.0, o.ph + q[1] * 9.0, 0.0, 0.0, 0.0, 0.0, 0.0])

# ---------------------------------------------------------------- the squirrel: sits and eats beneath its tree, and is up it, always on the far side of him

static func _squirrel_comes(dt: float) -> void:
	if Wild.trees.is_empty() or not _due("squirrel", dt): return
	for i in 2:
		var t: Array = Wild.trees.pick_random()
		var at: Vector3 = t[0]
		if t[2] < 9.0 or t[2] > 20.0 or t[1] < 6.0 or t[3] == "spruce" and randf() < 0.8 or absf(at.y - Wild.p.y) > 4.0: continue
		if Wild.v > 0.5 and absf(wrapf(atan2(at.x - Wild.p.x, at.z - Wild.p.z) - Wild.yaw, -PI, PI)) > 1.0: continue
		var r := 0.0
		for q: Array in Things.near(at.x, at.z): if Vector2(q[0] - at.x, q[1] - at.z).length() < 0.4: r = maxf(r, q[2])
		if r < 0.12: continue
		var a := atan2(Wild.p.x - at.x, Wild.p.z - at.z) + (randf() - 0.5) * 1.8
		var s := Vector2(at.x + sin(a) * (r + 0.7 + randf() * 0.9), at.z + cos(a) * (r + 0.7 + randf() * 0.9))
		if not Wild._open(s.x, s.y, 0.2) or Land.coast(s.x, s.y) < 4.0 or not _outside(s.x, s.y): continue
		var o := _put("squirrel", s)
		o.a = at
		o.b = Vector3(r, t[1], 0)
		o.st = "sit"
		o.grow = 1.0
		o.t = 9.0 + randf() * 14.0
		o.yaw = atan2(Wild.p.x - s.x, Wild.p.z - s.y) + (randf() - 0.5) * 2.0
		_wait("squirrel")
		return

static func _squirrel(o: One, dt: float) -> void:
	o.t -= dt
	var d := _far(o)
	match o.st:
		"sit":
			if d < _shy("squirrel") or o.t < 0.0 or Wild.loud > 0.0 and d < 24.0:
				o.st = "run"
				Snd.at("squirrel", o.p, 0.5, 0.95 + 0.15 * o.own)
			elif randf() < dt * 0.5: o.yaw += (randf() - 0.5) * 1.6
			_row("squirrel_sit", o, 0.0, 0.03 * sin(Sky3.time * 5.0) * float(fmod(Sky3.time + o.own * 9.0, 3.0) < 0.5))
			return
		"run":
			var to := Vector2(o.a.x - o.p.x, o.a.z - o.p.z)
			_turn(o, atan2(to.x, to.y), 14.0, dt)
			o.v = lerpf(o.v, 3.6, 1.0 - exp(-10.0 * dt))
			o.p.x += sin(o.yaw) * o.v * dt
			o.p.z += cos(o.yaw) * o.v * dt
			o.go = 1.0
			o.ph += dt * 24.0
			o.p.y = Land.height(o.p.x, o.p.z) + absf(sin(o.ph * 0.5)) * 0.07
			if to.length() < o.b.x + 0.12:
				o.st = "up"
				o.c = atan2(o.p.x - o.a.x, o.p.z - o.a.z)
				o.left = 0.12
				o.t = -1.0
				Snd.at("scuttle", o.p, 0.4, 1.15)
		"up":      # round the trunk as it climbs; a stop to look back at him
			var rests := o.t > 0.0
			if not rests and o.left > 1.7 and o.a.y < 1e8 and o.own > 0.0 and d > 4.0:
				o.t = 0.7 + randf() * 0.9
				o.own = -o.own
				rests = true
			o.v = lerpf(o.v, 0.0 if rests else 2.4, 1.0 - exp(-12.0 * dt))
			o.left += o.v * dt
			var away := atan2(o.a.x - Wild.p.x, o.a.z - Wild.p.z)
			o.c += clampf(wrapf(away - o.c, -PI, PI), -1.0, 1.0) * dt * o.v * 0.8
			o.go = clampf(o.v / 2.4, 0.0, 1.0)
			o.ph += dt * 26.0 * o.go
			var r := o.b.x * (1.0 - 0.75 * o.left / o.b.y) * lerpf(1.0, 0.86, clampf(o.left, 0.0, 1.0)) + 0.01
			o.p = Vector3(o.a.x + sin(o.c) * r, o.a.y + o.left, o.a.z + cos(o.c) * r)
			o.yaw = o.c + PI
			o.nose = lerpf(o.nose, -PI / 2.0, 1.0 - exp(-16.0 * dt))
			if o.left > minf(7.0, o.b.y * 0.55): o.grow -= dt * 5.0
			o.gone = o.grow <= 0.0
	_row("squirrel", o)

# ---------------------------------------------------------------- the hedgehog: at dusk, slowly, its nose down; a ball while he stands by

static func _hedgehog_comes(dt: float) -> void:
	if _village > 60.0 and Wild.wood < 0.05 or not _due("hedgehog", dt): return
	for i in 2:
		var s := _ahead(5.0, 13.0, 1.0)
		if not _low(s) or Land.coast(s.x, s.y) < 5.0 or not Wild._open(s.x, s.y, 0.3) or not _outside(s.x, s.y) or Land.fresh(s.x, s.y) != null or absf(Land.height(s.x, s.y) - Wild.p.y) > 3.0: continue
		var o := _put("hedgehog", s)
		o.st = "go"
		o.t = 2.0
		_wait("hedgehog")
		return

static func _hedgehog(o: One, dt: float) -> void:
	o.t -= dt
	var d := _far(o)
	if o.st != "ball" and (d < _shy("hedgehog") or Wild.loud > 0.0 and d < 12.0):
		o.st = "ball"
		o.grow = 0.82
		Snd.at("hedgehog", o.p, 0.5)
	if o.st == "ball":
		if d < FLEES.hedgehog + 0.8: o.t = 3.5
		o.grow = minf(1.0, o.grow + dt * 1.6)
		# his foot rolls it aside
		if d < 0.42: o.v = maxf(o.v, 0.7 + Wild.v * 0.25)
		o.v = move_toward(o.v, 0.0, dt * 2.2)
		if o.v > 0.0:
			o.yaw = atan2(o.p.x - Wild.p.x, o.p.z - Wild.p.z)
			_step(o, dt, 0.10)
			o.nose += o.v * dt / 0.08
		if o.t < 0.0:
			o.nose = 0.0
			o.st = "go"
			o.grow = 0.9
			o.t = 3.0
		_row("rolled", o)
		return
	o.grow = minf(1.0, o.grow + dt * 2.0)
	if o.t < 0.0:
		o.st = "sniff" if o.st == "go" else "go"
		o.t = 1.0 + randf() * 1.6 if o.st == "sniff" else 3.0 + randf() * 5.0
		o.c = o.yaw + (randf() - 0.5) * 1.8
		if d < 7.0: Snd.at("hedgehog", o.p, 0.22, 1.1)
	if o.st == "go": _turn(o, o.c, 1.5, dt)
	if not _low(Vector2(o.p.x + sin(o.c) * 0.8, o.p.z + cos(o.c) * 0.8)): o.c += 1.4 * dt      # it keeps to where the ground is bare
	o.v = lerpf(o.v, 0.34 if o.st == "go" else 0.0, 1.0 - exp(-4.0 * dt))
	o.go = o.v / 0.34
	o.ph += dt * 13.0 * o.go
	o.nose = 0.05 + (0.10 + 0.06 * sin(Sky3.time * 11.0)) * float(o.st == "sniff")
	if not _step(o, dt, 0.12): o.c += 2.0 * dt
	if not _may("hedgehog"): o.grow -= dt * 3.0
	o.gone = o.grow <= 0.0
	_row("hedgehog", o)

# ---------------------------------------------------------------- the birds that go alone: a robin on a fence, a wagtail on the path (drawn by Wild's own row of birds)

class Lone:
	var kind: String
	var F := Wild.Flock.new()
	var b := Wild.Bird.new()
	var st := ""
	var t := 0.0
	var next := 0.0
	var tail := 0.0
	var posts := []
	var moved := 0
	var v := 0.0

static var lone: Array[Lone] = []

static func birds(R: Wild.Row, dt: float) -> void:
	if Wild.off:
		lone.clear()
		return
	_robin_comes(dt)
	_wagtail_comes(dt)
	_sparrow_comes(dt)
	for i in range(lone.size() - 1, -1, -1):
		var q := lone[i]
		var b := q.b
		var K: Dictionary = q.F.K
		var d := Vector2(b.p.x - Wild.p.x, b.p.z - Wild.p.z).length()
		if b.air:
			if Wild._wing(q.F, b, dt) and q.st == "off":
				_let(i)
				continue
		else:
			b.fold = minf(1.0, b.fold + dt * 6.0)
			if q.kind == "robin": _robin(q, d, dt)
			else: _wagtail(q, d, dt)
		if d > 60.0:
			_let(i)
			continue
		var s: float = K.s * b.size
		var flies := b.air and b.t0 >= 0.0
		R.put([b.p.x, b.p.y + (0.0 if flies else s * (0.12 + 0.24 * K.legs) + b.hop), b.p.z, s, b.yaw, b.nose - (0.0 if flies else 0.22 * (1.0 - minf(1.0, absf(b.nose)))), b.roll, b.fold, sin(b.t0 * K.beat + b.ph) * 1.05 if flies else 0.0, q.F.nr, 0.0 if flies else q.tail, 0.0])

static func _let(i: int) -> void:
	all[lone[i].kind].clear()
	lone.remove_at(i)

static func _alone(kind: String) -> Lone:
	var q := Lone.new()
	q.kind = kind
	q.F.kind = kind
	q.F.K = Wild.KIND[kind]
	q.F.nr = Wild.KIND.keys().find(kind)
	lone.append(q)
	return q

## Where a bird may sit on the villages' fences: the tips of their two posts, as they are drawn.
static var _tips := []
static var _tips_of := ""      ## the water they were found in

static func _find_tips() -> void:
	_tips = []
	_tips_of = Waters.now
	for n: String in ["bFence_1", "bFence_2", "bFence_3"]:
		var K: Things.Kind = Things.kinds.get(n)
		if K == null: continue
		var tip := [Vector3.ZERO, Vector3.ZERO]
		for v: Vector3 in (Data.mesh(n, 0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var k := int(v.x > 0.0)
			if v.y > tip[k].y: tip[k] = v
		for i in K.n:
			var at := Things.xf(K.first + i)
			for t: Vector3 in tip: _tips.append(at * t)

static func posts(x: float, z: float, r: float) -> Array:
	if _tips_of != Waters.now: _find_tips()
	return _tips.filter(func(t: Vector3) -> bool: return absf(t.x - x) < r and absf(t.z - z) < r and Vector2(t.x - x, t.z - z).length() < r)

## Sparrows live with people: a little flock down in the yard, from under one roof and up to another.
static func _sparrow_comes(dt: float) -> void:
	if Wild.roofs.is_empty() or Wild.flocks.any(func(f: Wild.Flock) -> bool: return f.kind == "sparrow") or not _due("sparrow", dt): return
	for i in 2:
		var s := _ahead(8.0, 19.0, 1.4)
		if Land.coast(s.x, s.y) < 4.0 or absf(Land.height(s.x, s.y) - Wild.p.y) > 4.0 or not _low(s) or not Wild._open(s.x, s.y, 0.5) or not _outside(s.x, s.y) or Wild._steep(s.x, s.y) > 0.35: continue
		if not Wild.roofs.any(func(o: Array) -> bool: return Vector2(o[0].x - s.x, o[0].z - s.y).length() < 24.0): continue
		Wild.flock("sparrow", s.x, s.y)
		_wait("sparrow")
		return

static func _robin_comes(dt: float) -> void:
	if _village > 70.0 or lone.any(func(q: Lone) -> bool: return q.kind == "robin") or not _due("robin", dt): return
	var L := posts(Wild.p.x, Wild.p.z, 17.0).filter(func(s: Vector3) -> bool: return Vector2(s.x - Wild.p.x, s.z - Wild.p.z).length() > 6.5)
	if L.is_empty(): return
	var q := _alone("robin")
	q.posts = L
	var to: Vector3 = L.pick_random()
	var from := Wild._crown(to.x, to.z, 3.0, 40.0)
	q.b.p = from if from != Vector3.INF else to + Vector3(18.0, 9.0, 12.0)
	q.b.fly(to, 8.0, 0.8)
	q.st = "post"
	q.t = 5.0
	q.next = 1.5
	_wait("robin")

static func _robin(q: Lone, d: float, dt: float) -> void:
	var b := q.b
	q.t -= dt
	q.next -= dt
	b.t -= dt
	if b.t < 0.0:      # it looks about in small jerks, and bobs
		b.t = 0.3 + randf() * 1.3
		b.yaw += (randf() - 0.5) * 1.9
		b.want = -0.25 if randf() < 0.5 else 0.15
	b.nose += (b.want - b.nose) * Wild._ease(20.0, dt)
	q.tail = lerpf(q.tail, 0.35 if b.t < 0.12 else 0.0, 1.0 - exp(-20.0 * dt))
	if d < _shy("robin") or Wild.loud > 0.0 and d < 20.0:
		_flies_off(q)
		return
	if q.next < 0.0 and q.st == "post":
		q.next = 7.0 + randf() * 9.0
		Snd.at("robin", b.p, 0.5)
	if q.t < 0.0:
		if q.st == "post" and randf() < 0.45:      # down for something in the grass
			var g := b.p + Vector3(randf() - 0.5, 0, randf() - 0.5) * 3.0
			g.y = Land.height(g.x, g.z)
			if Wild._open(g.x, g.z, 0.2):
				b.fly(g, 5.0, 0.25)
				q.st = "ground"
				q.t = 1.0 + randf() * 2.0
				return
		var L := q.posts.filter(func(s: Vector3) -> bool: return s.distance_to(b.p) > 1.2 and s.distance_to(b.p) < 9.0 and Vector2(s.x - Wild.p.x, s.z - Wild.p.z).length() > 5.0)
		if L.is_empty() or q.moved > 9:
			_flies_off(q)
			return
		q.moved += 1
		b.fly(L.pick_random(), 6.0, 0.5)
		q.st = "post"
		q.t = 3.0 + randf() * 7.0

static func _flies_off(q: Lone) -> void:
	var b := q.b
	var a := atan2(b.p.x - Wild.p.x, b.p.z - Wild.p.z)
	var to := Wild._crown(b.p.x + sin(a) * 16.0, b.p.z + cos(a) * 16.0, 0.0, 26.0)
	b.fly(to if to != Vector3.INF else b.p + Vector3(sin(a) * 45.0, 14.0, cos(a) * 45.0), q.F.K.v, 1.0)
	q.st = "off"
	Snd.at("flutter", b.p, 0.4)

## Bare ground it likes: a trodden way, a yard, the beach, the edge of a lake.
static func _bare(s: Vector2) -> bool:
	var k := Land.coast(s.x, s.y)
	return Land.height(s.x, s.y) > 0.12 and absf(Land.height(s.x, s.y) - Wild.p.y) < 4.0 and Land.fresh(s.x, s.y) == null and Wild._open(s.x, s.y, 0.25) and _outside(s.x, s.y) and (k > 0.6 and k < 5.5 or Land.worn(s.x, s.y) > 0.5)

static func _wagtail_comes(dt: float) -> void:
	if lone.filter(func(q: Lone) -> bool: return q.kind == "wagtail").size() >= WHEN.wagtail.most or not _due("wagtail", dt): return
	for i in 2:
		var s := _ahead(8.0, 17.0, 0.9)
		if not _bare(s): continue
		var q := _alone("wagtail")
		q.b.p = Vector3(s.x, Land.height(s.x, s.y), s.y) + Vector3(randf() - 0.5, 0.35, randf() - 0.5) * 34.0
		q.b.fly(Vector3(s.x, Land.height(s.x, s.y), s.y), 9.0, 1.0)
		q.st = "stand"
		_wait("wagtail")
		return

static func _wagtail(q: Lone, d: float, dt: float) -> void:
	var b := q.b
	q.t -= dt
	if d < _shy("wagtail") or Wild.loud > 0.0 and d < 20.0:      # on along the way before him, a few times, and then off
		q.moved += 1
		if q.moved < 5:
			for i in 10:
				var a := Wild.yaw + (randf() - 0.5) * 1.4
				var s := Vector2(b.p.x + sin(a) * (7.0 + randf() * 8.0), b.p.z + cos(a) * (7.0 + randf() * 8.0))
				if not _bare(s): continue
				b.fly(Vector3(s.x, Land.height(s.x, s.y), s.y), 8.5, 1.1)
				q.st = "stand"
				q.t = 0.6
				Snd.at("wagtail", b.p, 0.5, 0.95 + randf() * 0.1)
				return
		_flies_off(q)
		return
	if q.t < 0.0:
		q.st = "run" if q.st == "stand" else "stand"
		q.t = 0.35 + randf() * 0.9 if q.st == "run" else 0.5 + randf() * 1.5
		if q.st == "run": b.yaw += (randf() - 0.5) * 2.4
	q.v = lerpf(q.v, 1.5 if q.st == "run" else 0.0, 1.0 - exp(-16.0 * dt))
	if q.v > 0.05:
		var x := b.p.x + sin(b.yaw) * q.v * dt
		var z := b.p.z + cos(b.yaw) * q.v * dt
		if _bare(Vector2(x, z)):
			b.p.x = x
			b.p.z = z
		else: b.yaw += 1.5
	b.ph += q.v * dt * 60.0
	b.hop = absf(sin(b.ph)) * 0.006 * minf(1.0, q.v)
	b.nose = lerpf(b.nose, 0.10 * sin(b.ph) if q.st == "run" else 0.0, 0.2)
	b.p.y = Land.height(b.p.x, b.p.z)
	q.tail = 0.38 * sin(Sky3.time * 17.0) * smoothstep(1.4, 0.2, absf(q.t - 0.9)) if q.st == "stand" else 0.05      # it is never still

static func state() -> Dictionary:
	var o := {}
	for k: String in all: if all[k].size(): o[k] = all[k].size()
	for q in lone: o[q.kind] = o.get(q.kind, 0) + 1
	for q in Wild.flocks: if q.kind == "sparrow": o.sparrow = q.L.size()
	return o
