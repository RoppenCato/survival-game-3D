extends Bot
## Ten different builds on the building ground, each as one who builds for the joy of it would have it (Neil, 2026-12-31; Robin: "Try building diffrerent builds and find bugs to fix"). A plan is a row of pieces in the order he lays them,
## their places from the middle of the house at the height of its floor (O). tries_look.gd takes the pictures, tries_test.gd lays them by looking and pressing, saves them, walks in them.
## Here a piece is laid at its place by the game's own rules: it is cut to the room there is, takes its look as the piece in his hand would, and is held or not.

const H := PI / 2
const W := 2.8
const ALL := ["hut", "long", "loft", "farm", "cross", "tower", "smithy", "slope", "keep", "cottage", "castle"]

## One thing he does: lays a piece (k), pushes a wall (k "push", v: so many notches out), or paints (k: a brush, way: along these points).
class Row:
	var k := ""
	var at := Vector3.ZERO
	var a := 0.0
	var v := -1
	var inn := 0
	var way: Array = []
	var r := 1.0
	var him: Variant = null      # a decoration laid by looking: where he stands; at is what he looks at
	var turn: Variant = null

var O := Vector3.ZERO
var rows: Array[Row] = []
var eyes := {}            ## letter -> [eye, to]; an eye's y is over the ground there if it is under 50, else over O by so much less 100
var man := Vector3.ZERO   ## where he stands in the first picture
var walk: Array = []      ## where he goes: from place to place, each a point he should come to
var lost := 0

# ---------------------------------------------------------------- a plan

func P(k: String, x: float, y: float, z: float, a := 0.0, v := -1, inn := 0) -> Row:
	var r := Row.new()
	r.k = k
	r.at = Vector3(x, y, z)
	r.a = a
	r.v = v
	r.inn = inn
	rows.append(r)
	return r

## A decoration as he lays it: from where he stands (its height is the ground's there, or the floor's nearest to it) he looks at a place, and it finds its own by the game's rule.
func D(k: String, him: Vector3, to: Vector3, v := 0, turn: Variant = null) -> void:
	var r := P(k, to.x, to.y, to.z, 0.0, v)
	r.him = him
	r.turn = turn

func push(x: float, y: float, z: float, n: int) -> void: P("push", x, y, z, 0.0, n)

func path(k: String, r: float, way: Array) -> void:
	var q := P(k, 0, 0, 0)
	q.way = way
	q.r = r

func floors(k: String, x0: int, x1: int, z0: int, z1: int, y := 0.0, but := []) -> void:
	for z in range(z0 + 1, z1, 2): for x in range(x0 + 1, x1, 2): if not Vector2i(x, z) in but: P(k, x, y, z)

## The walls round a room; other: at a place (its middle) another kind, [kind, look], or "" for none.
func room(k: String, x0: int, x1: int, z0: int, z1: int, other := {}, y := 0.0, v := -1) -> void:
	for x in range(x0 + 1, x1, 2): for z: int in [z1, z0]: _wall(k, x, y, z, 0.0, other, v)
	for x: int in [x0, x1]: for z in range(z0 + 1, z1, 2): _wall(k, x, y, z, H, other, v)

func _wall(k: String, x: int, y: float, z: int, a: float, other: Dictionary, v: int) -> void:
	var o: Variant = other.get(Vector2i(x, z), k)
	if o is Array: P(o[0], x, y, z, a, o[1], o[2] if o.size() > 2 else 0)
	elif o != "": P(o, x, y, z, a, v if o == k else -1)

## Slopes up both sides of a roof whose ridge goes along z; in the middle of a width of 6 or 10 one piece closes the top from both sides by itself, over 2 two lean on each other.
func roof_z(k: String, x0: int, x1: int, z0: int, z1: int, y: float, but := []) -> void:
	var rise := 1.0 if k.begins_with("roofL") else 2.0
	for i in ceili((x1 - x0) / 4.0): for s: int in [-1, 1]: for z in range(z0 + 1, z1, 2):
		var x := (s * ((x1 - x0) / 2 - 1 - i * 2)) + (x0 + x1) / 2
		if i > 0 and s > 0 and x == (x0 + x1) / 2: continue
		if not Vector2i(x, z) in but: P(k, x, y + i * rise, z, H * s)

func roof_x(k: String, x0: int, x1: int, z0: int, z1: int, y: float, but := []) -> void:
	var rise := 1.0 if k.begins_with("roofL") else 2.0
	for i in ceili((z1 - z0) / 4.0): for s: int in [-1, 1]: for x in range(x0 + 1, x1, 2):
		var z := (s * ((z1 - z0) / 2 - 1 - i * 2)) + (z0 + z1) / 2
		if i > 0 and s > 0 and z == (z0 + z1) / 2: continue
		if not Vector2i(x, z) in but: P(k, x, y + i * rise, z, 0.0 if s > 0 else PI)

## The two gables of a room four wide: across x at z, or across z at x.
func gables(k: String, x: float, y: float, z: float, along_x := true) -> void:
	for s: int in [-1, 1]:
		if along_x: P(k, x + s, y, z, 0.0 if s > 0 else PI)
		else: P(k, x, y, z + s, -H * s)

func rakes(x: float, y: float, z: float, along_x := true, k := "rake") -> void:
	for s: int in [-1, 1]:
		if along_x: P(k, x + s, y, z, 0.0 if s < 0 else PI)
		else: P(k, x, y, z + s, H * s)

func line(k: String, a: Vector3, b: Vector3, turn := 0.0, v := -1) -> void:
	var n := roundi(a.distance_to(b) / 2.0)
	for i in n + 1: P(k, lerpf(a.x, b.x, float(i) / maxi(1, n)), lerpf(a.y, b.y, float(i) / maxi(1, n)), lerpf(a.z, b.z, float(i) / maxi(1, n)), turn, v)

func posts(L: Array, y := 0.0, k := "post") -> void: for q: Array in L: P(k, q[0], y, q[1])

# ---------------------------------------------------------------- where it stands

func flat(x := 0.0, z := 10.0, up := 0.25) -> void: O = Grounds.spot(x, z) + Vector3(0, up, 0)

func ground(x: float, z: float) -> float: return Land.height(O.x + x, O.z + z) - O.y      ## how high the ground is there, from the floor

# ---------------------------------------------------------------- laid

func build(name_: String) -> void:
	Build.clear()
	Land.paint_back([])
	Looks.chosen.clear()
	rows = []
	eyes = {}
	walk = []
	man = Vector3(0, 0, 9)
	lost = 0
	call("_" + name_)

func stand_all() -> void:
	for r in rows: if not lay_row(r): lost += 1
	Looks.chosen.clear()
	for p in Build.parts: p.pop = 1.0

func told(r: Row) -> String: return "%s at %s turned %.2f" % [r.k, r.at.snapped(Vector3.ONE * 0.01), r.a]

func paint(r: Row) -> void:
	Paint.size.r = r.r
	var pen: Variant = null
	for q: Array in r.way:
		var to := Vector2(O.x + q[0], O.z + q[1])
		Paint.stroke(pen, to, r.k)
		pen = to

func wall_at(at: Vector3) -> Build.Piece:
	for p in Build.near(O.x + at.x, O.z + at.z, 0.5): if p.K.fam == "W" and p.at.distance_to(O + at) < 0.1: return p
	return null

## Out of doors from a wall: 1 its own +z.
func outer(p: Build.Piece) -> int:
	var s := Dress.outside(p, Build.near(p.x, p.z, 3.6))
	if s == 0.0: s = signf((p.inv * O).z) * -1.0
	return int(s)

func _look_and_lay(r: Row) -> bool:
	Decor.take(r.k, r.v)
	var him: Vector3 = O + r.him
	him.y = maxf(Build.deck(him.x, him.z, him.y + 0.3), Land.height(him.x, him.z))
	var o := him + Vector3(0, 1.65, 0)
	var d := (O + r.at - o).normalized()
	var g := Decor.aim(Decor.tile_of(r.k), Build.look(o, d, him, 9.0), o, d, him, r.turn, false, null, null)
	if g.k != r.k or g.taken or g.h <= 0.0 or g.at().distance_to(O + r.at) > 1.3:
		say("!! %s, looked for at %s: %s at %s%s, %s" % [r.k, r.at, g.k, (g.at() - O).snapped(Vector3.ONE * 0.01), " taken" if g.taken else "", Decor.why(g, Decor.tile_of(r.k))])
		return false
	return Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, g.v) != null

func lay_row(r: Row) -> bool:
	if Builder.is_brush(r.k):
		paint(r)
		return true
	if r.k == "push":
		var p := wall_at(r.at)
		if p == null:
			say("!! no wall to push at %s" % r.at)
			return false
		var side := outer(p)
		for i in absi(r.v):
			var no := Build.push(p.d, side * signi(r.v))
			if no != "":
				say("!! the %s at %s is not pushed (%d of %d): %s" % [p.k, r.at, i, r.v, no])
				return false
		return true
	var K: Build.Kind = Build.KIND[r.k]
	var at := O + r.at
	if r.him != null: return _look_and_lay(r)
	if K.fam == "U":
		for q in Build.near(at.x, at.z, 2.0):
			if not q.k in Skirts.HOSTS: continue
			for e in Skirts.edges(q):
				if e.at.distance_to(at) > 0.1: continue
				for i in Skirts.open(e, Build.near(q.x, q.z, 3.2)):
					var g := Skirts._ghost(K, e.at + e.way * (i.x + i.y) / 2.0, e.a, (i.y - i.x) / 2.0)
					if Build.place(r.k, g.x, g.y, g.z, g.a, 0, g.cut, r.v) != null: return true
		say("!! no edge for %s" % told(r))
		return false
	if K.fam == "N":
		var R := Build.near(at.x, at.z, 4.4)
		var g := Snap._ghost(r.k, at, r.a, 0.0)
		g.v = maxi(0, r.v)
		Faces._by_for = -1
		var no := ""
		if r.k == "hung" or Decor.how(r.k) == "wall":
			var n := Faces._fits(r.k, g.v, at, r.a, Faces._plane(Transform3D(Basis(Vector3.UP, r.a), at), R), R)
			if n: no = "no room (%d)" % n
		elif Decor.how(r.k) != "under": no = Faces._look_for_room(g, R)
		if no != "":
			say("!! %s: %s" % [told(r), no])
			return false
		if Build.place(r.k, at.x, at.y, at.z, r.a, 0, null, g.v) == null:
			say("!! nothing holds %s" % told(r))
			return false
		return true
	if K.thing != "" or r.k in Build.HUNG:
		var p := Build.make(r.k, at.x, at.y, at.z, r.a)
		var o := Build.in_thing(p)
		if o != null and not r.k in Build.HUNG: say("!! %s stands in %s at %s" % [told(r), o.k, (o.at - O).snapped(Vector3.ONE * 0.01)])
		if Build.place(r.k, at.x, at.y, at.z, r.a) == null:
			say("!! nothing holds %s" % told(r))
			return false
		return true
	var R := Build.near(at.x, at.z, 3.2)
	if Snap.taken(K, at, r.a, R):
		say("!! %s: something stands there already" % told(r))
		return false
	var c := Fit.at(K, at, r.a, R)
	if c == Fit.NO:
		say("!! no room for %s" % told(r))
		return false
	var g := Snap._ghost(r.k, at, r.a, 0.0)
	g.cut = c
	if r.v >= 0 and Looks.has(r.k): Looks.chosen[r.k] = [r.v, r.inn]
	else: Looks.chosen.erase(r.k)
	Looks.put(g, K, O + r.at * 3.0, false)
	if Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, g.v) == null:
		say("!! nothing holds %s" % told(r))
		return false
	return true

# ================================================================ the ten

