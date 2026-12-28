extends "res://tests/wayne1.gd"
## The long rows, as Wayne, QA had to row them: how long he goes with nothing to meet out there. He rows hard, by the way a man with the map would take.
##   sh tools/run.sh bot=legs only=saltvik,pines,ulfar out=C:/folder [times=3] [seed=7] [clock=11] [sail=1]
## What counts is what is there for him to look at or turn aside for, near and before him: a shadow, porpoises, a thing adrift, a boat with men in it, a skerry. The shores do not count.

const WATER := {"saltvik": [Vector2(858, 748), Vector2(51, -423)], "pines": [Vector2(500, -600), Vector2(1217, 337)], "ulfar": [Vector2(288, 90), Vector2(675, -598)],
	"tangholm": [Vector2(288, 90), Vector2(855.75, 689.25)], "home": [Vector2(1130, 320), Vector2(378, 107.25)]}

var _since := 0.0        ## seconds since the last was there
var _long := 0.0
var _where := ""
var _there := {}         ## what is there now: when it came
var _log := []
var _rows := false

func play() -> void:
	frame = 8
	every = 0.0
	Play.trial = true
	for leg in (main.args.get("only", "saltvik,pines,ulfar") as String).split(","):
		var worst := []
		for i in int(main.args.get("times", "1")): worst.append(await _leg(leg))
		say("== %s: longest with nothing to meet %s s" % [leg, worst])

func _leg(leg: String) -> int:
	Fight.calm(true)
	Play.chapter_one()
	Play.S.day.t = float(main.args.get("clock", "11"))
	Play.S.seen.landed = 1
	Play.settle()
	var a: Vector2 = WATER[leg][0]
	for i in 700:      # open water nearest that place, deep enough for what he goes in
		var q: Vector2 = a + Vector2(sin(i * 2.4), cos(i * 2.4)) * sqrt(i) * 3.0
		if Land.coast(q.x, q.y) < (-24.0 if main.args.has("sail") else -9.0):
			a = q
			break
	h().fixed = null
	if main.args.has("sail"): return await _sailed(leg, a)
	Play.S.boat = {"x": a.x, "z": a.y, "yaw": (WATER[leg][1] - a).angle_to(Vector2(0, 1))}
	Boat.start_over()
	await tp(a.x, a.y)
	await secs(0.5)
	Boat.board()
	await secs(1.2)
	_since = 0.0
	_long = 0.0
	_there = {}
	_log = []
	rowed = 0.0
	var t0 := secs_played
	_rows = true
	var to: Vector2 = WATER[leg][1]
	await row(to.x, to.y)
	return _told(leg, t0)

func _told(leg: String, t0: float) -> int:
	_rows = false
	_gone(secs_played)
	say("-- %s: %.0f m in %.0f s, longest with nothing %.0f s (%s)" % [leg, rowed, secs_played - t0, _long, _where])
	for q in _log: say("      " + q)
	return roundi(_long)

func step(n := 1) -> void:
	for i in n:
		await super.step(1)
		if _rows and _n % 6 == 0: _look()

func _gone(now: float) -> void:
	if _since > 0.0 and now - _since > _long:
		_long = now - _since
		_where = "to %.0f, %.0f" % [h().p.x, h().p.z]

func _look() -> void:
	if _since == 0.0: _since = secs_played
	if main.args.has("way") and _n % 150 == 0: print("WAY %.0f %.0f" % [h().p.x, h().p.z])
	var now := {}
	var p: Vector3 = h().p
	var bo = Deep._boat() if Play.S.aboard else Boat.at()
	var ahead := func(x: float, z: float, far: float) -> bool:
		var d := Vector2(x - p.x, z - p.z)
		return d.length() < far and (d.length() < 14.0 or absf(angle_difference(bo.yaw, atan2(d.x, d.y))) < 1.5)
	if not Deep.one.is_empty() and Vector2(Deep.one.x - p.x, Deep.one.z - p.z).length() < 40.0: now["shadow (%s)" % Deep.one.kind] = 1
	if not Deep._pod.is_empty(): now["porpoises"] = 1
	for f in Deep._drift: if ahead.call(f.x, f.z, 45.0): now["adrift (%s)" % Deep.DRIFT.kinds[f.k].n] = 1
	if ResourceLoader.exists("res://src/skerry.gd"):
		var S: Variant = load("res://src/skerry.gd")
		for q in S.list: if ahead.call(q.x, q.z, 100.0): now["skerry %d" % q.i] = 1
		for q in S.loose: if q.st == "swim" and ahead.call(q.x, q.z, 40.0): now["a seal"] = 1
	if ResourceLoader.exists("res://src/rowers.gd"):
		var R: Variant = load("res://src/rowers.gd")
		if R.on() and ahead.call(R.x(), R.z(), 80.0): now["a boat with men"] = 1
	for k in now:
		if not _there.has(k): _log.append("%4.0f m %4.0f s  %s" % [rowed, secs_played, k])
	if now.size():
		_gone(secs_played)
		_since = secs_played
	_there = now

## The same stretch in the ship, all sail set.
func _sailed(leg: String, a: Vector2) -> int:
	Play.S.q = "done"
	Play.S.held.l_ship = 1
	Play.S.held.l_sail = 1
	Ch1.c().ship = {"n": 3, "x": 372.0, "z": -5.0, "yaw": 2.6}
	Ship.it._afloat()
	var b := Ship.at()
	var to: Vector2 = WATER[leg][1]
	b.x = a.x
	b.z = a.y
	b.yaw = atan2(to.x - a.x, to.y - a.y)
	b.y = NAN
	await tp(a.x, a.y)
	Ship.board()
	await secs(3.0)
	Ship.trim(2)
	_since = 0.0
	_long = 0.0
	_there = {}
	_log = []
	var t0 := secs_played
	rowed = 0.0
	_rows = true
	var way := _plan(a, to, true)
	way.append(to)
	var still := 0.0
	for q: Vector2 in way:
		while secs_played - t0 < 300.0 and still < 4.0 and Vector2(b.x - q.x, b.z - q.y).length() > (18.0 if q != to else 60.0):
			var d := wrapf(atan2(q.x - b.x, q.y - b.z) - b.yaw, -PI, PI)
			key(KEY_A, d > 0.10)
			key(KEY_D, d < -0.10)
			if b.sail < 2: Ship.trim(2)
			rowed += absf(b.v) / 30.0
			await step()
			still = still + F if absf(b.v) < 0.3 and secs_played - t0 > 15.0 else 0.0      # she has come to a beach: the way is at its end
	key(KEY_A, false)
	key(KEY_D, false)
	return _told(leg, t0)
