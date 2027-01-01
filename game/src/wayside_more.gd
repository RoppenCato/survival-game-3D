class_name WaysideMore
extends RefCounted
## More of what stands about those who are met in the wild, as src/wayside_sets.gd has the first of them: the goat girl's rock, the charcoal burner's heap, the woodcutter's tree. All of it mine.

# ---------------------------------------------------------------- the goat girl

## Nothing stays there but the stone she sits on: a cup of milk by it, what she has to eat in a sack, her goats about her.
static func goats(s: WaysideSets.Site) -> void:
	s.put("rock_6", 0.0, 0.0, {"ry": 0.15, "s": 1.0, "sink": 0.04, "r": 0.42, "top": 0.42})
	s.put("rock_2", -0.98, 0.10, {"ry": 0.8, "s": 0.8, "sink": 0.02, "r": 0.28, "top": 0.2})
	s.spot("rock", 0.12, 0.04, 0.1, 3.0, {"sit": true, "high": 0.42, "from": s.to(0.12, 0.75)})
	var p := s.to(-0.98, 0.10)
	var cup := s.lay("cup", -0.98, 0.10, {"s": 1.25, "ry": 0.5})
	if cup: cup.position.y = Land.height(p.x, p.y) + 0.8 * 0.235 - 0.02 + 0.045
	s.lay("sack", 0.82, -0.12, {"s": 0.55, "ry": 0.7, "up": -0.02})
	for a: float in [0.0, 1.1, 2.3, -1.2, -2.4]:      # where she leans on her staff and looks out over them, and over the land below
		var at := Vector2(sin(a), cos(a)) * 5.4
		s.spot("outlook", at.x, at.y, at.x * 3.0 + (2.0 if a > 0.0 else -2.0), at.y * 3.0)
	for i in 7:
		var at := Vector2.from_angle(i * 2.4) * (3.0 + 1.1 * i)
		s.spot("herd", at.x, at.y, at.x * 0.2 + sin(i * 2.0) * 4.0, at.y * 0.2 + cos(i * 2.0) * 4.0)
	for i in 5:
		var at := Vector2.from_angle(i * 1.3 + 0.6) * (2.2 + 0.7 * i)
		var q := s.to(at.x, at.y)
		if not WaysideSets._free(q, 0.3): continue
		for j in 3: s.put("flower_%d" % (i % 3), at.x + sin(j * 2.1) * 0.22, at.y + cos(j * 2.1) * 0.22, {"ry": j * 2.0, "s": 1.1})
		s.spot("flower", at.x * 0.8, at.y * 0.8, at.x, at.y)
	var m := s.to(0.1, 0.5)
	s.worn.append([m.x, m.y, 1.0, 0.0])
	WaysideSets._wear(s)

# ---------------------------------------------------------------- the charcoal burner

