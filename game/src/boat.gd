class_name Boat
extends Node3D
## Arnor's rowing boat: broken on the shingle below the steading until the morning after the supper, then in the shallows, his to row away (Robin's chain; how she rows is
## mine). A stroke is a pull and a glide; she carries her way, drifts to the outside of a turn, slides down a wave's back, climbs its front and rides up on the sand.
## How she floats and what stops her is src/hull.gd's.

const SEAT := Vector3(0, 0.13, 0.10)        ## on the middle thwart, his back to the bow, as a man rows; his heels on the boards before him
const HEELS := Vector3(0, 0.27, 0.22)
const FEET := Vector3(0, -0.13, -0.15)      ## where he stands with the bow
const PULL := [0.08, 0.55]                  ## the part of a stroke when the blades are in the water
const STROKE := 1.85                        ## seconds; with Shift
const HASTE := 1.5
const ROWS := 9.4                            ## how hard the blades pull with the achievement for it (feats.gd), against 5.6: a quarter faster through the water
const EDGE := 150.0                         ## so far out from any land the swell turns so small a boat back
const HOME := Vector2(-9, 17)               ## the steading

static var it: Boat
static var b: Hull                          ## she, when she is whole
static var broken := false
static var _spot := {}                      ## where she lies at first: {x, z, ox, oz, yaw}, o: out to sea

var body: Node3D
var oars: Array[Node3D] = []
var _solid: Array = []
var _on := false                            ## he pulled last frame
var _ph := 0.0                              ## where in the stroke he is, 0 to 1
var _swing := 0.0                           ## the beat found, on a long straight stretch: she runs as fast again
var _last := 0.0
var _sw := 0.0
var _lift := 0.0
var _spray := 0.0
var _told := 0.0
var _push := 0.0                            ## he has shoved her off the sand: seconds of it left, and which way of hers the sea is
var _seaward := 1.0

static func _kind() -> Hull.Kind:
	var k := Hull.Kind.new()
	k.points = [[0.0, 1.75, 0.13], [0.0, -1.75, 0.10], [0.5, 0.0, 0.0], [-0.5, 0.0, 0.0]]
	k.keel = 0.27
	k.solid = [[-1.5, 0.45], [-0.5, 0.7], [0.5, 0.7], [1.5, 0.45]]
	k.tall = 0.75
	k.ends = [1.3, 0.0, -1.3]
	return k

# ---------------------------------------------------------------- where she lies

## The nearest beach to the steading where a boat can lie, with open water before it.
static func place() -> Dictionary:
	if not Waters.at_home(): return {"x": Main.it.wake.x, "z": Main.it.wake.z, "ox": 0.0, "oz": 1.0, "yaw": 0.0}
	if not _spot.is_empty(): return _spot
	var most := 1e9
	for i in 210:
		var a := i * TAU / 210.0
		var d := Vector2(cos(a), sin(a))
		var r := 20.0
		while r < 130.0:
			var q := HOME + d * r
			var s := Land.coast(q.x, q.y)
			if s > 3.6:
				r += maxf(0.7, (s - 3.6) * 0.6)
				continue
			if s < 2.6: break
			var o := -Vector2(Land.coast(q.x + 1.5, q.y) - Land.coast(q.x - 1.5, q.y), Land.coast(q.x, q.y + 1.5) - Land.coast(q.x, q.y - 1.5)).normalized()
			var open := Land.coast(q.x + o.x * 16.0, q.y + o.y * 16.0) <= -7.0
			for far: Array in [[0.0, 3.0], [6.0, 3.0], [12.0, 2.5]]:
				var e: Vector2 = q + o * far[0]
				if Things.near(e.x, e.y).any(func(t): return Vector2(t[0], t[1]).distance_to(e) < t[2] + far[1]): open = false
			if open and r - 14.0 * o.x < most:   # rather one that looks east, where he is to go
				most = r - 14.0 * o.x
				_spot = {"x": q.x, "z": q.y, "ox": o.x, "oz": o.y, "yaw": atan2(o.x, o.y)}
			break
	if _spot.is_empty(): _spot = {"x": HOME.x, "z": HOME.y, "ox": 1.0, "oz": 0.0, "yaw": PI / 2.0}
	return _spot

## Where Arnor stands by her: {x, y, z, yaw}
static func stand() -> Dictionary:
	var s := place()
	var x: float = s.x - s.oz * 2.4 + s.ox * 1.2
	var z: float = s.z + s.ox * 2.4 + s.oz * 1.2
	return {"x": x, "y": Land.height(x, z), "z": z, "yaw": s.yaw + 2.4}

static func start() -> void:
	it = Boat.new()
	Main.it.add_child(it)
	Hull.up = false
	Hull._way = null
	start_over()

