class_name WaysideSets
extends RefCounted
## What stands about those who are met in the wild (src/wayside.gd): each place laid out by hand once, in its own measure, and set down wherever the land's rule has put it (game/data/wayside.json).
## Before it (+z) lies the way he comes; behind it the wood or the hill. Things that stay are the world's own (Things.put), put out of sight when he has built there; what they bring with them comes and goes with them (loose).

## The ground, or a lake's ice where it is winter.
static func level(x: float, z: float) -> float:
	var y := Land.height(x, z)
	if Waters.season(Play.S.season) != "winter": return y
	var f: Variant = Land.fresh(x, z)
	return y if f == null else maxf(y, float(f) + 0.10)

class Site:
	var id := ""
	var x := 0.0
	var z := 0.0
	var yaw := 0.0
	var at := {}                          ## the row of wayside.json
	var things: Array = []                ## Things.Thing, what stays
	var loose: Array[Node3D] = []         ## what is there only while they are
	var uses: Array = []                  ## [a name of src/uses.gd, x, z, turned]
	var spots: Array = []                 ## [what for, Errand.Place]
	var worn: Array = []                  ## [x, z, how wide, how much of it is bare earth: 0 is turf that has been sat flat]
	var theirs: Array = []                ## of the things: what they take with them when they are away for the winter
	var turf := {}                        ## the ground's paint before their feet wore it: [where in it] = its four bytes
	var empty := false                    ## they are away, and it lies as it is left
	var beds := {}                        ## who: [x, z, which way the head lies], in the world
	var fire := {}                        ## as Village.fires has them
	var burns: Array[Node3D] = []
	var fixed: Array[Node3D] = []         ## what is there whether they are or not, and no thing of the world's: smoke, a cut in a trunk
	var solids: Array = []                ## more of what one does not go through (Things.solid): a hut's wall, a trunk that lies
	var tree := {}                        ## the one he is at (src/gather.gd)
	var down := false                     ## and it lies
	var cuts := -1                        ## the cut in it is being reckoned (WaysideCut)
	var carved: ArrayMesh
	var glow: Lights.Source = null

	func to(lx: float, lz: float) -> Vector2: return Vector2(x, z) + Vector2(lx, lz).rotated(-yaw)
	func ground(lx: float, lz: float) -> float:
		var p := to(lx, lz)
		return WaysideSets.level(p.x, p.y)

	## A thing that stays. o as Things.put has it, ry over and above the place's own; up: so high over the ground; wide: [x, z] half its length and depth, for what must not hang over a hollow.
	func put(n: String, lx: float, lz: float, o := {}) -> void:
		if not Things.has(n): return
		var p := to(lx, lz)
		o = o.duplicate()
		o.ry = yaw + o.get("ry", 0.0)
		var y: float = WaysideSets.level(p.x, p.y)
		if o.has("up") or o.has("wide") or y > Land.height(p.x, p.y):
			if o.has("wide"):
				for i: float in [-1.0, 1.0]:
					for j: float in [-1.0, 1.0]:
						var q := p + Vector2(o.wide[0] * i, o.wide[1] * j).rotated(-o.ry)
						y = minf(y, WaysideSets.level(q.x, q.y))
			o.y = y + o.get("up", 0.0)
		things.append(Things.put(n, p.x, p.y, o))
		if o.has("goes"): theirs.append(things[-1])
		if Uses.has(n) and not o.has("mute"): uses.append([n, p.x, p.y, o.ry])

	## A thing they have with them.
	func lay(n: String, lx: float, lz: float, o := {}) -> Node3D:
		if not Things.has(n): return null
		var p := to(lx, lz)
		var m: Node3D = Things.it.one(n)
		m.rotation = Vector3(o.get("rx", 0.0), yaw + o.get("ry", 0.0), o.get("rz", 0.0))
		m.scale = Vector3.ONE * o.get("s", 1.0)
		m.visible = false
		Wayside.it.add_child(m)
		if o.has("flat"):      # it lies as the ground does
			var slope := Land.normal(p.x, p.y)
			m.basis = Basis(Quaternion(Vector3.UP, slope)) * m.basis
		m.global_position = Vector3(p.x, WaysideSets.level(p.x, p.y) + o.get("up", 0.0), p.y)
		(m as GeometryInstance3D).visibility_range_end = 90.0
		loose.append(m)
		return m

	## Where something is done, looking at (ax, az).
	func spot(what: String, lx: float, lz: float, ax: float, az: float, o := {}) -> Errand.Place:
		var p := to(lx, lz)
		return stands(what, p, to(ax, az), o)

	func stands(what: String, p: Vector2, look: Vector2, o := {}) -> Errand.Place:
		var s := Errand.Place.new()
		s.x = p.x
		s.z = p.y
		s.yaw = atan2(look.x - p.x, look.y - p.y)
		s.is_ = what
		for k: String in o: s.set(k, o[k])
		spots.append([what, s])
		return s

	## A log to sit on, and the places on it for a meal.
	func log_(lx: float, lz: float, ax: float, az: float, long := 1.25) -> void:
		var a := atan2(ax - lx, az - lz)
		put("logSeat", lx, lz, {"ry": a, "sx": long, "r": 0.36, "top": 0.36, "sink": 0.02})
		for side: float in [-0.32, 0.32]:
			var d := Vector2(side * long, 0.02).rotated(-a)
			spot("logs", lx + d.x, lz + d.y, lx + d.x + sin(a), lz + d.y + cos(a), {"sit": true, "high": 0.33})

	func burn(lx: float, lz: float, size: float, tall := 1.0) -> void:
		var p := to(lx, lz)
		fire = {"id": "way_" + id, "x": p.x, "y": Land.height(p.x, p.y), "z": p.y, "k": 1.0, "size": size, "tall": tall, "big": false, "l": at.get("l", -1), "high": 0.1}

	## The fire is lit, and what they have with them lies there; or both are gone.
	func show(on: bool) -> void:
		for m in loose: m.visible = on
		if fire.is_empty() or on == not burns.is_empty() or Lights.it == null: return      # (Lights lays its lamps out when it begins, by Village.fires)
		if on:
			var h := Vector3(fire.x, fire.y, fire.z)
			var f := Flame.make(fire.size)
			f.set_instance_shader_parameter("tall", fire.tall)
			f.position = h + Vector3(0, 0.1, 0)
			f.visibility_range_end = 130.0
			var m := Flame.smoke(0.75, true)
			m.position = h + Vector3(0, 0.5, 0)
			m.visibility_range_end = 420.0
			for q: Node3D in [f, m]:
				Wayside.it.add_child(q)
				burns.append(q)
			Village.fires.append(fire)
			glow = Lights.source(h + Vector3(0, 0.65 if fire.tall > 0.6 else 0.30, 0), 1.5, 9.5, Lights.HEARTH, 0.75)
		else:
			for q in burns: q.queue_free()
			burns.clear()
			Lights.drop(glow)
			glow = null
			Village.fires.erase(fire)

	## They are away while it is not their season, or here again: what is theirs is gone with them, and snow lies where they went (home's, in winter).
	func left(on: bool) -> void:
		for m in fixed: m.visible = not on
		if on == empty: return
		empty = on
		for t: Things.Thing in theirs: Things.hide(t, on)
		if turf.is_empty(): return
		var l := Land.land_at(x, z)
		for k: int in turf:
			var was: PackedByteArray = turf[k]
			var now := l.paint.slice(k, k + 4)
			if now != l.own.slice(k, k + 4): continue      # he has painted there himself
			turf[k] = now
			for q in 4:
				l.paint[k + q] = was[q]
				l.own[k + q] = was[q]
		l.due = true

	## All of it out of the world: he has built here, or they have something better.
	func clear() -> void:
		show(false)
		if glow: Lights.drop(glow)
		glow = null
		for t: Things.Thing in things: Things.hide(t)
		for m in loose: m.queue_free()
		if cuts >= 0: WorkerThreadPool.wait_for_task_completion(cuts)
		cuts = -1
		if tree: Things.it.carve(tree.thing, null)
		for m in fixed: m.queue_free()
		for q: Array in solids: Things.drop_solid(q)
		fixed.clear()
		solids.clear()
		things.clear()
		loose.clear()
		uses.clear()
		spots.clear()
		beds.clear()

