extends Bot
## Is everything as it was when a game is saved and opened again?   sh tools/play.sh saved all C:/folder
## The first leg lives a little and saves; the game is opened anew; the second leg looks. Saves go to user://trial_saves, never the player's own.

static var leg := 0
static var was := {}

func play() -> void:
	leg += 1
	if leg == 1: await _live()
	else: await _look()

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
	Play.S.lib = {"catFoot": 1, "bloodlust": 1}
	Play.S.bound = {"foot": "catFoot"}
	Play.S.runes.ar = 1
	Play.S.hp = 63.0
	Play.S.quests["quest.home"] = {"s": "open", "shown": [], "day": 6}
	Quests.follow("quest.home")
	Play.S.gear.cloak = "wolfCloak"
	Play.wear()
	# a room with a chest, a claim stone, an altar
	var x := 378.0
	var z := 186.0
	var y := Land.height(x, z)
	await tp(x, z + 5.0, x, z)
	for q in [["claim3", 0, 0], ["altarO", -6, 2], ["hearth", 5, 0], ["chest", 3, 4]]:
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
	Play.save()
	was = _sum()
	say("saved: %s" % was)
	await pic("before", {"dist": 7.0, "pitch": 0.2})
	main.load_game(Play.slot)

func _look() -> void:
	await step(10)
	var now := _sum()
	for k in was:
		var same := var_to_str(now.get(k)) == var_to_str(was[k])   # in the order of the keys, which a save does not keep
		want(same, "%s: %s" % [k, was[k]] if same else "%s was %s, is %s" % [k, was[k], now.get(k)])
	await secs(1.0)
	want(not h().down and h().ground, "he stands")
	await pic("after", {"dist": 7.0, "pitch": 0.2})
	Play.forget(Play.slot)

func _sum() -> Dictionary:
	var S: Dictionary = Play.S
	var o := {"name": S.name, "day": S.day.n, "hour": roundi(S.day.t), "season": S.season, "turned": S.turned, "health": roundi(S.hp), "library": S.lib, "awake": S.bound, "gifts": S.runes.keys(), "gear": S.gear, "bag": bag(),
		"quests": S.quests, "in the book": Quests.open_list().map(func(q): return q.title), "follows": Quests.followed(), "step": S.q, "chapter": S.c1, "gone": S.gone.size(), "mended": S.mend.size(), "wears": str(h().wear)}
	o.at = "%.0f %.0f" % [h().p.x, h().p.z]
	o.built = Build.pieces.map(func(p): return "%s %.1f %.1f" % [p.k, p.x, p.z])
	o.chests = S.chest.values().map(func(c): return c.filter(func(q): return q != null))
	o.boat = str(S.boat) if S.boat is String or S.boat == null else "%.0f %.0f" % [S.boat.x, S.boat.z] if S.boat is Dictionary and S.boat.has("x") else str(S.boat)
	o.seen = str(S.fog).length()
	o.lying = S.lying.map(func(q): return "%.0f %.0f %s" % [q.x, q.z, q.its.keys()])
	return o