## 1. A fisherman's hut on posts where the beach goes into the sea: a porch along its side, a deck before it, a boardwalk up on the land and a pier out.
func _hut() -> void:
	var z := 80.0
	while Land.height(Grounds.at.x, Grounds.at.y + z) > 0.0: z += 0.25
	O = Vector3(Grounds.at.x, 1.35, Grounds.at.y + z - 2.0)
	floors("floorP", -2, 2, -4, 2)
	floors("floorP", -4, -2, -4, 4)
	floors("floorP", -2, 2, 2, 4)
	room("wall", -2, 2, -4, 2, {Vector2i(-1, 2): ["door", 0], Vector2i(1, 2): ["window", 1], Vector2i(-2, -1): ["door", 0], Vector2i(-2, 1): ["window", 1], Vector2i(2, -1): ["window", 1], Vector2i(-1, -4): ["wall", 2], Vector2i(1, -4): ["wall", 2]}, 0.0, 0)
	roof_z("roofL", -2, 2, -4, 2, W)
	for q: int in [-3, -1, 1]: P("roofL", -3, W - 1, q, -H)
	for q: int in [-4, 2]:
		gables("gableL", 0, W, q)
		rakes(0, W, q, true, "rakeL")
	posts([[-2, -4], [2, -4], [2, 2], [-2, 2]])
	posts([[-4, -4], [-4, -2], [-4, 0], [-4, 2]], 0.0, "postS")
	line("beam", Vector3(-4, W - 1, -3), Vector3(-4, W - 1, 1), H)
	line("rail", Vector3(-4, 0, -3), Vector3(-4, 0, 3), H, 0)
	line("rail", Vector3(-3, 0, 4), Vector3(-1, 0, 4), 0.0, 0)
	P("rail", 2, 0, 3, H, 0)
	for q: int in [-5, -7, -9]: P("pier", -3, 0, q)
	for q: int in [5, 7, 9, 11, 13]: P("pier", 1, 0, q)
	P("pier", -1, 0, 13)
	P("pier", 3, 0, 13)
	P("stair", 4.5, -W, 13.2, H)
	push(2, 0, -1, 1)
	P("hood", 1, 0, 2, 0.0, 0)
	P("hood", 2, 0, -1, H, 1)
	P("hung", -2, 1.5, -3, -H, 2)
	P("hung", 2, 1.75, -3, H, 3)
	P("hung", 2, 1.5, 1, H, 2)
	P("hung", 0, 1.75, -4, PI, 1)
	P("lampW", 0, 1.75, 2)
	P("benchB", -2.62, 0, 1.0, -H)
	P("tools", -2.75, 0, -2.6, -H)
	P("casks", -3.0, 0, -3.5)
	P("barrel", 1.62, 0, 2.5)
	P("barrel", 1.62, 0, 3.15, 1.0)
	P("chest", -3.5, 0, 3.5, 0.6)
	P("lampP", 3.6, 0, 13.6, -2.4)
	P("lampP", -3.75, 0, -9.7, 0.6)
	# the beach: what he took from the sea hangs to dry
	for q: Array in [[4.6, -2.6, 0.25], [7.0, -3.3, 0.32], [5.6, -5.0, 0.2], [-6.9, -4.2, 0.9]]: P("dryF", q[0], ground(q[0], q[1]), q[1], q[2])
	P("juniper", -5.4, ground(-5.4, -12.4), -12.4)
	P("whites", -1.7, ground(-1.7, -11.6), -11.6, H, 0)
	P("whites", -4.3, ground(-4.3, -11.6), -11.6, H, 0)
	# within
	for x: int in [-1, 1]: P("beam", x, W, -1)
	D("onions", Vector3(0.2, 0, 0.8), Vector3(1.2, W - 0.05, -1))
	D("herbsO", Vector3(0.2, 0, 0.8), Vector3(-0.9, W - 0.05, -1))
	P("shelfP", -1, 1.95, -4)
	P("pegs", 2, 1.75, 1, -H)
	P("hearth", 0.0, 0, -1.0)
	P("bed", 0.8, 0, -3.2)
	P("table", 1.45, 0, 1.2, H)
	P("seat", 0.75, 0, 1.2, H)
	P("chest", -1.5, 0, -3.5, 0.0)
	P("rug", -0.6, 0, 0.7, H)
	P("copperLamp", 1.92, 1.9, 0.2, -H)
	path("earth", 1.0, [[-3, -9.5], [-3, -14], [-1, -19], [0, -26]])
	eyes = {"a": [Vector3(8.2, 100.9, 9.5), Vector3(-0.6, 1.3, 0.6)], "b": [Vector3(-8.0, 1.7, -8.5), Vector3(-1.4, 1.5, -1.0)], "c": [Vector3(11, 112, 14), Vector3(-0.5, 0.0, 2.0)], "d": [Vector3(-1.5, 101.7, 1.6), Vector3(1.0, 1.1, -3.0)], "e": [Vector3(-8.0, 101.6, 9.5), Vector3(-0.6, 1.4, 0.4)]}
	man = Vector3(1.2, 0, 6.4)
	walk = [Vector3(-3, 0, -13), Vector3(-3, 0, -6), Vector3(-3, 0, -1), Vector3(-1, 0, -1.6), Vector3(-1, 0, 0.6), Vector3(-1, 0, 2.8), Vector3(1.05, 0, 2.75), Vector3(1, 0, 12.5)]

## 2. A longhouse sixteen metres long: a high nave on two rows of posts, a low aisle along each side under a roof of its own, a porch before the door.
func _long() -> void:
	flat()
	floors("floor", -5, 5, -8, 8)
	room("wall", -5, 5, -8, 8, {Vector2i(0, 8): ["door", 0], Vector2i(-2, 8): ["window", 0], Vector2i(2, 8): ["window", 0], Vector2i(-5, -3): ["window", 0], Vector2i(-5, 3): ["window", 0], Vector2i(5, -3): ["window", 0], Vector2i(5, 3): ["window", 0]}, 0.0, 0)
	for x: int in [-3, 3]:
		for z: int in [-8, -4, 0, 4, 8]:
			P("post", x, 0, z)
			P("postS", x, W, z)
		for z in range(-7, 8, 2): P("half", x, W, z, H, 0)
		for z in range(-7, 8, 2): P("beam", x, W + 1.4, z, H)
	for z: int in [-8, 8]: for x: int in [-2, 0, 2]: P("half", x, W, z, 0.0, 1)
	for z: int in [-4, 0, 4]: for x: int in [-2, 0, 2]: P("beam", x, W + 1.4, z)
	for x: int in [-4, 4]: for z in range(-7, 8, 2): P("roofL", x, W, z, H * signi(x))
	roof_z("roof", -3, 3, -8, 8, W + 1.4)
	for z: int in [-8, 8]:
		P("wall", 0, W + 1.4, z, 0.0, 2)      # before the gables, which fill all that is left (Fit._fill)
		for s: int in [-1, 1]:
			P("gableL", s * 4, W, z, 0.0 if s > 0 else PI)
			P("gable", s * 2, W + 1.4, z, 0.0 if s > 0 else PI)
	# the porch
	P("floor", 0, 0, 9)
	posts([[-1, 10], [1, 10]])
	for s: int in [-1, 1]: P("half", s, 0, 9, H, 0)
	for s: int in [-1, 1]: P("beam", s, W, 9, H)
	P("beam", 0, W, 10)
	for s: int in [-1, 1]: P("roof", 0, W, 9, H * s)
	P("wall", 0, W, 10, 0.0, 0)
	for x: int in [-4, -2, 0, 2, 4]: P("beam", x, W, -8)
	# her sides bow out like a ship's, a shield at every bay
	for s: int in [-1, 1]:
		for z in range(-7, 8, 2):
			if absi(z) != 7: push(5 * s, 0, z, 1 if absi(z) == 5 else 2)
			if absi(z) != 3: P("hung", 5 * s, 1.75, z, H * s, 0)
		for z in range(-6, 7, 2): P("prop", 5 * s, 0, z, H * s, 0)
	for x: int in [-2, 2]: P("hood", x, 0, 8, 0.0, 1)
	P("bannerA", -4, 1.7, 8)
	P("bannerB", 4, 1.7, 8)
	P("hung", 0, W + 2.4, 8, 0.0, 1)
	for s: int in [-1, 1]:
		P("prowP", s * 2.1, ground(s * 2.1, 10.6), 10.6)
		for z: int in [12, 14, 16]: P("whites", 1.45 * s, ground(1.45 * s, z), z, H, 0)
	P("benchW", -3.4, ground(-3.4, 8.75), 8.75)
	P("casks", 3.5, ground(3.5, 8.7), 8.7)
	for z: int in [-3, 1, 5]: P("hearth", 0, 0, z)
	P("highS", 0, 0, -7.2)
	P("bearRug", 0, 0, -5.4)
	for s: int in [-1, 1]:
		for z: int in [-1, 4]:
			P("elmTable", s * 1.9, 0, z, H)
			P("elmBench", s * 1.25, 0, z, H)
			P("elmBench", s * 2.55, 0, z, H)
		P("bed", s * 4.3, 0, -6.6, H)
		P("bed", s * 4.3, 0, -3.4, H)
		P("chest", s * 4.5, 0, -5.0, -H * s)
		P("torch", s * 2.6, 0, -7.3)
	P("loom", 4.2, 0, 1.2, -H)
	P("barrel", -4.5, 0, 7.4)
	P("barrel", -3.8, 0, 7.5, 2.0)
	P("bench", -4.5, 0, 1.0, H)
	for x: int in [-2, 2]: P("hung", x, 1.75, -8, 0.0, 0)
	for s: int in [-1, 1]:
		for z: int in [-5, -1, 1, 5]: P("hung", 5.0 * s, 1.8, z, -H * s, 0)
		P("benchW", 4.95 * s, 0, -1.0, -H * s)
	P("clothB", 0, W + 0.7, -8)
	for z: int in [-4, 0, 4]: D("lampO", Vector3(0.4, 0, z + 2.5), Vector3(0, W + 1.35, z))
	for s: int in [-1, 1]:
		D("hams" if s < 0 else "onions", Vector3(1.6 * s, 0, 5.4), Vector3(2.0 * s, W + 1.35, 4))
	for s: int in [-1, 1]: P("lampP", s * 2.4, ground(s * 2.4, 15), 15.0, -H * s)
	path("earth", 1.8, [[-4, 10], [4, 10]])
	path("earth", 1.3, [[0, 10], [0, 16], [1, 24]])
	path("gravel", 0.9, [[0, 10.5], [0, 15]])
	eyes = {"a": [Vector3(11, 1.7, 15.5), Vector3(0.8, 3.0, 3)], "b": [Vector3(-14, 1.7, 7), Vector3(-1, 2.7, 0.5)], "c": [Vector3(14, 112, 16), Vector3(0, 1.5, 0)], "d": [Vector3(1.0, 101.7, 7.3), Vector3(-0.3, 1.6, -4)], "e": [Vector3(-6, 1.7, 17.5), Vector3(0.2, 3.0, 5)]}
	man = Vector3(-0.4, 0, 11.6)
	walk = [Vector3(0, 0, 14), Vector3(0, 0, 9), Vector3(0, 0, 6.6), Vector3(3.9, 0, 6.2), Vector3(3.9, 0, -0.4), Vector3(0.9, 0, 1.2), Vector3(-0.4, 0, -5.4)]

## 3. A loft house, the pride of a farm: a store of great logs below, over it a storey of boards that stands a metre out on every side, its south end a gallery under the great gable, all of it under one roof of turf. What the farm lives on hangs and lies dry
## under the storey: hams and fish over the store's door, firewood along the wall.
func _loft() -> void:
	flat(0.0, 10.0, 0.30)
	var g := -0.30
	path("earth", 1.5, [[0, 3.4], [0, 6], [2, 10], [2, 24]])
	path("earth", 1.2, [[6.4, 2.4], [4.4, 5], [1, 7]])
	floors("found", -2, 2, -4, 2)
	room("logBig", -2, 2, -4, 2, {Vector2i(1, 2): ["door", 0], Vector2i(2, -1): ["window", 2], Vector2i(-2, -1): ["window", 2]})
	for z: int in [-4, -2, 0, 2]: for x: int in [-2, 0, 2]: P("floor", x, W, z)
	for x: int in [-2, 0, 2]:
		P("wall", x, W, -5, 0.0, 0)
		P("wall" if x else "door", x, W, 1, 0.0, 0)
	for x: int in [-3, 3]: for z: int in [-4, -2, 0]: P("window" if z == -2 else "wall", x, W, z, H, 0)
	roof_z("roofT", -3, 3, -5, 3, W * 2)
	for z: int in [-5, 1]:
		P("wall", 0, W * 2, z, 0.0, 2)
		for s_: int in [-1, 1]: P("gable", 2 * s_, W * 2, z, 0.0 if s_ > 0 else PI)
	posts([[-3, 3], [-1, 3], [1, 3], [3, 3], [-3, -5], [3, -5]], W)
	for x: int in [-2, 0, 2]:
		P("beam", x, W * 2, 3)
		P("rail", x, W, 3, 0.0, 1)
	P("rail", -3, W, 2, H, 1)
	P("stair", 4.2, 0, 2, H)
	# under the storey: what the farm lives on
	for z: int in [-3, -1]:
		P("stackA", -2.62, g, z, -H)
	P("stackB", 2.62, g, -1.0, H)
	P("casks", 2.75, g, -3.0, H)
	D("hams", Vector3(-1.0, 0, 5.0), Vector3(-1.5, W - 0.2, 2.6), 0)
	D("onions", Vector3(-0.2, 0, 5.0), Vector3(-0.2, W - 0.2, 2.6), 0)
	P("tubA", -1.55, g, 2.75)
	P("lampW", 0.0, 1.75, 2)
	path("earth", 2.0, [[-3.6, 3.8], [3.4, 3.8]])
	# the yard's fence
	for z: int in [-5, -3, -1, 1, 3, 5]: P("fence", -8, ground(-8, z), z, H)
	for x: int in [-7, -5, -3]: P("fence", x, ground(x, 6 + 1), 7)
	# the gallery
	P("frame", 0, W, 1)
	for s_: int in [-1, 1]: P("hung", 2 * s_, W + 1.75, 1, 0.0, 0)
	P("hung", 0, W * 2 + 0.95, 1, 0.0, 1)
	D("lampO", Vector3(1.4, W, 2.0), Vector3(0.4, W * 2 - 0.05, 3), 0)
	P("benchB", -2.0, W, 1.72)
	for z: int in [-2]: for s_: int in [-1, 1]: P("boxA", 3 * s_, W, z, H * s_)
	# the room for guests
	P("bedC", -1.9, W, -3.9)
	P("bedC", 1.9, W, -3.9)
	P("clothB", 0, W + 1.75, -5)
	P("chest", 0, W, -4.5)
	P("rug", 0, W, -2.4)
	P("table", -2.45, W, -1.0, H)
	P("seat", -1.7, W, -1.0, H)
	P("lampT", -2.45, W + 0.8, -1.0)
	P("copperLamp", 0, W + 1.9, -5)
	# the yard
	P("dryH", -5.2, ground(-5.2, 3.6), 3.6, 0.5)
	P("skeps", -5.6, ground(-5.6, -1.5), -1.5, -H + 0.2)
	P("patch", 3.9, ground(3.9, 5.2), 5.2)
	P("rose", 3.5, ground(3.5, -4.4), -4.4)
	eyes = {"a": [Vector3(7.5, 1.7, 12.5), Vector3(-0.4, 3.7, 1)], "b": [Vector3(-11, 1.7, 9), Vector3(-0.8, 3.7, 0.4)], "c": [Vector3(9, 111.5, 11), Vector3(-1, 2.5, 0)], "d": [Vector3(1.4, W + 101.7, 0.4), Vector3(-0.6, W + 1.1, -4)], "e": [Vector3(4.5, 1.7, 15), Vector3(-0.8, 3.4, 1)]}
	man = Vector3(3.6, 0, 7.5)
	walk = [Vector3(1, 0, 7), Vector3(1, 0, 1), Vector3(1, 0, 7), Vector3(6.4, 0, 6), Vector3(6.4, 0, 2), Vector3(4.2, 1.4, 2), Vector3(2, W, 2), Vector3(-2, W, 2), Vector3(0, W, 2), Vector3(0, W, -1), Vector3(-1, W, -3.6)]

