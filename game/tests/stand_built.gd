extends Bot
## He jumps and climbs onto what he has built, stands there, walks along it and comes off it again (Robin, 2026-12-29; src/perch.gd), by the keys.
##   GODOT="--fixed-fps 60" sh tools/run.sh ground=build bot=stand_built out=C:/folder [only=half,full,row,fence,small,beam,roof,stair,round,wild] [fine=8]
## only=climb out=C:/folder: how he comes up on a whole wall from the ground, in pictures from the side.

const PARTS := ["half", "full", "row", "fence", "small", "beam", "roof", "stair", "eye", "round", "wild"]
var c: Vector3

func play() -> void:
	c = Grounds.spot(0.0, 26.0)
	for p in main.args.get("only", ",".join(PARTS)).split(","):
		say("== " + p)
		Build.clear()
		main.building(false)
		await call("_" + p)
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]: key(k, false)

## fine=8: every step of the game in eight, as on a screen of 240 pictures a second.
func step(n := 1) -> void:
	var k := int(main.args.get("fine", "1"))
	for i in n:
		for j in k: main.step(F / k)
		secs_played += F
		_n += 1
		if _n % 30 == 0: await get_tree().process_frame

func at(x: float, z: float, y := 0.0) -> Vector3: return Vector3(c.x + x, c.y + y, c.z + z)
func lay(k: String, x: float, z: float, y := 0.0, a := 0.0) -> Build.Piece:
	var p := Build.place(k, c.x + x, c.y + y, c.z + z, a)
	p.pop = 1.0
	return p
func high() -> float: return h().p.y - c.y
func stands(y: float) -> bool: return h().ground and absf(high() - y) < 0.07

## Before a thing , his face to it: a leap with the key held, and the key let go when he is up. Gives how high he stood in the end and how long it took.
func up(x: float, z: float, fx: float, fz: float, run := false) -> Array:
	await tp(c.x + x, c.z + z, c.x + fx, c.z + fz)
	await secs(0.3)
	return await on(fx, fz, run)

func on(fx: float, fz: float, run := false) -> Array:
	look(c.x + fx, c.z + fz)
	key(KEY_W)
	await secs(0.35 if run else 0.0 if high() > 1.0 else 0.12)
	tap(KEY_SPACE)
	var t := 0.0
	var most := high()
	await step(3)
	while t < 1.6 and not h().ground or Perch.busy():
		await step()
		t += F
		if main.args.has("trace"): say("     %.2f  %.2f, %.2f, %.2f  v %.1f %.1f %s %s" % [t, h().p.x - c.x, high(), h().p.z - c.z, h().v.y, h().v.z, h().ground, Perch.top(h().p.x, h().p.z, h().p.y) - c.y])
		most = maxf(most, high())
	var y := high()
	await secs(0.25)
	key(KEY_W, false)
	await secs(0.3)
	return [high(), t, most, y]

func _half() -> void:
	for x in 3: lay("half", x * 2 - 2, 0)
	var r := await up(0, 1.2, 0, 0)
	want(stands(1.4), "up on a half wall with one leap, and there he stands though the key was held: %.2f after %.2f s" % [r[0], r[1]])
	await pic("half")
	await secs(1.0)
	want(stands(1.4) and absf(h().p.z - c.z) < 0.05, "a second later he stands there still, over its middle: %.2f m aside" % absf(h().p.z - c.z))
	look(c.x + 9.0, c.z + 1.6)      # not quite along it
	key(KEY_W)
	await secs(0.55)
	want(stands(1.4) and h().p.x > c.x + 1.0, "he walks along it, though he does not look quite along: %.1f m, %.2f aside" % [h().p.x - c.x, h().p.z - c.z])
	key(KEY_W, false)
	await secs(0.2)
	look(h().p.x, c.z - 5.0)
	key(KEY_W)
	await secs(0.5)
	key(KEY_W, false)
	want(h().p.z < c.z - 0.5 and stands(0.0), "and walks off it when he means to: %.1f m beyond, %.2f high" % [c.z - h().p.z, high()])
	await tp(c.x, c.z + 6.0, c.x, c.z)
	key(KEY_W)
	await until(func() -> bool: return h().p.z < c.z + 2.0, 3.0)
	tap(KEY_SPACE)
	var t := 0.0
	while h().p.z > c.z - 1.5 and t < 3.0:
		await step()
		t += F
	key(KEY_W, false)
	want(t < 1.6, "at a run he is up and over it in one go: %.2f s for 3.5 m" % t)

