extends "res://tests/tries_plans.gd"
## Is there a way out for the smoke of a fire wherever he sets one (flues.gd; Robin, 2026-12-31: "This can maybe get complicated with building several floors or things are in the way tho, so you need to test solutions for this thourougly").
##   T=170 L=900 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=flue_test part=each only=two,keep3 most=160
## part=each: a fire at every half metre of every floor of a house, of each kind: has it a way out, does that cut anything it must not, is there room to go round it, does its collar lie on the roof, does nothing of it hang in the air.
## order: the same house laid in other orders and taken down piece by piece. later: what is set in its way afterwards. saved: written and opened. shared: two fires near each other. walls: against every kind of wall under every kind of roof. free: laid freely, anywhere and turned anyhow.
## people: is it dry over the fire, is he stopped by the flue upstairs, does he get round it. hand: the four fires laid by the real keys, held and freely. drag: what a fire in his hand costs as it is moved. why: one place looked into (at=x,y,z,a).

const HOUSES := ["cot", "turf", "low", "hall8", "loose", "high", "two", "keep3", "stairs", "loft", "cross", "tower", "slope", "long", "farm", "cottage", "smithy", "keep", "castle"]

var wrong := 0
var said := {}

func ok(yes: bool, what: String) -> void: if not want(yes, what): wrong += 1

func play() -> void:
	main.building(false)
	for part: String in str(main.args.get("part", "each,order,later,saved,shared")).split(","):
		say("== " + part)
		Build.clear()
		await call("_t_" + part)
	Build.clear()
	say("%d not so" % wrong)

# ---------------------------------------------------------------- houses of our own, beside the ten

func _cot() -> void:
	flat()
	floors("floor", -2, 2, -4, 4)
	room("wall", -2, 2, -4, 4, {Vector2i(0 + 1, 4): "door", Vector2i(-2, 1): "window"})
	roof_z("roof", -2, 2, -4, 4, W)

func _turf() -> void:
	flat()
	floors("floor", -4, 4, -4, 4)
	room("logs", -4, 4, -4, 4, {Vector2i(1, 4): "door", Vector2i(-4, 1): "window"})
	roof_z("roofT", -4, 4, -4, 4, W)

func _low() -> void:
	flat()
	floors("floor", -4, 4, -4, 4)
	room("daub", -4, 4, -4, 4, {Vector2i(1, 4): "door", Vector2i(-4, 1): "window"})
	roof_z("roofL", -4, 4, -4, 4, W)

## As Robin's: eight wide, open to a steep roof.
func _hall8() -> void:
	flat()
	floors("floor", -4, 4, -5, 5)
	room("wall", -4, 4, -5, 5, {Vector2i(1, 5): "door", Vector2i(-4, 2): "window", Vector2i(-1, -5): "window"})
	roof_z("roof", -4, 4, -5, 5, W)

## The same under a roof laid freely: a hand's breadth or three between the pieces of a row, one a little higher than the next, one row a little askew to the other's joints. It is one roof (eaves.gd, 2026-12-31).
func _loose() -> void:
	flat()
	floors("floor", -4, 4, -5, 5)
	room("wall", -4, 4, -5, 5, {Vector2i(1, 5): "door", Vector2i(-4, 2): "window"})
	var z := [[-4.0, -1.75, 0.45, 2.35, 4.2], [-3.95, -1.9, 0.0, 2.3, 4.2]]
	for i in 2: for s: int in [-1, 1]: for n in 5: P("roof", s * (3 - i * 2), W + i * 2.0 + 0.05 * ((n + i) % 2), z[i if s > 0 else 1 - i][n], H * s)

func _high() -> void:
	flat()
	floors("floor", -4, 4, -6, 6)
	for y: float in [0.0, W]: room("wall", -4, 4, -6, 6, {Vector2i(1, 6): "door", Vector2i(-4, 3): "window"} if y == 0.0 else {Vector2i(4, 1): "window"}, y)
	roof_z("roof", -4, 4, -6, 6, W * 2)
	for z: int in [-2, 2]: for x: int in [-3, -1, 1, 3]: P("beam", x, W * 2, z)

func _two() -> void:
	flat()
	floors("floor", -3, 3, -4, 4)
	room("wall", -3, 3, -4, 4, {Vector2i(0, 4): "door", Vector2i(-3, 1): "window", Vector2i(3, -1): "window"})
	floors("floor", -3, 3, -4, 4, W)
	room("daub", -3, 3, -4, 4, {Vector2i(-3, 1): "window", Vector2i(0, -4): "window"}, W)
	roof_z("roof", -3, 3, -4, 4, W * 2)

func _keep3() -> void:
	flat()
	for i in 3:
		floors("floor", -4, 4, -4, 4, W * i)
		room("stoneT", -4, 4, -4, 4, {Vector2i(1, 4): "door"} if i == 0 else {Vector2i(-4, 1): "window", Vector2i(4, -1): "window", Vector2i(1, -4): "window"}, W * i)
	roof_z("roof", -4, 4, -4, 4, W * 3)

func _stairs() -> void:
	flat()
	floors("floor", -4, 4, -4, 4)
	room("wall", -4, 4, -4, 4, {Vector2i(1, 4): "door", Vector2i(-4, 1): "window"})
	P("stair", 0.5, 0, 0, 0.0)
	P("stair", -0.5, 0, 0, 0.0)
	floors("floor", -4, 4, -4, 4, W, [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)])
	room("wall", -4, 4, -4, 4, {Vector2i(-4, 1): "window"}, W)
	roof_z("roofL", -4, 4, -4, 4, W * 2)

# ---------------------------------------------------------------- a fire at every half metre

func _t_each() -> void:
	for name_: String in str(main.args.get("only", ",".join(HOUSES))).split(","):
		build(name_)
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		var no := lost
		rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)      # its own fires are in the way of ours
		stand_all()
		settled()
		for k: String in str(main.args.get("kinds", "hearth,hearthB,fireC,fireS")).split(","): every(name_, k)

