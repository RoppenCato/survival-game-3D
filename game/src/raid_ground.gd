class_name RaidGround
## The ground a raid is tried on: one of the guarded places (raid_places.gd) as an island of its own, raised by grounds.gd. Its houses are home water's, copied with all that is in them; the men are raid_men.gd's.
## From the start screen: "The raids". From the command line: ground=raid place=skarvey hour=23. Nothing of it is kept.

const BOARD := "raid"

static var O := {"place": "skarvey", "hour": 13.0, "sky": "clear", "by": "land", "crew": 0, "arms": "sword", "wear": "leather", "hard": "game"}      ## what is chosen on the board
static var P := {}
static var _told := false
static var _n: FastNoiseLite
static var _walls: Array = []     ## the walls of the copied houses, for the ways between them
static var _slabs: Array = []
static var _pads: Array = []      ## [Rect2, level]: level ground under every house

static func shape() -> Dictionary:
	if not _told:      # the command line counts once; after that the board does
		_told = true
		for k: String in ["place", "hour", "sky", "by", "crew", "arms", "wear", "hard"]:
			if Main.it.args.has(k): O[k] = float(Main.it.args[k]) if k == "hour" else int(Main.it.args[k]) if k == "crew" else Main.it.args[k]
	P = RaidPlaces.of(O.place)
	_n = FastNoiseLite.new()
	_n.seed = P.seed
	_n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n.fractal_type = FastNoiseLite.FRACTAL_NONE
	_n.frequency = 1.0
	_pads = []
	var pads := []
	for q: Array in P.houses:
		var u := _built(q[0])
		pads.append([Rect2(u.box.position + Vector2(q[1], q[2]) - u.middle, u.box.size), _bare(Vector2(q[1], q[2]))])
	_pads = pads
	return {"name": RaidPlaces.name_of(O.place), "side": float(P.side), "high": _high, "trees": _woods(), "stones": [], "lakes": []}

## The lie of the land before anything was built on it.
static func _bare(p: Vector2) -> float:
	var way := p.angle()
	var full := Vector2(cos(way) * P.shore[0], sin(way) * P.shore[1]).length()
	var shore := full + 5.0 * _n.get_noise_2d(cos(way) * 1.4 + 3.0, sin(way) * 1.4) + 2.0 * _n.get_noise_2d(cos(way) * 4.2, sin(way) * 4.2 + 9.0)
	var d := shore - p.length()
	if d <= 0.0: return d * 0.10 - 0.02
	var beach := 17.0
	if P.has("cliff"):      # the shore is steep but where one lands
		var off := absf(angle_difference(way, atan2(P.land[1], P.land[0])))
		beach = lerpf(24.0, 17.0 * P.cliff, smoothstep(0.20, 0.55, off))
	var y: float = P.level * (1.0 - pow(1.0 - minf(1.0, d / beach), 2.0)) + 0.02
	for h: Array in P.hills: y += h[3] * smoothstep(h[2], h[2] * 0.25, (p - Vector2(h[0], h[1])).length()) * smoothstep(3.0, 16.0, d)
	return y + 0.22 * _n.get_noise_2d(p.x * 0.06 + 40.0, p.y * 0.06) * smoothstep(6.0, 18.0, d)

static func _high(p: Vector2) -> float:
	var y := _bare(p)
	for q: Array in _pads:
		var r: Rect2 = q[0]
		var off := Vector2(maxf(0.0, maxf(r.position.x - p.x, p.x - r.end.x)), maxf(0.0, maxf(r.position.y - p.y, p.y - r.end.y))).length()
		if off < 6.0: y = lerpf(q[1], y, smoothstep(1.6, 6.0, off))
	for q: Dictionary in P.get("banks", []):      # the bank the wall stands on; it sinks to nothing at a gate
		var off := 1e9
		for i in q.pts.size() - 1:
			off = minf(off, p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(q.pts[i][0], q.pts[i][1]), Vector2(q.pts[i + 1][0], q.pts[i + 1][1]))))
		if off < q.wide:
			var g := 1.0
			for t: Dictionary in P.gates: g = minf(g, smoothstep(2.6, 9.0, p.distance_to(Vector2(t.x, t.z))))
			y += q.high * smoothstep(q.wide, 1.4, off) * g
	return y