static var _turf := {}

static func lay(id: String, at: Dictionary, S: Dictionary) -> Site:
	var s := Site.new()
	s.id = id
	s.at = at
	s.x = at.x
	s.z = at.z
	s.yaw = at.get("yaw", 0.0)
	match id:
		"camp": _camp(s, S)
		"herbs": _herbs(s)
		"goats": WaysideMore.goats(s)
		"charcoal": WaysideMore.charcoal(s, S)
		"woodcutter": WaysideMore.woodcutter(s, S)
		"shepherd": WaysideFar.shepherd(s)
		"eels": WaysideFar.eels(s)
		"skald": WaysideFar.skald(s)
		"herder": WaysideFar.herder(s)
		"icefisher": WaysideFar.icefisher(s)
	for q: Array in s.solids: Things.solid(q)
	return s

# ---------------------------------------------------------------- the poor family

## They came in their boat, and she is their roof: turned over behind the fire, one side of her up on two stakes. A pot over the fire, their washing, wood that is being cut, a bit of ground turned over, and Aud's farm of cones.
## Once he has given them a meal there is a roof of boughs over them, and the boat is Aud's corner.
static func _camp(s: Site, S: Dictionary) -> void:
	var roof: bool = S.has("roof")
	s.put("cauldron", 0.0, 0.0, {"ry": 0.4, "r": 0.55, "top": 0.5, "mute": true, "goes": true})
	for e: Array in [[-0.82, 0.0], [0.58, -0.58], [0.1, 0.82]]: s.spot("pot", e[0], e[1], 0.0, 0.0, {"up": 0.14})
	s.burn(0.0, 0.0, 0.75, 0.5)      # a pot hangs over it
	s.log_(-2.05, 0.25, 0.0, 0.0)
	s.log_(1.35, 1.65, 0.0, 0.0, 1.1)
	if roof:
		s.put("leanTo", -0.3, -3.75, {"r": 0.0, "wide": [1.3, 1.1]})
		_boat_over(s, 3.75, -2.75, -0.62)
		s.put("strawBed", -0.35, -3.9, {"s": 0.95, "up": -0.02})
		s.put("iFurs_2", 3.7, -2.95, {"ry": -0.6, "s": 0.8, "up": 0.02, "goes": true})
		s.beds = {"Groa": [-0.8, -3.85, PI / 2.0], "Skapti": [-0.3, -2.95, PI / 2.0], "Aud": [3.4, -3.05, PI / 2.0 - 0.62]}
	else:
		_boat_over(s, -0.35, -3.35, 0.0)
		s.put("iFurs_2", -1.2, -3.45, {"ry": 0.1, "s": 0.85, "up": 0.02, "goes": true})
		s.put("iHide_2", 0.7, -3.4, {"ry": 1.45, "up": 0.02, "goes": true})
		s.beds = {"Groa": [-1.9, -3.4, PI / 2.0], "Aud": [0.0, -3.45, PI / 2.0], "Skapti": [2.35, 0.1, -0.5]}
		# what is to be a roof: two forked stakes and a pole over them
		s.put("way_frame", 3.85, -2.75, {"ry": -0.45, "wide": [1.2, 0.1]})
		s.spot("roof", 2.69, -2.52, 2.54, -2.16)
	# what they saved
	var q := -0.62 if roof else 0.0
	s.put("sack", -3.1, -2.75, {"ry": 0.8, "s": 0.9, "goes": true})
	s.put("crate", -3.75, -3.2, {"ry": 0.35, "s": 0.8, "r": 0.3, "top": 0.4, "goes": true})
	s.put("way_oars", 2.5 if not roof else 5.9, -4.0, {"ry": 1.2 + q, "goes": true})
	s.put("netTangle", -3.4, -1.4, {"ry": 0.5, "s": 0.62, "goes": true})
	s.put("bucket", -1.45, -1.35, {"ry": 0.3, "goes": true})
	s.put("basket", 1.55, -1.5, {"ry": 1.3, "s": 0.95, "goes": true})
	# the washing, in the sun on the open side
	s.put("washLine_1", -5.3, 0.9, {"ry": 1.18, "s": 0.92, "goes": true})
	s.put("way_tub", -4.0, -0.5, {"ry": 0.5, "r": 0.3, "top": 0.35, "goes": true})
	s.spot("tub", -3.2, 0.02, -4.0, -0.5, {"up": 0.12})
	s.spot("store", -2.6, -2.1, -3.1, -2.75)
	# wood: what he fells he splits, and the stumps are left in the clearing
	s.put("stump_pine", 4.1, 0.6, {"ry": 1.0, "s": 0.85, "r": 0.34, "top": 0.5})
	for e: Array in [[4.1, 1.65], [3.05, 0.6], [4.5, -0.38]]: s.spot("block", e[0], e[1], 4.1, 0.6, {"tool": "stoneAxe"})
	s.put("way_stack", 5.7, -0.6, {"ry": -1.25, "r": 0.45, "top": 0.5})
	s.spot("pile", 4.98, -0.36, 5.7, -0.6)
	s.spot("pile", 5.06, -0.10, 5.75, -0.45)
	for a: Array in [["stump_birch", 6.3, 2.9, 0.62], ["stump_pine", 3.6, 5.4, 0.52], ["stump_birch", -6.6, 4.2, 0.55], ["stump_pine", 7.6, -2.0, 0.48]]:
		var p := s.to(a[1], a[2])
		if Things.near(p.x, p.y).any(func(o: Array) -> bool: return Vector2(o[0] - p.x, o[1] - p.y).length() < o[2] + 0.7): continue
		s.put(a[0], a[1], a[2], {"ry": a[1] * 2.0, "s": a[3], "r": 0.26, "top": 0.4})
	s.put("way_log", 5.2, 3.9, {"ry": 0.7, "wide": [1.4, 0.1], "up": 0.02})
	# the ground they have been let to clear
	s.put("way_earth", -2.6, 4.6, {"ry": 0.35, "wide": [1.0, 0.7], "up": 0.05})
	for e: Array in [[-1.2, 5.3, -2.0, 4.9], [-4.1, 4.5, -3.2, 4.5], [-2.7, 3.3, -2.6, 4.2], [-3.2, 5.9, -2.8, 5.0]]: s.spot("earth", e[0], e[1], e[2], e[3])
	# Aud's farm
	s.put("way_farm", 2.35, 3.35, {"ry": 0.5, "up": 0.0, "goes": true})
	s.spot("farm", 2.05, 2.72, 2.4, 3.4)
	for e: Array in [[0.98, -0.1], [-0.7, 0.69], [0.45, 0.87]]: s.spot("hearthside", e[0], e[1], 0.0, 0.0)
	# where they are when it rains
	if roof:
		s.spot("hearth", -0.85, -3.35, -0.6, 0.0, {"sit": true, "high": 0.3, "open": false})
		s.spot("hearth", 0.15, -3.3, 0.1, 0.0, {"sit": true, "high": 0.3, "open": false})
		s.spot("hearth", 0.8, -3.0, 0.4, 0.0, {"open": false})
	else:
		s.put("logSeat", -0.25, -2.86, {"sx": 1.5, "sy": 0.72, "sz": 0.72, "r": 0.0, "sink": 0.02, "wide": [1.1, 0.1]})
		for e: Array in [[-1.2, -2.84], [-0.25, -2.84], [0.7, -2.84]]: s.spot("hearth", e[0], e[1], e[0] * 0.6, 0.0, {"sit": true, "high": 0.29, "open": false, "from": s.to(e[0], -2.0)})
	_edge(s)
	# where they go most, and round what stands
	for e: Array in [[0.1, -1.2, 2.5], [-1.6, 0.4, 1.9], [1.2, 1.2, 1.7], [2.4, 0.2, 1.7], [4.5, 0.1, 1.8], [-3.8, -0.6, 1.5], [-2.6, 4.6, 1.75], [2.35, 3.3, 1.2], [0.5, 3.8, 1.2], [-1.0, 2.6, 1.3], [0.9, 2.6, 1.2], [3.6, -2.2, 1.6], [-2.6, -2.9, 1.2], [0.6, 5.0, 0.8], [0.5, 6.0, 0.7], [0.3, 7.0, 0.6]]:
		var p := s.to(e[0], e[1])
		s.worn.append([p.x, p.y, e[2], 1.0])
	# where they lie the grass is flat, or gone
	for e: Array in [[-1.9, -3.4], [-0.7, -3.5], [0.5, -3.5], [1.6, -3.4], [3.2, -3.6], [4.6, -3.0]] if roof else [[-1.9, -3.4], [-0.7, -3.5], [0.5, -3.5], [1.4, -3.4]]:
		var p := s.to(e[0], e[1])
		s.worn.append([p.x, p.y, 1.15, 0.45])
	_wear(s)
	_weeded(s, 5.6, 1.1)

