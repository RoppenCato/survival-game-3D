extends "res://tests/play1.gd"
## Chapter 1 in one go with an honest bag (Terry, QA): nothing is given him that he has not gathered, felled, cut up, swapped or been given, and every price is paid. He is set down from place
## to place instead of walking; the beasts fall at a word. Each part ends in a save and the next begins from it, so it can be run part by part:
##   sh tools/run.sh bot=qa_whole only=arrive,first,cave,blot,flint,... out=C:/folder      (from=blot: gone on with from the save of the part before)

## The way to the open sea first, on the big island alone (Robin, 2026-12-30: the first ship is a faering, of what is to be had there), and then what the other islands have.
const PARTS := ["arrive", "gather", "cave", "wolves", "blot", "stone", "house", "ship", "sail", "out", "flint", "elm", "ruin", "flax", "pines", "loom", "fish"]

func play() -> void:
	var parts: Array = Array(main.args.get("only", ",".join(PARTS)).split(","))
	Play.trial = true
	Play.slot = 71
	if parts[0] == "arrive":
		Play.chapter_one()
		Play.S.name = "Leif"
		Play.settle()
	else:
		var was: String = PARTS[PARTS.find(parts[0]) - 1]
		var d = str_to_var(FileAccess.get_file_as_string("%s/%s.save" % [main.args.out, was]))
		if d == null:
			say("!! no save to go on from")
			return
		Play.take_over(d)
		Beasts.start()
		Ch1.start(main)
		Runes.start()
		Ship.start()
		Beasts.settle()
		Play.settle()
	await secs(3.0)
	await idle()
	for p: String in parts:
		say("== %s: day %d, %.1f o'clock, %s, health %.0f" % [p, Play.S.day.n, Play.S.day.t, Play.S.season, Play.S.hp])
		say("   quests: %s" % [Quests.open_list().map(func(q): return q.title)])
		await call("_" + p)
		UI.shut()
		say("   bag: %s; worn %s" % [bag(), Play.S.gear.values()])
		if Play.S.lying.size(): say("   lying about: %s" % [Play.S.lying.map(func(q): return q.its)])
		Play.save()
		DirAccess.copy_absolute(ProjectSettings.globalize_path(Play.path(71)), "%s/%s.save" % [main.args.out, p])
	Play.trial = false

# ---- what he does again and again ----

func _day() -> void:
	if Play.S.day.t > 18.0 or Play.S.day.t < 5.0: await _night()
	if Play.S.hp < 60.0: Play.S.hp = Play.max_hp()

## He sleeps where there is a bed for him, or the night goes by.
func _night() -> void:
	Play.S.day.t = 21.0
	var b: Dictionary = Village.beds[0]
	await tp(b.x + 1.0, b.z + 0.4, b.x, b.z)
	await secs(2.0)
	for q: Dictionary in Village.beds.slice(0, 20):      # one nobody lies in: a traveller looks for a free bed
		if not Rest.rows(b, true)[0].why: break
		b = q
	if Ch1.home(): b = Ch1.home().bed
	await tp(b.x + 1.0, b.z + 0.4, b.x, b.z)
	for a in 8:
		if label() == "Sleep": break
		await tp(b.x + 1.2 * cos(a * 0.785), b.z + 1.2 * sin(a * 0.785), b.x, b.z)
		h().p.y = b.y if b.get("y") != null else h().p.y
		await step(4)
	if not want(await use("Sleep"), "he sleeps in the bed at %.0f, %.0f: %s" % [b.x, b.z, label()]):
		Play.new_day(null)
		Play.S.day.t = 6.2
		return
	await secs(6.0)
	want(Play.S.day.t < 8.0 and h().fixed == null, "and it is morning")

