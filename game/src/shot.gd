extends Node
## Pictures and measurements from the command line (tools/run.sh):
##   shot=C:/out.png [eye=x,y,z yaw=1 pitch=.1] [clock=11] [n=frames before it]
##   play="tp 80,4,1; key w; wait 30; snap run; press; ..." out=C:/folder     a played piece, see act(); run with GODOT="--fixed-fps 60"
##   cost=x,z   what each part of the picture costs the card there
##   hands=1    plays with the keyboard and the mouse themselves and tells of every slow frame (nobody else may touch them)
##   fps=1     goes for a run with the clock off its leash and says how long a frame takes
##   looks=name:x,y,z,yaw,pitch;name:... out=C:/folder     one picture each (tools/both.sh)
##   with any of them: clock=11 day=4 season=autumn kind=rain (src/weather.gd, KINDS) since=40 (so many seconds of that weather have gone by); a look may carry an hour of its own as a sixth number
##   steep=pine,oak,stump n=10 out=C:/folder   the things of these kinds that stand on the steepest ground, each from the downhill side
## yaw as the browser version counts it: he looks along (sin, cos).

var main: Node3D

func _ready() -> void:
	var a: Dictionary = main.args
	if a.has("prof"):
		await prof()
		get_tree().quit()
		return
	if a.has("hands"):
		await hands()
		get_tree().quit()
		return
	if a.has("cost"):
		await cost()
		get_tree().quit()
		return
	if a.has("tour"):   # tour="name:x,z>x,z;..." speed=9: how evenly the eye goes along a way (src/tour.gd)
		var t: Node = load("res://src/tour.gd").new()
		t.main = main
		add_child(t)
		await t.run(a)
		get_tree().quit()
		return
	if a.has("fps"):
		await measure()
		get_tree().quit()
		return
	if a.has("play"):
		Sky3.hour = float(a.get("clock", "11"))
		Sky3.pace = 0.0
		weather(a)
		for i in 4: await get_tree().process_frame
		for q in a.play.split(";", false):
			var w: PackedStringArray = q.strip_edges().split(" ", false)
			if w.size(): await act(w[0], w[1] if w.size() > 1 else "", w[2] if w.size() > 2 else "")
		get_tree().quit()
		return
	if not a.has("shot") and not a.has("looks") and not a.has("steep"): return
	if main.hud: main.hud.visible = false
	if a.has("clock"): Sky3.hour = float(a.clock)
	Sky3.pace = 0.0
	weather(a)
	if a.has("steep"):
		await steep(a)
	elif a.has("looks"):
		for q in a.looks.split(";", false):
			var v: PackedStringArray = q.split(":")[1].split(",")
			var y := float(v[1]) if not v[1].begins_with("+") else maxf(Land.height(float(v[0]), float(v[2])), 0.0) + float(v[1])   # "+1.7": over the ground
			look(float(v[0]), y, float(v[2]), float(v[3]), float(v[4]))
			if v.size() > 5:
				Sky3.hour = float(v[5])
				weather(a)
			if Sky3.now.night > 0.0: await get_tree().create_timer(1.6).timeout      # the lamps go over to the fires round here one after another (Lights._pick)
			await snap("%s/%s_godot.png" % [a.out, q.split(":")[0]], 14)
	else:
		if a.has("eye"):
			var e: PackedStringArray = a.eye.split(",")
			look(float(e[0]), float(e[1]), float(e[2]), float(a.get("yaw", "0")), float(a.get("pitch", "0")))
		await snap(a.shot, int(a.get("n", "20")))
	get_tree().quit()

func weather(a: Dictionary) -> void:
	if a.has("season") or not a.has("play"): Sky3.set_season(a.get("season", "summer"), true)
	Sky3.set_kind(a.get("kind", "clear"))
	Sky3.to(Sky3.hour, int(a.get("day", "1")))
	for i in int(float(a.get("since", "0")) * 10.0): Sky3.tick(0.1)

func look(x: float, y: float, z: float, yaw: float, pitch: float) -> void:
	main.free_eye = true
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-pitch, yaw + PI, 0)), Vector3(x, y, z))
	RenderingServer.global_shader_parameter_set("uHero", Vector3(x, Land.height(x, z), z))

