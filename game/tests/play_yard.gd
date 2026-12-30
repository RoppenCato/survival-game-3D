extends RefCounted
## The yard and the ships, to look at:   do yard build:<ship>[:pier]   the yard's place, the steps, the launch      do yard board:<ship>   its board
##                                       do yard sail:<ship>:<crew>    the helm, her wake from the shore, her deck  do yard deck:<ship>    he walks about in her
##   do yard cost:<ship>:<crew>  what she costs a frame    do yard night:<ship>:<crew>  her lantern    do yard fits:<ship>  her fittings.   Several in one run: play="do yard cost:karve; do yard cost:snekke:20"
func run(s: Node, what: String) -> void:
	var m := Main.it
	var a := what.split(":")
	var kind: String = a[1] if a.size() > 1 else "karve"
	var pier: bool = a.size() > 2 and a[2] == "pier"
	Play.S.q = "done"
	Ch1.c().sailed = 1
	for k in ["l_ship", "l_sail", "rivet"]: Play.S.held[k] = 1
	if Fleet.list().size():      # one after another in the same run
		UI.shut()
		m.free_eye = false
		m.hero.fixed = null
		Play.S.aboard = 0
		Ship.crew([])
		Build.clear()
		for r in Fleet.list().duplicate(): Fleet.forget(r)
		Ship.it._afloat()
		Shipyard.it.show_all()
		await s.wait(5)
	var y: Build.Piece = place(kind, pier, a[2].to_float() if a[0] == "build" and a.size() > 2 and a[2].is_valid_float() else 1.6)      # do yard build:skeid:0.6: another shore
	if y == null:
		print("NO PLACE for ", what)
		return
	match a[0]:
		"fleet": await fleet(s, m)
		"build": await build(s, m, y, kind)
		"board": await board(s, m, y, kind)
		"cost", "night", "fits": await still(s, m, y, kind, int(a[2]) if a.size() > 2 and a[2].is_valid_int() else 0, a[0])
		"sail", "deck": await sail(s, m, y, kind, int(a[2]) if a.size() > 2 and a[2].is_valid_int() else 0, a[0] == "deck")

## A shore with room for such a ship, a slip on it, or a pier out from it with the yard on its end.
static func place(kind: String, pier := false, from := 1.6) -> Build.Piece:
	for i in 200:
		for r in range(60, 300, 4):
			var x := 378.0 + sin(from + i * 0.031) * r
			var z := 107.0 + cos(from + i * 0.031) * r
			var c := Land.coast(x, z)
			if c < 3.0 or c > 9.0 or Land.height(x, z) < 0.2: continue
			var g := {"k": "slip", "x": x, "z": z, "y": 0.0, "a": 0.0}
			Ship.settle(g)
			if TheirGround.why(g.x, g.z) != "" or Ship.refuse(g) != "": continue
			if not pier:
				if Shipyard.no_room(g, kind) == "": return Build.place("slip", g.x, g.y, g.z, g.a)
				continue
			var o := Vector2(sin(g.a), cos(g.a))
			var first := -1
			for d in range(0, 44, 2):
				var q: Vector2 = Vector2(g.x, g.z) + o * d
				if Land.height(q.x, q.y) > 0.35: continue
				if first < 0: first = d
				var k := {"k": "yardP", "x": q.x, "z": q.y, "a": g.a, "y": 0.72}
				if Shipyard.refuse(k) != "" or Shipyard.no_room(k, kind) != "": continue
				for e in range(first, d, 2): Build.place("pier", g.x + o.x * e, 0.72, g.z + o.y * e, g.a)
				return Build.place("yardP", q.x, 0.72, q.y, g.a)
	return null

func eye(at: Vector3, to: Vector3) -> void:
	Main.it.free_eye = true
	Main.it.cam.look_at_from_position(at, to)

func stand(m: Main, p: Vector3, to: Vector3) -> void:
	m.hero.p = Vector3(p.x, m.hero.floor_at(p.x, p.z, p.y + 2.0), p.z)
	m.hero.yaw = atan2(to.x - p.x, to.z - p.z)
	m.view.yaw = m.hero.yaw

