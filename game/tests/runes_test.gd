extends "res://tests/arms_test.gd"
## Every rune by script, in the ring, with it and without it:   sh tools/run.sh bot=runes_test [only=rules,combat,utility,gathering,odd,places,gain] most=300
## What its sentence says it must do, and no more; one that has done nothing to anybody has not to wait; and nothing of it may leave a fault behind, whatever he holds and wherever he stands.
## only=gain: how much each is worth in a fight, for the table in docs/state/runes.md (n=30 the fights each)

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "rules,combat,utility,gathering,odd,places"
	super()

func beat(n := 1) -> void:
	for i in n:
		var dt := Fight.flow(T)
		main.clock += T
		Fight.tick(dt, T)
		Runes.tick(dt)
		main.hero.tick(dt)
		Fight.after(dt, T)
		Beasts.tick(dt)
		Arena.tick(dt)
		Play.tick(dt)
		main.view.tick(T, main.hero, Fight.near)
		secs_played += T
		_n += 1
		if _n % 600 == 0: await get_tree().process_frame

## These runes and no others, none waiting, and this in his hands.
func with(ids: Variant, arms: Array, shield := true) -> void:
	RuneCombat._held.clear()
	main.hands.drop()
	Arena.O.runes = {"on": ([ids] if ids is String else ids).filter(func(q: String) -> bool: return q != ""), "full": false}
	he(arms, "rags", shield)
	main.view.pitch = 0.15
	Play.S.gear.quiver = "quiver"
	Play.S.arrows = 40
	Play.S.buffs = {}      # he has eaten when he comes to the arena; here he has not, and his health is what it is without
	Play.S.hp = Play.max_hp()

## Another one, so far to his right and before him.
func more(kind: String, side: float, far: float) -> Foe:
	var b := Arena.put(kind, Arena.at.x - side, Arena.at.z - far)
	_quiet(b)
	Arena.foes.append(b)
	return b

func _quiet(b: Foe) -> void:
	b.dummy = true
	b.st = "rest"
	b.t = 99.0
	b.see = 0.0
	b.yaw = 0.0
	b.hp = 9999.0
	b.most = 9999.0

## He wakes to him, and means him harm.
func _awake(b: Foe) -> void:
	b.dummy = false
	b.st = "turn" if b.k == "boar" else "close"
	b.t = 0.1
	b.grudge = 99.0

func lost(b: Foe) -> float: return 9999.0 - b.hp
func far(b: Foe) -> float: return Vector2(b.p.x - main.hero.p.x, b.p.z - main.hero.p.z).length()

func leap_blow(wait := 14, after := 40) -> void:
	main.hands.jump = true
	await beat(wait)
	Fight.press(true)
	Fight.press(false)
	await beat(after)

func heavy_blow(after := 60) -> void:
	Fight.press(true)
	await beat(48)
	Fight.press(false)
	await beat(after)

func push_blow(after := 50) -> void:
	Fight.guard(true)
	await beat(14)
	Fight.press(true)
	Fight.press(false)
	await beat(after)
	Fight.guard(false)
	await beat(4)

func let_go_at(b: Foe, arms: String, after := 60) -> void:
	_look_at(b)
	if arms != "throwAxe":
		Fight.guard(true)
		await beat(12 if arms.ends_with("Spear") else 120)
		if is_instance_valid(b): _look_at(b)
	Fight.press(true)
	Fight.press(false)
	await beat(after)
	Fight.guard(false)
	await beat(3)

## He throws back the blow of this one.
func parry(b: Foe) -> bool:
	b.dummy = false
	var A: Dictionary = b.K.atk[0]
	Foes._begin(b, A, A.wind)
	await beat(maxi(1, roundi((A.wind + A.dur * A.hit - 0.12) / T)))
	Fight.stat.parry = 0
	Fight.guard(true)
	await beat(16)
	Fight.guard(false)
	return Fight.stat.parry > 0

# ---------------------------------------------------------------- the list, the three, the waits, what a storm offers, an old save

