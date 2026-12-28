class_name Ship
extends Node3D
## The small karve: built on a slip on his own shore in three stages, then sailed out of home water, which ends the chapter (Robin, 2026-11-10 and 2026-11-24). What she costs is
## the flat game's (Data.items().KARVE); how she is laid, floats and sails is mine. The sail has three heights; the wind is out of the west, and with it behind or abeam
## she runs. How she floats and what stops her is src/hull.gd's.

const ON_SLIP := ["karve_keel", "karve_ribs"]   ## what stands on the slip after the first stage and the second
const DECK := -0.16
const THWARTS := 0.25                           ## so high he goes along her, from thwart to thwart
const HELM := Vector3(0.20, 0.50, -3.46)        ## on the after bench, the tiller by his right hand
const TILLER := Vector3(0.86, 0.655, 0.036)     ## where his hand is on it, by the oar's own measure
const ARCHER := Vector3(0.0, DECK, -1.7)        ## where he stands with the bow
const OAR := Vector3(-0.903, 0.889, -3.298)
const MAST := Vector3(0, -0.10, 0.22)
const YARD := 5.9                               ## how high the yard hangs: the sail is let down from it
const SPEED := [0.0, 6.2, 9.6]                  ## the most she makes under each height of sail, metres a second
const OUT := 230.0                              ## so far from any land is deeper water
const BACK := 340.0                             ## and so far out the wind brings her round
const KNOCKS := 7

## The sail and the oar, besides the hull.
class Karve extends Hull:
	var sail := 0       ## how much of it he has asked for: none, half, all
	var hung := 0.0     ## how far down it has come
	var full := 0.0     ## how full it stands
	var boom := 0.0     ## the way the yard is braced
	var steer := 0.0

static var it: Ship
static var b: Karve                             ## she, when she floats

var body: Node3D
var hull_on_slip: Node3D
var _stands := -1                               ## which stage stands on the slip
var _parts := {}
var _job := {}                                  ## he works on her: {p, side, n, t}
var _foam := 0.0
var _told := 0.0
var _ended := false                             ## the end stands open: when it is shut she turns home again
var _wants := 0.0                               ## how far off the eye was before he went aboard

static func _st() -> Dictionary:
	var c: Dictionary = Ch1.c()
	if not c.has("ship"): c.ship = {"n": 0}
	return c.ship

static func _slip() -> Variant:
	for q: Dictionary in Build.pieces:
		if q.k == "slip": return q
	return null

static func _kind() -> Hull.Kind:
	var k := Hull.Kind.new()
	k.points = [[0.0, 3.9, 0.35], [0.0, -3.7, 0.30], [0.95, 0.9, 0.0], [-0.95, 0.9, 0.0], [0.9, -1.4, 0.0], [-0.9, -1.4, 0.0]]
	k.keel = 0.5
	k.lift = 15.0
	k.deep = 0.7
	k.high = 0.6
	k.hard = 180.0
	k.dull = 8.0
	k.pitch = 0.055
	k.roll = 0.42
	k.calm = Vector3(2.4, 2.4, 1.7)
	k.upright = 4.0
	k.most = Vector2(0.22, 0.26)
	k.solid = [[-3.4, 0.7], [-2.0, 1.2], [-0.6, 1.2], [0.8, 1.2], [2.2, 1.2], [3.6, 0.7]]
	k.tall = 1.4
	k.ends = [3.6, 1.8, 0.0, -1.8, -3.4]
	k.broad = 1.1
	k.half = Vector2(4.15, 1.05)
	return k

static func start(_scene = null) -> void:
	b = null
	it = Ship.new()
	Main.it.add_child(it)
	if _st().n >= 3: it._afloat()
	it._show()

# ---------------------------------------------------------------- the slip: on the shingle, its foot to the sea

## The way down to the sea from a place on a beach.
static func _down(x: float, z: float) -> Vector2:
	const E := 3.0
	return -Vector2(Land.coast(x + E, z) - Land.coast(x - E, z), Land.coast(x, z + E) - Land.coast(x, z - E)).normalized()

