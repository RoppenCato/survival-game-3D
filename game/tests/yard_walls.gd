extends Bot
## The house of Robin's two pictures (2026-12-29: walls of elm whose bands changed along the wall, two of them half in each other), built again and looked at from where Robin stood.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=yard_walls only=his out=C:/folder

const H := PI / 2
var X := 0.0
var Y := 0.0
var Z := 0.0
var part_ := ""

func play() -> void:
	var only: String = main.args.get("only", "")
	for part in ["his", "rack", "rows", "floors"]:
		if only != "" and only != part: continue
		say("== " + part)
		part_ = part
		Build.clear()
		Builder._deeds = []
		await call("_" + part)
		await step(4)

## A piece where he had it, whatever the game would have chosen itself.
func put(k: String, x: float, y: float, z: float, a := 0.0, v := -1, fits := false) -> Build.Piece:
	var c: Fit.Cut = Fit.at(Build.KIND[k], Vector3(X + x, Y + y, Z + z), a, Build.near(X + x, Z + z, 3.2)) if fits else null
	if c == Fit.NO: return null
	var p := Build.place(k, X + x, Y + y, Z + z, a, 0, c, v)
	if p == null:
		say("!! nothing holds %s at %.1f %.1f %.1f" % [k, x, y, z])
		return null
	p.pop = 1.0
	return p

## His house: nine metres of elm along the one side, planks across the front with the door in them, a porch.
func his() -> void:
	var c := Grounds.spot(4.0, 12.0)
	X = c.x
	Y = c.y + 1.0
	Z = c.z
	for x in [-1, -3, -5, -7]:
		for z in [3, 1, -1, -3, -5, -7]: put("found", x, 0, z)
		put("found", x, 0, -8)
	for x in [-8, 0]: for z in [-1, -3, -5, -7, -8]: put("elmW", x, 0, z, H, 0 if z == -3 else 1)
	for q in [[-7, "wall", 0], [-5, "wall", 2], [-3, "door", 0], [-1, "wall", 1]]: put(q[1], q[0], 0, 0, 0.0, q[2])
	put("elmW", -7, 0, -9, 0.0, 0)
	for x in [-1, -3, -5]: put("elmW", x, 0, -9, 0.0, 1)
	put("post", 0, 0, 4)
	put("post", -8, 0, 4)
	put("half", 0, 0, 3, H)
	for z in [-1, -3, -5, -7, -8]:
		put("roof", -1, 2.8, z, H)
		put("roof", -7, 2.8, z, -H)
		put("roof", -3, 4.8, z, H)
		put("roof", -5, 4.8, z, -H)
	for x in [-1, -3, -5, -7]:      # the gable ends, cut to the slope over them
		for z in [0, -9]:
			put("wall", x, 2.8, z, 0.0, -1, true)
			if x in [-3, -5]: put("wall", x, 5.6, z, 0.0, -1, true)
	put("stair", -3, -2.0, 5.2)

func _his() -> void:
	main.building(false)
	his()
	# as a save from before 2026-12-29 has it: no word of which wall is which, two of them half in each other
	if main.args.has("old"):
		var rows := Build.save().map(func(r: Array) -> Array: return r.slice(0, 7) if r[6] is Array else r.slice(0, 6))
		Build.load_saved(rows)
		for p in Build.parts: p.pop = 1.0
		for p in Build.parts: if p.k == "elmW": say("%s %.1f %.1f  v%d %s %s" % [p.k, p.x - X, p.z - Z, p.v, p.ends, p.K.cut.row().slice(0, 2) if p.K.cut else "whole"])
	await step(30)
	# as he stood outside: some way off the long wall, which goes away to the left of him, the porch to the right
	h().place(Vector3(X - 12.0, 0, Z - 1.0), H)
	await from("outside", Vector3(-15.0, 3.4, 4.4), Vector3(-6.9, 1.3, -1.2))
	# and inside, before the long wall
	h().place(Vector3(X - 5.6, Y, Z - 6.3), -H)
	await from("inside", Vector3(-2.6, 1.9, -6.0), Vector3(-8.0, 1.35, -5.8))
	await from("corner", Vector3(-3.6, 1.7, -4.4), Vector3(-7.8, 1.3, -8.6))
	await from("join", Vector3(-11.0, 1.5, -6.0), Vector3(-8.0, 1.4, -7.2))

const WIDE := [0.3, 0.45, 0.6, 0.8, 1.0, 1.25, 1.5, 1.75, 2.0]

## A piece that stands though nothing holds it, so wide.
func show(k: String, v: int, at: Vector3, w: float, a := 0.0) -> Build.Piece:
	var c := Fit.Cut.new()
	if k.begins_with("floor") and k != "floorS" or w < 1.99:
		c.x0 = -w / 2.0
		c.x1 = w / 2.0
	var p := Build.make(k, at.x, at.y, at.z, a, c if not c.whole() else null)
	p.v = v
	p.h = 100.0
	Build._put(p)
	p.pop = 1.0
	return p