## 4. A farm round a corner under one roof of turf: the house of clay, the byre of logs, a lean-to at its end; before it a yard with a wattle fence, a roofed gate, a kitchen garden.
func _farm() -> void:
	flat()
	var g := -0.29
	floors("floor", -2, 2, -6, 2)
	floors("floor", 2, 8, -6, -2)
	for q: Array in [[-1, 2, "window", 0], [1, 2, "daub", 1], [-1, -6, "daub", 1], [1, -6, "daub", 1]]: P(q[2], q[0], 0, q[1], 0.0, q[3])
	for q: Array in [[-2, 1, "daub", 1], [-2, -1, "window", 0], [-2, -3, "daub", 1], [-2, -5, "daub", 1], [2, 1, "window", 0], [2, -1, "door", 0], [2, -3, "door", 1], [2, -5, "daub", 1]]: P(q[2], q[0], 0, q[1], H, q[3])
	for q: Array in [[3, -2, "logs"], [5, -2, "door"], [7, -2, "window"], [3, -6, "logs"], [5, -6, "logs"], [7, -6, "logs"]]: P(q[2], q[0], 0, q[1])
	for z: int in [-3, -5]: P("logs", 8, 0, z, H)
	for z: int in [1, -1]: for x: int in [-1, 1]: P("roofT", x, W, z, H * x)
	P("roofT", -1, W, -3, -H)
	P("roofTI", 1, W, -3, 0.0)
	P("roofTO", -1, W, -5, PI)
	P("roofT", 1, W, -5, PI)
	for x: int in [3, 5, 7]:
		P("roofT", x, W, -5, PI)
		P("roofT", x, W, -3, 0.0)
	gables("gable", 0, W, 2)
	gables("gable", 8, W, -4, false)
	rakes(0, W, 2)
	rakes(8, W, -4, false)
	posts([[-2, 2], [2, 2], [-2, -6]])
	for x: int in [-1, 1]: P("beam", x, W, 2)
	# the lean-to at the byre's end
	for z: int in [-5, -3]: P("roofL", 9, W - 1, z, H)
	for z: int in [-6, -4, -2]: P("post", 10, -0.25, z, H)
	P("half", 9, -0.25, -6)
	for z: int in [-5, -3]: P("beam", 10, W - 1, z, H)
	push(-1, 0, 2, 1)
	push(-2, 0, -1, 1)
	P("hood", 2, 0, -1, H, 2)
	P("hood", 5, 0, -2, 0.0, 1)
	P("woodbine", 1, 0, 2)
	P("hops", -2, 0, -3, -H)
	P("boxA", -2, 0, -1, -H)
	P("hung", 3, 1.75, -2, 0.0, 2)
	P("hung", 8, 1.75, -3, H, 3)
	for z: float in [-5.0, 1.0]: P("stackA", -2.62, g, z, -H)
	# the yard
	for z: int in [3, 5, 7]: P("wattle", 2, g, z, H)
	P("wattle", 3, g, 8)
	for x: int in [7, 9, 11]: P("fence", x, g, 8)
	for z: int in [7, 5, 3, 1, -1]: P("fence", 12, g, z, H)
	P("fence", 11, g, -2)
	for x: float in [4.05, 5.95]: P("postH", x, g, 8.0, 0.0 if x < 5 else PI)
	for x: int in [9, 11]: P("wattle", x, g, 4)
	P("wattle", 8, g, 5, H)
	path("earth", 1.7, [[3.4, -0.6], [5, 0.5], [5, 3], [5, 7]])
	path("earth", 1.1, [[5, 7], [5, 12], [4.0, 20]])
	path("earth", 1.0, [[5, 0], [9, -1], [9.5, -3.5]])
	path("earth", 1.0, [[8.6, 6], [11.4, 6]])
	P("plot", 10.2, ground(10.2, 5.4), 5.4)
	P("herbs", 9.25, ground(9.25, 7.2), 7.2)
	P("skeps", 11.0, ground(11, 7.2), 7.2)
	P("wash", 3.6, ground(3.6, 5.6), 5.6, H + 0.15)
	P("benchB", 2.62, g, 1.0, H)
	P("rose", 1.1, ground(1.1, 8.6), 8.6)
	P("dryH", 10.6, ground(10.6, 1.4), 1.4, 0.3)
	P("patch", 8.6, ground(8.6, 9.0), 9.0)
	P("butch", 9.0, ground(9, 0.6), 0.9, 0.3)
	P("bench", 9.0, ground(9, -5.4), -5.4)
	P("barrel", 9.5, ground(9.5, -2.6), -4.2)
	P("casks", 7.0, ground(7.0, -1.4), -1.4)
	P("lampP", 3.6, ground(3.6, 9.2), 9.2, 0.6)
	P("hearth", 5.2, ground(5.2, 4), 4.2)
	P("seat", 3.8, ground(3.8, 4), 4.2, H)
	P("hearth", 0, 0, -1.4)
	P("bed", -1.35, 0, -4.9, H)
	P("bed", 0.6, 0, -5.4)
	P("table", -1.1, 0, 1.0, H)
	P("seat", -0.4, 0, 1.0, H)
	P("chest", 1.5, 0, 1.3, -H)
	P("loom", -1.65, 0, -2.0, H)
	P("rug", 0.9, 0, 0.3, 0.2)
	P("barrel", 1.55, 0, -4.5)
	P("lampW", 1, 1.8, 2, PI)
	P("bowlW", 2, 1.8, 0, -H)
	P("clothC", 1, 1.6, -6)
	for x: int in [-1, 1]: P("beam", x, W, -2)
	D("hams", Vector3(0, 0, 0.6), Vector3(1.0, W - 0.05, -2))
	D("onions", Vector3(0, 0, 0.6), Vector3(-1.0, W - 0.05, -2))
	P("torch", 4.0, 0, -5.4)
	P("chest", 7.4, 0, -5.3)
	P("barrel", 6.5, 0, -5.5)
	eyes = {"a": [Vector3(11.5, 1.7, 12.5), Vector3(3.2, 1.9, -0.5)], "b": [Vector3(-10.5, 1.7, 5.5), Vector3(-0.2, 2.1, -1.8)], "c": [Vector3(15, 113, 12.5), Vector3(3.6, 0, 0)], "d": [Vector3(1.5, 101.7, 1.5), Vector3(-0.7, 1.1, -4)], "e": [Vector3(-1.5, 1.7, 14.0), Vector3(4.2, 2.1, 0)]}
	man = Vector3(7.2, 0, 11.4)
	walk = [Vector3(7, 0, 11), Vector3(7, 0, 5), Vector3(4, 0, -0.8), Vector3(0.8, 0, -1), Vector3(0.8, 0, -3), Vector3(3.4, 0, -3.2), Vector3(5, 0, -4), Vector3(5, 0, 0)]

## 5. A hall eight metres wide and sixteen long, as high as a wall and a half; a cross gable to each side in its middle, a double door under a porch.
func _cross() -> void:
	flat(0.0, 8.0, 0.30)
	var Y := W + 1.4
	floors("found", -4, 4, -8, 8)
	floors("found", 4, 6, -2, 2)
	floors("found", -6, -4, -2, 2)
	floors("found", -2, 2, 8, 10)
	P("gate", 0, 0, 8)
	for z: int in [-8, 8]:
		for x: int in [-3, -1, 1, 3]:
			if z == -8 or absi(x) > 1: P("logBig", x, 0, z)
			P("half", x, W, z, 0.0, 0)
	for s: int in [-1, 1]:
		for z: int in [7, 5, 3, -3, -5, -7]:
			P("window" if absi(z) == 5 else "logBig", 4 * s, 0, z, H)
			P("half", 4 * s, W, z, H, 0)
		for z: int in [-2, 2]:
			P("logBig", 5 * s, 0, z)
			P("half", 5 * s, W, z, 0.0, 0)
		for z: int in [-1, 1]:
			P("logBig", 6 * s, 0, z, H) if z == -1 else P("window", 6 * s, 0, z, H)
			P("half", 6 * s, W, z, H, 0)
			P("post", 4 * s, 0, z * 2)
			P("postS", 4 * s, W, z * 2)
			P("beam", 4 * s, Y, z, H)
	for s: int in [-1, 1]:
		for z in range(-7, 8, 2):
			if absi(z) > 1: P("roof", 3 * s, Y, z, H * s)
		for z: int in [-1, 1]: P("roof", 5 * s, Y, z, 0.0 if z > 0 else PI)
		for z: int in [-1, 1]: P("roofI", 3 * s, Y, z, ([H, 0.0] if s > 0 else [PI, -H])[int(z > 0)])
		for z in range(-7, 8, 2): P("roof", s, Y + 2, z, H * s)
		gables("gable", 6 * s, Y, 0, false)
		rakes(6 * s, Y, 0, false)
	for z: int in [-8, 8]:
		for s: int in [-1, 1]:
			P("wall", s, Y, z, 0.0, 2)
			P("wall", s, Y + W, z, 0.0, 2)
			P("gable", 3 * s, Y, z, 0.0 if s > 0 else PI)
			P("post", 4 * s, 0, z)
			P("postS", 4 * s, W, z)
		for x: int in [-3, -1, 1, 3]: P("beam", x, Y, z)
	for z: int in [-6, -2, 2, 6]:
		for x: int in [-2, 2]:
			P("post", x, 0, z)
			P("postS", x, W, z)
			P("post", x, Y, z)
		for x: int in [-3, -1, 1, 3]: P("beam", x, Y, z)
	for x: int in [-2, 2]: for z in range(-7, 8, 2): P("beam", x, Y, z, H)
	# the porch
	posts([[-2, 10], [2, 10]])
	for s: int in [-1, 1]:
		P("beam", 2 * s, W, 9, H)
		P("beam", s, W, 10)
		P("roof", s, W, 9, H * s)
		P("half", 2 * s, 0, 9, H, 2)
	gables("gable", 0, W, 10)
	rakes(0, W, 10)
	for s: int in [-1, 1]:
		push(6 * s, 0, 1, 2)
		P("hood", 4 * s, 0, 5, H * s, 0)
		P("hood", 4 * s, 0, -5, H * s, 0)
		for z: int in [8, 6, 4, -4, -6, -8]: P("prop", 4 * s, 0, z, H * s, 0)
		for z: int in [7, 3, -3, -7]: P("hung", 4 * s, 1.75, z, H * s, 0)
		P("bannerA" if s < 0 else "bannerB", 3 * s, 1.7, 8)
		P("prowP", 2.9 * s, ground(2.9 * s, 10.9), 10.9)
		# the way in between ships and ravens
		for q: Array in [[5.4, 9.2], [2.9, 21.5]]: P("poleB" if (q[1] > 12) == (s < 0) else "poleA", q[0] * s, ground(q[0] * s, q[1]), q[1], 0.0 if s > 0 else PI)
		for z in range(13, 26, 2): P("whites", 1.95 * s, ground(1.95 * s, z), z, H, 0)
		P("lampP", 2.9 * s, ground(2.9 * s, 16.5), 16.5, -H * s)
		P("elmTable", 2.9 * s, 0, 3.6, H)
		P("elmBench", 2.2 * s, 0, 3.6, H)
		P("elmBench", 3.55 * s, 0, 3.6, H)
		P("elmTable", 2.9 * s, 0, -4.2, H)
		P("elmBench", 2.2 * s, 0, -4.2, H)
		P("elmBench", 3.55 * s, 0, -4.2, H)
		P("torch", 1.2 * s, 0, -7.4)
		P("bannerA", 3 * s, 1.7, -8)
		for z: int in [-7, -3, 3, 7]: P("hung", 4 * s, 1.8, z, -H * s, 0)
		P("lampW", 4 * s, 1.75, 4, -H * s)
		P("benchW", 3.35 * s, 0, 7.0, -H * s)
		P("bedC", 5.0 * s, 0, -0.9)
		P("chest", 5.0 * s, 0, 1.6, PI)
		P("rug", 4.6 * s, 0, 0.2)
	for z: int in [-6, -2, 2]: D("lampO", Vector3(0.6, 0, z + 3.0), Vector3(0.9, W + 1.35, z))
	for z: int in [-4, 0, 4]: P("hearth", 0, 0, z)
	for x: int in [-1, 1]: P("bannerA" if x < 0 else "bannerB", x, Y + 1.4, -8)
	P("highS", 0, 0, -7.2)
	P("bearRug", 0, 0, -5.7)
	path("earth", 1.7, [[-5, 10.4], [5, 10.4]])
	path("gravel", 1.4, [[0, 11], [0, 18], [0, 30]])
	eyes = {"a": [Vector3(12.5, 1.7, 15.5), Vector3(1.2, 3.6, 2.6)], "b": [Vector3(-15, 1.7, 6), Vector3(0, 3.4, -0.5)], "c": [Vector3(15, 114, 17), Vector3(0.5, 2, 0.5)], "d": [Vector3(-0.5, 101.9, 7.5), Vector3(0.15, 2.5, -4)], "e": [Vector3(-7, 1.7, 21), Vector3(0.2, 3.6, 4)]}
	man = Vector3(1.6, 0, 13.4)
	walk = [Vector3(0, 0, 16), Vector3(-1, 0, 9), Vector3(-1, 0, 6.2), Vector3(-1, 0, 2), Vector3(-5, 0, 0), Vector3(-1.2, 0, -0.8), Vector3(5, 0, 0), Vector3(1.2, 0, -1.6), Vector3(1.2, 0, -6)]

