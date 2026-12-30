extends Bot
## The cooking board as he uses it:   sh tools/run.sh bot=play_cooking out=C:/folder   (the yard's fire: five roasts, a stew after them, taken half way, taken off, and the night)
func play() -> void:
	Play.S.q = "deer"
	Play.S.seen.builds = 1
	Play.S.day.t = 17.5
	for i in Play.SLOTS: Play.S.slots[i] = null
	for q in [["venison", 12], ["boarMeat", 3], ["mushroom", 5], ["berries", 40], ["salt", 3], ["roseroot", 4], ["fish", 3]]: Play.give(q[0], q[1], true)
	for k: String in Meals.FOOD: Play.S.held["d_" + k] = 1
	var f: Dictionary = Things.fire
	await secs(0.5)
	await idle()
	await tp(f.x + 1.2, f.z + 1.4, f.x, f.z)
	await secs(0.4)
	want(label() == "Cook at the fire", "E is for cooking: " + label())
	await use("Cook at the fire")
	await step(4)
	var m: UiMaking = UI.it.panels.bag.making
	want(UI.is_open() == "bag" and m.hearth == "yard" and UiMaking._known.all(func(r): return r.get("at") == "fire"), "the cooking board: %d dishes" % UiMaking._known.size())
	m.choose("roastVenison")
	m.many(5)
	await step(2)
	await pic("board")
	m._make()
	await step(2)
	want(Play.count("venison") == 7 and Cooking.rows("yard")[0].of == 5, "five are laid on, and paid: %d left" % Play.count("venison"))
	m.choose("boarStew")
	m.many(0)
	m._make()
	await secs(7.0)
	await pic("busy")
	UI.shut()
	await secs(0.5)
	await pic("fire")
	want(Cooking.rows("yard")[0].n == 1, "one is done after seven seconds: %d" % Cooking.rows("yard")[0].n)
	want(label() == "Take the roast", "it is there to take: " + label())
	await use("Take the roast")
	want(Play.count("roastVenison") == 1 and Cooking.rows("yard")[0].got == 1, "taken, and the others go on")
	want(label() == "Cook at the fire", "and the board is there again: " + label())
	await tp(f.x + 9.0, f.z + 5.0, f.x, f.z)
	await secs(0.3)
	await pic("far")
	await secs(18.0)
	want(Cooking.rows("yard")[0].n == 5 and Cooking.now("yard").it == "boarStew", "they are done while he is away, and the stew is next: %s" % [Cooking.rows("yard")])
	Cooking.off("yard", "boarStew")
	want(Play.count("boarMeat") == 3 and Play.count("mushroom") == 5, "taken off, it is all his again: " + bag())
	await tp(f.x + 1.2, f.z + 1.4, f.x, f.z)
	await secs(0.4)
	await pic("done")
	want(await use("Take the roast") and Play.count("roastVenison") == 5 and Play.S.cook.is_empty(), "all taken: " + bag())
	want(Play.S.did.has("cooked:roastVenison"), "and it is known that he has cooked")
	Cooking.lay("yard", Cooking.dishes().filter(func(r): return r.it == "healingDrink")[0], 2)
	await secs(0.5)
	await pic("pot")
	var id: String = "yard"
	var old := {"yard": {"it": "roastVenison", "t": 3.0}, "x": {"it": "roastBoar", "t": 15.0}}
	Cooking.read(old)
	want(old.yard.q[0].n == 0 and old.yard.q[0].c.has("venison") and old.x.q[0].n == 1, "a roast from an old save hangs there still: %s" % [old])
	await use("Cook at the fire")
	await tp(f.x + 7.0, f.z, f.x, f.z)
	await secs(0.5)
	want(UI.is_open() == "", "he goes from the fire, and the board shuts")
	id = ""