func _full() -> void:
	for x in 3: lay("wall", x * 2 - 2, 0)
	for k in 3:
		var r := await up(0, 1.2, 0, 0, k == 2)
		want(stands(2.8), "up on a whole wall from the ground: %.2f after %.2f s" % [r[0], r[1]])
	for q: Array in [["chest", 0.473], ["barrel", 0.81], ["table", 0.912], ["postS", 1.4]]:
		var t := lay(q[0], 0, 0.62)
		await tp(c.x, c.z + 2.0, c.x, c.z)
		await secs(0.2)
		var a := await on(0, 0.62)
		if stands(2.8):      # he leapt over it and had the wall's edge in his hands at once
			want(true, "over the %s and up on the wall at once" % q[0])
			Build.take(t)
			continue
		want(stands(q[1]), "up on the %s: %.2f" % [q[0], a[0]])
		var b := await on(0, 0)
		want(stands(2.8), "and from it up on the wall: %.2f after %.2f s" % [b[0], b[1]])
		if q[0] == "chest": await pic("full")
		Build.take(t)
	await secs(0.2)
	look(c.x, c.z - 4.0)
	key(KEY_W)
	tap(KEY_SPACE)
	await secs(1.2)
	key(KEY_W, false)
	want(stands(0.0) and h().p.z < c.z - 1.0, "a leap off it to the other side: %.1f m" % (c.z - h().p.z))

## Every kind of wall there is, one beside the other, their tops walked from end to end at a run.
func _row() -> void:
	var K := ["wall", "daub", "logs", "window", "door", "logBig", "elmW", "stoneT", "wall"]
	for i in K.size(): lay(K[i], i * 2, 0)
	lay("table", 0, 0.62)
	await tp(c.x, c.z + 2.0, c.x, c.z)
	await on(0, 0.62)
	await on(0, 0)
	want(stands(2.8), "up on the first: %.2f" % high())
	look(c.x + 40.0, c.z + 1.0)
	key(KEY_W)
	var t := 0.0
	var fell := ""
	while h().p.x < c.x + 16.4 and t < 6.0:
		await step()
		t += F
		if high() < 2.6 and fell == "": fell = "%s at %.1f" % [K[clampi(roundi((h().p.x - c.x) / 2.0), 0, K.size() - 1)], h().p.x - c.x]
	key(KEY_W, false)
	want(fell == "" and t < 5.0, "over nine walls of eight kinds in %.1f s%s" % [t, "; fell at the " + fell if fell else ""])
	await secs(0.3)
	want(stands(2.8), "and stands on the last: %.2f" % high())

## A fence is leapt over at a run, as before; from beside it he may stand on it.
func _fence() -> void:
	for k: String in ["fence", "wattle", "rail", "stoneW"]:
		for x in 3: lay(k, x * 2 - 2, 0)
		await tp(c.x, c.z + 5.0, c.x, c.z)
		key(KEY_W)
		await until(func() -> bool: return h().p.z < c.z + 1.7, 3.0)
		tap(KEY_SPACE)
		var t := 0.0
		while h().p.z > c.z - 1.5 and t < 2.0:
			await step()
			t += F
		key(KEY_W, false)
		want(t < 1.0, "%s: over it at a run without a halt, %.2f s for 3.2 m" % [k, t])
		var r := await up(0, 0.9, 0, 0)
		var top := 1.1 if k == "wattle" else 1.0
		say("   %s from beside it: %s, %.2f" % [k, "he stands on it" if stands(top) else "he is over it" if h().p.z < c.z else "he stands before it", r[0]])
		Build.clear()

