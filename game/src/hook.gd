class_name Hook
extends RefCounted
## A rope with a hook on it, for who wants up on a wall (docs/raid-3d.md, "Ways in"). Robin, 2026-12-29: "it should be climbing up to the top, not over the whole wall and down on the other side. There should be hookspots you can
## see that you can hook on." On every wall that has a walk there are a few beams that stick out over its edge, with an iron ring in the end: goods and stones are hauled up on them, and a hook holds there. He throws from
## the ground, runs to the rope, climbs hand over hand, hangs with his eyes at the edge as long as he likes, and pulls himself over: then he STANDS on top, and goes where he will. The rope hangs there after him; he may
## go down by it again, on either side. Struck or letting go he slides down it, and is not hurt. Who stands guard on the walk runs to cut it. Nobody else goes by it: his fellows wait for the gate.

const THING := "hookRope"
const LONG := 12.5                ## metres from the ground to the walk, at the most
const LOW := 1.7
const FROM := 6.5                 ## so far from the foot of the wall he can throw it
const UP := 1.9                   ## metres a second
const DOWN := 2.8
const SLIDES := 6.0
const EYES := 1.52                ## so far under the edge his feet are when he looks over it
const APART := 24.0               ## between two of them on a wall of stone,
const APART_WOOD := 16.0          ## and on a palisade
const HEMP := Color("8d7850")
const IRON := Color("4b4a4c")
const HANGS := 0.30               ## the rope hangs so far out from the wall's face
const HOLDS := 0.33               ## and he so far behind it
const ASIDE := 0.85               ## he comes over the edge so far to the right of it

## The places: {o: the wall's outer face at the height of the walk (Vector3), u: inwards (Vector2), a: the same as an angle, edge: how high the battlement stands over the walk, thick: how thick it is, foot: y of the ground
## outside, stand: where he comes to stand (Vector3), within: {z: how far in the walk ends, y: the ground there} or null, node, wood}
static var spots: Array = []
static var on := {}               ## while he is on it: {s: the spot, side: "out" or "in", how: throw, runs, up, hang, over, back (over the edge again), down, slide, t, from, hp, hook}
static var hung := {}             ## where it hangs: {s, side, hook, rope, tail}
static var _left: Array = []      ## ropes that fall down: [node, seconds, speed]
static var _cuts := {}            ## who runs to cut it: {m, t}
static var _ask := 0.0

static func new_world() -> void:
	spots = []
	on = {}
	hung = {}
	_left = []
	_cuts = {}

static func start() -> void: _cuts = {}

static func has() -> bool: return Play.count(THING) > 0

# ---------------------------------------------------------------- where they are

## Open ground for him to stand on, and how high; null: something is there.
static func _ground(p: Vector2, r := 0.42) -> Variant:
	var g := Land.height(p.x, p.y)
	if g < 0.2 or Land.fresh(p.x, p.y) != null or Houses.room_at(p.x, p.y) != null: return null
	var y := maxf(g, Things.slab_at(p.x, p.y, g + 0.7))
	for q in Things.near(p.x, p.y): if Vector2(q[0] - p.x, q[1] - p.y).length() < q[2] + r and q[3] > y + 0.3 and q[4] < y + 1.7: return null
	for q in Things.walls_near(p.x, p.y):
		if q[5] < y + 0.3 or q[6] > y + 1.7: continue
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(q[0], q[1]), Vector2(q[2], q[3]))) < q[4] + r: return null
	var L := Tops.at(p.x, p.y)      # a rock, a stall, a heap
	if L.size() and (Tops.bar(L, p.x, p.y, y, Tops.STEP) > Tops.NONE or Tops.floor_at(p.x, p.y, y + 0.5) > y + 0.35): return null
	return y

## The foot of a wall on fairly level ground, with room before it to throw from.
static func _before(out: Vector2, u: Vector2, r := 0.42) -> Variant:
	var foot: Variant = _ground(out - u * (HANGS + HOLDS), r)
	if foot == null: return null
	for d: float in [1.6, 2.6]:
		var y: Variant = _ground(out - u * d)
		if y == null or absf(y - foot) > 0.5 * d: return null
	return foot

