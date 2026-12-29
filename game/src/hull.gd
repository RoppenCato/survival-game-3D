class_name Hull
extends RefCounted
## A hull in the water, the small boat's and the ship's alike. She floats on points under her, each pushed up by the water it lies in or by the ground it stands on;
## heave, pitch and roll are weights on springs that follow, so she rides the very waves that are drawn (Waves.level). Along +z is her bow.
## Below: what is solid in her way, how he gets over her side, and his standing up in her with the bow.

const STEP := 1.0 / 120.0

## What she is like, in numbers: points [across, along, how much higher her bottom is there], how deep she goes, and her springs.
class Kind:
	var points: Array = []
	var keel := 0.3
	var lift := 24.0                        ## how hard the water pushes, a metre under
	var deep := 0.55                        ## how far under a point can be pushed, and how far over the water it still pulls down
	var high := 0.40
	var hard := 260.0                       ## how hard the ground pushes, and how it dulls the blow
	var dull := 9.0
	var pitch := 0.30                       ## how readily she pitches and rolls
	var roll := 0.85
	var calm := Vector3(2.6, 3.0, 1.9)      ## how soon heave, pitch and roll come to rest
	var upright := 3.0
	var most := Vector2(0.35, 0.35)         ## never further over than this: pitch, roll
	var solid: Array = []                   ## round things along her when she lies still: [along, radius]
	var tall := 1.0                         ## how high they stand over her waterline
	var ends: Array = []                    ## where along her something in the way is felt, and how broad she is there
	var broad := 0.62
	var wide: Array = []                    ## the same for each of the ends by itself, where her stems are fine
	var half := Vector2(2.25, 0.585)        ## half her length and breadth at the waterline, for the sea's shader
	var fine := 2.5                         ## how full her ends are there: her breadth falls off by this power
	var out := 8.5                          ## so far off a shore she can lie and still be come to, wading or swimming

var K: Kind
var x := 0.0
var z := 0.0
var yaw := 0.0
var y := NAN
var p := 0.0            ## her bow up, and her one side up
var r := 0.0
var v := 0.0            ## how fast she goes along, across, and turns
var u := 0.0
var w := 0.0
var vy := 0.0
var vp := 0.0
var vr := 0.0
var on := 0.0           ## how hard she sits on the ground
var load := 0.0         ## how much deeper she lies with him in her
var heel := 0.0         ## the way the wind lays her over
var ran := false        ## she has run up on the sand
var _left := 0.0
var _blocks: Array = []

func _init(k: Kind, x_: float, z_: float, yaw_: float) -> void:
	K = k
	x = x_
	z = z_
	yaw = yaw_
	float_(1.0)

func at() -> Transform3D: return Transform3D(Basis.from_euler(Vector3(-p, yaw, r)), Vector3(x, y, z))
func bow() -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))
## A place on the sea beside her: so far across and along.
func beside(across: float, along: float) -> Vector2: return Vector2(x + cos(yaw) * across + sin(yaw) * along, z - sin(yaw) * across + cos(yaw) * along)

func float_(dt: float) -> void:
	if is_nan(y) or dt > 0.3:
		y = maxf(Waves.level(x, z), Land.height(x, z) + K.keel)
		vy = 0.0
		p = 0.0
		r = heel
		vp = 0.0
		vr = 0.0
	_left = minf(0.1, _left + dt)
	if _left < STEP: return
	var n := K.points.size()
	var water := PackedFloat32Array()
	var ground := PackedFloat32Array()
	for q: Array in K.points:
		var a := beside(q[0], q[1])
		water.append(Waves.level(a.x, a.y) - load)
		ground.append(Land.height(a.x, a.y) + K.keel - q[2])
	while _left >= STEP:
		_left -= STEP
		var up := 0.0
		var tp := 0.0
		var tr := 0.0
		on = 0.0
		for i in n:
			var across: float = K.points[i][0]
			var along: float = K.points[i][1]
			var h := y + along * p + across * r
			var f := K.lift * clampf(water[i] - h, -K.high, K.deep)
			var pen := ground[i] - h
			if pen > 0.0:
				f = maxf(f, 0.0) + pen * K.hard - (vy + along * vp + across * vr) * K.dull
				on += pen
			up += f / n
			tp += f * along * K.pitch
			tr += f * across * K.roll
		vy += (up - vy * K.calm.x) * STEP
		vp += (tp - vp * K.calm.y) * STEP
		vr += (tr - vr * K.calm.z - (r - heel) * K.upright) * STEP
		y += vy * STEP
		p += vp * STEP
		r += vr * STEP
	p = clampf(p, -K.most.x, K.most.x)
	r = clampf(r, -K.most.y, K.most.y)

