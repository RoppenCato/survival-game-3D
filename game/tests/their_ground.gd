extends Bot
## The ground the people of the villages use, and what beside it is free to build on (src/their_ground.gd): each village as a chart, how much of its old box is free now, and that nothing they walk on, live in
## or land at is.   GODOT="--headless --fixed-fps 60" sh tools/run.sh [water=south] bot=their_ground out=C:/folder

const INK := {TheirGround.BETWEEN: Color("a86a4a"), TheirGround.SQUARE: Color("c06a50"), TheirGround.HOUSES: Color("a86a4a"), TheirGround.STREET: Color("d8c08a"), TheirGround.FIELDS: Color("c8b030"), TheirGround.SHORE: Color("5080b0"), TheirGround.ALTAR: Color("b050a0"), TheirGround.HELD: Color("806060")}
const S := 4
const GROWS := ["pine", "birch", "oak", "elm", "spruce", "bush", "berry", "tallGrass", "flower", "wild", "rock", "stone", "fern", "reed", "ash", "beech", "cp_", "hazel", "juniper", "stump", "log_", "heather", "mushroom", "branch", "pebble", "flint", "boulder", "looseStone", "driftwood", "dwarfBirch", "grass", "moss", "heath", "lily", "cattail"]

func play() -> void:
	var longest := 0
	for p: Dictionary in Village.places:
		if p.role == "ruin":
			want(Ch1.theirs(p.x, p.z) == "", "in the ruin of %s he may" % p.name)
			continue
		var t := Time.get_ticks_usec()
		var g := TheirGround.learn(p)
		var first := Time.get_ticks_usec() - t
		TheirGround._ready(g)
		var all := Time.get_ticks_usec() - t
		Ch1.theirs(p.x, p.z)
		Ch1.theirs(p.x + 40, p.z)
		t = Time.get_ticks_usec()
		for i in 1000: Ch1.theirs(p.x + i % 40, p.z)
		longest = maxi(longest, Time.get_ticks_usec() - t)
		_chart(p, g)
		var free := 0
		var land := 0
		for j in g.h:
			for i in g.w:
				var x := g.x0 + i + 0.5
				var z := g.z0 + j + 0.5
				if x < p.box[0] - 8.0 or x > p.box[2] + 8.0 or z < p.box[1] - 8.0 or z > p.box[3] + 8.0 or Land.coast(x, z) < 2.0 or Land.fresh(x, z) != null: continue
				land += 1
				if Ch1.theirs(x, z) == "": free += 1
		say("%-16s %4d by %d m, %d m2 of land where he could not build before; of it free now %d%%   (written down in %.1f ms, laid out in %.0f)" % [p.name, p.box[2] - p.box[0], p.box[3] - p.box[1], land, 100 * free / maxi(1, land), first / 1000.0, all / 1000.0])
		_sound(p)
	say("asked a thousand times: at most %.2f ms" % (longest / 1000.0))
	if Waters.at_home(): await _beside()

