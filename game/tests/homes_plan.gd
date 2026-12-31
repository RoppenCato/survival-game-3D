extends RefCounted
## A village's house as a plan: which pieces of the building (build.gd) stand where, what stands within, what it is called. It comes out of a seed, a kind, a craft and a rank, and is laid by homes_make.gd on the building ground,
## with the same rules as the player's own, so that whatever is bettered in the building is bettered here when they are made anew.
## A house is one or more masses: a mass is a block of squares of two metres with a roof of its own direction. Where two of them stand in one another the roofs make their valleys and hips by themselves (roofs): the
## height over every corner of a square is asked, and the four together say which piece lies there. The middle of its lot is 0, 0, the door looks south (+z), y 0 is the ground.

const W := 2.8
const H := PI / 2.0

class Mass:
	var x0 := 0
	var x1 := 0
	var z0 := 0
	var z1 := 0
	var along := "x"              ## which way its ridge goes
	var a := "gable"              ## how it ends at x0 (or z0) and at x1 (z1): gable, hip, or in: within another
	var b := "gable"
	func has(x: float, z: float) -> bool: return x > x0 and x < x1 and z > z0 and z < z1
	func over(x: float, z: float) -> float:
		var h := minf(z - z0, z1 - z) if along == "x" else minf(x - x0, x1 - x)
		if a in ["hip", "half"]: h = minf(h, (x - x0 if along == "x" else z - z0) + (2.0 if a == "half" else 0.0))      # half: the upper part alone is cut back
		if b in ["hip", "half"]: h = minf(h, (x1 - x if along == "x" else z1 - z) + (2.0 if b == "half" else 0.0))
		return h

class Flank:                       ## a side of the house, two metres of it
	var x := 0                    ## its middle
	var z := 0
	var nx := 0                   ## which way is out
	var nz := 0
	func turn() -> float: return atan2(nx, nz)
	func at() -> Vector2i: return Vector2i(x, z)

var id := ""
var kind := ""
var craft := ""
var rank := 1                     ## 0 poor, 1 plain, 2 rich
var south := false
var no := 0                       ## the seed
var rnd := RandomNumberGenerator.new()
var w := 0.0                      ## the box it stands within, its eaves and props not counted
var d := 0.0
var P := []                       ## the pieces: [k, x, y, z, a, which look, paint, how far pushed out]
var extra := []                   ## shapes that are no piece: [shape, Transform3D, paint]
var hang := []                    ## what is laid on walls once they stand: [prop | hood | hung, x, z of the wall, y, which, along the wall]
var push := {}                    ## Vector3i(x, z, storey) of a wall -> steps out
var paint := {}                   ## a name -> the colour laid over it
var moss := 0.0                   ## how much moss may grow on its thatch (0: none, nor any thatch)
var things := []                  ## [shape, x, y, z, turned, size]
var rooms := []
var beds := []
var fires := []
var lamps := []
var smokes := []
var shafts := []
var slabs := []
var seats := []
var solids_out := []              ## what stops a man out of doors: [x, z, r, y]
var covers := []                  ## ground under its roofs that has no floor: [x0, z0, x1, z1]
var door := Vector3.ZERO
var doors := []
var sods := []                    ## where sod lies: [its masses, its eaves]. It is thinner than straw, and the heads of posts came out through it
var proud := []                   ## the one great gable, on the hall and one or two proud houses of a village, that has horns and red carved boards: [x, z, half its width, aisles and all]. All other boards are plain wood and cross nowhere, on small roofs and gates always (Angus, GD, after three who judged blind)
var fixed := []                   ## beds that have their place: [x, z, turned], and
var keep := []                    ## floor that stays free, for what a raid finds there: [x, z, how far round] (a house that stands in the place of another: homes_kinds.gd, "the south's")
var roomy := false               ## so long a room that a second round of goods stands in what the first left empty
var base := 0.18                  ## how high its floor lies

func chance(p: float) -> bool: return rnd.randf() < p
func one(L: Array) -> Variant: return L[rnd.randi() % L.size()]

func mass(x0: int, x1: int, z0: int, z1: int, along := "x", a := "gable", b := "gable") -> Mass:
	var m := Mass.new()
	m.x0 = x0; m.x1 = x1; m.z0 = z0; m.z1 = z1; m.along = along; m.a = a; m.b = b
	return m