## Trees in groves, with clear ground between them.
static func _woods() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(P.seed) * 101
	var L := []
	var kinds := ["birch_1", "birch_2", "birch_3", "pine_1", "pine_2", "pine_3", "oak_1", "oak_2"]
	for i in 1400:
		if L.size() >= int(P.woods): break
		var p := Vector2(rng.randf_range(-P.shore[0], P.shore[0]), rng.randf_range(-P.shore[1], P.shore[1]))
		if _bare(p) < 1.2 or _n.get_noise_2d(p.x * 0.035, p.y * 0.035 + 70.0) < 0.05: continue
		if P.clear.any(func(c: Array) -> bool: return p.distance_to(Vector2(c[0], c[1])) < c[2]): continue
		if _pads.any(func(q: Array) -> bool: return q[0].grow(6.0).has_point(p)): continue
		if P.get("walls", []).any(func(w: Dictionary) -> bool: return range(w.pts.size() - 1).any(func(i: int) -> bool: return p.distance_to(Geometry2D.get_closest_point_to_segment(p, Vector2(w.pts[i][0], w.pts[i][1]), Vector2(w.pts[i + 1][0], w.pts[i + 1][1]))) < 7.0)): continue
		if L.any(func(t: Array) -> bool: return p.distance_to(Vector2(t[1], t[2])) < 3.2): continue
		L.append([kinds[rng.randi() % kinds.size()], p.x, p.y, rng.randf_range(0.85, 1.12), rng.randf() * TAU])
	return L

# ---------------------------------------------------------------- what stands on it

## By Grounds.dress, after the world's things are there and before the houses and the villages read theirs.
static func dress() -> void:
	_walls = []
	_slabs = []
	for q: Array in P.houses: _house(q[0], Grounds.at + Vector2(q[1], q[2]), q.size() > 3 and q[3] == "church")
	RaidWall.start()
	RaidWall.build(P, Grounds.at)
	RaidDress.start()
	RaidDress.build(P, Grounds.at)

## The whole of a building: the room it is named by, with what is built onto it (the fisher's house has a lean-to). {rooms, box: round their walls, middle: of the first}
static func _built(n: int) -> Dictionary:
	var L: Array = Data.home().rooms
	var all := [L[n]]
	var box := _rect(L[n])
	var more := true
	while more:
		more = false
		for r: Dictionary in L:
			if all.any(func(q: Dictionary) -> bool: return is_same(q, r)) or not box.grow(0.6).intersects(_rect(r)): continue
			all.append(r)
			box = box.merge(_rect(r))
			more = true
	return {"rooms": all, "box": box, "middle": _rect(L[n]).get_center()}

static func _rect(r: Dictionary) -> Rect2: return Rect2(r.x0, r.z0, r.x1 - r.x0, r.z1 - r.z0)

const ROUND := 1.3                ## so far outside its walls a thing still belongs to a house: eaves, a barrel, the step

## One of home water's houses, with everything in it, set down again: only moved, for they are all entered from the south.
static func _house(n: int, to: Vector2, church := false) -> void:
	var h := Data.home()
	var u := _built(n)
	var from: Vector2 = u.middle
	var by := Vector3(to.x - from.x, Land.height(to.x, to.y) - Land.height(from.x, from.y), to.y - from.y)
	var box: Rect2 = u.box.grow(ROUND)
	var inside := func(x: float, z: float) -> bool: return box.has_point(Vector2(x, z))
	var last := Things.raw.size() / 16
	for g in last:
		var a := g * 16
		if not inside.call(Things.raw[a + 9], Things.raw[a + 11]) or Things.off[g]: continue
		var name_: String = Things._list[Things.kind_of[g]].name
		if _grows(name_) or church and not RaidDress.church_keeps(name_): continue
		var X := Things.xf(g)
		X.origin += by
		var t := Things.put(name_, X.origin.x, X.origin.z, {"y": X.origin.y, "c": [Things.raw[a + 12], Things.raw[a + 13], Things.raw[a + 14]]})
		if t: Things.it.move_thing([name_, t.i], X, true)
	for q: Array in h.solids:
		if inside.call(q[0], q[1]) and not (q.size() > 5 and (_grows(str(q[5])) or church and not RaidDress.church_keeps(str(q[5])))): Things.solid([q[0] + by.x, q[1] + by.z, q[2], q[3] + by.y, q[4] + by.y if q[4] > -90.0 else q[4]])
	for q: Array in h.walls:
		if inside.call(q[0], q[1]) and inside.call(q[2], q[3]):
			var w := q.duplicate()
			for i: int in [0, 2]: w[i] += by.x
			for i: int in [1, 3]: w[i] += by.z
			w[5] += by.y
			if w[6] > -90.0: w[6] += by.y
			Things.add_wall(w)
			_walls.append(w)
	for q: Dictionary in h.slabs.duplicate():
		if inside.call((q.x0 + q.x1) / 2.0, (q.z0 + q.z1) / 2.0):
			var s := _moved(q, by)
			Things.add_slab(s)
			_slabs.append(s)
			if s.has("rung"): h.slabs.append(s)
	for k: String in (["v_doors", "lamps", "shafts"] if church else ["v_doors", "v_fires", "v_beds", "v_things", "lamps", "smokes", "shafts"]):
		for q: Dictionary in h[k].duplicate(): if inside.call(q.x, q.z): h[k].append(_moved(q, by))
	for r: Dictionary in u.rooms: h.rooms.append(_moved(r, by))

