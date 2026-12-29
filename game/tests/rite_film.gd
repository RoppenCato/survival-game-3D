extends Bot
## The rite played as he plays it, in real time and by his own keys, and filmed: a picture every half second, and a line for every frame of where the eye, he and the clock were.
##   W=3440 H=1440 T=200 sh tools/run.sh bot=rite_film only=village|own|brief beat=even|uneven|slow player=still|busy film=0.5 most=190 out=C:/folder [season=winter] [sky=rain]

var _log: FileAccess
var _shots := 0
var _next := 0.0
var _begun := 0.0

func play() -> void:
	await idle(8.0)
	_log = FileAccess.open(out + "/frames.csv", FileAccess.WRITE)
	_log.store_line("ms,dt,t,since,ex,ey,ez,yaw,pitch,fov,shown,hx,hy,hz,said,sky,dark,open,marks")
	await call("_" + str(main.args.get("only", "village")))
	_log.close()

# ---- time as the computer has it ----

func _real(s: float, each := Callable()) -> void:
	main.by_hand = false
	var end := Time.get_ticks_usec() + int(s * 1e6)
	while Time.get_ticks_usec() < end:
		await _one(each)

func _until_real(c: Callable, most: float, each := Callable()) -> bool:
	var end := Time.get_ticks_usec() + int(most * 1e6)
	while Time.get_ticks_usec() < end:
		if c.call(): return true
		await _one(each)
	return c.call()

var _was_us := 0
func _one(each: Callable) -> void:
	main.by_hand = false
	match str(main.args.get("beat", "even")):
		"uneven": OS.delay_msec(100 if randf() < 0.02 else randi_range(8, 22))
		"slow": OS.delay_msec(randi_range(8, 16))
	await get_tree().process_frame
	if each.is_valid(): each.call()
	var now := Time.get_ticks_usec()
	_note_down((now - _was_us) / 1000.0)
	_was_us = now
	var every := float(main.args.get("film", "0.5"))
	if every > 0.0 and now / 1e6 >= _next:
		_next = now / 1e6 + every
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var n := "%s/f%04d_%s.jpg" % [out, _shots, ("%05.1f" % maxf(0.0, Rite.t)).replace(".", "_") if Rite.on() else "off"]
		_shots += 1
		WorkerThreadPool.add_task(func(): img.save_jpg(n, 0.88))

func _note_down(ms: float) -> void:
	var c: Transform3D = main.cam.global_transform
	var f := -c.basis.z
	var said: String = str(UI.said.get("x", "")).left(12).replace(",", "")
	_log.store_line("%d,%.1f,%.3f,%.3f,%.3f,%.3f,%.3f,%.4f,%.4f,%.2f,%d,%.3f,%.3f,%.3f,%s,%.3f,%.2f,%s,%d" % [Time.get_ticks_msec(), ms, Rite.t, Rite.since, c.origin.x, c.origin.y, c.origin.z, atan2(f.x, f.z), asin(f.y), main.cam.fov,
		1 if main.view.shows != null else 0, h().p.x, h().p.y, h().p.z, said, (main.sky.now.skyHor as Vector3).x, UI.it.cover.color.a if UI.it.cover.visible else 0.0, UI.is_open(), UI.marks().size() if UI.it.hud.world.visible else 0])

# ---- his hands ----

func _tap(c: int) -> void:
	key(c)
	await _real(0.08)
	key(c, false)

func _run_to(x: float, z: float, r := 1.2, most := 15.0) -> void:
	key(KEY_W)
	await _until_real(func(): return dist(x, z) < r, most, func(): _turn_to(x, z))
	key(KEY_W, false)

## The mouse, a little at a time.
func _turn_to(x: float, z: float) -> void:
	var off := angle_difference(main.view.yaw, atan2(x - h().p.x, z - h().p.z))
	main.view.look(Vector2(-clampf(off, -0.09, 0.09) / View.LOOK, 0))

## What a man at the keys does while something goes on about him: looks round, takes a step, jumps, clicks, presses E.
var _busy_t := 0.0
var _fid := RandomNumberGenerator.new()
var _sweep := 0.0
func _fidgets() -> void:
	if str(main.args.get("player", "still")) != "busy": return
	var d := get_process_delta_time()
	main.view.look(Vector2(sin(_busy_t * 0.9) * 3.0 * d * 60.0, cos(_busy_t * 0.6) * 0.5))
	_busy_t += d
	_sweep -= d
	if _sweep > 0.0: return
	_sweep = _fid.randf_range(0.6, 2.2)
	for k in [KEY_W, KEY_A, KEY_S, KEY_D]: key(k, false)
	match _fid.randi_range(0, 9):
		0, 1, 2, 3: key([KEY_W, KEY_A, KEY_S, KEY_D][_fid.randi_range(0, 3)])
		4: tap(KEY_E)
		5: tap(KEY_SPACE)
		6: click()
		7: tap(KEY_E)
		_: pass