func build(s: Node, m: Main, y: Build.Piece, kind: String) -> void:
	var r := Shipyard.choose(y, kind)
	var T := Shipyard.pose(y, kind)
	var M := Keels.marks(kind)
	var L: float = M.L
	print("%s at %s, coast %.1f, room: '%s', pitch %.2f" % [kind, [y.x, y.z], Land.coast(y.x, y.z), Shipyard.no_room(y, kind), T.basis.get_euler().x])
	var side := T * Vector3(-(M.B * 0.5 + 0.9), 0, -L * 0.1)
	if Shipyard.by_pier(y): side = Vector3(y.x + sin(y.a) * 0.9, y.y, y.z + cos(y.a) * 0.9)
	stand(m, side, T.origin)
	var e := T * Vector3(-L * 0.55 - 3.0, 0, L * 0.45) if not Shipyard.by_pier(y) else T * Vector3(L * 0.5 + 2.0, 0, L * 0.4)
	e.y = maxf(1.2, Land.height(e.x, e.z)) + 1.6 + L * 0.12
	await s.wait(20)
	eye(e, T.origin + Vector3(0, M.D * 0.4, 0))
	await s.wait(20)
	await s.act("snap", "yard_%s_0" % kind, "")
	for i in range(0, Keels.DONE, 2 if kind == "faering" else 1):
		var c := Shipyard.due(r)
		for k: String in c: Play.give(k, int(c[k]), true)
		var w = Play.what()
		if i < 2: print("E says: ", w.label if w else null)
		Shipyard.build(y)
		await s.wait(60)
		if i in [1, 3, 5]: await s.act("snap", "yard_%s_%d" % [kind, i + 1], "")
		var n := 0
		while int(r.laid) <= i and n < 400:
			await s.wait(1)
			n += 1
		if n >= 400: print("STUCK at step ", i, " ", Shipyard.it._job)
	for i in 5:
		if Shipyard.it._going.is_empty(): break
		await s.act("snap", "yard_%s_l%d" % [kind, i], "")
		await s.wait(38)
	await s.wait(60)
	var b := Ship.at()
	if b == null: print("NOT AFLOAT")
	else:
		print("floats at %.0f, %.0f, deep %.2f, y %.2f, aground %.3f, name %s" % [b.x, b.z, -Land.height(b.x, b.z), b.y, b.on, b.rec.name])
		eye(Vector3(b.x, 2.2, b.z) + Vector3(sin(b.yaw + 0.8), 0.12, cos(b.yaw + 0.8)) * L * 1.25, Vector3(b.x, 1.6, b.z))
		await s.wait(10)
		await s.act("snap", "yard_%s_8" % kind, "")
	m.free_eye = false

func board(s: Node, m: Main, y: Build.Piece, kind: String) -> void:
	var d := Shipyard.desk(y)
	stand(m, d + Vector3(cos(y.a), 0, -sin(y.a)) * -1.4, d)
	for k in ["timber", "wood", "rope", "sailcloth", "leather"]: Play.give(k, 7, true)
	await s.wait(20)
	var w = Play.what()
	print("E says: ", w.label if w else null)
	UI.open("ship", y.id)
	var P: UiShip = UI.it.panels.ship
	await s.wait(60)
	P._keep("kind", kind)
	await s.wait(70)
	await s.act("snap", "board_%s_0" % kind, "")
	P._keep("sail_a", "bone")
	P._keep("rail", "shields")
	P._over = ["fit", "voyager"]
	P._show()
	await s.wait(20)
	await s.act("snap", "board_%s_1" % kind, "")
	UI.shut()

const LOOKS := {"faering": {"sail_a": "bone", "pattern": "plain", "tar": "oiled"}, "karve": {}, "karve2": {"sail_a": "blue", "sail_b": "bone", "paint_a": "blue", "head": "bear", "trim": "red"},
	"snekke": {"sail_a": "red", "sail_b": "black", "pattern": "lozenge", "tar": "dark", "head": "snake", "paint_a": "black", "paint_b": "yellow"},
	"skeid": {"sail_a": "red", "sail_b": "bone", "tar": "black", "head": "dragon", "trim": "yellow"}, "knarr": {"sail_a": "brown", "sail_b": "bone", "pattern": "border", "rail": "bare"}}
