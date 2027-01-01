extends Bot
## Chapter 1 in parts that do not wait for one another; what each has at its start is given it:   sh tools/run.sh bot=play1 only=village out=C:/folder
## parts: village back cave blot home altar arnor ice made mountain pines isles old pack ship

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", "village").split(",")
	Play.chapter_one()
	await step(5)
	await idle(8.0)      # he gets to his feet
	var kit: Array = Play.S.slots.duplicate(true)
	for p in parts:
		say("== " + p)
		# between the parts he has been home and emptied his bag: only what he set out with, and whole
		Play.S.slots = kit.duplicate(true)
		Play.S.hand = 0
		Play.S.hp = Play.max_hp()
		Play.wear()
		await call("_" + p)

func _hour(t: float) -> void:
	Play.S.day.t = t
	await step(2)

func _give(o: Dictionary) -> void:
	for k in o: Play.give(k, o[k], true)

## Set before somebody, near enough to talk.
func _to(who: String) -> Variant:
	var q = Folk.by_name(who)
	if q == null:
		say("!! nobody is called " + who)
		return null
	await tp(q.v.p.focus[0], q.v.p.focus[1])
	for i in 240:      # the village comes to life beside the game, in the computer's own time
		if q.v.on: break
		await get_tree().process_frame
		await step()
	await secs(0.5)
	for n in 4:      # another may stand by him just then, nearer, and would answer instead
		for a in [0.0, 0.7, -0.7, 1.5, -1.5, 2.3, -2.3, 3.1]:
			await tp(q.x + sin(q.yaw + a) * 1.4, q.z + cos(q.yaw + a) * 1.4, q.x, q.z)
			if dist(q.x, q.z) < 2.3 and label() == "Talk" and _answers() == q: return q
		await secs(2.0)
	var o = _answers()
	say("!! cannot reach %s: %.1f m, %s; he is at %s (%s, %s) at %.1f, %.1f, %.1f high, the hero %.1f, %.1f, %.1f high; who would answer: %s; %.1f o'clock" % [who, dist(q.x, q.z), label(), q.e.act if q.e else "-", q.st, q.spot.is_ if q.spot else "-", q.x, q.z, q.y, h().p.x, h().p.z, h().p.y, o.n if o else "nobody", Play.S.day.t])
	return q

## Whom E would speak to: one with a mark over his head comes before one who stands nearer (Bergljot and her berries, beside Grima).
func _answers() -> Variant: return Folk.near(h().p, h().yaw, Quests.marks().map(func(m): return m.get("q")))

func _speak(who: String) -> void:
	var q = await _to(who)
	await pic(who.replace(" ", ""), {"dist": 3.4, "pitch": 0.12})
	for i in 5:      # somebody else has come nearer meanwhile, and would answer instead
		if q == null or _answers() == q: break
		await secs(2.0)
		await _to(who)
	say(who + ":")
	await talk()

func _folk() -> String:
	return ", ".join(Folk.list.filter(func(q): return int(q.v.p.i) == 0).map(func(q): return "%s %s" % [q.n, q.st]))

func _village() -> void:
	await _hour(9.5)
	await to_green()
	await secs(3.0)
	say("folk: " + _folk())
	await pic("v1", {"dist": 9.0, "pitch": 0.3})
	for n in ["Old Aslak", "Hallveig", "Gorm", "Dagny", "Ketil", "Eyvind"]: await _speak(n)
	say("clues %s; over their heads %s; quests %s" % [Play.S.c1.get("clues"), Quests.marks().map(func(m): return m.id + m.w), Quests.open_list().map(func(q): return q.title)])
	want(Play.S.quests.has("quest.aslak.brother") and Play.S.quests.has("quest.village.blot"), "both quests opened")
	var fires: Array = Village.fires.filter(func(f): return f.get("big"))
	if fires:
		var f: Dictionary = fires[0]
		await tp(f.x + 1.9, f.z + 0.6, f.x, f.z)
		var by = _answers()
		say("by the pot: " + label() + ("" if by == null else "; %s is there, %.1f m off, at %s (%s), %s" % [by.n, by.d, by.e.act if by.e else "-", by.st, "asks for something" if Quests.marks().any(func(m): return is_same(m.get("q"), by)) else "asks for nothing"]))
		await talk("Taste")
		UI.shut()
		want(Play.S.did.has("learnt:dish"), "a dish learnt")
	Play.S.c1.aslak = 3
	_give({"wood": 30, "stone": 20, "rope": 4, "leather": 8, "wolfPelt": 4, "fiber": 30, "sinew": 2})
	await _speak("Old Aslak")
	await pic("shop")
	want(UI.is_open() == "store", "his board is open")
	await press_on("Learn")
	want(Play.S.held.has("l_ship"), "the shipwright's craft learnt")
	UI.shut()
	for p in ["map", "bag", "book"]:
		UI.open(p)
		await step(20)
		await pic(p)
		UI.shut()
	await _hour(20.4)
	await secs(18.0)
	await tp(green().x + 5.0, green().y + 6.0, green().x, green().y)
	await pic("evening", {"dist": 8.0, "pitch": 0.28})
	say("in the evening: " + _folk())