## A slip in his hand turns its foot to the sea by itself and lies on the slope there. g: anything with x, y, z, a.
static func settle(g: Variant) -> void:
	var o := _down(g.x, g.z)
	const E := 4.0
	g.a = atan2(o.x, o.y)
	g.y = maxf(Land.height(g.x, g.z), (Land.height(g.x + o.x * E, g.z + o.y * E) + Land.height(g.x - o.x * E, g.z - o.y * E)) / 2.0) + 0.02

## The closest water out from there deep enough for her to lie in, or null.
static func _water(x: float, z: float, o: Vector2) -> Variant:
	for r in range(8, 46):
		var q := Vector2(x, z) + o * r
		if Land.height(q.x, q.y) < -1.0 and Land.height(q.x - o.x * 4.5, q.y - o.y * 4.5) < -0.55: return q
	return null

## Why no slip may lie there, or "".
static func refuse(g: Variant) -> String:
	var c := Land.coast(g.x, g.z)
	if c < 3.6 or c > 13.0: return "She must lie on a beach"
	var o := _down(g.x, g.z)
	if absf(Land.height(g.x + o.x * 4.0, g.z + o.y * 4.0) - Land.height(g.x - o.x * 4.0, g.z - o.y * 4.0)) > 2.4: return "Too steep"
	if Village.place_at(g.x, g.z, 60): return "That is their beach"
	if _water(g.x, g.z, o) == null: return "No depth of water out there"
	for r in range(-4, 20, 2):
		var q := Vector2(g.x, g.z) + o * r
		for t: Array in Things.near(q.x, q.y):
			if Vector2(t[0], t[1]).distance_to(q) < t[2] + 1.3: return "Something is in the way"
	return ""

# ---------------------------------------------------------------- building her

## How far she has come: 0 nothing, 1 the keel, 2 the strakes, 3 she floats.
static func stage() -> int: return int(_st().n)

static func _next() -> Variant:
	var K: Array = Data.items().KARVE
	return K[stage()] if stage() < K.size() else null

static func _build() -> void:
	var p = _slip()
	var q = _next()
	if p == null or q == null or not it._job.is_empty(): return
	if not Play.can(q.c):
		UI.lack(q.c)
		return
	if stage() == 2 and not Play.S.held.has("l_sail"):
		UI.note("Old Aslak knows how a sail is set")
		return
	Play.pay(q.c)
	var h = Main.it.hero
	var across: float = (h.p.x - p.x) * cos(p.a) - (h.p.z - p.z) * sin(p.a)
	Play.work("mallet")
	it._job = {"p": p, "side": -1.0 if across < 0.0 else 1.0, "n": 0, "t": 0.0}

## Seven knocks of the mallet, here and there along her, and the stage stands.
func _work(dt: float) -> void:
	if _job.is_empty(): return
	_job.t -= dt
	if _job.t > 0.0: return
	var p: Dictionary = _job.p
	var h = Main.it.hero
	if _job.n >= KNOCKS:
		_job = {}
		Play.work(null)
		_done(p)
		return
	_job.n += 1
	_job.t = 0.42
	h.turn_to = atan2(p.x - h.p.x, p.z - h.p.z)
	var s := sin(p.a)
	var c := cos(p.a)
	var side: float = _job.side
	h.act("overhead", {"track": Strokes.TRACK.knock, "dur": 0.42, "hit": 0.68, "root": true, "on": func():
		var u := (randf() - 0.5) * 7.0
		Snd.say("chop", 0.8, 0.9 + randf() * 0.3)
		Snd.say("lay", 0.6)
		Bits.burst("chip", Vector3(p.x + s * u + c * side, p.y + 1.2, p.z + c * u - s * side), 6, 0.5)})

func _done(p: Dictionary) -> void:
	_st().n = stage() + 1
	Bits.burst("dust", Vector3(p.x, p.y + 0.4, p.z), 30, 5.0)
	Snd.say("fall", 0.4, 1.3)
	Play.did("ship:%d" % stage())
	if stage() == 3: UI.fade(_launch, 0.7)
	else: UI.note(["", "The keel is laid", "The strakes are up"][stage()])
	_show()
	Play.save()