## On the empty field beside the first village he builds with the mallet, on the way through it he does not and is told why before he presses; and its people go round his wall.
func _beside() -> void:
	var p: Dictionary = Village.places[0]
	var v: Folk.Place = Folk._places.filter(func(q: Folk.Place) -> bool: return q.i == int(p.i))[0]
	for k in ["wood", "stone", "fiber"]: Play.give(k, 80)
	Play.S.seen.builds = 1
	var at := Vector2.INF
	var near := 1e9
	for j in range(4, v.net.h - 4, 2):
		for i in range(4, v.net.w - 4, 2):
			var c := v.net.place(j * v.net.w + i)
			if c.distance_to(Vector2(p.focus[0], p.focus[1])) > near: continue
			if [-5, -3, -1, 1, 3, 5].all(func(d: float) -> bool: return [-1, 1].all(func(e: float) -> bool: return Ch1.theirs(c.x + d, c.y + e) == "" and v.net.is_free(c.x + d, c.y + e) and Things.near(c.x + d, c.y + e).all(func(q: Array) -> bool: return Vector2(q[0] - c.x - d, q[1] - c.y - e).length() > 1.4))):
				near = c.distance_to(Vector2(p.focus[0], p.focus[1]))
				at = c
	say("the nearest empty stretch of twelve metres lies %.0f m from the middle of %s, at %.0f, %.0f" % [near, p.name, at.x, at.y])
	Build.place("bench", at.x - 12.0, Land.height(at.x - 12.0, at.y), at.y)
	await tp(at.x, at.y + 4.5, at.x, at.y)
	main.building(true, "wall")
	await secs(0.8)
	want(Builder.ghost != null and Builder.state == "good", "the mallet out beside them: %s %s" % [Builder.state, Builder.why])
	await pic("beside")
	click()
	await secs(0.6)
	var mine: Array = Build.parts.filter(func(q: Build.Piece) -> bool: return q.k == "wall")
	want(mine.size() == 1, "one wall stands there")
	for d: float in [-4.0, -2.0, 0.0, 2.0, 4.0]: Build.place("wall", at.x + d, Land.height(at.x + d, at.y), at.y, 0.0)
	var a := Vector2(at.x, at.y - 2.5)
	var b := Vector2(at.x, at.y + 2.5)
	var w := v.net.path(a, b)
	var through := 0
	for i in w.size() - 1: if Geometry2D.segment_intersects_segment(w[i], w[i + 1], Vector2(at.x - 5.0, at.y), Vector2(at.x + 5.0, at.y)) != null: through += 1
	want(w.size() > 2 and through == 0, "its people go round his wall: %d corners, %d times through it" % [w.size(), through])
	for q: Build.Piece in Build.parts.duplicate(): if q.k == "wall": Build.take(q)
	want(v.net.path(a, b).size() == 2, "and straight on when it is gone: %d" % v.net.path(a, b).size())
	var way := Vector2.INF      # a street: the nearest to where he stands
	var g := TheirGround.learn(p)
	for j in g.h:
		for i in g.w:
			var c := Vector2(g.x0 + i + 0.5, g.z0 + j + 0.5)
			if g.of[j * g.w + i] == TheirGround.STREET and c.distance_to(at) < way.distance_to(at) and Land.worn(c.x, c.y) > 0.8: way = c
	await tp(way.x, way.y + 4.0, way.x, way.y)
	main.building(true, "floorP")
	await secs(0.8)
	want(Builder.state == "bad" and Builder.why.contains(p.name), "on the way through the village the piece is red, and says: " + Builder.why)
	await pic("on_their_way")
	var n := Build.parts.size()
	click()
	await secs(0.6)
	want(Build.parts.size() == n, "and nothing stands there")

