class_name Crew
extends RefCounted
## Who is in a ship besides him: they come over her side and find their places, the oars first, from midships out; they row in time, draw the oars in when the sail is set, sit and look about,
## and go ashore again when they are told. A figure is anybody's (Fig); he is driven here from the moment he is given (Ship.crew) till he stands on land (`ashore`), and then handed back.

const PACE := 3.6                ## metres a second on land and along her boards
const ROW := Vector3(0, -0.10, 0.10)        ## where a figure stands for its movements, over the top of what it sits on: at the oar,
const SIT := Vector3(0, -0.515, 0.03)       ## and only sitting
const HEELS := Vector3(0, 0.02, 0.10)

class Man_:
	var f: Fig
	var place := {}
	var way: Ship.Way
	var from := Vector3.ZERO     ## in the world: where he came from, or goes to
	var to := Vector3.ZERO
	var side := Vector3.ZERO     ## where he goes over her side, in her own measure
	var part := 0                ## 0 waits, 1 on land, 2 over her side, 3 along her boards, 4 in his place, 5 along her boards again, 6 over her side, 7 on land again
	var t := 0.0
	var turn := 0.0
	var eye := 0.0
	var look := Vector3.ZERO
	var done := Callable()

var c: Ship.Craft
var men: Array[Man_] = []

func _init(c_: Ship.Craft) -> void: c = c_

## Those who are in their places.
func count() -> int:
	var n := 0
	for q in men: if q.part == 4 and q.place.at == "oar": n += 1
	return n

## The oars that are pulled, by their numbers.
func pulled() -> PackedInt32Array:
	var o := PackedInt32Array()
	for q in men: if q.part == 4 and q.place.at == "oar": for i: int in q.place.i: o.append(i)
	return o

## Every place in her: the oars from midships out (in the faering one man has both of a pair), then the bow, then on her decks fore and aft.
static func places(c: Ship.Craft) -> Array:
	var M := c.M
	var o := []
	if c.rec.kind == "faering":
		for j in 2: o.append({"at": "oar", "i": [j * 2, j * 2 + 1], "p": Keels.v(M.oars[j * 2].seat) + Vector3(0, 0.11, 0), "yaw": PI})
	else:
		for i in M.oars.size(): o.append({"at": "oar", "i": [i], "p": Keels.v(M.oars[i].seat), "yaw": PI})
		o.sort_custom(func(a, b): return absf(a.p.z - M.mast[1]) + a.i[0] * 0.001 < absf(b.p.z - M.mast[1]) + b.i[0] * 0.001)
	var B := Keels.v(M.bow)
	o.append({"at": "bow", "i": [], "p": Vector3(0.1, B.y, B.z), "yaw": 0.2})
	if c.rec.kind == "faering": return o
	var H := Keels.v(M.helm)
	for q: Array in [[-0.45, B.z - 1.0, -0.5], [0.45, B.z - 1.4, 0.6], [0.62, H.z + 1.1, 0.4], [-0.5, H.z + 1.5, -0.5]]:
		var half: float = Keels.side(M, q[1])[0]
		var x := clampf(q[0], -half + 0.3, half - 0.3)
		o.append({"at": "deck", "i": [], "p": Vector3(x, Ship.boards(c, x, q[1]), q[1]), "yaw": q[2]})
	return o

## These are her people from now on. Whoever is near comes by himself, the rest are simply there; who was in her and is not on the list steps ashore where he can, or is let go.
func man(list: Array) -> void:
	for q in men.duplicate(): if not q.f in list: _off(q)
	var P := places(c)
	for q in men: P = P.filter(func(p): return p.at != q.place.at or p.p != q.place.p)
	var late := 0.0
	for f: Fig in list:
		if men.any(func(q): return q.f == f) or P.is_empty(): continue
		var q := Man_.new()
		q.f = f
		q.place = P.pop_front()
		q.turn = randf_range(-0.35, 0.35)
		men.append(q)
		var at := f.global_position
		var l := c.inv() * at
		if f.visible and Vector2(l.x, l.z).length() < c.M.L * 0.5 + 16.0 and absf(l.y) < 4.0:
			q.from = at
			q.side = Ship._side(c, l)
			q.way = Ship.Way.new(c, q.side, q.place.p)
			q.t = -late
			q.part = 1
			late += randf_range(0.25, 0.6)
		else: q.part = 4
		f.visible = true

