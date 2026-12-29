extends Bot
## The great scene looked at, over time, and its rules (rite.gd). The pictures are taken with his own eye and with the held ones.
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=rite_look only=own,village,brief,rules every=1.5 from=0 to=70 sky=rain season=winter out=C:/folder

const PARTS := ["village", "own", "brief"]

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	await idle(8.0)      # he gets up first, as at every beginning
	for p in parts:
		say("== " + p)
		await call("_" + p)

func _ready_for(season: String) -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	Fight.calm(true)
	Rite.stop()
	Play.S.season = season
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.bench = 1
	Play.wear()

## A picture every so many seconds from one time to another on the scene's own clock.
func _strip(name_: String, till: Callable) -> void:
	var every := float(main.args.get("every", "1.5"))
	var next := float(main.args.get("from", "-1"))
	var to := float(main.args.get("to", "80"))
	while Rite.on() and not till.call():
		if Rite.t >= next and Rite.t <= to:
			await pic("%s_%04d" % [name_, roundi(maxf(0.0, Rite.t) * 10.0)])
			next += every
		await step()

func _village() -> void:
	_ready_for(main.args.get("season", "summer"))
	Play.S.c1 = {"blot": 2, "v0": 1}
	Play.S.day = {"n": 6, "t": 18.0}
	var a: Dictionary = Ch1.altar()
	await tp(a.x, a.z + 6.0, a.x, a.z)
	var b = Beasts.make("wolf", a.x, a.z, {"once": true})
	b.hp = 0
	b.st = "dead"
	Ch1._lay_wolf(b)
	await secs(1.5)
	if main.args.has("place"): await _round(a, "place")
	Ch1.dusk()
	await until(func(): return Rite.on(), 5.0)
	await _strip("v", func(): return Rite.took != null and Rite.since > 16.5)

## The place by day, from a few sides.
func _round(a: Dictionary, n: String) -> void:
	for q in [[0.0, 9.0, 0.16], [6.5, 6.0, 0.18], [-7.5, 1.0, 0.16], [0.5, 4.0, 0.12]]:
		var p := Rite.by(a, q[0], q[1])
		await tp(p.x, p.z, a.x, a.z)
		await secs(0.6)
		await pic("%s%d" % [n, int(q[0] * 10.0 + q[1])], {"dist": 5.0, "pitch": q[2]})

func _own() -> void: await _his("o", false)
func _brief() -> void: await _his("b", true)

func _his(n: String, brief: bool) -> void:
	_ready_for(main.args.get("season", "autumn"))
	Play.S.lib = {}
	if brief: for id: String in Runes.DEF: if Play.S.lib.size() < int(main.args.get("lib", "9")): Play.S.lib[id] = 1
	Play.S.bound = {}
	for id: String in Play.S.lib: if not Play.S.bound.has(Runes.DEF[id].slot): Play.S.bound[Runes.DEF[id].slot] = id
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	Play.S.day = {"n": 20, "t": 16.0}
	var g := _ground()
	await tp(g.x, g.y + 6.0, g.x, g.y)
	var x := g.x
	var z := g.y
	Build.place("altarO", x, Land.height(x, z), z, 0.0)
	Play.S.c1.own = {"k": "deer", "x": x, "z": z}
	await step(3)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	await step(2)
	await secs(1.0)
	if main.args.has("place"): await _round({"x": a.x, "y": a.y, "z": a.z, "a": a.a}, "his")
	var ids: Array = Runes.DEF.keys().filter(func(q: String) -> bool: return not Play.S.lib.has(q)).slice(0, 3)
	UI.fade(func(): Rite.hold(a, ids, {"own": true, "brief": brief, "next": Runes.next(), "word": Runes._word}, Runes._took), 0.8)
	await until(func(): return Rite.on(), 5.0)
	var took := [false]
	await _strip(n, func():
		if Rite.ready() and Rite.t > Rite._plan.ready + 3.0 and not took[0]:
			took[0] = true
			var s: Rite.Stone = Rite.up[1]
			var p := s.at + Vector3(sin(s.yaw), 0, cos(s.yaw)) * 1.3
			h().p = p
			h().yaw = atan2(s.at.x - p.x, s.at.z - p.z)
			main.view.yaw = h().yaw
			Play.later(2.6, func(): Rite.take(s.id))
		return Rite.took != null and Rite.since > 16.5)

