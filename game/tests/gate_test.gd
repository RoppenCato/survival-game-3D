extends Bot
## The gate in play (Robin, 2026-12-31: "Do a big update on castle looks and castle towns"): at his home in chapter 2, in a wall of stone round a yard; open and shut: he, a fellow of his, a wolf and a boar that hunt him, and he with a deer on his shoulders; and he up a stair to a terrace behind a wall of stone.
## Told is who gets through, and how long it took.
##   T=170 L=900 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh chapter=2 bot=gate_test most=160 [part=he,fellow,beasts,arnor,load,stair]

var c := Vector3.ZERO
var g: Build.Piece

func lay(k: String, x: float, y := 0.0, z := 0.0, a := 0.0, v := -1) -> Build.Piece: return Build.place(k, c.x + x, c.y + y, c.z + z, a, 0, null, v)

func gate(open: bool) -> void:
	if (g.open == 1) != open: Build.swing(g.d)
	await secs(1.0)

func fellow() -> Fellow:
	for f: Fellow in Fellow.crew: if is_instance_valid(f.b): return f
	return null

## Where somebody is, from the gate: +z is without.
func at(p: Vector3) -> Vector2: return Vector2(p.x - c.x, p.z - c.z).snapped(Vector2.ONE * 0.1)

func play() -> void:
	Play.S.get_or_add("hird", {})["sven"] = {"n": 1, "day": 20}
	Play.S.hird_home = 1
	Play.S.day.t = 11.0
	var s := HirdHome.stone()
	for p in Build.parts.duplicate(): if p.k != "claim3": Build.take(p)
	# a level place for a yard of twelve by ten, the gate to the south
	var best := 1e9
	for i in 400:
		var q := s + Vector2(sin(i * 2.4), cos(i * 2.4)) * sqrt(i / 400.0) * 26.0
		var lo := 1e9
		var hi := -1e9
		var bad := 0.0
		for x in range(-7, 8, 2): for z in range(-12, 9, 2):
			var y := Land.height(q.x + x, q.y + z)
			lo = minf(lo, y)
			hi = maxf(hi, y)
			if not Things.near(q.x + x, q.y + z).is_empty(): bad += 0.05
		if hi - lo + bad < best and lo > 0.5:
			best = hi - lo + bad
			c = Vector3(q.x, (lo + hi) / 2.0, q.y)
	say("the yard lies at %s, %.2f m from level" % [c.snapped(Vector3.ONE * 0.1), best])
	g = lay("gate", 0)
	for x: int in [-5, -3, 3, 5]: lay("stoneT", x)
	for x: int in [-5, -3, -1, 1, 3, 5]: lay("stoneT", x, 0, -10)
	for z: int in [-1, -3, -5, -7, -9]: for x: int in [-6, 6]: lay("stoneT", x, 0, z, PI / 2)
	if not want(g != null and g.skin == "stone", "the yard and its gate stand: %d pieces" % Build.parts.size()): return
	await tp(c.x, c.z + 6.0, c.x, c.z)
	await secs(4.0)
	for q: String in str(main.args.get("part", "he,fellow,beasts,arnor,load,stair")).split(","): await call("_" + q)

func goes(z: float, x := 0.0, t := 8.0) -> bool:
	var ok := await until(func() -> bool:
		look(c.x + x, c.z + z)
		key(KEY_W)
		return Vector2(h().p.x - c.x - x, h().p.z - c.z - z).length() < 0.5, t)
	key(KEY_W, false)
	await step(4)
	return ok

func _he() -> void:
	await gate(false)
	await tp(c.x, c.z + 5.0, c.x, c.z)
	want(not await goes(-4.0, 0.0, 3.0) and at(h().p).y > 0.3, "shut, it holds him out: %s" % at(h().p))
	want(label() == "Open", "and says Open: %s" % label())
	tap(KEY_E)
	await secs(0.5)
	want(await goes(-4.0), "opened, he is in: %s" % at(h().p))
	want(await goes(5.0), "and out again: %s" % at(h().p))

