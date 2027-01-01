class_name AslaksYard
extends Node3D
## Old Aslak's yard, by the shore below Brynjasmark (Robin, 2026-12-30: "its better that guy lives around a house that is obvious 'Ship builder person'"). The house, its ground and the path by it are the world's
## (tools/world/aslak.py, by the lot's name); here is what stands about it: a karve half planked on the slip, the log on its trestles, boards laid up to dry, the tar over its fire, a sail out in the wind, his own things
## in his room. And his day: he is here by day, at one thing after another. All of it is mine (Stuart).
##
## at(): where he stands to deal.  near(p): whether somebody is at the yard.  signs(): its sign for the maps, once he has seen the place.

const NAME := "Old Aslak's yard"
const HIS := "Old Aslak"
const SEEN := "aslaks_yard"                        ## Play.S.seen: he has been here
const FLOOR := 3.5                                 ## the trodden floor within, over the sea
## The house: 14 m from here to the east, and 6 m from its open side to the bank behind it. Where it stands is the world's (docs/generated-home.md); all else is laid out from its corner, never turned.
static var WEST: float:
	get: return Spots.at("yard").x
static var NORTH: float:
	get: return Spots.at("yard").y
static var SHIP: Dictionary:
	get: return {"x": WEST + 9.6, "z": NORTH - 7.3, "a": PI, "k": "slip"}
const BUILT := 3.30                                ## her keel, her ribs and half of her sides (Keels.STEPS)
static var LOG: Vector3:                           ## the pine he hews, on two trestles
	get: return Vector3(WEST + 14.3, 0.0, NORTH - 6.5)
static var TAR: Vector2:
	get: return Vector2(WEST + 14.5, NORTH - 11.2)
const DEAL := Vector2(12.2, 2.05)                    ## from the corner: behind his table, he looks out over the ship to the sea
const N := PI
const E := PI / 2.0
const W := -PI / 2.0

## Where he works by day: x, z (from the corner), turned, the work (Ways.DO), what he holds, how often.
const ROUNDS := [[12.2, 2.05, PI, "", "", 0.40], [13.55, -7.2, E, "knock", "adze", 0.24], [11.55, -4.9, W, "knock", "mallet", 0.20], [7.55, 4.1, W, "knock", "mallet", 0.16]]

static var it: AslaksYard
static var _day: Array = []                        ## ROUNDS as places to be at (Folk.Spot)
static var _by_the_fire: Folk.Spot
var _ship: Vessel
var _look := 0.0

static func start() -> void:
	it = null
	_day = []
	_by_the_fire = null
	if not Waters.at_home() or lot() == null: return
	it = AslaksYard.new()
	Main.it.add_child(it)
	it._ship_on_the_slip()
	it._outside()
	it._shed()
	it._room()
	it._chips()

static func tick(real: float) -> void:
	if it: it._tick(real)

## His house, as home water has it, or null.
static func lot() -> Variant:
	for r: Dictionary in Houses.rooms: if r.get("lot") and r.lot.get("name") == NAME: return r.lot
	return null

# ---------------------------------------------------------------- what the others ask for

## Where he stands to deal.
static func at() -> Vector2: return Spots.at("yard") + DEAL

## Whether a place is at his yard: in the house, by the ship or between them.
static func near(p: Vector3) -> bool:
	return it != null and not Cave.inside() and Rect2(WEST - 3.0, NORTH - 15.5, 21.0, 24.0).has_point(Vector2(p.x, p.z))

static func seen() -> bool: return Play.S.seen.has(SEEN)

## For the maps, as Trade.shops() has the merchants'.
static func signs() -> Array:
	return [{"ware": "sign_ship", "x": WEST + 9.6, "z": NORTH - 2.5, "name": NAME, "over": true}] if it != null and seen() else []

func _tick(real: float) -> void:
	_look -= real
	if _look > 0.0: return
	_look = 0.4
	var p: Vector3 = Main.it.hero.p
	var far := Vector2(p.x - SHIP.x, p.z - SHIP.z).length()
	_ship.visible = far < 400.0
	if _ship.visible: _ship.tick(real, far)
	if far < 26.0 and not Cave.inside() and not seen(): Play.S.seen[SEEN] = 1

# ---------------------------------------------------------------- his day

