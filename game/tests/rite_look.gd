extends Bot
## The great scene looked at, over time, and its rules (rite.gd). The pictures are taken with his own eye and with the held ones.
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=rite_look only=own,village,brief,rules every=1.5 from=0 to=70 sky=rain season=winter out=C:/folder

const PARTS := ["village", "own", "brief"]

func play() -> void:
	var parts: PackedStringArray = main.args.get("only", ",".join(PARTS)).split(",")
	for p in parts:
		say("== " + p)
		await call("_" + p)

func _ready_for(season: String) -> void:
	main.building(false)
	UI.shut()
	Play.hush()
	Fight.calm(true)
	Rite.stop()
	Play.S.season = season
	Play.S.q = "done"
	Quests.skip_chapter(0)
	Play.S.seen.woke = 1
	Play.S.seen.bench = 1
	Play.wear()

## A picture every so many seconds from one time to another on the scene's own clock.
func _strip(name_: String, till: Callable) -> void:
	var every := float(main.args.get("every", "1.5"))
	var next := float(main.args.get("from", "-1"))
	var to := float(main.args.get("to", "80"))
	while Rite.on() and not till.call():
		if Rite.t >= next and Rite.t <= to:
			await pic("%s_%04d" % [name_, roundi(maxf(0.0, Rite.t) * 10.0)])
			next += every
		await step()

func _village() -> void:
	_ready_for(main.args.get("season", "summer"))
	Play.S.c1 = {"blot": 2, "v0": 1}
	Play.S.day = {"n": 6, "t": 18.0}
	var a: Dictionary = Ch1.altar()
	await tp(a.x, a.z + 6.0, a.x, a.z)
	var b = Beasts.make("wolf", a.x, a.z, {"once": true})
	b.hp = 0
	b.st = "dead"
	Ch1._lay_wolf(b)
	await secs(1.5)
	if main.args.has("place"): await _round(a, "place")
	Ch1.dusk()
	await until(func(): return Rite.on(), 5.0)
	await _strip("v", func(): return Rite.took != null and Rite.since > 16.5)

## The place by day, from a few sides.
func _round(a: Dictionary, n: String) -> void:
	for q in [[0.0, 9.0, 0.16], [6.5, 6.0, 0.18], [-7.5, 1.0, 0.16], [0.5, 4.0, 0.12]]:
		var p := Rite.by(a, q[0], q[1])
		await tp(p.x, p.z, a.x, a.z)
		await secs(0.6)
		await pic("%s%d" % [n, int(q[0] * 10.0 + q[1])], {"dist": 5.0, "pitch": q[2]})

func _own() -> void: await _his("o", false)
func _brief() -> void: await _his("b", true)

func _his(n: String, brief: bool) -> void:
	_ready_for(main.args.get("season", "autumn"))
	Play.S.lib = {}
	if brief: for id: String in Runes.DEF: if Play.S.lib.size() < int(main.args.get("lib", "9")): Play.S.lib[id] = 1
	Play.S.bound = {}
	for id: String in Play.S.lib: if not Play.S.bound.has(Runes.DEF[id].slot): Play.S.bound[Runes.DEF[id].slot] = id
	Play.S.c1 = {"blot": 4, "aslak": 3, "v0": 1}
	Play.S.day = {"n": 20, "t": 16.0}
	var g := _ground()
	await tp(g.x, g.y + 6.0, g.x, g.y)
	var x := g.x
	var z := g.y
	Build.place("altarO", x, Land.height(x, z), z, 0.0)
	Play.S.c1.own = {"k": "deer", "x": x, "z": z}
	await step(3)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	await step(2)
	await secs(1.0)
	if main.args.has("place"): await _round({"x": a.x, "y": a.y, "z": a.z, "a": a.a}, "his")
	var ids: Array = Runes.DEF.keys().filter(func(q: String) -> bool: return not Play.S.lib.has(q)).slice(0, 3)
	UI.fade(func(): Rite.hold(a, ids, {"own": true, "brief": brief, "next": Runes.next(), "word": Runes._word}, Runes._took), 0.8)
	await until(func(): return Rite.on(), 5.0)
	var took := [false]
	await _strip(n, func():
		if Rite.ready() and Rite.t > Rite._plan.ready + 3.0 and not took[0]:
			took[0] = true
			var s: Rite.Stone = Rite.up[1]
			var p := s.at + Vector3(sin(s.yaw), 0, cos(s.yaw)) * 1.3
			h().p = p
			h().yaw = atan2(s.at.x - p.x, s.at.z - p.z)
			main.view.yaw = h().yaw
			Play.later(2.6, func(): Rite.take(s.id))
		return Rite.took != null and Rite.since > 16.5)

## Level open ground on the big island.
func _ground() -> Vector2:
	if main.args.has("ground"):
		var q: PackedStringArray = main.args.ground.split(",")
		return Vector2(float(q[0]), float(q[1]))
	for r in range(76, 200, 6):
		for i in 24:
			var x := 378.0 + sin(i * 0.262) * r
			var z := 110.0 + cos(i * 0.262) * r
			var y := Land.height(x, z)
			if Land.coast(x, z) < 25.0 or not main.clear(x, z): continue
			if [[7, 0], [-7, 0], [0, 7], [0, -7]].all(func(q): return absf(Land.height(x + q[0], z + q[1]) - y) < 0.9 and main.clear(x + q[0], z + q[1])):
				say("ground at %.0f, %.0f" % [x, z])
				return Vector2(x, z)
	return Vector2(330, 150)

## One stone coming up, seen from close by, a picture every fifth of a second.
func _stone() -> void:
	_ready_for(main.args.get("season", "summer"))
	Play.S.day = {"n": 20, "t": 16.0}
	var g := _ground()
	Build.place("altarO", g.x, Land.height(g.x, g.y), g.y, 0.0)
	await tp(g.x, g.y + 6.0, g.x, g.y)
	await secs(1.0)
	var a: Variant = Build.pieces.filter(func(q): return q.k == "altarO")[0]
	Rite.hold(a, Runes.DEF.keys().slice(int(main.args.get("n", "0")), int(main.args.get("n", "0")) + 3), {"own": true, "brief": true, "next": Runes.next()}, func(_id: String) -> void: pass)
	Rite._skip = 0
	var next := 9.3
	var step_ := float(main.args.get("every", "0.3"))
	while Rite.t < float(main.args.get("to", "15")):
		await step()
		Rite._skip = 1
		if Rite.t >= next:
			next += step_
			var s: Rite.Stone = Rite.up[0]
			var v: View = main.view
			v.shows = {"at": s.at + Vector3(0, 0.75, 0), "yaw": s.yaw + 0.45, "pitch": 0.10, "far": 4.0, "aside": 0.0, "cut": true}
			v.tick(F, h(), Fight.near)
			await pic("s_%04d" % roundi(Rite.t * 10.0))
			v.home()