func _small() -> void:
	for q: Array in [["chest", 0.473], ["barrel", 0.81], ["table", 0.912], ["elmTable", 0.768], ["bench", 0.93], ["butch", 0.96], ["elmBench", 0.472], ["post", 2.8], ["postS", 1.4]]:
		lay(q[0], 0, 0)
		if q[0] == "post": lay("half", 0.0, 0.5)
		var r := await up(0, 1.6 if q[0] == "post" else 1.3, 0, 0.5 if q[0] == "post" else 0.0)
		if q[0] == "post": r = await on(0, 0)
		want(stands(q[1]), "on the %s from before it, the key held: %.2f" % [q[0], r[0]])
		await secs(0.5)
		want(stands(q[1]), "and stays there")
		if q[0] in ["table", "post"]: await pic("small_" + q[0])
		if not q[0] in ["post", "postS"]:
			await tp(c.x, c.z + 5.0, c.x, c.z)
			key(KEY_W)
			await until(func() -> bool: return h().p.z < c.z + 1.5, 3.0)
			tap(KEY_SPACE)
			await until(func() -> bool: return h().p.z < c.z - 1.2, 2.0)
			key(KEY_W, false)
			want(h().p.z < c.z - 1.1, "and at a run over it")
		Build.clear()

func _beam() -> void:
	for x in [-1, 1, 3]: lay("post", x, 0)
	for x in [0, 2]: lay("beam", x, 0, 2.8)
	lay("half", -1.7, 0.0)
	await up(-1.7, 1.2, -1.7, 0)
	want(stands(1.4), "on the half wall beside it: %.2f" % high())
	var top := 2.8 + Timbers.DY[Timbers.UNDER] + Timbers.BEAM      # the log hangs under its line
	var r := await on(-0.6, 0)
	want(stands(top) or stands(2.8), "up on the beam: %.2f" % r[0])
	look(c.x + 20.0, c.z)
	key(KEY_W)
	await until(func() -> bool: return h().p.x > c.x + 2.2, 3.0)
	key(KEY_W, false)
	await secs(0.3)
	want(stands(top), "along two beams: %.1f m, %.2f high" % [h().p.x - c.x, high()])
	await pic("beam")

func _roof() -> void:
	for x in 2:
		lay("wall", x * 2 - 1, 0)
		lay("wall", x * 2 - 1, -4)
		lay("roof", x * 2 - 1, -1, 2.8)
		lay("roof", x * 2 - 1, -3, 2.8, PI)
	lay("half", 0, 1.3)
	await up(0, 2.5, 0, 1.3)
	want(stands(1.4), "on a half wall before the eaves: %.2f" % high())
	var r := await on(0, 0)
	want(high() > 2.2 and h().ground, "up on the eaves: %.2f" % r[0])
	await pic("roof")
	look(c.x, c.z - 10.0)
	key(KEY_W)
	await until(func() -> bool: return h().p.z < c.z - 1.9, 3.0)
	key(KEY_W, false)
	await secs(0.2)
	want(high() > 4.2, "and up it to the ridge: %.2f" % high())

## From a stair onto the wall beside it, and from a roof's foot over onto the next house's wall.
func _stair() -> void:
	lay("stair", 0, 0)
	for x in 2: lay("wall", 1.35, x * 2 - 1, 0, PI / 2)
	var hi := 1.0 if Build.built(c.x, c.z + 0.8, c.y + 4.0) > Build.built(c.x, c.z - 0.8, c.y + 4.0) else -1.0
	await tp(c.x, c.z - hi * 2.4, c.x, c.z)
	key(KEY_W)
	await until(func() -> bool: return high() > 1.1, 3.0)
	key(KEY_W, false)
	await secs(0.2)
	var y := high()
	var r := await on(1.35, h().p.z - c.z)
	want(y > 0.9 and stands(2.8), "from a stair at %.2f onto the wall beside it: %.2f" % [y, r[0]])