func settled() -> void:
	Build._see_openings(true)
	Hearths.now()

## The chimneys alone, without the light in the windows, which takes its time.
func quick() -> void:
	Build._see_openings(true)
	for p in Build.parts: p.pop = -1.0
	Hearths._seen = -1
	Hearths.tick(1.0)
	while Hearths._rows: Hearths.tick(1.0)
	for p in Build.parts: p.pop = 1.0

## The floors one can set a fire on: every half metre, those with room for it.
func places(k: String) -> Array:
	var o := []
	var lo := Vector2(1e9, 1e9)
	var hi := -lo
	var levels := {}
	for p in Build.parts:
		if not p.K.fam in ["F", "f"]: continue
		lo = lo.min(Vector2(p.x, p.z) - Vector2.ONE)
		hi = hi.max(Vector2(p.x, p.z) + Vector2.ONE)
		levels[snappedf(p.y, 0.05)] = true
	for y: float in levels:
		var x := lo.x + 0.25
		while x < hi.x:
			var z := lo.y + 0.25
			while z < hi.y:
				if absf(Build.built(x, z, y + 0.1) - y) < 0.06: for a: float in ([0.0, H, PI, -H] if k in Hearths.WALLED else [0.0]):
					var p := Build.make(k, x, y, z, a)
					if _free(p): o.append(p)
				z += 0.5
			x += 0.5
	return o

## There is room for the thing itself: not in a wall, not on the stair. A fireplace stands with its back at a wall.
func _free(p: Build.Piece) -> bool:
	if Build.in_thing(p) != null: return false
	var h := p.K.box_half[0]
	var back := false
	for q in Build.near(p.x, p.z, 3.0):
		if q.K.fam in ["F", "f", "R", "r", "H", "V", "U"]: continue
		for i in 9: for y: float in [0.2, 1.4]:
			var w := p.X * Vector3(h.x * (i % 3 - 1), y, h.z * (i / 3 - 1))
			if Build._by(q, w, 0.02): return false
		if q.K.fam == "W" and Build._by(q, p.X * Vector3(0, 1.0, -h.z - 0.35), 0.05): back = true
	return back or not p.k in Hearths.WALLED

func every(name_: String, k: String) -> void:
	var L := places(k)
	var n := {"ridge": 0, "slope": 0, "flue": 0, "knee": 0, "shut": 0, "air": 0}
	var bad := {}
	var t := 0
	var most := 0
	var shut := {}
	for p: Build.Piece in L:
		var m := Hearths.mouth_of(p)
		if not p.k in Hearths.WALLED and (Hearths.ridge_over(m.at).size() or Hearths.point_over(m.at).size()):
			n.ridge += 1
			continue
		var t0 := Time.get_ticks_usec()
		var w := Flues.find(m)
		var us := Time.get_ticks_usec() - t0
		t += us
		most = maxi(most, us)
		match w.kind:
			Flues.AIR:
				n.air += 1
				if Build.ceiling(p.x, p.z, p.y + 0.3) < 1e8 and _deep(p.at): bad.get_or_add("it is in the open air, the roof is over it", []).append((p.at - O).snapped(Vector3.ONE * 0.01))
			Flues.SHUT:
				n.shut += 1
				var what := Why.name_of(Flues.whose(w).what)
				if not shut.has(what): shut[what] = []
				shut[what].append("%s%s" % [(p.at - O).snapped(Vector3.ONE * 0.01), " turned %.1f" % p.a if p.a else ""])
			_:
				n["slope" if w.mouth != Vector3.INF else "knee" if bent(w) else "flue"] += 1
				for f: String in amiss(w, p):
					if not bad.has(f): bad[f] = []
					bad[f].append("%s%s" % [(p.at - O).snapped(Vector3.ONE * 0.01), " turned %.1f" % p.a if p.a else ""])
	say("%s, %s: %d places: %s; %.1f ms each, %.1f at the most" % [name_, k, L.size(), n, t / 1000.0 / maxi(1, L.size() - n.ridge), most / 1000.0])
	for s: String in shut: say("   no way for %s: %d, as at %s" % [s, shut[s].size(), shut[s].slice(0, 4)])
	for f: String in bad:
		wrong += bad[f].size()
		say("!! %s: %d times, as at %s" % [f, bad[f].size(), bad[f].slice(0, 4)])

## Farther than a step from where the sky begins, on every side.
func _deep(at: Vector3) -> bool: return range(8).all(func(i: int) -> bool: return Build.ceiling(at.x + cos(i * PI / 4.0) * 1.7, at.z + sin(i * PI / 4.0) * 1.7, at.y + 0.3) < 1e8)

func bent(w: Flues.Way) -> bool:
	for i in w.legs.size() - 1: if Vector2(w.legs[i].x - w.legs[i + 1].x, w.legs[i].z - w.legs[i + 1].z).length() > 0.02: return true
	return false

# ---------------------------------------------------------------- is it right

