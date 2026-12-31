extends "res://tests/beams_look.gd"
## What a house of his gets by itself, with nothing more on the board: its shades, walls of clay in upright timbers, a smoke hole over the fire and a bed of stones under it (hearths.gd), light in the windows, and the ground trodden round it (trodden.gd).
## Each is laid, taken, saved and read again.
##   T=120 L=600 GODOT="--fixed-fps 60 --headless" LIGHT=1 sh tools/run.sh ground=build bot=lived_test most=100 [only=shades,clay,faces,smoke,hearth,forge,light,ground,saved]
## his=C:/copy.json only=cost: what it costs in his own hall. only=his out=C:/folder (with a window): his hall looked at.

var wrong := 0

func ok(yes: bool, what: String) -> void: if not want(yes, what): wrong += 1

func play() -> void:
	main.building(false)
	O = Grounds.spot(0.0, 10.0) + Vector3(0, 0.25, 0)
	for part: String in str(main.args.get("only", "shades,clay,faces,smoke,hearth,forge,light,ground,saved")).split(","):
		say(part)
		Build.clear()
		Land.paint_back([])
		settled()
		await call("_t_" + part)
	Build.clear()
	Land.paint_back([])
	say("%d not so" % wrong)

func settled() -> void:
	Hearths.now()
	Forge.tick(0.0)
	Trodden.now()

func fire(x: float, z: float, y := 0.0) -> Build.Piece: return put("hearth", x, y, z)

## How many of a shape are drawn beside a fire: its smoke hole, its bed.
func drawn(n: String) -> int:
	var m := Shades.in_sod("smokeHole") if n == "sod" else Shades.mesh(n)
	var c := 0
	for p in Build.parts: if p.k in ["hearth", Forge.KIND]: for q: Array in p.lean.more: c += int(q[0] == m)
	return c

func size_of_hole() -> float:
	for p in Build.parts: for q: Array in p.lean.more: if q[0] == Shades.mesh("smokeHole"): return (q[1] as Transform3D).basis.x.length()
	return 0.0

func smokes() -> int:
	var c := 0
	for p in Build.parts: if p.flame and p.k in ["hearth", Forge.KIND]: for n in p.flame.get_children(): c += int(not n.is_queued_for_deletion())
	return c

func at_(x: float, y: float, z: float, fam: String) -> Build.Piece:
	for p in Build.parts: if p.K.fam == fam and p.at.distance_to(O + Vector3(x, y, z)) < 0.06: return p
	return null

# ---------------------------------------------------------------- the shades and the clay

## How light most of a shape is, 0 to 1: half of all its surface is lighter.
func light_of(n: String) -> float:
	var a := Shades.mesh(n).surface_get_arrays(0)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var L := []
	var all := 0.0
	for t in range(0, I.size(), 3):
		var i := I[t] * 4
		var by := (P[I[t + 1]] - P[I[t]]).cross(P[I[t + 2]] - P[I[t]]).length()
		all += by
		L.append([(c[i] * 0.3 + c[i + 1] * 0.59 + c[i + 2] * 0.11) / 255.0, by])
	L.sort()
	var s := 0.0
	for q: Array in L:
		s += q[1]
		if s > all / 2.0: return q[0]
	return 0.0

## How many of a shape's dark timbers lean: neither upright nor level.
func leaning(n: String) -> int:
	var a := Shades.mesh(n).surface_get_arrays(0)
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var lean := 0
	for t in range(0, I.size(), 3):
		if c[I[t] * 4] > 110: continue
		var s := [P[I[t]], P[I[t + 1]], P[I[t + 2]]]
		var E := [s[1] - s[0], s[2] - s[1], s[0] - s[2]]
		E.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.length() > q.length())
		if E[1].length() > 0.4 and absf(E[0].x) > 0.3 and absf(E[0].y) > 0.3 and absf(E[1].x) > 0.25 and absf(E[1].y) > 0.25: lean += 1      # both long edges of a slip of wood go its own way
	return lean

