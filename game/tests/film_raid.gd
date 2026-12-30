extends "res://tests/film.gd"
## The raids of the trailer, on the raids' own ground:  BOT=film_raid sh tools/film/shot.sh village C:/folder ground=raid place=torgnes hour=19.5 crew=8
##   BOT=film_raid sh tools/film/shot.sh castle C:/folder ground=raid place=vesterborg hour=18.5 crew=12
var g: Vector2:
	get: return RaidSite.at

func ship() -> Vector2: return Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z)
func hp() -> Vector2: return Vector2(h().p.x, h().p.z)

func play() -> void:
	seed(int(main.args.get("seed", "7")))
	hud(false)
	await secs(0.5)
	Play.trial = true
	await call("shot_" + str(main.args.get("only", "village")))

func men() -> Array: return Raid.fighters()
func hale() -> void:
	Play.S.hp = Play.max_hp()
	Fight._red = 0.0

## They land and run up the shore with him at their head.
func shot_landing() -> void:
	var s := ship()
	var up := (g - s).normalized()
	Fellow.tell("charge" if main.args.has("charge") else "with")
	await ready_(1.0)
	eye([[0.0, him(-2.6, 1.0, 6.5), him(0.0, 1.3, -1.0), 50.0], [5.0, him(2.2, 1.6, 5.0), him(0.0, 1.3, -1.5), 50.0]])
	begin()
	await run(5.0, goes([s + up * 30.0, s + up * 60.0]))
	over()

## The fight about him, seen from a little way off and low; he strikes at whoever is nearest.
func _fights(long: float, from: Callable) -> void:
	var next := [0.0]
	begin()
	await run(long, func(s: float) -> void:
		hale()
		var L: Array = men().filter(func(m: RaidMen) -> bool: return is_instance_valid(m.b) and m.b.alive)
		if L.is_empty(): return
		L.sort_custom(func(a: RaidMen, b: RaidMen) -> bool: return a.here().distance_to(hp()) < b.here().distance_to(hp()))
		var e: Vector2 = L[0].here() - hp()
		main.view.yaw = lerp_angle(main.view.yaw, atan2(e.x, e.y), 0.15)
		_hold({KEY_W: e.length() > 1.9, KEY_SHIFT: e.length() > 6.0})
		if e.length() < 2.4 and s >= next[0]:
			click()
			next[0] = s + 0.55
		from.call(s))
	over()

## The raid is on in the middle of the place, and some of its roofs burn. Gives back which way they come from.
func _raid_on(much: float) -> Vector2:
	var o: Vector2 = Wits.net.place(Wits.net.near(g.x + float(main.args.get("x", "0")), g.y + float(main.args.get("z", "0")), 12.0))
	var L: Array = men()
	L.sort_custom(func(a: RaidMen, b: RaidMen) -> bool: return a.here().distance_to(o) < b.here().distance_to(o))
	var e: Vector2 = (L[0].here() - o).normalized()
	tp(o.x, o.y, o.x + e.x, o.y + e.y)
	for i in Fellow.crew.size():
		var f: Fellow = Fellow.crew[i]
		var q: Vector2 = Wits.net.place(Wits.net.near(o.x - e.x * (1.5 + i % 3) - e.y * (i - 3.5) * 1.6, o.y - e.y * (1.5 + i % 3) + e.x * (i - 3.5) * 1.6, 6.0))
		f.b.p = Vector3(q.x, Land.height(q.x, q.y), q.y)
	for r: Dictionary in RaidFire.roofs: if Vector2(r.at.x, r.at.z).distance_to(o) < 45.0 and randf() < much:
		for k: Dictionary in r.pieces: if randf() < 0.45: RaidFire.light(r, k)
	for q: RaidMen in L: if not q.tower: q.rouse_him(true)
	Fellow.tell("with")
	for i in 24:
		hale()
		await secs(0.5)
		if men().filter(func(m: RaidMen) -> bool: return m.b.alive and m.here().distance_to(hp()) < 5.5).size() >= 2 and i > 5: break
	return e

func shot_village() -> void:
	var e := await _raid_on(0.75)
	Fellow.tell("charge")
	print("near him ", men().map(func(m: RaidMen) -> int: return int(m.here().distance_to(hp()))))
	var y: float = h().p.y
	var c := func(right: float, up: float, ahead: float) -> Callable:
		return func() -> Vector3: return Vector3(_soft.x, y + up, _soft.y) + Vector3(e.x, 0, e.y) * ahead + Vector3(-e.y, 0, e.x) * right
	_soft = hp()
	eye([[0.0, c.call(4.4, 1.2, -2.4), c.call(0.0, 1.35, 0.8), 52.0], [7.0, c.call(3.2, 1.7, -4.2), c.call(0.0, 1.35, 0.8), 52.0]])
	await _fights(7.0, func(_s: float) -> void: _soft = _soft.lerp(hp(), 0.03))