## Her keel up and one side of her on stakes; she lies open to the fire (before her).
static func _boat_over(s: Site, lx: float, lz: float, turned: float) -> void:
	s.put("rowboat", lx, lz, {"ry": turned + PI / 2.0, "rz": 2.1, "wide": [0.5, 1.9], "up": 1.03})
	for side: float in [-1.25, 1.35]:
		var d := Vector2(side, 0.93).rotated(-turned)
		s.put("way_stake", lx + d.x, lz + d.y, {"ry": turned + side * 0.1, "rx": -0.10, "sy": 1.08, "sink": 0.02, "r": 0.09, "top": 1.0})

## What lies in the edge of the wood about them: the snares, one behind another along a hare's way, and dry twigs.
static func _edge(s: Site) -> void:
	var trees := Things.grow_near(s.x, s.z, 21.0).filter(func(g: Dictionary) -> bool: return g.k == "tree" and Vector2(g.x - s.x, g.z - s.z).length() > 8.5)
	trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return Vector2(a.x - s.x, a.z - s.z).length() < Vector2(b.x - s.x, b.z - s.z).length())
	var laid: Array[Vector2] = []
	for g: Dictionary in trees:
		var t := Vector2(g.x, g.z)
		var u := (Vector2(s.x, s.z) - t).normalized()
		var p := t + u.rotated(1.1) * 1.5
		if laid.size() < 3 and not laid.any(func(o: Vector2) -> bool: return o.distance_to(p) < 4.5 or o.distance_to(p) > 15.0) and _free(p, 0.7) and _free(p + u * 0.8, 0.5) and absf(Land.height(p.x, p.y) - Land.height(p.x + u.x, p.y + u.y)) < 0.4:
			laid.append(p)
			s.things.append(Things.put("way_snare", p.x, p.y, {"ry": atan2(u.x, u.y)}) if Things.has("way_snare") else Things.put("propFork", p.x, p.y, {"ry": atan2(u.x, u.y)}))
			s.theirs.append(s.things[-1])
			s.stands("snare", p + u * 0.72, p)
			s.worn.append([p.x + u.x * 0.3, p.y + u.y * 0.3, 0.95, 0.4])
			continue
		var w := t + u * 1.3
		if s.spots.filter(func(o: Array) -> bool: return o[0] == "twigs").size() < 6 and _free(w, 0.5): s.stands("twigs", w, t)

