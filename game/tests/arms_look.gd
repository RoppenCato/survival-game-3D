extends "res://tests/arms_test.gd"
## Pictures of the new fighting, from the player's own eye:   W=1720 H=720 sh tools/run.sh bot=arms_look out=C:/folder [only=fly,shield,ripe,leap,rest,arms,side,gear,carry,seat]

func play() -> void:
	Fight.start()
	Beasts.tick(0.0)
	Arena.O.wear = "leather"
	Arena.O.arms = ["ironSword"]
	Arena.start()
	UI.shut()
	Main.it.sky.hour = 11.0
	for p: String in String(main.args.get("only", "fly,shield,ripe,leap,rest,arms")).split(","): await call("_" + p + "_")

## The whole game goes on for so many frames; nothing but the fight is stepped by hand elsewhere.
func on_(n: int) -> void:
	for i in n: main.step(T)
	secs_played += n * T

func shot(n: String) -> void:
	main.step(0.0001)
	for i in 2: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.9)

func _fly_() -> void:
	for arms: String in ["bow", "raidSpear", "throwAxe", "crossbow"]:
		he([arms], "leather", true)
		var b := post("farmer", 12.0)
		_look_at(b)
		Fight.guard(true)
		on_(110)
		await shot("aim_" + arms)
		Fight.press(true)
		Fight.press(false)
		var n := 0
		while Fight._arrows.is_empty() and n < 40:
			on_(1)
			n += 1
		on_(3 if arms in ["bow", "crossbow"] else 9)
		await shot("fly_" + arms)
		on_(60)
		Fight.guard(false)
		await shot("after_" + arms)

func _shield_() -> void:
	he(["ironSword"], "leather", true)
	var b := post("axeman", 1.6)
	up(b)
	on_(30)
	await shot("shield_up")
	Fight.press(true)
	on_(1)
	Fight.press(false)
	for i in 4:
		on_(3)
		await shot("shield_struck%d" % i)

func _ripe_() -> void:
	for kind: String in ["axeman", "spearman", "captain", "wolf", "bear"]:
		he(["ironSword"], "leather", true)
		var b := post(kind, 2.4)
		on_(20)
		b.dummy = false
		var with: Array = b.K.atk.filter(func(q): return kind == "captain" and q.get("bash"))      # his shield is what strikes
		var A: Dictionary = with[0] if with else b.K.atk[0]
		Foes._begin(b, A, A.wind)
		var n := 0
		var at := [0.05, 0.5, 0.98]
		while n < 3 and b.alive and b.st in ["wind", "strike"]:
			on_(1)
			if b.ripe() >= at[n]:
				await shot("ripe_%s%d" % [kind, n])
				n += 1

func _leap_() -> void:
	for arms: String in ["ironSword", "raidAxe", "raidSpear", "maul"]:
		he([arms], "leather", false)
		var b := post("farmer", 3.0)
		_look_at(b)
		main.hands.jump = true
		on_(8)
		Fight.press(true)
		Fight.press(false)
		for i in 5:
			on_(8 if i < 4 else 5)
			await shot("leap_%s%d" % [arms, i])

func _rest_() -> void:
	for q: Array in [["raidSpear", 0.30], ["throwAxe", 0.30]]:
		he([q[0]], "leather", false)
		Arena.clear()
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		main.view.pitch = q[1]
		on_(30)
		Fight.guard(true)
		on_(15)
		Fight.press(true)
		Fight.press(false)
		on_(120)
		Fight.guard(false)
		on_(30)
		await shot("rest_" + q[0])
		var o: Dictionary = Lying.thrown()[0]
		var d := Vector2(o.x - main.hero.p.x, o.z - main.hero.p.z)
		var to := Vector2(main.hero.p.x, main.hero.p.z) + d.normalized() * (d.length() - 2.6)
		main.hero.place(Vector3(to.x, Land.height(to.x, to.y), to.y), atan2(d.x, d.y))
		main.view.yaw = atan2(d.x, d.y) + 0.35
		main.view.pitch = 0.32
		on_(30)
		await shot("near_" + q[0])

func _arms_() -> void:
	for arms: String in ["daneAxe", "maul", "longSword", "morningStar", "seax", "throwAxe", "crossbow"]:
		he([arms], "leather", true)
		var b := post("farmer", 1.8)
		_look_at(b)
		on_(40)
		await shot("hold_" + arms)

## Each of them seen from the side, near: how he stands with it, and at the height and the end of its first blow.
func _side_() -> void:
	main.free_eye = true
	for arms: String in String(main.args.get("arms", "daneAxe,maul,longSword,morningStar,seax,crossbow,throwAxe")).split(","):
		he([arms], "leather", false)
		var b := post("farmer", 1.9)
		on_(40)
		var h: Hero = main.hero
		var see := func(n: String) -> void:
			var f := Vector3(sin(h.yaw), 0.0, cos(h.yaw))
			var c: Vector3 = h.p + f * 0.8 + Vector3(0, 1.05, 0)
			main.cam.fov = 40.0
			main.cam.global_position = c + Vector3(-f.z, 0.0, f.x) * 4.6 + f * 1.0 + Vector3(0, 0.5, 0)
			main.cam.look_at(c)
			await shot("side_%s_%s" % [arms, n])
		await see.call("a")
		Fight.press(true)
		Fight.press(false)
		on_(9)
		await see.call("b")
		on_(9)
		await see.call("c")
		on_(8)
		await see.call("d")
	main.free_eye = false

