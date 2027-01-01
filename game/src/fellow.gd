class_name Fellow
extends Wits
## One of his fellows in the world (docs/raid-3d.md, "The fellows"): he follows a little to the side, out of doorways and out of the eye's way, fights whoever fights them, does what he is told (G: with me,
## hold, at them, the door, carry, the ship, the wall: src/fellow_wall.gd), and when he falls he lies there until somebody helps him up. Who he is: src/hird.gd.

## Where each walks, seen along the way his man looks: to the right, and behind. Never straight behind: there the eye is.
const BESIDE := [[2.0, 0.2], [-2.0, 0.2], [3.1, -0.9], [-3.1, -0.9], [2.7, 1.7], [-2.7, 1.7], [4.3, 0.5], [-4.3, 0.5], [4.0, 2.4], [-4.0, 2.4], [5.4, -0.5], [-5.4, -0.5]]
const ORDERS := ["with", "hold", "charge", "door", "carry", "ship", "wall"]      ## and "home": about his own things at his man's home (src/hird_home.gd)
const HELP := 1.5                 ## seconds to get one on his feet
const RAM := [[0.62, 1.05], [-0.62, 1.05], [0.62, 2.45], [-0.62, 2.45]]      ## where the four at the log stand: aside, and out from the gate
## How each fights, by what he is good at (waters.json, "good").
const KIND := {"shield": "sword", "axe": "axeman", "bow": "archer", "spear": "spearman", "sword": "sword", "wall": "axeman", "row": "axeman", "steer": "spearman", "cook": "farmer", "carry": "farmer", "quiet": "sword", "torch": "axeman"}

static var crew: Array = []       ## all of them who came along, those who lie too
static var order := {"k": "with"}
static var _ram := {}             ## the log: {b: the gate, t, node, at: 0 to 1 how far it is drawn back}

var id := ""
var name_ := ""
var i := 0
var mood := "well"                ## well, down
var job: Variant = null           ## the great thing he is after or has in his arms
var _look := 0.0
var _step := 0.0
var _way_in := 0.0
var _doubt := 0.0
var _doorway := false             ## he stands in one, and will not stay there
var _helps: Variant = null
var _help := 0.0
var _safe := 0.0
# what a talk asks of whoever he talks with (Play.converse, src/view.gd)
var n := ""
var talk := 0
var d: float:                     ## from him, for whoever talks with him (Play.talk)
	get: return b.d if b and is_instance_valid(b) else 99.0
var sits := false
var doing := ""                   ## what he is at, at home (src/ui/names.gd)
var x: float:
	get: return b.p.x if is_instance_valid(b) else 0.0
var y: float:
	get: return b.p.y if is_instance_valid(b) else 0.0
var z: float:
	get: return b.p.z if is_instance_valid(b) else 0.0

static func start() -> void:
	crew = []
	order = {"k": "with"}
	_ram = {}
	mate = null
	FellowWall.start()

## The words he can give now.
static func words() -> Array:
	if Hird.can_call(): return ["ashore"]
	if HirdHome.on(): return ["with", "home"]
	return ORDERS.filter(func(k: String) -> bool: return k != "wall" or FellowWall.may())

## Fellow number i, as himself: id out of waters.json, or anybody at all ("" with a kind).
static func come(id_: String, x: float, z: float, o := {}) -> Fellow:
	var q := Hird.about(id_)
	var kind: String = o.get("kind", KIND.get(q.get("good", ""), "axeman"))
	var n := crew.size()
	var b := Beasts.make(kind, x, z, {"once": true, "keep": true, "team": 1, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[x, z]], "look": looks(q, kind, Hird.number(id_) if id_ != "" else n)})
	b.K = b.K.merged({"hp": maxf(70.0, b.K.hp * 1.15), "n": q.get("name", b.K.n)}, true)
	b.hp = b.K.hp
	b.most = b.K.hp
	b.rng.seed = randi()
	b.st = "graze"
	var m := Fellow.new(b)
	m.id = id_
	m.i = n
	m.n = q.get("name", "")
	m.name_ = m.n
	crew.append(m)
	if id_ != "": Hird.bodies[id_] = b
	return m

## What kind of fighter he is when the crew is armed so: each as he is, or all alike (the raids' board).
static func kind_of(q: Dictionary, kit: String, n: int) -> String:
	match kit:
		"shields": return ["axeman", "sword"][n % 2]
		"spears": return "spearman"
		"bows": return "archer"
	return KIND.get(q.get("good", ""), "axeman")

const HEAD := {"sven": "m4", "eskil": "m2", "dunstan": "m1", "vagn": "m3", "signe": "f1", "gro": "f2", "wilfred": "m1", "tola": "f2", "stig": "m3", "hrafn": "m2", "hervor": "f1", "skuli": "m1"}

## They bear the shield he has chosen for his own (Robin, 2026-12-29: "It needs to be easier to see which hirdmen are with you").
static func board() -> String: return "paint_" + str(Play.S.get("paint", "whirl"))

## In his own clothes (Garb, Earl), all of one colour, better ones the more raids he has come home from.
static func looks(q: Dictionary, kind: String, n: int) -> Dictionary:
	var been: int = int(Play.S.get("hird", {}).get(q.get("id", ""), {}).get("raids", 0))
	var L := Garb.look("fellow" if been < 2 else "fellow2" if been < 5 else "fellow3", n, "head_" + HEAD[q.id] if HEAD.has(q.get("id", "")) else "")
	L.arms = Foes.MEN[kind].arms.duplicate()
	if L.arms.has("arm"): L.arms.arm = board()
	for k: String in L.tint: if L.tint[k] == Garb.colour("weld"): L.tint[k] = Color("dfb045").lightened(0.12) if n % 3 == 0 else Color("dfb045").darkened(0.07 * (n % 3 - 1))      # one colour, not one vat; clearer than a farmer's brown and green
	if q.get("woman", false):
		var head: String = "head_" + HEAD.get(q.get("id", ""), "f1")
		var hair: bool = L.wear.any(func(w: String) -> bool: return w.begins_with("head_") and w.ends_with("_hair"))
		L.wear = L.wear.filter(func(w: String) -> bool: return not w.begins_with("head_") and w != "arms") + [head, "armsF"] + ([head + "_hair"] if hair else [])
		L.tall = 0.95
	return L