## 6. A light by the sea: a round tower of limed stone, three storeys, and on it a room of boards with a window to every side under a pointed roof of straw; a fire burns in it of an evening, and all its windows shine. The keeper's house of clay beside it, his wood in rows, a wall that curves round his yard.
func _tower() -> void:
	var z := -70.0
	while Land.height(Grounds.at.x + 14.0, Grounds.at.y + z) > 0.5: z -= 0.25
	O = Vector3(Grounds.at.x + 14.0, 0.0, Grounds.at.y + z + 9.0)
	O.y = Land.height(O.x, O.z) + 0.15
	for n in 3: _round("stoneT", 0, 0, W * n, [{1: ["door", 0]}, {0: ["window", 1], 3: ["window", 2], 6: ["window", 2]}, {1: ["window", 2], 4: ["window", 2], 7: ["window", 1]}][n], 3)
	for n in 4: for t: Array in [[0, 1], [-1, 1], [1, 1], [0, 0], [-1, 0], [1, 0], [0, -1], [-1, -1], [1, -1]]:
		if n == 0 or not (t[1] == 0 and t[0] == (-1 if n % 2 else 1)): P("found" if n == 0 else "floor", 2 * t[0], W * n, 2 * t[1])
	for n in 3: P("stair", -1.5 if n % 2 == 0 else 1.5, W * n, 0.2 if n % 2 == 0 else -0.2, 0.0 if n % 2 == 0 else PI)
	_round("window", 0, 0, W * 3, {}, 0)
	_round("roof", 0, 0, W * 4, {}, -1, R8 - 1.0)
	for i in 8: push(sin(TAU * i / 8.0) * R8, W * 3, cos(TAU * i / 8.0) * R8, 1)
	P("hearth", 0, W * 3, 0)
	P("stackB", 2.05, W * 3, 0, -H)
	P("benchB", 0, W * 3, -1.95)
	# the keeper's house
	var hz := 0
	floors("found", 5, 9, hz - 2, hz + 2)
	room("daub", 5, 9, hz - 2, hz + 2, {Vector2i(6, 2): ["door", 1], Vector2i(8, 2): ["window", 0], Vector2i(9, 1): ["window", 0], Vector2i(9, -1): "daub"}, 0.0, 0)
	roof_x("roof", 5, 9, hz - 2, hz + 2, W)
	for x: int in [5, 9]: gables("gable", x, W, hz, false)
	posts([[5, 2], [9, 2], [5, -2], [9, -2]])
	P("hearth", 6.6, 0, -0.5)
	P("bed", 8.4, 0, -1.2)
	P("boxA", 8, 0, 2)
	P("hood", 6, 0, 2, 0.0, 0)
	for q: int in [-1, 1]: P("stackA", 4.38, ground(4.38, q), q, -H)
	P("bannerB", R8 * sqrt(0.5), W + 1.5, R8 * sqrt(0.5), PI / 4)
	P("rose", -0.4, ground(-0.4, 3.1), 3.1)
	P("benchB", 7.9, ground(7.9, 2.75), 2.75)
	P("dryF", 9.0, ground(9.0, 5.2), 5.2, 0.9)
	P("herbs", 0.8, ground(0.8, 6.4), 6.4, 0.2)
	P("tools", 4.6, ground(4.6, 2.4), 2.4)
	path("earth", 1.1, [[2.4, 2.6], [4.4, 5.0], [6, 3.4]])
	path("earth", 1.0, [[4.4, 5.0], [5.4, 9.5], [6.2, 16]])
	for i in 11:
		var t := deg_to_rad(8.0 + 14.36 * i)
		if i == 4: continue
		var x := 3.0 + 7.94 * cos(t)
		var zz := 2.0 + 7.94 * sin(t)
		P("stoneW", x, ground(x, zz), zz, H - t)
	P("lampP", 4.1, ground(4.1, 10.4), 10.4, 0.2)
	eyes = {"a": [Vector3(13, 1.7, 15), Vector3(1.6, 5.8, 0)], "b": [Vector3(-13, 1.7, 9), Vector3(0.6, 5.8, 0)], "c": [Vector3(13, 120, 15), Vector3(1.0, 5, 0)], "d": [Vector3(1.2, W * 3 + 101.7, 1.4), Vector3(-0.9, W * 3 + 1.1, -1.2)], "e": [Vector3(4, 1.7, 19), Vector3(0.8, 5.8, 0)]}
	man = Vector3(3.6, 0, 6.0)
	walk = [Vector3(3, 0, 3), Vector3(1.2, 0, 1.2), Vector3(-1.5, 0, 1.6)]

## A floor four by four with a way up through it, a metre wide and three long, along the side s; its head at the other end.
func _well(y: float, s: int, x := 0.0, mid := 0.0) -> void:
	for z: int in [-1, 1]: P("floor", x - s, y, mid + z)
	for i in 4: P("floorS", x + s * 0.5, y, mid - 1.5 + i)
	P("floorS", x + s * 1.5, y, mid + 1.5 * s)

## Round timbers laid side by side on the ground: they cannot be stacked, a beam lies 0.3 under its line and its line may be 0.32 over the ground.
func logs_by(x: float, z: float, turn := 0.0, n := 3) -> void:
	for i in n: P("beam", x + sin(turn) * 0.3 * i, ground(x + sin(turn) * 0.3 * i, z + cos(turn) * 0.3 * i) + 0.30, z + cos(turn) * 0.3 * i, turn)

## A bed for herbs two metres long, edged with timbers let into the ground; its earth is painted first.
func bed_of(x: float, z: float, turn := 0.0, wide := 0.5) -> void:
	var side := Vector3(sin(turn), 0, cos(turn)) * wide
	for s: int in [-1, 1]: P("beam", x + side.x * s, ground(x + side.x * s, z + side.z * s) + 0.30, z + side.z * s, turn)
	var on := Vector3(cos(turn), 0, -sin(turn))
	path("earth", 0.9, [[x - on.x * 0.6, z - on.z * 0.6], [x + on.x * 0.6, z + on.z * 0.6]])

## 7. A smithy: the forge open to the south under posts, stone at its back and beside the fire, a raised roof over the hole the smoke goes out by; the smith's own room of clay beside it, a lean-to for charcoal at the other end; before it beaten earth,
## the furnace and the charcoal clamp behind a low stone wall, a garden on the room's side.
func _smithy() -> void:
	flat(0.0, 10.0, 0.08)
	var g := -0.08
	path("earth", 2.6, [[-5, -1.4], [-1, -1.4], [-1, 1.6], [-5, 1.6], [-5, 5], [2, 5]])
	path("earth", 2.2, [[-7, 4.4], [-10, 3.6], [-9.8, -0.8], [-7, -1], [-7.4, 2.6]])
	path("earth", 1.7, [[6.4, 2.4], [6.4, -2.4]])
	floors("floor", 0, 4, -3, 3)
	for x: int in [-5, -3, -1]: P("stoneT", x, 0, -3)
	for x: int in [1, 3]: P("daub", x, 0, -3, 0.0, 0)
	for z: int in [-2, 0]: P("stoneT", -6, 0, z, H)
	P("stoneT", 0, 0, -2, H)
	P("door", 0, 0, 0, H, 0)
	P("stoneT", 0, 0, 2, H)
	P("window", 1, 0, 3, 0.0, 21)      # in clay, by the wheel: it stands between stone and clay
	P("door", 3, 0, 3, 0.0, 21)
	P("daub", 4, 0, -2, H, 0)
	P("window", 4, 0, 0, H, 1)
	P("daub", 4, 0, 2, H, 1)
	posts([[-6, 3], [-4, 3], [-2, 3], [0, 3], [-6, 1], [4, 3], [4, -3]])
	P("stoneW", -5, g, 3)
	for x in range(-5, 4, 2): P("beam", x, W, 3)
	P("beam", -6, W, 2, H)
	for x: int in [-4, -2, 0]: for z: int in [-2, 0, 2]: P("beam", x, W, z, H)
	for x: int in [-4, -2, 0]: for z: int in [-1, 1]: P("post", x, W, z)
	for x in range(-5, 4, 2):
		for s: int in [-1, 1]: P("roofT", x, W, 2 * s, 0.0 if s > 0 else PI)
		if x in [-5, 1, 3]: P("roofT", x, W + 2, 0, 0.0)
	for x: int in [-3, -1]:
		for s: int in [-1, 1]:
			P("beam", x, W * 2, s)
			P("roofS", x, W * 2, 0.5 * s, 0.0 if s > 0 else PI, 1)
	for x: int in [-6, 4]:
		P("wall", x, W, 0, H, 2)
		for s: int in [-1, 1]: P("gable", x, W, 2 * s, -H * s)
	# the lean-to for charcoal
	for z: int in [-2, 0]: P("roofL", -7, W - 1, z, -H)
	for z: int in [-3, -1, 1]: P("postS", -8, 0.24, z)
	for z: int in [-2, 0]: P("beam", -8, W - 1, z, H)
	P("half", -7, g, -3, 0.0, 1)
	P("hood", 3, 0, 3, 0.0, 2)
	P("woodbine", 4, 0, 2, H)
	P("boxB", 1, 0, 3)
	P("benchB", 1.0, ground(1, 3.7), 3.72)
	# what he makes hangs at the back of the forge, what the fire eats stands in rows beside it
	P("hung", -5, 1.8, -3, 0.0, 0)
	P("toolsW", -3, 1.75, -3)
	P("rackW", -1.25, 1.75, -3)
	P("rackW", 0, 1.75, 2, -H)
	P("lampW", 0, 1.75, 1.0, -H)
	for z: float in [-2.0, 0.0]: P("stackA", -6.62, ground(-6.7, z), z, -H)
	P("found", 3, -0.04, 4)
	# the forge
	P("smithHearth", -4.3, g, -2.2)
	P("anvil", -3.4, g, -0.5, 0.5)
	P("bench", -1.0, g, -2.35)
	P("barrel", -5.4, g, -0.7)
	P("barrel", -2.4, g, -2.5, 1.0)
	P("seat", -1.2, g, 1.2, 0.4)
	P("chest", -0.45, g, -1.0, -H)
	P("torch", -2.2, g, 2.5)
	# the smith's room
	P("bedC", 1.3, 0, -1.9)
	P("chest", 3.4, 0, -2.5)
	P("shelfP", 3, 1.8, -3)
	P("table", 3.3, 0, 0.2, H)
	P("seat", 2.6, 0, 0.2, H)
	P("rug", 1.6, 0, 0.3)
	P("copperLamp", 3.92, 1.9, 1.6, -H)
	P("barrel", 0.5, 0, 2.4)
	# out of doors
	P("furnace", -10.6, ground(-10.6, 3.6), 3.6, 0.6)
	P("charClamp", -10.4, ground(-10.4, -0.4), -0.6)
	for x: int in [-9, -11]: P("stoneW", x, g, -3)
	for z: int in [-2, 0, 2]: P("stoneW", -12, g, z, H)
	logs_by(-7.0, -2.5, 0.0, 4)
	P("barrel", -7.5, g, 0.4)
	P("barrel", -8.7, ground(-8.7, 2.0), 2.0, 0.7)
	for x: int in [5, 7]: P("wattle", x, g, 3)
	for z: int in [2, 0, -2]: P("wattle", 8, g, z, H)
	for x: int in [5, 7]: P("wattle", x, g, -3)
	for z: float in [1.9, 0.0, -1.9]: bed_of(6.6, z)
	path("earth", 1.2, [[2, 5], [2, 9], [0, 14], [0, 24]])
	P("lampP", 3.6, ground(3.6, 7.4), 7.4, 2.4)
	eyes = {"a": [Vector3(-9.5, 1.7, 10.5), Vector3(-2.0, 2.1, -0.4)], "b": [Vector3(10.5, 1.7, 9.5), Vector3(0.6, 2.2, 0)], "c": [Vector3(8, 110.5, 13), Vector3(-2, 0.4, 0)], "d": [Vector3(-0.7, 101.7, 2.4), Vector3(-4.2, 1.1, -1.8)], "e": [Vector3(-7, 1.7, 13), Vector3(-1.2, 2.0, 0)]}
	man = Vector3(-3.2, 0, 1.0)
	walk = [Vector3(-3, 0, 8), Vector3(-3, 0, 2), Vector3(-1.4, 0, 0), Vector3(1, 0, 0), Vector3(3, 0, 1.6), Vector3(3, 0, 5), Vector3(-7, 0, 5), Vector3(-7, 0, 2), Vector3(-5.6, 0, 1.9)]