## All six side by side off the shore, each in colours of her own.
func fleet(s: Node, m: Main) -> void:
	var at := Vector2.ZERO
	for i in 180:
		var d := Vector2(sin(i * 0.035), cos(i * 0.035))
		for r in range(120, 420, 6):
			var q := Vector2(378, 107) + d * r
			if at == Vector2.ZERO and Land.coast(q.x, q.y) < -34.0 and range(-3, 4).all(func(k): return Land.coast(q.x + d.y * k * 9.0, q.y - d.x * k * 9.0) < -22.0): at = q
	var out := -Frost.landward(at.x, at.y)
	var side := Vector2(out.y, -out.x)
	var x := -21.0
	for kind: String in Keels.ORDER:
		var M := Keels.marks(kind)
		x += M.B * 0.5 + 2.2
		var r := Fleet.add(kind, LOOKS[kind])
		r.laid = Keels.DONE
		var q: Vector2 = at + side * x + out * (12.8 - M.L * 0.5)
		x += M.B * 0.5 + 2.2
		r.merge({"x": q.x, "z": q.y, "yaw": atan2(out.x, out.y)}, true)
		Ship.it._out(r)
	var sails := func(n: int) -> void:
		for i in n:
			for c: Ship.Craft in Ship.all:
				c.hung = 1.0
				c.full = 0.75
				c.boom = -0.35
			await s.wait(1)
	stand(m, Vector3(at.x - out.x * 45.0, 0, at.y - out.y * 45.0), Vector3(at.x, 0, at.y))
	await sails.call(60)
	for q: Array in [[30.0, 21.0, 4.2, 3.4], [26.0, -30.0, 2.2, 3.6], [-34.0, 20.0, 9.0, 1.5]]:
		eye(Vector3(at.x, q[2], at.y) + Vector3(out.x, 0, out.y) * q[0] + Vector3(side.x, 0, side.y) * q[1], Vector3(at.x, q[3], at.y))
		await sails.call(30)
		await s.act("snap", "fleet_%d" % int(q[0]), "")

## She lies off his shore with so many in her: what she costs the card and the processor, how she looks of a night, or in each of her fittings.
func still(s: Node, m: Main, y: Build.Piece, kind: String, crew: int, what: String) -> void:
	var r := Fleet.add(kind)
	r.laid = Keels.DONE
	r.merge(Shipyard.berth(y, kind), true)
	var c := Ship.it._out(r)
	Ship.hand(c)
	var F: Array = Crew.folk(crew, Ship.it) if crew else []
	for f: Fig in F: f.visible = false
	Ship.crew(F)
	var L: float = c.M.L
	stand(m, Vector3(y.x, 0, y.z), Vector3(c.x, 0, c.z))
	if what == "night": Play.S.day.t = 22.6
	await s.wait(20)
	var out := Vector3(sin(c.yaw + 0.8), 0, cos(c.yaw + 0.8))
	if what == "night":
		Ship.board(c)
		await s.wait(200)
		await s.act("snap", "night_%s_0" % kind, "")
		eye(Vector3(c.x, 2.6, c.z) - Vector3(sin(c.yaw - 0.7), 0, cos(c.yaw - 0.7)) * L * 0.95, Vector3(c.x, 1.0, c.z))
		await s.wait(30)
		await s.act("snap", "night_%s_1" % kind, "")
		return
	if what == "fits":
		for k: String in ["raider", "cargo", "voyager"]:
			r.fit = k
			Ship.fitted(c)
			if k == "cargo": Ship.hold(["barrel", "crate", "sack", "barrel", "sack"])
			eye(Vector3(c.x, 5.5, c.z) + out * L * 0.62, Vector3(c.x, 0.6, c.z))
			await s.wait(30)
			await s.act("snap", "fit_%s_%s" % [kind, k], "")
		return
	eye(Vector3(c.x, 3.2, c.z) + out * L * 0.9, Vector3(c.x, 1.0, c.z))
	var id := s.get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(id, true)
	var got := [[], []]
	for round_ in 24:      # turn about, and the middle of them: other programs use the card too
		Ship.it.visible = round_ % 2 == 0
		for i in 16:
			await s.get_tree().process_frame
			if i > 5: got[round_ % 2].append(RenderingServer.viewport_get_measured_render_time_gpu(id))
	Ship.it.visible = true
	for l: Array in got: l.sort()
	var g := got.map(func(l): return l[l.size() / 4])
	var t0 := Time.get_ticks_usec()
	for i in 60: Ship.tick(0.016)
	var t := (Time.get_ticks_usec() - t0) / 60.0
	print("COST %s, %d aboard: %.2f ms with her, %.2f without: %.2f ms of the card; %.2f ms of the processor" % [kind, c.hands.men.size(), g[0], g[1], g[0] - g[1], t / 1000.0])

