class_name RaidSite
extends RefCounted
## A guarded place comes to life when he is near and goes to sleep behind him: its people know their ground, stand at their posts, its doors are barred by night, what it has is where it was hidden. The same for
## the game and for the raids tried from the start screen (raid_ground.gd). What it remembers between his visits: Play.S.guarded, {id: {day, dead: how many, gone: [what is not there any more], broken: [[x, z] of the doors], half: a raid
## that was saved in the middle, see keep}}.

const WAKES := 190.0              ## metres from its middle: so far off its people are there
const SLEEPS := 280.0             ## and gone again
const WARY := 4                   ## days a place is on its guard after a raid: a drawn blade is not needed then
const MENDS := 12                 ## days until it has got back what it lost
const WORD := 900.0               ## metres: so far word of it goes, and for so many days they are on their guard there too
const HEARD := 2
const ADRIFT := 110.0            ## metres: so far from where she lay he wakes when he fell alone
const OFF := 45.0                 ## metres from the shore he landed on: he is away with what he has

static var P := {}
static var at := Vector2.ZERO
static var _task := -1
static var _net: Variant = null
static var _felt := 1 << 30       ## how much of its ground has been felt over (Net.feel)
static var _walled := {}          ## the places whose palisades stand in this world
static var _look := 0.0
static var _for := ""
static var _shun := ""            ## he has just sailed from it: it does not begin again before he is far away
static var _shore := Vector2.INF  ## where his ship lay when he went ashore
static var _was := {}             ## what the place was like when this raid began: {gone, broken, dead}
static var _absent: Array = []    ## who of the place's own is not there this time: numbers in the order it is filled
static var _half := {}            ## and what had come of the raid when it was saved in the middle and opened again: {gone, dead}

static func start() -> void:
	_shun = ""
	_shore = Vector2.INF
	RaidWall.start()
	if _task >= 0: WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_net = null
	P = {}
	_walled = {}
	_look = 0.0
	_for = ""

## Once the world stands: the fences and towers that are made here are seen from far, whoever is near.
static func raise_walls() -> void:
	if not Waters.it.has("raids"): return
	for id: String in RaidPlaces.ids():
		var row := RaidPlaces.of(id)
		if _walled.has(id) or not (row.has("walls") or row.has("towers") or row.plan == "gate"): continue
		var had := RaidWall.gates.size()
		var at_ := RaidPlaces.middle(id)
		RaidWall.build(row, at_)
		if row.plan == "gate" and not row.has("gates"): RaidWall.hang(Rect2(at_, Vector2.ZERO).grow(110.0))
		if row.has("small"): for g: Dictionary in RaidWall.gates.slice(had): if Vector2(g.x, g.z).distance_to(at_ + Vector2(row.small[0], row.small[1])) < 3.0: g.small = true
		_walled[id] = RaidWall.gates.slice(had)
	Hook.lay()
	for q: Folk.Soul in Folk.list.duplicate(): if Play.S.get("hird", {}).has(q.more.get("id", "")): _away(q)      # whoever has gone with him does not stand at his old door as well

## One of the village goes with him: he walks down to the ship and is aboard when it sails.
static func leaves(id: String) -> void:
	for q: Folk.Soul in Folk.list.duplicate():
		if q.more.get("id", "") != id: continue
		var p := Vector3(q.x, q.y, q.z)
		var yaw := q.fig.global_rotation.y
		_away(q)
		if Ship.at() == null or p.distance_to(Main.it.hero.p) > 60.0: return
		var f := Fellow.come(id, p.x, p.z)
		f.b.p.y = p.y
		f.b.yaw = yaw
		Fellow.order = {"k": "ship"}
		RaidLoot.ship = where_she_lies()
		return