## What is not as it should be with a way out, asked of the house itself and not of the code that found it.
func amiss(w: Flues.Way, p: Build.Piece, rooms := true) -> Array:
	var o := []
	if w.joins: return o
	var R := Build.near(p.x, p.z, 6.0).filter(func(q: Build.Piece) -> bool: return q != p and not q.K.fam in Flues.PASS and q.K.fam != "U" and not q.k in Build.FLAT)
	var tops := Build.near(p.x, p.z, 6.0).filter(func(q: Build.Piece) -> bool: return Hearths._tops(q))
	# through nothing but floors and roofs
	for i in w.legs.size() - 1:
		var a := w.legs[i]
		var b := w.legs[i + 1] + (Vector3(0, Flues.HEAD, 0) if i == w.legs.size() - 2 else Vector3.ZERO)
		var n := maxi(1, ceili((b.y - a.y) / 0.15))
		for j in n + 1:
			var c := a.lerp(b, float(j) / n)
			for q: Build.Piece in R: if Build._by(q, c, Flues.HALF - 0.05):
				var f := "it goes through %s" % Why.name_of(q)
				if not f in o: o.append(f)
	# never through a ridge
	var end := w.legs[-1]
	for r: Array in w.roofs:
		for q: Build.Piece in tops:
			var t := Hearths._top_of(q)
			var l: Vector3 = r[0] - t
			if absf(l.y) < 1.4 and absf(l.dot(q.X.basis.z)) < Flues.HALF + 0.06 and absf(l.dot(q.X.basis.x)) < q.K.dx + 0.1: o.append("it cuts the ridge")
	# not before a door, nor a window, nor on the stair
	for q: Build.Piece in R:
		for i in w.legs.size() - 1:
			for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
				var l := q.face().affine_inverse() * w.legs[i].lerp(w.legs[i + 1], t)
				if q.K.leaf and q.k != "gate" and absf(l.x) < 0.6 + Flues.HALF * 0.8 and l.y > 0.0 and l.y < 2.1 and absf(l.z) < 1.0: o.append("it stands before a door")
				if q.k == "window" and absf(l.x) < 0.5 + Flues.HALF * 0.8 and l.y > 1.0 and l.y < 1.9 and absf(l.z) < 0.7: o.append("it stands before a window")
				if q.K.fam == "S" and absf(l.x) < 0.5 + Flues.HALF * 0.8 and l.z > -1.2 and l.z < 1.2 and l.y > Treads.SLOPE * (1.2 - l.z) - 0.3 and l.y < Treads.SLOPE * (1.2 - l.z) + 1.9: o.append("it stands on the stair")
	# its collar lies on the straw, and its head clear of all
	for r: Array in w.roofs:
		var at: Vector3 = r[0]
		for i in 8:
			var d := Vector3(sin(i * TAU / 8.0), 0, cos(i * TAU / 8.0)) * 0.36
			var q: Vector3 = at + d
			var y: float = at.y + d.x * r[1].x + d.z * r[1].y
			var top := -1e9
			for s in Build.near(q.x, q.z, 3.0): if s.K.fam in ["R", "r", "H", "V"]:
				var h := y + 1.2 - Build.touch(s, Vector3(q.x, y + 1.2, q.z), Vector3.DOWN, 3.0) if s.K.cut == null else Flues._lies(s, q, 0.04)      # the straw as it is drawn; of what is cut the ray knows too little
				if h < -1e8: h = Flues._lies(s, q, 0.04)      # where it leans out past its edge
				if absf(h - y) < 1.0: top = maxf(top, h)
			if main.args.has("map"): say("collar %d: roof %.2f, it %.2f" % [i, top - O.y, y - O.y])
			if top - y < -0.2 or top - y > 0.7: o.append("its collar lies %.2f from the roof on side %d" % [y - top, i])      # under the straw of the ridge it may go, but not stand off the roof
	# nothing in the air: it begins under a floor or under the straw, or on the fireplace, and goes on without a gap
	if w.mouth == Vector3.INF and not w.m.built:
		var c := Build.ceiling(w.hood[2].x, w.hood[2].z, w.legs[0].y - 0.95)
		if c - w.legs[0].y > 0.45 and not Build.near(w.legs[0].x, w.legs[0].z, 2.5).any(func(q: Build.Piece) -> bool: return q.K.fam in ["W", "G"] and Build._by(q, w.legs[0], Flues.HALF + 0.35)): o.append("its hood hangs %.1f m under what is over it" % (c - w.legs[0].y))
	if Build.ceiling(end.x, end.z, end.y + 0.3) < 1e8: o.append("it ends in the house, under a roof")
	for f in w.floors: if absf(Build.built(f.x, f.z, f.y + 0.1) - f.y) > 0.1: o.append("a frame lies where there is no floor")
	for i in w.legs.size() - 1: if w.legs[i + 1].y < w.legs[i].y - 0.01: o.append("it goes down again")
	# its hood: over the fire, not in a wall, high enough to stand under
	if w.hood:
		if w.hood[0].y - p.y < 1.55: o.append("its hood hangs low")
		var X := Transform3D(Basis(Vector3.UP, w.m.a), w.hood[0])
		for i in 9:
			var c := X * Vector3(w.hood[1].x * (i % 3 - 1) * 0.96, 0.05, w.hood[1].y * (i / 3 - 1) * 0.96)
			for q: Build.Piece in R: if Build._by(q, c, 0.0): if not "its hood is in %s" % Why.name_of(q) in o: o.append("its hood is in %s" % Why.name_of(q))
	# one can go round it
	if rooms: for f in w.floors: if shuts(w, f): o.append("it shuts the way through a room")
	return o

## Whether a flue in a room cuts it in two: from the squares round it one comes to all the others without going far.
func shuts(w: Flues.Way, f: Vector3) -> bool:
	var S := 0.25
	var n := 17
	var go := PackedByteArray()
	var with := PackedByteArray()
	go.resize(n * n)
	with.resize(n * n)
	var R := Build.near(f.x, f.z, 4.0).filter(func(q: Build.Piece) -> bool: return not q.K.fam in ["F", "f", "R", "r", "H", "V", "U", "N"] and not q.K.leaf)
	for i in n * n:
		var c := f + Vector3((i % n - n / 2) * S, 0, (i / n - n / 2) * S)
		if absf(Build.built(c.x, c.z, f.y + 0.1) - f.y) > 0.1 or Build.ceiling(c.x, c.z, f.y) < f.y + 1.6: continue      # where he can stand
		var free := true
		for q: Build.Piece in R: if free and (Build._by(q, c + Vector3(0, 0.6, 0), 0.24) or Build._by(q, c + Vector3(0, 1.4, 0), 0.24)): free = false
		if not free: continue
		go[i] = 1
		var off := false
		for l in w.legs.size() - 1:
			var a := w.legs[l]
			var b := w.legs[l + 1]
			for y: float in [0.6, 1.4]: if a.y < f.y + y and b.y > f.y + y:
				var at := a.lerp(b, (f.y + y - a.y) / (b.y - a.y))
				off = off or Vector2(at.x - c.x, at.z - c.z).length() < Flues.HALF + 0.24
		if not off: with[i] = 1
	if main.args.has("map"):
		say("round %s: %d parts, %d with it" % [(f - O).snapped(Vector3.ONE * 0.01), _parts(go, n), _parts(with, n)])
		for j in n: say("   %02d " % j + "".join(range(n).map(func(i: int) -> String: return "." if with[j * n + i] else "o" if go[j * n + i] else "#")))
	return _parts(with, n) > _parts(go, n)

