class_name RaidBot
extends Bot
## The bot for raids (raid_*.gd): it steps only what a raid is made of, so that ten minutes of it take less than one. Pictures and prompts are as in the whole game.
var lean := true
var meter := RaidMeter.new()
var g: Vector2:                   ## the middle of the place
	get: return RaidSite.at

func step(n := 1) -> void:
	if not lean:
		await super(n)
		return
	for i in n:
		if not is_inside_tree(): await _never
		var dt := Fight.flow(F)
		main.clock += F
		if _n % 15 == 0: main._hour(F * 15.0)      # night, fog and rain: until 2026-12-29 the sky stood still here at nine in the morning, and by night they all had daylight eyes
		var u := Time.get_ticks_usec()
		for q: Array in [["fight", Fight.tick.bind(dt, F)], ["hero", main.hero.tick.bind(dt)], ["after", Fight.after.bind(dt, F)], ["view", main.view.tick.bind(F, h(), Fight.near)], ["village", func() -> void: Village.tick(F, h().p.x, h().p.z)],
			["beasts", Beasts.tick.bind(dt)], ["grounds", Grounds.tick.bind(dt)], ["site", RaidSite.tick.bind(dt)], ["play", Play.tick.bind(dt)], ["ui", UI.tick.bind(F)]]:
			(q[1] as Callable).call()
			var w := Time.get_ticks_usec()
			took[q[0]] = took.get(q[0], 0) + w - u
			u = w
		meter.step(dt)
		secs_played += F
		_n += 1
		if _n % 240 == 0:
			var most := 0
			for k: String in took: most = maxi(most, took[k] - int(_took0.get(k, 0)))
			if most > 2400000:      # ten times what it should cost
				say("   slow: %s" % str(took.keys().map(func(k: String) -> String: return "%s %d" % [k, (took[k] - int(_took0.get(k, 0))) / 240])))
			_took0 = took.duplicate()
			await get_tree().process_frame

## One picture, the whole game stepped for it.
func pic(name_: String, o := {}) -> void:
	if out == "": return
	main.step(0.001)
	await super(name_, o)

var _took0 := {}
var took := {}                    ## microseconds each part has cost, and how many steps it was
var _held := 0                    ## how often he has stood still on his ways
var _top := 0.0                   ## how fast he went at the most on the last way

## He goes there by the way there is, through doors and round houses, as a player finds it with his eyes.
func trek(to: Vector2, near := 1.0, most := 60.0, run := false) -> bool:
	var t := 0.0
	var i := 1
	var way: PackedVector2Array = Wits.net.path(Vector2(h().p.x, h().p.z), to)
	var stood := 0.0
	var was := Vector2(h().p.x, h().p.z)
	_top = 0.0
	key(KEY_W, true)
	if run: key(KEY_SHIFT, true)
	while t < most:
		var at := Vector2(h().p.x, h().p.z)
		if at.distance_to(to) < near or h().down: break
		while i < way.size() and Wits.net.passed(way, i, at): i += 1
		var next: Vector2 = way[i] if i < way.size() else to
		look(next.x, next.y)
		await step(1)
		t += F
		_top = maxf(_top, h().speed)
		if at.distance_to(was) > 0.4:
			was = at
			stood = 0.0
		else: stood += F
		if stood > 1.5:
			stood = 0.0
			_held += 1
			if _held < 12: _why(to, way, i)
			way = Wits.net.path(at, to)
			i = Wits.net.begins(way, at)
			key(KEY_SPACE, true)
			await step(2)
			key(KEY_SPACE, false)
	key(KEY_W, false)
	if run: key(KEY_SHIFT, false)
	return Vector2(h().p.x, h().p.z).distance_to(to) < near + 0.05