## She stands as the save has her: broken on the beach, or where he left her.
static func start_over() -> void:
	if it: it._lay()

## Mended by morning: she lies in the shallows, his.
static func ready() -> void:
	Play.S.boat = null
	start_over()
	Play.did("mended:boat")

func _lay() -> void:
	if body: body.queue_free()
	if b: b.lie(false)
	for q in _solid: Things.drop_solid(q)
	_solid = []
	body = Node3D.new()
	add_child(body)
	oars = []
	b = null
	var s := place()
	var S = Play.S
	if S.boat == null and not Waters.at_home():      # she lies where he left her, in home water
		broken = false
		return
	broken = not (S.q in ["boat", "east", "done"] or S.boat != null)
	if broken:
		body.add_child(Main.it.things.one("rowboatBroken"))
		body.position = Vector3(s.x, Land.height(s.x, s.z) + 0.26, s.z)
		body.rotation = Vector3(-0.04, s.yaw + 0.25, 0.16)
		for q: Array in _kind().solid:
			var a := body.transform * Vector3(0, 0, q[0])
			var t := [a.x, a.z, q[1], a.y + 0.9, a.y - 1.0, "boat", -1]
			_solid.append(t)
			Things.solid(t)
		Tops.ride("rowboatBroken", body)
		return
	if S.boat == null: S.boat = {"x": s.x + s.ox * 5.4, "z": s.z + s.oz * 5.4, "yaw": s.yaw}
	b = Hull.new(_kind(), S.boat.x, S.boat.z, S.boat.yaw)
	body.add_child(Main.it.things.one("rowboat"))
	for i in 2:
		var o := Node3D.new()
		var m: Node3D = Main.it.things.one("oar")   # its loom inboard of the thole, its blade out along z
		m.rotation.x = PI / 2.0
		m.position.z = -0.52
		o.add_child(m)
		body.add_child(o)
		oars.append(o)
	_shipped()
	body.transform = b.at()
	Tops.ride("rowboat", body)
	if not S.aboard: b.lie(true)

## The oars laid in along her.
func _shipped() -> void:
	for i in 2:
		var s := -1.0 if i else 1.0
		oars[i].position = Vector3(s * 0.26, 0.30, 0.75)
		oars[i].rotation = Vector3(0, PI + s * 0.05, 0)

static func at() -> Hull: return b

# ---------------------------------------------------------------- aboard and ashore

static func near(p: Vector3) -> Variant:
	if broken or b == null or Play.S.aboard or Frost.holds(b.x, b.z) or Hull.leaping() or Play.S.q == "boat" or not Play.S.seen.has("mine"): return null
	var d := Vector2(b.x - p.x, b.z - p.z).length()
	return {"label": "Take the oars", "x": b.x, "y": b.y + 1.1, "z": b.z, "d": d - 1.5, "go": board, "who": b} if d < 3.1 else null

static func board() -> void:
	var h = Main.it.hero
	Play.hush()
	h.shove = null
	b.lie(false)
	Play.S.aboard = 1
	Play.S.away = true
	Play.wear()
	Hull.over(func(): return b.at() * SEAT, b.yaw + PI, it._seated)

func _seated() -> void:
	Snd.say("shove", 1.2)
	Main.it.view.yaw = b.yaw
	Main.it.view.pitch = 0.22
	b.vr += 0.5
	b.vy -= 0.25
	b.load = 0.045
	_on = false
	_swing = 0.0
	_push = 1.3 if Land.coast(b.x, b.z) > -4.5 else 0.0
	_seaward = -1.0 if _uphill().dot(Vector2(sin(b.yaw), cos(b.yaw))) > 0.0 else 1.0
	Main.it.bits.ring(b.x, b.z, 2.4, 0.8, 1.8)
	if not Play.S.seen.has("off"):
		Play.S.seen.off = 1
		var line: Array = Text.lines("line.arnor.shore")
		if line:
			UI.speech("Arnor", line[0])
			Play.later(6.5, func(): if Play.talk == null: UI.speech(null, null))
	_sit()

func _sit() -> void:
	var q := b.at() * SEAT
	Main.it.hero.fixed = {"x": q.x, "y": q.y, "z": q.z, "yaw": b.yaw + PI, "tilt": b.p, "roll": -b.r, "clip": "row", "rate": 0.0001, "at": _ph, "k": 30.0, "feet": HEELS}

## Land under her keel close by, and the place to step out on: [x, z], or null.
static func ashore() -> Variant:
	if b == null or absf(b.v) > 2.2 or Hull.leaping(): return null
	return b.shore(6.0, -0.55)