static func standing() -> Array: return crew.filter(func(f: Fellow) -> bool: return f.mood != "down")

# ---------------------------------------------------------------- told what to do

## Back from his own things: what he put away is in his hands again.
static func _armed_again() -> void:
	for f: Fellow in crew: if is_instance_valid(f.b): RaidMen.bare(f.b, false)

static var _asked: Array = [null]      ## the raid (its great things) in which one of them has asked whether they shall carry

## Something heavy lies there, all is quiet and none of them has a word about it: one asks, once a raid, until he has given that word a first time.
## Carrying alone he was twice as long in Havrestad, and nothing but the fifth sign under G told him of it (Wayne, QA).
static func _would_carry() -> void:
	if is_same(_asked[0], RaidLoot.great) or RaidLoot.ship == null or Play.S.seen.has("carry") or not order.k in ["with", "hold"]: return
	var h: Hero = Main.it.hero
	var by := standing().filter(func(f: Fellow) -> bool: return f.foe == null and f.b.d < 12.0)
	if by.is_empty() or not RaidLoot.great.any(func(g: Dictionary) -> bool: return not g.stowed and not g.get("ash", false) and (g.by == null or g.by is String) and Vector2(g.at.x - h.p.x, g.at.z - h.p.z).length() < 5.0): return
	_asked[0] = RaidLoot.great
	says("ask", {}, by[0])
	UI.keys([["G", "a word to them"], [str(ORDERS.find("carry") + 1), "carry"]], 9.0)

static func tell(k: String) -> void:
	var h: Hero = Main.it.hero
	if k == "carry": Play.S.seen.carry = 1
	if k == "ashore": return Hird.call_ashore()
	if k == "home":
		order = {"k": "home"}
		return says("home")
	order = {"k": k, "at": Vector2(h.p.x, h.p.z), "yaw": h.yaw}
	if k == "door":
		var best: Variant = null
		var m := 40.0
		for b: Dictionary in WaysIn.bars:      # the one he looks at, else the nearest
			var e := Vector2(b.x - h.p.x, b.z - h.p.z)
			var s := e.length() * (0.5 if absf(angle_difference(Main.it.view.yaw, atan2(e.x, e.y))) < 0.5 else 1.0)
			if s < m:
				m = s
				best = b
		if best == null: order = {"k": "with"}
		else: order.b = best
	if order.k != "home": _armed_again()
	if k == "wall": FellowWall.form()
	_drop_ram()
	Snd.at("shout_order", h.p + Vector3(0, 1.6, 0), 0.5 if Fight.sneaking() else 1.0)
	if not Fight.sneaking():
		Raid.noise(h.p, "shout", null)
		var by := standing()
		if by.size(): Play.later(0.45, func() -> void: Snd.at("shout_charge" if k == "charge" else "shout_crew", (by[0].b.p if is_instance_valid(by[0].b) else h.p) + Vector3(0, 1.6, 0), 0.9))
	for f: Fellow in crew:
		if f.job != null and k != "carry": f._put_down()
	var line: String = {"with": "follow", "hold": "stay", "charge": "attack", "door": "gate", "carry": "carry", "ship": "back", "wall": "wall"}[k]
	if Fight.sneaking() and k == "with": line = "quiet"
	says(line)

## One of them answers, in Lorne, LD's words.
static func says(what: String, slots := {}, who: Fellow = null) -> void:
	var L := Text.lines("line.hird." + what, slots).filter(func(s: String) -> bool: return not s.begins_with("(") or what in ["carry", "wall"])
	var near := standing()
	if who == null and near.size(): who = near[randi() % near.size()]
	if L.is_empty() or who == null: return
	var s: String = L[randi() % L.size()]
	UiRaidHud.call_out(who.b, s.substr(s.find(")") + 2) if s.begins_with("(") else s, true)

# ---------------------------------------------------------------- whom he fights

func fell() -> void:
	super()
	mood = "down"
	_leap = {}
	_put_down()
	says("down", {}, self)
	Snd.at("shout_pain", b.p + Vector3(0, 0.6, 0), 1.0)

func gone() -> void:
	super()
	crew.erase(self)
	_put_down()

## On his feet again, sore.
func rises() -> void:
	if mood != "down": return
	mood = "well"
	b.hp = b.most * 0.45
	b.st = "graze"
	b.t = 1.0
	b.one = {}
	b.gone = 0.0
	b.push = Vector3.ZERO
	b.fire = 0.0
	Beasts.dress(b)
	if not all.has(self): all.append(self)
	says("up", {}, self)

func think(dt: float) -> Array:
	if not _leap.is_empty(): return _leaps(dt)
	_eye(dt)
	var at_home := HirdHome.goes_on(self)
	if at_home and HirdHome.settled(self): return HirdHome.plan(self, dt)
	if not at_home: _out_of_the_way(dt)
	if mood != "down" and (foe == null or b.st != "wind" and b.st != "strike"):
		var m: Variant = _gives_way()
		if m != null:
			_gave = true
			_keep_apart(dt)
			return m
	if _gave:
		_gave = false
		b.side = 0.0
	return super(dt)