## What he does next, or null where he does as the others do: he sleeps in his own bed, sits by his own hearth early and late, and every other evening by the village's fire.
static func picks(phase: String, wet: bool) -> Folk.Spot:
	if it == null: return null
	if _day.is_empty(): _places()
	if phase == "eve" and not wet and int(Play.S.day.n) % 2 == 1: return _by_the_fire
	if phase != "day" and phase != "noon": return null
	var dry := [0, 3]                                 # under the roof while it rains
	var sum := 0.0
	for i in ROUNDS.size(): if not wet or i in dry: sum += ROUNDS[i][5]
	var u := randf() * sum
	for i in ROUNDS.size():
		if wet and not i in dry: continue
		u -= ROUNDS[i][5]
		if u <= 0.0: return _day[i]
	return _day[0]

static func _places() -> void:
	for q: Array in ROUNDS:
		var s := Folk._here(WEST + q[0], NORTH + q[1], q[2])
		s.work = q[3]
		s.tool = q[4]
		s.role = "elder" if q[3] else ""
		_day.append(s)
	_by_the_fire = Folk._here(TAR.x + 1.75, TAR.y + 0.9, atan2(-1.75, -0.9))
	_by_the_fire.sit = true

## His stroke falls: a chip, and the sound of it down to the landing.
static func strikes(q: Folk.Soul) -> void:
	var p := Vector3(q.x + sin(q.yaw) * 0.55, q.y + 0.95, q.z + cos(q.yaw) * 0.55)
	Bits.burst("chip", p, 4)
	if q.d < 38.0: Vessel.say("ship.adze" if q.tool == "adze" else "ship.rivet", 0.45, randf_range(0.92, 1.08), p)

# ---------------------------------------------------------------- the ship

func _ship_on_the_slip() -> void:
	var g := SHIP.duplicate()
	g.y = 0.0
	Shipyard.lie(g)
	var W_ := Shipyard.ways(g)
	var ways := Main.it.things.one("yardWays")
	ways.transform = W_
	add_child(ways)
	_ship = Vessel.of("karve")
	_ship.lay(BUILT)
	add_child(_ship)
	var T := Shipyard.pose(g, "karve")
	_ship.transform = T
	var M := _ship.M
	for z: float in [-0.36, 0.36]:                    # blocks under her where the rollers end
		var at := T * Vector3(0, Keels.side(M, M.L * z)[4] - 0.01, M.L * z)
		var tall := at.y - Land.height(at.x, at.z) + 0.10
		if tall < 0.25: continue
		var b := Main.it.things.one("yardBlock")
		b.transform = Transform3D(Basis(Vector3.UP, g.a) * Basis.from_scale(Vector3(1, clampf(tall / 0.43, 0.6, 3.2), 1)), at)
		add_child(b)
	for q: Array in M.props:                           # and shores against her sides
		for side: float in [1.0, -1.0]:
			var head := T * Vector3(q[0] * side, q[2], q[1])
			var foot := T * Vector3(q[0] * side + side * 0.9, q[2], q[1])
			foot.y = Land.height(foot.x, foot.z) - 0.10
			var s := Main.it.things.one("yardShore")
			Shipyard._between(s, foot, head + (head - foot).normalized() * 0.05, 0.052)
			add_child(s)
	for q: Array in Keels.hull("karve").solid:
		var at := T * Vector3(0, 0, q[0])
		Things.solid([at.x, at.z, q[1] * 0.85, at.y + M.D - M.draft, -99.0])

# ---------------------------------------------------------------- the place

static func _g(x: float, z: float) -> float: return Land.height(x, z)

## A thing of the house: along from its west end, across from its open side, both in metres; o.up over the floor.
static func _in(n: String, along: float, across: float, turn := 0.0, o := {}) -> Things.Thing:
	var q: Dictionary = o.duplicate()
	q.y = FLOOR + q.get("up", 0.0)
	q.ry = turn
	return Things.put(n, WEST + along, NORTH + across, q)

## Two crossed legs at each end, and what lies in the fork of them.
func _trestle(x: float, z: float, a: float) -> void:
	var y := _g(x, z)
	for s: float in [-1.0, 1.0]:
		Things.put("bBeam_2", x + cos(a) * 0.05 * s, z - sin(a) * 0.05 * s, {"y": y + 0.43, "ry": a, "rz": s * 1.02, "sx": 0.50, "sy": 0.62, "sz": 0.62})
	Things.solid([x, z, 0.34, y + 0.9, -99.0])

