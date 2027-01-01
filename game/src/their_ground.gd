class_name TheirGround
extends RefCounted
## The ground the people of a village use: their houses and what lies between them, fields, wells, streets and trodden ways, the landing, the altar, a few metres round each. Nobody else builds there; an empty
## field right beside it is free (Robin, 2026-12-29: "If there is an empty field next to a villae i should be able to build there"). It follows what stands and what is trodden, never a box round the village.
## Laid out once for each village, in squares of a metre, by a worker, when he first comes near it (Folk) or first asks. All distances are mine.

const C := 1.0
const ROUND := 26.0          ## so far outside the village's box it is looked at
const AMONG := 7.0           ## what is narrower than twice this between two houses belongs to both
const IN_TOWN := 13.0        ## and in a town
const HOUSE := 2.5           ## what is kept free round a house, and so on
const FENCE := 1.6
const FIELD := 1.6
const THING := 1.8
const WAY := 1.6
const LANDING := 9.0
const RITE := 8.0
const GREEN := 5.0           ## round the fire in the middle, where they sit of an evening
const ROUNDS := 2.5          ## round where the men who hold a guarded place stand and go (docs/state/raids.md)

## What people have set out or laid by, wherever it stands: the beginnings of the names.
const MADE := ["bP", "beachedBoat", "bigLog", "timber", "woodpile", "barrel", "crate", "basket", "brineTub", "city_", "fishRack", "netRack", "dryingRack", "kelpHeap", "lantern", "runestone", "hRag", "haystack", "trough", "cart", "sled", "skep", "hive", "salt", "woodshed", "choppingBlock", "midden", "net", "cairn", "riteRing"]

enum {FREE, HOUSES, STREET, FIELDS, SHORE, ALTAR, HELD, THINGS, BETWEEN, SQUARE}
const WORDS := {SQUARE: "their_green", STREET: "their_street", FIELDS: "their_field", SHORE: "their_landing", ALTAR: "their_altar"}      ## what he is told it is ("That is Saltvik's field"); all else is their ground

class Ground:
	var p: Dictionary
	var x0 := 0.0
	var z0 := 0.0
	var w := 0
	var h := 0
	var of := PackedByteArray()
	var task := -1

static var _of := {}         ## the village's number: Ground
static var _boxes := {}
static var _made := PackedByteArray()      ## of each kind of thing, whether it is one of MADE
static var _barred := {}     ## what he has built that somebody's Net knows of: the wall itself -> true

static func start() -> void:
	for i: int in _of: _ready(_of[i])
	_of = {}
	_boxes = {}
	_made = PackedByteArray()
	_barred = {}

## Why he may not build there, or "".
static func why(x: float, z: float) -> String:
	for p: Dictionary in Village.places:
		if not _box(p).has_point(Vector2(x, z)) or p.role == "ruin": continue
		var n := at(p, x, z)
		if n != FREE: return Why.theirs("" if p.name.contains("'s ") else WORDS.get(n, "their_ground"), p.name)      # (Old Aslak's yard is called so already)
	return ""

static func at(p: Dictionary, x: float, z: float) -> int:
	var g := learn(p)
	_ready(g)
	var i := floori((x - g.x0) / C)
	var j := floori((z - g.z0) / C)
	return FREE if i < 0 or j < 0 or i >= g.w or j >= g.h else g.of[j * g.w + i]

## Whether a house where people live, or lived, stands within r metres.
static func by_a_house(x: float, z: float, r: float) -> bool:
	return Houses.rooms.any(func(o: Dictionary) -> bool: return o.get("lot") and Village.places.any(func(p: Dictionary) -> bool: return Folk._is_of(p, o.lot)) and _to_rect(o.lot.x, o.lot.z, o.lot.w, o.lot.d, o.lot.get("a", 0.0), x, z) < r)

static func _box(p: Dictionary) -> Rect2:
	var i := int(p.i)
	if not _boxes.has(i): _boxes[i] = _round(p)
	return _boxes[i]