func _rules() -> void:
	var n := {}
	for id: String in Runes.DEF:
		var D: Dictionary = Runes.DEF[id]
		n[D.kind] = n.get(D.kind, 0) + 1
		ok("%s is whole" % id, Runes.KINDS.has(D.kind) and Runes.sign(id) != null and not Runes.strokes(id).is_empty() and D.x.ends_with(".") and D.x.length() < 95 and (not D.has("wait") or Runes.does(id).ends_with("Every %d seconds." % int(D.wait))))
		ok("  and has a name and a tale", Text.file("runes").has(id) and Runes.tale(id) != "", Runes.called(id))
	ok("twelve to eighteen, three or more of each kind", Runes.DEF.size() in range(12, 19) and n.values().min() >= 3, str(n))
	ok("nobody else is told of", Text.file("runes").keys().all(func(id: String) -> bool: return Runes.DEF.has(id) or id == "about"), str(Text.file("runes").keys()))
	_bare()
	for id: String in ["height", "seal", "pin", "cry"]: Runes.learn(id)
	ok("the first three are active as he gets them, the fourth is not", Play.S.rune_on == ["height", "seal", "pin"] and Runes.has("cry") and not Runes.on("cry"))
	ok("nor may it be put on beside them", not Runes.put_on("cry") and Play.S.rune_on.size() == 3)
	Runes.put_off("seal")
	ok("but in the stead of one", Runes.put_on("cry") and Play.S.rune_on == ["height", "pin", "cry"])
	ok("one he has not cannot be active", not Runes.put_on("hare") and not Runes.on("hare"))
	Runes.learn("nothing")
	ok("nor one there is not", not Runes.has("nothing"))
	Runes.spend("height")
	Runes.put_off("height")
	ok("put off and on it waits as long", Runes.put_on("height") and not Runes.ready("height") and Runes.left("height") == 10.0)
	for i in 599: Runes.tick(T)
	ok("not yet after 9.98 s", not Runes.ready("height"), "%.3f" % Runes.left("height"))
	for i in 3: Runes.tick(T)
	ok("and after ten it can again", Runes.ready("height") and not Play.S.rune_wait.has("height"))
	# what a storm offers
	_bare()
	var robins := func(id: String) -> bool: return Runes.DEF[id].has("robin")
	var o := Runes.offer("bear")
	ok("his first storm: Robin's own come first", o.slice(0, 2).all(robins) or o.filter(robins).size() == mini(o.size(), 2), str(o))
	ok("the Clean Cut only to him who can cut up a beast where it fell", not "cleanCut" in o)
	Play.S.did["learnt:field:boar"] = 1
	ok("  he can", "cleanCut" in Runes.offer("bear"), str(Runes.offer("bear")))
	var seen := {}
	var sizes := {}
	Play.S.runes = {"height": 1}
	for i in 300: for k: String in ["boar", "deer", "wolf", "bear", "troll_big"]:
		var l := Runes.offer(k)
		sizes[k] = l.size()
		for id: String in l: seen[id] = 1
		if l.any(func(id: String) -> bool: return Runes.has(id) or Runes.DEF[id].has("world")) or l.size() != _one_of_each(l).size(): ok("offered what may not be", false, str(l))
	ok("a better beast gives more to choose from", sizes.boar == 2 and sizes.wolf == 3 and sizes.bear == mini(4, Rite.SPOTS.size()), str(sizes))
	ok("and all may come but those the world gives", seen.size() == Runes.DEF.keys().filter(func(id: String) -> bool: return not Runes.DEF[id].has("world")).size() - 1, str(seen.keys()))
	for id: String in Runes.DEF: Play.S.runes[id] = 1
	ok("he who has them all is offered none", Runes.offer("bear").is_empty())
	# a save from before
	for q: Array in [[{"ar": 1, "strong": 1}, ["thor", "whirl", "hare", "north", "sugar"], {"heavy": "whirl", "dash": "hare", "eye": "sugar"}, ["stoneGuard", "hare", "sugar"], 7], [{}, [], {}, [], 0], [{}, ["keenEye"], {"eye": "keenEye"}, ["keenEye"], 1],
		[{"axeback": 1}, ["thor", "hawk", "landing"], {}, ["axeback"], 4], [{"ar": 1}, ["gone", 7], {"heavy": "gone"}, ["ar"], 3]]:
		var F := Play.fresh()
		F.runes = q[0].duplicate()
		var d := {"runes": q[0], "lib": {}, "bound": q[2]}
		for id: Variant in q[1]: d.lib[id] = 1
		Runes.take_over(F, d)
		ok("a save from before with %s" % [q[1]], q[3].all(func(id: String) -> bool: return id in F.rune_on) and F.runes.size() >= mini(q[4], 17) and F.rune_on.size() == mini(3, F.runes.size()) and F.runes.keys().all(func(id: Variant) -> bool: return Runes.DEF.has(id)), "has %s, active %s" % [F.runes.keys(), F.rune_on])
	var G := Play.fresh()
	G.runes = {"height": 1, "seal": 1, "x": 1}
	G.rune_on = ["seal", "x", "seal", "pin"]
	G.rune_wait = {"height": 4.0, "seal": 3.0, "pin": "long", "cry": 900.0}
	Runes.take_over(G, {"rune_on": G.rune_on})
	ok("a crooked one of today is set right", G.rune_on == ["seal"] and G.rune_wait == {"height": 4.0, "cry": Runes.num("cry", "wait")}, "%s %s" % [G.rune_on, G.rune_wait])