## Where one stands by his ship: at her side on the shore. {at, r}, or null.
static func where_she_lies() -> Variant:
	var c: Variant = Ship.at()
	if c == null: return null
	var s: Variant = c.shore(c.K.half.x + 4.0, -1.0, 45.0 if c.on > 0.004 else 7.0)
	if s == null: return RaidLoot.ship
	# men carry to the beach beside her, not into the water before her bow: the nearest dry place is where it is taken aboard
	var p := Vector2(s[0], s[1])
	var dry := _free(p, 12.0) if Wits.net and Hull.ground(s) < 0.5 else p
	return {"at": Vector3(dry.x, Land.height(dry.x, dry.y), dry.y) if dry != p else Vector3(s[0], Hull.ground(s), s[1]), "r": 5.5 + dry.distance_to(p)}

static func tick(dt: float) -> void:
	if Raid.here != "" and Wits.net != null and _felt < Wits.net.w * Wits.net.h: _felt = Wits.net.feel(_felt, 700 if Raid.roused < 0.0 else 150)      # in a fight there is no time for it
	if not Grounds.on():
		watch(dt)
		if Raid.roused >= 0.0 and _souls.is_empty() and Raid.here != "": _they_run()
	RaidWall.tick(dt)
	Hook.tick(dt)
	UiRaidHud.tick(dt)
	if Raid.here == "" and Fellow.crew.is_empty(): return
	Raid.tick(dt)

## In the game itself: which place he comes to, and which he has left.
static func watch(dt: float) -> void:
	_look -= dt
	if _look > 0.0 or not Waters.it.has("raids"): return
	_look = 0.5
	var h: Hero = Main.it.hero
	var p := Vector2(h.p.x, h.p.z)
	if Raid.here != "":
		if Play.S.get("aboard", 0) == 3:
			var c: Variant = Ship.at()
			var off: float = Vector2(c.x, c.z).distance_to(_shore) if _shore != Vector2.INF else 0.0
			if off > OFF and (RaidLoot.taken() or Raid.roused >= 0.0 or Raid.fallen.size() > 0):
				_shun = Raid.here
				Raid.away()
				souls_back()
				Raid.open()
				Wits.net = null
				return
		elif Ship.at() != null and Vector2(Ship.at().x, Ship.at().z).distance_to(p) < 160.0:
			var q: Variant = where_she_lies()
			if q != null: RaidLoot.ship = q
			_shore = Vector2(Ship.at().x, Ship.at().z)
		if p.distance_to(at) > SLEEPS: Raid.gone_from()
		elif Raid.roused < 0.0 and not RaidLoot.taken() and Raid.fallen.is_empty() and Fellow.crew.is_empty():      # he only came by, and lands at their neighbours'
			var next := _nearest(p)
			if next != "" and next != Raid.here and p.distance_to(RaidPlaces.middle(next)) < p.distance_to(at) - 20.0: Raid.gone_from()
		return
	if _shun != "" and p.distance_to(RaidPlaces.middle(_shun)) > SLEEPS: _shun = ""
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_open(_for, _net)
		return
	var id := _nearest(p)
	if id == "": return
	_for = id
	P = RaidPlaces.whole(id)
	at = RaidPlaces.middle(id)
	var g := _ground()
	_task = WorkerThreadPool.add_task(func() -> void: _net = Net.new.callv(g), false, "the ground of " + id)

## The guarded place he is nearest to, if one is awake to him; "" for none.
static func _nearest(p: Vector2) -> String:
	var L := RaidPlaces.ids().filter(func(id: String) -> bool: return id != _shun and not RaidPlaces.PART_OF.has(id) and p.distance_to(RaidPlaces.middle(id)) < WAKES)
	L.sort_custom(func(a: String, b: String) -> bool: return p.distance_to(RaidPlaces.middle(a)) < p.distance_to(RaidPlaces.middle(b)))
	return L[0] if L else ""

