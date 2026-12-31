extends "res://tests/faces_test.gd"
## Why a piece will not stand there (why.gd): every reason brought about once by looking and pressing, that the words are his, short, and that what is in the way is what glows; and what it costs while he only looks about.
##   T=200 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=why_test most=180 [part=walls,hangs,stands,goes,theirs,cost]
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=110 L=900 sh tools/run.sh ground=build bot=why_test part=pics out=C:/folder most=90

const WHYS := ["hangs", "props", "walls", "stands", "goes", "round", "cost"]
const HIS := ["theirs", "shore", "lacks"]      ## in a game of his own: without ground=build

var told_ := {}      ## each reason he was told: how often
var loose := false   ## it lies where he looks (X),
var shot := ""       ## a picture of it by this name, while the line still stands
var lifts := 0.0     ## and so much higher or lower than it would (Ctrl and the wheel)

func play() -> void:
	var gratis := Grounds.gratis()
	for part: String in str(main.args.get("part", ",".join(WHYS if gratis else HIS))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Decor.start()
		main.building(false)
		await call("_why_" + part)
		loose = false
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]: key(k, false)
	if main.args.has("part"): return
	var T := Text.file("ui")
	var must := ["way", "same", "past", "holds", "needs", "far", "rests", "stays"] if gratis else ["theirs", "steep", "water", "cost", "needs"]
	for id: String in must: want(told_.keys().any(func(x: String) -> bool: return _is(x, str(T["why." + id]))), "he was told: " + str(T["why." + id]))
	say("   %d different lines: %s" % [told_.size(), told_])

static func _is(x: String, line: String) -> bool:
	var L := line.split("{")
	return x.begins_with(L[0]) and (L.size() == 1 or x.ends_with(line.get_slice("}", line.get_slice_count("}") - 1)))

## He stands there, looks there with that in his hand, is shown what is in the way, presses, and is told: x, and what is lit then (Why.name_of; a part of a piece: "part").
func told(k: String, him: Vector3, to: Vector3, x: String, lit: Array = [], turn: Variant = null) -> bool:
	if k != "": take_hold(k)
	him.y = maxf(Land.height(him.x, him.z), Build.deck(him.x, him.z, him.y + 0.5))
	h().place(him, atan2(to.x - him.x, to.z - him.z))
	main.view.y = NAN
	await see(to)
	Builder.freely = loose
	Snap.lift = lifts
	if turn != null: Builder.turned = turn
	await secs(0.3)
	if not want(Builder.ghost != null and Builder.state == "bad", "%s will not stand there: %s" % [k, _took()]): return false
	var n := Build.parts.size()
	var said := Builder.why
	UI.noted = {}
	click()
	await secs(0.5)
	if shot != "": await pic(shot)
	return _was_told(k, n, x, lit, said)

func _was_told(k: String, n: int, x: String, lit: Array, said := "") -> bool:
	var now: String = UI.noted.get("x", "")
	told_[now] = told_.get(now, 0) + 1
	var G: Ghosts = Build.it.ghost
	var L := G._way.map(func(q: Variant) -> String: return "part" if q is Array else Why.name_of(q))
	L.sort()
	lit.sort()
	var shown := G.ways.filter(func(five: Array) -> bool: return five.all(func(m: MeshInstance3D) -> bool: return m.visible and m.mesh != null)).size()
	want(now == x and (said == "" or said == x) and x.length() < 40, "%s: \"%s\"%s" % [k, now, "" if now == x else ", and not \"%s\"" % x])
	return want(L == lit and shown == mini(L.size(), Ghosts.MOST) and Build.parts.size() == n and not G.hint.visible or L == lit and shown == L.size(), "   what is lit: %s%s" % [L, "" if L == lit else ", and not %s" % [lit]])

## A row of walls along x, their faces toward him, who stands at +z; or another piece in a place of the row.
func row(L: Array, z := 0.0) -> void:
	for i in L.size(): if L[i] != "": put(L[i], i * 2 - (L.size() - 1), 0.0, z)

