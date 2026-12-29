extends Bot
## What he throws, thrown hundreds of times at whatever there is: how far it goes, how it lies there, and whether he gets it back (Robin, 2026-12-29: "I threw it next to a lootable stone and it flew
## across the map, very far").   L=400 T=170 sh tools/run.sh bot=throws most=160 out=C:/x [only=flat,stone,rock,tree,wall,fence,roof,steep,water,close,up,runs,leap,built,beasts,cave] [n=12] [with=throwAxe,raidSpear] [tell=1]

const PARTS := "flat,stone,rock,tree,wall,fence,roof,steep,water,close,up,runs,leap,built,beasts,cave"

var rng := RandomNumberGenerator.new()
var n := 12
var worst := {}

func step(k := 1) -> void:      # sixty to the second, as he plays it
	for i in k * 2:
		main.step(F / 2)
		secs_played += F / 2
		_n += 1
		if _n % 60 == 0: await get_tree().process_frame

func play() -> void:
	rng.seed = int(main.args.get("seed", "3"))
	n = int(main.args.get("n", "12"))
	Play.S.season = "summer"
	Sky3.hour = 12.0
	await secs(12.0)
	for it: String in String(main.args.get("with", "throwAxe,raidSpear")).split(","):
		Play.S.slots.fill(null)
		Play.S.slots[0] = {"it": it, "n": 1}
		Play.S.hand = 0
		Play.wear()
		for part: String in String(main.args.get("only", PARTS)).split(","):
			worst = {"far": 0.0, "n": 0, "deep": 0.0, "hangs": 0.0, "secs": 0.0}
			await call("_" + part, it)
			say("== %s at %s: %d thrown, the farthest %.1f m, longest %.1f s in the air, deepest in the ground %.2f, highest over what it lies on %.2f" % [it, part, worst.n, worst.far, worst.secs, worst.deep, worst.hangs])

func _own() -> Array: return Lying.thrown()

