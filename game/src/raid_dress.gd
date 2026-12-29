class_name RaidDress
extends RefCounted
## What makes a guarded place that place and no other (src/raid_places.gd): fences, fields, graves, what stands in the yard, a church out of one of the houses, sheep in the fold; and the shapes of the loot
## that has no model of its own.

const SILVER := "c4c8ce"
const GOLD := "c49a45"

static var sheep: Array = []
static var _n: Array = []

static func start() -> void:
	sheep = []
	_n = []

## at: the middle of the place in the world. Before the houses are read (RaidGround.dress).
static func build(P: Dictionary, at: Vector2) -> void:
	for q: Array in P.get("props", []):      # [name, x, z, turn, how wide it stands in the way (0: not)]
		_put(q[0], at.x + q[1], at.y + q[2], q[3], q[4] if q.size() > 4 else 0.0)
	for L: Array in P.get("fences", []): _fence(L.map(func(q: Array) -> Vector2: return at + Vector2(q[0], q[1])))
	for q: Array in P.houses: if q.size() > 3 and q[3] == "church": _church(at + Vector2(q[1], q[2]))
	for q: Array in P.get("graves", []): _grave(at + Vector2(q[0], q[1]))
	if P.has("boom"): _boom(at + Vector2(P.boom[0], P.boom[1]), P.boom[2])

static func _put(n: String, x: float, z: float, turn: float, r: float, y: Variant = null) -> void:
	var o := {"ry": turn}
	if y != null: o.y = y
	var t := Things.put(n, x, z, o)
	if t == null or r <= 0.0: return
	var g := Land.height(x, z) if y == null else float(y)
	Things.solid([x, z, r, g + float(Things.box(n)[1][2]), g - 0.5])

## The ground for what grows and what is trodden, once the land is there.
static func paint(P: Dictionary, at: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(P.seed) * 7
	for q: Array in P.get("fields", []):      # [x, z, wide, deep]: furrows, with oats in them
		var k := 0
		var z: float = q[1] - q[3] / 2.0
		while z < q[1] + q[3] / 2.0:
			var x: float = q[0] - q[2] / 2.0
			while x < q[0] + q[2] / 2.0:
				Land.paint(at.x + x, at.y + z, 0.5, "earth")
				if rng.randf() < 0.72: Things.put("tallGrass_%d" % (1 + k % 3), at.x + x + rng.randf_range(-0.2, 0.2), at.y + z, {"ry": rng.randf() * TAU, "s": rng.randf_range(0.8, 1.1), "c": [1.5, 1.22, 0.62]})
				x += 0.75
				k += 1
			z += 1.05
	for q: Array in P.get("graves", []): Land.paint(at.x + q[0], at.y + q[1] + 0.7, 0.55, "earth")

## Posts and two rails: he jumps it (Robin, 2026-12-27).
static func _fence(L: Array) -> void:
	var W := RaidWall.Wood.new()
	for i in L.size() - 1:
		var a: Vector2 = L[i]
		var b: Vector2 = L[i + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 2.1))
		for j in n:
			var p := a.lerp(b, j / float(n))
			var q := a.lerp(b, (j + 1) / float(n))
			var y0 := Land.height(p.x, p.y)
			var y1 := Land.height(q.x, q.y)
			W.log(Vector3(p.x, y0 - 0.3, p.y), Vector3(p.x, y0 + 1.02, p.y), 0.055, 0.045, RaidWall.tone(j), 0.05, 6)
			for up: float in [0.45, 0.86]: W.log(Vector3(p.x, y0 + up + 0.03 * (j % 2), p.y), Vector3(q.x, y1 + up - 0.02, q.y), 0.040, 0.034, RaidWall.tone(j + 2), 0.0, 5)
		var parts := maxi(1, ceili(a.distance_to(b) / 5.0))
		for j in parts:
			var p := a.lerp(b, j / float(parts))
			var q := a.lerp(b, (j + 1) / float(parts))
			var y := maxf(Land.height(p.x, p.y), Land.height(q.x, q.y))
			RaidWall._wall([p.x, p.y, q.x, q.y, 0.08, y + 0.92, y - 1.5, 1.0])
	W.node()

static func _grave(p: Vector2) -> void:
	var y := Land.height(p.x, p.y)
	var W := RaidWall.Wood.new()
	W.board(Vector3(p.x, y + 0.42, p.y), Vector3(0.045, 0.46, 0.025), Basis(Vector3.BACK, 0.05), RaidWall.tone(1))
	W.board(Vector3(p.x, y + 0.62, p.y + 0.03), Vector3(0.22, 0.045, 0.02), Basis(Vector3.BACK, 0.05), RaidWall.tone(2))
	W.node()

# ---------------------------------------------------------------- a church

## What of a house stays when it is a church: its walls, its roof, its lamps.
static func church_keeps(n: String) -> bool: return n.length() > 1 and (n[0] == "b" or n[0] == "h") and n[1] == n[1].to_upper() and not n.begins_with("hHerb") or n in ["iLamp", "lanternWall"] or n.begins_with("iBand") or n.begins_with("iRush")