static func _round(p: Dictionary) -> Rect2:
	var o := Rect2(p.box[0], p.box[1], p.box[2] - p.box[0], p.box[3] - p.box[1]).grow(ROUND)
	if p.get("altar"): o = o.merge(Rect2(p.altar.x, p.altar.z, 0, 0).grow(RITE + 1.0))
	if p.get("jetty"): o = o.merge(Rect2(p.jetty.root[0], p.jetty.root[1], 0, 0).grow(LANDING + 1.0))
	return o.merge(Rect2(p.pier.x, p.pier.z, 0, 0).grow(6.0)) if p.get("pier") else o

static func _ready(g: Ground) -> void:
	if g.task < 0: return
	WorkerThreadPool.wait_for_task_completion(g.task)
	g.task = -1

## Laid out by a worker; what stands there is written down first, for the worker reads nothing that changes.
static func learn(p: Dictionary) -> Ground:
	var g: Ground = _of.get(int(p.i))
	if g: return g
	g = Ground.new()
	_of[int(p.i)] = g
	g.p = p
	var box := _box(p)
	g.x0 = box.position.x
	g.z0 = box.position.y
	g.w = ceili(box.size.x / C)
	g.h = ceili(box.size.y / C)
	g.of.resize(g.w * g.h)
	var L := _now(p, box)
	var l := Land.land_at(p.focus[0], p.focus[1])
	var town: bool = p.role == "town" or guarded(p)
	g.task = WorkerThreadPool.add_task(func() -> void: _lay(g, L + _what(p, box), l, IN_TOWN if town else AMONG), false, "their ground at " + p.name)
	return g

# ---------------------------------------------------------------- what they use

## [kind, x, z, w, d, turn, how far round it]: rectangles round a middle; [kind, x, z, x, z, r]: along a line, or round a point where both ends are one.
## What may change while a worker reads: the walls that stand, the things set out, the men of a guarded place.
static func _now(p: Dictionary, box: Rect2) -> Array:
	var L := []
	if guarded(p): for q: Array in _raid(p): L.append([HELD] + q)
	var his := {}
	for q: Build.Piece in Build.parts:
		if box.has_point(Vector2(q.x, q.z)): for w: Array in q.walls: his[w] = true
	for w: Array in Things.walls_in(box): if w.size() < 9 and not his.has(w): L.append([HOUSES, w[0], w[1], w[2], w[3], w[4] + FENCE])
	if _made.is_empty(): for k: Things.Kind in Things._list: _made.append(1 if MADE.any(func(m: String) -> bool: return k.name.begins_with(m)) else 0)
	for q: Things.Square in Things.it._sq.values():
		if not box.intersects(Rect2(q.x - Things.SQ / 2.0, q.z - Things.SQ / 2.0, Things.SQ, Things.SQ)): continue
		for its: PackedInt32Array in q.items:
			for i in its:
				var k := Things.kind_of[i]
				if k >= _made.size() or _made[k] == 0 or Things.off[i] & 1: continue
				var x := Things.raw[i * 16 + 9]
				var z := Things.raw[i * 16 + 11]
				L.append([THINGS, x, z, x, z, 0.8 + THING])
	for who: Array in Folk.of_place(int(p.i)):
		if who.size() < 4: continue
		var a: Variant = who[3].get("at")
		if a: L.append([STREET, a[0], a[1], a[0], a[1], WAY])
		var b: Array = who[3].get("beat", [])
		for i in b.size() - 1: L.append([STREET, b[i][0], b[i][1], b[i + 1][0], b[i + 1][1], WAY])
	var y := AslaksYard.SHIP      # the ship on Old Aslak's slip is none of the water's things: he could have built in her side
	if AslaksYard.lot() != null and box.has_point(Vector2(y.x, y.z)): L.append([SHORE, y.x, y.z - 6.5, y.x, y.z + 6.5, 3.2])
	return L

