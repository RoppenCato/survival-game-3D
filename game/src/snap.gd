class_name Snap
## Where a piece goes when he looks somewhere: the corners of what stands, the places round them that a piece of a kind could take, and which of
## those he means. The rules and their numbers are the browser version's (measured there: 22 of 22 right at the first look).
##
## What costs is kept: the places round a corner depend only on the kind of piece and how he has turned it, and what is good about a place only
## on what stands. So a frame's work is to measure those near his line of sight.

## What he looks at: the place, the piece there if there is one, how far along the look (t); air: nothing within his reach.
class Sight:
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var p: Build.Piece
	var t := 0.0
	var ground := false
	var air := false
	var rock: Bed.Lump                    ## what he looks at is no ground but a rock, a stump, a table (bed.gd)

## Where the piece in his hand would go. held: at a place beside what stands; e: how far from his look.
class Ghost:
	var k := ""
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var a := 0.0
	var h := 0.0
	var held := false
	var e := 0.0
	var taken := false
	var cut: Fit.Cut                       ## how much of it there is room for, if not for all (fit.gd)
	var v := 0                             ## which of its kind it is, and whether its better face looks in (looks.gd)
	var inward := 0
	var out := 0                           ## a wall: how far it is pushed along its own z (dress.gd)
	var block: Variant = null              ## what it would stand in: a Bed.Lump or a Build.Piece
	var mode := -1                         ## a decoration: the kind of place it goes to there, and which of its forms do (decor.gd)
	var kinds: Array = []
	var good := 0.0                        ## what speaks for or against the place (Place)
	var loose := false                     ## he lays it freely (loosely)

	func at() -> Vector3:
		return Vector3(x, y, z)

## A corner that stands, with the ways the pieces at it are turned.
class Knot:
	var at := Vector3.ZERO
	var who: Array = []                    ## [the piece or the place on the rafters, its turn, a middle only, a fence's end]
	var ways := PackedFloat32Array()
	var mid := true
	var ends := 0                          ## how many fences end here
	var solid := false
	var way := Vector2.ZERO                ## toward the middle of the fence that ends here
	var places: Array = []
	var stamp := -1

	## Nothing but walls that stand on the ground meet here.
	func on_ground() -> bool:
		for q: Array in who: if not q[0] is Build.Piece or not q[0].K.fam in ["W", "P"] or q[0].y < at.y - 0.1: return false
		return Build.ground_at(at.x, at.z) > at.y - 0.02

## A place a piece could take.
class Place:
	var at := Vector3.ZERO
	var a := 0.0
	var first := Vector3.ZERO              ## the line through the piece there (Kind.line_a, line_b): its beginning, a fourth of it, its middle
	var step := Vector3.ZERO
	var mid := Vector3.ZERO
	var e := 0.0
	var seen := -1
	var version := -1
	var taken := false
	var h := 0.0
	var good := 0.0                        ## what speaks for or against it, whatever he looks at
	var cut: Fit.Cut

const SIDES := 1.45    ## how far from where he looks (metres) a place beside what stands may lie and still be the one he means
const REACH := 10.0    ## how far from his chest he can lay a piece; a roof, and beside what stands, somewhat farther
const CEL := 4.0
const FINE := 12.0     ## corners nearer each other than a twelfth of a metre are one

static var corners := {}          ## Vector3i -> Knot
static var _cells := {}           ## Vector2i -> Array of corners
static var _pool := {}            ## the places known for this kind and turn: Vector4i -> Place
static var _pool_for := ""
static var _stamp := 0
static var _look_no := 0
static var _last := []            ## what was asked last, and the answer: he who stands still costs nothing
static var _last_ghost: Ghost
static var lift := 0.0            ## how much higher or lower than it would lie he has set the piece in his hand (Ctrl or Alt and the wheel); until it is laid
static var level: Variant = null  ## the height he has chosen for a floor (the same): it stays until he turns to something else, so that a whole floor comes out level

static var part := 0              ## how much of the piece he has in hand (Sorts.HALF: a metre of it)

## A kind of piece in the size he has it in hand.
static func of_size(k: String) -> Build.Kind: return Sorts.kind(k, part)

static func clear() -> void:
	corners = {}
	_cells = {}
	_pool = {}
	_pool_for = ""
	_last = []

# ---------------------------------------------------------------- the corners

static func _bent(k: String) -> bool:
	return k == "fence" or k == "wattle" or k == "stoneW"

static func add(p: Build.Piece) -> void:
	if p.K.thing != "" or p.k in Build.HUNG or p.K.fam in ["U", "N"]: return
	for q in p.K.s: if not Askew.on_line(p.K, q): _add(p, p.X * q, p.a, false, _bent(p.k), p.at)
	for q in p.K.m: _add(p, p.X * q, p.a, true, false, p.at)

static func remove(p: Build.Piece) -> void:
	if p.K.thing != "" or p.k in Build.HUNG or p.K.fam in ["U", "N"]: return
	for q in p.K.s: if not Askew.on_line(p.K, q): _remove(p, p.X * q, _bent(p.k))
	for q in p.K.m: _remove(p, p.X * q, false)

## A place on Arnor's rafters takes hold as a piece that lay there would.
static func add_slot(f: Dictionary) -> void:
	var X := Transform3D(Basis(Vector3.UP, f.a), Vector3(f.x, f.y, f.z))
	for q in (Build.KIND[f.k] as Build.Kind).s: _add(f, X * q, f.a, false, false, X.origin)

static func _key(at: Vector3) -> Vector3i:
	return Vector3i((at * FINE).round())

## The corner at a point, looked for on both sides of a rounding.
static func corner_at(at: Vector3, r := 0.02) -> Knot:
	var a := _key(at)
	var c: Knot = corners.get(a)
	if c != null and c.at.distance_squared_to(at) < 0.0036: return c
	var lo := _key(at - Vector3(r, r, r))
	var hi := _key(at + Vector3(r, r, r))
	if lo == hi: return null
	for x in range(lo.x, hi.x + 1):
		for y in range(lo.y, hi.y + 1):
			for z in range(lo.z, hi.z + 1):
				c = corners.get(Vector3i(x, y, z))
				if c != null and c.at.distance_squared_to(at) < 0.0036: return c
	return null

static func _cell(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / CEL), floori(at.z / CEL))

## A fence's foot follows the ground: its end is the same end a little higher or lower.
static func _end_at(at: Vector3) -> Knot:
	var l = _cells.get(_cell(at))
	if l == null: return null
	for c: Knot in l:
		if c.ends and absf(c.at.x - at.x) < 0.08 and absf(c.at.z - at.z) < 0.08 and absf(c.at.y - at.y) < 0.9: return c
	return null

static func _add(who: Variant, at: Vector3, a: float, mid: bool, end: bool, middle: Vector3) -> void:
	var c: Knot = _end_at(at) if end else null
	if c == null: c = corner_at(at)
	if c == null:
		c = Knot.new()
		c.at = at
		corners[_key(at)] = c
		var k := _cell(at)
		if not _cells.has(k):
			var l: Array[Knot] = []
			_cells[k] = l
		_cells[k].append(c)
	c.who.append([who, a, mid, end, middle])
	_sum(c)

static func _remove(who: Variant, at: Vector3, end: bool) -> void:
	var c: Knot = _end_at(at) if end else null
	if c == null: c = corner_at(at)
	if c == null: return
	for i in range(c.who.size() - 1, -1, -1):
		if is_same(c.who[i][0], who): c.who.remove_at(i)
	if c.who.is_empty():
		corners.erase(_key(c.at))
		var k := _cell(c.at)
		_cells[k].erase(c)
		if _cells[k].is_empty(): _cells.erase(k)
	else: _sum(c)