## Gathered by hand, one after another, on such an island.
func _pick(it: String, n: int, kinds: Array, isles := []) -> void:
	var tries := 0
	while Play.count(it) < n and tries < 140:
		tries += 1
		if Play.S.day.t > 21.0: await _day()
		var l := near(func(g): return g.k in kinds and not g.has("lost") and (isles.is_empty() and int(g.get("l", 1)) != 0 or int(g.get("l", -1)) in isles))
		if l.is_empty(): return say("!! no more %s to gather for %s: has %d of %d" % [kinds, it, Play.count(it), n])
		var g: Dictionary = l[0]
		var ok := false
		for a in 6:
			await tp(g.x + sin(a * 1.05) * 1.1, g.z + cos(a * 1.05) * 1.1, g.x, g.z)
			if label() == Gather.HAND[g.k][0]:
				ok = await use(Gather.HAND[g.k][0])
				break
		if not ok:
			g.lost = true
			say("   no way to a %s at %.0f, %.0f: %s" % [g.k, g.x, g.z, label()])
			continue
		await secs(0.35)
	want(Play.count(it) >= n, "%s: %d" % [it, Play.count(it)])

func _table_near(x: float, z: float) -> Variant:
	var best = null
	for t in Things.tables + Play.pieces("butch"):
		if best == null or Vector2(t.x - x, t.z - z).length() < Vector2(best.x - x, best.z - z).length(): best = t
	return best

## Into his chest with what he does not need just now.
func _stow(keep: Array) -> void:
	for c in Build.pieces.filter(func(q): return q.k == "chest"): await _stow_in(c, keep)

func _stow_in(q: Dictionary, keep: Array) -> void:
	var c := [q]
	var x: Vector3 = h().p
	await tp(c[0].x + 1.0, c[0].z, c[0].x, c[0].z)
	UI.open("bag", Play.chest_id(c[0]))
	await step(5)
	var L := Play.chest(Play.chest_id(c[0]))
	for i in Play.SLOTS:
		var s = Play.S.slots[i]
		if s and not s.it in keep:
			var to := L.find(null)
			if to < 0:
				say("   the chest is full")
				break
			L[to] = s
			Play.S.slots[i] = null
	UI.shut()
	await tp(x.x, x.z)

func _fetch(it: String) -> void:
	for c in Build.pieces.filter(func(q): return q.k == "chest"):
		var L := Play.chest(Play.chest_id(c))
		for i in L.size():
			if L[i] and L[i].it == it and Play.S.slots.has(null):
				Play.S.slots[Play.S.slots.find(null)] = L[i]
				L[i] = null

## A beast that lives here, felled where it stands, carried to the nearest table and cut up.
func _hunt(kind: String) -> bool:
	var l: Array = Beasts.list.filter(func(b): return b.k == kind and b.alive and b.p.x < Land.UNDER and Land.land_at(b.p.x, b.p.z) == Land.land_at(h().p.x, h().p.z))
	if l.is_empty():
		say("!! no %s on this island" % kind)
		return false
	l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	var b: Foe = l[0]
	await tp(b.x + 5.0, b.z + 3.0, b.x, b.z)
	b.hurt(999.0, h().p, 0.5)
	await secs(2.6)
	return await _cut(b)

func _cut(b: Foe) -> bool:
	await tp(b.p.x + 0.8, b.p.z + 0.6, b.p.x, b.p.z)
	if not await use("Take it up"):
		say("!! the %s is not taken up: %s" % [b.k, label()])
		return false
	await idle()
	var t: Variant = _table_near(h().p.x, h().p.z)
	for a in 8:
		await tp(t.x + sin(a * 0.785) * 1.8, t.z + cos(a * 0.785) * 1.8, t.x, t.z)
		if label() == "Lay it on the table": break
	if not await use("Lay it on the table"):
		say("!! not laid on the table at %.0f, %.0f: %s" % [t.x, t.z, label()])
		return false
	await idle()
	await secs(0.3)
	await use("Butcher it")
	await until(func(): return Fight.on_table() == null and not Fight._cutting, 8.0)
	await secs(1.8)
	return true

