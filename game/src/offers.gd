class_name Offers
extends RefCounted
## What a ground offers its people: laid out once for a village, a home or a camp out of what stands there (src/uses.gd) and how the land lies, as an Errand.Ground. In two halves, for a worker must read nothing that changes:
## now() writes down what stands (the main thread, a millisecond), lay() works it out (a worker, with the net of ways).
##
## Kinds of ground, beside the things: "door" (before the wall by one's own door), "shore" (the water's edge, where one kneels), "water" (the same by a brook or a lake), "view" (where one looks out over the sea), "meadow" (grass to mow), "stroll" (anywhere
## along the ways), "eaves" (dry under a roof's edge, two and two), "ship" (by a moored boat, or a jetty's end), "store" (in at a storehouse's door).
## And room for what is done together or brought along (_room; Graham, the same day): "sill" (beside one's own door, along the front: who sweeps there), "nail" (on the wall by it, where a lantern hangs of an evening), "hens" (before the hens),
## "dice", "glima", "ball" (two and two, facing, so far apart as it wants: APART), "tafl" (two seats with a table between), "ringside" (round those who wrestle), "cones" (three children in a ring), "shafts", "stand" and "cartside" (a cart's stand: who takes it, who brings it, who unloads it), "jetty" (a stool out on the pier).
## What is put there for it (a cart, a lantern, a stool, a table) Traces shows as long as its Thing is full.

const C := 4.0

## box: the ground; homes: the lots people live in; lots: all of them there; more: {fires, plots, boats: rows with x and z; pier, altar: such a row; mid: where they come together (Vector2); things: [[a name of uses.gd, x, z, turned], ...] beside what Things has}
static func now(box: Rect2, l: Land.Isle, homes: Array, lots: Array, walls: Array, more := {}) -> Dictionary:
	var L := []
	for n: String in Things.kinds:
		if not Uses.has(n): continue
		for i in Things.count(n):
			var k := Things.index(n, i)
			var a := k * 16
			if Things.off[k] == 0 and box.has_point(Vector2(Things.raw[a + 9], Things.raw[a + 11])): L.append([n, Things.raw[a + 9], Things.raw[a + 11], atan2(Things.raw[a + 6], Things.raw[a + 8]), Things.raw[a + 10]])
	for t: Array in more.get("things", []): L.append(t + [Land.height(t[1], t[2])])
	var doors := []
	for d: Village.Door in Village.doors: if box.has_point(Vector2(d.x, d.z)): doors.append([d.x, d.z, d.a, d.lot])
	var hens := []
	for b in Beasts.list: if b.k == "hen" and box.has_point(Vector2(b.hx, b.hz)): hens.append(Vector2(b.hx, b.hz))
	return {"box": box, "l": l, "homes": homes, "lots": lots, "walls": walls, "things": L, "doors": doors, "more": more, "hens": hens}

static func lay(net: Net, q: Dictionary) -> Errand.Ground:
	var o := Offers.new()
	o.net = net
	o.q = q
	o.l = q.l
	o.g = Errand.Ground.new()
	o.g.net = net
	o.r.seed = int(q.box.position.x * 7.0 + q.box.position.y)
	for w: Array in q.walls:
		for i in range(floori(minf(w[0], w[2]) / C), floori(maxf(w[0], w[2]) / C) + 1):
			for j in range(floori(minf(w[1], w[3]) / C), floori(maxf(w[1], w[3]) / C) + 1): o.walls.get_or_add(Vector2i(i, j), []).append(w)
	o._things()
	o._doors()
	o._land()
	o._eaves()
	o._landing()
	o._paving()
	o._room()
	return o.g

## One more place, by hand: a stall's keeper, an altar.
static func add(g: Errand.Ground, kind: String, p: Errand.Place) -> void:
	p.is_ = kind
	g.has.get_or_add(kind, []).append(p)

# ---------------------------------------------------------------- the worker's

var net: Net
var q: Dictionary
var l: Land.Isle
var g: Errand.Ground
var walls := {}
var r := RandomNumberGenerator.new()

func _put(kind: String, x: float, z: float, yaw: float, work := "") -> Errand.Place:
	var p := Errand.Place.new()
	p.x = x
	p.z = z
	p.yaw = yaw
	p.work = work
	_whose(p, x, z)
	add(g, kind, p)
	return p

func _whose(p: Errand.Place, x: float, z: float) -> void:
	var room: Variant = Houses.room_at(x, z)
	p.open = room == null
	if room == null or not room.get("lot"): return
	p.home = room.lot
	p.shared = room.lot.id in Uses.SHARED and not q.homes.any(func(h: Variant) -> bool: return Errand.same(h, room.lot))