func _bare() -> void:
	Play.S.runes = {}
	Play.S.rune_on = []
	Play.S.rune_wait = {}
	for k: String in Play.S.did.keys(): if k.begins_with("learnt:"): Play.S.did.erase(k)

func _one_of_each(l: Array) -> Dictionary:
	var o := {}
	for id: String in l: o[id] = 1
	return o

# ---------------------------------------------------------------- combat

func _combat() -> void:
	# the High Hand
	for arms: String in ["ironSword", "raidAxe", "cudgel", "flintSpear", "maul", "daneAxe", "longSword", "morningStar", "seax"]:
		var out_ := []
		for id: String in ["", "height"]:
			with(id, [arms], false)
			var b := post("axeman", 2.6)
			_awake(b)
			b.dummy = true
			await leap_blow(14, 0)
			var hit := -1.0
			var free := -1.0
			var t0 := 0.0
			for i in 150:
				await beat()
				if hit < 0.0 and lost(b) > 0.0:
					hit = lost(b)
					b.dummy = false      # and now he may do as he likes
					t0 = Foes.clock
				if hit > 0.0 and free < 0.0 and b.st in ["wind", "strike", "close"] and b.dazed <= 0.0: free = Foes.clock - t0
			out_.append([hit, free, Runes.left("height") > 0.0])
		ok("the High Hand with %s: he does nothing for a second more" % arms, out_[1][0] > 0.0 and absf(out_[1][1] - out_[0][1] - 1.0) < 0.12 and out_[1][2] and absf(out_[0][0] / out_[1][0] - 1.0) < 0.25,
			"bit for %.0f and %.0f, back at it after %.2f s without, %.2f with" % [out_[0][0], out_[1][0], out_[0][1], out_[1][1]])
	with("height", ["ironSword"])
	var a := post("axeman", 2.6)
	var a2 := more("axeman", 0.9, 2.6)
	await leap_blow()
	ok("all it goes through", RuneCombat.holds(a, "stun") > 0.0 == (lost(a) > 0.0) and RuneCombat.holds(a2, "stun") > 0.0 == (lost(a2) > 0.0), "%.0f %.0f" % [lost(a), lost(a2)])
	await beat(90)
	Play.S.st = 100.0
	await leap_blow()
	ok("not again before the ten seconds are over", RuneCombat.holds(a, "stun") <= 0.0 and Runes.left("height") > 0.0, "%.1f s left" % Runes.left("height"))
	with("height", ["ironSword"])
	a = post("axeman", 2.6)
	up(a)
	await leap_blow()
	ok("a raised shield stops it, and nothing is spent", lost(a) == 0.0 and Runes.ready("height"), "%.0f" % lost(a))
	with("height", ["ironSword"])
	a = post("axeman", 1.5)
	await strike()
	ok("nor by a common blow", lost(a) > 0.0 and Runes.ready("height") and RuneCombat.holds(a, "stun") <= 0.0)
	# the Stone-biter
	for kind: String in ["axeman", "sword"]:
		var bit := {}
		for id: String in ["", "stoneBiter"]:
			with(id, ["ironSword"], false)
			a = post(kind, 1.5)
			up(a)
			await heavy_blow()
			bit[id] = lost(a)
		ok("the Stone-biter through the shield of %s" % kind, bit[""] == 0.0 and bit.stoneBiter > 0.0 and a.up <= 0.0 and not Runes.ready("stoneBiter"), str(bit))
	with("stoneBiter", ["ironSword"], false)
	a = post("axeman", 1.5)
	await heavy_blow()
	ok("no shield in its way: nothing is spent", lost(a) > 0.0 and Runes.ready("stoneBiter"))
	# the Stone Guard
	for shield: bool in [true, false]:
		with("stoneGuard", ["ironSword"], shield)
		a = post("axeman", 1.5)
		a2 = more("axeman", 2.4, 1.6)
		var a3 := more("wolf", -2.0, 0.5)
		var was := [far(a2), far(a3), far(a)]
		var did := await parry(a)
		await beat(20)
		ok("the Stone Guard, %s: the others are flung off, the one he parried is not" % ("shield" if shield else "blade"), did and far(a2) > was[0] + 1.4 and far(a3) > was[1] + 1.4 and far(a) < was[2] + 1.2 and not Runes.ready("stoneGuard"),
			"parried %s; %.1f to %.1f, %.1f to %.1f, him %.1f to %.1f" % [did, was[0], far(a2), was[1], far(a3), was[2], far(a)])
	with("stoneGuard", ["ironSword"])
	a = post("axeman", 1.5)
	await parry(a)
	ok("alone with him nothing is spent", Runes.ready("stoneGuard"))
	# the War-cry
	for shield: bool in [true, false]:
		with("cry", ["ironSword"], shield)
		a = post("axeman", 1.5)
		var l: Array[Foe] = [a, more("wolf", 2.5, 2.0), more("sword", -3.0, 2.0), more("boar", 3.5, -1.0)]
		for b in l: _awake(b)
		await push_blow(30)
		var near_ := l.map(func(b: Foe) -> float: return far(b))
		var struck: float = Fight.stat.taken
		await beat(130)
		ok("the War-cry with %s: they give way" % ("the shield" if shield else "a kick"), l.all(func(b: Foe) -> bool: return far(b) > 5.0) and Fight.stat.taken == struck, "%s to %s" % [near_.map(func(x: float) -> String: return "%.1f" % x), l.map(func(b: Foe) -> String: return "%.1f" % far(b))])
		await beat(300)
		ok("  and come back", l.filter(func(b: Foe) -> bool: return b.alive and b.st != "scared").size() == 4, str(l.map(func(b: Foe) -> String: return b.st)))
	# the Nail
	for q: Array in [["bow", "wolf"], ["bow", "axeman"], ["bow", "boar"], ["crossbow", "axeman"], ["flintSpear", "axeman"], ["throwAxe", "wolf"], ["bow", "bear"]]:
		var went := {}
		for id: String in ["", "pin"]:
			with(id, [q[0]], false)
			Fight.cocked = 1.0
			a = post(q[1], 9.0)
			await let_go_at(a, q[0], 40)
			var at := a.p
			_awake(a)
			for i in 40:
				Play.S.hp = 100.0
				await beat()
			went[id] = [a.p.distance_to(at), lost(a)]
			if id: went.left = RuneCombat.holds(a, "nail")
		ok("the Nail, %s into a %s: he stays where he is" % q, went.pin[1] > 0.0 and went.pin[0] < 0.35 and went[""][0] > 0.8 and not Runes.ready("pin"), "moved %.2f m, without it %.2f" % [went.pin[0], went[""][0]])
		await beat(150)
		ok("  and is loose again after three seconds", RuneCombat.holds(a, "nail") <= 0.0)
	# the Archer's Eye
	for arms: String in ["bow", "crossbow", "flintSpear"]:
		with("archer", [arms], false)
		Fight.cocked = 1.0
		a = post("farmer", 16.0 if arms != "flintSpear" else 9.0)
		_look_at(a)
		Fight.guard(true)
		await beat(130)
		_look_at(a)
		await beat(2)
		var way := RuneCombat.would_fly(main.hero, Fight.hand_kind())
		var end: Vector3 = way.line[-1]
		ok("the Archer's Eye shows the way (%s)" % arms, RuneCombat._beads != null and RuneCombat._beads.visible)
		Fight.press(true)
		Fight.press(false)
		await beat(60)
		Fight.guard(false)
		ok("  and it goes there", Vector2(end.x - a.p.x, end.z - a.p.z).length() < 1.0 and lost(a) > 0.0, "ends %.1f m from him, bit for %.0f" % [Vector2(end.x - a.p.x, end.z - a.p.z).length(), lost(a)])
		await beat(20)
		ok("  and is gone", not RuneCombat._beads.visible)
	# the Raven-feeder
	with("bloodlust", ["ironSword"])
	a = post("farmer", 1.5)
	a.hp = 1.0
	Play.S.hp = 40.0
	await strike()
	ok("the Raven-feeder: five health", not a.alive and absf(Fight.hp() - 45.0) < 1.0, "%.1f" % Fight.hp())

