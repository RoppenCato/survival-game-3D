class_name HomeGround
extends RefCounted
## What his own home offers those who live there (Robin, 2026-12-31: "Its great if the same system can then also be used for your own village"; how is mine): an Errand.Ground out of what HE has built, by the villages'
## own table. What src/uses.gd knows (benches, the loom, the anvil, a woodpile, a bed of kale) comes by itself; here is what only a home of his has: his fires and the ring round them, his doors, his chests, his tables, his
## pier, a place where two can stand up to each other. Whatever he builds is in use some seconds after it stands.
## In two halves, as src/offers.gd: asks() writes down what stands (the main thread), lay() works it out (a worker). Then over(), a moment on the main thread: which places have a roof.
##
## Kinds of its own, beside those of src/offers.gd: "ring" (round a fire, on the ground), "yard" (two face to face, in the open), "table" (two across a table), "before" (a step from a door, where one sweeps), "gate" (beside a
## door or a gate, looking out), "edge" (on his pier, over the water), "new" (what he built last: src/hird_home.gd puts it there).

const WIDE := 56.0           ## metres from the stone that the net of their ways covers,
const REACH := 42.0          ## and within which they use a thing. Grass, shore and a look out over the water may lie at its edge
const NIGH := 32.0           ## of a view or a landing further off than this only the three nearest are used
const STEP := 0.95           ## a floor higher than this over the land is no floor of theirs: they know no stairs
const STEP_UP := 0.5         ## what is no higher than this over the land one steps up on
const SIDE := 0.2            ## and no thicker than this: a footing's side, not a bench
const HEAD := 1.9            ## so much room he needs to go under a stair
const RING := 1.95           ## so far from the middle of a fire they sit
const APART := 0.78          ## half of what is between two who practise
const SEAT := 0.55           ## and from the middle of a table to him who sits at it (src/doings_more.gd, "tafl")

## Fires: how far from the middle he feeds it, and where the pot stands.
const FIRE := {"hearth": [0.98, 0.82], "hearthB": [1.12, 0.98], "fireC": [1.08, 0.95], "fireS": [1.10, 0.97]}
const FLAT := ["F", "f", "W", "R", "G", "I", "P", "B", "E"]      ## floors, walls and roofs: the net has those from their own lines
const DOORS := ["door", "gate"]
const POURS := {"casks": 0.88, "herbs": 0.95, "kale": 0.95, "plot": 1.87, "tubA": 0.80, "tubB": 0.80}      ## barrels to fill, and what he has planted to water: how far one stands from it
const STORES := {"chest": 0.78, "casks": 0.98, "sacks": 1.0}
const TABLES := ["table", "elmTable"]

static func leaf(k: String) -> bool: return k == "gate" or k.begins_with("door")

# ---------------------------------------------------------------- the main thread's: what stands

