class_name HirdHome
extends RefCounted
## Who lives at his home, and their days (Robin, 2026-12-31: "Its great if the same system can then also be used for your own village, so that the hirdmen and workers feel more alive and interesting"; how is mine): on the
## ground of his claim stone his fellows and Arnor go on the villages' errands (src/errand.gd, src/acts.gd), at whatever he has built (src/home_ground.gd). Each has his own habits, by what he is good at. How one of
## them goes and is shown: src/home_life.gd. What a man does for his own man comes before all of it: with him, aboard, at whoever hunts them; and they make room where he builds.

const BY := 110.0                 ## metres from the stone: a ship that lies so near lies at home
const SEEN := 150.0               ## so near he is, they have bodies
const ARNOR := "arnor"
const BUTCHER := "butcher"
const MEN := [ARNOR, BUTCHER]      ## his craftsmen (src/crafts.gd): they live here, and neither sail nor fight
const LOOKS := 2.6                ## seconds they look at him who has come home

static var ground: Errand.Ground = null
static var lives := {}            ## id: HomeLife
static var _next: Errand.Ground = null
static var _task := -1
static var _made := -1            ## Build.version the ground was learnt at,
static var _saw := -1             ## the last one seen,
static var _since := 0.0          ## how long ago that was, and when the ground was laid
static var _old := 0.0
static var _count := 0
static var _wait := 0.0
static var _felt := -1            ## how far the ways have been felt over (Net.feel)
static var _new := {}             ## what he built last: {at, a, t}
static var _hour := -1.0
static var _wet := false
static var _away := 0.0           ## how long he has been gone
static var _turned := false       ## one a frame thinks of something new to do
static var _block: Node3D = null  ## their chopping block by his woodpile
static var _pot := {}             ## the pot over one of his fires: {at, node, t}

static func start() -> void:
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_next = null
	_wait = 0.0
	_opened = []
	_hour = -1.0
	_new = {}
	_away = 0.0
	_put_at = {}
	_forgets()
	HomeTalk.forget()
	Acts.more.merge(HomeHabits.MORE, true)
	var low := HomeHabits.book()
	if not Doings.books.any(func(b: Array) -> bool: return is_same(b, low)): Doings.books.append(low)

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
	_comes_home()
	if Hird.figs.is_empty() or Hird._in == null: return
	var s: Variant = RaidSite.where_she_lies()
	if s == null: return Hird._empty()
	Hird._landing = true
	c.hands.ashore(Vector2(s.at.x, s.at.z))

static func leave() -> void:
	Play.S.hird_home = 0
	Wits.net = null
	for id: String in lives.keys(): if not id in MEN: _ends(id)

static func _ends(id: String) -> void:
	var l: HomeLife = lives[id]
	lives.erase(id)
	if ground: ground.who.erase(l.e)
	l.ends()
	l.e.who = null
	_company()

## Nobody lives here any more, or nobody is near enough to see it.
static func _forgets() -> void:
	for id: String in MEN: if lives.has(id) and is_instance_valid(lives[id].a): lives[id].a.at_his_post()
	for id: String in lives.keys(): _ends(id)
	for p: Build.Piece in _soft.keys(): _stiff(p)
	ground = null
	_made = -1
	_saw = -1
	_felt = -1
	for n: Variant in [_block, _pot.get("node")]: if n and is_instance_valid(n): n.queue_free()
	_block = null
	_pot = {}
	HomeTalk.forget()

# ---------------------------------------------------------------- each frame

static func tick(dt: float) -> void:
	_turned = false
	var s := stone()
	if s == Vector2.INF or Grounds.on():
		if ground or lives: _forgets()
		if on(): leave()
		return
	var h: Hero = Main.it.hero
	var far := Vector2(h.p.x, h.p.z).distance_to(s)
	_since += dt
	_old += dt
	if on() or MEN.any(func(id: String) -> bool: return lives.has(id)): _doors(dt)
	_wanted()
	if ground:
		_now(dt, h)
		HomeTalk.tick(dt, lives.values())
		if _felt >= 0: _feels()
		if _pot: _pot_tick(dt)
		for id: String in MEN: if lives.has(id): _man_goes(id, dt)
	_wait -= dt
	if _wait > 0.0: return
	_wait = 0.5
	for id: String in lives.keys(): if not lives[id].alive() and not (lives[id].f and is_instance_valid(lives[id].f.b)): _ends(id)
	_away = _away + 0.5 if far > Ch1.GROUND + 14.0 else 0.0 if _away < 25.0 else _comes_home()
	if on() and far > SEEN + 40.0:
		for f: Fellow in Fellow.crew.duplicate(): if is_instance_valid(f.b): Beasts.gone(f.b)
		Fellow.crew = []
	if far > SEEN + 40.0:
		if ground: _forgets()
		return
	if on():
		if Fellow.order.k == "with" and far > Ch1.GROUND + 25.0: Fellow.order = {"k": "home"}
		elif not Fellow.order.k in ["with", "home"]: Fellow.order = {"k": "home"}
	if not on() and not MEN.any(_man_lives): return
	_learns(s)
	if ground == null: return
	if on(): Wits.net = ground.net
	if far > SEEN: return
	for id: String in MEN:
		if _man_lives(id) and not lives.has(id): _man_begins(id)
		elif lives.has(id) and not _man_lives(id):
			lives[id].a.at_his_post()
			_ends(id)
	if not on() or Hird._landing: return
	if Fellow.crew.is_empty(): Fellow.order = {"k": "home"}
	for id: String in Hird.all():
		if Hird.body(id) != null or Hird.figs.has(id): continue
		var o := _somewhere(id)
		Fellow.come(id, o.x, o.y)
	for f: Fellow in Fellow.crew:
		if f.id == "" or not is_instance_valid(f.b): continue
		if lives.has(f.id):
			if lives[f.id].f == f: continue
			_ends(f.id)
		var l := _life(f.id, f.name_, Hird.about(f.id))
		l.f = f
		l.begins(f.b.d > 30.0 or f.b.v < 0.1 and _old < 1.0)      # those who come ashore with him go on from where they stand

