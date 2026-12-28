extends Bot
## He turns the eye round and round, standing and running: does it go evenly with the mouse, or does it leap in and out?
##   W=480 H=270 GODOT="--fixed-fps 60" sh tools/run.sh bot=spin out=C:/folder [save=C:/a/copy.save] [at=x,z;x,z]

static var opened := false

func play() -> void:
	if main.args.has("save") and not opened:
		opened = true
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(3), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(main.args.save))
		f.close()
		main.load_game(3)
		return
	UI.shut(true)
	await step(10)
	var p: Vector3 = main.hero.p
	say("he is at %.1f, %.1f, %.1f; did %s" % [p.x, p.y, p.z, str(Play.S.did.keys()).left(600)])
	say("quests %s" % str(Play.S.quests).left(900))
	say("talk %s, shows %s, turn %.2f talks %.2f mid %.2f, near %s" % [Play.talk, main.view.shows, main.view.turn, main.view.talks, main.view.mid, Fight.near])
	var L := [Vector2(p.x, p.z)]
	for q in str(main.args.get("at", "0,30;-6,30;8,26;6,18")).split(";", false): L.append(Vector2(float(q.split(",")[0]), float(q.split(",")[1])))
	if main.args.has("own"):       # in a small house of his own and round it
		var q := Vector2(14.0, 20.0)
		var n := 0
		for o: Array in House.small(q.x, q.y): if Build.place(o[0], o[1], o[2], o[3], o[4]) != null: n += 1
		say("%d pieces of a house of his own" % n)
		await step(20)
		L = [q, q + Vector2(1.2, 1.0), q + Vector2(0.0, 5.5), q + Vector2(5.5, 0.0), q + Vector2(-4.6, 3.0)]
	if main.args.has("cave"):      # in the old cave: a few points of the way through (assets/world/cave.json)
		L = []
		await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
		await secs(1.0)
		Cave.enter()
		await until(func(): return Cave.inside() and UI.fading == null, 6.0)
		await secs(0.5)
		for c: Array in [[2, 12], [-10.5, 38], [10, 55], [52, 46], [72, 60], [61, 91]]: L.append(Vector2(Cave.AT.x + c[0], Cave.AT.z + c[1]))
	for q: Vector2 in L:
		for runs in [false, true]:
			await tp(q.x, q.y, q.x, q.y + 5.0)
			await step(40)
			await _spin(q, runs)

func _spin(q: Vector2, runs: bool) -> void:
	var v: View = main.view
	var h: Hero = main.hero
	main.hands.k.w = 1.0 if runs else 0.0
	var was: Vector3 = main.cam.global_position - h.p
	var off := 0.0
	var leaps := 0
	var most := 0.0
	var least := Vector2(9.0, 0.0)
	var note := ""
	var turned := 0.0
	var cost := 0
	for i in 420:
		v.look(Vector2(-0.03 / View.LOOK, 0.0))
		var fwd: float = main.cam.global_rotation.y
		var u := Time.get_ticks_usec()
		v._room(1.0 / 60.0, Vector3(h.p.x, v.y, h.p.z), v.yaw, 0.16, h)
		cost += Time.get_ticks_usec() - u
		main.step(1.0 / 60.0)
		if i % 30 == 0: await get_tree().process_frame
		var at: Vector3 = main.cam.global_position - h.p
		turned = absf(angle_difference(fwd, main.cam.global_rotation.y))
		var far := Vector2(at.x, at.z).length()
		var before := Vector2(was.x, was.z).length()
		var d := absf(far - before)
		least = Vector2(minf(least.x, far), maxf(least.y, far))
		off = maxf(off, absf(turned - 0.03))
		if d > 0.38: leaps += 1
		if d > most:
			most = d
			note = "got %.2f aside %.2f tight %.2f beside %.2f near %s" % [v.got, v.aside, v.tight, v.beside, Fight.near.d if Fight.near else "none"]
		was = at
	main.hands.k.w = 0.0
	say("%6.1f, %6.1f %s: the eye %.1f to %.1f m off; %d of 420 frames it goes in or out more than 38 cm, the most %.2f m (%s); the turn is off by %.4f at most; %.2f ms" % [q.x, q.y, "runs  " if runs else "stands", least.x, least.y, leaps, most, note, off, cost / 420000.0])
