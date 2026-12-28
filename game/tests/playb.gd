extends Bot
## Building played with the mouse and the keys:   sh tools/run.sh bot=playb only=arnor | house | row | paint | feel   out=C:/folder
## arnor: the five gaps and the five and twenty places on the rafters; house: one of his own from the first floor to the ridge; row: the button held along walls and fences;
## paint: a trodden path, gravel, moss and grass again, and all of it back from the save; feel: how long everything takes in real time beside six hundred pieces.

func play() -> void:
	var only: String = main.args.get("only", "")
	for part in ["arnor", "house", "row", "paint", "feel"]:
		if only != "" and only != part: continue
		say("== " + part)
		_begin()
		await call("_" + part)
		if main.hands.build: tap(KEY_B)
		await step(4)

func _begin() -> void:
	Build.clear()
	Play.S.day.t = 10.0
	for i in Play.SLOTS: Play.S.slots[i] = null
	for i in 8: Play.S.slots[i] = {"it": ["wood", "stone", "fiber"][i % 3], "n": 999}

## The eye is brought to look straight at a point.
func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var c: Vector3 = main.cam.global_position
		var d: Vector3 = -main.cam.global_basis.z
		var w := (to - c).normalized()
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)      # as far as the mouse lets him, no further
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func here(to: Vector3, r := 0.15) -> bool:
	return Builder.ghost != null and Builder.ghost.at().distance_to(to) < r

func told() -> String:
	var g := Builder.ghost
	return "%s at %s held %s %s: %s" % [g.k, g.at(), g.held, Builder.state, Builder.why] if g else "nothing"

func _arnor() -> void:
	Play.S.q = "house"
	Play.S.seen.erase("bench")
	var wood := Play.count("wood")
	await secs(0.5)
	await idle()   # he gets to his feet first
	for m: Dictionary in Houses.mends:
		if m.on: continue
		await tp(m.x + m.out[0] * 2.0, m.z + m.out[1] * 2.0, m.x, m.z)
		if not await use("Mend the wall"):
			say("!! no prompt at gap %d but %s" % [m.i, label()])
			main.building(true, "wall")
		await see(Vector3(m.x, m.y + 1.3, m.z))
		if m.i == 0: await pic("gap")
		if Builder.ghost == null or Builder.ghost.gap == null: say("!! gap %d: the ghost is %s" % [m.i, told()])
		click()
		await step(10)
		if not m.on: say("!! gap %d not mended" % m.i)
	say("walls %d, now in hand: %s, still building %s" % [Play.S.mend.size(), Builder.k, main.hands.build])
	var n := 0
	for r in 40:
		var L: Array = Build.lacks()
		if L.is_empty(): break
		if L.any(func(f): return f.k == "roof"): L = L.filter(func(f): return f.k == "roof")
		L.sort_custom(func(a, b): return a.s < b.s if a.s != b.s else a.y < b.y if absf(a.y - b.y) > 0.01 else a.z < b.z)
		var f: Dictionary = L[0]
		var side: float = f.s if f.s else 1.0
		if absf(h().p.x - side * 8.5) > 1.0 or absf(h().p.z - f.z) > 1.5: await tp(side * 8.5, f.z + (n % 3 - 1) * 0.8, f.x, f.z)
		if not main.hands.build: main.building(true, f.k)
		await see(Vector3(f.x + side * 0.2, f.y + (1.0 if f.k == "roof" else 0.0), f.z))
		if n == 3: await pic("rafters")
		var left := Build.lacks().size()
		if not here(Vector3(f.x, f.y, f.z)): say("!! %s at %.1f %.1f %.1f: the ghost is %s" % [f.k, f.x, f.y, f.z, told()])
		click()
		await step(8)
		if Build.lacks().size() == left: say("!! not laid: " + told())
		n += 1
		if n == 12: await pic("half")
	want(Play.mended_all(), "the house is whole after %d pieces, %d wood; building ended by itself: %s" % [n, wood - Play.count("wood"), not main.hands.build])
	await tp(-9, 33, 0, 24)
	await pic("whole", {"dist": 7.0, "pitch": 0.0})
	# his roof is his once he has thanked for it
	Play.S.q = "meat"
	Play.S.seen.bench = 1
	main.building(true, "roof")
	await tp(-8.5, 24, 0, 24)
	await see(Vector3(-3, 8, 24))
	var had := Build.parts.size()
	click(MOUSE_BUTTON_MIDDLE)
	await step(3)
	want(Build.parts.size() == had, "his roof stays")