## The ground as it is now: laid anew on a worker when he has built something, once he has let it be for a moment.
static func _learns(s: Vector2) -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task): return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		var g := _next
		_next = null
		if g: _takes(g)
		return
	if _saw != Build.version:
		_saw = Build.version
		_since = 0.0
		_makes_room()
	if _made == Build.version or ground and _since < 1.4 and _old < 9.0: return
	_made = Build.version
	_old = 0.0
	var q := HomeGround.asks(s, _boats(s))
	_task = WorkerThreadPool.add_task(func() -> void: _next = HomeGround.lay(q), false, "the ground of his home")

## As Net.feel, but only round what stands there: a boulder, a table or a rack is larger than the posts the net knows it by.
static func _feels() -> void:
	var net := ground.net
	var L: PackedInt32Array = ground.get_meta("feel", PackedInt32Array())
	var until := Time.get_ticks_usec() + 200
	while _felt < L.size():
		var k := L[_felt]
		_felt += 1
		if net.free[k]:
			var p := net.place(k)
			var T := Tops.at(p.x, p.y)
			if T.size() and net._in_a_thing(T, p) and not net._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(p) < 0.6): net.solid(k, true)
		if Time.get_ticks_usec() > until: return
	_felt = -1

static func _boats(s: Vector2) -> Array:
	var L := []
	if Play.S.get("boat") is Dictionary: L.append(Play.S.boat)
	if Play.S.get("fleet", {}).has("list"): L.append_array(Play.S.fleet.list)
	return L.filter(func(b: Dictionary) -> bool: return b.has("x") and b.get("water", Waters.HOME) == Waters.HOME and Vector2(b.x, b.z).distance_to(s) < HomeGround.WIDE).map(func(b: Dictionary) -> Dictionary: return {"x": b.x, "z": b.z})

static func _takes(g: Errand.Ground) -> void:
	HomeGround.over(g)
	g.leaves = _left
	var was := ground
	ground = g
	_felt = 0
	for l: HomeLife in lives.values():
		g.who.append(l.e)
		_carries_over(g, l)
	if was: was.who = []
	_fresh(g)
	_dry(g)
	for n in 2:      # where one can fish from the shore of his ground
		var at := Shoals.stands_at(stone().x, stone().y, HomeGround.REACH, n + 1)
		if at.is_empty() or g.net.near(at.x, at.z, 1.0) < 0: continue
		var p := Errand.Place.new()
		p.x = at.x
		p.z = at.z
		p.yaw = at.yaw
		p.more = at
		if not g.net.is_free(at.x, at.z): p.from = g.net.place(g.net.near(at.x, at.z, 1.0))
		Offers.add(g, "angle", p)
	if _block and is_instance_valid(_block): _block.queue_free()
	_block = null
	if g.has.has("block"):
		var at: Vector2 = g.has.block[0].thing.at
		_block = Main.it.things.one("choppingBlock")
		Main.it.add_child(_block)
		_block.position = Vector3(at.x, Land.height(at.x, at.y), at.y)

## Whoever is at something goes on with it where it still stands; its place is another one now, in the new ground.
static func _carries_over(g: Errand.Ground, l: HomeLife) -> void:
	var there := func(p: Errand.Place) -> Errand.Place:
		if p == null or not p.is_ in g.has: return p if p and p.is_ in ["one", "beside", "here", "bed"] else null
		for o: Errand.Place in g.has[p.is_]: if absf(o.x - p.x) < 0.12 and absf(o.z - p.z) < 0.12: return o
		return null
	var now := {}
	for p: Errand.Place in l.e.at + [l.e.place, l.spot]: if p and not now.has(p): now[p] = there.call(p)
	if l.spot and now[l.spot] == null: return l.breaks()
	for p: Errand.Place in now: if now[p] and now[p] != p and p.by == l.e: now[p].by = l.e
	l.e.at = l.e.at.map(func(p: Errand.Place) -> Errand.Place: return now.get(p))
	l.e.place = now.get(l.e.place)
	l.spot = now.get(l.spot)

static func _left(what: String, at: Errand.Place, o: Errand.One) -> void:
	if o.who and not what in ["line", "bare"]: Traces.leave(what, at, o.who.y)

# ---------------------------------------------------------------- who they are