## Where she would go in dt, turned aside by rocks, posts, other boats and jetties in her way. Gives how hard she struck: 0, or metres a second.
func go(dt: float) -> float:
	var way := Vector2(sin(yaw) * v + cos(yaw) * u, cos(yaw) * v - sin(yaw) * u)
	var to := Vector2(x, z) + way * dt
	var struck := 0.0
	var b := Vector2(sin(yaw), cos(yaw))
	for i in K.ends.size():
		var along: float = K.ends[i]
		var broad: float = K.wide[i] if K.wide.size() else K.broad
		var e := to + b * along
		for q: Array in Things.near(e.x, e.y):
			if q[3] < 0.2: continue
			var d := e - Vector2(q[0], q[1])
			var far := d.length()
			var least: float = q[2] + broad
			if far >= least: continue
			var o := d / far if far > 0.01 else -b
			to += o * (least - far)
			e = to + b * along
			var into := way.dot(o)
			if into >= 0.0: continue
			struck = maxf(struck, -into)
			v -= o.dot(b) * into * 1.25
			u -= (o.x * b.y - o.y * b.x) * into * 1.25
			w += (o.x * b.y - o.y * b.x) * along * -into * 0.35 / maxf(1.0, K.half.x / 2.25)
			vr += into * 0.25 * (1.0 if o.x * b.y - o.y * b.x > 0.0 else -1.0)
	# a jetty over the water stops her as a shore does; with an end under it already she goes no further in, only out again
	for along: float in [K.ends[0], K.ends[-1]]:
		var e := to + b * along
		if Build.deck(e.x, e.y, 1.6) > 0.1 and (Build.deck(x + b.x * along, z + b.y * along, 1.6) < 0.1 or v * along > 0.0 and Build.deck(x, z, 1.6) < 0.1):
			struck = maxf(struck, absf(v))
			v *= -0.15
			u = 0.0
			return struck
	x = to.x
	z = to.y
	return struck

## She turns by so much. An end that would swing in over a jetty or a quay pushes her off it instead, so that she comes round beside it, or in a corner of two. Gives how far she turned.
func swing(a: float) -> float:
	var was := Vector2(sin(yaw), cos(yaw))
	var will := Vector2(sin(yaw + a), cos(yaw + a))
	var here := Vector2(x, z)
	var ends := [K.ends[0], K.ends[-1]]
	var over := func(q: Vector2) -> bool: return Build.deck(q.x, q.y, 1.6) > 0.1
	var in_ := ends.map(func(e: float) -> bool: return over.call(here + was * e))
	var free := func(q: Vector2) -> bool: return range(2).all(func(i: int) -> bool: return in_[i] or not over.call(q + will * ends[i]))
	if not free.call(here):
		var off := absf(a) * K.half.x * 1.2
		var to: Variant = null
		for i in 10:      # round the end that touches, or else to whichever side is free
			var q: Vector2 = here + ((was - will) * ends[i] if i < 2 else Vector2.from_angle(i * TAU / 8.0) * off)
			if free.call(q):
				to = q
				break
		if to == null:
			w = 0.0
			return 0.0
		x = to.x
		z = to.y
	yaw += a
	return a

## Winter's ice is about her: she lies still in it till spring, and does not run into it from open water.
func iced() -> bool:
	if Ice.grown < 0.5: return false
	if Frost.holds(x, z):
		v = 0.0
		u = 0.0
		w = 0.0
		return true
	var e := beside(0.0, (K.half.x + 0.4) * signf(v))
	if Ice.at(e.x, e.y) > 0.0: v = 0.0
	return false

## Left where nobody can come to her (she froze in far out, and now it is spring): the water brings her in. True while it does.
func adrift(dt: float) -> bool:
	if dt <= 0.0 or Ice.grown > 0.0 or Land.coast(x, z) > -K.out: return false
	var to := Frost.landward(x, z)
	x += to.x * 1.5 * dt
	z += to.y * 1.5 * dt
	lie(true)
	return true

# ---------------------------------------------------------------- lying still she is in a man's way

