extends RefCounted
## Pictures of what is cut to fit:  play="do fits" out=C:/folder   houses four, five, six and two metres wide with their gables, a ridge over a gap, a floor on posts down a slope.
const H := PI / 2
var X := -24.0
var Z := 34.0
var y := 0.0

func put(k: String, x: float, h: float, z: float, a := 0.0) -> Build.Piece:
	var p := Vector3(X + x, y + h, Z + z)
	var c := Fit.at(Build.KIND[k], p, a, Build.near(p.x, p.z, 3.2))
	if c == Fit.NO:
		print("no room for ", k, " at ", x, " ", z)
		return null
	var o := Build.place(k, p.x, p.y, p.z, a, 0, c)
	if o == null: print("nothing holds ", k, " at ", x, " ", z)
	return o

func house(wide: float, roof := "roof", floors := "floor") -> void:
	var rise := 2.0 if roof == "roof" else 1.0
	var half := wide / 2.0
	var xs := []
	var x := -half + 1.0
	while x < half - 0.3:
		xs.append(x)
		x += 2.0
	Build.place("post", X + xs[0] + 1.0, y - 2.6, Z)
	var odd: float = half - xs[-1] - 1.0      # what is left: small floors, and the last wall is cut at the corner
	for z in [-1, 1]:
		for q in xs: put(floors, q, 0, z)
		if odd > 0.4: for i in [-0.5, 0.5]: put("floorS", half - 0.5, 0, z + i)
		put("daub", -half, 0, z, H)
		put("daub", half, 0, z, -H)
	if odd > 0.4: xs.append(xs[-1] + 2.0)
	for z in [-2, 2]: for q in xs: put("door" if z == 2 and q == xs[0] else "daub", q, 0, z)
	for z in [-1, 1]:
		put(roof, half - 1.0, 2.8, z, H)
		put(roof, -half + 1.0, 2.8, z, -H)
		if wide > 4.3: put(roof, half - 3.0, 2.8 + rise, z, H)
	for z in [-2, 2]: for q in xs: put("daub", q, 2.8, z)
	for p in Build.parts: p.pop = 1.0

func shot(s: Node, what: String, from: Vector3, to: Vector3) -> void:
	var m: Node = s.main
	m.cam.look_at_from_position(Vector3(X, y, Z) + from, Vector3(X, y, Z) + to)
	await s.wait(6)
	await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [m.args.out, what])

func run(s: Node, what: String) -> void:
	s.main.free_eye = true
	if what == "slope":
		await slope(s)
		return
	for q in [["four", 4.0, "roof"], ["five", 5.0, "roof"]]:
		Build.clear()
		y = House._over(X, Z, 6) + 0.16
		house(q[1], q[2])
		await s.wait(20)
		await shot(s, q[0], Vector3(5, 4.6, 8.5), Vector3(0, 2.9, 0))
		await shot(s, q[0] + "_in", Vector3(0.3, 1.7, -1.5), Vector3(-0.4, 3.6, 2))
	# a gap of 0.8 m at the top, and a ridge over it
	Build.clear()
	house(4.8)
	for p: Build.Piece in Build.parts.duplicate(): if p.K.corner == 3: Build.take(p.d)
	var c := Fit.Cut.new()
	c.wide = 0.8
	for z in [-1, 1]: Build.place("ridge", X, y + 4.8 + 0.4, Z + z, H, 0, c)
	for p in Build.parts: p.pop = 1.0
	await s.wait(20)
	await shot(s, "gap", Vector3(5, 5.6, 7.5), Vector3(0, 3.9, 0))

func slope(s: Node) -> void:
	Build.clear()
	for i in 6000:
		var q := Vector2(-20, 20) + Vector2.from_angle(i * 2.4) * sqrt(i) * 2.0
		if Land.coast(q.x, q.y) > 5.0 and Land.height(q.x + 4, q.y) - Land.height(q.x - 4, q.y) > 3.4 and Things.near(q.x, q.y).is_empty():
			X = q.x
			Z = q.y
			break
	y = Land.height(X + 4, Z) + 0.45
	house(6.0, "roof", "floorP")
	for x in [-5, -4.99]: put("floorP", -4, 0, 1 if x == -5 else -1)
	for z in [1, -1]:      # as he would lay them: he stands below and looks at the edge of the floor
		var at_ := Vector3(X - 5, y, Z + z)
		var him := Vector3(X - 9.5, Land.height(X - 9.5, Z + z), Z + z)
		var eye := him + Vector3(-3, 3, 0)
		var d := (at_ - eye).normalized()
		var g := Snap.aim("stair", Snap.look(eye, d, him), eye, d, him, null, false, null, null)
		print("STAIR at ", g.at() - Vector3(X, y, Z), " turned ", g.a, " held ", g.h, " ", g.held)
		if g.h > 0.0 and z == 1:

			Build.place("stair", g.x, g.y, g.z, g.a)
	for p in Build.parts: p.pop = 1.0
	await s.wait(20)
	await shot(s, "posts", Vector3(-9, 1.6, 9), Vector3(-1, 0.6, 0))
	await shot(s, "under", Vector3(-7.0, -0.9, 5.5), Vector3(0, -0.6, 0))