func _t_shades() -> void:
	var v := {}
	for n: String in ["roundA0", "joined.wall.0", "joined.daub.0", "piece.roof.0", "joined.logs.0"]: v[n] = light_of(n)
	say("   " + str(v))
	ok(v["joined.wall.0"] > v.roundA0 * 1.35, "boards are plainly lighter than the posts beside them")
	ok(v["joined.daub.0"] > v.roundA0 * 1.2, "and so is a wall of clay, its timbers with it")
	ok(v["piece.roof.0"] > v.roundA0 * 1.35, "the thatch is told from the timbers")
	for n: String in ["bayLid3", "bayLid6", "bayRoof3", "bayRoof6"]: ok(light_of(n) < v["joined.wall.0"] * 0.62, "%s: the boards over a pushed wall are stained as the frame: %.2f of the wall's" % [n, light_of(n) / v["joined.wall.0"]])
	for n: String in ["baySill3", "baySill6"]: ok(light_of(n) < light_of("piece.floor.0") * 1.05, "%s is no paler than the floor it goes on: %.2f" % [n, light_of(n) / light_of("piece.floor.0")])
	for n: String in ["bayLid3", "bayRoof3"]:
		var b := Data.mesh(n).get_aabb()
		ok(b.size.y < 0.12, "%s lies flat, thin: %.2f m through" % [n, b.size.y])
	# a smoke hole over sod: its posts and boards brown, what is laid up against them green; it is closed down to the roof on all four sides
	var green := [0, 0]
	var brown := [0, 0]
	var a := Shades.in_sod("smokeHole").surface_get_arrays(0)
	var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]
	var was: PackedByteArray = Data.mesh("smokeHole").surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	for i in range(0, c.size(), 4):
		var straw := int(was[i + 3] > 64)
		if c[i + 1] > c[i] * 0.93: green[straw] += 1
		elif c[i] > c[i + 1] * 1.05: brown[straw] += 1
	ok(green[0] < 5 and brown[1] < green[1] * 0.02, "on turf its straw is sod and its wood is wood: %s green, %s brown" % [green, brown])
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var low := 9.0
		for q in V: if q.x * d.x + q.z * d.y > (0.53 if d.x else 0.32) and absf(q.x * d.y + q.z * d.x) < 0.25 and q.y < low: low = q.y
		ok(low < 0.1, "closed down into the roof toward %s: %.2f" % [d, low])

func _t_clay() -> void:
	for i in 3:
		var p := put("daub", -2.0 + i * 2.0, 0, 0, 0.0, i)
		ok(p != null, "clay wall %d is laid" % i)
	var k := Build.save()
	for p: Build.Piece in Build.parts.duplicate(): Build.take(p)
	ok(Build.parts.is_empty(), "taken")
	Build.load_saved(JSON.parse_string(JSON.stringify(k)))
	ok(JSON.stringify(Build.save()) == JSON.stringify(k), "and read again they are the same three")
	for i in 3: ok(leaning("joined.daub.%d" % i) == 0, "no slanting timber in look %d" % i)
	ok(leaning("piece.gable.0") > 0, "(a gable's are found: %d)" % leaning("piece.gable.0"))

# ---------------------------------------------------------------- the fire

## Where there is floor before and behind it a door looks out as the wall beside it does, whichever plank wall that is and though every other of those stands turned for its knots.
func _t_faces() -> void:
	var bad := []
	for v in 3: for x: int in [0, 2]:
		Build.clear()
		floors("floorP", x - 2, x + 2, -2, 2)
		for k: String in ["wall", "door"]:
			var at := O + Vector3(x - 1 if k == "wall" else x + 1, 0, 0)
			var g := Snap._ghost(k, at, 0.0, 0.0)
			Looks.chosen = {"wall": [v, 0]}
			Looks.put(g, Build.KIND[k], O + Vector3(x, 0, 5) if k == "wall" else O + Vector3(x, 0, -5), false)
			var p := Build.place(k, at.x, at.y, at.z, g.a, 0, null, g.v)
			if k == "door" and cos(p.a) < 0.0: bad.append([v, x])
	Looks.chosen = {}
	ok(bad.is_empty(), "a door between two floors looks where the wall beside it does: %s" % [bad])

