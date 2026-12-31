extends Bot
## The odd cases a play-through never meets (Terry, QA): what is left behind when he loads, falls, is struck in the middle of something, or does things in the wrong order.
##   sh tools/run.sh bot=qa_odd only=reload,struck,... out=C:/folder      every part sets up what it needs by itself

const PARTS := ["reload", "struck", "poured", "graves", "saved", "spit", "beside", "supper", "held", "full", "rite", "lessons", "endkeys", "cast", "make", "apart", "won", "bear", "hearth", "tables"]

static var _round := 0           ## how often the world has been set up in this run
static var _left := {}           ## what the round before found

func play() -> void:
	_round += 1
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	if parts.has("reload"):
		say("== reload, round %d" % _round)
		if _round == 1:
			await _before_reload()
			return
		await _after_reload()
	for p in parts:
		if p == "reload": continue
		say("== " + p)
		await _afresh()
		await call("_" + p)

## The same world, another game: the save as it is at the beginning of a step.
func _afresh(q := "meat") -> void:
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Build.clear()
	Play.S = Play.fresh()
	Play.S.seen.woke = 1
	Play.S.q = q
	h().down = false
	h().fixed = null
	h().one = {}
	Play.wear()
	await tp(-3, 36, -3, 30)
	await secs(0.5)

## Through a file and back, as a load does it.
func _through_file() -> void:
	var at_: String = out + "/qa.save"
	var f := FileAccess.open(at_, FileAccess.WRITE)
	f.store_string(var_to_str(Play.S))
	f.close()
	Play.take_over(str_to_var(FileAccess.get_file_as_string(at_)))

func _top(g: Dictionary) -> float:
	for q in Things.near(g.x, g.z):
		if Vector2(q[0] - g.x, q[1] - g.z).length() < 0.3: return q[3]
	return NAN

# ---- a tree half cut, a tree felled and a stone broken, and then another game begun ----

func _before_reload() -> void:
	await _afresh()
	var pines := near(func(g): return g.k == "tree" and g.sp == "pine")
	var rock: Dictionary = near(func(g): return g.k == "rock")[0]
	_left = {"half": pines[0].id, "whole": pines[1].id, "rock": rock.id, "tops": [_top(pines[0]), _top(pines[1]), _top(rock)]}
	for i in 2: Gather.strike(pines[0], "stoneAxe", h())
	for i in 9: Gather.strike(pines[1], "stoneAxe", h())
	for i in 9: Gather.strike(rock, "stonePick", h())
	await secs(6.0)
	want(pines[1].off and rock.off, "one pine down and a stone broken; the first pine has paid %d" % pines[0].get("paid", 0))
	Main.pending = {"slot": 1, "name": "qa", "chapter": 0}
	get_tree().reload_current_scene()

func _after_reload() -> void:
	var half: Dictionary = Gather.by_id[_left.half]
	var whole: Dictionary = Gather.by_id[_left.whole]
	var rock: Dictionary = Gather.by_id[_left.rock]
	want(not half.has("cut") or is_instance_valid(half.cut), "no notch of the last game's tree is left over")
	want(half.get("paid", 0) == 0, "the half cut pine owes all its wood again: %d paid" % half.get("paid", 0))
	want(absf(_top(whole) - _left.tops[1]) < 0.01, "the felled pine stands and stops him to its top: %.1f, was %.1f" % [_top(whole), _left.tops[1]])
	want(absf(_top(rock) - _left.tops[2]) < 0.01, "the broken stone stands and stops him: %.1f, was %.1f" % [_top(rock), _left.tops[2]])
	Play.S.seen.woke = 1
	await secs(6.0)
	var had := Play.count("wood")
	for i in 9: Gather.strike(half, "stoneAxe", h())
	await secs(8.0)
	want(Play.count("wood") - had == 11, "the half cut pine gives 11 wood in the new game: %d" % (Play.count("wood") - had))

# ---- struck in the middle of something ----