## Of how many parts a floor is: those of some size.
func _parts(c: PackedByteArray, n: int) -> int:
	var o := 0
	var on := c.duplicate()
	for i in n * n:
		if not on[i]: continue
		var go: Array[int] = [i]
		on[i] = 0
		var size := 0
		while go.size():
			var k: int = go.pop_back()
			size += 1
			for d: int in [-1, 1, -n, n]:
				var j := k + d
				if j < 0 or j >= n * n or absi(d) == 1 and j / n != k / n or not on[j]: continue
				on[j] = 0
				go.append(j)
		if size >= 16: o += 1      # a square metre: less than that is a nook behind it and nobody's way
	return o

# ---------------------------------------------------------------- in what order he builds

## Fires for a house: [kind, x, y, z, turned].
const FIRES := {"cot": [["hearth", 0.25, 0, -2.25, 0]], "hall8": [["hearth", -2.9, 0, 1.0, 0], ["hearthB", 1.0, 0, -2.0, 0]], "loose": [["hearth", -2.9, 0, -0.7, 0], ["fireC", 3.42, 0, 1.2, -H]], "two": [["hearth", 0.5, 0, -1.5, 0], ["fireC", 0.9, 2.8, 3.42, PI]],
	"keep3": [["fireS", -3.32, 0, -1.0, H], ["hearth", 1.5, 0, 0.5, 0], ["fireS", -3.32, 5.6, -1.0, H]], "stairs": [["hearth", -2.5, 0, -2.0, 0], ["fireC", 3.42, 0, 1.0, -H]], "cross": [["hearth", 1.0, 0, -5.0, 0], ["hearth", 0.0, 0, 2.0, 0]],
	"loft": [["hearth", 0.75, 0, -2.5, 0]], "turf": [["hearthB", -2.5, 0, -1.0, 0], ["hearthB", -2.5, 0, 0.6, 0]], "tower": [["hearth", 0.0, 0, -0.8, 0], ["hearth", 5.6, 0, 0.0, 0]]}

func fires_in(name_: String) -> Array[Row]:
	var o: Array[Row] = []
	for q: Array in FIRES[name_]:
		var r := Row.new()
		r.k = q[0]
		r.at = Vector3(q[1], q[2], q[3])
		r.a = q[4]
		o.append(r)
	return o

func his() -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k in Hearths.HOT)

## All that is seen of the ways out of a house's fires, to be compared.
func seen() -> Array:
	var o := []
	for p: Build.Piece in his():
		for i in p.trim.size():
			var X := p.X * (p.lean.more[i][1] as Transform3D)
			o.append("%s %s" % [(X.origin - O).snapped(Vector3.ONE * 0.001), (X.basis.y).snapped(Vector3.ONE * 0.001)])
		for w: Flues.Way in Flues.ways.get(p, []): o.append("%s legs %s hood %s" % [["air", "out", "shut"][w.kind], Array(w.legs).map(func(l: Vector3) -> Vector3: return (l - O).snapped(Vector3.ONE * 0.001)), w.hood.size()])
	o.sort()
	return o

## Those of the one that have none like it in the other: the same words, and no number a finger's breadth from the other's (a save rounds to the millimetre).
func missing(a: Array, b: Array) -> Array:
	var N := RegEx.create_from_string("-?\\d+\\.\\d+")
	var of := func(t: String) -> Array: return [N.sub(t, "#", true), N.search_all(t).map(func(m: RegExMatch) -> float: return float(m.get_string()))]
	var L := b.map(of)
	return a.filter(func(t: String) -> bool:
		var q: Array = of.call(t)
		for i in L.size(): if L[i][0] == q[0] and range(q[1].size()).all(func(j: int) -> bool: return absf(L[i][1][j] - q[1][j]) < 0.02):
			L.remove_at(i)
			return false
		return true)

## Of the fires as they stand: is all well with each one's way out.
func troubles(rooms := true) -> Array:
	var o := []
	for p: Build.Piece in his():
		var has := false
		for w: Flues.Way in Flues.ways.get(p, []):
			has = true
			if w.kind == Flues.SHUT: o.append("%s has no way out" % p.k)
			elif w.kind == Flues.OUT: for f: String in amiss(w, p, rooms): o.append("%s: %s" % [p.k, f])
		var with := Flues.ways.values().any(func(L: Array) -> bool: return L.any(func(w: Flues.Way) -> bool: return p in w.m.own)) or Hearths._holes.any(func(t: Vector3) -> bool: return Vector2(t.x - p.x, t.z - p.z).length() < 3.0)
		if not has and not with and Flues._first_over(p) < 1e8: o.append("%s has nothing over it" % p.k)
	return o