# ---------------------------------------------------------------- utility

func _utility() -> void:
	# the slide
	var way := {}
	for id: String in ["", "seal"]:
		with(id, ["ironSword"])
		Arena.clear()
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		main.hands.k.w = 1.0
		await beat(3)
		var from: Vector3 = main.hero.p
		var st: float = Play.S.st
		var fast := 0.0
		Fight.dash()
		var n := 0
		while n < 60:
			var p0: Vector3 = main.hero.p
			await beat()
			n += 1
			if main.hero.dash.is_empty(): break
			fast = maxf(fast, main.hero.p.distance_to(p0) / T)
		main.hands.k.w = 0.0
		way[id] = [main.hero.p.distance_to(from), fast, st - Play.S.st]
		await beat(40)
	ok("the slide: twice as far, twice as fast, for the same breath", absf(way.seal[0] / way[""][0] - 2.0) < 0.2 and absf(way.seal[1] / way[""][1] - 2.0) < 0.2 and absf(way.seal[2] - way[""][2]) < 1.0, str(way))
	# the second leap
	for id: String in ["", "hare"]:
		with(id, ["ironSword"])
		main.hero.place(Arena.at, PI)
		await beat(10)
		var y: float = main.hero.p.y
		var top := 0.0
		main.hands.jump = true
		for i in 100:
			if i in [18, 40]: main.hands.jump = true      # (the third is one too many)
			await beat()
			top = maxf(top, main.hero.p.y - y)
			if i > 45 and main.hero.ground: break
		main.hands.jump = false
		way[id] = [top]
	ok("the Hare's Leap: once more in the air, and no third", way.hare[0] > way[""][0] * 1.4 and way.hare[0] < way[""][0] * 2.4, "%.2f m, without it %.2f" % [way.hare[0], way[""][0]])
	# the cloak
	for id: String in ["", "raven"]:
		with(id, ["ironSword"])
		main.hero.place(Arena.at, 0.0)
		main.view.yaw = 0.0
		main.view.pitch = 0.10
		main.hero.p.y += 12.0
		main.hero.ground = false
		main.hero.v = Vector3(0, 0, 3.0)
		main.hands.held = true
		var hp := Fight.hp()
		var n := 0
		while not main.hero.ground and n < 900:
			await beat()
			n += 1
		main.hands.held = false
		way[id] = [Vector2(main.hero.p.x - Arena.at.x, main.hero.p.z - Arena.at.z).length(), n * T, hp - Fight.hp()]
		await beat(30)
	ok("the Raven's Cloak: held, he glides", way.raven[0] > 18.0 and way.raven[1] > 3.0 and way.raven[2] <= 0.0 and not RuneUtility.glides(), "%.0f m in %.1f s, without it %.0f m in %.1f s" % [way.raven[0], way.raven[1], way[""][0], way[""][1]])
	# creeping
	for id: String in ["", "catFoot"]:
		with(id, ["ironSword"])
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		main.hands.sneak_on = true
		main.hands.k.w = 1.0
		await beat(30)
		var from: Vector3 = main.hero.p
		await beat(60)
		main.hands.k.w = 0.0
		main.hands.sneak_on = false
		way[id] = [main.hero.p.distance_to(from), RuneUtility.hush(8.0)]
	ok("the Cat's Hush: twice as fast, heard half as far", absf(way.catFoot[0] / way[""][0] - 2.0) < 0.15 and way.catFoot[1] == 4.0 and way[""][1] == 8.0, str(way))
	with("", ["ironSword"])
	var plain := RuneUtility.lasts(300.0)
	with("ar", ["ironSword"])
	ok("Ár: what he eats lasts twice as long", plain == 300.0 and RuneUtility.lasts(300.0) == 600.0)

