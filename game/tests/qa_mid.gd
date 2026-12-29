extends Bot
## What comes in the middle of something else (Terry, QA): he falls with every panel open; a save goes through the file and comes back the same, to the kind of every number;
## he goes aboard, to bed, into the cave with things in his hands; the cave with a full bag.
##   sh tools/run.sh bot=qa_mid only=panels,types,... out=C:/folder

const PARTS := ["panels", "types", "aboard", "bed", "cave", "wolves", "swim", "lights", "close"]

func play() -> void:
	for p in main.args.get("only", ",".join(PARTS)).split(","):
		say("== " + p)
		await _afresh()
		await call("_" + p)

func _afresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	if Fight.carrying(): Fight.set_down()
	Fight.calm(true)
	for b in Beasts.list.duplicate(): if b.once and b != Ch1.old_man(): Beasts.gone(b)
	Build.clear()
	Play.chapter_one()
	Play.S.p = null
	Play.settle()
	Lying.start()
	h().down = false
	h().fixed = null
	h().one = {}
	await secs(0.5)

func _panels() -> void:
	var x: float = h().p.x
	var z: float = h().p.z
	for p in ["bag", "chest", "map", "book", "shop", "board", "building", "ship", "talk"]:
		await _afresh()
		await tp(x, z)
		if p == "chest":
			Build.place("chest", x + 1.2, Land.height(x + 1.2, z), z, 0.0)
			UI.open("bag", Play.chest_id(Build.pieces.filter(func(q): return q.k == "chest")[0]))
		elif p == "board" or p == "building":
			main.building(true, "wall")
			if p == "board": Builder.open_board()
		elif p == "talk": Play.converse("Arnor", ["One.", "Two."], func(): say("!! the talk's deed is done though he fell"))
		elif p == "ship":
			Play.S.c1.ship = {"n": 3}
			Ship.start()
			UI.open("ship")
		else: UI.open(p)
		await secs(0.5)
		var was := UI.is_open()
		Play.S.hp = 1.0
		var w := Beasts.make("wolf", h().p.x + 1.0, h().p.z + 1.0, {"once": true})
		w.dummy = true
		Fight.struck(30.0, w, {})
		await secs(0.4)
		var dead: bool = h().down
		Beasts.gone(w)
		await secs(6.5)
		want(dead and not h().down and UI.is_open() == "" and not Builder.board_open() and not hands().build and main.view.shows == null and Play.talk == null,
			"%s (%s) open when he fell: he wakes, nothing open (%s), builds %s" % [p, was, UI.is_open(), hands().build])
		var a: Vector3 = h().p
		key(KEY_W, true)
		await secs(1.0)
		key(KEY_W, false)
		want(a.distance_to(h().p) > 1.0, "   and walks %.1f m" % a.distance_to(h().p))

func hands(): return main.hands

## Every number and word the same, and of the same kind, after the way through the file.
func _types() -> void:
	Quests.look()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "ship": {"n": 1}, "shr": {"2": 5}, "wolves": {"1": 4}}
	Play.S.runes = {"catFoot": 1, "height": 1}
	Play.S.rune_on = ["catFoot"]
	Play.S.rune_wait = {"height": 7.5}
	Play.S.flints = 3
	Play.give("mushroom", 3)
	Lying.add("wood", 5)
	for q in House.small(h().p.x + 12.0, h().p.z + 6.0): Build.place(q[0], q[1], q[2], q[3], q[4])
	var x: float = h().p.x - 3.0
	for k in ["chest", "hearth", "bed", "bench"]:
		Build.place(k, x, Land.height(x, h().p.z), h().p.z + 2.0, 0.0)
		x -= 2.0
	Play.S.chest[Play.chest_id(Build.pieces.filter(func(q): return q.k == "chest")[0])] = [{"it": "stone", "n": 4}, null]
	await secs(2.0)
	Play.trial = true
	Play.slot = 73
	Play.save()
	Play.trial = false
	var a: Dictionary = Play.S.duplicate(true)
	Play.trial = true
	var d = Play.read(73)
	Play.trial = false
	Play.take_over(d)
	_same("S", a, Play.S)
	Play.S = a
	want(true, "%d kinds of thing compared" % a.size())

func _same(where: String, a: Variant, b: Variant) -> void:
	if a is String or a is StringName:
		if str(a) != str(b): say("!! %s: %s came back as %s" % [where, a, b])
		return
	if typeof(a) != typeof(b):
		say("!! %s: %s of kind %s came back as %s of kind %s" % [where, a, type_string(typeof(a)), b, type_string(typeof(b))])
		return
	if a is Dictionary:
		for k in a:
			if k == "when" and where == "S": continue      # the hour it was saved at: written anew by each save, only read off the file
			if not b.has(k): say("!! %s.%s is lost" % [where, k])
			else: _same("%s.%s" % [where, k], a[k], b[k])
	elif a is Array:
		if a.size() != b.size(): say("!! %s: %d things came back as %d" % [where, a.size(), b.size()])
		else: for i in a.size(): _same("%s[%d]" % [where, i], a[i], b[i])
	elif a is float:
		if absf(a - b) > 1e-6 * maxf(1.0, absf(a)): say("!! %s: %s came back as %s" % [where, a, b])
	elif a != b and where != "S.aboard": say("!! %s: %s came back as %s" % [where, a, b])