func _house() -> void:
	Play.S.q = "meat"
	Play.S.seen.erase("bench")
	var X := -24.0
	var Z := 38.0
	await tp(X, Z + 6, X, Z)
	tap(KEY_B)
	await step(4)
	want(main.hands.build and Builder.k == "bench", "B takes up the mallet, and the bench is what he can build: %s" % Builder.k)
	want(not Builder.may("floor") and Builder.may("bed"), "before the bench only what makes a place to sit")
	await see(Vector3(X + 4, Land.height(X + 4, Z + 2), Z + 2))
	await pic("bench")
	click()
	await step(8)
	want(Play.S.seen.has("bench") and Build.parts.size() == 1, "the bench stands: " + told())
	Builder.choose("floor")
	await see(Vector3(X, Land.height(X, Z), Z))
	click()
	await step(8)
	if not want(Build.parts.size() == 2, "the first floor"): return
	var p := Build.parts[1]
	var A := func(x: float, y: float, z: float) -> Vector3: return p.X * Vector3(x, y, z)
	const W := 2.8
	var from := [Vector2.ZERO]
	var put := func(k: String, look_at: Vector3, ex: Vector3):
		Builder.choose(k)
		await see(look_at)
		var n := Build.parts.size()
		if not here(ex): say("!! %s: meant %s, the ghost is %s" % [k, p.inv * ex, told()])
		click()
		await step(7)
		if Build.parts.size() == n: say("!! %s not laid: %s" % [k, told()])
	var stand := func(x: float, z: float):
		var q: Vector3 = A.call(x, 0, z)
		await tp(q.x, q.z, p.x, p.z)
	await stand.call(0.5, 5.0)
	for q in [[2, 0], [0, -2], [2, -2]]: await put.call("floor", A.call(q[0], -0.05, q[1]), A.call(q[0], 0, q[1]))
	await put.call("wall", A.call(0, 0, -2.95), A.call(0, 0, -3))
	await put.call("wall", A.call(2, 1.4, -3), A.call(2, 0, -3))
	await put.call("wall", A.call(-.95, 0, -2), A.call(-1, 0, -2))
	await put.call("window", A.call(-1, .5, 0), A.call(-1, 0, 0))
	await put.call("wall", A.call(3, 1, -2), A.call(3, 0, -2))
	await put.call("wall", A.call(3, .4, 0), A.call(3, 0, 0))
	await pic("walls")
	await put.call("door", A.call(0, .02, .95), A.call(0, 0, 1))
	await put.call("wall", A.call(2, .8, 1), A.call(2, 0, 1))
	await stand.call(1, 8)
	await put.call("gable", A.call(.2, W + .4, 1), A.call(0, W, 1))
	await put.call("gable", A.call(1.8, W + .4, 1), A.call(2, W, 1))
	await stand.call(-6, 0)
	await put.call("roof", A.call(-1, W + .1, 0), A.call(0, W, 0))
	await put.call("roof", A.call(-1, W + .2, -2), A.call(0, W, -2))
	await stand.call(8, 0)
	await put.call("roof", A.call(3, W + .1, 0), A.call(2, W, 0))
	await pic("roof")
	await put.call("roof", A.call(2, W + 1, -2), A.call(2, W, -2))
	await put.call("ridge", A.call(1, W + 2, 0), A.call(1, W + 2, 0))
	await put.call("ridge", A.call(1, W + 2, -2), A.call(1, W + 2, -2))
	await stand.call(0, -9)
	await put.call("gable", A.call(.2, W + .4, -3), A.call(0, W, -3))
	await put.call("gable", A.call(1.8, W + .4, -3), A.call(2, W, -3))
	# in through the door, and what belongs in the house
	tap(KEY_B)
	await stand.call(0, 2.6)
	look(p.x, p.z)
	want(await use("Open"), "the door opens")
	await secs(1.0)
	var inside: Vector3 = A.call(0.2, 0, -0.6)
	await go(inside.x, inside.z, 0.5, 6.0)
	var l: Vector3 = p.inv * h().p
	want(l.z < 0.6 and l.z > -2.8 and h().p.y > p.y - 0.02, "he has gone in, and stands on the floor (%.1f %.1f, %.2f over it)" % [l.x, l.z, h().p.y - p.y])
	tap(KEY_B)
	main.view.want = 2.4
	Builder.choose("bed")
	await see(A.call(2.3, 0, -2.0))
	await pic("bed")
	want(Builder.state == "good", "a bed beside the wall: " + told())
	click()
	await step(8)
	Builder.choose("chest")
	await see(A.call(-0.6, 0, -2.6))
	click()
	await step(8)
	say("in the house: %s" % [Build.parts.slice(-2).map(func(q): return "%s %s h %d" % [q.k, p.inv * q.at, q.h])])
	await pic("inside", {"pitch": 0.1})
	tap(KEY_B)
	main.view.want = 5.6
	want(h().floor_at(h().p.x, h().p.z) > p.y - 0.05, "the floor bears him")
	# Z takes back the last, all of its price with it
	var wood := Play.count("wood")
	var n := Build.parts.size()
	tap(KEY_B)
	await step(2)
	tap(KEY_Z)
	await step(2)
	want(Build.parts.size() == n - 1 and Play.count("wood") > wood, "Z takes back the last")
	# with a full bag it stays, and is still the last when there is room again
	var free_: Array = range(Play.S.slots.size()).filter(func(i): return Play.S.slots[i] == null)
	for i in free_: Play.S.slots[i] = {"it": "stone", "n": 999}
	n = Build.parts.size()
	var last: Variant = Build.parts[-1]
	tap(KEY_Z)
	await step(2)
	want(Build.parts.size() == n, "with a full bag it stays where it is")
	for i in free_: Play.S.slots[i] = null
	tap(KEY_Z)
	await step(2)
	want(Build.parts.size() == n - 1 and not last in Build.parts, "and Z takes that one when there is room")
	# nothing holds a floor in the air, and he is told so
	Builder.choose("floor")
	await stand.call(0, 9)
	await see(A.call(-9, 6, 6))
	click()
	await secs(0.4)
	say("in the air: " + told())
	# a wall from under the roof
	await stand.call(8, 0)
	n = Build.parts.size()
	for z in [0, -2]:
		await see(A.call(3, 1.6, z))
		click(MOUSE_BUTTON_MIDDLE)
		await step(3)
	say("two walls taken away: %d pieces gone in all" % (n - Build.parts.size()))
	await pic("less")
	tap(KEY_B)
	await stand.call(-5, 7)
	look(p.x + 1, p.z - 1)
	await pic("house", {"dist": 7.0, "pitch": 0.1})

