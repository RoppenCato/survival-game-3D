extends Bot
## Is everything as it was when a game is saved and opened again?   sh tools/play.sh saved all C:/folder
## The first leg lives a little and saves; the game is opened anew; the second leg looks. Saves go to user://trial_saves, never the player's own.

static var leg := 0
static var was := {}
static var keys := []

func play() -> void:
	leg += 1
	match leg:
		1: await _live()
		2: await _look()
		_: await _older()

func _live() -> void:
	Play.trial = true
	Play.chapter_one()
	await step(5)
	await idle(8.0)
	for q in [["wood", 60], ["stone", 60], ["fiber", 30], ["wolfBlood", 1], ["flintSpear", 1], ["wolfPelt", 3], ["berries", 7]]: Play.give(q[0], q[1], true)
	Play.S.name = "Leif"
	Play.S.c1.merge({"blot": 4, "autumn": 1}, true)
	Play.S.season = "winter"
	Play.S.turned = 5
	Play.S.day = {"n": 7, "t": 14.5}
	Play.S.runes = {"catFoot": 1, "height": 1, "ar": 1}
	Play.S.rune_on = ["catFoot", "height"]
	Play.S.rune_wait = {"height": 600.0}      # (longer than any: it must not be run out while the test looks)
	Play.S.hp = 63.0
	Play.S.quests["quest.home"] = {"s": "open", "shown": [], "day": 6}
	Quests.follow("quest.home")
	Play.S.gear.merge({"cloak": "wolfCloak", "hood": "nasalHelm", "tunic": "mailShirt", "hands": "bracers", "shield": "ironShield"}, true)
	Play.S.dye = {"mailShirt": "madder"}
	Play.S.paint = "raven"
	for q in [["silver", 40], ["ironBar", 6], ["bodkinArrow", 12]]: Play.give(q[0], q[1], true)
	Trade.open("eadric")
	Trade.buy("eadric", "charcoal", 1)
	UI.shut()
	Play.wear()
	# a room with a chest, a claim stone, an altar
	var x := 378.0
	var z := 186.0
	var y := Land.height(x, z)
	await tp(x, z + 5.0, x, z)
	for q in [["claim3", 0, 0], ["altarO", -6, 2], ["hearth", 5, 0], ["chest", 3, 4], ["butch", -3, 6]]:
		if Build.place(q[0], x + q[1], Land.height(x + q[1], z + q[2]), z + q[2], 0.4) == null: say("!! %s not placed" % q[0])
	var chest = Play.pieces("chest")
	if chest:
		var c: Array = Play.chest(Play.chest_id(chest[0]))
		c[0] = {"it": "sailcloth", "n": 3}
	# what grows about him taken, as by hand
	await step(20)
	var took := 0
	for g in Gather.around(h().p.x, h().p.z, 30.0):
		if took < 5 and Gather.HAND.has(g.k) and g.k != "wreck" and not g.off:
			Gather.take(g, h())
			took += 1
	want(took > 1, "%d things taken by hand" % took)
	await step(20)
	Lying.add("leather", 2)
	await _hunt()
	await _old_man()
	Play.give("torch", 1, true)
	Play.S.torch_on = true
	Play.wear()
	await tp(x, z + 5.0, x, z)
	await secs(1.0)
	Play.S.c2["met"] = 1
	Play.S.nock = "bodkinArrow"
	Play.save()
	was = _sum()
	keys = Play.S.keys()
	say("saved: %s" % was)
	await pic("before", {"dist": 7.0, "pitch": 0.2})
	main.load_game(Play.slot)

## Three beasts he has killed: a wolf that lies there, a boar on the table with two cuts made, two deer on his shoulders.
func _hunt() -> void:
	var w := Beasts.make("wolf", h().p.x + 3.0, h().p.z, {"once": true})
	w.hurt(999.0, h().p, 1.4)
	var pigs := Beasts.list.filter(func(b): return b.k == "boar" and b.alive)
	var deer := Beasts.list.filter(func(b): return b.k == "deer" and b.alive)
	if not want(pigs.size() > 0 and deer.size() > 0, "%d boars and %d deer live" % [pigs.size(), deer.size()]): return
	var table = Play.pieces("butch")
	if not want(table and table.size() > 0, "a table stands"): return
	await _shoulder(pigs[0])
	Fight.lay(table[0])
	await secs(0.5)
	Fight.butcher()
	for i in 400:
		await step(1)
		if Fight._table.get("cut", 0) == 2: break
	Fight._next_cut = []
	await secs(1.0)
	want(Fight.on_table() != null and Fight._table.cut == 2, "broken off after two cuts it lies there still")
	await _shoulder(deer[0])
	Play.S.did["butchered:deer"] = 100      # and so many of them that he can have two
	await _shoulder(deer[1])
	want(Fight.loads() == [deer[1], deer[0]], "two deer are on his shoulders, the last one first")
	await secs(4.0)

## The Old Man felled in his field and not yet skinned.
func _old_man() -> void:
	var b: Foe = Ch1._old
	if not want(b != null, "the Old Man lives"): return
	await tp(b.p.x - 3.0, b.p.z, b.p.x, b.p.z)
	b.hurt(9999.0, h().p, 1.4)
	await secs(6.0)
	await _see_old("old_before")

func _see_old(n: String) -> void:
	var b: Foe = Ch1._old
	if b == null: return
	await tp(b.p.x - 3.0, b.p.z + 1.5, b.p.x, b.p.z)
	await secs(0.5)
	await pic(n, {"dist": 5.0, "pitch": 0.35, "yaw": 0.9})

