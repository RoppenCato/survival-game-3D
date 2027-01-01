extends Bot
## Food and drink (Robin, 2026-12-30: meals.gd):   GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=meals_test out=C:/folder
## One meal and one drink, the latest in force; what each small extra does; what a leap takes of his breath; how fast he mends in the wild and by a fire; an old save's dishes; no dish out of proportion.

func _eats(it: String) -> void:
	Play.S.slots[0] = {"it": it, "n": 3}
	Play.S.wait = {}
	Play._eat(0)

func _plain() -> void:
	Play.S.buffs = {}
	Play.S.gear.neck = null
	Play._hurt_at = -99.0

func play() -> void:
	Play.S.q = "free"
	Play.S.day.t = 11.0
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	await secs(0.5)
	_plain()
	want(Play.max_hp() == 60.0 and Play.max_st() == 80.0, "without a meal he is the weaker for it: %.0f and %.0f" % [Play.max_hp(), Play.max_st()])
	Play.S.hp = 40.0
	Play.S.st = 40.0
	_eats("roastBoar")
	want(Play.max_hp() == 100.0 and Play.S.hp == 80.0, "a roast: %.0f of %.0f" % [Play.S.hp, Play.max_hp()])
	_eats("boarStew")
	want(Play.max_hp() == 114.0 and Play.S.buffs.size() == 1 and Play.S.buffs.food.it == "boarStew", "a stew takes its place: %.0f, %s" % [Play.max_hp(), Play.S.buffs])
	_eats("grilledFish")
	want(Play.max_hp() == 92.0, "and so does the poorer fish: the latest counts, %.0f" % Play.max_hp())
	_eats("berryDrink")
	want(Play.max_st() == 100.0 and Play.max_hp() == 92.0 and Play.S.st == 60.0, "a drink has its own place: %.0f breath, %.0f health" % [Play.max_st(), Play.max_hp()])
	_eats("cider")
	want(Play.max_st() == 122.0 and Play.S.buffs.size() == 2, "a better one: %.0f" % Play.max_st())
	Play.S.hp = 20.0
	_eats("berries")
	want(Play.S.hp == 28.0 and Play.S.buffs.size() == 2, "berries are a mouthful, and take no place")
	Play.S.hp = Play.max_hp()
	var n: int = Play.S.slots[0].n
	_eats("grilledFish")
	want(Play.S.slots[0].n == 3, "whole, and the same fish in him: he keeps it")
	want(UiFacts.like("boarStew") == "grilledFish" and UiFacts.like("berryDrink") == "cider", "the card tells what would make room for it")
	print("  card: ", UiFacts.of("boarStew").rows, " ", UiFacts.buff("drink"))
	_plain()
	Play.S.hp = 60.0
	_eats("roastBoar")
	want(Play.S.hp == 100.0, "who was whole unfed is whole fed: %.0f" % Play.S.hp)
	# none out of proportion
	for k: String in Meals.FOOD:
		var F: Dictionary = Meals.FOOD[k]
		var ok: bool = F.get("hp", 0) <= 65 and F.get("st", 0) <= 45 and F.get("mend", 0) <= 2 and F.get("run", 0.0) <= 0.03 and F.get("leap", 0.0) <= 0.06 and F.get("wind", 0.0) <= 0.10 and F.get("ease", 0.0) <= 0.10
		if not ok or not Play.ITEM.has(k) or not Play.ITEM[k].has("food"): want(false, "%s is out of proportion, or not there" % k)
		if F.get("of") and not Play.RECIPES.any(func(r: Dictionary) -> bool: return r.it == k) and not Crafts.ORDERS.butcher.any(func(r: Dictionary) -> bool: return r.it == k): want(false, "%s cannot be made" % k)
	# how fast he mends
	_plain()
	await tp(-40, 60, -40, 70)
	Play.S.hp = 30.0
	await secs(10.0)
	want(absf(Play.S.hp - 32.0) < 0.2, "in the wild without a meal: %.1f in ten seconds" % (Play.S.hp - 30.0))
	_eats("boarStew")
	Play.S.hp = 30.0
	await secs(10.0)
	want(absf(Play.S.hp - 36.0) < 0.3, "with a stew in him: %.1f" % (Play.S.hp - 30.0))
	_plain()
	var f: Dictionary = Things.fire
	await tp(f.x + 1.6, f.z, f.x, f.z)
	Play.S.hp = 30.0
	await secs(10.0)
	want(absf(Play.S.hp - 40.0) < 0.6, "by a fire: %.1f" % (Play.S.hp - 30.0))
	Play.hurt()
	Play.S.hp = 30.0
	await secs(4.0)
	want(Play.S.hp < 30.1, "struck just now: nothing, %.1f" % (Play.S.hp - 30.0))
	# what running and leaping take
	_plain()
	await tp(-3, 40, -3, 100)
	var took := {}
	for how: String in ["runs", "runs and leaps", "sprints", "sprints and leaps"]:
		await tp(-3, 40, -40, 60)
		Play.S.st = 80.0
		await step(2)
		key(KEY_W)
		if how.begins_with("sprints"): key(KEY_SHIFT)
		var gone := 0.0
		var was: float = Play.S.st
		for i in 150:
			if i % 30 == 0 and how.ends_with("leaps"): tap(KEY_SPACE)
			await secs(1.0 / 30.0)
			gone += maxf(0.0, was - Play.S.st)
			was = Play.S.st
		took[how] = snappedf(gone, 0.1)
		key(KEY_W, false)
		key(KEY_SHIFT, false)
		await secs(0.5)
	print("  breath gone in five seconds: ", took)
	want(took.runs < 1.0 and absf(took["runs and leaps"] - 30.0) < 1.0 and took["sprints and leaps"] > took.sprints + 22.0, "a leap costs breath, at a run and at a sprint, and a sprint goes on taking it in the air")
	# how high, and how fast
	var high := {}
	for what: String in ["", "roseTea"]:
		_plain()
		if what: _eats(what)
		await tp(-3, 40, -3, 50)
		await secs(0.5)
		var y: float = h().p.y
		var top := y
		tap(KEY_SPACE)
		for i in 60:
			await step()
			top = maxf(top, h().p.y)
		high[what] = top - y
	want(absf(high.roseTea / high[""] - 1.06) < 0.02, "the tea lifts him: %.2f to %.2f m" % [high[""], high.roseTea])
	_plain()
	_eats("cider")
	want(absf(RuneGathering.quick() - 1.03) < 0.001, "cider quickens him")
	# an old save
	var old := {"buffs": {"roastVenison": {"hp": 10, "st": 22, "t": 300.0}, "boarStew": {"hp": 28, "st": 30, "t": 500.0}, "angelicaBroth": {"hp": 20, "st": 20, "t": 100.0}, "berries": {"hp": 0, "st": 0, "run": 0.15, "t": 50.0}, "bedC": {"hp": 20, "st": 30, "t": 90.0}}}
	Meals.read(old)
	want(old.buffs.size() == 4 and old.buffs.food.it == "boarStew" and old.buffs.drink.it == "angelicaBroth" and old.buffs.has("berries") and old.buffs.has("rested"), "an old save's dishes: " + ", ".join(old.buffs.keys()))
	Meals.read(old)
	want(old.buffs.food.it == "boarStew" and old.buffs.size() == 4, "read again it stays so")
	# the pots: every one of them teaches something, and what it teaches can be cooked
	# one dish to an island's pots, and one more by a quest there (Robin, 2026-12-30)
	for w: Array in [["brynjasmark", "dagnysnes", "torstensdal"], ["saltvik"], ["epleton", "humleby", "torgnes"], ["havrestad"], ["alderholt"], ["skuggaby"]]:
		var in_them := {}
		for k: String in w: for d: String in Meals.POTS[k]: in_them[d] = 1
		want(in_them.size() == 1, "%s: one dish in the pots: %s" % [w[0], in_them.keys()])
	var taught := {}
	for id: String in Tasks.TEACHES:
		if not Tasks.TEACHES[id].has("dish"): continue
		var isle: String = "the big island" if id in Tasks.HERE else "Saltvik" if Tasks.IN.get(id) == [3] else str(Tasks.text(id).water)
		want(not taught.has(isle), "%s teaches the one dish of %s: %s" % [id, isle, Tasks.TEACHES[id].dish])
		taught[isle] = id
		want(not Meals.POTS.values().any(func(L: Array) -> bool: return Tasks.TEACHES[id].dish in L), "and no pot has it")
	for k: String in Meals.POTS:
		for d: String in Meals.POTS[k]: if not Play.RECIPES.any(func(r: Dictionary) -> bool: return r.it == d and r.key == "d_" + d): want(false, "%s's pot: %s has no recipe" % [k, d])
	for q: Dictionary in Village.fires:
		if q.get("big"): print("  the pot at %.0f, %.0f: %s" % [q.x, q.z, ", ".join(Ch1._in_the_pot(q))])