## On the walls of stone that stand in the world: the city's ring, the castle's, Vesterborg's.
static func lay() -> void:
	var L: Array = Data.home().walls.filter(func(q: Array) -> bool: return q[4] >= 1.0 and Vector2(q[0] - q[2], q[1] - q[3]).length() > 3.0)
	var rings := []      # those that stand by each other are one wall, and out is away from its middle
	for q: Array in L:
		var c := Vector2(q[0] + q[2], q[1] + q[3]) / 2.0
		var mine := []
		for r: Dictionary in rings: if absf(r.high - q[5]) < 30.0 and r.L.any(func(w: Array) -> bool: return c.distance_to(Vector2(w[0] + w[2], w[1] + w[3]) / 2.0) < 30.0) : mine.append(r)
		if mine.is_empty(): rings.append({"L": [q], "high": q[5]})
		else:
			mine[0].L.append(q)
			for r: Dictionary in mine.slice(1):
				mine[0].L.append_array(r.L)
				rings.erase(r)
	var gates: Array = Data.home().get("gates", [])
	for r: Dictionary in rings:
		var mid := Vector2.ZERO
		for q: Array in r.L: mid += Vector2(q[0] + q[2], q[1] + q[3]) / 2.0 / r.L.size()
		var had := []
		for q: Array in r.L:
			var c := Vector2(q[0] + q[2], q[1] + q[3]) / 2.0
			if had.any(func(p: Vector2) -> bool: return p.distance_to(c) < APART) or gates.any(func(g: Dictionary) -> bool: return Vector2(g.x, g.z).distance_to(c) < 9.0): continue
			var u := Vector2(q[2] - q[0], q[3] - q[1]).normalized().orthogonal()
			if u.dot(mid - c) < 0.0: u = -u
			if _stone(c, u, q): had.append(c)

static func _stone(c: Vector2, u: Vector2, q: Array) -> bool:
	var half: float = q[4]
	var top: float = q[5]
	var out := c - u * half
	var foot: Variant = _before(out, u)
	if foot == null or top - foot > LONG or top - foot < LOW + 1.0: return false
	# its battlement, if it has one
	var edge := 0.0
	var thick := 0.3
	for w in Things.walls_near(out.x, out.y):
		if w[4] >= 1.0 or w[4] < 0.2 or absf(w[6] - top) > 0.4 or w[5] < top + 0.5: continue
		var n := Geometry2D.get_closest_point_to_segment(out + u * 0.3, Vector2(w[0], w[1]), Vector2(w[2], w[3]))
		if n.distance_to(out) > 0.8: continue
		edge = maxf(edge, w[5] - top)
		thick = maxf(thick, w[4] * 2.0)
	var stand := out + u * (thick + 0.55)
	if absf(Things.slab_at(stand.x, stand.y, top + 0.5) - top) > 0.3: return false
	for w in Things.walls_near(stand.x, stand.y):      # a tower's own wall beside it
		if w[4] < 1.0 and w[5] > top + 0.4 and w[6] < top + 1.5 and stand.distance_to(Geometry2D.get_closest_point_to_segment(stand, Vector2(w[0], w[1]), Vector2(w[2], w[3]))) < w[4] + 0.36: return false
	_put({"o": Vector3(out.x, top, out.y), "u": u, "edge": edge, "thick": thick, "foot": foot, "wood": false})
	return true

## On a palisade: a step of boards behind the logs to stand on, breast high under their points, and a ladder down from it. L: the wall's corners; high: how high the logs stand.
static func palisade(L: Array, high: float, mid: Vector2, not_by: Array) -> void:
	var had: Array = spots.filter(func(s: Dictionary) -> bool: return s.wood).map(func(s: Dictionary) -> Vector2: return Vector2(s.o.x, s.o.z))
	for i in L.size() - 1:
		var l: float = L[i].distance_to(L[i + 1])
		if l < 5.0: continue
		var n := maxi(1, int(l / 3.0))
		var tries := range(n).map(func(k: int) -> float: return (k + 0.5) / n)
		tries.sort_custom(func(a: float, b: float) -> bool: return absf(a - 0.5) < absf(b - 0.5))
		for k: float in tries:
			var c: Vector2 = L[i].lerp(L[i + 1], k)
			if minf(k, 1.0 - k) * l < 2.4 or had.any(func(p: Vector2) -> bool: return p.distance_to(c) < APART_WOOD) or not_by.any(func(q: Array) -> bool: return q[0].distance_to(c) < q[1]): continue
			var u: Vector2 = (L[i + 1] - L[i] as Vector2).normalized().orthogonal()
			if u.dot(mid - c) < 0.0: u = -u
			if _wooden(c, u, high): had.append(c)