## And what the water's own data says, which nothing changes (the worker's).
static func _what(p: Dictionary, box: Rect2) -> Array:
	var h := Data.home()
	var L := []
	var by := func(x: float, z: float) -> bool: return box.has_point(Vector2(x, z))
	for o: Dictionary in Houses.rooms:
		if by.call((o.x0 + o.x1) / 2.0, (o.z0 + o.z1) / 2.0): L.append([HOUSES, (o.x0 + o.x1) / 2.0, (o.z0 + o.z1) / 2.0, o.x1 - o.x0, o.z1 - o.z0, o.get("a", 0.0), HOUSE])
		if o.get("lot") and by.call(o.lot.x, o.lot.z): L.append([HOUSES, o.lot.x, o.lot.z, o.lot.w, o.lot.d, o.lot.get("a", 0.0), HOUSE])
	for l: Dictionary in h.lands:
		for f: Array in l.get("fields", []): if by.call(f[0], f[1]): L.append([FIELDS, f[0], f[1], f[2], f[3], f[5] if f.size() > 5 else 0.0, FIELD])
	for q: Dictionary in h.v_plots: if by.call(q.x, q.z): L.append([FIELDS, q.x, q.z, q.x, q.z, 1.6 + FIELD])
	for q: Dictionary in h.v_things: if by.call(q.x, q.z): L.append([HOUSES, q.x, q.z, q.x, q.z, q.r + THING])
	for q: Dictionary in h.v_wells: if by.call(q.x, q.z): L.append([HOUSES, q.x, q.z, q.x, q.z, 4.0])
	for q: Dictionary in h.v_fires: if q.high < 0.2 and by.call(q.x, q.z): L.append([HOUSES, q.x, q.z, q.x, q.z, 4.5])
	for q: Dictionary in h.v_seats: if by.call(q.x, q.z): L.append([HOUSES, q.x, q.z, q.x, q.z, THING])
	for q: Dictionary in h.v_doors: if by.call(q.x, q.z): L.append([STREET, q.x, q.z, q.x + sin(q.get("a", 0.0)) * 3.5, q.z + cos(q.get("a", 0.0)) * 3.5, 1.4])
	if p.get("green"): for kind: int in [HOUSES, SQUARE]: L.append([kind, p.green[0], p.green[1], p.green[2] * 2.0, p.green[3] * 2.0, 0.0, GREEN])
	for q: Dictionary in h.v_places:
		if q.get("altar") and by.call(q.altar.x, q.altar.z): L.append([ALTAR, q.altar.x, q.altar.z, q.altar.x, q.altar.z, RITE])
		if q.get("table") and by.call(q.table.x, q.table.z): L.append([HOUSES, q.table.x, q.table.z, q.table.x, q.table.z, 3.0])
		if q.get("jetty"):
			var j: Dictionary = q.jetty
			var end := Vector2(q.pier.x, q.pier.z) if q.get("pier") else Vector2(j.root[0], j.root[1])
			L.append([SHORE, j.root[0], j.root[1], end.x, end.y, 5.0])
			L.append([SHORE, j.root[0], j.root[1], j.root[0], j.root[1], LANDING])
			for b: Array in j.get("boats", []): L.append([SHORE, b[0], b[1], b[0], b[1], 5.0])
		for m: Array in q.get("market", []): if by.call(m[0], m[1]): L.append([STREET, m[0], m[1], m[0], m[1], 1.6])
		for m: Array in q.get("stock", []): if by.call(m[1], m[2]): L.append([FIELDS, m[1], m[2], m[1], m[2], m[4] + 1.0])
	var s: Variant = Waters.it.get("landfall")
	if s and by.call(s[0], s[1]): L.append([SHORE, s[0], s[1], s[0], s[1], LANDING])
	var F := Waters.path("ways.json")
	for r: Array in JSON.parse_string(FileAccess.get_file_as_string(F)) if FileAccess.file_exists(F) else []:
		for i in r[1].size() - 1:
			var a: Array = r[1][i]
			var b: Array = r[1][i + 1]
			if by.call(a[0], a[1]): L.append([STREET, a[0], a[1], b[0], b[1], 1.4 + WAY])
	return L

## Whether men hold it who may be met with arms: a place one goes raiding to.
static func guarded(p: Dictionary) -> bool: return p.has("key") and Waters.it.get("raids", {}).has(p.key)