## The heap in the middle of a black clearing, his hut with its mouth toward it, a pot over a small fire, his stool on one leg, wood for the next heap, and where he cuts his turf.
## White smoke while there is water in the wood; once he has been met and a day has gone, blue and thin: it is done.
static func charcoal(s: WaysideSets.Site, S: Dictionary) -> void:
	var done: bool = S.has("turned")
	var c := Vector2(1.0, -0.5)
	s.put("way_heap", c.x, c.y, {"ry": 0.75, "sink": 0.02, "r": 1.95, "top": 1.2})
	for i in 8:
		var a := i * TAU / 8.0 + 0.2
		if absf(wrapf(a - 0.96, -PI, PI)) < 0.42: continue      # there the log leads up
		var p := c + Vector2(sin(a), cos(a)) * 2.62
		s.spot("heap", p.x, p.y, c.x, c.y, {"up": 0.02})
	# the hut, and he in it with his feet to the door
	var hut := Vector2(-4.35, -2.35)
	var to := (c - hut).normalized()
	s.put("way_hut", hut.x, hut.y, {"ry": atan2(to.x, to.y), "sink": 0.04})
	for a: float in [1.0, 1.9, 2.8, -1.0, -1.9, -2.8]:      # its wall, but for the door
		var w := s.to(hut.x + to.rotated(a).x * 1.35, hut.y + to.rotated(a).y * 1.35)
		s.solids.append([w.x, w.y, 0.42, s.ground(hut.x, hut.y) + 1.5, -99.0, "way_hut", s.solids.size()])
	s.put("strawBed", hut.x - to.x * 0.16, hut.y - to.y * 0.16, {"ry": atan2(to.x, to.y) + PI / 2.0, "s": 0.78, "sy": 0.6, "up": 0.0})
	s.put("iHide_2", hut.x + to.x * 0.1, hut.y + to.y * 0.1, {"ry": atan2(to.x, to.y), "s": 0.62, "up": 0.13, "goes": true})
	s.beds = {"Kolgrim": [hut.x + to.x * 0.72, hut.y + to.y * 0.72, atan2(-to.x, -to.y)]}
	var door := hut + to * 1.95
	s.spot("hearth", door.x, door.y, c.x, c.y, {"sit": true, "high": 0.33})
	s.put("logSeat", door.x, door.y, {"ry": atan2(to.x, to.y), "sx": 0.62, "sink": 0.02, "r": 0.24, "top": 0.33})
	# a small fire of his own
	s.put("cauldron", -2.75, 1.75, {"ry": 1.0, "s": 0.86, "r": 0.5, "top": 0.5, "mute": true, "goes": true})
	s.burn(-2.75, 1.75, 0.6, 0.5)
	for e: Array in [[-2.05, 2.25], [-3.4, 1.15]]: s.spot("pot", e[0], e[1], -2.75, 1.75)
	s.spot("hearthside", -1.85, 1.45, -2.75, 1.75)
	s.log_(-3.75, 2.95, -2.75, 1.75, 1.0)
	# the stool he sleeps on, or does not
	s.lay("way_stool", 3.05, 1.75, {"ry": 0.6})
	s.spot("stool", 3.05, 1.75, c.x, c.y, {"sit": true, "high": 0.45, "from": s.to(3.45, 2.2)})
	# wood for the next one, and what he has raked out of the last
	s.put("stump_pine", 3.95, -1.35, {"ry": 0.4, "s": 0.8, "r": 0.33, "top": 0.48})
	for e: Array in [[3.95, -0.35], [4.9, -1.5]]: s.spot("block", e[0], e[1], 3.95, -1.35, {"tool": "flintAxe"})
	s.put("way_stack", 4.55, -3.05, {"ry": -0.9, "r": 0.45, "top": 0.5})
	s.put("way_stack", 3.75, -3.75, {"ry": -0.55, "r": 0.45, "top": 0.5})
	s.spot("pile", 4.05, -2.62, 4.55, -3.05)
	s.spot("pile", 3.45, -3.0, 3.75, -3.75)
	s.put("charPile", -1.35, -4.35, {"ry": 0.3, "r": 0.5, "top": 0.3})
	for e: Array in [[-0.45, -4.55, 0.9], [-0.1, -4.2, 2.0]]: s.put("sack", e[0], e[1], {"ry": e[2], "s": 0.9, "goes": true})
	s.put("bucket", 2.75, 2.85, {"ry": 0.3, "goes": true})
	# the turf, cut in strips at the clearing's edge
	s.put("way_pit", 0.3, 5.0, {"ry": 1.35, "wide": [0.7, 0.9], "up": 0.04})
	s.put("way_sods", 2.35, 4.35, {"ry": -0.5, "wide": [0.6, 0.2], "up": 0.02})
	for e: Array in [[0.2, 6.35, 0.25, 5.4], [-1.5, 4.7, -0.7, 4.85], [1.75, 5.7, 1.1, 5.3]]: s.spot("turf", e[0], e[1], e[2], e[3])
	for e: Array in [[1.0, -0.5, 3.5], [-2.6, 1.7, 1.6], [-3.4, -1.4, 1.3], [3.7, -1.6, 1.7], [2.7, 1.6, 1.4], [0.7, 3.4, 1.5], [-1.0, -4.0, 1.4], [0.6, 6.6, 1.1], [1.2, 8.0, 0.9]]:
		var p := s.to(e[0], e[1])
		s.worn.append([p.x, p.y, e[2], 1.0])
	WaysideSets._wear(s)
	WaysideSets._weeded(s, 5.0, 1.2)
	var pit := WaysideSets.Site.new()
	var pp := s.to(0.35, 5.1)
	pit.x = pp.x
	pit.z = pp.y
	WaysideSets._weeded(pit, 1.15, 0.2)
	# it smokes whether he is seen or not: one finds him by it
	for e: Array in [[0.0, 0.0, 1.66, 0.85], [0.7, 0.35, 1.3, 0.5], [-0.55, 0.6, 1.25, 0.4]]:
		if done and e[0] != 0.0: continue
		var m := Flame.smoke(e[3] * (0.42 if done else 0.8), false)
		if done:      # thin and blue
			m.material_override = blue()
		Wayside.it.add_child(m)
		var p := s.to(c.x + e[0], c.y + e[1])
		m.position = Vector3(p.x, Land.height(p.x, p.y) + e[2], p.y)
		m.visibility_range_end = 420.0
		s.fixed.append(m)