## Laid as he would lay it: known to him, not refused, paid for.
func _lay(k: String, x: float, z: float, a := 0.0, y = null) -> bool:
	var g := {"k": k, "x": x, "y": Land.height(x, z) if y == null else y, "z": z, "a": a}
	var cost := Builder.price(k)
	if not Builder.may(k):
		say("!! %s may not be built" % k)
		return false
	var why := Ch1.refuse(g)
	if why or not Play.can(cost):
		say("!! %s is not laid: %s %s, has %s" % [k, why, cost, bag()])
		return false
	if Build.place(k, g.x, g.y, g.z, a) == null:
		say("!! %s does not stand there" % k)
		return false
	Play.pay(cost)
	Quests.look()
	return true

func _make_n(it: String, n: int) -> void:
	for i in 40:
		if Play.count(it) >= n: return
		if not await make(it): return

func _through() -> void:
	while Play.talk:
		tap(KEY_E)
		await step(8)

# ---- the parts ----

func _arrive() -> void:
	await secs(3.0)
	await idle()
	await _to("Old Aslak")
	await talk()
	await _speak("Hallveig")
	want(Play.S.c1.get("aslak") == 1 and Play.S.c1.get("blot") == 1, "both errands: %s" % [Quests.open_list().map(func(q): return q.title)])
	for n in ["Gorm", "Dagny"]: await _speak(n)

func _gather() -> void:
	await _pick("fiber", 40, ["bush", "grass"], [1])
	await _pick("stone", 34, ["loose"], [1])
	await _pick("berries", 12, ["berry"], [1])
	await wood(50, "wood", "", 0.0)
	await _hunt("deer")
	await _hunt("boar")
	say("   the bag: " + bag())
	want(Play.count("leather") >= 4 and Play.count("sinew") > 0 and Play.count("antler") > 0, "what a hunt gives")

func _in_the_cave() -> bool:
	var m: Dictionary = Cave.MOUTH
	await tp(m.out.x, m.out.z + 2.5, m.x, m.z)
	await until(func(): return Cave._res != null, 8.0)
	await secs(1.0)
	if not await use("Go in"): Cave.enter()
	return want(await until(func(): return Cave.inside() and UI.fading == null, 6.0), "he is in the cave")

func _under(x: float, z: float) -> void:
	h().p = Vector3(x, Cave.height(x, z), z)
	h().drawn = h().p.y
	await step(3)

func _cave() -> void:
	await _day()
	if not await _in_the_cave(): return
	var H: Dictionary = Cave.hogni()
	await _under(H.x + sin(H.yaw) * 1.7, H.z + cos(H.yaw) * 1.7)
	look(H.x, H.z)
	await step(5)
	await talk("Look closer")
	want(Play.count("adze") == 1, "Hogni's adze")
	for q in Cave.it.mushrooms.slice(0, 4):
		await _under(q.x + 0.6, q.z)
		await use("Pick the mushrooms")
		await secs(0.8)
	Cave.leave()
	await secs(2.5)
	await _speak("Old Aslak")
	want(Play.S.did.has("gave:adze:aslak") and Play.count("adze") == 0, "the adze is given back")
	await secs(0.5)
	say("   his board: %s" % UI.is_open())
	want(await press_on("Learn"), "the shipwright's craft can be paid for")
	want(Play.S.held.has("l_ship"), "and is learnt")
	UI.shut()

## One more wolf out of the cave, cut up at a table. They are back in it every morning.
func _a_pelt() -> bool:
	if not await _in_the_cave(): return false
	var l: Array = Cave.it.wolves.filter(func(q): return q.b.alive)
	if l.is_empty():
		Cave.leave()
		await secs(2.5)
		say("!! no wolf in the cave")
		return false
	var b: Foe = l[0].b
	await _under(b.p.x + 1.5, b.p.z)
	b.hurt(999.0, h().p, 0.3)
	await secs(2.6)
	await _under(b.p.x + 0.7, b.p.z + 0.4)
	await use("Take it up")
	await idle()
	Cave.leave()
	await secs(2.5)
	Fight.set_down()
	await secs(0.8)
	await _cut(b)
	return true