## All of them step ashore at a place, one after another; then(list of figures) when the last one stands there.
func ashore(to: Vector2, then := Callable()) -> void:
	var late := 0.0
	var all := men.map(func(q): return q.f)
	var left := [men.size()]
	for q in men.duplicate():
		q.done = func() -> void:
			left[0] -= 1
			if left[0] == 0 and then.is_valid(): then.call(all)
		var a := randf() * TAU
		_off(q, to + Vector2(sin(a), cos(a)) * sqrt(randf()) * 2.2, late)
		late += randf_range(0.2, 0.5)

## She is no more: nobody is left sitting where she lay. Whoever owns them sets them somewhere else.
func gone() -> void:
	for q in men: if is_instance_valid(q.f): q.f.visible = false
	men.clear()

func _off(q: Man_, to := Vector2(INF, 0), late := 0.0) -> void:
	if is_inf(to.x):
		var s = c.shore(c.K.half.x + 4.0, -1.0, 7.0)
		if s == null:
			men.erase(q)
			q.f.visible = false
			return
		to = Vector2(s[0], s[1]) + Vector2(randf_range(-1, 1), randf_range(-1, 1))
	q.to = Vector3(to.x, _floor(to.x, to.y), to.y)
	q.side = Ship._side(c, c.inv() * q.to)
	q.way = Ship.Way.new(c, q.side, q.place.p).back()
	q.t = -late
	q.part = 5

static func _floor(x: float, z: float) -> float: return maxf(Frost.bed(x, z), Build.deck(x, z, 3.0))

func tick(dt: float, eye: float) -> void:
	if men.is_empty(): return
	var T := c.at()
	for q in men.duplicate():
		if not is_instance_valid(q.f):
			men.erase(q)
			continue
		_one(q, dt, T, eye)

func _one(q: Man_, dt: float, T: Transform3D, eye: float) -> void:
	var m := Man.of(q.f)
	m.ask()
	m.far = eye > 45.0 or men.size() > 12 and eye > 22.0
	q.t += dt
	match q.part:
		1:      # on land, to where he goes over her side
			if q.t < 0.0: return _stands(m, q.from, q.turn, dt)
			var over := T * q.side
			var a := Vector2(q.from.x, q.from.z)
			var b := Vector2(over.x, over.z)
			var far := maxf(0.01, a.distance_to(b) - c.K.half.y * 0.6 - 0.7)
			var k := minf(1.0, q.t * PACE / far)
			var p := a.move_toward(b, far * k)
			_goes(m, Vector3(p.x, _floor(p.x, p.y), p.y), atan2(b.x - a.x, b.y - a.y), dt)
			if k >= 1.0:
				q.from = m.p
				q.t = 0.0
				q.part = 2
		2: if _leaps(q, m, q.from, T * q.side, dt): q.part = 3
		3:
			var k := minf(1.0, q.t * PACE * 0.8 / maxf(0.2, q.way.far))
			_along(q, m, T, k, dt)
			if k >= 1.0:
				q.part = 4
				q.t = 0.0
		4: _seated(q, m, T, dt, eye)
		5:
			if q.t < 0.0: return _seated(q, m, T, dt, eye)
			var k := minf(1.0, q.t * PACE * 0.8 / maxf(0.2, q.way.far))
			_along(q, m, T, k, dt)
			if k >= 1.0:
				q.t = 0.0
				q.part = 6
		6:
			var out := T * q.side
			var d := Vector2(q.to.x - out.x, q.to.z - out.z)
			var near := Vector2(out.x, out.z) + d.limit_length(c.K.half.y + 0.7)
			if _leaps(q, m, out, Vector3(near.x, _floor(near.x, near.y), near.y), dt):
				q.from = Vector3(near.x, 0, near.y)
				q.part = 7
		7:
			var far := maxf(0.01, Vector2(q.to.x - q.from.x, q.to.z - q.from.z).length())
			var k := minf(1.0, q.t * PACE / far)
			var p := q.from.lerp(q.to, k)
			_goes(m, Vector3(p.x, _floor(p.x, p.z), p.z), atan2(q.to.x - q.from.x, q.to.z - q.from.z), dt)
			if k >= 1.0:
				men.erase(q)
				if q.done.is_valid(): q.done.call()

func _stands(m: Man, p: Vector3, yaw: float, dt: float) -> void:
	m.p = p
	m.yaw = yaw
	m.tick(dt)

func _goes(m: Man, p: Vector3, yaw: float, dt: float) -> void:
	m.p = p
	m.yaw = lerp_angle(m.yaw, yaw, 1.0 - exp(-10.0 * dt))
	m.go = PACE
	m.tick(dt)