## He fell with nobody by him: they have taken back what is theirs and pushed his ship off with him in her. He wakes at the helm a good way out, or in his bed if he has one in this water; nothing else is taken from him.
static func adrift() -> void:
	var h: Hero = Main.it.hero
	RaidLoot.lose_what_he_has()
	RaidLoot.given_back()
	_half.gone = []
	remember()
	_shun = Raid.here
	for f: Fellow in Fellow.crew: if is_instance_valid(f.b): f.rises()      # and his men with him, sore as he is: nobody is lost with everything else
	Raid._close("fell")
	souls_back()
	Raid.open()
	Wits.net = null
	h.one = {}
	Play.S.hp = roundf(Play.max_hp() * 0.6)
	Play.S.st = Play.max_st()
	var c: Variant = Ship.at()
	if Play.S.bed:
		Play.wake_at(Play.S.bed.x, Play.S.bed.z, Play.S.bed.y)
		Play.boat_to(h.p)      # and she with him: his bed may stand on another island than the one he fell on
	elif c == null: Play.wake_at(Crossing.shore().x, Crossing.shore().z, null, true)
	else:
		h.down = false
		h.fixed = null
		var way := (Vector2(c.x, c.z) - at).normalized()
		var to := Vector2(c.x, c.z)
		for i in 60:      # out where it is open and deep
			to += way * 4.0
			if to.distance_to(Vector2(c.x, c.z)) > ADRIFT and Land.coast(to.x, to.y) < -30.0: break
		Ship.put(to.x, to.y, atan2(way.x, way.y))
		Ship.helm(0)
	UI.dirty()
	Play.save()

## At once, for the raids from the start screen.
static func open(id: String) -> void:
	P = RaidPlaces.of(id)
	at = RaidPlaces.middle(id)
	_open(id, Net.new.callv(_ground()))

## What its people's way-finding is made from (src/net.gd).
static func _ground() -> Array:
	var box := Rect2(at, Vector2.ZERO)
	for q: Array in [P.land, P.back] + P.refuge: box = box.expand(at + Vector2(q[0], q[1]))
	for q: Dictionary in P.men + P.night + P.folk + P.chests:
		box = box.expand(at + Vector2(q.x, q.z))
		for r: Array in q.get("round", []): box = box.expand(at + Vector2(r[0], r[1]))
	if P.has("hill"): box = box.expand(at + Vector2(P.hill.at[0], P.hill.at[1]))
	for q: Dictionary in RaidWall.gates: if Vector2(q.x, q.z).distance_to(at) < 110.0: box = box.expand(Vector2(q.x, q.z))
	box = box.grow(14.0)
	var doors := Village.doors.filter(func(d: Village.Door) -> bool: return box.has_point(Vector2(d.x, d.z))).map(func(d: Village.Door) -> Vector3: return Vector3(d.x, d.z, d.a))
	for g: Dictionary in RaidWall.gates:
		if box.has_point(Vector2(g.x, g.z)):
			for x: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				for z: float in [-1.2, 0.0, 1.2]: doors.append(Vector3(g.x + cos(g.a) * x + sin(g.a) * z, g.z - sin(g.a) * x + cos(g.a) * z, g.a))
	return [Land.land_at(at.x, at.y), box, Things.walls_in(box), Things.solids.filter(func(q: Array) -> bool: return box.has_point(Vector2(q[0], q[1])) and q[4] < Land.height(q[0], q[1]) + 1.6),
		Data.home().slabs.filter(func(s: Dictionary) -> bool: return box.intersects(Houses.box(s))), doors, _w(P.land)]

