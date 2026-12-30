extends "res://tests/fight_test.gd"
## The numbers beside whom he strikes (src/ui/numbers.gd; Robin, 2026-12-30), with the whole game going on round them:
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=120 sh tools/run.sh bot=numbers_test out=C:/folder [only=light,heavy,open,sweep,shield,arrow,fire,others,choice,fight,trolls] most=90
## Each says what was taken, stands beside a head and not on it, and is gone within a second and a half

const ALL := "light,heavy,open,sweep,shield,arrow,fire,others,choice,fight,trolls"
var got: Array = []        ## every number that has stood on the glass since clean(): {k, v, r, who}
var crossed := 0           ## pictures in which two lay on each other
var over := 0              ## and those in which one lay on the one it is told of
var on_him := 0            ## or on himself, or on somebody's health

func play() -> void:
	Fight.start()
	Arena.O.wear = "rags"
	Arena.O.arms = ["ironSword"]
	Arena.start()
	Main.it.sky.hour = 12.0
	await secs(1.0)
	for p: String in String(main.args.get("only", ALL)).split(","):
		say("== " + p)
		UI.choices.numbers = "dealt"
		await call("_" + p)

func clean() -> void:
	UiNumbers.list = []
	got = []
	crossed = 0
	over = 0
	on_him = 0

## Lets the game go on, and keeps what stands on the glass.
func watch(s: float, stop := Callable(), shot := "") -> void:
	var seen := {}
	for i in roundi(s * 60.0):
		await step()
		await get_tree().process_frame
		var L: Array = UiNumbers.shown
		for a in L.size():
			for b in a: if (L[a].r as Rect2).grow(-1.5).intersects((L[b].r as Rect2).grow(-1.5)): crossed += 1
		for q: Dictionary in UiNumbers.list:
			if q.has("told"): continue
			q.told = true
			got.append({"k": q.k, "v": q.v, "who": q.who, "s": q.s})
		var me: Variant = main.hud._taken(h().p, 1.75)
		for q: Dictionary in L:
			if q.k != "taken" and me and (me as Rect2).grow(-2.0).intersects(q.r): on_him += 1
			for t: Rect2 in main.hud.foe_bars: if t.grow(-2.0).intersects(q.r): on_him += 1
			for b: Foe in Arena.foes:
				if not is_instance_valid(b) or b.get_instance_id() != q.who: continue
				var him: Variant = main.hud._taken(b.p, b.K.tall)
				if b.p.distance_to(h().p) > 0.1 and him and (him as Rect2).grow_individual(-(him.size.x * 0.22), 0, -(him.size.x * 0.22), 0).intersects(q.r): over += 1
		if shot and not main.hero.down and got.size() and not seen.has(1) and UiNumbers.list.size() and UiNumbers.list[-1].t > 0.12 and UiNumbers.list[-1].t < 0.4:
			seen[1] = true
			await pic(shot)
		if stop.is_valid() and stop.call(): return

func strike(heavy := false) -> void:
	Play.S.st = 100.0
	button(MOUSE_BUTTON_LEFT, true)
	await step(50 if heavy else 2)
	button(MOUSE_BUTTON_LEFT, false)

func one(kind: String, d := 1.7) -> Foe:
	he(["ironSword"])
	var b := post(kind, d)
	b.most = float(b.K.hp)
	b.hp = b.most * 0.96
	main.view.pitch = 0.16
	await secs(0.6)
	clean()
	return b

func _light() -> void:
	for kind: String in ["farmer", "boar", "wolf"]:
		var b := await one(kind)
		var hp := b.hp
		await strike()
		await watch(0.7, Callable(), "light_" + kind)
		want(got.size() == 1 and got[0].k == "blow" and absf(got[0].v - (hp - b.hp)) < 0.02, "%s: one number, and it is what the blow took: %s of %.1f" % [kind, got.map(func(q: Dictionary) -> Array: return [q.k, q.s]), hp - b.hp])
		want(over == 0 and on_him == 0 or b.K.tall < 1.2 and on_him == 0, "%s: beside it, on neither of them (%d, %d)" % [kind, over, on_him])
		await watch(0.8)
		want(UiNumbers.list.is_empty() and UiNumbers.shown.is_empty(), "%s: and soon gone" % kind)