static func leave() -> void:
	var q = ashore()
	if q == null: return
	var S = Play.S
	Hull.up = false
	b.load = 0.0
	b.vr -= 0.6
	b.v = 0.0
	b.u = 0.0
	S.boat = {"x": b.x, "z": b.z, "yaw": b.yaw}
	S.p = [q[0], Hull.ground(q), q[1], atan2(q[0] - b.x, q[1] - b.z)]      # saved while he is still in the air, he is on the same shore as she
	it._shipped()
	Hull.grasp(false)
	Hull.over(func(): return Vector3(q[0], Hull.ground(q), q[1]), atan2(q[0] - b.x, q[1] - b.z), _landed, 0.4)

static func _landed() -> void:
	b.lie(true)
	Hull.set_down()

## Home again after the end, to go on with the island.
static func home() -> void:
	var s := place()
	var h = Main.it.hero
	Play.S.aboard = 0
	Play.S.boat = null
	start_over()
	h.fixed = null
	h.p = Vector3(s.x, Land.height(s.x, s.z), s.z)
	h.drawn = h.p.y
	h.yaw = s.yaw + PI
	Main.it.view.yaw = h.yaw
	Play.S.away = false
	Play.wear()
	Play.save()

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	Hull.fresh()
	Hull.tick(dt)
	if broken: Sea.no_hull()
	elif it and b: it._tick(dt)

func _tick(dt: float) -> void:
	var h = Main.it.hero
	var mine: bool = Play.S.aboard == 1 or Play.S.aboard == 2
	var far := Vector2(h.p.x - b.x, h.p.z - b.z).length()
	if not mine and b.adrift(dt): Play.S.boat = {"x": b.x, "z": b.z, "yaw": b.yaw}
	body.visible = mine or far < 400.0
	if not mine and far > 120.0: return
	var rows: bool = mine and not Hull.leaping()
	if rows and dt > 0.0: _row(dt)
	b.float_(dt)
	body.transform = b.at()
	b.shown(0.0 if mine else far)
	if not rows: return
	Hull.grasp(not Hull.up)
	if Hull.up:
		b.stand_at(FEET)
		return
	_sit()
	# his hands are on the looms wherever they go
	for i in 2:
		var o := body.transform * oars[i].transform
		h.reach["R" if i == 0 else "L"] = {"w": true, "p": o * Vector3(0, 0, -0.50), "y": (o.basis * Vector3(0, 0, -1.0)).normalized(), "k": 60.0}

func _row(dt: float) -> void:
	var I: Hands = Main.it.hands
	var ahead := 1.0 if Play.S.aboard == 2 else (1.0 if I.k.w or I.auto else 0.0) - (1.0 if I.k.s else 0.0)
	var side := 0.0 if Play.S.aboard == 2 else (1.0 if I.k.a else 0.0) - (1.0 if I.k.d else 0.0)
	if b.iced():
		ahead = 0.0
		side = 0.0
		_push = 0.0
	var on := ahead != 0.0 or side != 0.0
	var was_up := Hull.up
	if b.standing(on):
		if not was_up: _shipped()
		on = false
		ahead = 0.0
		side = 0.0
	var pull := _stroke(dt, I) if on else 0.0
	_on = on
	var grip := b.on > 0.002
	var fore := b.beside(0.0, 1.75)
	var aft := b.beside(0.0, -1.75)
	var slope := (Land.height(fore.x, fore.y) - Land.height(aft.x, aft.y)) / 3.5

	# along her: the oars, the water's drag, the wave she lies on. Across her the keel holds
	var a := pull * ahead * (5.6 if not Feats.won("row") else ROWS) * (1.28 if I.k.shift else 1.0) * (1.0 + 1.5 * _swing)
	a -= b.v * (0.10 + 0.105 * absf(b.v))
	a -= 9.8 * (maxf(0.0, slope) * 0.5 if grip else b.p * 0.20)
	if ahead < 0.0 and b.v > 0.0: a -= 1.0
	if _push > 0.0:
		_push -= dt
		a += _seaward * 2.4
	b.v += a * dt
	if grip and _push <= 0.0:
		var f := minf(1.9, 1.1 + 26.0 * b.on) * dt
		b.v = 0.0 if absf(b.v) < f else b.v - signf(b.v) * f
		b.w *= exp(-3.0 * dt)
		if not b.ran and absf(b.v) > 0.5:
			b.ran = true
			Snd.say("land", minf(1.0, 0.4 + absf(b.v) * 0.25))
			Bits.splash(fore.x, fore.y, 0.6)
	elif b.ran and b.on == 0.0 and absf(b.v) > 0.6: b.ran = false
	_swing = clampf(_swing + dt * (0.13 if ahead > 0.0 and side == 0.0 and b.v > 1.5 else -0.8), 0.0, 1.0)
	b.vp += (pull * ahead - _last) * 0.32 * 0.35   # each pull lifts her bow a little
	_last = pull * ahead

	b.w += side * (0.40 + 1.45 * pull) * dt
	b.w *= exp(-(1.2 + 0.9 * absf(b.w)) * dt)
	b.vr += b.w * b.v * 0.48 * dt
	var turn := b.swing(b.w * dt)
	if not Hull.up: Main.it.view.yaw += turn * 0.85
	b.u += (-b.w * b.v * 0.55 - 9.8 * b.r * 0.10) * dt
	b.u *= exp(-1.7 * dt)
	if b.go(dt) > 0.7: Snd.say("land", 0.8)
	if Land.coast(b.x, b.z) > 1.2:
		var out := _uphill()
		b.x -= out.x * 0.05
		b.z -= out.y * 0.05
		b.v = 0.0
		b.u = 0.0
	_foam(dt)
	_oars(dt, on, pull > 0.0)
	_swell(dt)

