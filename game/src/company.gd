class_name Company
extends RefCounted
## Who comes to Tangholm because of what he did for Gamli (src/gudrun.gd): Ketil of Brynjasmark, of an evening on the bench beside him, from the day both have their hook again; and once, if Long Gudrun was kept, those who
## come to eat of her by Gamli's fire. They live elsewhere, and their own village sleeps while he is here (Folk.AWAKE): so they are borrowed, stood up here by this, and given back. They come and go while he is not
## by to see it; and if he sits there already, Ketil comes out along the jetty from the land, and goes home the same way.

const GUESTS := ["Ketil", "Nanna", "Mundi", "Gunnhild", "Bera"]
const COMES := 18.0
const GOES := 21.6
const TALK := [38.0, 80.0]
static var LAND: Vector2:                 ## from here he comes on foot,
	get: return Gamli.PIER + Vector2(0.0, -32.75)
static var LAST: Vector2:                 ## and here he turns to the bench
	get: return Gamli.PIER + Vector2(-0.35, -1.75)

static var _is := ""              ## "bench", "feast" or "": what goes on
static var _who: Array = []       ## [{q: Folk.Soul, at: Folk.Spot, stands}]
static var _rod: Fisher
static var _boat: Node3D
static var _t := 0.0
static var _next := 14.0
static var _pair := 0
static var _here := 0.0

static func start() -> void:
	_is = ""
	_who = []
	_rod = null
	_boat = null
	_t = 0.0
	_next = 14.0
	_here = 0.0

static func with_him() -> bool: return _is == "bench"
static func feasts() -> bool: return _is == "feast"
## Gamli is to sit by his fire tonight, and not at the water.
static func feast_due() -> bool: return Play.S.fishing.get("feast") == "due" and Gudrun.home()

static func _wants() -> String:
	var t: float = Play.S.day.t
	if t < COMES or t > GOES or not Gudrun.home() or Weather.sheltered() or Gamli.stage() != "done": return ""
	return "feast" if feast_due() or _is == "feast" else "bench" if Gamli._where in ["bench", "ice"] else ""

static func tick(dt: float) -> void:
	_t -= dt
	if _t < 0.0:
		_t = 0.5
		var h: Hero = Main.it.hero
		var d := Vector2(h.p.x - Gamli.PIER.x, h.p.z - (Gamli.PIER.y - 20.0)).length()
		var w := _wants() if d < 150.0 else ""
		var free := w != _is and _unseen(Gamli.FIRE if w == "feast" or _is == "feast" else Gamli.BENCH)
		if free: _comes(w)
		elif w == "bench" and _is == "" and Gamli._where == "bench" and Gamli.sits() and not _seen(LAND): _comes(w, true)
		elif w == "" and _is == "bench" and _who and _rod and not _who[0].has("way") and Gamli._where != "ice": _rod.leaves = true
	if _is == "": return
	for g: Dictionary in _who: _shows(g, dt)
	if _is == "bench": _talk(dt)
	else: _eats(dt)

## He is so far from a place, or so turned from it, that people come and go there unseen.
static func _unseen(p: Vector2) -> bool:
	var h: Hero = Main.it.hero
	var d := Vector2(h.p.x, h.p.z).distance_to(p)
	return d > 55.0 or d > 24.0 and not Gudrun._in_sight(p) or UI.fading != null

## Whether he would see somebody stand up there.
static func _seen(p: Vector2) -> bool:
	var h: Hero = Main.it.hero
	return Vector2(h.p.x, h.p.z).distance_to(p) < 14.0 or Gudrun._in_sight(p)

