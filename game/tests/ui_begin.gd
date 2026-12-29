extends Bot
## From the start screen into a new game by its own buttons, and from the game back again:  sh tools/run.sh bot=ui_begin
## A run by script reads and writes user://trial_saves only (Play.folder), never the player's own.

static var leg := 0

func play() -> void:
	leg += 1
	match leg:
		1: await _begin()
		2: await _begun()
		3: await _second()
		4: await _south()

func _begin() -> void:
	if not want(not Play.keep and Play.folder() == Play.TRIAL, "nothing here touches his own saves"): return
	UI.open("title")
	await secs(0.6)
	if not UI.it.panels.title._games.any(func(g): return g != null): await secs(0.1)
	await press_on("New game")
	await secs(0.2)
	UI.it.panels.title._name.text = "Leif"
	UI.it.panels.title._slot = 2
	await press_on("Chapter 1")
	await press_on("Begin")
	await _gone("Begin did not begin")

func _begun() -> void:
	await secs(1.0)
	want(Play.S.name == "Leif", "he is called %s" % Play.S.name)
	want(Play.slot == 2, "in the second place")
	want(Play.S.q in ["east", "done"], "at chapter 1 (%s)" % Play.S.q)
	want(UI.is_open() == "" and UI.fading == null, "nothing stands over the picture")
	await until(func(): return not h().down and h().ground, 10.0)
	for k in [[KEY_TAB, "bag"], [KEY_M, "map"], [KEY_L, "book"], [KEY_ESCAPE, "menu"]]:
		tap(k[0])
		await secs(0.2)
		want(UI.is_open() == k[1], "%s opens" % k[1])
		tap(k[0] if k[1] != "menu" else KEY_ESCAPE)
		await secs(0.2)
		want(UI.is_open() == "", "and shuts")
	tap(KEY_TAB)
	await secs(0.2)
	tap(KEY_M)
	await secs(0.2)
	want(UI.is_open() == "map", "from the bag straight to the map")
	tap(KEY_ESCAPE)
	await secs(0.2)
	tap(KEY_ESCAPE)
	await secs(0.2)
	await press_on("Start screen")
	await _gone("Start screen did not go back")

## Chapter 2 by its own button: his house, his ship, his stone, and what there is to do.
func _second() -> void:
	UI.open("title")
	await secs(0.6)
	await snap("title")
	await press_on("New game")
	await secs(0.2)
	UI.it.panels.title._name.text = "Leif"
	UI.it.panels.title._slot = 2
	await press_on("Chapter 2")
	await secs(0.2)
	await snap("title2")
	await press_on("Begin")
	await _gone("Begin did not begin")

func _south() -> void:
	await secs(1.5)
	want(Play.S.name == "Leif" and Waters.at_home(), "he stands in home water")
	want(Ship.at() != null, "his ship is afloat")
	want(not Play.pieces("altarO").is_empty(), "his altar stands")
	var open_: Array = Play.S.quests.keys().filter(func(k): return Play.S.quests[k].get("s", "") != "done")
	want(not open_.is_empty(), "there is something to do: %s" % ", ".join(open_))
	want(UI.is_open() == "" and UI.fading == null, "nothing stands over the picture")
	await snap("chapter2")
	want(h().ground and not h().down, "he stands on his feet")

func snap(name_: String) -> void:
	if main.args.get("out", "") == "": return
	for i in 3:
		main.step(F)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [main.args.out, name_], 0.9)

## Frame by frame until this world is gone and the next one stands.
func _gone(words: String) -> void:
	for i in 300:
		if not is_inside_tree(): return
		main.step(F)
		if is_inside_tree(): await get_tree().process_frame
	want(false, words)
