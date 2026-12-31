extends "res://tests/homes_plan.gd"
## What stands within the villages' houses (homes_kinds.gd): not set down by hand but looked for: every thing has its breadth and its depth, wants its back to a wall or not, and goes where there is room for it, clear of the doors, the posts and one another,
## where its own wish is met best (the beds away from the door, the loom where light falls, the table by the fire). So every seed is furnished otherwise, and a house of another form needs nothing more.

## breadth along the wall, depth, how far its middle stands from the wall behind it, what stops a man there: [r, high] or [half of its depth, high] as a bar along it
const GOODS := {
	"bedV": [1.45, 2.30, 1.22, [0.62, 1.4]], "table": [1.5, 0.95, 0.42, [0.30, 0.9]], "elmTable": [2.2, 1.0, 0.50, [0.36, 0.85]], "bench": [1.5, 0.42, 0.24, null], "chest": [1.1, 0.6, 0.33, [0.24, 0.5]],
	"loom": [2.3, 0.75, 0.30, [0.16, 1.9]], "quern": [0.65, 0.65, 0.38, [0.28, 0.6]], "chair": [0.6, 0.65, 0.33, [0.25, 1.1]], "highSeat": [1.1, 1.0, 0.45, [0.45, 1.1]], "barrel2": [0.85, 0.85, 0.44, [0.36, 1.1]],
	"barrel": [0.7, 0.75, 0.38, [0.33, 0.8]], "crate2": [1.3, 1.0, 0.62, [0.42, 0.5]], "sackPile": [1.8, 1.3, 0.56, [0.55, 0.7]], "shelf": [1.5, 0.45, 0.22, [0.16, 1.8]], "basket": [0.5, 0.45, 0.25, null], "stool": [0.45, 0.45, 0.25, [0.18, 0.5]],
	"cradle": [0.9, 0.7, 0.35, [0.3, 0.6]], "grainBin": [1.05, 0.7, 0.35, [0.3, 0.7]], "workbench": [1.7, 0.7, 0.33, [0.26, 0.95]], "dryingRack": [2.0, 0.9, 0.45, [0.2, 1.6]], "flaxSheaf": [1.0, 0.4, 0.22, null], "bucket": [0.4, 0.4, 0.22, null],
	"iNook_1": [1.5, 1.2, 0.0, [0.45, 0.9]], "iNook_4": [1.2, 1.4, 0.0, [0.45, 0.9]], "trough": [1.3, 0.5, 0.26, [0.2, 0.4]], "haystack_1": [2.4, 2.4, 1.2, [0.9, 1.2]], "woodpile": [1.5, 1.0, 0.36, [0.4, 1.0]], "bearRug": [1.8, 2.2, 1.1, null],
	"decoBench0": [2.0, 0.76, 0.38, [0.30, 0.46]], "decoBench1": [2.0, 0.76, 0.38, [0.30, 0.46]], "decoShelf": [1.1, 0.25, 0.0, null], "decoWeave": [3.0, 0.1, 0.0, null], "decoWreath": [0.7, 0.15, 0.0, null], "decoRack": [1.8, 0.2, 0.0, null], "decoBannerA": [1.1, 0.1, 0.0, null], "decoBannerB": [1.1, 0.1, 0.0, null],
	"iTools": [1.8, 0.35, 0.02, null], "wallHanging_1": [1.8, 0.1, 0.02, null], "wallHanging_3": [1.2, 0.1, 0.02, null], "wallHanging_2": [2.9, 0.1, 0.02, null], "roundShield_1": [1.0, 0.15, 0.10, null], "roundShield_2": [1.0, 0.15, 0.10, null], "roundShield_3": [1.0, 0.15, 0.10, null],
}

var taken: Array[Rect2] = []      ## the floor that is no longer free
var hung_: Array[Rect2] = []      ## and the walls
var gaps := []                    ## doors, and ways from room to room: [x, z, which way in, x, z]
var stand := []                   ## posts
var beams := []                   ## [x, z, along x (else z), long, y of its under side]
var bars := []                    ## what stops a man that is longer than broad: [ax, az, bx, bz, half, high]
var solids := []

