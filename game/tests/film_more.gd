extends "res://tests/film.gd"
## More of the trailer:  BOT=film_more sh tools/film/shot.sh boar|shadow|village C:/folder      and in the north: ... skuggaby|thurs C:/folder water=north

## The boar comes at him; he springs aside and strikes. The eye stands low beside them.
func shot_boar() -> void:
	Play.S.seen.woke = 1
	dressed({}, "woodSword")
	sky(17.4)
	var x := float(main.args.get("x", "60"))
	var z := float(main.args.get("z", "4"))
	await tp(x, z, x, z + 10.0)
	for b in Beasts.list: if b.d < 40.0: b.p.x += 600.0
	var b := Beasts.make("boar", x + 0.5, z + 9.5, {"once": true})
	b.yaw = PI
	await ready_(0.8)
	eye([[0.0, him(3.4, 0.7, -1.6), func() -> Vector3: return (h().p + b.p) * 0.5 + Vector3(0, 0.8, 0), 50.0], [6.0, him(2.6, 1.0, -3.2), func() -> Vector3: return (h().p + b.p) * 0.5 + Vector3(0, 0.8, 0), 50.0]])
	begin()
	var next := [0.0]
	await run(6.0, func(s: float) -> void:
		Play.S.hp = Play.max_hp()
		if not b.alive: return
		main.view.yaw = lerp_angle(main.view.yaw, atan2(b.p.x - h().p.x, b.p.z - h().p.z), 0.2)
		if b.st == "wind" or b.st == "charge" and b.d < 4.0:
			if s > next[0]:
				key(KEY_A, true)
				tap(KEY_Q)
				key(KEY_A, false)
				next[0] = s + 1.0
		elif b.d < 2.6 and s > next[0]:
			click()
			next[0] = s + 0.5)
	over()

## The largest shadow goes under the ship, seen from over her mast.
func shot_shadow() -> void:
	sky(11.0)
	var c: Ship.Craft = await _ship("karve", 250.0, 330.0, float(main.args.get("way", "1.6")))
	print("sent ", Deep.send(main.args.get("kind", "serpent")), " ", Deep.KIND.keys(), " ", Deep.one)
	await ready_(float(main.args.get("wait", "4")))
	eye([[0.0, of(c, -16.0, 34.0, -30.0), of(c, 0.0, 0.0, 6.0), 50.0], [9.0, of(c, -6.0, 40.0, -22.0), of(c, 0.0, 0.0, 8.0), 50.0]])
	begin()
	await run(9.0)
	over()

## A village by dusk from the way in to it, its people about.
func shot_village() -> void:
	dressed()
	sky(20.3)
	await tp(float(main.args.get("x", "378")), float(main.args.get("z", "107")), float(main.args.get("lx", "378")), float(main.args.get("lz", "60")))
	await ready_(4.0)
	eye([[0.0, him(-2.0, 2.2, -5.0), him(0.0, 1.6, 6.0), 48.0], [5.0, him(1.5, 1.8, -3.5), him(0.0, 1.6, 8.0), 48.0]])
	begin()
	await run(5.0, goes([Vector2(float(main.args.get("lx", "378")), float(main.args.get("lz", "60")))], "walk"))
	over()

## Skuggaby over the fjord under the northern lights.
func shot_skuggaby() -> void:
	Play.S.did["seen:kaldey"] = true
	dressed({"hood": "wolfHood", "cloak": "wolfCloak"})
	sky(23.2)
	Aurora.own = 1.0
	await tp(-26.0, 14.0, 5.0, -40.0)
	await ready_(26.0)
	eye([[0.0, Vector3(-6.0, 5.0, 96.0), Vector3(2.0, 17.0, 0.0), 56.0], [7.0, Vector3(6.0, 3.4, 78.0), Vector3(0.0, 13.0, 0.0), 52.0]])
	begin()
	await run(7.0)
	over()

## He stands small before the rime-thurs, who gets up and comes.
func shot_thurs() -> void:
	dressed({"hood": "wolfHood", "cloak": "wolfCloak"})
	sky(22.5)
	Aurora.own = 0.8
	var w: Array = Waters.it.thurs
	await tp(w[0][0] - 40.0, w[0][1] + 10.0, w[0][0], w[0][1])
	await ready_(22.0)
	var L: Array = Beasts.list.filter(func(b): return b.k == "thurs")
	var t_: Foe = L[0]
	tp(t_.p.x - 22.0, t_.p.z + 8.0, t_.p.x, t_.p.z)
	await ready_(float(main.args.get("wait", "1.5")))
	print("thurs %s %.0f m" % [t_.st, t_.d])
	eye([[0.0, him(1.2, 0.8, -3.4), func() -> Vector3: return t_.p + Vector3(0, 5.5, 0), 58.0], [6.0, him(0.6, 0.5, -2.6), func() -> Vector3: return t_.p + Vector3(0, 6.0, 0), 58.0]])
	begin()
	await run(6.0, func(_s: float) -> void: Play.S.hp = Play.max_hp())
	over()