## Level open ground on the big island.
func _ground() -> Vector2:
	if main.args.has("ground"):
		var q: PackedStringArray = main.args.ground.split(",")
		return Vector2(float(q[0]), float(q[1]))
	for r in range(76, 200, 6):
		for i in 24:
			var x := 378.0 + sin(i * 0.262) * r
			var z := 110.0 + cos(i * 0.262) * r
			var y := Land.height(x, z)
			if Land.coast(x, z) < 25.0 or not main.clear(x, z): continue
			if [[7, 0], [-7, 0], [0, 7], [0, -7]].all(func(q): return absf(Land.height(x + q[0], z + q[1]) - y) < 0.9 and main.clear(x + q[0], z + q[1])):
				say("ground at %.0f, %.0f" % [x, z])
				return Vector2(x, z)
	return Vector2(330, 150)

## One stone coming up, seen from close by, a picture every fifth of a second.
func _stone() -> void:
	_ready_for(main.args.get("season", "summer"))
	Play.S.day = {"n": 20, "t": 16.0}
	var g := _ground()
	Build.place("altarO", g.x, Land.height(g.x, g.y), g.y, 0.0)
	await tp(g.x, g.y + 6.0, g.x, g.y)
	await secs(1.0)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	Rite.hold(a, Runes.DEF.keys().slice(int(main.args.get("n", "0")), int(main.args.get("n", "0")) + 3), {"own": true, "brief": true, "next": Runes.next()}, func(_id: String) -> void: pass)
	var st: Array = Rite.SPOTS[0]
	Rite._plan = Rite._plan.duplicate(true)
	Rite._plan.shots = [[-2.0, 99.0, Vector3(st[0] + 0.9, st[1] + 3.4, 1.05), Vector3(st[0] + 0.9, st[1] + 3.4, 1.05), Vector3(st[0], st[1], 0.85)]]
	Rite._said["side 0"] = [1.0, 0.0]
	var next := 9.3
	while Rite.t < float(main.args.get("to", "15")):
		await step()
		if Rite.t < next: continue
		next += float(main.args.get("every", "0.3"))
		await pic("s_%04d" % roundi(Rite.t * 10.0))

## What holds of it whatever it looks like: a held picture is let go at a key, he may walk all the time, nothing is lost by waiting or going, it is shorter the second time, and nothing of it is left hanging.
func _rules() -> void:
	_ready_for("summer")
	want(Rite.PLAN.brief.ready < Rite.PLAN.own.ready * 0.6, "the second time is shorter: %.0f s against %.0f" % [Rite.PLAN.brief.ready, Rite.PLAN.own.ready])
	Play.S.lib = {}
	Play.S.bound = {}
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	Play.S.day = {"n": 20, "t": 16.0}
	var g := _ground()
	await tp(g.x, g.y + 6.0, g.x, g.y)
	Build.place("altarO", g.x, Land.height(g.x, g.y), g.y, 0.0)
	Play.S.c1.own = {"k": "deer", "x": g.x, "z": g.y}
	await step(3)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	var ids: Array = Runes.DEF.keys().slice(0, 3)
	var how := {"own": true, "brief": true, "next": Runes.next()}
	await secs(1.0)
	var solids := _runes_solid()
	var got := [""]
	Rite.hold(a, ids, how, func(id: String) -> void: got[0] = id)
	await secs(2.0)
	want(main.view.shows != null, "it begins with a held picture")
	var was: Vector3 = h().p
	key(KEY_W)
	await secs(0.8)
	key(KEY_W, false)
	want(Rite.on() and h().p.distance_to(was) > 0.4, "a running key lets it go, and he runs")
	await until(func() -> bool: return Rite.t > Rite._plan.shots[1][0] + 0.8, 30.0)
	want(main.view.shows != null, "the rising is held")
	tap(KEY_V)
	await step(3)
	want(main.view.shows == null, "a key gives him his own eye back")
	want(await stones_up(), "the stones stand")
	want(got[0] == "", "nothing is taken before he takes it")
	want(_runes_solid() >= solids + 3, "one walks round the stones and not through them")
	await tp(g.x + 110.0, g.y, g.x, g.y)
	await secs(1.0)
	want(Rite.here() < 0.01 and Rite.ready(), "a hundred metres off the storm is not felt, and the stones wait")
	await secs(30.0)
	await tp(g.x, g.y + 5.0, g.x, g.y)
	await secs(1.0)
	want(Rite.here() > 0.99 and Rite.ready(), "and he comes back to it")
	Rite.take(ids[1])
	Rite.take(ids[2])
	want(await until(func() -> bool: return got[0] != "", 12.0) and got[0] == ids[1], "the one he took, and only that: " + got[0])
	want(await rite_over(), "it ends")
	want(not Rite._left.is_empty(), "the broken stones lie there")
	want(Clouds.away == 0.0 and Rite.hush < 0.01 and Main.it.gale < 0.01, "the sky is the weather's again")
	Play.S.day.n = int(Play.S.day.n) + 1
	await secs(0.5)
	want(Rite._left.is_empty() and _runes_solid() == solids, "and in the morning nothing lies there")
	# broken off in the middle
	var nodes: int = main.get_child_count()
	Rite.hold(a, ids, how, func(_id: String) -> void: got[0] = "never")
	await until(func() -> bool: return Rite.t > Rite._plan.ready - 3.0, 30.0)
	Rite.stop()
	await secs(1.0)
	want(not Rite.on() and main.view.shows == null and _runes_solid() == solids and got[0] == ids[1], "broken off, nothing of it is left")
	want(main.get_child_count() <= nodes + 3, "nor in the tree: %d and %d" % [nodes, main.get_child_count()])