func _cave() -> void:
	await _hour(11.0)
	Play.S.c1.aslak = 1
	Play.S.slots[0] = {"it": "flintSpear", "n": 1}
	Play.wear()
	var m: Dictionary = Cave.MOUTH
	await tp(m.out.x, m.out.z + 2.5, m.x, m.z)
	await pic("mouth", {"dist": 8.0, "pitch": 0.2})
	say("at the mouth: " + label())
	if not await use("Go in"): await go(m.x, m.z - 0.7, 0.2, 5.0, func(): return Cave.inside())
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 6.0), "he is in"): return
	tap(KEY_T)
	await pic("in", {"dist": 5.0})
	var W: Array = Cave.path()
	var lost := 0
	for i in W.size():
		var ok := false
		for k in 8:      # wolves may keep him more than once; what only goes round him outside the torch's light holds nobody up: after five of them he walks on, as a player would
			ok = await go(W[i].x, W[i].z, 1.2, 14.0, _foe_near if k < 5 else Callable())
			if ok: break
			if k < 5 and _foe_near(): await _fight()
		if not ok:
			lost += 1
			say("!! point %d of the way not reached: at %.1f, %.1f, %.1f m from it; %s" % [i, h().p.x, h().p.z, Vector2(W[i].x - h().p.x, W[i].z - h().p.z).length(), Beasts.list.filter(func(f): return f.d < 12.0).map(func(f): return "%s %s %.1f" % [f.k, f.st, f.d])])
			await tp(W[i].x, W[i].z)
		if i % 3 == 1: await pic("way%d" % i, {"dist": 5.2, "pitch": 0.1})
	say("the way: %d points not reached, hp %.0f, wolves left %d" % [lost, Play.S.hp, Beasts.list.filter(func(b): return b.get("cave") and b.alive).size()])
	var H: Dictionary = Cave.hogni()
	await go(H.x + sin(H.yaw) * 1.7, H.z + cos(H.yaw) * 1.7, 0.6, 15.0)
	look(H.x, H.z)
	await step(5)
	await pic("hogni", {"dist": 3.4, "pitch": 0.2})
	await talk("Look closer")
	want(Play.count("adze") == 1 and Play.S.c1.aslak == 2, "Hogni's adze is his")
	var O: Dictionary = Cave.oak()
	await go(O.x, O.z, 2.0, 15.0)
	await use("Climb")
	want(await until(func(): return not Cave.inside() and UI.fading == null, 6.0), "out again at %.0f, %.0f" % [h().p.x, h().p.z])
	await pic("out", {"dist": 6.0})
	await _speak("Old Aslak")
	want(Play.S.did.has("gave:adze:aslak"), "the adze given")
	UI.shut()

func _foe_near() -> bool:
	return Beasts.list.any(func(b): return b.alive and not b.calm() and b.d < 7.0)

var lost_ := 0.0       ## what they have taken of him, that he was given back
func _fight() -> void:
	var t := 0
	lost_ = 0.0
	while t < 1100:
		var l: Array = Beasts.list.filter(func(b): return b.alive and not b.calm() and b.d < 10.0)
		if l.is_empty(): break
		l.sort_custom(func(a, b): return a.d < b.d)
		look(l[0].x, l[0].z)
		if l[0].d < 3.0 and t % 11 == 0: click()
		if Play.S.hp < 40.0:
			lost_ += 100.0 - Play.S.hp
			Play.S.hp = 100.0
		await step()
		t += 1

func _blot() -> void:
	Play.S.c1.blot = 1
	Play.did("talk:hallveig:wait")
	await _hour(15.0)
	var a: Dictionary = Ch1.altar()
	await tp(a.x + 12.0, a.z + 14.0, a.x, a.z)
	var b = Ch1.pack(a.x + 12.0, a.z + 14.0, 1)[0]
	b.x = a.x + 10.0
	b.z = a.z + 12.0
	b.hurt(999.0, h().p, 1.0)
	await secs(2.0)
	await tp(b.x + 0.8, b.z + 0.6, b.x, b.z)
	if not await use("Take it up"): say("!! cannot take the wolf up: " + label())
	await idle()
	await secs(0.5)
	await tp(a.x, a.z + 2.6, a.x, a.z)
	want(await use("Lay it on the altar"), "the wolf on the stones: " + label())
	while Play.talk:
		tap(KEY_E)
		await step(8)
	await secs(0.7)
	await pic("laid", {"dist": 5.0, "pitch": 0.25})
	if not want(await use("Wait for dusk"), "he waits for dusk: %s, blot %s, hour %.1f" % [label(), Play.S.c1.get("blot"), Play.S.day.t]): return
	await until(func(): return Ch1.riting(), 5.0)
	for i in 70:
		if not Ch1.riting(): break
		await secs(1.0)
		if i in [3, 7, 12, 19, 24, 32, 36, 40, 47, 48, 50, 58]: await pic("rite%d" % i)
	await take_ar()
	want(Play.S.runes.has("ar") and Play.S.did.has("rite"), "the first rune: %s" % [Play.S.runes])
	Ch1.morning()
	await _hour(9.0)
	await secs(4.0)
	await pic("autumn", {"dist": 9.0, "pitch": 0.25})
	await _to_the_butcher(a)

