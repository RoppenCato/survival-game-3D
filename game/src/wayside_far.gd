class_name WaysideFar
extends RefCounted
## What stands about those who are met in the wild of the south and the north, as src/wayside_sets.gd has home's: the shepherd's stone, the eel fisher's bank, the skald's tree, the herder's fire in the snow, the hole
## in the ice. None of them stays: it comes with them and goes with them. All of it mine.

# ---------------------------------------------------------------- the south

## A stone on the open hill with his sack by it, a heap of stones he has piled up out of the wind in many years, the flock about him.
static func shepherd(s: WaysideSets.Site) -> void:
	s.put("rock_6", 0.0, 0.0, {"ry": 0.6, "sink": 0.04, "r": 0.42, "top": 0.42})
	s.spot("rock", 0.12, 0.04, 0.1, 3.0, {"sit": true, "high": 0.42, "from": s.to(0.12, 0.75)})
	for e: Array in [["rock_2", -0.95, -0.75, 0.3, 0.9, 0.0], ["rock_3", -0.35, -1.05, 1.9, 0.8, 0.0], ["rock_2", 0.35, -1.05, 2.6, 0.85, 0.0], ["rock_3", 0.95, -0.80, 0.9, 0.75, 0.0]]:      # his seat has a back to it
		s.put(e[0], e[1], e[2], {"ry": e[3], "s": e[4], "sink": 0.05, "r": 0.34, "top": 0.25})
	s.lay("sack", 0.86, 0.02, {"s": 0.6, "ry": 0.7, "up": -0.02})
	s.lay("life_jug", -0.72, 0.18, {"ry": 0.4, "flat": true})
	_out(s, 6.0)
	for i in 8:
		var at := Vector2.from_angle(i * 2.4) * (4.0 + 1.0 * i)
		s.spot("herd", at.x, at.y, at.x * 0.2 + sin(i * 2.0) * 4.0, at.y * 0.2 + cos(i * 2.0) * 4.0)
	_flat(s, [[0.1, 0.6, 1.0, 0.35]])

## Where one stands and looks out over them.
static func _out(s: WaysideSets.Site, r: float) -> void:
	for a: float in [0.0, 1.1, 2.3, -1.2, -2.4]:
		var at := Vector2(sin(a), cos(a)) * r
		s.spot("outlook", at.x, at.y, at.x * 3.0 + (2.0 if a > 0.0 else -2.0), at.y * 3.0)

static func _flat(s: WaysideSets.Site, L: Array) -> void:
	for e: Array in L:
		var p := s.to(e[0], e[1])
		s.worn.append([p.x, p.y, e[2], e[3]])
	WaysideSets._wear(s)