static func asks(s: Vector2, boats: Array) -> Dictionary:
	var box := Rect2(s, Vector2.ZERO).grow(WIDE)
	var home := {"x": s.x, "z": s.y, "id": "his"}
	var rows: Array = []
	var things: Array = []
	var slabs: Array = []
	for p: Dictionary in Build.pieces:
		if Vector2(p.x, p.z).distance_to(s) > WIDE: continue
		var pier: bool = p.k in ["pier", "yardP"]
		if pier: slabs.append({"x0": p.x - 1.0, "x1": p.x + 1.0, "z0": p.z - 1.0, "z1": p.z + 1.0, "y": p.y, "a": p.a})
		if not pier and p.y - Land.height(p.x, p.z) > STEP or Vector2(p.x, p.z).distance_to(s) > REACH: continue
		if Uses.PIECE.has(p.k): things.append([Uses.PIECE[p.k], p.x, p.z, p.a])
		if pier or FIRE.has(p.k) or leaf(p.k) or POURS.has(p.k) or STORES.has(p.k) or p.k in TABLES or p.k in ["smithHearth", "stair", "stackA", "stackB"]:
			var on := Vector2(sin(p.a), cos(p.a)) * 1.3
			rows.append({"k": p.k, "at": Vector2(p.x, p.z), "a": p.a, "deck": p.y - Land.height(p.x, p.z) > 0.12, "fore": leaf(p.k) and Build.ceiling(p.x + on.x, p.z + on.y, p.y + 0.3) < 1e8, "back": leaf(p.k) and Build.ceiling(p.x - on.x, p.z - on.y, p.y + 0.3) < 1e8})
	var leaves := rows.filter(func(r: Dictionary) -> bool: return leaf(r.k))
	var low := func(w: Array) -> bool: return w[4] < SIDE and w[5] < Land.height((w[0] + w[2]) / 2.0, (w[1] + w[3]) / 2.0) + STEP_UP      # the side of a footing laid before a door is a step, no wall: nobody of his came into his own house for it. A bench is as low and no step: a post was laid in the middle of one
	var walls := Things.walls_in(box).filter(func(w: Array) -> bool: return not low.call(w) and (w[4] > 0.08 or not leaves.any(func(r: Dictionary) -> bool: return Vector2((w[0] + w[2]) / 2.0, (w[1] + w[3]) / 2.0).distance_to(r.at) < (1.1 if r.k != "gate" else 2.2))))      # a door is no wall to those who open it: their ways ended before every shut one of his
	var solids := Things.solids.filter(func(q: Array) -> bool: return box.has_point(Vector2(q[0], q[1])) and q[4] < Land.height(q[0], q[1]) + 1.6 and (q.size() < 6 or not str(q[5]) in ["arnor", "folk"]))
	var doors := leaves.map(func(r: Dictionary) -> Vector3: return Vector3(r.at.x, r.at.y, r.a))
	var l: Land.Isle = Land.land_at(s.x, s.y)
	var what := Offers.now(box, l, [home], [], walls, {"things": things, "solids": solids, "boats": boats, "mid": s})
	what.things = what.things.filter(func(t: Array) -> bool: return things.any(func(o: Array) -> bool: return o[0] == t[0] and o[1] == t[1] and o[2] == t[2]))      # what stands about by itself is the wild's, or a village's
	what.doors = []
	var steep := PackedVector2Array()      # the steps of a stair too high to step on and too low to go under: their ways led up one and off its side
	for p: Dictionary in Build.pieces:
		if p.k != "stair" or Vector2(p.x, p.z).distance_to(s) > REACH: continue
		for i in range(-8, 9): for j in range(-8, 9):
			var c := Vector2(p.x + i * 0.2, p.z + j * 0.2)
			var up: float = Build.deck(c.x, c.y, p.y + HEAD) - p.y
			if up > STEP_UP and up < HEAD: steep.append(c)
	var large: Array[Vector3] = []      # what stands there and how far round it the ground is felt over: Net.feel goes over every square of it all, two seconds of work in small pieces after each thing he set down
	for q: Array in solids: if q[2] > 0.25: large.append(Vector3(q[0], q[1], q[2] + 1.2))
	for p: Dictionary in Build.pieces: if not Build.FAMILY.get(p.k, "") in FLAT and Vector2(p.x, p.z).distance_to(s) < REACH: large.append(Vector3(p.x, p.z, 1.6))
	return {"s": s, "home": home, "large": large, "rows": rows, "what": what, "steep": steep, "net": [l, box, walls, solids, slabs, doors, s + Vector2(1.5, 1.5)]}

# ---------------------------------------------------------------- the worker's

var g: Errand.Ground
var net: Net
var q: Dictionary
var _walls: Array

