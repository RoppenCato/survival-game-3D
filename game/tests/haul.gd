extends Sheet
## A dead beast on his shoulders, on the table and set down again:   W=1600 H=900 sh tools/run.sh bot=haul out=C:/folder [only=stand,jog,gear,run,stop,slope,wade,take,down,table,altar,torch,cost,cave] [kinds=deer,boar,wolf]
## at=x,z: another yard (water=north at=240,-100 kinds=deer: a reindeer). Each sheet is one beast; the rows are his own eye from behind, the side and the front.

const VIEWS := [["behind", null], ["side", [1.57, 3.2, 1.35, 1.05]], ["front", [0.35, 3.2, 1.45, 1.05]]]
var he: Hero
var b: Foe
var yard := [60.0, 4.0, -1.4]

func beast(kind: String, x: float, z: float, yaw := -1.4) -> void:
	he.place(Vector3(x, Land.height(x, z), z), yaw)
	main.view.yaw = yaw
	main.view.pitch = 0.18
	main.view.want = 4.2
	b = Beasts.make(kind, x + sin(yaw) * 1.1, z + cos(yaw) * 1.1, {"once": true})
	ticks(3)
	b.hurt(999.0, he.p, 0.5)
	ticks(200)

func up(kind: String, x: float = yard[0], z: float = yard[1], yaw := -1.4) -> void:
	beast(kind, x, z, yaw)
	Fight.take_up(b)
	ticks(150)

func away() -> void:
	for k in ["w", "a", "s", "d"]: hold(k, 0.0)
	if Fight.carrying(): Fight.set_down()
	if is_instance_valid(b): Beasts.gone(b)
	Fight._table = {}
	Play.S.torch_on = false
	Play.wear()
	ticks(5)

## One moment from each side, side by side.
func three(name_: String) -> void:
	var all: Image
	for i in VIEWS.size():
		eye = VIEWS[i][1]
		if eye == null:
			main.free_eye = false
			ticks(1)
		var m := await picture()
		var s := mini(m.get_height(), m.get_width())
		m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
		m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
		if all == null: all = Image.create_empty(cell * 3, cell, false, m.get_format())
		all.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(cell * i, 0))
	eye = null
	_tell(name_)
	all.save_png("%s/%s.png" % [out, name_])

## How far each shank is from the fist that has it, what is nearest his face, and what hangs lowest.
func _tell(name_: String) -> void:
	var q: Variant = Fight.carrying()
	if q == null or q.fig.fall == null or q.fig.fall.on_him == null: return
	var L: Borne = q.fig.fall.on_him
	var t := ""
	for l: String in L._legs:
		var g: Dictionary = L._legs[l]
		t += " %s %s at %.2f (%.2f)" % [l, g.in, g.want, g.far]
		if g.in != "": t += " off %.3f" % q.fig.bone(l + "_lo").origin.lerp(q.fig.bone(l + "_ft").origin, g.at).distance_to(he.fig.place(g.in).global_position)
	print("HAUL %s%s" % [name_, t])