## Where his ship lies on a raid and the way up from there, how he comes by land, where the people run, and where all of them stand and go by day and by night.
static func _raid(p: Dictionary) -> Array:
	var P := RaidPlaces.of(p.key)
	var m := RaidPlaces.middle(p.key)
	var o := []
	for q: Array in [P.land, P.back] + P.refuge:
		var a := m + Vector2(q[0], q[1])
		o.append([a.x, a.y, a.x, a.y, 6.0])
		o.append([a.x, a.y, m.x, m.y, 3.0])
	for q: Dictionary in P.men + P.night + P.folk + P.folk_night:
		o.append([m.x + q.x, m.y + q.z, m.x + q.x, m.y + q.z, ROUNDS])
		var r: Array = q.get("round", [])
		for i in r.size(): o.append([m.x + r[i][0], m.y + r[i][1], m.x + r[(i + 1) % r.size()][0], m.y + r[(i + 1) % r.size()][1], ROUNDS])
	return o

# ---------------------------------------------------------------- laid out (a worker's)

static func _lay(g: Ground, L: Array, l: Land.Isle, among: float) -> void:
	var o := PackedByteArray()
	o.resize(g.w * g.h)
	for q: Array in L: if q[0] == HOUSES: _draw(g, o, q)
	_close(o, g.w, g.h, among)
	for kind: int in [FIELDS, SQUARE]: for q: Array in L: if q[0] == kind: _draw(g, o, q)
	for q: Array in L: if q[0] == STREET: _draw(g, o, q, true)
	var worn := PackedByteArray()
	worn.resize(g.w * g.h)
	if l:
		for j in g.h:
			for i in g.w: if _trodden(l, g.x0 + (i + 0.5) * C, g.z0 + (j + 0.5) * C): worn[j * g.w + i] = 1
	for j in range(3, g.h - 3):
		for i in range(3, g.w - 3):
			if worn[j * g.w + i] == 0: continue
			var n := 0
			for b in range(j - 3, j + 4): for a in range(i - 3, i + 4): n += worn[b * g.w + a]
			if n < 9: continue      # a bare spot in the grass and no way
			for b in range(j - 1, j + 2):
				for a in range(i - 1, i + 2): if o[b * g.w + a] in [FREE, BETWEEN]: o[b * g.w + a] = STREET
	for q: Array in L:
		if q[0] == THINGS:
			q[0] = HOUSES
			_draw(g, o, q, true)
	for kind: int in [HELD, SHORE, ALTAR]: for q: Array in L: if q[0] == kind: _draw(g, o, q)
	_keep(g, o)
	g.of = o

## What was free beside a village before its yards were laid out stays free, whatever stands on its own ground now (ground.json, written by tools/world/yards.py): the player may have built there.
static func _keep(g: Ground, o: PackedByteArray) -> void:
	var F := Waters.path("ground.json")
	var was: Variant = JSON.parse_string(FileAccess.get_file_as_string(F)).get(g.p.name) if FileAccess.file_exists(F) else null
	if was == null: return
	var bits := Marshalls.base64_to_raw(was.free)
	for j in g.h:
		for i in g.w:
			var a := roundi(g.x0 + i - was.x0)
			var b := roundi(g.z0 + j - was.z0)
			var k: int = b * int(was.w) + a
			if a < 0 or b < 0 or a >= int(was.w) or k >> 3 >= bits.size() or bits[k >> 3] & (1 << (k & 7)): o[j * g.w + i] = FREE

static func _trodden(l: Land.Isle, x: float, z: float) -> bool:
	var k := Land._bit(l, x, z)
	return k >= 0 and maxi(l.own[k], l.own[k + 1]) > 128

static func _to_rect(x: float, z: float, w: float, d: float, a: float, px: float, pz: float) -> float:
	var q := Vector2(px - x, pz - z).rotated(a).abs() - Vector2(w, d) / 2.0
	return q.max(Vector2.ZERO).length()