# ---------------------------------------------------------------- over the low place after him, one at a time (mine: who has heard of the gap at the back goes there with his men, and they stood without)

const LEAPS := 0.80               ## seconds over it
var _across := false
var _low := {}                    ## the low place he makes for: {a: this side, b: the other, to, left}
var _leap := {}                   ## he is over it just now: {a, b, t}
var _path: Body.Pose

func walk(to: Vector2, speed: float, dt: float, near := 0.5) -> Array:
	if not _low.is_empty():
		_low.left -= dt
		if _low.left < 0.0 or _low.to.distance_to(to) > 8.0: _low = {}
		else:
			var off: float = here().distance_to(_low.a)
			if off > (1.8 if _low.has("there") else 0.9): return super(_low.a, maxf(speed, 1.8), dt, 0.3)
			_low.there = true      # by it, though the next man shoulders him a little aside
			var yaw := atan2(_low.b.x - b.p.x, _low.b.y - b.p.z)
			if crew.any(func(f: Fellow) -> bool: return not f._leap.is_empty()) or absf(angle_difference(b.yaw, yaw)) > 0.4: return [0.02, yaw, 9.0]      # (nought would say that he is there)
			_leap = {"a": here(), "b": _low.b, "t": 0.0, "yaw": yaw}
			_low = {}
			return [0.02, yaw, 9.0]
	var m := super(to, speed, dt, near)
	if _short and job == null and mate == null and RaidWall.lows.size(): _low = _by_low(to)
	return m

## The low place that lies between him and where he wants to be; {} if none does.
func _by_low(to: Vector2) -> Dictionary:
	var mine: int = net.part(net.beside(b.p.x, b.p.z))
	var there: int = net.part(net.beside(to.x, to.y))
	for l: Dictionary in RaidWall.lows:
		if l.a.distance_to(here()) > 160.0: continue
		var pa: int = net.part(net.beside(l.a.x, l.a.y, 1.0))
		var pb: int = net.part(net.beside(l.b.x, l.b.y, 1.0))
		if pa == mine and pb == there: return {"a": l.a, "b": l.b, "to": to, "left": 40.0}
		if pb == mine and pa == there: return {"a": l.b, "b": l.a, "to": to, "left": 40.0}
	return {}

func _leaps(dt: float) -> Array:
	_leap.t = minf(1.0, _leap.t + dt / LEAPS)
	var at: Vector2 = _leap.a.lerp(_leap.b, _leap.t)
	b.p.x = at.x
	b.p.z = at.y
	var yaw: float = _leap.yaw
	if _leap.t >= 1.0:
		_leap = {}
		Raid.noise(b.p, "bent" if Fight.sneaking() else "walk", self)
	return [0.0, yaw, 9.0]

func _high(x: float, z: float) -> float:
	var u: float = _leap.t
	return lerpf(Land.height(_leap.a.x, _leap.a.y), Land.height(_leap.b.x, _leap.b.y), u) + 4.0 * u * (1.0 - u) * 0.95

func floor_at(p: Vector3) -> float: return super(p) if _leap.is_empty() else _high(p.x, p.z)
func under(x: float, z: float) -> float: return super(x, z) if _leap.is_empty() else _high(x, z)

# ---------------------------------------------------------------- never in his man's way (Angus, GD, 2026-12-29: nothing is worse than being held by one's own men)

const SMALL := 34.0               ## square metres: into a house so small nobody follows him, they wait before it
const YIELDS := 4.6               ## metres a second: so quickly they are out of his way

static var _was := Vector2.INF
static var _goes := Vector2.ZERO  ## how their man goes, metres a second
static var _hut := {}             ## the small house he is in, or makes for: {room, x, z, a: its door}
static var _ask_hut := 0.0
var _gave := false

static func _where_he_goes(dt: float) -> void:
	var h: Hero = Main.it.hero
	var at := Vector2(h.p.x, h.p.z)
	if dt > 0.0 and _was != Vector2.INF:
		var v := (at - _was) / dt
		_goes = _goes.lerp(v if v.length() < 14.0 else Vector2.ZERO, minf(1.0, dt * 18.0))
	if _goes.length() < 0.8 and h.speed > 0.4: _goes = Vector2(sin(h.yaw), cos(h.yaw)) * h.speed      # he would go, and something holds him
	_was = at
	var r: Variant = Houses.room_at(at.x, at.y)
	if r == null or roomy(r):
		_ask_hut -= dt
		if _ask_hut > 0.0: return
		_ask_hut = 0.15
		_hut = {}
		if _goes.length() < 0.6: return
		var u := _goes.normalized()
		for d: Village.Door in Village.doors:      # he makes for the door of one: they stop here already
			var e := Vector2(d.x, d.z) - at
			if e.length_squared() > 20.0 or e.dot(u) < 0.0 or absf(e.dot(Vector2(u.y, -u.x))) > 1.1 or e.dot(Vector2(sin(d.a), cos(d.a))) > -0.2: continue
			r = Houses.room_at(d.x - sin(d.a) * 0.9, d.z - cos(d.a) * 0.9)
			if r != null and not roomy(r): _hut = {"room": r, "x": d.x, "z": d.z, "a": d.a}
	elif _hut.is_empty() or not is_same(_hut.room, r):
		_hut = {}
		for d: Village.Door in Village.doors:
			if Vector2(d.x - at.x, d.z - at.y).length() < 9.0 and is_same(Houses.room_at(d.x - sin(d.a) * 0.9, d.z - cos(d.a) * 0.9), r): _hut = {"room": r, "x": d.x, "z": d.z, "a": d.a}