static func _wooden(c: Vector2, u: Vector2, high: float) -> bool:
	var s := u.orthogonal()
	var ys := [-1.6, 0.0, 1.6].map(func(k: float) -> float: return Land.height(c.x + s.x * k, c.y + s.y * k))
	if ys.max() - ys.min() > 0.7: return false
	var out := c - u * 0.15
	var foot: Variant = _before(out, u, 0.3)
	if foot == null: return false
	var y: float = ys.max() + high - 1.05
	for a: float in [-1.7, -0.6, 0.6, 1.7]: for d: float in [0.75, 1.5, 2.3]:
		var p := c + u * d + s * a
		if _ground(p, 0.25) == null: return false
	# the step: boards on brackets that go into the logs, two posts under its inner edge
	var a := atan2(u.x, u.y)
	var B := Basis(Vector3.UP, a)
	var W := RaidWall.Wood.new()
	var ground := Land.height(c.x + u.x, c.y + u.y)
	for i in 5: W.board(Vector3(0, -0.04, 0.24 + i * 0.235), Vector3(1.85, 0.04, 0.11), Basis.IDENTITY, RaidWall.tone(i))
	for x: float in [-1.6, 0.0, 1.6]:
		W.log(Vector3(x, -0.15, 0.05), Vector3(x, -0.15, 1.38), 0.07, 0.07, RaidWall.tone(1), 0.0, 6)
		var p := c + u * 1.26 + Vector2(cos(a), -sin(a)) * x
		W.log(Vector3(x, Land.height(p.x, p.y) - y - 0.3, 1.26), Vector3(x, 0.0, 1.26), 0.085, 0.075, RaidWall.tone(2), 0.0, 7)
		Things.solid([p.x, p.y, 0.09, y - 0.1, ground - 1.0])
	var node := W.node(Vector3(c.x, y, c.y))
	node.basis = B
	node.visibility_range_end = 160.0
	# a slab that lies turned has its measures about its own middle, as Houses.out_of has them
	var m := c + u * 0.75
	RaidWall._slab({"x0": m.x - 1.85, "x1": m.x + 1.85, "z0": m.y - 0.62, "z1": m.y + 0.62, "y": y, "a": a, "high": 1.0})
	_ladder(c + u * 1.36 + Vector2(cos(a), -sin(a)) * 1.25, a, y)
	_put({"o": Vector3(out.x, y, out.y), "u": u, "edge": 1.05 + 0.24, "thick": 0.32, "foot": foot, "wood": true})
	return true

## Leaned on the inner edge of the step. p: its top; a: the way it goes down.
static func _ladder(p: Vector2, a: float, to: float) -> void:
	var out := Vector2(sin(a), cos(a))
	var foot := Land.height(p.x + out.x, p.y + out.y)
	var n := maxi(2, ceili((to - foot) / 0.33))
	var long := n * 0.145
	var W := RaidWall.Wood.new()
	for s: float in [-0.26, 0.26]: W.log(Vector3(s, foot - to - 0.1, long + 0.1), Vector3(s, 0.75, -0.15), 0.045, 0.04, RaidWall.tone(2), 0.0, 6)
	for i in n:
		var u := (i + 1) / float(n)
		W.log(Vector3(-0.27, (foot - to) * (1.0 - u) - 0.03, long * (1.0 - u)), Vector3(0.27, (foot - to) * (1.0 - u) - 0.03, long * (1.0 - u)), 0.026, 0.026, RaidWall.tone(0), 0.0, 5)
		var z0 := -0.2
		var z1 := long * (1.0 - u) + 0.25
		var m := p + out * (z0 + z1) / 2.0
		var s := {"x0": m.x - 0.42, "x1": m.x + 0.42, "z0": m.y - (z1 - z0) / 2.0, "z1": m.y + (z1 - z0) / 2.0, "y": lerpf(foot, to, u), "a": a, "high": 1.0, "rung": 1.0}
		RaidWall._slab(s)
		if not is_same(Build.slabs, Data.home().slabs): Build.slabs.append(s)
	W.node(Vector3(p.x, to, p.y)).basis = Basis(Vector3.UP, a)