static func _grows(n: String) -> bool: return ["birch", "pine", "oak", "elm", "spruce", "grass", "fern", "bush", "stump", "rock", "boulder", "flower"].any(func(k: String) -> bool: return n.begins_with(k))

## The same entry somewhere else, whatever it says of places: its lot, its loft and its windows with it.
static func _moved(q: Dictionary, by: Vector3) -> Dictionary:
	var o := q.duplicate(true)
	for k: String in o:
		if k in ["x", "x0", "x1"]: o[k] += by.x
		elif k in ["z", "z0", "z1"]: o[k] += by.z
		elif k in ["y", "top", "eave", "ridge"]: o[k] += by.y
		elif k in ["lot", "loft"] and o[k] is Dictionary: o[k] = _moved(o[k], by)
		elif k == "win": o[k] = o[k].map(func(w: Array) -> Array: return [w[0] + by.x, w[1] + by.z])
		elif k == "id" and str(o[k]).begins_with("v"): o[k] = "%s+%d,%d" % [o[k], int(by.x), int(by.z)]
		elif k == "l": o[k] = Grounds.isle.id
	return o

# ---------------------------------------------------------------- begun, and each frame

static func begin() -> void:
	Play.S = Play.fresh()
	Play.S.season = "summer"
	Play.S.seen = {"woke": 1, "bench": 1, "keyTab": 1, "graves": 1}
	_arm()
	Play.S.day.t = float(O.hour)
	Grounds.empty()
	Weather.set_kind(O.sky)
	Raid.start()
	var t0 := Time.get_ticks_msec()
	Wits.net = _ways()
	var t1 := Time.get_ticks_msec()
	_tread()
	RaidDress.paint(P, Grounds.at)
	if Main.it.args.has("bot"): print("raid ground: the ways %d ms, the paths %d ms" % [t1 - t0, Time.get_ticks_msec() - t1])
	RaidFire.learn(Grounds.at, P.side / 2.0)
	Raid.plan = P.plan
	if P.has("gather"): Raid.gather = Grounds.at + Vector2(P.gather[0], P.gather[1])
	var night: bool = O.hour < 5.0 or O.hour > 21.5
	for q: Array in P.get("refuge", [P.back]): Raid.refuge.append(Grounds.at + Vector2(q[0], q[1]))
	for g: Dictionary in RaidWall.gates: if night or g.to < 0.5: RaidWall.shut(g)      # the gates are shut at dusk
	for q: Array in P.get("bars", []):      # [x, z, bar or lock, "night": only then]
		if q.size() < 4 or night: WaysIn.bar(Grounds.at.x + q[0], Grounds.at.y + q[1], q[2])
	if P.has("line"): Raid.wall_at(Grounds.at + Vector2(P.line[0], P.line[1]), P.line[2], int(P.line[3]))
	var i := 0
	for m: Dictionary in (P.night if night and P.has("night") else P.men):
		var o := m.duplicate(true)
		o.i = i
		o.round = o.get("round", []).map(func(q: Array) -> Array: return [Grounds.at.x + q[0], Grounds.at.y + q[1]])
		Raid.man(m.k, Grounds.at.x + m.x, Grounds.at.y + m.z, o)
		i += 1
	for m: Dictionary in P.get("folk_night" if night else "folk", []):
		var o := m.duplicate(true)
		o.i = i
		o.round = o.get("round", []).map(func(q: Array) -> Array: return [Grounds.at.x + q[0], Grounds.at.y + q[1]])
		Raid.folk(Grounds.at.x + m.x, Grounds.at.y + m.z, o)
		i += 1
	for c: Dictionary in P.get("chests", []):
		var o := {}
		if c.has("node"): o.shape = c.node
		if c.has("hidden"): o.hidden = true
		RaidLoot.chest(_floor(c.x, c.z) + Vector3(0, 0.92 if c.get("node") == "book" else 0.0, 0), c.label, c["in"].duplicate(), o)
	if P.has("hides"):      # what is hidden, and where, is another thing every time
		var L: Array = P.hides.duplicate()
		L.shuffle()
		var left := int(P.hoard[0])
		for k in L.size():
			var n := 0
			if k < int(P.hoard[1]):
				n = left if k == int(P.hoard[1]) - 1 else clampi(randi_range(1, left - (int(P.hoard[1]) - 1 - k)), 1, left)
				left -= n
			RaidLoot.chest(_floor(L[k][0], L[k][1]), L[k][2], {"silver": n} if n > 0 else {}, {"hidden": true})
	RaidDress.begin(P, Grounds.at)
	if P.has("help"): Raid.help = {"after": P.help.after, "from": Grounds.at + Vector2(P.help.from[0], P.help.from[1]), "men": P.help.men}
	for g: Array in P.get("great", []): RaidLoot.lay(g[0], _floor(g[1], g[2]), g[3])
	_moor()
	Raid.here = O.place
	var at := Grounds.spot(P.back[0], P.back[1])
	var yaw: float = P.back[2]
	if O.by == "sea":
		at = RaidLoot.ship.at
		yaw = P.land[2]
	Main.it.hero.place(at, yaw)
	Main.it.view.yaw = yaw
	Main.it.view.y = NAN
	_crew(at, yaw)
	Play.wear()
	UI.dirty()
	if UiRaid.fresh and not Main.it.args.has("bot") and not Main.it.args.has("looks"): UI.open(BOARD)