# ---------------------------------------------------------------- gathering

func _gathering() -> void:
	var way := {}
	for id: String in ["", "strong"]:
		with(id, ["ironSword"])
		var b := post("boar", 1.4)
		b.dummy = false
		b.hp = 0.0
		Fight.killed(b)
		await beat(120)
		Fight.take_up(b)
		await beat(60)
		main.view.yaw = PI
		main.hands.k.w = 1.0
		await beat(60)
		var from: Vector3 = main.hero.p
		await beat(60)
		main.hands.k.w = 0.0
		way[id] = main.hero.p.distance_to(from)
		say("   carries %s" % Fight.carrying())
		Fight.set_down()
		await beat(30)
	ok("Bear strength: a boar on his shoulders does not slow him", way.strong > way[""] * 1.1 and absf(way.strong - Hero.MOVE.run) < 0.4, str(way))
	with("sugar", ["ironSword"])
	RuneGathering.picked("berry")
	ok("Berry-blood", absf(RuneGathering.quick() - 1.15) < 0.001 and Play.S.buffs.berries.t == 120.0)
	RuneGathering.picked("wood")
	await beat(60)
	ok("  counts down", Play.S.buffs.berries.t < 119.5, "%.1f" % Play.S.buffs.berries.t)
	Play.S.buffs.berries.t = 0.02
	await beat(10)
	ok("  and is over", RuneGathering.quick() == 1.0, str(Play.S.buffs))
	with("", ["ironSword"])
	RuneGathering.picked("berry")
	ok("  not without the rune", RuneGathering.quick() == 1.0)

