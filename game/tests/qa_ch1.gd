extends "res://tests/play1.gd"
## Chapter 1's odd cases (Terry, QA): left and gone on with in the middle of the rite, the stone, the Old Man and the ship; struck at his work; every word of every state.
##   sh tools/run.sh bot=qa_ch1 only=load,struck,words,full,drift,cave_odd out=C:/folder

const STEPS := ["offered", "in_rite", "after_rite", "carved", "filled", "skinned", "keel", "floats", "sails", "gone"]

static var _at := 0
static var _was := {}

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", "load,struck,words,full").split(",")
	if parts.has("load"):
		Play.trial = false
		if _at == 0:
			Play.chapter_one()
			await step(5)
			await idle(8.0)
		else: _same(STEPS[_at - 1])
		if _at < STEPS.size():
			say("== " + STEPS[_at])
			await call("_to_" + STEPS[_at])
			_leave_and_load()
			return
	elif _at == 0:
		Play.chapter_one()
		await step(5)
		await idle(8.0)
	for p in parts:
		if p == "load": continue
		say("== " + p)
		await call("_" + p)

func _leave_and_load() -> void:
	Play.trial = true
	Play.slot = 72
	Play.save()
	_was = {"c1": Play.S.c1.duplicate(true), "bag": bag(), "runes": Play.S.runes.duplicate(), "built": Build.pieces.size(), "day": Play.S.day.n}
	_at += 1
	Main.pending = {"slot": 72}
	get_tree().reload_current_scene()

func _same(step_: String) -> void:
	for k in _was.c1:
		if JSON.stringify(Play.S.c1.get(k), "", true) != JSON.stringify(_was.c1[k], "", true): say("!! %s: c1.%s was %s and is %s" % [step_, k, _was.c1[k], Play.S.c1.get(k)])
	if bag() != _was.bag: say("!! %s: the bag was %s and is %s" % [step_, _was.bag, bag()])
	if Build.pieces.size() != _was.built: say("!! %s: %d pieces, were %d" % [step_, Build.pieces.size(), _was.built])
	if h().fixed or h().heavy or h().down: say("!! %s: fixed %s heavy %s down %s" % [step_, h().fixed, h().heavy, h().down])

# ---- the rite ----

func _to_offered() -> void:
	Play.S.c1.blot = 1
	Play.did("talk:hallveig:wait")
	await _hour(15.0)
	var a: Dictionary = Ch1.altar()
	await _bring("wolf", a.x, a.z)
	want(await use("Lay it on the stones"), "the wolf on the stones: " + label())

func _to_in_rite() -> void:
	var a: Dictionary = Ch1.altar()
	want(Ch1._wolf != null and absf(Ch1._wolf.p.x - a.x) < 1.0, "the wolf lies on the stones after the load")
	await tp(a.x, a.z + 2.6, a.x, a.z)
	want(await use("Wait for dusk"), "he waits for dusk: " + label())
	await until(func(): return Ch1.riting(), 5.0)
	await secs(9.0)
	want(Ch1.riting() and main.gale > 0.0 or Ch1.riting(), "in the middle of the rite he leaves")

func _to_after_rite() -> void:
	var a: Dictionary = Ch1.altar()
	want(not Ch1.riting() and main.gale == 0.0, "no storm is left over: %.1f" % main.gale)
	await tp(a.x, a.z + 2.6, a.x, a.z)
	if not want(await use("Wait for dusk"), "the rite can be begun again: " + label()): return
	await until(func(): return Ch1.riting(), 5.0)
	await until(func(): return not Ch1.riting(), 60.0)
	want(Play.S.c1.get("rite") == 1, "it is over and the stone is not taken")