## With a torch lit, the bow drawn, food at his mouth, he goes aboard and out again.
func _aboard() -> void:
	for how in ["torch", "bow", "food", "beast"]:
		await _afresh()
		await tp(Boat.b.x + 1.4, Boat.b.z, Boat.b.x, Boat.b.z)
		if how == "torch":
			Play.give("torch", 1)
			Play.use(Play.S.slots.find_custom(func(s): return s and s.it == "torch"))
			await secs(0.6)
		elif how == "bow":
			Play.use(Play.S.slots.find_custom(func(s): return s and s.it == "bow"))
			await secs(0.8)
			hold(MOUSE_BUTTON_RIGHT, true)
			await secs(0.6)
		elif how == "food":
			Play.S.hp = 40.0
			Play.use(Play.S.slots.find_custom(func(s): return s and s.it == "roastVenison"))
		else:
			var b := Beasts.make("deer", h().p.x + 0.8, h().p.z + 0.8, {"once": true})
			b.hurt(999.0, h().p, 0.2)
			await secs(3.0)
			await tp(b.p.x + 0.9, b.p.z, b.p.x, b.p.z)
			await use("Take it up")
			await idle()
			await tp(Boat.b.x + 1.4, Boat.b.z, Boat.b.x, Boat.b.z)
		var l := label()
		if how == "beast":
			for r in 12:
				if h().swim: break
				await tp(Boat.b.x + 1.4 + r * 0.4 * sin(Boat.b.yaw), Boat.b.z + r * 0.4 * cos(Boat.b.yaw), Boat.b.x, Boat.b.z)
				await secs(0.3)
			want(Fight.carrying() != null and label() != "Take the oars", "swimming %s with a deer on his back no boat is boarded: %s" % [h().swim, label()])
			continue
		if l == "Take the oars": await use("Take the oars")
		await secs(2.0)
		say("%s: %s, aboard %d, lit %s, draw %.2f, one %s, carries %s, health %.0f" % [how, l, Play.S.aboard, h().torch_on, Fight.draw, h().one.get("name"), Fight.carrying() != null, Play.S.hp])
		if how == "bow": hold(MOUSE_BUTTON_RIGHT, false)
		if Play.S.aboard:
			await secs(0.5)
			var from := Vector2(Boat.b.x, Boat.b.z)
			key(KEY_W, true)
			await secs(2.0)
			key(KEY_W, false)
			want(from.distance_to(Vector2(Boat.b.x, Boat.b.z)) > 0.5, "   he rows")
			key(KEY_S, true)
			await until(func(): return label().begins_with("Step"), 15.0)
			key(KEY_S, false)
			await use(label())
			await secs(2.0)
			want(not Play.S.aboard and h().fixed == null, "   and is out again: %s" % label())
		if Fight.carrying(): Fight.set_down()