## Boards laid up to dry, with laths between so that the wind goes through.
func _boards(x: float, z: float, a: float, wide: int, high: int, long: float) -> void:
	var y := maxf(_g(x + sin(a) * long * 0.38, z + cos(a) * long * 0.38), _g(x - sin(a) * long * 0.38, z - cos(a) * long * 0.38)) + 0.06
	var f := Vector2(sin(a), cos(a))
	var s := Vector2(f.y, -f.x)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 71
	for j in high:
		var up := y + 0.10 + j * 0.115
		for k in 3:
			var c := Vector2(x, z) + f * (k - 1) * long * 0.38
			if j == 0:                                # on blocks, so high that it lies level on the slope
				for t: float in [-1.0, 1.0]:
					var b := c + s * t * wide * 0.10
					Things.put("yardBlock", b.x, b.y, {"y": up + 0.03, "ry": a + 0.2 * t, "sx": 0.42, "sz": 0.42, "sy": maxf(0.4, (up + 0.15 - _g(b.x, b.y)) / 0.43)})
			else: Things.put("bBeam_1", c.x, c.y, {"y": up - 0.02, "ry": a, "sx": wide * 0.15, "sy": 0.28, "sz": 0.3})
		for i in wide:
			var c := Vector2(x, z) + s * (i - (wide - 1) / 2.0) * 0.29 - f * (long / 2.0 + rnd.randf_range(-0.12, 0.12))
			var tone := rnd.randf_range(1.05, 1.28)
			Things.put("hBoard_%d" % rnd.randi_range(1, 5), c.x, c.y, {"y": up + 0.05, "ry": a, "rx": PI / 2.0, "sy": long / 2.4, "sx": 1.04, "c": [tone, tone * 0.97, tone * 0.9]})
	for k in 3:
		var c := Vector2(x, z) + f * (k - 1) * long * 0.33
		Things.solid([c.x, c.y, wide * 0.145, y + 0.1 + high * 0.115, -99.0])

func _outside() -> void:
	# the pine on its trestles, the bark still on it, and his adze struck fast in it
	var a := 0.10
	for s: float in [-1.0, 1.0]: _trestle(LOG.x + sin(a) * 1.25 * s, LOG.z + cos(a) * 1.25 * s, a)
	var y := (_g(LOG.x + sin(a) * 1.25, LOG.z + cos(a) * 1.25) + _g(LOG.x - sin(a) * 1.25, LOG.z - cos(a) * 1.25)) / 2.0
	var tilt := atan2(_g(LOG.x - sin(a) * 1.25, LOG.z - cos(a) * 1.25) - _g(LOG.x + sin(a) * 1.25, LOG.z + cos(a) * 1.25), 2.5)
	var log := Things.put("bigLog", LOG.x, LOG.z, {"y": y + 0.76})
	Things.it.move_thing(log, Transform3D(Basis.from_euler(Vector3(tilt, a, 0.0)) * Basis.from_euler(Vector3(0, E, 0)) * Basis.from_scale(Vector3(0.80, 0.46, 0.46)), Vector3(LOG.x, y + 0.76, LOG.z)), true)
	for t: float in [-1.8, -0.62, 0.0, 0.62, 1.8]: Things.solid([LOG.x + sin(a) * t, LOG.z + cos(a) * t, 0.28, y + 1.0, -99.0])
	# logs that wait for him, boards that dry
	for q: Array in [[3.0, -2.6, 0.0], [3.1, -3.45, 0.0], [2.9, -3.0, 0.62]]:
		var x: float = WEST + q[0]
		var z: float = NORTH + q[1]
		var g := (_g(x - 2.0, z) + _g(x + 2.0, z)) / 2.0
		Things.put("bigLog", x, z, {"y": g + 0.28 + q[2], "ry": 0.03 * q[0] - 0.07, "rz": atan2(_g(x + 2.0, z) - _g(x - 2.0, z), 4.0), "s": 0.92})
	for along: float in [1.4, 3.0, 4.6]: Things.solid([WEST + along, NORTH - 3.0, 0.75, _g(WEST + along, NORTH - 3.0) + 1.2, -99.0])
	_boards(WEST + 16.0, NORTH + 4.4, 0.0, 4, 5, 3.4)
	# the tar
	var t := _g(TAR.x, TAR.y)
	Things.put("cauldron", TAR.x, TAR.y, {"y": t - 0.05, "ry": 0.4, "s": 0.92})
	Things.put("barrel2", TAR.x - 1.55, TAR.y - 0.55, {"ry": 0.6, "r": 0.42, "top": 1.1, "sink": 0.02})
	Things.put("tarPot", TAR.x - 1.0, TAR.y + 0.75, {"ry": 1.1, "s": 1.1})
	Things.put("logSeat", TAR.x + 1.75, TAR.y + 0.9, {"ry": atan2(-1.75, -0.9), "sink": 0.02, "r": 0.3, "top": 0.34})
	Things.put("woodpile", TAR.x + 0.1, TAR.y + 2.35, {"ry": 0.15, "s": 0.8, "r": 0.5, "top": 0.8, "sink": 0.02})
	# rope, a mallet and rivets by her side
	var rx := WEST + 11.75
	var rz := NORTH - 3.5
	Things.put("rope", rx, rz, {"s": 1.5, "rx": -atan(_g(rx, rz + 0.5) - _g(rx, rz - 0.5)), "rz": atan(_g(rx + 0.5, rz) - _g(rx - 0.5, rz))})
	Things.put("choppingBlock", WEST + 11.9, NORTH - 9.9, {"ry": 2.1, "s": 0.8, "r": 0.4, "top": 0.8, "sink": 0.08})
	_sail(WEST + 5.2, NORTH - 6.4)
	# his ship over the path, on the shed's corner post
	Things.put("city_shopsign_ship", WEST + 14.13, NORTH, {"y": 6.10, "ry": E, "s": 1.3})
	# nets by the cove
	var down := Shipyard.down(WEST + 0.4, NORTH - 5.3)
	Things.put("netRack", WEST + 0.4, NORTH - 5.3, {"ry": atan2(down.x, down.y), "r": 0.7, "top": 1.6, "sink": 0.26})
	# a bench to the west, for the evening sun
	Things.put("bench", WEST - 0.45, NORTH + 2.9, {"y": _g(WEST - 0.45, NORTH + 2.9), "ry": W, "r": 0.35, "top": 0.5})