func _leaps(q: Man_, m: Man, a: Vector3, b: Vector3, dt: float) -> bool:
	var u := minf(1.0, q.t / clampf(0.26 + a.distance_to(b) * 0.05, 0.32, 0.6))
	m.p = a.lerp(b, u) + Vector3(0, sin(u * PI) * 0.5, 0)
	m.yaw = lerp_angle(m.yaw, atan2(b.x - a.x, b.z - a.z), 1.0 - exp(-14.0 * dt))
	m.rigid = true
	m.clip = "leap" if m.f.S.clips.has("leap") else "jog"
	m.rate = 0.0001
	m.at = 0.2 + 0.5 * u
	m.k = 30.0
	m.tick(dt)
	if u < 1.0: return false
	q.t = 0.0
	Snd.at("land", b, 0.4, randf_range(0.8, 1.0))
	c.vr += 0.03 * signf(q.side.x)
	return true

func _along(q: Man_, m: Man, T: Transform3D, k: float, dt: float) -> void:
	var p := q.way.at(k)
	var on := q.way.at(minf(1.0, k + 0.05)) - q.way.at(maxf(0.0, k - 0.05))
	m.p = T * p
	m.yaw = lerp_angle(m.yaw, c.yaw + atan2(on.x, on.z), 1.0 - exp(-10.0 * dt))
	m.rigid = true
	m.clip = "jog"
	m.rate = 0.9
	m.k = 12.0
	m.tick(dt)

## In his place: at the oar while she is rowed, else at his ease, looking at the sea, at the others, at him who steers.
func _seated(q: Man_, m: Man, T: Transform3D, dt: float, eye: float) -> void:
	var oar: bool = q.place.at == "oar"
	var rows: bool = oar and c.rows and c.body._pulled[q.place.i[0]] > 0.35
	m.rigid = oar
	m.tilt = c.p
	m.roll = -c.r
	if rows:
		m.yaw = lerp_angle(m.yaw, c.yaw + PI, 1.0 - exp(-8.0 * dt))
		m.p = T * (q.place.p + Vector3(0, ROW.y, ROW.z * -1.0))
		m.feet = HEELS
		m.clip = "row"
		m.rate = 0.0001
		m.at = c.ph
		m.k = 14.0
		if eye < 45.0:
			for k in 2:
				var one: bool = q.place.i.size() == 2
				# the hand nearer her side is further out along the loom
				var o: Array = c.body.grip(q.place.i[k] if one else q.place.i[0], (0.10 if one else 0.06 + 0.24 * (k if q.place.p.x > 0.0 else 1 - k)))
				var r := {"w": true, "p": T * (o[0] as Vector3), "y": (T.basis * (o[1] as Vector3)).normalized(), "k": 40.0}
				if one: r.y = (T.basis * Vector3(1.0 if k else -1.0, 0, 0)).normalized()
				if k == 0: m.reach_r = r
				else: m.reach_l = r
		m.tick(dt)
		return
	q.eye -= dt
	if q.eye < 0.0:
		q.eye = randf_range(2.5, 8.0)
		var a := c.yaw + randf_range(-1.6, 1.6)
		match randi() % 4:
			0: q.look = Vector3(INF, 0, 0)      # at whoever has the helm
			1: q.look = T * (men.pick_random().place.p + Vector3(0, 1.0, 0)) - T.origin
			_: q.look = Vector3(sin(a) * 40.0, randf_range(-1.0, 6.0), cos(a) * 40.0)
	m.look = T * (Keels.v(c.M.helm) + Vector3(0, 1.5, 0)) if is_inf(q.look.x) else T.origin + q.look
	if oar:
		var in_ := -0.55 * signf(q.place.p.x) if c.rec.kind != "faering" else 0.0
		m.yaw = lerp_angle(m.yaw, c.yaw + in_ + q.turn, 1.0 - exp(-5.0 * dt))
		m.p = T * (q.place.p + Vector3(0, SIT.y, 0)) + Vector3(sin(m.yaw), 0, cos(m.yaw)) * SIT.z
		m.clip = "sit"
		m.rate = 0.5
		m.k = 6.0
	else:
		m.yaw = lerp_angle(m.yaw, c.yaw + q.place.yaw + q.turn, 1.0 - exp(-5.0 * dt))
		m.p = T * q.place.p
		m.floor_at = func(_x, _z) -> float: return m.p.y
		m.tilt = -0.5 * c.p
	m.tick(dt)

# ---------------------------------------------------------------- somebody to try it with

## So many of the village's folk, dressed anyhow: for the tests and the building ground.
static func folk(n: int, on: Node3D) -> Array:
	var o := []
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	for i in n:
		var q := Folk.Soul.new()
		q.role = "fisher"
		q.woman = i % 5 == 3
		var f := Fig.person(Folk._looks(q, rnd))
		on.add_child(f)
		o.append(f)
	return o