func _to_carved() -> void:
	var a: Dictionary = Ch1.altar()
	await tp(a.x + 1.3, a.z + 3.0, a.x + 1.0, a.z + 1.75)
	want(label() == "Take up the stone", "the stone waits after the load: " + label())
	await _speak("Hallveig")
	await secs(1.5)
	want(not Ch1.riting() and UI.fading == null, "a word with Hallveig does not begin it anew")
	await tp(a.x + 1.3, a.z + 3.0, a.x + 1.0, a.z + 1.75)
	await talk("Take up the stone")
	want(Play.S.runes.has("ar"), "the first rune")
	Ch1.morning()
	want(Play.S.season == "autumn", "autumn by morning: " + Play.S.season)
	Play.S.c1.blot = 4
	Play.S.c1.aslak = 3
	Play.S.c1.loom = 1
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	_give({"wolfBlood": 1})
	await _hour(11.0)
	_put("claim", 378.0, 186.0)
	await tp(378.0, 187.6, 378.0, 186.0)
	await use("Carve your name")
	await secs(1.2)
	Fight.struck(2.0, _wolf_near(), {})
	await secs(2.5)
	want(label() == "Carve your name", "struck as he carves, he can begin again: " + label())
	want(h().in_hand.get("R") != "mallet", "and has not the mallet in his hand still: %s" % h().in_hand.get("R"))
	_off_wolves()
	await use("Carve your name")
	await secs(6.0)
	want(label().begins_with("Pour blood"), "carved: " + label())

func _to_filled() -> void:
	await tp(378.0, 187.6, 378.0, 186.0)
	want(await use("Pour blood"), "carved after the load: " + label())
	await idle()
	want(Play.S.c1.get("filled") == 1 and Play.count("wolfBlood") == 0, "filled")

# ---- the Old Man ----

func _to_skinned() -> void:
	await tp(378.0, 187.6, 378.0, 186.0)
	want(await use("Raise it"), "filled after the load: " + label())
	await idle()
	want(Ch1.land() != null, "his ground")
	Play.S.day.t = 11.0
	var o = Ch1.old_man()
	await tp(o.p.x + 6.0, o.p.z, o.p.x, o.p.z)
	o.hurt(9999.0, h().p, 1.0)
	await secs(3.0)
	want(not o.alive, "the Old Man is dead")
	for i in Play.SLOTS:
		if Play.S.slots[i] == null and i > 5: Play.S.slots[i] = {"it": "antler", "n": 1}
	await tp(o.p.x + 1.2, o.p.z + 1.0, o.p.x, o.p.z)
	want(label() == "Skin the Old Man", "he can be skinned: " + label())
	await use("Skin")
	await secs(4.0)
	want(not Play.S.c1.has("oldman"), "with a full bag he is told so and nothing is lost")
	for i in Play.SLOTS:
		if Play.S.slots[i] and Play.S.slots[i].it == "antler": Play.S.slots[i] = null
	await tp(o.p.x + 1.2, o.p.z + 1.0, o.p.x, o.p.z)
	await use("Skin")
	await secs(1.0)
	Fight.struck(2.0, _wolf_near(), {})
	await secs(2.0)
	_off_wolves()
	await tp(o.p.x + 1.2, o.p.z + 1.0, o.p.x, o.p.z)
	want(await use("Skin"), "struck as he skins him, he can begin again: " + label())
	await secs(4.5)
	want(Play.S.c1.get("oldman") == 1 and Play.count("bearPelt") > 0, "skinned: " + bag())

func _to_keel() -> void:
	want(Ch1.old_man() == null, "he does not live again")
	var r: Array = Play.S.c1.om_at
	await tp(r[0] + 1.0, r[1] + 1.0, r[0], r[1])
	want(label() == "Take up the stone", "his stone lies there after the load: " + label())
	await talk("Take up the stone")
	want(Play.S.runes.has("strong"), "Bear strength")
	# the slip on a beach of the big island
	_give({"timber": 18, "sailcloth": 6, "rope": 12, "wood": 60, "salt": 10, "smokedFish": 12, "fish": 12, "nails": 1} if Play.ITEM.has("nails") else {"timber": 18, "sailcloth": 6, "rope": 12, "wood": 60, "salt": 10, "fish": 12})
	var g := {"k": "slip", "x": 0.0, "y": 0.0, "z": 0.0, "a": 0.0}
	var found := false
	for i in 72:
		for q in range(60, 330, 2):
			g.x = 378.0 + sin(i * 0.0873) * q
			g.z = 110.0 + cos(i * 0.0873) * q
			if Land.coast(g.x, g.z) > 13.0 or Land.coast(g.x, g.z) < 3.6: continue
			await tp(g.x, g.z)
			Ship.settle(g)
			if Ship.refuse(g) == "":
				found = true
				break
			break
		if found: break
	if not want(found, "a beach for the slip at %.0f, %.0f" % [g.x, g.z]): return
	Build.place("slip", g.x, g.y, g.z, g.a)
	Ship.it._show()
	await tp(g.x + cos(g.a) * 1.8, g.z - sin(g.a) * 1.8, g.x, g.z)
	say("by the slip: " + label())
	var was := bag()
	tap(KEY_E)
	await secs(1.0)
	say("left in the middle of the knocks: %s, was %s, stage %d" % [bag(), was, Ship.stage()])
	want(bag() == was or Ship.stage() == 1, "paid for a stage he has not got, if he leaves now")