## A sail out to dry between two tall poles, over his ship and down over the cove.
func _sail(x: float, z: float) -> void:
	for s: float in [-1.0, 1.0]:
		var pz := z + s * 2.75
		Things.put("bPost_1", x, pz, {"y": _g(x, pz) - 0.3, "sy": (_g(x, z) + 6.45 - _g(x, pz)) / 2.8, "ry": 0.4 * s})
		Things.solid([x, pz, 0.16, 12.0, -99.0])
	Things.put("bBeam_1", x, z, {"y": _g(x, z) + 6.0, "ry": E, "sx": 2.75, "sy": 0.7, "sz": 0.7})
	Things.put("karveSail", x, z, {"y": _g(x, z) - 0.2, "ry": W})
	for s: float in [-1.12, 1.12]:                     # its sheets, made fast to two stakes
		Things.put("bBeam_1", x + 2.36, z + s, {"y": _g(x, z) + 0.36, "rz": E, "sx": 0.36, "sy": 0.42, "sz": 0.42})
		Things.solid([x + 2.36, z + s, 0.10, _g(x, z) + 0.75, -99.0])

func _shed() -> void:
	# a small boat in for mending, keel down on two trestles, along the back wall
	for along: float in [8.6, 11.4]:
		_in("bBeam_1", along, 4.55, E, {"up": 0.42, "sx": 0.8})
		for across: float in [3.9, 5.2]: _in("bBeam_2", along, across, 0.0, {"up": 0.16, "rz": E, "sx": 0.16})
	_in("rowboat", 10.0, 4.55, E, {"up": 0.71})
	for along: float in [8.3, 10.0, 11.7]: Things.solid([WEST + along, NORTH + 4.55, 0.75, FLOOR + 1.4, -99.0])
	# his bench and his tools on the wall over it
	_in("workbench", 6.42, 4.1, E, {"r": 0.5, "top": 0.95})
	_in("iTools", 6.12, 4.15, E, {"up": 1.62})
	_in("mallet", 6.40, 3.75, 0.8, {"up": 0.97, "rx": E})
	# his table, with what he deals in
	_counter(12.2, 1.30)
	# oars, barrels and rope in the corner
	for i in 4: _in("oar", 13.62, 3.3 + i * 0.24, W, {"rx": -0.13 - 0.02 * (i % 2), "up": 0.13})
	_in("barrel2", 13.3, 5.45, 0.7, {"r": 0.42, "top": 1.1})
	_in("barrel", 12.5, 5.5, 2.0, {"r": 0.36, "top": 0.8})
	_in("rope", 7.0, 5.35, 0.4, {"s": 1.5})
	_in("rope", 7.15, 5.2, 2.4, {"up": 0.12, "s": 1.35})

