class_name Yard
## The building ground (Robin, 2026-12-29: "Make me an 'empy flat island with free building on'-option in the main menu so i can just testbuild and give feedback on building"): a flat green island with a beach
## round it, always day and clear, where every piece costs nothing and stands at once. No beast, no quest, nobody else. To the north and the east lie what is awkward to build on: rocks, a hill, a pond, rough ground, trees.
## What he builds is kept between visits in a file of its own (FILE), his games know nothing of it. Its board: src/ui/yard.gd, on Esc. The land and the rest of it: grounds.gd.

const BOARD := "yard"
const GRATIS := true
const FILE := "building_ground.json"
const LEVEL := 1.8               ## how high the flat of it lies over the sea
const HOURS := [[8.0, "Morning"], [11.0, "Midday"], [18.5, "Evening"], [22.8, "Night"]]
const START := Vector3(0.0, 34.0, PI)      ## where he first stands, and which way he faces
## Birch, pine and oak in two loose groups, to build beside and between.
const TREES := [["birch_1", -66.0, -20.0, 1.0, 0.4], ["birch_2", -61.0, -27.0, 0.92, 2.1], ["pine_1", -72.0, -33.0, 1.05, 1.2], ["pine_2", -64.0, -44.0, 1.0, 3.3], ["birch_3", -56.0, -51.0, 0.95, 5.0], ["oak_1", -74.0, -6.0, 1.0, 0.9],
	["pine_3", -50.0, -62.0, 0.95, 4.4], ["birch_1", 22.0, -70.0, 1.0, 1.7], ["pine_1", 28.0, -63.0, 0.9, 2.6], ["oak_2", 74.0, -30.0, 0.95, 2.2]]
## Rocks from what he steps over to what a house would stand on: [name, across, along, size, turn, sunk].
const STONES := [["rockFormation_5", -40.0, -32.0, 3.5, 0.35, 0.55], ["rockFormation_2", -30.5, -40.0, 2.0, 1.4, 0.2], ["boulder_1", -25.0, -29.0, 1.5, 0.2, 0.1], ["boulder_4", -46.0, -22.5, 1.1, 2.4, 0.1], ["boulder_5", -33.0, -22.0, 0.8, 4.0, 0.08],
	["rock_2", -28.0, -23.5, 1.2, 0.8, 0.03], ["rock_5", -38.5, -19.5, 1.1, 2.0, 0.03], ["stump_oak", -52.0, -12.0, 1.0, 0.7, 0.05], ["stump_pine", -46.5, -8.5, 1.0, 2.7, 0.05], ["boulder_3", 57.0, -2.0, 1.2, 1.1, 0.1], ["boulder_6", 69.0, 9.0, 1.0, 3.1, 0.1]]
const HILL := Vector2(-4.0, -62.0)         ## it rises six metres, gently to the south, with a level top
const POND := Vector2(40.0, -48.0)
const ROUGH := Vector2(62.0, 6.0)          ## hummocks and hollows, forty metres across

static var hour := 11.0
static var _wind: FastNoiseLite
static var _save_in := -1.0

static func shape() -> Dictionary:
	_wind = FastNoiseLite.new()
	_wind.seed = 7
	_wind.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_wind.fractal_type = FastNoiseLite.FRACTAL_NONE
	_wind.frequency = 1.0
	return {"name": "The building ground", "side": 320.0, "high": _high, "trees": TREES, "stones": STONES, "lakes": [{"x": POND.x, "z": POND.y, "r": 10.0, "y": LEVEL - 0.30}]}

## How high the ground is at a place from the middle: nought is the sea.
static func _high(p: Vector2) -> float:
	var way := p.angle()
	var shore := 106.0 + 7.0 * _wind.get_noise_2d(cos(way) * 1.3 + 3.0, sin(way) * 1.3) + 2.2 * _wind.get_noise_2d(cos(way) * 4.0, sin(way) * 4.0 + 9.0)
	var d := shore - p.length()
	if d <= 0.0: return d * 0.10 - 0.02
	var y := LEVEL * (1.0 - pow(1.0 - minf(1.0, d / 20.0), 2.0)) + 0.02
	y += 6.0 * smoothstep(27.0, 9.0, (p - HILL).length() * (1.0 if p.y > HILL.y else 1.12)) * smoothstep(4.0, 20.0, d)
	var r := (p - POND).length() + 1.4 * _wind.get_noise_2d(p.x * 0.11, p.y * 0.11)
	if r < 13.0: y = minf(y, LEVEL - 1.75 * (1.0 - pow(minf(1.0, r / 11.5), 2.4)))
	var k := smoothstep(21.0, 13.0, (p - ROUGH).length())
	if k > 0.0: y += k * (0.62 * _wind.get_noise_2d(p.x * 0.11 + 31.0, p.y * 0.11) + 0.30 * _wind.get_noise_2d(p.x * 0.27, p.y * 0.27 + 17.0))
	return y