## Round the tops of a room's four walls and back to where he began.
func _round() -> void:
	for i in 3:
		lay("wall", i * 2 - 2, -3)
		lay("wall", i * 2 - 2, 3)
		lay("wall", -3, i * 2 - 2, 0, PI / 2)
		lay("wall", 3, i * 2 - 2, 0, PI / 2)
	lay("table", 0, 3.62)
	await tp(c.x, c.z + 5.0, c.x, c.z)
	await on(0, 3.62)
	await on(0, 3)
	want(stands(2.8), "up on the wall: %.2f" % high())
	var low := 9.0
	for q: Vector2 in [Vector2(3, 3), Vector2(3, -3), Vector2(-3, -3), Vector2(-3, 3), Vector2(0, 3)]:
		key(KEY_W)
		var t := 0.0
		while Vector2(h().p.x - c.x, h().p.z - c.z).distance_to(q) > 0.22 and t < 4.0:
			look(c.x + q.x, c.z + q.y)
			await step()
			t += F
			low = minf(low, high())
		key(KEY_W, false)
		await secs(0.15)
	want(low > 2.6, "round all four walls and their corners, never lower than %.2f" % low)
	var S := Build.save()
	Build.clear()
	want(Perch.top(c.x, c.z + 3.0, c.y + 3.0) < c.y, "taken down, nothing is left to stand on")
	Build.load_saved(S)
	want(absf(Perch.top(c.x, c.z + 3.0, c.y + 3.0) - c.y - 2.8) < 0.01, "saved and opened he can stand there again")

## Keys at random about a house for a minute: he is never under the ground, never held fast, never inside a wall.
func _wild() -> void:
	for x in 3:
		for z in 3:
			lay("floor", x * 2 - 2, z * 2 - 2, 0.2)
			if z == 0: lay("wall" if x != 1 else "window", x * 2 - 2, -3, 0.2)
			if z == 2: lay("wall" if x != 1 else "door", x * 2 - 2, 3, 0.2)
		lay("half", -3, x * 2 - 2, 0.2, PI / 2)
		lay("wall", 3, x * 2 - 2, 0.2, PI / 2)
	lay("stair", 0, 0, 0.2)
	for x in 2: lay("floor", x * 2, -2, 3.0)
	lay("chest", 2, 2, 0.2)
	lay("table", -1.6, 2.2, 0.2)
	for x in 4: lay("fence", x * 2 - 3, 5.5)
	var R := RandomNumberGenerator.new()
	R.seed = int(main.args.get("seed", "7"))
	await tp(c.x, c.z + 4.4, c.x, c.z)
	var fast := 0.0
	var worst := ""
	var tops := {}
	var last: Vector3 = h().p
	var from := [Vector3(0.0, 0.2, 1.8), Vector3(-3.0, 1.6, 0.0), Vector3(0.0, 3.0, -3.0), Vector3(2.0, 0.7, 2.0), Vector3(3.0, 3.0, 0.5), Vector3(0.6, 3.1, -2.0), Vector3(-1.6, 1.12, 2.2)]
	for n in 280:
		if n % 20 == 0:      # begun anew in one place after the other, on the floor, on a wall, on the loft
			while Perch.busy(): await step()
			var q: Vector3 = from[(n / 20) % from.size()]
			h().p = c + q
			h().v = Vector3.ZERO
			h().ground = true
			last = h().p
		var ks := [KEY_W, KEY_A, KEY_S, KEY_D].filter(func(_k: int) -> bool: return R.randf() < 0.4)
		main.view.yaw = R.randf() * TAU
		if Vector2(h().p.x - c.x, h().p.z - c.z).length() > 7.0:
			look(c.x, c.z)
			ks = [KEY_W]
		for k: int in ks: key(k)
		if R.randf() < 0.7: tap(KEY_SPACE)
		var moved := 0.0
		for i in 14:
			await step()
			moved += last.distance_to(h().p)
			if Vector2(last.x - h().p.x, last.z - h().p.z).length() > 0.36 or absf(last.y - h().p.y) > 0.68: worst = "a leap of %.2f m in one frame at %.1f, %.1f, %.1f" % [last.distance_to(h().p), h().p.x - c.x, high(), h().p.z - c.z]
			last = h().p
			if high() < -0.15: worst = "under the ground at %.1f, %.1f: %.2f" % [h().p.x - c.x, h().p.z - c.z, high()]
		if h().ground: tops["%.1f" % high()] = tops.get("%.1f" % high(), 0) + 1
		fast = fast + 1 if ks.size() == 1 and moved < 0.05 and not Perch.holds else 0.0
		if fast > 12: worst = "held fast at %.1f, %.1f, %.1f" % [h().p.x - c.x, high(), h().p.z - c.z]
		for k: int in ks: key(k, false)
	want(worst == "", "a minute of keys at random about and on a house: %s" % (worst if worst else "nothing odd"))
	say("   he stood at %s" % [tops])

