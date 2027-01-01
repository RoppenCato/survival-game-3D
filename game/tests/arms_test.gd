extends "res://tests/fight_test.gd"
## The rules of 2026-12-28, by script, in the ring:   sh tools/run.sh bot=arms_test [only=shields,throws,leaps,ripe,cross,all]
## A raised shield stops everything from the front; what is thrown comes back; a blow out of a leap costs three times the breath and lands with his feet; the glow is there
## exactly while a guard put up would parry; the crossbow loads itself; and every weapon there is strikes, winds up and leaps without a fault.

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "rags"
	Arena.O.arms = ["woodSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	for p: String in String(main.args.get("only", "shields,throws,leaps,ripe,cross,all")).split(","):
		say("== " + p)
		await call("_" + p)

func ok(what: String, yes: bool, more := "") -> void:
	want(yes, what + ("  (" + more + ")" if more else ""))

func up(b: Foe) -> void:
	b.up = 9.0
	b.open = 0.0
	b.no_up = 0.0
	b.st = "close"
	b.dummy = true
	b.yaw = atan2(main.hero.p.x - b.p.x, main.hero.p.z - b.p.z)

func strike() -> void:
	Fight.press(true)
	await beat(2)
	Fight.press(false)
	await beat(50)

func _shields() -> void:
	for arms: String in ["ironSword", "raidAxe", "raidSpear", "cudgel", "maul", "morningStar"]:
		he([arms], "rags", true)
		var b := post("axeman", 1.5)
		up(b)
		for i in 3:
			up(b)
			await strike()
		ok("%s from the front does nothing to a raised shield" % arms, b.hp == 9999.0, "hp %.0f of %.0f" % [b.hp, 9999.0])
		# wound up
		up(b)
		Play.S.st = 100.0
		Fight.press(true)
		await beat(40)
		Fight.press(false)
		await beat(50)
		ok("nor does its hardest blow", b.hp == 9999.0, "hp %.0f" % b.hp)
		# from behind
		b.yaw += PI
		Play.S.st = 100.0
		await strike()
		ok("from behind it bites", b.hp < 9999.0, "hp %.0f" % b.hp)
	he(["ironSword"], "rags", true)
	var b := post("axeman", 1.4)
	up(b)
	Fight.guard(true)
	await beat(20)
	Fight.press(true)
	await beat(30)
	ok("the shield's bash beats it aside", b.up <= 0.0 and b.no_up > 1.0, "up %.1f, may not rise for %.1f" % [b.up, b.no_up])
	Fight.press(false)
	Fight.guard(false)
	await strike()
	ok("and then he is struck", b.hp < 9999.0, "hp %.0f" % b.hp)
	he(["bow"], "rags", false)
	b = post("axeman", 6.0)
	up(b)
	for i in 2:
		Fight.guard(true)
		await beat(110)
		main.view.pitch = 0.10
		Fight.press(true)
		Fight.press(false)
		await beat(40)
	Fight.guard(false)
	ok("an arrow stays in the board", b.hp == 9999.0, "hp %.0f, %d arrows left, %d shot" % [b.hp, Play.S.arrows, Fight.stat.shots])

func _look_at(b: Foe) -> void:
	var c: Vector3 = b.p + Vector3(0, b.K.tall * 0.66, 0)
	main.view.yaw = atan2(c.x - main.hero.p.x, c.z - main.hero.p.z)
	for i in 30:
		main.view.tick(T, main.hero)
		var o: Transform3D = main.cam.global_transform
		var u: Vector3 = (c - o.origin).normalized()
		main.view.yaw += angle_difference(atan2(-o.basis.z.x, -o.basis.z.z), atan2(u.x, u.z)) * 0.5
		main.view.pitch += (asin(-u.y) - asin(o.basis.z.y)) * 0.5

func _throws() -> void:
	for arms: String in ["stoneSpear", "throwAxe"]:
		for far: float in [4.0, 9.0]:
			he([arms], "rags", true)
			var b := post("farmer", far)
			_look_at(b)
			if arms == "stoneSpear":
				Fight.guard(true)
				await beat(15)
			var was := Fight._arrows.size()      # the archers' of the part before may stick somewhere still
			Fight.press(true)
			Fight.press(false)
			await beat(15)
			ok("%s has left his hand" % arms, Play.count(arms) == (2 if arms == "throwAxe" else 0) and Fight._arrows.size() == was + 1, "in hand %s, %d in the air" % [Fight.in_hand(), Fight._arrows.size()])
			await beat(90)
			Fight.guard(false)
			ok("and struck at %.0f m" % far, b.hp < 9999.0, "hp %.0f of %.0f" % [b.hp, 9999.0])
			var l: Array = Play.S.get("lying", [])
			ok("it lies there", l.size() == 1, str(l))
			if l.is_empty(): continue
			main.hero.place(Vector3(l[0].x, Land.height(l[0].x, l[0].z), l[0].z + 1.0), PI)
			for i in 60: Lying.tick(T)      # (thrown at his own feet it is seen there first: Lying._young)
			ok("and is in his hand again", Fight.in_hand() == arms and Play.count(arms) == (3 if arms == "throwAxe" else 1) and Play.S.lying.is_empty(), str(Fight.in_hand()))
	# into the ground, past everybody
	he(["raidSpear"], "rags", false)
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	main.view.pitch = 0.35
	for i in 20: main.view.tick(T, main.hero)
	Fight.guard(true)
	await beat(12)
	Fight.press(true)
	Fight.press(false)
	await beat(140)
	Fight.guard(false)
	var L: Array = Play.S.get("lying", [])
	ok("into the ground: it stands there", L.size() == 1 and L[0].has("turn"), str(L))
	if L:
		var s := var_to_str(Play.S.lying)
		ok("and the save can hold it", str_to_var(s)[0].turn.size() == 3)
		main.hero.place(Vector3(L[0].x, 0, L[0].z), PI)
		Lying.tick(T)

func _leaps() -> void:
	for arms: String in ["woodSword", "ironSword", "stoneAxe", "raidAxe", "cudgel", "stoneSpear", "daneAxe", "maul", "longSword", "morningStar", "seax", "stonePick"]:
		for wait: int in [4, 16, 28]:
			he([arms], "rags", false)
			var b := post("farmer", 3.2)
			b.hp = 500.0
			main.hands.jump = true
			await beat(wait)
			var st: float = Play.S.st
			Fight.press(true)
			Fight.press(false)
			var paid: float = st - Play.S.st
			var above := true
			var struck := -1.0
			var down := -1.0
			var from := Foes.clock      # the game's own time: a blow that lands holds its breath
			for i in 60:
				await beat()
				if struck < 0.0 and b.hp < 500.0: struck = Foes.clock - from
				if struck >= 0.0 and b.has_meta("struck"): above = above and b.get_meta("struck").above
				if down < 0.0 and main.hero.ground: down = Foes.clock - from
			var A := Fight.arm(arms)
			ok("%s struck %.2f s into the leap" % [arms, wait * T], paid > A.cost * 2.9 and struck >= 0.0 and above and absf(struck - down) < 0.09, "paid %.0f of %.0f, bit for %.0f, %.2f s after his feet" % [paid, A.cost, 500.0 - b.hp, struck - down])

func _ripe() -> void:
	he(["ironSword"], "rags", true)
	for kind: String in String(main.args.get("kinds", "axeman,spearman,sword,wolf,bear,boar")).split(","):
		var b := post(kind, 2.0)
		b.dummy = false
		var said := 0.0
		var n := 0
		var good := 0
		var before := 0.0
		for i in 60 * 14:
			if b.st == "graze" or b.st == "rest" and b.t > 5.0:
				b.st = "close" if kind != "boar" else "turn"
				b.t = 0.1
				b.grudge = 99.0
			Play.S.hp = 100.0
			var k := b.ripe()
			if k >= 0.98 and said < 0.98:
				n += 1
				Fight.guard(true)
				var p: int = Fight.stat.parry
				for j in 24:
					await beat()
				Fight.guard(false)
				if Fight.stat.parry > p: good += 1
				elif main.args.has("why"): say("   %s: st %s t %.2f raised %.2f, blocked %d, slipped %d, he %s, off %.2f" % [kind, b.st, b.t, Fight.raised, Fight.stat.block, Fight.stat.slip, main.hero.one.get("name"), angle_difference(main.hero.yaw, atan2(b.p.x - main.hero.p.x, b.p.z - main.hero.p.z))])
				k = 0.0
			said = k
			await beat()
			if n >= 5: break
		ok("%s: a guard put up when it glows parries" % kind, n > 0 and good >= n * 0.6, "%d of %d" % [good, n])

func _cross() -> void:
	he(["crossbow"], "rags", true)
	var b := post("farmer", 8.0)
	b.hp = 500.0
	Play.wear()
	ok("no shield on the arm with it", not main.hero.in_hand.has("arm") and main.hero.in_hand.has("shieldBack"), str(main.hero.in_hand))
	Fight.cocked = 1.0
	var t := 0.0
	var shots := []
	Fight.guard(true)
	await beat(20)
	_look_at(b)
	for i in 420:
		if i % 5 == 0:
			var n: int = Fight.stat.shots
			Fight.press(true)
			Fight.press(false)
			if Fight.stat.shots > n: shots.append(i * T)
		await beat()
	Fight.guard(false)
	ok("it shoots, loads itself and shoots again", shots.size() == 3 and b.hp < 420.0, "shot at %s, hp %.0f of 500" % [shots.map(func(x): return snappedf(x, 0.01)), b.hp])
	# he walks while it is empty: no loading, no string half drawn; he stands: it is loaded
	main.hero.one = {}
	Fight.cocked = 0.0
	await beat(40)
	ok("standing still he loads", main.hero.one.has("loads"), "")
	var at: Vector3 = main.hero.p
	main.hands.k.s = true
	await beat(200)
	ok("walking he does not, and is not held back", not main.hero.one.has("loads") and Fight.cocked < 1.0 and main.hero.p.distance_to(at) > 4.0, "%.1f m, loaded %s" % [main.hero.p.distance_to(at), Fight.cocked])
	main.hands.k.s = false
	at = main.hero.p
	await beat(190)
	ok("and when he stands again it is loaded, on the spot", Fight.cocked >= 1.0 and main.hero.p.distance_to(at) < 0.7, "%.2f m, loaded %s" % [main.hero.p.distance_to(at), Fight.cocked])

func _all() -> void:
	for arms: String in Arena.ARMS:
		if Play.hand_kind_of(arms) in Arms.SHOOTS or arms in ["bow", "elmBow", "hornBow", "crossbow", "throwAxe", "javelin", "torch"]: continue
		he([arms], "rags", true)
		var b := post("farmer", 1.5)
		b.hp = 5000.0
		var was := 5000.0
		var got := []
		for i in 4:
			Play.S.st = 100.0
			b.p = main.hero.p + Vector3(sin(main.hero.yaw), 0, cos(main.hero.yaw)) * 1.4
			b.push = Vector3.ZERO
			Fight.press(true)
			await beat(2)
			Fight.press(false)
			await beat(44)
			got.append(roundi(was - b.hp))
			was = b.hp
		Play.S.st = 100.0
		b.p = main.hero.p + Vector3(sin(main.hero.yaw), 0, cos(main.hero.yaw)) * 1.4
		Fight.press(true)
		await beat(45)
		Fight.press(false)
		await beat(50)
		ok("%s strikes" % arms, got.min() > 0, "%s, and held %d" % [got, roundi(was - b.hp)])
