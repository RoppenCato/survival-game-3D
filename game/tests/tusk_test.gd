extends "res://tests/arms_look.gd"
## The tusk, the wolf's fang and the stag's heart bone, and what is made of them (Robin, 2026-12-30):   sh tools/run.sh bot=tusk_test [only=rules,pace]
## In pictures:   W=3440 H=1440 T=200 sh tools/run.sh bot=tusk_test out=C:/folder only=held,side,ground,cards arms=tuskDagger

const RARE := ["tusk", "wolfFang", "heartBone"]
const MADE := {"tuskDagger": {"tusk": 1, "leather": 1, "sinew": 1, "wood": 1}, "fangNecklace": {"wolfFang": 3, "sinew": 1}}

func _rules_() -> void:
	for k: String in RARE + MADE.keys():
		var I: Dictionary = Play.ITEM.get(k, {})
		ok("%s is a thing with a shape, a picture and words" % k, not I.is_empty() and Data.mesh(I.model) != null and ResourceLoader.exists("res://ui/icon/%s.png" % k) and ResourceLoader.exists("res://ui/icon_lit/%s.png" % k) and UiFacts.words(k) != "")
		ok("and somebody gives silver for it", Trade.WORTH.has(k) and Trade.offer(k) != {})
		if k in RARE: ok("and it is rare", I.get("rare", false))
	for k: String in MADE:
		var r: Array = Play.RECIPES.filter(func(q: Dictionary) -> bool: return q.it == k)
		ok("%s is made in one way" % k, r.size() == 1 and r[0].c == MADE[k], str(r))
		var held: Dictionary = Play.S.held
		Play.S.held = {}
		ok("which he does not know before he holds what it is made of", not r[0] in Play.known())
		Play.S.held = {r[0].key: 1}
		ok("and knows then", r[0] in Play.known())
		Play.S.held = held
	# the necklace, made by hand and put on
	for i in Play.S.slots.size(): Play.S.slots[i] = null
	Play.S.gear.erase("neck")
	Play.give("wolfFang", 3)
	Play.give("sinew", 1)
	var st := Play.max_st()
	var hp := Play.max_hp()
	var how: Dictionary = Play.RECIPES.filter(func(q: Dictionary) -> bool: return q.it == "fangNecklace")[0]
	ok("the necklace is made by hand", Play.make(how) and Play.S.gear.get("neck") == "fangNecklace")
	ok("ten more breath, and no more health", Play.max_st() == st + 10.0 and Play.max_hp() == hp, "%.0f to %.0f" % [st, Play.max_st()])
	ok("the card says so", UiFacts.numbers("fangNecklace").get("Breath", "") == "+10, always", str(UiFacts.numbers("fangNecklace")))
	Play.S.slots[0] = {"it": "amberNecklace", "n": 1}
	Play.use(0)
	ok("one of them at a time", Play.S.gear.neck == "amberNecklace" and Play.count("fangNecklace") == 1 and Play.max_st() == st and Play.max_hp() == hp + 10.0)
	Play.S.gear.erase("neck")
	# taken apart the tusk is his again
	for i in Play.S.slots.size(): Play.S.slots[i] = null
	Things.benches.append({"x": main.hero.p.x, "z": main.hero.p.z, "y": main.hero.p.y})
	Play.S.slots[0] = {"it": "tuskDagger", "n": 1}
	Play.S.hand = 0
	ok("taken apart it gives the tusk back", Play.apart(0) and Play.count("tusk") == 1 and Play.count("tuskDagger") == 0, str(Play.S.slots[0]))
	Things.benches.pop_back()

## What each does at its own pace, a minute of pressing as fast as it goes: the harm a second, and how much breath that costs.
func _pace_() -> void:
	row(["Weapon", "a blow", "blows a second", "harm a second", "breath a second", "reach", "from behind"])
	var got := {}
	var every := int(main.args.get("every", "6"))
	for w: String in String(main.args.get("arms", "woodSword,tuskDagger,stoneAxe,stoneSpear,flintAxe,flintSpear,shortSeax,seax,ironSword")).split(","):
		he([w], "rags", false)
		var b := post("farmer", 1.4)
		var harm := 0.0
		var blows := 0
		var breath := 0.0
		var was: float = b.hp
		for i in 3600:
			b.p = main.hero.p + Vector3(sin(main.hero.yaw), 0, cos(main.hero.yaw)) * 1.3
			b.push = Vector3.ZERO
			b.open = 0.0
			b.st = "rest"
			b.t = 99.0
			b.hp = 9999.0
			breath += 100.0 - Play.S.st
			Play.S.st = 100.0
			Fight.press(i % every < every / 2)
			await beat(1)
			if b.hp < 9999.0:
				blows += 1
				harm += 9999.0 - b.hp
		Fight.press(false)
		await beat(40)
		# one from behind on somebody who has noticed nothing
		b = post("farmer", 1.4)
		b.yaw = PI
		was = b.hp
		await strike()
		got[w] = harm / 60.0
		row([w, "%.1f" % (Fight.arm(w).d * float(Play.ITEM[w].get("pw", 1.0))), "%.1f" % (blows / 60.0), "%.1f" % (harm / 60.0), "%.1f" % (breath / 60.0), "%.2f" % Fight.arm(w).reach, "%.0f" % (was - b.hp)])
	if got.has("tuskDagger") and got.has("woodSword"): ok("the dagger does more in a while than the wooden sword", got.tuskDagger > got.woodSword * 1.02, "%.1f to %.1f" % [got.tuskDagger, got.woodSword])
	if got.has("tuskDagger") and got.has("flintSpear"): ok("and less than flint", got.tuskDagger < got.flintSpear, "%.1f to %.1f and %.1f" % [got.tuskDagger, got.get("flintAxe", 0.0), got.flintSpear])