## 8. A house on a steep slope, its gable to the valley: its floor level on posts, a cellar of stone under it, laths under the deck; the back of stone against the hill, logs along the sides, clay toward the view, a dairy of clay grown on; a low roof over it all,
## a deck before it and a gallery down the west side, from there a stair down to the path. Below it terraces held by low walls, with beds.
func _slope() -> void:
	flat(-4.0, -47.0, 0.0)
	O.y = Land.height(O.x, O.z - 4.0) + 0.12
	var F := "floorP"
	floors(F, -3, 3, -4, 4)
	floors(F, -3, 3, 4, 6)
	floors(F, -5, -3, -4, 6)
	floors(F, 3, 5, -4, 0)
	for x: int in [-2, 0, 2]: P("stoneT", x, 0, -4)
	P("logs", 3, 0, 3, H, 0)
	P("window", 3, 0, 1, H, 0)
	P("door", 3, 0, -1, H, 0)
	P("logs", 3, 0, -3, H, 0)
	for z: int in [3, -3]: P("daub", -3, 0, z, H, 1)
	P("window", -3, 0, 1, H, 0)
	P("door", -3, 0, -1, H, 0)
	P("window", -2, 0, 4, 0.0, 1)
	P("daub", 2, 0, 4, 0.0, 1)
	P("door", 0, 0, 4, 0.0, 0)
	# the dairy: its roof before its walls, so that they are cut under it
	for z: int in [-3, -1]: P("roofL", 4, W - 1, z, H)
	for z: int in [-4, -2, 0]: P("postS", 5, 0.02, z)
	P("stoneT", 4, 0, -4)
	P("daub", 5, 0, -3, H, 0)
	P("daub", 5, 0, -1, H, 1)
	P("daub", 4, 0, 0, 0.0, 1)
	for z in range(-3, 6, 2):
		for s: int in [-1, 1]: P("roofL", 2 * s, W, z, H * s)
		P("roofL", 0, W + 1, z, H)
		P("roofL", -4, W - 1, z, -H)
	for z: int in [-4, 4]:
		P("half", 0, W, z, 0.0, 1)
		for s: int in [-1, 1]: P("gableL", 2 * s, W, z, 0.0 if s > 0 else PI)
	posts([[-3, 6], [3, 6], [-1, 6], [1, 6]])
	for z: int in [-4, -2, 0, 2, 4, 6]: P("postS", -5, 0.02, z)
	for x: int in [-2, 0, 2]: P("beam", x, W, 6)
	for z in range(-3, 6, 2): P("beam", -5, W - 1, z, H)
	for s: int in [-1, 1]: P("beam", 3 * s, W, 5, H)
	# under the floor: the cellar, open to the valley under the deck
	var low := ground(0, 4) + 0.1
	for x: int in [-2, 2]: P("stoneT", x, low, 4)
	P("door", 0, low, 4, 0.0, 1)
	for z: int in [1, 3]: P("skirtS", 3, 0, z, H)
	P("skirtS", 4, 0, 0)
	for z: int in [-3, -1]: P("skirtS", 5, 0, z, H)
	for z: int in [1, 3, 5]: P("skirt", -5, 0, z, -H, 3)
	P("skirt", -4, 0, 6, 0.0, 3)
	P("skirt", 3, 0, 5, H, 3)
	for x: int in [-2, 0, 2]: P("rail", x, 0, 6, 0.0, 1)
	P("rail", -4, 0, 6, 0.0, 1)
	P("rail", 3, 0, 5, H, 1)
	for z: int in [5, 3, -1, -3]: P("rail", -5, 0, z, H, 1)
	P("stair", -6.2, -W, 1, -H)
	push(3, 0, 1, 2)
	P("hood", 3, 0, 1, H, 1)
	P("hung", 3, 1.75, 3, H, 2)
	P("hung", 5, 1.5, -3, H, 3)
	P("hung", -3, 1.75, 3, -H, 0)
	P("lampW", 1.0, 1.8, 4)
	# the terraces
	path("earth", 1.5, [[-8.4, 1], [-9.4, 4], [-7.6, 7.2], [-3, 7.6], [2, 7.6]])
	path("earth", 1.2, [[-7.6, 7.2], [-8.6, 11], [-5, 15], [0, 18], [2, 27]])
	path("earth", 1.0, [[-2, 10.6], [6, 10.6]])
	path("earth", 1.6, [[-3, 5], [2, 5]])
	for x: int in [-2, 0, 2, 4, 6]: P("stoneW", x, ground(x, 9) - 0.25, 9)
	for x: int in [-4, -2, 0, 2, 4, 6]: P("stoneW", x, ground(x, 12) - 0.25, 12)
	# what grows on them
	P("kale", -1.0, ground(-1.0, 10.5), 10.5)
	P("plot", 2.2, ground(2.2, 10.5), 10.5)
	P("herbs", 5.3, ground(5.3, 10.5), 10.5)
	P("skeps", 5.4, ground(5.4, 7.6), 7.6)
	P("bedA", -0.6, ground(-0.6, 13.2), 13.2)
	P("rose", 3.4, ground(3.4, 13.2), 13.2)
	P("patch", 6.0, ground(6.0, 13.4), 13.4)
	P("juniper", 8.0, ground(8.0, 9.0), 9.0)
	P("rose", 4.9, ground(4.9, 5.4), 5.4, 1.0)
	P("lampP", -6.2, ground(-6.2, 8.6), 8.6, 0.8)
	P("lampP", -7.9, ground(-7.9, -0.5), -0.5, 1.8)
	P("casks", -1.9, ground(-1.9, 4.7), 4.72)
	for x: int in [-2, 2]: P("lampO", x, -0.2, 5)
	P("boxA", -2, 0, 4)
	P("boxA", -3, 0, 1, -H)
	P("boxB", 3, 0, 1, H)
	P("benchB", 2.0, 0, 4.68)
	P("tubA", -0.95, 0, 4.55)
	P("tubB", -2.5, 0, 5.5)
	P("stackA", -3.62, 0, -3, -H)
	P("wash", 9.2, ground(9.2, 2.0), 2.0, 1.1)
	# within
	P("hearth", 0, 0, -1.4)
	P("bed", 1.8, 0, -3.3)
	P("bed", -1.6, 0, -3.3)
	P("table", 1.6, 0, 2.6)
	P("seat", 1.6, 0, 1.8)
	P("rug", -0.6, 0, 1.4, 0.3)
	P("loom", -2.5, 0, 2.7, H)
	P("copperLamp", 1.0, 1.9, 3.92, PI)
	P("chest", 2.6, 0, -2.2, -H)
	P("table", 4.3, 0, -3.2)
	P("barrel", 4.5, 0, -0.6)
	eyes = {"a": [Vector3(10.5, 1.7, 16.5), Vector3(-0.3, 0.0, 1)], "b": [Vector3(-14, 1.7, 12), Vector3(-1.4, 0.3, 1)], "c": [Vector3(12, 107, 17), Vector3(-0.5, -1.5, 2)], "d": [Vector3(2.4, 101.7, -2.4), Vector3(-0.8, 1.0, 3)], "e": [Vector3(3, 1.7, 21), Vector3(-0.6, 0.2, 0)]}
	man = Vector3(0.6, 0, 7.4)
	walk = [Vector3(-9, -4, 4), Vector3(-8.8, -W, 1), Vector3(-6.2, -1.4, 1), Vector3(-4, 0, 1), Vector3(-4, 0, -1), Vector3(-1.6, 0, -1), Vector3(1.6, 0, -0.2), Vector3(4, 0, -1.4), Vector3(1.6, 0, -0.2), Vector3(0, 0, 2.6), Vector3(0, 0, 5), Vector3(-4, 0, 5), Vector3(-4, 0, 1)]

