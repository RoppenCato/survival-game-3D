extends Bot
## The craftsmen at his home (src/crafts.gd), played through: the butcher comes, is given his table and chest, beasts, and all he learns; Arnor his stone, and the rest. With pictures when out= is given.
##   T=300 GODOT="--headless --fixed-fps 60" LIGHT=1 sh tools/run.sh chapter=2 bot=crafts_test most=280

func words() -> Array:
	var o: Array = Play.S.quests.keys().filter(Crafts.is_)
	return o.map(func(k: String) -> String: return k + "=" + Play.S.quests[k].s)

func lay(k: String, x: float, z: float, a := 0.0) -> Variant:
	var s := HirdHome.stone()
	for i in 200:      # the nearest free ground to there
		var q := Vector2(x, z) + Vector2.from_angle(i * 2.4) * sqrt(i) * 0.45
		var g := {"k": k, "x": q.x, "y": Land.height(q.x, q.y), "z": q.y, "a": a}
		if Build.pieces.any(func(p: Variant) -> bool: return Vector2(p.x - q.x, p.z - q.y).length() < (2.6 if k in ["smokeH", "hookB"] else 1.7)): continue
		if not Things.near(q.x, q.y).filter(func(t: Array) -> bool: return Vector2(t[0], t[1]).distance_to(q) < t[2] + 1.3).is_empty(): continue
		if q.distance_to(s) > 24.0: continue
		return Build.place(k, q.x, g.y, q.y, a)
	return null

## He walks up to one of them and says what E says.
func speaks(who: String) -> Array:
	var b := Crafts.figure(who)
	var out := []
	for a: float in [0.0, 1.2, -1.2, 2.4, -2.4, PI]:
		await tp(b.x + sin(b.yaw + a) * 1.5, b.z + cos(b.yaw + a) * 1.5, b.x, b.z)
		await step(6)
		var o: Variant = Play.what()
		if o and o.label == "Talk" and o.get("who") == b:
			o.go.call()
			break
	await step(4)
	while Play.talk and out.size() < 14:
		out.append(Play.talk.t[Play.talk.i])
		tap(KEY_E)
		await step(8)
	await secs(0.7)
	return out

func day() -> void:
	Play.S.day.n = int(Play.S.day.n) + 1
	Play.S.day.t += 0.2
	await secs(2.0)

func gives(k: String) -> String:
	var t: Variant = Crafts.station("butcher")
	await tp(t.x + sin(t.a) * 1.4, t.z + cos(t.a) * 1.4, t.x, t.z)
	var b := Beasts.make(k, h().p.x + 1.0, h().p.z, {"once": true})
	b.hp = 0
	b.st = "dead"
	await secs(0.6)
	Fight.take_up(b)
	await until(func() -> bool: return Fight.carrying() != null, 3.0)
	await secs(1.0)
	var o: Variant = Play.what()
	if o == null: return "(nothing)"
	var l: String = o.label
	if l.begins_with("Leave it"): o.go.call()
	await step(8)
	return l