## Out of the cave with a wolf on his back, five times: four are cut up, one is for the stones.
func _wolves() -> void:
	await _day()
	for i in 5:
		if Play.S.day.t > 20.0: await _day()
		if not await _in_the_cave(): return
		var l: Array = Cave.it.wolves.filter(func(q): return q.b.alive)
		if l.is_empty(): return say("!! only %d wolves in the cave" % i)
		var b: Foe = l[0].b
		await _under(b.p.x + 1.5, b.p.z)
		b.hurt(999.0, h().p, 0.3)
		await secs(2.6)
		await _under(b.p.x + 0.7, b.p.z + 0.4)
		if not await use("Take it up"): say("!! the wolf is not taken up: " + label())
		await idle()
		Cave.leave()
		await secs(2.5)
		if i < 4:
			Fight.set_down()
			await secs(0.8)
			await _cut(b)
		else:
			var a: Dictionary = Ch1.altar()
			await tp(a.x, a.z + 2.6, a.x, a.z)
			want(await use("Lay it on the altar"), "the fifth on the village's stones: " + label())
			await _through()
	want(Play.count("wolfPelt") >= 4 and Play.count("wolfBlood") >= 1, "pelts %d, blood %d" % [Play.count("wolfPelt"), Play.count("wolfBlood")])

func _blot() -> void:
	var a: Dictionary = Ch1.altar()
	await tp(a.x, a.z + 2.6, a.x, a.z)
	await secs(1.0)      # a key pressed just after the last word of a talk does nothing (Play.what)
	if not want(await use("Wait for dusk"), "he waits for dusk: " + label()): return
	await until(func(): return Ch1.riting(), 5.0)
	await rite_over()
	await secs(1.0)
	await take_ar()
	want(Play.S.runes.has("ar"), "the first rune")
	await _night()
	want(Play.S.season == "autumn", "and autumn: " + Play.S.season)
	await _speak("Hallveig")
	want(Play.S.c1.blot == 4, "Hallveig tells him of an altar of his own")

func _flint() -> void:
	await _day()
	await _stow(["stoneAxe", "stonePick", "roastVenison", "fiber", "wood", "leather", "sinew"])      # room in the bag for what he brings home
	await _pick("flint", 30, ["flint"], [2, 3, 4, 5])
	await _make_n("flintAxe", 1)
	want(Play.count("flintAxe") == 1, "a flint axe")
	await _speak("Jorunn")
	await secs(0.3)
	say("   her board: %s" % UI.is_open())
	for i in 3: await press_on("Swap")
	want(Play.count("salt") >= 9, "salt: %d" % Play.count("salt"))
	UI.shut()

## The claim stone, by the shore where a ship can lie.
func _stone() -> void:
	await _day()
	await _pick("stone", 30, ["loose"], [1])
	var s := _by_the_water()
	await tp(s.x + 2.0, s.y, s.x, s.y)
	if not await _lay("claim", s.x, s.y): return
	await tp(s.x, s.y + 1.6, s.x, s.y)
	await idle()
	want(await use("Carve your name"), "his name in it: " + label())
	await secs(6.0)
	want(await use("Pour blood"), "blood in the runes: " + label())
	await idle()
	await secs(0.5)
	await use("Raise it")
	await idle()
	await secs(1.0)
	want(Ch1.land() != null, "his stone stands at %.0f, %.0f" % [s.x, s.y])