## A house where men have room beside each other. A bowed longhouse is several rooms that run into each other, each no larger than a hut.
static var _last_room := {}
static var _last_roomy := false
static func roomy(r: Dictionary) -> bool:
	if is_same(_last_room, r): return _last_roomy
	var m2 := 0.0
	for q: Dictionary in Houses.rooms:
		if q.ridge == r.ridge and q.get("a", 0.0) == r.get("a", 0.0) and Houses.out_of(q, (q.x0 + q.x1) / 2.0, (q.z0 + q.z1) / 2.0).distance_to(Houses.out_of(r, (r.x0 + r.x1) / 2.0, (r.z0 + r.z1) / 2.0)) < 9.0: m2 += (q.x1 - q.x0) * (q.z1 - q.z0)
	_last_room = r
	_last_roomy = m2 > SMALL
	return _last_roomy

## He comes this way: aside, to where there is room; in a doorway, out of it the way he is going. null: nobody comes.
func _gives_way() -> Variant:
	if _goes.length() < 0.6: return null
	var h: Hero = Main.it.hero
	if absf(h.p.y - b.p.y) > 1.5: return null
	var at := Vector2(h.p.x, h.p.z)
	var u := _goes.normalized()
	var right := Vector2(u.y, -u.x)
	var e := here() - at
	var on := e.dot(u)
	var aside := e.dot(right)
	if on < -0.3 or on > 2.8 or absf(aside) > 1.0 or _has_end and mate == self: return null
	if order.k == "wall" and (on > 0.8 or absf(aside) > 0.5) and FellowWall.men.has(self): return null      # the wall goes before him by itself; aside only when he is upon them
	var to := here() + u * 1.6
	for s: float in ([1.0, -1.0] if aside >= 0.0 else [-1.0, 1.0]):
		var p := at + u * on + right * s * 1.35
		if net == null or net.is_free(p.x, p.y) and net.clear(here(), p):
			to = p
			break
	var w := (to - here()).normalized()
	b.side = w.dot(Vector2(cos(b.yaw), -sin(b.yaw))) * YIELDS
	return [w.dot(Vector2(sin(b.yaw), cos(b.yaw))) * YIELDS, b.yaw, 0.0]

## He has walked into this one: he goes on as if nobody stood there, and the other is put aside. Foe asks when they touch.
func shoved(e: Vector2, gap: float) -> bool:
	var h: Hero = Main.it.hero
	if HirdHome.settled(self):      # who sits at home is gone round
		h.p.x += e.x * gap
		h.p.z += e.y * gap
		return true
	var to := -e * gap
	if _goes.length() > 0.6:
		var u := _goes.normalized()
		var right := Vector2(u.y, -u.x)
		to = to * 0.4 + right * (gap if (-e).dot(right) >= 0.0 else -gap)
	b.p.x += to.x
	b.p.z += to.y
	return true

func _keep_apart(dt: float) -> void:
	if HirdHome.goes_on(self): HirdHome.passes(self, dt)
	else: super(dt)

## Whether somebody who stands there stands in a doorway.
func _in_a_door(p: Vector2) -> bool:
	if net == null: return false
	for d: Vector3 in net._doors:
		var o := p - Vector2(d.x, d.y)
		if o.length_squared() > 6.0: continue
		if absf(o.x * cos(d.z) - o.y * sin(d.z)) < 0.95 and absf(o.x * sin(d.z) + o.y * cos(d.z)) < 2.0: return true
	return false

## Before the small house he is in: two paces off the way out of its door, their backs to it.
func _waits(dt: float) -> Array:
	var a: float = _hut.a
	var o := Vector2(sin(a), cos(a))
	var s := Vector2(cos(a), -sin(a))
	var to := Vector2.INF
	for n in 8:      # his own place, or the next that is free
		var k := i + n * 2
		var p := Vector2(_hut.x, _hut.z) + s * (2.0 + 0.95 * (k / 2)) * (1.0 if k % 2 else -1.0) + o * (1.9 + 0.35 * (k / 2 % 3))
		if net == null or net.is_free(p.x, p.y) and Houses.room_at(p.x, p.y) == null and not _in_a_door(p):
			to = p
			break
	if to == Vector2.INF: to = Vector2(_hut.x, _hut.z) + o * (3.0 + 0.8 * i) + s * 1.6
	goal = to
	var m := walk(to, 3.4 if not Fight.sneaking() else 2.0, dt, 0.5)
	return m if m[0] > 0.0 else [0.0, a + (i % 3 - 1) * 0.55, 3.0]