class Run:
	var a := Vector2.ZERO         ## a stretch of wall, seen from within: from its left to its right
	var b := Vector2.ZERO
	var n := Vector2.ZERO         ## into the room
	var high := 2.6               ## how high it is free
	func long() -> float: return a.distance_to(b)

func free_rooms() -> Array[Rect2]:
	var o: Array[Rect2] = []
	for r: Dictionary in rooms: if not r.get("upper", false): o.append(Rect2(r.x0, r.z0, r.x1 - r.x0, r.z1 - r.z0))
	return o

## The walls of all rooms, without the places where one room opens into another.
func runs() -> Array[Run]:
	var o: Array[Run] = []
	var L := free_rooms()
	for i in L.size():
		var r := L[i]
		var e := r.end
		for q: Array in [[Vector2(r.position.x, r.position.y), Vector2(e.x, r.position.y), Vector2(0, 1)], [Vector2(e.x, r.position.y), e, Vector2(-1, 0)], [e, Vector2(r.position.x, e.y), Vector2(0, -1)], [Vector2(r.position.x, e.y), r.position, Vector2(1, 0)]]:
			var from: Vector2 = q[0]
			var way: Vector2 = (q[1] - q[0]).normalized()
			var cuts := []
			for j in L.size():
				if j == i or rooms[j].get("shut", false) or rooms[i].get("shut", false): continue
				var s := L[j].grow(0.06)
				var u0 := 1e9
				var u1 := -1e9
				for k in int((q[1] - q[0]).length() / 0.1) + 1:
					var p: Vector2 = from + way * 0.1 * k - q[2] * 0.2      # the rooms are drawn in by the thickness of a wall, and lie so far apart where they are open to one another
					if s.has_point(p):
						u0 = minf(u0, 0.1 * k)
						u1 = maxf(u1, 0.1 * k)
				if u1 > u0: cuts.append(Vector2(u0, u1))
			cuts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
			var at := 0.0
			for c: Vector2 in cuts + [Vector2((q[1] - q[0]).length(), 1e9)]:
				if c.x - at > 0.6:
					var w_ := Run.new()
					w_.a = from + way * at
					w_.b = from + way * c.x
					w_.n = q[2]
					w_.high = float(rooms[i].get("low", {}).get(w_.n, rooms[i].eave - rooms[i].y))
					o.append(w_)
				at = maxf(at, c.y)
	return o

static func _box(mid: Vector2, n: Vector2, broad: float, deep: float) -> Rect2:
	var s := Vector2(broad, deep) if absf(n.y) > 0.5 else Vector2(deep, broad)
	return Rect2(mid - s / 2.0, s)

func _fits(r: Rect2) -> bool:
	for q in taken: if q.intersects(r): return false
	var L := free_rooms()      # wholly within the rooms, which may be more than one
	for c: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y), r.get_center()]:
		var inside := false
		for q in L: if q.grow(0.02).has_point(c): inside = true
		if not inside: return false
	return true

## What of the shell matters within: its doors, the posts that stand free, the beams things hang from.
func gather() -> void:
	for q: Array in P:
		if q[0] == "door" and q[2] < 1.0:
			var n := Vector2(-sin(q[4]), -cos(q[4]))
			gaps.append([q[1], q[3], n.x, n.y])
			var own := free_rooms()
			var beyond := Vector2(q[1], q[3]) - n * 0.6
			for r in own: if r.has_point(beyond): gaps.append([q[1], q[3], -n.x, -n.y])
		elif q[0] == "post" and q[2] < 1.0: stand.append(Vector2(q[1], q[3]))
		elif q[0] == "beam" and q[6] == "inner" and q[2] > 1.5: beams.append([q[1], q[3], absf(sin(q[4])) < 0.5, 2.0, q[2] - 0.13])