## The button held: a row of walls and one of fences, laid as he turns his head.
func _row() -> void:
	Play.S.seen.bench = 1
	Play.S.q = "meat"
	var X := -24.0
	var Z := 38.0
	for i in 5: Build.place("floor", X + i * 2, Land.height(X, Z) + 0.5, Z)
	if Build.parts.size() < 5:
		for i in 5: Build.place("found", X + i * 2, Land.height(X + i * 2, Z) + 0.1, Z)
	var y := Build.parts[0].y
	await tp(X + 4, Z + 6, X, Z)
	tap(KEY_B)
	Builder.choose("wall")
	await see(Vector3(X, y + 0.8, Z - 1))
	var n := Build.parts.size()
	button(MOUSE_BUTTON_LEFT)
	for i in 50:
		var c: Vector3 = main.cam.global_position
		var w := (Vector3(X + i * 0.17, y + 0.8, Z - 1) - c).normalized()
		main.view.yaw = atan2(w.x, w.z)
		await step()
	button(MOUSE_BUTTON_LEFT, false)
	var walls := Build.parts.slice(n)
	want(walls.size() >= 4 and walls.all(func(q): return absf(q.z - Z + 1) < 0.1), "a row of walls by one press: %d" % walls.size())
	await pic("row")
	Builder.choose("fence")
	Z = 22.0
	await tp(X + 4, Z + 14, X, Z + 8)
	n = Build.parts.size()
	await see(Vector3(X, Land.height(X, Z + 8) + 0.3, Z + 8))
	button(MOUSE_BUTTON_LEFT)
	for i in 70:
		var x := X + i * 0.16
		var z := Z + 8 + sin(i * 0.06) * 2.0
		var c: Vector3 = main.cam.global_position
		var w := (Vector3(x, Land.height(x, z) + 0.3, z) - c).normalized()
		main.view.yaw = atan2(w.x, w.z)
		main.view.pitch = -asin(w.y)
		await step()
	button(MOUSE_BUTTON_LEFT, false)
	await step(6)
	want(Build.parts.size() - n >= 4, "a fence that follows his look: %d" % (Build.parts.size() - n))
	await pic("fence")