## at: the middle of the house (10 by 14, its door in the south). Benches, an altar with its lights, a cross on the gable, and the bell in its frame beside it.
static func _church(at: Vector2) -> void:
	var y := maxf(Land.height(at.x, at.y), Things.slab_at(at.x, at.y, Land.height(at.x, at.y) + 0.8))
	for i in 4:
		for s: float in [-1.0, 1.0]: _put("bench", at.x + s * 2.4, at.y + 3.4 - i * 1.6, 0.0, 0.0, y)
	_put("table", at.x, at.y - 5.0, 0.0, 0.7, y)
	_put("rug", at.x, at.y - 3.6, PI / 2.0, 0.0, y + 0.005)
	for s: float in [-1.0, 1.0]:      # tapers on the altar's ends
		var W := RaidWall.Wood.new()
		var p := Vector3(at.x + s * 0.52, y + 0.91, at.y - 5.0)
		W.log(p, p + Vector3(0, 0.05, 0), 0.07, 0.05, Color(GOLD), 0.0, 8)
		W.log(p, p + Vector3(0, 0.30, 0), 0.022, 0.020, Color("efe4c4"), 0.0, 6)
		W.node()
		var f := Flame.make(0.07)
		f.position = p + Vector3(0, 0.30, 0)
		Main.it.add_child(f)
	_n.append(Vector3(at.x, y + 1.5, at.y - 4.7))
	# a cross stands on the gable over the door, where all who come up from the sea see it
	var top := y + 5.2
	for r: Dictionary in Data.home().rooms: if absf((r.x0 + r.x1) / 2.0 - at.x) < 0.5 and absf((r.z0 + r.z1) / 2.0 - at.y) < 0.5: top = r.ridge
	var C := RaidWall.Wood.new()
	C.board(Vector3(at.x, top + 0.85, at.y + 7.2), Vector3(0.075, 1.05, 0.06), Basis.IDENTITY, RaidWall.tone(1))
	C.board(Vector3(at.x, top + 1.20, at.y + 7.2), Vector3(0.48, 0.075, 0.055), Basis.IDENTITY, RaidWall.tone(2))
	# the bell's frame
	var b := Vector2(at.x + 7.6, at.y + 8.8)
	var by := Land.height(b.x, b.y)
	for s: float in [-1.0, 1.0]:
		C.log(Vector3(b.x + s * 1.0, by - 0.4, b.y), Vector3(b.x + s * 0.7, by + 2.5, b.y), 0.10, 0.085, RaidWall.tone(1), 0.0, 8)
		C.log(Vector3(b.x + s * 0.85, by - 0.4, b.y + 0.75), Vector3(b.x + s * 0.72, by + 1.7, b.y), 0.06, 0.05, RaidWall.tone(3), 0.0, 6)
		Things.solid([b.x + s * 0.85, b.y, 0.18, by + 2.4, by - 0.5])
	C.log(Vector3(b.x - 1.0, by + 2.5, b.y), Vector3(b.x + 1.0, by + 2.5, b.y), 0.085, 0.085, RaidWall.tone(0), 0.0, 8)
	for s: float in [-1.0, 1.0]: C.board(Vector3(b.x, by + 2.78, b.y + s * 0.34), Vector3(1.15, 0.025, 0.44), Basis(Vector3.RIGHT, s * 0.62), RaidWall.tone(2))
	C.node()

## The lights in it, once the lamps are up.
static func begin(P: Dictionary, at: Vector2) -> void:
	for p: Vector3 in _n: Lights.source(p, 1.1, 7.0, Color(1.0, 0.80, 0.52), 0.8)
	for q: Array in P.get("sheep", []):
		var b := Beasts.make("sheep", at.x + q[0], at.y + q[1], {"once": true, "home": 5.0, "den": [[at.x + q[0], at.y + q[1]]]})
		sheep.append(b)
	for q: Array in P.get("dogs", []): RaidDog.make(at.x + q[0], at.y + q[1], q[2])

# ---------------------------------------------------------------- the harbour's mouth

## Between the last piles: a beam on two posts with bars hanging from it. A ship does not pass; a man who swims does.
static func _boom(at: Vector2, wide: float) -> void:
	var W := RaidWall.Wood.new()
	for s: float in [-1.0, 1.0]: W.log(Vector3(at.x, -4.0, at.y + s * wide / 2.0), Vector3(at.x, 3.3, at.y + s * wide / 2.0), 0.22, 0.19, RaidWall.tone(1), 0.3, 9)
	W.log(Vector3(at.x, 2.7, at.y - wide / 2.0 - 0.5), Vector3(at.x, 2.7, at.y + wide / 2.0 + 0.5), 0.13, 0.13, RaidWall.tone(3))
	W.log(Vector3(at.x, 1.35, at.y - wide / 2.0), Vector3(at.x, 1.35, at.y + wide / 2.0), 0.06, 0.06, RaidWall.tone(2))
	var n := roundi(wide / 0.42)
	for i in n:
		if i == int(n * 0.6): continue
		var z := at.y - wide / 2.0 + (i + 0.5) * wide / n
		W.log(Vector3(at.x, 2.7, z), Vector3(at.x, 0.62 + 0.12 * ((i * 7) % 3), z), 0.05, 0.045, RaidWall.tone(i), 0.12, 6)
	W.node()

