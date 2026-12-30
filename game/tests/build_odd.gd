extends Bot
## Building in an ordinary game, the odd ways: a floor on a boulder kept in the save and gone with the boulder; Q and Z while the bag is open, while he runs, in the water; a door from both sides.
##   T=170 sh tools/run.sh bot=build_odd most=150 [out=C:/folder]

static var leg := 0
static var stone: Variant
static var stood := []

func play() -> void:
	leg += 1
	if leg == 2:
		await _after()
		return
	Play.trial = true
	Play.chapter_one()
	Play.S.seen.builds = 1
	await step(5)
	await idle(8.0)
	Play.S.day.t = 11.0
	for b in Beasts.list: b.held = true
	Play.give("wood", 90, true)
	Play.S.seen["builds"] = 1
	var L := Gather.by_id.values().filter(func(g): return g.k == "boulder" and _fair(g))
	L.sort_custom(func(a, b): return a.size < b.size)
	# one that stands clear of the ground on every side of the floor to come, or a corner of it would rest there
	L = L.filter(func(g): return range(8).all(func(i): return Bed.top(g.x, g.z) - Land.height(g.x + sin(i * PI / 4.0) * 1.5, g.z + cos(i * PI / 4.0) * 1.5) > 0.7))
	var g: Dictionary = L[L.size() / 2]
	stone = g.id
	await tp(g.x + g.r + 2.2, g.z, g.x, g.z)
	main.building(true, "floor")
	want(main.hands.build, "the mallet in his hand")
	var top := Bed.top(g.x, g.z)
	var was: int = Play.count("wood")
	await see(Vector3(g.x, top, g.z))
	await pic("odd_ghost")
	click()
	await step(8)
	if not want(Build.parts.size() > 0, "a floor on a boulder %.1f m wide: %s" % [g.size, Builder.why]): return
	var p: Build.Piece = Build.parts[-1]
	want(p.y > top - 0.15 and p.y < top + 0.3, "it lies on it: %.2f over its top" % (p.y - top))
	want(Play.count("wood") == was - 2, "and has cost two wood")
	await pic("odd_laid")
	# the bag open: the keys are the bag's
	Builder.choose("wall")
	await see(p.at + Vector3(0, 0.1, 0))
	UI.open("bag")
	await step(3)
	var n := Build.parts.size()
	tap(KEY_Q)
	tap(KEY_Z)
	await step(3)
	want(Points.pick < 0 and Build.parts.size() == n, "with the bag open Q and Z do nothing to what he builds (%d of %d)" % [Build.parts.size(), n])
	UI.shut()
	await step(3)
	# running: Q is the piece's, he does not dodge
	main.hands.k.s = 1.0
	await secs(0.4)
	var a: Vector3 = h().p
	tap(KEY_Q)
	await secs(0.25)
	main.hands.k.s = 0.0
	want(a.distance_to(h().p) < 1.5 and a.distance_to(h().p) > 0.6, "Q while he runs is no dodge: %.2f m in a quarter second" % a.distance_to(h().p))
	want(Points.pick >= 0, "but takes the piece by a point")
	tap(KEY_R)
	await step(3)
	want(Points.pick < 0, "and R lets it go")
	await _door(g)
	stood = Build.save()
	main.building(false)
	Play.save()
	main.load_game(Play.slot)

func _door(g: Dictionary) -> void:
	var at := Vector2(g.x + 9.0, g.z + 9.0)
	for i in 60:
		var r := 8.0 + i * 0.5
		var q := Vector2(g.x + sin(i * 2.4) * r, g.z + cos(i * 2.4) * r)
		if main.clear(q.x, q.y) and main.clear(q.x, q.y + 2.0) and main.clear(q.x, q.y - 2.0) and Bed.top(q.x, q.y) < Land.height(q.x, q.y) and Land.height(q.x, q.y) > 0.6: at = q; break
	var d := Build.place("door", at.x, Land.height(at.x, at.y), at.y, 0.0)
	for side: float in [1.0, -1.0]:
		main.building(false)
		await tp(at.x, at.y + side * 1.5, at.x, at.y)
		await step(6)
		var words := label()
		tap(KEY_E)
		await secs(0.6)
		want(d.open != 0, "the door opens from the %s side (%s)" % ["south" if side > 0.0 else "north", words])
		main.hands.k.w = 1.0
		await secs(1.0)
		main.hands.k.w = 0.0
		want((h().p.z - at.y) * side < -0.5, "and he goes through: %.2f" % ((h().p.z - at.y) * side))
		await tp(at.x, at.y - side * 1.5, at.x, at.y)
		await step(6)
		tap(KEY_E)
		await secs(0.6)
		want(d.open == 0, "and shuts it behind him")
	main.building(true, "wall")
	await step(4)

func _after() -> void:
	await step(10)
	var now := Build.save()
	want(now.size() == stood.size() and str(now) == str(stood), "after a save and a load everything stands as it stood: %d of %d" % [now.size(), stood.size()])
	var g: Dictionary = Gather.by_id[stone]
	var on := Build.parts.filter(func(p): return not p.rock.is_empty())
	want(on.size() >= 1, "and the floor knows its boulder")
	await tp(g.x + g.r + 3.0, g.z, g.x, g.z)
	var n := Build.parts.size()
	for p: Build.Piece in on: say("it stands on %s, %.2f to %.2f over the ground at its corners" % [p.rock, range(4).map(func(i): return (p.X * p.K.s[i]).y - Land.height((p.X * p.K.s[i]).x, (p.X * p.K.s[i]).z)).min(), range(4).map(func(i): return (p.X * p.K.s[i]).y - Land.height((p.X * p.K.s[i]).x, (p.X * p.K.s[i]).z)).max()])
	Gather.gone(g)
	await secs(2.5)
	want(Build.parts.size() == n - on.size(), "the boulder broken, what it alone bore comes down: %d of %d" % [Build.parts.size(), n])
	await pic("odd_fallen")

func _fair(g: Dictionary) -> bool:
	return g.x < 2000.0 and g.size > 1.0 and Land.height(g.x, g.z) > 0.5 and Land.normal(g.x, g.z).y > 0.97 and Houses.room_at(g.x, g.z) == null and Ch1.theirs(g.x, g.z) == "" and Gather.around(g.x, g.z, 5.0).filter(func(o): return o.k in Gather.STONE + ["tree"] and Vector2(o.x - g.x, o.z - g.z).length() < 4.0 + g.r).size() == 1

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