func lie(there: bool) -> void:
	for q in _blocks:
		for i in range(Things.movers.size() - 1, -1, -1):
			if is_same(Things.movers[i], q): Things.movers.remove_at(i)
	_blocks = []
	if not there: return
	for q: Array in K.solid:
		var a := beside(0.0, q[0])
		var s := [a.x, a.y, q[1], y + K.tall, y - 1.0, "boat", -1]
		_blocks.append(s)
		Things.movers.append(s)

# ---------------------------------------------------------------- the sea makes room for one hull at a time: the one he is in, or the nearest

static var _nearest := 1e9
static func fresh() -> void: _nearest = 1e9

func shown(far: float) -> void:
	if far > _nearest: return
	_nearest = far
	Sea.hull(at(), v, K.half, K.fine)

# ---------------------------------------------------------------- over her side

## Land close by where he can step out, the nearest and driest, or the ice where it is thickest: [x, z, whether it is ice], or null.
## far: how far from her side; least: how deep he may land; off: how far off the shore.
## Looked for only now and then.
var _out: Variant = null
var _out_t := 0
var _out_at := Vector2(INF, 0)
func shore(far: float, least: float, off := 1.8) -> Variant:
	var now := Time.get_ticks_msec()
	var here := Vector2(x, z)
	if _out_at.distance_to(here) < 0.25 and now - _out_t < 1000: return _out
	_out_t = now
	_out_at = here
	_out = null
	if Land.coast(x, z) < -far - off - 1.2 and Ice.grown < 0.5 and not _by_boards(): return null
	var ring := K.half.y + 0.9
	while ring < far and _out == null:
		var best := -1e9
		for i in 20:
			var a := i * TAU / 20.0
			var to := here + Vector2(sin(a), cos(a)) * ring
			var mine := at().affine_inverse() * Vector3(to.x, y, to.y)
			if absf(mine.x) < K.half.y + 0.5 and absf(mine.z) < K.half.x + 0.5: continue
			var g := Land.height(to.x, to.y)
			var c := Land.coast(to.x, to.y)
			var jetty := Build.deck(to.x, to.y, 1.6)
			var ice := Ice.at(to.x, to.y) if g < 0.0 else 0.0
			if jetty > 0.1 and jetty < 1.6: g = jetty
			elif ice > 0.0: g = ice - 1.0
			elif g < least or c < -off or c > 6.0: continue
			if g <= best or Things.near(to.x, to.y).any(func(q): return Vector2(q[0], q[1]).distance_to(to) < q[2] + 0.35 and not _blocks.has(q)): continue
			best = g
			if jetty > 0.1 and jetty < 1.6: to = _in_on(to, (to - here) / ring, jetty)
			_out = [to.x, to.y, ice > 0.0 and g < 0.0]
		ring += 0.5
	return _out

## Onto a jetty he steps well in on the boards, not on their very edge, where the first post beside him sends him into the water (Wayne, QA).
static func _in_on(to: Vector2, way: Vector2, high: float) -> Vector2:
	for more: float in [1.0, 0.7, 0.4]:
		var q := to + way * more
		if absf(Build.deck(q.x, q.y, high + 0.2) - high) < 0.15 and not Things.near(q.x, q.y).any(func(s): return Vector2(s[0], s[1]).distance_to(q) < s[2] + 0.35): return q
	return to

## A long jetty beside her, further out than the land would let him step ashore (the great town's reach thirty metres).
func _by_boards() -> bool:
	for u: float in [-0.7, 0.0, 0.7]:
		for s: float in [-1.0, 1.0]:
			var q := at() * Vector3(s * (K.half.y + 1.6), 0.0, u * K.half.x)
			var d := Build.deck(q.x, q.z, 1.6)
			if d > 0.1 and d < 1.6: return true
	return false

static var _way: Variant = null        ## he is on his way over her side ({from, to ...}) or along her boards ({along ...})
static var last := Vector3.ZERO        ## where he came down

static func leaping() -> bool: return _way != null

## He swings himself over: from where he is to a place, in a third of a second, then `then` is called.
static func over(to: Callable, yaw_: float, then: Callable, high := 0.55) -> void:
	var h = Main.it.hero
	_way = {"from": h.p, "to": to, "yaw": yaw_, "was": h.yaw, "t": 0.0, "high": high, "then": then}
	Snd.say("jump", 0.7)