## 9. A small castle: a ring of stone eighteen by sixteen with a walk round it, a gatehouse with a storey of boards on its stone, a covered walk beside it, a stout tower open at the top, and in the far corner the keep, three storeys of stone and one of timber
## that stands out over them under a steep roof; a hall of clay leans on the wall within. The way up: a stair in the yard, the walk, and from there into the keep.
func _keep() -> void:
	flat(0.0, 4.0, 0.12)
	path("earth", 3.0, [[-5, 0.5], [1, 0.5], [1, 5], [-5, 5]])
	path("earth", 2.4, [[1, -5], [8, -6], [8, 2], [3, 2]])
	path("earth", 1.6, [[-9, -9], [11, -9], [11, 9], [-9, 9], [-9, -9]])
	path("earth", 3.0, [[2, 11], [2, 14]])
	path("gravel", 1.5, [[2, 6], [2, 14], [0, 20], [0, 34]])
	# the ring
	for x: int in [-7, -5, -3, -1, 5]: P("stoneT", x, 0, 8)
	for z: int in [-1, 1, 3, 5, 7]: P("stoneT", -8, 0, z, H)
	for x: int in [-1, 1, 3, 5, 7, 9]: P("stoneT", x, 0, -8)
	for z: int in [-7, -5, -3, -1, 1, 3]: P("stoneT", 10, 0, z, H)
	# the tower at the corner
	for i in 2:
		for x: int in [7, 9]: for z: int in [4, 8]: P("door" if z == 4 and x == [7, 9][i] else "stoneT", x, W * i, z)
		for z: int in [5, 7]: for x: int in [6, 10]:
			if i == 1 and z == 7 and x == 6: P("door", x, W, z, H)
			elif i == 1 and z == 5 and x == 10: P("window", x, W, z, H, 2)
			else: P("stoneT", x, W * i, z, H)
	# the gatehouse
	P("gate", 2, 0, 8, 0.0, 0)
	for x: int in [1, 3]: P("window", x, W, 8, 0.0, 2)
	for x: int in [0, 4]: for z: int in [5, 7]:
		P("stoneT", x, 0, z, H)
		P("door" if z == 7 else "stoneT", x, W, z, H)
	# the keep
	for i in 4:
		for x: int in [-7, -5, -3]:
			P("stoneT", x, W * i, -8, 0.0, 3)
			P("door" if (i == 0 and x == -3) or (i == 1 and x == -7) else "window" if i > 1 and x == -5 else "stoneT", x, W * i, -2, 0.0, (2 if i == 2 else 0) if x == -5 and i > 1 else -1 if (i == 0 and x == -3) or (i == 1 and x == -7) else 3)
		for z: int in [-7, -5, -3]:
			P("window" if i > 0 and z == -5 else "stoneT", -8, W * i, z, H, 2 if z == -5 and i > 0 else 3)
			P("window" if i > 0 and z == -5 else "stoneT", -2, W * i, z, H, (0 if i == 3 else 2) if z == -5 and i > 0 else 3)
	for i in 4: posts([[-6, -6], [-4, -6], [-6, -4], [-4, -4]], W * i)
	floors("found", -8, -2, -8, -2, 0.0)
	floors("floor", -8, -2, -8, -2, W, [Vector2i(-3, -5)])
	floors("floor", -8, -2, -8, -2, W * 2, [Vector2i(-7, -5)])
	floors("floor", -8, -2, -8, -2, W * 3, [Vector2i(-3, -5)])
	floors("floor", -8, -2, -8, -2, W * 4, [Vector2i(-7, -5)])
	P("stair", -3, 0, -4.8)
	P("stair", -7, W, -5.2, PI)
	P("stair", -3, W * 2, -4.8)
	P("stair", -7, W * 3, -5.2, PI)
	var T := W * 4
	for x: int in [-7, -5, -3]: for z: int in [-8, -2]: P("window" if x == -5 else "wall", x, T, z, 0.0, 0)
	for z: int in [-7, -5, -3]: for x: int in [-8, -2]: P("window" if z == -5 else "wall", x, T, z, H, 0)
	for x: int in [-7, -5, -3]: for z: int in [-8, -2]: push(x, T, z, 2)
	for z: int in [-7, -5, -3]: for x: int in [-8, -2]: push(x, T, z, 2)
	roof_x("roofT", -8, -2, -8, -2, T + W)
	for x: int in [-8, -2]:
		P("wall", x, T + W, -5, H, 2)
		for s: int in [-1, 1]: P("gable", x, T + W, -5 + 2 * s, -H * s)
	# the walk
	for z: int in [-1, 1, 3, 5, 7]: P("floor", -7, W, z)
	for x: int in [-5, -3, -1, 5]: P("floor", x, W, 7)
	for z: int in [-7, -5, -3, -1, 1, 3]: P("floor", 9, W, z)
	for x: int in [-1, 1, 3, 5, 7]: P("floor", x, W, -7)
	posts([[-6, 0], [-6, 2], [-6, 4], [-6, 6], [-4, 6], [-2, 6], [0, -6], [2, -6], [4, -6], [8, 0], [8, 2]])
	for z: int in [1, 3, 5]: P("beam", -6, W, z, H)
	for x: int in [-5, -3, -1]: P("beam", x, W, 6)
	for x: int in [-1, 1, 3]: P("beam", x, W, -6)
	for z: int in [-1, 1, 3, 5, 7]: P("stoneW", -8, W, z, H, 3)
	for x in range(-1, 10, 2): P("stoneW", x, W, -8, 0.0, 3)
	for z in range(-7, 4, 2): P("stoneW", 10, W, z, H, 3)
	for x: int in [-7, -5, -3, -1, 5]: P("stoneW", x, W, 8, 0.0, 3)
	for x: int in [-5, -3, -1]: P("rail", x, W, 6, 0.0, 1)
	P("rail", -6, W, 5, H, 1)
	P("stair", -4.8, 0, 3, H)
	# over the gate
	floors("floor", 0, 4, 4, 8, W)
	floors("floor", 0, 4, 4, 8, W * 2)
	posts([[0, 4], [4, 4]])
	for x: int in [1, 3]:
		P("beam", x, W, 4)
		P("daub", x, W, 4, 0.0, 0)
		for z: int in [4, 8]: P("window", x, W * 2, z, 0.0, 0)
	for z: int in [5, 7]: for x: int in [0, 4]: P("daub", x, W * 2, z, H, 0)
	for x: int in [1, 3]: push(x, W * 2, 8, 2)
	for z: int in [5, 7]: for x: int in [0, 4]: push(x, W * 2, z, 1)
	roof_z("roofT", 0, 4, 4, 8, W * 3)
	for z: int in [4, 8]: gables("gable", 2, W * 3, z)
	# the tower's top
	floors("floor", 6, 10, 4, 8, W)
	floors("floor", 6, 10, 4, 8, W * 2)
	for x: int in [7, 9]: for z: int in [4, 8]: P("stoneW", x, W * 2, z, 0.0, 3)
	for z: int in [5, 7]: for x: int in [6, 10]: P("stoneW", x, W * 2, z, H, 3)
	# the hall that leans on the wall
	floors("floor", 4, 8, -6, 0)
	for z: int in [-5, -3, -1]: P("daub" if z != -3 else "door", 4, 0, z, H, 0)
	for x: int in [5, 7]:
		P("window" if x == 5 else "daub", x, 0, 0, 0.0, 0)
		P("daub", x, 0, -6, 0.0, 0)
	for z: int in [-5, -3, -1]: P("daub", 8, 0, z, H, 0)
	roof_z("roof", 4, 8, -6, 0, W)
	for z: int in [-6, 0]: gables("gable", 6, W, z)
	P("bannerA", -1, 1.75, 8)
	P("bannerB", 5, 1.75, 8)
	for x: int in [-3, -7]: P("hung", x, 1.75, 8, 0.0, 0)
	P("bannerB", -3, W * 2 + 1.5, -2)
	P("bannerB", -7, W * 2 + 1.5, -2)
	P("bannerA", -2, W * 2 + 1.5, -3, H)
	P("bannerA", -2, W * 2 + 1.5, -7, H)
	# before the gate
	for s: int in [-1, 1]:
		for z: int in [10, 12]: P("stoneW", 2 + 3 * s, ground(2 + 3 * s, z) - 0.05, z, H)
		P("lampP", 2 + 3 * s, ground(2 + 3 * s, 13.6), 13.6, H * -s)
		P("torch", 2 + 2.4 * s, ground(2 + 2.4 * s, 8.8), 8.8)
	# herbs under the sunny wall
	path("earth", 1.6, [[-7, 10], [-1.6, 10]])
	P("herbs", -6.4, ground(-6.4, 10.2), 10.2)
	P("bedA", -3.9, ground(-3.9, 10.2), 10.2)
	P("rose", -1.8, ground(-1.8, 10.1), 10.1)
	for x: int in [-7, -5, -3, -1]: P("wattle", x, ground(x, 11.6) - 0.35, 11.6)
	P("wattle", -8, ground(-8, 10.6) - 0.35, 10.6, H)
	P("seat", -8.6, ground(-8.6, 5), 5.0, H)
	# the yard
	P("hearth", -1.0, ground(-1, 0.4), 0.4)
	P("seat", -2.6, ground(-2.6, 0.4), 0.4, H)
	P("seat", -1.0, ground(-1, -1.2), -1.2)
	P("butch", 1.2, ground(1.2, -3.6), -3.6)
	P("anvil", 3.0, ground(3, -5.2), -5.0)
	P("bench", 1.0, ground(1, -6.6), -6.8)
	for q: Array in [[-7.2, 1.0], [-7.3, 1.9], [-6.6, 1.4], [5.0, 6.9], [5.2, 5.9]]: P("barrel", q[0], ground(q[0], q[1]), q[1], q[0])
	P("chest", -7.2, ground(-7.2, 6.8), 6.9, 0.2)
	for x: int in [-1, -3]: P("stackA", x, ground(x, 7.4), 7.38, PI)
	P("woodbine", 4, 0, -5, -H)
	P("benchB", 5.0, ground(5, 0.7), 0.72)
	P("lampW", 6, 1.8, 0)
	P("poleA", 5.4, ground(5.4, 14.6), 14.6)
	P("poleB", -1.4, ground(-1.4, 14.6), 14.6, PI)
	# in the hall, in the keep
	P("hearth", 6.0, 0, -3.0)
	P("elmTable", 6.9, 0, -3.0, H)
	P("elmBench", 7.5, 0, -3.0, H)
	P("bed", 6.9, 0, -5.4)
	P("bed", 5.0, 0, -5.2, H)
	P("chest", 7.4, 0, -0.6, PI)
	P("copperLamp", 5.0, 1.9, -5.92, 0.0)
	for q: Array in [[-7.4, -7.4], [-6.6, -7.4], [-7.4, -6.6]]: P("barrel", q[0], 0, q[1], q[0])
	P("chest", -7.4, 0, -3.0, H)
	P("table", -5.0, W, -7.3)
	P("bed", -2.7, W, -7.0, H)
	P("chest", -5.0, W, -2.6, PI)
	P("elmTable", -5.0, W * 2, -5.0)
	P("elmBench", -5.0, W * 2, -5.7)
	P("elmBench", -5.0, W * 2, -4.3)
	P("copperLamp", -5.0, W * 2 + 1.9, -7.7, 0.0)
	P("bearRug", -4.4, T, -4.6, H)
	P("highS", -2.5, T, -5.0, -H)
	P("chest", -3.0, W * 3, -2.5, PI)
	P("bed", -5.4, W * 3, -7.4)
	P("bedC", -5.2, T, -7.7)
	P("chest", -3.0, T, -2.4, PI)
	eyes = {"a": [Vector3(-8, 1.7, 25), Vector3(0.3, 5.6, 0)], "b": [Vector3(21, 1.7, 17), Vector3(1.0, 5.2, 0)], "c": [Vector3(17, 121, 21), Vector3(0.4, 4.6, 0)], "d": [Vector3(4.6, 101.7, 3.0), Vector3(-4, 3.2, -2)], "e": [Vector3(5, 1.7, 26), Vector3(-0.2, 5.8, 0)]}
	man = Vector3(2.4, 0, 12)
	walk = [Vector3(1, 0, 11), Vector3(1, 0, 6), Vector3(0.6, 0, 3), Vector3(-2.4, 0, 3), Vector3(-4.8, 1.4, 3), Vector3(-7, W, 3), Vector3(-7, W, 0), Vector3(-6.8, W, -3), Vector3(-5, W, -3.2), Vector3(-5, W, -6.4), Vector3(-7, W, -7), Vector3(-7, W + 1.4, -5.2), Vector3(-7, W * 2, -3), Vector3(-3, W * 2, -3), Vector3(-3, W * 2 + 1.4, -4.8), Vector3(-3, W * 3, -7), Vector3(-7, W * 3, -7), Vector3(-7, W * 3 + 1.4, -5.2), Vector3(-7, T, -3), Vector3(-4, T, -3.2)]

