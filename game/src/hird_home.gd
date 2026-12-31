class_name HirdHome
extends RefCounted
## His fellows at his home: on the ground of his claim stone they go about their own things while he does his. By the fire at meals and in the evening, by day here and there: at the bench, down by the shore, at the
## edge of the wood, two of them talking. They come aboard when he sails from there (src/hird.gd) and take up arms when something hunts him.

const BY := 110.0                 ## metres from the stone: a ship that lies so near lies at home
const SEEN := 150.0               ## so near he is, they have bodies

static var _net: Variant = null
static var _next: Variant = null
static var _task := -1
static var _made := -1            ## Build.version the ground was learnt at
static var _wait := 0.0
static var spots := {}            ## id: {at, face, do, t}

static func start() -> void:
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_net = null
	_next = null
	_made = -1
	_wait = 0.0
	spots = {}
	_opened = []

static func on() -> bool: return not Grounds.on() and int(Play.S.get("hird_home", 0)) == 1 and Waters.at_home()

static func stone() -> Vector2:
	var s: Variant = Ch1.land() if Waters.at_home() else null
	return Vector2(s.x, s.z) if s != null else Vector2.INF

static func by(x: float, z: float) -> bool:
	var s := stone()
	return s != Vector2.INF and s.distance_to(Vector2(x, z)) < BY

## He steps ashore at home, and they with him.
static func come(c: Variant) -> void:
	Play.S.hird_home = 1
	Fellow.order = {"k": "home"}
	if Hird.figs.is_empty() or Hird._in == null: return
	var s: Variant = RaidSite.where_she_lies()
	if s == null: return Hird._empty()
	Hird._landing = true
	c.hands.ashore(Vector2(s.at.x, s.at.z))

static func leave() -> void:
	Play.S.hird_home = 0
	Wits.net = null
	spots = {}

static func tick(dt: float) -> void:
	if not on(): return
	_doors(dt)
	_wait -= dt
	if _wait > 0.0: return
	_wait = 0.5
	var s := stone()
	if s == Vector2.INF: return leave()
	var h: Hero = Main.it.hero
	var far := Vector2(h.p.x, h.p.z).distance_to(s)
	if far > SEEN + 40.0:
		for f: Fellow in Fellow.crew.duplicate(): if is_instance_valid(f.b): Beasts.gone(f.b)
		Fellow.crew = []
		return
	if Fellow.order.k == "with" and far > Ch1.GROUND + 25.0: Fellow.order = {"k": "home"}
	elif not Fellow.order.k in ["with", "home"]: Fellow.order = {"k": "home"}
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task): return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_net = _next
	elif _made != Build.version:
		_made = Build.version
		var q := _ground(s)
		_task = WorkerThreadPool.add_task(func() -> void: _next = Net.new.callv(q), false, "the ground of his home")
	if _net == null: return
	Wits.net = _net
	if Hird._landing or far > SEEN: return
	if Fellow.crew.is_empty(): Fellow.order = {"k": "home"}
	for id: String in Hird.all():
		if Hird.body(id) != null or Hird.figs.has(id): continue
		var o := _spot(id)
		var f := Fellow.come(id, o.at.x, o.at.y)
		f.b.yaw = atan2(o.face.x - o.at.x, o.face.y - o.at.y)

# ---------------------------------------------------------------- his doors and gates: they open one on their way and shut it behind them, as he would (their ways go through both, and a shut one stopped them)

static var _opened: Array = []     ## [the piece, how long nobody has stood in it]
static var _blink := 0.0

static func _doors(dt: float) -> void:
	_blink -= dt
	if _blink > 0.0: return
	_blink = 0.1
	var L := Fellow.crew.filter(func(f: Fellow) -> bool: return is_instance_valid(f.b) and f.mood != "down")
	for f: Fellow in L:
		if Fellow.order.k == "home" and spots.has(f.id) and f.here().distance_to(spots[f.id].at) < 1.4: continue      # he is where he meant to be
		var on_ := Vector3(sin(f.b.yaw), 0, cos(f.b.yaw))
		for p in Build.near(f.b.p.x, f.b.p.z, 3.4):
			if not p.K.leaf or p.open: continue
			var l := p.inv * f.b.p
			var way := p.inv.basis * on_
			if absf(l.y) > 1.2 or absf(l.z) > 1.4 or absf(l.x) > (1.8 if p.k == "gate" else 0.9) or absf(way.z) < 0.5 or way.z * l.z > 0.0: continue
			_swing(p)
			_opened.append([p, 0.0])
			break
	var h: Vector3 = Main.it.hero.p
	for i in range(_opened.size() - 1, -1, -1):
		var p: Build.Piece = _opened[i][0]
		if not p.open or not Build.parts.has(p):      # he has shut it himself, or taken it down
			_opened.remove_at(i)
			continue
		var by := func(at: Vector3) -> bool: return (Gate.far(p, at) if p.k == "gate" else p.at.distance_to(at)) < 1.9
		_opened[i][1] = 0.0 if by.call(h) or L.any(func(f: Fellow) -> bool: return by.call(f.b.p)) or Beasts.list.any(func(b: Foe) -> bool: return b.team == 0 and b.p.distance_to(p.X * Vector3(clampf((p.inv * b.p).x, -1.3, 1.3), 0, 0)) < 1.0) else _opened[i][1] + 0.1
		if _opened[i][1] < 0.6: continue
		_swing(p)
		_opened.remove_at(i)