func _by_the_water() -> Vector2:
	for r in range(60, 230, 5):
		for i in 48:
			var x := green().x + sin(i * 0.131) * r
			var z := green().y + 3.0 + cos(i * 0.131) * r
			if Land.coast(x, z) < 15.0 or Land.coast(x, z) > 26.0 or Ch1.refuse({"k": "claim", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}) or not main.clear(x, z): continue
			if _slipway(Vector2(x, z)) == null: continue
			var y := Land.height(x, z)
			if [[8, 0], [-8, 0], [0, 8], [0, -8], [6, 3]].all(func(q): return absf(Land.height(x + q[0], z + q[1]) - y) < 1.2 and main.clear(x + q[0], z + q[1])): return Vector2(x, z)
	say("!! no level ground by a beach for a ship")
	return _ground()

func _slipway(s: Vector2) -> Variant:
	for r in range(6, 30, 2):
		for i in 24:
			var x := s.x + sin(i * 0.262) * r
			var z := s.y + cos(i * 0.262) * r
			var g := {"k": "slip", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}
			Shipyard.settle(g)      # as in his hand: its foot to the sea
			if Shipyard.refuse(g) == "" and Shipyard.no_room(g, "faering") == "": return g
	return null

func _house() -> void:
	await _day()
	await wood(50, "wood", "", 0.0)
	await _pick("fiber", 40, ["bush", "grass"], [1])
	await _pick("stone", 12, ["loose"], [1])
	var s: Dictionary = Ch1.land()
	var y: float = 0.0
	var at := Vector2.ZERO
	for i in 24:
		var q := Vector2(s.x + sin(i * 0.262) * 7.0, s.z + cos(i * 0.262) * 7.0)
		if main.clear(q.x, q.y) and at == Vector2.ZERO:
			at = q
			y = Land.height(q.x, q.y)
	await tp(at.x + 3.0, at.y + 3.0, at.x, at.y)
	for q in [[0, -1, 0.0], [0, 1, 0.0], [-1, 0, PI / 2.0]]: await _lay("wall", at.x + q[0], at.y + q[1], q[2], y)
	await _lay("door", at.x + 1.0, at.y, PI / 2.0, y)
	if not await _lay("floor", at.x, at.y, 0.0, y + 2.8): await _lay("floor", at.x, at.y, 0.0, y + 2.9)
	await _lay("bed", at.x, at.y)
	await _lay("hearth", s.x + 2.4, s.z + 3.0)
	await step(20)
	want(Ch1.home() != null, "a home: roof, bed and fire on his ground")
	await _lay("chest", s.x - 2.0, s.z + 2.0)
	await _lay("chest", s.x - 2.0, s.z + 4.0)
	await _lay("bench", s.x - 3.5, s.z - 1.0)
	await _speak("Old Aslak")
	await secs(0.5)
	say("   his board: %s; held back: '%s'" % [UI.is_open(), Ch1.sail_why()])
	want(Play.S.held.has("l_sail"), "the sail is shown him, for nothing: '%s'" % Ch1.sail_why())
	UI.shut()

func _elm() -> void:
	await _night()
	want(Play.S.c1.has("arnor"), "the morning after the home Arnor is on his way: %s" % [Play.S.c1.get("arnor")])
	var A = main.smith
	await tp(A.x + sin(A.yaw) * 1.6, A.z + cos(A.yaw) * 1.6, A.x, A.z)
	await secs(2.0)
	await tp(A.x + sin(A.yaw) * 1.6, A.z + cos(A.yaw) * 1.6, A.x, A.z)
	await talk()
	want(int(Play.S.c1.get("arnor", 0)) >= 2, "Arnor has come")