static func _comes(w: String, on_foot := false) -> void:
	for g: Dictionary in _who: _back(g)
	_who = []
	if _rod: _rod.stop()
	_rod = null
	if _boat: _boat.visible = false
	_is = w
	if w == "": return
	var tang: Folk.Soul = Gamli.him()
	for i in GUESTS.size() if w == "feast" else 1:
		var q: Variant = Folk.by_name(GUESTS[i])
		if q == null or q.v.on or tang == null: continue
		var s: Folk.Spot
		if w == "feast":
			if tang.v.fire.size() < i + 2: continue
			s = tang.v.fire[i + 1]
		elif Gamli._where == "ice": s = Gamli._seat(Gamli.ICE.x, Gamli.ICE.y + Gamli.HOLES[1].y, Gamli.YAW)
		else: s = Gamli._seat(Gamli.BENCH.x - Gamli.BEHIND, Gamli.BENCH.y - Gamli.HIS, Gamli.YAW)
		if Gamli._where == "ice" and w == "bench": q.more.ice = true
		_who.append({"q": q, "at": s, "i": i})
	if w == "bench" and _who:
		var ice := Gamli._where == "ice"
		_rod = Fisher.new(_who[0].q.fig, {"to": Gamli.ICE + Gamli.HOLES[1], "sits": true} if ice else {"to": Gamli.OUT[1], "up": Gamli.HIGH, "shift": Gamli.BEHIND})
		_rod.in_ = 0.0 if on_foot else 1.0
		if on_foot:
			_who[0].way = [LAND, LAST, Vector2(_who[0].at.x, _who[0].at.z)]
			_who[0].v = 0.0
			_who[0].q.x = LAND.x
			_who[0].q.z = LAND.y
			_who[0].q.y = Land.height(LAND.x, LAND.y)
			_who[0].q.yaw = 0.0
	if w == "bench" and Gamli._where == "bench" and not on_foot: _moors()

## He has rowed over: his boat lies on the other side of the jetty.
static func _moors() -> void:
	if _boat == null:
		_boat = Things.it.one("rowboat")
		if _boat == null: return
		Main.it.add_child(_boat)
	_boat.visible = true

static func _back(g: Dictionary) -> void:
	var q: Folk.Soul = g.q
	q.fig.visible = false
	q.stale = true
	q.d = 1e9
	q.solid[1] = -9999.0
	q.post = null
	q.more.erase("rod")
	q.more.erase("ice")
	Supper.bowl(q.fig, false)

static func _shows(g: Dictionary, dt: float) -> void:
	var q: Folk.Soul = g.q
	var h: Hero = Main.it.hero
	if q.v.on: return      # his own village is awake: then he is there
	if g.has("way"): return _walks(g, dt)
	var s: Folk.Spot = g.at
	var eats: bool = _is == "feast"
	var fore := 0.42 if eats and g.i % 2 else 0.0
	q.x = s.x + sin(s.yaw) * fore
	q.z = s.z + cos(s.yaw) * fore
	q.y = Folk._floor(q)
	q.level = q.y
	q.yaw = s.yaw
	q.st = "stay"
	q.spot = s
	q.sits = not eats or g.i % 2 == 0
	q.d = Vector2(h.p.x - q.x, h.p.z - q.z).length()
	var on: float = Gamli.BEHIND * _rod.in_ if _rod and Gamli._where == "bench" else 0.0
	q.solid[0] = q.x + sin(q.yaw) * on
	q.solid[1] = q.z + cos(q.yaw) * on if q.d < 30.0 else -9999.0
	q.solid[3] = q.y + 1.8
	q.solid[4] = q.y - 0.5
	q.fig.visible = q.d < Folk.SEEN
	if not q.fig.visible: return
	var o := {"v": 0.0, "far": q.d > Man.NEAR, "sit": q.sits, "rate": 0.4, "floor": func(_x: float, _z: float) -> float: return q.level}
	if q.talk or q.d < 3.2: o.who = h.p + Vector3(0, 1.5, 0)
	if _rod:
		_rod.tick(dt, o)
	elif not q.sits:
		Supper.bowl(q.fig, true)
		o.clip = "eat"
		o.rate = 0.7
	Man.worker(q, dt, h, o)
	if _rod and _rod.leaves and _rod.in_ <= 0.0:      # up from the bench, and home
		_rod.stop()
		_rod = null
		g.way = [Vector2(s.x, s.z), LAST, LAND]
		g.v = 0.0
		g.home = true
	if _boat and _boat.visible:
		var t: float = Sky3.time
		_boat.global_transform = Transform3D(Basis.from_euler(Vector3(0.012 * sin(t * 0.9), 0.06 + 0.02 * sin(t * 0.31), 0.03 * sin(t * 1.1 + 1.0))), Vector3(Gamli.PIER.x - 2.2, 0.03 * sin(t * 0.8), Gamli.PIER.y - 4.15))