func fresh(where := "flat", up := 0.0) -> void:
	main.building(false)
	Build.clear()
	Decor.start()
	Looks.chosen.clear()
	loose = false
	lifts = 0.0
	_stand(where, up)

const BACK := Vector3(0.3, 0, 4.0)

func _why_hangs() -> void:
	await fresh()
	row(["wall"])
	await told("weave", O + BACK, O + Vector3(0, 1.5, 0), "It would go past the wall's end")
	await fresh("flat", 0.25)
	row(["half"])
	Decor.take("bannerA", 0)
	await told("weave", O + BACK, O + Vector3(0, 0.9, 0), "It would go past the wall's top")
	await fresh()
	row(["window"])
	Decor.take("bannerA", 0)
	await told("weave", O + BACK, O + Vector3(0.65, 1.5, 0), "The window is in the way", ["window"])
	await fresh()
	row(["wall"])
	Build.place("bannerA", O.x, O.y + 1.5, O.z, 0.0)
	Decor.take("bannerB", 0)
	await told("weave", O + BACK, O + Vector3(0, 1.5, 0.05), "What hangs there is in the way", ["hangs"])
	await fresh()
	row(["wall", "wall"])
	Build.push(Build.parts[0].d, 1)
	want(Build.parts[0].out == 1, "one of two walls pushed out")
	await told("weave", O + BACK, O + Vector3(0.1, 1.5, 0), "It needs an even wall", ["wall"])
	await fresh()
	O.y -= 1.0
	row(["wall"])
	Decor.take("bannerA", 0)
	await told("weave", O + BACK, O + Vector3(0, 1.4, 0), "The ground is in the way")
	await fresh()
	row(["wall", "wall", "wall"])
	for x: float in [-1.0, 1.0]: put("post", x, 0.0, 0.2)
	await told("weave", O + BACK, O + Vector3(0, 1.5, 0), "A post is in the way", ["post"])
	# the round posts and the beams' ends that a long side has of itself: they alone are lit, and not the wall or the roof they are of
	await house("flat", "two", 0.25)
	take_hold("weave")
	for x: String in ["A post is in the way", "A beam's end is in the way"]: await _search(x)
	await fresh()
	for k: String in ["hung", "shelfP"]: await told(k, O + BACK, O, "It needs a wall")
	await told("prop", O + BACK, O, "It needs the outer side of a wall")
	await told("onions", O + BACK, O, "It needs a beam or a roof above it")
	await told("hood", O + BACK, O, "It needs a door or a window")
	# under a beam that lies low, and beside what hangs there
	await fresh()
	for x: float in [-1.0, 1.0]: put("post", x, 0.0, 0.0)
	put("beam", 0.0, 2.9, 0.0)
	floors("floorP", -1, 1, -1, 3, 0.9)
	await told("onions", O + Vector3(0.2, 0.9, 2.2), O + Vector3(0, 2.75, 0), "It needs more height under it")
	await fresh()
	for x: float in [-1.0, 1.0]: put("post", x, 0.0, 0.0)
	put("beam", 0.0, 2.9, 0.0)
	take_hold("onions")
	await see(O + Vector3(0, 2.75, 0))
	click()
	await secs(0.5)
	want(Build.parts[-1].k == "onions", "onions hung under the beam: " + _took())
	await told("onions", O + Vector3(0.2, 0, 2.2), O + Vector3(0, 2.75, 0), "What hangs there is in the way", ["hangs"])

## He looks along the outside of the house, wall after wall, until he is told that.
func _search(x: String) -> void:
	for q: Build.Piece in Build.parts.duplicate():
		if q.K.fam != "W" or q.k != "wall": continue
		var side := Faces.side_of(q, q.at + q.X.basis.z * 5.0)
		if side == 0.0: continue
		var out_ := q.X.basis.z * side
		for u: float in [0.0, 0.5, -0.5]:
			for y: float in [1.2, 1.7, 2.2]:
				if q.y > O.y + 1.0: continue
				h().place(q.at + out_ * 4.0 + q.X.basis.x * (1.5 if main.args.has("out") else 0.2), atan2(-out_.x, -out_.z))      # (beside it in a picture)
				h().p.y = Land.height(h().p.x, h().p.z)
				main.view.y = NAN
				await see(q.X * Vector3(u, y, 0))
				if Builder.state != "bad" or Builder.why != x: continue
				var n := Build.parts.size()
				UI.noted = {}
				click()
				await secs(0.4)
				_was_told("weave", n, x, ["part"])
				if main.args.has("out"): await pic("part_" + x.get_slice(" ", 1))
				return
	want(false, "nowhere was he told: " + x)

