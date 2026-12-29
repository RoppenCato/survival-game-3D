extends Bot
## The map of the water he is in and, drawn out past its edge, all the waters he knows of:   sh tools/run.sh water=south bot=charts out=C:/folder [all=1: every water there is as one he has been in]

func play() -> void:
	Play.S.did["heard:south"] = 1
	Play.S.did["heard:north"] = 1
	UiChart.see_all()
	if main.args.has("all"):
		for w: String in ["home", "south", "north", "trial"]:
			if w != Waters.now and Waters.there(w): Play.S.places[w] = {"fog": _all_of_it()}
	await step(10)
	UI.open("map")
	await secs(2.2)
	await pic("near")
	var m: UiMap = UI.it.panels.map
	for i in 14: _wheel(m, MOUSE_BUTTON_WHEEL_DOWN)
	want(not m._all or m._want <= m._least() * 1.01, "the wheel draws it out as far as this water goes")
	await secs(1.5)
	if not m._all: await pic("water")
	for i in 2: if not m._all: _wheel(m, MOUSE_BUTTON_WHEEL_DOWN)
	want(m._all, "and once more shows all he knows of: %s" % [Waters.known()])
	await secs(0.5)
	await pic("all")
	_wheel(m, MOUSE_BUTTON_WHEEL_UP)
	want(not m._all, "in again to the water he is in")
	await secs(0.5)
	await pic("in_again")
	UI.shut()

func _all_of_it() -> String:
	var bits := PackedByteArray()
	bits.resize(UiChart.SQUARES * UiChart.SQUARES / 8)
	bits.fill(255)
	return Marshalls.raw_to_base64(bits.compress(FileAccess.COMPRESSION_DEFLATE))

func _wheel(m: UiMap, b: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b as MouseButton
	e.pressed = true
	e.position = m.paper.size / 2.0
	m._on_paper(e)