static func _life(id: String, n: String, about: Dictionary) -> HomeLife:
	var l := HomeLife.new()
	l.id = id
	l.n = n
	l.i = lives.size()
	var e := Errand.One.new()
	l.e = e
	e.who = l
	e.n = n
	e.seed_ = 40 + (Hird.number(id) if not id in MEN else 13 + 4 * MEN.find(id))
	e.tags = PackedStringArray(HomeHabits.TAGS.get(id, ["farmer"]) + (["woman"] if about.get("woman", false) else ["man"]) + (["fighter"] if about.get("good", "") in HomeHabits.FIGHTS else []) + [id, about.get("good", id)])
	e.home = {"x": stone().x, "z": stone().y}
	l.role = HomeHabits.STANDS.get(id, "farmer")
	Errand.plan(e)
	for k: String in HomeHabits.MORE: if Acts.among(e.tags, HomeHabits.MORE[k].who) and not Acts.among(e.tags, HomeHabits.MORE[k].get("not", [])): e.can.append(k)
	e.plan = Acts.DAY.map(func(p: Array) -> Array: return [maxf(p[0], e.up_at) if p[1] == "up" else p[0], p[1], -1])
	for p: Array in HomeHabits.HABIT.get(id, []): if p[1] in e.can: e.plan.append([p[0], p[1], -1])
	e.plan.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	e.late = 20.4 + 1.2 * fposmod(e.seed_ * 0.618 + 0.35, 1.0)      # his fire is where they all are of an evening: nobody goes in early
	lives[id] = l
	ground.who.append(e)
	l.might = [e.can, e.plan]
	_company()
	return l

## Practice, dice and tafl want two: who lives there alone never sits down to a board.
static func _company() -> void:
	var two := lives.size() > 1
	for l: HomeLife in lives.values():
		l.e.can = PackedStringArray(Array(l.might[0]).filter(func(n: String) -> bool: return (two or not n in PAIRS) and (not n in HomeHabits.WORK or Crafts.has_work(l.id))))
		l.e.plan = l.might[1].filter(func(p: Array) -> bool: return (two or not p[1] in PAIRS) and (not p[1] in HomeHabits.WORK or Crafts.has_work(l.id)))

static func _somewhere(id: String) -> Vector2:
	var L: Array = ground.has.get("stroll", []) + ground.has.get("ring", [])
	if L.size():
		var p: Errand.Place = L[(Hird.number(id) * 7) % L.size()]
		return Vector2(p.x, p.z)
	var k := ground.net.near(stone().x + 2.0, stone().y + 2.0, 12.0)
	return ground.net.place(k) if k >= 0 else stone() + Vector2(2, 2)

# ---------------------------------------------------------------- Arnor, once he lives here, and the butcher

static func man(id: String) -> Smith: return Main.it.smith if id == ARNOR else Main.it.butcher

static func _man_lives(id: String) -> bool:
	var A := man(id)
	return A != null and A.at in ["home", "forge"] and Vector2(A.x, A.z).distance_to(stone()) < HomeGround.REACH

static func has_arnor() -> bool: return lives.has(ARNOR)

static func _man_begins(id: String) -> void:
	var A := man(id)
	var l := _life(id, Crafts.name_("smith" if id == ARNOR else id), {})
	l.a = A
	A.leaves_his_post()
	l.begins()
	l.t = 9.0
	_put_at[id] = Vector2(A.x, A.z)

static var _put_at := {}
static func _man_goes(id: String, dt: float) -> void:
	var l: HomeLife = lives[id]
	var A := l.a
	if _put_at.has(id) and (_put_at[id] as Vector2).distance_to(Vector2(A.x, A.z)) > 1.5:      # he has been put somewhere (Play.place_arnor)
		l.breaks()
		l.t = 9.0
		A.leaves_his_post()
	if id == ARNOR and _wait - dt <= 0.0: A.at = "forge" if Smithy.place_of_smith() != null else "home"      # he goes there himself: Play.place_arnor has nothing left to do
	if A.d < 100.0 or l.st != "stay":
		var m := l.steps(dt)
		A.yaw = lerp_angle(A.yaw, m[1], 1.0 - exp(-m[2] * dt))
	else: l.steps(dt)
	var to := maxf(Land.height(A.x, A.z), Build.deck(A.x, A.z, A.y))
	A.y = to if absf(A.y - to) > 1.5 else A.y + (to - A.y) * (1.0 - exp(-12.0 * dt))
	_put_at[id] = Vector2(A.x, A.z)
	A.stands_where_he_is()

## This frame's Arnor (src/smith.gd), or butcher.
static func shown(id: String, dt: float) -> void:
	var l: HomeLife = lives[id]
	_sees(l)
	l.shows(dt, Main.it.hero)

# ---------------------------------------------------------------- his fellows, asked by src/fellow.gd

## At home, about his own things, and nobody is after them.
static func goes_on(f: Fellow) -> bool: return Fellow.order.k == "home" and f.foe == null and f.mood != "down" and lives.has(f.id) and f.b.alive and f.b.one.is_empty() and (f.b.st == "graze" or f.b.st == "rest") and ground != null

## He sits or lies: nobody shoulders him aside.
static func settled(f: Fellow) -> bool: return goes_on(f) and f.b.st == "graze" and (lives[f.id].st in ["out", "in"] or lives[f.id].st == "stay" and (lives[f.id].sits() or lives[f.id].lies or lives[f.id].e.mate != null))

static func plan(f: Fellow, dt: float) -> Array:
	var l: HomeLife = lives.get(f.id)
	if l == null or ground == null: return [0.0, f.b.yaw, 0.0]
	if l.gone:
		l.gone = false
		l.begins()
	return l.steps(dt)

## Whether his life here shows him now, or the fighter in him (Man.fighter).
static func plays(f: Fellow, dt: float) -> bool:
	if not goes_on(f): return false
	var l: HomeLife = lives[f.id]
	if l.gone: return false
	_sees(l)
	l.shows(dt, Main.it.hero)
	return true