static var took := 0.0      ## milliseconds of a worker's (tests)
static func lay(q_: Dictionary) -> Errand.Ground:
	var from := Time.get_ticks_usec()
	var o := HomeGround.new()
	o.q = q_
	o.net = Net.new.callv(q_.net)
	for c: Vector2 in q_.steep:
		var k := o.net.at(c.x, c.y)
		if k >= 0 and o.net.free[k]: o.net.solid(k, true)
	o.g = Offers.lay(o.net, q_.what)
	o._walls = q_.what.walls
	o._only_his()
	for r: Dictionary in q_.rows:
		if FIRE.has(r.k): o._fire(r)
		elif leaf(r.k): o._door(r)
		elif r.k in TABLES: o._table(r)
		elif r.k == "pier" or r.k == "yardP": o._pier(r)
		if STORES.has(r.k): o._before("store", r, STORES[r.k], "set_down")
		if POURS.has(r.k): o._before("pour", r, POURS[r.k], "pour")
		if r.k == "smithHearth": o._forge(r)
		if r.k in ["stackA", "stackB"] and not o.g.has.has("block"): o._block(r)
	o._round_the_fire()
	o._yard()
	o._strolls()
	o._out_of_the_way()
	o._lairs()
	Errand.neighbours(o.g)
	o.g.set_meta("feel", o._to_feel())
	took = (Time.get_ticks_usec() - from) / 1000.0
	return o.g

func _to_feel() -> PackedInt32Array:
	var o := {}
	for v: Vector3 in q.large:
		var n := ceili(v.z / Net.C)
		for j in range(-n, n + 1):
			for i in range(-n, n + 1):
				var k := net.at(v.x + i * Net.C, v.y + j * Net.C)
				if k >= 0 and net.free[k] and net.place(k).distance_to(Vector2(v.x, v.y)) < v.z: o[k] = true
	return PackedInt32Array(o.keys())

## Nobody goes further than his own ground for a seat or a walk.
func _only_his() -> void:
	for k: String in g.has:
		if k in ["shore", "water", "view", "ship"]:      # these he may go further for, but no further than he must
			g.has[k].sort_custom(func(a: Errand.Place, b: Errand.Place) -> bool: return Vector2(a.x, a.z).distance_to(q.s) < Vector2(b.x, b.z).distance_to(q.s))
			var n := 0
			for p: Errand.Place in g.has[k]: if n < 3 or Vector2(p.x, p.z).distance_to(q.s) < NIGH: n += 1
			g.has[k] = g.has[k].slice(0, n)
			continue
		g.has[k] = g.has[k].filter(func(p: Errand.Place) -> bool: return Vector2(p.x, p.z).distance_to(q.s) < REACH)
	for p: Errand.Place in g.has.get("line", []): if p.thing: p.thing.full = false      # it hangs as he set it up

func _put(kind: String, at: Vector2, yaw: float, work := "", thing: Errand.Thing = null) -> Errand.Place:
	var p := Errand.Place.new()
	p.x = at.x
	p.z = at.y
	p.yaw = yaw
	p.work = work
	p.thing = thing
	if thing: thing.kin.append(p)
	Offers.add(g, kind, p)
	return p

static func _thing(n: String, at: Vector2, most: int) -> Errand.Thing:
	var T := Errand.Thing.new()
	T.n = n
	T.at = at
	T.most = most
	return T

## Whether a wall stands between the two.
func _walled(a: Vector2, b: Vector2) -> bool:
	for w: Array in _walls:
		if minf(w[0], w[2]) > maxf(a.x, b.x) + 0.3 or maxf(w[0], w[2]) < minf(a.x, b.x) - 0.3 or minf(w[1], w[3]) > maxf(a.y, b.y) + 0.3 or maxf(w[1], w[3]) < minf(a.y, b.y) - 0.3: continue
		var y := Land.high_on(q.what.l, a.x, a.y)
		if w[5] < y + 0.3 or w[6] > y + 1.7: continue
		if Geometry2D.segment_intersects_segment(a, b, Vector2(w[0], w[1]), Vector2(w[2], w[3])) != null: return true
	return false

