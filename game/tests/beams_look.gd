extends Bot
## Four houses as he could have built them, looked at from outside at the ordinary eye and from near a corner: a small plank house, a larger log house, one with low roof and gables, one of two rooms round a corner.
## The round timbers (Robin, 2026-12-30: "We need thick round beams so you can actually see them on the edges of the house") are laid where he would lay them; bare=1: the same houses without a single one.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=beams_look out=C:/folder [only=plank,log,low,two] [bare=1] [near=1] [clock=20.5] [season=winter]
## his=C:/copy/of/building_ground.json: what he himself has built there, from all sides.

const H := PI / 2
const W := 2.8
var O := Vector3.ZERO
var bare := false

func play() -> void:
	bare = main.args.has("bare")
	if main.args.has("season"):
		Play.S.season = str(main.args.season)
		Sky3.set_season(str(main.args.season), true)
	if main.args.has("clock"): Yard.hour = float(main.args.clock)
	main.building(false)
	if main.args.has("his"):
		await _his(str(main.args.his))
		return
	for part: String in str(main.args.get("only", "plank,log,low,two")).split(","):
		Build.clear()
		O = Grounds.spot(0.0, 10.0) + Vector3(0, 0.25, 0)
		call("_" + part)
		for p in Build.parts: p.pop = 1.0
		say("%s: %d pieces" % [part, Build.parts.size()])
		await step(12)
		var far: float = {"plank": 8.5, "log": 12.0, "low": 9.5, "two": 11.5}[part]
		var mid := O + (Vector3(1, 0, 1) if part == "two" else Vector3.ZERO)
		for i in 3:
			var a: float = [0.62, -0.75, 2.6][i]
			await tp(mid.x + sin(a) * far, mid.z + cos(a) * far, mid.x, mid.z)
			await secs(0.5)
			await pic("%s_%d" % [part, i], {"pitch": 0.10, "dist": 5.9})
		if main.args.has("near"):
			var c := near_at(part)
			h().place(mid + Vector3(30, 0, 0), 0.0)
			for q: Array in [["corner", Vector3(2.6, 0.4, 2.9), 1.3], ["eaves", Vector3(2.0, -0.6, 2.2), 2.9], ["foot", Vector3(1.7, 1.4, 2.0), 0.1], ["in", Vector3(-2.0, 0.3, -2.2), 1.9]]: await from("%s_%s" % [part, q[0]], O + c + (q[1] as Vector3) + Vector3(0, q[2], 0), O + c + Vector3(0, q[2], 0))

## His own hall, as it stands on the building ground: the two gable ends, the long sides, and close by a corner.
func _his(file: String) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	Build.load_saved(Yard.rows_here(d.built))
	for p in Build.parts: p.pop = 1.0
	say("%d pieces of %d" % [Build.parts.size(), d.built.size()])
	await step(20)
	O = Vector3(Grounds.at.x, Grounds.spot(0, 0).y, Grounds.at.y)
	var mid := O + Vector3(-1.7, 0, 25.6)
	for i in 5:
		var a: float = [0.5, -0.6, PI + 0.5, PI - 0.6, PI / 2.0][i]
		var x := mid.x + sin(a) * 16.0
		var z := mid.z + cos(a) * 16.0
		await tp(x, z, mid.x, mid.z)
		await secs(0.5)
		await pic("his_%d" % i, {"pitch": -0.05, "dist": 5.9})
	h().place(O, 0.0)
	await from("his_corner", O + Vector3(7.5, 2.4, 15.0), O + Vector3(3.3, 3.6, 19.6))
	await from("his_eaves", O + Vector3(8.0, 5.6, 14.6), O + Vector3(3.3, 7.0, 19.6))
	await from("his_peak", O + Vector3(1.5, 11.0, 12.0), O + Vector3(-1.7, 10.4, 19.6))
	await from("his_in", O + Vector3(-1.7, 6.4, 27.0), O + Vector3(-1.7, 7.4, 20.0))

func near_at(part: String) -> Vector3: return {"plank": Vector3(2, 0, 3), "log": Vector3(4, 0, 5), "low": Vector3(2, 0, 3), "two": Vector3(1, 0, 3)}[part]

func from(name_: String, eye: Vector3, to: Vector3) -> void:
	main.free_eye = true
	main.cam.look_at_from_position(eye, to)
	await step(4)
	main.cam.look_at_from_position(eye, to)
	await pic(name_)
	main.free_eye = false

## A piece where he would have it, cut to the room there is.
func put(k: String, x: float, y: float, z: float, a := 0.0, v := -1) -> Build.Piece:
	var at := O + Vector3(x, y, z)
	var c := Fit.at(Build.KIND[k], at, a, Build.near(at.x, at.z, 3.2))
	if c == Fit.NO:
		say("!! no room for %s at %.1f %.1f %.1f" % [k, x, y, z])
		return null
	var p := Build.place(k, at.x, at.y, at.z, a, 0, c, v)
	if p == null: say("!! nothing holds %s at %.1f %.1f %.1f" % [k, x, y, z])
	return p