# ---------------------------------------------------------------- the odd ways

## What he does for each of them, short or whole.
func _do(id: String, a: Foe, short: bool) -> void:
	var n := 6 if short else 60
	match id:
		"height": await leap_blow(14, n)
		"stoneBiter": await heavy_blow(n)
		"stoneGuard":
			if a and is_instance_valid(a) and a.alive: await parry(a)
		"cry": await push_blow(n)
		"pin", "archer", "axeback":
			if a and is_instance_valid(a): await let_go_at(a, "throwAxe" if id == "axeback" else "bow", n)
		"seal":
			main.hands.k.w = 1.0
			Fight.dash()
			await beat(n)
			main.hands.k.w = 0.0
		"hare", "raven":
			main.hands.jump = true
			await beat(16)
			main.hands.jump = true
			main.hands.held = true
			await beat(n)
			main.hands.held = false
		"catFoot":
			main.hands.sneak_on = true
			main.hands.k.w = 1.0
			await beat(n)
			main.hands.k.w = 0.0
			main.hands.sneak_on = false
		_: await strike()

func _hand_for(id: String) -> Array: return ["bow"] if id in ["pin", "archer"] else ["throwAxe"] if id == "axeback" else ["ironSword"]

func _odd() -> void:
	for id: String in Runes.DEF:
		for where: String in ["air", "water", "twice", "dead", "gone"]:
			var other: String = {"height": "hare", "stoneGuard": "cry", "cry": "stoneGuard", "seal": "hare", "hare": "raven", "raven": "seal"}.get(id, "height")
			with([id, other, "bloodlust"] if id != "bloodlust" else [id, other], _hand_for(id), not id in ["pin", "archer"])
			var a := post("farmer", 3.0 if id in ["pin", "archer", "axeback", "height"] else 1.6)
			if where == "water":
				main.hero.place(_water(), 0.0)
				await beat(30)
			if where == "air":
				main.hands.jump = true
				await beat(8)
			for i in 2 if where == "twice" else 1: await _do(id, a, where in ["dead", "gone"])
			if where == "gone": Arena.clear()      # they are all taken away in the midst of it
			if where == "dead":
				Play.S.hp = 1.0
				Fight._slipped = 0.0
				Fight.struck(50.0, a, {})
				await beat(40)
				main.hero.down = false
			await beat(100)
			if main.hero.p.y < -30.0 or not main.hero.p.is_finite(): ok("%s, %s: he is where he may be" % [id, where], false, str(main.hero.p))
			if RuneUtility.glides(): ok("%s, %s: he has let go" % [id, where], false)
		RuneFx.clear()
	ok("every one out of a leap, in water, twice, dying, and with those it was meant for gone", true)
	# put off in the midst of it
	with("raven", ["ironSword"])
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.hero.p.y += 10.0
	main.hero.ground = false
	main.hands.held = true
	await beat(40)
	var hung := RuneUtility.glides()
	Runes.put_off("raven")
	await beat(200)
	main.hands.held = false
	ok("put off as he glides: he comes down", hung and main.hero.ground)
	# a wait goes into the save and out of it, and it goes on while he does other things
	with("height", ["ironSword"])
	Runes.spend("height")
	await beat(120)
	var s := var_to_str(Play.S)
	var back: Dictionary = str_to_var(s)
	ok("saved in the midst of a wait", absf(back.rune_wait.height - 8.0) < 0.1 and back.rune_on == ["height"], str(back.rune_wait))
	# with every weapon there is
	for arms: String in ["woodSword", "ironSword", "stoneAxe", "raidAxe", "cudgel", "flintSpear", "daneAxe", "maul", "longSword", "morningStar", "seax", "throwAxe", "bow", "crossbow", "stonePick", "torch"]:
		with(["height", "stoneBiter", "cry"], [arms], true)
		var a := post("axeman", 1.7)
		up(a)
		await heavy_blow(30)
		await push_blow(30)
		await leap_blow()
	ok("all weapons", true)