## What was given is taken up from the stones again and cut up on the butcher's table (Robin, 2026-12-31).
func _to_the_butcher(a: Variant) -> void:
	await tp(a.x + 0.6, a.z + 1.9, a.x, a.z)
	await secs(0.5)
	await pic("lies_after", {"dist": 5.0, "pitch": 0.3})
	if not want(await use("Take it up"), "the beast on the stones is his again: " + label()): return
	await secs(0.55)
	await pic("off_the_stones", {"dist": 4.5, "pitch": 0.25})
	await secs(1.4)
	want(Fight.carrying() != null and Offered._lie.is_empty() and Play.S.c1.lain.is_empty(), "on his shoulders, and nothing left on the stones")
	await pic("on_him_again", {"dist": 5.0, "pitch": 0.25})
	var all: Array = Things.tables + Play.pieces("butch")      # (the nearest, however high it lies: Play.near asks for one on his own level)
	all.sort_custom(func(p: Variant, q: Variant) -> bool: return dist(p.x, p.z) < dist(q.x, q.z))
	var t: Variant = all[0] if all else null
	if not want(t != null, "a butcher's table"): return
	await tp(t.x + sin(t.a) * 1.6, t.z + cos(t.a) * 1.6, t.x, t.z)
	await secs(0.4)
	var had := Play.count("wolfPelt") + Play.count("leather") + Play.count("boarMeat") + Play.count("venison") + Play.count("wolfMeat")
	want(await use("Lay it on the table"), "on the table: " + label())
	await secs(1.6)
	want(await use("Butcher it"), "cut up: " + label())
	await secs(6.0)
	want(Play.count("wolfPelt") + Play.count("leather") + Play.count("boarMeat") + Play.count("venison") + Play.count("wolfMeat") > had, "it gives what a beast gives")

func _home() -> void:
	await _hour(11.0)
	Play.S.c1.blot = 4
	Play.S.c1.aslak = 3
	Play.S.c1.loom = 1
	Play.S.held.l_ship = 1
	_give({"wood": 50, "stone": 40, "fiber": 40, "wolfBlood": 1, "timber": 20, "elmWood": 20, "flax": 12, "leather": 5})
	var s := _ground()
	var X := s.x
	var Z := s.y
	await tp(X, Z + 4.0, X, Z)
	say("may be built: " + ", ".join(["claim", "altarO", "loom", "butch", "slip", "logBig", "elmW"].filter(Play.may_build)))
	_put("claim", X, Z)
	await tp(X, Z + 1.6, X, Z)
	await use("Carve your name")
	await secs(6.0)
	await use("Pour blood")
	await idle()
	await secs(0.5)
	await use("Raise it")
	await idle()
	await secs(1.0)
	await pic("claim", {"dist": 5.0, "pitch": 0.2})
	want(Ch1.land() != null and Play.S.did.has("claimed"), "his stone stands")
	want(Play.may_build("butch"), "a butcher's table may be built on his ground")
	for q in [["altarO", -5, 1], ["loom", 4, -3], ["butch", 7, 0]]: _put(q[0], X + q[1], Z + q[2], 0.2)
	await step(10)
	await tp(X + 4.0, Z - 1.6, X + 4.0, Z - 3.0)
	want(label() == "Weave", "at the loom: " + label())
	await make("sailcloth")
	await tp(X - 1.0, Z + 9.0, X - 3.0, Z)
	await pic("home", {"dist": 9.0, "pitch": 0.3})

## Level open ground on the big island, off anybody's land.
func _ground() -> Vector2:
	for r in range(76, 200, 6):
		for i in 24:
			var x := green().x + sin(i * 0.262) * r
			var z := green().y + 3.0 + cos(i * 0.262) * r
			if Land.coast(x, z) < 25.0 or Ch1.refuse({"k": "claim", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}): continue
			var y := Land.height(x, z)
			var flat := true
			for q in [[7, 0], [-7, 0], [0, 7], [0, -7], [6, 0], [5, 1], [5, -1], [7, 1], [7, -1]]:      # (the last five: where _arnor builds, and his walls have no footing)
				if absf(Land.height(x + q[0], z + q[1]) - y) > (0.9 if 0 in q and q[0] != 6 else 0.35) or not main.clear(x + q[0], z + q[1]): flat = false
			if flat and main.clear(x, z):
				say("ground at %.0f, %.0f" % [x, z])
				return Vector2(x, z)
	say("!! no level ground")
	return green() + Vector2(-48, 43)

func _put(k: String, x: float, z: float, a := 0.0) -> void:
	var g := {"k": k, "x": x, "y": Land.height(x, z), "z": z, "a": a}
	var no := Ch1.refuse(g)
	if no: say("!! %s refused: %s" % [k, no])
	elif Build.place(k, x, g.y, z, a) == null: say("!! %s could not be placed" % k)