func _t_order() -> void:
	for name_: String in str(main.args.get("only", ",".join(FIRES.keys()))).split(","):
		build(name_)
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
		var house := rows.duplicate()
		var F := fires_in(name_)
		var was := []
		for how: String in ["the fires last", "the fires as soon as there is a floor", "from the far end, the fires in the middle of it"]:
			Build.clear()
			var L: Array[Row] = []
			L.assign(house)
			if how.begins_with("from"):
				var on := {}
				for i in L.size(): on[L[i]] = i
				L.sort_custom(func(a: Row, b: Row) -> bool: return a.at.y < b.at.y - 0.5 or absf(a.at.y - b.at.y) <= 0.5 and _rank(a) < _rank(b) or absf(a.at.y - b.at.y) <= 0.5 and _rank(a) == _rank(b) and on[a] > on[b])
			var at := L.size()
			if how != "the fires last": for i in L.size(): if L[i].k in ["floor", "found", "floorP", "floorE", "floorBig"] and F.any(func(f: Row) -> bool: return absf(L[i].at.y - f.at.y) < 0.2): at = i + 1
			rows = []
			for i in L.size() + 1:
				if i == at: rows.append_array(F)
				if i < L.size(): rows.append(L[i])
			lost = 0
			stand_all()
			quick()
			var now := seen()
			var f := troubles()
			ok(f.is_empty() and his().size() == F.size(), "%s, %s: %s" % [name_, how, f if f else "%d pieces, %d of the chimneys drawn" % [Build.parts.size(), his().reduce(func(n: int, p: Build.Piece) -> int: return n + p.trim.size(), 0)]])
			if was.is_empty(): was = now
			elif missing(now.filter(func(t: String) -> bool: return t.contains("legs")), was) or missing(was.filter(func(t: String) -> bool: return t.contains("legs")), now):      # (a hole in the ridge goes by the roof, which can close another way)
				ok(false, "   it is not the same as laid the first way: %s" % [missing(now, was).slice(0, 3)])
				say("   but %s" % [missing(was, now).slice(0, 3)])
		for seed_ in int(main.args.get("seeds", 2)): _fall(name_, seed_)

func _rank(r: Row) -> int: return {"F": 0, "f": 0, "W": 1, "P": 1, "B": 2, "R": 4, "r": 4, "H": 4, "V": 4}.get(Build.KIND[r.k].fam if Build.KIND.has(r.k) else "", 5)

## Taken down piece by piece, in an order of its own each time: after each the chimneys are what they should be.
func _fall(name_: String, seed_: int) -> void:
	Build.clear()
	stand_all()
	quick()
	var R := RandomNumberGenerator.new()
	R.seed = 7 + seed_
	var bad := {}
	var n := 0
	while true:
		var L := Build.parts.filter(func(p: Build.Piece) -> bool: return not p.k in Hearths.HOT)
		if L.is_empty() or his().is_empty(): break
		if seed_ == 0: L.sort_custom(func(a: Build.Piece, b: Build.Piece) -> bool: return Build.tall(a).y > Build.tall(b).y)      # from the top
		for i in 1 + L.size() / 50: if L.size():      # (many at a time while there are many)
			var q: Build.Piece = L.pop_at(0 if seed_ == 0 else R.randi() % L.size())
			if q in Build.parts: Build.take(q)
		quick()
		n += 1
		for f: String in troubles(false): bad[f] = bad.get(f, 0) + 1
		for p: Build.Piece in his(): if p.trim.size() != p.lean.more.size(): bad["drawn otherwise than it is"] = bad.get("drawn otherwise than it is", 0) + 1
	var left := seen()
	ok(bad.is_empty(), "%s taken down, %s: %d times; %s" % [name_, "from the top" if seed_ == 0 else "anyhow (%d)" % seed_, n, bad if bad else "always right"])
	if not his().is_empty() and left.any(func(s: String) -> bool: return s.contains("hood 3")): ok(false, "   a hood is left in the air: %s" % [left])

# ---------------------------------------------------------------- what comes afterwards

func ghost(k: String, at: Vector3, a := 0.0) -> Snap.Ghost:
	var K: Build.Kind = Build.KIND[k]
	var g := Snap._ghost(k, O + at, a, 0.0)
	var c := Fit.at(K, O + at, a, Build.near(O.x + at.x, O.z + at.z, 3.2))
	if c is Fit.Cut: g.cut = c
	return g

func the_way(i := 0) -> Flues.Way:
	var L: Array = Flues.ways.get(his()[i], [])
	return L[0] if L.size() else null

## A piece is to be set there: what is said to it, and if nothing it is laid and the chimney looked at.
func then(k: String, at: Vector3, a: float, no: String, what: String) -> void:
	var g := ghost(k, at, a)
	var said_ := Flues.hinders(g)
	ok(said_ == no, "%s: %s" % [what, "\"%s\"" % said_ if said_ else "it may"])
	if said_ != "": return
	var p := Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, -1)
	if p == null: ok(false, "   it is not held")
	for q in Build.parts: q.pop = 1.0
	quick()
	var f := troubles()
	var w := the_way()
	ok(f.is_empty(), "   then: %s%s" % ["" if w == null else "floors %d, roofs %d, its top at %.2f" % [w.floors.size(), w.roofs.size(), w.top().y - O.y], ", " + str(f) if f else ""])