func play() -> void:
	he = main.hero
	main.hud.visible = false
	if main.args.has("at"):
		var q: PackedStringArray = str(main.args.at).split(",")
		yard = [float(q[0]), float(q[1]), -1.4]
	if main.args.has("only") and on("cave"):
		await _in_cave()
		return
	Sky3.to(11.0)
	cell = 640
	ticks(5)
	he.one = {}
	he.fixed = null
	for kind: String in str(main.args.get("kinds", "deer,boar,wolf")).split(","):
		if on("stand"):
			up(kind)
			await three(kind + "_stand")
			main.free_eye = false
			ticks(1)
			await snap(kind + "_eye")      # the whole picture, as he sees it
			hold("w")
			ticks(47)
			await snap(kind + "_eyejog")
			hold("w", 0.0)
			away()
		if on("jog"):
			up(kind)
			hold("w")
			ticks(50)
			await strip(kind + "_jog", 10, 4)
			eye = VIEWS[1][1]
			await strip(kind + "_jogside", 10, 4)
			eye = VIEWS[2][1]
			await strip(kind + "_jogfront", 10, 4)
			eye = null
			main.free_eye = false
			away()
		if on("gear"):      # with shield, quiver, sword and cloak on him
			var gear: Dictionary = Play.S.gear.duplicate()
			Play.S.gear.merge({"shield": "shield", "quiver": "quiver"}, true)
			Play.give("woodSword", 1, true)
			Play.wear()
			up(kind)
			await three(kind + "_gear")
			hold("w")
			ticks(50)
			for v in VIEWS:
				eye = v[1]
				await strip("%s_gear%s" % [kind, v[0]], 10, 4)
			eye = null
			main.free_eye = false
			away()
			Play.S.gear = gear
			Play.wear()
		if on("run"):      # with the Old Man's rune: at a run, and sprinting
			Play.S.runes.strong = 1
			up(kind)
			hold("w")
			ticks(50)
			for v in VIEWS:
				eye = v[1]
				await strip("%s_run%s" % [kind, v[0]], 10, 3)
			print("HAUL %s runs %.1f m/s" % [kind, he.speed])
			hold("shift")
			ticks(40)
			for v in VIEWS:
				eye = v[1]
				await strip("%s_sprint%s" % [kind, v[0]], 10, 3)
			print("HAUL %s sprints %.1f m/s" % [kind, he.speed])
			hold("shift", 0.0)
			eye = null
			main.free_eye = false
			Play.S.runes.erase("strong")
			away()
		if on("stop"):
			up(kind)
			hold("w")
			ticks(60)
			hold("w", 0.0)
			eye = VIEWS[1][1]
			await strip(kind + "_stop", 10, 5)
			hold("w")
			ticks(60)
			hold("w", 0.0)
			hold("a")
			eye = VIEWS[2][1]
			await strip(kind + "_turn", 10, 5)
			hold("a", 0.0)
			eye = null
			main.free_eye = false
			away()
		if on("slope"):
			var q := _steep()
			for i in 4:
				up(kind, q.x, q.y, atan2(q.z, q.w) + i * PI / 2.0)
				await three("%s_slope%d" % [kind, i])
				away()
		if on("wade"):
			var q := _shoal()
			up(kind, q.x, q.y, 0.0)
			await three(kind + "_wade")
			away()
		if on("take"):
			beast(kind, yard[0], yard[1], yard[2])
			eye = [1.2, 4.6, 1.6, 0.9]
			Fight.take_up(b)
			ticks(14)
			await strip(kind + "_take", 15, 4)
			eye = null
			main.free_eye = false
			away()
		if on("down"):
			up(kind)
			eye = [0.9, 3.6, 1.5, 0.8]
			Fight.set_down()
			await strip(kind + "_down", 12, 4)
			ticks(120)
			await three(kind + "_lies")
			print("HAUL %s lies %.2f m from him, asleep %s, can be taken %s" % [kind, Vector2(b.p.x - he.p.x, b.p.z - he.p.z).length(), b.fig.fall.asleep, Fight.body() == b])
			away()
		if on("table"):
			var t: Dictionary = Things.tables[0]
			up(kind, t.x + 1.5 * sin(t.a), t.z + 1.5 * cos(t.a), t.a + PI)
			eye = [1.2, 4.6, 1.9, 0.9]
			Fight.lay(t)
			await strip(kind + "_lay", 15, 5)
			ticks(120)
			mark = func(): return [Vector3(t.x, t.y, t.z), t.a]
			eye = [0.6, 2.9, 2.2, 0.8]
			await strip(kind + "_table", 1, 1)
			var on_it: Dictionary = b.fig.fall.on
			var from := Vector2(he.p.x - t.x, he.p.z - t.z).rotated(t.a)
			print("HAUL %s on the table: he stands %.2f along it and %.2f before it; its back is turned from him by %.2f" % [kind, from.x, from.y, (b.fig.fall.p[b.fig.fall.J.Bf] - b.fig.fall.p[b.fig.fall.J.Kf]).normalized().dot(on_it.back)])
			eye = [PI + 0.6, 2.9, 2.2, 0.8]
			await strip(kind + "_table2", 1, 1)
			mark = func(): return [Vector3(he.p.x, he.drawn, he.p.z), he.yaw]
			away()
		if on("altar"):      # his own stones, and the village's
			var a := {"x": 60.0, "z": 0.0, "a": 0.4}
			a.y = Land.height(a.x, a.z)
			Build.place("altarO", a.x, a.y, a.z, a.a)
			for q: Dictionary in [a, Ch1.altar()]:
				var turned: float = q.get("a", 0.0)
				up(kind, q.x + 1.7 * sin(turned), q.z + 1.7 * cos(turned), turned + PI)
				Beasts.lay(b, Vector3(q.x, q.y, q.z), turned)
				eye = [1.2, 4.6, 1.9, 0.9]
				var board := Borne.slab(q)
				Fight.lay_on(Fight.hand_over(), board)
				var where := "" if q == a else "_village"
				await strip(kind + "_altar_lay" + where, 15, 5)
				ticks(120)
				mark = func(): return [Vector3(q.x, q.y, q.z), turned]
				eye = [0.6, 2.9, 2.2, 0.8]
				await strip(kind + "_altar" + where, 1, 1)
				eye = [PI + 0.6, 2.9, 2.2, 0.8]
				await strip(kind + "_altar2" + where, 1, 1)
				mark = func(): return [Vector3(he.p.x, he.drawn, he.p.z), he.yaw]
				away()
		if on("torch"):
			up(kind)
			Play.S.torch_on = true
			Play.wear()
			ticks(60)
			await three(kind + "_torch")
			hold("w")
			ticks(50)
			eye = VIEWS[2][1]
			await strip(kind + "_torchjog", 10, 4)
			eye = null
			main.free_eye = false
			away()
		if on("cost"):
			up(kind)
			hold("w")
			var F: Fall = b.fig.fall
			var most := 0
			var all := 0
			for i in 300:
				ticks(1)
				var t0 := Time.get_ticks_usec()
				F.tick(S)
				var t1 := Time.get_ticks_usec() - t0
				all += t1
				most = maxi(most, t1)
			print("HAUL %s cost %.3f ms, most %.3f" % [kind, all / 300000.0, most / 1000.0])
			away()