## On foot along the jetty, out or home. Who stands in his way is gone round, or waited for a moment.
static func _walks(g: Dictionary, dt: float) -> void:
	var q: Folk.Soul = g.q
	var h: Hero = Main.it.hero
	var to: Vector2 = g.way[1]
	var me := Vector2(q.x, q.z)
	var his := Vector2(h.p.x, h.p.z) - me
	var way := (to - me).normalized()
	var held := his.length() < 1.3 and his.normalized().dot(way) > 0.4
	g.held = g.get("held", 0.0) + dt if held else 0.0
	g.v = move_toward(g.v, 0.0 if held and g.held < 2.5 else 1.25, dt * 3.0)
	me += way * minf(g.v * dt, me.distance_to(to))
	q.x = me.x
	q.z = me.y
	q.y = maxf(Land.height(q.x, q.z), Things.slab_at(q.x, q.z, q.y + 0.35))
	q.level = lerpf(q.level if absf(q.level - q.y) < 1.0 else q.y, q.y, 1.0 - exp(-10.0 * dt))
	q.st = "walk"
	q.sits = false
	q.yaw = lerp_angle(q.yaw, atan2(way.x, way.y), 1.0 - exp(-6.0 * dt))
	q.d = his.length()
	q.solid[0] = q.x
	q.solid[1] = q.z if q.d < 30.0 else -9999.0
	q.solid[3] = q.y + 1.8
	q.solid[4] = q.y - 0.5
	q.fig.visible = q.d < Folk.SEEN
	if q.fig.visible: Man.worker(q, dt, h, {"v": g.v, "far": q.d > Man.NEAR, "rate": 1.0, "floor": func(_x: float, _z: float) -> float: return q.level})
	if me.distance_to(to) > 0.06: return
	g.way.remove_at(0)
	if g.way.size() > 1: return
	if not g.has("home"): g.erase("way")
	elif not _seen(to): _comes("")
	else: g.way = [to, to + Vector2(0, -0.01)]

## Two and two of their lines belong together: the first of a pair says, the second answers.
static func _talk(dt: float) -> void:
	var L := Text.lines("line.gamli.bench")
	var a := Gamli.him()
	if a == null or _who.is_empty(): return
	var b: Folk.Soul = _who[0].q
	if a.d > 9.0 or not Gamli.sits() or _rod == null or _rod.in_ < 1.0: return
	_next -= dt
	if _next > 0.0 or not UiSays.quiet() or Fish.state() != null and Fish.state().s in ["play", "up"]: return
	_next = randf_range(TALK[0], TALK[1])
	for i: int in [_pair, _pair + 1]:
		var s: String = L[i % L.size()]
		UiSays.say(a if s.begins_with("(gamli)") else b, [Ch1._bare(s)])
	_pair = (_pair + 2) % L.size()

## Whoever comes to the fire that night has a bowl too.
static func _eats(dt: float) -> void:
	var a := Gamli.him()
	if a == null or a.d > 8.0: return
	_here += dt
	if _here > 2.0 and Play.S.fishing.get("feast") == "due":
		Play.S.fishing.feast = "been"
		Play.give("fishSoup", 1)
		UI.note("A bowl of Long Gudrun")
		Play.did("feast:gudrun")
		Play.save()