## The altar of his own: a beast on it, the storm, a stone taken, the season turned; then the stones behind it, one of which shows him its rune.
func _altar() -> void:
	Play.S.c1.merge({"blot": 4, "autumn": 1}, true)
	Play.S.season = "autumn"
	Play.S.turned = 1
	var s := _ground()
	var X := s.x
	var Z := s.y
	_put("altarO", X, Z)
	_put("hearth", X + 4.0, Z - 1.0)
	await _hour(16.0)
	await _bring("deer", X, Z)
	want(label() == "Lay it on the altar", "at his stones with a deer: " + label())
	await use("Lay it on the altar")
	want(not Play.S.c1.has("own"), "too early in the season, nothing is laid")
	Play.S.day.n = 8
	await use("Lay it on the altar")
	want(Play.S.c1.has("own"), "the deer lies on the stones")
	await idle()
	if not want(await use("Hold the blót"), "he holds the blót: " + label()): return
	await until(func(): return Runes.riting(), 5.0)
	await secs(3.0)
	await pic("own0")
	await secs(8.0)
	await pic("own1")
	want(await stones_up(), "the stones stand and wait")
	var up := Rite.up
	want(up.size() == Runes.OFFERS.deer, "two stones for a deer: %s" % [up.map(func(e): return e.id)])
	await tp(up[1].at.x + 0.3, up[1].at.z + 1.1, up[1].at.x, up[1].at.z)
	await pic("own2", {"dist": 4.6, "pitch": 0.16})
	var id: String = up[1].id
	want(await use("Take"), "he takes " + id)
	await secs(1.0)
	await pic("own3", {"dist": 6.0, "pitch": 0.12})
	await until(func(): return not Runes.riting(), 24.0)
	want(Runes.on(id), "it is his and active: %s" % [Play.S.rune_on])
	Ch1.morning()
	want(Play.S.season == "winter", "winter by morning")
	await _hour(10.0)
	await _to_the_butcher({"x": X, "z": Z})
	for q: String in Runes.DEF: Play.S.runes[q] = 1
	await secs(3.0)
	await tp(X + 2.0, Z - 6.0, X, Z)
	await pic("own4", {"dist": 5.0, "pitch": 0.25})
	var other: Array = Runes._shelf.filter(func(q): return not Runes.on(q[0]))[0]
	await tp(other[2].x + 0.1, other[2].z - 0.45, other[2].x, other[2].z)
	await pic("own5", {"dist": 3.5, "pitch": 0.2})
	want(label() == Runes.called(other[0]), "he stands at %s: %s" % [other[0], label()])
	tap(KEY_E)
	await secs(0.5)
	want(UI.is_open() != "" and UiRuneFlap.chosen == other[0], "and the board opens at it: %s" % UiRuneFlap.chosen)
	await pic("own6")
	UI.shut()