## One throw from where he stands. up: how far over (or, less than nought, under) the level he looks, in radians.
func one(it: String, x: float, z: float, yaw: float, up: float, what: String, aims := true, runs := false, leaps := false) -> void:
	var a: Hero = main.hero
	aims = aims or Play.hand_kind_of(it) == "spear"      # (a spear is thrown with the right button held, else it stabs)
	Fight.let_go()
	Play.S.lying = []
	Lying.start()
	Play.S.slots[0] = {"it": it, "n": 1}
	Play.S.hand = 0
	Play.S.st = 100.0
	Play.S.hp = 100.0
	Play.wear()
	a.one = {}
	if not Cave.inside(): a.place(Vector3(x, maxf(Build.floor_at(x, z, Land.height(x, z) + 1.0), Land.height(x, z)), z), yaw)
	main.view.y = NAN
	main.view.yaw = yaw
	main.view.pitch = -up
	await step(3)
	if runs:
		key(KEY_W)
		key(KEY_SHIFT, not aims)
		await step(8)
	if aims:
		button(MOUSE_BUTTON_RIGHT)
		await step(14)
	if leaps:
		tap(KEY_SPACE)
		await step(rng.randi_range(2, 14))
	main.view.yaw = yaw
	main.view.pitch = -up
	click()
	var from := Vector3.INF
	var t := 0.0
	var flew := 0.0
	while _own().is_empty() and t < 9.0:
		await step()
		t += F
		if from == Vector3.INF and not Fight._arrows.is_empty():
			from = Fight._arrows[-1].start
			flew = t
		if Play.in_hand() == it and from != Vector3.INF and Fight._arrows.is_empty(): break
	if aims: button(MOUSE_BUTTON_RIGHT, false)
	if runs:
		key(KEY_W, false)
		key(KEY_SHIFT, false)
	worst.n += 1
	var where := "%s at %s from %.1f, %.1f yaw %.2f up %.2f%s%s%s" % [it, what, x, z, yaw, up, "" if aims else " unaimed", " running" if runs else "", " leaping" if leaps else ""]
	if from == Vector3.INF and not _own().is_empty(): from = a.p + Vector3(0, 1.4, 0)      # in what he stood against, before it was seen in the air
	if from == Vector3.INF:
		say("!! it never left his hand: " + where)
		return
	if _own().is_empty():
		if Play.in_hand() != it: say("!! it is lost: " + where)
		return
	var q: Dictionary = _own()[0]
	var at := Vector3(q.x, q.y, q.z)
	var far := Vector2(at.x - from.x, at.z - from.z).length()
	worst.far = maxf(worst.far, far)
	worst.secs = maxf(worst.secs, t - flew)
	# as far as the hardest throw there is can come from that height, and no farther
	var T: Dictionary = Fight.THROW[Play.hand_kind_of(it)]
	var most: float = T.speed / T.drop * sqrt(T.speed * T.speed + 2.0 * T.drop * maxf(0.0, from.y - at.y)) + 1.0
	if far > most: say("!! it came down %.1f m off: %s" % [far, where])
	# how it is there: from its butt to its head, what of it is in the ground, and what it stands in
	if q.has("turn"):
		var y := Basis.from_euler(Vector3(q.turn[0], q.turn[1], q.turn[2])).y
		var long := _long(it)
		var butt := at + y * long.x
		var tip := at + y * long.y
		var deep := -INF
		var least := INF
		for i in 13:
			var c := butt.lerp(tip, i / 12.0)
			var g := _floor(c)
			deep = maxf(deep, g - c.y)
			least = minf(least, c.y - g)
		var hangs := 0.0 if Flight.holds(at, y) else maxf(0.0, least)
		var middle := butt.lerp(tip, 0.5)
		worst.deep = maxf(worst.deep, deep)
		worst.hangs = maxf(worst.hangs, hangs)
		if deep > 0.45 or _floor(middle) > middle.y + 0.05: say("!! it is %.2f in the ground: %s" % [deep, where])
		if hangs > 0.10: say("!! it hangs %.2f over what is under it: %s" % [hangs, where])
	elif main.args.has("tell"): say("  lies flat, %.1f m off: %s" % [far, where])
	if main.args.has("tell"): say("  %.1f m, %.1f s: %s  %s" % [far, t - flew, where, q])
	# he goes for it
	if Cave.inside():
		var by := false
		for i in 25:
			var c := Vector2(sin(i * 0.785), cos(i * 0.785)) * (0.0 if i == 24 else 0.4 + 0.35 * (i / 8))
			var y := Cave.stands(q.x + c.x, q.z + c.y)
			if Cave._wide_at(q.x + c.x, q.z + c.y) > 0.25 and (q.y - y < 5.0 or q.y < 0.3) and q.y - y > -2.0: by = true      # (0: the black water, he swims there)
		if not by: say("!! he cannot come to it, it is at %.1f, %.1f, %.1f, %.1f from the wall, the floor %.1f: %s" % [q.x, q.y, q.z, Cave._wide_at(q.x, q.z), Cave.stands(q.x, q.z), where])
		return
	await secs(1.2)      # what stands in the air falls down
	if _own().is_empty(): return
	q = _own()[0]
	var got := false
	for r: float in [0.9, 0.3, 1.2]:
		for i in 8:
			if got: break
			var ox: float = q.x + sin(i * PI / 4.0) * r
			var oz: float = q.z + cos(i * PI / 4.0) * r
			if not _stands(ox, oz): continue
			a.place(Vector3(ox, maxf(Build.floor_at(ox, oz, q.y + 0.4), Sea.level(ox, oz) - 1.35), oz), 0.0)
			await step(3)
			got = Play.in_hand() == it or Lying.afloat(a.p) != null      # (in the water E takes it)
	if not got: say("!! he cannot get it back, it is at %.1f, %.1f (%.1f over the ground, coast %.1f, he %s): %s" % [q.x, q.z, q.y - Land.height(q.x, q.z), Land.coast(q.x, q.z), a.p, where])

func _floor(s: Vector3) -> float: return Cave.stands(s.x, s.z) if Cave.inside() else Frost.bed(s.x, s.z) if not Build.parts.is_empty() else Flight.floor_under(s.x, s.z, s.y + 0.15)

var _longs := {}
func _long(it: String) -> Vector2:
	if not _longs.has(it):
		var b: AABB = Data.mesh(Data.items().ITEM[it].model).get_aabb()
		_longs[it] = Vector2(b.position.y, b.end.y)
	return _longs[it]