func _fellow() -> void:
	await until(func() -> bool: return fellow() != null and Wits.net != null, 12.0)
	if not want(fellow() != null, "a fellow lives there"): return
	var f := fellow()
	for open: bool in [true, false]:
		await gate(open)
		f.b.p = Vector3(c.x + 0.6, Land.height(c.x, c.z + 4.0), c.z + 4.0)
		h().place(Vector3(c.x, c.y, c.z - 6.0), 0.0)
		main.view.y = NAN
		Fellow.order = {"k": "with"}
		var t: float = main.clock
		var ok := await until(func() -> bool: return at(f.b.p).y < -1.0 and at(f.b.p).y > -9.5 and absf(at(f.b.p).x) < 5.6, 14.0)      # in the yard, not behind it: he once went all the way round, and it was taken for the gate
		want(ok, "%s: he follows in through the gate in %.1f s: %s" % ["open" if open else "shut", main.clock - t, at(f.b.p)])
		h().place(Vector3(c.x, c.y, c.z + 8.0), 0.0)
		t = main.clock
		ok = await until(func() -> bool: return at(f.b.p).y > 1.0, 14.0)
		want(ok, "%s: and out in %.1f s: %s; the gate stands %s" % ["open" if open else "shut", main.clock - t, at(f.b.p), "open" if g.open else "shut"])
		await secs(1.6)
		want(g.open == int(open), "%s: it stands as it stood once he is through" % ["open" if open else "shut"])
	Fellow.order = {"k": "home"}

func _beasts() -> void:
	Play.S.hird = {}      # (this is the gate's own: with one of them there he opens it and goes out to the wolf)
	Play.S.hird_home = 0
	for f: Fellow in Fellow.crew.duplicate(): if is_instance_valid(f.b): Beasts.gone(f.b)
	Fellow.crew = []
	for k: String in ["wolf", "boar"]:
		for open: bool in [false, true]:
			_arnor_stays()
			await gate(open)
			h().place(Vector3(c.x + 1.0, c.y, c.z - 7.0), 0.0)
			main.view.y = NAN
			await step(4)
			var b := Beasts.make(k, c.x + 0.4, c.z + 5.0, {"once": true, "yaw": PI})
			b.p.y = Land.height(b.p.x, b.p.z)
			b.hurt(1.0, h().p, 0.0)
			var in_ := false
			var t: float = main.clock
			for i in 600:
				Play.S.hp = 100.0
				await step()
				if at(b.p).y < -1.0 and absf(at(b.p).x) < 5.6:
					in_ = true
					break
			say("   a %s, the gate %s: it %s after %.1f s, at %s (%s); the gate stands %s, home %s, %d fellows" % [k, "open" if open else "shut", "is in" if in_ else "is without", main.clock - t, at(b.p), b.st, "open" if g.open else "shut", HirdHome.on(), Fellow.crew.size()])
			if not open: want(not in_, "a shut gate keeps a %s out; %s" % [k, _by_it()])
			elif k == "wolf": want(in_, "through an open one it comes")
			Beasts.gone(b)
			await step(4)

## Arnor lives here, and opens the gate when it is in his way: while it is to stand shut he stays where he is, a little way off.
func _arnor_stays() -> void:
	var l: HomeLife = HirdHome.lives.get(HirdHome.ARNOR)
	if l == null: return
	l.breaks()
	if Vector2(l.x - c.x, l.z - c.z).length() < 4.0: l._moved(Vector2(c.x - 9.0, c.z + 9.0))
	l.t = 1000.0

## How the gate stands, and where he is.
func _by_it() -> String:
	var l: HomeLife = HirdHome.lives.get(HirdHome.ARNOR)
	return "it stands %s, Arnor %s" % ["open" if g.open else "shut", "is not at home" if l == null else "%s, %s" % [l.st, at(Vector3(l.x, 0.0, l.z))]]