## Five times a second: who is worth a blow. In stealth he leaves everybody alone who has not seen them.
func _eye(dt: float) -> void:
	_look -= dt
	if _look > 0.0: return
	_look = 0.2
	var h: Hero = Main.it.hero
	var k: String = order.k
	var far: float = {"with": 11.0, "hold": 7.0, "charge": 45.0, "door": 6.0, "carry": 3.5 if job != null else 7.0, "ship": 5.0, "wall": 4.0 if FellowWall.men.has(self) else 24.0 if b.K.has("shoots") else 3.0, "home": 14.0}[k]
	var best: Variant = null
	var least := 1e9
	for q: Wits in all:
		if q.b.team == b.team or not q is RaidMen: continue
		var m: RaidMen = q
		if not m.fights() or m.mood == "yields" or m.mood == "flees": continue
		if m.mood != "roused" and (k != "charge" or Fight.sneaking()): continue
		var d := b.p.distance_to(m.b.p)
		var from_him := Vector2(m.b.p.x - h.p.x, m.b.p.z - h.p.z).length() if k == "with" else d
		if minf(d, from_him) > far or absf(m.b.p.y - b.p.y) > 2.2 and not b.K.has("shoots"): continue
		var s := d + (0.0 if is_same(foe, m.b) else 1.5)
		s += 2.5 * (Melee.on_him(m.b) - (1 if is_same(foe, m.b) else 0))
		if m.role == "holds" and Fight.hp() > Play.max_hp() * 0.35:      # the man their leader fights is his: they take the others, and his last only when he is in a bad way
			if Melee.holds.size() == 1 and m.b.td < 5.0 and not m.b.K.has("boss"): continue
			s += 7.0
		elif m.role == "ring": s -= 1.5
		if s < least:
			least = s
			best = m.b
	for q: Foe in Beasts.list:      # whatever hunts them, on his own ground too
		if q.team == b.team or q.brain != null or not q.alive or not q.st in ["rouse", "close", "wind", "strike", "rest"] or q.K.get("mild", false): continue
		var d := b.p.distance_to(q.p)
		if d < minf(far, 14.0) and d < least:
			least = d
			best = q
	if best == null:
		if foe != null and b.st != "wind" and b.st != "strike": calm_down()
	elif foe == null or b.st == "close" or b.st == "graze":
		foe = best
		if k == "home": RaidMen.bare(b, false)
		if job != null and job.by == self and b.td < 4.0: _put_down()

## He does not stand in a doorway, nor between the eye and his man.
func _out_of_the_way(dt: float) -> void:
	if foe != null or b.v > 0.6: return
	var h: Hero = Main.it.hero
	var e := Vector2(b.p.x - h.p.x, b.p.z - h.p.z)
	var yaw: float = Main.it.view.yaw
	var ahead := e.dot(Vector2(sin(yaw), cos(yaw)))
	var aside := e.dot(Vector2(cos(yaw), -sin(yaw)))
	if ahead < 0.2 and ahead > -6.0 and absf(aside) < 1.0:
		var s := (1.0 if aside >= 0.0 else -1.0) * 1.8 * dt
		b.p.x += cos(yaw) * s
		b.p.z -= sin(yaw) * s

# ---------------------------------------------------------------- what he does

func plan(dt: float) -> Array:
	_noise(dt)
	if order.k != "door" and (b.st == "wind" or b.st == "strike"):      # the door is in: his stroke at it is over too
		b.st = "graze"
		b.a = {}
	var help: Variant = _helping(dt)
	if help != null: return help
	var end: Variant = _other_end(dt)
	if end != null: return end
	match order.k:
		"hold": return _stand(order.at + _beside(order.yaw) * 1.2, order.yaw + (i % 3 - 1) * 0.8, dt)
		"charge": return _seek(dt)
		"door": return _at_door(dt)
		"carry": return _carries(dt)
		"wall": return _in_wall(dt)
		"home": return HirdHome.plan(self, dt)
		"ship":
			if RaidLoot.ship != null: return _stand(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z) + _beside(0.0) * 0.8, PI, dt)
	return _follow(dt)

func _beside(yaw: float) -> Vector2:
	var q: Array = BESIDE[i % BESIDE.size()]
	return Vector2(cos(yaw), -sin(yaw)) * q[0] - Vector2(sin(yaw), cos(yaw)) * q[1]

func at_him(dt: float) -> Array:
	if mate == self: _lets_go()
	return keeps(FellowWall.place(self), FellowWall.yaw, dt) if order.k == "wall" and FellowWall.men.has(self) else super(dt)

## Shoulder to shoulder, his shield up; he steps sideways and back with it as well as on.
func _in_wall(dt: float) -> Array:
	var at := FellowWall.place(self)
	var e := at - here()
	var l := e.length()
	if b.K.has("block"): b.up = maxf(b.up, 0.3)
	if l > 1.6: return walk(at, b.K.run, dt, 0.4)
	var way: float = FellowWall.yaw
	if l < 0.06: return [0.0, way, 6.0]
	var speed := clampf(l * 5.0, 0.0, FellowWall.GOES + 0.6)
	b.side = e.normalized().dot(Vector2(cos(way), -sin(way))) * speed
	return [e.normalized().dot(Vector2(sin(way), cos(way))) * speed, way, 6.0]

## Where he walks by his man: his own place, or the next that is free, in no doorway and no small house; else behind him.
func _place_by(at: Vector2, yaw: float) -> Vector2:
	if net == null: return at + _beside(yaw)
	for n in 6:
		var q: Array = BESIDE[(i + n * 2) % BESIDE.size()]
		var p: Vector2 = at + Vector2(cos(yaw), -sin(yaw)) * q[0] - Vector2(sin(yaw), cos(yaw)) * q[1]
		if net.is_free(p.x, p.y) and net.clear(at, p) and not _in_a_door(p): return p
	var his: int = net.part(net.beside(at.x, at.y))
	for n: float in [2.4, 3.6, 5.0]:
		var p := at - Vector2(sin(yaw), cos(yaw)) * (n + 0.5 * (i / 2)) + Vector2(cos(yaw), -sin(yaw)) * (0.7 if i % 2 else -0.7)
		if net.is_free(p.x, p.y) and net.part(net.at(p.x, p.y)) == his and not _in_a_door(p): return p      # on his side of the fence
	return at