## Whether a wall stands between two places, or the second is in one.
func _walled(a: Vector2, b: Vector2) -> bool:
	var y := maxf(Land.high_on(l, a.x, a.y), Land.high_on(l, b.x, b.y))
	var m := (a + b) / 2.0
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			for w: Array in walls.get(Vector2i(floori(m.x / C) + i, floori(m.y / C) + j), []):
				if w[5] < y + 0.3 or w[6] > y + 1.5: continue
				var u := Vector2(w[0], w[1])
				var v := Vector2(w[2], w[3])
				if Geometry2D.segment_intersects_segment(a, b, u, v) != null or Geometry2D.get_closest_point_to_segment(b, u, v).distance_to(b) < w[4] + 0.12: return true
	return false

func _things() -> void:
	for t: Array in q.things:
		if absf(t[4] - Land.high_on(l, t[1], t[2])) > 1.6 and Houses.room_at(t[1], t[2]) == null: continue
		_thing(t[0], Vector2(t[1], t[2]), t[3], t[4])

func _thing(n: String, at: Vector2, turned: float, y: float) -> void:
	var T := Errand.Thing.new()
	T.n = n
	T.at = at
	var room: Variant = Houses.room_at(at.x, at.y)
	var foot := maxf(Land.high_on(l, at.x, at.y), room.y if room else -INF)
	if absf(y - foot) > 0.7: return      # on a loft, or on a shelf
	if room and room.get("lot") and not room.lot.id in Uses.SHARED and not q.homes.any(func(h: Variant) -> bool: return Errand.same(h, room.lot)): return      # a house nobody we know lives in
	for u: Dictionary in Uses.of(n):
		if u.get("out") and room != null: continue
		T.most = maxi(T.most, u.get("most", 1))
		T.full = u.get("full", false)
		for s: Array in u.at:
			var p := at + Vector2(s[0], s[1]).rotated(-turned)
			var from := Vector2.INF
			var sit: bool = u.get("sit", false)
			var yaw := turned + deg_to_rad(s[2])
			if sit:
				var before := net.near(p.x + sin(yaw) * 0.6, p.y + cos(yaw) * 0.6, 0.7)
				if before < 0: continue
				from = net.place(before)
				if _walled(p, from): continue
			elif not net.is_free(p.x, p.y):
				var k := net.near(p.x, p.y, 0.62)
				if k < 0: continue
				var to := net.place(k)
				if to.distance_to(at) > p.distance_to(at) + 0.5 or absf(wrapf(atan2(at.x - to.x, at.y - to.y) - yaw, -PI, PI)) > 0.9 and n != "forge": continue
				if u.is == "wares" and _in_another(p, at, y) and to.distance_to(p) < 0.55:      # who only looks at the goods stands half a pace back, clear of the stall's own posts and boards
					p = to
					yaw = atan2(at.x - to.x, at.y - to.y)
				elif _walled(to, p) or _in_another(p, at, y): continue
				else: from = to      # the hands are to meet it: he goes there by the ways and takes the last step up to it
			if not sit and _walled(at.move_toward(p, 0.9 if u.is == "wares" else 0.3), p): continue      # (a buyer has the stall's own counter before him: in the city no stall had a place for one)
			if not sit and not is_same(_lot(p), _lot(at)): continue
			if absf(Land.high_on(l, p.x, p.y) - Land.high_on(l, at.x, at.y)) > 0.55 and room == null: continue
			var o := _put(u.is, p.x, p.y, yaw, u.get("do", ""))
			o.tool = u.get("tool", "")
			o.sit = sit
			o.high = u.get("high", 0.45)
			o.up = u.get("up", 0.0)
			o.from = from
			o.thing = T
			T.kin.append(o)

func _lot(p: Vector2) -> Variant:
	var room: Variant = Houses.room_at(p.x, p.y)
	return Vector2(room.lot.x, room.lot.z) if room and room.get("lot") else null

func _doors() -> void:
	for d: Array in q.doors:
		var at := Vector2(d[0], d[1])
		var lives: bool = q.homes.any(func(h: Variant) -> bool: return Errand.same(h, d[3]))
		var out := Vector2(sin(d[2]), cos(d[2]))
		if lives:
			for side: float in [1.25, -1.25]:      # beside the way out, not in it
				var p := at + out * 0.85 + out.orthogonal() * side
				var k := net.near(p.x, p.y, 0.5)
				if k < 0: continue
				p = net.place(k)
				if _walled(at + out * 0.5, p) or Houses.room_at(p.x, p.y) != null: continue
				var o := _put("door", p.x, p.y, d[2] + PI)
				o.home = d[3]
			_by_the_door(at, out, d[3])
		elif d[3].id in ["store", "warehouse", "boathouse", "shed", "byre"]:
			var p := at - out * 1.3
			var k := net.near(p.x, p.y, 0.6)
			if k < 0 or _walled(at, net.place(k)): continue
			p = net.place(k)
			_put("store", p.x, p.y, d[2] + PI)