func _t_later() -> void:
	build("cot")
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	var way := str(Text.file("ui")["why.way"]).replace("{what}", str(Text.file("ui").get("what.chimney", "")))
	# a house of one storey without its roof, a fire in it, and then all the rest
	rows = rows.filter(func(r: Row) -> bool: return r.k != "roof")
	stand_all()
	for p in Build.parts: p.pop = 1.0
	then("hearth", Vector3(-1.0, 0, -1.0), 0.0, "", "a fire in a house without a roof")
	then("floor", Vector3(-1, W, -1), 0.0, "", "a floor over it")
	then("floor", Vector3(-1, W, 1), 0.0, "", "one more beside that")
	then("floor", Vector3(-1, W, -3), 0.0, "", "and on the other side")
	for z: int in [-3, -1, 1]: then("floor", Vector3(1, W, z), 0.0, "", "and there")
	var w := the_way()
	var up := w.legs[-1] - O
	then("bed", Vector3(up.x, W, up.z), 0.0, way, "a bed where the chimney comes up")
	then("chest", Vector3(up.x + 0.1, W, up.z), 0.0, way, "a chest there")
	then("bed", Vector3(1.2, W, -3.0), 0.0, "", "a bed elsewhere")
	then("wall", Vector3(-2, W, -1), H, "", "a wall upstairs, beside it")
	for q: Array in [[-2, -3, H], [-2, 1, H], [2, -3, H], [2, -1, H], [2, 1, H], [-1, -4, 0.0], [1, -4, 0.0]]: then("wall", Vector3(q[0], W, q[1]), q[2], "", "a wall")
	then("wall", Vector3(-1, W, -1.0), 0.0, "", "a wall through where it comes up")
	then("roof", Vector3(-1, W * 2, -3), -H, "", "a roof")
	then("roof", Vector3(-1, W * 2, -1), -H, "", "a roof")
	then("roof", Vector3(1, W * 2, -1), H, "", "a roof")
	then("roof", Vector3(1, W * 2, -3), H, "", "a roof")
	then("roof", Vector3(-1, W * 2, 1), -H, "", "a roof")
	then("roof", Vector3(1, W * 2, 1), H, "", "a roof")
	# the roof of straw gives way to one of turf
	for p in Build.parts.duplicate(): if p.k == "roof" and p in Build.parts: Build.take(p)
	quick()
	say("   the roof is off: %s, %s" % [troubles(), the_way().on_deck])
	for q: Array in [[-1, -3, -H], [-1, -1, -H], [1, -3, H], [1, -1, H], [-1, 1, -H], [1, 1, H]]: then("roofT", Vector3(q[0], W * 2, q[1]), q[2], "", "a roof of turf")
	ok(the_way().roofs.is_empty() or the_way().roofs[-1][2], "its collar is of sod")

func _t_saved() -> void:
	for name_: String in str(main.args.get("only", ",".join(FIRES.keys()))).split(","):
		build(name_)
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
		rows.append_array(fires_in(name_))
		stand_all()
		quick()
		var was := seen()
		var text := JSON.stringify(Build.save())
		Build.clear()
		Build.load_saved(JSON.parse_string(text))
		quick()
		var now := seen()
		var off := [missing(was, now), missing(now, was)]
		if off != [[], []]: say("   it was %s, it is %s" % [off[0].slice(0, 4), off[1].slice(0, 4)])
		ok(off == [[], []] and troubles().is_empty(), "%s: a save keeps its chimneys (%d of them seen) %s" % [name_, was.size(), troubles()])

func _t_shared() -> void:
	for q: Array in [["two", [0.0, 0.0], [1.6, 0.0], 1, 0], ["two", [-1.8, -2.5], [1.8, 2.5], 2, 0], ["cot", [-1.0, -2.0], [1.0, -2.0], 1, 0], ["two", [1.0, -2.0], [1.0, -2.0], 2, 1], ["keep3", [-2.8, 0.0], [-2.8, 1.8], 1, 0], ["two", [-2.4, 1.0], [2.4, 1.0], 2, 0]]:
		build(q[0])
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		P("hearth", q[1][0], 0, q[1][1])
		P("hearth", q[2][0], W * q[4], q[2][1])
		stand_all()
		quick()
		var out_ := 0
		var in_ := 0
		var holes := 0
		for p: Build.Piece in his():
			for w: Flues.Way in Flues.ways.get(p, []):
				if w.joins: in_ += 1
				elif w.kind == Flues.OUT: out_ += 1
			for m: Array in p.lean.more: if m[0] == Shades.mesh("smokeHole"): holes += 1
		ok(out_ + holes <= q[3] and troubles().is_empty(), "%s, fires %s and %s%s: %d chimneys, %d hoods that lead into another's, %d holes in the ridge %s" % [q[0], q[1], q[2], " over it" if q[4] else "", out_, in_, holes, troubles()])

# ---------------------------------------------------------------- at every kind of wall, and anyhow

## He looks at a wall with a fireplace in his hand: it backs up to that, beside a door and a window too, and its chimney goes up.
func _t_walls() -> void:
	for wall: String in ["wall", "daub", "logs", "logBig", "elmW", "stoneT"]:
		for roof: String in ["roof", "roofT", "roofL"]:
			build("low")
			await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
			rows = rows.filter(func(r: Row) -> bool: return r.k != "roofL")
			for r in rows: if r.k == "daub": r.k = wall
			roof_z(roof, -4, 4, -4, 4, W)
			stand_all()
			quick()
			for q: Array in [["fireC", -3.0, -3.8, "a wall"], ["fireS", 3.8, 0.4, "a wall"], ["fireC", -0.6, 3.8, "beside the door"], ["fireS", -3.8, -0.4, "beside the window"], ["hearth", -3.2, -3.2, "in a corner"], ["hearthB", 3.0, 2.8, "in a corner"]]:
				var him := O + Vector3(0, 0, 0)
				var eye := him + Vector3(0, 1.7, 0)
				var to := O + Vector3(q[1], 0.02, q[2])
				var g := Build.aim(q[0], Build.look(eye, (to - eye).normalized(), him, 8.0), eye, (to - eye).normalized(), him, null, false, null, null)
				if g == null or g.h <= 0.0:
					ok(false, "%s, %s %s: no place" % [wall, q[0], q[3]])
					continue
				var no := Flues.hinders(g)
				var p := Build.make(g.k, g.x, g.y, g.z, g.a)
				var w := Flues.find(Hearths.mouth_of(p))
				var f := amiss(w, p) if w.kind == Flues.OUT else ["no way: " + no]
				if q[0] in Hearths.WALLED:
					var b := p.X * Vector3(0, 1.0, -p.K.box_half[0].z - 0.3)
					if not Build.near(b.x, b.z, 2.5).any(func(s: Build.Piece) -> bool: return s.K.fam == "W" and Build._by(s, b, 0.1)): f.append("its back is not at the wall")
				if f or main.args.has("all"): ok(f.is_empty(), "%s under %s, %s %s at %s turned %.1f: %s" % [wall, roof, q[0], q[3], (g.at() - O).snapped(Vector3.ONE * 0.01), g.a, f])
	say("all kinds of walls looked at")