## The bank where she stands with her fork: a brown path of trodden mud and reeds through the green, two traps that lie and dry, a basket with a lid, an upturned tub to sit on. Before it (+z) is the land, behind it the water.
static func eels(s: WaysideSets.Site) -> void:
	for i in 9:      # brown where she has stepped
		var t := i / 8.0
		var p := Vector2(sin(t * 5.0) * 0.75, 6.4 * t)
		s.worn.append([s.to(p.x, p.y).x, s.to(p.x, p.y).y, 0.78 - 0.18 * t, 1.0 - 0.35 * t])
	for e: Array in [[0.0, 0.05], [-1.5, -0.35], [1.6, 0.4]]:
		var z := 0.9
		while z > -2.2 and _over(s, e[0], z - 0.35) > 0.10: z -= 0.1      # out to where the bank goes down into the water
		s.spot("mud", e[0], z, e[0] + sin(PI + e[1]) * 2.0, z + cos(PI + e[1]) * 2.0)
		s.worn.append([s.to(e[0], z).x, s.to(e[0], z).y, 0.62, 1.0])
	_flat(s, [[-1.35, 1.95, 1.0, 1.0], [2.0, 2.2, 0.8, 0.7], [1.15, 2.7, 0.6, 0.6]])
	s.lay("way_eelpot", 1.95, 2.05, {"ry": 0.9, "flat": true})
	s.lay("way_eelpot", 2.35, 2.75, {"ry": 1.5, "flat": true, "rz": 0.0})
	s.lay("basket", -1.35, 2.0, {"ry": 0.4, "flat": true})
	s.spot("basket", -0.95, 2.6, -1.35, 2.0)
	s.put("stool", 1.15, 2.55, {"ry": 0.3, "r": 0.24, "top": 0.42})
	s.spot("stool", 1.15, 2.55, 1.0, 6.0, {"sit": true, "high": 0.42, "from": s.to(1.0, 3.2)})
	s.spot("pots", 1.45, 1.75, 1.95, 2.05)
	for i in 3:      # what she has caught today
		var m := _fish("eel", 0.62 + 0.07 * i)
		if m == null: continue
		var p := s.to(-1.35 + 0.02 * i, 2.0 - 0.03 * i)
		m.position = Vector3(p.x, s.ground(-1.35, 2.0) + 0.225 + 0.02 * i, p.y)
		m.rotation = Vector3(0.2, s.yaw + 0.4 + i * 2.1, 0.0)
		s.loose.append(m)
	var up := 0
	for i in 60:      # reeds stand along the water on both sides of where one steps
		var at := Vector2.from_angle(i * 2.4) * (1.6 + 0.085 * i) + Vector2(0.0, -0.6)
		var p := s.to(at.x, at.y)
		var over := _over(s, at.x, at.y)
		if over < 9.0:
			if over < -0.45 or over > 0.16 or absf(at.x) < 1.15 and at.y < 1.6 or up > 13 or Things.near(p.x, p.y).any(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(p) < o[2] + 0.1): continue
			up += 1
			s.put("reeds_%d" % (1 + up % 3), at.x, at.y, {"ry": up * 1.7, "s": 0.8 + 0.12 * (up % 4)})

## How high the bank lies over its own water there.
static func _over(s: WaysideSets.Site, lx: float, lz: float) -> float:
	var p := s.to(lx, lz)
	var w: Variant = Land.fresh(p.x, p.y)
	return 9.0 if w == null else Land.height(p.x, p.y) - float(w)