static func _put(s: Dictionary) -> void:
	s.a = atan2(s.u.x, s.u.y)
	s.stand = _at(s, ASIDE, 0.0, s.thick + 0.55)
	# how far in the walk goes, and whether one comes down there
	s.within = null
	if not s.wood:
		var z: float = s.thick + 0.6
		while z < 6.0:
			var p := _at(s, 0.0, 0.0, z)
			if absf(Things.slab_at(p.x, p.z, s.o.y + 0.4) - s.o.y) > 0.3: break
			z += 0.1
		var q := _at(s, 0.0, 0.0, z + 0.62)
		var y: Variant = _ground(Vector2(q.x, q.z))
		if y != null and s.o.y - y < LONG and s.o.y - y > 1.0: s.within = {"z": z, "y": y}
	s.node = _beam(s)
	spots.append(s)

## A place by the spot: x to the right as one looks in over the wall, y over the walk, z inwards from the wall's face.
static func _at(s: Dictionary, x: float, y: float, z: float) -> Vector3:
	return Vector3(s.o.x - cos(s.a) * x + s.u.x * z, s.o.y + y, s.o.z + sin(s.a) * x + s.u.y * z)

## A small hoist: two posts on the walk with a piece across, and over the battlement between them the beam, held up by a strut against the wall. Where ropes have run it is worn pale, and a ring of iron hangs in its end.
## One sees it from the ground against the sky, from before as a gate of three timbers and from the side as an arm.
const TALL := 0.30                ## its beam lies so far over the battlement
static func _beam(s: Dictionary) -> MeshInstance3D:
	var W := RaidWall.Wood.new()
	var y: float = s.edge + TALL
	var z1: float = s.thick + 0.20
	var dark := Color("614c37")
	for x: float in [-0.46, 0.46]:
		W.board(Vector3(x, (y + 0.42) / 2.0, z1), Vector3(0.07, (y + 0.42) / 2.0, 0.07), Basis.IDENTITY, dark.darkened(0.10))
		W.log(Vector3(x * 0.95, y - 0.30, z1), Vector3(x * 0.25, y + 0.24, z1), 0.036, 0.036, dark, 0.0, 6)
	W.board(Vector3(0, y + 0.32, z1), Vector3(0.68, 0.075, 0.085), Basis.IDENTITY, dark.lightened(0.05))
	W.board(Vector3(0, y + 0.13, (z1 + 0.30 - 0.66) / 2.0), Vector3(0.085, 0.10, (z1 + 0.30 + 0.66) / 2.0), Basis.IDENTITY, dark)
	W.log(Vector3(0, y - 0.72, 0.03), Vector3(0, y + 0.06, -0.46), 0.052, 0.052, dark.lightened(0.06), 0.0, 6)
	W.board(Vector3(0, y + 0.134, -HANGS), Vector3(0.093, 0.104, 0.07), Basis.IDENTITY, Color("c2a67c"))
	for z: float in [-0.60, z1]: W.board(Vector3(0, y + 0.13, z), Vector3(0.099, 0.114, 0.028), Basis.IDENTITY, IRON)
	for i in 12:      # the ring hangs from its end, seen from before
		var a := i * TAU / 12.0
		var b := (i + 1) * TAU / 12.0
		W.log(Vector3(sin(a) * 0.15, y - 0.13 + cos(a) * 0.15, -0.63), Vector3(sin(b) * 0.15, y - 0.13 + cos(b) * 0.15, -0.63), 0.022, 0.022, IRON.lightened(0.12), 0.0, 5)
	var n := W.node(s.o)
	n.basis = Basis(Vector3.UP, s.a)
	n.visibility_range_end = 170.0
	return n

# ---------------------------------------------------------------- the rope's way at a spot

