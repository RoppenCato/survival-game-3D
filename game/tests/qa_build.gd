extends Bot
## Building, and what is bound to what he has built (Terry, QA): the same thing laid twice, what lies in, on and over a thing that is taken away or falls,
## and building begun where it cannot go on.
##   sh tools/run.sh bot=qa_build only=twice,chest,... out=C:/folder      every part sets up what it needs by itself

const PARTS := ["twice", "chest", "roast", "table", "altar", "heap", "undo", "leaves", "bed", "falls", "stair", "posts", "theirs"]

func play() -> void:
	for p in main.args.get("only", ",".join(PARTS)).split(","):
		say("== " + p)
		await _afresh()
		await call("_" + p)

## At home on open ground by the steading, with a bench, planks enough and the lessons learnt.
func _afresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	Fight._table = {}
	for b in Beasts.list.duplicate(): if b.once: Beasts.gone(b)
	Build.clear()
	Play.S = Play.fresh()
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.builds = 1
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	for k in ["wolfBlood", "l_ship", "timber", "stoneTold", "elmWood", "wolfPelt"]: Play.S.held[k] = 1
	for k in ["wood", "stone", "berries", "straw", "fiber", "timber"]:
		if Play.ITEM.has(k): Play.give(k, 60, true)
	Lying.start()
	h().down = false
	h().fixed = null
	h().one = {}
	Play.wear()
	await tp(-3, 36, -3, 44)
	await secs(0.5)

## The kind taken in hand and laid where he looks: true if it stands.
func _lay(k: String) -> bool:
	var n := Build.pieces.size()
	main.building(true, k)
	main.view.pitch = 0.42
	await secs(0.5)
	tap(KEY_J)
	await secs(0.5)
	return Build.pieces.size() > n

## A notch of the wheel with Ctrl held.
func _notch(up: bool, n := 1) -> void:
	for i in n:
		for on in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = on
			e.ctrl_pressed = true
			get_viewport().push_input(e)
		await step(2)

## A floor on posts raised and lowered with Ctrl and the wheel, within reason; the next one lies level with it.
func _posts() -> void:
	main.building(true, "floorP")
	main.view.pitch = 0.42
	await secs(0.5)
	var low: float = Builder.ghost.y
	await _notch(true, 5)
	want(absf(Builder.ghost.y - low - 5 * Builder.NOTCH) < 0.02, "five notches up are half a metre: %.2f" % (Builder.ghost.y - low))
	want(Builder.state == "good", "and it may stand there: " + Builder.why)
	await _notch(false, 2)
	want(absf(Builder.ghost.y - low - 3 * Builder.NOTCH) < 0.02, "two down again: %.2f" % (Builder.ghost.y - low))
	await pic("posts_ghost")
	tap(KEY_J)
	await secs(0.5)
	var F := Build.pieces.filter(func(q): return q.k == "floorP")
	if not want(F.size() == 1 and absf(F[0].y - low - 3 * Builder.NOTCH) < 0.02, "it is laid at that height"): return
	main.view.yaw += 0.30
	await secs(0.4)
	if Builder.state == "good": tap(KEY_J)
	await secs(0.5)
	F = Build.pieces.filter(func(q): return q.k == "floorP")
	want(F.size() == 2 and absf(F[1].y - F[0].y) < 0.02, "the next lies level with it: %d of them" % F.size())
	await _notch(true, 60)
	var h := Snap.heights(Builder.ghost)
	want(Builder.ghost.y <= h.y + 0.01 and Builder.ghost.y > low + 3.0, "sixty notches up stop where its posts end: %.1f m" % (Builder.ghost.y - low))
	want(Builder.state == "good", "and there it still stands: " + Builder.why)
	await _notch(false, 90)
	want(absf(Builder.ghost.y - Snap.heights(Builder.ghost).x) < 0.01, "ninety down stop at the ground")
	tap(KEY_R)
	await secs(0.3)
	want(Snap.level == null, "R lets it find its own height again")
	await _notch(true, 14)
	main.view.yaw -= 1.2
	await secs(0.4)
	tap(KEY_J)
	await secs(0.6)
	main.building(false)
	await pic("posts")