func _to_floats() -> void:
	var s = Ship._slip()
	await tp(s.x + cos(s.a) * 1.8, s.z - sin(s.a) * 1.8, s.x, s.z)
	for i in 3:
		if Ship.stage() >= 3: break
		if Ship.stage() == 0: _give({"timber": 18, "wood": 30, "rope": 6, "sailcloth": 6, "salt": 8, "fish": 10})
		say("stage %d: %s" % [Ship.stage(), label()])
		var n := Ship.stage()
		tap(KEY_E)
		await until(func(): return Ship.stage() > n and UI.fading == null, 8.0)
		await secs(1.5)
	want(Ship.stage() == 3 and Ship.at() != null, "she floats")
	await secs(1.0)

func _to_sails() -> void:
	want(Ship.at() != null, "she floats after the load")
	var b = Ship.at()
	var q = b.shore(12.0, -1.0, 9.0)
	if q == null:
		say("!! no shore by her")
		return
	await tp(q[0], q[1], b.x, b.z)
	var o = Play.what()
	say("beside her: " + label())
	if label() != "Go aboard":
		for i in 8:
			await go(b.x, b.z, 3.5, 4.0)
			if label() == "Go aboard": break
	want(await use("Go aboard"), "aboard: " + label())
	await secs(3.0)
	tap(KEY_W)
	tap(KEY_W)
	await secs(8.0)
	say("sailed to %.0f, %.0f; aboard %s" % [b.x, b.z, Play.S.aboard])

func _to_gone() -> void:
	var b = Ship.at()
	want(b != null and dist(b.x, b.z) < 60.0 and Land.height(h().p.x, h().p.z) > -0.5, "left at the helm, he stands ashore and she lies %.0f m off, where he took her" % dist(b.x, b.z))

# ---- struck ----

func _wolf_near() -> Foe:
	var b := Beasts.make("wolf", h().p.x + 1.0, h().p.z + 1.0, {"once": true})
	b.dummy = true
	return b

func _off_wolves() -> void:
	for w in Beasts.list.duplicate():
		if w.k == "wolf" and w.once: Beasts.gone(w)

func _struck() -> void:
	Play.S.c1.merge({"blot": 4, "autumn": 1}, true)
	Play.S.season = "autumn"
	Play.S.turned = 1
	Play.S.day.n = 9
	_put("altarO", 378.0, 186.0)
	_put("hearth", 382.0, 185.0)
	await _hour(16.0)
	await _bring("deer", 378.0, 186.0)
	await use("Lay it on the stones")
	await idle()
	await use("Hold the blót")
	await until(func(): return Runes.riting(), 5.0)
	await secs(9.0)
	Play.S.hp = 1.0
	Play.die()
	await secs(12.0)
	say("fallen in his own rite: riting %s, storm %.1f, own %s, he stands at %.0f, %.0f" % [Runes.riting(), main.gale, Play.S.c1.has("own"), h().p.x, h().p.z])
	want(not h().down, "he is on his feet")
	var up: Array = Runes._rite.get("up", [])
	if up:
		await tp(up[0][2].x + 0.3, up[0][2].z + 1.1, up[0][2].x, up[0][2].z)
		want(await use("Take"), "and can still take a stone: " + label())
		await until(func(): return not Runes.riting(), 14.0)
	want(main.gale == 0.0 and not Runes.riting(), "the storm goes: %.1f" % main.gale)

# ---- every word of every state ----