## Where it bites; where it hangs down; on which ground; and himself on it so many metres over that.
static func _bite(s: Dictionary, side: String) -> Vector3: return _at(s, 0.0, s.edge + TALL + 0.24, -HANGS) if side == "out" else _at(s, 0.0, 0.06, s.within.z + 0.04)
static func _bottom(s: Dictionary, side: String) -> float: return s.foot if side == "out" else s.within.y
static func _his(s: Dictionary, side: String) -> Vector3: return _at(s, 0.0, 0.0, -HANGS - HOLDS) if side == "out" else _at(s, 0.0, 0.0, s.within.z + 0.04 + HOLDS + 0.06)
static func _foot(s: Dictionary, side: String) -> Vector3:
	var p := _his(s, side)
	return Vector3(p.x, _bottom(s, side), p.z)
static func _high(s: Dictionary, side: String) -> float: return s.o.y + (s.edge if side == "out" else 0.0) - EYES
static func _faces(s: Dictionary, side: String) -> float: return s.a if side == "out" else wrapf(s.a + PI, -PI, PI)

## From where he hangs over the edge and on to his feet: u from 0 to 1.
static func _over(s: Dictionary, side: String, u: float) -> Vector3:
	var h: float = _high(s, side) - s.o.y
	var L: Array
	if side == "out": L = [[0.0, 0.0, h, -HANGS - HOLDS], [0.34, 0.60, s.edge - 0.72, -0.40], [0.62, ASIDE, s.edge + 0.02, 0.12], [0.80, ASIDE, s.edge * 0.55, s.thick + 0.36], [1.0, ASIDE, 0.0, s.thick + 0.55]]
	else: L = [[0.0, 0.0, h, s.within.z + 0.43], [0.45, 0.2, -0.75, s.within.z + 0.36], [0.8, 0.5, 0.03, s.within.z - 0.12], [1.0, ASIDE, 0.0, minf(s.within.z - 0.35, s.thick + 0.55)]]
	for i in L.size() - 1:
		if u > L[i + 1][0]: continue
		var k := smoothstep(L[i][0], L[i + 1][0], u)
		return _at(s, lerpf(L[i][1], L[i + 1][1], k), lerpf(L[i][2], L[i + 1][2], k), lerpf(L[i][3], L[i + 1][3], k))
	return _at(s, L[-1][1], L[-1][2], L[-1][3])

# ---------------------------------------------------------------- what he can do there

## The nearest he could throw at from where he stands, whatever way he looks.
static func near(p: Vector3, far := FROM) -> Variant:
	var best: Variant = null
	var m := far
	for s: Dictionary in spots:
		var d := Vector2(s.o.x - p.x, s.o.z - p.z)
		if d.length_squared() > 400.0: continue
		var foot := _foot(s, "out")
		var e := Vector2(foot.x - p.x, foot.z - p.z).length()
		if e > m or absf(foot.y - p.y) > 1.6 or d.dot(s.u) < 0.2: continue
		m = e
		best = s
	return best

static func what(add: Callable, p: Vector3) -> void:
	var h: Hero = Main.it.hero
	if not on.is_empty() or not has() or h.heavy or not h.ground or h.swim: return
	var look := Vector2(sin(h.yaw), cos(h.yaw))
	for s: Dictionary in spots:
		if absf(s.o.x - p.x) > 12.0 or absf(s.o.z - p.z) > 12.0: continue
		if absf(p.y - s.o.y) < 0.6 and Vector2(s.stand.x - p.x, s.stand.z - p.z).length() < 1.5:      # up there: by it down again, on the side he looks to
			var side := "in" if s.within != null and look.dot(s.u) > 0.25 else "out"
			var at := _at(s, 0.0, 0.0, 0.3 if side == "out" else s.within.z)
			add.call("Climb down", at.x, s.o.y + 1.2, at.z, 0.9, down.bind(s, side))
			return
		if not hung.is_empty() and is_same(hung.s, s):
			var foot := _foot(s, hung.side)
			if foot.distance_to(p) < 1.6:
				add.call("Climb the rope", foot.x, p.y + 1.7, foot.z, 0.8, begin.bind(s, hung.side, "runs"))
				return
	var t: Variant = near(p)
	if t == null or Vector2(t.o.x - p.x, t.o.z - p.z).normalized().dot(Vector2(sin(Main.it.view.yaw), cos(Main.it.view.yaw))) < 0.5: return
	add.call("Throw the hook", t.o.x, minf(p.y + 2.2, _bite(t, "out").y), t.o.z, 1.5, throw.bind(t))