## The ground as their feet have made it, all in one: every sheet of a great island is sent to the card once. As Land.trodden does it, so that no save takes it for what he has painted.
static func _wear(s: Site) -> void:
	var l := Land.land_at(s.x, s.z)
	s.turf = _turf.get_or_add([s.id, s.x, s.z], {})      # laid anew (their roof is up), the turf is what it was the first time
	for e: Array in s.worn:
		var c := Vector2(e[0], e[1])
		var r: float = e[2]
		if e[3] > 0.0:
			for j in range(floori((c.y - r - l.z0) / l.bit) - 1, ceili((c.y + r - l.z0) / l.bit) + 1):
				for i in range(floori((c.x - r - l.x0) / l.bit) - 1, ceili((c.x + r - l.x0) / l.bit) + 1):
					var d := Vector2((i + 0.5) * l.bit + l.x0, (j + 0.5) * l.bit + l.z0) - c
					var w: float = e[3] * (1.0 - smoothstep(r * 0.35, r * 1.15, d.length() + 0.10 * sin(d.angle() * 3.0)))
					var k := (j * l.pw + i) * 4
					if w * 255.0 <= l.paint[k]: continue
					if not s.turf.has(k): s.turf[k] = l.paint.slice(k, k + 4)
					for q in 4:
						l.paint[k + q] = roundi(lerpf(l.paint[k + q], 255.0 if q == 0 else 0.0, w))
						l.own[k + q] = l.paint[k + q]
		for j in range(floori((c.y - r - l.z0) * l.res), ceili((c.y + r - l.z0) * l.res)):
			for i in range(floori((c.x - r - l.x0) * l.res), ceili((c.x + r - l.x0) * l.res)):
				var d := Vector2((i + 0.5) / l.res + l.x0, (j + 0.5) / l.res + l.z0) - c
				if d.length() > r * (0.80 + 0.09 * sin(d.angle() * 3.0 + 1.0) + 0.07 * sin(d.angle() * 7.0)): continue
				l.shade[(j * l.aw + i) * 4 + 1] = 255
				l.shade_own[(j * l.aw + i) * 4 + 1] = 255
	l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))
	l.due = true