func sail(s: Node, m: Main, y: Build.Piece, kind: String, crew: int, walks: bool) -> void:
	var r := Fleet.add(kind)
	r.laid = Keels.DONE
	r.merge(Shipyard.berth(y, kind), true)
	var c := Ship.it._out(r)
	Ship.hand(c)
	var L: float = c.M.L
	stand(m, Vector3(y.x + sin(y.a) * 4.0, 0, y.z + cos(y.a) * 4.0), Vector3(c.x, 0, c.z))
	if crew:
		var F := Crew.folk(crew, m)
		for f: Fig in F: f.visible = false
		Ship.crew(F)
	await s.wait(20)
	m.free_eye = false
	Ship.board(c)
	var n := 0
	while (Hull.leaping() or n < 10) and n < 600:
		await s.wait(1)
		n += 1
	print("at the helm after %d frames, hands %d of %d" % [n, c.men(), c.oars()])
	await s.wait(40)
	await s.act("snap", "sail_%s_0" % kind, "")
	if walks:
		Main.it.hands.jump = true
		await s.wait(5)
		print("let go: aboard %d, on deck %s" % [Play.S.aboard, Ship.on_deck()])
		m.view.yaw = c.yaw
		m.hands.k.w = 1.0
		for i in 12:
			await s.wait(int(L * 2.2))
			var q := c.inv() * (m.hero.p as Vector3)
			if i < 9: print("  %.2f along, %.2f across, feet %.2f over her deck %.2f, on deck %s, swims %s" % [q.z, q.x, q.y, Ship.boards(c, q.x, q.z), Ship.on_deck(), m.hero.swim])
			if i in [1, 4]: await s.act("snap", "deck_%s_%d" % [kind, i], "")
		m.hands.k.w = 0.0
		await s.wait(30)
		await s.act("snap", "deck_%s_9" % kind, "")
		return
	# out where there is room, and the wind behind her
	var W: Vector2 = Sky3.now.get("blow", Vector2(0.80, 0.35))
	var best := Vector3(0, 0, -1e9)
	for x in range(-900, 1500, 40):
		for z in range(-900, 1200, 40):
			var q := Vector2(x, z)
			var open := 1e9
			for d in [0.0, 60.0, 120.0, 180.0]: open = minf(open, -Land.coast(x + W.normalized().x * d, z + W.normalized().y * d))
			if open < 100.0 and open > best.z: best = Vector3(x, z, open)
	Ship.set_at(c, best.x, best.y, atan2(W.x, W.y) + 0.6)
	print("coast %.0f, wind %s" % [Land.coast(c.x, c.z), W])
	await s.wait(20)
	var top := 0.0
	for step in 3:
		Ship.trim(1)
		await s.wait(330)
		top = maxf(top, c.v)
		print("%s: sail %d oars %s makes %.1f, hung %.2f heel %.3f roll %.3f" % [kind, c.sail, c.rows, c.v, c.hung, c.heel, c.r])
		await s.act("snap", "sail_%s_%d" % [kind, step + 1], "")
	eye(Vector3(c.x, 7.0, c.z) - Vector3(sin(c.yaw - 0.45), 0.0, cos(c.yaw - 0.45)) * L * 1.5, Vector3(c.x, 1.0, c.z))
	await s.wait(1)
	await s.act("snap", "sail_%s_4" % kind, "")
	m.free_eye = false
	m.hands.k.a = 1.0
	var from := c.yaw
	await s.wait(120)
	print("turned %.0f degrees in two seconds" % rad_to_deg(absf(angle_difference(from, c.yaw))))
	m.hands.k.a = 0.0
	await s.wait(150)
	await s.act("snap", "sail_%s_6" % kind, "")      # as he sees it at the helm
	eye(Vector3(c.x, 3.0, c.z) + Vector3(sin(c.yaw + 0.9), 0.0, cos(c.yaw + 0.9)) * L * 1.3, Vector3(c.x, 2.0, c.z))
	await s.wait(2)
	await s.act("snap", "sail_%s_5" % kind, "")