## The floor before the doors is kept free, and round the posts.
func begin() -> void:
	taken = []
	hung_ = []
	for g: Array in gaps:
		var n := Vector2(g[2], g[3])
		taken.append(_box(Vector2(g[0], g[1]) + n * 0.8, n, 1.5, 1.7))
	for q: Vector2 in stand: taken.append(Rect2(q - Vector2(0.24, 0.24), Vector2(0.48, 0.48)))
	_still()

const STEP := 0.2
const ROUND := 0.52               ## a man, and half a square of the net he finds his way by (src/net.gd): where so much is free on both sides, he gets through however the squares fall
var _shut := PackedByteArray()    ## the squares of the floor his middle cannot be over
var _hold := Rect2()
var _wide := 0
var _from := -1

## Where he can go within before anything stands there: clear of the walls and the posts.
func _still() -> void:
	_hold = free_rooms()[0]
	for q in free_rooms(): _hold = _hold.merge(q)
	_wide = ceili(_hold.size.x / STEP)
	_shut = PackedByteArray()
	_shut.resize(_wide * ceili(_hold.size.y / STEP))
	_shut.fill(1)
	for q in free_rooms():
		for k in _shut.size(): if q.grow(0.13).has_point(_mid(k)): _shut[k] = 0      # rooms that open into one another meet
	for q: Array in P:
		if q[2] > 1.0 or not Build.KIND.has(q[0]) or Build.KIND[q[0]].fam != "W": continue
		var u := Vector2(cos(q[4]), -sin(q[4]))
		var m := Vector2(q[1], q[3])
		for e: Array in [[-1.0, -0.45], [0.45, 1.0]] if q[0] == "door" else [[-1.0, 1.0]]: _close(_shut, [m + u * e[0], m + u * e[1], 0.09])
	for q: Vector2 in stand: _close(_shut, [q, q, 0.16])
	for q: Array in solids: _close(_shut, [Vector2(q[0], q[1]), Vector2(q[0], q[1]), q[2]])
	var g: Array = gaps[0]
	var into := Vector2(g[0] + g[2] * 0.75, g[1] + g[3] * 0.75)
	_from = floori((into.y - _hold.position.y) / STEP) * _wide + floori((into.x - _hold.position.x) / STEP)

func _mid(k: int) -> Vector2: return _hold.position + Vector2(k % _wide + 0.5, k / _wide + 0.5) * STEP

func _close(on: PackedByteArray, q: Array) -> PackedByteArray:
	var far: float = q[2] + ROUND
	var B := Rect2(q[0], Vector2.ZERO).expand(q[1]).grow(far)
	for j in range(maxi(0, floori((B.position.y - _hold.position.y) / STEP)), mini(on.size() / _wide, ceili((B.end.y - _hold.position.y) / STEP))):
		for i in range(maxi(0, floori((B.position.x - _hold.position.x) / STEP)), mini(_wide, ceili((B.end.x - _hold.position.x) / STEP))):
			var c := _mid(j * _wide + i)
			if c.distance_to(Geometry2D.get_closest_point_to_segment(c, q[0], q[1])) < far: on[j * _wide + i] = 1
	return on

## Every square one comes to from the door.
func _comes(on: PackedByteArray) -> PackedByteArray:
	var there := PackedByteArray()
	there.resize(on.size())
	if _from < 0 or _from >= on.size(): return there
	there[_from] = 1
	var todo := PackedInt32Array([_from])
	while todo.size():
		var k := todo[todo.size() - 1]
		todo.remove_at(todo.size() - 1)
		for q: int in [k - 1 if k % _wide else -1, k + 1 if k % _wide < _wide - 1 else -1, k - _wide, k + _wide]:
			if q >= 0 and q < on.size() and there[q] == 0 and on[q] == 0:
				there[q] = 1
				todo.append(q)
	return there