## Somewhere he could stand.
func _stands(x: float, z: float) -> bool:
	if Land.coast(x, z) < -10.0: return false
	for q in Things.near(x, z): if Vector2(q[0] - x, q[1] - z).length() < q[2] + 0.32 and q[3] > Land.height(x, z) + 0.35: return false
	for q in Things.walls_near(x, z):
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(Vector2(x, z)) < q[4] + 0.32: return false
	return true

func _some(l: Array) -> Array:
	var o := []
	for i in n: if l: o.append(l[rng.randi() % l.size()])
	return o

## At things of a kind: from near and further off, straight at them, beside, over and short of them.
func _at(it: String, l: Array, what: String, tall := 0.4) -> void:
	for g in _some(l):
		for k in 3:
			var off := rng.randf() * TAU
			var d := rng.randf_range(1.2, 14.0) if k else rng.randf_range(0.8, 2.6)
			var x: float = g[0] + sin(off) * d
			var z: float = g[1] + cos(off) * d
			if not _stands(x, z) or Land.coast(x, z) < 0.5: continue
			var aside := rng.randf_range(-1.0, 1.0)
			var yaw := atan2(g[0] - x + cos(off) * aside, g[1] - z - sin(off) * aside)
			var up := atan2(Land.height(g[0], g[1]) + rng.randf_range(0.0, tall) - Land.height(x, z) - 1.7, d + 4.0) if rng.randf() < 0.7 else rng.randf_range(-0.5, 0.25)
			await one(it, x, z, yaw, up, what, rng.randf() < 0.6)

func _flat(it: String) -> void:
	for up: float in [-1.2, -0.7, -0.4, -0.25, -0.15, -0.08, 0.0, 0.05, 0.1, 0.2, 0.35, 0.6, 1.0]:
		for aims: bool in [true, false]: await one(it, 52.0, 52.0, rng.randf() * TAU, up, "the open", aims)

func _loose(k: Callable) -> Array: return Things.grow.filter(func(g): return not g.off and k.call(g) and Land.isles[0].x0 < g.x and g.x < 260.0).map(func(g): return [g.x, g.z])
func _stone(it: String) -> void: await _at(it, _loose(func(g): return g.k in ["loose", "flint"]), "a loose stone")
func _rock(it: String) -> void: await _at(it, _loose(func(g): return g.k in ["rock", "crag"]), "a rock", 1.2)
func _tree(it: String) -> void: await _at(it, _loose(func(g): return g.k == "tree"), "a tree", 2.4)

func _walls(fence: bool) -> Array:
	var o := []
	for w in Data.home().walls: if (w.size() > 7 and bool(w[7])) == fence and w[0] < 260.0 and Land.coast(w[0], w[1]) > 2.0: o.append([(w[0] + w[2]) * 0.5, (w[1] + w[3]) * 0.5])
	return o
func _wall(it: String) -> void: await _at(it, _walls(false), "a wall", 2.4)
func _fence(it: String) -> void: await _at(it, _walls(true), "a fence", 1.0)
func _roof(it: String) -> void:
	for w in _some(_walls(false)):
		var off := rng.randf() * TAU
		var x: float = w[0] + sin(off) * 6.0
		var z: float = w[1] + cos(off) * 6.0
		if _stands(x, z): await one(it, x, z, off + PI, rng.randf_range(0.25, 0.6), "a roof")

func _steep(it: String) -> void:
	var done := 0
	for i in 4000:
		if done >= n * 2: return
		var x := rng.randf_range(-150, 260)
		var z := rng.randf_range(-160, 160)
		if Land.coast(x, z) < 3.0 or not _stands(x, z): continue
		var g := Vector2(Land.height(x + 1.5, z) - Land.height(x - 1.5, z), Land.height(x, z + 1.5) - Land.height(x, z - 1.5)) / 3.0
		if g.length() < 0.30: continue
		done += 1
		await one(it, x, z, atan2(g.x, g.y) + (0.0 if done % 2 else PI) + rng.randf_range(-0.6, 0.6), rng.randf_range(-0.5, 0.2), "steep ground")