func _why_props() -> void:
	await fresh("flat", 0.25)
	row(["stoneT", "stoneT"])
	await told("prop", O + Vector3(0.2, 0, 4.5), O + Vector3(0.05, 1.5, 0), "It needs a wall of wood")
	for q: Array in [["door", "The door is in the way"], ["window", "The window is in the way"]]:
		await fresh("flat", 0.25)
		row([q[0]])
		await told("prop", O + Vector3(1.2, 0, 4.5), O + Vector3(1.0, 1.5, 0), q[1], [q[0]])
	await fresh("flat", 0.25)
	row(["wall", "wall"])
	Build.place("hung", O.x, O.y + 1.5, O.z, 0.0, 0, null, 0)
	await told("prop", O + Vector3(0.2, 0, 4.5), O + Vector3(0.0, 0.5, 0), "What hangs there is in the way", ["hangs"])
	await fresh("flat", 1.7)
	floors("floorP", -1, 1, -2, 0)
	row(["wall", "wall"])
	await told("prop", O + Vector3(0.2, 0, 4.5), O + Vector3(0.05, 1.5, 0), "Too far down to the ground")
	# what stands where its foot goes
	await fresh("flat", 0.25)
	row(["wall", "wall"])
	put("barrel", 0.0, -0.25, 0.75)
	await told("prop", O + Vector3(0.2, 0, 4.5), O + Vector3(0.05, 1.9, 0), "What stands there is in the way", ["stands"])

func _why_walls() -> void:
	# nothing under it
	await fresh()
	lifts = 1.2
	await told("wall", O + BACK, O, "Nothing holds it up there")
	# laid freely it may stand in another or go through it, and only the bare air refuses it (sorts_test part=free has all of that)
	for q: Array in [["wall", O + BACK, O + Vector3(0, 0.05, 0.12)], ["door", O + Vector3(1.6, 0, 3.4), O + Vector3(1.2, 0.03, 0.0)]]:
		await fresh()
		row(["wall"])
		take_hold(q[0])
		h().place(q[1], atan2(q[2].x - q[1].x, q[2].z - q[1].z))
		main.view.y = NAN
		await see(q[2])
		Builder.freely = true
		await secs(0.3)
		want(Builder.state == "good" and Builder.ghost.loose, "%s in a wall, laid freely: %s" % [q[0], _took()])
	# what refuses it all the same: the bare air, and a thing in a doorway
	await fresh()
	lifts = 1.2
	loose = true
	if await told("wall", O + BACK, O, "Nothing holds it up there"): want(Builder.ghost.loose, "   and it is laid freely")
	await fresh("flat", 0.25)
	lifts = 0.0
	floors("floor", -1, 1, -1, 1)
	put("door", 0, 0, 1)
	loose = true
	if await told("chest", O + Vector3(0.4, 0, 3.6), O + Vector3(0.0, -0.2, 1.5), "The door is in the way", ["door"]): want(Builder.ghost.loose, "   and it is laid freely")
	# a panel under nothing, one where one hangs, one that would not reach the ground
	await fresh()
	await told("skirt", O + BACK, O, "It needs a wall's foot or a floor edge")
	await fresh("flat", 1.4)
	put("floorP", 0, 0, 0)
	var e: Array = all_open()[0]
	for q: Array in all_open(): if absf(q[1]) < 0.1: e = q
	Build.place("skirt", e[0].x, e[0].y, e[0].z, e[1])
	await told("skirt", O + Vector3(0.2, 0, 4.0), O + Vector3(0, -0.6, 1), "There is one there already", ["wall"])
	await fresh()
	for x: float in [-1.0, 1.0]: for z: float in [-1.0, 1.0]: for y: float in [0.0, 2.9]: put("post", x, y, z)
	put("floor", 0, 5.8, 0)
	await told("skirt", O + Vector3(0.2, 0, 4.0), O + Vector3(0, 5.2, 1), "Too far down to the ground")