func _dead(kind: String, x: float, z: float) -> Foe:
	var b := Beasts.make(kind, x, z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	return b

func _wolf_near() -> Foe:
	var b := Beasts.make("wolf", h().p.x + 1.0, h().p.z + 1.0, {"once": true})
	b.dummy = true
	return b

func _struck() -> void:
	var t: Dictionary = Things.tables[0]
	var b := await _dead("boar", t.x + 2.4, t.z + 0.4)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	if not await use("Take it up"): say("!! no body to take up but " + label())
	await idle()
	await tp(t.x, t.z + 1.5, t.x, t.z)
	if not await use("Lay it"): say("!! nowhere to lay it but " + label())
	await secs(1.0)
	want(label() == "Butcher it", "on the table: " + label())
	tap(KEY_E)
	await secs(0.12)
	Fight.struck(3.0, _wolf_near(), {})
	await secs(3.0)
	say("struck in the first cut; now the prompt says " + label())
	await tp(t.x, t.z + 1.5, t.x, t.z)
	if want(label() == "Butcher it", "he can cut it up after all: " + label()):
		tap(KEY_E)
		await secs(5.0)
		want(Play.count("boarMeat") > 0, "and has the meat: " + bag())
	for w in Beasts.list.duplicate():
		if w.k == "wolf" and w.once: Beasts.gone(w)

# ---- a beast forgotten on one table, and another brought to the next ----

func _on_a_table(kind: String, t: Dictionary) -> Foe:
	var b := await _on_his_back(kind, t)
	if not want(await use("Lay it on the table"), "the %s laid on the table at %.0f %.0f: %s" % [kind, t.x, t.z, label()]): return b
	await secs(1.5)
	return b

func _on_his_back(kind: String, t: Dictionary) -> Foe:
	await tp(t.x + 5.0, t.z + 1.5, t.x, t.z)
	var b := await _dead(kind, t.x + 3.4, t.z + 1.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	if not await use("Take it up"): say("!! cannot take the %s up: %s" % [kind, label()])
	await idle()
	await tp(t.x + 0.3, t.z + 1.5, t.x, t.z)
	return b

## What was killed, as a save keeps it, and put back out of it.
func _bodies_through_file() -> void:
	var l: Array = str_to_var(var_to_str(Fight.keep()))
	if Fight.carrying(): Fight.set_down()
	for b in Beasts.list.duplicate():
		if not b.alive and b.k in Fight.LOADS: Beasts.gone(b)
	Fight._table = {}
	await step(3)
	Fight.put_back(l)
	await secs(1.0)

func _forgotten(t: Dictionary, why: String) -> void:
	await tp(t.x + 0.6, t.z + 2.4, t.x, t.z)
	var b = Fight.body()
	if not want(b != null and b.k == "boar" and not b.held, "%s: the boar lies on the ground by its own table" % why): return
	await tp(b.p.x + 0.5, b.p.z + 0.9, b.p.x, b.p.z)
	want(await use("Take it up"), "%s: and is his to take up: %s" % [why, label()])
	await idle()
	want(Fight.carrying() == b, "%s: he has it on his back" % why)
	Beasts.gone(b)

func _tables() -> void:
	var here: Dictionary = Things.tables[0]
	var there: Dictionary = Things.tables[1]
	for by_file in [false, true]:
		var why := "through a save" if by_file else "at once"
		var other := await _on_a_table("boar", here)
		want(Fight.lies_on(here) and not Fight.lies_on(there), why + ": a boar on the steading's table")
		if by_file: await _bodies_through_file()
		other = await _on_his_back("wolf", here)
		want(label() == "Set it down", "%s: that table is taken: %s" % [why, label()])
		Beasts.gone(other)
		await step(2)
		var had := Play.count("venison")
		await _on_a_table("deer", there)
		if by_file: await _bodies_through_file()
		await tp(there.x + 0.3, there.z + 1.5, there.x, there.z)
		if want(await use("Butcher it"), "%s: the deer on the other: %s" % [why, label()]): await secs(5.0)
		want(Play.count("venison") > had, "%s: and is cut up: %d meat" % [why, Play.count("venison") - had])
		await _forgotten(here, why)

func _poured() -> void:
	var p := Vector3(h().p.x + 1.4, 0, h().p.z)
	p.y = Land.height(p.x, p.z)
	Build.place("claim2", p.x, p.y, p.z, 0.0)
	Play.give("wolfBlood", 1, true)
	await step(3)
	want(await use("Pour blood"), "the stone asks for blood")
	await secs(0.1)
	Fight.struck(3.0, _wolf_near(), {})
	await secs(2.5)
	want(Play.count("wolfBlood") == 1 or Play.S.c1.get("filled"), "struck as he pours: the blood is still his (%d) or in the runes (%s)" % [Play.count("wolfBlood"), Play.S.c1.get("filled")])
	for w in Beasts.list.duplicate():
		if w.k == "wolf" and w.once: Beasts.gone(w)

# ---- what is said, and what is kept ----

func _graves() -> void:
	Play.S.seen.graves = 1
	for q in ["house", "meat", "deer", "sleep"]:
		Play.S.q = q
		Play.S.seen.graves = 1
		want(Play._words()[0] == Text.lines("line.arnor.graves"), "at %s he answers about the graves: \"%s\"" % [q, Play._words()[0][0]])
	Play.S.q = "meat"
	Play.S.seen.boar = 1
	want(Play._words()[0] != Text.lines("line.arnor.graves"), "but what he waited for comes first")

func _saved() -> void:
	Quests.look(true)
	var open := Quests.open_list().map(func(q): return q.id)
	say("open: %s, followed %s" % [open, Quests.followed()])
	Play.S.follow = open.back()
	Play.S.torch_on = true
	Play.S.when = 1.0
	var was: Dictionary = Play.S.duplicate(true)
	_through_file()
	for k in was:
		if not k in ["when", "aboard", "away"]: want(var_to_str(Play.S.get(k)) == var_to_str(was[k]), "kept over a load: " + k)

# ---- fires and beds ----

func _spit() -> void:
	var x: float = h().p.x + 1.5
	var z: float = h().p.z
	h().yaw = PI / 2.0
	Build.place("hearth", x, Land.height(x, z), z, 0.0)
	Play.give("venison", 1, true)
	Play.give("berries", 4, true)
	Play.S.q = "deer"
	await step(3)
	want(await cook("roastVenison"), "a roast over his own hearth: " + label())
	await secs(1.0)
	var n := Cooking._over.size()
	for q in Build.pieces.duplicate():
		if q.k == "hearth": Build.take(q)
	await secs(0.5)
	want(n == 1 and Cooking._over.is_empty(), "the hearth taken away, no spit is left hanging in the air (%d, then %d)" % [n, Cooking._over.size()])

func _beside() -> void:
	for b in Things.beds + Village.beds:
		await tp(b.x, b.z + 1.0)
		var y: float = b.get("y") if b.get("y") != null else Land.height(b.x, b.z)
		var q := Play._beside(b.x, b.z, y)
		var inside := Houses.roof_over(b.x, b.z, y) < 1e9
		want((Houses.roof_over(q.x, q.y, y) < 1e9) == inside and not Houses.between(b.x, b.z, q.x, q.y, y), "the bed at %.0f, %.0f: he gets up in the same room, %.1f m off" % [b.x, b.z, Vector2(b.x, b.z).distance_to(q)])

func _supper() -> void:
	Play.S.q = "deer"
	Play.give("roastVenison", 1, true)
	Play._supper()
	await step(1)
	want(Play.S.q == "sleep" or Play.count("roastVenison") == 1, "left in the middle of the supper he has the roast still, or has given it: q %s, roast %d" % [Play.S.q, Play.count("roastVenison")])
	await secs(3.0)
	await until(func(): return not Supper.on() and UI.fading == null, 14.0)
	want(Play.S.day.t > 19.8 and h().fixed == null, "they have eaten, it is %.1f" % Play.S.day.t)
	want(Play.S.q == "sleep" and Play.count("roastVenison") == 0 and Play.S.did.has("gave:roastVenison:arnor"), "and afterwards it is evening and the roast is given")

## The button held when the picture goes dark.
func _held() -> void:
	Play.S.q = "meat"
	Play.give("stoneAxe", 1, true)
	await hand("stoneAxe")
	button(MOUSE_BUTTON_LEFT)
	await step(3)
	UI.fade(func(): pass, 0.4)
	await secs(0.3)
	button(MOUSE_BUTTON_LEFT, false)
	await secs(3.0)
	want(not Fight.lmb, "let go while it is dark, he does not go on striking")
	button(MOUSE_BUTTON_LEFT, false)

func _full() -> void:
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	Play.S.slots[23] = {"it": "torch", "n": 1}
	for k in ["wood", "torch"]: Play.S.held[k] = 1
	say("a bag full of antler")
	var pine: Dictionary = near(func(g): return g.k == "tree" and g.sp == "pine")[0]
	for i in 9: Gather.strike(pine, "stoneAxe", h())
	await secs(8.0)
	want(_all("wood") == 11, "a pine felled with a full bag: %d wood lies at his feet" % _all("wood"))
	Play.S.gear.tunic = "tunic"
	Play.off("tunic")
	want(Play.S.gear.get("tunic") == "tunic", "no room: he keeps his tunic on")
	Play.S.slots[0] = {"it": "bow", "n": 1}

# ---- chapter 1 ----

func _rite() -> void:
	Play.S.q = "done"
	Play.S.c1 = {"blot": 2, "rite": 1}
	var w := Ch1._hallveig()
	want(w[1] != Ch1.dusk, "the rite is done and the stone lies there: a word with Hallveig does not begin it anew")
	Play.S.c1 = {"blot": 2}
	want(Ch1._hallveig()[1] == Ch1.dusk, "before it, it does")

func _lessons() -> void:
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	Play.S.mend = [HisWall.GAP]
	HisWall.settle()
	for q in [["claim3", -9.0, 17.0], ["hearth", -9.0, 12.0], ["bed", 0.5, 24.0]]: Build.place(q[0], q[1], Land.height(q[1], q[2]) + 0.1, q[2], 0.0)
	want(Ch1.sail_why() == "", "he has a home: \"%s\"" % Ch1.sail_why())
	Play.S.did["talk:aslak:brother"] = 2
	Play.S.did["gave:adze:aslak"] = 1
	Quests.look(true)
	for k in ["wood", "fiber", "leather", "flint", "salt", "wolfPelt", "elmWood", "rope"]: Play.give(k, 20, true)
	for q in Data.items().LESSONS: Ch1._learn(q)
	Quests.look(true)
	say("quests %s, did %s" % [Play.S.quests.keys(), Play.S.did.keys().filter(func(k): return k.contains("aslak") or k.contains("learnt"))])
	want(Play.S.did.has("talk:aslak:sail-open"), "both lessons at one board: the sail is spoken of")

func _endkeys() -> void:
	if not UI.it.panels.has("end"): return
	UI.open("end")
	await step(2)
	tap(KEY_TAB)
	await step(2)
	want(UI.is_open() == "end", "Tab does not take him from the end's page to the bag: " + UI.is_open())
	UI.shut()

func _cast() -> void:
	Play.give("rod", 1, true)
	await hand("rod")
	var far := 0.0
	for a in 64:
		for r in range(20, 120, 2):
			var x := -9.0 + sin(a * TAU / 64.0) * r
			var z := 17.0 + cos(a * TAU / 64.0) * r
			if Land.coast(x, z) < 2.6 and Land.coast(x, z) > 1.6 and Land.height(x + sin(a * TAU / 64.0) * 10.0, z + cos(a * TAU / 64.0) * 10.0) < -0.9:
				far = r
				await tp(x, z, x + sin(a * TAU / 64.0), z + cos(a * TAU / 64.0))
				break
		if far: break
	click()
	await step(3)
	say("cast: %s" % [Fish._st.get("s")])
	Fight.struck(3.0, _wolf_near(), {})
	await secs(3.0)
	click()
	await secs(3.0)
	want(Fish._st.get("s") != "cast", "struck as he casts, he can cast again on the same spot: %s" % [Fish._st.get("s")])
	for w in Beasts.list.duplicate():
		if w.k == "wolf" and w.once: Beasts.gone(w)

# ---- every recipe made, every thing taken in hand, worn, eaten and taken apart ----

func _make() -> void:
	var x: float = h().p.x
	var z: float = h().p.z
	for q in [["bench", 1.6, 0.0], ["hearth", -1.6, 0.0], ["loom", 0.0, 1.9], ["charClamp", -1.7, 1.9], ["furnace", 1.7, 1.9], ["anvil", 0.0, -1.8], ["smithHearth", 1.6, -2.0]]: Build.place(q[0], x + q[1], Land.height(x + q[1], z + q[2]), z + q[2], 0.0)
	await step(3)
	for r in Play.RECIPES:
		Play.S.slots.fill(null)
		Play.S.gear = {}
		Play.S.held = {r.key: 1}
		if r.has("need"): Play.S.held[r.need] = 1
		if not Play.known().has(r):
			say("!! %s is not known by its key %s" % [r.it, r.key])
			continue
		for k in r.c: Play.give(k, int(r.c[k]), true)
		if not Play.make(r): say("!! %s cannot be made with all it takes, at a bench, a fire, a loom and a smithy: at is %s" % [r.it, r.get("at", "missing")])
		elif r.get("at") == "fire":
			Cooking.done_all()
			if Cooking.take(Play.by_fire().id) != 1 or Play.count(r.it) != 1: say("!! %s cooked: %d in the bag" % [r.it, Play.count(r.it)])
		elif Play.count(r.it) != int(r.get("n", 1)) and not Play.S.gear.values().has(r.it): say("!! %s made: %d in the bag" % [r.it, Play.count(r.it)])
		await step(2)
	say("%d recipes made" % Play.RECIPES.size())
	for it in Play.ITEM:
		Play.S.slots.fill(null)
		Play.S.gear = {}
		Play.S.hp = 50.0
		Play.S.wait = {}
		h().one = {}
		Play.S.hand = -1
		if Play.give(it, 1, true) or it in ["arrow", "flintArrow"]: continue
		var i: int = Play.S.slots.find_custom(func(s): return s != null)
		Play.use(i)
		await secs(0.5)
		var I: Dictionary = Play.ITEM[it]
		if I.has("hand") and Play.in_hand() != it: say("!! %s is not in his hand" % it)
		elif I.has("food") and not (Play.S.hp > 50.5): say("!! %s eaten gives nothing: %.0f" % [it, Play.S.hp])
		elif I.has("gear") and Play.S.gear.get(I.gear) != it: say("!! %s is not worn: %s" % [it, Play.S.gear])
	say("%d things used" % Play.ITEM.size())

## The bag full: what is taken apart, taken off, swapped.
func _apart() -> void:
	Build.place("bench", h().p.x + 1.6, Land.height(h().p.x + 1.6, h().p.z), h().p.z, 0.0)
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	Play.S.slots[3] = {"it": "flintSpear", "n": 1}     # 4 wood, 2 flint, 2 fibre: two and one and one come back, and one place is free
	await step(3)
	Play.apart(3)
	want(_all("wood") == 2 and _all("flint") == 1 and _all("fiber") == 1, "a spear taken apart with a full bag: in it and at his feet wood %d, flint %d, fibre %d" % [_all("wood"), _all("flint"), _all("fiber")])

## In the bag and in the heaps on the ground.
func _all(it: String) -> int:
	return Play.count(it) + Play.S.lying.reduce(func(n, q): return n + int(q.its.get(it, 0)), 0)

## A beast cut up and a fish landed with a full bag, and the heap taken up when there is room.
func _won() -> void:
	for i in Play.SLOTS: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	var t: Dictionary = Things.tables[0]
	var b := await _dead("boar", t.x + 2.4, t.z + 0.4)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await idle()
	await tp(t.x, t.z + 1.5, t.x, t.z)
	await use("Lay it")
	await secs(0.3)
	await use("Butcher it")
	await secs(5.0)
	want(_all("boarMeat") == 4 and _all("leather") == 4 and _all("sinew") == 2, "a boar cut up with a full bag lies at his feet whole: %s" % [Play.S.lying.map(func(q): return q.its)])
	Fish._st = {"s": "play", "hole": false, "under": {"kind": "cod", "cm": 80.0}}
	Fish._land(h().p)
	Fish._bag()
	Fish.stop()
	await secs(2.0)
	want(_all("fish") > 0, "a fish landed with a full bag is not lost: %d" % _all("fish"))
	for i in range(8, 20): Play.S.slots[i] = null
	for i in 4:
		var heap: Array = Play.S.lying
		if heap.is_empty(): break
		await tp(heap[0].x, heap[0].z + 0.6, heap[0].x, heap[0].z)
		if not await use("Pick up"): say("   by the heap: " + label())
	want(Play.S.lying.is_empty() and Play.count("boarMeat") == 4 and Play.count("fish") > 0, "and is taken up when there is room: " + bag())

# ---- for others' files: still so, or mended? ----

func _others() -> void:
	# taken out of Arnor's chest: does he know the thing afterwards, as if he had picked it up?
	var c: Dictionary = Things.chests[0]
	UI.open("bag", Play.chest_id(c))
	await step(3)
	UI.it.panels.bag.take_all()
	await step(2)
	UI.shut()
	want(Play.count("fiber") == 4 and Play.S.held.has("fiber"), "fibre out of the chest makes the torch known: in the bag %d, known %s" % [Play.count("fiber"), Play.S.held.has("fiber")])
	# thrown down while he swims
	Play.give("leather", 2, true)
	for i in 640:
		var a := i % 64 * TAU / 64.0
		var at_ := Vector2(-9.0, 17.0) + Vector2(sin(a), cos(a)) * (60.0 + i / 64 * 6.0)
		if Land.height(at_.x, at_.y) < -1.6 and Land.coast(at_.x, at_.y) > -10.5:
			await tp(at_.x, at_.y)
			break
	await secs(1.5)
	Play.drop(Play.S.slots.find_custom(func(s): return s != null and s.it == "leather"))
	await secs(0.5)
	want(not h().swim or label().begins_with("Pick up"), "thrown down in the water (swims: %s) he can take it up again: %s" % [h().swim, label()])
	# a chest taken away with things in it
	await tp(-3, 36, -3, 30)
	var x: float = h().p.x + 1.6
	Build.place("chest", x, Land.height(x, h().p.z), h().p.z, 0.0)
	var id := Play.chest_id(Play.pieces("chest")[0])
	Play.chest(id)[0] = {"it": "sailcloth", "n": 6}
	Builder.take_away(Build.of(Play.pieces("chest")[0]))
	await step(5)
	want(Play.pieces("chest").size() == 1 or _all("sailcloth") == 6, "a chest with six sailcloth taken away: %d of them in the bag or on the ground, the chest stands %s" % [_all("sailcloth"), Play.pieces("chest").size() == 1])

# ---- the Old Man's rune: what he carries does not slow him ----

func _bear() -> void:
	var fast := {}
	for has: bool in [false, true]:
		if has: Runes.learn("strong")
		await tp(30, 5.5, 60, 5.5)
		var b := Beasts.make("deer", h().p.x + 1.4, h().p.z, {"once": true})
		b.hurt(999.0, h().p, 0.2)
		await secs(3.0)
		await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
		await use("Take it up")
		await idle()
		look(h().p.x + 20.0, h().p.z)
		key(KEY_W)
		await secs(1.5)
		fast[has] = h().speed
		key(KEY_W, false)
		await secs(0.5)
		await use("Set it down")
		await idle()
	want(absf(fast[false] - Hero.MOVE.load) < 0.3 and absf(fast[true] - Hero.MOVE.run) < 0.3, "with a deer on his back he runs %.1f m/s, with the bear's rune %.1f" % [fast[false], fast[true]])

# ---- the mended hall's fire goes out when another game begins ----

func _hearth() -> void:
	var n: int = Data.home().v_fires.size()
	var all := Village.fires.size()      # the island's own and the camp one sees from the high places (sights.gd)
	Play.S.seen.steading = 1      # the houses look at this twice a second
	await secs(1.2)
	want(Village.fires.size() == all + 1 and Data.home().v_fires.size() == n, "mended there are %d fires, and %d in the island's own list of %d" % [Village.fires.size(), Data.home().v_fires.size(), n])
	Play.S.seen.erase("steading")
	Play.S.seen.erase("landed")
	await secs(1.2)
	want(Village.fires.size() == all, "and %d when it is a ruin again" % Village.fires.size())
