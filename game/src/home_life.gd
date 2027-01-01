class_name HomeLife
extends RefCounted
## One of those who live at his home, going about by the villages' errands (src/errand.gd): one of his fellows (src/fellow.gd) or Arnor (src/smith.gd). Where he goes and what he does there is the runner's; here is how he walks,
## takes the last step up to a bench, is shown (Man.worker plays him, as it does a villager), and how he leaves off at once when he is wanted. Who lives here, and what there is to do: src/hird_home.gd, src/home_ground.gd.

const SLIDES := 0.95         ## metres a second for the last step, up to a bench or down on it
const PACE := 1.32
const RUNS := 2.6
const HAILS := 13.0          ## so near he who comes home is looked up at

var id := ""
var n := ""
var i := 0
var f: Fellow = null
var a: Smith = null
var e: Errand.One
var role := "farmer"         ## how he stands with nothing in his hands (Ways.HANDS)
var spot: Errand.Place = null
var st := "stay"             ## out (up from where he sat), go, in (the last step), stay
var t := 0.0
var v := 0.0                 ## how fast he goes, as shown
var load := ""
var tool: Node3D = null
var _tool := ""
var lay := 0.0               ## how high he sits over the ground, against a seat of 0.45
var bed: Variant = null      ## where he lies tonight: {x, y, z, a, hide}
var lies := false
var hide: Node3D = null      ## the hide he has down for want of a bed
var stool: Node3D = null
var rod: Fisher = null
var pair_t := -1.0           ## since when the two of them have been at it
var home_t := 0.0            ## he has seen him come home: how long he looks at him yet
var hailed := false
var words := ""              ## what he is at, for the line under his name
var gone := false            ## wanted elsewhere: with him, or at whoever hunts them
var lent: Node3D = null      ## somebody else's shield, at practice
var shunned: Array[Vector2] = []      ## beds he did not come to tonight
var might := []              ## the errands he may go on and his day's habits, were there company for all of them
var _arms := {}              ## what he bears as a fighter, put by meanwhile
var _bare := false
var _left := 0.0             ## how long he may be on his way yet
var _was_at := Vector2.INF
var _held := 0.0             ## seconds he has got no further
var _lets := 0.0             ## and has waited for one who comes through a door
var _back := false           ## he has been shouldered aside, and steps back to where he was
var _level := 0.0            ## the floor he sits or lies on
var _off := Vector2.ZERO
var _eye := 0.0
var _far := 0.0
# a way of his own, for one who has no Wits
var _way := PackedVector2Array()
var _wi := 0
var _to := Vector2.INF
var _asks := {}

var x: float:
	get: return f.b.p.x if f else a.x
var y: float:
	get: return (_level if sits() or lies else f.b.position.y if f else a.y) + lay
var z: float:
	get: return f.b.p.z if f else a.z
var yaw: float:
	get: return f.b.yaw if f else a.yaw
var fig: Fig:
	get:
		if f: return f.b.fig if is_instance_valid(f.b) else null
		return a.fig if is_instance_valid(a) else null      # (the game is opened anew: he is gone with the old one)
var d: float:
	get: return f.b.d if f else a.d

func here() -> Vector2: return Vector2(x, z)
func alive() -> bool: return is_instance_valid(f.b) and f.mood != "down" if f else is_instance_valid(a)
func talks() -> bool: return bool(f.talk) if f else Play.talk != null and Play.talk.who == n
func sits() -> bool: return (st == "stay" or _back) and spot != null and spot.sit
func on_ground() -> bool: return spot != null and spot.work == "sit_low"

func _moved(p: Vector2) -> void:
	if f:
		f.b.p.x = p.x
		f.b.p.z = p.y
	else:
		a.x = p.x
		a.z = p.y

# ---------------------------------------------------------------- what he is at

## He begins, or begins again: in the middle of something (mid), or from where he stands.
func begins(mid := false) -> void:
	st = "stay"
	_back = false
	t = randf_range(0.5, 6.0)
	if not mid: return
	var s := _next(true)
	if s == null: return
	spot = s
	_moved(Vector2(s.x, s.z))
	if f: f.b.yaw = s.yaw
	else: a.yaw = s.yaw
	_there()
	t *= randf_range(0.2, 1.0)

## What he was at is left at once: his place is free, his hands are empty, his weapon is his again.
func breaks() -> void:
	if e.act and HirdHome.ground: Errand.drop(HirdHome.ground, e)
	if spot and spot.by == e: spot.by = null
	_back = false
	_empty()
	spot = null
	st = "stay"
	t = randf_range(0.3, 2.0)
	v = 0.0
	load = ""
	words = ""
	pair_t = -1.0
	_wake()