## Pictures from the side of how he pulls himself up, and how he stands and walks up there (only=look).
func _look() -> void:
	for x in 4: lay("wall", x * 2 - 3, 0)
	for x in 4: lay("half", x * 2 - 3, 3)
	lay("chest", 0, 0.62)
	for q: Array in [["half", 4.1, 3.0, 1.4], ["wall", 0.62, 0.0, 2.8]]:
		await tp(c.x, c.z + q[1] + 0.9, c.x, c.z)
		if q[0] == "wall":
			await on(0, 0.62)
			want(stands(0.473), "on the chest first")
		look(c.x, c.z - 9.0)
		key(KEY_W)
		await step(4)
		tap(KEY_SPACE)
		await until(Perch.busy, 1.0)
		var n := 0
		while Perch.busy() and n < 40:
			if n % 2 == 0: await _shot("%s_%d" % [q[0], n / 2], Vector3(3.2, q[3] + 0.1, q[2] + 0.9), Vector3(0, q[3] - 0.15, q[2] + 0.25))
			n += 1
			if main.args.has("trace"): say("     %d  t %.3f of %.3f, y %.2f to %.2f" % [n, Perch.up.t, Perch.up.long, high(), Perch.up.to.y - c.y])
			await step()
		await step(6)
		await _shot(q[0] + "_up", Vector3(3.2, q[3] + 1.0, q[2] + 0.9), Vector3(0, q[3] + 0.8, q[2]))
		key(KEY_W, false)
		await secs(0.6)
		await _shot(q[0] + "_stands", Vector3(2.4, q[3] + 1.3, q[2] + 2.0), Vector3(0, q[3] + 0.8, q[2]))
		look(c.x + 20.0, c.z + q[2])
		key(KEY_W)
		await secs(0.35)
		await _shot(q[0] + "_walks", Vector3(3.6, q[3] + 1.3, q[2] + 2.0), Vector3(1.2, q[3] + 0.8, q[2]))
		key(KEY_W, false)

func _shot(n: String, eye: Vector3, to: Vector3) -> void:
	if out == "": return
	for i in 2:
		main.cam.look_at_from_position(c + eye, c + to)
		await get_tree().process_frame
	main.cam.look_at_from_position(c + eye, c + to)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, n], 0.9)

## Up on the wall of a house that stands on a floor, from a chest outside; and the eye as it is when one plays.
func _eye() -> void:
	for x in 3:
		for z in 2:
			lay("floor", x * 2 - 2, z * 2 - 1, 0.2)
		lay("wall" if x != 1 else "door", x * 2 - 2, 2, 0.2)
		lay("wall", x * 2 - 2, -2, 0.2)
	for z in 2: for s: float in [-3.0, 3.0]: lay("wall", s, z * 2 - 1, 0.2, PI / 2)
	lay("chest", 2.0, 2.75)
	await tp(c.x + 2.0, c.z + 4.6, c.x + 2.0, c.z)
	await on(2.0, 2.75)
	await on(2.0, 2.0)
	want(stands(3.0), "up on the wall of the house: %.2f" % high())
	look(c.x - 20.0, c.z + 2.0)
	key(KEY_W)
	await secs(0.5)
	await pic("eye")
	key(KEY_W, false)

func _climb() -> void:
	for x in 3: lay("wall", x * 2 - 2, 0)
	await tp(c.x + 0.6, c.z + 1.2, c.x + 0.6, c.z)
	await secs(0.3)
	look(c.x + 0.6, c.z)
	key(KEY_W)
	await secs(0.12)
	tap(KEY_SPACE)
	main.free_eye = true
	UI.it.visible = false
	for i in 16:
		await step(4)
		main.cam.fov = 40.0
		main.cam.global_position = at(5.4, 3.0, 2.4)
		main.cam.look_at(at(0.4, 0.3, 2.0))
		for j in 2: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/climb%02d.jpg" % [str(main.args.get("out", ".")), i], 0.92)
	key(KEY_W, false)
	main.free_eye = false
	UI.it.visible = true
	want(stands(2.8), "up: %.2f" % high())