func _heavy() -> void:
	var b := await one("captain")
	var hp := b.hp
	await strike(true)
	await watch(0.8, Callable(), "heavy")
	want(got.any(func(q: Dictionary) -> bool: return q.k == "big"), "a heavy blow's is the larger one: %s, %.1f" % [got.map(func(q: Dictionary) -> Array: return [q.k, q.s]), hp - b.hp])

func _open() -> void:
	var b := await one("axeman")
	b.open = 3.0
	await strike()
	await watch(0.7, Callable(), "open")
	want(got.size() >= 1 and got[0].k == "deep", "one who stands open: gold %s" % str(got.map(func(q: Dictionary) -> Array: return [q.k, q.s])))

func _sweep() -> void:
	var b := await one("farmer", 1.6)
	he(["daneAxe"])
	for x: float in [-0.75, 0.75]:
		var c := Arena.put("farmer", Arena.at.x + x, Arena.at.z - 1.5)
		c.dummy = true
		c.st = "rest"
		c.t = 99.0
		c.see = 0.0
		c.yaw = 0.0
		Arena.foes.append(c)
	await secs(0.5)
	clean()
	await strike()
	await watch(1.2, Callable(), "sweep")
	var n := func(k: String) -> int: return got.filter(func(q: Dictionary) -> bool: return q.k == k).size()
	want(got.size() >= 2 and n.call("part") >= 1, "a broad blow over three: %s" % str(got.map(func(q: Dictionary) -> Array: return [q.k, q.s])))
	want(crossed <= 3, "no two on each other for more than a moment (%d pictures)" % crossed)
	b.hp = 0.0

func _shield() -> void:
	var b := await one("axeman")
	var hp := b.hp
	for i in 20:
		b.up = 9.0
		b.open = 0.0
		b.no_up = 0.0
		b.st = "close"
		if i == 2: await strike()
		await watch(0.05)
	want(absf(hp - b.hp) < 0.01 and got.is_empty(), "a shield that holds gives no number: %s, %.1f lost" % [str(got), hp - b.hp])

func _arrow() -> void:
	he(["bow"])
	var b := post("farmer", 9.0)
	b.most = float(b.K.hp)
	b.hp = b.most
	Play.S.gear.quiver = "quiver"
	Play.S.arrows = 20
	await secs(0.4)
	clean()
	button(MOUSE_BUTTON_RIGHT, true)
	for i in 110:
		var c := main.cam.global_position
		main.view.yaw = atan2(b.p.x - c.x, b.p.z - c.z)
		main.view.pitch = atan2(c.y - b.p.y - 1.1, Vector2(b.p.x - c.x, b.p.z - c.z).length())
		await step()
	await strike()
	await watch(1.0, Callable(), "arrow")
	button(MOUSE_BUTTON_RIGHT, false)
	want(got.size() == 1 and absf(got[0].v - (b.most - b.hp)) < 0.02, "an arrow's too: %s of %.1f" % [str(got.map(func(q: Dictionary) -> Array: return [q.k, q.s])), b.most - b.hp])

func _fire() -> void:
	var b := await one("wolf", 2.4)
	b.hp = b.most
	b.by_him = true
	b.burn(4.0)
	await watch(4.6, Callable(), "fire")
	var all := 0.0
	for q: Dictionary in got: all += q.v
	want(got.size() in [3, 4, 5] and got.all(func(q: Dictionary) -> bool: return q.k == "fire"), "it burns, and that is told in lumps: %s" % str(got.map(func(q: Dictionary) -> String: return q.s)))
	want(absf(all - (b.most - b.hp)) < 0.3, "which are all it took: %.1f of %.1f" % [all, b.most - b.hp])