func _launch() -> void:
	var p = _slip()
	var o := _down(p.x, p.z)
	var w = _water(p.x, p.z, o)
	if w == null: w = Vector2(p.x, p.z) + o * 22.0
	_st().merge({"x": w.x, "z": w.y, "yaw": atan2(o.x, o.y)}, true)
	_afloat()
	Snd.say("shove", 1.8)
	Snd.say("splash", 1.4)
	UI.card("The karve", "She floats. The west wind is waiting.")
	Play.save()

## What stands on the slip.
func _show() -> void:
	var p = _slip()
	var n := stage() if p else 0
	if n == _stands: return
	_stands = n
	if hull_on_slip: hull_on_slip.queue_free()
	hull_on_slip = null
	if n < 1 or n > 2: return
	hull_on_slip = Main.it.things.one(ON_SLIP[n - 1])
	add_child(hull_on_slip)
	hull_on_slip.position = Vector3(p.x, p.y + 0.04, p.z)
	hull_on_slip.rotation.y = p.a

# ---------------------------------------------------------------- she floats

func _afloat() -> void:
	var s := _st()
	if body: body.queue_free()
	if b: b.lie(false)
	b = Karve.new(_kind(), s.x, s.z, s.yaw)
	body = Node3D.new()
	add_child(body)
	for q: Array in [["hull", "karve", Vector3.ZERO], ["mast", "karveMast", MAST], ["sail", "karveSail", MAST], ["furl", "karveSailFurled", MAST], ["oar", "karveOar", OAR]]:
		var m: MeshInstance3D = Main.it.things.one(q[1])
		m.position = q[2]
		body.add_child(m)
		_parts[q[0]] = m
	_unrig()
	b.lie(true)
	_rig()
	body.transform = b.at()

## The mast's shape has the yard and its two braces in it: they are taken out, so that the yard can be braced round with the sail and the braces go with its ends.
static var _split := {}
func _unrig() -> void:
	var mast: MeshInstance3D = _parts.mast
	if _split.is_empty(): _split = _taken_apart(mast.mesh)
	mast.mesh = _split.mast
	for n in ["yard", "brace1", "brace-1"]:
		var m := MeshInstance3D.new()
		m.mesh = _split[n]
		m.material_override = mast.material_override
		m.position = MAST
		body.add_child(m)
		_parts[n] = m

static func _taken_apart(m: Mesh) -> Dictionary:
	var a := m.surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	# which corners hang together: the same place, or the same triangle
	var root := PackedInt32Array(range(V.size()))
	var top := func(i: int) -> int:
		while root[i] != i: i = root[i]
		return i
	var at_ := {}
	for i in V.size():
		var k := Vector3i((V[i] * 500.0).round())
		if at_.has(k): root[top.call(i)] = top.call(at_[k])
		else: at_[k] = i
	for t in range(0, I.size(), 3):
		root[top.call(I[t + 1])] = top.call(I[t])
		root[top.call(I[t + 2])] = top.call(I[t])
	var box := {}
	for i in V.size():
		var r: int = top.call(i)
		box[r] = (box[r] as AABB).expand(V[i]) if box.has(r) else AABB(V[i], Vector3.ZERO)
	var into := {"mast": [], "yard": [], "brace1": [], "brace-1": []}   # plain lists: a packed one would be copied by each append
	for t in range(0, I.size(), 3):
		var q: AABB = box[top.call(I[t])]
		var n := "mast"
		if q.position.y > 5.9 and q.end.y < 6.2 and q.position.z > -0.1: n = "yard"
		elif q.end.y > 5.9 and q.end.y < 6.2 and q.position.z < -2.5: n = "brace1" if q.end.x > 0.0 else "brace-1"
		into[n].append_array([I[t], I[t + 1], I[t + 2]])
	var custom := 0
	for i in 4: custom |= 7 << (Mesh.ARRAY_FORMAT_CUSTOM_BASE + i * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	var out := {}
	for n: String in into:
		a[Mesh.ARRAY_INDEX] = PackedInt32Array(into[n])
		var q := ArrayMesh.new()
		q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.surface_get_format(0) & custom)
		out[n] = q
	return out

