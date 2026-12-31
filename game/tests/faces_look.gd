extends "res://tests/panels_look.gd"
## What stands and hangs on the face of a wall (faces.gd), looked at on the houses of beams_look and on his own: props at the joints of the long walls and round the corners, small roofs over doors and windows, a shield, antlers, a net and fish.
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=170 sh tools/run.sh ground=build bot=faces_look out=C:/folder [only=plank,log,low,two,stone] [place=flat,slope] [up=0.25] [with=props,hoods,hung] [prop=0..2] [hood=0..2] [view=around,close,door,hung,hand] [none=1] [push=1,2,-1] [his=C:/a/copy/of/building_ground.json]

func play() -> void:
	bare = main.args.has("bare")
	main.building(false)
	if main.args.has("his"):
		await _on_his(str(main.args.his))
		return
	for where: String in str(main.args.get("place", "flat")).split(","):
		for part: String in str(main.args.get("only", "plank,log")).split(","):
			Build.clear()
			_stand(where, float(main.args.get("up", "0.25")))
			call("_" + part)
			dress()
			if main.args.has("push"): pushed(int(main.args.push))
			for p in Build.parts: p.pop = 1.0
			await step(12)
			for v: String in str(main.args.get("view", "around,close")).split(","): await call("_see_" + v, "%s_%s" % [part, where], DOOR[part] as Vector3)

## The walls of the ground floor pushed out so far, those that can be; what hangs on them goes with them.
func pushed(n: int) -> void:
	for q: Build.Piece in Build.parts.duplicate():
		if q.K.fam != "W" or q.y > O.y + 1.0 or not Dress.can(q.k): continue
		var side := Faces.side_of(q, q.at)
		if side == 0.0: continue
		for i in absi(n):
			var no := Build.push(q.d, int(side) * signi(n))
			if no != "":
				say("   %s at %s, step %d: %s" % [q.k, (q.at - O).snapped(Vector3.ONE * 0.1), i + 1, no])
				break

func dress() -> void:
	if main.args.has("none"): return
	var with := str(main.args.get("with", "props,hoods,hung"))
	var P := int(main.args.get("prop", "0"))
	var n := [0, 0, 0]
	if with.contains("hoods"):
		for q in Build.parts.duplicate(): if q.k in ["door", "window"]: n[0] += int(hang("hood", q, 0.0, 0.0, int(main.args.get("hood", "-1")) if main.args.has("hood") else 1 if q.k == "door" else 0))
	if with.contains("props"):
		for q in Build.parts.duplicate(): if q.K.fam == "W" and q.y < O.y + 1.0: for x: float in [q.K.s[0].x, q.K.s[1].x]: n[1] += int(hang("prop", q, x, 0.0, P))
	if with.contains("hung"):
		var i := 0
		for q in Build.parts.duplicate():
			if q.K.fam != "W" or q.k in ["door", "window"] or q.y > O.y + 1.0: continue
			if hang("hung", q, 0.0, 1.75 if i % 4 != 1 else 1.5, i % 4): n[2] += 1
			i += 1
	say("%d small roofs, %d props, %d hung" % n)

## One laid at a place on a wall, on its outer side, where there is room for it.
func hang(k: String, q: Build.Piece, x: float, y: float, v: int) -> bool:
	var side := Faces.side_of(q, q.at)
	if Faces._by_for != Build.version:
		Faces._by_for = Build.version
		Faces._by = {}
		side = Faces.side_of(q, q.at)
	if side == 0.0: return false
	var g := Snap._ghost(k, q.X * Vector3(x, y, 0), wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI), 0.0)
	g.v = v
	var R := Build.near(g.x, g.z, 4.4)
	if k != "hung":
		var no := Faces._look_for_room(g, R)
		if no != "":
			if no != "Something hangs there already": say(("   " if main.args.has("his") else "!! ") + "%s at %s: %s" % [k, (g.at() - O).snapped(Vector3.ONE * 0.1), no])
			return false
	else:
		var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
		var fits := Faces._fits(k, v, g.at(), g.a, Faces._plane(X, R), R)
		if fits:
			say(("   " if main.args.has("his") else "!! ") + "%s at %s: %d" % [Faces.NAME[v], (g.at() - O).snapped(Vector3.ONE * 0.1), fits])
			return false
	return Build.place(k, g.x, g.y, g.z, g.a, 0, null, v) != null