func _runes_solid() -> int: return Things.it.solids.filter(func(q: Array) -> bool: return q.size() > 5 and q[5] is String and q[5] == "rune").size()

## What it costs, in real time: each five seconds of it, and every frame that took long.   W=3440 H=1440 sh tools/play.sh rite_look frames C:/folder which=village|own
func _frames() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var id := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	_ready_for("summer")
	Play.S.lib = {}
	Play.S.bound = {}
	Play.S.day = {"n": 6, "t": 18.0}
	if main.args.get("which", "village") == "village":
		Play.S.c1 = {"blot": 2, "v0": 1}
		var a: Dictionary = Ch1.altar()
		await tp(a.x, a.z + 6.0, a.x, a.z)
		var b = Beasts.make("wolf", a.x, a.z, {"once": true})
		b.hp = 0
		b.st = "dead"
		Ch1._lay_wolf(b)
		await secs(2.0)
		Ch1.dusk()
	else:
		Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
		var g := _ground()
		await tp(g.x, g.y + 6.0, g.x, g.y)
		Build.place("altarO", g.x, Land.height(g.x, g.y), g.y, 0.0)
		await secs(2.0)
		UI.fade(func(): Rite.hold(Build.pieces.filter(func(q): return q.k == "altarO")[0], Runes.DEF.keys().slice(0, 3), {"own": true, "next": Runes.next(), "word": Runes._word}, Runes._took), 0.8)
	var now := Time.get_ticks_usec()
	var part := 0
	var sum := [0, 0.0, 0.0, 0.0, 0.0]      # frames, their time, the longest, the game's own, the card's
	var begun := false
	var most := now + 170 * 1000000
	while now < most and (not begun or Rite.on()):
		await get_tree().process_frame
		var u := Time.get_ticks_usec()
		var dt := (u - now) / 1000.0
		now = u
		main.step(minf(dt / 1000.0, 0.05))
		var code := (Time.get_ticks_usec() - u) / 1000.0
		begun = begun or Rite.on()
		if Rite.ready() and Rite.own() and Rite.t > Rite._plan.ready + 3.0: Rite.take(Rite.up[1].id)
		var c := RenderingServer.viewport_get_measured_render_time_gpu(id)
		if begun and dt > 20.0: say("   long: %.1f ms at %.2f (own %.1f, card %.1f)" % [dt, Rite.t, code, c])
		if int(Rite.t / 5.0) != part and sum[0]:
			say("%3d s: %4.0f a second, longest %4.1f ms, the game's own %.1f, the card %.1f" % [part * 5, sum[0] * 1000.0 / sum[1], sum[2], sum[3] / sum[0], sum[4] / sum[0]])
			part = int(Rite.t / 5.0)
			sum = [0, 0.0, 0.0, 0.0, 0.0]
		sum = [sum[0] + 1, sum[1] + dt, maxf(sum[2], dt), sum[3] + code, sum[4] + c]