static func _sum(c: Knot) -> void:
	c.ways = PackedFloat32Array()
	c.mid = true
	c.ends = 0
	c.solid = false
	c.stamp = -1
	for q: Array in c.who:
		if not q[2]: c.mid = false
		if q[3]:
			c.ends += 1
			c.way = Vector2(q[4].x - c.at.x, q[4].z - c.at.z)
		else: c.solid = true
		var new := true
		for a in c.ways:
			if absf(sin((a - q[1]) * 2.0)) < 0.03: new = false
		if new: c.ways.append(q[1])

# ---------------------------------------------------------------- where he looks

## The first ground or piece along the line of sight, no farther than he can reach; past his reach, the ground under the end of it. truly: by what is drawn of each piece; what is only nearly hit counts where nothing is.
static func look(o: Vector3, d: Vector3, him: Vector3, reach := REACH, truly := false) -> Sight:
	var chest := him + Vector3.UP
	var t0 := maxf(0.0, (chest - o).dot(d)) * 0.9
	var out := Sight.new()
	# how far the look stays within his reach
	var q := o - chest
	var b := q.dot(d)
	var disc := b * b - q.length_squared() + reach * reach
	var t1 := minf(t0 + 16.0, -b + sqrt(disc)) if disc > 0.0 else t0
	if t1 > t0:
		var hit := 1e9
		var mid := o + d * (t0 + t1) / 2.0
		var half := (t1 - t0) / 2.0
		var true_ := 1e9
		for p in Build.near(mid.x, mid.z, maxf(absf(d.x), absf(d.z)) * half + 3.0):
			if truly and (p.K.leaf or Build.ray(p, o, d, t0, minf(t1, true_), 0.35) < 1e9):      # (a door and a gate have no body between their cheeks, but leaves he looks at)
				var u := Build.touch(p, o, d, minf(t1, true_) + 0.1)
				if p.k in Build.FLAT: u -= 0.08      # a mat lies no higher than the boards' own box
				if u >= t0 and u < true_:
					true_ = u
					hit = u
					out.p = p
			if true_ < 1e9: continue
			var t := Build.ray(p, o, d, t0, minf(t1, hit), 0.02)
			if t < hit:
				hit = t
				out.p = p
		var end := minf(t1, hit)
		var g := _ground_along(o, d, t0, end)
		var rock := Bed.ray(o, d, t0, minf(end, g))
		if rock:
			out.p = null
			out.rock = rock[1]
			out.ground = true
			out.t = rock[0]
			var on := o + d * out.t
			out.x = on.x
			out.y = on.y
			out.z = on.z
			return out
		if g < end:
			out.p = null
			var at := o + d * g
			out.x = at.x
			out.z = at.z
			out.y = Build.ground_at(at.x, at.z)
			out.t = g
			out.ground = true
			return out
		if out.p != null:
			var at := o + d * hit
			out.x = at.x
			out.y = at.y
			out.z = at.z
			out.t = hit
			return out
	var at := o + d * maxf(t0, t1)
	out.x = at.x
	out.z = at.z
	out.y = maxf(Build.bed_at(at.x, at.z), Build.deck(at.x, at.z, at.y))
	out.t = maxf(t0, t1)
	out.ground = true
	out.air = true
	return out

static func _ground_along(o: Vector3, d: Vector3, t0: float, t1: float) -> float:
	var was := t0
	var t := t0
	while true:
		var at := o + d * t
		if at.y < Build.ground_at(at.x, at.z):
			if t == t0: return t0
			var a := was
			var b := t
			for i in 6:
				var m := (a + b) / 2.0
				var c := o + d * m
				if c.y < Build.ground_at(c.x, c.z): b = m
				else: a = m
			return b
		if t >= t1: return 1e9
		was = t
		t = minf(t1, t + 0.3)
	return 1e9

# ---------------------------------------------------------------- which place he means

## How far a piece laid so would be from his line of sight; what lies behind what he looks at (T, N) counts as farther. How much nearness along the
## look counts: a wall is seen through the open edges before it, a roof is not.
static func _off(K: Build.Kind, o: Vector3, d: Vector3, T: float, N: float, p: Place) -> float:
	var wall := K.fam == "W"
	var w0 := 1.5 if wall else 2.5
	var w1 := 0.12 if wall else 0.03 if K.fam == "S" else 0.1      # up to a floor on posts he looks in under it, at the ground behind
	var w2 := 0.03 if wall else 0.05
	var from := p.first - o
	var m := 1e9
	for i in (1 if p.step == Vector3.ZERO else 5):
		var q := from + p.step * i
		var t := q.dot(d)
		if t < 0.5: continue
		var e := sqrt(maxf(0.0, q.length_squared() - t * t)) + t * w2
		if t > T + 0.5: e += (t - T - 0.5) * 0.55
		elif t < N - w0: e += (N - w0 - t) * w1
		if e < m: m = e
	return m

static func _new_place(K: Build.Kind, at: Vector3, a: float) -> Place:
	var p := Place.new()
	p.at = at
	p.a = a
	var c := cos(a)
	var s := sin(a)
	var A := K.line_a if K.fam != "S" else Treads.line(at, a)
	var B := K.line_b
	p.first = at + Vector3(A.x * c + A.z * s, A.y, A.z * c - A.x * s)
	p.step = (at + Vector3(B.x * c + B.z * s, B.y, B.z * c - B.x * s) - p.first) / 4.0
	p.mid = p.first + p.step * 2.0
	return p

## The place in the pool, made when first asked for.
static func _place(K: Build.Kind, at: Vector3, a: float) -> Place:
	var n := K.alike
	var r := (at * FINE).round()
	var k := Vector4i(int(r.x), int(r.y), int(r.z), roundi(fposmod(a * n / TAU, 1.0) * 48.0) % 48)
	var p: Place = _pool.get(k)
	if p == null:
		p = _new_place(K, at, a)
		_pool[k] = p
	return p

static func _round_corner(K: Build.Kind, c: Knot, turns: PackedFloat32Array) -> Array:
	var o := []
	for b in turns:
		var x := cos(b)
		var y := sin(b)
		for w in K.s:
			var at := c.at - Vector3(w.x * x + w.z * y, w.y, w.z * x - w.x * y)
			if _bent(K.k):
				var g := Build.bed_at(at.x, at.z)
				if absf(g - at.y) < 0.7: at.y = g
			elif levels(K) and at.y < c.at.y + 0.01 and c.on_ground(): at.y = _clear(K, at, b)
			o.append(_place(K, at, b))
	if K.fam == "P":      # under what is there, on what is under that: it is cut to the room between them
		var g := maxf(Build.bed_at(c.at.x, c.at.z), Build.deck(c.at.x, c.at.z, c.at.y - 0.9))
		if c.at.y - g > 1.2 and c.at.y - g < K.s[1].y + 0.05: o.append(_place(K, Vector3(c.at.x, g, c.at.z), turns[0]))
	return o

## A floor laid within walls that were there first, their feet a little in the ground: it lies clear of the grass, as it would in the open.
static func _clear(K: Build.Kind, at: Vector3, a: float) -> float:
	var hi := at.y
	var b := Basis(Vector3.UP, a)
	for q in Build.POSTS:
		var w := at + b * (q * K.s[1].x * 0.9)
		hi = maxf(hi, Build.ground_at(w.x, w.z) + 0.05)
	return hi if hi < at.y + 0.35 else at.y