## One killed beside him and taken on his back.
func _shoulder(b: Foe) -> void:
	b.p = h().p + Vector3(1.2, 0, 0)
	b.hurt(999.0, h().p, 1.0)
	await secs(2.0)
	Fight.take_up(b)
	await secs(1.5)
	want(Fight.carrying() == b, "the %s is on his back" % b.k)

## A save from before the beasts were kept is read as ever.
func _older() -> void:
	await step(10)
	var now := _sum()
	want(Fight.carrying() == null and Fight.on_table() == null and not h().heavy, "a save without the key: nothing on his back, nothing on the table")
	for k in was:
		if k in ["beasts", "herd", "bag", "health", "old", "chapter"]: continue
		if var_to_str(now.get(k)) != var_to_str(was[k]): want(false, "an older save: %s was %s, is %s" % [k, was[k], now.get(k)])
	want(h().ground, "an older save: he stands")
	await _see_old("old_older")
	Play.forget(Play.slot)

func _look() -> void:
	await step(10)
	var now := _sum()
	# what is not in Play.fresh() falls away when a save is opened
	var lost := keys.filter(func(k): return k != "when" and not Play.S.has(k))
	want(lost.is_empty() and Play.S.c2.get("met") == 1 and Play.nocked() == "bodkinArrow", "nothing kept has fallen away, chapter 2 and the arrow he chose are there: %s" % [lost])
	for k in was:
		var same := var_to_str(now.get(k)) == var_to_str(was[k])   # in the order of the keys, which a save does not keep
		want(same, "%s: %s" % [k, was[k]] if same else "%s was %s, is %s" % [k, was[k], now.get(k)])
	await secs(1.0)
	want(not h().down and h().ground, "he stands")
	await pic("after", {"dist": 7.0, "pitch": 0.2})
	await _see_old("old_after")
	# and they are of use: the deer set down and taken up, the boar cut to the end with the two cuts that were left
	var l := Fight.loads()
	if want(l.size() == 2, "both deer are on his shoulders"):
		want(l[0].fig.fall.on_him.place == "R" and l[1].fig.fall.on_him.place == "L", "the one he took up last over his right, the first over his left")
		Fight.set_down()
		await secs(1.5)
		want(Fight.carrying() == null and not h().heavy and Fight.body() != null, "they are set down, and can be taken up")
	var t = Fight.on_table()
	if t:
		await tp(t.x, t.z + 1.4, t.x, t.z)
		var had: int = Play.count("boarMeat")
		var from := Play.now
		Fight.butcher()
		for i in 600:
			await step(1)
			if Fight.on_table() == null and not Fight._cutting: break
		await secs(2.5)
		want(Play.count("boarMeat") > had, "the boar is cut up: %d meat, after %.1f s" % [Play.count("boarMeat") - had, Play.now - from])
	var d: Dictionary = Play.read(Play.slot)
	d.erase("bodies")
	d.c1.erase("om_lies")
	var f := FileAccess.open(Play.path(Play.slot), FileAccess.WRITE)
	f.store_string(var_to_str(d))
	f.close()
	was = _sum()
	main.load_game(Play.slot)

func _sum() -> Dictionary:
	var S: Dictionary = Play.S
	var o := {"name": S.name, "day": S.day.n, "hour": roundi(S.day.t), "season": S.season, "turned": S.turned, "health": roundi(S.hp), "runes": Runes.known(), "active": S.rune_on, "waiting": S.rune_wait.keys(), "gear": S.gear, "bag": bag(),
		"quests": S.quests, "in the book": Quests.open_list().map(func(q): return q.title), "follows": Quests.followed(), "step": S.q, "chapter": S.c1, "gone": S.gone.size(), "mended": S.mend.size(), "wears": str(h().wear)}
	o.dyed = [S.get("dye"), S.get("paint"), S.get("sheaf"), S.get("trade"), h().wear]
	o.at = "%.0f %.0f" % [h().p.x, h().p.z]
	o.torch = "%s, in his left hand: %s, light: %s" % [S.torch_on, h().in_hand.get("L"), h().torch_on]
	o.built = Build.pieces.map(func(p): return "%s %.1f %.1f" % [p.k, p.x, p.z])
	o.chests = S.chest.values().map(func(c): return c.filter(func(q): return q != null))
	o.boat = str(S.boat) if S.boat is String or S.boat == null else "%.0f %.0f" % [S.boat.x, S.boat.z] if S.boat is Dictionary and S.boat.has("x") else str(S.boat)
	o.seen = str(S.fog).length()
	# each joint of the one that lies there to the nearest centimetre, and as many of each kind as there were
	o.beasts = Fight.keep().map(func(q): return "%s %s%s %.1f %.1f cut %d %s" % [q.k, q.on, " first" if q.get("first") else "", q.at[0], q.at[1], q.get("cut", 0), Array(q.get("lies", PackedVector3Array())).map(func(v): return "%.2f %.2f %.2f" % [v.x, v.y, v.z])])
	o.beasts.sort()
	o.old = str(Array(Ch1._old.fig.fall.p).map(func(v): return "%.2f %.2f %.2f" % [v.x, v.y, v.z])) if Ch1._old and Ch1._old.fig.fall else "lives"
	o.herd = ["boar", "deer"].map(func(k): return Beasts.list.filter(func(b): return b.k == k).size())
	o.lying = S.lying.map(func(q): return "%.0f %.0f %s" % [q.x, q.z, q.its.keys()])
	return o