## He is wanted: what he was at is left where it is, and his axe is in his hand.
static func _wanted() -> void:
	for l: HomeLife in lives.values():
		if l.f == null or l.gone or not is_instance_valid(l.f.b) or goes_on(l.f): continue
		l.gone = true
		l.breaks()
		l.bares(false)

# ---------------------------------------------------------------- the hour, the weather, and where he is

static func _now(dt: float, h: Hero) -> void:
	var g := ground
	var t: float = Play.S.day.t
	var skipped := _hour >= 0.0 and fposmod(t - _hour, 24.0) > 0.3      # he has slept, or waited
	_hour = t
	g.hour = t
	g.day = int(Play.S.day.n)
	g.season = Sky3.season
	g.wet = Weather.sheltered()
	g.storm = g.wet and Sky3.now.rain > 0.9
	g.him = Vector2(h.p.x, h.p.z)
	if skipped:
		for l: HomeLife in lives.values():
			if l.talks() or l.gone: continue
			l.breaks()
			l.begins(true)
	if g.wet != _wet:
		_wet = g.wet
		for l: HomeLife in lives.values(): if not Errand.turns(g, l.e): l.breaks()
	if Builder.on and Builder.ghost and _wait < 0.1: room_at(Vector2(Builder.ghost.x, Builder.ghost.z), 1.7)
	if _new and _new.t > 0.0: _new.t -= dt

static func may_choose() -> bool:
	if _turned: return false
	_turned = true
	return true

static func _comes_home() -> float:
	for l: HomeLife in lives.values(): l.hailed = false
	_hails = true
	return 0.0

static var _hails := false

## Whoever sees him come, the first time since he was gone, looks up and nods.
static func _sees(l: HomeLife) -> void:
	if not _hails or l.hailed or l.d > HomeLife.HAILS or l.lies: return
	l.hailed = true
	l.home_t = LOOKS

## They leave where he is about to build, or has just built: never a word about it, a few steps aside and on with something else.
static func room_at(at: Vector2, r: float) -> void:
	for l: HomeLife in lives.values():
		if l.here().distance_to(at) > r or l.st != "stay" and l.st != "in": continue
		l.breaks()
		var L: Array = ground.has.get("stroll", []).filter(func(p: Errand.Place) -> bool: return p.by == null and Vector2(p.x, p.z).distance_to(at) > r + 2.5)
		if L.is_empty(): continue
		L.sort_custom(func(a: Errand.Place, b: Errand.Place) -> bool: return Vector2(a.x, a.z).distance_to(l.here()) < Vector2(b.x, b.z).distance_to(l.here()))
		L[0].by = l.e
		l.sets_out(L[0], null)

static func _makes_room() -> void:
	var n := Build.parts.size()
	if ground and n > _count and n > 0:
		var p: Build.Piece = Build.parts[n - 1]
		room_at(Vector2(p.x, p.z), 1.5)
		if not p.K.fam in ["F", "f", "W", "R", "G", "I", "P", "B", "K", "E"]: _new = {"at": Vector2(p.x, p.z), "y": p.y, "a": p.a, "t": 240.0}
	_count = n

## What he built last is looked at: two may stand before it.
static func _fresh(g: Errand.Ground) -> void:
	g.has.erase("new")
	if _new.is_empty() or _new.t <= 0.0: return
	for a: float in [0.45, -0.45]:
		var on := Vector2(sin(_new.a + a), cos(_new.a + a))
		var k := g.net.near(_new.at.x + on.x * 1.9, _new.at.y + on.y * 1.9, 1.2)
		if k < 0: continue
		var at := g.net.place(k)
		var p := Errand.Place.new()
		p.x = at.x
		p.z = at.y
		p.yaw = atan2(_new.at.x - at.x, _new.at.y - at.y)
		p.more = {"look": Vector3(_new.at.x, _new.y + 0.7, _new.at.y)}
		Offers.add(g, "new", p)

## Under his roofs, for when it rains: a free square in the middle of a floor, or under a lean-to.
static func _dry(g: Errand.Ground) -> void:
	var L: Array[Vector2] = []
	for p: Dictionary in Build.pieces:
		if L.size() >= 9: break
		if not Build.FAMILY.get(p.k, "") in ["F", "R"] or Vector2(p.x, p.z).distance_to(stone()) > HomeGround.REACH: continue
		var k := g.net.near(p.x, p.z, 0.8)
		if k < 0: continue
		var at := g.net.place(k)
		if L.any(func(o: Vector2) -> bool: return o.distance_to(at) < 1.6) or g.net._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(at) < 1.6): continue
		if Build.ceiling(at.x, at.y, maxf(Land.height(at.x, at.y), Build.deck(at.x, at.y, Land.height(at.x, at.y) + HomeGround.STEP)) + 0.6) > 1e8: continue
		L.append(at)
		var s := Errand.Place.new()
		s.x = at.x
		s.z = at.y
		s.yaw = randf() * TAU
		s.open = false
		Offers.add(g, "eaves", s)

## Somewhere dry, for whoever finds nothing to do while it pours.
static func dry(l: HomeLife) -> Errand.Place:
	var best: Errand.Place = null
	for k: String in ["ring", "eaves"]:
		for p: Errand.Place in ground.has.get(k, []):
			if p.open or p.by != null and p.by != l.e or p.near.any(func(o: Errand.Place) -> bool: return o.by != null and o.by != l.e): continue
			if best == null or Vector2(p.x, p.z).distance_to(l.here()) < Vector2(best.x, best.z).distance_to(l.here()): best = p
		if best: break
	if best:
		best.by = l.e
		best.more = best.more.merged({"t": randf_range(25.0, 45.0), "load": "", "doze": false}, true)
	return best

