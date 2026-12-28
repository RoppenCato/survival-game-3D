extends "res://tests/wrists.gd"
## Pictures along time of what is done with a weapon beyond the common blows:   W=600 H=600 GODOT="--fixed-fps 60" sh tools/run.sh bot=feats out=C:/folder [only=leap,throw,hold,blows,cross] [with=...] [arm=shield,bare] [eye=side,front,game] [run=1 he runs into the leap] [gap=2 cells=14] [measure=1 all=1 how far his wrists bend instead]

func _each(def: Array, do: Callable) -> void:
	for t: String in str(main.args.get("with", ",".join(def))).split(","):
		for a: String in str(main.args.get("arm", "shield,bare")).split(","):
			arms(t, a == "shield")
			await do.call(t, a)

func n_(def: int) -> int: return int(main.args.get("cells", str(def)))
func gap_(def: int) -> int: return int(main.args.get("gap", str(def)))

## How far his wrists bend through the next n sixtieths; the marks are those of wrists.gd.
func _measure(what: String, n: int) -> void:
	var r := Span.new()
	var l := Span.new()
	var off := [0.0, 0]      # how far the left hand comes off a haft it should lie on
	for i in n:
		ticks(1)
		var L: Body.Hand = main.hero.body.left
		if L.hs > 0.97 and main.hero.in_hand.get("R") != "crossbow":
			var a: Vector3 = (main.hero.body.right.lq.inverse() * (L.lp - main.hero.body.right.lp)) * Vector3(1, 0, 1)
			if a.length() > off[0]: off = [a.length(), i]
		if main.args.has("frames"):
			var B: Body = main.hero.body
			var q := wrist("R")
			var a := B.P[B.right.up]
			var e := B.P[B.right.up + 1] - a
			var w := B.P[B.right.up + 2] - a
			say("   %2d off %4.1f along %5.2f hs %.2f q %.2f bend %4.0f side %4.0f roll %4.0f strays %2.0f | elbow bent %3.0f, at %.2f %.2f %.2f, hand %.2f %.2f %.2f, points %s" % [i, (L.lp - B.right.lp - (B.right.lq * Vector3.UP) * (B.right.lq * Vector3.UP).dot(L.lp - B.right.lp)).length() * 100.0, (B.right.lq * Vector3.UP).dot(L.lp - B.right.lp), L.hs, main.hero.one.get("q", 0.0), q[0], q[1], q[2], q[3], rad_to_deg(e.angle_to(w - e)),
				e.x, e.y, e.z, w.x, w.y, w.z, (B.G[B.right.up + 2] * B.right.gq).normalized() * Vector3.UP])
		if not main.hero._empty: r.add(wrist("R"), i)
		l.add(wrist("L"), i)
	tell(what, r, l, true)
	if off[0] > 0.02: say("     the left hand %.1f cm off the haft @%d" % [off[0] * 100.0, off[1]])

func _leap(t: String, a: String) -> void:
	ready_("run" if main.args.has("run") else "ready")
	main.hands.jump = true
	ticks(5)
	Fight.press(true)
	Fight.press(false)
	var o: Dictionary = main.hero.one
	if main.args.has("measure"):
		_measure("leap %s %s" % [t, a], 66)
		return
	await shots("leap_%s_%s" % [t, a], n_(15), gap_(4))
	say("%s %s: %s, %s" % [t, a, o.get("name", "?"), "his feet were down %.3f s from the blow" % 0.0 if main.hero.ground else "he is in the air yet"])

func _throw(t: String, a: String) -> void:
	ready_("ready")
	Fight.guard(true)
	if main.args.has("measure"):
		_measure("aim %s %s" % [t, a], 40)
		Fight.press(true)
		Fight.press(false)
		_measure("throw %s %s" % [t, a], 40)
		Fight.guard(false)
		ticks(40)
		return
	if main.args.has("aim"): await shots("aim_%s_%s" % [t, a], 5, 6)
	else: ticks(30)
	Fight.press(true)
	Fight.press(false)
	await shots("throw_%s_%s" % [t, a], n_(15), gap_(2))
	Fight.guard(false)
	ticks(40)

func _hold(t: String, a: String) -> void:
	for g: String in str(main.args.get("gaits", "stand,ready,run")).split(","):
		ready_(g)
		if main.args.has("measure"):
			_measure("hold %s %s %s" % [t, a, g], 60)
			continue
		await shots("hold_%s_%s_%s" % [t, a, g], n_(4), gap_(8))

func _strike(t: String, a: String) -> void:
	ready_("ready")
	for i in int(main.args.get("times", "3")):
		Fight.press(true)
		Fight.press(false)
		var o: Dictionary = main.hero.one
		if main.args.has("measure"):
			_measure("strike %s %s %s" % [t, a, o.get("name", "?")], ceili(o.get("dur", 0.5) * 60.0))
			continue
		await shots("strike_%s_%s_%d" % [t, a, i], n_(ceili(o.get("dur", 0.5) * 60.0 / gap_(3))), gap_(3))
	ready_("ready")
	Fight.press(true)
	if main.args.has("measure"):
		_measure("wind %s %s" % [t, a], 34)
		Fight.press(false)
		_measure("heavy %s %s" % [t, a], 40)
		return
	await shots("wind_%s_%s" % [t, a], 5, 6)
	Fight.press(false)
	await shots("heavy_%s_%s" % [t, a], n_(14), gap_(3))

## The crossbow: aimed, let go, loaded again.
func _cross(t: String, a: String) -> void:
	ready_("ready")
	Fight.cocked = 1.0
	Play.S.arrows = 20
	Fight.guard(true)
	if main.args.has("measure"): _measure("aim %s" % t, 40)
	elif main.args.has("aim"): await shots("aim_%s_%s" % [t, a], 5, 6)
	else: ticks(30)
	Fight.press(true)
	Fight.press(false)
	if main.args.has("measure"):
		_measure("loose %s" % t, 18)
		Fight.guard(false)
		ticks(4)
		_measure("load %s" % t, 134)
		return
	await shots("loose_%s_%s" % [t, a], 6, 3)
	Fight.guard(false)
	if main.args.has("walk"): hold("w")      # and he does not stand still for it
	await shots("load_%s_%s" % [t, a], n_(15), gap_(9))
	hold("w", 0.0)

## At a tree, a stone and a nail: both hands on the haft
func _work(t: String, a: String) -> void:
	ready_("stand")
	for n: String in {"stoneAxe": ["chop", "knock"], "stonePick": ["mine"]}.get(t, ["chop"]):
		for i in 2:
			main.hero.act("overhead" if n == "knock" else n, {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE[n]))
			if main.args.has("measure"): _measure("%s %s %d" % [n, a, i], 40)
			elif i: await shots("%s_%s_%s" % [n, t, a], n_(8), gap_(4))
			else: ticks(40)
		ticks(50)

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	Arena.O.wear = "leather"
	Arena.start()
	Sky3.to(11.0)
	for q in main.get_children(): if q is Small: q.visible = false
	if on("leap"): await _each(["ironSword", "flintAxe", "flintSpear", "maul"], _leap)
	if on("throw"): await _each(["flintSpear", "throwAxe"], _throw)
	if on("hold"): await _each(["daneAxe", "maul", "longSword", "morningStar", "seax", "throwAxe", "crossbow"], _hold)
	if on("blows"): await _each(["daneAxe", "maul", "longSword", "morningStar", "seax"], _strike)
	if on("work"): await _each(["stoneAxe", "stonePick"], _work)
	if on("cross"): await _each(["crossbow"], _cross)