## part=late: all but what comes with copper and iron is taken as done, and that is played.
func late() -> void:
	var s := HirdHome.stone()
	await tp(s.x + 3.0, s.y + 3.0, s.x, s.y)
	await secs(2.0)
	Ch1.c().butcher = 2
	for k: String in ["butcher.table", "butcher.beasts", "butcher.knives", "butcher.smoke", "butcher.sausage", "smith.stone"]: Play.S.quests["craft." + k] = {"s": "done", "shown": []}
	lay("butch", s.x + 7.0, s.y - 7.0)
	var t: Variant = Crafts.station("butcher")
	lay("chest", t.x - 2.2, t.z)
	var g: Variant = lay("grindS", s.x - 7.0, s.y - 5.0)
	lay("chest", g.x + 1.8, g.z)
	Play.S.did["talk:arnor:copper"] = 1
	Play.S.held.copperBar = 1
	Play.S.slots[7] = {"it": "ironSword", "n": 1}
	Play.S.honed = {"ironSword": 1}
	Crafts.edges()
	for n: int in range(8, Play.S.slots.size()): Play.S.slots[n] = null
	await day()
	for id: String in ["edges", "forge", "temper"]:
		for i in 4: if Crafts.asked("smith") == "": await speaks("smith")
		if not want(Crafts.asked("smith") == id, "Arnor asks for %s: %s" % [id, words()]): return
		want(not Crafts.ready("smith"), "and has it not yet")
		for q: Dictionary in Crafts.step("smith", id).goals:
			if q.has("bring"): Play.give(q.bring, q.n, true)
			elif q.has("built"): lay(q.built, s.x - 9.0, s.y + 4.0)
			else: for i in int(q.n):
				Play.S.hand = 7
				Play.S.away = false
				var b := Beasts.make("boar", h().p.x + 4.0, h().p.z, {"once": true})
				await step(2)
				b.by_him = true
				Crafts.felled()
				Beasts.gone(b)
		await secs(1.0)
		want(Crafts.ready("smith"), "he has it: %s" % [Crafts.goals("smith", id)])
		await speaks("smith")
		want(Crafts.done("smith", id), "%s is done" % id)
		await day()
	Play.give("copperOre", 4, true)
	Play.give("charcoal", 4, true)
	Play.give("ironBar", 2, true)
	var pw: float = Play.ITEM.ironSword.pw
	for e: Dictionary in Crafts.offers("smith"): if e.id in ["bars", "hone.ironSword"]: want(Crafts.order("smith", e), "%s is left with him, for %s" % [e.title, e.c])
	await day()
	want(Play.ITEM.ironSword.pw > pw * 1.08, "tempered: %.2f, was %.2f" % [Play.ITEM.ironSword.pw, pw])
	want(Play.chest(Crafts.chest("smith")).any(func(q: Variant) -> bool: return q and q.it == "copperBar" and int(q.n) == 4), "four bars of four ore")
	Play.S.held.ironBar = 1
	await speaks("butcher")
	want(Crafts.asked("butcher") == "iron", "Styr asks for iron knives")
	for i in 4: if Crafts.asked("smith") == "": await speaks("smith")
	want(Crafts.asked("smith") == "knives", "and Arnor for the iron: %s" % [words()])
	Play.give("ironBar", 3, true)
	await secs(1.0)
	await speaks("smith")
	want(Play.count("ironKnives") == 1, "he has made them")
	await speaks("butcher")
	want(Crafts.done("butcher", "iron") and Crafts.times() == 3.0 and Play.count("ironKnives") == 0, "and Styr has them: three times")
	want(Crafts.offers("butcher").size() == 3, "he ties a feast roast")
	# what was worn is taken off, and comes back better
	Play.S.gear.tunic = "tunic"
	Play.give("leather", 2, true)
	Play.give("sinew", 1, true)
	var a := int(Play.ITEM.tunic.armour)
	var E := Crafts.offers("smith").filter(func(e: Dictionary) -> bool: return e.it == "tunic")
	if want(E.size() == 1 and Crafts.order("smith", E[0]), "his tunic off his back"):
		want(Play.S.gear.tunic == null, "he stands without it meanwhile")
		await day()
		want(int(Play.ITEM.tunic.armour) > a, "and it keeps off more: %d, was %d" % [int(Play.ITEM.tunic.armour), a])