## The brush: ways across the green, one of each kind, and grass over a part of them again.
func _paint() -> void:
	Play.S.seen.bench = 1
	Play.S.q = "meat"
	Land.paint_back([])
	var X := -24.0
	var Z := 34.0
	await tp(X, Z + 7, X, Z)
	tap(KEY_B)
	var pull := func(kind: String, from: Vector2, to: Vector2, wave := 0.0):
		Builder.choose(kind)
		var w := func(t: float) -> Vector3:
			var q := from.lerp(to, t) + Vector2(0, sin(t * 6.0) * wave)
			return Vector3(q.x, Land.height(q.x, q.y), q.y)
		await see(w.call(0.0))
		button(MOUSE_BUTTON_LEFT)
		for i in 61:
			var d: Vector3 = (w.call(i / 60.0) - main.cam.global_position).normalized()
			main.view.yaw = atan2(d.x, d.z)
			main.view.pitch = -asin(d.y)
			# the eye goes round him: what matters is the point the brush is on
			await step()
			var got = Builder.sight
			if i == 60 and got == null: say("!! no ground under the brush")
		button(MOUSE_BUTTON_LEFT, false)
		await step(3)
	await pull.call("earth", Vector2(X - 5, Z + 1), Vector2(X + 6, Z + 2), 0.7)
	await pic("paint0")
	await tp(X, Z + 3, X, Z)
	await pull.call("gravel", Vector2(X - 5, Z - 3), Vector2(X + 6, Z - 2), 0.7)
	await tp(X, Z + 8, X, Z)
	await pull.call("moss", Vector2(X - 4, Z + 4), Vector2(X + 4, Z + 4))
	await secs(0.5)
	await pic("paint1", {"dist": 9.0, "pitch": 0.5})
	var n := {}
	for i in 60:
		for j in 44:
			var k := Land.kind_at(X - 8 + i * 0.3, Z - 6 + j * 0.3)
			n[k] = n.get(k, 0) + 1
	want(n.get("earth", 0) > 40 and n.get("gravel", 0) > 40, "a trodden way and one of gravel lie there: %s" % [n])
	var kept := Paint.save()
	say("in the save: %d letters" % str(kept).length())
	await pull.call("grass", Vector2(X, Z + 2), Vector2(X + 6, Z + 2), 0.7)
	await secs(0.5)
	await pic("paint2", {"dist": 9.0, "pitch": 0.5})
	want(Land.kind_at(X + 4, Z + 2) != "earth", "grass again")
	Paint.load_saved(kept)
	var m := {}
	for i in 60:
		for j in 44:
			var k := Land.kind_at(X - 8 + i * 0.3, Z - 6 + j * 0.3)
			m[k] = m.get(k, 0) + 1
	want(m == n, "all of it back from the save")
	Builder.choose("earth")
	var r: float = Paint.size.r
	button(MOUSE_BUTTON_WHEEL_UP)
	button(MOUSE_BUTTON_WHEEL_UP, false)
	want(Paint.size.r > r, "the wheel makes it wider: %.2f to %.2f" % [r, Paint.size.r])
	Land.paint_back([])

## In real time, frame by frame: the worst frame of each thing he does beside six hundred pieces.
func _feel() -> void:
	Play.S.seen.bench = 1
	Play.S.q = "meat"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for q: Array in House.great(-24, 36): Build.place(q[0], q[1], q[2], q[3], q[4])
	for p in Build.parts: p.pop = 1.0
	await tp(-24, 36, -24, 20)
	main.by_hand = false
	for i in 90: await get_tree().process_frame
	var watch := func(what: String, secs_: float, each: Callable):
		var t := Time.get_ticks_usec()
		var end := t + int(secs_ * 1e6)
		var worst := 0.0
		var n := 0
		while t < end:
			each.call(n)
			await get_tree().process_frame
			var u := Time.get_ticks_usec()
			worst = maxf(worst, (u - t) / 1000.0)
			n += 1
			t = u
		say("%-32s %4.0f a second, worst frame %.1f ms" % [what, n / secs_, worst])
	await watch.call("stands", 1.5, func(_i): pass)
	await watch.call("looks round", 1.5, func(_i): main.view.yaw += 0.01)
	await watch.call("takes up the mallet", 0.6, func(i): if i == 0: tap(KEY_B))
	for k in ["wall", "roof", "post", "bed"]:
		Builder.choose(k)
		main.view.pitch = 0.2 if k in ["wall", "bed", "post"] else -0.3
		await watch.call("looks round with a " + k, 1.5, func(_i): main.view.yaw += 0.01)
		var n := Build.parts.size()
		await watch.call("lays them as he turns", 2.0, func(i):
			main.view.yaw += 0.012
			if i % 25 == 10: click())
		say("     laid %d" % (Build.parts.size() - n))
	var n := Build.parts.size()
	await watch.call("takes walls away", 2.0, func(i):
		main.view.yaw += 0.012
		if i % 25 == 10: click(MOUSE_BUTTON_MIDDLE))
	say("     gone %d" % (n - Build.parts.size()))
	main.by_hand = true