func _t_smoke() -> void:
	_plank()
	settled()
	ok(drawn("smokeHole") == 0 and smokes() == 0, "a house without a fire has no smoke hole")
	var f := fire(0, 0)
	settled()
	ok(drawn("smokeHole") == 1, "with one it has one: %d" % drawn("smokeHole"))
	ok(smokes() == 1, "and it smokes: %d" % smokes())
	var ridge := Hearths.ridge_over(Hearths._on(f))
	ok(not ridge.is_empty() and absf(ridge.at.y - O.y - W - 2.0) < 0.6, "on the ridge")
	ok(absf(ridge.wide - 4.0) < 0.6 and absf(size_of_hole() - Hearths.SMALL) < 0.01, "a house %.1f m wide has the smaller one: %.2f" % [ridge.wide, size_of_hole()])
	var r := at_(1, W, 0, "R")
	Build.take(r)
	settled()
	ok(drawn("smokeHole") == 0, "the roof opened over the fire: none")
	put("roof", 1, W, 0, H)
	settled()
	ok(drawn("smokeHole") == 1, "closed again: one")
	Build.take(f)
	settled()
	ok(drawn("smokeHole") == 0 and smokes() == 0, "the fire taken: gone")
	Build.clear()
	_log()
	f = fire(0, 0)
	settled()
	ridge = Hearths.ridge_over(Hearths._on(f))
	ok(absf(ridge.wide - 8.0) < 0.6 and absf(size_of_hole() - 1.0) < 0.01, "one %.1f m wide the whole one: %.2f" % [ridge.wide, size_of_hole()])
	# of sod
	Build.clear()
	floors("floorP", -2, 2, -3, 3)
	room("wall", -2, 2, -3, 3)
	roof("roofT", -2, 2, -3, 3, W)
	fire(0, 0)
	settled()
	ok(drawn("sod") == 1, "over a roof of turf it is of turf")
	for v: int in [2, 0]:      # a house six metres wide, its topmost metre of short roof pieces: of turf, of thatch
		Build.clear()
		floors("floorP", -3, 3, -3, 3)
		room("wall", -3, 3, -3, 3)
		for z: int in [-2, 0, 2]: for s: int in [-1, 1]:
			put("roofT" if v else "roof", s * 2, W, z, H * s)
			put("roofS", s * 0.5, W + 2, z, H * s, v)
		fire(0, 0)
		settled()
		ridge = Hearths.ridge_over(Hearths._on(fire(1, 0)))
		ok(drawn("sod" if v else "smokeHole") == 1 and drawn("smokeHole" if v else "sod") == 0, "short pieces at the top, %s: the same over them" % ("turf" if v else "thatch"))
		ok(not ridge.is_empty() and absf(ridge.wide - 6.0) < 0.8, "and all of its width is seen: %.1f" % ridge.get("wide", 0.0))
	# low roofs
	Build.clear()
	_low()
	fire(0, 0)
	settled()
	ok(drawn("smokeHole") == 1, "and a low roof has one")
	# out of doors, under a loft, under a point
	Build.clear()
	fire(0, 0, -0.25)
	settled()
	ok(drawn("smokeHole") == 0, "none in the open")
	Build.clear()
	floors("floorP", -2, 2, -2, 2)
	room("wall", -2, 2, -2, 2)
	for q: Array in [[-1, 1, -H], [1, 1, 0.0], [1, -1, H], [-1, -1, PI]]: put("roofO", q[0], W, q[1], q[2])
	fire(0, 0)
	settled()
	ok(drawn("smokeHole") == 0 and drawn("smokeHat") == 1 and smokes() == 1, "where four slopes meet in a point it has a hat instead")
	Build.clear()
	room("wall", -2, 2, -3, 3)
	floors("floorP", -2, 2, -3, 3)
	floors("floorP", -2, 2, -3, 3, W)
	room("wall", -2, 2, -3, 3, {}, W)
	roof("roof", -2, 2, -3, 3, W * 2)
	fire(0, 0)
	settled()
	ok(drawn("smokeHole") == 0, "none where a floor lies between")

