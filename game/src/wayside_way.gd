class_name WaysideWay
extends RefCounted
## Those who are met on the way itself (src/wayside.gd; `walks` in src/wayside_of.gd): a pedlar with all he owns on his back, pilgrims, a carter. They go from the one end of their way to the other by the clock, rest where the
## land's rule has found a place (`rests` in wayside.json), and turn about; every other day they begin at the other end. Far from him they are only reckoned: where they would be at this hour. Near him they walk, with
## Folk's own step, and stand still for whoever calls to them or speaks with them. What is their own in it is where to next.

const HOUR := 95.0                ## seconds
const ASIDE := 0.62               ## metres between two who walk abreast
const CLEAR := 2.6                ## what he has built so near the way, and they do not come by it

class Leg:
	var from := 0.0               ## hours
	var to := 0.0
	var a := 0.0                  ## metres along the way
	var b := 0.0
	var rest := -1                ## which of the places; -1: they walk

var m: Wayside.Meet
var W: Dictionary                 ## `walks`
var L := PackedVector2Array()     ## the way
var far := PackedFloat32Array()   ## metres to each of its points
var rests: Array = []             ## [x, z, yaw, metres]
var legs: Array[Leg] = []
var late := 0.0                   ## hours they are behind, for having stood and talked
var s := 0.0                      ## where they are along it, as last reckoned
var on: Leg                       ## what they are at, once they are out
var _up := 0.0                    ## seconds until what they carry is on their backs again: the hands let go of the one thing first
var mode := ""                    ## "goes", "halts" (somebody calls or talks), "rests", "there"
var t := 0.0
var k := 0                        ## which of the things they do at a rest
var stones: Array = []
var laid: Array[Node3D] = []      ## what they have set down where they rest
var cart: WaysideCart             ## what is drawn along with them (`draws`)

func _init(meet: Wayside.Meet) -> void:
	m = meet
	W = m.K.walks
	if W.has("draws"): cart = WaysideCart.new(self)

## The day's plan, from this end or from the other.
func day(at: Dictionary) -> void:
	L.clear()
	far.clear()
	legs.clear()
	late = 0.0
	if not at.has("way"):      # he sits where he sits, all day (a man on the ice)
		var p := Vector2(at.x, at.z)
		L = PackedVector2Array([p, p + Vector2(sin(at.yaw), cos(at.yaw))])
		far = PackedFloat32Array([0.0, 1.0])
		rests = [[at.x, at.z, at.yaw, 0.0]]
		_leg(m.K.hours[0], 0.0, 0.0, 0)
		legs[0].to = m.K.hours[1]
		return
	for p: Array in at.way: L.append(Vector2(p[0], p[1]))
	L = _open(L)
	if L.size() < 2: return
	far.append(0.0)
	for i in range(1, L.size()): far.append(far[-1] + L[i].distance_to(L[i - 1]))
	rests = at.get("rests", []).filter(func(r: Array) -> bool: return Wayside._free({"x": r[0], "z": r[1]}))
	for r: Array in rests: r[3] = _nearest(Vector2(r[0], r[1]))
	var back: bool = int(Play.S.day.n) % 2 == 1
	var h: float = m.K.hours[0]
	while h < m.K.hours[1] - 0.6:
		var a := far[-1] if back else 0.0
		var b := 0.0 if back else far[-1]
		var stops := rests.duplicate()
		stops.sort_custom(func(p: Array, q: Array) -> bool: return (p[3] > q[3]) if back else (p[3] < q[3]))
		for r: Array in stops:
			h = _leg(h, a, r[3], -1)
			a = r[3]
			h = _leg(h, a, a, rests.find(r))
		h = _leg(h, a, b, -1)
		h += 0.5      # in the village at that end, among its people
		back = not back

func _leg(h: float, a: float, b: float, rest: int) -> float:
	var g := Leg.new()
	g.from = h
	g.to = h + (W.rest if rest >= 0 else absf(b - a) / float(W.pace) / HOUR)
	g.a = a
	g.b = b
	g.rest = rest
	legs.append(g)
	return g.to