static func _swing(p: Build.Piece) -> void:
	Build.swing(p)
	var far := p.at.distance_to(Main.it.hero.p)
	if far < 24.0: Snd.say("creak", 0.55 * (1.0 - far / 24.0))

static func _ground(s: Vector2) -> Array:
	var box := Rect2(s, Vector2.ZERO).grow(Ch1.GROUND + 24.0)
	var doors := Build.pieces.filter(func(p: Dictionary) -> bool: return str(p.k).begins_with("door") or p.k == "gate").map(func(p: Dictionary) -> Vector3: return Vector3(p.x, p.z, p.a))
	return [Land.land_at(s.x, s.y), box, Things.walls_in(box), Things.solids.filter(func(q: Array) -> bool: return box.has_point(Vector2(q[0], q[1])) and q[4] < Land.height(q[0], q[1]) + 1.6), [], doors, s + Vector2(1.5, 1.5)]

## Where one of them is next, and what he does there.
static func _spot(id: String) -> Dictionary:
	var s := stone()
	var t: float = Play.S.day.t
	var n := Hird.number(id)
	var o := {}
	var fires := Build.pieces.filter(func(p: Dictionary) -> bool: return p.k in Hearths.HOT and Vector2(p.x, p.z).distance_to(s) < Ch1.GROUND)
	if fires.size() and (t < 7.5 or t > 18.0 or t > 11.6 and t < 13.0 or randf() < 0.2):
		var f: Dictionary = fires[n % fires.size()]
		var a := n * 0.95 + randf_range(-0.15, 0.15)
		if f.k in Hearths.WALLED: a = PI / 2.0 - float(f.a) + (n % 5 - 2) * 0.5 + randf_range(-0.1, 0.1)      # before a fireplace, not behind it
		o = {"at": Vector2(f.x, f.z) + Vector2(cos(a), sin(a)) * 2.1, "face": Vector2(f.x, f.z), "do": "sit", "t": randf_range(60, 140)}
	else:
		var work := Build.pieces.filter(func(p: Dictionary) -> bool: return p.k in ["bench", "butch", "loom", "anvil", "charClamp", "chest"] and Vector2(p.x, p.z).distance_to(s) < Ch1.GROUND and not Ch1._roofed(p))
		var r := randf()
		if work.size() and r < 0.4:
			var w: Dictionary = work[randi() % work.size()]
			o = {"at": Vector2(w.x + sin(w.a) * 1.15, w.z + cos(w.a) * 1.15), "face": Vector2(w.x, w.z), "do": "work", "t": randf_range(20, 45)}
		else:
			var a := randf() * TAU
			var at := s + Vector2(sin(a), cos(a)) * randf_range(4.0, Ch1.GROUND - 4.0)
			o = {"at": at, "face": s if r < 0.7 else at + (at - s), "do": "stand", "t": randf_range(12, 40)}
			for other: String in spots:      # he stops by somebody, and they talk
				if other != id and spots[other].do == "stand" and randf() < 0.35 and not spots.values().any(func(q: Dictionary) -> bool: return q.get("with", "") == other):
					var p: Vector2 = spots[other].at
					o = {"at": p + p.direction_to(s).rotated(randf_range(-1, 1)) * 1.3, "face": p, "do": "talk", "with": other, "t": 20.0}
					spots[other].face = o.at
					spots[other].t = maxf(spots[other].t, 22.0)
					break
	if _net != null and not _net.is_free(o.at.x, o.at.y):
		var k: int = _net.near(o.at.x, o.at.y, 5.0)
		o.at = _net.place(k) if k >= 0 else s + Vector2(2, 2)
	spots[id] = o
	return o

static func plan(f: Fellow, dt: float) -> Array:
	var o: Dictionary = spots.get(f.id, {})
	if f.talk:      # with him
		var h: Hero = Main.it.hero
		return [0.0, atan2(h.p.x - f.b.p.x, h.p.z - f.b.p.z) if not f.sits else f.b.yaw, 5.0]
	if o.is_empty() or o.t < 0.0: o = _spot(f.id)
	f.sits = false
	var m := f.walk(o.at, 1.35, dt, 0.35)
	if m[0] > 0.0:
		o.t -= dt * 0.3      # a place he cannot come to does not hold him for ever
		return m
	o.t -= dt
	f.sits = o.do == "sit"
	return [0.0, atan2(o.face.x - f.b.p.x, o.face.y - f.b.p.z), 4.0]

static func pose(f: Fellow, m: Variant) -> void:
	RaidMen.bare(f.b, true)      # nobody goes about at home with his axe in his hand
	var o: Dictionary = spots.get(f.id, {})
	if f.b.v > 0.2 or o.is_empty(): return
	m.pose = null
	if f.sits:
		m.clip = "sit_ground"
		m.rigid = true
	elif o.do == "work": m.clip = "interact"