## What holds him, in words.
func _why(to: Vector2, way: PackedVector2Array, i: int) -> void:
	var p: Vector3 = h().p
	var near := []
	for q in Things.near(p.x, p.z): if Vector2(q[0] - p.x, q[1] - p.z).length() < q[2] + 0.9 and q[3] > p.y + 0.3: near.append("%s %.1f" % [q[5] if q.size() > 5 else "post", q[2]])
	for m: Wits in Wits.all: if m.b.p.distance_to(p) < 1.4: near.append("%s (%s)" % [m.b.K.n, m.get("mood")])
	for b: Dictionary in WaysIn.bars: if Vector2(b.x - p.x, b.z - p.z).length() < 2.0: near.append("%s %s" % [b.kind, "off" if b.off else "SHUT"])
	for d in Village.doors: if Vector2(d.x - p.x, d.z - p.z).length() < 1.6: near.append("a door, held '%s'" % str(d.held))
	for w: Array in Things.walls_near(p.x, p.z):
		var c := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(w[0], w[1]), Vector2(w[2], w[3]))
		if c.distance_to(Vector2(p.x, p.z)) < w[4] + 0.42 and p.y < w[5] - 0.3 and p.y + 1.7 > w[6] and w.size() < 9: near.append("a wall %.1f, %.1f to %.1f, %.1f (%.2f)" % [w[0] - g.x, w[1] - g.y, w[2] - g.x, w[3] - g.y, w[4]])
	var L := Tops.at(p.x, p.z)
	for s: Tops.Stone in L:      # and which shape is in him, on which side, how high and how low
		var one: Array[Tops.Stone] = [s]
		var by := ""
		for k in 16:
			var q := Vector2(p.x + sin(k * TAU / 16.0) * (Tops.R - 0.07), p.z + cos(k * TAU / 16.0) * (Tops.R - 0.07))
			var t := Tops.bar(one, q.x, q.y, p.y, Tops.STEP)
			if t > Tops.NONE: by += " %d: %.1f-%.1f" % [k, s.high(q.x, q.y, s.map.low) - p.y, t - p.y]
		if by: near.append("in %s%s" % [s.name, by])
	var next := way[i] - g if i < way.size() else Vector2(INF, INF)
	if not main.hands.k.w: near.append("his key W let go")
	if h().fixed != null: near.append("fixed %s" % str(h().fixed).left(90))
	if UI.is_open(): near.append("a board is open")
	if h().down: near.append("down")
	near.append("hp %.0f, breath %.0f, keys %s, eye %.1f" % [Play.S.hp, h().get("breath") if h().get("breath") != null else -1.0, str(main.hands.k), main.view.yaw])
	say(str(get("_what")) + ": he stands at %.1f, %.1f (%.1f high) on his way to %.1f, %.1f; corner %d of %d at %.1f, %.1f, %s%s%s at %.1f; by him %s" % [p.x - g.x, p.z - g.y, p.y - Land.height(p.x, p.z), to.x - g.x, to.y - g.y, i, way.size(), next.x, next.y, "bent " if main.hands.sneak_on else "",
		"with " + str(RaidLoot.held().k) + " " if RaidLoot.held() != null else "", str(h().one.get("n", "")), h().speed, ", ".join(near)])

## In the game itself: his ship on the beach of a guarded place, and he ashore.
func lands(id: String) -> void:
	var P := RaidPlaces.of(id)
	var land := RaidPlaces.middle(id) + Vector2(P.land[0], P.land[1])
	var out := Vector2(sin(P.land[2] + PI), cos(P.land[2] + PI))
	var p := land
	while Land.height(p.x, p.y) > -0.7: p += out * 0.5
	if Play.S.aboard != 3: Ship.helm(0)
	await beach(p, out, P.land[2])
	var its: String = RaidPlaces.PART_OF.get(id, id)
	await until(func() -> bool: return Raid.here == its, 8.0)
	want(Raid.here == its, "%s lies before him: '%s'" % [id, Raid.here])
	Ship.leave()
	await secs(5.0)
	want(Play.S.aboard == 0, "he is ashore at %s: aboard %s" % [id, Play.S.aboard])

## Lays his ship off a shore, as far out as he can still step over her side: a faering's reach is shorter than a karve's, and on a wide flat she goes in till she touches ground and he wades (p: where the water is a half man deep; out: away from the land).
func beach(p: Vector2, out: Vector2, yaw: float) -> void:
	for n in 48:
		var q := p + out * (4.0 - n * 0.5)
		Ship.put(q.x, q.y, yaw)
		await step(3)
		if Ship.ashore() != null: break