## Whether one still comes from the door to all that one came to before, but for the place it takes itself, and to the side of every bed. `more`: the bed that is asked about.
func _leaves_way(stop: Array, more := []) -> bool:
	var then := _comes(_close(_shut.duplicate(), stop))
	var lost := 0
	var was := _comes(_shut)
	for k in was.size():
		if was[k] and not then[k] and _mid(k).distance_to(Geometry2D.get_closest_point_to_segment(_mid(k), stop[0], stop[1])) > stop[2] + ROUND + 0.25: lost += 1
	if lost > 12: return false
	for b: Array in beds + more:
		var by := false
		for k in then.size():
			if then[k] and _mid(k).distance_to(Vector2(b[0], b[2])) < 1.55:
				by = true
				break
		if not by: return false
	return true

## Against a wall, where `wish` (a place, a way in: how much it is worth) is met best. up: over the floor. True: it stands.
func by_wall(n: String, wish := Callable(), up := 0.0, size := 1.0, high := 0.0) -> bool:
	var g: Array = GOODS[n]
	var broad: float = g[0] * size
	var deep: float = g[1] * size
	var all := []
	for r in runs():
		if r.long() < broad or r.high < high: continue
		var way := (r.b - r.a).normalized()
		var u := broad / 2.0 + 0.04
		while u <= r.long() - broad / 2.0 - 0.03:
			var foot := r.a + way * u
			var box := _box(foot + r.n * (deep / 2.0 + 0.02), r.n, broad, deep)
			var open := true
			if up > 0.4: for q in hung_: if q.intersects(box): open = false
			if up > 0.4: for q: Array in gaps: if Vector2(q[0], q[1]).distance_to(foot) < broad / 2.0 + 0.75: open = false
			if open and (up > 0.4 or _fits(box)):
				var v := rnd.randf() * 0.5
				if wish.is_valid(): v += wish.call(foot, r.n)
				if u < broad / 2.0 + 0.1 or u > r.long() - broad / 2.0 - 0.1: v += 0.35      # into a corner, rather than a foot from it
				all.append([v, foot, r.n, box])
			u += 0.12
	all.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	var where := []
	for q: Array in all:
		var c: Vector2 = q[1] + q[2] * (g[2] * size + 0.03)
		if up <= 0.4 and g[3] != null and not _leaves_way(_stop(c, q[2], g, broad, size), [[c.x, 0.0, c.y]] if n == "bedV" else []): continue
		where = q.slice(1)
		break
	if where.is_empty(): return false
	var p: Vector2 = where[0] + where[1] * (g[2] * size + 0.03)
	var a := atan2(where[1].x, where[1].y)
	if n.begins_with("roundShield"): things.append([n, p.x, base + up, p.y, a, size, 1])
	else: thing(n, p.x, p.y, a + (rnd.randf() - 0.5) * (0.0 if up > 0.0 or n in ["bedV", "loom", "shelf", "table"] else 0.08), up, size)
	if up > 0.4: hung_.append(where[2])
	else:
		taken.append(where[2])
		_stops(p, where[1], g, broad, size, up)
	if n == "bedV": beds.append([p.x, base + 0.42, p.y, a])
	return true

## Just there, whatever else would be better: the beds of a house that stands in the place of another (fixed). p: its middle.
func laid(n: String, p: Vector2, a: float) -> void:
	var g: Array = GOODS[n]
	var out := Vector2(sin(a), cos(a))
	thing(n, p.x, p.y, a)
	taken.append(_box(p - out * (g[2] - g[1] / 2.0), out, g[0], g[1]))
	_stops(p, out, g, g[0], 1.0, 0.0)
	if n == "bedV": beds.append([p.x, base + 0.42, p.y, a])

func _stops(p: Vector2, n: Vector2, g: Array, broad: float, size: float, up: float) -> void:
	if g[3] == null: return
	var q := _stop(p, n, g, broad, size)
	if up <= 0.4: _close(_shut, q)
	if q[0] != q[1]: bars.append([q[0].x, q[0].y, q[1].x, q[1].y, q[2], base + up + g[3][1] * size])
	else: solids.append([p.x, p.y, q[2], base + up + g[3][1] * size])

