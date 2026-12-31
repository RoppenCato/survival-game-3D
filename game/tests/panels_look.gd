extends "res://tests/beams_look.gd"
## What covers the legs under a floor on posts (Robin, 2026-12-30: "some building pieces that fit well as wall panel for when you build those floors with legs. I like to cover up those legs on some builds"), looked at on houses
## that stand on the slope of the hill and in the rough ground of the building ground.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=panels_look out=C:/folder [only=plank,log,low,two,stone,open,pier] [place=slope,rough,flat,pond,shore] [with=skirt0,skirt1,skirt2,skirt3,skirtS] [up=0.15] [view=around,close,stair,hand,cost] [bare=1] [his=C:/a/copy/of/building_ground.json]

const WHERE := {"flat": Vector2(0.0, 10.0), "slope": Vector2(-4.0, -40.0), "rough": Vector2(62.0, 6.0), "pond": Vector2(40.0, -39.0), "shore": Vector2(0.0, 96.0)}
const DOOR := {"plank": Vector3(-1, 0, 3), "log": Vector3(1, 0, 5), "low": Vector3(-1, 0, 3), "two": Vector3(-2, 0, 3), "stone": Vector3(-1, 0, 3), "open": Vector3(-1, 0, 3), "pier": Vector3(0, 0, 3)}

func play() -> void:
	bare = main.args.has("bare")
	main.building(false)
	if main.args.has("his"):
		await _on_his(str(main.args.his))
		return
	for where: String in str(main.args.get("place", "slope")).split(","):
		for part: String in str(main.args.get("only", "plank")).split(","):
			Build.clear()
			_stand(where, float(main.args.get("up", "0.15")))
			call("_" + part)
			var d: Vector3 = DOOR[part]
			put("stair", d.x, -Build.WALL, d.z + 1.2)
			for with: String in str(main.args.get("with", "none")).split(","):
				for p in Build.parts.duplicate(): if p.K.fam == "U": Build.take(p)
				var n := 0
				if with.begins_with("foot"): n = foot(int(with.right(1)))
				elif with != "none": n = cover(with.rstrip("0123"), int(with.right(1)) if with.right(1).is_valid_int() else -1)
				for p in Build.parts: p.pop = 1.0
				say("%s at %s, %s: %d panels" % [part, where, with, n])
				await step(12)
				for v: String in str(main.args.get("view", "around")).split(","): await call("_see_" + v, "%s_%s_%s" % [part, where, with], d)

## Every open edge of every floor covered, as he would who goes round the house.
func cover(k: String, v := -1) -> int:
	var n := 0
	for q in Build.parts.duplicate():
		if not q.k in Skirts.HOSTS: continue
		for e in Skirts.edges(q):
			for i in Skirts.open(e, Build.near(q.x, q.z, 3.2)):
				var g := Skirts._ghost(k, 0, [], e.at + e.way * (i.x + i.y) / 2.0, e.a, (i.y - i.x) / 2.0)
				if Build.place(k, g.x, g.y, g.z, g.a, 0, g.cut, v) != null: n += 1
	return n

## At the foot of every outer wall on the ground what the wheel would give there for such a look, before the door its stone (up=0.02 for a house on the ground).
func foot(look: int, only := -1) -> int:
	var n := 0
	for q in Build.parts.duplicate():
		if q.K.fam != "W": continue
		var R := Build.near(q.x, q.z, 3.6)
		var e := Skirts.foot_of(q, R, O + (q.at - O) * 2.0)
		if e == null: continue
		var L := Skirts._forms(e, Vector2(-e.half, e.half), null, q, e, Vector2.ZERO, R)
		if L.is_empty() or only >= 0 and n >= only: continue
		Looks.chosen.skirt = [look, 0]
		var f: Array = L[Skirts._pick(L, q, R)]
		var g := Skirts._ghost(f[0], f[1], L, e.at, e.a, e.half)
		if Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, g.v) != null: n += 1
	Looks.chosen.erase("skirt")
	return n

## The house's level: so far over the highest ground under it.
func _stand(where: String, up: float) -> void:
	var c: Vector2 = WHERE[where]
	O = Grounds.spot(c.x, c.y)
	var hi := -1e9
	var lo := 1e9
	for x in range(-4, 5): for z in range(-5, 6):
		var g := Land.height(O.x + x, O.z + z)
		hi = maxf(hi, g)
		lo = minf(lo, g)
	O.y = hi + up
	say("%s: the ground under it from %.2f to %.2f below the floor" % [where, O.y - hi, O.y - lo])

func _see_around(name_: String, _d: Vector3) -> void:
	for i in 4:
		var a: float = [0.62, -0.75, 2.4, 1.5][i]
		await tp(O.x + sin(a) * 9.0, O.z + cos(a) * 9.0, O.x, O.z)
		await secs(0.5)
		await pic("%s_%d" % [name_, i], {"pitch": 0.10, "dist": 5.9})

