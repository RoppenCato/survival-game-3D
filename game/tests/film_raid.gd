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
func hale() -> void: Play.S.hp = Play.max_hp()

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

func shot_village() -> void:
	var L: Array = men()
	var m: RaidMen = L.filter(func(q: RaidMen) -> bool: return not q.tower)[0]
	var at_ := m.here()
	var s := (ship() - at_).normalized()
	tp(at_.x + s.x * 9.0, at_.y + s.y * 9.0, at_.x, at_.y)
	for i in Fellow.crew.size():
		var f: Fellow = Fellow.crew[i]
		var q := hp() + s * (1.5 + i % 3) + Vector2(-s.y, s.x) * (i - 3.5) * 1.3
		f.b.p = Vector3(q.x, Land.height(q.x, q.y), q.y)
	for r: Dictionary in RaidFire.roofs.slice(0, 3): RaidFire.light(r, r.pieces[0])
	for q: RaidMen in L: if q.here().distance_to(at_) < 60.0: q.rouse_him(true)
	Fellow.tell("charge")
	await ready_(float(main.args.get("wait", "3.0")))
	eye([[0.0, him(4.5, 1.2, 3.0), him(0.0, 1.2, 1.5), 50.0], [7.0, him(-1.5, 1.8, -5.5), him(0.0, 1.1, 2.5), 52.0]])
	await _fights(7.0, func(_s: float) -> void: pass)

## The castle on its height from over the sea, the longship on the sand below it.
func shot_castle() -> void:
	var s := ship()
	var up := (g - s).normalized()
	var side := Vector2(-up.y, up.x)
	print("vesterborg: ship %s, %.0f m from the middle; hooks %d; gates %s" % [s - g, s.distance_to(g), Hook.spots.size(), str(Raid.gates.map(func(q: Dictionary) -> Vector2: return Vector2(q.x, q.z) - g))])
	await ready_(1.0)
	var a := s - up * 34.0 + side * 26.0
	var b := s - up * 12.0 + side * 12.0
	eye([[0.0, Vector3(a.x, 7.0, a.y), Vector3(g.x, Land.height(g.x, g.y) + 6.0, g.y), 44.0], [6.0, Vector3(b.x, 10.0, b.y), Vector3(g.x, Land.height(g.x, g.y) + 7.0, g.y), 42.0]])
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

## The shield wall in the castle's street.
func shot_line() -> void:
	for m: RaidMen in men(): m.rouse_him(false)
	Raid.roused = Raid.clock
	var mid: Vector2 = (Raid.line[0].at + Raid.line[-1].at) / 2.0
	var out_ := Vector2(sin(Raid.line_face), cos(Raid.line_face))
	Fellow.tell("hold")
	tp(mid.x + out_.x * 20.0, mid.y + out_.y * 20.0, mid.x, mid.y)
	for i in Fellow.crew.size():
		var f: Fellow = Fellow.crew[i]
		var q := hp() + out_ * (1.6 + 1.3 * (i % 3)) + Vector2(-out_.y, out_.x) * ((i / 3) - 1.5) * 1.6
		f.b.p = Vector3(q.x, Land.height(q.x, q.y), q.y)
	for i in 30:
		hale()
		await secs(1.0)
		if Raid.line_state == "holds" and i > 12: break
	print("line ", Raid.line_state)
	Fellow.tell("charge")
	eye([[0.0, him(2.4, 1.5, -5.0), him(0.0, 1.4, 6.0), 52.0], [7.0, him(-2.6, 1.3, -3.6), him(0.0, 1.2, 4.0), 54.0]])
	await _fights(7.0, func(_s: float) -> void: pass)