static func _fish(kind: String, long: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = FishShape.mesh(kind)
	if m.mesh == null: return null
	m.material_override = Fish._fish_mat(kind)
	m.scale = Vector3.ONE * long
	m.visibility_range_end = 40.0
	m.visible = false
	Wayside.it.add_child(m)
	return m

## A log under an oak by the way, his cloak spread in the grass, a jug and a loaf that somebody gave him for the last verse.
static func skald(s: WaysideSets.Site) -> void:
	s.log_(0.15, 1.75, 0.2, 6.0, 1.15)      # the oak itself is nought
	s.lay("iHide_2", -1.30, 2.15, {"ry": 0.5, "s": 0.85, "flat": true, "up": 0.02})
	s.lay("life_jug", 1.12, 2.15, {"ry": 0.8, "flat": true})
	s.lay("life_loaf", 1.36, 1.95, {"ry": 1.9, "flat": true, "up": 0.02})
	s.lay("sack", -1.55, 1.45, {"ry": 0.2, "s": 0.55, "up": -0.02})
	for i in 5: s.spot("pace", sin(i * 1.1 - 2.2) * 3.4, 2.6 + cos(i * 1.1 - 2.2) * 2.2, sin(i * 1.1 - 1.7) * 9.0, 3.0 + cos(i * 1.1 - 1.7) * 9.0)
	_flat(s, [[0.15, 2.35, 1.0, 0.45], [-1.3, 2.1, 0.8, 0.25], [1.2, 2.05, 0.5, 0.35], [0.4, 4.2, 0.9, 0.2]])

# ---------------------------------------------------------------- the north

## She has let her sledge stand and lit a small fire beside it: a pot of tea on it, a hide over the boards to sit on. The herd digs in the snow about her.
static func herder(s: WaysideSets.Site) -> void:
	s.put("cold_sledge_3", -1.25, -0.35, {"ry": 1.25, "r": 0.5, "top": 0.36, "wide": [0.4, 1.0], "mute": true})
	s.lay("iHide_2", -1.25, -0.35, {"ry": 1.25, "s": 0.62, "up": 0.375})
	s.spot("sledge", -1.10, -0.30, 1.2, 0.35, {"sit": true, "high": 0.40, "from": s.to(-0.45, -0.05)})
	s.put("cauldron", 0.55, 0.30, {"ry": 0.8, "s": 0.8, "r": 0.5, "top": 0.45, "mute": true})
	s.burn(0.55, 0.30, 0.6, 0.5)
	for e: Array in [[-0.20, 0.42], [0.95, -0.38]]: s.spot("pot", e[0], e[1], 0.55, 0.30)
	s.spot("hearthside", 0.9, 1.05, 0.55, 0.30)
	s.lay("sack", -2.05, 0.45, {"ry": 0.4, "s": 0.8, "up": -0.02})
	s.lay("way_stack", -2.1, -1.0, {"ry": 0.5, "s": 0.62})
	_out(s, 6.5)
	for i in 8:
		var at := Vector2.from_angle(i * 2.4 + 0.5) * (4.4 + 1.0 * i)
		s.spot("herd", at.x, at.y, at.x * 0.2 + sin(i * 2.0) * 4.0, at.y * 0.2 + cos(i * 2.0) * 4.0)

const HOLE := 0.27               ## metres from the middle of it to its edge

## He sits on a stool behind the hole with a hide against the wind at his back; the bucket stands over against him, the good seat; his sledge, his lantern, and what he has caught.
static func icefisher(s: WaysideSets.Site) -> void:
	var h := s.to(0.0, 0.96)
	if Ice.it and not Ice.in_hole(h.x, h.y): Ice.hole(h.x, h.y, HOLE)
	s.lay("way_icehole", 0.0, 0.96, {"ry": 0.7})
	s.put("stool", 0.0, 0.0, {"ry": 0.2, "r": 0.24, "top": 0.42, "mute": true})
	s.put("way_windhide", -0.05, -0.85, {"r": 0.0})
	for x: float in [-0.75, 0.0, 0.75]:
		var p := s.to(x - 0.05, -0.85 + 0.34 * x * x)
		s.solids.append([p.x, p.y, 0.34, s.ground(0.0, 0.0) + 1.1, -99.0, "way_windhide", s.solids.size()])
	s.put("way_bucket", 0.35, 1.95, {"ry": 1.0, "r": 0.24, "top": 0.38, "mute": true})
	s.put("cold_sledge_3", -2.0, 0.35, {"ry": 0.25, "r": 0.5, "top": 0.36, "mute": true})
	s.lay("sack", -1.95, 0.05, {"ry": 0.4, "s": 0.7, "up": 0.36})
	s.lay("hornLantern", 0.78, 0.50, {"ry": 0.3})
	var l := s.to(0.78, 0.50)
	s.glow = Lights.source(Vector3(l.x, s.ground(0.78, 0.50) + 0.35, l.y), 1.1, 7.0, Lights.HEARTH, 0.55)
	s.glow.bare = true
	for i in 3:
		var m := _fish("burbot", 0.46 + 0.06 * i)
		if m == null: continue
		var p := s.to(-0.72 - 0.10 * i, 0.55 + 0.17 * i)
		m.position = Vector3(p.x, s.ground(0.0, 0.0) + 0.045, p.y)
		m.rotation = Vector3(0.0, s.yaw + 1.2 + 0.25 * i, PI * 0.5)
		s.loose.append(m)