## A place where one stands with his hands at a thing: it may be no free square itself, if there is one a step behind it. null: he cannot come there.
func _at_hand(kind: String, thing_at: Vector2, at: Vector2, work: String, thing: Errand.Thing = null) -> Errand.Place:
	var from := Vector2.INF
	if not net.is_free(at.x, at.y):
		var k := net.near(at.x, at.y, 0.8)
		if k < 0: return null
		from = net.place(k)
		if from.distance_to(thing_at) < at.distance_to(thing_at) - 0.35 or _walled(from, at): return null
	if _walled(thing_at.move_toward(at, 0.3), at): return null
	var p := _put(kind, at, atan2(thing_at.x - at.x, thing_at.y - at.y), work, thing)
	p.from = from
	return p

func _before(kind: String, r: Dictionary, far: float, work: String) -> void:
	for side: float in [1.0, -1.0]:
		if _at_hand(kind, r.at, r.at + Vector2(sin(r.a), cos(r.a)) * far * side, work, _thing(r.k, r.at, 1)): return

## Round it on the ground, their feet to it; before it to feed it; and where a pot can stand. A fireplace with a hood has a front only.
func _fire(r: Dictionary) -> void:
	var T := _thing(r.k, r.at, 2)
	var walled: bool = r.k in Hearths.WALLED
	var n := 10
	for i in n:
		var a: float = r.a + i * TAU / n
		if walled and absf(wrapf(a - r.a, -PI, PI)) > 1.1: continue
		var p: Vector2 = r.at + Vector2(sin(a), cos(a)) * RING
		if not net.is_free(p.x, p.y) or _walled(r.at.move_toward(p, 0.75), p): continue
		if g.has.get("seat", []).any(func(o: Errand.Place) -> bool: return Vector2(o.x, o.z).distance_to(p) < 0.85): continue      # nobody sits on the ground against a bench
		_put("ring", p, a + PI, "sit_low")
	for i in 4:
		var a: float = r.a + i * PI / 2.0
		if walled and i: break
		var on := Vector2(sin(a), cos(a))
		_at_hand("fire", r.at, r.at + on * FIRE[r.k][0], "feed_fire", T)
		var p := _at_hand("pot", r.at, r.at + on * FIRE[r.k][1], "stir", T)
		if p:
			p.up = 0.14
			p.more = {"fire": r.at}

## Room to lie on the ground round his fires, for those who have no bed: the flattest there is of it first, nobody across another, nobody in the way of a door. Each: [the middle, which way the feet point, how steep].
func _lairs() -> void:
	var L: Array = []
	var watch: Array = g.has.get("logs", []).slice(0, 1)      # room for the one who keeps awake: a seat by the fire, or the first place on the ground
	for r: Dictionary in q.rows:
		if not FIRE.has(r.k): continue
		for i in 96:
			var a: float = r.a + i % 24 * TAU / 24.0
			if r.k in Hearths.WALLED and absf(wrapf(a - r.a, -PI, PI)) > 1.1: continue
			var out := Vector2(sin(a), cos(a))
			var mid: Vector2 = r.at + out * (2.35 + 0.35 * (i / 24))
			var side := Vector2(out.y, -out.x)
			if not along(mid, a).all(func(p: Vector2) -> bool: return net.is_free(p.x, p.y) and not _in_a_way(p) and not watch.any(func(w: Errand.Place) -> bool: return p.distance_to(Vector2(w.x, w.z)) < 0.7)): continue
			if not [0.55, -0.55].all(func(u: float) -> bool: return net.is_free(mid.x + out.x * u + side.x * 0.3, mid.y + out.y * u + side.y * 0.3) and net.is_free(mid.x + out.x * u - side.x * 0.3, mid.y + out.y * u - side.y * 0.3)): continue
			if _walled(r.at.move_toward(mid, 0.75), mid + out * 0.9): continue
			var h := func(v: Vector2) -> float: return 0.0 if r.deck else Land.high_on(q.what.l, v.x, v.y)
			var rise: float = (h.call(mid + out * 0.8) - h.call(mid - out * 0.8)) / 1.6
			var bank: float = (h.call(mid + side * 0.35) - h.call(mid - side * 0.35)) / 0.7
			var hump: float = absf(h.call(mid) - (h.call(mid + out * 0.8) + h.call(mid - out * 0.8)) / 2.0)
			L.append([mid, a + PI if rise > -0.04 else a, Vector2(rise, bank * 1.5).length() + hump * 2.0, 0.02 * (i / 24)])      # his feet to the fire, but never his head downhill
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[2] + a[3] < b[2] + b[3])
	var best: Array = []
	for o: Array in L:
		if best.size() < 14 and best.all(func(b: Array) -> bool: return apart(o[0], o[1], b[0], b[1]) > ELBOW): best.append(o)
	g.set_meta("lairs", best)