static var _blue: ShaderMaterial
static func blue() -> ShaderMaterial:
	if _blue == null and Flame._smoke_mat: _blue = Flame._smoke_mat.duplicate()
	return _blue

## Its colour goes with the sky's, as all smoke's does.
static func tick() -> void:
	if _blue == null: return
	var c: Variant = Flame._smoke_mat.get_shader_parameter("smoke_col")
	if c is Vector3: _blue.set_shader_parameter("smoke_col", Vector3(c.x * 0.58, c.y * 0.82, c.z * 1.18))
	_blue.set_shader_parameter("busy", 1.0)

# ---------------------------------------------------------------- the woodcutter

## An old oak with a mouth cut in the side she is to fall to, chips all round her, and the way she will lie kept clear. Once he has been met and a day has gone she is down: a stump, and she beside it with her branches half off.
## If the hero has felled her himself Kalf has another that lies there.
static func woodcutter(s: WaysideSets.Site, S: Dictionary) -> void:
	var T := Vector2(s.at.tree[2], s.at.tree[3]) if s.at.has("tree") else Vector2(s.x, s.z)
	var g := the_tree(T)
	if not g.is_empty(): T = Vector2(g.x, g.z)
	s.tree = g
	s.x = T.x      # everything here is told from her foot
	s.z = T.y
	var F := falls(T, Vector2(sin(s.at.yaw), cos(s.at.yaw)))
	s.yaw = atan2(F.x, F.y)      # +z is the way she falls
	var felled_by_him: bool = not g.is_empty() and g.get("off", false) and not S.has("turned")
	var down: bool = g.is_empty() or felled_by_him or S.has("turned")
	s.down = down
	if not down: _stands(s, g)
	else: _lies(s, g, felled_by_him)
	# what he has with him, off to the side
	var side := 1.0 if WaysideSets._free(s.to(4.4, 0.2), 1.3) else -1.0
	s.log_(4.5 * side, 0.6, 1.6 * side, 1.2, 1.1)
	s.put("sack", 5.3 * side, -0.4, {"ry": 0.8, "s": 0.62})
	s.lay("life_coil", 5.0 * side, 1.55, {"ry": 0.4, "s": 1.1, "up": 0.03})
	s.lay("life_jug", 4.75 * side, -0.25, {"ry": 1.0, "up": 0.115})
	s.put("stump_pine", 3.2 * side, -2.7, {"ry": 0.9, "s": 0.78, "r": 0.32, "top": 0.46})
	for e: Array in [[3.2, -1.72], [4.15, -3.0]]: s.spot("block", e[0] * side, e[1], 3.2 * side, -2.7, {"tool": "flintAxe"})
	s.put("way_stack", 4.9 * side, -4.0, {"ry": -0.8 * side, "r": 0.45, "top": 0.5})
	s.spot("pile", 4.35 * side, -3.6, 4.9 * side, -4.0)
	for e: Array in [[-5.2, -1.4, 0.8], [1.6, -5.4, 0.62], [-3.0, 5.6, 0.7]]:      # he has been here before
		if WaysideSets._free(s.to(e[0], e[1]), 0.8): s.put("stump_pine", e[0], e[1], {"ry": e[0], "s": e[2], "r": 0.3, "top": 0.42})
	for e: Array in [[0.0, 0.0, 2.3, 0.8], [3.6 * side, -2.2, 1.8, 0.9], [4.4 * side, 0.4, 1.4, 0.7], [2.2 * side, -0.6, 1.5, 0.8], [0.0, 3.0, 1.4, 0.4]]:
		var p := s.to(e[0], e[1])
		s.worn.append([p.x, p.y, e[2], e[3]])
	WaysideSets._wear(s)
	WaysideSets._weeded(s, 3.4, 1.0)

static func the_tree(T: Vector2) -> Dictionary:
	var best := {}
	var d := 1.6
	for g: Dictionary in Gather.around(T.x, T.y, 3.0):
		if g.k != "tree" or not str(g.sp).to_lower().begins_with("oak"): continue
		var r := Vector2(g.x, g.z).distance_to(T)
		if r < d:
			d = r
			best = g
	return best

## The way with the most room and the least slope; if two are as good, the one nearer the open side.
static func falls(T: Vector2, open: Vector2) -> Vector2:
	var best := open
	var least := INF
	for i in 24:
		var u := Vector2.from_angle(i * TAU / 24.0)
		var bad := -0.4 * u.dot(open)
		for g: Dictionary in Things.grow_near(T.x + u.x * 5.0, T.y + u.y * 5.0, 6.5):
			var p := Vector2(g.x, g.z) - T
			var along := p.dot(u)
			if g.k == "tree" and p.length() > 0.7 and along > 0.0 and along < 9.0: bad += 3.0 * (1.0 - smoothstep(0.7, 1.8, absf(p.cross(u))))
		var h := Land.height(T.x, T.y)
		for far: float in [2.0, 4.0, 6.0, 8.0]: bad += 1.6 * absf(Land.height(T.x + u.x * far, T.y + u.y * far) - h) / far
		if bad < least:
			least = bad
			best = u
	return best