# ---- the village's ----

func _fresh() -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	Fight.calm(true)
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.bench = 1
	Play.S.season = main.args.get("season", "summer")
	Play.S.sky = main.args.get("sky", Play.S.get("sky", ""))
	Play.wear()

func _village() -> void:
	Play.chapter_one()
	_fresh()
	Play.S.c1 = {"v0": 1}
	Play.S.day = {"n": 6, "t": float(main.args.get("hour", "15"))}
	var q: Variant = Folk.by_name("Hallveig")
	await tp(q.x + 6.0, q.z + 6.0, q.x, q.z)
	await secs(3.0)
	q = Folk.by_name("Hallveig")
	await tp(q.x + sin(q.yaw) * 1.6, q.z + cos(q.yaw) * 1.6, q.x, q.z)
	await secs(0.5)
	await talk()
	say("blot %s; quest %s" % [Play.S.c1.get("blot"), Play.S.quests.has("quest.village.blot")])
	var a: Dictionary = Ch1.altar()
	await tp(a.x + 9.0, a.z + 11.0, a.x, a.z)
	var b = Ch1.pack(a.x + 9.0, a.z + 11.0, 1)[0]
	b.x = a.x + 9.0
	b.z = a.z + 9.5
	b.hurt(999.0, h().p, 1.0)
	await secs(2.0)
	await tp(b.x + 0.8, b.z + 0.6, b.x, b.z)
	if not await use("Take it up"): say("!! cannot take the wolf up: " + label())
	await idle()
	await secs(0.5)
	say("from here on in real time")
	_was_us = Time.get_ticks_usec()
	await _run_to(a.x, a.z, 3.0)
	say("prompt: " + label())
	await _tap(KEY_E)
	while Play.talk:
		await _real(1.6)
		await _tap(KEY_E)
	await _real(1.2)
	say("prompt: " + label())
	await _tap(KEY_E)
	if not await _until_real(func(): return Rite.on(), 5.0): return say("!! no rite: " + label())
	await _until_real(func(): return not Rite.on(), 110.0, _fidgets)
	for k in [KEY_W, KEY_A, KEY_S, KEY_D]: key(k, false)
	say("over; health %.0f" % Play.S.hp)
	await _real(4.0)
	var s: Dictionary = Ch1._stone
	await _run_to(s.x, s.z, 1.7)
	await _real(1.0)
	say("prompt: " + label())
	await _tap(KEY_E)
	while Play.talk:
		await _real(1.6)
		await _tap(KEY_E)
	await _real(7.0)

# ---- his own ----

func _own() -> void: await _his(false)
func _brief() -> void: await _his(true)

func _his(brief: bool) -> void:
	Play.chapter_one()
	_fresh()
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1, "arnor": 3}
	Play.S.lib = {}
	Play.S.day = {"n": 20, "t": float(main.args.get("hour", "16"))}
	if brief: Play.S.lib = {Runes.DEF.keys()[0]: 1, Runes.DEF.keys()[4]: 1}
	var at: PackedStringArray = str(main.args.get("ground", "-3,42")).split(",")
	var x := float(at[0])
	var z := float(at[1])
	await tp(x, z - 6.0, x, z)
	Build.place("altarO", x, Land.height(x, z), z, float(main.args.get("turn", "0")))
	Build.place("hearth", x + 4.5, Land.height(x + 4.5, z), z, 0.0)
	await step(3)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	var kind: String = main.args.get("beast", "deer")
	var b := Beasts.make(kind, h().p.x + 1.4, h().p.z, {"once": true})
	b.hurt(999.0, h().p, 0.2)
	await secs(3.0)
	await tp(b.p.x, b.p.z + 1.2, b.p.x, b.p.z)
	await use("Take it up")
	await idle()
	await secs(0.5)
	say("from here on in real time")
	_was_us = Time.get_ticks_usec()
	await _run_to(a.x, a.z, 2.6)
	say("prompt: " + label())
	await _tap(KEY_E)
	await _real(2.0)
	say("prompt: " + label())
	await _tap(KEY_E)
	if not await _until_real(func(): return Rite.on(), 5.0): return say("!! no rite: " + label())
	await _until_real(func(): return Rite.ready(), 60.0, _fidgets)
	for k in [KEY_W, KEY_A, KEY_S, KEY_D]: key(k, false)
	await _real(3.0)
	var s: Rite.Stone = Rite.up[1]
	await _run_to(s.at.x + sin(s.yaw) * 1.2, s.at.z + cos(s.yaw) * 1.2, 0.6)
	await _real(1.5, func(): _turn_to(s.at.x, s.at.z))
	say("prompt: " + label())
	await _tap(KEY_E)
	await _until_real(func(): return not Rite.on(), 40.0, _fidgets)
	for k in [KEY_W, KEY_A, KEY_S, KEY_D]: key(k, false)
	await _real(6.0)