## The way toward land.
func _uphill() -> Vector2:
	const E := 6.0
	return Vector2(Land.coast(b.x + E, b.z) - Land.coast(b.x - E, b.z), Land.coast(b.x, b.z + E) - Land.coast(b.x, b.z - E)).normalized()

## The stroke goes on; gives how hard the blades pull now, 0 to 1. The first one bites at once.
func _stroke(dt: float, I: Hands) -> float:
	if not _on: _ph = PULL[0] - 0.012
	var was := _ph
	_ph = fposmod(_ph + dt / (HASTE if I.k.shift else STROKE), 1.0)
	if was < PULL[0] and _ph >= PULL[0]:
		Snd.say("oar", 0.9)
		_drip(2.2, 0.0, 7, 1.0, 0.8, 0.9, 1.5)
	if was < PULL[1] and _ph >= PULL[1]: _drip(2.1, -0.9, 4, 0.7, 1.0, 0.7, 1.6)
	if _ph <= PULL[0] or _ph >= PULL[1]: return 0.0
	return sin(PI * pow((_ph - PULL[0]) / (PULL[1] - PULL[0]), 0.8))

## Drops and rings where the two blades go in, and where they come out.
func _drip(across: float, along: float, n: int, k: float, ring: float, rk: float, rd: float) -> void:
	for s in [1.0, -1.0]:
		var q := b.beside(across * s, along)
		Bits.burst("drop", Vector3(q.x, Waves.level(q.x, q.y) + 0.06, q.y), n, 0.0, k)
		Main.it.bits.ring(q.x, q.y, ring, rk, rd)

## Her bow throws water when she runs into the back of a wave.
func _foam(dt: float) -> void:
	_spray -= dt
	var f := b.beside(0.0, 2.0)
	if b.v < 2.4 or _spray > 0.0 or Waves.level(f.x, f.y) - (b.y + 1.75 * b.p) < 0.05: return
	_spray = 0.16
	for s in [1.0, -1.0]:
		var q := b.beside(0.3 * s, 1.9)
		Bits.burst("drop", Vector3(q.x, b.y + 0.12, q.y), 4, 0.0, 0.6, Vector3(cos(b.yaw), 0, -sin(b.yaw)) * s * 1.1 + b.bow() * b.v * 0.5)

## The oars go with his hands: out and back over the water, down and through it.
func _oars(dt: float, on: bool, _pulls: bool) -> void:
	if Hull.up: return
	var under: bool = _ph > PULL[0] and _ph < PULL[1]
	var q: float = (_ph - PULL[0]) / (PULL[1] - PULL[0]) if under else fposmod(_ph - PULL[1], 1.0) / (1.0 - PULL[1] + PULL[0])
	var sweep := lerpf(-0.60, 0.72, smoothstep(0.0, 1.0, q if under else 1.0 - q))
	_sw = lerpf(sweep, _sw, exp(-18.0 * dt))
	_lift = lerpf(0.21 if under and on else -0.02, _lift, exp(-14.0 * dt))
	for i in 2:
		var s := -1.0 if i else 1.0
		oars[i].position = Vector3(s * 0.63, 0.47, -0.47)
		oars[i].rotation = Vector3(_lift - (s * b.r * 0.6 if under and on else 0.0), s * (PI / 2.0 + _sw), 0)

## Out past the last skerries the swell stands against so small a boat: it turns her bow and carries her back toward land.
func _swell(dt: float) -> void:
	_told -= dt
	var c := Land.coast(b.x, b.z)
	if c > -EDGE: return
	var to := _uphill()
	var k := minf(1.0, (-c - EDGE) / 14.0)
	b.x += to.x * k * 3.4 * dt
	b.z += to.y * k * 3.4 * dt
	b.w += clampf(angle_difference(b.yaw, atan2(to.x, to.y)), -1.0, 1.0) * dt * 0.8 * k
	if k > 0.3 and _told < 0.0:
		_told = 40.0
		UI.note("The swell is too high for her out here")