func _empty() -> void:
	for it: Variant in [tool, stool, lent]: if is_instance_valid(it): it.queue_free()
	tool = null
	stool = null
	lent = null
	_tool = ""
	if _bare: for w: String in _arms: if is_instance_valid(_arms[w][0]): _arms[w][0].visible = false
	if rod: rod.stop()
	rod = null
	_burns(false)
	if is_instance_valid(fig) and fig.man and fig.man.doing: Doings.end(fig.man)

func _wake() -> void:
	lies = false
	if is_instance_valid(fig): Bedclothes.off(fig)
	if is_instance_valid(hide): hide.queue_free()
	hide = null

## His axe and his shield are put by while he lives here, not thrown away: what he takes up at his work lies in the same hand.
func bares(yes: bool) -> void:
	if f == null or yes == _bare or not is_instance_valid(f.b): return
	_bare = yes
	var F := f.b.fig
	if yes:
		_arms = {}
		for w: String in F.held.keys():
			_arms[w] = [F.held[w], F.held_n[w]]
			(F.held[w] as Node3D).visible = false
			F.held.erase(w)
			F.held_n.erase(w)
		return
	for w: String in F.held.keys(): F.hold(w, null)
	for w: String in _arms:
		F.held[w] = _arms[w][0]
		F.held_n[w] = _arms[w][1]
		(F.held[w] as Node3D).visible = true
	_arms = {}
	_bareheaded()
	_wet = false

func ends() -> void:
	breaks()
	bares(false)
	if f and is_instance_valid(f): f.doing = ""

func _next(mid := false) -> Errand.Place:
	var g := HirdHome.ground
	e.x = x
	e.z = z
	if Errand.asleep(g, e):
		if e.act: Errand.end(g, e)
		return HirdHome.by_night(self)
	bed = null
	shunned.clear()
	var s := Errand.midway(g, e) if mid else Errand.next(g, e)
	return HirdHome.dry(self) if s == null and g.wet else s

func _goes_on() -> void:
	var was := spot
	if spot and spot.by == e and e.act == "": spot.by = null
	var s := _next()
	if s and s.is_ == "one" and HirdHome.in_door(Vector2(s.x, s.z)):      # a word with one who stands by a door is not had in the doorway
		Errand.end(HirdHome.ground, e)
		s = null
	if s == null: s = HirdHome.aside(self)
	if s == null:
		t = randf_range(3.0, 8.0)
		return
	if s == was and e.act == "":      # he sleeps on, or keeps dry
		s.by = e
		t = s.more.get("t", 20.0)
		return
	sets_out(s, was)

func sets_out(s: Errand.Place, was: Errand.Place) -> void:
	var rises := lies
	_wake()
	_empty()
	pair_t = -1.0
	spot = s
	_left = 14.0 + here().distance_to(Vector2(s.x, s.z)) / 0.55
	_way.clear()
	_to = Vector2.INF
	_held = 0.0
	st = "go"
	if was and was != s and (was.sit or was.from != Vector2.INF or rises):
		_off = _before(was)
		if here().distance_to(_off) < 1.7: st = "out"
	if was == s: st = "in"
	if st == "go" and not HirdHome.ground.net.is_free(x, z):      # something stands where he does since a moment ago: off it first, there is no way out of a square that is taken
		var to := _free_by(here(), 2.0)
		if to != Vector2.INF:
			_off = to
			st = "out"
	load = Acts.carries(e.load if e.load else e.hold) if e.act else str(s.more.get("load", ""))

## The nearest free ground on this side of every wall; Vector2.INF if there is none so near. One who stood by his house outside was led off through its wall, for the floor within was nearer than the yard.
static func _free_by(at: Vector2, r: float) -> Vector2:
	var net: Net = HirdHome.ground.net
	var high := maxf(Land.height(at.x, at.y), Build.deck(at.x, at.y, Land.height(at.x, at.y) + HomeGround.STEP))
	var walls := Things.walls_in(Rect2(at, Vector2.ZERO).grow(r)).filter(func(w: Array) -> bool: return w[5] > high + HomeGround.STEP_UP and w[6] < high + 1.5)
	var best := Vector2.INF
	var least := r
	var n := ceili(r / 0.25)
	for j in range(-n, n + 1): for i in range(-n, n + 1):
		var k := net.at(at.x + i * 0.25, at.y + j * 0.25)
		if k < 0 or net.free[k] == 0: continue
		var to := net.place(k)
		var off := at.distance_to(to)
		if off >= least or walls.any(func(w: Array) -> bool: return Geometry2D.segment_intersects_segment(at, to, Vector2(w[0], w[1]), Vector2(w[2], w[3])) != null): continue
		least = off
		best = to
	return best