static func _draw(g: Ground, o: PackedByteArray, q: Array, only_free := false) -> void:
	var line := q.size() == 6
	var r: float = q[-1]
	var far := r if line else r + Vector2(q[3], q[4]).length() / 2.0
	var x0 := (minf(q[1], q[3]) if line else q[1] as float) - far
	var x1 := (maxf(q[1], q[3]) if line else q[1] as float) + far
	var z0 := (minf(q[2], q[4]) if line else q[2] as float) - far
	var z1 := (maxf(q[2], q[4]) if line else q[2] as float) + far
	var a := Vector2(q[1], q[2])
	var b := Vector2(q[3], q[4])
	var dot := a.distance_squared_to(b) < 0.0001
	for j in range(maxi(0, floori((z0 - g.z0) / C)), mini(g.h, ceili((z1 - g.z0) / C) + 1)):
		for i in range(maxi(0, floori((x0 - g.x0) / C)), mini(g.w, ceili((x1 - g.x0) / C) + 1)):
			var k := j * g.w + i
			if only_free and o[k] != FREE and o[k] != BETWEEN: continue
			var p := Vector2(g.x0 + (i + 0.5) * C, g.z0 + (j + 0.5) * C)
			var d := (p.distance_to(a) if dot else p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))) if line else _to_rect(q[1], q[2], q[3], q[4], q[5], p.x, p.y)
			if d <= r: o[k] = q[0]

## What lies between two houses is theirs too: grown by r, and shrunk again.
static func _close(o: PackedByteArray, w: int, h: int, r: float) -> void:
	var d := _far(o, w, h, false)
	var big := PackedByteArray()
	big.resize(w * h)
	for k in w * h: big[k] = 1 if d[k] <= r else 0
	d = _far(big, w, h, true)
	for k in w * h: if o[k] == FREE and d[k] > r: o[k] = BETWEEN

## How far each square is from the nearest that is taken (or, turned about, from the nearest that is not), in metres.
static func _far(o: PackedByteArray, w: int, h: int, about: bool) -> PackedFloat32Array:
	const D := 1.4142
	var d := PackedFloat32Array()
	d.resize(w * h)
	for k in w * h: d[k] = 0.0 if (o[k] == 0) == about else 1e6
	for j in h:
		for i in w:
			var k := j * w + i
			var m := d[k]
			if m == 0.0: continue
			if i > 0: m = minf(m, d[k - 1] + 1.0)
			if j > 0:
				m = minf(m, d[k - w] + 1.0)
				if i > 0: m = minf(m, d[k - w - 1] + D)
				if i < w - 1: m = minf(m, d[k - w + 1] + D)
			d[k] = m
	for j in range(h - 1, -1, -1):
		for i in range(w - 1, -1, -1):
			var k := j * w + i
			var m := d[k]
			if m == 0.0: continue
			if i < w - 1: m = minf(m, d[k + 1] + 1.0)
			if j < h - 1:
				m = minf(m, d[k + w] + 1.0)
				if i > 0: m = minf(m, d[k + w - 1] + D)
				if i < w - 1: m = minf(m, d[k + w + 1] + D)
			d[k] = m
	return d

# ---------------------------------------------------------------- and they go round what he has built beside them

## A wall of his was set, or taken: the people near by who know their ground learn it.
static func set_by(w: Array, on: bool) -> void:
	if Folk.it == null: return
	var a := Vector2(w[0], w[1])
	var b := Vector2(w[2], w[3])
	for v: Folk.Place in Folk._places:
		if v.net == null or not v.laid or not Rect2(v.net.x0, v.net.z0, v.net.w * Net.C, v.net.h * Net.C).has_point(a): continue
		if on:
			var L := []
			var r: float = w[4] + 0.30
			for j in range(floori((minf(a.y, b.y) - r - v.net.z0) / Net.C), ceili((maxf(a.y, b.y) + r - v.net.z0) / Net.C) + 1):
				for i in range(floori((minf(a.x, b.x) - r - v.net.x0) / Net.C), ceili((maxf(a.x, b.x) + r - v.net.x0) / Net.C) + 1):
					var p := Vector2(v.net.x0 + (i + 0.5) * Net.C, v.net.z0 + (j + 0.5) * Net.C)
					if v.net.is_free(p.x, p.y) and p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < r: L.append(v.net.at(p.x, p.y))
			for k: int in L: v.net.solid(k, true)
			if L.size(): _barred[w] = [v.net, L]
		elif _barred.has(w):
			for k: int in _barred[w][1]: _barred[w][0].solid(k, false)
			_barred.erase(w)