## Nobody builds in a village that is not his.
func _theirs() -> void:
	for p in Village.places:
		if p.role == "ruin":
			want(Ch1.theirs(p.x, p.z) == "", "in the ruin of %s he may" % p.name)
			continue
		want(Ch1.theirs(p.focus[0], p.focus[1]) != "", "not on the green of " + p.name)
		var round_ := range(24).filter(func(i: int) -> bool: return Ch1.theirs(p.x + sin(i * TAU / 24.0) * (p.box[2] - p.box[0]) / 2.0, p.z + cos(i * TAU / 24.0) * (p.box[3] - p.box[1]) / 2.0) == "")
		want(round_.size() > 11, "but on the empty land about the edge of %s: %d places of 24" % [p.name, round_.size()])
	var v: Dictionary = Village.places[0]
	await tp(v.focus[0] - 6.0, v.focus[1] + 6.0, v.focus[0] - 1.0, v.focus[1] + 3.0)
	await secs(0.6)
	var n := Build.pieces.size()
	want(not await _lay("floorP"), "no floor there")
	want(Builder.why.contains(v.name), "and he is told why: " + Builder.why)
	await pic("theirs")
	want(Build.pieces.size() == n, "nothing stands")

## A floor on four posts, and how high it is.
func _loft(x: float, z: float) -> float:
	var y := Land.height(x, z)
	for i in [-1, 1]:
		for j in [-1, 1]: Build.place("post", x + i, y, z + j, 0.0)
	Build.place("floor", x, y + 2.8, z, 0.0)
	return Build.deck(x, z, y + 4.0)

func _count(k: String) -> int: return Build.pieces.filter(func(q): return q.k == k).size()

func _all(it: String) -> int:
	var n := Play.count(it)
	for q in Play.S.lying: n += int(q.its.get(it, 0))
	return n

# ---- the first claim stone, and one slip ----

func _twice() -> void:
	want(await _lay("claim"), "a claim stone laid: %s" % Builder.why)
	look(h().p.x + 10.0, h().p.z)
	await secs(0.6)
	var had := Play.count("stone")
	tap(KEY_J)
	await secs(0.6)
	want(_count("claim") == 1, "a second is not laid with the same in hand: %d stones laid; in hand %s" % [_count("claim"), Builder.k])

# ---- a chest whose floor is taken away ----

func _chest() -> void:
	var x: float = h().p.x
	var z: float = h().p.z + 3.0
	var top := _loft(x, z)
	Build.place("chest", x, top, z, 0.0)
	var c: Dictionary = Build.pieces.filter(func(q): return q.k == "chest")[0]
	Play.chest(Play.chest_id(c))[0] = {"it": "antler", "n": 5}
	await secs(0.5)
	for q in Build.pieces.duplicate():
		if q.k == "floor": Builder.take_away(Build.of(q))
	await secs(4.0)
	want(_count("chest") == 0, "the chest has come down with its floor")
	want(_all("antler") == 5, "and what lay in it is his: %d antlers of 5" % _all("antler"))
	want(not Play.S.chest.has(Play.chest_id(c)), "nothing is kept in a chest that is gone")

# ---- a hearth taken away with a roast on it ----

func _roast() -> void:
	var x: float = h().p.x
	var z: float = h().p.z + 2.0
	Build.place("hearth", x, Land.height(x, z), z, 0.0)
	await step(3)
	for done in [false, true]:
		Play.give("venison", 1, true)
		Play.give("berries", 4, true)
		await tp(x, z - 1.4, x, z)
		if not want(await cook("roastVenison"), "a roast laid on: " + label()): return
		if done:
			Cooking.done_all()
		await secs(0.3)
		for q in Build.pieces.duplicate(): if q.k == "hearth": Builder.take_away(Build.of(q))
		await secs(0.5)
		want(Play.S.cook.is_empty() and _all("venison") + _all("roastVenison") == 1, "the hearth taken away %s: venison %d, roast %d, kept on no fire %s" % ["when it is done" if done else "at once", _all("venison"), _all("roastVenison"), Play.S.cook])
		for i in Play.SLOTS: if Play.S.slots[i] and Play.S.slots[i].it in ["venison", "roastVenison"]: Play.S.slots[i] = null
		Play.S.lying = []
		Play.S.cook = {}
		Build.place("hearth", x, Land.height(x, z), z, 0.0)
		await step(3)