static func in_door(at: Vector2) -> bool: return ground.net._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(at) < 1.1)

## Another one is in the doorway he is making for, or nearer to it than he: he lets him through (two who met there stood breast to breast until both gave it up).
static func door_taken(l: HomeLife) -> bool:
	for d: Vector3 in ground.net._doors:
		var m := Vector2(d.x, d.y)
		var mine := l.here().distance_to(m)
		if mine > 2.0 or mine < 0.7 or (m - l.here()).dot(Vector2(sin(l.yaw), cos(l.yaw))) < 0.0: continue
		for o: HomeLife in lives.values():
			if o == l or o.st == "stay": continue
			var his := o.here().distance_to(m)
			if his < 1.2 and his < mine or his < 0.7: return true
	return false

## Round the fire they sit closer than fighters stand: he slips by whoever is in his way, on the side he is already on.
static func passes(f: Fellow, dt: float) -> void:
	var l: HomeLife = lives[f.id]
	if l.st != "go": return
	var right := Vector2(cos(l.yaw), -sin(l.yaw))
	for o: HomeLife in lives.values():
		if o == l: continue
		var e := l.here() - o.here()
		if absf(e.x) > PASS or absf(e.y) > PASS or e.length() > PASS: continue
		var side := e.dot(right)
		l._moved(l.here() + right * (1.0 if side >= 0.0 else -1.0) * minf(PASS - e.length(), 0.9 * dt))

## There is nothing for him just now: a few steps off, and a look about him, never a post in a doorway.
static func aside(l: HomeLife, but: Errand.Place = null) -> Errand.Place:
	var best: Errand.Place = null
	for p: Errand.Place in ground.has.get("stroll", []) + ground.has.get("meadow", []):
		var m := Vector2(p.x, p.z).distance_to(l.here())
		if p != but and p.by == null and m > 2.0 and m < 18.0 and (best == null or m < Vector2(best.x, best.z).distance_to(l.here())): best = p
	if best == null: return null
	best.by = l.e
	best.more = best.more.merged({"t": randf_range(5.0, 12.0), "load": ""}, true)
	return best

## There is no way to it: nobody tries again until the ground is laid anew.
static var shut: Array = []      ## [kind, x, z, who]: the tests ask
static var missed := {}      ## kind and place: how often somebody gave it up because he could not come to it: the tests ask
static func closed(p: Errand.Place, l: HomeLife) -> void:
	if p == null or ground == null: return
	shut.append([p.is_, p.x, p.z, l.n])
	for k: String in ground.has: ground.has[k].erase(p)

# ---------------------------------------------------------------- night: one keeps awake by the fire, the others sleep where there is a bed, or on a hide by the embers

static func _keeps_watch(l: HomeLife) -> bool:
	var L := lives.values().filter(func(o: HomeLife) -> bool: return o.f != null)
	return L.size() > 2 and L[int(ground.day) % L.size()] == l

static func by_night(l: HomeLife) -> Errand.Place:
	if _keeps_watch(l):
		var free := func(L: Array) -> Array: return L.filter(func(p: Errand.Place) -> bool: return p.by == null and Vector2(p.x, p.z).distance_to(l.here()) < 45.0 and not lives.values().any(func(o: HomeLife) -> bool: return o.bed != null and HomeGround.along(Vector2(o.bed.x, o.bed.z), o.bed.a).any(func(v: Vector2) -> bool: return v.distance_to(Vector2(p.x, p.z)) < 0.6)))
		var L: Array = free.call(ground.has.get("logs", []) + ground.has.get("ring", [])) if randf() < 0.65 else []
		if L.is_empty(): L = free.call(ground.has.get("gate", []) + ground.has.get("view", []) + ground.has.get("stroll", []))
		if L.is_empty(): return null
		var p: Errand.Place = L[randi() % L.size()]
		p.by = l.e
		p.more = p.more.merged({"t": randf_range(25.0, 50.0) if p.sit else randf_range(6.0, 12.0), "load": "torch", "doze": false}, true)
		return p
	if l.lies and l.spot: return l.spot
	if l.bed == null: l.bed = _bed_for(l)
	if l.bed == null: return l.spot if l.spot and l.spot.more.get("doze") else _dozes(l)
	var s := Errand.Place.new()
	s.is_ = "bed"
	s.x = l.bed.at.x
	s.z = l.bed.at.y
	s.yaw = l.bed.a
	s.from = l.bed.at
	s.bed = l.bed
	s.by = l.e
	s.more = {"t": randf_range(60.0, 120.0)}
	return s

