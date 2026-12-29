extends Bot
## The runes in the menu, looked at and pressed:   W=3440 H=1440 sh tools/run.sh bot=runes_board out=C:/folder [only=none,few,all,arena]

func play() -> void:
	main.sky.hour = float(main.args.get("clock", "11"))
	main.sky.pace = 0.0
	main.sky.tick(0.0, true)
	Play.S.name = "Eirik"
	for q in String(main.args.get("only", "none,few,all,arena")).split(","): await call("_" + q)

func _pic(n: String) -> void:
	for i in 3:
		main.step(F)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/board_%s.png" % [out, n])

func _press(b: Control) -> void:
	var at := b.get_global_rect().get_center()
	button(MOUSE_BUTTON_LEFT, true, at)
	await step(2)
	button(MOUSE_BUTTON_LEFT, false, at)
	await step(2)

func _leaf() -> UiRuneFlap: return UI.it.panels.runes.leaf if UI.is_open() == "runes" else UI.it.panels.bag.leaf.Runes

func _his(l: Array) -> void:
	Play.S.runes = {}
	Play.S.rune_on = []
	Play.S.rune_wait = {}
	for id: String in l: Runes.learn(id)

func _open() -> void:
	UI.shut(true)
	await secs(0.2)
	tap(KEY_TAB)
	await secs(0.4)
	say("   open: %s" % UI.is_open())
	await press_on("Runes")
	await secs(0.3)

func _none() -> void:
	_his([])
	await secs(0.5)
	tap(KEY_TAB)
	await secs(0.3)
	want(UI.is_open() == "bag", "Tab opens his board")
	want(_find(UI.it.panels.bag, "Runes") == null, "with none there is no flap for them")
	tap(KEY_TAB)
	await secs(0.2)

func _few() -> void:
	_his(["height", "seal", "ar", "cry", "keenEye", "strong"])
	await _open()
	var l := _leaf()
	want(l.visible and l._rows.keys() == ["height", "cry", "seal", "ar", "strong", "keenEye"], "his six under their headings: %s" % [l._rows.keys()])
	await _pic("few")
	await _press(l._rows.cry)
	want(UiRuneFlap.chosen == "cry" and not Runes.on("cry"), "a press on a line shows it and changes nothing")
	await _pic("few_cry")
	await _press(l.button)
	want(not Runes.on("cry") and Play.S.rune_on.size() == 3, "a fourth is not put on")
	await _pic("few_full")
	await _press(l._rows.seal.get_node("box"))
	want(not Runes.on("seal"), "a press on its box puts one away: %s" % [Play.S.rune_on])
	await _press(l._rows.cry.get_node("box"))
	want(Runes.on("cry"), "and another on: %s" % [Play.S.rune_on])
	await _pic("few_now")
	await _press(l._seats[0])
	want(Runes.on("height") and UiRuneFlap.chosen == "height", "a press on one of the three shows it")
	await _press(l._seats[2])
	await _press(l._seats[2])
	want(not Runes.on("cry"), "and again puts it away")
	await _press(l.button)
	want(Runes.on("cry"), "and the button on again")
	key(KEY_W)
	await secs(0.5)
	key(KEY_W, false)
	want(UI.is_open() != "" and h().speed >= 0.0, "he may go about meanwhile")
	UI.shut(true)
	await secs(0.2)

func _all() -> void:
	_his(Runes.DEF.keys())
	await _open()
	for id: String in Runes.DEF:
		_leaf().choose(id)
		_leaf().scroll.ensure_control_visible(_leaf()._rows[id])
		await secs(0.2)
		if main.args.has("every") or id in ["pin", "seal", "cleanCut"]: await _pic("all_" + id)
	UI.shut(true)

func _arena() -> void:
	Arena.O.runes = {"on": ["height", "raven"], "full": false}
	Arena.start()
	await secs(1.0)
	UI.open("arena")
	await secs(0.6)
	await _pic("arena")
	want(await press_on("Runes"), "a button for the runes")
	await secs(0.4)
	want(UI.is_open() == "runes" and _leaf()._rows.size() == Runes.DEF.size(), "every rune there is may be tried")
	await _press(_leaf()._rows.seal.get_node("box"))
	want(Arena.O.runes.on == ["height", "raven", "seal"], "three of them: %s" % [Arena.O.runes.on])
	want(await press_on("No waiting"), "and without waiting")
	await _pic("try")
	tap(KEY_ESCAPE)
	await secs(0.2)
	want(UI.is_open() == "arena", "Esc goes back to the arena's board")
	UI.shut(true)
	Runes.spend("height")
	await step(3)
	want(Runes.ready("height"), "nothing waits")