## The ruin on Ulfar's island, the Old Man left alone or not: here he falls.
func _ruin() -> void:
	await _day()
	await _stow(["flintAxe", "stonePick", "roastVenison"])
	await to_green(4, 14.0)
	await secs(2.0)
	want(Play.S.c1.has("ruin"), "the ruin seen")
	var o = Ch1.old_man()
	await tp(o.x + 6.0, o.z + 3.0, o.x, o.z)
	o.hurt(9999.0, h().p, 0.5)
	await secs(3.0)
	await tp(o.x + 1.8, o.z + 1.4, o.x, o.z)
	await use("Skin the Old Man")
	await secs(6.0)
	want(Play.count("bearPelt") > 0, "his hide")
	var r = Play.S.c1.get("om_at")
	await tp(r[0] + 1.0, r[1] + 1.0, r[0], r[1])
	await talk("Take up the stone")
	want(Play.S.runes.has("strong"), "Bear strength")

func _flax() -> void:
	await _day()
	await _stow(["flintAxe", "stonePick", "roastVenison", "fiber", "wood"])
	await _pick("flax", 36, ["flax"], [3])

func _pines() -> void:
	await _day()
	await _stow(["flintAxe", "stonePick", "roastVenison", "fiber", "wood"])
	var l := near(func(g): return g.k == "tree" and g.sp == "oldPine")
	await tp(l[0].x + 3.0, l[0].z + 2.0, l[0].x, l[0].z)
	want(await go(l[0].x, l[0].z, 1.5, 5.0), "he comes to it: %.1f m" % dist(l[0].x, l[0].z))
	for g in l:
		if Play.count("timber") >= 18: break
		await tp(g.x + 2.4, g.z + 1.6, g.x, g.z)
		await wood(Play.count("timber") + 1, "timber", "oldPine", 0.0)
	want(Play.count("timber") >= 18, "timber: %d" % Play.count("timber"))

func _loom() -> void:
	await _day()
	for k in ["flint", "leather", "wolfPelt", "flax"]: _fetch(k)
	while Play.count("wolfPelt") < 3:      # the first ones became timber at Old Aslak's
		if not await _a_pelt(): break
	await _pick("flint", 8, ["flint"], [2, 3, 4, 5])
	while Play.count("leather") < 8:
		await tp(green().x, green().y + 15.0)
		if not await _hunt("deer"): break
	await _speak("Jorunn")
	await secs(0.3)
	var shop: Node = UI.it.panels.shop
	for i in 6:
		if Play.count("loomParts"): break
		var b := _swap_for("loomParts")
		if b == "": break
		await step(10)
	want(Play.count("loomParts") == 1 and Play.S.c1.get("loom") == 1, "the loom's parts: " + bag())
	UI.shut()
	var s: Dictionary = Ch1.land()
	await tp(s.x + 4.0, s.z - 1.0)
	say("   a loom costs %s" % [Builder.price("loom")])
	if Play.count("wood") < 20: await wood(20, "wood", "", 0.0)
	if Play.count("fiber") < 10: await _pick("fiber", 12, ["bush", "grass"], [1])
	await _lay("loom", s.x + 4.0, s.z - 3.0)
	await tp(s.x + 4.0, s.z - 1.6, s.x + 4.0, s.z - 3.0)
	want(label() == "Weave", "at the loom: " + label())
	await _make_n("sailcloth", 6)
	want(Play.count("sailcloth") == 6, "sailcloth: %d, flax left %d" % [Play.count("sailcloth"), Play.count("flax")])

## Pressed as he would press it: the row of that swap.
func _swap_for(it: String) -> String:
	for q in Data.items().SWAPS:
		if q.it != it: continue
		if not Play.can(q.c):
			say("!! cannot pay for %s: %s, has %s" % [it, q.c, bag()])
			return ""
		return Ch1._swap(q)
	return ""