## A bed that is not his man's own and nobody's yet; else the flattest ground by the fire there is for one lying (HomeGround._lairs), or the floor of his house where all of it slopes.
static func _bed_for(l: HomeLife) -> Variant:
	var free := func(x: float, z: float, r: float) -> bool: return not l.shunned.any(func(v: Vector2) -> bool: return v.distance_to(Vector2(x, z)) < 0.4) and not lives.values().any(func(o: HomeLife) -> bool: return o != l and o.bed != null and Vector2(o.bed.x - x, o.bed.z - z).length() < r)
	var his: Variant = Play.S.get("bed")
	for b: Dictionary in Build.pieces:
		if not b.k in ["bed", "bedC"] or Vector2(b.x, b.z).distance_to(stone()) > HomeGround.REACH or b.y - Land.height(b.x, b.z) > HomeGround.STEP: continue
		if his is Dictionary and Vector2(his.x - b.x, his.z - b.z).length() < 0.4 or not free.call(b.x, b.z, 0.5): continue
		for side: float in [1.0, -1.0]:
			var k := ground.net.near(b.x + sin(b.a) * 1.1 * side, b.z + cos(b.a) * 1.1 * side, 0.8)
			if k >= 0: return {"x": b.x, "y": b.y, "z": b.z, "a": float(b.a) + PI / 2.0, "k": b.k, "at": ground.net.place(k)}
	var lairs: Array = ground.get_meta("lairs", [])
	for o: Array in lairs:
		if o[2] > STEEP: break
		var b := _lain(l, o[0], o[1])
		if b: return b
	# no more room by the fire: along the floor of his house, out of the way of its doors
	for p: Errand.Place in ground.has.get("eaves", []):
		for n in 36:
			var on := Vector2(sin(p.yaw + n % 4 * PI / 2.0), cos(p.yaw + n % 4 * PI / 2.0))
			var mid := Vector2(p.x, p.z) + Vector2(n / 4 % 3 - 1, n / 12 - 1) * 0.6
			if not [0.9, 0.4, 0.0, -0.4, -0.9].all(func(u: float) -> bool: return ground.net.is_free(mid.x + on.x * u, mid.y + on.y * u)) or not free.call(mid.x, mid.y, 1.1): continue
			if ground.net._doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(mid) < 1.9): continue
			var y := maxf(Land.height(mid.x, mid.y), Build.deck(mid.x, mid.y, Land.height(mid.x, mid.y) + HomeGround.STEP))
			if not [0.9, 0.0, -0.9].all(func(u: float) -> bool: return Build.ceiling(mid.x + on.x * u, mid.y + on.y * u, y + 0.6) < 1e8 and absf(Build.deck(mid.x + on.x * u, mid.y + on.y * u, y + 0.4) - y) < 0.05): continue
			var b := _lain(l, mid, atan2(on.x, on.y))
			if b: return b
	for o: Array in lairs:
		var b := _lain(l, o[0], o[1]) if o[2] > STEEP and o[2] < 2.0 * STEEP else {}
		if b: return b
	return null

const STEEP := 0.16           ## the most the ground may slope under a sleeper while there is a floor to be had
## A hide laid there, along the ground as it slopes: {} if somebody lies or stands there, or the ground is no plane one can lie on.
static func _lain(l: HomeLife, mid: Vector2, a: float) -> Dictionary:
	if l.shunned.any(func(v: Vector2) -> bool: return v.distance_to(mid) < 0.4): return {}
	for o: HomeLife in lives.values():
		if o == l: continue
		if o.bed != null and HomeGround.apart(mid, a, Vector2(o.bed.x, o.bed.z), o.bed.a) < HomeGround.ELBOW: return {}
		if not o.lies and o.st == "stay" and HomeGround.along(mid, a).any(func(p: Vector2) -> bool: return p.distance_to(o.here()) < 0.55): return {}
	var base := Land.height(mid.x, mid.y)
	var h := func(v: Vector2) -> Vector3: return Vector3(v.x, maxf(Land.height(v.x, v.y), Build.deck(v.x, v.y, base + HomeGround.STEP)), v.y)
	var out := Vector2(sin(a), cos(a))
	var side := Vector2(out.y, -out.x)
	var feet: Vector3 = h.call(mid + out * 0.8)
	var head: Vector3 = h.call(mid - out * 0.8)
	var up := (head - feet).normalized()      # along his back,
	var one: Vector3 = h.call(mid + side * 0.35)
	var other: Vector3 = h.call(mid - side * 0.35)
	var n := (one - other).cross(up).normalized()
	n *= signf(n.y)                                # and out of the ground
	var x := up.cross(n).normalized()
	var at := (feet + head) / 2.0
	var over := 0.0
	for p: Vector2 in HomeGround.along(mid, a):
		var on_: Vector3 = h.call(p)
		var d := (on_ - at).dot(n)
		if absf(d) > 0.10: return {}
		over = maxf(over, d)
	at += n * over * 0.6
	return {"x": mid.x, "y": at.y, "z": mid.y, "a": a, "hide": true, "at": mid, "lie": Transform3D(Basis(x, up, x.cross(up)), at)}

## Not a bed left, and no floor: he sits it out on a bench or by the embers.
static func _dozes(l: HomeLife) -> Errand.Place:
	for k: String in ["logs", "seat", "ring"]:
		for p: Errand.Place in ground.has.get(k, []):
			if p.by != null and p.by != l.e or lives.values().any(func(o: HomeLife) -> bool: return o != l and o.bed != null and Vector2(o.bed.x - p.x, o.bed.z - p.z).length() < 1.2): continue
			p.by = l.e
			p.more = p.more.merged({"t": randf_range(60.0, 120.0), "load": "", "doze": true}, true)
			return p
	return null

# ---------------------------------------------------------------- the pot over the fire while somebody cooks in it. Nothing of his is touched by it, and it makes room for what he hangs there himself (src/cooking.gd)