## The people, the doors, and what is to be had.
static func _open(id: String, net: Net) -> void:
	Raid.open()
	Raid.here = id
	Wits.net = net
	_felt = 0
	Raid.gates = _walled.get(id, [])
	RaidFire.learn(at, 110.0)
	var been: Dictionary = {} if Grounds.on() else Play.S.get("guarded", {}).get(id, {})
	var since: int = int(Play.S.day.n) - int(been.get("day", -99))
	var half: Dictionary = been.get("half", {})
	_was = half.was if half else {"gone": been.get("gone", []), "broken": been.get("broken", []), "dead": int(been.get("dead", 0))} if since <= MENDS else {"gone": [], "broken": [], "dead": 0}
	_half = {"gone": half.get("gone", []), "dead": int(half.get("dead", 0))}
	Raid.wary = since <= WARY or int(Play.S.day.n) - int(been.get("word", -99)) <= HEARD
	Raid.plan = P.get("plan", "hunt")
	if P.has("gather"): Raid.gather = _w(P.gather)
	Raid.refuge = P.refuge.map(_w)
	if P.has("line"): Raid.wall_at(_w(P.line), P.line[2], int(P.line[3]))
	if P.has("hill"): Raid.help = {"after": P.hill.after, "from": _w(P.hill.at), "men": P.hill.men}
	var hour: float = Play.S.day.t
	var night := hour < 5.0 or hour > 21.5
	if Raid.wary and not night and Raid.plan == "gate": for g: Dictionary in Raid.gates: if not g.has("broken"): RaidWall.shut(g)
	for g: Dictionary in Raid.gates:      # shut at dusk
		if g.has("broken"): continue
		if night: RaidWall.shut(g)
		elif g.get("open", true) and not Raid.wary: RaidWall.throw_open(g)
	for g: Dictionary in RaidWall.grates: RaidWall.grate(g, night or Raid.wary, true)
	if since <= MENDS: for q: Array in been.get("broken", []): WaysIn.off_already(q[0], q[1])
	for q: Array in P.bars: if q.size() < 4 or night: WaysIn.bar(at.x + q[0], at.y + q[1], q[2])
	# a place that has lost men is not the same the next day: they are fewer until it has mended
	var dead := 0 if since > MENDS else ceili(int(been.get("dead", 0)) * (1.0 - since / float(MENDS)))
	var L: Array = P.night if night else P.men
	var horns: Array = P.get("horn", []).duplicate()
	var i := 0
	var lie: Array = half.get("who", []).map(func(n: Variant) -> int: return int(n))      # saved in the middle: those who lay then lie, and nobody else
	if half.has("who"): dead = 0
	_absent = lie.duplicate()
	for m: Dictionary in L:
		i += 1
		if lie.has(i): continue
		if dead > 0 and i % 2 == 0 and m.k != "captain":
			dead -= 1
			_absent.append(i)
			continue
		var o := m.duplicate(true)
		o.i = i
		o.round = o.get("round", []).map(_step)
		if P.has("towers") and P.towers.any(func(t: Array) -> bool: return Vector2(t[0] - m.x, t[1] - m.z).length() < 1.0): o.tower = true
		if horns.has(m.k) and not o.get("asleep", false):
			horns.erase(m.k)
			o.horn = true
		if m.k == "captain" and P.has("chief") and (Grounds.on() or not _named().any(func(q: Folk.Soul) -> bool: return q.v.who.has(q) and q.more.get("id", "") == P.chief)): o.name = P.chief
		var p := _w([m.x, m.z]) if o.has("tower") or o.get("asleep", false) else _free(_w([m.x, m.z]), 3.0)
		Raid.man(m.k, p.x, p.y, o).line = i
	for m: Dictionary in P.folk_night if night and P.folk_night.size() else P.folk:
		var o := m.duplicate(true)
		i += 1
		if lie.has(i): continue
		o.i = i
		if m.temper == "pray" or id == "kirkholm" and m.temper == "home": o.priest = true
		o.round = o.get("round", []).map(_step)
		var p := _w([m.x, m.z]) if o.get("asleep", false) else _free(_w([m.x, m.z]), 3.0)
		Raid.folk(p.x, p.y, o).line = i
	for q: Array in P.get("dogs", []):
		var p := _free(_w(q), 4.0)
		RaidDog.make(p.x, p.y, q[2])
	for q: Array in P.get("sheep", []):
		var p := _w(q)
		Raid.beasts.append(Beasts.make("sheep", p.x, p.y, {"once": true, "home": 5.0, "den": [[p.x, p.y]]}))
	# what it has, less what he took the last time
	var gone: Array = been.get("gone", []) if since <= MENDS else []
	var k := 0
	for c: Dictionary in P.chests:
		k += 1
		if gone.has("c%d" % k): continue
		var o := {"id": "c%d" % k}
		if c.get("hidden", false): o.hidden = true
		elif c.has("shape"): o.shape = c.shape
		elif str(c.label).contains("chest"): o.shape = "chest"
		var p := _floor(c.x, c.z)
		if c.has("on"): p.y = maxf(p.y, Tops.floor_at(p.x, p.z, p.y + 0.6, 0.6))      # on the table
		RaidLoot.chest(p, c.label, c["in"].duplicate(), o)
	if P.has("rare") and since > MENDS and randf() < P.rare[1]:      # one he does not have yet, as long as there is one
		var L_ := RaidPlaces.RARE.filter(func(it: String) -> bool: return not Play.S.held.has(it))
		_put_in(P.rare[0], {(L_ if L_ else RaidPlaces.RARE).pick_random(): 1})
	if P.has("jarl") and not Play.S.held.has("jarlCoat"): _put_in(P.jarl, RaidPlaces.JARLS)
	k = 0
	for g: Array in P.great:
		k += 1
		if gone.has("g%d" % k): continue
		RaidLoot.lay(g[0], _floor(g[1], g[2]), g[3]).id = "g%d" % k
	if since > MENDS and P.has("hoard"): _hide(int(P.hoard[0]), int(P.hoard[1]))
	if half: _go_on(half)
	_souls = []
	if Grounds.on(): for q: Folk.Soul in Folk.list.duplicate(): if Vector2(q.x, q.z).distance_to(at) < 170.0: _away(q)      # nobody to talk with stands about in a trial