func _fish() -> void:
	await _day()
	await _speak("Gamli")
	if Play.count("wood") < 3: await wood(10, "wood", "", 0.0)
	await _make_n("rod", 1)
	await _speak("Gamli")
	want(Play.S.c1.get("gamli") == 2, "Gamli's lesson")
	await hand("rod")
	var e: Dictionary = Village.places.filter(func(p): return int(p.i) == 5)[0].pier
	await tp(e.x - e.dx, e.z - e.dz, e.x + e.dx * 10.0, e.z + e.dz * 10.0)
	var t0 := secs_played
	var casts := 0
	while Play.count("fish") < 10 and casts < 40:
		casts += 1
		if Play.S.day.t > 20.5: Play.S.day.t = 9.0
		await fish_one()
	want(Play.count("fish") >= 10, "%d fish in %d casts, %.0f s" % [Play.count("fish"), casts, secs_played - t0])
	Fish.stop()
	await tp(Gamli.PIER.x - 4.25, Gamli.PIER.y - 36.75, Gamli.FIRE.x, Gamli.FIRE.y)
	await secs(40.0)
	await _speak("Gamli")
	want(Play.S.held.has("l_soup") and Gamli.stage() == "done", "the soup by his fire")
	# who comes to Gamli before Saltvik's errand is done was never asked it (the tree): it is passed over in silence when that is done, and what follows on it must open all the same
	var st := Quests._state("quest.fish")
	say("the quest is %s; Saltvik's %s" % [st if st else "not asked", Quests._state("quest.saltvik")])
	want(st == "done" or st == "" and not QuestTree.done("quest.saltvik"), "the quest is done, or waits for Saltvik's")
	if st == "":
		var was: Dictionary = Play.S.quests.duplicate(true)
		Play.S.quests["quest.saltvik"] = {"s": "done", "shown": [], "day": Play.S.day.n}
		Quests.look(true)
		want(Quests._state("quest.fish") == "done", "with that done it is done without a word")
		Play.S.quests = was

## Pressed on Old Aslak's shelf, so many times.
func _buys(id: String, times: int) -> void:
	var P: UiStore = UI.it.panels.store
	for i in times:
		P._on = id
		P.refresh()
		if not want(P._entry(id).get("state") == "can", "he can pay for %s: %s" % [id, P._entry(id).get("why")]): return
		P._take()
		await step(4)

func _ship() -> void:
	await _day()
	if Play.count("fiber") < 30: await _pick("fiber", 34, ["bush", "grass"], [1])
	await _make_n("rope", 3)
	while Play.count("leather") < 8:
		await tp(green().x, green().y + 15.0)
		if not await _hunt("deer"): break
	await _stow(["woodSword", "stoneAxe", "stonePick", "bow", "torch", "roastVenison", "berryDrink", "wood", "stone", "fiber", "rope", "leather", "wolfPelt", "tar"])      # by now he has more kinds of things than places in his bag
	say("   he goes to Old Aslak with %s" % bag())
	await _speak("Old Aslak")
	await secs(0.5)
	if not want(UI.is_open() == "store", "his store stands open: '%s'" % UI.is_open()): return
	var pelts := Play.count("wolfPelt")
	await _buys("timber", 3)
	await _buys("sailcloth", 2)
	want(Play.count("timber") == 9 and pelts - Play.count("wolfPelt") == 3 and Play.count("sailcloth") == 2, "nine lengths of timber for three pelts, and cloth for a small sail: " + bag())
	UI.shut()
	var s: Dictionary = Ch1.land()
	var g: Variant = _slipway(Vector2(s.x, s.z))
	if g == null: return say("!! no slip can be laid by his stone")
	await wood(44, "wood", "", 0.0)
	await tp(g.x + 2.0, g.z, g.x, g.z)
	say("   a slip costs %s" % [Builder.price("slip")])
	await _pick("stone", 4, ["loose"], [1])
	if not await _lay("slip", g.x, g.z, g.a, g.y): return
	for i in 2:
		if Play.count("wood") < 8: await wood(14, "wood", "", 0.0)
		await idle()
		want(await shipwright(i + 1), "stage %d" % (i + 1))