static func at_it(l: HomeLife) -> void:
	if l.e.act in PAIRS: return _pairs(l)
	if l.spot.is_ != "pot" or not l.spot.more.has("fire"): return
	var at: Vector2 = l.spot.more.fire
	if _pot and _pot.at == at:
		_pot.t = l.t + 45.0
		return
	if _pot: _pot.node.queue_free()
	var fires := Play.fires().filter(func(f: Dictionary) -> bool: return Vector2(f.x, f.z).distance_to(at) < 0.3)
	if fires.is_empty(): return
	var f: Dictionary = fires[0]
	var g := Main.it.things.one("cauldron")
	Main.it.add_child(g)
	g.position = Vector3(f.x, f.y + float(f.get("up", 0.0)), f.z)
	g.scale = Vector3.ONE * float(f.get("spit", f.get("k", 1.0)))
	g.rotation.y = float(f.get("a", 0.0))
	for n: Node in g.find_children("*", "GeometryInstance3D", true, false) + [g]: if n is GeometryInstance3D: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # it hangs right under the fire's own light, and all round lay in the dark
	_pot = {"at": at, "id": f.id, "node": g, "t": l.t + 45.0}

static func _pot_tick(dt: float) -> void:
	_pot.t -= dt
	_pot.node.visible = not Cooking._over.has(_pot.id)
	if _pot.t > 0.0 and not (_hour > 22.5 or _hour < 4.5): return
	_pot.node.queue_free()
	_pot = {}

# ---------------------------------------------------------------- two at one thing

## The errands that take two: what each does, the one with the clock first.
const PAIRS := {"h_spar": ["spar", "spar"], "h_glima": ["glima", "glima"], "h_tafl": ["tafl", "tafl_other"], "h_dice": ["dice", "dice_other"]}
const NEARER := {"h_glima": 0.43, "h_dice": 0.48}      ## so far each is from the middle between them
const PASS := 0.55           ## metres between him who goes by and the other
const LASTS := {"h_spar": [26.0, 38.0], "h_glima": [16.0, 24.0], "h_tafl": [70.0, 110.0], "h_dice": [44.0, 70.0]}

## He is there: the other one is as well, or somebody who has time is asked.
static func _pairs(l: HomeLife) -> void:
	var o := _other_at(l)
	if o and o.st == "stay" and o.e.mate == null:
		Errand._pair(l.e, o.e)
		var T: Array = LASTS[l.e.act]
		l.t = randf_range(T[0], T[1])
		o.t = l.t + 0.1
		l.pair_t = 0.0
		o.pair_t = 0.0
		return
	l.t = 24.0
	if o: return
	var free: Errand.Place = null
	for p: Errand.Place in l.spot.thing.kin: if p != l.spot and p.by == null: free = p
	var L := lives.values().filter(func(w: HomeLife) -> bool: return w != l and w.alive() and w.st == "stay" and w.e.mate == null and w.e.called == null and not w.talks() and not w.lies and not Errand.asleep(ground, w.e) and l.e.act in w.e.can and not w.e.act in Acts.KEEPS and not w.e.act in PAIRS and w.here().distance_to(l.here()) < 45.0 and (w.f == null or w.f.foe == null))
	if free == null or L.is_empty():
		l.t = 2.5
		return
	L.sort_custom(func(a: HomeLife, b: HomeLife) -> bool: return a.here().distance_to(l.here()) < b.here().distance_to(l.here()))
	var w: HomeLife = L[0]
	var act := l.e.act
	var was := w.spot
	Errand.drop(ground, w.e)
	w.e.act = act
	w.e.row = Acts.row(act)
	w.e.steps = w.e.row.steps
	w.e.at = [free]
	w.e.k = -1
	w.e.here = false
	free.by = w.e
	var s := Errand._go_on(ground, w.e)
	if s: w.sets_out(s, was)
	else: Errand.end(ground, w.e)

static func _other_at(l: HomeLife) -> HomeLife:
	for p: Errand.Place in l.spot.thing.kin if l.spot.thing else []: if p != l.spot and p.by and p.by.act == l.e.act: return p.by.who
	return null

## Where he stands while he is at it: closer to the other one than the two places are, when they take hold of each other.
static func place_of(l: HomeLife) -> Vector2:
	var at := Vector2(l.spot.x, l.spot.z)
	if l.e.mate == null or not NEARER.has(l.e.act) or l.spot.thing == null: return at
	return l.spot.thing.at + (at - l.spot.thing.at).normalized() * float(NEARER[l.e.act])

const BOUT := 1.5            ## seconds from one's blow to the other's
## What one of them is at, for the line under his name; "" while he is on his way, or at nothing.
static func said_of(l: HomeLife) -> String:
	if l.lies or l.e.act == "" or l.st != "stay" and l.load == "": return ""
	return HomeHabits.SAYS.get(l.e.act, "")

## Two at practice in his yard: by turns one strikes with a wooden sword and the other has his shield there.
static func spars(m: Man, l: HomeLife, o: HomeLife) -> void:
	var first := l.i < o.i
	var T := l.pair_t if first else o.pair_t
	var n := int(T / BOUT)
	var u := fposmod(T, BOUT) / BOUT
	var mine: bool = (n % 5 in [0, 1, 3]) == first      # one, one, the other, one, the other: never as if programmed
	var board: Variant = l._arms.get("arm")
	if board: (board[0] as Node3D).visible = true
	elif l.lent == null:      # who fights without one takes somebody's
		l.lent = Fig.thing(Fellow.board())
		if l.lent and l.fig.place("arm"): l.fig.place("arm").add_child(l.lent)
	if l.tool == null:
		l.tool = Fig.thing("woodSword")
		l.fig.place("R").add_child(l.tool)
	if mine and u < 0.72:
		m.track(Strokes.TRACK.cut1, u / 0.72, 26.0, 30.0, 7.0, 0.0)
		m.puff = 2.0
		return
	m.pose = Strokes.without(Ways.WALL, "L")
	var met := clampf((u - 0.30) / 0.30, 0.0, 1.0) if not mine else 1.0
	m.reach_l = Strokes.board_at(Strokes.BLOCK, met, 6.0)
	m.reach_l.p.y += Ways.LIFT
	m.puff = 1.8
	if not mine and u >= 0.31 and l.e.waited != n + 1.0:
		l.e.waited = n + 1.0
		if l.d < 30.0: Snd.at("stick_shield", l.fig.position + Vector3(0, 1.2, 0), 0.5, randf_range(0.94, 1.06))