static func _step(q: Array) -> Array:
	var p := _free(_w(q), 3.0)
	return [p.x, p.y]

static func _put_in(i: int, what: Dictionary) -> void:
	for c: Dictionary in RaidLoot.chests: if c.get("id", "") == "c%d" % (i + 1): c.in.merge(what)

# ---------------------------------------------------------------- those of the place one can talk with (src/folk.gd), while it is at peace

static var _souls: Array = []     ## [Folk.Soul, his place in the world, x, z, the RaidMen who runs in his stead]

static func _named() -> Array: return Folk.list.filter(func(q: Folk.Soul) -> bool: return q.v.p.get("key", "") == Raid.here and q.v.who.has(q))      # not who has left with him

static func _away(q: Folk.Soul) -> void:
	q.v.who.erase(q)
	q.fig.visible = false
	q.solid[1] = -9999.0
	q.x = 1e6

## The place wakes: whoever he could talk with is one of those who run, or the one who leads the others.
static func _they_run() -> void:
	for q: Folk.Soul in _named():
		var p := Vector2(q.x, q.z)
		var fig := q.fig
		_away(q)
		var chief: bool = P.get("chief", "") == q.more.get("id", "")
		var o := {"i": q.i, "woman": q.woman, "name": q.more.get("id", ""), "temper": "home"}
		if q.role == "priest": o.merge({"priest": true, "temper": "pray"}, true)
		if o.name == "tola": o.temper = "thrall"
		var m: Variant = null
		if p.x < 1e5 and fig.is_inside_tree() and Vector2(Main.it.hero.p.x, Main.it.hero.p.z).distance_to(p) < 120.0 and not chief:
			p = _free(p, 5.0)
			m = Raid.folk(p.x, p.y, o)
			m.spot = Vector2(Main.it.hero.p.x, Main.it.hero.p.z)
			m.rouse_him(true)
		_souls.append([q, p, m])
	if _souls.is_empty(): _souls.append([])

## One of theirs who has gone over to him in the middle of it: she is not at her old door when he is gone.
static func gone_over(m: RaidFolk) -> void:
	_souls = _souls.filter(func(L: Array) -> bool: return L.is_empty() or L[2] != m)
	if _souls.is_empty(): _souls.append([])