## Where he stands before he sits down there.
func _before(s: Errand.Place) -> Vector2:
	if s.from != Vector2.INF:
		if HirdHome.ground.net.is_free(s.from.x, s.from.y): return s.from
		var o := _free_by(s.from, 0.8)      # what stands there is larger than the ways knew (Net.feel)
		return o if o != Vector2.INF else s.from
	if not s.sit or s.work == "sit_low":
		if not HirdHome.ground.net.is_free(s.x, s.z):      # a post by a door was laid where a bench stands, and he stood against it a hand's breadth from his place: the post is moved off it
			var to := _free_by(Vector2(s.x, s.z), 1.2)
			if to != Vector2.INF and to.distance_to(Vector2(s.x, s.z)) > 0.3:
				s.x = to.x
				s.z = to.y
		return Vector2(s.x, s.z)
	var k := HirdHome.ground.net.near(s.x + sin(s.yaw) * 0.6, s.z + cos(s.yaw) * 0.6, 0.9)
	return HirdHome.ground.net.place(k) if k >= 0 else Vector2(s.x, s.z)

## He is where his step is done.
func _there() -> void:
	st = "stay"
	v = 0.0
	if _back:
		_back = false
		return
	var under := _before(spot)
	_level = maxf(Land.height(under.x, under.y), Build.deck(under.x, under.y, Land.height(under.x, under.y) + HomeGround.STEP))
	load = str(spot.more.get("load", "")) if e.act == "" and not spot.sit else ""      # (where he sits by the fire he puts his torch out)
	t = randf_range(8.0, 20.0)
	if e.act:
		e.x = x
		e.z = z
		e.yaw = spot.yaw
		Errand.arrives(HirdHome.ground, e)
		t = e.stay
	elif spot.more.has("t"): t = spot.more.t
	if spot.bed != null: _ondown()
	var w := Acts.held(e.does, e.tool) if e.act else ""
	if w:
		_tool = w
		tool = Fig.thing(w)
		if tool: fig.place("R").add_child(tool)
	if spot.more.get("stool"):
		stool = Main.it.things.one("stool")
		Main.it.add_child(stool)
		stool.position = Vector3(spot.x, _level, spot.z)
	HirdHome.at_it(self)

func _ondown() -> void:
	lies = true
	if a and id == HirdHome.ARNOR: Fig.lend("arnor", "people", "lie")      # he had never learnt to lie: he stood in his bed, one leg before the other
	if not spot.bed.get("hide"): return
	hide = Main.it.things.one("iHide_2")
	Main.it.add_child(hide)
	var T: Transform3D = spot.bed.lie
	hide.transform = Transform3D(Basis(T.basis.x, T.basis.z, -T.basis.y), T.origin + T.basis.z * 0.02)

# ---------------------------------------------------------------- how he goes: [how fast, which way, how quickly he turns], as his Foe asks it

func steps(dt: float) -> Array:
	home_t -= dt
	if pair_t >= 0.0 and e.mate: pair_t += dt
	if talks():
		v = 0.0
		if lies: rises()
		return [0.0, yaw if sits() else _to_him(), 5.0]
	match st:
		"out":
			if _slides(_off, dt): st = "go"
			return [0.0, atan2(_off.x - x, _off.y - z) if v > 0.0 else yaw, 7.0]
		"go":
			_left -= dt
			_held += dt
			if here().distance_to(_was_at) > 0.4:
				_was_at = here()
				_held = 0.0
			if not HirdHome.door_taken(self): _lets = 0.0
			elif _lets < 3.0:
				_lets += dt
				_held = 0.0
				v = 0.0
				return [0.0, yaw, 3.0]
			if a and _held <= 4.0 and HirdHome.held_by_door(self):
				v = 0.0
				return [0.0, yaw, 3.0]
			var to := _before(spot)
			var m := f.walk(to, _pace(), dt, 0.3) if f else _walks(to, _pace(), dt)
			if here().distance_to(to) < 0.34: st = "in"
			elif f and f._short and f._way.size() and f._i >= f._way.size(): _no_way()
			elif _left < 0.0 or _held > 4.0: _gives_up()      # the others sit so close that there is no way through, or his man stands in it: then something else
			v = m[0]
			return m
		"in":
			var to := HirdHome.place_of(self) if _back else Vector2(spot.x, spot.z)
			if _back and here().distance_to(to) > 2.5:
				_back = false
				st = "go"
			var way := yaw if here().distance_to(to) < 0.12 else atan2(to.x - x, to.y - z)
			if _slides(to, dt): _there()
			return [0.0, way if st == "in" else spot.yaw, 7.0]
	return _stays(dt)

