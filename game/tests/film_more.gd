extends "res://tests/film.gd"
## More of the trailer:  BOT=film_more sh tools/film/shot.sh boar|shadow|village C:/folder      and in the north: ... skuggaby|thurs C:/folder water=north

## Wolves come out of the wood at him in the evening; he strikes at the nearest and springs aside. The eye goes slowly round them.
func shot_wolves() -> void:
	Play.S.seen.woke = 1
	dressed({"tunic": "tunic", "hood": null, "cloak": null}, "ironSword")
	sky(float(main.args.get("hour", "19.4")))
	var x := float(main.args.get("x", "60"))
	var z := float(main.args.get("z", "4"))
	await ready_(8.0)
	await tp(x, z, x, z + 10.0)
	for b in Beasts.list: if b.d < 60.0: b.p.x += 600.0
	var L: Array = []
	for i in 3:
		var b := Beasts.make("wolf", x - 2.5 + i * 2.6, z + 11.0 + (i % 2) * 2.0, {"once": true})
		b.yaw = PI
		b.st = "rouse"
		b.t = 0.2 + i * 0.5
		L.append(b)
	await ready_(float(main.args.get("wait", "1.0")))
	var mid := func() -> Vector3:
		return h().p + Vector3(0, 0.95, 0)
	eye([[0.0, Vector3(x + 3.6, h().p.y + 0.9, z - 2.4), mid, 50.0], [7.0, Vector3(x + 4.4, h().p.y + 1.3, z + 2.6), mid, 50.0]])
	begin()
	var next := [0.0]
	await run(7.0, func(s: float) -> void:
		Play.S.hp = Play.max_hp()
		Fight._red = 0.0
		var A := L.filter(func(q: Foe) -> bool: return q.alive)
		if A.is_empty(): return
		A.sort_custom(func(p: Foe, q: Foe) -> bool: return p.d < q.d)
		var b: Foe = A[0]
		main.view.yaw = lerp_angle(main.view.yaw, atan2(b.p.x - h().p.x, b.p.z - h().p.z), 0.2)
		if b.d < 2.7 and s > next[0]:
			click()
			next[0] = s + 0.55)
	over()

## The largest shadow goes under the ship, seen from over her mast.
func shot_shadow() -> void:
	sky(11.0)
	var c: Ship.Craft = await _ship("karve", float(main.args.get("way", "0.2")), LOOK)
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
	sky(float(main.args.get("hour", "19.5")))
	Aurora.own = 1.0
	await tp(-26.0, 14.0, 5.0, -40.0)
	await ready_(26.0)
	eye([[0.0, Vector3(10.0, 5.0, 92.0), Vector3(-8.0, 26.0, 0.0), 58.0], [8.0, Vector3(4.0, 4.0, 72.0), Vector3(-6.0, 22.0, 0.0), 58.0]])
	UI.choices.nights = 1.0
	begin()
	await run(float(main.args.get("long", "8.0")))
	over()

## He stands small before the rime-thurs, who gets up and comes.
func shot_thurs() -> void:
	dressed({"hood": "wolfHood", "cloak": "wolfCloak"})
	sky(float(main.args.get("hour", "21.4")))
	UI.choices.nights = 1.0
	Aurora.own = 1.0
	var w: Array = Waters.it.thurs
	await tp(w[0][0] - 40.0, w[0][1] + 10.0, w[0][0], w[0][1])
	await ready_(22.0)
	var L: Array = Beasts.list.filter(func(b): return b.k == "thurs")
	var t_: Foe = L[0]
	var far := float(main.args.get("far", "42"))
	tp(t_.p.x - far * 0.95, t_.p.z + far * 0.32, t_.p.x, t_.p.z)
	await ready_(float(main.args.get("wait", "1.5")))
	print("thurs %s %.0f m" % [t_.st, t_.d])
	eye([[0.0, him(2.2, 0.8, -7.0), func() -> Vector3: return t_.p + Vector3(0, 4.0, 0), 50.0], [1.0, him(2.2, 0.8, -7.2), func() -> Vector3: return t_.p + Vector3(0, 5.0, 0), 50.0], [3.4, him(2.0, 0.5, -7.6), func() -> Vector3: return t_.p + Vector3(0, 13.0, 0), 58.0], [6.0, him(1.8, 0.5, -7.8), func() -> Vector3: return t_.p + Vector3(0, 14.0, 0), 58.0]])
	begin()
	await run(6.0, func(_s: float) -> void: Play.S.hp = Play.max_hp())
	over()

## The south's great city on its hill, from the water below it.
func shot_city() -> void:
	dressed()
	sky(float(main.args.get("hour", "18.6")))
	var a := float(main.args.get("a", "0.3"))
	var u := Vector2(sin(a), cos(a))
	var r := 40.0
	while Land.coast(u.x * r, u.y * r) > -30.0 and r < 600.0: r += 5.0
	print("the water begins %.0f m from its middle" % r)
	var s := u
	while r > 60.0 and Land.coast(s.x * (r - 45.0), s.y * (r - 45.0)) < 3.0: r -= 5.0
	await tp(u.x * (r - 45.0), u.y * (r - 45.0), 0.0, 0.0)
	await ready_(8.0)
	var w := Vector2(-u.y, u.x)
	var top := Land.height(0.0, 0.0)
	eye([[0.0, Vector3(u.x * (r + 30.0) + w.x * 40.0, 9.0, u.y * (r + 30.0) + w.y * 40.0), Vector3(0, top * 0.6 + 6.0, 0), 46.0], [7.0, Vector3(u.x * (r + 5.0) + w.x * 12.0, 14.0, u.y * (r + 5.0) + w.y * 12.0), Vector3(0, top * 0.6 + 8.0, 0), 46.0]])
	begin()
	await run(7.0)
	over()