func _words() -> void:
	var who := ["Old Aslak", "Hallveig", "Jorunn", "Gamli", "Eadric", "Gorm", "Dagny"]
	var n := 0
	for aslak in 4:
		for blot in 5:
			for more in [{}, {"rite": 1}, {"oldman": 1, "ruin": 1}, {"gamli": 1, "jor": 1}, {"gamli": 2, "jor": 1, "sw": 1, "sl": 1}]:
				for held in [{}, {"l_ship": 1}, {"l_ship": 1, "l_sail": 1}]:
					for name_ in who:
						Play.S.c1 = {"aslak": aslak, "blot": blot}
						Play.S.c1.merge(more, true)
						Play.S.held = held.duplicate()
						if aslak == 2 and Play.count("adze") == 0: Play.give("adze", 1, true)
						var q := {"n": name_, "role": "smith", "d": 1.0, "talk": 0}
						var w: Array = Ch1.words(q)
						n += 1
						if w.size() != 2 or not w[0] is Array or w[0].is_empty() or w[0].any(func(l): return str(l).is_empty() or str(l) == "..." or str(l).contains("{")): say("!! %s at aslak %d, blot %d, %s, %s says %s" % [name_, aslak, blot, more, held, w])
						if w.size() == 2 and w[1].is_valid() and w[1] != Ch1.dusk: w[1].call()
						UI.shut()
	say("%d talks looked at" % n)
	Play.S.c1 = {}
	for id in Village.places.map(func(p): return int(p.i)):
		for q in Folk.of(id):
			for i in 4:
				var w: Array = Ch1._folk(q)
				if w[0].is_empty() or str(w[0][0]).contains("{") or str(w[0][0]).begins_with("("): say("!! %s says %s" % [q.n, w[0]])

# ---- no room ----

func _full() -> void:
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	Play.S.slots[4] = {"it": "torch", "n": 1}
	Play.S.slots[5] = {"it": "flint", "n": 20}
	for s in Data.items().SWAPS:
		var was := var_to_str(Play.S.slots)
		if not Play.can(s.c): continue
		var before := Play.count(s.it)
		Ch1._swap(s)
		want(Play.count(s.it) == before + int(s.n) or var_to_str(Play.S.slots) == was, "a swap for %d %s with a full bag: %d" % [int(s.n), s.it, Play.count(s.it) - before])
	Play.S.cook.yard = {"it": "roastVenison", "t": 99.0}
	Play.S.gear.quiver = "quiver"
	Play.off("quiver")
	want(Play.S.gear.quiver == "quiver", "the quiver stays on him")

# ---- fallen on one island, waking on another ----

func _drift() -> void:
	await tp(420.0, 150.0)
	Play.S.hp = 1.0
	Play.die()
	await secs(9.0)
	want(not h().down and Land.land_at(h().p.x, h().p.z) == Land.land_at(0.0, 0.0), "fallen on the big island before he has slept there, he wakes in Arnor's house: %.0f, %.0f" % [h().p.x, h().p.z])
	await _reach_boat("Arnor's house")
	# and from every bed there is, and from the wreck, with the boat by the other shore
	var from := [[main.wake.x, main.wake.z, "the wreck"]]
	for v in Village.places:
		for b in Village.beds:
			if Vector2(b.x - v.x, b.z - v.z).length() < 70.0:
				from.append([b.x, b.z, v.name])
				break
	for f in from:
		var home: bool = Land.land_at(f[0], f[1]) == Land.land_at(0.0, 0.0)
		Play.S.boat = {"x": 339.0, "z": 45.0, "yaw": 0.0} if home else {"x": -37.0, "z": 58.0, "yaw": 0.0}
		await tp(f[0], f[1])
		Play._boat_drifts_in(h().p)
		await _reach_boat(f[2])

func _reach_boat(where: String) -> void:
	var b = Boat.at()
	if not want(b != null and Land.land_at(b.x, b.z) == Land.land_at(h().p.x, h().p.z), "%s: his boat lies by the same island, %.0f m off" % [where, dist(b.x, b.z)]): return
	# the nearest dry ground to her, and from there out to her
	var best := Vector2.ZERO
	var m := 1e9
	for i in 64:
		for r in range(1, 30):
			var x: float = b.x + sin(i * TAU / 64.0) * r
			var z: float = b.z + cos(i * TAU / 64.0) * r
			if Land.height(x, z) > 0.3 and r < m:
				m = r
				best = Vector2(x, z)
	if best == Vector2.ZERO:
		say("!! %s: no dry ground within 30 m of her" % where)
		return
	await tp(best.x, best.y, b.x, b.z)
	await go(b.x, b.z, 2.4, 25.0)
	look(b.x, b.z)
	await step(4)
	want(label() == "Take the oars", "%s: he can take the oars, %.0f m from dry ground: %s" % [where, m, label()])