func _water() -> Vector3:
	for i in 4000:
		var r := 30.0 + i * 0.1
		var p := Vector2(sin(i * 0.7), cos(i * 0.7)) * r + Vector2(Arena.at.x, Arena.at.z)
		if Land.height(p.x, p.y) < -1.8 and Land.height(p.x, p.y) > -6.0: return Vector3(p.x, 0.0, p.y)
	return Arena.at

func _places() -> void:
	Cave.enter()
	await until(func() -> bool: return Cave.inside() and UI.fading == null, 6.0)
	ok("in the cave", Cave.inside())
	for id: String in Runes.DEF:
		var p: Vector3 = main.hero.p
		Play.S.runes = {id: 1}
		Play.S.rune_on = [id]
		Play.S.rune_wait = {}
		Play.S.slots[0] = {"it": _hand_for(id)[0], "n": 1}
		Play.S.hand = 0
		Play.wear()
		Play.S.hp = 100.0
		Play.S.st = 100.0
		Play.S.arrows = 40
		await _do(id, null, false)
		await beat(40)
		if not Cave.inside() or not main.hero.p.is_finite() or main.hero.p.y < Cave.stands(main.hero.p.x, main.hero.p.z) - 0.6: ok("%s in the cave: he stands on its floor" % id, false, "%s, floor %.1f" % [str(main.hero.p), Cave.stands(main.hero.p.x, main.hero.p.z)])
		main.hero.place(p, 0.0)
	ok("every one in the cave", true)