## While he hangs there: what E does.
static func asks() -> Variant:
	if on.is_empty() or on.how != "hang": return null
	var at := _bite(on.s, on.side)
	return {"label": "Climb up", "x": at.x, "y": at.y + 0.4, "z": at.z, "go": over}

static func throw(s: Dictionary) -> void:
	var h: Hero = Main.it.hero
	_take_in()
	begin(s, "out", "throw")
	h.act("throwAxe", {"track": "throwAxe", "dur": 0.8, "hit": 0.5, "k": 14.0, "root": true})
	Snd.at("throw_axe", h.p + Vector3(0, 1.4, 0), 0.4, 0.8)
	hung = {"s": s, "side": "out", "hook": _iron(), "rope": _rope(), "tail": _rope()}
	_draw()

static func begin(s: Dictionary, side: String, how: String) -> void:
	var h: Hero = Main.it.hero
	on = {"s": s, "side": side, "how": how, "t": 0.0, "from": h.p, "hp": Play.S.hp, "yaw": h.yaw}

## From the walk over its edge and down by the rope, which is laid over that side first if it lies elsewhere.
static func down(s: Dictionary, side: String) -> void:
	if hung.is_empty() or not is_same(hung.s, s) or hung.side != side:
		_take_in()
		hung = {"s": s, "side": side, "hook": _iron(), "rope": _rope(), "tail": _rope()}
		Snd.at("hit_iron", _bite(s, side), 0.25, 1.3)
	begin(s, side, "back")

static func over() -> void:
	if on.is_empty() or on.how != "hang": return
	on.how = "over"
	on.t = 0.0

## His rope is in his hands again.
static func _take_in() -> void:
	if hung.is_empty(): return
	for k: String in ["rope", "tail", "hook"]: if is_instance_valid(hung[k]): _left.append([hung[k], 0.6, 0.0])
	hung = {}

## Off it: on his feet where he is, or in the air.
static func let_go(falls: bool) -> void:
	if on.is_empty(): return
	var h: Hero = Main.it.hero
	h.fixed = null
	h.rung = false
	h.climbs = false
	h.v = Vector3.ZERO
	h.ground = not falls
	h.still = true
	h.air = 0.0
	on = {}
	_cuts = {}
	Play.wear()

## Somebody up there has cut it.
static func cut() -> void:
	if hung.is_empty(): return
	Snd.at("arms.axe", _bite(hung.s, hung.side), 0.7, 1.2)
	_take_in()
	if on.is_empty() or on.how in ["over", "throw", "runs"]:
		if not on.is_empty() and on.how != "over": let_go(false)
		return
	let_go(true)