# ---- in the cave ----

func _into_cave() -> void:
	var m: Dictionary = Cave.MOUTH
	await _hour(11.0)
	Play.S.hp = 100.0
	await tp(m.out.x, m.out.z + 1.5, m.x, m.z)
	if not await use("Go in"): await go(m.x, m.z - 0.7, 0.2, 5.0, func(): return Cave.inside() or label() == "Go in")
	await use("Go in")
	want(await until(func(): return Cave.inside() and UI.fading == null, 6.0), "in the cave: %s" % label())

func _cave_odd() -> void:
	Play.S.c1.aslak = 1
	await _into_cave()
	var W: Array = Cave.path()
	# fallen in there
	await tp(W[4].x, W[4].z)
	Play.S.hp = 1.0
	Play.die()
	await secs(9.0)
	want(not Cave.inside() and not h().down and Land.height(h().p.x, h().p.z) < h().p.y + 0.5, "fallen in the cave, he wakes in the open: %.0f, %.0f, inside %s" % [h().p.x, h().p.z, Cave.inside()])
	var at_: Vector3 = h().p
	key(KEY_W)
	await secs(1.2)
	key(KEY_W, false)
	want(at_.distance_to(h().p) > 1.0, "and walks")
	# left in there
	await _into_cave()
	var at_door: Array = Play.S.p.duplicate() if Play.S.p else []
	await tp(W[4].x, W[4].z)
	Play.trial = true
	Play.slot = 73
	Play.save()
	Play.trial = false
	want(Land.land_at(Play.S.p[0], Play.S.p[2]) != null, "saved in the cave, he stands in the open when he comes back: %s, was %s" % [Play.S.p, at_door])
	# a wolf carried out, by the way he came
	for b in Beasts.list:
		if b.cave: b.hurt(9999.0, h().p, 0.3)
	await secs(3.0)
	var l: Array = Beasts.list.filter(func(b): return b.cave and not b.alive and b.wait <= 0.0)
	if want(l.size() > 0, "wolves to carry: %d" % l.size()):
		var w = l[0]
		await tp(w.p.x + 0.8, w.p.z + 0.6, w.p.x, w.p.z)
		if not await use("Take it up"): say("!! cannot take it up: " + label())
		await idle()
		await secs(0.5)
		await tp(W[0].x, W[0].z)
		await tp(Cave.AT.x, Cave.AT.z - 1.5, Cave.AT.x, Cave.AT.z)
		want(await use("Go out"), "out with the wolf: " + label())
		await until(func(): return not Cave.inside() and UI.fading == null, 6.0)
		await secs(0.5)
		var c = Fight.carrying()
		want(c != null and absf(c.p.x - h().p.x) < 2.0, "it is on his shoulders in the open")
		Fight.set_down()
		if c: Beasts.gone(c)
	# no room for the adze
	await _into_cave()
	var H: Dictionary = Cave.hogni()
	for i in Play.SLOTS:
		if Play.S.slots[i] == null: Play.S.slots[i] = {"it": "antler", "n": 20}
	await tp(H.x + sin(H.yaw) * 1.7, H.z + cos(H.yaw) * 1.7, H.x, H.z)
	await talk("Look closer")
	want(Play.S.c1.aslak == 1 and not Play.S.c1.has("adze"), "with a full bag the adze stays with Hogni")
	for i in Play.SLOTS:
		if Play.S.slots[i] and Play.S.slots[i].it == "antler": Play.S.slots[i] = null
	await step(3)
	await talk("Look closer")
	want(Play.count("adze") == 1 and Play.S.c1.aslak == 2, "and is his when there is room")
	Play.drop(Play.S.slots.find_custom(func(s): return s != null and s.it == "adze"))
	want(Ch1._aslak()[0] == Text.lines("line.aslak.found"), "thrown away, Aslak hears of his brother all the same")