func _sail() -> void:
	await _day()
	if Play.count("wood") < 14: await wood(20, "wood", "", 0.0)
	var s: Dictionary = Ch1.land()
	await tp(s.x - 3.5, s.z + 0.6, s.x - 3.5, s.z - 1.0)
	await _make_n("tar", 2)
	var K := Shipyard.whole(Fleet.list()[0], int(Fleet.list()[0].laid))
	for k: String in K:
		_fetch(k)
		want(Play.count(k) >= K[k], "%s: %d of %d" % [k, Play.count(k), K[k]])
	await idle()
	want(await shipwright(), "mast, sail and tar")
	await secs(3.0)
	want(Ship.at() != null and Ship.at().rec.kind == "faering", "she floats")
	want(not Play.S.did.has("landed:tangholm") and not Play.S.held.has("salt"), "and he has been on no other island for her")

func _out() -> void:
	await _day()
	Ship.board()
	await secs(4.0)
	if not want(Play.S.aboard == 3 and Ship.at() != null, "aboard"): return
	var b: Hull = Ship.at()
	var goal: float = b.yaw
	var ran := 0
	for t in 12000:
		if Play.S.c1.get("sailed"): break
		if b.on > 0.004 and absf(b.v) < 0.1:      # on the sand: astern, and round
			ran += 1
			key(KEY_A, false)
			key(KEY_D, false)
			while b.sail: tap(KEY_S)
			key(KEY_S, true)
			await secs(9.0)
			key(KEY_S, false)
			key(KEY_D, true)
			await secs(6.0)
		if t % 15 == 0:
			goal = _open_way(b, goal)
			if b.sail < 2: tap(KEY_W)
		var d := wrapf(goal - b.yaw, -PI, PI)
		key(KEY_A, d > 0.15)
		key(KEY_D, d < -0.15)
		await step()
		if t % 900 == 899:
			var e := [b.beside(0, 4), b.beside(0, -4)]
			say("   she is at %.0f, %.0f, speed %.2f, on %.3f, sail %s, %.1f o'clock; bow over %.2f, stern %.2f, coast %.1f and %.1f; heads %.2f, would %.2f; solid %s" % [b.x, b.z, b.v, b.on, b.sail, Play.S.day.t, Land.height(e[0].x, e[0].y), Land.height(e[1].x, e[1].y),
				Land.coast(e[0].x, e[0].y), Land.coast(e[1].x, e[1].y), wrapf(b.yaw, -PI, PI), wrapf(goal, -PI, PI), Things.near(e[0].x, e[0].y).filter(func(q): return Vector2(q[0], q[1]).distance_to(e[0]) < q[2] + 3.0 and q[3] > 0.2)])
	key(KEY_A, false)
	key(KEY_D, false)
	want(true, "she ran on the sand %d times and came off again" % ran)
	want(Play.S.did.has("sailed"), "past the last island: the chapter is at its end")
	await secs(1.5)
	want(Quests._state("quest.aslak.boat") == "done" and Quests._state("quest.sail-out") == "done" and Quests._state("quest.south") == "open", "the ship's quest is %s, the way out %s, and the south %s" % ["quest.aslak.boat", "quest.sail-out", "quest.south"].map(func(q: String) -> String: return Quests._state(q)))
	await secs(3.0)
	say("   on the glass: %s; quests %s" % [UI.is_open(), Quests.open_list().map(func(q): return q.title)])
	UI.shut(true)
	var s: Dictionary = Ch1.land()      # home again, for what the other islands have
	var to := Shipyard.berth(Shipyard.first(), "faering")
	var y: Build.Piece = Shipyard.first()
	for i in 20:      # so near his shore that he can step out
		var q := Vector2(to.x, to.z).lerp(Vector2(y.x, y.z), i * 0.05)
		Ship.put(q.x, q.y, to.yaw)
		await secs(0.4)
		if Ship.ashore() != null: break
	Ship.leave()
	await secs(3.0)
	await tp(s.x + 2.0, s.z + 2.0)
	want(not Play.S.aboard, "and home again")