## What he has with him, as it is chosen.
const ARMS := {"sword": ["ironSword", "shield"], "axe": ["flintAxe", "shield"], "spear": ["flintSpear", "shield"], "dane": ["daneAxe", ""], "bow": ["elmBow", ""], "knife": ["seax", ""]}

static func _arm() -> void:
	Play.S.gear = Arena.WEAR.get(O.wear, Arena.WEAR.leather).duplicate()
	var a: Array = ARMS.get(O.arms, ARMS.sword)
	Play.S.slots[0] = {"it": a[0], "n": 1}
	if a[1] != "": Play.S.gear.shield = a[1]
	Play.S.slots[1] = {"it": "stoneAxe" if a[0] != "flintAxe" else "ironSword", "n": 1}
	Play.S.slots[2] = {"it": "elmBow" if a[0] != "elmBow" else "ironSword", "n": 1}
	Play.S.slots[3] = {"it": "torch", "n": 1}
	Play.S.gear.quiver = "quiver"
	Play.S.flints = 40
	Play.S.hp = Play.max_hp()

## His fellows, as many as are chosen, in the order Lorne, LD has them.
static func _crew(at: Vector3, yaw: float) -> void:
	var L: Array = Text.file("waters").get("fellows", [])
	for i in mini(int(O.crew), L.size()):
		var a: float = yaw + PI + (i - (int(O.crew) - 1) / 2.0) * 0.5
		var p := Vector2(at.x + sin(a) * (2.2 + i % 2), at.z + cos(a) * (2.2 + i % 2))
		var k: int = Wits.net.near(p.x, p.y, 7.0)
		if k >= 0: p = Wits.net.place(k)
		var f := Fellow.come(L[i].id, p.x, p.y)
		f.b.yaw = yaw

## The place as it is chosen, from the beginning.
static func go() -> void:
	Grounds.over()
	UI.leave_for(func() -> void: Main.it.ground("raid"))