func _follow(dt: float) -> Array:
	if not _hut.is_empty(): return _waits(dt)
	var h: Hero = Main.it.hero
	var at := Vector2(h.p.x, h.p.z)
	var far := here().distance_to(at)
	var sneaks := Fight.sneaking()
	_doubt -= dt
	if _doubt < 0.0:
		_doubt = 0.5
		_doorway = _in_a_door(here())
		_across = net != null and not RaidWall.lows.is_empty() and net.part(net.beside(b.p.x, b.p.z)) != net.part(net.beside(at.x, at.y))      # near him, and a wall between them
	if far > 4.2 + 0.25 * i or goal != Vector2.INF and here().distance_to(goal) > 0.9 or _doorway or _across:
		goal = _place_by(at, h.yaw)
		var speed: float = 1.6 if sneaks and far < 12.0 else maxf(h.speed + 0.3, 2.4) if far < 9.0 else b.K.run * 1.15
		var m := walk(goal, minf(speed, 6.4), dt, 0.8)
		if m[0] == 0.0: goal = Vector2.INF
		return m
	goal = Vector2.INF
	return [0.0, h.yaw + (i % 5 - 2) * 0.35, 1.5]

func _stand(at: Vector2, face: float, dt: float) -> Array:
	if net != null and not net.is_free(at.x, at.y):
		var k: int = net.near(at.x, at.y, 4.0)
		if k >= 0: at = net.place(k)
	var m := walk(at, b.K.run, dt, 0.7)
	return m if m[0] > 0.0 else [0.0, face, 3.0]

## At them: to the nearest of the place's men, wherever he is.
func _seek(dt: float) -> Array:
	var to := Vector2.INF
	var m := 90.0
	for q: RaidMen in Raid.fighters():
		if q.mood == "yields" or q.mood == "flees": continue
		var d := here().distance_to(q.here())
		if d < m:
			m = d
			to = q.here()
	if to == Vector2.INF: return _follow(dt)
	return walk(to, b.K.run, dt, 2.0)

func _noise(dt: float) -> void:
	_step -= dt * b.v
	if _step > 0.0 or b.v < 0.5: return
	_step = 1.6
	Raid.noise(b.p, "bent" if b.v < 1.8 else "walk" if b.v < 2.6 else "run", self)

# ---------------------------------------------------------------- one who lies is helped up

func _helping(dt: float) -> Variant:
	if Raid.men.any(func(m: RaidMen) -> bool: return m.mood == "roused" and m.fights() and m.b.p.distance_to(b.p) < 14.0): return null
	if _helps == null or _helps.mood != "down":
		_helps = null
		for f: Fellow in crew:
			if f.mood != "down" or f.b.p.distance_to(b.p) > 22.0: continue
			if crew.any(func(o: Fellow) -> bool: return o != self and o._helps == f): continue
			_helps = f
			_help = 0.0
			break
	if _helps == null: return null
	var at := Vector2(_helps.b.p.x, _helps.b.p.z)
	var m := walk(at, b.K.run, dt, 1.1)
	if m[0] > 0.0: return m
	_help += dt
	if _help > HELP:
		_helps.rises()
		_helps = null
	return [0.0, atan2(at.x - b.p.x, at.y - b.p.z), 6.0]

static func what(add: Callable, p: Vector3) -> void:
	for f: Fellow in crew:
		if f.mood != "down":
			if order.k == "home" and f.id != "" and f.foe == null and f.b.p.distance_to(p) < 2.4 and Play.talk == null:
				add.call("Talk", f.x, f.y + (1.35 if f.sits else 2.0), f.z, f.b.p.distance_to(p) * 0.7, Ch1.talk_to.bind(f), {"who": f})
			continue
		var d := Vector2(f.b.p.x - p.x, f.b.p.z - p.z).length()
		if d < 2.0: add.call("Help him up" if not Hird.about(f.id).get("woman", false) else "Help her up", f.b.p.x, f.b.p.y + 0.8, f.b.p.z, d - 1.0, _hand.bind(f))

	for m: RaidMen in Raid.men:      # a thrall of theirs who may come with him, cut loose while nobody who bears arms has him in sight
		if not m is RaidFolk or m.temper != "thrall" or not m.b.alive or m.b.p.distance_to(p) > 2.2: continue
		var w := Hird.words(m.who)
		if w.size() == 2 and (w[1] as Callable).is_valid(): add.call("Cut her loose", m.b.p.x, m.b.p.y + 1.2, m.b.p.z, m.b.p.distance_to(p) - 1.4, _loose.bind(m, w[1]))

static func _loose(m: RaidFolk, joins: Callable) -> void:
	var p: Vector3 = m.b.p
	var yaw: float = m.b.yaw
	Main.it.hero.act("pickup", {"track": "pick", "dur": 0.9, "hit": 0.6, "k": 12.0, "root": true})
	RaidSite.gone_over(m)
	joins.call()
	Beasts.gone(m.b)
	var alone := crew.is_empty()
	var f := come(m.who, p.x, p.z)
	f.b.p.y = p.y
	f.b.yaw = yaw
	if alone: order = {"k": "with"}

static func _hand(f: Fellow) -> void:
	Main.it.hero.act("pickup", {"track": "pick", "dur": 0.9, "hit": 0.6, "k": 12.0, "root": true})
	Play.later(0.7, f.rises)

# ---------------------------------------------------------------- doors, and the log

func _at_door(dt: float) -> Array:
	var d: Dictionary = order.b
	if d.off:
		_drop_ram()
		if i == 0: order = {"k": "with"}
		return _follow(dt)
	var s := 1.0 if d.room != null or WaysIn.out_of(d, Main.it.hero.p.x, Main.it.hero.p.z) > -0.5 else -1.0
	var hands := standing().filter(func(f: Fellow) -> bool: return f.foe == null and not f.b.K.has("shoots"))
	var n := hands.find(self)
	if hands.size() >= 4 and (d.kind == "gate" or hands.size() >= 5):
		if n >= 0 and n < 4: return _at_ram(d, s, n, hands, dt)
	elif n >= 0 and n < (3 if d.kind == "gate" else 1):
		var at := WaysIn.by(d, [0.0, 0.8, -0.8][n], s * 1.05)
		var m := walk(at, b.K.run, dt, 0.25)
		if m[0] > 0.0 and here().distance_to(at) > 0.4: return m
		return _strikes(d, dt)
	return _stand(WaysIn.by(d, (2.6 + 0.6 * i) * (1.0 if i % 2 else -1.0), s * (2.4 + 0.3 * i)), d.a + (0.0 if s < 0.0 else PI), dt)