static func tick(dt: float) -> void:
	for q: Array in _left.duplicate():
		q[1] -= dt
		q[2] += 9.0 * dt
		if is_instance_valid(q[0]): q[0].position.y -= q[2] * dt
		if q[1] > 0.0: continue
		if is_instance_valid(q[0]): q[0].queue_free()
		_left.erase(q)
	_guards(dt)
	if on.is_empty() or dt <= 0.0: return
	var h: Hero = Main.it.hero
	var s: Dictionary = on.s
	if h.down: return let_go(true)
	if Play.S.hp < on.hp - 0.01 and on.how in ["up", "hang", "down", "over", "back"]:      # struck, his hands slip
		if on.how == "over" and on.t > 0.8 or on.how == "back" and on.t < 0.4: pass
		else:
			on.how = "slide"
			on.t = 0.0
	on.hp = Play.S.hp
	on.t += dt
	var I: Hands = Main.it.hands
	var ahead: float = I.k.w - I.k.s
	var yaw := _faces(s, on.side)
	var at := h.p
	var top: float = _high(s, on.side)
	var clip := "idle"
	var climbs := true
	match on.how:
		"throw":
			h.fixed = null
			h.turn_to = atan2(s.o.x - h.p.x, s.o.z - h.p.z)
			if on.t < _flies() + 0.36: return _draw()
			Snd.at("hit_iron", _bite(s, "out"), 0.3, 1.3)
			Raid.noise(_bite(s, "out"), "walk")
			on.how = "runs"
			on.t = 0.0
			on.from = h.p
			Play.wear()
			return
		"runs":      # to the foot of it
			var foot := _foot(s, on.side)
			var e := Vector2(foot.x - h.p.x, foot.z - h.p.z)
			if e.length() > 0.12 and on.t < 2.5:
				var go := e.normalized() * minf(e.length(), 4.4 * dt)
				at = Vector3(h.p.x + go.x, h.p.y, h.p.z + go.y)
				at.y = h.floor_at(at.x, at.z)
				yaw = atan2(e.x, e.y) if e.length() > 0.5 else yaw
				clip = "jog"
				climbs = false
				if ahead < 0.0: return let_go(false)
			else:
				at = foot
				on.how = "up"
		"up":
			at = _his(s, on.side)
			at.y = h.p.y + (0.0 if ahead < 0.0 else UP * (2.0 if Feats.won("ways") else 1.0) * dt)
			if ahead < 0.0: on.how = "down"
			if at.y >= top:
				at.y = top
				on.how = "hang"
				on.held = ahead > 0.0
				on.t = 0.0
		"hang":
			at = _his(s, on.side)
			at.y = top
			if ahead < 0.0: on.how = "down"
			elif ahead > 0.0 and (not on.get("held", false) or on.t > 0.35): over()      # who keeps on goes over; who lets go of the key hangs there and looks
			on.held = ahead > 0.0
		"over":
			var u := minf(1.0, on.t / 1.15)
			at = _over(s, on.side, u)
			climbs = u < 0.55
			clip = "jog" if u > 0.8 else "idle"
			if u >= 1.0:
				h.p = s.stand if on.side == "out" else at
				h.drawn = h.p.y
				if on.side == "out" and Raid.here != "": Feats.count("way", "rope")
				Raid.noise(h.p, "bent")
				Snd.say("land", 0.35)
				return let_go(false)
		"back":      # out over the edge backwards
			var u := minf(1.0, on.t / 1.0)
			at = _over(s, on.side, 1.0 - u)
			climbs = u > 0.35
			if u >= 1.0: on.how = "down"
		"down":
			at = _his(s, on.side)
			at.y = h.p.y - (0.0 if ahead > 0.0 else DOWN * dt)
			if ahead > 0.0: on.how = "up"
			if at.y <= _bottom(s, on.side) + 0.01:
				h.p = _foot(s, on.side)
				Snd.say("land", 0.4)
				Raid.noise(h.p, "bent")
				return let_go(false)
		"slide":
			at = _his(s, on.side)
			at.y = h.p.y - SLIDES * dt
			if at.y <= _bottom(s, on.side) + 0.05:
				h.p = _foot(s, on.side)
				Snd.say("land", 0.8)
				return let_go(false)
	if I.jump and on.how in ["up", "hang", "down"]:      # he lets go of it himself
		on.how = "slide"
		on.t = 0.0
	I.jump = false
	h.p = at
	h.climbs = climbs and on.how != "hang"
	h.rung = climbs
	h.fixed = {"x": at.x, "y": at.y, "z": at.z, "yaw": lerp_angle(h.yaw, yaw, 1.0 - exp(-10.0 * dt)), "tilt": 0.0 if not climbs else 0.28 if on.how == "over" or on.how == "back" else -0.06, "clip": clip, "rate": 1.0 if clip == "jog" else 0.5, "k": 14.0, "rope": true}
	_draw()

static func _flies() -> float: return clampf(on.from.distance_to(_bite(on.s, "out")) / 16.0, 0.25, 0.7)

# ---------------------------------------------------------------- who stands guard up there

## Whoever watches from the same walk, and knows of him, runs there with his knife.
static func _guards(dt: float) -> void:
	if hung.is_empty() or Raid.here == "" or on.is_empty() or not on.how in ["up", "hang", "down"]:
		_cuts = {}
		return
	if _cuts.is_empty():
		_ask -= dt
		if _ask > 0.0: return
		_ask = 0.4
		for m: RaidMen in Raid.men:
			if not m.tower or m.mood != "roused" or not m.b.alive or absf(m.b.p.y - hung.s.o.y) > 1.2: continue
			if m.b.p.distance_to(hung.s.stand) > 24.0 or not _along(m.b.p, hung.s.stand): continue
			_cuts = {"m": m, "t": 0.0}
			return
	elif not Raid.men.has(_cuts.m) or not _cuts.m.b.alive: _cuts = {}