# ---------------------------------------------------------------- begun, and each frame

static func begin() -> void:
	_save_in = -1.0
	hour = 11.0
	Play.S = Play.fresh()
	Play.S.season = "summer"
	Play.S.seen = {"woke": 1, "bench": 1, "keyTab": 1, "graves": 1}
	Play.S.gear = {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes"}
	Play.S.slots[0] = {"it": "torch", "n": 1}
	Grounds.empty()
	Weather.set_kind("clear")
	var at := START
	var d := read()
	if d:
		Build.load_saved(rows_here(d.get("built", [])))
		if d.get("painted"): Land.paint_back([[Grounds.isle.id, d.painted]])
		hour = d.get("hour", 11.0)
		var b: Variant = d.get("belt")
		if b is Array and b.size() == 6 and b.all(func(q: Variant) -> bool: return Build.KIND.has(q) or Builder.is_brush(q)): Builder.belt = b
		if d.get("him") is Array: at = Vector3(d.him[0], d.him[1], d.him[2])
	Play.S.day.t = hour
	stand(at.x, at.y, at.z)
	Play.wear()
	UI.dirty()
	Main.it.building(true, "floor")      # he comes with the mallet in his hand

## He stands at a place from the middle, on whatever has been built there.
static func stand(x: float, z: float, yaw: float) -> void:
	var p := Grounds.spot(x, z)
	p.y = maxf(p.y, Build.deck(p.x, p.z, p.y + 0.5))
	Main.it.hero.place(p, yaw)
	Main.it.view.yaw = yaw
	Main.it.view.pitch = 0.22
	Main.it.view.y = NAN

static func tick(dt: float) -> void:
	Play.S.day.t = hour      # the hour he has chosen stands
	if _save_in < 0.0: return
	_save_in -= dt
	if _save_in < 0.0: save()

static func over() -> void: save()

# ---------------------------------------------------------------- what is kept

static func path() -> String:
	var a: Dictionary = Main.it.args if Main.it else {"quiet": "1"}
	return "user://" + FILE if not (a.has("quiet") or a.has("bot")) else "%srun%d_%s" % [Play.TRIAL, OS.get_process_id(), FILE]      # a run by script never sees what he has built (tests/bot.gd takes its own away)

## The pieces as Build keeps them, their places from the middle of the island, wherever in the sea it lies.
static func rows() -> Array:
	return Build.save().map(func(q: Array) -> Array:
		q[1] = snappedf(q[1] - Grounds.at.x, 0.001)
		q[3] = snappedf(q[3] - Grounds.at.y, 0.001)
		return q)

static func rows_here(L: Array) -> Array:
	return L.filter(func(q: Variant) -> bool: return q is Array and q.size() > 4).map(func(q: Array) -> Array:
		var o := q.duplicate()
		o[1] += Grounds.at.x
		o[3] += Grounds.at.y
		return o)

static func save() -> void:
	_save_in = -1.0
	if Main.it == null or Main.it.hero == null: return
	var h: Hero = Main.it.hero
	var painted := ""
	for q: Array in Land.painted(): if q[0] == Grounds.isle.id: painted = q[1]
	DirAccess.make_dir_recursive_absolute(path().get_base_dir())
	var f := FileAccess.open(path() + ".new", FileAccess.WRITE)
	if f == null: return
	f.store_string(JSON.stringify({"v": 1, "built": rows(), "painted": painted, "hour": hour, "belt": Builder.belt, "him": [snappedf(h.p.x - Grounds.at.x, 0.01), snappedf(h.p.z - Grounds.at.y, 0.01), snappedf(h.yaw, 0.01)]}))
	f.close()
	DirAccess.rename_absolute(path() + ".new", path())

static func read() -> Dictionary:
	if not FileAccess.file_exists(path()): return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path()))
	return d if d is Dictionary else {}

## All he has built and painted gone; Z brings it back while he is here.
static func clear() -> void:
	Builder.wipe()
	Land.paint_back([])
	save()