## What he has built stands on it: the longest piece that is left, or none.
static func _open(P: PackedVector2Array) -> PackedVector2Array:
	var best := PackedVector2Array()
	var now := PackedVector2Array()
	for i in P.size():
		var p := P[i]
		if Build.pieces.any(func(o: Dictionary) -> bool: return absf(o.x - p.x) < 9.0 and absf(o.z - p.y) < 9.0 and Vector2(o.x, o.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(o.x, o.z), P[maxi(0, i - 1)], p)) < CLEAR): now = PackedVector2Array()
		else: now.append(p)
		if now.size() > best.size(): best = now.duplicate()
	return best if best.size() > 20 else PackedVector2Array()

func _nearest(p: Vector2) -> float:
	var best := 0.0
	var d := INF
	for i in range(1, L.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, L[i - 1], L[i])
		if q.distance_to(p) < d:
			d = q.distance_to(p)
			best = far[i - 1] + q.distance_to(L[i - 1])
	return best

func place(along: float) -> Vector2:
	var i := clampi(far.bsearch(along), 1, L.size() - 1)
	return L[i - 1].lerp(L[i], clampf((along - far[i - 1]) / maxf(0.01, far[i] - far[i - 1]), 0.0, 1.0))

## What the clock says they are at; null: in a village, or at home.
func _now() -> Leg:
	var h: float = Play.S.day.t - late
	for g in legs: if h >= g.from and h < g.to: return g
	return null

## Where they are, or would be.
func at() -> Vector2:
	if m.out and m.v.who: return Vector2(m.v.who[0].x, m.v.who[0].z)
	var g := _now()
	if g == null: return Vector2(1e6, 1e6)
	s = lerpf(g.a, g.b, clampf((Play.S.day.t - late - g.from) / maxf(1e-3, g.to - g.from), 0.0, 1.0))
	return place(s) if g.rest < 0 else Vector2(rests[g.rest][0], rests[g.rest][1])

# ---------------------------------------------------------------- they are near him

func comes() -> void:
	on = _now()
	if on == null: return
	if not m.at.has("way"):
		m.site = WaysideSets.lay(m.id, m.at, Wayside.mem(m.id))
		m.site.show(true)
	m.v.net = null
	m.v.ground = null
	for q in m.v.who:
		q.e.act = ""
		q.talk = 0
		q.path = PackedVector2Array()
		q.spot = null
		q.y = 0.0
		q.due = 0.0
	if on.rest >= 0: _rests(true)
	else:
		var way := signf(on.b - on.a)
		for q in m.v.who:
			var p := place(clampf(s - way * 0.7 * q.i, 0.0, far[-1]))
			var u := (place(clampf(s + way, 0.0, far[-1])) - place(clampf(s - way, 0.0, far[-1]))).normalized()
			q.x = p.x - u.y * _side(q.i)
			q.z = p.y + u.x * _side(q.i)
			q.yaw = atan2(u.x, u.y)
			q.level = Folk._floor(q)
			q.y = q.level
		if cart: cart.comes(clampf(s, 0.0, far[-1]), way)
		_goes()

func gone() -> void:
	if cart: cart.gone()
	if on: late += clampf(Play.S.day.t - late - _hour(), 0.0, 3.0)      # they stood and talked: so much later they come everywhere else
	on = null
	mode = ""
	_take_up()

## The hour the plan has them where they are.
func _hour() -> float:
	if on.rest >= 0: return on.from + minf(t / HOUR, on.to - on.from)
	return lerpf(on.from, on.to, clampf((s - on.a) / (on.b - on.a) if absf(on.b - on.a) > 0.1 else 1.0, 0.0, 1.0))