# ---- a table and an altar taken away with a beast on them ----

func _beast_up(kind := "deer") -> Foe:
	var b := Beasts.make(kind, h().p.x + 1.4, h().p.z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await idle()
	want(Fight.carrying() != null, "a %s on his shoulders" % kind)
	return b

func _free_of(b: Foe, on_what: String) -> void:
	await secs(1.0)
	if not want(is_instance_valid(b), "the beast is still there"): return
	want(b.p.y < Land.height(b.p.x, b.p.z) + 0.4, "it lies on the ground, not in the air where the %s was: %.2f over it" % [on_what, b.p.y - Land.height(b.p.x, b.p.z)])
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	want(label() == "Take it up", "and he can take it up again: " + label())

func _table() -> void:
	var t := Vector3(h().p.x, 0, h().p.z + 6.0)
	t.y = Land.height(t.x, t.z)
	Build.place("butch", t.x, t.y, t.z, 0.0)
	var b := await _beast_up()
	await tp(t.x, t.z - 1.6, t.x, t.z)
	if not want(await use("Lay it on the table"), "laid on the table: " + label()): return
	await secs(0.6)
	for q in Build.pieces.duplicate(): if q.k == "butch": Builder.take_away(Build.of(q))
	if _count("butch"): say("the table is not taken away while a beast lies on it")
	else: await _free_of(b, "table")

func _altar() -> void:
	Play.S.day.n = 20
	var a := Vector3(h().p.x, 0, h().p.z + 6.0)
	a.y = Land.height(a.x, a.z)
	Build.place("altarO", a.x, a.y, a.z, 0.0)
	Build.place("hearth", a.x + 3.0, Land.height(a.x + 3.0, a.z), a.z, 0.0)
	var b := await _beast_up()
	await tp(a.x, a.z - 2.0, a.x, a.z)
	if not want(await use("Lay it on the altar"), "laid on the stones: " + label()): return
	await secs(0.6)
	want(Play.S.c1.has("own"), "it lies there")
	for q in Build.pieces.duplicate(): if q.k == "altarO": Builder.take_away(Build.of(q))
	if _count("altarO"):
		say("the altar is not taken away while a beast lies on it")
		want(label() == "Hold the blót", "and the blót can be held: " + label())
	else:
		await _free_of(b, "altar")
		want(not Play.S.c1.has("own"), "no beast is kept for an altar that is gone")

# ---- a heap on a floor that is taken away ----

func _heap() -> void:
	var x: float = h().p.x
	var z: float = h().p.z + 3.0
	Build.place("found", x, Land.height(x, z) + 0.4, z, 0.0)
	var top := Build.deck(x, z, 9.0)
	Lying.add("antler", 3, Vector3(x, top, z))
	await step(3)
	want(absf(Play.S.lying[0].y - top) < 0.05, "a heap on a floor %.2f over the ground" % (top - Land.height(x, z)))
	for q in Build.pieces.duplicate(): if q.k == "found": Build.take(q)
	await secs(2.0)
	want(Play.S.lying[0].y < Land.height(x, z) + 0.1, "the floor gone it lies on the ground: %.2f over it" % (Play.S.lying[0].y - Land.height(x, z)))
	Play.S.held.erase("antler")
	await tp(x, z - 1.0, x, z)
	want(await use("Pick up"), "picked up: " + label())
	await step(2)
	want(Play.S.held.has("antler"), "and what he picks up for the first time counts as held")

# ---- Z after what he laid has become another thing ----

func _undo() -> void:
	want(await _lay("claim"), "a claim stone laid: %s" % Builder.why)
	var p: Dictionary = Build.pieces.filter(func(q): return q.k == "claim")[0]
	Build.turn_into(p, "claim2")
	Play.S.c1.filled = 1
	tap(KEY_Z)
	await secs(0.4)
	want(_count("claim2") == 1, "Z does not take the carved stone away")

# ---- building begun, and then away ----

func _leaves() -> void:
	Boat.start_over()
	Play.S.seen.mine = 1
	await tp(Boat.b.x + 1.2, Boat.b.z)
	main.building(true, "fence")
	await secs(0.3)
	if want(label() == "Take the oars", "E is the boat's while he builds: " + label()):
		tap(KEY_E)
		await secs(1.5)
		want(Play.S.aboard == 1 and not main.hands.build, "aboard he does not build on: building %s, tool %s" % [main.hands.build, Play.tool])
		Boat.home()
	main.building(false)
	var b: Dictionary = Things.beds[0]
	Play.S.day.t = 22.0
	await tp(b.x, b.z + 1.0, b.x, b.z)
	main.building(true, "fence")
	await secs(0.3)
	if want(label() == "Sleep till morning", "E is the bed's: " + label()):
		tap(KEY_E)
		await secs(1.0)
		want(not main.hands.build, "asleep he does not build")
		await secs(5.0)
		want(not main.hands.build and Play.tool == null, "nor when he wakes: building %s, tool %s" % [main.hands.build, Play.tool])
	main.building(false)
	await tp(-3, 36)
	var d := Beasts.make("boar", h().p.x + 1.0, h().p.z, {"once": true})
	d.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(d.p.x + 0.8, d.p.z, d.p.x, d.p.z)
	main.building(true, "fence")
	await secs(0.3)
	if want(label() == "Take it up", "E is the boar's: " + label()):
		tap(KEY_E)
		await secs(2.0)
		want(Fight.carrying() != null and not main.hands.build, "with a boar on his back he does not build: carrying %s, building %s" % [Fight.carrying() != null, main.hands.build])
		Fight.set_down()
		await secs(1.0)
	main.building(false)
	main.building(true, "fence")
	await secs(0.3)
	Cave.enter()
	await secs(3.0)
	want(Cave.inside() and not main.hands.build, "in the cave he does not build: inside %s, building %s" % [Cave.inside(), main.hands.build])
	Cave.leave()
	await secs(2.5)

# ---- the bed he last slept in taken away ----

func _bed() -> void:
	var x: float = h().p.x
	var z: float = h().p.z + 3.0
	Build.place("bed", x, Land.height(x, z), z, 0.0)
	Play.S.bed = {"x": x, "y": Land.height(x, z), "z": z}
	for q in Build.pieces.duplicate(): if q.k == "bed": Builder.take_away(Build.of(q))
	await tp(20, 40)
	Play.S.hp = 0.0
	Play.die()
	await secs(6.0)
	want(dist(x, z) < 3.0 and not h().down, "he wakes where the bed stood, on the ground: %.1f m from it, y %.2f of %.2f" % [dist(x, z), h().p.y, Land.height(h().p.x, h().p.z)])

# ---- a table, an altar and a hearth whose floor goes ----

func _falls() -> void:
	Play.S.day.n = 20
	var x: float = h().p.x
	var z: float = h().p.z + 5.0
	for k in ["butch", "hearth", "altarO"]:
		Build.clear()
		var top := _loft(x, z)
		Build.place(k, x, top, z, 0.0)
		var b: Foe = null
		if k == "hearth":
			await step(3)
			Play.give("venison", 1, true)
			Play.give("berries", 4, true)
			Cooking.lay(Build.fires()[0].id, Cooking.dishes().filter(func(r): return r.it == "roastVenison")[0])
		else:
			b = Beasts.make("deer", x, z, {"once": true})
			b.hurt(999.0, h().p, 0.2)
			await secs(3.0)
			if k == "butch": Fight._table = {"x": x, "y": top, "z": z, "a": 0.0, "b": b}
			else:
				Play.S.c1.own = {"k": "deer", "x": x, "y": top, "z": z, "a": 0.0}
				Runes._lay(b, Play.S.c1.own)
		await secs(0.5)
		var had := _all("venison")
		for q in Build.pieces.duplicate(): if q.k == "floor": Build.take(q)
		await secs(4.0)
		want(_count(k) == 0, "%s has come down with its floor" % k)
		if k == "hearth": want(_all("venison") == had + 1 and Play.S.cook.is_empty(), "the meat on it is his: %d" % (_all("venison") - had))
		else:
			await _free_of(b, k)
			want(not Play.S.c1.has("own"), "nothing lies on an altar that is gone")
			Beasts.gone(b)

## He runs at a place from another for so long; gives how high over the ground he is then.
func _runs(from: Vector3, to: Vector3, secs_ := 1.6, jumps := false) -> float:
	await tp(from.x, from.z, to.x, to.z)
	h().yaw = atan2(to.x - from.x, to.z - from.z)
	main.view.yaw = h().yaw
	await secs(0.2)
	key(KEY_W)
	if jumps:
		await secs(0.12)
		await tap(KEY_SPACE)
	await secs(secs_)
	key(KEY_W, false)
	await secs(0.3)
	return h().p.y - Land.height(h().p.x, h().p.z)

## A stair carries him up from its foot and stops him from under it and from its sides; so does the edge of a floor that is too high to step up on.
func _stair() -> void:
	for turned: float in [0.0, 0.6]:
		var at := Vector3(-3, Build.ground_at(-3, 44), 44)
		var p := Build.place("stair", at.x, at.y, at.z, turned)
		await secs(0.3)
		var of := func(x: float, z: float) -> Vector3: return p.X * Vector3(x, 0, z)
		var y: float = await _runs(of.call(0, 3.0), of.call(0, 0), 0.75)
		want(y > 1.2, "up the stair from its foot: he is %.2f up" % y)
		y = await _runs(of.call(0, -2.6), of.call(0, 3.0))
		var l: Vector3 = p.inv * h().p
		want(y < 0.3 and l.z < 0.6, "from under its high end he is stopped: %.2f up, %.2f along it" % [y, l.z])
		for z: float in [-0.2, 0.4]:
			y = await _runs(of.call(2.4, z), of.call(-2.4, z))
			l = p.inv * h().p
			want(y < 0.3 and l.x > 0.0, "from the side at %.1f he is stopped: %.2f up, %.2f across" % [z, y, l.x])
		await _runs(of.call(2.4, 0.4), of.call(-2.4, -2.6), 2.0)      # slantwise he goes along it and out behind
		l = p.inv * h().p
		want(l.z < -0.9 or l.x < -0.7, "slantwise he slides along it: %.2f across, %.2f along" % [l.x, l.z])
		await tp(at.x, at.z)      # set down in the midst of it he is not held fast
		var was: Vector3 = h().p
		key(KEY_W)
		await secs(1.0)
		key(KEY_W, false)
		want(was.distance_to(h().p) > 1.0, "in the midst of it he can walk out: %.1f m" % was.distance_to(h().p))
		Build.take(p)
		for post: String in ["postS", "post"]:
			var legs: Array[Build.Piece] = []
			var up := 0.0
			for q: Array in [[-0.7, -0.7], [0.7, -0.7], [-0.7, 0.7], [0.7, 0.7]]:
				var foot: Vector3 = of.call(q[0], q[1])
				legs.append(Build.place(post, foot.x, at.y, foot.z, turned))
				up = legs[0].K.w[0][3]
			var f := Build.place("floor", at.x, at.y + up, at.z, turned)
			await secs(0.6)
			if not want(f in Build.parts, "a floor stands on its posts, %.1f up" % up): continue
			y = await _runs(of.call(0, 3.0), of.call(0, -0.2), 0.62)
			l = p.inv * h().p
			if up > 2.0: want(y < 0.3 and l.z < 1.2, "under a loft he walks: %.2f up, %.2f along" % [y, l.z])
			else:
				want(y < 0.3 and l.z > 0.5, "the edge of a floor %.1f up stops him: %.2f up, %.2f along" % [up, y, l.z])
				y = await _runs(of.call(0, 2.2), of.call(0, 0), 0.4, true)
				want(y > 0.6, "and he can jump up on it: %.2f up" % y)
			Build.take(f)
			for q in legs: Build.take(q)