const ELBOW := 0.68          ## so far from one another those who sleep on the ground lie
## Five points of one who lies, from his head to his feet.
static func along(mid: Vector2, a: float) -> Array: return [-0.9, -0.45, 0.0, 0.45, 0.9].map(func(u: float) -> Vector2: return mid + Vector2(sin(a), cos(a)) * u)
static func apart(m: Vector2, a: float, n: Vector2, b: float) -> float:
	var least := INF
	if m.distance_to(n) > 3.0: return least
	for p: Vector2 in along(m, a): for o: Vector2 in along(n, b): least = minf(least, p.distance_to(o))
	return least

func _in_a_way(p: Vector2) -> bool:
	return q.rows.any(func(r: Dictionary) -> bool:
		if r.k == "stair" and p.distance_to(r.at) < 1.9: return true
		if not leaf(r.k) or p.distance_to(r.at) > 3.0: return false
		var o: Vector2 = (p - r.at).rotated(r.a)
		return absf(o.x) < (1.6 if r.k == "gate" else 0.9) and absf(o.y) < 1.9)

## Where they gather: the seats by his fires that look into them, then the ground round them, as many as there may ever be of them.
func _round_the_fire() -> void:
	var ring: Array = g.has.get("ring", [])
	if ring.is_empty(): return
	var logs: Array = []
	for p: Errand.Place in g.has.get("seat", []):
		var at := Vector2(p.x, p.z)
		for r: Dictionary in q.rows:      # a bench has two sides: by a fire one sits with his face to it
			var on := Vector2(sin(p.yaw), cos(p.yaw))
			if not FIRE.has(r.k) or at.distance_to(r.at) > 3.8 or at.direction_to(r.at).dot(on) > -0.3 or net.near(at.x - on.x * 0.7, at.y - on.y * 0.7, 0.4) < 0: continue
			at -= on * 0.1
			p.x = at.x
			p.z = at.y
			p.yaw = wrapf(p.yaw + PI, -PI, PI)
			break
		for r: Dictionary in q.rows:
			if not FIRE.has(r.k) or at.distance_to(r.at) > 3.8 or at.direction_to(r.at).dot(Vector2(sin(p.yaw), cos(p.yaw))) < 0.3 or _walled(r.at.move_toward(at, 0.75), at): continue
			logs.append(p)
			break
	g.has["hearth"] = g.has.get("hearth", []) + ring
	g.has["logs"] = logs if logs.size() >= 8 else logs + ring
	for p: Errand.Place in ring:
		p.home = q.home
		p.sit = true