static func _stands(s: WaysideSets.Site, g: Dictionary) -> void:
	# the mouth on the side she falls to, a third of the way in; behind, a little higher, what he is at now
	var into: Transform3D = g.thing.at.affine_inverse()
	var u := into.basis * Vector3(sin(s.yaw), 0, cos(s.yaw))
	var k := u.length()      # she is not as large as her shape
	var fall := Vector2(u.x, u.z).normalized()
	var shape := Data.mesh(g.thing.name, 0)
	s.cuts = WorkerThreadPool.add_task(func() -> void:
		s.carved = WaysideCut.make(shape, [[fall, 0.50 * k, 0.30 * k, 0.17 * k], [-fall, 0.57 * k, 0.21 * k, 0.28 * k]]), false, "the cut in an oak")
	s.lay("way_chips", 0.0, 0.55, {"ry": 0.4, "flat": true, "up": 0.01})
	s.lay("way_chips", 0.1, -0.7, {"ry": 2.6, "flat": true, "up": 0.01, "s": 0.8})
	# he stands to the side of her, so that his axe comes in from behind: what it bites lies 0.05 to his left and a metre before him
	var bite := Vector2(0.0, -0.40)
	var at := bite + Vector2(1.0, -0.05)      # he looks along -x, his left toward +z, where she falls
	s.spot("trunk", at.x, at.y, at.x - 5.0, at.y, {"open": false})
	for a: float in [1.2, -1.0]:
		var v := Vector2(sin(a), cos(a))
		var p := v * (0.44 / k + 0.47)
		s.spot("bark", p.x, p.y, 0.0, 0.0)
	for e: Array in [[4.6, -3.4], [-4.8, 0.8], [2.6, -5.6]]: s.spot("way_off", e[0], e[1], 0.0, 0.0)

static func _lies(s: WaysideSets.Site, g: Dictionary, his: bool) -> void:
	var from := 0.95
	if not his:
		if not g.is_empty():
			g.off = true
			Things.hide(g.thing)
		s.put("stump_oak", 0.0, 0.0, {"ry": 0.6, "s": 0.96, "r": 0.46, "top": 0.42, "sink": 0.02})
	else: from = 1.5
	# she lies as the ground does, from her foot to her crown
	var a := s.ground(0.0, from + 0.4)
	var b := s.ground(0.0, from + 7.0)
	var up := atan2(b - a, 6.6)
	var y := a - 0.4 * tan(up)
	for i in 6: y = maxf(y, s.ground(0.0, from + 0.6 + i * 1.2) - (0.6 + i * 1.2) * tan(up) - 0.10)
	var p := s.to(0.0, from)
	s.things.append(Things.put("way_oak", p.x, p.y, {"ry": s.yaw - PI / 2.0, "rz": up, "y": y - 0.03}))
	for i in 9:
		var q := s.to(0.0, from + 0.4 + i * 0.85)
		s.solids.append([q.x, q.y, 0.36 - i * 0.018, y + tan(up) * (0.4 + i * 0.85) + 0.70 - i * 0.045, -99.0, "way_oak", i])
	s.lay("way_chips", 0.05, 0.55, {"ry": 0.4, "flat": true, "up": 0.01})
	s.lay("way_chips", -0.6, from + 3.4, {"ry": 1.4, "flat": true, "up": 0.01, "s": 0.8})
	for e: Array in [[-1.12, 2.6], [1.12, 3.2], [-1.10, 4.3], [1.08, 4.9]]: s.spot("limbs", e[0], from + e[1], 0.0, from + e[1])
	s.put("way_lops", -2.7, from + 4.6, {"ry": 0.6, "r": 0.5, "top": 0.4})
	s.put("way_lops", -2.6, from + 5.9, {"ry": 1.1, "s": 0.85, "r": 0.4, "top": 0.35})
	s.spot("lops", -1.95, from + 4.1, -2.7, from + 4.6)
	s.spot("logs", 0.05, from + 1.7, 6.0, from + 1.7, {"sit": true, "high": 0.62 + tan(up) * 1.7 + y - s.ground(0.05, from + 1.7), "from": s.to(1.0, from + 1.7)})
	for e: Array in [[4.6, -3.4], [-4.8, 0.8]]: s.spot("way_off", e[0], e[1], 0.0, 3.0)