## What of it stops a man: from where to where, and half how thick.
func _stop(p: Vector2, n: Vector2, g: Array, broad: float, size: float) -> Array:
	var r: float = g[3][0] * size
	var way := Vector2(n.y, -n.x) * (broad / 2.0 - r) if broad > r * 2.6 else Vector2.ZERO
	return [p - way, p + way, r]

## In the middle of the floor: where `wish` is met best. broad, deep: what it takes of the floor.
func amid(n: String, broad: float, deep: float, wish: Callable, turns := [0.0, H], keep := true) -> Variant:
	var all := []
	for r in free_rooms():
		var x := r.position.x + 0.3
		while x < r.end.x:
			var z := r.position.y + 0.3
			while z < r.end.y:
				for a: float in turns:
					var box := _box(Vector2(x, z), Vector2(sin(a), cos(a)), broad, deep)
					if _fits(box):
						var v: float = wish.call(Vector2(x, z), Vector2(sin(a), cos(a))) + rnd.randf() * 0.4
						all.append([v, Vector2(x, z), a, box])
				z += 0.2
			x += 0.2
	all.sort_custom(func(x_: Array, y: Array) -> bool: return x_[0] > y[0])
	var where: Variant = null
	for q: Array in all:
		if GOODS.has(n) and GOODS[n][3] != null:
			var stop := _stop(q[1], Vector2(sin(q[2]), cos(q[2])), GOODS[n], broad, 1.0)
			if n == "elmTable":      # with those who sit round it
				var c: Vector2 = q[1]
				var half := deep / 2.0 - 0.07
				stop = [c + (stop[0] - c).normalized() * (broad / 2.0 - half), c + (stop[1] - c).normalized() * (broad / 2.0 - half), half]
			if not _leaves_way(stop): continue
		where = q.slice(1)
		break
	if where == null: return null
	if n != "": thing(n, where[0].x, where[0].y, where[1])
	if keep: taken.append(where[2])
	if GOODS.has(n): _stops(where[0], Vector2(sin(where[1]), cos(where[1])), GOODS[n], broad, 1.0, 0.0)
	return where

## A hearth: the fire and its light up to the ridge. Its bed of stones, one for all that stand in a row, and the hole in the ridge where the smoke goes out are the player's own (hearths.gd): homes_make.gd lays a fire of his there and takes them over.
func hearth(x: float, z: float, ridge: float) -> void:
	thing("hearth_base", x, z)
	fires.append([x, base, z])
	shafts.append([x, base, z, ridge - 0.4])
	solids.append([x, z, 0.38, base + 0.45])
	_close(_shut, [Vector2(x, z), Vector2(x, z), 0.38])
	taken.append(Rect2(x - 1.0, z - 0.9, 2.0, 1.8))

func lamp(x: float, z: float, y: float) -> void:
	things.append(["iLamp", x, y, z, rnd.randf() * TAU, 1.0])
	lamps.append([x, y - 0.79, z])

## What hangs from the beams, and what lies on the floor.
func hung_up(L: Array, n: int) -> void:
	var at := []
	for b: Array in beams:
		var u: float = -b[3] / 2.0 + 0.5
		while u < b[3] / 2.0 - 0.4:
			at.append([b[0] + (u if b[2] else 0.0), b[1] + (0.0 if b[2] else u), b[4], b[2]])
			u += 1.0
	for i in n:
		if at.is_empty(): return
		var q: Array = at.pop_at(rnd.randi() % at.size())
		var k: String = one(L)
		things.append([k, q[0], q[2] - (0.16 if k.begins_with("hHerb") else 0.0), q[1], (0.0 if q[3] else H) + (rnd.randf() - 0.5) * 0.2, 0.85 if k.begins_with("iFood") else 1.0])