## What the land itself is good for, felt over by squares.
func _land() -> void:
	var mid: Vector2 = q.more.get("mid", q.box.get_center())
	var meadow: Array[Vector2] = []
	var ways: Array[Vector2] = []
	var shore: Array = []
	var hay: Array = g.has.get("hay", [])
	for j in range(1, int(q.box.size.y / 1.5)):
		for i in range(1, int(q.box.size.x / 1.5)):
			var p := Vector2(q.box.position.x + (i + r.randf_range(-0.3, 0.3)) * 1.5, q.box.position.y + (j + r.randf_range(-0.3, 0.3)) * 1.5)
			var k := net.at(p.x, p.y)
			if k < 0 or net.free[k] == 0: continue
			var s := Land.shore_on(l, p.x, p.y)
			if s < 4.2 and not _near(shore, p, 4.5): _to_the_sea(p, s, shore)
			if shore.size() < 24 and s > 4.0 and Land.fresh(p.x, p.y) == null: _to_a_brook(p, shore)
			var room: Variant = Houses.room_at(p.x, p.y)
			if room != null: continue
			if net.way[k] == 1:
				ways.append(p)
				continue
			if not q.more.get("town") and s > 6.0 and p.distance_to(mid) > 11.0 and _open(p) and _grass(p): meadow.append(p)
	# grass is mown by the haystacks first, else wherever there is room, a dozen places in all
	meadow.sort_custom(func(a: Vector2, b: Vector2) -> bool: return _from(hay, a, mid) < _from(hay, b, mid))
	var L: Array[Vector2] = []
	for p in meadow:
		if L.size() >= 14: break
		if L.any(func(o: Vector2) -> bool: return o.distance_to(p) < 4.5): continue
		L.append(p)
		_put("meadow", p.x, p.y, r.randf() * TAU)
	# somewhere along the ways, not before a door
	ways = _shuffled(ways)
	L = []
	for p in ways:
		if L.size() >= 70: break
		if L.any(func(o: Vector2) -> bool: return o.distance_to(p) < 6.0) or q.doors.any(func(d: Array) -> bool: return absf(d[0] - p.x) < 1.7 and absf(d[1] - p.y) < 1.7): continue
		if not q.homes.any(func(h: Variant) -> bool: return h != null and absf(h.x - p.x) < 40.0 and absf(h.z - p.y) < 40.0) and p.distance_to(mid) > 40.0: continue
		L.append(p)
		var to := mid - p if p.distance_to(mid) > 3.0 else Vector2(r.randf() - 0.5, r.randf() - 0.5)
		_put("stroll", p.x, p.y, atan2(to.x, to.y) + r.randf_range(-0.6, 0.6))