## Everything that can be made, made once where it is made, and worn or held if it can be.
func _made() -> void:
	await _hour(11.0)
	var s := _ground()
	for q in [["bench", -1.6, 0], ["hearth", 1.4, 0.4], ["loom", 0, -1.7], ["charClamp", -1.9, 2.2], ["furnace", 1.9, 2.2], ["anvil", 0, 2.2], ["smithHearth", 0.2, 3.9]]:
		if Build.place(q[0], s.x + q[1], Land.height(s.x + q[1], s.y + q[2]), s.y + q[2], 0.0) == null: say("!! %s not placed" % q[0])
	await tp(s.x, s.y + 0.4, s.x, s.y - 4.0)
	var made := []
	for r in Play.RECIPES:
		Play.S.held[r.key] = 1
		if r.has("need"): Play.S.held[r.need] = 1
		Play.S.slots.fill(null)
		Play.S.gear.erase("quiver" if r.it == "quiver" else "")
		for k in r.c: Play.give(k, int(r.c[k]), true)
		if not Play.by_what(r):
			say("!! %s is made at the %s, and none is near" % [r.it, r.at])
			continue
		var had: int = Play.count(r.it)
		if not Play.make(r):
			say("!! %s is not made: has %s, worn %s" % [r.it, bag(), Play.S.gear])
			continue
		await step()
		if r.get("at") == "fire":
			Cooking.done_all()
			Cooking.take(Play.by_fire().id)
		if Play.count(r.it) <= had and not Play.S.gear.values().has(r.it): say("!! %s made, but he has none" % r.it)
		var kind: String = Play.ITEM[r.it].get("hand", "")
		if kind and Play.S.slots[0] and Play.S.slots[0].it == r.it:
			Play.S.hand = 0
			Play.S.away = false
			Play.wear()
			await step(4)
			if h().in_hand.get("R") == null and h().in_hand.get("L") == null: say("!! %s is not seen in his hand" % r.it)
		made.append(r.it)
	say("made %d of %d: %s" % [made.size(), Play.RECIPES.size(), ", ".join(made)])
	for q in [["wolf", {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak", "shield": "shield"}], ["bear", {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "cloak": "bearCape"}]]:
		Play.S.gear = q[1].duplicate()
		Play.S.slots[0] = {"it": "flintSpear", "n": 1}
		Play.S.hand = 0
		Play.wear()
		await secs(1.0)
		await pic("wear_" + q[0], {"dist": 3.2, "pitch": 0.1, "yaw": 2.7})

## Winter: out on the ice, standing on thin ice, through it, the cold, out again; a hole cut and fished through.
func _ice() -> void:
	await _hour(12.0)
	Play.S.season = "winter"
	Sky3.set_season("winter", true)
	await until(func(): return Ice._job < 0 and Ice.at(-30.0, 0.0) >= 0.0, 6.0)
	# from the beach east of the wreck's island: thick ice, then the nearest thin
	var from := Vector2.ZERO
	var thin := Vector2.ZERO
	for i in 72:
		var u := Vector2(sin(i * 0.0873), cos(i * 0.0873))
		var shore := 0.0
		for r in range(20, 150):
			if Land.coast(u.x * r, u.y * r) < -1.0:
				shore = r
				break
		if shore == 0.0: continue
		for r in range(int(shore), int(shore) + 90):
			var th := Ice.at(u.x * r, u.y * r)
			if thin == Vector2.ZERO and th > 0.16 and th < 0.24:
				from = u * (shore + 3.0)
				thin = u * r
		if thin != Vector2.ZERO: break
	say("ice by the shore %.2f, thin %.2f at %.0f, %.0f, %.0f m out" % [Ice.at(from.x, from.y), Ice.at(thin.x, thin.y), thin.x, thin.y, Ice.off(thin.x, thin.y)])
	await tp(from.x, from.y, thin.x, thin.y)
	await secs(1.0)
	want(Ice.over() and not h().swim, "he stands on the ice, %.2f over the sea" % h().p.y)
	await pic("ice", {"dist": 5.0, "pitch": 0.2})
	await hand("stoneAxe")
	want(await use("Cut a hole in the ice"), "an axe cuts a hole: " + label())
	await secs(3.5)
	want(Ice.holes.size() == 1, "%d hole" % Ice.holes.size())
	await pic("hole", {"dist": 3.6, "pitch": 0.45, "yaw": 0.7})
	Play.give("rod", 1, true)
	await hand("rod")
	click()
	await secs(2.0)
	want(Fish.state() != null and Fish.state().hole, "the line goes down through it")
	await pic("line", {"dist": 3.6, "pitch": 0.3, "yaw": 0.7})
	var got := Play.count("fish")
	await until(func(): return Fish.state() == null or Fish.state().bite > 0.0, 30.0)
	await fish_led()
	await secs(3.5)
	want(Play.count("fish") > got, "a fish through the ice")
	say("fish: %d" % (Play.count("fish") - got))
	# standing on thin ice is safe, moving is not
	Play.S.hp = 100.0
	await tp(thin.x, thin.y, 0.0, 0.0)
	await secs(4.0)
	want(Ice.over(), "he stands on ice of %.2f for four seconds" % Ice.at(h().p.x, h().p.z))
	var u := thin.normalized()
	look(h().p.x - u.y * 30.0, h().p.z + u.x * 30.0)
	key(KEY_W)
	var t := 0.0
	var most := 0.0
	while not h().swim and t < 20.0:      # to and fro on the same thin place
		if int(t / 0.7) % 2: look(h().p.x + u.y * 30.0, h().p.z - u.x * 30.0)
		else: look(h().p.x - u.y * 30.0, h().p.z + u.x * 30.0)
		await step()
		most = maxf(most, Ice.strain)
		t += F
	key(KEY_W, false)
	want(h().swim, "the ice gives way after %.1f s of running (6 without the fish through the ice, 11 with), health %.0f, strain %.2f" % [t, Play.S.hp, most])
	await secs(0.6)
	await pic("through", {"dist": 5.0, "pitch": 0.35})
	var firm := Vector2.ZERO      # the nearest ice that holds
	for r in range(2, 40):
		for i in 24:
			var q := Vector2(h().p.x + sin(i * 0.262) * r, h().p.z + cos(i * 0.262) * r)
			if firm == Vector2.ZERO and Ice.at(q.x, q.y) >= 0.34: firm = q
	say("ice that holds lies %.0f m off" % firm.distance_to(Vector2(h().p.x, h().p.z)))
	key(KEY_W)
	t = 0.0
	while h().swim and t < 25.0:
		look(firm.x, firm.y)
		await step()
		t += F
	key(KEY_W, false)
	want(not h().swim and not h().down, "out again after %.1f s, health %.0f" % [t, Play.S.hp])
	await secs(0.5)
	await pic("out", {"dist": 5.0, "pitch": 0.25})
	want(Boat.near(Vector3(Boat.b.x, 0, Boat.b.z)) == null if Boat.b else true, "the boat lies frozen in")
	Sky3.set_season(Play.S.season, true)

## The mountain: the lookout, the roseroot and its drink.
func _mountain() -> void:
	await _hour(10.0)
	var L := Ch1.LOOKOUT
	await tp(L.x + 1.6, L.y + 1.2, L.x, L.y)
	await until(func(): return Play.S.c1.has("look"), 4.0)
	await secs(1.5)
	await pic("lookout", {"dist": 6.0, "pitch": 0.12})
	want(Play.S.c1.has("look") and Play.S.high.has("home.1"), "he has been at the lookout: the big island is on his map")
	await tp(L.x, L.y + 6.0)
	await step(20)
	var l := near(func(g): return g.k == "roseroot")
	want(l.size() > 0, "roseroot on the mountain: %d near" % l.size())
	for i in mini(3, l.size()):
		await tp(l[i].x + 0.8, l[i].z + 0.4, l[i].x, l[i].z)
		await use("Pick the roseroot")
		await secs(0.4)
	want(Play.count("roseroot") > 1, "%d roseroot" % Play.count("roseroot"))
	Play.S.held.roseroot = 1
	Play.give("berries", 4, true)
	var f: Dictionary = Village.fires.filter(func(q): return q.get("big"))[0]
	await tp(f.x + 1.9, f.z + 0.6, f.x, f.z)
	await step(5)
	want(Play.by_fire() != null, "at the village's fire")
	var drink := ""
	for r in Play.RECIPES:
		if r.c.has("roseroot"): drink = r.it
	if drink and await make(drink):
		Play.S.hp = 15.0
		for i in Play.SLOTS:
			if Play.S.slots[i] and Play.S.slots[i].it == drink:
				Play.use(i)
				break
		await secs(2.0)
		want(Play.S.hp >= Play.max_hp() - 0.5, "the drink took him from 15 to %.0f" % Play.S.hp)

## An old pine: the stone axe does not bite, the flint axe does, and it gives timber.
func _pines() -> void:
	await _hour(12.0)
	_give({"flintAxe": 1})
	var where = null
	for g in Things.grow:
		if g.k == "tree" and g.sp == "oldPine" and not g.off: where = g
	if where == null:
		say("!! no old pine anywhere")
		return
	await tp(where.x + 1.4, where.z + 1.0, where.x, where.z)
	await step(20)
	await hand("stoneAxe")
	var was: float = where.hp
	click()
	await secs(1.2)
	want(where.hp >= was, "a stone axe does not bite an old pine")
	await wood(1, "timber", "oldPine", 0.0)
	want(Play.count("timber") > 0, "timber: %d" % Play.count("timber"))
	await pic("pine", {"dist": 7.0, "pitch": 0.2})

## A house of his own on his own ground, and Arnor comes over the morning after.
func _arnor() -> void:
	await _hour(15.0)
	Play.S.c1.merge({"blot": 4, "autumn": 1}, true)
	Play.S.q = "done"
	for p in Build.pieces.duplicate():      # the ground he took in the part before, if any
		if p.k == "claim3": Build.take(p)
	var s := _ground()
	var y := Land.height(s.x, s.y)
	_put("claim3", s.x, s.y)
	# four walls and a lid on them: a bed under a roof, a fire before it
	var bx := s.x + 6.0
	for q in [[0, -1, 0.0], [0, 1, 0.0], [-1, 0, PI / 2.0], [1, 0, PI / 2.0]]:
		if Build.place("wall", bx + q[0], y, s.y + q[1], q[2]) == null: say("a wall does not stand on this ground")
	var lid := 0.0
	for up in [2.0, 2.4, 2.9, 3.0]:
		if lid == 0.0 and Build.place("floor", bx, y + up, s.y, 0.0): lid = up
	want(lid > 0.0, "a lid on the walls at %.1f" % lid)
	_put("bed", bx, s.y)
	_put("hearth", s.x + 2.4, s.y + 3.0)
	await step(20)
	if not want(Ch1.home() != null, "it is a home"): return
	Play.S.day.n += 1
	Ch1.morning()
	await _hour(8.0)
	want(Play.S.c1.has("arnor"), "Arnor is on his way over: %s" % [Play.S.c1.get("arnor_at")])
	var A = main.smith
	for i in 40:      # he goes when nobody sees him, at a chance of one in a second (Play.step): three seconds were too few one time in twenty
		await secs(0.5)
		if A.at == "home": break
	want(Vector2(A.x - s.x, A.z - s.y).length() < 12.0, "Arnor stands %.0f m from the stone" % Vector2(A.x - s.x, A.z - s.y).length())
	await tp(A.x + sin(A.yaw) * 1.6, A.z + cos(A.yaw) * 1.6, A.x, A.z)
	await pic("arnor", {"dist": 4.0, "pitch": 0.15})
	say("he stands %.0f m from the stone, prompt %s" % [Vector2(A.x - s.x, A.z - s.y).length(), label()])
	await talk()
	await talk()
	want(Play.S.c1.arnor >= 2, "he has said he stays: %s" % [Play.S.c1.arnor])

## A beast felled and taken up, a few steps from there.
func _bring(k: String, x: float, z: float) -> void:
	await tp(x + 8.0, z + 9.0, x, z)
	var b = Beasts.make(k, x + 9.0, z + 8.0, {"once": true})
	b.hurt(999.0, h().p, 1.0)
	await secs(2.0)
	await tp(b.x + 0.8, b.z + 0.6, b.x, b.z)
	if not await use("Take it up"): say("!! cannot take the %s up: %s" % [k, label()])
	await idle()
	await secs(0.5)
	await tp(x, z + 2.6, x, z)

func _isles() -> void:
	await _hour(10.0)
	_give({"flint": 20, "wolfPelt": 6, "leather": 12, "wood": 10, "fiber": 10})
	await _speak("Jorunn")
	await pic("swap")
	await press_on("Swap")
	want(Play.count("salt") > 0, "salt for flint: %d" % Play.count("salt"))
	UI.shut()
	await _speak("Gamli")
	await make("rod")
	await _speak("Gamli")
	want(Play.S.c1.get("gamli") == 2, "Gamli's lesson")
	await hand("rod")
	var e: Dictionary = Village.places.filter(func(p): return int(p.i) == 5)[0].pier
	await tp(e.x - e.dx, e.z - e.dz, e.x + e.dx * 10.0, e.z + e.dz * 10.0)
	for go in 9:      # the perch, what comes by chance, and the pike he turns
		if not await fish_one(): say("it got away")
		if Gamli.stage() == "soup": break
	want(Play.count("fish") > 0 and Gamli.stage() == "soup", "the perch and the small pike")
	await secs(12.0)
	Fish.stop()
	await tp(Gamli.PIER.x - 4.25, Gamli.PIER.y - 36.75, Gamli.FIRE.x, Gamli.FIRE.y)
	await secs(40.0)      # he goes up to his fire
	await _speak("Gamli")
	want(Play.S.held.has("l_soup") and Gamli.stage() == "done", "the soup, and how it is made")

func _old() -> void:
	await _hour(10.0)
	await to_green(4, 14.0)
	await secs(2.0)
	await pic("ruin", {"dist": 10.0, "pitch": 0.25})
	var o = Ch1.old_man()
	if not want(o != null, "the Old Man is on his island"): return
	Play.S.slots[0] = {"it": "flintSpear", "n": 1}
	Play.S.hand = 0
	Play.wear()
	var from := Vector2(14.0, 6.0)            # from a side with open ground between: in a made world a burnt house may stand there
	for k in 12:
		var v := Vector2(14.0, 6.0).rotated(k * TAU / 12.0)
		if range(2, 10).any(func(i): return Things.walls_near(o.x + v.x * i / 8.0, o.z + v.y * i / 8.0).any(func(w): return Geometry2D.get_closest_point_to_segment(Vector2(o.x, o.z) + v * i / 8.0, Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(o.x, o.z) + v * i / 8.0) < 2.5)): continue
		from = v
		break
	await tp(o.x + from.x, o.z + from.y, o.x, o.z)
	await secs(1.5)
	await pic("bear", {"dist": 6.0, "pitch": 0.12})
	var lost := 0.0
	var saved := 0
	var hp: float = Play.S.hp
	var t := 0
	while o.alive and t < 3600:
		t += 1
		look(o.x, o.z)
		key(KEY_W, o.d > 2.6 and o.st != "wind")
		if o.st == "wind" and o.d < 5.0 and o.t > 0.16 and o.t < 0.2: button(MOUSE_BUTTON_RIGHT)
		if o.st == "rest": button(MOUSE_BUTTON_RIGHT, false)
		if t % 14 == 0 and o.st in ["rest", "close"] and o.d < 3.6: click()
		lost += maxf(0.0, hp - Play.S.hp)
		if Play.S.hp < 45.0:
			Play.S.hp = 100.0
			saved += 1
		hp = Play.S.hp
		if t in [120, 260]: await pic("bear%d" % t, {"dist": 6.0, "pitch": 0.12})
		await step()
	key(KEY_W, false)
	button(MOUSE_BUTTON_RIGHT, false)
	want(not o.alive, "the Old Man is down after %.0f s; he struck for %.0f, healed %d times" % [t * F, lost, saved])
	await secs(2.0)
	await tp(o.x + 1.8, o.z + 1.4, o.x, o.z)
	await use("Skin the Old Man")
	await secs(6.0)
	want(Play.count("bearPelt") > 0, "his hide: " + bag())
	var r = Play.S.c1.get("om_at")
	if r:
		await tp(r[0] + 1.0, r[1] + 1.0, r[0], r[1])
		await talk("Take up the stone")
	want(Play.S.runes.has("strong"), "Bear strength")

func _pack() -> void:
	await _hour(22.5)
	var far := Vector2(560, 100) if Waters.world == "" else _far_off()
	await tp(far.x, far.y, far.x - 60.0, far.y)
	var P := Ch1.pack(far.x, far.y, 3)
	want(P.size() == 3, "a pack of three")
	await secs(8.0)
	await pic("pack", {"dist": 6.0, "pitch": 0.15})
	say("they are " + ", ".join(P.map(func(b): return "%s at %.0f" % [b.st, b.d])))
	say("health after eight seconds of standing there: %.0f" % Play.S.hp)
	Play.S.hp = Play.max_hp()      # he has eaten nothing: more than this goes by itself
	Play.S.torch_on = true
	Play.wear()
	await secs(2.5)      # they draw off
	await pic("torch", {"dist": 5.0, "pitch": 0.15})
	var lit: float = Play.S.hp
	var nearest := 99.0
	var had := lit
	for i in 300:
		await step()
		for b in P: nearest = minf(nearest, b.d)
		if Play.S.hp < had: say("struck for %.0f; near him: %s" % [had - Play.S.hp, ", ".join(Beasts.list.filter(func(b): return b.d < 14.0).map(func(b): return "%s %s at %.1f%s" % [b.k, b.st, b.d, " of the pack" if b in P else ""]))])
		had = Play.S.hp
	want(nearest > 2.2 and Play.S.hp >= lit, "with the torch held none came nearer than %.1f m, health %.0f to %.0f" % [nearest, lit, Play.S.hp])
	Play.S.hp = 100.0
	Play.S.torch_on = false
	Play.wear()
	Play.S.slots[0] = {"it": "flintSpear", "n": 1}
	Play.S.hand = 0
	Play.wear()
	var hp: float = Play.S.hp
	await _fight()
	say("the fight: %d dead, they struck him for %.0f, hp %.0f" % [P.filter(func(b): return not b.alive).size(), lost_ + hp - Play.S.hp, Play.S.hp])
	await _hour(5.0)
	await secs(4.0)

## On the big island, far from every village, on level ground.
func _far_off() -> Vector2:
	var l: Dictionary = Data.home().lands[1]
	for i in 900:
		var r: float = l.r * sqrt((i + 0.5) / 900.0)
		var q := Vector2(l.cx + sin(i * 2.4) * r, l.cz + cos(i * 2.4) * r)
		if Land.coast(q.x, q.y) < 50.0 or Village.place_at(q.x, q.y, 110) or not main.clear(q.x, q.y): continue
		if [Vector2(20, 0), Vector2(-20, 0), Vector2(0, 20), Vector2(0, -20)].all(func(s: Vector2) -> bool: return absf(Land.height(q.x + s.x, q.y + s.y) - Land.height(q.x, q.y)) < 3.0): return q
	return green() + Vector2(120, 0)

func _ship() -> void:
	await _hour(11.0)
	Play.S.c1.blot = 4
	Play.S.c1.aslak = 4
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	var g := a_shore(green(), 60, 260, 1.6)
	if not want(not g.is_empty(), "a beach for the slip"): return
	Build.place("slip", g.x, g.y, g.z, g.a)
	_give({"timber": 30, "wood": 50, "rope": 10, "salt": 12, "sailcloth": 8, "fish": 10, "leather": 8, "tar": 4})
	await tp(g.x + cos(g.a) * 2.8, g.z - sin(g.a) * 2.8, g.x, g.z)
	for i in 3:
		want(await shipwright(i + 1), "stage %d" % (i + 1))
		await pic("slip%d" % i, {"dist": 11.0, "pitch": 0.3})
	want(Ship.stage() == 3, "she is built")
	var b = Ship.at()
	if b == null:
		say("!! she does not lie in the water")
		return
	await secs(2.0)
	await pic("afloat", {"dist": 14.0, "pitch": 0.25})
	Ship.board()
	await secs(1.0)
	want(Play.S.aboard > 0, "aboard")
	for i in 2:
		tap(KEY_W)
		await secs(4.0)
		await pic("sail%d" % i, {"dist": 12.0, "pitch": 0.2, "yaw": 0.7 - i * 1.5})
	say("speed %.1f at %.0f, %.0f" % [b.v, b.x, b.z])
	if main.args.has("from"):      # from=x,z,yaw: only from there on
		var q: PackedStringArray = main.args.from.split(",")
		b.x = float(q[0])
		b.z = float(q[1])
		b.yaw = float(q[2])
	var goal: float = b.yaw
	for t in 9000:      # straight into the wind the faering makes some 4 m a second
		if Play.S.c1.get("sailed"): break
		if t % 15 == 0:
			goal = _open_way(b, goal)
			if b.sail < 2: tap(KEY_W)
		var d := wrapf(goal - b.yaw, -PI, PI)
		key(KEY_A, d > 0.15)
		key(KEY_D, d < -0.15)
		await step()
		if main.args.has("from") and t % 100 == 0: say("   . %.1f, %.1f yaw %.2f goal %.2f v %.1f" % [b.x, b.z, b.yaw, goal, b.v])
		if t % 900 == 899: say("   she is at %.0f, %.0f, speed %.1f, %.0f m from land" % [b.x, b.z, b.v, -Land.coast(b.x, b.z)])
	want(Play.S.did.has("sailed"), "past the last island")
	await secs(3.0)
	await pic("end")

## The way over the most open water.
var _sea := {}      # Vector2i, cells of 25 m of open water: how many cells from there to where home water ends

## As a man with a map in his head steers: from every open water he knows the shortest way out between the islands (greedily "where it is widest" went round and round north of home).
func _open_way(b: Variant, held := NAN) -> float:
	const C := 25.0
	if _sea.is_empty():
		var open := {}
		var all: Array = Waters.it.chart      # the sheet of the map, and as much again beyond it as one sails before home water ends
		for x in range(floori(all[0] / C) - 18, ceili((all[0] + all[2]) / C) + 18):
			for z in range(floori(all[1] / C) - 18, ceili((all[1] + all[2]) / C) + 18):
				if Land.coast(x * C, z * C) < -16.0: open[Vector2i(x, z)] = true
		var ring: Array = open.keys().filter(func(q): return Land.coast(q.x * C, q.y * C) < -Ship.OUT - 10.0)
		for q in ring: _sea[q] = 0.0
		while ring:
			var next := []
			for q: Vector2i in ring:
				for s in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if open.has(q + s) and not _sea.has(q + s):
						_sea[q + s] = _sea[q] + 1.0
						next.append(q + s)
			ring = next
	if is_nan(held): held = b.yaw
	var best: float = held
	var m := -INF
	for i in 32:
		var q := i * PI / 16.0
		var tight := 60.0
		for r in [15.0, 30.0, 50.0, 75.0]: tight = minf(tight, -Land.coast(b.x + sin(q) * r, b.z + cos(q) * r))
		var far: float = _sea.get(Vector2i(roundi((b.x + sin(q) * 75.0) / C), roundi((b.z + cos(q) * 75.0) / C)), 200.0)
		var v: float = minf(tight, 18.0) * 3.0 - minf(far, 200.0) * 5.0 + cos(q - b.yaw) * 3.0 + cos(q - held) * 6.0      # he holds the course he chose: weighed by her stem alone he changed his mind in the turn and went in a ring
		if v > m:
			m = v
			best = q
	return best

## Home again after the first landing: the houses stand whole, and Arnor has a word about it, once.
func _back() -> void:
	await _hour(10.0)
	await tp(green().x, green().y + 15.0, -9.0, 17.0)      # on the big island, far from home, his eyes on it
	await secs(2.0)
	want(Play.S.seen.has("landed"), "he has landed elsewhere")
	want(not Houses.whole, "not while he looks that way")
	look(green().x + 120.0, green().y + 15.0)
	await secs(1.5)
	want(Play.S.seen.has("steading") and Houses.whole, "the steading is mended behind his back")
	var A = main.smith
	await tp(A.x + 14.0, A.z + 10.0, A.x, A.z)
	await secs(2.0)
	await pic("back", {"dist": 9.0, "pitch": 0.2})
	want(Houses.whole, "it stands whole when he comes back")
	await go(A.x, A.z, 1.8, 20.0)
	look(A.x, A.z)
	await step(6)
	var a := await talk()
	if not Play.S.did.has("talk:arnor:steading"): a = await talk()      # his graves come first, if they are untold
	want(Play.S.did.has("talk:arnor:steading"), "Arnor tells of it: %s" % [a])
	await secs(0.6)
	var b := await talk()
	want(not b.is_empty() and b[0] != a[0], "and only once: %s" % [b])
