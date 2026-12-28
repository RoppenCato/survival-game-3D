extends Bot
## From the start screen into a new game by its own buttons, and from the game back again:  sh tools/run.sh bot=ui_begin
## A run by script reads and writes user://trial_saves only (Play.folder), never the player's own.

static var leg := 0

func play() -> void:
	leg += 1
	match leg:
		1: await _begin()
		2: await _begun()
		3: want(true, "back from the game to the beginning without a fault")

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

## Frame by frame until this world is gone and the next one stands.
func _gone(words: String) -> void:
	for i in 300:
		if not is_inside_tree(): return
		main.step(F)
		if is_inside_tree(): await get_tree().process_frame
	want(false, words)