func _shuffled(L: Array[Vector2]) -> Array[Vector2]:
	for i in range(L.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var a := L[i]
		L[i] = L[j]
		L[j] = a
	return L

static func _near(L: Array, p: Vector2, far: float) -> bool: return L.any(func(o: Vector2) -> bool: return o.distance_to(p) < far)

static func _from(hay: Array, p: Vector2, mid: Vector2) -> float:
	var m := p.distance_to(mid) + 40.0
	for h: Errand.Place in hay: m = minf(m, p.distance_to(Vector2(h.x, h.z)))
	return m

## Nothing laid, nothing trodden (Land.kind_at, which a worker may not ask: the game's own frame shares what it found last).
func _grass(p: Vector2) -> bool:
	var k := Land._bit(l, p.x, p.y)
	if k < 0 or l.paint[k] > 128 or l.paint[k + 1] > 128: return false
	return l.laid.is_empty() or range(4).all(func(i: int) -> bool: return l.laid[k + i] <= 128)

## Grass on all sides, even enough, for a scythe's swing.
func _open(p: Vector2) -> bool:
	var y := Land.high_on(l, p.x, p.y)
	for i in 8:
		var o := p + Vector2.from_angle(i * PI / 4.0) * 1.7
		var k := net.at(o.x, o.y)
		if k < 0 or net.free[k] == 0 or net.way[k] == 1 or absf(Land.high_on(l, o.x, o.y) - y) > 0.5: return false
	return true

## Down to the water from a free square by it.
func _to_the_sea(p: Vector2, s: float, shore: Array) -> void:
	var down := Vector2(Land.shore_on(l, p.x - 0.8, p.y) - Land.shore_on(l, p.x + 0.8, p.y), Land.shore_on(l, p.x, p.y - 0.8) - Land.shore_on(l, p.x, p.y + 0.8))
	if down.length() < 0.6: return
	down = down.normalized()
	if g.has.get("view", []).size() < 9 and not _near(g.has.get("view", []).map(func(o: Errand.Place) -> Vector2: return Vector2(o.x, o.z)), p, 11.0): _put("view", p.x, p.y, atan2(down.x, down.y))
	if shore.size() >= 24: return
	for i in range(1, 9):
		var at := p + down * i * 0.5
		if Land.shore_on(l, at.x, at.y) > 0.55: continue
		if Land.high_on(l, at.x, at.y) > 0.5 or Land.high_on(l, at.x, at.y) < -0.12 or _walled(p, at) or _in_the_way(p, at): return
		var o := _put("shore", at.x, at.y, atan2(down.x, down.y), "wash")
		o.from = p
		shore.append(p)
		return

func _to_a_brook(p: Vector2, shore: Array) -> void:
	for i in 4:
		var to := Vector2.from_angle(i * PI / 2.0)
		var y: Variant = Land.fresh(p.x + to.x * 1.6, p.y + to.y * 1.6)
		if y == null or _near(shore, p, 4.5): continue
		var u := 1.6
		while u > 0.1 and Land.fresh(p.x + to.x * u, p.y + to.y * u) != null: u -= 0.1
		var at := p + to * maxf(0.0, u - 0.25)
		if absf(Land.high_on(l, at.x, at.y) - y) > 0.5 or _walled(p, at) or _in_the_way(p, at): continue
		for k: String in ["shore", "water"]:
			var o := _put(k, at.x, at.y, atan2(to.x, to.y), "wash" if k == "shore" else "dip")
			if not net.is_free(at.x, at.y): o.from = p
		shore.append(p)
		return

## A place that is no free ground because of the thing itself will do; because of something else that stands there it will not.
func _in_another(p: Vector2, thing: Vector2, y: float) -> bool:
	return q.more.get("solids", []).any(func(s: Array) -> bool: return Vector2(s[0], s[1]).distance_to(p) < s[2] + 0.12 and Vector2(s[0], s[1]).distance_to(thing) > 0.35 and s[3] > y + 0.35 and s[4] < y + 1.2)

## Something stands between a place and the water: a boat, a rock.
func _in_the_way(a: Vector2, b: Vector2) -> bool:
	return q.more.get("solids", []).any(func(s: Array) -> bool: return absf(s[0] - b.x) < 5.0 and absf(s[1] - b.y) < 5.0 and Geometry2D.get_closest_point_to_segment(Vector2(s[0], s[1]), a, b).distance_to(Vector2(s[0], s[1])) < s[2] + 0.3)

## Two and two along a house's sides, close in under the roof's edge.
func _eaves() -> void:
	var n := 0
	for room: Dictionary in Houses.rooms:
		if n > 40: return
		if not room.get("lot") or not q.box.has_point(Vector2(room.lot.x, room.lot.z)) or room.eave - room.y > 4.5: continue
		if not q.homes.any(func(h: Variant) -> bool: return Errand.same(h, room.lot)) and not room.lot.id in ["store", "byre", "boathouse", "smithy", "stable"]: continue
		var had := 0
		for side: float in [1.0, -1.0]:
			for u: float in [0.5, 0.25, 0.75]:
				if had >= 2: break
				var two: Array[Vector2] = []
				for off: float in [-0.55, 0.55]:
					var a: Vector2
					if room.along: a = Vector2(lerpf(room.x0, room.x1, u) + off, (room.z1 if side > 0 else room.z0) + side * 0.48)
					else: a = Vector2((room.x1 if side > 0 else room.x0) + side * 0.48, lerpf(room.z0, room.z1, u) + off)
					var p := Houses.out_of(room, a.x, a.y)
					var b := a + (Vector2(0, side) if room.along else Vector2(side, 0)) * 0.6
					var before := Houses.out_of(room, b.x, b.y)
					var k := net.near(before.x, before.y, 0.6)
					if k < 0 or Houses.room_at(p.x, p.y) != null or _walled(net.place(k), p) or absf(Land.high_on(l, p.x, p.y) - room.y) > 0.8 or q.doors.any(func(d: Array) -> bool: return absf(d[0] - p.x) < 1.1 and absf(d[1] - p.y) < 1.1): break
					if not net.is_free(p.x, p.y) and net.place(k).distance_to(p) > 1.0: break
					two.append(p)
				if two.size() < 2: continue
				had += 1
				n += 1
				for i in 2:
					var o := _put("eaves", two[i].x, two[i].y, 0.0)
					var out := two[i] - Houses.out_of(room, (room.x0 + room.x1) / 2.0, (room.z0 + room.z1) / 2.0)
					var along := two[1 - i] - two[i]
					var face := along.orthogonal() if along.orthogonal().dot(out) > 0.0 else -along.orthogonal()
					var to := face.normalized() + along.normalized() * 0.7
					o.yaw = atan2(to.x, to.y)
					o.open = false
					o.home = null
					var k := net.near(two[i].x + face.normalized().x * 0.6, two[i].y + face.normalized().y * 0.6, 0.6)
					if not net.is_free(two[i].x, two[i].y) and k >= 0: o.from = net.place(k)

## Out on a market's paving, where it is wide and near the middle of the stalls: threes in a ring, where people stand together, clear of the goods, the seats and the doors.
func _paving() -> void:
	var stalls := {}
	for p: Errand.Place in g.has.get("behind", []): if p.thing: stalls[p.thing] = true
	if stalls.size() < Errand.STALLS or not q.more.has("mid"): return
	var had: Array[Vector2] = []
	for k: String in ["wares", "deal", "behind", "seat", "water", "pour", "tub", "fire", "logs", "board"]: for p: Errand.Place in g.has.get(k, []): had.append(Vector2(p.x, p.z))
	for d: Array in q.doors: had.append(Vector2(d[0], d[1]))
	var mid := Vector2.ZERO
	for T: Errand.Thing in stalls: mid += T.at / stalls.size()
	var wide := {}      # how wide it is round each, in metres, and how near the middle
	for i in range(-19, 20): for j in range(-19, 20):
		var p := mid + Vector2(i, j)
		if Vector2(i, j).length() > 19.0 or Houses.room_at(p.x, p.y) != null or _near(had, p, 1.9): continue
		var m := 1.3
		while m < 3.6 and range(12).all(func(n: int) -> bool: return net.is_free(p.x + cos(n * PI / 6.0) * m, p.y + sin(n * PI / 6.0) * m)): m += 0.6
		if m > 1.3: wide[p] = m - 0.14 * Vector2(i, j).length() + r.randf() * 0.4
	var L: Array = wide.keys()
	L.sort_custom(func(a: Vector2, b: Vector2) -> bool: return wide[a] > wide[b])
	var on: Array[Vector2] = []
	for p: Vector2 in L:
		if on.size() >= 8: break
		if _near(on, p, 4.0): continue
		on.append(p)
		var T := Errand.Thing.new()
		T.n = "paving"
		T.at = p
		T.most = 3
		var turned := r.randf() * TAU
		for n in 3:
			var a := turned + n * TAU / 3.0
			var o := _put("paving", p.x + sin(a) * 0.62, p.y + cos(a) * 0.62, a + PI)
			o.thing = T
			T.kin.append(o)

func _landing() -> void:
	for b: Dictionary in q.more.get("boats", []):
		var k := net.near(b.x, b.z, 7.0)
		if k < 0: continue
		var p := net.place(k)
		_put("ship", p.x, p.y, atan2(b.x - p.x, b.z - p.y))
	var e: Variant = q.more.get("pier")
	if e:
		var k := net.near(e.x - e.dx * 0.8, e.z - e.dz * 0.8, 1.2)
		if k >= 0:
			var p := net.place(k)
			_put("ship", p.x, p.y, atan2(e.dx, e.dz))
			_put("view", p.x, p.y, atan2(e.dx, e.dz))
	var a: Variant = q.more.get("altar")
	if a:
		var k := net.near(a.x + 1.9, a.z + 1.4, 1.6)
		if k >= 0: _put("altar", net.place(k).x, net.place(k).y, atan2(a.x - net.place(k).x, a.z - net.place(k).y), "bless")

# ---------------------------------------------------------------- room for what is done together, or brought along

const APART := {"dice": 0.96, "glima": 0.86, "ball": 3.4}      ## how far from one to the other (DoingsOf.PLACE)
const STANDS := 3                 ## a cart's stands, at the most; one cart goes between them
const HANGS := 1.80               ## how high a lantern hangs

func _thing_of(n: String, at: Vector2, most := 1, full := false) -> Errand.Thing:
	var t := Errand.Thing.new()
	t.n = n
	t.at = at
	t.most = most
	t.full = full
	return t

## Its place at that thing. No house's: whoever likes comes there.
func _at(t: Errand.Thing, kind: String, p: Vector2, yaw: float, work := "", home: Variant = null) -> Errand.Place:
	var o := _put(kind, p.x, p.y, yaw, work)
	o.home = home
	o.thing = t
	t.kin.append(o)
	return o

## Open ground, not before a door, and none of a cart's stand.
## (A square may be free and a fence run through its corner: who fed the hens at Breihaug stood in it, and could not get loose till morning.)
func _clear(p: Vector2, door := 2.0) -> bool:
	return net.is_free(p.x, p.y) and not _walled(p + Vector2(0.02, 0.0), p) and Houses.room_at(p.x, p.y) == null and not q.doors.any(func(d: Array) -> bool: return Vector2(d[0], d[1]).distance_to(p) < door) \
		and not g.has.get("stand", []).any(func(s: Errand.Place) -> bool: return Vector2(s.x - sin(s.yaw), s.z - cos(s.yaw)).distance_to(p) < 2.4)

## Beside his own door: who sweeps before it stands at its side and looks along the front; and the nail his lantern hangs on, in the wall a pace from the doorpost (not in a town, which has its own lanterns).
func _by_the_door(at: Vector2, out: Vector2, home: Variant) -> void:
	var along := out.orthogonal()
	var y := Land.high_on(l, at.x + out.x, at.y + out.y)
	for side: float in [1.0, -1.0]:
		var p := at + out * 1.10 + along * side * 1.15
		if not net.is_free(p.x, p.y) or _walled(at + out * 0.7, p) or Houses.room_at(p.x, p.y) != null: continue
		_at(_thing_of("sill", p), "sill", p, atan2(-along.x * side + out.x * 0.12, -along.y * side + out.y * 0.12), "sweep", home)
		break
	if q.more.get("town"): return
	for side: float in [-1.0, 1.0]:
		for far: float in [0.95, 1.25, 1.6]:
			var a := at + along * side * far + out * 1.6
			var b := at + along * side * far - out * 0.7
			var m := INF
			var n := out
			for i in [-1, 0, 1]:
				for j in [-1, 0, 1]:
					for w: Array in walls.get(Vector2i(floori(at.x / C) + i, floori(at.y / C) + j), []):
						if w[4] > 0.4 or w[5] < y + HANGS + 0.15 or w[6] > y + HANGS - 0.4: continue
						var u := Vector2(w[0], w[1])
						var v := Vector2(w[2], w[3])
						var x: Variant = Geometry2D.segment_intersects_segment(a, b, u, v)
						if x == null or a.distance_to(x) - w[4] > m: continue
						m = a.distance_to(x) - w[4]
						n = (v - u).orthogonal().normalized()
						if n.dot(out) < 0.0: n = -n
			if m == INF or m < 0.6 or n.dot(out) < 0.95: continue
			var on := a.move_toward(b, m)
			var stands := on + n * 0.50
			var k := net.near(stands.x, stands.y, 0.7)
			if k < 0 or _walled(net.place(k), stands) or Houses.room_at(stands.x, stands.y) != null or absf(Land.high_on(l, stands.x, stands.y) - y) > 0.25: continue
			var o := _at(_thing_of("nail", on + n * 0.06), "nail", stands, atan2(-n.x, -n.y), "hang_lantern", home)
			if not net.is_free(stands.x, stands.y): o.from = net.place(k)
			return

func _room() -> void:
	var mid: Vector2 = q.more.get("mid", q.box.get_center())
	_hens()
	if not q.more.has("town"): return      # what comes next is a village's; his own home has what he has set down there
	_cart(mid)
	for kind: String in APART: _pairs(kind, mid)
	_table(mid)
	_ring(mid)
	for k: String in ["stroll", "meadow", "paving"]: if g.has.has(k): g.has[k] = g.has[k].filter(func(p: Errand.Place) -> bool: return net.is_free(p.x, p.z))
	var e: Variant = q.more.get("pier")
	if e:
		for far: float in [3.4, 5.0, 2.2]:
			var p := Vector2(e.x - e.dx * far + e.dz * 0.35, e.z - e.dz * far - e.dx * 0.35)
			if not net.is_free(p.x, p.y): continue
			var o := _at(_thing_of("jettySeat", p, 1, true), "jetty", p, atan2(-e.dz, e.dx), "net")
			o.sit = true
			break

## Before the hens, wherever they are kept: two paces from where they go about, with the face to them.
func _hens() -> void:
	var L: Array = q.hens
	if L.is_empty(): return
	var m := Vector2.ZERO
	for h: Vector2 in L: m += h / L.size()
	var n := 0
	for i in 12:
		var a := i * TAU / 12.0
		var p := m + Vector2(sin(a), cos(a)) * 1.9
		if n >= 2 or not _clear(p, 1.6) or not net.is_free(m.x, m.y): continue
		if n and Vector2(g.has.hens[0].x, g.has.hens[0].z).distance_to(p) < 1.8: continue
		n += 1
		_put("hens", p.x, p.y, atan2(m.x - p.x, m.y - p.y), "scatter").home = null

## Two and two, face to face, nearest the middle first: at dice on trodden ground, at wrestling and with a ball on grass.
func _pairs(kind: String, mid: Vector2) -> void:
	var far: float = APART[kind]
	var n := 0
	for i in 160:
		if n >= 3: return
		var to := Vector2.from_angle(r.randf() * TAU) * (3.4 + sqrt(i / 160.0) * 20.0)
		var m := mid + to
		var a := floorf(r.randf() * 4.0) * PI / 2.0 + r.randf_range(-0.3, 0.3)      # nearly along the squares: else each is the other's neighbour (Errand.neighbours)
		var half := Vector2(sin(a), cos(a)) * far / 2.0
		if not _clear(m) or not _clear(m + half) or not _clear(m - half) or not _clear(m + half.orthogonal()) or not _clear(m - half.orthogonal()) or absf(Land.high_on(l, m.x + half.x, m.y + half.y) - Land.high_on(l, m.x - half.x, m.y - half.y)) > 0.10 * far: continue
		if not q.more.get("town") and _grass(m) == (kind == "dice"): continue
		if kind == "ball" and not net.clear(m - half, m + half): continue
		if g.has.get(kind, []).any(func(s: Errand.Place) -> bool: return Vector2(s.x, s.z).distance_to(m) < 9.0) or _near(_all_near(m), m, 1.4): continue
		n += 1
		var t := _thing_of(kind, m, 2)
		_at(t, kind, m + half, a + PI, kind)
		_at(t, kind, m - half, a, kind + "_other" if kind == "dice" else kind)
		if kind != "glima": continue
		var ring := _thing_of("ringside", m, 3)
		for b: float in [0.9, 1.6, 2.2, -0.9, -1.6, -2.2]:      # those who look on, at both sides
			var p := m + Vector2(sin(a + b), cos(a + b)) * 2.5
			if _clear(p) and not ring.kin.any(func(o: Errand.Place) -> bool: return Vector2(o.x, o.z).distance_to(p) < 1.2): _at(ring, "ringside", p, atan2(m.x - p.x, m.y - p.y), "clap")

## A table with a stool at either side, near the middle, where two sit over a board (Traces shows it). People go round it.
func _table(mid: Vector2) -> void:
	for i in 160:
		var m := mid + Vector2.from_angle(r.randf() * TAU) * (5.0 + sqrt(i / 160.0) * 16.0)
		var a := (r.randi() % 4) * PI / 2.0 + r.randf_range(-0.2, 0.2)
		var d := Vector2(sin(a), cos(a))
		var good := not _near(_all_near(m), m, 2.0)
		for u: float in [-1.7, -1.2, -0.6, 0.0, 0.6, 1.2, 1.7]:
			for v: float in [-1.8, -1.35, -0.9, -0.45, 0.0, 0.45, 0.9, 1.35, 1.8]:
				if not good: break
				var p := m + d * u + d.orthogonal() * v
				if not _clear(p) or absf(v) < 1.5 and absf(u) < 1.5 and absf(Land.high_on(l, p.x, p.y) - Land.high_on(l, m.x, m.y)) > 0.07 or not q.more.get("town") and net.way[net.at(p.x, p.y)] == 1: good = false
		if not good: continue
		var t := _thing_of("taflTable", m, 2, true)
		for s: float in [1.0, -1.0]:
			var o := _at(t, "tafl", m + d * 0.55 * s, a + (PI if s > 0.0 else 0.0), "tafl")
			o.sit = true
			o.from = m + d * 1.3 * s
		for u: float in TABLE: _shut(m + d.orthogonal() * u, WIDE)
		return

## What stops a man at a cart: so far behind its shafts' ends, and how wide; and at a table, along it from its middle (Traces sets them down).
const CART := [[1.75, 0.42], [1.15, 0.42], [0.5, 0.30]]
const TABLE := [-0.68, 0.0, 0.68]
const WIDE := 0.42

## The ground under it is shut for good, though the thing is not always there: dear ground was not enough, since a way is drawn straight over whatever is free (Net.clear), and four of Tarwick walked against a table
## from morning to night (2027-01-01).
func _shut(m: Vector2, wide: float) -> void:
	for i in range(-2, 3):
		for j in range(-2, 3):
			var k := net.at(m.x + i * Net.C, m.y + j * Net.C)
			if k >= 0 and net.free[k] and net.place(k).distance_to(m) < wide + 0.30: net.solid(k, true)

## Every place there is about that spot: nobody sits down at dice in front of the well.
func _all_near(m: Vector2) -> Array:
	var o := []
	for k: String in g.has:
		if k in ["stroll", "meadow", "door", "sill"]: continue
		for p: Errand.Place in g.has[k]: if absf(p.x - m.x) < 3.0 and absf(p.z - m.y) < 3.0: o.append(Vector2(p.x, p.z))
	return o

## Three children on their heels round their cones and sticks.
func _ring(mid: Vector2) -> void:
	var n := 0
	for i in 120:
		if n >= 2: return
		var m := mid + Vector2.from_angle(r.randf() * TAU) * (4.0 + sqrt(fposmod(i / 90.0, 1.0)) * 18.0)
		var turn := (r.randi() % 4) * PI / 2.0
		var L := [0, 1, 2].map(func(j: int) -> Vector2: return m + Vector2(sin(turn + j * TAU / 3.0), cos(turn + j * TAU / 3.0)) * 0.85)
		if i < 90 and not q.more.get("town") and _grass(m): continue      # in the grass one sees nothing of them but their heads
		if not _clear(m) or not L.all(func(p: Vector2) -> bool: return _clear(p)) or _near(_all_near(m), m, 1.9) or g.has.get("cones", []).any(func(s: Errand.Place) -> bool: return Vector2(s.x, s.z).distance_to(m) < 12.0): continue
		n += 1
		var t := _thing_of("cones", m, 3)
		for p: Vector2 in L: _at(t, "cones", p, atan2(m.x - p.x, m.y - p.y), "play_ground")

## A cart's stands: one by a store, one by the way in, one towards the middle, each three metres of open ground beside the way, the shafts towards it. The one cart there is stands at one of them and goes to another when
## somebody brings something in. People go round the stands, whether it is there or not.
func _cart(mid: Vector2) -> void:
	var ways: Array = g.has.get("stroll", []).map(func(s: Errand.Place) -> Vector2: return Vector2(s.x, s.z))
	var by: Array = g.has.get("store", []).map(func(s: Errand.Place) -> Vector2: return Vector2(s.x, s.z))
	if by.is_empty(): by = q.homes.filter(func(h: Variant) -> bool: return h != null).map(func(h: Variant) -> Vector2: return Vector2(h.x, h.z))
	if ways.is_empty() or by.is_empty(): return
	by.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(mid) < b.distance_to(mid))
	var out := ways.duplicate()
	out.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(mid) > b.distance_to(mid))
	var close := ways.duplicate()
	close.sort_custom(func(a: Vector2, b: Vector2) -> bool: return absf(a.distance_to(mid) - 11.0) < absf(b.distance_to(mid) - 11.0))
	for want: Array in [by.slice(0, 4), out.slice(0, 14), close.slice(0, 8)]:
		for p: Vector2 in want: if _cart_at(p): break