## Blow after blow at a door, with what he has: the body does what it does to a man.
func _strikes(d: Dictionary, dt: float) -> Array:
	var way := atan2(d.x - b.p.x, d.z - b.p.z)
	if b.st == "graze":
		_way_in -= dt
		if _way_in > 0.0: return [0.0, way, 9.0]
		b.a = b.K.atk[0]
		b.st = "wind"
		b.wt = 0.50
		b.t = 0.50
		b.did = false
	elif b.st == "wind" and b.t < 0.0:
		b.st = "strike"
		b.t = b.a.dur
	elif b.st == "strike":
		if not b.did and b.t < b.a.dur * (1.0 - b.a.hit):
			b.did = true
			var w: String = b.K.arms.get("R", "")
			WaysIn.beat(d, 1.0 if w.containsn("axe") else 0.6 if w.containsn("cudgel") else 0.4, b.p)
		if b.t < 0.0:
			b.st = "graze"
			b.a = {}
			_way_in = b.rng.randf_range(0.25, 0.55)
	return [0.0, way, 9.0]

func _at_ram(d: Dictionary, s: float, n: int, hands: Array, dt: float) -> Array:
	var q: Array = RAM[n]
	var at := WaysIn.by(d, q[0], s * float(q[1]))
	if _ram.is_empty() or not is_same(_ram.b, d): 
		_ram = {"b": d, "t": 0.0, "back": 0.0, "s": s, "node": null, "by": -1}
	var there: bool = here().distance_to(at) < 0.75
	if n == 0: _swing_ram(hands, dt)
	var back: float = _ram.get("back", 0.0)
	if _ram.get("node") == null and not there: return walk(at, b.K.run, dt, 0.4)
	# they step back with it and forward again
	var out := WaysIn.by(d, 0.0, s) - Vector2(d.x, d.z)
	var e := at + out * back * 0.9 - here()
	return [clampf(e.length() * 6.0, 0.0, 3.4) * (1.0 if e.dot(out) <= 0.0 else -1.0), d.a + (PI if s > 0.0 else 0.0), 12.0]

static func _swing_ram(hands: Array, dt: float) -> void:
	var d: Dictionary = _ram.b
	var there := 0
	for n in 4: if hands[n].here().distance_to(WaysIn.by(d, RAM[n][0], _ram.s * float(RAM[n][1]))) < 1.3: there += 1
	if _ram.node == null:
		if there < 4: return
		var W := RaidWall.Wood.new()
		W.log(Vector3(0, 0, 0.0), Vector3(0, 0, 3.5), 0.17, 0.15, RaidWall.tone(2), 0.0, 10)
		for z: float in [0.9, 2.3]: W.log(Vector3(-0.5, 0.02, z), Vector3(0.5, 0.02, z), 0.035, 0.035, RaidWall.tone(1), 0.0, 5)
		_ram.node = W.node()
		says("gate")
	_ram.t += dt
	var u := fmod(_ram.t, 1.7) / 1.7
	_ram.back = smoothstep(0.0, 0.62, u) if u < 0.70 else 1.0 - pow((u - 0.70) / 0.12, 2.0) if u < 0.82 else 0.0
	var at := WaysIn.by(d, 0.0, _ram.s * (0.12 + _ram.back * 0.9))
	_ram.node.transform = Transform3D(Basis(Vector3.UP, d.a + (0.0 if _ram.s > 0.0 else PI)), Vector3(at.x, d.y + 1.02, at.y))
	var blow := int(_ram.t / 1.7 - 0.82)
	if blow != _ram.by and _ram.t > 1.7 * 0.82:
		_ram.by = blow
		Snd.at("crew_heave", _ram.node.position, 0.8)
		var from := WaysIn.by(d, 0.0, _ram.s * 2.0)
		WaysIn.beat(d, WaysIn.BITE.ram, Vector3(from.x, d.y, from.y))

static func _drop_ram() -> void:
	if _ram.get("node") != null and is_instance_valid(_ram.node): _ram.node.queue_free()
	_ram = {}

# ---------------------------------------------------------------- carrying

func _carries(dt: float) -> Array:
	if RaidLoot.ship == null: return _follow(dt)
	if job == null or job.stowed or job.by != self and job.by != null:
		job = null
		var m := 1e9
		for g: Dictionary in RaidLoot.great:
			if g.stowed or g.by != null or g.get("ash", false) or crew.any(func(f: Fellow) -> bool: return f != self and is_same(f.job, g)): continue
			var d := here().distance_to(Vector2(g.at.x, g.at.z))
			if d < m and (net == null or _can_reach(g)):
				m = d
				job = g
		if job == null: return _follow(dt)
	if job.by != self:
		var at := Vector2(job.at.x, job.at.z)
		var w := walk(at, b.K.run, dt, 1.3)
		if w[0] > 0.0: return w
		job.by = self
		Snd.at("loot_heavy", job.at, 0.8)
		RaidMen.bare(b, true)
		Raid.seen_carrying(self)
		return [0.0, b.yaw, 0.0]
	var to := Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
	var w := walk(to, 2.4 if RaidLoot.GREAT[job.k].has("two") else 3.2, dt, 2.2)
	if w[0] > 0.0: return w
	RaidLoot.stowed(job)
	job = null
	RaidMen.bare(b, false)
	return [0.0, b.yaw, 0.0]