func _water(it: String) -> void:
	var done := 0
	for i in 4000:
		if done >= n: return
		var x := rng.randf_range(-150, 260)
		var z := rng.randf_range(-160, 160)
		var c := Land.coast(x, z)
		if c < 0.5 or c > 4.0 or not _stands(x, z): continue
		done += 1
		var to := 0.0
		var least := 1e9
		for j in 16:
			var a := j * TAU / 16
			var d := Land.coast(x + sin(a) * 8.0, z + cos(a) * 8.0)
			if d < least:
				least = d
				to = a
		await one(it, x, z, to, rng.randf_range(-0.4, 0.3), "the sea", done % 2 == 0)

func _close(it: String) -> void:
	for g in _some(_loose(func(g): return g.k in ["rock", "crag", "tree"]) + _walls(false)):
		for i in 24:
			var a := rng.randf() * TAU
			var d := 0.5 + i * 0.12
			if not _stands(g[0] + sin(a) * d, g[1] + cos(a) * d): continue
			await one(it, g[0] + sin(a) * d, g[1] + cos(a) * d, a + PI, rng.randf_range(-0.6, 0.4), "what he stands against", i % 2 == 0)
			break

func _up(it: String) -> void:
	for up: float in [1.05, 0.9, 0.8, -1.45, -1.3]:
		for aims: bool in [true, false]: await one(it, 52.0 + rng.randf() * 6.0, 52.0, rng.randf() * TAU, up, "the sky" if up > 0.0 else "his feet", aims)

func _run_free(it: String, leaps: bool) -> void:
	for g in _some(_loose(func(g): return g.k in ["loose", "flint", "rock", "tree"])):
		var a := rng.randf() * TAU
		var d := rng.randf_range(6.0, 14.0)
		if _stands(g[0] + sin(a) * d, g[1] + cos(a) * d) and Land.coast(g[0] + sin(a) * d, g[1] + cos(a) * d) > 1.0: await one(it, g[0] + sin(a) * d, g[1] + cos(a) * d, a + PI, rng.randf_range(-0.3, 0.15), "something", rng.randf() < 0.5, true, leaps)
func _runs(it: String) -> void: await _run_free(it, false)
func _leap(it: String) -> void: await _run_free(it, true)

## A small house of the player's own: its walls from outside and from inside, its roof, and what flies over it.
func _built(it: String) -> void:
	var X := -24.0
	var Z := 36.0
	var stand := 0
	for q: Array in House.small(X, Z): if Build.place(q[0], q[1], q[2], q[3], q[4]) != null: stand += 1
	want(stand > 35, "the house stands (%d pieces of it)" % stand)
	for i in n * 3:
		var inside := i % 4 == 0
		var off := rng.randf() * TAU
		var d := rng.randf_range(3.6, 11.0)
		var x := X + (rng.randf_range(-0.7, 0.7) if inside else sin(off) * d)
		var z := Z + (rng.randf_range(-0.7, 0.7) if inside else cos(off) * d)
		await one(it, x, z, off + (0.0 if inside else PI) + rng.randf_range(-0.2, 0.2), rng.randf_range(-0.5, 0.6), "a house of his own" + (" from within" if inside else ""), rng.randf() < 0.6)
	Build.clear()

## Down in the mountain: in its halls and its cracks, and over the abyss.
func _cave(it: String) -> void:
	var a: Hero = main.hero
	if not Cave.inside():
		var m: Dictionary = Cave.MOUTH
		a.place(Vector3(m.out.x, Land.height(m.out.x, m.out.z), m.out.z), 0.0)
		await step(10)
		Cave.enter()
		for i in 400:
			if Cave.inside() and UI.fading == null: break
			await step()
	want(Cave.inside(), "he is in the cave")
	var W := Cave.path()
	for i in n * 4:
		for b: Foe in Beasts.list.duplicate(): if b.alive and b.k == "wolf": Beasts.gone(b)
		Cave.it.wolves = []
		var w: Dictionary = W[rng.randi() % W.size()]
		var x: float = w.x + rng.randf_range(-1.0, 1.0)
		var z: float = w.z + rng.randf_range(-1.0, 1.0)
		if not Cave._firm(x, z): continue
		a.place(Vector3(x, Cave.stands(x, z), z), 0.0)
		await one(it, x, z, rng.randf() * TAU, rng.randf_range(-0.6, 0.5), "the cave", rng.randf() < 0.6)
	Cave.leave(true)
	for i in 200:
		if not Cave.inside() and UI.fading == null: break
		await step()