## Beside the way out, looking at the wall, where a pail is set down; a step before it, where one sweeps; and beside it with one's back to the wall, looking out.
func _door(r: Dictionary) -> void:
	var out := Vector2(sin(r.a), cos(r.a))
	var one_way: bool = r.fore != r.back
	if r.fore and not r.back: out = -out
	var aside := out.orthogonal()
	var wide := 1.25 if r.k != "gate" else 2.1
	for side: float in [1.0, -1.0]:
		var way := atan2(out.x, out.y)
		var a: Vector2 = r.at + out * 0.85 + aside * side * wide
		if one_way and net.is_free(a.x, a.y) and not _walled(r.at + out * 0.5, a): _put("door", a, way + PI).home = q.home
		if one_way:
			var b: Vector2 = r.at + out * 1.9 + aside * side * 1.1
			if net.is_free(b.x, b.y) and not _walled(r.at + out * 0.5, b): _put("before", b, way + PI + 0.5 * signf(side), "sweep", _thing("step", r.at, 1))
		var c: Vector2 = r.at + out * (2.9 if one_way else 0.9) + aside * side * (2.3 if one_way else wide)      # by a gate with his back to it, before a house well out of the way in
		if net.is_free(c.x, c.y) and not _walled(r.at + out * 0.5, c): _put("gate", c, way, "", _thing("gate", r.at, 1))

## Two across it, on stools of their own if he has set out none. Between a wall and a table one squeezes in from its end.
func _table(r: Dictionary) -> void:
	var T := _thing(r.k, r.at, 2)
	for turn: float in [0.0, PI / 2.0]:
		var two := []
		for side: float in [1.0, -1.0]:
			var on: Vector2 = Vector2(sin(r.a + turn), cos(r.a + turn)) * side
			var at: Vector2 = r.at + on * SEAT
			var k := net.near(at.x + on.x * 0.55, at.y + on.y * 0.55, 0.6)
			if k < 0 or _walled(at, net.place(k)): k = net.near(at.x, at.y, 1.15)
			if k < 0 or _walled(at, net.place(k)) or _walled(r.at, at + on * 0.2) or net.place(k).distance_to(r.at) < 0.5: break
			two.append([at, net.place(k), atan2(-on.x, -on.y)])
		if two.size() < 2: continue
		for t: Array in two:
			var p := _put("table", t[0], t[2], "tafl", T)
			p.sit = true
			p.from = t[1]
			p.up = Build.TOPS.table - 0.77
			p.more = {"stool": true}
		return

## His hearth with the bellows by it (the board at its right), beside his anvil.
func _forge(r: Dictionary) -> void:
	var T := _thing("smithHearth", r.at, 1)
	var on := Vector2(sin(r.a), cos(r.a))
	var side := Vector2(cos(r.a), -sin(r.a))
	var p := _at_hand("bellows", r.at + side * 1.15, r.at + side * 1.15 + on * 0.85, "bellows", T)
	if p: p.yaw = r.a + PI

## The end of his pier and its sides: one sits there with a net, or looks out.
func _pier(r: Dictionary) -> void:
	for i in 4:
		var a: float = r.a + i * PI / 2.0
		var on := Vector2(sin(a), cos(a))
		var over: Vector2 = r.at + on * 1.8
		if net.is_free(over.x, over.y): continue
		var at: Vector2 = r.at + on * 0.35
		if net.is_free(at.x, at.y): _put("edge", at, a, "sit_low").sit = true

## A chopping block of theirs by his woodpile, where there is room to swing an axe.
func _block(r: Dictionary) -> void:
	var on := Vector2(sin(r.a), cos(r.a))
	var side := Vector2(cos(r.a), -sin(r.a))
	for o: Vector2 in [Vector2(0.9, 2.5), Vector2(-0.9, 2.5), Vector2(0, 2.9), Vector2(1.9, 2.2), Vector2(-1.9, 2.2), Vector2(0, 3.6), Vector2(2.4, 1.2), Vector2(-2.4, 1.2)]:
		var at: Vector2 = r.at + side * o.x + on * o.y
		if not _room(at, 1.3) or _walled(r.at + on * 0.7, at): continue
		var T := _thing("choppingBlock", at, 1)
		for i in 4:
			var a: float = r.a + i * PI / 2.0
			var p := _put("block", at + Vector2(sin(a), cos(a)) * 1.05, a + PI, "split", T)
			p.tool = "stoneAxe"
		return