## He is far away: they are at their doors again, but for one who fell.
static func souls_back() -> void:
	for L: Array in _souls:
		if L.is_empty() or L[2] != null and L[2].b != null and is_instance_valid(L[2].b) and not L[2].b.alive: continue
		var q: Folk.Soul = L[0]
		q.x = L[1].x
		q.z = L[1].y
		q.v.who.append(q)
	_souls = []

## What a place is like after him, for the next time he comes: who lies there, what is gone, which doors are off. By Raid, as he sails or when he is far away.
static func remember() -> void:
	if Grounds.on() or Raid.here == "": return
	var o: Dictionary = Play.S.get_or_add("guarded", {}).get_or_add(Raid.here, {})
	var gone: Array = _was.gone + _half.gone
	for q: Dictionary in RaidLoot.chests + RaidLoot.great:
		if q.has("id") and not gone.has(q.id) and (q.get("open", false) or q.get("stowed", false) or q.get("ash", false)): gone.append(q.id)
	var broken: Array = _was.broken.duplicate()
	for d in Village.doors: if d.held == "gone" and Vector2(d.x, d.z).distance_to(at) < 130.0 and not broken.any(func(q: Array) -> bool: return Vector2(q[0], q[1]).distance_to(Vector2(d.x, d.z)) < 0.5): broken.append([snappedf(d.x, 0.01), snappedf(d.z, 0.01)])
	var men: int = Raid.fallen.filter(func(q: Dictionary) -> bool: return q.get("bore", false)).size() + int(_half.dead)
	if RaidLoot.taken() or men > 0:      # word of it reaches the next places
		for id: String in RaidPlaces.ids():
			if id != Raid.here and not RaidPlaces.PART_OF.has(id) and RaidPlaces.middle(id).distance_to(at) < WORD: Play.S.guarded.get_or_add(id, {}).word = int(Play.S.day.n)
	o.merge({"day": int(Play.S.day.n), "gone": gone, "broken": broken, "dead": men + int(_was.dead)}, true)
	o.erase("half")

## Something has come of it so far.
static func begun() -> bool: return RaidLoot.taken() or Raid.men.size() < Raid._all or _half.get("dead", 0) > 0

## The game is saved while he is there (Play.pack). What he has taken is gone from the place, and when it is opened again the raid goes on: what he has counts as taken, and what he has not found lies where it lay.
## (Wayne, QA: the silver was his, and lay there again; and who sailed off then had not raided anybody.)
static func keep() -> void:
	if Grounds.on() or Raid.here == "" or not begun(): return
	remember()
	var o: Dictionary = Play.S.guarded[Raid.here]
	o.half = {"was": _was.duplicate(true), "gone": o.gone.filter(func(id: String) -> bool: return not _was.gone.has(id)), "dead": int(o.dead) - int(_was.dead),
		"who": _absent + Raid.fallen.filter(func(q: Dictionary) -> bool: return q.get("line", 0) > 0).map(func(q: Dictionary) -> int: return q.line),
		"got": RaidLoot.got.duplicate(), "safe": RaidLoot.safe.duplicate(), "lost": RaidLoot._lost, "shore": [_shore.x, _shore.y] if _shore != Vector2.INF else [],
		"stowed": RaidLoot.great.filter(func(g: Dictionary) -> bool: return g.stowed).map(func(g: Dictionary) -> Array: return [g.get("id", ""), g.k]),
		"lies": RaidLoot.great.filter(func(g: Dictionary) -> bool: return not g.stowed and g.has("id")).map(_lies),
		"left": RaidLoot.chests.filter(func(c: Dictionary) -> bool: return not c.open and (c.has("id") or c.has("hidden"))).map(func(c: Dictionary) -> Array: return [c.get("id", ""), c.label, c.in.duplicate(), c.at.x, c.at.y, c.at.z])}