## Bushes and high grass have been taken out where they live: so far from their fire, and by each thing.
static func _weeded(s: Site, r: float, by: float) -> void:
	var mid := Vector2(s.x, s.z)
	var gone := func(x: float, z: float) -> bool: return Vector2(x, z).distance_to(mid) < r or s.things.any(func(t: Things.Thing) -> bool: return Vector2(x - t.at.origin.x, z - t.at.origin.z).length() < by)
	for g: Dictionary in Gather.around(s.x, s.z, 14.0): 
		if g.k in ["tree", "grass"] or g.k in Gather.STONE or not gone.call(g.x, g.z): continue
		g.off = true      # nobody has picked it: it is no longer there
		Things.hide(g.thing)
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			for g: int in Things.it._square(s.x + i * Things.SQ, s.z + j * Things.SQ).items[0]:
				if Things._is(Things._list[Things.kind_of[g]].name, Things.SMALL) and gone.call(Things.raw[g * 16 + 9], Things.raw[g * 16 + 11]): Things.it._flag(g, 1, true)

static func _free(p: Vector2, r: float) -> bool:
	return Land.fresh(p.x, p.y) == null and not Things.near(p.x, p.y).any(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(p) < o[2] + r)

# ---------------------------------------------------------------- the two who pick

## A cloth spread in the grass with what they have picked laid out in bunches, a basket on each side of it, and flowers all about: they are why the two are here.
static func _herbs(s: Site) -> void:
	s.lay("way_spread", 0.0, 0.0, {"ry": 0.3, "up": 0.03, "flat": true})
	s.lay("way_flowers", 0.95, 0.25, {"ry": 0.6, "flat": true})
	s.lay("basket", -0.95, 0.5, {"ry": 0.2, "s": 0.9, "flat": true})
	_weeded(s, 1.5, 0.0)
	var mid := s.to(0.1, 0.1)
	s.worn.append([mid.x, mid.y, 1.7, 0.0])
	_wear(s)
	for e: Array in [[0.0, 0.95, 0.0, 0.0], [0.0, -0.95, 0.0, 0.0]]: s.spot("cloth", e[0], e[1], e[2], e[3])
	var F: Array = s.at.get("flowers", [])
	for f: Array in F:
		var p := Vector2(f[0], f[1])
		var from := (Vector2(s.x, s.z) - p).normalized()
		for turn: float in [0.0, 0.9, -0.9, 1.8, -1.8, PI]:
			var q := p + from.rotated(turn) * 0.62
			if not _free(q, 0.4): continue
			s.stands("flower", q, p)
			break
	for a: float in [0.4, 2.6, 4.4]: s.spot("outlook", sin(a) * 4.0, cos(a) * 4.0, sin(a) * 9.0, cos(a) * 9.0)
	# under the nearest thick tree when it rains
	var T := Things.grow_near(s.x, s.z, 19.0).filter(func(g: Dictionary) -> bool: return g.k == "tree")
	T.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _shelter(s, a) < _shelter(s, b))
	if T:
		var t := Vector2(T[0].x, T[0].z)
		var out := (Vector2(s.x, s.z) - t).normalized()
		for turn: float in [-0.5, 0.5]:
			var p := t + out.rotated(turn) * 1.15
			s.stands("hearth", p, p + out.rotated(turn * 0.4), {"open": false})

