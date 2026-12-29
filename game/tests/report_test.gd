extends "res://tests/frames.gd"
## N pressed, a voice spoken into it (a file: never the microphone), N again: what is in the folder, and the words (src/report.gd). In real time, with a picture.
##   T=120 W=1720 H=720 sh tools/run.sh bot=report_test voice=C:/a.wav reports=C:/folder out=C:/folder [price=1: what it costs in frames] [nowords=1]
func play() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0 if main.args.has("price") else 30
	UI.shut(true)
	Report.feeds = true
	Report._next = 0.0
	await tp(8.0, 36.0, 0.0, 26.0)
	await _live(10.0)
	want(Report._pics.size() >= 7, "%d small pictures from before are at hand" % Report._pics.size())
	var b := FileAccess.get_file_as_bytes(main.args.voice).slice(46)
	var L := PackedVector2Array()
	L.resize(b.size() / 2)
	for i in L.size(): L[i] = Vector2.ONE * (b.decode_s16(i * 2) / 32768.0)
	Report.feed = L
	var long := L.size() / 22050.0
	_press(KEY_N)
	await _live(1.6)
	want(not Report.now.is_empty(), "N begins it")
	await _shot("while")
	push_error("a fault made by the test")
	await _live(long - 0.6)
	var at: String = Report.now.get("at", "")
	_press(KEY_N)
	want(Report.now.is_empty(), "and N ends it")
	await _live(1.0)
	var files := Array(DirAccess.get_files_at(at))
	say("in %s: %s" % [at.get_file(), files])
	for f: String in ["voice.wav", "report.json", "now.save", "at.jpg", "end.jpg", "before_1.jpg", "while_01.jpg"]: want(f in files, f)
	var d := Report.read(at)
	want(absf(d.seconds - long) < 1.6 and d.loud > 0.05 and d.trail.size() > 30 and d.water == "home" and d.isle != "", "%.1f s, loud %.2f, %d moments, %s, %s" % [d.seconds, d.loud, d.trail.size(), d.isle, d.near.slice(0, 2)])
	want(d.keys.any(func(q: Array) -> bool: return q[1] == "N"), "the keys are in it: %s" % str(d.keys.slice(-3)))
	want(FileAccess.get_file_as_string(Report.folder().path_join("faults.txt")).contains("a fault made by the test"), "a fault of the game's own is noted down")
	if not main.args.has("nowords"):
		var t := 0.0
		while Report.read(at).get("words") == null and t < 70.0:
			await _live(1.0)
			t += 1.0
		var x: String = str(Report.read(at).get("words"))
		say("after %.0f s: %s" % [t, x])
		want(x.contains("wolf") and x.contains("Arnor"), "the words are there")
		await _shot("heard")
	Report.mark(at, "mended")
	var e := Report.read(at)
	e.answer = "The wolf stops at walls now."
	Report.write(at, e)
	UI.open("menu")
	UI.it.panels.menu.settings.show_page("Reports")
	await _live(1.0)
	await _shot("page")
	UI.shut()
	if main.args.has("price"):
		for q: Array in [["with nothing of it", 0], ["remembering the last seconds", 1], ["speaking", 2]]: await _cost(q)
	Report.feeds = false

func _press(c: int) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = c
	e.pressed = true
	main._unhandled_input(e)

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	if out: get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.92)

func _cost(q: Array) -> void:
	await _live(2.0)
	if q[1] == 2:
		Report.feed.resize(22050 * 12)
		_press(KEY_N)
	var L := PackedFloat32Array()
	var t := Time.get_ticks_usec()
	await _live(9.0, func(dt: float, _code: float) -> void:
		if q[1] == 0: Report._next = 1.0
		L.append(dt))
	if q[1] == 2: _press(KEY_N)
	L.sort()
	say("%-30s %4.0f a second; middle %.2f ms, one in a hundred %.1f, worst %.1f" % [q[0], L.size() * 1e6 / (Time.get_ticks_usec() - t), L[L.size() / 2], L[int(L.size() * 0.99)], L[-1]])