## The whole place in the evening with its roofs on fire and men running between the houses, from as high as a gable.
func shot_burn() -> void:
	var e := await _raid_on(1.0)
	Fellow.tell("charge")
	var o := hp()
	var w := e.rotated(float(main.args.get("turn", "0.0")))
	var side := Vector2(-w.y, w.x)
	var back := float(main.args.get("back", "24"))
	var up := Land.height(o.x, o.y)
	var A := o - w * back - side * 7.0
	var B := o - w * (back - 5.0) + side * 1.0
	eye([[0.0, Vector3(A.x, up + 8.5, A.y), Vector3(o.x, up + 2.2, o.y) + Vector3(w.x, 0, w.y) * 6.0, 52.0], [5.0, Vector3(B.x, up + 6.5, B.y), Vector3(o.x, up + 2.2, o.y) + Vector3(w.x, 0, w.y) * 6.0, 50.0]])
	await _fights(5.0, func(_s: float) -> void: pass)
var _soft := Vector2.ZERO      ## where he is, but slower: the eye goes after him without jerking

## The castle on its height from over the sea, the longship on the sand below it.
func shot_castle() -> void:
	var s := ship()
	var up := (g - s).normalized()
	var side := Vector2(-up.y, up.x)
	print("vesterborg: ship %s, %.0f m from the middle; hooks %d; gates %s" % [s - g, s.distance_to(g), Hook.spots.size(), str(Raid.gates.map(func(q: Dictionary) -> Vector2: return Vector2(q.x, q.z) - g))])
	await ready_(1.0)
	var a := s - up * 34.0 + side * 26.0
	var b := s - up * 12.0 + side * 12.0
	var l := Vector3(g.x, Land.height(g.x, g.y) + 6.0, g.y) - Vector3(side.x, 0, side.y) * 16.0
	eye([[0.0, Vector3(a.x, 6.0, a.y), l, 46.0], [6.0, Vector3(b.x, 10.0, b.y), l + Vector3(side.x, 0, side.y) * 8.0, 44.0]])
	begin()
	await run(6.0, goes([s + up * 30.0]))
	over()

## Up the wall by the rope.
func shot_rope() -> void:
	var best := {}
	for s: Dictionary in Hook.spots:
		if Vector2(s.o.x, s.o.z).distance_to(g) > 110.0 or s.within == null: continue
		if best.is_empty() or Vector2(s.o.x, s.o.z).distance_to(ship()) < Vector2(best.o.x, best.o.z).distance_to(ship()): best = s
	var o := Vector2(best.o.x, best.o.z)
	var u: Vector2 = best.u
	print("beam at ", o - g, " out ", u, " foot ", best.foot, " top ", best.o.y)
	if not Hook.has(): Play.give("hookRope", 1)
	Fellow.tell("hold")
	tp(o.x - u.x * 4.0, o.y - u.y * 4.0, o.x, o.y)
	await ready_(1.0)
	var side := Vector2(-u.y, u.x)
	var a := o - u * 7.0 + side * 6.0
	var b := o - u * 3.0 + side * 4.0
	eye([[0.0, Vector3(a.x, Land.height(a.x, a.y) + 1.2, a.y), him(0.0, 1.6, 0.0), 54.0], [7.0, Vector3(b.x, best.o.y + 1.2, b.y), him(0.0, 1.2, 0.0), 54.0]])
	begin()
	Hook.throw(best)
	await run(7.0, func(_s: float) -> void: _hold({KEY_W: not Hook.on.is_empty() and Hook.on.how == "hang"}))
	over()

## They storm the castle's gate: the eye stands low beside the road and lets them run past it.
func shot_line() -> void:
	for m: RaidMen in men(): m.rouse_him(false)
	Raid.roused = Raid.clock
	var mid: Vector2 = (Raid.line[0].at + Raid.line[-1].at) / 2.0
	var out_ := Vector2(sin(Raid.line_face), cos(Raid.line_face))
	var side := Vector2(-out_.y, out_.x)
	Fellow.tell("hold")
	var far := float(main.args.get("far", "27"))
	var all := func() -> void:
		for i in Fellow.crew.size():
			var f: Fellow = Fellow.crew[i]
			var q := hp() + out_ * (0.3 + 1.5 * (i % 3)) + side * ((i / 3) - 1.5) * 1.5
			if f.mood != "down": f.b.p = Vector3(q.x, Land.height(q.x, q.y), q.y)
	tp(mid.x + out_.x * far, mid.y + out_.y * far, mid.x, mid.y)
	for i in 14:
		hale()
		all.call()
		await secs(1.0)
	print("line ", Raid.line_state)
	Fellow.tell("charge")
	var e := mid + out_ * (far - 7.0) + side * float(main.args.get("side", "3.4"))
	var y := Land.height(e.x, e.y)
	var on := func() -> Vector3:
		var c := Vector3.ZERO
		for f: Fellow in Fellow.crew: c += f.b.p
		return h().p.lerp(c / maxf(1.0, Fellow.crew.size()), 0.55) + Vector3(0, 1.6, 0)
	eye([[0.0, Vector3(e.x, y + 0.7, e.y), on, 56.0], [5.0, Vector3(e.x - out_.x * 2.0, y + 1.6, e.y - out_.y * 2.0), on, 56.0]])
	await _fights(5.0, func(_s: float) -> void: pass)
