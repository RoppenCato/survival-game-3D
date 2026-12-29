extends Bot
## N at odd moments: on the start screen, in the arena, in a talk, in the cave, dead, over a save that is opened, twice in a row; and what the page does with them (src/report.gd).
##   sh tools/run.sh bot=report_odd reports=C:/folder nowords=1 [mic="Microphone (Virtual Desktop Audio)": that one is opened for two seconds and its frames counted]
static var leg := 0
func play() -> void:
	Report.feeds = true
	leg += 1
	if leg == 2:
		want(not Report.now.is_empty(), "it goes on over a save that is opened")
		await _twice("after a save has been opened", false)
		await _rest()
		return
	if Report.folder() == "user://trial_reports": for q: Dictionary in Report.all(): Report.throw_away(q.at)      # what an earlier test left
	UI.open("title")
	await _twice("on the start screen")
	UI.shut(true)
	UI.open("menu")
	await _twice("with the menu open")
	UI.shut(true)
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	Cave.enter()
	await until(func(): return Cave.inside() and UI.fading == null, 6.0)
	await _twice("in the cave")
	Play.S.hp = 1.0
	Play.die()
	await secs(0.3)
	await _twice("while he lies there")
	await secs(8.0)
	Play.trial = true
	Play.slot = 3
	Play.save()
	_n_key()
	main.load_game(3)
	await _never

func _rest() -> void:
	var L := Report.all()
	want(L.size() == 5, "%d of them in the folder" % L.size())
	Report.mark(L[0].at, "good")
	want(Report.read(L[0].at).state == "good", "what he says of one stays")
	Report.throw_away(L[1].at)
	want(Report.all().size() == 4 and not DirAccess.dir_exists_absolute(L[1].at), "one thrown away is gone")
	Report.throw_away("C:/dev")
	want(DirAccess.dir_exists_absolute("C:/dev"), "and nothing else can be")
	if main.args.has("mic"):
		Report.feeds = false
		UI.choices.mic = main.args.mic
		if want(main.args.mic in Report.mics(), "there is such a microphone"):
			Report._listen()
			var n := 0
			var t := Time.get_ticks_msec()
			while Time.get_ticks_msec() - t < 2000:
				await get_tree().process_frame
				n += Report._heard(0.0).size()
			want(AudioServer.input_device == main.args.mic, "it is the one that is open: %s" % AudioServer.input_device)      # the engine changes over a moment after it is asked
			Report._shut()
			want(n > Report._rate() * 1.2 and n < Report._rate() * 2.6, "%d frames in two seconds at %d a second" % [n, Report._rate()])
	Report.feeds = false

func _n_key() -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_N
	e.pressed = true
	main._unhandled_input(e)

func _twice(where: String, first := true) -> void:
	var was := UI.is_open()
	Report.feed.resize(22050 * 4)
	Report.feed.fill(Vector2(0.2, 0.2))
	if first: _n_key()
	var at: String = Report.now.get("at", "")
	await secs(1.2)
	want(not Report.now.is_empty() and UI.is_open() == was, "%s: it runs, and nothing else has moved" % where)
	_n_key()
	await step(4)
	var d := Report.read(at)
	want(Report.now.is_empty() and d.get("seconds", 0.0) > 0.9 and d.water == "home", "%s: %s" % [where, str(d).left(170)])
	await get_tree().create_timer(1.1).timeout      # the folders are named by the second