func _why_stands() -> void:
	await fresh("flat", 0.25)
	put("floor", 0, 0, 0)
	put("chest", 0, 0, 0)
	await told("bed", O + Vector3(0.2, 0, 3.0), O + Vector3(0.5, 0.0, 0.1), "What stands there is in the way", ["stands"])
	await fresh("flat", 0.25)
	floors("floor", -1, 1, -1, 1)
	put("door", 0, 0, 1)
	await told("stackA", O + Vector3(0.4, 0, 3.6), O + Vector3(0.0, -0.2, 1.5), "The door is in the way", ["door"])
	await fresh("flat", 0.25)
	floors("floor", -1, 1, -1, 1)
	await told("herbs", O + Vector3(0.4, 0, 3.6), O + Vector3(0.0, 0.0, 0.0), "It needs the bare ground")
	# in a rock of the building ground
	Build.clear()
	var c := Grounds.spot(Yard.STONES[2][1], Yard.STONES[2][2])
	O = c
	lifts = -1.0
	await told("wall", c + Vector3(0.3, 0, 6.0), Vector3(c.x, Bed.top(c.x, c.z), c.z), "The rock is in the way", ["rock"])

## What he looks at will not be taken up or pushed.
func _why_goes() -> void:
	await fresh()
	var w := put("wall", 0, 0, 0)
	put("floor", 0, 2.9, -1)
	want(Build.parts.size() == 2, "a floor over a wall")
	h().place(O + BACK, PI)
	main.view.y = NAN
	take_hold("chest")
	await see(w.at + Vector3(0, 1.3, 0))
	UI.noted = {}
	var n := Build.parts.size()
	tap(KEY_G)
	await secs(0.4)
	want(not Moved.on() and UI.noted.get("x", "") == "Other things rest on it" and Build.it.ghost._way.size() > 0, "a wall that bears the roof stays: \"%s\", and %d things are lit" % [UI.noted.get("x", ""), Build.it.ghost._way.size()])
	told_[UI.noted.get("x", "")] = 1
	if main.args.has("out"): await pic("rests")
	await secs(2.4)
	want(Build.it.ghost._way.is_empty() and Build.parts.size() == n, "   and for a moment only")
	await fresh()
	Build.place("claim", O.x, O.y, O.z)
	await step(3)
	h().place(O + Vector3(0.2, 0, 3.5), PI)
	main.view.y = NAN
	take_hold("chest")
	await see(Build.parts[0].at + Vector3(0, 0.12, 0))
	UI.noted = {}
	tap(KEY_G)
	await secs(0.3)
	want(UI.noted.get("x", "") == "That stays where it is", "a claim stone: \"%s\"" % UI.noted.get("x", ""))
	told_[UI.noted.get("x", "")] = 1
	# a wall with a hanging over it and its neighbour
	await fresh()
	row(["wall", "wall", "wall"])
	Build.place("weave", O.x, O.y + 1.5, O.z, 0.0)
	h().place(O + BACK, PI)
	main.view.y = NAN
	take_hold("chest")
	await see(O + Vector3(0, 2.4, 0))
	UI.noted = {}
	Builder._push(1)
	await secs(0.3)
	want(UI.noted.get("x", "") == "What hangs there is in the way" and Build.it.ghost._way.size() == 1 and Build.parts[1].out == 0, "a wall with a hanging over its neighbour too: \"%s\"" % UI.noted.get("x", ""))