## The sail as high, as full and as braced as it is, and the oar as it is held.
func _rig() -> void:
	var up := b.hung >= 0.06
	_parts.furl.visible = not up
	_parts.sail.visible = up
	var s := clampf(b.hung, 0.06, 1.0)
	# it breathes with the gusts
	var full := b.full * (0.96 + 0.05 * sin(Waves.time * 1.9) + 0.03 * sin(Waves.time * 4.7 + 1.0))
	_parts.sail.scale = Vector3(1.0, s, 1.0 - 0.45 * (1.0 - full))
	_parts.sail.position.y = MAST.y + YARD * (1.0 - s)
	_parts.sail.rotation.y = b.boom
	_parts.furl.rotation.y = b.boom
	_parts.yard.rotation.y = b.boom
	for side: float in [1.0, -1.0]:   # a brace is drawn anew from its cleat aft to where the yard's end is now
		var foot := Vector3(0.97 * side, 0.89, -2.92)
		var tip := Vector3(2.53 * side, 6.02, 0.13)
		var now := tip.rotated(Vector3.UP, b.boom)
		var turn := Basis(Quaternion((tip - foot).normalized(), (now - foot).normalized())) * _longer((tip - foot).normalized(), (now - foot).length() / (tip - foot).length())
		var m: MeshInstance3D = _parts["brace%d" % int(side)]
		m.basis = turn
		m.position = MAST + foot - turn * foot
	_parts.oar.rotation.y = b.steer

## Drawn out k times along one way.
static func _longer(d: Vector3, k: float) -> Basis:
	return Basis(Vector3.RIGHT + d * d.x * (k - 1.0), Vector3.UP + d * d.y * (k - 1.0), Vector3.BACK + d * d.z * (k - 1.0))

static func at() -> Karve: return b

static func home() -> void:
	if b == null: return
	b.yaw += PI
	b.x += sin(b.yaw) * 40.0
	b.z += cos(b.yaw) * 40.0
	b.y = NAN
	b.v = 0.0
	b.w = 0.0
	b.sail = 0
	Main.it.view.yaw = b.yaw
	b.float_(1.0)

# ---------------------------------------------------------------- aboard and ashore

## What he can do by the slip and beside her.
static func what(add: Callable, p: Vector3) -> void:
	var s = _slip()
	var q = _next()
	if s and q and it._job.is_empty():
		var across: float = (p.x - s.x) * cos(s.a) - (p.z - s.z) * sin(s.a)
		var along: float = (p.x - s.x) * sin(s.a) + (p.z - s.z) * cos(s.a)
		if absf(across) < 3.4 and absf(along) < 6.0:
			var side := 1.4 * signf(across)
			add.call(q.n, s.x + cos(s.a) * side, s.y + 1.5, s.z - sin(s.a) * side, 0.5, _build, {"c": q.c})
	var o = near(p)
	if o: add.call(o.label, o.x, o.y, o.z, o.d, o.go)

static func near(p: Vector3) -> Variant:
	if b == null or Play.S.aboard or Hull.leaping(): return null
	var q := b.at().affine_inverse() * p
	var along := clampf(q.z, -4.0, 4.0)
	var d := Vector2(q.x, q.z - along).length()
	if d > 4.2 or absf(q.y) > 3.0: return null
	var a := b.beside(0.0, along * 0.8)
	return {"label": "Go aboard", "x": a.x, "y": b.y + 1.5, "z": a.y, "d": d - 3.0, "go": board}

static func board() -> void:
	if b == null: return
	var h = Main.it.hero
	Play.hush()
	h.shove = null
	b.lie(false)
	Play.S.aboard = 3
	Play.S.away = true
	Play.wear()
	# over her side where he stands, and aft to the helm
	var q := b.at().affine_inverse() * h.p as Vector3
	var side := _side(q)
	Hull.over(func(): return b.at() * side, atan2(HELM.x - side.x, HELM.z - side.z) + b.yaw, func():
		Snd.say("land", 0.7, 0.9)
		b.vr += 0.12 * signf(q.x)
		Hull.walk(func(k: float): return b.at() * _along(side, k), side.distance_to(HELM), it._at_helm))

## Where he comes over her side, or goes over it, nearest to a place.
static func _side(q: Vector3) -> Vector3: return Vector3(clampf(q.x, -0.6, 0.6), THWARTS, clampf(q.z, -2.6, 2.8))