# ---------------------------------------------------------------- what each is worth

## Fights to the end by one who is middling good (0.5: he answers every second blow), who opens as the rune wants it when it is there, and opens the same without it.
func _gain() -> void:
	var n := int(main.args.get("n", "20"))
	if not main.args.has("shots"): await _fights(n)
	await _shots(maxi(6, n / 2))

func _fights(n: int) -> void:
	row(["Rune", "Against", "won without", "with", "seconds without", "with", "health lost without", "with"])
	for q: Array in [["height", {"axeman": 1}, "leap"], ["height", {"boar": 1}, "leap"], ["height", {"axeman": 2, "spearman": 1}, "leap"], ["stoneBiter", {"axeman": 1}, "heavy"], ["stoneBiter", {"sword": 2}, "heavy"], ["stoneGuard", {"axeman": 3}, ""], ["stoneGuard", {"wolf": 3}, ""],
		["cry", {"axeman": 3}, "push"], ["cry", {"wolf": 3}, "push"], ["bloodlust", {"axeman": 3}, ""], ["bloodlust", {"wolf": 3}, ""], ["seal", {"axeman": 2}, ""]]:
		var got := []
		for id: String in ["", q[0]]:
			var w := 0
			var t := 0.0
			var l := 0.0
			rng.seed = 5
			for i in n:
				with(id, ["ironSword"])
				_opens = q[2]
				_rune = q[0]
				var r := await duel(q[1], ["ironSword"], "leather", true, 0.5)
				w += int(r.won)
				t += r.t / n
				l += r.lost / n
			got.append([w, t, l])
		row([Runes.called(q[0]), " and ".join(q[1].keys().map(func(k: String) -> String: return "%d %s" % [q[1][k], k])), "%d of %d" % [got[0][0], n], "%d" % got[1][0], got[0][1], got[1][1], got[0][2], got[1][2]])

## The shot at one who comes at him.
func _shots(n: int) -> void:
	for q: Array in [["wolf", 14.0], ["boar", 14.0], ["axeman", 14.0]]:
		var got := []
		for id: String in ["", "pin"]:
			var shots := 0.0
			var hurt := 0.0
			for i in n:
				with(id, ["bow"], false)
				var b := post(q[0], q[1])
				b.hp = b.K.hp
				b.most = b.K.hp
				var k := 0
				while b.alive and k < 9:
					await let_go_at(b, "bow", 20)
					if k == 0: _awake(b)
					k += 1
				shots += k / float(n)
				hurt += (100.0 - Play.S.hp) / float(n)
			got.append([shots, hurt])
		row(["The Nail", "%s at %.0f m, by the bow" % q, "%.1f arrows" % got[0][0], "%.1f" % got[1][0], "", "", got[0][1], got[1][1]])

var _opens := ""
var _rune := ""
var _next := 0.0
var _plan := []          ## what his hands are at just now: [after so many frames, what]

func _mind_blows(q: Duel, live: Array, shield: bool) -> void:
	_next -= T
	if _plan:
		q.click = 0.3
		_plan[0][0] -= 1
		if _plan[0][0] <= 0: _plan.pop_front()[1].call()
		return
	super(q, live, shield)
	if _opens == "" or _next > 0.0 or live.is_empty() or q.hold > 0.0 or not main.hero.one.is_empty() or not main.hero.ground or Fight.wind > 0.0 or Fight.rmb: return
	var b: Foe = live[0]
	if b.d > (3.4 if _opens == "leap" else 2.0) or Play.S.st < 45.0: return
	_next = Runes.DEF[_rune].wait + 0.5
	var press := func() -> void: Fight.press(true)
	var let := func() -> void: Fight.press(false)
	match _opens:
		"leap": _plan = [[1, func() -> void: main.hands.jump = true], [12, press], [1, let], [14, func() -> void: pass]]
		"heavy": _plan = [[1, press], [46, let], [20, func() -> void: pass]]
		"push": _plan = [[1, func() -> void: Fight.guard(true)], [12, press], [1, let], [16, func() -> void: Fight.guard(false)]]