## In a game of his own: whose ground it is, what he is short of, his own ground, the open sky, and what is Arnor's.
func _why_theirs() -> void:
	await idle()
	for k in ["wood", "stone", "fiber", "leather"]: Play.give(k, 60)
	Play.S.seen.builds = 2
	Play.S.seen.meals = 1
	var had := {}
	for p: Dictionary in Village.places:
		if p.role == "ruin": continue
		var g := TheirGround.learn(p)
		TheirGround._ready(g)
		for j in range(0, g.h, 3):
			for i in range(0, g.w, 3):
				var n: int = g.of[j * g.w + i]
				var c := Vector2(g.x0 + i + 0.5, g.z0 + j + 0.5)
				if n == TheirGround.FREE: continue
				var x := TheirGround.why(c.x, c.y)
				if had.has(x): continue
				had[x] = c
				want(x.length() < 40 and not x.contains("{") and x.begins_with("That is ") and x.contains(p.name.trim_prefix("The ")), "%.0f, %.0f: \"%s\"" % [c.x, c.y, x])
	var p: Dictionary = Village.places.filter(func(q: Dictionary) -> bool: return q.role != "ruin")[0]
	var c := Vector2(p.focus[0], p.focus[1])
	await tp(c.x + 3.0, c.y + 4.0, c.x, c.y)
	main.building(true, "chest")
	O = Vector3(c.x, Land.height(c.x, c.y), c.y)
	await told("chest", Vector3(c.x + 2.0, O.y, c.y + 4.0), O, TheirGround.why(c.x, c.y))
	if main.args.has("out"): await pic("theirs")

func _why_lacks() -> void:
	await idle()
	var at := _free()
	Play.S.seen.builds = 2
	Play.S.seen.meals = 1
	O = Vector3(at.x, Land.height(at.x, at.y), at.y)
	for q: Array in [["butch", at, "It needs ground of your own"], ["claim", Vector2(Village.places[0].focus[0], Village.places[0].focus[1]), "It needs to be farther from houses"]]:
		var x := Ch1.refuse({"k": q[0], "x": q[1].x, "y": Land.height(q[1].x, q[1].y), "z": q[1].y, "a": 0.0, "h": 100.0, "held": false})
		want(x == q[2] and x.length() < 40, "%s: \"%s\"" % [q[0], x])
	for z: float in [-1.0, 1.0]: Build.place("wall", O.x, O.y, O.z + z, 0.0)
	Build.place("floor", O.x, O.y + 2.9, O.z, 0.0)
	var x := Ch1.refuse({"k": "altarO", "x": O.x, "y": O.y, "z": O.z, "a": 0.0, "h": 100.0, "held": false})
	want(x == "It needs the open sky", "an altar under a roof: \"%s\"" % x)
	Build.clear()
	# each piece's price, and he has nothing: the longest line of them
	for s in Play.S.slots.size(): Play.S.slots[s] = null
	var longest := ""
	for k: String in Build.KIND:
		var c := Builder.price(k)
		if c.is_empty(): continue
		var y := Why.short(c)
		if y.length() > longest.length(): longest = y
	want(longest.length() < 40, "the longest line of what he is short of: " + longest)
	Play.give("wood", 1)
	var c := Builder.price("wall")
	take_hold("wall")
	h().place(O + BACK, PI)
	main.view.y = NAN
	await see(O)
	want(Builder.state == "dear" and Builder.why == "", "a wall he cannot pay for: %s, %s" % [Builder.state, c])
	UI.noted = {}
	var n := Build.parts.size()
	click()
	await secs(0.4)
	want(UI.noted.get("x", "") == "Not enough wood: %d more" % (int(c.wood) - 1) and Build.parts.size() == n, "and he is told: \"%s\"" % UI.noted.get("x", ""))
	told_[UI.noted.get("x", "")] = 1
	if main.args.has("out"): await pic("lacks")

## Open level ground nobody uses, near where he is.
func _free() -> Vector2:
	for r in range(6, 200, 4):
		for i in 16:
			var q := Vector2(h().p.x, h().p.z) + Vector2.from_angle(i * TAU / 16.0) * r
			if TheirGround.why(q.x, q.y) != "" or Land.coast(q.x, q.y) < 9.0 or not Things.near(q.x, q.y).is_empty() or not main.clear(q.x, q.y) or not main.clear(q.x, q.y + 4.0): continue
			if absf(Land.height(q.x + 3, q.y) - Land.height(q.x - 3, q.y)) < 0.5: return q
	say("!! no open ground")
	return Vector2(h().p.x, h().p.z)

