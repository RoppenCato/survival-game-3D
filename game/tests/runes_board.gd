extends Bot
## The runes' board looked at and pressed:   W=3440 H=1440 sh tools/run.sh bot=runes_board out=C:/folder [only=few,all,wake,try,none]

func play() -> void:
	main.sky.hour = float(main.args.get("clock", "11"))
	main.sky.pace = 0.0
	main.sky.tick(0.0, true)
	Play.S.name = "Eirik"
	for q in String(main.args.get("only", "none,few,all,wake,try")).split(","): await call("_" + q)

func _pic(n: String) -> void:
	for i in 3:
		main.step(F)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/board_%s.png" % [out, n])

func _none() -> void:
	Play.S.lib = {}
	Play.S.bound = {}
	Play.S.runes = {"ar": 1}
	UI.open("runes", "see")
	await secs(0.5)
	await _pic("none")
	UI.shut(true)

func _few() -> void:
	Play.S.runes = {"ar": 1, "strong": 1}
	Play.S.lib = {"reaper": 1, "stoneBiter": 1, "raven": 1, "catFoot": 1, "bloodlust": 1, "tooth": 1}
	Play.S.bound = {"heavy": "reaper", "dash": "raven", "foot": "catFoot", "hand": "bloodlust"}
	Play.S.used = {"reaper": 22, "raven": 60, "catFoot": 100}
	Play.S.blood = {"heavy": 0.55, "dash": 1.0}
	UI.open("runes", "see")
	UI.it.panels.runes._to("heavy")
	await secs(1.3)
	await _pic("few")
	UI.shut(true)

func _all() -> void:
	for k in Runes.DEF: Play.S.lib[k] = 1
	Play.S.bound = {"heavy": "reaper", "guard": "ram", "dash": "raven", "shot": "rain", "foot": "catFoot", "hand": "bloodlust", "eye": "tracker", "heart": "grudge"}
	Play.S.used = {"reaper": 22, "raven": 60, "catFoot": 100, "grudge": 20}
	Play.S.blood = {"heavy": 0.55, "dash": 1.0, "guard": 0.2, "shot": 0.75}
	UI.open("runes", "see")
	for p: String in UiRunes.places() + ["crown"]:
		UI.it.panels.runes._to(p)
		if p == "dash":
			UI.it.panels.runes.pick = "north"      # the world's own, the sixth stone of that row
			UI.it.panels.runes.refresh()
		await secs(1.1)
		if main.args.has("every") or p in ["dash", "shot", "eye", "crown"]: await _pic("all_" + p)
	UI.shut(true)

func _wake() -> void:
	Play.S.lib["thor"] = 1
	Play.S.hp = 80.0
	UI.open("runes", "wake")
	var b: UiRunes = UI.it.panels.runes
	b._to("heavy")
	tap(KEY_RIGHT)
	b.pick = "thor"
	b.refresh()
	await secs(0.3)
	await _pic("wake1")
	want(await press_on("Wake it with your blood"), "the button is there")
	await secs(0.6)
	await _pic("wake2")
	await secs(1.2)
	want(Runes.on("thor"), "his blood has woken it")
	want(Fight.hp() < 78.0, "and cost him some: %.1f" % Fight.hp())
	await _pic("wake3")
	UI.shut(true)

func _try() -> void:
	Arena.O.runes = {"on": {"heavy": "thor", "guard": "cast", "dash": "hare", "eye": "archer"}, "step": 1, "full": true}
	UI.open("runes", "try")
	await secs(0.8)
	await _pic("try")
	UI.shut(true)

func _ring() -> void:
	Arena.O.runes = {"on": {"heavy": "thor", "guard": "cast", "dash": "hare", "eye": "archer"}, "step": 1, "full": true}
	UI.open("arena")
	await secs(0.8)
	await _pic("ring")
	want(await press_on("Runes"), "a button for the runes")
	await secs(0.3)
	want(UI.is_open() == "runes" and UI.it.panels.runes.mode == "try", "opens the board to try them")
	tap(KEY_ESCAPE)
	await secs(0.2)
	want(UI.is_open() == "arena", "Esc goes back to the arena's board")
	UI.shut(true)

func _bar() -> void:
	Play.S.lib = {"reaper": 1, "ram": 1, "raven": 1, "rain": 1}
	Play.S.bound = {"heavy": "reaper", "guard": "ram", "dash": "raven", "shot": "rain"}
	Play.S.blood = {"heavy": 0.55, "dash": 1.0, "guard": 0.2, "shot": 0.0}
	Play.S.slots[0] = {"it": "ironSword", "n": 1}
	await secs(1.0)
	await _pic("bar")
	tap(KEY_TAB)
	await secs(0.6)
	await _pic("bag")
	want(await press_on("Runes"), "the bag has a flap for them")
	await secs(0.2)
	want(UI.is_open() == "runes" and UI.it.panels.runes.mode == "see", "which opens the board, only to see")
	tap(KEY_TAB)
	await secs(0.2)
	want(UI.is_open() == "bag", "Tab goes back to the bag")
	tap(KEY_TAB)