## How many blows it takes, the last of three the harder, till each of them lies: for the table in docs/state/arms.md.
func _count_() -> void:
	row(["Weapon", "an axeman", "in a guard's coat", "a housecarl", "a captain"])
	for w: String in String(main.args.get("arms", "woodSword,tuskDagger,stoneAxe,flintAxe,flintSpear,shortSeax")).split(","):
		var L := [w]
		for q: Array in [["axeman", 70.0, 0.0], ["axeman", 70.0, 1.0], ["housecarl", 80.0, -1.0], ["captain", 170.0, -1.0]]:
			he([w], "rags", false)
			var b := post(q[0] if Foes.MEN.has(q[0]) else "axeman", 1.4)
			var mail: float = b.K.get("mail", 0.0) if q[2] < 0.0 else q[2] * float(Garb.look("guard", 0).mail)
			var A := Fight.arm(w)
			var one: float = A.d * float(Play.ITEM[w].get("pw", 1.0)) * (1.125 if int(A.get("chain", 2)) == 3 else 1.0)
			L.append(ceili(q[1] / (one * (1.0 - mail))))
		row(L)

func _near(n: String, c: Vector3, from: Vector3, lens := 26.0) -> void:
	main.free_eye = true
	main.cam.fov = lens
	main.cam.global_position = c + from
	main.cam.look_at(c)
	await shot(n)
	main.free_eye = false

func _held_() -> void:
	he(["tuskDagger"], String(main.args.get("wear", "leather")), false)
	Arena.clear()
	var h: Hero = main.hero
	h.place(Arena.at, PI)
	on_(40)
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var side := Vector3(-f.z, 0, f.x)      # his right
	await _near("held_right", h.p + side * 0.25 + Vector3(0, 0.95, 0), side * 2.0 + f * 1.1 + Vector3(0, 0.25, 0))
	await _near("held_front", h.p + Vector3(0, 1.0, 0), f * 3.2 + Vector3(0, 0.3, 0), 32.0)
	await _near("hip_empty", h.p - side * 0.2 + Vector3(0, 0.9, 0), -side * 2.0 + f * 0.5 + Vector3(0, 0.2, 0))
	Play.S.hand = 1
	Play.wear()
	on_(40)
	await _near("hip_left", h.p - side * 0.2 + Vector3(0, 0.9, 0), -side * 1.7 + f * 1.1 + Vector3(0, 0.2, 0), 22.0)
	await _near("hip_front", h.p + Vector3(0, 0.95, 0), f * 2.6 - side * 0.5 + Vector3(0, 0.2, 0))

func _ground_() -> void:
	he(["tuskDagger"], "leather", false)
	Arena.clear()
	var h: Hero = main.hero
	h.place(Arena.at, PI)
	on_(10)
	var f := Vector3(sin(h.yaw), 0, cos(h.yaw))
	var i := 0
	for k: String in RARE + MADE.keys():
		Lying.add(k, 1, h.p + f * 1.6 + Vector3(-f.z, 0, f.x) * (i - 2) * 0.45)
		i += 1
	on_(30)
	await _near("ground", h.p + f * 1.7, -f * 1.5 + Vector3(0, 1.7, 0), 40.0)

## The cards by the pointer, the board of the bench, and his bag with all of it.
func _cards_() -> void:
	main.hud.visible = true
	he(["woodSword"], "leather", false)
	Arena.clear()
	for k: String in ["tusk", "wolfFang", "heartBone", "leather", "sinew", "wood", "wolfPelt", "berries"]: Play.give(k, 3, true)
	Play.give("tuskDagger", 1, true)
	Play.give("fangNecklace", 1, true)
	Play.S.gear.neck = "amberNecklace"
	on_(20)
	UI.open("bag")
	on_(30)
	var at := func(it: String) -> int:
		for i in Play.S.slots.size(): if Play.S.slots[i] and Play.S.slots[i].it == it: return i
		return -1
	for k: String in ["tuskDagger", "fangNecklace", "tusk", "heartBone"]:
		UI.it.panels.bag.over = {"k": "bag", "i": at.call(k)}
		on_(20)
		await shot("card_" + k)
	UI.shut()