func _pace() -> float: return RUNS if e.runs else PACE * (e.gait if e.act else 1.0) * (0.92 + 0.16 * fposmod(i * 0.618, 1.0))

func _slides(to: Vector2, dt: float) -> bool:
	v = SLIDES
	_moved(here().move_toward(to, SLIDES * dt))
	return here().distance_to(to) < 0.03

func _to_him() -> float:
	var h: Hero = Main.it.hero
	return atan2(h.p.x - x, h.p.z - z)

func _no_way() -> void:
	if HirdHome.ground.net.is_free(x, z): HirdHome.closed(spot, self)
	_gives_up()

var _cannot := {}      ## kind and place: how often he gave it up with something in the way

func _gives_up() -> void:
	var barred := _held > 4.0
	if spot and barred:
		var k := "%s %.1f %.1f" % [spot.is_, spot.x, spot.z]
		HirdHome.missed[k] = HirdHome.missed.get(k, 0) + 1
		_cannot[k] = _cannot.get(k, 0) + 1
		if _cannot[k] > 2: HirdHome.closed(spot, self)      # something the ways do not know of stands between: Arnor tried for one spot in the meadow for half a day
	if spot and spot.bed != null:      # another place to lie, then
		shunned.append(Vector2(spot.bed.x, spot.bed.z))
		bed = null
	var was := spot
	Errand.end(HirdHome.ground, e)
	if spot and spot.by == e: spot.by = null
	spot = null
	st = "stay"
	t = 1.0
	v = 0.0
	var o := HirdHome.aside(self, was) if barred or HirdHome.in_door(here()) else null      # somebody stands before the place, or he himself in a doorway: a few steps off, and then he thinks again (he chose the same seat again at once and stood behind the other)
	if o: sets_out(o, null)

func _stays(dt: float) -> Array:
	v = 0.0
	t -= dt
	if spot == null:
		if t < 0.0 and HirdHome.may_choose(): _goes_on()
		return [0.0, yaw, 3.0]
	# whoever has been shouldered aside comes back to his place
	var at := HirdHome.place_of(self)
	var off := here().distance_to(at)
	if off > 0.03 and Vector2(Main.it.hero.p.x, Main.it.hero.p.z).distance_to(at) > 0.9:
		if off > 0.3:
			_back = true
			st = "in"
			return [0.0, atan2(at.x - x, at.y - z), 7.0]
		_moved(here().move_toward(at, 0.7 * dt))
	if pair_t >= 0.0 and e.mate == null:      # the other one has gone
		pair_t = -1.0
		t = minf(t, 1.0)
	if e.now >= 0.0:
		t = e.now
		e.now = -1.0
	if lies and not Errand.asleep(HirdHome.ground, e): t = minf(t, randf_range(0.0, 9.0))      # it is morning
	if e.act and t > 15.0 and Errand.asleep(HirdHome.ground, e): t = randf_range(4.0, 15.0)      # late: a last move, and to bed
	if t < 0.0 and e.act and Errand.waits(e): t = 1.0
	if t < 0.0 and HirdHome.may_choose(): _goes_on()
	var way := spot.yaw if spot and st == "stay" else yaw
	if st == "stay" and home_t > 0.0 and not sits() and not lies and shown() == "": way = _to_him()
	return [0.0, way, 4.0]

## Up from his bed, to him who speaks with him.
func rises() -> void:
	var was := spot
	_wake()
	if was: _moved(_before(was))
	if was and was.by == e: was.by = null
	spot = null
	t = 6.0

## Along the ways, for one who has no Wits.
var _round := 0.0      ## he goes round the hero for so long yet, on that side
var _side := 1.0

