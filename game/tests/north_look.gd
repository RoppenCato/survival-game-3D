extends Bot
## The north in its lights and weathers:   W=3440 H=1440 T=170 sh tools/run.sh water=north bot=north_look most=160 out=C:/folder [bare=1: without the boards] [only=noon,town,night,thurs,lights,tracks,snow]
const VIEWS := {"fjord": [Vector3(6, 3.0, 88), 3.14, -0.02]}      # from a ship on her way in, some 90 m off

func play() -> void:
	var only := Array((main.args.get("only", "noon,night,thurs,lights,tracks,snow") as String).split(","))
	Play.S.did["seen:kaldey"] = true
	await tp(-26.0, 14.0, 5.0, -40.0)
	await secs(16.0)
	main.hud.visible = not main.args.has("bare")
	Weather.set_kind("clear")
	if "noon" in only:
		Play.S.day.t = 13.0
		await _far("fjord_noon", "fjord")
	if "town" in only:      # the market at midday with some of them about, and the Warm Hall with the tussar at home
		Play.S.day.t = 13.0
		await tp(12.0, -34.0, -20.0, -38.0)
		await until(func(): return Folk._places[0].laid, 20.0)
		var n := 0
		for q in Folk.list:
			if q.more.has("troll") or n > 8 or q.n in ["Skuli", "Hrafn"]: continue
			Folk.put(q.n, 4.5 - n * 1.25, -36.4 + sin(n * 2.3) * 1.9, 1.2 + 0.9 * sin(n * 1.7))
			n += 1
		await secs(6.0)
		await pic("market_folk", {"dist": 4.5, "pitch": 0.06})
		await tp(Cave.MOUTH.x, Cave.MOUTH.z + 6.0, Cave.MOUTH.x, Cave.MOUTH.z)
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 8.0)
		await tp(2699.5, 20.5, 2698.0, 32.0)
		await secs(4.0)
		await pic("warm_hall", {"dist": 4.5, "pitch": 0.04})
		Cave.leave()
		await until(func(): return not Cave.inside() and UI.fading == null, 8.0)
	if "night" in only:
		Play.S.day.t = 22.5
		await _far("fjord_night", "fjord")
		await tp(20.0, -19.5, 0.0, -17.5)
		await secs(3.0)
		await pic("lane_night", {"dist": 5.5, "pitch": 0.08})
	if "thurs" in only:
		Play.S.day.t = 22.5
		var w: Array = Waters.it.thurs
		await tp(w[0][0] - 34.0, w[0][1] + 10.0, w[0][0], w[0][1])
		await secs(24.0)
		var t: Foe = Beasts.list.filter(func(b): return b.k == "thurs")[0]
		look(t.p.x, t.p.z)
		h().yaw = main.view.yaw
		await secs(0.4)
		await pic("thurs_night", {"dist": 7.0, "pitch": 0.06})
	if "lights" in only:
		Play.S.day.t = 23.2
		Aurora.own = 1.0
		await tp(-26.0, 14.0, 5.0, -40.0)
		await secs(25.0)
		await _far("lights_fjord", "fjord")
		await tp(236.0, -62.0, 262.0, -120.0)
		await secs(3.0)
		await pic("lights_fonn", {"dist": 6.0, "pitch": -0.12})
		Aurora.own = -1.0
	if "tracks" in only:
		Weather.set_kind("clear")
		Play.S.day.t = 13.0
		await tp(236.0, -62.0, 262.0, -120.0)
		await secs(3.0)
		key(KEY_W)
		await secs(5.0)
		main.view.yaw += 0.7
		await secs(3.0)
		key(KEY_W, false)
		await secs(1.5)
		main.view.yaw += PI * 0.80
		await secs(0.5)
		await pic("tracks", {"dist": 5.0, "pitch": 0.24})
		Rime._next.clear()
		await secs(0.55)
		await pic("breath", {"dist": 2.2, "pitch": 0.05})
		say("snow round him %.2f deep, he goes %.2f down" % [Rime.deep(h().p.x, h().p.z), Rime.sunk])
		Weather.set_kind("snow")
		await secs(50.0)
		main.view.yaw += 0.5
		Rime._next.clear()
		await secs(0.5)
		say("snowing %.2f, on him %s" % [Sky3.now.snow, Rime._snow.get(h().get_instance_id())])
		await pic("snowed", {"dist": 2.6, "pitch": 0.12})
		await tp(-26.0, 14.0, 5.0, -40.0)
		await secs(2.0)
		key(KEY_W)
		await secs(2.0)
		key(KEY_W, false)
		await pic("tracks_town", {"dist": 5.0, "pitch": 0.3})
	if "snow" in only:
		Play.S.day.t = 14.0
		await tp(-26.0, 14.0, 5.0, -40.0)
		Weather.set_kind("snow")
		await secs(45.0)
		Play.S.day.t = 14.0
		await secs(1.0)
		await pic("snow_landing", {"dist": 6.0, "pitch": 0.04})
		await tp(9.0, -36.0, -14.0, -38.0)
		await secs(3.0)
		await pic("snow_market", {"dist": 6.0, "pitch": 0.08})

func _far(name_: String, v: String) -> void:
	main.hud.visible = false
	for i in 2:
		_eye(VIEWS[v][0], VIEWS[v][1], VIEWS[v][2])
		await step(12)
	_eye(VIEWS[v][0], VIEWS[v][1], VIEWS[v][2])
	await pic(name_)
	main.free_eye = false
	main.hud.visible = not main.args.has("bare")

func _eye(at: Vector3, yaw: float, pitch: float) -> void:
	main.free_eye = true
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-pitch, yaw + PI, 0)), at)
	RenderingServer.global_shader_parameter_set("uHero", Vector3(at.x, Land.height(at.x, at.z), at.z))