func steep(a: Dictionary) -> void:
	for kind in a.steep.split(","):
		var l := []
		for n: String in Things.kinds:
			if not n.begins_with(kind): continue
			for j in Things.kinds[n].n:
				var t := Things.thing(n, j)
				var p := t.at.origin
				if p.y > 0.3 and p.length() < 140.0: l.append([Land.normal(p.x, p.z).y, t])
		l.sort_custom(func(p, q): return p[0] < q[0])
		for i in mini(int(a.get("n", "10")), l.size()):
			var t: Things.Thing = l[i][1]
			if not t.shown: main.things.show_thing(t, true)
			var p := t.at.origin
			var d := Land.normal(p.x, p.z)
			var u := Vector2(d.x, d.z).normalized() * float(a.get("off", "3.2"))
			var e := Vector3(p.x + u.x, 0, p.z + u.y)
			e.y = maxf(Land.height(e.x, e.z), 0.0) + 0.7
			main.free_eye = true
			main.cam.look_at_from_position(e, p + Vector3(0, 0.35, 0))
			RenderingServer.global_shader_parameter_set("uHero", p + Vector3(0, 50, 0))
			await snap("%s/%s%d.png" % [a.out, kind, i], 8)

func snap(f: String, n: int) -> void:
	for i in n: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(f)