## At a man's height, by the corners.
func _see_close(name_: String, d: Vector3) -> void:
	var c := Vector3(4 if name_.begins_with("log") else 2, 0, d.z)
	for q: Array in [["a", Vector3(1, 0, 1), Vector3(2.1, 0, 2.6)], ["b", Vector3(-1, 0, 1), Vector3(-2.4, 0, 2.0)], ["c", Vector3(1, 0, -1), Vector3(2.0, 0, -2.4)], ["d", Vector3(-1, 0, -1), Vector3(-2.2, 0, -2.2)]]:
		var to := O + c * (q[1] as Vector3)
		var eye := to + (q[2] as Vector3)
		eye.y = maxf(Land.height(eye.x, eye.z), 0.0) + 1.65
		to.y = maxf((Land.height(to.x, to.z) + O.y) / 2.0, O.y - 1.6)
		h().place(eye + (eye - to) * 1.5, 0.0)      # behind the eye, or what stands between them is thinned out
		await from("%s_%s" % [name_, q[0]], eye, to)

func _see_stair(name_: String, d: Vector3) -> void:
	var to := O + d
	var eye := to + Vector3(2.2, 0, 2.6)
	eye.y = maxf(Land.height(eye.x, eye.z), 0.0) + 1.65
	h().place(eye + (eye - to) * 1.5, 0.0)
	await from("%s_stair" % name_, eye, to + Vector3(0, -0.4, 0))

## A small stone house, and beside it a floor with nothing on it, its corner cut out: panels round an inner corner, a free end, half a floor.
func _stone() -> void:
	floors("floorP", -2, 2, -3, 3)
	room("stoneT", -2, 2, -3, 3, {Vector2i(-1, 3): "door"})
	roof("roof", -2, 2, -3, 3, W)
	for z: int in [-3, 3]: for s: int in [-1, 1]: put("gable", s, W, z, 0.0 if s > 0 else PI)

func _open() -> void:
	for q: Vector2 in [Vector2(-3, 2), Vector2(-1, 2), Vector2(1, 2), Vector2(-3, 0), Vector2(-1, 0), Vector2(-3, -2)]: put("floorP", q.x, 0, q.y)
	put("floorS", 0.5, 0, 0.5)
	put("floorP", 3.0, 0, 1.3)

## A pier out into the pond, for whether they would do under that.
func _pier() -> void:
	O.y = 0.9
	for z in [-2, 0, 2]: put("pier", 0, 0, z)
	put("yardP", 0, 0, 4)

## What they take of the card, seen from 9 m: the same picture with and without them (view=cost).
func _see_cost(name_: String, _d: Vector3) -> void:
	await tp(O.x + sin(0.62) * 9.0, O.z + cos(0.62) * 9.0, O.x, O.z)
	var v := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(v, true)
	await secs(1.0)
	var all := 0.0
	for i in 120:
		await get_tree().process_frame
		all += RenderingServer.viewport_get_measured_render_time_gpu(v)
	say("%s: the card %.2f ms a frame" % [name_, all / 120.0])

## his=C:/a/copy/of/building_ground.json: his own hall, the great logs he hid its legs behind taken away, and panels there instead.
func _on_his(file: String) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	for with: String in str(main.args.get("with", "none")).split(","):
		Build.clear()
		Build.load_saved(Yard.rows_here(d.built))
		O = Vector3(Grounds.at.x, Grounds.spot(0, 0).y, Grounds.at.y)
		if with != "none":
			for p in Build.parts.duplicate(): if p.k == "logBig" and Build.of(p) and p.y < 3.2 and Build.near(p.x, p.z, 1.3).any(func(q: Build.Piece) -> bool: return q.k == "floorP"): Build.take(p)
			say("%s: %d panels" % [with, cover(with.rstrip("0123"), int(with.right(1)) if with.right(1).is_valid_int() else -1)])
		for p in Build.parts: p.pop = 1.0
		await secs(2.5)
		var mid := O + Vector3(-1.7, 0, 25.6)
		for i in 4:
			var a: float = [0.5, PI + 0.5, PI - 0.6, PI / 2.0][i]
			await tp(mid.x + sin(a) * 15.0, mid.z + cos(a) * 15.0, mid.x, mid.z)
			await secs(0.5)
			await pic("his_%s_%d" % [with, i], {"pitch": 0.02, "dist": 5.9})
		h().place(O, 0.0)
		await from("his_%s_corner" % with, O + Vector3(7.5, 2.4, 15.0), O + Vector3(3.3, 2.2, 19.6))

## One in his hand, on its way to an edge beside two that hang (view=hand).
func _see_hand(name_: String, _d: Vector3) -> void:
	await tp(O.x + 5.2, O.z + 1.6, O.x + 2.0, O.z + 0.4)
	for k: String in ["skirt", "skirtS"]:
		for p in Build.parts.duplicate(): if p.K.fam == "U": Build.take(p)
		main.building(true, k)
		main.view.pitch = 0.30
		await secs(0.8)
		if Builder.ghost and Builder.state == "good": click()
		await secs(0.5)
		main.view.yaw += 0.35
		await secs(0.8)
		say("%s: %s %s" % [k, Builder.state, Builder.ghost.at() - O if Builder.ghost else null])
		await pic("%s_hand_%s" % [name_, k])
	main.building(false)