func piece(k: String, x: float, y: float, z: float, a := 0.0, v := -1, pt := "", more := {}) -> Array:
	var q := [k, x, y, z, a, v, pt, more]
	P.append(q)
	return q

# ---------------------------------------------------------------- the shell

func cells(M: Array) -> Dictionary:
	var o := {}
	for m: Mass in M: for x in range(m.x0 + 1, m.x1, 2): for z in range(m.z0 + 1, m.z1, 2): o[Vector2i(x, z)] = true
	return o

func edges(C: Dictionary) -> Array[Flank]:
	var o: Array[Flank] = []
	for c: Vector2i in C:
		for n: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			if C.has(c + n * 2): continue
			var e := Flank.new()
			e.x = c.x + n.x
			e.z = c.y + n.y
			e.nx = n.x
			e.nz = n.y
			o.append(e)
	return o

func height(M: Array, cx: float, cz: float, x: float, z: float) -> float:
	var h := -99.0
	for m: Mass in M: if m.has(cx, cz): h = maxf(h, m.over(x, z))
	return h

## As height, and a little way out over the walls as well, where the sod goes on down to the eaves.
func sod(M: Array, x: float, z: float) -> float:
	var h := -99.0
	for m: Mass in M:
		var mx: float = 0.45 if m.along == "z" or m.a != "gable" and m.b != "gable" else 0.0
		var mz: float = 0.45 if m.along == "x" or m.a != "gable" and m.b != "gable" else 0.0
		if x > m.x0 - mx and x < m.x1 + mx and z > m.z0 - mz and z < m.z1 + mz: h = maxf(h, m.over(x, z))
	return h

## The pieces of a roof over these masses, its eaves at y. k: roof, roofT; low: half as steep.
func roofs(M: Array, y: float, k: String, low := false, pt := "roof") -> void:
	var L := []
	var by := 0.5 if low else 1.0
	for c: Vector2i in cells(M):
		var q := []      # the four corners, from (-1, -1) round over (1, -1)
		for s: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]: q.append(height(M, c.x, c.y, c.x + s.x, c.y + s.y))
		var foot: float = q.min()
		var up := []
		for h: float in q: up.append(int(h - foot > 0.5))
		var name_ := k + ("L" if low else "")
		var a := 0.0
		match up:
			[1, 1, 0, 0]: a = 0.0
			[1, 0, 0, 1]: a = H
			[0, 0, 1, 1]: a = PI
			[0, 1, 1, 0]: a = -H
			[1, 0, 0, 0]: name_ += "O"; a = 0.0
			[0, 0, 0, 1]: name_ += "O"; a = H
			[0, 0, 1, 0]: name_ += "O"; a = PI
			[0, 1, 0, 0]: name_ += "O"; a = -H
			[1, 1, 0, 1]: name_ += "I"; a = 0.0
			[1, 0, 1, 1]: name_ += "I"; a = H
			[0, 1, 1, 1]: name_ += "I"; a = PI
			[1, 1, 1, 0]: name_ += "I"; a = -H
			_:
				var peak := height(M, c.x, c.y, c.x, c.y)
				if up.max() == 1 or peak < foot + 0.5:
					push_error("%s: no roof piece for %s at %s" % [id, up, c])
					continue
				for m: Mass in M: if m.has(c.x, c.y) and is_equal_approx(m.over(c.x, c.y), peak): a = 0.0 if m.along == "x" else H      # the top of a roof six metres wide: one piece closes over it from both sides (fit.gd)
		L.append([name_, c.x, y + foot * by, c.y, a, {"phase": 10, "peak": 0.0} if up.max() == 0 else {"phase": 10}])
	L.sort_custom(func(p: Array, r: Array) -> bool: return p[2] < r[2])
	for q: Array in L: piece(q[0], q[1], q[2], q[3], q[4], -1, pt, q[5])

## The crest over a ridge where another as high comes in from the side: there no two slopes meet that would close it by themselves. at: the middles, every two metres.
func crown(at: Array, y: float, a: float) -> void:
	for q: Vector2 in at: piece("ridge", q.x, y, q.y, a, -1, "roof", {"phase": 16})