func hold(b: int, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	main._button(e)

## To bed with a torch, a beast, hungry wolves by him, a roast on the fire.
func _bed() -> void:
	await tp(-3, 36)
	var x: float = h().p.x + 2.0
	var z: float = h().p.z
	for q in House.small(x + 1.0, z): Build.place(q[0], q[1], q[2], q[3], q[4])
	Build.place("bed", x, Land.height(x, z), z, 0.0)
	Build.place("hearth", x + 3.0, Land.height(x + 3.0, z), z, 0.0)
	await step(3)
	var f: String = Build.fires()[0].id
	Play.S.cook[f] = {"q": [{"it": "roastVenison", "of": 3, "n": 0, "got": 0, "c": {"venison": 1}}], "t": 0.0}
	Play.S.day.t = 22.5
	Play.S.wait = {"berries": 119.0}
	await tp(x, z + 1.4, x, z)
	want(await use("Sleep"), "he lies down: " + label())
	await secs(8.0)
	say("cook %s, day %d, %.1f o'clock, fixed %s, down %s" % [Play.S.cook, Play.S.day.n, Play.S.day.t, h().fixed != null, h().down])
	want(h().fixed == null and Play.S.day.t < 10.0, "and is up in the morning")
	want(Cooking.ready(f) == 3, "the roast over the fire is done after the night")
	want(Play.S.wait.get("berries", 0.0) <= 0.0, "and he can eat berries again: %s" % Play.S.wait)
	Play.S.day.t = 22.5
	var w := Beasts.make("wolf", x + 6.0, z + 6.0, {"once": true})
	await tp(x, z + 1.4, x, z)
	await secs(1.0)
	say("with a wolf by him: " + label())
	Beasts.gone(w)

func _cave() -> void:
	var o: Dictionary = Cave.MOUTH.out
	await tp(o.x, o.z)
	await until(func(): return Cave._res != null, 6.0)
	for i in Play.S.slots.size(): if Play.S.slots[i] == null: Play.S.slots[i] = {"it": "antler", "n": Play.ITEM.antler.max}
	Cave.enter()
	await secs(2.5)
	var q: Dictionary = Cave.it.mushrooms[0]
	h().p = Vector3(q.x, Cave.height(q.x, q.z), q.z)
	await step(3)
	await use("Pick the mushrooms")
	await secs(1.0)
	want(q.m.visible, "a full bag: the mushrooms stand")
	var H := Cave.hogni()
	h().p = Vector3(H.x + 1.0, Cave.height(H.x, H.z), H.z)
	h().p.y = Cave.height(h().p.x, h().p.z)
	await step(3)
	if await use("Look closer"):
		for i in 8:
			await secs(0.6)
			if Play.talk: tap(KEY_E)
		await secs(1.0)
		want(Play.count("adze") == 1 or not Play.S.c1.get("adze") and Cave.it.adze.visible, "a full bag: the adze is his or lies there still")
		Play.S.slots[Play.S.slots.size() - 1] = null
		await secs(1.0)
		if not Play.count("adze"):
			want(await use("Look closer"), "and is there to be had with room: " + label())
			for i in 8:
				await secs(0.6)
				if Play.talk: tap(KEY_E)
		want(Play.count("adze") == 1, "the adze is his")
	Cave.leave()
	await secs(2.5)

## The cave's wolves: killed, carried out; hunting him out of the mouth.
func _wolves() -> void:
	var o: Dictionary = Cave.MOUTH.out
	await tp(o.x, o.z)
	await until(func(): return Cave._res != null, 6.0)
	Cave.enter()
	await secs(2.5)
	var n: int = Beasts.list.size()
	var w: Foe = Cave.it.wolves[0].b
	w.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	h().p = Vector3(w.p.x, Cave.height(w.p.x, w.p.z), w.p.z + 1.0)
	await step(3)
	want(await use("Take it up"), "a wolf of the cave is taken up: " + label())
	await secs(2.5)
	Cave.leave()
	await secs(3.0)
	want(Fight.carrying() == w and not Cave.inside() and w.h.is_visible_in_tree() if "h" in w else Fight.carrying() == w, "and is on his shoulders outside")
	Fight.set_down()
	await secs(1.0)
	want(Beasts.list.has(w) and absf(w.p.y - Land.height(w.p.x, w.p.z)) < 0.6 and w.p.x < Land.UNDER, "laid down out there it lies there: %s" % w.p)
	Cave.enter()
	await secs(2.5)
	want(Cave.it.wolves.size() == Cave.HOLD.size() - 1, "back in the cave it is not there anew: %d of %d" % [Cave.it.wolves.size(), Cave.HOLD.size()])
	want(Beasts.list.has(w), "and the one outside lies there still")
	Cave.leave()
	await secs(2.5)

## Swimming: what E and the keys do there.
func _swim() -> void:
	var a := Vector2(Boat.b.x, Boat.b.z)
	for r in range(4, 40):
		var q := a + Vector2(sin(Boat.b.yaw), cos(Boat.b.yaw)) * r
		if Land.height(q.x, q.y) < -2.0:
			await tp(q.x, q.y)
			break
	await secs(1.0)
	want(h().swim, "he swims: %.1f" % h().p.y)
	for i in 6:
		tap(KEY_1 + i)
		await secs(0.2)
	tap(KEY_B)
	await secs(0.5)
	say("building in the water: %s" % hands().build)
	main.building(false)
	tap(KEY_T)
	await secs(0.5)
	want(not h().torch_on, "no torch burns in the water")
	Play.S.hp = 0.0
	Play.die()
	await secs(7.0)
	want(not h().down and not h().swim, "fallen in the sea he wakes on land")

## A torch by day, by night, through a load of things to hold.
func _lights() -> void:
	Play.S.day.t = 23.0
	Play.give("torch", 2)
	tap(KEY_T)
	await secs(1.0)
	var on: bool = h().torch_on
	var n: int = Lights.sources.size()
	for i in 10:
		tap(KEY_T)
		await secs(0.5)
	want(h().torch_on == on and Lights.sources.size() == n, "a torch lit and put out ten times: %s, %d lights" % [h().torch_on, Lights.sources.size()])

## The window shut with its cross: the last seconds are kept; from the start screen nothing is written.
func _close() -> void:
	Play.trial = true
	Play.slot = 72
	Play.save()
	Play.give("antler", 1, true)
	var had := Play.count("antler")
	main.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	var d = Play.read(72)
	var kept := 0
	for q in d.slots: if q and q.it == "antler": kept += int(q.n)
	want(kept == had, "what he picked up just before is in the save: %d of %d" % [kept, had])
	DirAccess.remove_absolute(Play.path(72))
	UI.open("title")
	await step(3)
	main.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	want(UI.is_open() == "title" and Play.read(72) == null, "shut from the start screen no nameless game is made: open '%s'" % UI.is_open())
	UI.shut(true)
	Play.trial = false