## One command of a played piece.
func act(c: String, x: String, y: String) -> void:
	var h: Hero = main.hero
	match c:
		"tp":
			var v := x.split(",")
			h.p = Vector3(float(v[0]), Land.height(float(v[0]), float(v[1])), float(v[1]))
			if v.size() > 3: h.p.y = float(v[3])          # up on a wall, a floor: so high as he is to stand
			h.drawn = h.p.y
			h.v = Vector3.ZERO
			main.view.y = NAN
			if v.size() > 2:
				h.yaw = float(v[2])
				main.view.yaw = h.yaw
		"key": main.hands.k[x] = 1.0
		"up": main.hands.k[x] = 0.0
		"wait": await wait(int(x))
		"yaw": main.view.yaw = float(x)
		"turn": main.view.yaw += float(x)
		"pitch": main.view.pitch = float(x)
		"dist":
			main.view.want = float(x)
			main.view.dist = float(x)
			main.view.got = float(x)
		"eye":   # the eye stands aside of him: how far round, how far off, how high
			if x == "off":
				main.free_eye = false
				aside = ""
			else: aside = x
		"do": await load("res://tests/play_%s.gd" % x).new().run(self, y)   # a played piece of its own: do build house
		"press": Fight.press(true)
		"release": Fight.press(false)
		"guard": Fight.guard(x != "0")
		"sneak": main.hands.sneak_on = x != "0"
		"take":   # by the item's name, given him if he has it not
			if not Play.count(x): Play.give(x, 1, true)
			for i in 6: if Play.S.slots[i] and Play.S.slots[i].it == x and Play.in_hand() != x: Play.use(i)
		"wear":   # wear shield shield; wear tunic wolfTunic
			Play.S.gear[x] = y
			Play.wear()
		"jump": main.hands.jump = true
		"use":   # E pressed once
			main.use()
		"dash": Fight.dash()
		"hp": Play.S.hp = float(x)
		"clock":
			Sky3.to(float(x))
		"day":
			Sky3.to(Sky3.hour, int(x))
		"kind": Sky3.set_kind("" if x == "own" else x)          # at once; "own": as the days bring it
		"comes":   # that weather comes up out of the west as it does of itself: y seconds of it gone by
			Weather.kind = x
			for i in int(float(y) * 20.0): Sky3.tick(0.05)
		"turns":
			Sky3.own_season = ""
			Play.S.season = x   # the year turns as the rite turns it, not at once
		"season": Sky3.set_season(x, true)
		"gale": main.gale = float(x)   # the storm of the rite
		"strike": Weather.strike_at(float(x), float(y))
		"took":   # how long the sky's own code takes, in the middle and at worst
			var l := []
			for i in 400:
				var t0 := Time.get_ticks_usec()
				Sky3.tick(1.0 / 120.0)
				l.append(Time.get_ticks_usec() - t0)
			l.sort()
			print("the sky's code: ", l[200], " us in the middle, ", l[390], " at worst")
		"wild":   # finch, tit, catcher, dunlin, hare, fish y metres before him
			var at: Vector3 = h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * float(y)
			if x == "hare": Wild.hare(at.x, at.z).yaw = h.yaw + 1.3
			elif x == "dragon" or x == "fly":   # the eye by one of them, y metres off
				var L: Array = (Wild.it._dragons if x == "dragon" else Wild.it._flies).filter(func(q: Wild.Fly) -> bool: return q.on)
				if L:
					main.free_eye = true
					main.cam.look_at_from_position(L[0].p + Vector3(0.6, 0.5, 0.6).normalized() * float(y), L[0].p)
			elif x == "eye":   # the eye by the first of them, y metres off
				var q: Vector3 = Wild.hares[0].p if Wild.hares else Wild.it._fish[0][0] if Wild.it._fish else Wild.flocks[0].L[0].p if Wild.flocks else Wild.it._dragons[0].p
				main.free_eye = true
				main.cam.look_at_from_position(q - Vector3(sin(h.yaw), -0.25, cos(h.yaw)) * float(y), q + Vector3(0, 0.15, 0))
			elif x == "fish": Wild.it.leap(at.x, at.z, h.yaw + 1.4, 0.5, 2)
			elif x == "state": print(Wild.state())
			else: Wild.flock(x, at.x, at.z)
		"boat":   # aboard the rowboat, out at a place: x,z,yaw
			var w := Array(x.split(","))
			Play.S.q = "done"
			Play.S.boat = {"x": float(w[0]), "z": float(w[1]), "yaw": float(w[2])}
			Boat.start_over()
			h.place(Vector3(float(w[0]), 0.4, float(w[1])), float(w[2]))
			Boat.board()
		"from":   # the eye by itself: x,height over the ground or the water,z,yaw,pitch
			var w := Array(x.split(",")).map(func(q: String) -> float: return float(q))
			main.free_eye = true
			var o := Vector3(w[0], maxf(Land.height(w[0], w[2]), 0.0) + w[1], w[2])
			main.cam.look_at_from_position(o, o + Vector3(sin(w[3]) * cos(w[4]), -sin(w[4]), cos(w[3]) * cos(w[4])))
		"ice":   # hole x,z; crack x,z; at x,z; ways: which islands one walk on ice of 0.2 or thicker joins
			var w := Array(y.split(",")).map(func(q: String) -> float: return float(q))
			if x == "hole": Ice.hole(w[0], w[1], 0.92)
			elif x == "crack": Ice.mark(w[0], w[1], 2.4, 5)
			elif x == "walk":   # how long ice bears him: x,z of where; at a slow walk, a run and a sprint
				for v: float in [0.0, 2.0, 5.0, 8.0]:
					Ice.morning()
					var t := 0.0
					var said := ""
					while t < 60.0 and not said.contains("break"):
						for e: Dictionary in Ice.step(1.0 / 60.0, Vector3(w[0], 0, w[1]), v): said += " %s %.1f" % [e.k, t]
						t += 1.0 / 60.0
					print("ice %.2f at %.0f m a second:%s" % [Ice.at(w[0], w[1]) if v == 0.0 else 0.0, v, said if said else " holds"])
			elif x == "at": print("ice at %.1f %.1f: %.3f, its face %.2f" % [w[0], w[1], Ice.at(w[0], w[1]), Ice.y(w[0], w[1])])
			else: for q in [0.2, 0.3, 0.4, 0.5]: _ways(q)
		"deep": Deep.send(x)   # fish, whale, great, serpent
		"what": _what(float(x) if x else 30.0)
		"pod": Deep.call_pod()
		"drift": Deep.call_drift(int(x), float(y))   # which, how far ahead
		"birds":   # geese, crows, eagle, star
			Skylife.it.callv("call_" + x, [h.p, 0.0].slice(0, 2 if x == "geese" else 1 if x != "star" else 0))
		"foe":   # the man set before him: how far off
			var f := _foe()
			f.home = h.p + Vector3(sin(h.yaw), 0, cos(h.yaw)) * float(x)
			f.reset()
			f.yaw = h.yaw + PI
			if y != "": f.st = y
		"win":   # fights him as a player might: guards what he sees coming, strikes when he rests
			var f := _foe()
			for i in 60 * 40:
				if not f.alive or h.down: break
				main.view.yaw = lerp_angle(main.view.yaw, atan2(f.p.x - h.p.x, f.p.z - h.p.z), 0.2)
				if f.st == "wind" and f.t < 0.15 and not Fight.rmb: Fight.guard(true)
				if f.st == "rest" and Fight.rmb: Fight.guard(false)
				if f.d > 2.0 and f.st == "rest": main.hands.k.w = 1.0
				else: main.hands.k.w = 0.0
				if f.st == "rest" and f.d < 2.6 and h.one.is_empty():
					Fight.press(true)
					Fight.press(false)
				await get_tree().process_frame
		"foeat": print(_foe().p)
		"tree":   # before the nearest tree of a kind
			var b = null
			for g in Things.grow:
				if g.k == "tree" and not g.off and (x == "" or g.sp == x) and (b == null or Vector2(g.x - h.p.x, g.z - h.p.z).length() < Vector2(b.x - h.p.x, b.z - h.p.z).length()): b = g
			var u := Vector3(h.p.x - b.x, 0, h.p.z - b.z).normalized() * 1.3
			await act("tp", "%f,%f,%f" % [b.x + u.x, b.z + u.z, atan2(-u.x, -u.z)], "")
		"say": print("%s p %.2f %.2f %.2f yaw %.2f sp %.2f hp %.0f st %.0f one %s wood %d | %s" % [x, h.p.x, h.p.y, h.p.z, h.yaw, h.speed, Play.S.hp, Play.S.st, h.one.get("name", "-"), Play.count("wood"), _of_foe()])
		"snap":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [main.args.out, x])
		"strip":   # strip name count,gap: pictures one after another on one sheet, the middle of each
			var v := y.split(",")
			var n := int(v[0])
			var W := 400
			var sheet: Image
			for i in n:
				await RenderingServer.frame_post_draw
				var m := get_viewport().get_texture().get_image()
				var s := mini(m.get_height(), m.get_width())
				m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
				m.resize(W, W, Image.INTERPOLATE_LANCZOS)
				if sheet == null: sheet = Image.create_empty(W * mini(n, 5), W * ceili(n / 5.0), false, m.get_format())
				sheet.blit_rect(m, Rect2i(0, 0, W, W), Vector2i(i % 5 * W, i / 5 * W))
				await wait(int(v[1]))
			sheet.save_png("%s/%s.png" % [main.args.out, x])
		_: await Arena.act(c, x, y)