## Laid freely: anywhere and turned anyhow.
func _t_free() -> void:
	var R := RandomNumberGenerator.new()
	for name_: String in str(main.args.get("only", "cot,hall8,two,keep3,stairs,cross,low,turf")).split(","):
		build(name_)
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
		stand_all()
		quick()
		R.seed = 11
		var n := {"out": 0, "shut": 0, "ridge": 0}
		var bad := {}
		for i in int(main.args.get("n", 120)):
			var k: String = Hearths.HOT[i % 4]
			var p := Build.make(k, O.x + R.randf_range(-3.2, 3.2), O.y + (W if name_ in ["two", "keep3", "stairs"] and i % 3 == 0 else 0.0), O.z + R.randf_range(-3.2, 3.2), R.randf_range(-PI, PI))
			if absf(Build.built(p.x, p.z, p.y + 0.2) - p.y) > 0.1 or Build.in_thing(p) != null or Build.near(p.x, p.z, 2.0).any(func(q: Build.Piece) -> bool: return not q.K.fam in Flues.PASS and Build._by(q, p.at + Vector3(0, 0.5, 0), 0.35)): continue
			var m := Hearths.mouth_of(p)
			if not k in Hearths.WALLED and (Hearths.ridge_over(m.at).size() or Hearths.point_over(m.at).size()):
				n.ridge += 1
				continue
			var w := Flues.find(m)
			n["out" if w.kind == Flues.OUT else "shut"] += 1
			if w.kind != Flues.OUT: bad["no way for %s" % Why.name_of(w.what)] = [k, (p.at - O).snapped(Vector3.ONE * 0.01), snappedf(p.a, 0.01)]
			else: for f: String in amiss(w, p): bad["!! " + f] = [k, (p.at - O).snapped(Vector3.ONE * 0.01), snappedf(p.a, 0.01)]
		ok(not bad.keys().any(func(s: String) -> bool: return s.begins_with("!!")), "%s, laid freely: %s %s" % [name_, n, bad if bad else ""])

## He goes against a chimney upstairs, and is stopped; he goes round it; with the fire gone he goes through where it stood. And it is as dry over the fire as it was.
func _t_people() -> void:
	build("two")
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	stand_all()
	settled()
	var dry := Build.ceiling(O.x + 0.4, O.z - 1.0, O.y + 0.3)
	var p := Build.place("hearth", O.x + 0.4, O.y, O.z - 1.0, 0.0)
	p.pop = 1.0
	settled()
	want(absf(Build.ceiling(O.x + 0.4, O.z - 1.0, O.y + 0.3) - dry) < 0.01, "the same roof is over the fire as before")
	var at := the_way().legs[0]
	for gone: bool in [false, true]:
		if gone:
			Build.take(p)
			settled()
		h().place(Vector3(at.x, O.y + W + 0.05, at.z + 1.6), PI)
		await step(10)
		var near_ := 1e9
		key(KEY_W)
		for i in 60:
			look(at.x, at.z - 3.0)
			await step()
			near_ = minf(near_, dist(at.x, at.z))
		key(KEY_W, false)
		await step(10)
		if gone: want(near_ < 0.25, "the fire gone, he goes where its chimney stood: %.2f" % near_)
		else:
			want(near_ > 0.45, "he goes against the chimney upstairs and comes no nearer than %.2f" % near_)
			h().place(Vector3(at.x, O.y + W + 0.05, at.z + 1.6), PI)
			await step(5)
			var ok_ := true
			for q: Vector2 in [Vector2(0.95, 0.6), Vector2(0.95, -0.8), Vector2(0.0, -1.5), Vector2(-0.95, -0.8), Vector2(-0.95, 0.8), Vector2(0.0, 1.5)]: ok_ = ok_ and await go(at.x + q.x, at.z + q.y, 0.35, 6.0)
			want(ok_ and absf(h().p.y - O.y - W) < 0.2, "and all the way round it")

## By his own hand, with the mallet: each of the four on the wheel, by the wall and laid freely with X, is good where there is a way, pays what it costs and has its chimney at once; before the door it is red and says why.
func see(to: Vector3) -> void:
	for i in 12:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step()
	await step(8)

func _t_hand() -> void:
	build("two")
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	stand_all()
	settled()
	for it: String in ["stone", "wood", "fiber"]: Play.give(it, 60)
	h().place(O + Vector3(1.2, 0.05, 0.6), PI)
	await step(10)
	for k: String in Hearths.HOT:
		for freely: bool in [false, true]:
			main.building(true, "hearth")
			await see(O + Vector3(-0.4, 0.0, -3.0))
			if Builder.freely != freely: tap(KEY_X)
			await step(3)
			for i in 6: if Builder.k != k:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_DOWN
				e.pressed = true
				get_viewport().push_input(e, true)
				await step(3)
			var g := Builder.ghost
			ok(Builder.k == k and g != null and Builder.state == "good", "%s%s in his hand: %s %s" % [k, " freely" if freely else "", Builder.state, Builder.why])
			var had := Build.parts.size()
			click()
			await secs(0.6)
			settled()
			var L: Array = Flues.ways.get(his()[0], []) if his() else []
			ok(Build.parts.size() == had + 1 and L.size() == 1 and L[0].kind == Flues.OUT, "   laid at %s, and its chimney stands: %s" % [(his()[0].at - O).snapped(Vector3.ONE * 0.01) if his() else "-", L[0].legs.size() if L else 0])
			main.building(false)
			for p: Build.Piece in his(): Build.take(p)
			await step(3)
	main.building(true, "fireS")
	h().place(O + Vector3(0.0, 0.05, 0.4), 0.0)
	await see(O + Vector3(0.0, 0.0, 3.2))
	say("   before the door: %s %s, at %s" % [Builder.state, Builder.why, (Builder.ghost.at() - O).snapped(Vector3.ONE * 0.01) if Builder.ghost else "-"])
	main.building(false)