static func _turns(K: Build.Kind, c: Knot) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for b in c.ways:
		for i in (2 if K.alike == 2 else 4 if K.alike == 1 else 1): o.append(b + i * PI / 2.0)
	if K.fam == "W": o.append_array(Askew.goes_on(c))      # on round, as the last two walls bent
	return o

## The ghost. Beside what stands it takes the place that fits and lies nearest his line of sight (of all the ways its corners can meet theirs), turned by
## itself the way that place asks, unless he has turned it with the wheel (a); in the open it lies where he looks, facing him. `was` is the last frame's:
## it keeps its place until another is clearly nearer, or it would flicker. row: the first piece of a row laid with the button held.
static func aim(k: String, at: Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, free: bool, was: Ghost, row: Build.Piece) -> Ghost:
	if k == "rake": k = Timbers.leaning(at)
	var ask := [k, o, d, him, a, free, lift, level, was != null and was.held, row, Build.version, Points.pick, Looks.chosen.get(k), Decor.turns, part]
	if _last == ask and _last_ghost != null: return _last_ghost
	_last = ask
	if free and frees(k):
		_last_ghost = loosely(k, at, o, d, him, a)
		return _last_ghost
	if Decor.has(k):
		_last_ghost = Decor.aim(k, at, o, d, him, a, free, was, row)
		return _last_ghost
	var g := _aim(k, at, o, d, him, a, free, was, row) if not Skirts.knows(k) else Skirts.aim(Build.KIND[k], at, o, d, him, a, was)
	_last_ghost = g
	if Skirts.knows(k): return g      # what it is there it has found itself
	if levels(Build.KIND[k]):
		if level != null: _to_level(g)
	elif absf(lift) > 0.005 and not k in Build.HUNG: _to_height(g, g.y + lift)
	Looks.put(g, of_size(k), him, Points.pick >= 0 or free or not g.held and a != null)
	if not g.taken: _in_way(g)
	return g

# ---------------------------------------------------------------- laid freely

static var far := 5.0        ## how far off what he looked at last is: so far off it hangs where he looks into the air

## Whether a piece can be laid freely: all but what the water and the ground decide of.
static func frees(k: String) -> bool: return not k in Shipyard.YARDS and k != "slip" and not k.begins_with("claim")

## X (Robin, 2026-12-31: "I think we need some "free mode" key tho so you can place it exactly where you want"): its foot, or the back of what hangs, is exactly where he looks, so much higher as he has set it, turned as he
## has turned it. Nothing pulls at it and nothing cuts it, it may stand in what else stands, and what it touches holds it. Only a tree, another's ground, a doorway for a thing that would stop him in it, and the bare air refuse it.
static func loosely(k: String, at: Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant) -> Ghost:
	var v := -1
	var tile := k
	if Decor.has(k):
		var e: Array = Decor.only if Decor.only else Decor.first(k)
		k = e[0]
		v = e[1]
	var K := of_size(k)
	if not at.air: far = clampf(at.t, 1.5, 14.0)
	var w := Vector3(at.x, at.y, at.z) if not at.air else o + d * far
	var turn_: float = a if a != null else roundf(atan2(-d.x, -d.z) / Builder.TURNS.free) * Builder.TURNS.free
	var hung := K.fam == "N" or k in Build.HUNG
	if hung and a == null and at.p != null and at.p.K.fam in ["W", "G"]:      # it looks out from the wall he looks at, until he turns it
		turn_ = at.p.a + (0.0 if (at.p.inv * him).z >= Dress.out(at.p) else PI)
	if K.fam == "N": w.y -= Faces.handle(k, maxi(v, 0), not at.air and d.y < 0.0 and (at.p == null or at.p.K.fam != "W"))
	elif K.fam == "B": w.y += Timbers.BEAM - Timbers.DY[Timbers.UNDER] if not at.air else 0.0
	elif K.fam == "U": w.y += Skirts.loose_up() if not at.air else 0.0
	elif K.fam == "R" and not at.ground:      # a roof by the middle of its slope, on the ground by its foot
		var up := Vector2(9.0, -9.0)
		for q in K.s: up = Vector2(minf(up.x, q.y), maxf(up.y, q.y))
		w.y -= (up.x + up.y) / 2.0
	elif K.y > 0.0 and not at.air and (at.ground or at.p != null and at.p.K.deck): w.y += K.y
	w.y += lift
	if hung and at.p != null and at.p.K.fam in ["W", "G"] and Faces.knows(k): w = Faces.lies_on(k, maxi(v, 0), w, turn_, at.p)
	var g := _ghost(k, w, wrapf(turn_, -PI, PI), 0.0)
	g.loose = true
	if K.cut != null: g.cut = K.cut.twin()
	if Decor.has(tile):
		g.v = maxi(v, 0) if v >= 0 or K.vars < 2 else Build.which(K, g.x, g.y, g.z)
		g.mode = Decor.FLOOR
		g.kinds = Decor.known(tile)
	elif Skirts.knows(k): Skirts.loosely(g)
	else: Looks.put(g, K, him, true)
	for q in Build.near(g.x, g.z, 0.5): if q.k == k and q.at.distance_squared_to(w) < 0.0004 and absf(angle_difference(q.a, g.a)) < 0.02: g.taken = true
	if g.taken: return g
	var p := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	p.v = g.v
	p.loose = true
	g.h = Build.hold(p)
	var s := Bed.in_way(p)
	if s != null and not s.bears: g.block = s
	elif K.thing != "": g.block = Decor.in_doorway(K, g)
	if g.block != null: g.h = 0.0
	return g

## What it would stand in, if there is such: too much of it in a rock, a tree through it, a thing in a thing.
static func _in_way(g: Ghost) -> void:
	var p := Build.make(g.k, g.x, g.y, g.z, g.a, g.cut)
	if Build.framed(p): return
	g.block = Bed.in_way(p)
	if g.block == null and p.K.thing != "": g.block = Build.in_thing(p)
	if g.block != null: g.h = 0.0

## Whether it is the height itself that he chooses with the wheel (a floor), and not how much higher or lower than it would lie.
static func levels(K: Build.Kind) -> bool: return K.fam == "F" or K.fam == "f"

## The heights a floor can have here: without posts just over the ground under all of it, or a little in it; as high as its posts or its footing reach; what has neither may be set on something higher.
## One on posts may run into a slope as far as its lowest corner is clear of the ground, as it may when it is laid beside another (Robin, 2027-01-02: a walk from a pier up the shore "wouldnt let me put floors with
## legs at certain heights. Its as if the ground didnt allow it": each was lifted over the highest ground under it), and never under the water.
static func heights(g: Ghost) -> Vector2:
	var lo := 1e9
	var hi := -1e9
	var b := Basis(Vector3.UP, g.a)
	for q in Build.POSTS:
		var w := b * q
		var y := Build.bed_at(g.x + w.x, g.z + w.z)
		lo = minf(lo, y)
		hi = maxf(hi, y)
	var K: Build.Kind = Build.KIND[g.k]
	if g.k == "floorP":
		var water: Variant = Land.fresh(g.x, g.z)
		var least := maxf(lo + 0.05, (water if water != null else 0.0) + 0.1) if lo < hi - 0.1 else hi + 0.05
		return Vector2(minf(least, hi + 0.05), maxf(hi + 0.05, lo + Build.DEEP - 0.3))
	return Vector2(minf(hi, lo + 0.5) - 0.3, maxf(hi + 0.05, lo + K.legs - 0.03) if K.legs > 1.0 else hi + Build.WALL * 3.0)

static func _to_level(g: Ghost) -> void:
	var h := heights(g)
	_to_height(g, clampf(level, h.x, h.y))