func _walks(to: Vector2, speed: float, dt: float) -> Array:
	var net := HirdHome.ground.net
	if _to != to:
		_to = to
		_way.clear()
		_asks = net.ask(here(), to)
	if not _asks.is_empty():
		if not net.had(_asks): return [0.0, yaw, 3.0]
		_way = net.drawn(_asks)
		_asks = {}
		_wi = net.begins(_way, here())
		if _way.is_empty():
			_no_way()
			return [0.0, yaw, 3.0]
	while _wi < _way.size() and net.passed(_way, _wi, here()): _wi += 1
	var next := _way[_wi] if _wi < _way.size() else to
	var way := atan2(next.x - x, next.y - z)
	var h: Hero = Main.it.hero
	var him := Vector2(h.p.x - x, h.p.z - z)
	_round -= dt
	if him.length() < 0.9 and him.normalized().dot(Vector2(sin(way), cos(way))) > 0.5 and _round < 0.0:      # he lets him by; and goes round him if he only stands there
		if _held < 1.2: return [0.0, way, 5.0]
		_round = 2.5
		_side = 1.0 if angle_difference(atan2(him.x, him.y), way) > 0.0 else -1.0
		if not net.is_free(x + sin(way + _side * 1.4) * 0.7, z + cos(way + _side * 1.4) * 0.7): _side = -_side
	if _round > 0.0 and him.length() < 1.15 and him.normalized().dot(Vector2(sin(way), cos(way))) > -0.1:
		var by := atan2(him.x, him.y) + _side * (1.5 if him.length() > 0.8 else 2.0)
		if net.is_free(x + sin(by) * 0.35, z + cos(by) * 0.35): way = by
	var off := absf(angle_difference(yaw, way))
	speed *= 0.25 if off > 1.2 else 0.65 if off > 0.6 else 1.0
	_moved(here() + Vector2(sin(yaw), cos(yaw)) * speed * dt)
	return [speed, way, 7.0]

# ---------------------------------------------------------------- how he is shown

## What his hands are at, by the name Man.worker knows it by.
func shown() -> String:
	if st != "stay" or spot == null: return "spin" if st == "go" and e.hold == "spindle" and v < 1.25 else ""
	if e.act == "": return "doze" if spot.more.get("doze") and sits() and not on_ground() else ""
	var w := e.does
	if e.mate and e.act in HirdHome.PAIRS: w = HirdHome.PAIRS[e.act][0 if i < e.mate.who.i else 1]
	elif e.act in HirdHome.PAIRS: w = ""      # he waits for the other one
	if w in ["take_up", "set_down"] and Acts.lays(e.what) == "": return ""
	w = Acts.plays(w)
	return HomeHabits.LOW.get(w, w) if on_ground() else w

func shows(dt: float, h: Hero) -> void:
	bares(true)
	var on: bool = sits()
	lay = move_toward(lay, spot.high - 0.45 if on else 0.0, dt * 0.8)
	if f: f.sits = on or lies
	else: a.sits = on or lies
	words = HirdHome.said_of(self)
	if f: f.doing = words
	_hoods(dt)
	_burns(load == "torch" and d < Watch.NEAR and not lies)
	if lies: return _in_bed(dt)
	var o := _asked(dt, h, on)
	if spot and st == "stay" and spot.more.has("to"):
		if rod == null: rod = Fisher.new(fig, spot.more)
		rod.tick(dt, o)
	Man.worker(self, dt, h, o)

## Out in the rain he draws a hood up, as the villages' people do (Folk._hood), and lets it down when it is over. Every fourth does not mind.
var _wet := false           ## whether he has taken notice of the weather there is,
var _up := false            ## and has it up
func _hoods(dt: float) -> void:
	var wet: bool = HirdHome.ground != null and HirdHome.ground.wet
	if wet == _wet or d > 60.0 or wet and st == "stay" and (spot == null or not spot.open) or randf() > dt * 0.5: return
	_wet = wet
	var F := fig
	if wet and i % 4 < 3 and not F.parts.has("ironCap") and not F.held.has("head") and F.parts.keys().any(func(n: String) -> bool: return n.begins_with("head_") and n.ends_with("_hair") and F.parts[n].visible):
		_up = true
		Folk.hooded(F, true, ["walnut", "moss", "slate", "woad", "soot"][i % 5])
	elif not wet: _bareheaded()

func _bareheaded() -> void:
	if _up and is_instance_valid(fig): Folk.hooded(fig, false)
	_up = false