## A room of walls from x0 to x1 and z0 to z1, its door and windows where they are said to be.
func room(k: String, x0: int, x1: int, z0: int, z1: int, other := {}, y := 0.0) -> void:
	for x in range(x0 + 1, x1, 2):
		for z: int in [z0, z1]: put(other.get(Vector2i(x, z), k), x, y, z)
	for z in range(z0 + 1, z1, 2):
		for x: int in [x0, x1]: put(other.get(Vector2i(x, z), k), x, y, z, H)

func floors(k: String, x0: int, x1: int, z0: int, z1: int, y := 0.0) -> void:
	for x in range(x0 + 1, x1, 2): for z in range(z0 + 1, z1, 2): put(k, x, y, z)

## A roof whose ridge goes along z, `half` pieces up each side.
func roof(k: String, x0: int, x1: int, z0: int, z1: int, up: float, rise := 2.0) -> void:
	var n := (x1 - x0) / 4
	for z in range(z0 + 1, z1, 2): for i in n: for s: int in [-1, 1]: put(k, (x1 + x0) / 2.0 + s * ((x1 - x0) / 2.0 - 1.0 - i * 2.0), up + i * rise, z, H * s)

func _plank() -> void:
	floors("floorP", -2, 2, -3, 3)
	room("wall", -2, 2, -3, 3, {Vector2i(-1, 3): "door", Vector2i(1, 3): "window", Vector2i(2, 0): "window"})
	roof("roof", -2, 2, -3, 3, W)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gable", s, W, z, 0.0 if s > 0 else PI)
	timbers(-2, 2, -3, 3)

func _log() -> void:
	floors("floorP", -4, 4, -5, 5)
	room("logs", -4, 4, -5, 5, {Vector2i(1, 5): "door", Vector2i(-3, 5): "window", Vector2i(4, 0): "window", Vector2i(4, 4): "window"})
	roof("roof", -4, 4, -5, 5, W)
	for z: int in [-5, 5]: for x: int in [-3, -1, 1, 3]: put("logs", x, W, z)
	for z: int in [-5, 5]: for x: int in [-1, 1]: put("logs", x, W * 2, z)
	timbers(-4, 4, -5, 5)

func _low() -> void:
	floors("floorP", -2, 2, -3, 3)
	room("daub", -2, 2, -3, 3, {Vector2i(-1, 3): "door", Vector2i(1, 3): "window", Vector2i(2, 0): "window"})
	roof("roofL", -2, 2, -3, 3, W, 1.0)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gableL", s, W, z, 0.0 if s > 0 else PI)
	timbers(-2, 2, -3, 3, 1.0)

## Two rooms: the greater with its ridge along z, the lesser beside it along x.
func _two() -> void:
	floors("floorP", -3, 1, -3, 3)
	floors("floorP", 1, 5, -3, 1)
	room("elmW", -3, 1, -3, 3, {Vector2i(-2, 3): "door", Vector2i(0, 3): "window", Vector2i(1, 0): "door", Vector2i(-3, 0): "window"})
	for x: int in [2, 4]: for z: int in [-3, 1]: put("window" if x == 4 and z == 1 else "wall", x, 0, z)
	for z: int in [-2, 0]: put("wall", 5, 0, z, H)
	roof("roof", -3, 1, -3, 3, W)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gable", -1 + s, W, z, 0.0 if s > 0 else PI)
	for x: int in [2, 4]: for s: int in [-1, 1]: put("roof", x, W, -1 + s, 0.0 if s > 0 else PI)
	for s: int in [-1, 1]: put("gable", 5, W, -1 + s, H * -s)
	timbers(-3, 1, -3, 3)
	if bare: return
	for z: int in [-3, 1]:
		put("post", 5, 0, z)
		for y: float in [0.0, W]: for x: int in [2, 4]: put("beam", x, y, z)
	for y: float in [0.0, W]: for z: int in [-2, 0]: put("beam", 5, y, z, H)
	for s: int in [-1, 1]: put("rake", 5, W, -1 + s, H * s)

## Posts at the corners, beams along the foot and the top of every wall, and one leaning over each side of the gables.
func timbers(x0: int, x1: int, z0: int, z1: int, rise := 2.0) -> void:
	if bare: return
	for x: int in [x0, x1]: for z: int in [z0, z1]: put("post", x, 0, z)
	for y: float in [0.0, W]:
		for x in range(x0 + 1, x1, 2): for z: int in [z0, z1]: put("beam", x, y, z)
		for z in range(z0 + 1, z1, 2): for x: int in [x0, x1]: put("beam", x, y, z, H)
	for z: int in [z0, z1]: for i in (x1 - x0) / 4: for s: int in [-1, 1]:
		put("rake" if rise > 1.5 else "rakeL", (x0 + x1) / 2.0 + s * ((x1 - x0) / 2.0 - 1.0 - i * 2.0), W + i * rise, z, 0.0 if s < 0 else PI)