## A wolf taken up in the cave with the torch lit in his hand; T puts it away and takes it out; he goes some way, and sets the beast down.
func _in_cave() -> void:
	var m: Dictionary = Cave.MOUTH
	he.place(Vector3(m.out.x, Land.height(m.out.x, m.out.z), m.out.z), 0.0)
	ticks(10)
	Cave.enter()
	for i in 400:
		if Cave.inside() and UI.fading == null: break
		ticks(1)
		await get_tree().process_frame
	Cave.it.wolves = []      # its own are not what is looked at here
	for w: Foe in Beasts.list.duplicate():
		if w.alive and w.k == "wolf": Beasts.gone(w)
	Play.S.hp = 100.0
	Play.give("torch", 1, true)
	for i in 6:      # in his right hand, as the thing he has chosen
		if Play.S.slots[i] and Play.S.slots[i].it == "torch": Play.S.hand = i
	Play.wear()
	var W: Array = Cave.path()
	beast("wolf", W[2].x, W[2].z, atan2(W[3].x - W[2].x, W[3].z - W[2].z))
	main.view.want = 4.2
	print("HAUL cave before: lit %s, right %s, left %s" % [he.torch_on, he.in_hand.get("R"), he.in_hand.get("L")])
	await snap("cave_before")
	Fight.take_up(b)
	ticks(30)
	await snap("cave_taking")
	ticks(120)
	print("HAUL cave carrying: lit %s, right %s, left %s" % [he.torch_on, he.in_hand.get("R"), he.in_hand.get("L")])
	await snap("cave_carrying")
	hold("w")
	ticks(40)
	await snap("cave_going")
	hold("w", 0.0)
	ticks(30)
	eye = [0.35, 2.6, 1.45, 1.05]
	await snap("cave_front")
	eye = null
	main.free_eye = false
	main._torch()
	ticks(40)
	print("HAUL cave T: lit %s, left %s" % [he.torch_on, he.in_hand.get("L")])
	await snap("cave_dark")
	main._torch()
	ticks(40)
	print("HAUL cave T again: lit %s, left %s" % [he.torch_on, he.in_hand.get("L")])
	Fight.set_down()
	ticks(120)
	print("HAUL cave set down: lit %s, right %s, left %s" % [he.torch_on, he.in_hand.get("R"), he.in_hand.get("L")])
	await snap("cave_after")
	Cave.leave(true)

## The steepest ground he can stand on near the landing: its place, and the way up.
func _steep() -> Vector4:
	var best := Vector4(60, 4, 0, 1)
	var m := 0.0
	for x in range(-60, 90, 2):
		for z in range(-60, 90, 2):
			if Land.height(x, z) < 1.0: continue
			var n := Land.normal(x, z)
			var s := Vector2(n.x, n.z).length()
			if s > m and s < 0.50 and Things.near(x, z).is_empty():
				m = s
				best = Vector4(x, z, -n.x, -n.z)
	print("HAUL slope %.2f at %s" % [m, best])
	return best

## A place in the sea where it goes to his thighs.
func _shoal() -> Vector2:
	for x in range(0, 140):
		var y := Land.height(x, 4.0)
		if y < -0.55 and y > -0.85: return Vector2(x, 4.0)
	return Vector2(75, 4)