static func _to_height(g: Ghost, y: float) -> void:
	if absf(y - g.y) < 0.004: return
	var K := of_size(g.k)
	g.y = y
	var R := Build.near(g.x, g.z, 3.2)
	g.taken = taken(K, g.at(), g.a, R)
	if g.cut != null:      # there is another room for it at another height
		g.cut = Fit.at(K, g.at(), g.a, R, not g.held or Points.pick >= 0)
		if g.cut == Fit.NO:
			g.cut = null
			g.taken = true
	g.h = 0.0 if g.taken else Build.hold(Build.make(g.k, g.x, g.y, g.z, g.a, g.cut))

static func _aim(k: String, at: Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, free: bool, was: Ghost, row: Build.Piece) -> Ghost:
	var K := of_size(k)
	if k in Build.HUNG: return _on_the_wall(K, at, him)
	if (k == "roof" or k == "roofT") and not free:
		var g := _on_rafters(K, at, o, d, him)
		if g != null: return g
	if Points.pick >= 0:
		var g := Points.aim(K, at, o, d, him, a if a != null else 0.0)
		if g.held: _by_hand(K, g)
		return g
	if K.fam == "I" and not free:
		var g := _over_gap(K, at, o, d, him)
		if g != null: return g
	if K.thing == "" and not free:
		var g := _beside(K, at, o, d, him, a, was, row)
		if row == null and MISS.has(K.fam):
			var l := _by_a_log(K, at, a) if K.fam == "B" else null
			if l != null and (g == null or _miss(K, o, d, g) > 0.12): return l
			if g != null and _rather_here(K, at, o, d, g, was): g = null
		if g != null: return g
	return _in_the_open(K, at, d, him, a, free)

## How far his look may pass by a place beside what stands before it is the open ground (or floor) under his eyes that he means: a post, a wall, a beam that lies there as well, one that would hang over it. Mine, measured
## on the ten builds (tests/tries_hand.gd): a timber laid on the ground, a post in the middle of a floor and the first wall of a group never came, for a corner two metres off took them.
const MISS := {"P": 0.45, "W": 0.9, "B": 0.2, "b": 0.6}

static func _rather_here(K: Build.Kind, at: Sight, o: Vector3, d: Vector3, g: Ghost, was: Ghost) -> bool:
	if at.air or not at.ground and (at.p == null or not at.p.K.deck): return false
	var far: float = MISS[K.fam]
	if K.fam == "B":
		if g.y - Build.bed_at(g.x, g.z) > 0.8: far = MISS.b
		elif g.good > 0.3: return true
	return _miss(K, o, d, g) > far + (0.05 if was != null and was.held else -0.05)

## How far his look passes by a piece at the nearest: nothing is added for how far off it is.
static func _miss(K: Build.Kind, o: Vector3, d: Vector3, g: Ghost) -> float:
	var p := _new_place(K, g.at(), g.a)
	var m := 1e9
	for i in 9:
		var q := p.first + p.step * (i / 2.0) - o
		m = minf(m, (q - d * maxf(0.0, q.dot(d))).length())
	return m

## A timber beside one that lies on the ground, close up to it, or on top of it: so a pile of wood is laid (Neil, 2026-12-31: one could not be stacked). null where none lies.
static func _by_a_log(K: Build.Kind, at: Sight, a: Variant) -> Ghost:
	if at.air or not at.ground and (at.p == null or at.p.K.fam != "B"): return null
	var by: Build.Piece = at.p
	var l := Vector3.ZERO
	if by == null:
		var far := 0.62
		for q in Build.near(at.x, at.z, 1.8):
			if q.K.fam != "B" or not _lies(q): continue
			var w := q.inv * Vector3(at.x, q.y, at.z)
			if absf(w.x) < 0.8 and absf(w.z) < far:
				far = absf(w.z)
				by = q
				l = w
	elif not _lies(by): return null
	else: l = by.inv * Vector3(at.x, by.y, at.z)
	if by == null or absf(l.x) > 0.8 or a != null and absf(sin(a - by.a)) > 0.05: return null
	var wide := Timbers.BEAM * 2.0
	var R := Build.near(by.x, by.z, 3.2)
	var side := 1.0 if l.z > 0.0 else -1.0
	# on the ground beside it, and where one lies already between the two, or on it
	for i in 3:
		if i == 0 and by == at.p and absf(l.z) < 0.1: continue
		if i == 1 and not _is_log(R, by.X * Vector3(0, 0, side * wide)): continue
		var w := by.X * Vector3(0, [0.0, wide * 0.87, wide][i], side * [wide, wide / 2.0, 0.0][i])
		if i == 0:
			if not by.rests: continue
			w.y = _on_ground(w, by.a)
		if _is_log(R, w): continue
		var g := _ghost(K.k, w, by.a, 0.0)
		_by_hand(K, g)
		if g.taken or g.h <= 0.0: continue
		g.held = true
		return g
	return null

static func _is_log(R: Array[Build.Piece], at: Vector3) -> bool:
	return R.any(func(q: Build.Piece) -> bool: return q.K.fam == "B" and q.at.distance_to(at) < 0.25)

## Whether a beam lies on the ground, or in a pile that does.
static func _lies(p: Build.Piece) -> bool:
	if p.y - Build.bed_at(p.x, p.z) < 0.6: return p.rests
	return Build.near(p.x, p.z, 1.0).any(func(q: Build.Piece) -> bool: return q.K.fam == "B" and q.y < p.y - 0.2 and q.at.distance_to(p.at) < 0.45 and _lies(q))

## The line of a beam that lies on the ground there: the log hangs under its line (Timbers.DY), and goes a little into the grass.
static func _on_ground(at: Vector3, a: float) -> float:
	var m := -1e9
	for u: float in [-0.9, 0.0, 0.9]: m = maxf(m, Build.bed_at(at.x + cos(a) * u, at.z - sin(a) * u))
	return m + Timbers.BEAM - Timbers.DY[Timbers.UNDER] - 0.06

## What hangs on a wall: where he looks on it, on the side he stands on, no lower than a man's chest and no higher than he can reach.
static func _on_the_wall(K: Build.Kind, at: Sight, him: Vector3) -> Ghost:
	var w := at.p
	if w == null or w.K.fam != "W" or w.K.box_half.is_empty():
		return _ghost(K.k, Vector3(at.x, at.y + lift, at.z), atan2(him.x - at.x, him.z - at.z), 0.0)
	var l := w.inv * Vector3(at.x, at.y, at.z)
	var side := 1.0 if (w.inv * (him + Vector3.UP)).z >= Dress.out(w) else -1.0
	var thick := 0.0
	for i in w.K.box_half.size(): thick = maxf(thick, w.K.box_half[i].z)
	var g := _ghost(K.k, w.X * Vector3(clampf(l.x, -0.9, 0.9), clampf(l.y + lift, 1.25, 2.35), side * thick + Dress.out(w)), w.a + (0.0 if side > 0.0 else PI), 0.0)
	for q in Build.near(g.x, g.z, 0.5): if q.k == K.k and q.at.distance_to(g.at()) < 0.34: g.taken = true
	if not g.taken: g.h = Build.hold(Build.make(g.k, g.x, g.y, g.z, g.a))
	g.held = true
	return g

static func _ghost(k: String, at: Vector3, a: float, h: float) -> Ghost:
	var g := Ghost.new()
	g.k = k
	g.x = at.x
	g.y = at.y
	g.z = at.z
	g.a = a
	g.h = h
	return g