## He goes along her boards; along: where he is at each part of the way, 0 to 1.
static func walk(along: Callable, far: float, then: Callable, pace := 3.4) -> void:
	if far < 0.3:
		then.call()
		return
	_way = {"along": along, "far": far, "t": 0.0, "then": then, "pace": pace}

static func tick(dt: float) -> void:
	if _way == null or dt <= 0.0: return
	var L: Dictionary = _way
	var h = Main.it.hero
	if L.has("along"):
		L.t = minf(1.0, L.t + dt * L.pace / L.far)
		var q: Vector3 = L.along.call(L.t)
		var on_: Vector3 = L.along.call(minf(1.0, L.t + 0.06)) - L.along.call(maxf(0.0, L.t - 0.04))
		h.fixed = {"x": q.x, "y": q.y, "z": q.z, "yaw": lerp_angle(h.yaw, atan2(on_.x, on_.z), 1.0 - exp(-14.0 * dt)), "clip": "jog", "rate": 0.8 * minf(L.pace, 4.6) / 2.55, "k": 14.0}
	else:
		var b: Vector3 = L.to.call()
		L.t = minf(1.0, L.t + dt / clampf(0.24 + L.from.distance_to(b) * 0.05, 0.3, 0.6))
		var a: Vector3 = L.from.lerp(b, L.t)
		h.fixed = {"x": a.x, "y": lerpf(L.from.y, b.y, L.t) + sin(L.t * PI) * L.high, "z": a.z, "yaw": lerp_angle(L.was, L.yaw, smoothstep(0.0, 0.7, L.t)), "clip": "leap", "rate": 0.0001, "at": 0.2 + 0.5 * L.t, "k": 30.0}
		last = b
	if L.t >= 1.0:
		_way = null
		L.then.call()

## How high the place is where he steps out.
static func ground(q: Array) -> float: return maxf(Frost.bed(q[0], q[1]), Build.deck(q[0], q[1], 1.6))

## Ashore where he came down, on his own feet.
static func set_down() -> void:
	var h = Main.it.hero
	Play.S.aboard = 0
	Play.S.away = false
	h.fixed = null
	h.p = last
	h.drawn = last.y
	h.v = Vector3.ZERO
	h.ground = true
	Play.wear()
	Snd.say("land", 0.9)
	if Land.height(last.x, last.z) < 0.0 and last.y < 0.1 and Ice.at(last.x, last.z) <= 0.0: Bits.splash(last.x, last.z, 0.5)
	Play.save()

## He fell aboard, or on his way over her side: she lies where she was, and he is no longer in her.
static func bereft() -> void:
	_way = null
	up = false
	if not Play.S.aboard: return
	var b: Hull = Ship.at() if Play.S.aboard == 3 else Boat.at()
	b.v = 0.0
	b.lie(true)
	if Play.S.aboard == 1: Play.S.boat = {"x": b.x, "z": b.z, "yaw": b.yaw}
	Play.S.aboard = 0
	grasp(false)

# ---------------------------------------------------------------- the bow, only while she lies still (Robin, 2026-11-13)

static var up := false                  ## he stands in her with the bow in his hands

## Whether he is on his feet with the bow: he rises when he draws it and she lies still, and sits down again when he rows on or puts it away.
func standing(moves: bool) -> bool:
	var ready: bool = Play.hand_kind() == "bow" and not moves and absf(v) < 0.8
	var is_up: bool = ready and (up or Main.it.hands.rmb)
	if is_up != up:
		up = is_up
		Play.wear()
		vr += 0.25
		Snd.say("creak", 0.5, 1.2)
	return up

## His hands closed about an oar or a tiller, or his own again.
static func grasp(on_: bool) -> void:
	var h = Main.it.hero
	if h.fist == on_: return
	h.fist = on_
	h.fists()

## He stands on her boards at this place of hers, turned as he looks, and his arms are his own.
func stand_at(q: Vector3) -> void:
	var a := at() * q
	var eye: float = Main.it.view.yaw
	var h = Main.it.hero
	var over_ := eye - yaw
	h.fixed = {"x": a.x, "y": a.y, "z": a.z, "yaw": lerp_angle(h.yaw, eye, 0.25), "tilt": -0.5 * (p * cos(over_) + r * sin(over_)), "roll": 0.0, "clip": "idle", "k": 12.0, "arms": true}
