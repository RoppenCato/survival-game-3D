extends Bot
## Pictures of the big map where one asks for them, to judge its paint:
##   W=3440 H=1440 sh tools/run.sh bot=map_looks views="isle:0,0,3.4;all:470,-45,0.1" out=C:/folder [season=winter] [water=south] [some=1: only round the steading is seen] [cave=1 or some] [realm=1] [price=1: what it costs the card]

func play() -> void:
	if main.args.has("season"): Play.S.season = main.args.season
	if main.args.has("cave"):
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 6.0)
		var W := Cave.path()
		for i in int(W.size() * (0.5 if main.args.cave == "some" else 1.0)):
			await tp(W[i].x, W[i].z)
			await secs(0.05)
	if main.args.has("some"): UiChart.find(Vector2(-14.0, 40.0), 9.0)
	else: UiChart.see_all()
	await secs(0.5)
	UI.open("map")
	var m: UiMap = UI.it.panels.map
	for v: String in str(main.args.get("views", "")).split(";", false):
		var n := v.get_slice(":", 0)
		var q := v.get_slice(":", 1).split_floats(",")
		m._to = null
		m.mid = Vector2(q[0], q[1])
		m.zoom = maxf(m._least(), q[2])
		m._want = m.zoom
		await secs(0.3)
		await pic(n)
	if main.args.has("realm"):      # all the waters
		m._whole(true)
		await secs(0.3)
		await pic("realm")
	if main.args.has("price"):
		await _price("with the map open")
		var t := Time.get_ticks_msec()
		UiChart._marks()
		print("    laying out every tree and house takes %d ms, once, when a water is come to" % (Time.get_ticks_msec() - t))
	UI.shut()
	await secs(0.4)
	await pic("small")
	if main.args.has("price"):
		for i in 6:      # there and away by turns, or the world's own changes are taken for it
			UI.it.hud.mini.visible = i % 2 == 0
			await _price("the small map " + ("there" if i % 2 == 0 else "away"))

## What the card takes for the whole picture, in the middle of sixty frames.
func _price(of: String) -> void:
	var v := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	var all := []
	for i in 90:
		await step(1)
		await RenderingServer.frame_post_draw
		if i >= 30: all.append(RenderingServer.viewport_get_measured_render_time_gpu(v))
	all.sort()
	print("    %s: %.2f ms on the card" % [of, all[30]])