func strewn(per: float) -> void:
	for r in free_rooms():
		for i in roundi(r.get_area() * per):
			var s := 0.75 + rnd.randf() * 0.35
			var p := r.position + Vector2(1.6 * s + rnd.randf() * maxf(0.0, r.size.x - 3.2 * s), 1.2 * s + rnd.randf() * maxf(0.0, r.size.y - 2.4 * s))
			var a := rnd.randi() % 2 * PI + (rnd.randf() - 0.5) * 0.7 + (H if r.size.y > r.size.x else 0.0)
			thing("iRush_%d" % (1 + rnd.randi() % 2), p.x, p.y, a, 0.004 * i / 4.0, s)

## A dwelling: beds, hearth, table, and what its craft asks for.
func dwelling(sleep: int, hearths: Array) -> void:
	gather()
	begin()
	for q: Array in hearths: hearth(q[0], q[1], q[2])
	var fire := Vector2(hearths[0][0], hearths[0][1])
	var way := Vector2(gaps[0][0], gaps[0][1])
	var from_door := func(p: Vector2, _n: Vector2) -> float: return minf(p.distance_to(way), 9.0)
	var ends := func(p: Vector2, n: Vector2) -> float: return minf(p.distance_to(way), 8.0) * 0.6 + (2.5 if absf(n.x) > 0.5 else 0.0)
	for q: Array in fixed: laid("bedV", Vector2(q[0], q[1]), q[2])
	for q: Array in keep: taken.append(Rect2(q[0] - q[2], q[1] - q[2], q[2] * 2.0, q[2] * 2.0))
	for i in sleep - fixed.size(): if not by_wall("bedV", ends): push_error("%s: no room for bed %d" % [id, i])
	var by_fire := func(p: Vector2, n: Vector2) -> float: return -p.distance_to(fire) * 0.5 + (0.6 if n.y > 0.5 else 0.0)
	match craft:
		"weaver":
			by_wall("loom", by_fire, 0.0, 1.0, 1.7)
			by_wall("flaxSheaf")
			by_wall("basket", by_fire)
		"fisher":
			by_wall("dryingRack", from_door, 0.0, 1.0, 1.7)
			by_wall("bucket")
		"smith":
			by_wall("workbench", by_fire)
		"farmer":
			by_wall("quern", by_fire)
			by_wall("sackPile", from_door)
			by_wall("grainBin")
		"jarl":
			for i in 3: by_wall("decoBench0", by_fire)
			by_wall("shelf", from_door, 0.0, 1.0, 1.85)
			by_wall("decoRack", from_door, 1.6, 1.0, 2.2)
			for q: String in ["decoBannerA", "decoBannerB", "decoBannerA"]: by_wall(q, by_fire, 1.75, 1.0, 2.6)
			amid("elmTable", 2.3, 1.9, func(p: Vector2, _n: Vector2) -> float: return -absf(p.distance_to(fire) - 2.4))
		"merchant":
			by_wall("shelf", by_fire, 0.0, 1.0, 1.85)
			by_wall("chest", from_door)
			by_wall("crate2")
	if rank == 2: by_wall("highSeat", by_fire)
	by_wall("table", by_fire)
	by_wall("chest", ends)
	by_wall("decoBench%d" % (no % 2 if rank == 1 else 0) if rank > 0 else "bench", by_fire)
	if craft != "weaver" and rank > 0: by_wall("loom", from_door, 0.0, 1.0, 1.7)
	by_wall("chair", by_fire)
	by_wall("barrel2", func(p: Vector2, _n: Vector2) -> float: return -p.distance_to(way))
	if craft != "farmer": by_wall("quern", by_fire)
	if rank > 0:
		var t: Variant = amid("elmTable", 2.3, 1.9, func(p: Vector2, _n: Vector2) -> float: return -absf(p.distance_to(fire) - 2.6) - absf(p.y) * 0.3)
		if t != null:
			var u := Vector2(cos(float(t[1])), -sin(float(t[1])))
			var v := Vector2(sin(float(t[1])), cos(float(t[1])))
			var P: Vector2 = t[0]
			things.append(["iSpread_1", P.x - u.x * 0.4, base + 0.77, P.y - u.y * 0.4, t[1], 1.0])
			things.append(["iSpread_2", P.x + u.x * 0.5, base + 0.77, P.y + u.y * 0.5, t[1], 0.85])
			for s: Vector2 in [Vector2(-0.6, 0.68), Vector2(0.45, 0.72), Vector2(0.1, -0.7)]:
				var c := P + u * s.x + v * s.y
				thing("stool", c.x, c.y, rnd.randf() * TAU)
				solids.append([c.x, c.y, 0.18, base + 0.5])
	for i in 1 + rank: amid("stool", 0.5, 0.5, func(p: Vector2, _n: Vector2) -> float: return -absf(p.distance_to(fire) - 1.35))
	if chance(0.5): by_wall("cradle", by_fire)
	by_wall("crate2")
	if rank > 0: by_wall("barrel")
	by_wall("basket")
	if roomy:
		var bare := func(q: Vector2, _n: Vector2) -> float:      # where it is emptiest
			var far := 6.0
			for r in taken: far = minf(far, q.distance_to(r.get_center()))
			return far
		for n: String in ["decoBench0", "barrel2", "grainBin", "decoBench0", "shelf", "sackPile", "chest", "decoBench0", "crate2", "dryingRack"]: by_wall(n, bare, 0.0, 1.0, 1.85 if n in ["shelf", "dryingRack"] else 0.0)
		if hearths.size() > 1:
			var by_other := Vector2(hearths[1][0], hearths[1][1])
			amid("elmTable", 2.3, 1.9, func(q: Vector2, _n: Vector2) -> float: return -absf(q.distance_to(by_other) - 2.6) - absf(q.y) * 0.3)
			amid("iHide_1", 1.3, 1.3, func(q: Vector2, _n: Vector2) -> float: return -absf(q.distance_to(by_other) - 1.7), [0.4, 1.9], false)
			for i in 2: amid("stool", 0.5, 0.5, func(q: Vector2, _n: Vector2) -> float: return -absf(q.distance_to(by_other) - 1.35))
	# on the walls
	var ends_ := func(_p: Vector2, n: Vector2) -> float: return 2.0 if absf(n.x) > 0.5 else 0.0
	by_wall("iTools", from_door, 1.35, 1.0, 2.0)
	if rank > 0:
		by_wall("wallHanging_1" if rank > 1 or chance(0.5) else "wallHanging_3", ends_, 2.35, 1.0, 2.5)
		by_wall("roundShield_%d" % (1 + rnd.randi() % 3), ends_, 1.75, 1.0, 2.4)
	if rank > 1: by_wall("wallHanging_2" if chance(0.5) else "decoWeave", ends_, 2.35 if rank < 2 else 2.2, 1.0, 2.5)
	for i in 1 + rank: by_wall("decoShelf", by_fire, 1.55, 1.0, 2.2)
	if chance(0.4): by_wall("decoWreath", ends_, 1.8, 1.0, 2.2)
	# on the floor: hides by the fire, rushes everywhere
	amid("iHide_%d" % (1 + rnd.randi() % 2), 1.3, 1.3, func(p: Vector2, _n: Vector2) -> float: return -absf(p.distance_to(fire) - 1.7), [0.4, 1.9], false)
	strewn(0.11)
	if rank > 0: hung_up(["decoHams"], rank)
	hung_up({"fisher": ["fishDried", "fishDried", "iFood_1", "hHerb_1"], "farmer": ["iFood_1", "iFood_2", "iFood_3", "hHerb_2"], "weaver": ["hHerb_1", "hHerb_3", "iFood_1", "iFood_3"]}.get(craft, ["iFood_1", "iFood_3", "hHerb_1", "hHerb_2"]), 3 + 2 * rank)