## Arnor's bare rafters: the place still open that is nearest his look, with a wide catch.
static func _on_rafters(K: Build.Kind, at: Sight, o: Vector3, d: Vector3, him: Vector3) -> Ghost:
	if absf(him.x) > 14.0 or absf(him.z - 24.0) > 14.0: return null
	var best = null
	var e := 2.4
	for f in Build.frame:
		if f.by != null or not Build._of_frame(K.k, f): continue
		var q := _off(K, o, d, at.t + 4.0, 0.0, _new_place(K, Vector3(f.x, f.y, f.z), f.a))
		if q < e:
			e = q
			best = f
	if best == null: return null
	var g := _ghost(K.k, Vector3(best.x, best.y, best.z), best.a, 100.0)
	g.held = true
	return g

static func _beside(K: Build.Kind, at: Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, was: Ghost, row: Build.Piece) -> Ghost:
	var fam := K.fam
	var high := fam in ["R", "r", "H", "V", "I", "G"]   # a roof is reached from the ground, farther off than a floor or a wall
	var N := at.t + (1.5 if at.air else 0.0)
	var T := N + 3.0 if at.air and high else N
	var far := K.r + SIDES
	var bend := _bent(K.k)
	var reach := REACH + (5.0 if high else 2.0)
	var chest := him + Vector3.UP
	var pool_for := "%s %s %d" % [K.k, a, part]
	if fam == "P": pool_for += " %d" % Build.version      # where its foot can stand changes with what is laid
	if pool_for != _pool_for or _pool.size() > 6000:
		_pool_for = pool_for
		_pool = {}
		_stamp += 1
	_look_no += 1
	var half := (K.line_b - K.line_a).length() / 2.0
	var aside := (SIDES + 0.3 + half) * (SIDES + 0.3 + half) * (6.25 if bend and row != null else 1.0)
	var back := T + 0.5 + (SIDES + 0.3) / 0.55 * (2.5 if bend and row != null else 1.0) + half
	var down := levels(K) and d.y < -0.4 and not at.air and at.y < him.y + 0.7      # he looks down at the ground he stands on: he means no floor over his head
	var found: Array[Place] = []
	# the cells his look goes through
	var e0 := o
	var e1 := o + d * (T + 5.0)
	var c0 := _cell(Vector3(minf(e0.x, e1.x) - far, 0, minf(e0.z, e1.z) - far))
	var c1 := _cell(Vector3(maxf(e0.x, e1.x) + far, 0, maxf(e0.z, e1.z) + far))
	var h0 := _cell(chest - Vector3(reach, 0, reach))
	var h1 := _cell(chest + Vector3(reach, 0, reach))
	for i in range(maxi(c0.x, h0.x), mini(c1.x, h1.x) + 1):
		for j in range(maxi(c0.y, h0.y), mini(c1.y, h1.y) + 1):
			var l = _cells.get(Vector2i(i, j))
			if l == null: continue
			for c: Knot in l:
				if c.mid and not K.fine: continue
				var q := c.at - o
				var t := q.dot(d)
				if t < -1.0 or t > T + 5.0 or q.length_squared() - t * t > far * far or c.at.distance_squared_to(chest) > reach * reach: continue
				var end := bend and c.ends > 0 and not c.solid
				var places: Array
				if end and a == null:
					# a fence goes on from its end toward where he looks, whichever way that is
					if c.ends > 1: continue
					var u := Vector2(at.x - c.at.x, at.z - c.at.z)
					if u.length() < (1.5 if row != null else 0.45): continue
					places = _round_corner(K, c, [roundf(atan2(-u.y, u.x) / (PI / 12.0)) * PI / 12.0])
				else:
					if c.stamp != _stamp:
						c.stamp = _stamp
						c.places = _round_corner(K, c, PackedFloat32Array([a]) if a != null else _turns(K, c))
					places = c.places
				for p: Place in places:
					if p.seen == _look_no: continue
					# far aside or far behind: not worth the measuring
					var mq := p.mid - o
					var mt := mq.dot(d)
					if mt > back or mq.length_squared() - mt * mt > aside: continue
					if bend and c.ends > 0:
						var g := Vector2(p.at.x - c.at.x, p.at.z - c.at.z)
						# never back along the one that stands there
						if end and c.way.dot(g) > 0.5 * c.way.length() * g.length(): continue
						if a == null and Vector2(at.x - c.at.x, at.z - c.at.z).dot(g) < 0.0: continue
					p.seen = _look_no
					var e := _off(K, o, d, T, N, p) * (0.4 if bend and row != null else 1.0)
					if down and p.at.y > him.y + 2.0: e += 0.6
					if e > SIDES + 0.3: continue
					if row != null and not bend and not _in_row(K, p, row): continue
					if was != null and was.held and was.at().distance_squared_to(p.at) < 0.0025 and absf(sin((was.a - p.a) * K.alike / 2.0)) < 0.05: e -= 0.12
					p.e = e
					found.append(p)
	if found.is_empty(): return null
	found.sort_custom(func(x: Place, y: Place): return x.e < y.e)
	var best: Place = null
	for i in mini(18 if fam != "S" else 60, found.size()):      # (what speaks for a stair's place weighs more than how near his look it is)
		var p := found[i]
		if best != null and p.e - 0.75 > best.e: break
		if p.version != Build.version: _weigh(K, p)
		if p.taken: continue
		p.e += p.good
		if best == null or p.e < best.e: best = p
	if best == null or best.e >= SIDES: return null
	var g := _ghost(K.k, best.at, best.a, best.h)
	g.held = true
	g.e = best.e
	g.good = best.good
	g.cut = best.cut
	return g

## A ridge lies over the gap between two slopes that do not quite meet, as wide as it has to be.
static func _over_gap(K: Build.Kind, at: Sight, o: Vector3, d: Vector3, him: Vector3) -> Ghost:
	var best: Ghost = null
	var e := 1.6
	var low := Fit._pitch(K.k) < 1.0
	var R := Build.near(at.x, at.z, 4.0)
	for p in R:
		if p.K.fam != "R" or p.K.corner == 3 or (Fit._pitch(p.k) < 1.0) != low or p.at.distance_to(him) > 13.0: continue
		var a := p.X * Fit.crest(p.K).origin
		for q in R:
			if q.id <= p.id or q.K.fam != "R" or q.K.corner == 3 or cos(q.a - p.a) > -0.98: continue
			var b := q.X * Fit.crest(q.K).origin
			var l := p.inv.basis * (b - a)
			if absf(l.y) > 0.1 or absf(l.x) > 0.6 or l.z > -0.12 or l.z < -Fit.RIDGE_OVER: continue
			var c := (a + b) / 2.0 - Vector3(0, l.z / 2.0 * Fit._pitch(K.k), 0)
			var m := _off(K, o, d, at.t + 3.0, 0.0, _new_place(K, c, p.a))
			if m > e: continue
			e = m
			best = _ghost(K.k, c, p.a, 0.0)
			best.held = true
			best.e = m
			best.cut = Fit.Cut.new()
			best.cut.wide = -l.z
	if best != null:
		best.taken = taken(K, best.at(), best.a, R)
		best.h = 0.0 if best.taken else Build.hold(Build.make(K.k, best.x, best.y, best.z, best.a, best.cut))
	return best

## A row laid with the button held goes on the way it began: level, turned the same, a wall in its own line.
static func _in_row(K: Build.Kind, p: Place, row: Build.Piece) -> bool:
	if absf(sin((row.a - p.a) * K.alike / 2.0)) > 0.05: return false
	if absf(p.at.y - row.y) > 0.06 and not K.fam in ["E", "R", "r", "I", "K", "S"]: return false
	return not (K.fam in ["W", "E", "B", "I"] and absf((row.inv * p.at).z) > 0.06)