## A block of rooms: floor, walls of so many storeys, roof, what fills the gables, timbers. o: walls {Vector2i(x, z) of a side: kind, "" for none}, up the same for the upper storey, wall, high, gable (kinds), v (a kind's look), roof, low, floor, timbers, y
func block(M: Array, o := {}) -> void:
	var C := cells(M)
	var E := edges(C)
	var y0: float = o.get("y", base)
	var n: int = o.get("storeys", 1)
	var look: Dictionary = o.get("v", {})
	var walls: Dictionary = o.get("walls", {})
	var upper: Dictionary = o.get("up", {})
	var k: String = o.get("wall", "daub")
	var high: String = o.get("high", k)
	var posts: bool = o.get("timbers", true)
	if o.get("floor", "floor") != "": for c: Vector2i in C: piece(o.get("floor", "floor"), c.x, y0, c.y, 0.0, -1, "floor")
	for s in n:
		var y := y0 + s * W
		if s: for c: Vector2i in C: if not o.get("hole", []).has(c): piece("floor", c.x, y, c.y, 0.0, -1, "floor")
		for e in E:
			var is_: String = (upper if s else walls).get(e.at(), high if s else k)
			if is_ == "": continue
			piece(is_, e.x, y, e.z, e.turn(), look.get(is_, -1), "door" if is_ == "door" else "wall" if s == 0 else "high", {"edge": e.at(), "storey": s, "open": is_ == "door"})
		if posts: _frame(C, E, y, (upper if s else walls), y0)
	var top := y0 + n * W
	var rise: float = o.get("rise", 0.0)
	if rise > 0.0:      # its walls go on by less than a storey, so that a roof can come down far over a porch and leave room for a man under it. Where an aisle opens (sides left out of it) there is a beam alone
		for e in E:
			if not o.get("rise_open", []).has(e.at()): piece(o.get("rise_wall", "wall"), e.x, top, e.z, e.turn(), look.get(o.get("rise_wall", "wall"), -1), "high", {"phase": 9.0, "top": [rise, 0.0, rise, 0.0]})
			piece("beam", e.x, top + rise, e.z, e.turn(), -1, "timber", {"phase": 9.2})
		for m: Mass in M: for c: Vector2 in [Vector2(m.x0, m.z0), Vector2(m.x1, m.z0), Vector2(m.x1, m.z1), Vector2(m.x0, m.z1)]: piece("post", c.x, top + rise - W, c.y, 0.0, -1, "timber", {"phase": 9.1})
		top += rise
	var low: bool = o.get("low", false)
	_ends(M, C, E, top, o.get("gable", "gable"), low, look, o.get("skip", []))
	roofs(M, top, o.get("roof", "roof"), low, o.get("paint_roof", "roof"))
	if str(o.get("roof", "")).begins_with("roofT"): sods.append([M, top])
	if posts: _rakes(M, E, top, low, o.get("skip", []))

## Round posts at the corners, beams along the foot and the head of the walls.
func _frame(C: Dictionary, E: Array[Flank], y: float, walls: Dictionary, _y0: float) -> void:
	var at := {}
	for e in E:
		if walls.get(e.at(), "x") == "" and not walls.has("posts"): pass
		var along := Vector2i(e.nz, -e.nx)
		for s: int in [-1, 1]:
			var c: Vector2i = e.at() + along * s
			at[c] = at.get(c, []) + [Vector2i(absi(e.nx), absi(e.nz))]
	for c: Vector2i in at:
		var turns := false
		for q: Vector2i in at[c]: if q != at[c][0]: turns = true
		if turns: piece("post", c.x, y, c.y, 0.0, -1, "timber")
	for e in E:
		if walls.get(e.at(), "x") != "": if y < base + 0.5: piece("beam", e.x, y, e.z, e.turn(), -1, "timber")
		piece("beam", e.x, y + W, e.z, e.turn(), -1, "timber")