# ---------------------------------------------------------------- the shapes of what is taken

## A thing without a model: made of logs and boards, its foot at 0. null: it has a model.
static func shape(k: String) -> Node3D:
	var W := RaidWall.Wood.new()
	match k:
		"cross":
			W.board(Vector3(0, 0.05, 0), Vector3(0.15, 0.05, 0.10), Basis.IDENTITY, RaidWall.tone(1))
			W.board(Vector3(0, 0.50, 0), Vector3(0.040, 0.42, 0.020), Basis.IDENTITY, Color(SILVER))
			W.board(Vector3(0, 0.66, 0), Vector3(0.235, 0.040, 0.019), Basis.IDENTITY, Color(SILVER))
			for p: Vector2 in [Vector2(0, 0.93), Vector2(-0.24, 0.66), Vector2(0.24, 0.66)]: W.board(Vector3(p.x, p.y, 0), Vector3(0.062, 0.062, 0.022), Basis.IDENTITY, Color(SILVER).darkened(0.12))
			for s: float in [-1.0, 1.0]:
				W.board(Vector3(0, 0.66, s * 0.024), Vector3(0.055, 0.055, 0.012), Basis(Vector3.BACK, PI / 4.0), Color(GOLD))
				W.board(Vector3(0, 0.40, s * 0.021), Vector3(0.018, 0.20, 0.004), Basis.IDENTITY, Color(GOLD))
		"bale":
			var c := [Color("7c3a34"), Color("3f5a78"), Color("d8c9a4"), Color("5f7a4c")]
			for i in 3:
				var x := (i - 1) * 0.27
				W.log(Vector3(x, 0.17, -0.42), Vector3(x, 0.17, 0.42), 0.155, 0.155, c[i], 0.0, 10)
			for i in 2: W.log(Vector3((i - 0.5) * 0.27, 0.42, -0.40), Vector3((i - 0.5) * 0.27, 0.42, 0.40), 0.155, 0.155, c[(i + 3) % 4], 0.0, 10)
			for z: float in [-0.22, 0.22]:
				W.board(Vector3(0, 0.30, z), Vector3(0.44, 0.012, 0.03), Basis.IDENTITY, RaidWall.tone(1))
		"ham":
			W.log(Vector3(-0.42, 0.62, 0), Vector3(0.42, 0.62, 0), 0.028, 0.028, RaidWall.tone(2), 0.0, 6)
			for i in 4:
				var x := -0.30 + i * 0.20
				W.log(Vector3(x, 0.61, 0), Vector3(x, 0.44, 0.01), 0.012, 0.012, Color("cbb68a"), 0.0, 5)
				W.log(Vector3(x, 0.45, 0.0), Vector3(x + 0.01, 0.24, 0.02), 0.045, 0.100, Color("7a3f2c"), 0.0, 9)
				W.log(Vector3(x + 0.01, 0.24, 0.02), Vector3(x + 0.01, 0.12, 0.02), 0.100, 0.045, Color("6b3526"), 0.04, 9)
		"book":
			W.board(Vector3(0, 0.05, 0), Vector3(0.15, 0.045, 0.20), Basis.IDENTITY, Color("6a2a22"))
			W.board(Vector3(0.006, 0.05, 0), Vector3(0.146, 0.032, 0.196), Basis.IDENTITY, Color("e6d8b4"))
			for p: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: W.board(Vector3(p.x * 0.125, 0.10, p.y * 0.175), Vector3(0.026, 0.006, 0.026), Basis.IDENTITY, Color(SILVER))
			W.board(Vector3(0, 0.101, 0), Vector3(0.035, 0.007, 0.035), Basis(Vector3.UP, PI / 4.0), Color(GOLD))
		"box":
			W.board(Vector3(0, 0.12, 0), Vector3(0.22, 0.12, 0.14), Basis.IDENTITY, RaidWall.tone(1))
			W.board(Vector3(0, 0.25, 0), Vector3(0.24, 0.02, 0.16), Basis.IDENTITY, RaidWall.tone(2))
		"hatch":
			for i in 5: W.board(Vector3(-0.36 + i * 0.18, 0.025, 0), Vector3(0.086, 0.025, 0.42), Basis.IDENTITY, RaidWall.tone(i))
			for z: float in [-0.26, 0.26]: W.board(Vector3(0, 0.058, z), Vector3(0.44, 0.014, 0.05), Basis.IDENTITY, RaidWall.tone(1))
			W.log(Vector3(0.30, 0.09, -0.08), Vector3(0.30, 0.09, 0.08), 0.018, 0.018, Color("3a3a3e"), 0.0, 6)
		_: return null
	var i := MeshInstance3D.new()
	i.mesh = W.mesh()
	i.material_override = Main.it.things.mats.held
	return i