func _t_hearth() -> void:
	fire(0, 0, -0.25)
	settled()
	ok(drawn("hearthOne") == 0, "on bare ground it is as he laid it")
	Build.clear()
	floors("floorP", -4, 4, -7, 7)
	var a := fire(0, 0)
	settled()
	ok(drawn("hearthOne") == 1, "on boards it has a bed")
	var b := fire(0, 3)
	var c := fire(0, -3)
	settled()
	ok(drawn("hearthOne") == 0 and drawn("hearthEnd") == 2 and drawn("hearthMid0") + drawn("hearthMid1") == 6, "three in a row have one long one: %d ends, %d between" % [drawn("hearthEnd"), drawn("hearthMid0") + drawn("hearthMid1")])
	Build.take(a)
	settled()
	ok(drawn("hearthOne") == 2 and drawn("hearthEnd") == 0, "the middle one taken: two of their own")
	a = fire(0, 0)
	settled()
	ok(drawn("hearthEnd") == 2, "and laid again: one")
	put("table", 0, 0, 1.5)
	settled()
	ok(drawn("hearthEnd") == 2 and drawn("hearthOne") == 1, "a table between two of them parts them: %d ends, %d alone" % [drawn("hearthEnd"), drawn("hearthOne")])
	Build.clear()
	floors("floorP", -2, 2, -3, 3)
	room("wall", -2, 2, -3, 3)
	a = put("hearth", 1.15, 0, 0)
	settled()
	var w := 0.0
	if a: for q: Array in a.lean.more: if q[0] == Shades.mesh("hearthOne"): w = (q[1] as Transform3D).basis.x.length() * Hearths.SIDE
	ok(a != null and w > 0.0 and w < 0.86, "near a wall it is as small as it must be: %.2f" % w)
	ok(Build.built(O.x + 0.0, O.z + 0.9, O.y + 0.5) < O.y + 0.1, "and one walks on it as on the floor")

# ---------------------------------------------------------------- the light

func its_lights() -> Array:
	var n := Lights.sources.size()
	Forge.lights()
	var S := Lights.sources.slice(n)
	for s: Lights.Source in S: Lights.drop(s)
	return S

## A smith's hearth: its coals and those in the furnace's mouth say that they glow, it has a light of its own without shadows, and its smoke goes out through the ridge; it is no fire for cooking.
func _t_forge() -> void:
	for n: String in ["smithHearth", "furnace"]:
		var c: PackedByteArray = Build.shape_of(n, 0).surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
		var g := 0
		var hot := 0
		for i in range(0, c.size(), 4):
			if c[i + 3] == Shades.EMBER:
				g += 1
				if c[i] - c[i + 2] > 90: hot += 1
		ok(g > 100 and hot > g / 5, "%s: %d corners glow, %d of them hot" % [n, g, hot])
	_low()
	settled()
	var p := put("smithHearth", -1.0, 0, -1.6)
	settled()
	var S := its_lights()
	ok(S.size() == 1 and S[0].bare and S[0].under and S[0].day < 0.6 and S[0].at.distance_to(p.at) < 1.4, "one light, no shadows, less by day")
	ok(Build.fires().is_empty(), "it is no fire of his")
	ok(drawn("smokeHole") == 1 and smokes() == 1, "a hole in the ridge and smoke: %d %d" % [drawn("smokeHole"), smokes()])
	fire(-1.0, 0)
	settled()
	ok(drawn("smokeHole") == 1, "a fire beside it: one for both: %d" % drawn("smokeHole"))
	Build.take(p)
	settled()
	ok(its_lights().is_empty(), "taken: its light is gone")
	Build.clear()
	settled()
	put("smithHearth", 0, -0.25, 0)
	settled()
	ok(drawn("smokeHole") == 0 and smokes() == 0, "in the open no hole and no smoke of a house")

func _t_light() -> void:
	_plank()
	settled()
	ok(Hearths.lit.is_empty(), "no light, no window that shines")
	var f := fire(0, 0)
	settled()
	ok(Hearths.lit.size() == 2 and Hearths.panes.visible, "a fire within: both windows: %d" % Hearths.lit.size())
	for t in Hearths.lit: ok((t.origin - O + t.basis.z * 2.0).length() > (t.origin - O).length(), "it looks out")
	ok(Hearths._shine.size() == Hearths.lit.size() or Lights.it == null, "and light falls out of each")
	Build.take(f)
	settled()
	ok(Hearths.lit.is_empty() and (Hearths.panes == null or not Hearths.panes.visible), "the fire taken: dark")
	# two rooms: a wall between them with a door in it
	Build.clear()
	_two()
	fire(-1, -1)
	settled()
	var n := Hearths.lit.size()
	ok(n > 0 and Hearths.lit.all(func(t: Transform3D) -> bool: return t.origin.x - O.x < 1.5), "a fire in the one room lights only its own: %d" % n)
	put("lampP", 3, 0, -1)
	settled()
	ok(Hearths.lit.size() == n + 1, "and a lamp in the other that one's: %d" % Hearths.lit.size())

# ---------------------------------------------------------------- the ground