## On the shore, by looking: the slip where it will not stand, a chest in the water, the yard's head on land.
func _why_shore() -> void:
	await idle()
	Play.S.seen.builds = 2
	Play.S.seen.meals = 1
	for k in ["wood", "stone", "fiber", "leather", "timber"]: Play.give(k, 60)
	var L := {}
	var y := {}
	for i in range(0, 2600):      # the shipyard's own words, all along the shore of his island and inland
		var q := Vector2(0, 20) + Vector2.from_angle(i * 2.399) * sqrt(i) * 5.2
		if Land.height(q.x, q.y) < -1.5: continue
		for a in 4:
			for k: String in ["slip", "yardP"]:
				var g := {"k": k, "x": q.x, "y": maxf(Land.height(q.x, q.y), 0.0) + 0.3, "z": q.y, "a": a * PI / 2.0, "h": 100.0, "held": false}
				if k == "slip": g.y = Shipyard.stands_at(g)
				var x := Shipyard.refuse(g)
				L[x] = L.get(x, 0) + 1
				if x != "" and not y.has(x): y[x] = g
				if x.length() >= 40 or x.contains("{"): want(false, "too long: " + x)
	say("   the shipyard on his island: %s" % [L])
	for x: String in L: told_[x] = L[x]
	# a chest in the water
	for i in 400:
		var q := Vector2(0, 20) + Vector2.from_angle(i * 2.399) * (100.0 + i * 0.3)
		if Land.height(q.x, q.y) > -0.5 or Land.height(q.x, q.y) < -0.9 or TheirGround.why(q.x, q.y) != "" or not Things.near(q.x, q.y).is_empty(): continue
		O = Vector3(q.x, Land.height(q.x, q.y), q.y)
		var to := Vector2(0, 1)      # the way ashore
		for u in 16: if Land.height(q.x + sin(u * TAU / 16.0) * 3.0, q.y + cos(u * TAU / 16.0) * 3.0) > Land.height(q.x + to.x * 3.0, q.y + to.y * 3.0): to = Vector2(sin(u * TAU / 16.0), cos(u * TAU / 16.0))
		if await told("chest", O + Vector3(to.x, 0, to.y) * 3.5, O, "The water is too deep there"): break

## Pictures of a few of them as he sees them, a moment after the press; and one before it.
func _why_pics() -> void:
	await house("flat", "two", 0.25)
	take_hold("weave")
	for x: String in ["A post is in the way", "A beam's end is in the way"]: await _search(x)
	await fresh("flat", 0.25)
	floors("floorP", -2, 2, -2, 2)
	room("wall", -2, 2, -2, 2, {Vector2i(-1, 2): "door", Vector2i(1, 2): "window"})
	for p in Build.parts: p.pop = 1.0
	shot = "door"
	await told("stackA", O + Vector3(0.6, 0, 6.4), O + Vector3(-1.0, -0.2, 2.6), "The door is in the way", ["door"])
	shot = "window"
	Decor.take("bannerA", 0)
	await told("weave", O + Vector3(1.6, 0, 6.0), O + Vector3(1.65, 1.5, 2), "The window is in the way", ["window"])
	shot = ""
	h().place(O + Vector3(0.3, 0, -6.0), 0.0)
	Build.clear()
	var c := Grounds.spot(Yard.STONES[2][1], Yard.STONES[2][2])
	O = c
	lifts = -1.0
	shot = "rock"
	await told("wall", c + Vector3(0.3, 0, 6.0), Vector3(c.x, Bed.top(c.x, c.z), c.z), "The rock is in the way", ["rock"])
	lifts = 0.0
	shot = ""