## From there to the helm, k of the way: along the thwarts and up on the after bench.
static func _along(side: Vector3, k: float) -> Vector3:
	var q := side.lerp(HELM, k)
	q.y = lerpf(THWARTS, HELM.y, smoothstep(0.75, 1.0, k))
	return q

func _at_helm() -> void:
	var V = Main.it.view
	Snd.say("shove", 1.0)
	V.yaw = b.yaw
	V.pitch = 0.20
	_wants = V.want
	V.want = maxf(V.want, 11.0)
	UI.keys([["W", "more sail"], ["S", "less"], ["A D", "steer"], ["E", "ashore"]], 12.0)
	_stand()

## He stands at the helm and looks where she goes.
func _stand() -> void:
	var q := b.at() * HELM
	Main.it.hero.fixed = {"x": q.x, "y": q.y, "z": q.z, "yaw": b.yaw - 0.12, "tilt": -0.6 * b.p, "roll": 0.6 * b.r,
		"clip": "idle", "rate": 0.7, "k": 9.0, "look": b.at() * Vector3(0, 1.6, 30.0)}

static func ashore() -> Variant:
	if b == null or absf(b.v) > 2.6 or Hull.leaping(): return null
	return b.shore(8.5, -1.0, 7.0)

static func leave() -> void:
	var to = ashore()
	if to == null: return
	b.v = 0.0
	b.u = 0.0
	b.w = 0.0
	b.sail = 0
	Hull.up = false
	_st().merge({"x": b.x, "z": b.z, "yaw": b.yaw}, true)
	if it._wants: Main.it.view.want = it._wants
	var land := func() -> Vector3: return Vector3(to[0], maxf(Land.height(to[0], to[1]), Build.deck(to[0], to[1], 1.6)), to[1])
	var q: Vector3 = b.at().affine_inverse() * land.call()
	var side := _side(q)
	Hull.grasp(false)
	Hull.walk(func(k: float): return b.at() * _along(side, 1.0 - k), side.distance_to(HELM), func():
		Hull.over(land, atan2(to[0] - b.x, to[1] - b.z), _landed, 0.7))

static func _landed() -> void:
	b.lie(true)
	Hull.set_down()

# ---------------------------------------------------------------- sailing

## W a height more of the sail, S a height less.
static func trim(d: int) -> void:
	if b == null or Hull.leaping(): return
	var was := b.sail
	b.sail = clampi(b.sail + d, 0, 2)
	if b.sail == was: return
	Snd.say("sfill" if d > 0 else "sflap", 1.6, 1.0 if d > 0 else 0.9)
	Snd.say("creak", 0.7, 0.8)

func _sail(dt: float) -> void:
	var I: Hands = Main.it.hands
	var side := (1.0 if I.k.a else 0.0) - (1.0 if I.k.d else 0.0)
	b.hung = lerpf([0.0, 0.55, 1.0][b.sail], b.hung, exp(-1.7 * dt))

	# the wind: the yard is braced round to it. Best a little aft of abeam, least into its eye, where she still makes half her way: never a punishment
	var wind: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
	var from := wrapf(atan2(wind.x, wind.y) - b.yaw, -PI, PI)
	var c := cos(from)
	var pull := 0.86 + 0.14 * sin(absf(from) * 1.4) if c > -0.2 else 0.86 + (c + 0.2) * 0.45
	pull *= clampf(0.88 + 0.14 * wind.length(), 0.9, 1.15)
	b.boom = lerpf(clampf(from * 0.55, -0.85, 0.85), b.boom, exp(-1.6 * dt))
	b.full = lerpf(minf(1.0, pull * 1.1), b.full, exp(-2.0 * dt))
	var top: float = SPEED[b.sail] * pull
	b.v += (top - b.v) * (0.30 if top > b.v else 0.22) * dt
	if b.sail == 0 and I.k.s: b.v = lerpf(-1.1, b.v, exp(-0.9 * dt))
	b.heel = b.hung * pull * sin(from) * -0.10

	b.steer = lerpf(-side * 0.22, b.steer, exp(-5.0 * dt))
	b.w += side * (0.16 + 0.055 * minf(8.0, absf(b.v))) * 1.5 * (-1.0 if b.v < -0.2 else 1.0) * dt
	b.w *= exp(-1.5 * dt)
	var turn := b.w * dt
	b.yaw += turn
	Main.it.view.yaw += turn * 0.9
	b.u += -b.w * b.v * 0.35 * dt
	b.u *= exp(-1.2 * dt)

	if b.on > 0.004:   # her keel is on the sand: she stops, and the sail comes down
		var f := minf(6.0, 3.0 + 40.0 * b.on) * dt
		b.v = 0.0 if absf(b.v) < f else b.v - signf(b.v) * f
		if not b.ran:
			b.ran = true
			Snd.say("land", 1.1, 0.7)
			if b.sail:
				b.sail = 0
				Snd.say("sflap", 1.5)
	else: b.ran = false
	var was := Vector2(b.x, b.z)
	if b.go(dt) > 1.0: Snd.say("land", 0.8)
	var fore := b.beside(0.0, 4.0)
	var aft := b.beside(0.0, -4.0)
	if Land.coast(fore.x, fore.y) > 1.4 and b.v > 0.0 or Land.coast(aft.x, aft.y) > 1.4 and b.v < 0.0:
		b.x = was.x
		b.z = was.y
		b.v *= -0.15
		b.u = 0.0
	_spray(dt)
	_far(dt)