## What stands over the walls up to the slope, at every side the roof does not end at: boards or clay, cut to it.
func _ends(M: Array, C: Dictionary, E: Array[Flank], top: float, k: String, low: bool, look: Dictionary, skip: Array) -> void:
	var by := 0.5 if low else 1.0
	for e in E:
		if skip.has(e.at()): continue
		var q := _over(M, e) * by
		var mid := height(M, e.x - e.nx, e.z - e.nz, e.x, e.z) * by
		if _closes(M, e.x - e.nx, e.z - e.nz) == ("x" if e.nx else "z"): mid = height(M, e.x - e.nx, e.z - e.nz, e.x - e.nx, e.z - e.nz) * by      # no piece cuts back the top of a roof six metres wide: it goes on to the end, and the boards up to it
		if maxf(maxf(q.x, q.y), mid) < 0.3: continue
		var a := e.turn()
		if k == "gable" and minf(q.x, q.y) < 0.1 and absf(mid - (q.x + q.y) / 2.0) < 0.1:
			piece("gableL" if low else "gable", e.x, top, e.z, a if q.x > q.y else a + PI, look.get("gable", -1), "gable", {"phase": 12})
			continue
		var kk: String = "wall" if k == "gable" else k
		var y := 0.0
		while maxf(maxf(q.x, q.y), mid) - y > 0.3:
			var cut := [q.x - y, mid - q.x, q.x - y, mid - q.x] if absf(mid - (q.x + q.y) / 2.0) < 0.1 else [mid - y, mid - q.x, mid - y, q.y - mid]      # one slope over it, or the top of the roof
			piece(kk, e.x, top + y, e.z, a, look.get(kk, -1), "gable", {"phase": 12 + y / 100.0, "top": cut if absf(mid - (q.x + q.y) / 2.0) > 0.1 else [mid - y, (q.y - q.x) / 2.0, mid - y, (q.y - q.x) / 2.0]})
			y += W

	for c: Vector2i in C:      # over a hip such a top ends in the air: a small gable stands there on the hip's upper edge (until 2026-12-31 it was open, and one looked in from any height)
		var way := _closes(M, c.x, c.y)
		if way == "": continue
		var foot := height(M, c.x, c.y, c.x - 1, c.y - 1) * by
		for n: Vector2i in ([Vector2i(1, 0), Vector2i(-1, 0)] if way == "x" else [Vector2i(0, 1), Vector2i(0, -1)]):
			var f := c + n * 2
			if not C.has(f) or _closes(M, f.x, f.y) == way or height(M, f.x, f.y, c.x + n.x, c.y + n.y) * by > foot + 0.5 * by: continue
			var rise := height(M, c.x, c.y, c.x, c.y) * by - foot
			piece("wall", c.x + n.x, top + foot, c.y + n.y, atan2(n.x, n.y), look.get("wall", -1), "gable", {"phase": 12.5, "top": [rise, rise, rise, -rise]})

## No aisle and no lean-to goes on to the end of a side the roof comes down over with a whole hip: its straw stood out over the hip like a board. Such an end is cut back in its upper part alone ("half"), or the aisle ends before it.
func _past_a_hip() -> void:
	for q: Array in P:
		if not q[0].ends_with("O"): continue
		for r: Array in P:
			if r == q or not (r[7].has("lean") or r[7].get("phase", 0) == 11) or not r[0].begins_with("roof"): continue
			var d := Vector2(absf(r[1] - q[1]), absf(r[3] - q[3]))
			if d.x < 2.1 and d.y < 2.1 and minf(d.x, d.y) < 0.1 and absf(r[2] - q[2]) < 1.2: push_error("%s: the roof beside the hip at %.0f, %.0f goes on past it" % [id if id else kind, q[1], q[3]])

## Where one piece of roof closes over a square from both sides, which way its ridge goes; "" where it does not.
func _closes(M: Array, x: float, z: float) -> String:
	var h := height(M, x, z, x, z)
	for s: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]: if height(M, x, z, x + s.x, z + s.y) > h - 0.5: return ""
	for m: Mass in M: if m.has(x, z) and is_equal_approx(m.over(x, z), h): return m.along
	return ""

## A wall across a mass from one long side to the other, and boards up to its roof: behind an open porch under the same roof, or where a lower roof meets a higher house. at: where along the ridge; way: 1 or -1, which way is out; walls by their middle as in block, "" for none.
func across(m: Mass, at: int, way: int, top: float, k: String, o := {}) -> void:
	var E: Array[Flank] = []
	var from := m.x0 if m.along == "z" else m.z0
	var to := m.x1 if m.along == "z" else m.z1
	for u in range(from + 1, to, 2):
		var e := Flank.new()
		e.x = u if m.along == "z" else at
		e.z = at if m.along == "z" else u
		e.nx = 0 if m.along == "z" else way
		e.nz = way if m.along == "z" else 0
		E.append(e)
	var v: Dictionary = o.get("v", {})
	for e in E:
		var is_: String = o.get("walls", {}).get(e.at(), k)
		if is_ != "": piece(is_, e.x, base, e.z, e.turn(), v.get(is_, -1), "door" if is_ == "door" else "wall", {"edge": e.at(), "storey": 0, "open": is_ == "door"})
		if top > base + W + 0.1 and is_ != "": piece("wall", e.x, base + W, e.z, e.turn(), v.get("wall", -1), "high", {"phase": 9.0, "top": [top - base - W, 0.0, top - base - W, 0.0]})
		piece("beam", e.x, top, e.z, e.turn(), -1, "timber", {"phase": 9.3})
	if o.get("gable", "gable") != "": _ends([m], {}, E, top, o.get("gable", "gable"), false, v, [])