## Every kind of wall and fence in every width, from the front and from behind.
func _rack() -> void:
	main.building(false)
	var c := Grounds.spot(0.0, 30.0)
	X = c.x
	Y = c.y
	Z = c.z
	h().place(Vector3(X, Y, Z + 30.0), 0.0)
	var sets := {"plank": [["wall", 0], ["wall", 1], ["wall", 2]], "clay": [["daub", 0], ["daub", 1], ["daub", 2]], "elm": [["elmW", 0], ["elmW", 1], ["half", 1]], "logs": [["logs", 0], ["logBig", 1], ["stoneT", 0]],
		"low": [["fence", 0], ["wattle", 0], ["rail", 1], ["stoneW", 0]], "doors": [["window", 0], ["window", 1], ["door", 0], ["door", 1]]}
	var only: String = main.args.get("set", "")
	for q: String in sets:
		if only != "" and not q in only.split(","): continue
		Build.clear()
		for i in sets[q].size():
			var x := -7.0
			for w: float in ([2.0] if q == "doors" else WIDE):
				show(sets[q][i][0], sets[q][i][1], Vector3(X + x + w / 2.0 + (i * 3.0 if q == "doors" else 0.0), Y + (0.0 if q == "doors" else i * (3.2 if q != "low" else 1.5)), Z), w)
				x += w + 0.45
		await step(20)
		var high := 4.4 if q != "low" else 2.4
		if q == "doors": high = 1.4
		await from("rack_" + q, Vector3(-0.2, high, 12.5), Vector3(-0.2, high, 0))
		await from("rack_" + q + "_back", Vector3(-0.2, high, -12.5), Vector3(-0.2, high, 0))

## Rows as they are built: two like walls, a corner, a T, a low wall beside a high one, a post at the knot; logs and stone the same.
func _rows() -> void:
	main.building(false)
	var c := Grounds.spot(0.0, 26.0)
	X = c.x
	Y = c.y - 0.04
	Z = c.z
	h().place(Vector3(X, Y, Z + 30.0), 0.0)
	for k: String in ["wall", "daub", "logs", "logBig", "stoneT", "stoneW", "fence", "wattle", "rail"]:
		Build.clear()
		put(k, -3, 0, 0)
		put(k, -1, 0, 0)
		put(k, 1, 0, 0)
		put(k, 2, 0, 1, H)
		put(k, 2, 0, 3, H)
		put(k, 1, 0, 4)
		put(k, -2, 0, -1, H)
		if k in ["wall", "daub"]:
			put("half", -5, 0, 0)
			put("half", -7, 0, 0)
			put("post", -4, 0, 0)
		await step(20)
		await from("row_" + k, Vector3(-3.5, 3.2, 6.5), Vector3(-0.8, 0.9, 0))
		await from("row_" + k + "_out", Vector3(5.6, 2.6, -4.6), Vector3(1.0, 1.1, 0.6))

## Floors and slopes cut in both ways, seen from over them.
func _floors() -> void:
	main.building(false)
	var c := Grounds.spot(0.0, 26.0)
	X = c.x
	Y = c.y + 0.3
	Z = c.z
	h().place(Vector3(X, Y, Z + 30.0), 0.0)
	var z := 0.0
	for k: String in ["floor", "floorE", "floorBig", "floorS"]:
		var side := 0.5 if k == "floorS" else 1.0
		var x := -7.0
		for q: Vector2 in [Vector2(1, 1), Vector2(0.75, 1), Vector2(0.5, 1), Vector2(0.25, 1), Vector2(1, 0.75), Vector2(1, 0.5), Vector2(1, 0.2), Vector2(0.5, 0.5)]:
			var cut := Fit.Cut.new()
			if q.x < 1.0: cut.x1 = side * (q.x * 2.0 - 1.0)
			if q.y < 1.0: cut.z1 = side * (q.y * 2.0 - 1.0)
			var p := Build.make(k, X + x, Y, Z + z, 0.0, cut if not cut.whole() else null)
			p.v = 0
			p.h = 100.0
			Build._put(p)
			p.pop = 1.0
			x += 2.0 * side * q.x + 0.35
		z += 2.4
	await step(20)
	await from("floors", Vector3(-1.0, 8.0, 10.5), Vector3(-1.0, 0, 3.0))

## The eye itself at a place of the house, looking at another.
func from(name_: String, eye: Vector3, to: Vector3) -> void:
	main.free_eye = true
	var o := Vector3(X, Y, Z)
	main.cam.look_at_from_position(o + eye, o + to)
	await step(6)
	main.cam.look_at_from_position(o + eye, o + to)
	if main.hud: main.hud.visible = part_ == "his"
	await pic(name_)
	main.free_eye = false
