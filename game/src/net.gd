class_name Net
extends RefCounted
## The ground of a village as its people know it: squares of half a metre, free or not, trodden or not, and the way from one to another. Laid out by a worker
## when he first comes near (Net.new(...) reads only what does not change), so that it costs no frame.

const C := 0.5
const OFF_THE_WAY := 2.4          ## how much sooner they go round by a trodden way than straight over the grass

var x0 := 0.0
var z0 := 0.0
var w := 0
var h := 0
var free := PackedByteArray()
var way := PackedByteArray()      ## trodden, or a floor
var grid := AStarGrid2D.new()
var _doors: Array = []            ## where they are (x, z), and which way each looks out: 0 is south

## l: the island; box: the ground it covers; walls and solids as Things has them; slabs: floors to walk on; doors: always kept open; middle: where they come together
func _init(l: Land.Isle, box: Rect2, walls: Array, solids: Array, slabs: Array, doors: Array, middle: Vector2) -> void:
	x0 = box.position.x
	z0 = box.position.y
	w = ceili(box.size.x / C)
	h = ceili(box.size.y / C)
	var y := PackedFloat32Array()
	y.resize(w * h)
	free.resize(w * h)
	way.resize(w * h)
	for j in h:
		for i in w:
			var k := j * w + i
			var x := x0 + (i + 0.5) * C
			var z := z0 + (j + 0.5) * C
			y[k] = Land.high_on(l, x, z)
			free[k] = 1 if Land.shore_on(l, x, z) > 2.2 and Land.fresh(x, z) == null else 0
			way[k] = 1 if Land.worn_on(l, x, z) > 0.5 else 0
	var over := PackedByteArray()      # a floor laid by the side of the water: a jetty, a quay
	over.resize(w * h)
	for s: Dictionary in slabs:
		if s.get("high") or s.get("bench") or _aloft(l, s): continue
		if s.has("a") or s.has("to"):
			_floor_on(s, y, over)
			continue
		for j in range(maxi(0, floori((s.z0 - z0) / C)), mini(h, ceili((s.z1 - z0) / C))):
			for i in range(maxi(0, floori((s.x0 - x0) / C)), mini(w, ceili((s.x1 - x0) / C))):
				var x := x0 + (i + 0.5) * C
				if x < s.x0 + 0.25 or x > s.x1 - 0.25: continue
				var k := j * w + i
				y[k] = maxf(y[k], s.y)
				if free[k] == 0 and Land.fresh(x, z0 + (j + 0.5) * C) == null: over[k] = 1
				free[k] = 1
				way[k] = 1
	_paved(y, over)
	var steep := PackedInt32Array()
	for j in range(1, h - 1):
		for i in range(1, w - 1):
			var k := j * w + i
			if over[k]:      # nobody steps off it into the water: only what can be walked on counts (a jetty two squares broad had no way out to its end)
				for o: int in [1, w]: if absf((y[k + o] if free[k + o] else y[k]) - (y[k - o] if free[k - o] else y[k])) > 1.0: steep.append(k)
			elif maxf(absf(y[k + 1] - y[k - 1]), absf(y[k + w] - y[k - w])) > 1.0: steep.append(k)
	for k in steep: free[k] = 0
	walls = walls.filter(func(q: Array) -> bool: return q[6] < _stood(q, y, Land.high_on(l, q[0], q[1])) + 1.6)      # what is overhead, the wall over a door or a gable, stands in nobody's way, and must not be taken for one a step inside it
	for q: Array in walls:
		_bar(Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[4] + 0.30, q[4] > 1.0 and q[5] - q[6] > 2.4, over, y, q[5])      # (a haystack is as thick, and round at its ends)
	for q: Array in solids: _bar(Vector2(q[0], q[1]), Vector2(q[0], q[1]), q[2] + 0.30)
	for s: Dictionary in slabs:
		if s.get("bench") and s.has("a"): _bench(s)
		elif s.get("bench"): _bar(Vector2(s.x0, (s.z0 + s.z1) / 2.0), Vector2(s.x1, (s.z0 + s.z1) / 2.0), (s.z1 - s.z0) / 2.0 + 0.05) if s.x1 - s.x0 > s.z1 - s.z0 else _bar(Vector2((s.x0 + s.x1) / 2.0, s.z0), Vector2((s.x0 + s.x1) / 2.0, s.z1), (s.x1 - s.x0) / 2.0 + 0.05)
	_doors = doors.duplicate()
	_doors.append_array(_gaps(walls))
	for d: Vector3 in _doors:
		var m := Vector2(d.x, d.y)
		var by: Array = walls.filter(func(q: Array) -> bool: return q[4] < 0.3 and m.distance_to(Geometry2D.get_closest_point_to_segment(m, Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < 1.8)
		var set_down: Array = solids.filter(func(q: Array) -> bool: return q[2] > 0.2 and m.distance_to(Vector2(q[0], q[1])) < q[2] + 1.8)      # a hearth, a stool, a chest a step inside: nobody goes through it for the door's sake
		var thick: Array = walls.filter(func(q: Array) -> bool: return q[4] >= 0.3 and m.distance_to(Geometry2D.get_closest_point_to_segment(m, Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < q[4] + 1.8)      # the wheel of a crane between its legs
		for way_: float in [1.0, -1.0]:
			var on := Vector2(0, way_).rotated(-d.z)
			var ahead: Array = by.filter(func(q: Array) -> bool: return Geometry2D.segment_intersects_segment(m + on * 0.1, m + on * 1.7, Vector2(q[0], q[1]), Vector2(q[2], q[3])) != null)
			for side: float in [-0.12, 0.12]:
				for n in 8:
					var p := m + Vector2(side, way_ * minf(1.3, n * 0.2)).rotated(-d.z)
					# a wattle screen a step inside the door is not walked through (tests/raid_room.gd, Vesterborg)
					if n and by.any(func(q: Array) -> bool: return Geometry2D.segment_intersects_segment(m, p + (p - m).normalized() * 0.3, Vector2(q[0], q[1]), Vector2(q[2], q[3])) != null): break
					var k := at(p.x, p.y)
					# a door close by a corner: the square he steps on may have its middle on the other side of the wall that runs from there, and all then went through that wall (the city, 2026-12-29)
					if k >= 0 and n and by.any(func(q: Array) -> bool: return Geometry2D.segment_intersects_segment(m, place(k), Vector2(q[0], q[1]), Vector2(q[2], q[3])) != null): continue
					# nor may it have its middle in any wall at all, the first one neither: an opening close by a corner let one of Saltvik out through the corner itself
					if k >= 0 and by.any(func(q: Array) -> bool: return place(k).distance_to(Geometry2D.get_closest_point_to_segment(place(k), Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < q[4]): continue
					# nor may it lie in a wall that stands across the way: three centimetres on this side of its middle, and one went out through the back of a house at Alderholt
					if k >= 0 and n and ahead.any(func(q: Array) -> bool: return place(k).distance_to(Geometry2D.get_closest_point_to_segment(place(k), Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < 0.22): continue
					if k >= 0 and n and thick.any(func(q: Array) -> bool: return place(k).distance_to(Geometry2D.get_closest_point_to_segment(place(k), Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < q[4]): continue
					if k >= 0 and set_down.any(func(q: Array) -> bool: return place(k).distance_to(Vector2(q[0], q[1])) < q[2] + 0.05): continue
					if k >= 0: free[k] = 1
	_shut_in(near(middle.x, middle.y, 8.0))
	grid.region = Rect2i(0, 0, w, h)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for j in h:
		for i in w:
			var k := j * w + i
			if free[k] == 0: grid.set_point_solid(Vector2i(i, j))
			elif way[k] == 0: grid.set_point_weight_scale(Vector2i(i, j), OFF_THE_WAY)

## The highest one stands beside a wall: the ground at its foot, or the floor it goes round. On a steep street the ground at its end may lie two metres under the floor, and the wall was then taken for one overhead.
func _stood(q: Array, y: PackedFloat32Array, foot: float) -> float:
	var a := Vector2(q[0], q[1])
	var b := Vector2(q[2], q[3])
	var off := (b - a).normalized().orthogonal() * 0.7
	for u: float in [0.05, 0.5, 0.95]:
		for side: float in [-1.0, 1.0]:
			var p := a.lerp(b, u) + off * side
			var k := at(p.x, p.y)
			if k >= 0 and y[k] < maxf(q[6] + 0.6, q[5] - 0.6): foot = maxf(foot, y[k])      # (its foot may lie far under that floor, where the house stands on a steep plot: in the Overgate they went through a whole side of one)
	return foot

## The openings inside the houses: between two pieces of a wattle screen, or between its end and the wall across. They are a pace wide, and between squares of half a metre one was as good as shut: the back room was
## nobody's ground, and who slept in it did not come out (Kirkholm, tests/net_at.gd, 2026-12-29).
static func _gaps(walls: Array) -> Array:
	var o := []
	var thin: Array = walls.filter(func(q: Array) -> bool: return q[4] < 0.3 and q[5] - q[6] > 1.9 and not (q.size() > 7 and q[7] is float and q[7] > 0.0))      # (nor is the end of a fence a doorpost: between two gardens at Skarvik men stood for good)
	# a chest beside a screen makes no doorway: one opened the back wall of Havrestad's hall
	for q: Array in thin:
		if q[4] > 0.25: continue
		for e in 2:
			var a := Vector2(q[e * 2], q[e * 2 + 1])
			var u := (a - Vector2(q[2 - e * 2], q[3 - e * 2])).normalized()
			var m := WIDE
			for w: Array in thin:
				if is_same(w, q) or absf(w[6] - q[6]) > 2.4: continue
				var b := Vector2(w[0], w[1])
				var c := Vector2(w[2], w[3])
				if minf(a.distance_to(b), a.distance_to(c)) > 14.0: continue
				if Geometry2D.get_closest_point_to_segment(a, b, c).distance_to(a) < 0.3:      # it goes on there, or stands against it
					m = 0.0
					break
				var x: Variant = Geometry2D.segment_intersects_segment(a, a + u * WIDE, b, c)
				if x != null: m = minf(m, a.distance_to(x))
				for f: Vector2 in [b, c]:      # the next piece of the same screen
					var l := (f - a).dot(u)
					if l > 0.0 and absf((f - a).cross(u)) < 0.2: m = minf(m, l)
			if m < 0.62 or m >= WIDE: continue
			var mid := a + u * m / 2.0
			if not o.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(mid) < 0.25): o.append(Vector3(mid.x, mid.y, atan2(u.y, -u.x)))
	return o

const WIDE := 1.5

## A walk along a wall's top, high over the street that goes through its gate: nobody's ground.
func _aloft(l: Land.Isle, s: Dictionary) -> bool:
	var m := Vector2(s.x0 + s.x1, s.z0 + s.z1) / 2.0
	if s.has("a"): m = Houses.out_of(s, m.x, m.y)
	var under := Land.high_on(l, m.x, m.y)
	var wet: Variant = Land.fresh(m.x, m.y)
	under = maxf(under, 0.0)      # over the sea a floor is a jetty, however deep it is there (until 2026-12-31 nobody went out on any whose water was deep)
	if wet != null: under = maxf(under, wet)      # a bridge is as high as it is over the water, however deep that is
	return minf(s.y, s.get("to", s.y)) > under + (2.6 if wet == null else 3.4)      # (nobody walks under it there: the bridge at Humleby stands 2.7 m over its brook, and no one ever came to the farms beyond)

## A floor that lies turned, or slopes.
func _floor_on(s: Dictionary, y: PackedFloat32Array, over: PackedByteArray) -> void:
	var b := Houses.box(s)
	for j in range(maxi(0, floori((b.position.y - z0) / C)), mini(h, ceili((b.end.y - z0) / C))):
		for i in range(maxi(0, floori((b.position.x - x0) / C)), mini(w, ceili((b.end.x - x0) / C))):
			var f := Things.on_slab(s, x0 + (i + 0.5) * C, z0 + (j + 0.5) * C)
			if f == INF or f < 0.1 and Land.fresh(x0 + (i + 0.5) * C, z0 + (j + 0.5) * C) == null: continue      # (a landing's stairs go on down under the sea)
			var k := j * w + i
			if free[k] == 0 and Land.fresh(x0 + (i + 0.5) * C, z0 + (j + 0.5) * C) == null:      # (a bridge over a brook is as it was)
				if [Vector2(0.22, 0), Vector2(-0.22, 0), Vector2(0, 0.22), Vector2(0, -0.22)].any(func(d: Vector2) -> bool: return Things.on_slab(s, x0 + (i + 0.5) * C + d.x, z0 + (j + 0.5) * C + d.y) == INF): continue      # not on the very edge, over the water
				over[k] = 1
			y[k] = maxf(y[k], f)
			free[k] = 1
			way[k] = 1

func _bench(s: Dictionary) -> void:
	var m := Vector2(s.x0 + s.x1, s.z0 + s.z1) / 2.0
	var long: bool = s.x1 - s.x0 > s.z1 - s.z0
	var e := Vector2(s.x0, m.y) if long else Vector2(m.x, s.z0)
	var f := Vector2(s.x1, m.y) if long else Vector2(m.x, s.z1)
	_bar(Houses.out_of(s, e.x, e.y), Houses.out_of(s, f.x, f.y), minf(s.x1 - s.x0, s.z1 - s.z0) / 2.0 + 0.05)

## What cannot be walked to from the middle of the village is no place to be: the gap between a bed and the wall.
func _shut_in(from: int) -> void:
	if from < 0: return
	var there := PackedByteArray()
	there.resize(w * h)
	there[from] = 1
	var todo := PackedInt32Array([from])
	while todo.size():
		var k := todo[todo.size() - 1]
		todo.remove_at(todo.size() - 1)
		var i := k % w
		if i == 0 or i == w - 1 or k < w or k >= w * (h - 1): continue
		for q: int in [k - 1, k + 1, k - w, k + w]:
			if free[q] and there[q] == 0:
				there[q] = 1
				todo.append(q)
	free = there

## flat: a wall of stone two metres thick ends straight, and the way through a gate in it is as wide as it looks.
## over, y, top: a floor by the water that lies higher than its top is not barred by it: it is the face of the quay one walks on (nobody came down to the jetties of the Long Quay, 2026-12-31).
func _bar(a: Vector2, b: Vector2, r: float, flat := false, over := PackedByteArray(), y := PackedFloat32Array(), top := INF) -> void:
	var u := (b - a).normalized()
	var long := a.distance_to(b)
	for j in range(maxi(0, floori((minf(a.y, b.y) - r - z0) / C)), mini(h, ceili((maxf(a.y, b.y) + r - z0) / C) + 1)):
		for i in range(maxi(0, floori((minf(a.x, b.x) - r - x0) / C)), mini(w, ceili((maxf(a.x, b.x) + r - x0) / C) + 1)):
			var p := Vector2(x0 + (i + 0.5) * C, z0 + (j + 0.5) * C)
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) >= r: continue
			if flat and ((p - a).dot(u) < -0.3 or (p - a).dot(u) > long + 0.3): continue
			if top < INF and over[j * w + i] and y[j * w + i] > top - 0.35: continue      # (a step of a hand down from the quay to the jetty is none)
			free[j * w + i] = 0

## The strip of dry ground before a quay or a jetty: it is nearer the water than anybody goes on a beach (2.2 m), but what lies before it there is a floor, as high as itself.
func _paved(y: PackedFloat32Array, over: PackedByteArray) -> void:
	var now := PackedInt32Array()
	for k in w * h:
		if free[k] or y[k] < 0.5: continue
		var i := k % w
		var j := k / w
		for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			for n in range(1, 6):
				var a := i + d.x * n
				var b := j + d.y * n
				if a < 0 or b < 0 or a >= w or b >= h or y[b * w + a] < 0.5: break
				if over[b * w + a]:
					if absf(y[b * w + a] - y[k]) < 0.3 and Land.fresh(x0 + (i + 0.5) * C, z0 + (j + 0.5) * C) == null: now.append(k)
					break
			if now.size() and now[-1] == k: break
	for k in now: free[k] = 1

## The number of the square at a place; -1 outside.
func at(x: float, z: float) -> int:
	var i := floori((x - x0) / C)
	var j := floori((z - z0) / C)
	return -1 if i < 0 or j < 0 or i >= w or j >= h else j * w + i

func is_free(x: float, z: float) -> bool:
	var k := at(x, z)
	return k >= 0 and free[k] == 1

func place(k: int) -> Vector2: return Vector2(x0 + (k % w + 0.5) * C, z0 + (k / w + 0.5) * C)

## The nearest free square within r metres, or -1.
func near(x: float, z: float, r := 3.0) -> int:
	var best := -1
	var m := 1e9
	var n := ceili(r / C)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var d := Vector2(i, j).length() * C
			if d >= m: continue
			var k := at(x + i * C, z + j * C)
			if k >= 0 and free[k]:
				m = d
				best = k
	return best

## The nearest free square on this side of the wall. Whoever leans against a thin one stands on a square that is not free, and the nearest that is may lie behind it: he then ran against a wattle screen for good
## (tests/raid_plays.gd, Havrestad's hall, 2026-12-29).
func beside(x: float, z: float, r := 3.0) -> int:
	var here := at(x, z)
	if here >= 0 and free[here]: return here
	var from := Vector2(x, z)
	var foot := Land.height(x, z)
	var W := []
	for q: Array in Things.walls_near(x, z):
		if q[6] < foot + 1.6 and q[5] > foot + 0.5: W.append([Vector2(q[0], q[1]), Vector2(q[2], q[3])])
	if W.is_empty(): return near(x, z, r)
	var best := -1
	var m := 1e9
	var n := ceili(r / C)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var k := at(x + i * C, z + j * C)
			if k < 0 or free[k] == 0: continue
			var to := place(k)
			var d := from.distance_to(to)
			if d >= m: continue
			var behind := false
			for q: Array in W:
				if Geometry2D.segment_intersects_segment(from, to, q[0], q[1]) != null:
					behind = true
					break
			if behind or _pocket(k): continue
			m = d
			best = k
	return best if best >= 0 else near(x, z, r)

## Three squares or fewer shut in on all sides, as between a bed and the chest at its foot: nobody stands there, and whoever was sent there found no way.
func _pocket(k: int) -> bool:
	var L := PackedInt32Array([k])
	var i := 0
	while i < L.size():
		var q := L[i]
		i += 1
		if q % w == 0 or q % w == w - 1 or q < w or q >= w * (h - 1): return false
		for o: int in [q - 1, q + 1, q - w, q + w]:
			if free[o] == 1 and not L.has(o): L.append(o)
		if L.size() > 3: return false
	return true

## Whether one may go straight from one place to another; along a way, only if it is trodden all along.
func clear(a: Vector2, b: Vector2, anyhow := false) -> bool:
	var ka := at(a.x, a.y)
	var kb := at(b.x, b.y)
	if ka < 0 or kb < 0: return false
	var keeps := not anyhow and way[ka] == 1 and way[kb] == 1
	var n := maxi(1, ceili(a.distance_to(b) / 0.25))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		var k := at(p.x, p.y)
		if k < 0 or free[k] == 0 or keeps and way[k] == 0: return false
	return true

## He is by this corner of his way and may go on to the next: near it, with nothing before the next one; else he goes all the way to it. By the nearness alone he counted the end of a screen as rounded
## while he was still on its wrong side, and walked against it for good.
func passed(way_: PackedVector2Array, i: int, p: Vector2) -> bool:
	var d := p.distance_to(way_[i])
	if d < 0.15: return true
	if i + 1 >= way_.size(): return d < 0.45
	# or he has been thrust past it: he does not go back for it. Five of Vesterborg stood in a doorway for good, those who were through it wanting in again to the corner they had missed
	return (d < 0.45 or d < 2.0 and (p - way_[i]).dot(way_[i + 1] - way_[i]) > 0.0) and clear(p, way_[i + 1], true)

## Which corner of a way he makes for first. Its first point is where it begins; who stands on no free square (off a bed, behind a screen's end) has to come there before he goes on:
## skipping it he walked from a bed in Skarvik straight against the screen beside it, for good.
func begins(way_: PackedVector2Array, p: Vector2) -> int:
	return 0 if way_.size() > 1 and not is_free(p.x, p.y) and p.distance_to(way_[0]) > 0.4 else 1

## The net is laid from posts and walls; he goes by the outlines of the things themselves (Tops), and a boulder, a well, a hay rack or a stall is larger than the posts in it: whoever followed the net stood against
## it for good. So the ground is felt over once more, from square k on, for so many microseconds. Where it left off; w * h: all of it.
func feel(k: int, us: int) -> int:
	var until := Time.get_ticks_usec() + us
	while k < w * h:
		if k % 16 == 0 and Time.get_ticks_usec() > until: return k
		if free[k]:
			var p := place(k)
			var L := Tops.at(p.x, p.y)
			if L.size() and _in_a_thing(L, p) and not _doors.any(func(d: Vector3) -> bool: return Vector2(d.x, d.y).distance_to(p) < 0.6): solid(k, true)
		k += 1
	return k

const FEEL := [Vector2.ZERO, Vector2(0.24, 0.0), Vector2(-0.24, 0.0), Vector2(0.0, 0.24), Vector2(0.0, -0.24)]
func _in_a_thing(L: Array[Tops.Stone], p: Vector2) -> bool:
	var y := Land.height(p.x, p.y)
	y = maxf(y, Things.slab_at(p.x, p.y, y + 0.6))
	var n := 0
	for o: Vector2 in FEEL:
		if Tops.bar(L, p.x + o.x, p.y + o.y, y, Tops.STEP) <= Tops.NONE: continue
		if o == Vector2.ZERO: return true
		n += 1
	return n > 1

## A square is shut (a door is barred) or free again.
func solid(k: int, on: bool) -> void:
	free[k] = 0 if on else 1
	_hold()
	grid.set_point_solid(Vector2i(k % w, k / w), on)
	_stale = true

# Which squares hang together. A search for a way that is not there goes over the whole ground and costs twenty frames (measured in a raid: men before a shut gate), so it is known
# beforehand. The free squares of a row lie in runs; two runs of neighbouring rows that touch are one part.
var _stale := true
var _runs: Array[PackedInt32Array] = []      ## for each row: from, to, number, and again
var _root := PackedInt32Array()

func _parts() -> void:
	_stale = false
	_runs.clear()
	_root.clear()
	var above := PackedInt32Array()
	for j in h:
		var o := j * w
		var row := PackedInt32Array()
		var i := free.find(1, o)
		var a := 0
		while i >= 0 and i < o + w:
			var e := free.find(0, i)
			if e < 0 or e > o + w: e = o + w
			var n := _root.size()
			_root.append(n)
			row.append(i - o)
			row.append(e - o)
			row.append(n)
			while a < above.size() and above[a + 1] <= i - o: a += 3
			var q := a
			while q < above.size() and above[q] < e - o:
				_root[_top(above[q + 2])] = _top(n)
				q += 3
			i = free.find(1, e) if e < o + w else -1
		_runs.append(row)
		above = row

func _top(n: int) -> int:
	while _root[n] != n:
		_root[n] = _root[_root[n]]
		n = _root[n]
	return n

## The part a free square belongs to, or -1.
func part(k: int) -> int:
	if _stale: _parts()
	if k < 0: return -1
	var R := _runs[k / w]
	var i := k % w
	for q in range(0, R.size(), 3): if i < R[q + 1]: return _top(R[q + 2]) if i >= R[q] else -1
	return -1

## As near as one can come to a place that cannot be reached.
func short_of(a: Vector2, b: Vector2) -> Vector2:
	var p := part(beside(a.x, a.y))
	if p < 0: return a
	var i := (b.x - x0) / C - 0.5
	var j := (b.y - z0) / C - 0.5
	var mid := clampi(roundi(j), 0, h - 1)
	var best := Vector2i(-1, -1)
	var m := 1e9
	for n in h:
		if maxf(0.0, n - absf(j - mid) - 1.0) > m: break
		for y: int in ([mid - n, mid + n] if n else [mid]):
			if y < 0 or y >= h: continue
			var R := _runs[y]
			for q in range(0, R.size(), 3):
				var x := clampi(roundi(i), R[q], R[q + 1] - 1)
				var d := Vector2(x - i, y - j).length()
				if d < m and _top(R[q + 2]) == p:
					m = d
					best = Vector2i(x, y)
	return Vector2(x0 + (best.x + 0.5) * C, z0 + (best.y + 0.5) * C) if best.x >= 0 else a

## The way from one place to another, with its needless corners taken away; empty if there is none.
func path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var s := beside(a.x, a.y)
	var e := beside(b.x, b.y)
	if s < 0 or e < 0 or part(s) != part(e): return PackedVector2Array()
	_hold()
	return _drawn(s, grid.get_id_path(Vector2i(s % w, s / w), Vector2i(e % w, e / w)))

# In a raid many ask at once, and one way across Vesterborg takes ten to thirty milliseconds to find: that is a frame one sees. So whoever walks asks for his way and has it a frame or two later; it is looked for
# beside the picture, one at a time, and nobody else touches the grid meanwhile (_hold).
var _jobs: Array = []
var _task := -1
var _now := {}

## A way is asked for: `had` says when it is there, and what it is then.
func ask(a: Vector2, b: Vector2) -> Dictionary:
	var q := {"s": beside(a.x, a.y), "e": beside(b.x, b.y), "ready": false, "l": []}
	if q.s < 0 or q.e < 0 or part(q.s) != part(q.e): q.ready = true
	else:
		_jobs.append(q)
		_begin()
	return q

func had(q: Dictionary) -> bool:
	if not q.ready and _task >= 0 and WorkerThreadPool.is_task_completed(_task): _hold()
	_begin()
	return q.ready

func drawn(q: Dictionary) -> PackedVector2Array: return _drawn(q.s, q.l)

func _begin() -> void:
	if _task >= 0 or _jobs.is_empty(): return
	_now = _jobs.pop_front()
	var q := _now
	var from := Vector2i(q.s % w, q.s / w)
	var to := Vector2i(q.e % w, q.e / w)
	_task = WorkerThreadPool.add_task(func() -> void: q.l = grid.get_id_path(from, to))

func _hold() -> void:
	if _task < 0: return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_now.ready = true

## The squares of a way as he walks it: straight where he can.
func _drawn(s: int, l: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	if l.is_empty(): return o
	var i := 0
	o.append(place(s))
	while i < l.size() - 1:
		var to := i + 1
		var from := Vector2(x0 + (l[i].x + 0.5) * C, z0 + (l[i].y + 0.5) * C)
		for step: int in [48, 34, 24, 17, 12, 8, 5, 3, 2]:
			var j := mini(i + step, l.size() - 1)
			if j <= to: break
			if clear(from, Vector2(x0 + (l[j].x + 0.5) * C, z0 + (l[j].y + 0.5) * C)):
				to = j
				break
		i = to
		var next := Vector2(x0 + (l[i].x + 0.5) * C, z0 + (l[i].y + 0.5) * C)
		_through_the_middle(o, next)
		o.append(_in_the_middle(next) if i < l.size() - 1 else next)
	return o

## A corner of the way that falls in a doorway itself is taken to the middle of it: half a metre to the side stands the post.
func _in_the_middle(p: Vector2) -> Vector2:
	for d: Vector3 in _doors:
		var o := Vector2(d.x, d.y)
		var q := (p - o).rotated(d.z)
		if absf(q.x) < 0.75 and absf(q.y) < 0.6: return o + Vector2(0.0, q.y).rotated(-d.z)
	return p

## Who goes through a door goes through the middle of it, not along its post; so through every door on the way, where one leads through a house and out again.
func _through_the_middle(way_: PackedVector2Array, b: Vector2) -> void:
	var a := way_[way_.size() - 1]
	var met := []
	for d: Vector3 in _doors:
		var o := Vector2(d.x, d.y)
		var from := (a - o).rotated(d.z)      # as the door sees them: its wall along x
		var to := (b - o).rotated(d.z)
		if from.y * to.y >= 0.0: continue
		var u := -from.y / (to.y - from.y)
		if absf(lerpf(from.x, to.x, u)) > 0.7: continue
		var side := signf(from.y)
		if absf(from.y) > 0.5: met.append([u - 0.001, o + Vector2(0, side * 0.35).rotated(-d.z)])
		if absf(to.y) > 0.5: met.append([u, o - Vector2(0, side * 0.35).rotated(-d.z)])
	met.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	for m: Array in met: way_.append(m[1])