## Trodden ground: from every door to the middle of the place and from there to the shore, the way its people go; and they go by it from then on.
static func _tread() -> void:
	for r: Dictionary in Houses.rooms:      # no grass grows in a house
		if absf(r.x0 - Grounds.at.x) > P.side or absf(r.z0 - Grounds.at.y) > P.side: continue
		for i in ceili((r.x1 - r.x0) / 0.8):
			for j in ceili((r.z1 - r.z0) / 0.8): Land.paint(minf(r.x0 + 0.4 + i * 0.8, r.x1 - 0.4), minf(r.z0 + 0.4 + j * 0.8, r.z1 - 0.4), 0.75, "earth")
	var net: Net = Wits.net
	var m: Array = P.get("middle", [0.0, 0.0])
	var mid := Grounds.at + Vector2(m[0], m[1])
	var to: Array = net._doors.map(func(d: Vector3) -> Vector2: return Vector2(d.x, d.y + 0.9))
	to.append(Grounds.at + Vector2(P.land[0], P.land[1]))
	for q: Vector2 in to:
		var way := net.path(q, mid)
		for i in range(1, way.size()):
			var n := maxi(1, ceili(way[i - 1].distance_to(way[i]) / 0.7))
			for j in n + 1:
				var p := way[i - 1].lerp(way[i], float(j) / n)
				if Houses.room_at(p.x, p.y) != null: continue
				Land.paint(p.x, p.y, 0.62, "earth")
				var k := net.at(p.x, p.y)
				if k < 0 or net.free[k] == 0: continue
				net.way[k] = 1
				net.grid.set_point_weight_scale(Vector2i(k % net.w, k / net.w), 1.0)

## His ship lies with her stem on the sand where the shore runs, straight out from the landing. The larger the crew the place is meant for, the larger she is.
static var _ship: Vessel
static func _moor() -> void:
	var a: float = P.land[2] + PI      # out to sea
	var out := Vector2(sin(a), cos(a))
	var p := Grounds.at + Vector2(P.land[0], P.land[1])
	for i in 200:
		if Land.height(p.x, p.y) < 0.12: break
		p += out * 0.25
	RaidLoot.ship = {"at": Grounds.spot(p.x - Grounds.at.x - out.x * 1.6, p.y - Grounds.at.y - out.y * 1.6), "r": 5.0}
	_ship = Vessel.of("faering" if int(P.fits) == 0 else "karve" if int(P.fits) < 5 else "snekke")
	Main.it.add_child(_ship)
	_ship.lay(9.0)
	_ship.rig(0.0, 0.0, 0.0, 0.0)
	var half: float = _ship.M.L / 2.0
	_ship.position = Vector3(p.x + out.x * (half - 0.6), 0.0, p.y + out.y * (half - 0.6))
	_ship.rotation.y = P.land[2]

## The ground as its people know it: round the houses, in through the doors, and to the middle of the place.
static func _ways() -> Net:
	var half := Vector2(P.shore[0], P.shore[1]) + Vector2(6, 6)      # nobody walks in the sea
	var box := Rect2(Grounds.at - half, half * 2.0)
	var doors := Village.doors.filter(func(d: Village.Door) -> bool: return box.has_point(Vector2(d.x, d.z))).map(func(d: Village.Door) -> Vector3: return Vector3(d.x, d.z, 0.0))      # (x, z, which way it looks out: all to the south)
	var solids := Things.solids.filter(func(q: Array) -> bool: return box.has_point(Vector2(q[0], q[1])))
	var mid: Array = P.get("middle", [0.0, 0.0])
	return Net.new(Grounds.isle, box, _walls, solids, _slabs, doors, Grounds.at + Vector2(mid[0], mid[1]))

## A place in it or on its ground, by a house's own floor where there is one.
static func _floor(x: float, z: float) -> Vector3:
	var p := Grounds.spot(x, z)
	p.y = maxf(p.y, Things.slab_at(p.x, p.z, p.y + 0.5))
	return p

## The raid is over: the board, with how it went.
static func closed() -> void:
	UiRaid.fresh = true
	if not Main.it.args.has("bot"): UI.open(BOARD)

static func tick(dt: float) -> void:
	Raid.tick(dt)
	RaidWall.tick(dt)
	UiRaidHud.tick(dt)
	if is_instance_valid(_ship):
		_ship.tick(dt, _ship.position.distance_to(Main.it.hero.p))
		_ship.position.y = 0.03 * sin(Raid.clock * 1.1)

## The copies are in the data the whole game reads: it is read anew for the next world.
static func over() -> void:
	Raid.start()
	Data._home = {}