## Something that stands out of doors under a roof of the house: benches, barrels, firewood.
func outside(n: String, x: float, z: float, a := 0.0, r := 0.0, high := 0.9, up := 0.0, s := 1.0) -> void:
	thing(n, x, z, a, up, s)
	if r > 0.0: solids_out.append([x, z, r, base + up + high])

## How high the roof is over the two ends of a side: at its own left and right, seen from within its own axes.
func _over(M: Array, e: Flank) -> Vector2:
	var a := e.turn()
	var along := Vector2(cos(a), -sin(a))
	var cx := e.x - e.nx
	var cz := e.z - e.nz
	return Vector2(height(M, cx, cz, e.x - along.x, e.z - along.y), height(M, cx, cz, e.x + along.x, e.z + along.y))

func _rakes(M: Array, E: Array[Flank], top: float, low: bool, skip: Array) -> void:
	for e in E:
		if skip.has(e.at()): continue
		var q := _over(M, e)
		if absf(q.x - q.y) < 0.5: continue
		piece("rakeL" if low else "rake", e.x, top + minf(q.x, q.y) * (0.5 if low else 1.0), e.z, e.turn() if q.y > q.x else e.turn() + PI, -1, "timber")

## An aisle along a long side: the roof goes on down over it, a metre out, and its wall is no higher than a man. S: the sides of the house it grows out of; it closes at both its ends. Within it is open to the house.
func aisle(S: Array, way: Vector2i, top: float, o := {}) -> void:
	var a := atan2(way.x, way.y)
	var k: String = o.get("wall", "daub")
	var v: Dictionary = o.get("v", {})
	var along := Vector2i(way.y, -way.x)
	var ends := {}
	for s: Vector2i in S:
		var f := s + way      # its outer wall stands a metre out
		piece(o.get("roof", "roof"), s.x, top - 1.0, s.y, a, -1, o.get("paint_roof", "roof"), {"phase": 11})
		if o.get("floor", "floor") != "": piece(o.get("floor", "floor"), f.x, base, f.y, 0.0, -1, "floor", {"phase": 1.5, "box": [0.0 if way.x < 0 else -9.0, 0.0 if way.x > 0 else 9.0, 0.0 if way.y < 0 else -9.0, 0.0 if way.y > 0 else 9.0]})
		var kk: String = o.get("walls", {}).get(s, k)
		if kk != "":
			piece(kk, f.x, base, f.y, a, v.get(kk, -1), "wall", {"phase": 12, "edge": s, "storey": 0})
			piece("beam", f.x, base, f.y, a, -1, "timber", {"phase": 14})
		piece("beam", f.x, top - 1.0, f.y, a, -1, "timber", {"phase": 14})
		for t: int in [-1, 1]:
			var c: Vector2i = f + along * t
			ends[c] = ends.get(c, 0) + 1
			if S.has(s + along * t * 2) or o.get("open", []).has(s + along * t): continue
			var ks: String = o.get("side", k)
			if ks == "": continue
			var turn := a + H * t
			var down := cos(turn) * way.x - sin(turn) * way.y      # its own x goes out, or in
			piece(ks, c.x - way.x * 0.5, base, c.y - way.y * 0.5, turn, v.get(ks, -1), "wall", {"phase": 13, "box": [-0.5, 0.5, -9.0, 9.0], "top": [top - 0.5 - base, -down, top - 0.5 - base, -down]})
			if top - base > W + 0.1: piece("wall", c.x - way.x * 0.5, base + W, c.y - way.y * 0.5, turn, v.get("wall", -1), "high", {"phase": 13, "box": [-0.5, 0.5, -9.0, 9.0], "top": [top - 0.5 - base - W, -down, top - 0.5 - base - W, -down]})
	for c: Vector2i in ends: if ends[c] == 1 or o.get("posts", false): piece("post", c.x, minf(base, top - 1.0 - W), c.y, 0.0, -1, "timber", {"phase": 13.5})      # as high as the eaves: what is too long of it stands in the ground