func _others() -> void:
	var b := await one("farmer")
	b.hurt(9.0, b.p + Vector3(1, 0, 0), 0.8, {})
	await watch(0.5)
	want(got.is_empty() and b.hp < b.most * 0.96 - 5.0, "what somebody else does is not told")
	b.hurt(b.most * 20.0, b.p + Vector3(1, 0, 0), 0.8, {"him": true})
	await watch(0.4)
	want(got.size() == 1 and got[0].v <= b.most, "and what only kills says no more than there was: %s" % str(got.map(func(q: Dictionary) -> String: return q.s)))

func _choice() -> void:
	UI.choices.numbers = "none"
	var b := await one("farmer")
	await strike()
	await watch(0.7)
	want(got.is_empty() and b.hp < b.most * 0.96, "switched off there are none")
	for how: String in ["dealt", "both"]:
		UI.choices.numbers = how
		b = await one("farmer")
		Play.S.hp = 100.0
		Fight.struck(12.0, b)
		await watch(0.7, Callable(), "taken_" + how)
		want(got.size() == (1 if how == "both" else 0), "%s: what he takes himself %s" % [how, str(got.map(func(q: Dictionary) -> Array: return [q.k, q.s]))])

## A whole fight against three, hammering: never two on each other, and all he did is told.
func _fight() -> void:
	he(["ironSword"], "rags", true)
	Arena.clear()
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	for x: float in [-1.6, 0.0, 1.6]: Arena.foes.append(Arena.put("wolf", Arena.at.x + x, Arena.at.z - 5.0))
	clean()
	Fight.stat.dealt = 0.0
	var n := 0
	for i in 34:
		Play.S.hp = 100.0
		if i % 2 == 0: await strike()
		await watch(0.22, Callable(), "fight_%d" % n if i % 6 == 3 else "")
		if i % 6 == 3: n += 1
		if Arena.foes.all(func(b: Foe) -> bool: return not is_instance_valid(b) or not b.alive): break
	var all := 0.0
	for q: Dictionary in got: all += q.v
	say("%d numbers, %.0f told; %.0f counted by the fight" % [got.size(), all, Fight.stat.dealt])
	want(got.size() >= 3 and all >= Fight.stat.dealt - 0.5, "all he did is told")
	want(crossed <= 4 and on_him <= 12, "no two on each other, none on him or on a health for more than a moment (%d, %d pictures)" % [crossed, on_him])

## The great ones, by night: the number stands where one sees it, however high the head is.
func _trolls() -> void:
	for kind: String in ["brute", "jutul", "crawler", "old"]:
		Arena.begin({kind: 1})
		he(["ironSword"], "mail", true)
		Arena.O.arms = ["ironSword"]
		await secs(1.5)
		var b: Foe = Arena.foes[0]
		clean()
		Fight.stat.dealt = 0.0
		var off := 0
		var n := 0
		for i in 40:
			if not is_instance_valid(b) or not b.alive: break
			Play.S.hp = 100.0
			h().down = false
			var to: Vector3 = b.p - h().p
			var gap := Vector2(to.x, to.z).length()
			if gap > b.K.r + 1.5:
				var u := Vector3(to.x, 0, to.z).normalized()
				h().place(b.p - u * (float(b.K.r) + 1.2), atan2(u.x, u.z))
			look(b.p.x, b.p.z)
			await strike()
			await watch(0.55, Callable(), "troll_%s_%d" % [kind, n] if n < 2 else "")
			for q: Dictionary in UiNumbers.shown: if not Rect2(Vector2.ZERO, main.hud.size).encloses(q.r): off += 1
			if got.size() and i % 5 == 4: n += 1
			if got.size() >= 7: break
		want(got.size() >= 3 and off == 0, "%s: %s, all of them on the glass (%d outside)" % [kind, str(got.map(func(q: Dictionary) -> String: return q.k + " " + q.s)), off])
	Arena._room_for({"farmer": 1})