## 10. A cottage of one room for one who stays at home: clay under a turf roof, its end by the hearth of stone, a sleeping loft over the bed; a kitchen of logs grown on at the back, a lean-to for tools at the end, a window that stands out;
## a garden before it with a low fence of wattle, flagstones, beds, a table in the sun.
func _cottage() -> void:
	flat(0.0, 10.0, 0.2)
	var g := -0.2
	path("earth", 1.7, [[-4.6, 3], [6.4, 3], [6.4, -2.6], [2, -3.4]])
	path("earth", 1.4, [[-4.8, 3], [-4.8, -4], [2, -5]])
	path("earth", 1.0, [[1, 3], [1, 9], [1.4, 14], [3, 24]])
	path("earth", 1.6, [[-5.4, 5.4], [-2.4, 5.4], [-2.4, 7.4], [-5.4, 7.4]])
	for z: int in [-1, 1]: P("found", -3, 0, z)
	floors("floor", -2, 4, -2, 2)
	for x: int in [-3, -1]: P("floor", x, 0, -3)
	for z: int in [-1, 1]: P("stoneT", -4, 0, z, H)
	P("daub", -3, 0, 2, 0.0, 1)
	P("window", -1, 0, 2, 0.0, 1)
	P("door", 1, 0, 2, 0.0, 1)
	P("daub", 3, 0, 2, 0.0, 0)
	P("daub", -3, 0, -2, 0.0, 0)
	P("door", -1, 0, -2, 0.0, 0, 1)      # turned with the wheel: its leaf swings clear of the stair
	P("daub", 1, 0, -2, 0.0, 1)
	P("daub", 3, 0, -2, 0.0, 0)
	P("daub", 4, 0, -1, H, 1)
	P("window", 4, 0, 1, H, 1)
	for x: int in [-3, -1, 1, 3]:
		P("roofT", x, W, 1, 0.0)
		P("roofT", x, W, -1, PI)
	for x: int in [-4, 4]: gables("gable", x, W, 0, false)
	# the kitchen at the back, the lean-to at the end
	for x: int in [-3, -1]: P("roofL", x, W - 1, -3, PI)
	for x: int in [-3, -1]: P("logs", x, 0, -4)
	P("logs", -4, 0, -3, H)
	P("logs", 0, 0, -3, H)
	for z: int in [-1, 1]: P("roofL", 5, W - 1, z, H)
	for z: int in [-2, 0, 2]: P("postS", 6, 0.08, z)
	for z: int in [-1, 1]: P("beam", 6, W - 1, z, H)
	P("half", 5, g, -2)
	push(-1, 0, 2, 2)
	P("hood", 1, 0, 2, 0.0, 2)
	P("woodbine", 3, 0, 2)
	P("wreath", -3, 1.95, 2)
	P("boxA", 4, 0, 1, H)
	P("hung", 4, 1.4, -1, H, 2)
	# the loft
	for z: int in [-1, 1]: P("floor", 3, W, z)
	for z: int in [-1, 1]: P("beam", 2, W, z, H)
	P("stair", 0.8, 0, -1.4, -H)
	# within
	P("hearth", -3.0, 0, 0.0, H)
	P("bed", 3.2, 0, -1.35)
	P("bearRug", -0.4, 0, 0.2, H)
	P("table", -2.9, 0, 1.55)
	P("seat", -2.9, 0, 0.95)
	P("loom", 2.9, 0, 1.6, PI)
	P("chest", 1.9, 0, -0.4, 0.0)
	P("copperLamp", 2.0, 1.9, 1.92, PI)
	P("copperLamp", -2.0, 1.9, -1.92, 0.0)
	P("bed", 3.0, W, -0.6)
	P("rug", 2.8, W, 0.5)
	P("barrel", -3.5, 0, -3.5)
	P("barrel", -2.8, 0, -3.55, 1.0)
	P("table", -1.0, 0, -3.5)
	# out of doors
	P("found", 1, -0.12, 3)
	P("benchB", -3.0, ground(-3.0, 2.7), 2.72)
	P("tubA", -0.1, ground(-0.1, 3.3), 3.3)
	P("tubB", 2.1, ground(2.1, 2.7), 2.7)
	P("casks", 5.1, ground(5.1, -1.2), -1.3)
	P("bench", 5.2, ground(5.2, 0.8), 0.8, H)
	for z: int in [-1, 1]: P("stackA", -4.62, g, z, -H)
	P("wash", -6.4, ground(-6.4, 0.2), 0.2, H + 0.1)
	var low := g - 0.35
	for x in range(-6, 9, 2): if x != 0 and x != 2: P("wattle", x, low, 9)
	for z: int in [8, 6, 4]: for s: int in [-1, 1]: P("wattle", 1 + 8 * s, low, z, H)
	P("wattle", -6, low, 3)
	P("wattle", 8, low, 3)
	# flowers wherever there is room for them
	P("rose", -0.9, ground(-0.9, 9.8), 9.8)
	P("rose", 2.9, ground(2.9, 9.8), 9.8, 2.0)
	P("rose", 4.9, ground(4.9, 3.4), 3.4, 1.0)
	P("bedA", -4.6, ground(-4.6, 4.4), 4.4)
	P("herbs", -4.6, ground(-4.6, 6.1), 6.1)
	P("bedA", -4.6, ground(-4.6, 7.8), 7.8)
	for q: Array in [[-0.9, 5.0], [-1.1, 7.2], [2.9, 4.9], [3.9, 7.9], [7.4, 7.9], [6.9, 3.9]]: P("patch", q[0], ground(q[0], q[1]), q[1], q[0])
	P("skeps", 8.0, ground(8.0, 5.9), 5.9, -H)
	P("elmTable", 5.6, ground(5.6, 6), 6.2, H)
	P("elmBench", 4.9, ground(4.9, 6), 6.2, H)
	P("elmBench", 6.3, ground(6.3, 6), 6.2, H)
	P("lampP", 2.5, ground(2.5, 8.3), 8.3, -H)
	P("lampP", -5.4, ground(-5.4, 2.4), 2.4, 0.6)
	eyes = {"a": [Vector3(8.2, 1.7, 12.6), Vector3(0.6, 1.7, 1)], "b": [Vector3(-11, 1.7, 8.0), Vector3(-0.6, 1.9, 0.4)], "c": [Vector3(9, 109, 13), Vector3(0.4, 0.3, 1.6)], "d": [Vector3(3.6, 101.65, 0.9), Vector3(-2.8, 1.0, -0.4)], "e": [Vector3(-4.6, 1.7, 12.6), Vector3(0.7, 1.7, 1)]}
	man = Vector3(1.0, 0, 4.9)
	walk = [Vector3(1, 0, 12), Vector3(1, 0, 5), Vector3(1, 0, 1.2), Vector3(-1.0, 0, -0.6), Vector3(-1.0, 0, -2.8), Vector3(-1.0, 0, -1.4), Vector3(0.8, 1.4, -1.4), Vector3(2.6, W, -0.6)]

const S8 := 1.41421356      ## what a round tower's corner lies aside of the wall it stands on
const R8 := 1.0 + S8        ## from its middle to its sides, which are one wall wide

## The eight sides of a round tower, or what lies on them nearer its middle (r); other: at a side (0 to the south, then round by the east) another kind, [kind, look].
func _round(k: String, x: float, z: float, y: float, other := {}, v := -1, r := R8) -> void:
	for i in 8:
		var o: Array = other.get(i, [k, v])
		P(o[0], x + sin(TAU * i / 8.0) * r, y, z + cos(TAU * i / 8.0) * r, TAU * i / 8.0, o[1])