## The torch of whoever is awake at night, as the town's watch has it (src/watch.gd).
var _flame: Array = []      ## [the flame, its light]
func _burns(on: bool) -> void:
	if on == _flame.is_empty():
		if on:
			var n := Flame.make(0.36, true)
			fig.add_child(n)
			n.position = Ways.burns_at()
			_flame = [n, Lights.source(Vector3(x, 1.8, z), 2.0, 13.0, Lights.FIRE, 0.0)]
		else:
			if is_instance_valid(_flame[0]): _flame[0].queue_free()
			Lights.drop(_flame[1])
			_flame = []
	if on: _flame[1].at = _flame[0].global_position + Vector3(0, 0.3, 0)

func _asked(dt: float, h: Hero, on: bool) -> Dictionary:
	var o := {"v": v, "far": d > Man.NEAR, "sit": on, "rate": 0.35, "load": load, "floor": f.b._floor() if f else _floor()}
	if on and on_ground(): o.clip = "sit_ground"
	if load and st == "stay": o.held = true
	var him := h.p + Vector3(0, 1.62, 0)
	if talks():
		o.who = him
		o.talk = "says"
		return o
	var does := shown()
	var mate: HomeLife = e.mate.who if e.mate else null
	o.work = does
	if spot and st == "stay":
		o.up = spot.up
		if does == "bellows": o.use = Folk._no_bellows()
		if e.act: o.what = Acts.lays(e.what)
		if e.act and e.does in Acts.CLIP: o.clip = e.does
		if does == "split" and d < 40.0: o.hit = _splits
		if does in ["forge_iron", "knock"] and d < 40.0: o.hit = _beats
	if mate and mate.st == "stay" and st == "stay":
		if e.act in HirdHome.PAIRS:
			o["with"] = mate.fig
			if e.act == "h_spar":
				o.work = ""
				o.who = _face(mate)
				o.asks = HirdHome.spars.bind(self, mate)
			return o
		if not does in Acts.GOES_ON: o.work = ""
		o.who = _face(mate)
		o.talk = "says" if (HomeTalk.who == self if HomeTalk.between(self, mate) else int(Play.now / 5.0) % 2 == (0 if i < mate.i else 1)) else "hears"
		return o
	if home_t > 0.0:      # their man is home: a look up from whatever it is, and a nod
		o.who = him
		var u := HirdHome.LOOKS - home_t
		o.asks = func(m: Man) -> void: m.nod += 0.24 * sin(PI * clampf((u - 0.7) / 0.7, 0.0, 1.0))
		return o
	_eye -= dt
	if d < 6.0 and absf(wrapf(_to_him() - yaw, -PI, PI)) < 1.8:
		if _eye < (-8.0 if does else -4.0): _eye = 2.2 + randf() * 2.0
		if _eye > 0.0: o.who = him
	if not o.has("who"):
		var other := HomeTalk.other(self)
		if other: o.who = _face(other)
		elif spot and st == "stay" and spot.more.has("look"): o.who = spot.more.look
	return o

static func _face(l: HomeLife) -> Vector3: return Vector3(l.x, l.y + (1.62 if not l.sits() else 0.85 if l.on_ground() else 1.18), l.z)

func _floor() -> Callable:
	var level: float = _level if sits() else a.y
	return func(_x: float, _z: float) -> float: return level

func _splits() -> void:
	Bits.burst("chip", Vector3(x + sin(yaw) * 0.85, y + 0.62, z + cos(yaw) * 0.85), 5)
	if d < 26.0: Snd.at("chop", Vector3(x, y + 0.6, z), 0.35)

func _beats(_part := "") -> void:
	if d < 26.0: Snd.at("anvil" if e.does == "forge_iron" else "tap", Vector3(x, y + 0.8, z), 0.30)

## On his back in it, as his man lies in his own (Rest.laid), or on a hide by the fire.
func _in_bed(dt: float) -> void:
	var b: Dictionary = spot.bed
	var m := Man.of(fig)
	m.ask()
	m.empties()
	var made := false
	if b.get("hide"):      # along the ground, as it slopes: on the level one leg stood in the air
		var T: Transform3D = b.lie
		var turn := T.basis.get_euler()
		m.p = T * Vector3(0, -0.9, 0.13)
		m.tilt = turn.x
		m.yaw = turn.y
		m.roll = turn.z
	else:
		var on := Bedclothes.place(b, b.a, Rest.high(b))
		m.p = on.p
		m.yaw = b.a
		m.tilt = on.tilt
		made = on.made
	m.clip = "lie"
	m.reach_r = Hero.LIE.R
	m.reach_l = Hero.LIE.L
	m.rate = 0.5
	m.rigid = true
	m.tick(dt)
	Bedclothes.over(fig, b, dt, made)