## What speaks for or against a place, whatever he looks at: what would hold it, how many corners it meets, and what its kind of piece is for.
static func _weigh(K: Build.Kind, p: Place) -> void:
	p.version = Build.version
	p.good = 0.0
	var R := Build.near(p.at.x, p.at.z, 3.2)
	p.taken = taken(K, p.at, p.a, R)
	p.cut = null
	if p.taken: return
	p.cut = Fit.at(K, p.at, p.a, R)
	if p.cut == Fit.NO:
		p.taken = true
		return
	var f := Build.make(K.k, p.at.x, p.at.y, p.at.z, p.a, p.cut)
	p.h = Build.hold(f)
	if p.h <= 0.0: p.good += 0.6
	var meet := 0
	var fam := K.fam
	for q in (f.K.s if fam == "P" else K.s):
		var c := corner_at(f.X * q)
		if c != null and not c.mid: meet += 1
	p.good -= 0.09 * mini(4, meet)
	p.good += Askew.weigh(K, f, R)
	if fam in ["R", "r", "H", "V", "I"] and absf(p.at.x) < 6.0 and absf(p.at.z - 24.0) < 7.0: p.good += -0.4 if Build.framed(f) else 0.7
	match fam:
		"W":
			# a wall wants a floor's edge under it, or a wall
			for u in [-1.0, 1.0]:
				var c := corner_at(f.X * Vector3(u, 0, 0))
				if c == null or c.mid:
					p.good += 0.22
					break
			for q in R:
				if q.K.fam in ["W", "E"] and absf(sin(q.a - p.a)) < 0.1 and absf(q.y - p.at.y) < 0.1 and absf(_flat(q.at, p.at) - 2.0) < 0.1:
					p.good -= 0.04
					break
			# on a footing, and not at the lower corners of it a metre down in its side
			for q in R:
				if q.k != "found" or p.at.y > q.y - 0.3 or p.at.y < q.y - 1.5: continue
				var l := q.inv * p.at
				if absf(l.x) < 1.06 and absf(l.z) < 1.06:
					p.good += 0.7
					break
		"R", "r", "H", "V": _weigh_roof(K, p, f, R)
		"S":
			# up to the floor that is there, or down from it into the ground, rather than up into the air
			var low := Build.bed_at(p.at.x, p.at.z) - p.at.y
			if low > 2.3: p.good += 1.0
			elif range(2, 6).any(func(i: int) -> bool: return i != 4 and corner_at(f.X * K.s[i]) != null): p.good -= 0.45
			if low > -0.4: p.good -= 0.08
			p.good += Treads.room(f, R)
			# along a wall, and never up against one
			var side := false
			for q in R:
				if q.K.fam != "W" or absf(q.y - p.at.y) > 0.5: continue
				var l := p.at - q.at
				var off := absf((q.inv * p.at).z)
				if absf(cos(q.a - p.a)) < 0.1 and off < 0.75 and l.length() < 1.6:
					if off < 0.3: p.good += 0.6      # in the wall itself
					elif off < 0.35 + q.K.box_half[0].z: p.good += 0.05      # its side goes into a wall of stone
					else: side = true
				elif absf(sin(q.a - p.a)) < 0.1 and _flat(q.at, f.X * Vector3(0, 0, -1)) < 0.9: p.good += 0.3
				elif absf(sin(2.0 * (q.a - p.a))) > 0.3 and Build._by(q, f.X * Vector3(0, 2.67, -1.0), 0.05): p.good += 0.6      # a wall that stands aslant, as in a round tower, would stop him two steps under the floor
			if side: p.good -= 0.2
			else:      # up through the middle of the opening left for it
				var head := corner_at(f.X * Vector3(0, 2.8, -1.2))
				if head != null and head.mid: p.good -= 0.15
			if f.foot != 0.0 or p.at.y < Build.bed_at(p.at.x, p.at.z) + 0.1: p.good += Skirts.for_a_stair(f, R)
		"B":
			# along the top or the foot of a wall, or a floor's edge, rather than out into the air or across the room
			var mid := f.X * ((f.K.s[0] + f.K.s[1]) / 2.0)
			var by := false
			for q in R:
				if q.K.fam == "W" and Timbers._along(q, mid, f.X.basis.x) and (absf(q.y - mid.y) < 0.06 or absf(q.y + q.K.s[2].y - mid.y) < 0.06): by = true
				if q.K.fam != "B" or absf(q.y - mid.y) > 0.25: continue
				var l := q.inv * mid
				if absf(sin(q.a - p.a)) < 0.1:
					if absf(l.z) < 0.06 and absf(q.y - mid.y) < 0.06: p.good -= 0.04
				elif absf(l.x) < 0.9 and absf(l.z) < 1.1:      # never across another, log through log, nor out from the middle of one that lies on the ground
					if absf(l.z) < 0.9 or p.at.y - Build.bed_at(p.at.x, p.at.z) < 0.6: p.good += 0.5
			if by: p.good -= 0.25
		"K":
			# under the edge of a roof, over a gable, and never in the slope of the roof itself
			var mid := f.X * K.s[2]
			for q in R:
				if q.K.fam == "G" and cos(q.a - p.a) < -0.98 and (q.X * ((q.K.s[2] + (q.K.s[1] if q.K.s[2].x < 0.0 else q.K.s[0])) / 2.0)).distance_to(mid) < 0.1: p.good -= 0.35
				if q.K.fam == "R" and absf((q.X.basis.z).dot(f.X.basis.x)) > 0.98:
					var l := q.inv * mid
					var off := absf(_rise(q, mid) - mid.y)
					if absf(absf(l.x) - q.K.dx) < 0.1 and off < 0.1: p.good -= 0.15 + maxf(0.0, 0.35 - 3.0 * (off + absf(l.z - q.K.oz)))      # from the foot of one length of roof to its head
		"P":
			# where walls meet, first of all where they turn
			var ways := []
			for q in R:
				if q.K.fam == "W" and absf(q.y - p.at.y) < 0.06: for e: Vector3 in Joinery.ends(q): if _flat(e, p.at) < 0.07: ways.append(q.a)
			if ways.size(): p.good -= 0.25 if ways.any(func(a: float) -> bool: return absf(sin(a - ways[0])) > 0.1) else 0.10
			# not in another, and with something under its foot
			var foot := corner_at(p.at)
			for q in R:
				if q.K.fam == "P" and _flat(q.at, p.at) < 0.1 and minf(q.y + q.K.s[1].y, p.at.y + f.K.s[1].y) - maxf(q.y, p.at.y) > 0.1: p.good += 0.9
			var clear := p.at.y - maxf(Build.bed_at(p.at.x, p.at.z), Build.deck(p.at.x, p.at.z, p.at.y - 0.4))
			if (foot == null or foot.mid) and clear > 0.15: p.good += 0.4 if clear > 0.7 or p.at.y - Build.bed_at(p.at.x, p.at.z) > 0.7 else clear * 0.3      # (over the ground it is drawn down to it: timbers.gd)
			elif p.cut != null and p.cut.top.x > 1.6: p.good -= 0.25      # it stands there, and bears what it goes up to
			# it stands on what is there, and does not go down through it
			if Build.bed_at(p.at.x, p.at.z) - p.at.y > 0.4: p.good += 0.8
			elif Build.deck(p.at.x, p.at.z, p.at.y + f.K.s[1].y - 0.75) > p.at.y + 0.3: p.good += 0.3
		"G":
			# its tall side to the ridge of the roof, over a wall that runs the same way
			var other := f.X * Vector3(-2, 0, 0)
			var over := false
			var twin := false
			for q in R:
				# never along the eaves, where the roof's low edge lies on the wall
				if q.K.fam in ["R", "r", "H"] and absf(q.y - p.at.y) < 0.1 and _flat(q.X * Vector3(0, 0, q.K.s[0].z), p.at) < 0.1: p.good += 0.5
				if q.K.fam == "W" and absf(sin(q.a - p.a)) < 0.1 and absf(q.y + Build.WALL - p.at.y) < 0.1 and _flat(q.at, p.at) < 0.1: over = true
				if q.K.fam == "G" and cos(q.a - p.a) < -0.98 and _flat(q.at, other) < 0.1: twin = true
			if over: p.good -= 0.25
			if twin: p.good -= 0.2