## The man to try a fight with: the nearest there is, or one made for it.
func _foe() -> Foe:
	for b: Foe in Beasts.list:
		if b.k == "sword" and b.alive: return b
	return Beasts.make("sword", main.hero.p.x + 6.0, main.hero.p.z)

func _of_foe() -> String:
	for b: Foe in Beasts.list:
		if b.k == "sword": return "foe %s d %.2f hp %.0f act %s" % [b.st, b.d, b.hp, b.a.get("n", "-") if b.a else "-"]
	return "no foe"

var aside := ""

func wait(n: int) -> void:
	for i in n: await get_tree().process_frame

func _process(_dt: float) -> void:
	if aside == "": return
	var v := aside.split(",")
	var h: Hero = main.hero
	var a := h.yaw + float(v[0])
	var at := h.position + Vector3(sin(a) * float(v[1]), float(v[2]), cos(a) * float(v[1]))
	main.free_eye = true
	RenderingServer.global_shader_parameter_set("uHero", h.p)
	main.cam.look_at_from_position(at, h.position + Vector3(0, 0.95, 0))

func measure() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	main.sky.hour = 11.0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var h: Hero = main.hero
	await wait(60)
	for q in [["shore, standing", 0], ["shore to the wood, running", 1], ["in the wood", 1]]:
		if q[1]: main.hands.k.w = 1.0
		var L := PackedFloat32Array()
		var cpu := 0.0
		var gpu := 0.0
		var t0 := Time.get_ticks_usec()
		var t := t0
		while t - t0 < 5000000:
			await get_tree().process_frame
			var u := Time.get_ticks_usec()
			L.append((u - t) / 1000.0)
			t = u
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid())
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
		L.sort()
		print("%s: %.0f fps, middle %.1f ms, one in a hundred %.1f ms, worst %.1f; card %.1f ms, drawing calls %.1f ms; game code %.2f ms; at %.0f %.0f" % [q[0], L.size() / 5.0, L[L.size() / 2], L[int(L.size() * 0.99)], L[-1], gpu / L.size(), cpu / L.size(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, h.p.x, h.p.z])

## As a player's own hands do it: the keyboard and the mouse themselves, in real time; and every frame that took long.
func hands() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var h: Hero = main.hero
	var L := []
	var watch := func(name_: String, secs: float):
		var t := Time.get_ticks_usec()
		var end := t + int(secs * 1e6)
		var worst := 0.0
		var slow := 0
		var n := 0
		while t < end:
			await get_tree().process_frame
			var u := Time.get_ticks_usec()
			var ms := (u - t) / 1000.0
			worst = maxf(worst, ms)
			slow += 1 if ms > 16.0 else 0
			n += 1
			t = u
		L.append("%-24s %.0f fps, worst frame %.1f ms, over 16 ms: %d;  p %.1f %.1f yaw %.2f st %.0f hp %.0f one %s wood %d | %s" % [name_, n / secs, worst, slow, h.p.x, h.p.z, main.view.yaw, Play.S.st, Play.S.hp, h.one.get("name", "-"), Play.count("wood"), _of_foe()])
	Play.give("woodSword", 1, true)
	Play.give("stoneAxe", 1, true)
	print("one ", h.one, " fixed ", h.fixed, " open ", UI.is_open(), " at ", h.p, " did ", Play.S.did)
	await watch.call("begun", 5.0)
	_key(KEY_W, true)
	await watch.call("walks on", 1.5)
	_key(KEY_SHIFT, true)
	var m := InputEventMouseMotion.new()
	m.screen_relative = Vector2(100, 10)
	m.relative = m.screen_relative
	Input.parse_input_event(m)
	await watch.call("sprints, looks aside", 1.5)
	_key(KEY_SPACE, true)
	_key(KEY_SPACE, false)
	await watch.call("jumps", 1.0)
	_key(KEY_SHIFT, false)
	_key(KEY_W, false)
	_key(KEY_Q, true)
	_key(KEY_Q, false)
	await watch.call("dodges", 0.7)
	Play.S.hand = Play.S.slots.find_custom(func(s): return s and s.it == "stoneAxe")
	Play.wear()
	await act("tree", "birch", "")
	await act("foe", "60", "")
	await watch.call("stands at a tree", 0.5)
	_click(MOUSE_BUTTON_LEFT, true)
	await watch.call("chops and it falls", 6.5)
	_click(MOUSE_BUTTON_LEFT, false)
	Play.S.hand = Play.S.slots.find_custom(func(s): return s and s.it == "woodSword")
	Play.wear()
	await act("tp", "60,4,-1.4", "")
	await act("foe", "3", "close")
	_click(MOUSE_BUTTON_RIGHT, true)
	await watch.call("guards", 2.5)
	_click(MOUSE_BUTTON_RIGHT, false)
	for i in 6:
		_click(MOUSE_BUTTON_LEFT, true)
		_click(MOUSE_BUTTON_LEFT, false)
		await watch.call("strikes", 0.4)
	_key(KEY_ESCAPE, true)
	await watch.call("stops", 0.5)
	print("\n".join(L), "  mouse ", Input.mouse_mode)

func _click(b: MouseButton, on: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	e.pressed = on
	Input.parse_input_event(e)

func _key(k: Key, on: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = on
	Input.parse_input_event(e)

## What each part of a frame costs the processor there:   prof=62,4 (or prof=372,116 ...)
func prof() -> void:
	await act("tp", main.args.prof, "")
	await wait(60)
	var h: Hero = main.hero
	var parts := {
		"Fight": func(): Fight.tick(0.016, 0.016), "Boat": func(): Boat.tick(0.016), "Ch1": func(): Ch1.tick(0.016), "Cave": func(): Cave.tick(0.016), "Ship": func(): Ship.tick(0.016),
		"Fish": func(): Fish.tick(0.016), "Hero": func(): h.tick(0.016), "Fight.after": func(): Fight.after(0.016, 0.016), "View": func(): main.view.tick(0.016, h, Fight.near),
		"Paint": func(): Paint.tick(0.016), "Build": func(): Build.tick(0.016, h.p.x, h.p.y, h.p.z), "Lights": func(): Lights.tick(0.016), "Smith": func(): if main.smith: main.smith.tick(0.016),
		"Village": func(): Village.tick(0.016, h.p.x, h.p.z), "Folk": func(): Folk.tick(0.016, h), "Beasts": func(): Beasts.tick(0.016), "Gather": func(): Gather.tick(0.016),
		"Bits": func(): main.bits.tick(0.016, h.p), "Brush": func(): Brush.tick(0.016, h.p), "Play": func(): Play.tick(0.016), "Play.what": func(): Play.what(), "Quests": func(): Quests.tick(0.016),
		"UI": func(): UI.tick(0.016), "Sky3": func(): Sky3.tick(0.016), "Things": func(): main.things.tick(main.cam.global_position), "Land": func(): Land.tick(0.016, main.cam.global_position.x, main.cam.global_position.z),
		"light_up": func(): main.light_up(), "Snd": func(): main.snd.tick(3.0, 0.5, 0.0), "the whole step": func(): main.step(0.016)}
	var L := []
	for k in parts:
		var sum := 0
		for i in 50:
			var t := Time.get_ticks_usec()
			parts[k].call()
			sum += Time.get_ticks_usec() - t
			if i % 10 == 9: await get_tree().process_frame
		L.append([sum / 50000.0, k])
	L.sort_custom(func(a, b): return a[0] > b[0])
	for q in L:
		if q[0] >= 0.02: print("%-16s %.2f ms" % [q[1], q[0]])

func cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main.sky.hour = 11.0
	main.sky.pace = 0.0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	await act("tp", main.args.cost, "")
	var small: Node3D
	for c in main.get_children():
		if c is Small: small = c
	var sun: DirectionalLight3D = main.sky.sun
	for q in [["all", func(_on): pass], ["no smoothing of edges (MSAA)", func(on): get_viewport().msaa_3d = Viewport.MSAA_DISABLED if on else Viewport.MSAA_4X],
		["no ink pass", func(on): main.ink.enabled = not on],
		["no small plants and grass", func(on): small.visible = not on],
		["no trees or things", func(on):
			main.things.show_all(not on)],
		["no far trees", func(on): main.things.show_far(not on)],
		["no ground", func(on):
			for c in main.get_children():
				if c is MeshInstance3D and not c == main.sea and not c is Small: c.visible = not on],
		["no sky or clouds", func(on): main.sky.visible = not on],
		["half the size each way", func(on): get_viewport().scaling_3d_scale = 0.5 if on else 1.0],
		["looking at the sky", func(on): main.view.pitch = -1.0 if on else 0.16],
		["no sea", func(on): main.sea.visible = not on],
		["all again", func(_on): pass]]:
		q[1].call(true)
		await wait(20)
		var g := 0.0
		var t0 := Time.get_ticks_usec()
		var n := 0
		while Time.get_ticks_usec() - t0 < 700000:
			await get_tree().process_frame
			g += RenderingServer.viewport_get_measured_render_time_gpu(vp)
			n += 1
		print("%-34s card %.2f ms   %.0f fps" % [q[0], g / n, n / 0.7])
		q[1].call(false)

## Whether the ice joins the islands: from the first beach out over everything a man walks on, in steps of 3 m.
func _ways(least: float) -> void:
	var s := 3.0
	var seen := {}
	var next := [Vector2i(0, 0)]
	var got := {}
	while next:
		var c: Vector2i = next.pop_back()
		if seen.has(c): continue
		var x := c.x * s
		var z := c.y * s
		if x < Land.FX + 9.0 or z < Land.FZ + 9.0 or x > Land.FX + Land.FW * Land.FS - 9.0 or z > Land.FZ + Land.FN * Land.FS - 9.0: continue
		var dry := Ice.off(x, z) <= 0.5
		if not dry and Ice.at(x, z) < least: continue
		seen[c] = 1
		if dry:
			for i in Land.isles.size():
				var l: Land.Isle = Land.isles[i]
				if x > l.x0 and x < l.x0 + l.W and z > l.z0 and z < l.z0 + l.N: got[i] = got.get(i, 0) + 1
		next.append_array([c + Vector2i(1, 0), c + Vector2i(-1, 0), c + Vector2i(0, 1), c + Vector2i(0, -1)])
	print("ice of ", least, " joins ", got.size(), " of ", Land.isles.size(), " islands: ", got)

## Names all that is drawn within r metres of him at the sea's height, by how wide it is (for a thing on the water that nobody knows).
func _what(r: float) -> void:
	var h: Vector3 = Main.it.hero.p
	var seen := {}
	for n: Node in Main.it.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.is_visible_in_tree(): continue
		var at: Array[Transform3D] = []
		var box := AABB()
		if g is MeshInstance3D and g.mesh:
			at = [g.global_transform]
			box = g.mesh.get_aabb()
		elif g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh:
			box = g.multimesh.mesh.get_aabb()
			var m: MultiMesh = g.multimesh
			for i in (m.visible_instance_count if m.visible_instance_count >= 0 else m.instance_count): at.append(g.global_transform * m.get_instance_transform(i))
		for q in at:
			var b := q * box
			var c := b.get_center()
			if Vector2(c.x - h.x, c.z - h.z).length() > r or b.position.y > 0.6 or b.end.y < -0.4 or maxf(b.size.x, b.size.z) > 6.0: continue
			var k := "%s/%s" % [n.get_parent().name, n.name]
			if not seen.has(k): seen[k] = [0, b.size.snappedf(0.01), c.snappedf(0.1)]
			seen[k][0] += 1
	for k: String in seen: print("WHAT ", k, " ", seen[k])