## At beasts and men, whose shields are up or not: it falls beside them.
func _beasts(it: String) -> void:
	for i in n * 2:
		var kind: String = ["boar", "deer", "wolf", "axeman"][i % 4]
		var d := rng.randf_range(1.6, 16.0)
		var yaw := rng.randf() * TAU
		var x := 52.0
		var z := 52.0
		Fight.let_go()
		for b: Foe in Beasts.list.duplicate(): if b.alive: Beasts.gone(b)
		var bx := x + sin(yaw) * d
		var bz := z + cos(yaw) * d
		var b := Arena.put(kind, bx, bz)
		b.dummy = true
		b.st = "rest"
		b.t = 99.0
		b.yaw = yaw + PI
		b.hp = 9999.0
		if kind == "axeman" and i % 8 == 3:
			b.up = 9.0
			b.st = "close"
		await one(it, x, z, yaw, atan2(Land.height(bx, bz) + 0.7 - Land.height(x, z) - 1.7, d + 3.0), "a %s%s" % [kind, " behind his shield" if b.up > 0.0 else ""], i % 3 != 0)
	for b: Foe in Beasts.list.duplicate(): if b.alive: Beasts.gone(b)

## Sheets of pictures seen from the side, at a stone, a tree and the ground (only=look, with a picture size: W=1600 H=900).
func _look(it: String) -> void:
	var a: Hero = main.hero
	for w: Array in [["a rock", _loose(func(g): return g.k in ["rock", "crag"])], ["a loose stone", _loose(func(g): return g.k in ["loose", "flint"])], ["a tree", _loose(func(g): return g.k == "tree")]]:
		for g in w[1]:
			var x: float = g[0]
			var z: float = g[1] + 6.0
			if not _stands(x, z) or not _stands(x, z - 2.5) or Land.coast(x, z) < 6.0 or absf(Land.height(x, z) - Land.height(g[0], g[1])) > 0.4: continue
			if not range(1, 8).all(func(i): return _stands(x + i, z - 3.0)): continue
			Fight.let_go()
			Play.S.lying = []
			Lying.start()
			Play.S.slots[0] = {"it": it, "n": 1}
			Play.S.hand = 0
			Play.wear()
			a.place(Vector3(x, Land.height(x, z), z), PI)
			main.view.yaw = PI
			main.view.pitch = 0.2
			button(MOUSE_BUTTON_RIGHT)
			await step(30)
			var aim := Vector3(g[0], Land.height(g[0], g[1]) + (0.12 if w[0] == "a loose stone" else 0.4), g[1])
			var best := INF
			var at := Vector2(PI, 0.2)
			for i in 400:      # the mark laid on it as a player lays it
				main.view.yaw = PI + (i % 20 - 10) * 0.012
				main.view.pitch = 0.02 + (i / 20) * 0.02
				main.step(0.0)
				var d := Flight.mark(a).distance_to(aim)
				if d < best:
					best = d
					at = Vector2(main.view.yaw, main.view.pitch)
			main.view.yaw = at.x
			main.view.pitch = at.y
			await step(3)
			say("  the mark is %.2f m from the middle of %s" % [Flight.mark(a).distance_to(aim), w[0]])
			click()
			var sheet := Image.create_empty(5 * 640, 3 * 400, false, Image.FORMAT_RGB8)
			for i in 15:
				await step(2 if i else 8)
				main.free_eye = true
				main.cam.global_position = Vector3(x + 6.5, Land.height(x, z) + 2.0, z - 4.0)
				main.cam.look_at(Vector3(x, Land.height(x, z) + 0.6, z - 4.0))
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var m := get_viewport().get_texture().get_image()
				m.convert(Image.FORMAT_RGB8)
				m.resize(711, 400, Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(m, Rect2i(35, 0, 640, 400), Vector2i(i % 5 * 640, i / 5 * 400))
				main.free_eye = false
			button(MOUSE_BUTTON_RIGHT, false)
			sheet.save_jpg("%s/throw_%s_%s.jpg" % [out, it, w[0].replace(" ", "_")], 0.85)
			break