## A lean-to of one square's depth along sides of the house: a low slope from under its eaves (top) outward. from: the sides it stands against (all with the same way out). walls as in block, by its own outer sides; open: posts alone.
func lean_to(S: Array, way: Vector2i, top: float, o := {}) -> void:
	var a := atan2(way.x, way.y)
	var k: String = o.get("wall", "")
	var walls: Dictionary = o.get("walls", {})
	var y0: float = o.get("y", 0.05)
	var ends := {}
	for s: Vector2i in S:
		var c := s + way
		var f := s + way * 2
		if o.get("floor", "") != "": piece(o.floor, c.x, y0, c.y, 0.0, -1, "floor")
		var is_: String = walls.get(f, k)
		if is_ != "": piece(is_, f.x, y0, f.y, a, o.get("v", {}).get(is_, -1), "door" if is_ == "door" else "aisle")
		var along := Vector2i(way.y, -way.x)
		for t: int in [-1, 1]:
			var c2: Vector2i = f + along * t
			ends[c2] = ends.get(c2, 0) + 1
			if not S.has(s + along * t * 2):      # its two short sides
				var side := c + along * t
				var ks: String = walls.get(side, o.get("sides", k))
				if ks != "": piece(ks, side.x, y0, side.y, a + H * t, o.get("v", {}).get(ks, -1), "aisle")
		piece("beam", f.x, top - 1.0, f.y, a, -1, "timber")
	for c: Vector2i in ends: piece("post", c.x, minf(y0, top - 1.0 - W), c.y, 0.0, -1, "timber")
	if o.get("floor", "") == "": for s: Vector2i in S: covers.append([s.x + way.x - 1, s.y + way.y - 1, s.x + way.x + 1, s.y + way.y + 1])
	for s: Vector2i in S:
		var c := s + way
		piece("roofL", c.x, top - 1.0, c.y, a, -1, "roof", {"lean": true})      # sod lies on steep roofs only: a low one beside it is thatched

# ---------------------------------------------------------------- within

## A frame across the house at x (or z): two round posts, a beam over them, rafters under the roof.
func truss(at: float, m: Mass, y0: float, top: float) -> void:
	var half := (m.z1 - m.z0) / 2 if m.along == "x" else (m.x1 - m.x0) / 2
	var mid := (m.z1 + m.z0) / 2.0 if m.along == "x" else (m.x1 + m.x0) / 2.0
	var put := func(k: String, off: float, y: float, a: float) -> void:
		if m.along == "x": piece(k, at, y, mid + off, a + H, -1, "inner")
		else: piece(k, mid + off, y, at, a, -1, "inner")
	if half != 2: for s: int in [-1, 1]: put.call("post", (2.0 if half == 4 else 3.0) * s, y0, 0.0)
	for i in range(-half + 1, half, 2): put.call("beam", float(i), top, 0.0)
	for i in half / 2: for s: int in [-1, 1]:
		# along x a turn of a quarter lays its own x along -z
		var rise: float = -s if m.along == "z" else s
		put.call("rake", s * (half - 1.0 - i * 2.0), top + i * 2.0, 0.0 if rise > 0.0 else PI)

func thing(n: String, x: float, z: float, a := 0.0, up := 0.0, s := 1.0) -> void: things.append([n, snappedf(x, 0.001), snappedf(base + up, 0.001), snappedf(z, 0.001), snappedf(a, 0.001), s])

## A room, by its walls' faces. low: how high the roof lies over the wall on a side, by the way into the room from it, if that is not `eave`.
func room(x0: float, x1: float, z0: float, z1: float, eave: float, ridge: float, along: String, low := {}, more := {}) -> void:
	rooms.append({"x0": x0 + 0.12, "x1": x1 - 0.12, "z0": z0 + 0.12, "z1": z1 - 0.12, "y": base, "eave": eave, "ridge": ridge, "along": int(along == "x"), "low": low}.merged(more))