func play() -> void:
	if main.args.get("part", "") == "late":
		await late()
		return
	Weather.set_kind("clear")
	Play.S.day.t = 9.0
	var s := HirdHome.stone()
	await tp(s.x + 3.0, s.y + 3.0, s.x, s.y)
	await secs(3.0)
	want(Crafts.lives("butcher") and Crafts.lives("smith"), "both live at his home")
	want(Crafts.mark("butcher") == "!", "the butcher has something to ask")
	await speaks("butcher")
	want(Crafts.asked("butcher") == "table", "he asks for a table: %s" % [words()])
	want(Crafts.tracked() == ["craft.butcher.table"], "and it stands at the side of the screen")
	want(Play.may_build("butch") and not Play.may_build("hookB"), "no hooks before he works")
	lay("butch", s.x + 7.0, s.y - 7.0)
	var t: Variant = Crafts.station("butcher")
	want(t != null and not Crafts.ready("butcher"), "a table alone is not enough")
	lay("chest", t.x - 2.2, t.z)
	await secs(1.0)
	want(Crafts.ready("butcher") and Crafts.mark("butcher") == "?", "a chest beside it, and he has what he needs: %s" % [Crafts.goals("butcher", "table")])
	await speaks("butcher")
	want(Crafts.works("butcher") and Play.may_build("hookB"), "he works now")
	want(Crafts.next("butcher") == "", "and asks nothing more today")
	want(Crafts.owner_of(Crafts.chest("butcher")) == "Styr", "the chest is his")
	want(await gives("boar") == "Leave it with Styr", "a boar is left with him")
	want(await gives("deer") == "Leave it with Styr", "and a deer")
	var third: String = await gives("wolf")
	want(Crafts.beasts().size() == 2 and not third.begins_with("Leave"), "not a third without hooks: %s" % third)
	if Fight.carrying(): Beasts.gone(Fight.carrying())
	Fight.hand_over()
	want(HirdHome.lives.butcher.e.can.has("h_carve"), "he has work to do")
	if main.args.has("out"): await pic("butcher", {"at": t})
	var was: float = Crafts.part(Crafts.beasts()[0])
	await secs(5.0)
	want(Crafts.part(Crafts.beasts()[0]) > was, "it goes on")
	await day()
	var C := Play.chest(Crafts.chest("butcher"))
	var got := {}
	for q: Variant in C: if q: got[q.it] = int(got.get(q.it, 0)) + int(q.n)
	want(Crafts.beasts().is_empty() and got.get("boarMeat", 0) >= 8 and got.get("venison", 0) >= 8, "a day later it lies in his chest: %s" % [got])
	# the rest of what he asks, by what it needs
	for id: String in ["beasts", "knives", "smoke", "sausage"]:
		Play.S.held.flint = 1
		Play.S.held.salt = 1
		await speaks("butcher")
		if not want(Crafts.asked("butcher") == id, "he asks for %s: %s" % [id, words()]): break
		for g: Dictionary in Crafts.step("butcher", id).goals:
			if g.has("bring"): Play.give(g.bring, g.n, true)
			elif g.has("count"): for i in int(g.n):
				if Crafts.beasts().size() >= Crafts.holds(): await day()
				await gives("boar")
			elif g.has("built"): lay(g.built, t.x, t.z + 3.5)
		await secs(1.2)
		want(Crafts.ready("butcher"), "and has it: %s" % [Crafts.goals("butcher", id)])
		await speaks("butcher")
		want(Crafts.done("butcher", id), "%s is done" % id)
		await day()
	want(Crafts.times() == 2.5 and Crafts.offers("butcher").size() == 2, "two and a half times, ham and sausage")
	lay("hookB", t.x + 3.2, t.z)
	for k: String in {"boarMeat": 8, "salt": 3, "wood": 4, "venison": 4}: Play.give(k, 8, true)
	for e: Dictionary in Crafts.offers("butcher"): want(Crafts.order("butcher", e), "%s is left with him" % e.title)
	want(Crafts.offers("butcher")[0].state == "full", "and his hands are full")
	for k: String in ["boar", "deer", "wolf", "boar", "deer"]: await gives(k)
	want(Crafts.beasts().size() == 5, "five beasts with the hooks")
	await secs(2.0)
	if main.args.has("out"):
		await pic("hooks", {"at": t})
		Crafts.open("butcher")
		await secs(0.6)
		await pic("board")
		UI.shut()
		await secs(0.5)
	# Arnor's
	if main.args.get("part", "") == "hooks": return
	await speaks("smith")
	for i in 3: if Crafts.asked("smith") == "": await speaks("smith")      # what the story has him say comes first
	want(Crafts.asked("smith") == "stone", "Arnor asks for a stone: %s" % [words()])
	var g: Variant = lay("grindS", s.x - 7.0, s.y - 5.0)
	if want(g != null, "it stands"): lay("chest", g.x + 1.8, g.z)
	await secs(1.0)
	await speaks("smith")
	want(Crafts.works("smith"), "he works")
	Play.S.slots[7] = {"it": "flintSword", "n": 1} if Play.ITEM.has("flintSword") else {"it": "ironSword", "n": 1}
	var it: String = Play.S.slots[7].it
	var pw: float = Play.ITEM[it].get("pw", 1.0)
	Play.give("leather", 8, true)
	Play.give("sinew", 4, true)
	var E := Crafts.offers("smith").filter(func(e: Dictionary) -> bool: return e.it == it)
	if want(E.size() == 1, "he can whet the %s" % it):
		want(Crafts.order("smith", E[0]), "and has it")
		if main.args.has("out"):
			Crafts.open("smith")
			await secs(0.6)
			await pic("smith")
			UI.shut()
		await day()
		want(Crafts.honed(it) == 1 and is_equal_approx(Play.ITEM[it].pw, pw * 1.1), "it bites a tenth harder: %.3f, was %.3f" % [Play.ITEM[it].pw, pw])
	var S := JSON.stringify(Play.S)
	Play.take_over(JSON.parse_string(S))
	Crafts.start()
	want(Crafts.honed(it) == 1 and is_equal_approx(Play.ITEM[it].pw, pw * 1.1) and Crafts.beasts().size() == 0, "a save keeps it, once and not twice")
	want(Play.S.crafts.butcher.out.is_empty() or Crafts.chest("butcher") != "", "nothing is lost: %s" % [Play.S.crafts.butcher.out])
	say("quests: %s" % [words()])
	for q: Variant in Play.S.quests.keys(): if Crafts.is_(q): UiLog.page(q)