func _cart_at(by: Vector2) -> bool:
	if g.has.get("stand", []).any(func(s: Errand.Place) -> bool: return Vector2(s.x, s.z).distance_to(by) < 16.0): return false
	for i in 40:
		var a := r.randf() * TAU
		var p := by + Vector2.from_angle(r.randf() * TAU) * r.randf_range(2.6, 8.0)
		var d := Vector2(sin(a), cos(a))
		var side := d.orthogonal() * (1.0 if r.randf() < 0.5 else -1.0)
		var good := true
		for u: float in [1.0, 0.4, -0.2, -0.8, -1.3, -1.8, -2.3, -2.8]:
			for v: float in [-1.25, -0.8, -0.4, 0.0, 0.4, 0.8, 1.25]:
				var on := p + d * u + d.orthogonal() * v
				if not _clear(on, 2.4) or absf(Land.high_on(l, on.x, on.y) - Land.high_on(l, p.x, p.y)) > 0.05 + absf(u) * 0.07: good = false
				if good and u < 0.3 and net.way[net.at(on.x, on.y)] == 1 and not q.more.get("town"): good = false
			if not good: break
		var u_at := p - d * 1.45 + side * 1.28
		if not good or not _clear(u_at) or _near(_all_near(p - d), p - d, 2.2): continue
		var t := _thing_of("cartStand", p, 1, g.has.get("stand", []).is_empty())
		_at(t, "shafts", p, a).from = p + d * 1.0      # who takes it steps in from before
		_at(t, "stand", p, a, "stretch").from = p - d * 2.75      # who brings it has it behind him
		_at(t, "cartside", u_at, atan2(-side.x, -side.y), "take_up").up = 0.42
		for u: Array in CART: _shut(p - d * u[0], u[1])
		return true
	return false