static func _weigh_roof(K: Build.Kind, p: Place, f: Build.Piece, R: Array[Build.Piece]) -> void:
	var fam := K.fam
	var top := K.up if K.up > 0.0 else K.s[2].y
	var floor_under := false
	var goes_on := false
	for q in R:
		if (q.K.fam == "F" or q.K.fam == "f") and q.y < p.at.y and _flat(q.at, p.at) < 0.8: floor_under = true
		if (q.K.fam == "R" or q.K.fam == "r") and cos(q.a - p.a) > 0.98 and _flat(q.at, p.at) < 2.9: goes_on = true
	if fam != "r":
		p.good -= 0.16 * _edges(f, R)
		# not on down past the wall that bears the roof above
		if (_on_wall(f.X * Vector3(0, top, -1), R) or fam != "R" and _on_wall(f.X * Vector3(-1, top, 0), R)) and not (fam == "R" and top < 1.1): p.good += 0.35
	if fam == "R":
		# a low roof leans on the house: its high edge along a wall, and never its low one, where the water would run in
		var high := f.X * Vector3(0, top, -1)
		var low := f.X * Vector3(0, 0, K.s[0].z)
		var leans := 0
		for q in R:
			if not floor_under and q.K.fam == "R" and q.at.distance_squared_to(p.at) < 0.01 and cos(q.a - p.a) < -0.98: p.good -= 0.3      # the other side of a small roof over a gate
			if q.K.fam != "W" or absf(sin(q.a - p.a)) > 0.1: continue
			if top < 1.1 and _flat(q.at, high) < 0.12 and high.y > q.y + 0.6 and high.y < q.y + q.K.s[2].y + 0.1: leans += 1
			if (f.inv * q.at).z > 0.5 and absf((f.inv * q.at).x) < 0.2 and q.y < high.y and q.y > high.y - 3.5 and q.k != "half": leans -= 9      # but not within a room
			if _flat(q.at, low) < 0.12 and absf(low.y - q.y - q.K.s[2].y - 0.4) < 0.35: leans -= 9      # nor hanging a little over the wall it should lie on
			if _flat(q.at, low) < 0.12 and low.y > q.y + 0.3 and low.y < q.y + q.K.s[2].y - 0.3: p.good += 0.4
		if leans > 0: p.good -= 0.16 if floor_under else 0.3
	if fam == "H":
		# a corner of the roof: over the floor, both its low edges on walls or beside a roof that falls the same way
		if floor_under: p.good -= 0.2
		for q in [Vector3(0, 0, 1), Vector3(1, 0, 0)]:
			if _on_wall(f.X * q, R): p.good -= 0.16
	elif fam == "R" or fam == "r":
		# a roof goes up over the room, its low edge on the wall, and on from the roof beside it the same way round
		if floor_under: p.good -= 0.22
		if goes_on: p.good -= 0.16
		if _on_wall(f.X * Vector3(0, 0, K.s[0].z), R): p.good -= 0.14

static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

## Whether the middle of a wall's top is there.
static func _on_wall(at: Vector3, R: Array[Build.Piece]) -> bool:
	for q in R:
		if q.K.fam == "W" and absf(q.y + q.K.s[2].y - at.y) < 0.1 and _flat(q.at, at) < 0.1: return true
	return false

## How the edges of a roof that might be laid meet the roofs beside it: 1 for each that meets, -1 for each that does not.
static func _edges(f: Build.Piece, R: Array[Build.Piece]) -> int:
	var n := 0
	for q in R:
		if not q.K.fam in ["R", "H", "V"] or absf(q.y - f.y) > 0.1 or absf(_flat(q.at, f.at) - 2.0) > 0.1: continue
		var m := (q.at + f.at) / 2.0
		var e := Vector3(q.z - f.z, 0, f.x - q.x) / 2.0
		var gap := maxf(absf(_rise(q, m - e) - _rise(f, m - e)), absf(_rise(q, m + e) - _rise(f, m + e)))
		n += 1 if gap < 0.1 else -1
	return n

static func _rise(p: Build.Piece, at: Vector3) -> float:
	var l := p.inv * at
	return p.y + (p.K.roof_at(l.x, l.z) if p.K.corner else p.K.s[2].y * (1.0 - clampf(l.z, -1.0, 1.0)) / 2.0)

static func taken(K: Build.Kind, at: Vector3, a: float, R: Array[Build.Piece]) -> bool: return there(K, at, a, R) != null

## The one of its own sort that stands in the very place, or null.
static func there(K: Build.Kind, at: Vector3, a: float, R: Array[Build.Piece]) -> Build.Piece:
	if K.fam == "": return null
	var roof := K.fam in ["R", "H", "V"]
	for q in R:
		if absf(q.x - at.x) > 0.14 or absf(q.y - at.y) > 0.14 or absf(q.z - at.z) > 0.14: continue
		if roof:
			if q.K.fam in ["R", "H", "V"] and not (K.fam == "R" and q.K.fam == "R" and q.K.corner == 0 and cos(q.a - a) < -0.98): return q      # two that lean against each other in one place meet halfway
		elif q.K.askew and K.fam in ["F", "f"]: continue      # there may be room beside it (Askew.floor_)
		elif q.K.fam == K.fam and (K.fam == "P" or absf(sin((q.a - a) * K.alike / 2.0)) < 0.1): return q
	return null

# ---------------------------------------------------------------- in the open