## 11. A castle on a hill's foot (Murdoch, 2026-12-31), as one builds it who has the stone: the wall on the flat with a gatehouse and two round towers, the yard behind it with a stable, a smithy and a well; one storey up the hill a terrace, on it the keep, four storeys,
## its hall as high as two of them, and a square tower; walks along every wall, a wooden gallery round the court. The lines of the wall follow the corners of the round towers, so they lie on no common grid: floors and walls are cut to what is left.
func _castle() -> void:
	flat(-4.0, -33.6, 0.12)
	var e := 10.0 + S8                 # the walls at the sides
	var b := 10.0 - S8 - 18.0          # the wall at the back
	var f := b + 8.0                   # the terrace's edge
	var m := 9.0 + S8                  # the middle of the round towers' floors
	path("earth", 3.2, [[-7, 5], [7, 5], [7, 1.5], [-7, 1.5]])
	path("earth", 1.7, [[-10, 6.5], [-10, 0]])
	path("earth", 1.7, [[10, 6.5], [10, 0]])
	path("gravel", 1.5, [[0, 2], [0, 14], [1.5, 20], [0, 30]])
	path("earth", 1.2, [[-6, 12.4], [6, 12.4]])
	# the round towers: the one to the west is higher and has a roof
	for s: int in [-1, 1]:
		var cx := s * (11.0 + S8)
		var i := 3 if s < 0 else 5      # the side to the yard
		for n in 3 if s < 0 else 2: _round("stoneT", cx, 11.0, W * n, {i: ["door", 0]} if n < 2 else {i: ["window", 0], (i + 2) % 8: ["window", 0], (i + 4) % 8: ["window", 0], (i + 6) % 8: ["window", 0]})
		for n in 3:
			for t: Array in [[0, 1], [-1, 1], [1, 1], [0, 0], [-1, 0], [1, 0], [0, -1], [-1, -1], [1, -1]]:      # from the wall that lies along it
				var x: int = t[0]
				var z: int = t[1]
				if n == 0 or x != 0 or z != 0: P("found" if n == 0 else "floor", cx + 2 * x, W * n, m + 2 * z)      # the way up is in the middle
		for n in 2: P("stair", cx, W * n, m + 0.2)
	_round("roof", -11.0 - S8, 11.0, W * 3, {}, -1, R8 - 1.0)
	_round("stoneW", 11.0 + S8, 11.0, W * 2, {}, 3)
	# the wall
	for s: int in [-1, 1]:
		for x: int in [9, 7, 5, 3]: P("stoneT", x * s, 0, 10)
		for i in 9: P("stoneT", e * s, 0, 9.0 - S8 - 2 * i, H)
	for x: int in [-9, -7, -5, -3, -1, 1, 3, 5, 7, 9, -11, 11]: P("stoneT", x, 0, b)
	# the gatehouse
	P("gate", 0, 0, 10, 0.0, 0)
	for x: int in [-2, 2]: for z: int in [7, 9]: P("stoneT", x, 0, z, H)
	for x: int in [-1, 1]: P("window", x, W, 10, 0.0, 2)
	for x: int in [-2, 2]: for z: int in [7, 9]: P("door" if z == 9 else "stoneT", x, W, z, H, 0 if z == 9 else -1)
	for x: int in [-1, 1]:
		P("beam", x, W, 6)
		P("daub", x, W, 6, 0.0, 0)
	for y: float in [W, W * 2]: floors("floor", -2, 2, 6, 10, y)
	room("wall", -2, 2, 6, 10, {Vector2i(-1, 10): ["window", 0], Vector2i(1, 10): ["window", 0], Vector2i(-2, 7): ["window", 0], Vector2i(2, 7): ["window", 0]}, W * 2, 0)
	for x: int in [-1, 1]: push(x, W * 2, 10, 2)
	for x: int in [-2, 2]: for z: int in [7, 9]: push(x, W * 2, z, 1)
	roof_z("roofT", -2, 2, 6, 10, W * 3)
	for z: int in [6, 10]: gables("gable", 0, W * 3, z)
	# the terrace, a cellar under it
	for x: int in [-9, -7, -5, -3, -1, 1, 3, 5, 7, 9, -11, 11]: P("door" if x == -5 else "stoneT", x, 0, f, 0.0, 0 if x == -5 else -1)
	# the wall round it, a storey higher
	for s: int in [-1, 1]:
		for z in 4: P("stoneT", e * s, W, f - 1 - 2 * z, H)
	for x: int in [-9, -7, -5, 5, -11]: P("stoneT", x, W, b)
	for x: float in [e - 3, e - 1]: P("stoneT", x, W, b)
	for x in range(-9, 10, 2): for z in 4: P("floor" if x in [-5, -7] and z < 2 else "found", x, W, f - 1 - 2 * z)      # boards over the cellar: a footing is stone all the way down
	for s: int in [-1, 1]: for z in 4: P("found", s * 11, W, f - 1 - 2 * z)
	for x: int in [-1, 1]: P("stair", x, 0, f + 1.2)
	# the square tower at its corner
	var q := e - 4.0
	for n in 3:
		for x: float in [q + 1, q + 3]:
			if n: P("stoneT" if n != 1 else "window", x, W * (n + 1), b, 0.0, -1 if n != 1 else 2)
			P("door" if n < 2 and x == q + 3 else "stoneT", x, W * (n + 1), b + 4)
		for z: float in [b + 1, b + 3]:
			P("door" if n == 1 and z == b + 1 else "stoneT", q, W * (n + 1), z, H)
			if n: P("window" if z == b + 1 else "stoneT", e, W * (n + 1), z, H, 2 if z == b + 1 else -1)
		_well(W * (n + 2), -1 if n % 2 == 0 else 1, q + 2, b + 2)
	for x: float in [q + 1, q + 3]: for z: float in [b, b + 4]: P("stoneW", x, W * 4, z, 0.0, 3)
	for z: float in [b + 1, b + 3]: for x: float in [q, e]: P("stoneW", x, W * 4, z, H, 3)
	P("stair", q + 0.5, W, b + 2.2)
	P("stair", q + 3.5, W * 2, b + 1.8, PI)
	P("stair", q + 0.5, W * 3, b + 2.2)
	# the keep: white, over everything
	for n in 4:
		var y := W * (n + 1)
		var k := "stoneT" if n < 3 else "wall"
		var v := 3 if n < 3 else 0
		for x: int in [-3, -1, 1, 3]:
			P("window" if n > 0 and absi(x) == 3 or n == 3 else k, x, y, b, 0.0, (2 if n < 3 else 0) if n > 0 and absi(x) == 3 or n == 3 else v)
			if n == 0 and absi(x) == 1: P("door", x, y, b + 6, 0.0, 0)
			elif n > 0 and (absi(x) == 1 or n == 3): P("window", x, y, b + 6, 0.0, 0)
			else: P(k, x, y, b + 6, 0.0, v)
		for x: int in [-4, 4]: for z in 3:
			if n == 1 and z == 0: P("door", x, y, b + 1, H, 0)
			elif n > 0 and z == 1: P("window", x, y, b + 3, H, 0)
			else: P(k, x, y, b + 1 + 2 * z, H, v)
	for x: int in [-3, -1, 1, 3]: for z in 3:
		if absi(x) == 3 and not (x == 3 and z > 0) or z == 0: P("floor", x, W * 2, b + 1 + 2 * z)      # the gallery in the hall
		if not (x == -3 and z == 1): P("floor", x, W * 3, b + 1 + 2 * z)
		if not (x == 3 and z == 1): P("floor", x, W * 4, b + 1 + 2 * z)
	P("stair", 3, W, b + 3.2)
	P("stair", -3, W * 2, b + 2.8, PI)
	P("stair", 3, W * 3, b + 3.2)
	for x: int in [-3, -1, 1, 3]: for z: float in [b, b + 6]: push(x, W * 4, z, 2)
	for x: int in [-4, 4]: for z in 3: push(x, W * 4, b + 1 + 2 * z, 2)
	for x: int in [-3, -1, 1, 3]:
		for s: int in [-1, 1]: P("roof", x, W * 5, b + 3 + 2 * s, 0.0 if s > 0 else PI)
		P("roof", x, W * 5 + 2, b + 3)
	for x: int in [-4, 4]:
		P("wall", x, W * 5, b + 3, H, 2)
		for s: int in [-1, 1]: P("gable", x, W * 5, b + 3 + 2 * s, -H * s)
	# the walks
	for s: int in [-1, 1]:
		for x: int in [3, 5, 7, 9]: P("floor", x * s, W, 9)
		for z: int in [9, 7, 5, 3, 1, -1]: P("floor", (e - 1) * s, W, z)
		for x: int in [3, 5, 7, 9]: P("stoneW", x * s, W, 10, 0.0, 3)
		for i in 5: P("stoneW", e * s, W, 9.0 - S8 - 2 * i, H, 3)
	P("stair", 7, 0, 6.8, PI)
	# the wooden gallery round the court, from the keep to the square tower the other way
	for z in 4: P("floor", 1 - e, W * 2, f - 1 - 2 * z)
	for x: int in [-5, -7, -9]: P("floor", x, W * 2, b + 1)
	for z in 2: P("floor", e - 1, W * 2, f - 1 - 2 * z)
	for x: int in [5, 7]: P("floor", x, W * 2, b + 1)
	for z in 4: P("stoneW", -e, W * 2, f - 1 - 2 * z, H, 3)
	for z in 2: P("stoneW", e, W * 2, f - 1 - 2 * z, H, 3)
	for x: int in [-11, -9, -7, -5, 5, 7]: P("stoneW", x, W * 2, b, 0.0, 3)
	for s: int in [-1, 1]: P("stair", (e - 0.6) * s, W, f + 1.2)
	# what bears them, and what one leans on
	var g := -0.12
	for s: int in [-1, 1]:
		for x: int in [6, 8]: P("post", x * s, g, 8)
		for x: int in [5, 7]: P("beam", x * s, W, 8)
		for z: int in [6, 4, 2, 0]: P("post", (e - 2) * s, g, z)
		for z: int in [5, 3, 1]: P("beam", (e - 2) * s, W, z, H)
	P("post", 2 - e, W, f - 2)
	for z in 3: P("beam", 2 - e, W * 2, f - 1 - 2 * z, H)
	P("post", 2 - e, W, b + 2)
	P("post", -6, W, b + 2)
	P("post", e - 2, W, f - 2)
	P("beam", e - 2, W * 2, f - 1, H)
	for z in 3: P("rail", 2 - e, W * 2, f - 1 - 2 * z, H, 1)
	for x: int in [-5, -7]: P("rail", x, W * 2, b + 2, 0.0, 1)
	P("rail", 5, W * 2, b + 2, 0.0, 1)
	for z in 2: P("rail", e - 2, W * 2, f - 1 - 2 * z, H, 1)
	for x: int in [3, 5, 7]: for s: int in [-1, 1]: P("rail", x * s, W, f, 0.0, 1)
	for x: int in [-1, 1]: P("rail", x, W * 2, b + 2, 0.0, 0)
	for z in 2: P("rail", -2, W * 2, b + 3 + 2 * z, H, 0)
	# the stable to the west, the smithy to the east, both under the walk and a low roof grown on
	for s: int in [-1, 1]:
		for z: int in [1, 3, 5]: P("roofL", (e - 3) * s, W - 1, z, -H * s)
		for z: int in [0, 2, 4, 6]: P("post", (e - 4) * s, g, z)
		for z: int in [1, 3, 5]: P("beam", (e - 4) * s, W - 1, z, H)
	for z: int in [2, 4]: for x: float in [1 - e, 3 - e]: P("wattle", x, g, z)
	for z: int in [1, 5]: P("fence", 4 - e, g, z, H)
	for z: int in [1, 3, 5]: P("mat", 1.2 - e, g, z, 0.3 * z)
	P("sacks", 0.8 - e, g, 7.1, H)
	P("toolsW", -e, 1.75, 3, H)
	P("barrel", 3.4 - e, g, 6.7)
	P("smithHearth", e - 0.95, g, 3.0, -H)
	P("anvil", e - 2.5, g, 3.2, 0.5)
	P("bench", e - 0.75, g, 5.4, -H)
	P("barrel", e - 2.6, g, 5.2)
	P("stackA", e - 0.62, g, 1.0, -H)
	P("seat", e - 3.2, g, 1.1, H)
	# the well
	for s: int in [-1, 1]:
		P("stoneW", -3.4, g, 3 + s)
		P("stoneW", -3.4 + s, g, 3, H)
		P("post", -3.4 + s, g, 3)
		P("beam", -3.4 + s, g + W, 3, H)
	P("beam", -3.4, g + W, 3)
	for s: int in [0, 1]: P("roofL", -3.4, g + W, 3, PI * s)
	P("casks", -4.9, g, 3.2, -H)
	# before the gate
	for s: int in [-1, 1]:
		P("bannerA" if s < 0 else "bannerB", 3 * s, 1.75, 10)
		P("lampP", 2.6 * s, ground(2.6 * s, 12.6), 12.6, H * -s)
		P("poleB" if s < 0 else "poleA", 6.4 * s, ground(6.4 * s, 13.4), 13.4)
		P("rose", 5.0 * s, ground(5.0 * s, 10.9), 10.9, 0.4 * s)
		P("juniper", 8.6 * s, ground(8.6 * s, 11.0), 11.0)
	P("hops", -7, 0, 10)
	P("woodbine", 7, 0, 10)
	# the yard
	for x: int in [-9, 3]: P("woodbine" if x < 0 else "hops", x, 0, f)
	P("rose", 6.4, ground(6.4, f + 0.9), f + 0.9)
	P("benchB", 9.0, g, f + 0.72, 0.0)
	P("lampW", -3.9, 1.75, f)
	P("herbs", 4.6, ground(4.6, 0.6), 0.6)
	P("torch", 2.6, ground(2.6, 5.4), 5.4)
	# the terrace
	P("hood", 1, W, b + 6, 0.0, 1)
	P("hood", -1, W, b + 6, 0.0, 1)
	for s: int in [-1, 1]:
		P("bannerA" if s < 0 else "bannerB", 3 * s, W + 1.55, b + 6)
		P("tubA" if s < 0 else "tubB", 2.5 * s, W, b + 6.6)
		P("lampW", 2.2 * s, W + 1.75, b + 6)
	P("benchW", -7, W, b + 0.72, 0.0)
	P("stackA", -9, W, b + 0.62, 0.0)
	P("skeps", -5.4, W, f - 1.2, 0.0)
	P("table", -7.0, W, b + 4.4)
	P("seat", -7.0, W, b + 3.5)
	P("seat", -7.0, W, b + 5.3)
	P("tubA", 4.8, W, b + 1.0)
	P("casks", 6.3, W, b + 0.8)
	# the hall
	P("hearth", 0.0, W, b + 3.4)
	P("highS", 0.0, W, b + 0.75)
	P("elmTable", -2.2, W, b + 3.4, H)
	P("elmBench", -2.9, W, b + 3.4, H)
	P("elmBench", -1.5, W, b + 3.4, H)
	P("weave", 0.0, W + 2.1, b)
	P("bannerA", -2.6, W + 1.6, b)
	P("bannerB", 2.6, W + 1.6, b)
	P("clothB", -4, W + 1.75, b + 3, H)
	P("bearRug", 0.0, W, b + 1.9)
	P("barrel", 3.4, W, b + 0.6)
	for s: int in [-1, 1]: P("lampW", 1.6 * s, W + 1.75, b)
	P("bench", -2.6, W * 2, b + 0.75)
	# over the hall
	P("bedC", 2.6, W * 3, b + 1.4)
	P("chest", 1.2, W * 3, b + 0.5)
	P("elmTable", 0.6, W * 3, b + 4.6)
	P("elmBench", 0.6, W * 3, b + 3.9)
	P("rug", 0.4, W * 3, b + 2.4)
	P("loom", -1.0, W * 3, b + 0.6)
	for x: int in [-3, -1]: P("bed", x, W * 4, b + 1.1)
	P("chest", 0.6, W * 4, b + 0.5)
	P("table", -2.0, W * 4, b + 4.4)
	P("seat", -2.0, W * 4, b + 3.5)
	# in the towers and over the gate
	for s: int in [-1, 1]:
		P("casks", (11.0 + S8) * s, 0, m + 2.3, PI)
		P("bed", (11.0 + S8) * s, W, m + 1.9, H)
		P("lampO", (11.0 + S8) * s, W * 2, m - 1.0)
	P("table", -11.0 - S8, W * 2, m + 2.0)
	P("seat", -9.9 - S8, W * 2, m + 2.0)
	P("torch", 13.1 + S8, W * 2, 11.0)
	P("sacks", q + 3.0, W, b + 0.8)
	P("torch", q + 3.2, W * 4, b + 0.8)
	P("rackW", 2, W + 1.75, 7, -H)
	P("seat", 0.0, W, 6.6)
	P("bed", -1.2, W * 2, 7.4)
	P("chest", 1.4, W * 2, 6.7, -H)
	P("lampO", 1.0, W * 2, 7.0)
	# a light in every storey, for its windows
	P("torch", 1.4, W * 2, 9.2)
	P("torch", -13.1 - S8, W * 2, 11.0)
	P("lampO", -1.0, W * 4, b + 3.0)
	P("torch", 3.2, W * 4, b + 5.2)
	eyes = {"a": [Vector3(-8.5, 1.7, 24.5), Vector3(0.6, 5.6, 0)], "b": [Vector3(24, 1.7, 17), Vector3(1.0, 5.4, -1)], "c": [Vector3(15, 119, 21), Vector3(-0.4, 3.0, -1)], "d": [Vector3(8.6, W + 101.8, 4.5), Vector3(-5, 2.2, -3)], "e": [Vector3(5, 1.7, 26), Vector3(-0.2, 6.0, 0)],
		"f": [Vector3(8.6, W + 101.8, 4.5), Vector3(-5, 2.2, -3)]}
	man = Vector3(0.6, 0, 16)
	walk = [Vector3(0.8, 0, 14), Vector3(0.8, 0, 8), Vector3(0.8, 0, 4), Vector3(-5, 0, 0.6), Vector3(-5, 0, -3.4), Vector3(-5, 0, 0.6), Vector3(1, 0, 1.6), Vector3(1, W, -2.2), Vector3(1, W, -4.6), Vector3(3, W, -4.6), Vector3(3, W * 2, -8.2),
		# by the gallery to the square tower, up to its top and down on the other side
		Vector3(5, W * 2, b + 1), Vector3(8.4, W * 2, b + 1), Vector3(9.2, W * 2, b + 0.8), Vector3(q + 3.5, W * 2, b + 0.5), Vector3(q + 3.5, W * 3, b + 3.4), Vector3(q + 2, W * 3, b + 3.4), Vector3(q + 0.5, W * 3, b + 3.6), Vector3(q + 0.5, W * 4, b + 0.6), Vector3(q + 0.5, W * 3, b + 3.6),
		Vector3(q + 2, W * 3, b + 3.4), Vector3(q + 3.5, W * 3, b + 3.4), Vector3(q + 3.5, W * 2, b + 0.5), Vector3(q + 2.2, W * 2, b + 1.6), Vector3(q + 2.6, W * 2, b + 3.4), Vector3(e - 1, W * 2, b + 4.8), Vector3(e - 0.6, W * 2, f - 0.5), Vector3(e - 0.6, W, f + 2.9),
		# round on the walls, up in either tower and down
		Vector3(e - 1, W, 5), Vector3(10.3, W, 8.9), Vector3(11.4, W, 9.6), Vector3(10.75, W, 10.8), Vector3(11.3, W, 12.6), Vector3(12.41, W, 12.6), Vector3(12.41, W * 2, 8.98), Vector3(14.0, W * 2, 10.6), Vector3(12.41, W * 2, 8.98),
		Vector3(12.41, W, 12.6), Vector3(11.3, W, 12.6), Vector3(10.75, W, 10.8), Vector3(11.4, W, 9.6), Vector3(10.3, W, 8.9), Vector3(5, W, 9), Vector3(0, W, 9), Vector3(-5, W, 9), Vector3(-10.3, W, 8.9),
		Vector3(-11.4, W, 9.6), Vector3(-10.75, W, 10.8), Vector3(-11.3, W, 12.6), Vector3(-12.41, W, 12.6), Vector3(-12.41, W * 2, 8.98),
		Vector3(-12.41, W, 12.6), Vector3(-11.3, W, 12.6), Vector3(-10.75, W, 10.8), Vector3(-11.4, W, 9.6), Vector3(-10.3, W, 8.9), Vector3(2 - e, W, 3), Vector3(2.2 - e, W, 0.5), Vector3(1.6 - e, W, f - 1.0),
		Vector3(-2, W, f - 1.0), Vector3(-1, W, b + 5), Vector3(0.6, W, b + 5), Vector3(3, W, b + 4.8), Vector3(3, W * 2, b + 1.2),
		# up in the keep
		Vector3(-3, W * 2, b + 1), Vector3(-3, W * 3, b + 4.4), Vector3(-1, W * 3, b + 5.4), Vector3(3, W * 3, b + 5), Vector3(3, W * 4, b + 1.4), Vector3(1, W * 4, b + 3)]