## His table: three boards on two trestles, and what he deals in on it, turned to whoever comes in.
func _counter(along: float, across: float) -> void:
	for s: float in [-1.0, 1.0]:
		_in("bBeam_1", along + s * 0.72, across, E, {"up": 0.76, "sx": 0.34, "sy": 0.7, "sz": 0.7})
		for t: float in [-1.0, 1.0]: _in("bBeam_2", along + s * 0.72, across + t * 0.27, 0.0, {"up": 0.35, "rz": E, "sx": 0.35, "sy": 0.6, "sz": 0.6})
		Things.solid([WEST + along + s * 0.55, NORTH + across, 0.42, FLOOR + 0.95, -99.0])
	for i in 3: _in("hBoard_%d" % (i * 2 + 1), along - 1.0, across + (i - 1) * 0.265, E, {"up": 0.86, "rx": E, "sy": 0.83, "sx": 1.01, "c": [1.2, 1.15, 1.05]})
	_in("sailcloth", along - 0.62, across + 0.08, 0.35, {"up": 0.89})
	_in("rope", along + 0.0, across + 0.12, 1.0, {"up": 0.90})
	_in("rivets", along + 0.52, across - 0.16, 0.5, {"up": 0.89})
	_in("toyShip", along + 0.62, across + 0.20, 0.3, {"up": 0.89, "s": 1.3})
	_in("adze", along - 0.15, across - 0.22, 1.35, {"up": 0.95, "rx": E})

func _room() -> void:
	_in("table", 3.1, 0.62, 0.0, {"r": 0.4, "top": 0.95})
	_in("stool", 3.1, 1.35, 0.0, {"r": 0.2, "top": 0.47})
	_in("chest", 0.42, 3.5, E, {"r": 0.4, "top": 0.5})
	_in("bench", 2.0, 5.65, N, {"r": 0.3, "top": 0.46})
	_in("shelf", 5.75, 3.6, W, {"r": 0.3, "top": 1.8})
	_in("barrel", 0.5, 5.4, 0.6, {"r": 0.36, "top": 0.8})
	_in("iHide_1", 1.9, 2.1, 0.3, {"up": 0.01})
	_in("iRush_1", 4.2, 4.3, 0.4)
	_in("bucket", 5.6, 5.55, 0.5, {"r": 0.2, "top": 0.4})
	_in("iBand_2", 0.16, 2.0, E, {"up": 2.52})
	_in("iBand_2", 0.16, 4.0, E, {"up": 2.52})
	_in("wallHanging_1", 1.95, 5.84, N, {"up": 2.35})
	_in("toyShip", 3.55, 0.45, 0.4, {"up": 0.745, "s": 1.2})
	_in("hHerb_1", 3.0, 1.0, 0.4, {"up": 2.62})
	_in("hHerb_3", 3.0, 1.35, 1.9, {"up": 2.62})
	_in("iFood_2", 3.0, 2.35, E, {"up": 2.70})

# ---------------------------------------------------------------- chips

## Chips of pine where he hews: round the log, along her side, by his bench.
func _chips() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 1230
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
	var P := [Vector3(-0.5, 0.0, -0.16), Vector3(0.42, 0.10, -0.20), Vector3(0.5, 0.16, 0.12), Vector3(-0.38, 0.02, 0.2)]      # a curl of a shaving, one side up
	for i: int in [0, 1, 2, 0, 2, 3, 2, 1, 0, 3, 2, 0]:
		s.set_custom(0, Color(0.74, 0.62, 0.45, 0.0))
		s.set_normal(Vector3.UP)
		s.add_vertex(P[i])
	var spots := [[LOG.x, LOG.z, 1.2, 2.2, 220], [WEST + 11.6, NORTH - 6.5, 0.8, 3.6, 130], [WEST + 7.5, NORTH - 6.1, 0.6, 3.0, 40], [WEST + 7.6, NORTH + 3.9, 1.0, 1.2, 100]]
	var L: Array[Transform3D] = []
	for q: Array in spots:
		for i in q[4]:
			var x: float = q[0] + rnd.randfn(0.0, 0.5) * q[2]
			var z: float = q[1] + rnd.randfn(0.0, 0.5) * q[3]
			var y := FLOOR if z > NORTH else _g(x, z)
			var k := rnd.randf_range(0.03, 0.09)
			L.append(Transform3D(Basis.from_euler(Vector3(rnd.randf_range(-0.25, 0.25), rnd.randf() * TAU, rnd.randf_range(-0.2, 0.2))) * Basis.from_scale(Vector3(k, k, k * rnd.randf_range(0.6, 1.3))), Vector3(x, y + 0.012, z)))
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = s.commit()
	m.instance_count = L.size()
	for i in L.size(): m.set_instance_transform(i, L[i])
	var g := MultiMeshInstance3D.new()
	g.multimesh = m
	g.material_override = Data.shader("thing", "cull_disabled", ["GRAIN .2", "INK .3"])
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visibility_range_end = 45.0
	add_child(g)