## A floor lies clear of the ground under all of it, a wall stands a little in it; a thing stands on what is under it and backs up against a wall beside it.
static func _in_the_open(K: Build.Kind, at: Sight, d: Vector3, him: Vector3, a: Variant, free: bool) -> Ghost:
	var face := atan2(-d.x, -d.z)
	var close: Build.Piece = null
	var cd := 7.0
	for p in Build.near(at.x, at.z, 7.0):
		if p.K.thing != "": continue
		var m := Vector2(p.x - at.x, p.z - at.z).length()
		if m < cd:
			cd = m
			close = p
	var base := close.a if close != null else 0.0
	var step := PI / 4.0 if close != null else PI / 8.0
	var g := _ghost(K.k, Vector3(at.x, at.y, at.z), a if a != null else base + roundf((face - base) / step) * step, 0.0)
	if K.fam == "B" and a == null and at.ground:      # one more on the ground lies as the one beside it does
		var far := 2.6
		for q in Build.near(at.x, at.z, far):
			var m := _flat(q.at, Vector3(at.x, 0, at.z))
			if q.K.fam != "B" or m > far or not _lies(q): continue
			far = m
			g.a = q.a
	if K.thing != "":
		if not free:
			if a == null: _against_wall(K, g, at, him)
			if not K.k in Build.FLAT and K.k != "slip": _out_of_walls(K, g, him)
		g.y = maxf(Build.ground_at(g.x, g.z), Build.deck(g.x, g.z, at.y + 0.3))
		if at.rock != null: g.y = maxf(g.y, _over_rock(K, g, at))
		elif at.p != null and at.p.k in Build.SHELVES and K.k != "slip":
			if at.y > at.p.y + Build.top_of(at.p) - 0.05 and Build.shelf(g.x, g.z, at.y + 0.6) < at.p.y:      # looked at over its edge: on it all the same
				var l: Vector3 = at.p.inv * Vector3(g.x, at.p.y, g.z)
				var half: Vector3 = at.p.K.box_half[0] - Vector3.ONE * 0.02
				l = at.p.X * Vector3(clampf(l.x, -half.x, half.x), 0.0, clampf(l.z, -half.z, half.z))
				g.x = l.x
				g.z = l.z
			g.y = maxf(g.y, Build.shelf(g.x, g.z, at.y + 0.6))
		if K.k == "slip": Shipyard.settle(g, a, free)
	elif K.y > 0.0:
		if at.ground:
			var top := -1e9
			var b := Basis(Vector3.UP, g.a)
			for q in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(0, 0, 0)]:
				var w: Vector3 = b * (q * K.s[1].x)
				top = maxf(top, Build.ground_at(g.x + w.x, g.z + w.z))
			var low := Build.ground_at(at.x, at.z)
			g.y = maxf(low + K.y, top + 0.05 if K.k == "floorP" else minf(low + 0.9, top + 0.05))
			var rock := _over_rock(K, g, at)
			if at.rock != null or rock < g.y + 0.6: g.y = maxf(g.y, rock)
		if K.k == "pier" or K.k == "floorP":      # over water, a lake's too, its boards lie clear of it
			var water: Variant = Land.fresh(g.x, g.z)
			var over: float = water if water != null else 0.0
			if K.k == "pier" or low_at(g) < over: g.y = maxf(g.y, over + (0.72 if K.k == "pier" and water == null else 0.45))
	elif at.rock != null: g.y = _over_rock(K, g, at) - 0.04
	elif at.ground and K.fam == "B": g.y = _on_ground(g.at(), g.a)
	elif at.ground and not _bent(K.k): g.y -= 0.04
	if at.p != null and at.p.K.deck and not K.w.is_empty() and K.thing == "":
		var e := Build.deck(at.x, at.z, at.y + 0.1)
		if e > -1e8 and absf(e - at.y) < 0.25: g.y = e
	if K.thing == "": _by_hand(K, g)
	else: g.h = Build.hold(Build.make(K.k, g.x, g.y, g.z, g.a))
	return g

## Where he himself has put it: whole, but never in another of its own sort: it ends where that one begins (Robin, 2026-12-29).
static func _by_hand(K: Build.Kind, g: Ghost) -> void:
	var R := Build.near(g.x, g.z, 3.2)
	g.taken = taken(K, g.at(), g.a, R)
	if not g.taken: g.cut = Fit.at(K, g.at(), g.a, R, K.fam != "P" or Points.pick >= 0)      # (a post goes up to what is over it, and not through the thatch)
	if g.cut == Fit.NO:
		g.cut = null
		g.taken = true
	g.h = 0.0 if g.taken else Build.hold(Build.make(K.k, g.x, g.y, g.z, g.a, g.cut))

## The next piece of a row laid with the button held (rows.gd): in that very place, turned as the row's first, cut to the room there is. The ground, a tree, another wall may be in its way; then it is as any other that will not stand.
static func along(k: String, at: Vector3, a: float, him: Vector3, free: bool) -> Ghost:
	var K := of_size(k)
	var g := _ghost(k, at, a, 0.0)
	g.held = true
	if free:
		g.loose = true
		if K.cut != null: g.cut = K.cut.twin()
		var p := Build.make(k, at.x, at.y, at.z, a, g.cut)
		p.loose = true
		g.h = Build.hold(p)
	else: _by_hand(K, g)
	Looks.put(g, K, him, free)
	if not g.taken: _in_way(g)
	return g

static func low_at(g: Ghost) -> float: return Build.ground_at(g.x, g.z)

## How high a piece lies that he sets on a rock: over all of it but a corner here and there, which may go in a little (Bed.POKES).
static func _over_rock(K: Build.Kind, g: Ghost, at: Sight) -> float:
	var half := Vector2(K.s[1].x, K.s[1].x) if K.fam in ["F", "f"] else Vector2(K.box_half[0].x, K.box_half[0].z) if K.thing != "" else Vector2(1.0 if K.fam != "P" else 0.1, 0.1)
	var b := Basis(Vector3.UP, g.a)
	var L := PackedFloat32Array()
	var wide := 5 if half.x > 0.2 else 1
	var deep := 5 if half.y > 0.2 else 1
	for i in wide:
		for j in deep:
			var w := b * Vector3(half.x * (i - (wide - 1) / 2.0) * 0.4, 0, half.y * (j - (deep - 1) / 2.0) * 0.4)
			L.append(Bed.top(g.x + w.x, g.z + w.z))
	L.sort()
	var most := L[-1 - (1 if L.size() > 5 else 0)]
	if most < -1e8: return at.y if at.rock != null else -1e9
	if K.fam in ["W", "E"]: return maxf(L[wide / 2], most - 0.30)
	return most - (0.02 if K.fam == "P" else 0.04)

## However he has turned it, a thing stands beside a wall and not in it: it is moved out on the side he stands, of two walls in a corner.
static func _out_of_walls(K: Build.Kind, g: Ghost, him: Vector3) -> void:
	var h := K.box_half[0]
	for go in 2:
		for p in Build.near(g.x, g.z, 2.6):
			if p.K.fam != "W" or p.y > g.y + h.y * 2.0 - 0.1 or p.y + p.K.s[2].y < g.y + 0.1: continue
			var l := p.face().affine_inverse() * Vector3(g.x, p.y, g.z)
			var c := absf(cos(g.a - p.a))
			var s := absf(sin(g.a - p.a))
			if absf(l.x) > 0.95 + (h.x * c + h.z * s) * 0.6: continue
			var out := h.x * s + h.z * c + p.K.box_half[0].z + 0.03
			if absf(l.z) >= out: continue
			var side := -1.0 if (p.inv * him).z < Dress.out(p) else 1.0
			var w := p.face() * Vector3(l.x, 0, side * out)
			g.x = w.x
			g.z = w.z

static func _against_wall(K: Build.Kind, g: Ghost, at: Sight, him: Vector3) -> void:
	var deep := K.box_half[0].z
	var built := g.k in Hearths.WALLED      # a fireplace goes to a wall from farther off, the nearest: it is meant to stand at one
	var L := Build.near(at.x, at.z, 2.5)
	if built: L.sort_custom(func(p: Build.Piece, q: Build.Piece) -> bool: return absf((p.face().affine_inverse() * Vector3(at.x, p.y, at.z)).z) < absf((q.face().affine_inverse() * Vector3(at.x, q.y, at.z)).z))
	for p in L:
		if p.K.fam != "W" or absf(p.y - g.y) > 1.0: continue
		var l := p.face().affine_inverse() * Vector3(at.x, p.y, at.z)
		if absf(l.x) >= 1.0 or absf(l.z) >= deep + (1.3 if built else 0.55): continue
		var side := -1.0 if (p.inv * him).z < Dress.out(p) else 1.0
		g.a = p.a if side > 0.0 else p.a + PI
		var w := p.face() * Vector3(l.x, 0, side * (deep + 0.13))
		g.x = w.x
		g.z = w.z
		return