func bits(L: Array) -> int:
	var l := Land.land_at(O.x, O.z)
	var a: PackedByteArray = l.paint if L == [0] else l.shade
	return hash(a)

func earth(x: float, z: float) -> int:
	var l := Land.land_at(O.x + x, O.z + z)
	return l.paint[(int((O.z + z - l.z0) / l.bit) * l.pw + int((O.x + x - l.x0) / l.bit)) * 4]

func grass_gone(x: float, z: float) -> int:
	var l := Land.land_at(O.x + x, O.z + z)
	return l.shade[(int((O.z + z - l.z0) * l.res) * l.aw + int((O.x + x - l.x0) * l.res)) * 4 + 1]

func quiet() -> void:
	await step(4)      # the floors' own bare ground (Build._trim)
	settled()
	await step(2)

func _t_ground() -> void:
	await quiet()
	var was := [bits([0]), bits([1])]
	var saved := JSON.stringify(Land.painted())
	_plank()
	await quiet()
	say("   earth beside a wall %d, before the door %d, four metres off %d; grass gone beside it %d" % [earth(2.4, -1.5), earth(-1, 4.0), earth(6.5, 0), grass_gone(2.5, -1.5)])
	ok(earth(2.4, -1.5) > 25 and grass_gone(2.5, -1.5) > 60, "trodden along the wall")
	ok(earth(-1, 4.0) > 120, "bare before the door")
	ok(earth(6.5, 0) == 0, "and not farther off")
	for x: float in [-1.6, 0.0, 1.6]: ok(grass_gone(x, 0) == 255, "no grass under the floor")
	ok(JSON.stringify(Land.painted()) == saved, "nothing of it is in the save")
	var one := [bits([0]), bits([1])]
	var k := Build.save()
	Build.take(at_(2, 0, 0, "W"))
	put("window", 2, 0, 0, H)
	await quiet()
	ok(one == [bits([0]), bits([1])], "a wall taken and laid again: the ground is the same")
	Build.clear()
	await quiet()
	ok(was == [bits([0]), bits([1])], "the house gone: as it was before it")
	Build.load_saved(JSON.parse_string(JSON.stringify(k)))
	Land.paint_back([])
	await quiet()
	ok(one == [bits([0]), bits([1])], "and read out of a save the same")
	# his own paint
	Paint.size.r = 1.1
	Paint.stroke(null, Vector2(O.x - 1, O.z + 4.0), "gravel")
	Paint.stroke(null, Vector2(O.x + 2.8, O.z - 1.5), "grass")
	await quiet()
	ok(Land.kind_at(O.x - 1, O.z + 4.0) == "gravel" and earth(2.6, -1.5) == 0, "what he paints there stays, grass too")
	Build.take(at_(1, 0, 3, "W"))
	put("window", 1, 0, 3)
	await quiet()
	ok(Land.kind_at(O.x - 1, O.z + 4.0) == "gravel" and earth(2.6, -1.5) == 0, "and when something is laid beside it")
	var p: Array = JSON.parse_string(JSON.stringify(Land.painted()))
	k = Build.save()
	Build.clear()
	Land.paint_back([])
	await quiet()
	ok(was == [bits([0]), bits([1])], "all gone, all as before")
	Build.load_saved(JSON.parse_string(JSON.stringify(k)))
	Land.paint_back(p)
	ok(Land.painted()[0][1] == p[0][1], "saved again at once it is the same")
	await quiet()
	ok(Land.kind_at(O.x - 1, O.z + 4.0) == "gravel" and earth(2.6, -1.5) == 0 and earth(-2.5, 0) > 25, "and read again his is his, the rest is trodden")
	ok(Land.painted()[0][1] == p[0][1], "and the same in the next save")
	# a stair
	Build.clear()
	Land.paint_back([])
	put("floorP", 0, 1.0, 0)
	put("stair", 0, 0, 2.0)
	await quiet()
	var s: Build.Piece = null
	for q in Build.parts: if q.K.fam == "S": s = q
	if s:
		var foot := s.X * Vector3(0, 0, s.K.s[0].z + 0.5) - O
		ok(earth(foot.x, foot.z) > 120, "bare at the foot of a stair: %d" % earth(foot.x, foot.z))
	else: ok(false, "a stair stands")

# ---------------------------------------------------------------- all of it out of a save