## What a fire costs that he moves about in his hand, freely, a centimetre and a half a frame: how much of a frame, and how long at the worst.
func _t_drag() -> void:
	for name_: String in str(main.args.get("only", "two,tower,keep")).split(","):
		build(name_)
		await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
		rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
		stand_all()
		quick()
		var g := Snap.Ghost.new()
		g.k = "hearth"
		var all: Array[int] = []
		for i in 240:
			g.x = O.x - 1.2 + i * 0.01
			g.y = O.y
			g.z = O.z - 1.2 + sin(i * 0.05) * 0.5
			var t0 := Time.get_ticks_usec()
			Flues.hinders(g, false)
			all.append(Time.get_ticks_usec() - t0)
			await step(1)
		all.sort()
		say("%s: %.2f ms a frame while it is moved, half of them under %.2f, the longest %.1f; %d searches" % [name_, all.reduce(func(n: int, t: int) -> int: return n + t, 0) / 240000.0, all[120] / 1000.0, all[-1] / 1000.0, all.filter(func(t: int) -> bool: return t > 150).size()])
		var was := Flues.hinders(g, false)
		await step(1)
		ok(Flues.hinders(g, false) == Flues.hinders(g) and was is String, "   where it rests it is asked for")

## Why there is no way for one fire: kind=, at=x,y,z,a. What is over each place its flue could begin at.
func _t_why() -> void:
	build(str(main.args.only))
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	rows = rows.filter(func(r: Row) -> bool: return not r.k in Hearths.HOT)
	stand_all()
	quick()
	var q := Array(str(main.args.at).split(",")).map(func(t: String) -> float: return float(t))
	var p := Build.make(str(main.args.get("kind", "hearth")), O.x + q[0], O.y + q[1], O.z + q[2], q[3] if q.size() > 3 else 0.0)
	var m := Hearths.mouth_of(p)
	var w := Flues.find(m)
	say("%s %s" % [["air", "out", "SHUT"][w.kind], Array(w.legs).map(func(l: Vector3) -> Vector3: return (l - O).snapped(Vector3.ONE * 0.01))])
	var t0 := Time.get_ticks_usec()
	for i in 20: Flues.find(m)
	say("%.1f ms, %d lines looked at, %d things in the way" % [(Time.get_ticks_usec() - t0) / 20000.0, Flues._cols.size(), Flues._bars.size()])
	t0 = Time.get_ticks_usec()
	for i in 20: Flues._gather(m, null, 0)
	var t1 := Time.get_ticks_usec()
	for i in 200: Flues._col(m.at.x + i * 0.02 - 2.0, m.at.z)
	var t2 := Time.get_ticks_usec()
	for i in 2000: Flues._at(m.at + Vector3(i * 0.001, 2.0, 0), 0.3)
	say("gather %.2f ms, a line %.3f ms, a place %.4f ms, %d decks and slopes" % [(t1 - t0) / 20000.0, (t2 - t1) / 200000.0, (Time.get_ticks_usec() - t2) / 2000000.0, Flues._decks.size() + Flues._slopes.size()])
	Flues.find(m)
	if w.kind == Flues.OUT: say("amiss: %s" % [amiss(w, p)])
	for f in w.floors: if main.args.has("map"): shuts(w, f)
	if main.args.has("roofs"): for r in Build.near(p.x, p.z, 5.0): if r.K.fam in ["R", "r", "H", "V", "I"]:
		say("%s %s at %s turned %.2f: top %.2f, lies %.2f, eaves %d, corner %d, askew %s, r %.1f, dx %.2f dz %.2f to %.2f" % [r.k, r.K.fam, (r.at - O).snapped(Vector3.ONE * 0.01), r.a, Build._top(r, p.at, 0.03, 0.02) - O.y, Flues._lies(r, p.at, 0.03) - O.y, r.eaves, r.K.corner, r.K.askew, r.K.r, r.K.dx, r.K.dz0, r.K.dz1])
	var n := 0
	for c: Flues.Col in Flues._cols.values():
		n += 1
		if n > int(main.args.get("n", 60)): break
		say("%.2f,%.2f cuts %s bars %s" % [c.x - O.x, c.z - O.z, c.cuts.map(func(e: Array) -> String: return "%.2f%s" % [e[0] - O.y, "r" if e[1] else ""]), c.bars.map(func(b: Array) -> String: return "%s %.2f-%.2f" % [b[2].k, b[0] - O.y, b[1] - O.y])])

func _t_tops() -> void:
	build(str(main.args.only))
	await tp(O.x + 30.0, O.z + 30.0, O.x, O.z)
	stand_all()
	quick()
	for i in 25:
		var at := O + Vector3(float(main.args.get("x", -3.0)) + i * 0.25, 0, float(main.args.get("z", -1.0)))
		var o := []
		for q in Build.near(at.x, at.z, 3.0): if q.K.fam in ["R", "r"]:
			var h := Build._top(q, at, 0.03, 0.02)
			var e := Build._over_the_edge(q, at) if q.eaves > 0 else -1e9
			var d := Build.touch(q, at + Vector3(0, O.y + 14.0, 0), Vector3.DOWN, 20.0)
			if maxf(h, e) > -1e8: o.append("%s@%.1f,%.1f %.2f lies %.2f drawn %.2f, bends %s dy %.2f %.2f dz %.2f %.2f" % [q.k, q.x - O.x, q.z - O.z, h - O.y, Flues._lies(q, at, 0.03) - O.y, 14.0 - d, q.bends, q.K.dy0, q.K.dy1, q.K.dz0, q.K.dz1])
		say("%.2f: %s" % [at.x - O.x, o])
