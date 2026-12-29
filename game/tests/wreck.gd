extends Bot
## F while he builds: what he looks at reddens with all that would fall with it, and a press takes it down (Robin, 2026-12-29).
##   T=100 sh tools/run.sh ground=build bot=wreck most=80 out=C:/folder [pic=1]

func play() -> void:
	var c := Grounds.spot(0.0, 10.0)
	for r: Array in House.small(c.x, c.z): Build.place(r[0], r[1], r[2], r[3], r[4])
	# and beside it a wall on a wall on a wall, with a floor on the top: the lowest bears them all
	for i in 3: Build.place("wall", c.x + 9.0, Land.height(c.x + 9.0, c.z) + i * House.W, c.z)
	Build.place("floor", c.x + 9.0, Land.height(c.x + 9.0, c.z) + 3 * House.W, c.z + 1.0)
	var all := Build.parts.size()
	say("   %s" % [Build.parts.slice(-4).map(func(p: Build.Piece) -> String: return "%s %.1f,%.1f,%.1f %.0f" % [p.k, p.x - c.x, p.y, p.z - c.z, p.h])])
	want(all > 20, "a small house stands: %d pieces" % all)
	await tp(c.x, c.z + 7.4, c.x, c.z)
	if main.hands.build: tap(KEY_B)
	await secs(0.3)
	want(not main.hands.build, "B puts the mallet away")
	tap(KEY_B)
	await secs(0.3)
	want(main.hands.build and not Builder.wreck, "B: the mallet in his hand")
	tap(KEY_F)
	await secs(0.2)
	want(Builder.wreck and main.hands.build, "F: he takes down")
	# every piece: what is said to fall with it is what falls
	var wrong := 0
	var most := 0
	for i in Build.parts.size():
		var p := Build.parts[i]
		var rows := Build.save()
		var said := Build.hung_on(p).map(func(q: Build.Piece) -> int: return q.id)
		var ids := Build.parts.map(func(q: Build.Piece) -> int: return q.id)
		most = maxi(most, said.size())
		Build.take(p)
		var left := {}
		for q in Build.parts: if not Build.falling(q.id): left[q.id] = 1
		var fell := ids.filter(func(n: int) -> bool: return n != p.id and not left.has(n))
		fell.sort()
		said.sort()
		if fell != said:
			wrong += 1
			if wrong < 5: say("   %s: %d said, %d fell" % [p.k, said.size(), fell.size()])
		Build.clear()
		Build.load_saved(rows)
		await step()
	want(wrong == 0 and most >= 3, "what is said to fall is what falls, for every piece; the most with one: %d" % most)
	want(Build.parts.size() == all, "and the house stands again: %d" % Build.parts.size())
	# by his hands: a wall at the front
	var wall: Build.Piece
	for p in Build.parts: if p.k == "window" and absf(p.z - c.z - 3.0) < 0.5: wall = p
	if wall == null: say("   %s" % [Build.parts.map(func(p: Build.Piece) -> String: return "%s %.1f,%.1f" % [p.k, p.x - c.x, p.z - c.z])])
	await see(wall.at + Vector3(0, 1.2, 0))
	await secs(0.3)
	want(Builder._eyed == wall, "he looks at the wall with the window: %s; said: %s; back: %s" % [Builder._eyed.k if Builder._eyed else "nothing", Builder.goes(), Builder.back()])
	if main.args.has("pic"): await pic("wreck")
	var due := 1 + Builder.with.size()
	click()
	await secs(1.2)
	want(Build.parts.size() == all - due, "a press, and %d of %d are gone" % [all - Build.parts.size(), due])
	if main.args.has("pic"): await pic("wrecked")
	tap(KEY_Z)
	await secs(0.3)
	want(Build.parts.size() == all and Builder.wreck, "Z: it stands again (%d of %d)" % [Build.parts.size(), all])
	# nothing under the eye: nothing goes
	await see(h().p + Vector3(0, 30, 3))
	await secs(0.2)
	click()
	await secs(0.3)
	want(Build.parts.size() == all, "a press at the sky takes nothing")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE, false)
	await secs(0.2)
	want(not Builder.wreck and main.hands.build and UI.is_open() == "", "Esc: he builds again")
	tap(KEY_F)
	await secs(0.1)
	Builder.choose("wall")
	want(not Builder.wreck, "a piece chosen: he builds")
	tap(KEY_F)
	await secs(0.1)
	tap(KEY_B)
	await secs(0.3)
	want(not main.hands.build and not Builder.wreck and not Builder.on, "B: he puts the mallet away")
	want(not Build.it.ghost.gone.any(func(m: MeshInstance3D) -> bool: return m.visible), "and nothing is red any more")

func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var w: Vector3 = (to - main.cam.global_position).normalized()
		var d: Vector3 = -main.cam.global_basis.z
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)