static func _shelter(s: Site, g: Dictionary) -> float:
	return Vector2(g.x - s.x, g.z - s.z).length() + (0.0 if str(g.sp).begins_with("spruce") or str(g.sp).begins_with("oak") else 9.0)

## The meadow about each place they come to, in patches, thicker toward its middle: there whether they are or not. Only on grass, never on a way, in a stone or in the water.
static func meadow(at: Dictionary, made: Array) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(at.x * 13.0 + at.z)
	var P: Array[Vector2] = []
	for f: Array in at.get("flowers", []): P.append(Vector2(f[0], f[1]))
	for i in 16: P.append(Vector2(at.x, at.z) + Vector2.from_angle(i * 2.4 + r.randf() * 0.6) * (2.4 + 10.5 * sqrt(i / 16.0)))
	for i in P.size():
		var sort := r.randi() % 3
		var wide := r.randf_range(0.7, 1.35)
		for j in r.randi_range(4, 6) if i < P.size() - 16 else r.randi_range(9, 16):
			var p := P[i] + Vector2(r.randfn(0.0, wide), r.randfn(0.0, wide))
			if not _free(p, 0.15) or Vector2(p.x - at.x, p.y - at.z).length() < 1.25: continue
			var l := Land.land_at(p.x, p.y)
			if l == null or Land.worn_on(l, p.x, p.y) > 0.3 or Land.shore_on(l, p.x, p.y) < 6.0 or Land.normal(p.x, p.y).y < 0.84: continue
			made.append(Things.put("flower_%d" % (sort if r.randf() < 0.86 else r.randi() % 3) if r.randf() < 0.93 else "wildHerbs_%d" % (1 + r.randi() % 3), p.x, p.y, {"ry": r.randf() * TAU, "s": r.randf_range(0.9, 1.45)}))

# ---------------------------------------------------------------- what there is to do

## Their ground for the errands: what the things that stand there are good for (src/uses.gd), and the places laid out by hand. In a worker: nothing here changes meanwhile.
static func ground(net: Net, l: Land.Isle, s: Site) -> Errand.Ground:
	var o := Offers.new()
	o.net = net
	o.l = l
	o.g = Errand.Ground.new()
	o.g.net = net
	o.q = {"homes": [], "more": {}, "things": s.uses.map(func(t: Array) -> Array: return t + [Land.high_on(l, t[1], t[2])])}
	o._things()
	for e: Array in s.spots:
		var p: Errand.Place = e[1]
		if not net.is_free(p.x, p.z):      # his hands are to meet it: he goes by the ways as near as they lead, and takes the last step up to it
			var k := net.near(p.x - sin(p.yaw) * 0.35, p.z - cos(p.yaw) * 0.35, 1.0)
			if k < 0: continue
			p.from = net.place(k)
		Offers.add(o.g, e[0], p)
	return o.g