## What must not be free, each thing of it.
func _sound(p: Dictionary) -> void:
	var bad := {}
	var no := func(what: String, x: float, z: float) -> void: if Ch1.theirs(x, z) == "": bad[what] = bad.get(what, []) + [[snappedf(x, 0.1), snappedf(z, 0.1)]]
	no.call("the middle", p.focus[0], p.focus[1])
	if p.get("altar"): no.call("the altar", p.altar.x, p.altar.z)
	if p.get("jetty"): no.call("the jetty", p.jetty.root[0], p.jetty.root[1])
	for d in Village.doors:
		if not Folk._is_of(p, d.lot): continue
		for r: float in [0.0, 1.5, 3.0]: no.call("a door", d.x + sin(d.a) * r, d.z + cos(d.a) * r)
	for v: Folk.Place in Folk._places:
		if v.i != int(p.i): continue
		if not v.laid:
			if v.task < 0: Folk._wake(v)
			WorkerThreadPool.wait_for_task_completion(v.task)
			v.task = -1
			v.jobs = Folk._woken(v)
			while not v.laid: Folk._lay_on(v)
		var S_: Array = v.spots + v.fire + v.home
		var shore: Array = v.ground.has.get("shore", [])
		var open := func(s: Folk.Spot) -> bool: return s.is_ in ["view", "meadow", "stroll", "shore"] or shore.any(func(o: Errand.Place) -> bool: return Vector2(o.x - s.x, o.z - s.z).length() < 0.5)      # where they only wander, or dip a pail in the open: there he may build
		for s: Folk.Spot in S_: if not open.call(s): no.call("a place somebody stands at (%s)" % s.is_, s.x, s.z)
		# where they go from the one to the other: the ways they take over ground that is nobody's are few and short
		var off := 0
		var on := 0
		for a: Folk.Spot in v.spots.slice(0, 24):
			for b: Folk.Spot in [v.spots.pick_random(), v.spots.pick_random()]:
				var w := v.net.path(Vector2(a.x, a.z), Vector2(b.x, b.z))
				for i in w.size() - 1:
					for u in ceili(w[i].distance_to(w[i + 1])):
						var q := w[i].move_toward(w[i + 1], u)
						if Ch1.theirs(q.x, q.y) == "": off += 1
						else: on += 1
		if on: say("   of the metres its people walk %d%% are on their own ground" % (100 * on / (on + off)))
	for k: String in bad: want(false, "%s: free to build on is %s at %s" % [p.name, k, bad[k].slice(0, 6)])
	if bad.is_empty(): want(true, "%s: no door, no place of work, no landing is free to build on" % p.name)

## The village from above: water blue, free land green, what is theirs by its kind; houses dark; and every thing that stands on free ground, by name.
func _chart(p: Dictionary, g: TheirGround.Ground) -> void:
	if not main.args.has("out"): return
	var im := Image.create(g.w * S, g.h * S, false, Image.FORMAT_RGB8)
	for j in g.h * S:
		for i in g.w * S:
			var x := g.x0 + (i + 0.5) / S
			var z := g.z0 + (j + 0.5) / S
			var n := g.of[(j / S) * g.w + i / S]
			var c: Color = Color("9ab0c0") if Land.coast(x, z) < 0.0 or Land.fresh(x, z) != null else Color("7da860")
			if n != TheirGround.FREE: c = c.lerp(INK[n], 0.75)
			if Houses.room_at(x, z) != null: c = Color("3a2a20")
			im.set_pixel(i, j, c)
	var box := [p.box[0] - 8.0, p.box[1] - 8.0, p.box[2] + 8.0, p.box[3] + 8.0]
	for i in g.w * S:
		for z: float in [box[1], box[3]]:
			var x := g.x0 + i / float(S)
			if x > box[0] and x < box[2] and i % 6 < 3: im.set_pixel(i, clampi(int((z - g.z0) * S), 0, g.h * S - 1), Color.BLACK)
	for j in g.h * S:
		for x: float in [box[0], box[2]]:
			var z := g.z0 + j / float(S)
			if z > box[1] and z < box[3] and j % 6 < 3: im.set_pixel(clampi(int((x - g.x0) * S), 0, g.w * S - 1), j, Color.BLACK)
	var out := {}
	for r in Things.kind_of.size():
		var x := Things.raw[r * 16 + 9]
		var z := Things.raw[r * 16 + 11]
		if Things.off[r] & 1 or x < g.x0 or z < g.z0 or x > g.x0 + g.w or z > g.z0 + g.h or Ch1.theirs(x, z) != "": continue
		var n: String = Things._list[Things.kind_of[r]].name
		if not GROWS.any(func(w: String) -> bool: return n.begins_with(w)): out[n] = out.get(n, 0) + 1
		for a in range(-1, 2): for b in range(-1, 2): im.set_pixel(clampi(int((x - g.x0) * S) + a, 0, g.w * S - 1), clampi(int((z - g.z0) * S) + b, 0, g.h * S - 1), Color("204020"))
	say("   on free ground stand: %s" % [out])
	im.save_png("%s/%s.png" % [main.args.out, p.name.to_lower().replace(" ", "_").replace("'", "")])