## He opens it on his way in when all is quiet, and not to a boar that hunts before it.
func _arnor() -> void:
	Play.S.hird = {}
	Play.S.hird_home = 0
	for f: Fellow in Fellow.crew.duplicate(): if is_instance_valid(f.b): Beasts.gone(f.b)
	Fellow.crew = []
	var l: HomeLife = HirdHome.lives.get(HirdHome.ARNOR)
	if not want(l != null, "Arnor lives here"): return
	for quiet: bool in [true, false]:
		await gate(false)
		h().place(Vector3(c.x + 1.0, c.y, c.z - 7.0), 0.0)
		main.view.y = NAN
		l.breaks()
		l._moved(Vector2(c.x, c.z + 3.0))
		await step(4)
		var b: Foe = null
		if not quiet:
			b = Beasts.make("boar", c.x + 0.4, c.z + 7.0, {"once": true, "yaw": PI})
			b.p.y = Land.height(b.p.x, b.p.z)
			b.hurt(1.0, h().p, 0.0)
		var to := Errand.Place.new()
		to.x = c.x
		to.z = c.z - 3.0
		to.is_ = "stroll"
		l.sets_out(to, null)
		var opened := false
		for i in 360:
			Play.S.hp = 100.0
			await step()
			if b and (b.calm() or b.p.distance_to(g.at) > 14.0):      # it has given him up, or run off: then he may open
				say("   the boar hunted for %.1f s, then %s, %.1f m off" % [i / 60.0, b.st, b.p.distance_to(g.at)])
				break
			opened = opened or g.open == 1
		want(opened == quiet and (at(Vector3(l.x, 0.0, l.z)).y < 0.0) == quiet, "%s: %s; %s" % ["all quiet, he opens it and goes in" if quiet else "a boar hunts before it, he leaves it shut", "opened" if opened else "not opened", _by_it()])
		if b: Beasts.gone(b)
		await step(4)

func _load() -> void:
	await gate(false)
	for k: String in ["deer", "boar"]:
		_arnor_stays()
		await tp(c.x, c.z + 7.0, c.x, c.z)
		var b := Beasts.make(k, h().p.x + 1.0, h().p.z, {"once": true})
		await step(5)
		b.hurt(9999.0, h().p, 0.5)
		await secs(3.5)
		Fight.take_up(b)
		await secs(1.6)
		if not want(Fight.carrying() != null, "he has a %s on his shoulders" % k): continue
		if g.open: await gate(false)
		want(not await goes(-4.0, 0.0, 4.0), "the shut gate holds him: %s; %s" % [at(h().p), _by_it()])
		want(label() == "Open", "it says %s, with the beast on him too" % label())
		tap(KEY_E)
		await secs(0.6)
		want(g.open == 1 and Fight.carrying() != null, "E opens it, and he keeps the %s" % k)
		var ok := await goes(-4.0)
		want(ok and Fight.carrying() != null, "he is in with it: %s" % at(h().p))
		ok = await goes(5.0)
		want(ok and Fight.carrying() != null, "and out again: %s" % at(h().p))
		Fight.set_down()
		await secs(1.0)
		Beasts.gone(b)

## Up to a terrace behind a wall of stone by the stair before it.
func _stair() -> void:
	for x: int in [-3, -1, 1, 3]: for z: int in [-7, -9]: lay("found", x, 2.8, z)
	for x: int in [-5, -3, -1, 1, 3, 5]: lay("stoneT", x, 0, -6)
	var st := lay("stair", 1, 0, -4.8)
	if not want(st != null, "a stair up to a terrace stands"): return
	h().place(Vector3(c.x + 1.0, c.y, c.z - 2.0), PI)
	main.view.y = NAN
	await step(4)
	want(await goes(-8.6, 1.0), "he is up on the terrace: %s, %.2f up" % [at(h().p), h().p.y - c.y])