func moves(dt: float, h: Hero) -> void:
	if on == null: return
	var W0 := m.v.who
	if _up > 0.0:
		_up -= dt
		if _up <= 0.0 and mode != "rests": for q in W0: q.load = _load(q)
	var talks := W0.any(func(q: Folk.Soul) -> bool: return q.talk or Play.talk != null and Play.talk.q == q)
	match mode:
		"goes":
			s = _nearest(Vector2(W0[0].x, W0[0].z))
			if talks: _halts(h, 1.6)
			elif W0.all(func(q: Folk.Soul) -> bool: return q.st != "walk"): _next()
		"halts":
			if talks: t = maxf(t, 1.6)
			t -= dt
			for q in W0: if q.st == "stay" and q.spot and q.d < 14.0: q.spot.yaw = atan2(h.p.x - q.x, h.p.z - q.z)
			if t < 0.0: _goes()
		"rests":
			t += dt
			if not talks and t > (on.to - on.from) * HOUR: _next()
			else: _at_rest(dt, talks)
		"there": pass
	for q in W0: if q.fig.visible or q.st != "gone": Folk._one(q, dt, h)
	if cart: cart.tick(dt, s, mode == "goes")

## They have come to the end of what they were at.
func _next() -> void:
	var i := legs.find(on)
	_take_up()
	if i + 1 >= legs.size() or legs[i + 1].from - on.to > 0.3:      # in the village: among its people he does not pop out before anybody's eyes
		mode = "there"
		Wayside.it._leave(m, Main.it.hero)
		return
	on = legs[i + 1]
	t = 0.0
	if on.rest >= 0: _rests(false)
	else: _goes()

## On along the way, to where this stretch ends (or to the place beside it where they rest).
func _goes() -> void:
	mode = "goes"
	var way := signf(on.b - on.a) if on.b != on.a else 1.0
	for q in m.v.who:
		var P := PackedVector2Array([Vector2(q.x, q.z)])
		if cart and not cart.ox and not cart.held: P.append(cart.hitch)      # back to what he let go of there
		var here := _nearest(P[-1])
		for i in (range(L.size()) if way > 0.0 else range(L.size() - 1, -1, -1)):
			if (far[i] - here) * way < 0.8 or (on.b - far[i]) * way < 0.4: continue
			P.append(_beside(L[i], i, way, q.i))
		P.append(place(on.b) + Vector2(0.0, 0.0))
		var r := legs.find(on) + 1
		if r < legs.size() and legs[r].rest >= 0: P[-1] = _seat(legs[r].rest, q.i)
		q.path = P
		q.pi = 1
		if cart and not cart.ox and not cart.held: q.load = ""
		elif q.load == "" and q.spot and q.spot.work != "": _up = 0.3
		else: q.load = _load(q)
		q.st = "walk"
		q.t = 1e9
		q.spot = Folk._here(P[-1].x, P[-1].y, 0.0)
		q.e.gait = 1.0
		q.pace = W.pace
		Folk._take(q, "")

func _load(q: Folk.Soul) -> String: return Acts.carries(W.get("loads", {}).get(q.n, W.get("load", "")))

func _beside(p: Vector2, i: int, way: float, who: int) -> Vector2:
	if _side(who) == 0.0: return p
	var u := (L[mini(i + 1, L.size() - 1)] - L[maxi(i - 1, 0)]).normalized() * way
	return p + Vector2(-u.y, u.x) * _side(who)

## Metres to the right of the way's middle: who goes with an ox has her on his right hand.
func _side(who: int) -> float: return -0.82 if W.has("draws") and W.draws.has("ox") else ASIDE * who

func _halts(h: Hero, secs: float) -> void:
	mode = "halts"
	t = secs
	for q in m.v.who:
		q.st = "stay"
		q.t = 1e9
		q.path = PackedVector2Array()
		q.spot = Folk._here(q.x, q.z, atan2(h.p.x - q.x, h.p.z - q.z))

## The first word is called: whoever walks stands for a moment and lifts a hand.
func called(h: Hero) -> void:
	if mode != "goes": return
	_halts(h, 4.2)
	if not Doings.has("wave"): return
	var q := m.v.who[0]
	if not Doings.load_of(q.load).has("R"): q.spot.work = "wave"

# ---------------------------------------------------------------- a rest

func _seat(i: int, who: int) -> Vector2:
	var r: Array = rests[i]
	return Vector2(r[0], r[1]) + Vector2(cos(r[2]), -sin(r[2])) * (0.0 if who == 0 else 1.25 * (1.0 if who % 2 else -1.0))