static var mate: Fellow = null    ## who has the other end of what the hero carries, or is on his way to it

static func at_the_other_end() -> bool: return mate != null and is_instance_valid(mate.b) and mate.mood != "down" and mate.foe == null and mate._has_end

var _has_end := false
## The hall's chest and the church's bell take two: the nearest of his men takes the other end without being told, and goes backwards before him.
func _other_end(dt: float) -> Variant:
	var g: Variant = RaidLoot.held()
	if g == null or not RaidLoot.GREAT[g.k].has("two") or not order.k in ["with", "carry", "ship"] or not _hut.is_empty():      # out of a small house he takes it alone
		if mate == self: _lets_go()
		return null
	if mate == null or not is_instance_valid(mate.b) or mate.mood == "down" or mate.foe != null:
		if mate != null: mate._lets_go()
		var L := standing().filter(func(f: Fellow) -> bool: return f.foe == null and f.job == null and f.b.d < 14.0)
		L.sort_custom(func(a: Fellow, c: Fellow) -> bool: return a.b.d < c.b.d)
		if L.is_empty(): return null
		mate = L[0]
	if mate != self: return null
	var h: Hero = Main.it.hero
	var on := Vector2(sin(h.yaw), cos(h.yaw))
	var e := Vector2(h.p.x, h.p.z) + on * 1.18 - here()
	var l := e.length()
	if l > 1.4 and not _has_end: return walk(here() + e, b.K.run, dt, 0.3)
	if not _has_end: RaidMen.bare(b, true)
	_has_end = l < 2.0
	if not _has_end: return walk(here() + e, b.K.run, dt, 0.3)
	var way := h.yaw + PI
	var speed := clampf(l * 7.0, 0.0, 4.4)
	b.side = e.normalized().dot(Vector2(cos(way), -sin(way))) * speed
	return [e.normalized().dot(Vector2(sin(way), cos(way))) * speed, way, 9.0]

func _lets_go() -> void:
	mate = null
	if _has_end and is_instance_valid(b): RaidMen.bare(b, false)
	_has_end = false
	b.side = 0.0

func _can_reach(g: Dictionary) -> bool:
	var k: int = net.near(g.at.x, g.at.z, 1.8)
	return k >= 0 and not net.path(here(), net.place(k)).is_empty()

func _put_down() -> void:
	if job != null and job.by == self:
		job.by = null
		job.at = b.p + Vector3(sin(b.yaw), 0, cos(b.yaw)) * 0.6
		job.at.y = floor_at(job.at)
		RaidLoot._put(job)
		if is_instance_valid(b.fig): RaidMen.bare(b, false)
	job = null

func plays(dt: float) -> bool: return HirdHome.plays(self, dt)

func pose(m: Variant, _dt: float) -> void:
	if not _leap.is_empty():
		if _path == null: _path = Body.Pose.new()
		_path.v = Strokes.leap(_leap.t, 0.6, 1.0 if i % 2 else -1.0)
		_path.free = true
		_path.k = 34.0
		_path.kin = 26.0
		m.pose = _path
	elif job != null and job.by == self:
		var g: Dictionary = RaidLoot.GREAT[job.k]
		var x := RaidLoot.half(g)
		m.reach_r = RaidLoot._led(-x, g.at)
		m.reach_l = RaidLoot._led(x, g.at)
		m.pose = null
		m.dy = -0.05
	elif _has_end and mate == self and RaidLoot.held() != null:
		var g: Dictionary = RaidLoot.GREAT[RaidLoot.held().k]
		var x := RaidLoot.half(g)
		var at := Vector3(0, g.at.y - 0.04, 1.18 - g.at.z - 0.10)
		m.reach_r = RaidLoot._led(-x, at)
		m.reach_l = RaidLoot._led(x, at)
		m.pose = null
		m.dy = -0.05
	elif order.k == "door" and foe == null:
		var d: Dictionary = order.b
		m.look = Vector3(d.x, d.y + 1.4, d.z)
		if _ram.get("node") != null and here().distance_to(Vector2(d.x, d.z)) < 4.2 and not b.K.has("shoots"):
			var right: bool = ((b.p.x - d.x) * cos(d.a) - (b.p.z - d.z) * sin(d.a) > 0.0) == (_ram.s < 0.0)      # the log is at his other side
			var hand := {"p": Vector3(-0.42 if right else 0.42, 0.98, 0.10), "y": Vector3.UP, "x": Vector3.BACK, "e": Vector3(-0.7 if right else 0.7, -0.6, -0.4), "k": 14.0}
			m.pose = null
			m.bow = 0.22
			if right: m.reach_r = hand
			else: m.reach_l = hand
	elif Fight.sneaking() and foe == null and order.k == "with": m.bow = 0.42

# ---------------------------------------------------------------- each frame, for all of them

static var _calm := 0.0
static func tick(dt: float) -> void:
	if crew.size(): _where_he_goes(dt)
	FellowWall.tick(dt)
	# when nobody is left to fight those who lie come to themselves
	var fought := Raid.men.any(func(m: RaidMen) -> bool: return m.mood == "roused" and m.fights())
	_calm = 0.0 if fought else _calm + dt
	if _calm > 2.5: _would_carry()
	if _calm > 8.0:
		for f: Fellow in crew: if f.mood == "down": f.rises()

## Those who are not at the ship when he sails, and will not be: who lies further off than one shouts.
static func left_behind() -> Array:
	if RaidLoot.ship == null: return []
	return crew.filter(func(f: Fellow) -> bool: return f.mood == "down" and f.b.p.distance_to(RaidLoot.ship.at) > 14.0)