## White water thrown from her bow.
func _spray(dt: float) -> void:
	if b.v < 2.0: return
	_foam -= dt * b.v
	if _foam > 0.0: return
	_foam = 2.2
	var across := Vector3(cos(b.yaw), 0, -sin(b.yaw))
	for s in [1.0, -1.0]:
		var q := b.beside(0.4 * s, 4.1)
		Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.y) + 0.1, q.y), mini(8, int(b.v)), 0.0, 0.6, across * s * 1.4 + b.bow() * b.v * 0.4)

## Past the last island is deeper water, where the chapter ends. Further out the wind brings her round.
func _far(dt: float) -> void:
	_told -= dt
	var c := Land.coast(b.x, b.z)
	if not Ch1.c().get("sailed") and c < -OUT:
		Ch1.c().sailed = 1
		b.sail = 1
		_st().merge({"x": b.x, "z": b.z, "yaw": b.yaw + PI}, true)
		Play.did("sailed")
		Play.save()
		UI.ending()
		_ended = true
	if c > -BACK: return
	const E := 8.0
	var to := atan2(Land.coast(b.x + E, b.z) - Land.coast(b.x - E, b.z), Land.coast(b.x, b.z + E) - Land.coast(b.x, b.z - E))
	b.w += clampf(angle_difference(b.yaw, to), -1.0, 1.0) * minf(1.0, (-c - BACK) / 30.0) * 1.2 * dt
	if _told < 0.0:
		_told = 60.0
		UI.note("The wind backs and brings her round")

static func tick(dt: float) -> void:
	if it: it._tick(dt)

func _tick(dt: float) -> void:
	_work(dt)
	_show()
	if b == null: return
	if _ended and UI.is_open() != "end":
		_ended = false
		home()
	var h = Main.it.hero
	var mine: bool = Play.S.aboard == 3
	var far := Vector2(h.p.x - b.x, h.p.z - b.z).length()
	body.visible = mine or far < 500.0
	if not mine and far > 200.0: return
	if mine and not Hull.leaping() and dt > 0.0: _sail(dt)
	else:
		b.sail = 0
		b.hung = lerpf(0.0, b.hung, exp(-2.0 * dt))
		b.v = lerpf(0.0, b.v, exp(-dt))
		b.heel = 0.0
	b.float_(dt)
	body.transform = b.at()
	_rig()
	b.shown(0.0 if mine else far)
	if not mine or Hull.leaping(): return
	var shoots := b.standing(b.sail > 0 or Main.it.hands.k.s)
	Hull.grasp(not shoots)
	if shoots:
		b.stand_at(ARCHER)
		return
	_stand()
	var tiller: Transform3D = body.transform * _parts.oar.transform
	h.reach.R = {"w": true, "p": tiller * TILLER, "y": (tiller.basis * Vector3(1, 0, 0)).normalized(), "k": 40.0}