func _see_around(name_: String, _d: Vector3) -> void:
	var far := 13.0 if name_.begins_with("log") else 9.0
	for i in 4:
		var a: float = [0.62, -0.75, 2.4, 1.5][i]
		await tp(O.x + sin(a) * far, O.z + cos(a) * far, O.x, O.z)
		await secs(0.5)
		await pic("%s_%d" % [name_, i], {"pitch": 0.10, "dist": 5.9})

func _see_door(name_: String, d: Vector3) -> void:
	var to := O + d + Vector3(0, 1.6, 0)
	for q: Array in [["a", Vector3(2.4, 0, 3.0)], ["b", Vector3(-1.6, 0, 1.9)], ["c", Vector3(3.0, 0, 0.9)]]:
		var eye := to + (q[1] as Vector3)
		eye.y = Land.height(eye.x, eye.z) + 1.7
		h().place(eye + (eye - to) * 1.5, 0.0)
		await from("%s_door_%s" % [name_, q[0]], eye, to)

func _see_hung(name_: String, _d: Vector3) -> void:
	for p: Build.Piece in Build.parts.duplicate():
		if p.k != "hung": continue
		var n := p.X.basis.z
		var eye := p.at + n * 2.4 + p.X.basis.x * 1.2 + Vector3(0, 0.2, 0)
		h().place(eye + (eye - p.at) * 1.5, 0.0)
		await from("%s_hung%d_%d" % [name_, p.v, p.id], eye, p.at)
		if p.v == 3: break

## One of each in his hand, before it is laid and with one laid beside it.
func _see_hand(name_: String, d: Vector3) -> void:
	for p: Build.Piece in Build.parts.duplicate(): if p.K.fam == "N": Build.take(p)
	for k: String in ["prop", "hood", "hung"]:
		await tp(O.x + d.x + 1.4, O.z + d.z + 3.6, O.x + d.x + 0.2, O.z + d.z)
		main.building(true, k)
		main.view.pitch = 0.12
		await secs(0.9)
		say("%s: %s %s" % [k, Builder.state, Builder.ghost.at() - O if Builder.ghost else null])
		await pic("%s_hand_%s" % [name_, k])
	main.building(false)

## The board with its pictures of them.
func _see_board(name_: String, _d: Vector3) -> void:
	main.building(true, "prop")
	await secs(0.5)
	Builder.open_board()
	await secs(1.5)
	await pic("%s_board" % name_)
	main.building(false)

## Under the eaves, where a small roof and a prop's head have least room: from below and from the side; and an open door behind one.
func _see_under(name_: String, _d: Vector3) -> void:
	var i := 0
	for p: Build.Piece in Build.parts.duplicate():
		if p.k != "hood": continue
		for q: Vector3 in [Vector3(1.5, 1.2, 1.6), Vector3(-1.9, 2.3, 0.7)]:
			var eye := p.X * q
			h().place(eye + (eye - p.at) * 1.5, 0.0)
			await from("%s_under%d" % [name_, i], eye, p.X * Vector3(0, 2.25, 0.35))
			i += 1
	for p: Build.Piece in Build.parts.duplicate():
		if p.k != "door": continue
		Build.swing(p)
		await secs(1.0)
		var eye := p.X * Vector3(1.5, 1.7, 2.6)
		h().place(eye + (eye - p.at) * 1.5, 0.0)
		await from("%s_open" % name_, eye, p.X * Vector3(0, 1.3, 0))

## His own hall: props along its long walls and round its corners, a small roof over its door, shields.
func _on_his(file: String) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	Build.load_saved(Yard.rows_here(d.built))
	O = Vector3(Grounds.at.x, Grounds.spot(0, 0).y + 3.0, Grounds.at.y)
	dress()
	for p in Build.parts: p.pop = 1.0
	await secs(2.5)
	var mid := O + Vector3(-1.7, 0, 25.6)
	for i in 4:
		var a: float = [0.5, PI + 0.5, PI - 0.6, PI / 2.0][i]
		await tp(mid.x + sin(a) * 15.0, mid.z + cos(a) * 15.0, mid.x, mid.z)
		await secs(0.5)
		await pic("his_%d" % i, {"pitch": 0.02, "dist": 5.9})
	h().place(O, 0.0)
	await from("his_corner", O + Vector3(7.5, -0.6, 15.0), O + Vector3(3.3, 0.2, 19.6))