## He goes round a house of two storeys with everything that hangs, and what he would be told is counted: no place without a reason of its own.
func _why_round() -> void:
	for where: String in str(main.args.get("only", "two,log")).split(","):
		await dressed(where)
		for k: String in str(main.args.get("with", "hung,weave,shelfP,lampW,prop,hood,tubA,wall,chest,roof")).split(","):
			take_hold(k)
			var seen := {}
			for i in 24:
				var a := i * TAU / 24.0
				h().place(Vector3(O.x + sin(a) * 6.5, Land.height(O.x + sin(a) * 6.5, O.z + cos(a) * 6.5), O.z + cos(a) * 6.5), a + PI)
				main.view.y = NAN
				for y: float in [0.6, 1.5, 2.6]:
					await see(O + Vector3(sin(a) * 2.0, y, cos(a) * 3.0))
					if Builder.state != "bad": continue
					Builder._judge(true)
					seen[Builder.why] = seen.get(Builder.why, 0) + 1
					if main.args.get("tell", "") == Builder.why.replace(" ", "_"): say("      %s looked at from %d degrees: %s" % [_took(), roundi(rad_to_deg(a)), Why.who.map(func(q: Variant) -> Variant: return [q.k, (q.at - O).snapped(Vector3.ONE * 0.1), snappedf(q.a, 0.1)] if q is Build.Piece else q)])
					if Builder.why == "" or Builder.why.length() >= 40 or Builder.why.contains("{") or Builder.why.begins_with("Something"): want(false, "%s: \"%s\": %s" % [k, Builder.why, _took()])
			say("   %s, %s: %s" % [where, k, seen])

## He looks slowly along a house, up and down it, with each kind of piece in hand: what a look costs the processor, all of it as the game has it each frame, and how many of the places were bad ones.
func _why_cost() -> void:
	await dressed("two")
	for k: String in ["wall", "roof", "door", "chest", "tubA", "prop", "hung", "lampW", "wall free", "post free", "chest free", "roof free"]:
		take_hold(k.get_slice(" ", 0))
		Builder.freely = k.ends_with("free")
		h().place(O + Vector3(4, 0, 7) - Vector3(0, O.y - Land.height(O.x + 4, O.z + 7), 0), 0.0)
		main.view.y = NAN
		await see(O + Vector3(3, 1.4, 4))
		var cam: Camera3D = main.cam
		var was := cam.global_transform
		var all := {"good": [], "bad": []}
		var still := []
		var once := []
		for i in 360:
			var a := i / 360.0
			var to := O + Vector3(5.0 - 9.0 * a, 1.6 + 1.7 * sin(a * 31.0), 5.0 - 2.0 * sin(a * 9.0))
			cam.global_transform = Transform3D(Basis.looking_at((to - was.origin).normalized()), was.origin)
			Builder._wait = 1
			var t := Time.get_ticks_usec()
			Builder.aim(0.0)
			t = Time.get_ticks_usec() - t
			if i > 9: all["bad" if Builder.state == "bad" else "good"].append(t)
			t = Time.get_ticks_usec()
			for j in 10: Builder._judge()
			still.append((Time.get_ticks_usec() - t) / 10.0)
			if Builder.state == "bad" and Builder.ghost.taken and not Decor.has(Builder.k):
				t = Time.get_ticks_usec()
				Why.fills(Builder.ghost)
				once.append(Time.get_ticks_usec() - t)
		cam.global_transform = was
		var told := []
		for q: String in all:
			all[q].sort()
			var L: Array = all[q]
			if L: told.append("%s %d: %.2f ms in the middle, %.2f of them all, at most %.2f" % [q, L.size(), L[L.size() / 2] / 1000.0, L.reduce(func(x: float, y: float) -> float: return x + y, 0.0) / L.size() / 1000.0, L[-1] / 1000.0])
		still.sort()
		once.sort()
		Builder.freely = false
		say("   %-10s %s; standing still the judging alone %.0f us in the middle, %.0f at most" % [k, "; ".join(told), still[still.size() / 2], still[-1]] + ("; what has the room there, looked for once when it rests: %.2f ms, at most %.2f" % [once[once.size() / 2] / 1000.0, once[-1] / 1000.0] if once else ""))