## Where a great thing would lie if whoever has it in his arms put it down now.
static func _lies(g: Dictionary) -> Array:
	var p: Vector3 = g.at
	if g.by is String and g.by == "hero": p = Main.it.hero.p
	elif g.by is Fellow and is_instance_valid(g.by.b): p = g.by.b.p
	return [g.id, p.x, p.y, p.z, g.yaw]

static func _go_on(half: Dictionary) -> void:
	for q: Array in half.get("lies", []): for g: Dictionary in RaidLoot.great:
		if g.get("id", "") == q[0] and g.at.distance_to(Vector3(q[1], q[2], q[3])) > 0.3:
			g.at = Vector3(q[1], q[2], q[3])
			g.yaw = q[4]
			RaidLoot._put(g)
	RaidLoot.got = half.got.duplicate()
	RaidLoot.safe = half.safe.duplicate()
	RaidLoot._lost = int(half.lost)
	if half.shore: _shore = Vector2(half.shore[0], half.shore[1])
	for q: Array in half.stowed:      # under her deck already
		var g := RaidLoot.lay(q[1], Vector3(at.x, -60.0, at.y))
		g.id = q[0]
		g.stowed = true
		if g.node: g.node.visible = false
	for q: Array in half.left:
		if q[0] == "": RaidLoot.chest(Vector3(q[3], q[4], q[5]), q[1], q[2].duplicate(), {"hidden": true})
		else: for c: Dictionary in RaidLoot.chests: if c.get("id", "") == q[0]: c.in = q[2].duplicate()

## What people hide they hide behind a bed. Which beds, and how much, is another thing every time; the others hold nothing.
static func _hide(silver: int, places: int) -> void:
	var L: Array = Village.beds.filter(func(b: Dictionary) -> bool: return Vector2(b.x - at.x, b.z - at.y).length() < 85.0 and _whose(b.x, b.z) == Raid.here and _by_it(b))
	L.shuffle()
	var had := []
	var left := silver
	var n := 0
	for b: Dictionary in L:
		var room: Variant = Houses.room_at(b.x, b.z)
		if room == null or had.any(func(r: Dictionary) -> bool: return is_same(r, room)) or RaidLoot.chests.any(func(c: Dictionary) -> bool: return c.at.distance_to(Vector3(b.x, b.y, b.z)) < 1.6): continue
		had.append(room)
		n += 1
		var here: int = 0 if n > places else left if n == places else clampi(roundi(left * randf_range(0.2, 0.6)), 1, left)
		left -= here
		RaidLoot.chest(Vector3(b.x, b.y, b.z), "Feel under the straw", {"silver": here} if here > 0 else {}, {"hidden": true})
		if n >= places * 2 + 1: break

## Somebody can stand beside this bed: some chambers are filled from wall to wall.
static func _by_it(b: Dictionary) -> bool:
	if Wits.net == null: return true
	var k: int = Wits.net.beside(b.x, b.z, 1.4)
	return k >= 0 and Wits.net.place(k).distance_to(Vector2(b.x, b.z)) < 1.4

## The guarded place a spot is nearest to: Skarvey and Skarvik lie on one island.
static func _whose(x: float, z: float) -> String:
	var best := ""
	var m := 1e9
	for id: String in RaidPlaces.rows():
		var l := RaidPlaces.middle(id).distance_to(Vector2(x, z))
		if l < m:
			m = l
			best = id
	return best if Grounds.on() else RaidPlaces.PART_OF.get(best, best)

static func _w(q: Array) -> Vector2: return at + Vector2(q[0], q[1])

static func _floor(x: float, z: float) -> Vector3:
	var p := Vector3(at.x + x, Land.height(at.x + x, at.y + z), at.y + z)
	p.y = maxf(p.y, Things.slab_at(p.x, p.z, p.y + 0.7))
	return p

## The nearest place one can stand.
static func _free(p: Vector2, r: float) -> Vector2:
	var k: int = Wits.net.near(p.x, p.y, r) if Wits.net else -1
	return Wits.net.place(k) if k >= 0 else p