func _rests(at_once: bool) -> void:
	mode = "rests"
	if cart:
		if cart.body == null or not cart.body.visible: cart.comes(rests[on.rest][3], signf(legs[mini(legs.size() - 1, legs.find(on) + 1)].b - on.a + 0.01))
		if cart.ox == null: cart.held = false
	k = randi() % maxi(1, W.does.size())
	t = clampf((Play.S.day.t - late - on.from) * HOUR, 0.0, 50.0) if at_once else 0.0
	var r: Array = rests[on.rest]
	for q in m.v.who:
		var p := _seat(on.rest, q.i)
		if at_once:
			q.x = p.x
			q.z = p.y
			q.yaw = r[2]
		q.st = "stay"
		q.t = 1e9
		q.load = ""
		q.path = PackedVector2Array()
		q.spot = Folk._here(p.x, p.y, r[2])
		q.spot.sit = true
		q.spot.high = W.get("high", 0.42)
		q.lay_up = q.spot.high - 0.45
	_put_down(r)
	_t_do = 0.4      # his hands are empty before they take up anything

var _t_do := 0.0
func _at_rest(dt: float, talks: bool) -> void:
	_t_do -= dt
	if _t_do > 0.0 or talks: return
	k = (k + 1) % W.does.size()
	_t_do = W.does[k][1] * randf_range(0.8, 1.2)
	for q in m.v.who: q.spot.work = W.does[(k + q.i) % W.does.size()][0]

## What he carries stands by him, and his wares lie on their cloth before him.
func _put_down(r: Array) -> void:
	_take_up()
	var yaw: float = r[2]
	for o: Array in W.get("lays", []):
		if not Things.has(o[0]) or o[0] == "way_wares" and Sky3.season == "winter": continue      # beads and needles are not laid out in the snow
		var p := Vector2(r[0], r[1]) + Vector2(o[1], o[2]).rotated(-yaw)
		var n: Node3D = Things.it.one(o[0])
		Wayside.it.add_child(n)
		n.rotation = Vector3(o[5] if o.size() > 5 else 0.0, yaw + o[4], 0.0)
		n.basis = Basis(Quaternion(Vector3.UP, Land.normal(p.x, p.y))) * n.basis
		n.global_position = Vector3(p.x, Land.height(p.x, p.y) + o[3], p.y)
		(n as GeometryInstance3D).visibility_range_end = 90.0
		laid.append(n)

func _take_up() -> void:
	for n in laid: n.queue_free()
	laid.clear()

## The stones they sit on, by the way: there every day, for whoever is tired.
func seats(at: Dictionary) -> void:
	for q: Things.Thing in stones: Things.hide(q)
	stones.clear()
	for r: Array in at.get("rests", []):
		if not Wayside._free({"x": r[0], "z": r[1]}): continue
		for i in (2 if m.v.who.size() > 1 else 1):
			var p := Vector2(r[0], r[1]) + Vector2(cos(r[2]), -sin(r[2])) * (1.25 * i)
			stones.append(Things.put("rock_6", p.x, p.y, {"ry": r[2] + 0.1 + i * 0.4, "sink": 0.05, "r": 0.4, "top": 0.42}))
		var W1 := [[r[0], r[1], 1.0, 0.6], [r[0] + sin(r[2]) * 1.0, r[1] + cos(r[2]) * 1.0, 1.25, 1.0]]
		var one := WaysideSets.Site.new()
		one.x = r[0]
		one.z = r[1]
		one.worn = W1
		WaysideSets._wear(one)

## Away from him, along the way; with a cart on in the way she faces, whoever stands there; from the ice by the way he came.
func home(h: Hero) -> Array:
	if not m.at.has("way"): return m.at.get("home", [])
	var here := _nearest(Vector2(m.v.who[0].x, m.v.who[0].z))
	var him := _nearest(Vector2(h.p.x, h.p.z))
	var up := here > him if absf(here - him) > 0.5 else true
	if cart and cart.ox: up = cart.way > 0.0
	var P := []
	for i in (range(L.size()) if up else range(L.size() - 1, -1, -1)):
		if (far[i] > here + 1.0) == up and absf(far[i] - here) > 1.0: P.append([L[i].x, L[i].y])
	return P