func all_of() -> Array:
	var L := []
	for p in Build.parts:
		if p.k == "hearth": L.append([p.at.snapped(Vector3.ONE * 0.01), p.lean.more.map(func(q: Array) -> Array: return [q[0].get_instance_id(), (q[1] as Transform3D).origin.snapped(Vector3.ONE * 0.01)]), p.flame.get_child_count()])
	L.sort_custom(func(a: Array, b: Array) -> bool: return str(a[0]) < str(b[0]))
	var w := Hearths.lit.map(func(t: Transform3D) -> Vector3: return t.origin.snapped(Vector3.ONE * 0.01))
	w.sort()
	return [L, w, bits([0]), bits([1])]

func _t_saved() -> void:
	_log()
	for z: int in [-2, 0, 2]: fire(0, z)
	put("torch", 3, 0, 4)
	await quiet()
	var was := all_of()
	var k: Array = JSON.parse_string(JSON.stringify(Build.save()))
	ok(was[0].size() == 3 and drawn("hearthEnd") == 2 and drawn("smokeHole") > 0 and was[1].size() == 3, "a log house with a long hearth, %d smoke holes and %d windows alight" % [drawn("smokeHole"), was[1].size()])
	ok(not JSON.stringify(k).contains("smokeHole") and k.size() == Build.parts.size(), "none of it is in the save")
	Build.clear()
	Build.load_saved(k)
	await secs(2.0)      # by itself, as in the game
	ok(str(all_of()) == str(was), "read again it comes by itself, the same")
	if str(all_of()) != str(was): say("     %s\n     %s" % [was, all_of()])
	Build.clear()
	await secs(1.0)
	ok(Hearths.lit.is_empty() and not Hearths.panes.visible, "and all goes with it")

# ---------------------------------------------------------------- his own hall

func _hall() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(main.args.his)))
	Build.load_saved(Yard.rows_here(d.built))

func _t_cost() -> void:
	for go_ in 3:
		var t := Time.get_ticks_usec()
		_hall()
		var a := Time.get_ticks_usec()
		var worst := {"hearths": 0, "trodden": 0}
		var all := {"hearths": 0, "trodden": 0}
		var frames := 0
		for i in 200:
			var b := Time.get_ticks_usec()
			Hearths.tick(1.0 / 60.0)
			var c := Time.get_ticks_usec()
			Trodden.tick(1.0 / 60.0)
			var e := Time.get_ticks_usec()
			for q: Array in [["hearths", c - b], ["trodden", e - c]]:
				worst[q[0]] = maxi(worst[q[0]], q[1])
				all[q[0]] += q[1]
			if maxi(c - b, e - c) > 40: frames = i
			for p in Build.parts: p.pop = -1.0
		say("%d pieces stand after %.0f ms; then hearths %.1f ms in all, the worst frame %.2f; ground %.1f in all, the worst %.2f; done by frame %d; %d lit, %d fires" % [Build.parts.size(), (a - t) / 1000.0, all.hearths / 1000.0, worst.hearths / 1000.0, all.trodden / 1000.0, worst.trodden / 1000.0, frames, Hearths.lit.size(), Build._burning.size()])
		Build.clear()
		settled()

func _t_his() -> void:
	_hall()
	O = Vector3(Grounds.at.x, Grounds.spot(0, 0).y, Grounds.at.y)
	var mid := O + Vector3(-1.7, 0, 25.6)
	var y := Build.floor_at(mid.x, mid.z, O.y + 3.0) - O.y
	for z: float in [-2.5, 0.5]: fire(-1.7, 25.6 + z, y)      # with two fires in it: he has none there yet
	main.hud.visible = false
	settled()
	h().place(O, 0.0)
	await step(30)
	for t: float in [11.0, 19.6, 22.0]:
		Yard.hour = t
		await secs(3.0)
		for q: Array in [["end", Vector3(8, 2.0, -19), Vector3(0, 3.5, -4)], ["side", Vector3(17, 2.2, 7), Vector3(0, 3.5, 0)], ["back", Vector3(-15, 2.2, 14), Vector3(0, 3.5, 0)], ["above", Vector3(16, 15, -16), Vector3(0, 3, 0)], ["in", Vector3(-3.2, y + 1.7, 3.4), Vector3(0.6, y + 0.4, -4)], ["foot", Vector3(8.5, 2.0, 9.0), Vector3(4.4, 0.0, 3.5)]]:
			await from("his_%s_%d" % [q[0], int(t)], mid + q[1], mid + q[2])