## Each set of clothes on him as he runs, sneaks, winds up, strikes and guards, near by, from behind and from the side (sets=jarl,long,..; arms=, shield=).
func _gear_() -> void:
	main.free_eye = true
	var H: Hands = main.hands
	for w: String in String(main.args.get("sets", "padded,plates,mail,long,jarl,north,troll")).split(","):
		var sh: String = main.args.get("shield", "paintShield")
		he(String(main.args.get("arms", "plainSword")).split(","), w, false)
		Arena.O.shield = sh if sh != "none" else false
		Arena.gear()
		Arena.clear()
		var h: Hero = main.hero
		for q: Array in [["stand", 0, 2.7], ["run", 34, 2.7], ["run", 7, 1.3], ["sneak", 60, 2.3], ["blow", 8, 3.6], ["guard", 40, 0.7]]:
			h.place(Arena.at, PI)
			main.view.yaw = PI
			H.k.w = 1.0 if q[0] in ["run", "sneak"] else 0.0
			H.sneak_on = q[0] == "sneak"
			Fight.guard(q[0] == "guard" and sh != "none")
			on_(20)
			if q[0] == "blow":
				Fight.press(true)
				on_(1)
				Fight.press(false)
			on_(q[1])
			var c: Vector3 = h.p + Vector3(0, 0.98 if q[0] != "sneak" else 0.8, 0)
			var a: float = h.yaw + q[2]
			main.cam.fov = 34.0
			main.cam.global_position = c + Vector3(sin(a), 0.22, cos(a)) * 3.9
			main.cam.look_at(c)
			await shot("gear_%s_%s%d" % [w, q[0], roundi(q[2] * 10)])
			H.k.w = 0.0
			H.sneak_on = false
			Fight.guard(false)
	main.free_eye = false

## What hangs on him while something else is in his hand, and each shield on his arm and on his back (from behind on the left, and before on the right).
func _carry_() -> void:
	main.free_eye = true
	for q: Array in [["bow", "jarlSword", "paintShield", "mail"], ["elmBow", "beardedAxe", "ironShield", "long"], ["hornBow", "seax", "hideShield", "north"], ["torch", "waveSword", "ironShield", "jarl"], ["broadSpear", "plainSword", "ironShield", "padded"],
			["longSpear", "copperAxe", "hideShield", "troll"], ["daneAxe", "shortSeax", "paintShield", "plates"], ["maul", "beardedAxe", "paintShield", "wolf"], ["javelin", "jarlSword", "ironShield", "bear"], ["longSword", "raidAxe", "hideShield", "leather"], ["crossbow", "plainSword", "ironShield", "mail"], ["ironMace", "seax", "paintShield", "long"]]:
		if main.args.has("arms") and not q[0] in String(main.args.arms).split(","): continue
		Play.S.paint = Goods.PAINTS.keys()[(["jarl", "long", "mail", "padded", "bear", "plates", "wolf"].find(q[3]) + 10) % 10]
		he([q[0], q[1]], q[3], false)
		Arena.O.shield = q[2]
		Arena.gear()
		Arena.clear()
		var h: Hero = main.hero
		h.place(Arena.at, PI)
		main.view.yaw = PI
		on_(50)
		for a: float in [PI + 0.5, -0.6]:
			var c: Vector3 = h.p + Vector3(0, 1.0, 0)
			main.cam.fov = 34.0
			main.cam.global_position = c + Vector3(sin(h.yaw + a), 0.12, cos(h.yaw + a)) * 4.0
			main.cam.look_at(c)
			await shot("carry_%s_%s" % [q[0], "back" if a > 0.0 else "front"])
	main.free_eye = false

## Each set of clothes on him as he sits on the ground, pulls at the oars and lies (sets=).
func _seat_() -> void:
	main.free_eye = true
	Fig.lend("hero", "arnor", "sit_eat")
	for w: String in String(main.args.get("sets", "padded,plates,mail,long,jarl,north,troll")).split(","):
		he(["plainSword"], w, false)
		Arena.O.shield = false
		Arena.gear()
		Arena.clear()
		var h: Hero = main.hero
		for q: Array in [["sit", "sit_eat", 0.0, 0.0, 0.8], ["row", "row", 0.45, 0.15, 0.8], ["pull", "row", 0.45, 0.65, 2.5], ["lie", "lie", 0.5, 0.0, 1.0]]:
			h.place(Arena.at, PI)
			Play.S.away = true      # as at the supper, at the oars and in bed
			Play.wear()
			on_(5)
			h.fixed = {"x": h.p.x, "y": h.p.y + q[2], "z": h.p.z, "yaw": PI, "clip": q[1], "rate": 0.0001, "at": q[3], "k": 200.0}
			if q[0] == "lie": h.fixed.merge({"tilt": -PI / 2.0, "lie": true})
			on_(40)
			var c: Vector3 = h.p + Vector3(0, 0.55 if q[0] != "lie" else 0.1, 0)
			if q[0] == "lie": c.z += 0.9
			main.cam.fov = 34.0
			main.cam.global_position = c + Vector3(sin(h.yaw + q[4]), 0.45, cos(h.yaw + q[4])) * 3.0
			main.cam.look_at(c)
			await shot("seat_%s_%s" % [w, q[0]])
			h.fixed = null
	Play.S.away = false
	main.free_eye = false