# ---------------------------------------------------------------- his doors and gates: they open one on their way and shut it behind them, as he would (their ways go through both, and a shut one stopped them)

static var _opened: Array = []     ## [the piece, how long nobody has stood in it]
static var _blink := 0.0

## A beast hunts before it. Arnor is no fighter and leaves it shut; his fellows open it and go out to the beast.
static func _besieged(p: Build.Piece) -> bool:
	return Beasts.list.any(func(b: Foe) -> bool: return b.team == 0 and b.alive and b.K.has("foe") and not b.calm() and b.p.distance_to(p.at) < 14.0)

## Such a door right before Arnor: no wall stops him, who has no fighter's body, so he stops by himself.
static func held_by_door(l: HomeLife) -> bool:
	var at := Vector3(l.x, l.a.y, l.z)
	var on_ := Vector3(sin(l.yaw), 0, cos(l.yaw))
	for p in Build.near(l.x, l.z, 3.4):
		if not p.K.leaf or p.open: continue
		var o := p.inv * at
		if absf(o.y) < 1.2 and absf(o.z) < 1.2 and absf(o.x) < (1.8 if p.k == "gate" else 0.9) and (p.inv.basis * on_).z * o.z < 0.0 and _besieged(p): return true
	return false

static func _doors(dt: float) -> void:
	_blink -= dt
	if _blink > 0.0: return
	_blink = 0.1
	var L: Array[Vector3] = []      # who is about, and which way each of them goes
	var goes: Array[float] = []
	for f: Fellow in Fellow.crew:
		if not is_instance_valid(f.b) or f.mood == "down": continue
		L.append(f.b.p)
		goes.append(f.b.yaw if not goes_on(f) or lives[f.id].st != "stay" else NAN)      # he is where he meant to be
	var men := L.size()
	for id: String in MEN:
		if not lives.has(id): continue
		L.append(Vector3(lives[id].x, lives[id].a.y, lives[id].z))
		goes.append(lives[id].yaw if lives[id].st != "stay" else NAN)
	_leaves(L, goes)
	for i in L.size():
		if is_nan(goes[i]): continue
		var on_ := Vector3(sin(goes[i]), 0, cos(goes[i]))
		for p in Build.near(L[i].x, L[i].z, 3.4):
			if not p.K.leaf or p.open: continue
			var l := p.inv * L[i]
			var way := p.inv.basis * on_
			if absf(l.y) > 1.2 or absf(l.z) > 1.4 or absf(l.x) > (1.8 if p.k == "gate" else 0.9) or absf(way.z) < 0.5 or way.z * l.z > 0.0: continue
			if i >= men and _besieged(p): continue
			_swing(p)
			_opened.append([p, 0.0])
			break
	var h: Vector3 = Main.it.hero.p
	for i in range(_opened.size() - 1, -1, -1):
		var p: Build.Piece = _opened[i][0]
		if not p.open or not Build.parts.has(p):      # he has shut it himself, or taken it down
			_stiff(p)
			_opened.remove_at(i)
			continue
		var by := func(at: Vector3) -> bool: return (Gate.far(p, at) if p.k == "gate" else p.at.distance_to(at)) < 1.9
		_opened[i][1] = 0.0 if by.call(h) or L.any(by) or Beasts.list.any(func(b: Foe) -> bool: return b.team == 0 and b.p.distance_to(p.X * Vector3(clampf((p.inv * b.p).x, -1.3, 1.3), 0, 0)) < 1.0) else _opened[i][1] + 0.1
		if _opened[i][1] < 0.6: continue
		_swing(p)
		_opened.remove_at(i)

## The leaf of an open door stands in the way of whoever comes from its side: while one of them goes by it holds nobody up. Their ways know the door, not its leaf, and one stood behind it half the night.
static var _soft := {}      ## piece: how high its leaf is
static func _leaves(L: Array[Vector3], goes: Array[float]) -> void:
	var by := {}
	for i in L.size():
		if is_nan(goes[i]): continue
		for p in Build.near(L[i].x, L[i].z, 3.4): if p.K.leaf and p.open and p.k != "gate" and p.at.distance_to(L[i]) < 2.4: by[p] = true
	for p: Build.Piece in by:
		if _soft.has(p) or p.walls.is_empty(): continue
		_soft[p] = p.walls[-1][5]
		p.walls[-1][5] = p.walls[-1][6] - 1.0
	for p: Build.Piece in _soft.keys(): if not by.has(p): _stiff(p)

static func _stiff(p: Build.Piece) -> void:
	if not _soft.has(p): return
	if p.walls.size(): p.walls[-1][5] = _soft[p]
	_soft.erase(p)

static func _swing(p: Build.Piece) -> void:
	_stiff(p)
	Build.swing(p)
	var far := p.at.distance_to(Main.it.hero.p)
	if far < 24.0: Snd.say("creak", 0.55 * (1.0 - far / 24.0))