## Whether the walk goes on all the way from one place to the other.
static func _along(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / 0.6)
	for i in range(1, n):
		var p := a.lerp(b, float(i) / n)
		if absf(Things.slab_at(p.x, p.z, p.y + 0.6) - p.y) > 0.7: return false
	return true

## Is this the man who is to cut it: how he goes there, as Foes.mind gives it; else null.
static func cutter(m: RaidMen, dt: float) -> Variant:
	if _cuts.is_empty() or _cuts.m != m or hung.is_empty(): return null
	var e := Vector2(hung.s.stand.x - m.b.p.x, hung.s.stand.z - m.b.p.z)
	if e.length() > 0.7: return [m.b.K.run * 0.75, atan2(e.x, e.y), 10.0]
	_cuts.t += dt
	var o := [0.0, _faces(hung.s, "in"), 10.0]
	if _cuts.t > 1.5:
		_cuts = {}
		cut()
	return o

# ---------------------------------------------------------------- how it looks

static func _rope() -> MeshInstance3D:
	var W := RaidWall.Wood.new()
	W.log(Vector3.ZERO, Vector3.UP, 0.021, 0.021, HEMP, 0.0, 6)
	return W.node()

static func _iron() -> MeshInstance3D:
	var W := RaidWall.Wood.new()
	W.log(Vector3(0, -0.20, 0), Vector3(0, 0.04, 0), 0.016, 0.018, IRON, 0.0, 6)
	for i in 3:
		var u := Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0))
		W.log(Vector3(0, -0.18, 0), u * 0.10 + Vector3(0, -0.19, 0), 0.014, 0.013, IRON, 0.0, 6)
		W.log(u * 0.10 + Vector3(0, -0.19, 0), u * 0.13 + Vector3(0, -0.06, 0), 0.013, 0.006, IRON, 0.03, 6)
	return W.node()

static func _between(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a
	var l := maxf(0.05, d.length())
	var u := d / l
	var s := u.cross(Vector3.RIGHT if absf(u.x) < 0.8 else Vector3.FORWARD).normalized()
	n.transform = Transform3D(Basis(s, u * l, s.cross(u)), a)

static func _draw() -> void:
	if hung.is_empty(): return
	var h: Hero = Main.it.hero
	var s: Dictionary = hung.s
	var bite := _bite(s, hung.side)
	var how: String = on.get("how", "")
	if how == "throw":
		var u := clampf((on.t - 0.36) / _flies(), 0.0, 1.0)
		var hand := h.p + Vector3(sin(h.yaw) * 0.35, 1.5, cos(h.yaw) * 0.35)
		var at := hand.lerp(bite, u) + Vector3(0, sin(u * PI) * 1.3, 0)
		hung.hook.position = at
		hung.hook.rotation = Vector3(u * 7.0, s.a, 0)
		_between(hung.rope, hand, at)
		hung.tail.visible = false
		return
	hung.hook.position = bite + (Vector3(-s.u.x, 0, -s.u.y) * 0.02 if hung.side == "out" else Vector3.ZERO)
	hung.hook.rotation = Vector3(-1.2, s.a, 0)
	hung.tail.visible = true
	var low := Vector3(bite.x, _bottom(s, hung.side) + 0.05, bite.z)
	if hung.side == "in":      # made fast to the post, over the walk and down
		var fast := _at(s, 0.0, 0.35, s.thick + 0.36)
		hung.hook.position = fast
		if on.is_empty() or how in ["over", "back", "runs"]: _between(hung.rope, fast, bite)
		else: _between(hung.rope, fast, bite)
		_between(hung.tail, bite, low)
		return
	if how in ["up", "hang", "down", "slide"]:
		var grip := h.p + Vector3(sin(s.a) * 0.31, 1.5, cos(s.a) * 0.31)
		_between(hung.rope, grip, bite)
		_between(hung.tail, low, grip)
	else:
		_between(hung.rope, low, bite)
		_between(hung.tail, low, low + Vector3(0.02, 0.06, 0.1))