func _room(at: Vector2, r: float) -> bool:
	var y := Land.high_on(q.what.l, at.x, at.y)
	if not net.is_free(at.x, at.y): return false
	for i in 8:
		var o := at + Vector2.from_angle(i * PI / 4.0) * r
		if not net.is_free(o.x, o.y) or absf(Land.high_on(q.what.l, o.x, o.y) - y) > 0.45: return false
	return not q.rows.any(func(d: Dictionary) -> bool: return leaf(d.k) and d.at.distance_to(at) < r + 1.3)

## Open ground where two can go at each other, not far from the middle and not too near it.
func _yard() -> void:
	var best := Vector2.INF
	var m := INF
	for i in 160:
		var r: float = 4.0 + 18.0 * sqrt(i / 160.0)
		var at: Vector2 = q.s + Vector2.from_angle(i * 2.39996) * r
		if not _room(at, 2.1): continue
		var d := absf(r - 9.0)
		for f: Dictionary in q.rows: if FIRE.has(f.k): d += 0.4 * absf(f.at.distance_to(at) - 7.0)
		if d < m:
			m = d
			best = at
	if best == Vector2.INF: return
	var T := _thing("yard", best, 2)
	var a := atan2(q.s.x - best.x, q.s.y - best.y) + PI / 2.0      # across the way one looks at them from his fire
	for side: float in [1.0, -1.0]: _put("yard", best + Vector2(sin(a), cos(a)) * APART * side, a + (PI if side > 0.0 else 0.0), "spar", T)

## Here and there on open ground, his face to what there is to look at: his house, his fire, his stone. The villages have them along their paths, and he has none.
func _strolls() -> void:
	var L: Array[Vector2] = []
	for i in 260:
		if L.size() >= 18: break
		var at: Vector2 = q.s + Vector2.from_angle(i * 2.39996) * (3.0 + 23.0 * sqrt(i / 260.0))
		if not _room(at, 0.7) or L.any(func(o: Vector2) -> bool: return o.distance_to(at) < 4.6): continue
		L.append(at)
		var to: Vector2 = q.s
		for r: Dictionary in q.rows: if at.distance_to(r.at) > 3.0 and (at.distance_to(r.at) < at.distance_to(to) or at.distance_to(to) < 3.0): to = r.at
		_put("stroll", at, atan2(to.x - at.x, to.y - at.y) + 0.5 * sin(i * 1.7))

## Nobody stands in a doorway or at a stair's foot.
func _out_of_the_way() -> void:
	for k: String in g.has:
		if k in ["shore", "water"]: continue
		g.has[k] = g.has[k].filter(func(p: Errand.Place) -> bool:
			var at := Vector2(p.x, p.z)
			for r: Dictionary in q.rows:
				if r.k == "stair" and at.distance_to(r.at) < 1.9: return false
				if not leaf(r.k) or at.distance_to(r.at) > 3.0: continue
				var o: Vector2 = (at - r.at).rotated(r.a)      # as the door sees it: its wall along x
				if absf(o.x) < (1.6 if r.k == "gate" else 0.75) and absf(o.y) < 1.5: return false
			return true)

# ---------------------------------------------------------------- the main thread again

## Which places have his roof over them: they are the ones for when it rains.
static func over(ground: Errand.Ground) -> void:
	var seen := {}
	for k: String in ground.has:
		for p: Errand.Place in ground.has[k]:
			if seen.has(p): continue
			seen[p] = true
			var y := maxf(Land.height(p.x, p.z), Build.deck(p.x, p.z, Land.height(p.x, p.z) + STEP))
			p.open = p.open and Build.ceiling(p.x, p.z, y + 0.6) > 1e8
	for p: Errand.Place in ground.has.get("ring", []): if not p.open: ground.has.get_or_add("eaves", []).append(p)      # under a roof two can stand and talk while it rains
