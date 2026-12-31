extends "res://tests/panels_test.gd"
## What stands and hangs on the face of a wall (faces.gd), laid by looking and pressing as he would who goes round the house: how many come right at the first look, that the wheel has their looks and what hangs its own price,
## that they lie where they should (a prop's foot on the ground and its head under the beam), fall with their wall, say so under F, follow the roof over them, block nobody at a door, and are kept in a save.
##   T=290 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=faces_test most=270 [part=lay,hung,wheel,pushed,posts,fall,change,walk,kept,cost] [place=flat,slope,rough] [only=plank,two,log,low] [with=prop,hood]          part=price without ground=build

const MINE := ["lay", "hung", "wheel", "pushed", "posts", "fall", "change", "walk", "kept", "cost"]

func play() -> void:
	for part: String in str(main.args.get("part", ",".join(MINE))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Decor.start()
		main.building(false)
		await call("_on_" + part)
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]: key(k, false)

func faces(k := "") -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "N" and (k == "" or p.k == k))

## Every place outside for one of a kind: [where, the turn]. offered: those he is offered, a prop not where it would look wrong.
func places(k: String, offered := false) -> Array:
	var o := []
	for q in Build.parts:
		if q.K.fam != "W" or q.y > O.y + 1.0 or k == "hood" and not q.k in ["door", "window"]: continue
		Faces._by = {}
		var side := Faces.side_of(q, q.at)
		if side == 0.0: continue
		var a := wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI)
		for x: float in ([q.K.s[0].x, q.K.s[1].x] if k == "prop" else [0.0]):
			var w := q.X * Vector3(x, 0, 0)
			if o.any(func(r: Array) -> bool: return r[0].distance_to(w) < 0.1 and cos(r[1] - a) > 0.9): continue
			if offered and k == "prop" and (Faces._top(q, x) < Faces.HIGH or Faces.bad_for_a_prop(q, w, a) != ""): continue
			var g := Snap._ghost(k, w, a, 0.0)
			if Faces._look_for_room(g, Build.near(w.x, w.z, 3.4)) == "": o.append([w, a])
	return o

## He stands before a place where nothing hides it from him: straight out from it, a little to one side or the other.
func before_free(q: Array) -> void:
	for aside: float in [0.25, -0.25, 0.0, 0.5, -0.5]:
		before(q, 4.6, aside)
		await see(q[0] + Vector3(0, 1.4, 0))
		var at := Build.look(main.cam.global_position, -main.cam.global_basis.z, h().p, 8.0)
		if Vector2(at.x - q[0].x, at.z - q[0].z).length() < 0.8: return

func before(q: Array, far := 4.6, aside := 0.25) -> void:
	var out := Vector3(sin(q[1]), 0, cos(q[1])).rotated(Vector3.UP, aside)
	var s: Vector3 = q[0] + out * far
	h().place(Vector3(s.x, Land.height(s.x, s.z), s.z), atan2(-out.x, -out.z))
	main.view.y = NAN

func _on_lay() -> void:
	for where: String in str(main.args.get("place", "flat,slope,rough")).split(","):
		for part: String in str(main.args.get("only", "plank,two" if where == "flat" else "log" if where == "slope" else "plank")).split(","):
			for k: String in str(main.args.get("with", "prop,hood")).split(","):
				await house(where, part, 0.25)
				take_hold(k)
				var todo := places(k, true)
				var at_first := {}
				var never := 0
				for q: Array in todo:
					await before_free(q)
					var n := Vector3(sin(q[1]), 0, cos(q[1]))
					var good := 0
					for t: Array in ([["the wall", Vector3(0, 1.4, 0)], ["its foot", n * 1.0 + Vector3(0, 0.1, 0)], ["its head", n * 0.3 + Vector3(0, 2.3, 0)]] if k == "prop" else [["the opening", Vector3(0, 1.5, 0)], ["over it", Vector3(0, 2.4, 0)], ["under it", Vector3(0, 0.7, 0)]]):
						await see(q[0] + t[1])
						if right(q):
							at_first[t[0]] = at_first.get(t[0], 0) + 1
							good += 1
						elif main.args.has("why"): say("   %s, looked at %s: %s" % [(q[0] - O).snapped(Vector3.ONE * 0.01), t[0], _took()])
					if good == 0: never += 1
					var was := Build.parts.size()
					await see(q[0] + (Vector3(0, 1.4, 0) + n * 0.4 if k == "prop" else Vector3(0, 1.5, 0)))
					click()
					await step(6)
					if Build.parts.size() != was + 1:
						want(false, "%s: a press at %s lays one: %s" % [k, (q[0] - O).snapped(Vector3.ONE * 0.01), _took()])
						Build.place(k, q[0].x, q[0].y, q[0].z, q[1])
				want(todo.size() > 0 and never == 0 and at_first.values().all(func(n: int) -> bool: return n >= todo.size() * 0.85), "%s, %s, %s: of %d places right at the first look: %s" % [where, part, k, todo.size(), at_first])
				want(places(k, true).is_empty() and faces(k).size() == todo.size(), "   and each of them has one, no more: %d of %d" % [faces(k).size(), todo.size()])
				if k == "prop": _feet()
				main.building(false)

## Every prop stands on something, its head under a beam's end, and leans as it should.
func _feet() -> void:
	var worst := 0.0
	var most := 0.0
	var at := Vector3.ZERO
	for p: Build.Piece in faces("prop"):
		var foot := p.X * Vector3(0, p.deep[4], p.deep[5])
		var g := maxf(Build.bed_at(foot.x, foot.z), Build.deck(foot.x, foot.z, foot.y + 0.3))
		var off := absf(foot.y - g - (0.05 if p.deep[6] > 0.5 else 0.0))
		if off > worst:
			worst = off
			at = foot - O
		most = maxf(most, -p.deep[4])
		var m := p.mesh.get_aabb()
		if m.end.y < p.deep[1]: want(false, "its head is at %.2f, under %.2f" % [m.end.y, p.deep[1]])
	want(worst < 0.06, "   each stands on the ground: at most %.2f off it (at %s), the deepest %.2f under the wall's foot" % [worst, at.snapped(Vector3.ONE * 0.1), most])

# ---- what hangs

func _on_hung() -> void:
	for part: String in str(main.args.get("only", "plank,log,low,two")).split(","):
		await house("flat", part, 0.25)
		take_hold("hung")
		for v in 4:
			Decor.take("hung", v)
			for p: Build.Piece in faces(): Build.take(p)
			var some := 0
			var far := 0.0
			var bad := 0
			var worst := Vector2(9, -9)
			for inside: bool in [false, true]:
				for q: Build.Piece in Build.parts.duplicate():
					if q.K.fam != "W" or q.y > O.y + 1.0 or q.k in ["door", "window"]: continue
					Faces._by = {}
					var side := Faces.side_of(q, q.at) * (-1.0 if inside else 1.0)
					if side == 0.0: continue
					var a := wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI)
					before([q.at, a], 2.2 if inside else 3.4, 0.1)
					if inside: h().p.y = O.y
					var to := q.X * Vector3(0.1, 1.55, 0)
					await see(to)
					var g := Builder.ghost
					if g == null or Builder.state != "good":
						bad += 1
						if main.args.has("why"): say("   %s, %s at %s: %s" % [Faces.NAME[v], "inside" if inside else "outside", (q.at - O).snapped(Vector3.ONE * 0.1), _took()])
						continue
					var l := q.inv * g.at()
					if absf(l.x * 4.0 - roundf(l.x * 4.0)) > 0.02 or absf(l.y * 4.0 - roundf(l.y * 4.0)) > 0.02 or absf(l.z) > 0.01 or cos(g.a - a) < 0.99: want(false, "off the grid: %s" % l)
					far = maxf(far, g.at().distance_to(to))
					click()
					await step(5)
					var p := Build.parts[-1]
					if p.k != "hung":
						bad += 1
						continue
					some += 1
					worst = Vector2(minf(worst.x, p.K.oz), maxf(worst.y, p.K.oz))
			want(some > 0 and bad <= some / 3, "%s, %s: %d hang, %d walls had no room, the farthest %.2f from where he looked, %.2f to %.2f out from the wall's line" % [part, Faces.NAME[v], some, bad, far, worst.x, worst.y])
			_through()
		main.building(false)

## Nothing that hangs stands in anything but its wall, and no two of them in each other.
func _through() -> void:
	var n := 0
	for p: Build.Piece in faces("hung"):
		var r: Rect2 = Faces.SIZE[p.v]
		for i in 5: for j in 5:
			var w := p.X * Vector3(lerpf(r.position.x, r.end.x, i / 4.0), lerpf(r.position.y, r.end.y, j / 4.0), p.K.oz + 0.06)
			for q in Build.near(w.x, w.z, 3.0): if q != p and not q.t.has(p) and Build._by(q, w, 0.0) and not q.K.fam in ["W", "G"]: n += 1
	want(n == 0, "   and stands in nothing: %d points" % n)

# ---- the wheel

func _on_wheel() -> void:
	await house("flat", "plank", 0.25)
	for k: String in ["prop", "hood", "hung"]:
		take_hold(k)
		var q: Array = places("hood" if k == "hung" else k, true)[0]
		if k == "hung":
			for w in Build.parts: if w.k == "wall": q = [w.at, wrapf(w.a + (0.0 if Faces.side_of(w, w.at) > 0.0 else PI), -PI, PI)]
		before(q, 4.0)
		await see(q[0] + Vector3(0, 1.5, 0))
		var at := Builder.ghost.at()
		var forms := Decor.of(k, Decor.WALL if k == "hung" else Decor.SIDE)
		var seen := [[Builder.ghost.k, Builder.ghost.v]]
		var names := [Builder.label(k)]
		for i in forms.size():
			await wheel(1)
			seen.append([Builder.ghost.k, Builder.ghost.v])
			names.append(Builder.label(k))
			if k != "hung" and Builder.ghost.at().distance_to(at) > 0.01: want(false, "the wheel moves it: %s" % _took())
		want(seen == forms + [forms[0]], "%s: the wheel goes through its looks: %s" % [k, names])
		tap(KEY_Q)
		await step(4)
		button(MOUSE_BUTTON_WHEEL_UP)
		button(MOUSE_BUTTON_WHEEL_UP, false)
		await step(4)
		want(Points.pick < 0 and absf(Snap.lift) < 0.001 and Builder.turned == null and Builder.state == "good", "   Q does nothing, and it is neither turned nor raised")
		var n := Build.parts.size()
		var v := Builder.ghost.v
		var kind_ := Builder.ghost.k
		click()
		await step(6)
		want(Build.parts.size() == n + 1 and Build.parts[-1].k == kind_ and Build.parts[-1].v == v, "   laid as it was seen: %s %d" % [kind_, v])
		await see(q[0] + Vector3(0, 1.5, 0))
		want(Builder.ghost.at().distance_to(Build.parts[-1].at) > 0.2 or cos(Builder.ghost.a - Build.parts[-1].a) < 0.5 or Builder.state == "bad", "   no second in the same place: %s" % _took())
		tap(KEY_Z)
		await step(6)
		want(Build.parts.size() == n, "   Z takes it away")
	# where there is nothing to hang on
	for k: String in ["prop", "hood", "hung"]:
		take_hold(k)
		h().place(O + Vector3(20, 0, 20), 0.6)
		main.view.y = NAN
		main.view.pitch = 0.2
		await step(8)
		want(Builder.state == "bad" and Builder.why == Why.say("needs", Decor.TILES[k].needs), "%s on the open field: %s" % [k, Builder.why])

# ---- what holds it

func dressed(part := "plank", where := "flat") -> void:
	await house(where, part, 0.25)
	for k: String in ["hood", "prop"]: for q: Array in places(k): Build.place(k, q[0].x, q[0].y, q[0].z, q[1], 0, null, 0 if k == "prop" else 1)
	var i := 0
	for q: Build.Piece in Build.parts.duplicate():
		if q.K.fam != "W" or q.k in ["door", "window"] or q.y > O.y + 1.0: continue
		var side := Faces.side_of(q, q.at)
		var a := wrapf(q.a + (0.0 if side > 0.0 else PI), -PI, PI)
		var X := Transform3D(Basis(Vector3.UP, a), q.X * Vector3(0, 1.5, 0))
		var R := Build.near(q.x, q.z, 4.4)
		if Faces._fits("hung", i % 4, X.origin, a, Faces._plane(X, R), R) == 0:
			Build.place("hung", X.origin.x, X.origin.y, X.origin.z, a, 0, null, i % 4)
			i += 1
	for p in Build.parts: p.pop = 1.0
	await step(4)

func _on_fall() -> void:
	await dressed()
	var all := faces().size()
	for p: Build.Piece in faces(): if not Build.hung_on(p).is_empty(): want(false, "nothing hangs on it")
	var wrong := 0
	for q: Build.Piece in Build.parts.duplicate():
		if q.K.fam != "W": continue
		for p: Build.Piece in Build.hung_on(q): if p.K.fam == "N" and not Faces.hangs(p, q) and not Build.hung_on(q).any(func(w: Build.Piece) -> bool: return Faces.hangs(p, w)): wrong += 1
	want(wrong == 0 and all > 8, "%d of them, each said to fall only with its own wall" % all)
	var q: Build.Piece
	for p in Build.parts: if p.k == "window" and absf(p.x - O.x) < 1.5: q = p
	take_hold("wall")
	tap(KEY_F)
	h().place(q.X * Vector3(-0.3, 0.1, -2.0 if (q.inv * O).z < 0.0 else 2.0), 0.0)
	main.view.y = NAN
	await see(q.X * Vector3(-0.3, 0.6, 0))
	await step(6)
	want(Builder._eyed == q and Builder.with.any(func(p: Build.Piece) -> bool: return p.k == "hood"), "F, and he looks at the window: %s; %s" % [Builder.goes(), Builder.back()])
	var stood := Build.parts.size()
	var going := 1 + Builder.with.size()
	click()
	await secs(2.0)
	want(Build.parts.size() == stood - going and faces().all(func(p: Build.Piece) -> bool: return Build.parts.any(func(w: Build.Piece) -> bool: return Faces.hangs(p, w))), "a press, and it is gone with what hung on it: %d of %d" % [stood - Build.parts.size(), going])
	tap(KEY_Z)
	await secs(0.4)
	want(Build.parts.size() == stood and faces().size() == all, "Z: all of it stands again: %d of %d" % [Build.parts.size(), stood])
	# a prop between two walls stands as long as one of them does
	for p: Build.Piece in faces("prop"):
		var L := Build.parts.filter(func(w: Build.Piece) -> bool: return Faces.hangs(p, w))
		if L.size() < 2: continue
		want(not Build.hung_on(L[0]).has(p) and not Build.hung_on(L[1]).has(p), "a prop at a joint is held by both walls")
		break
	# and one by itself
	var g: Build.Piece = faces("prop")[0]
	before([g.at, g.a], 4.0, 0.0)
	await see(g.X * Vector3(0, 1.2, 0.72))
	await step(4)
	want(Builder._eyed == g and Builder.with.is_empty(), "he looks at a prop: %s, nothing falls with it" % (Builder._eyed.k if Builder._eyed else "nothing"))
	click()
	await secs(0.6)
	want(Build.parts.size() == stood - 1, "and a press takes just that")

# ---- the roof over it, and a save

func _on_change() -> void:
	Build.clear()
	_stand("flat", 0.25)
	floors("floorP", -2, 2, -3, 3)
	room("wall", -2, 2, -3, 3, {Vector2i(-1, 3): "door", Vector2i(2, 0): "window"})
	for q: Array in places("prop"): Build.place("prop", q[0].x, q[0].y, q[0].z, q[1])
	await step(4)
	var own := faces().filter(func(p: Build.Piece) -> bool: return int(p.deep[2]) == Faces.OWN).size()
	want(own == faces().size(), "no roof: %d props, each with a beam's end of its own: %d" % [faces().size(), own])
	roof("roof", -2, 2, -3, 3, W)
	await step(4)
	var arm := faces().filter(func(p: Build.Piece) -> bool: return int(p.deep[2]) == Faces.ARM).size()
	want(arm >= 6, "a roof laid over them: %d go up under the beams' ends of the eaves" % arm)
	for p in Build.parts.duplicate(): if p.K.fam == "R" and Build.of(p): Build.take(p)
	await secs(1.6)
	want(faces().all(func(p: Build.Piece) -> bool: return int(p.deep[2]) == Faces.OWN), "and as before when it is gone")
	var d: Build.Piece
	for p in Build.parts: if p.k == "door": d = p
	Build.swing(d)
	var out := (d.inv * Vector3(d.walls[-1][2], d.y, d.walls[-1][3])).z
	Build.place("hood", d.x, d.y, d.z, d.a if Faces.side_of(d, d.at) > 0.0 else d.a + PI)
	await secs(1.0)
	var in_ := (d.inv * Vector3(d.walls[-1][2], d.y, d.walls[-1][3])).z
	want(out > 0.9 and in_ < -0.9 and Build._leaf_at(d).basis.x.dot(d.X.basis.z) < -0.9, "an open door goes in once a small roof hangs before it: %.2f, %.2f" % [out, in_])
	Build.take(faces("hood")[0])
	want((d.inv * Vector3(d.walls[-1][2], d.y, d.walls[-1][3])).z > 0.9, "and out again without it")

func _rows() -> Array:
	return faces().map(func(p: Build.Piece) -> Array: return [p.at, p.deep.duplicate(), [p.k, p.v, p.walls.size(), roundi(cos(p.a) * 50.0), roundi(sin(p.a) * 50.0)]])

func _on_kept() -> void:
	for part: String in ["plank", "low", "log"]:
		await dressed(part, "slope")
		var was := _rows()
		var n := Build.parts.size()
		var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
		Build.clear()
		Build.load_saved(L)
		await step(4)
		var now := _rows()
		var same := 0
		for r: Array in was:
			if now.any(func(q: Array) -> bool: return q[0].distance_to(r[0]) < 0.02 and str(q[2]) == str(r[2]) and range(r[1].size()).all(func(i: int) -> bool: return absf(q[1][i] - r[1][i]) < 0.03)): same += 1
			else: say("   not so any more: %s" % [r])
		want(Build.parts.size() == n and same == was.size() and same > 8, "%s: after a save and a load %d of %d pieces, %d of %d of these as they were" % [part, Build.parts.size(), n, same, was.size()])

# ---- walls that are pushed, and the posts a long side has of itself (dress.gd)

func snug(a: Array, b: Array) -> int:
	return a.filter(func(r: Array) -> bool: return b.any(func(q: Array) -> bool: return q[0].distance_to(r[0]) < 0.02 and str(q[2]) == str(r[2]) and range(r[1].size()).all(func(i: int) -> bool: return absf(q[1][i] - r[1][i]) < 0.03))).size()

## A prop has its foot on something and its head under a beam's end; what hangs lies on what is drawn of its wall.
func floats(p: Build.Piece) -> String:
	if p.k == "prop":
		var foot := p.X * Vector3(0, p.deep[4], p.deep[5])
		var g := maxf(Build.bed_at(foot.x, foot.z), Build.deck(foot.x, foot.z, foot.y + 0.3))
		return "" if absf(foot.y - g - (0.05 if p.deep[6] > 0.5 else 0.0)) < 0.08 else "its foot is %.2f off the ground" % (foot.y - g)
	var R := Build.near(p.x, p.z, 4.4)
	if p.k == "hung":
		var e := Faces._under(p.X, p.k, p.v, Faces._plane(p.X, R))
		return "" if absf(e.y - p.K.oz) < 0.02 and e.y - e.x < Faces.EVEN + 0.01 else "it hangs %.2f out, its wall is at %.2f to %.2f" % [p.K.oz, e.x, e.y]
	for q in R: if Faces.hangs(p, q): return "" if absf(p.K.oz - maxf(Dress.out(q) * signf(cos(q.a - p.a)), -9.0)) < 0.02 else "it is %.2f out, its wall %.2f" % [p.K.oz, Dress.out(q)]
	return "no wall"

## What hangs on a wall goes out and in with it, or the push is refused with a reason; it is all there again when the wall is back.
func _on_pushed() -> void:
	for part: String in ["plank", "low", "log"]:
		await dressed(part)
		var was := _rows()
		for n: int in [1, 2, -1]:
			var went := {}
			var no_ := {}
			for q: Build.Piece in Build.parts.duplicate():
				if q.K.fam != "W" or q.y > O.y + 1.0 or not Dress.can(q.k): continue
				var side := Faces.side_of(q, q.at)
				var on: Array = faces().filter(func(p: Build.Piece) -> bool: return Faces.hangs(p, q))
				var no := ""
				for i in absi(n): if no == "": no = Build.push(q.d, int(side) * signi(n))
				if no != "": no_[no] = no_.get(no, 0) + 1
				for p: Build.Piece in on:
					if not Build.parts.has(p): want(false, "%s is gone from a pushed wall" % p.k)
					elif floats(p) != "": want(false, "%s, %s pushed %d, %s at %s: %s" % [part, q.k, q.out * int(side), p.k, (p.at - O).snapped(Vector3.ONE * 0.1), floats(p)])
					elif q.out: went[p.k] = went.get(p.k, 0) + 1
				while q.out: if Build.push(q.d, -signi(q.out)) != "":
					want(false, "it cannot be pushed back")
					break
			want(not went.is_empty(), "%s: pushed %d, these went with their walls: %s; refused: %s" % [part, n, went, no_])
		var now := _rows()
		want(snug(was, now) == was.size() and now.size() == was.size(), "%s: and back again all of it is as it was: %d of %d" % [part, snug(was, now), was.size()])
	await _by_hand()

func shift_wheel(n: int) -> void:
	for i in absi(n):
		for on: bool in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_WHEEL_UP if n > 0 else MOUSE_BUTTON_WHEEL_DOWN
			e.pressed = on
			e.shift_pressed = true
			e.ctrl_pressed = true
			e.position = get_viewport().get_visible_rect().size / 2.0
			get_viewport().push_input(e, true)
		await step(4)

## One wall as he does it: a window with a small roof, a shield beside it, a prop at a joint; Ctrl and Shift and the wheel, Z, a save.
func _by_hand() -> void:
	Build.clear()
	_stand("flat", 0.25)
	floors("floorP", -3, 3, -3, 1)
	room("wall", -3, 3, -3, 1, {Vector2i(0, 1): "window"})
	var w: Build.Piece
	var next: Build.Piece
	for p in Build.parts:
		if p.k == "window": w = p
		if p.K.fam == "W" and p.at.distance_to(O + Vector3(2, 0, 1)) < 0.1: next = p
	Build.place("hood", w.x, w.y, w.z, 0.0, 0, null, 1)
	Build.place("prop", w.x - 1.0, w.y, w.z, 0.0)
	Build.place("hung", next.x, next.y + 1.5, next.z, 0.0, 0, null, 0)
	await step(4)
	want(faces().size() == 3, "a window with a small roof, a prop at its joint, a shield on the next wall")
	for place_: Vector3 in [w.at, next.at]:
		var q: Build.Piece
		for p in Build.parts: if p.K.fam == "W" and p.at.distance_to(place_) < 0.05: q = p      # (a load has made them anew)
		var was := _rows()
		take_hold("wall")
		before([q.at, 0.0], 4.0, 0.0)
		await see(q.at + Vector3(0.3, 0.7, 0))
		for n: int in [1, 2, 1, 0, -1]:
			var by := n - q.out * roundi(signf(q.X.basis.z.z))
			Builder.k = "prop"      # a piece that is not pushed itself: the wheel pushes the one he looks at
			await see(q.at + Vector3(0.3, 0.7, 0))
			await shift_wheel(-by)      # away from him is into the house
			await step(6)
			var out := q.out * roundi(signf(q.X.basis.z.z))
			var bad: Array = faces().filter(func(p: Build.Piece) -> bool: return floats(p) != "").map(func(p: Build.Piece) -> String: return p.k + ": " + floats(p))
			want(out == n and bad.is_empty() and faces().size() == 3, "   %s, Ctrl and Shift and the wheel to %d: it stands at %d, its small roof, prop and shield with it %s" % [q.k, n, out, bad])
			if n == 2 or n == -1:
				var rows_ := _rows()
				var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
				var at := q.at
				Build.clear()
				Build.load_saved(L)
				await step(4)
				want(snug(rows_, _rows()) == 3 and faces().size() == 3, "   a save and a load give the same: %d of 3" % snug(rows_, _rows()))
				for p in Build.parts: if p.K.fam == "W" and p.at.distance_to(at) < 0.05: q = p
				Builder._deeds = []
				if n == -1: Build.push(q.d, roundi(signf(q.X.basis.z.z)))
		want(snug(was, _rows()) == 3, "   back on its line all is as it was: %d of 3" % snug(was, _rows()))
		before([q.at, 0.0], 4.0, 0.0)
		take_hold("prop")
		await see(q.at + Vector3(0.3, 0.7, 0))
		await shift_wheel(1)
		await step(4)
		var there := q.out
		tap(KEY_Z)
		await step(6)
		want(there != 0 and q.out == 0 and snug(was, _rows()) == 3, "   Z takes the push back: %d, then %d, %d of 3 as they were" % [there, q.out, snug(was, _rows())])

func _posts_at() -> Array:
	var o := []
	for q in Build.parts: if q.K.fam == "W" and q.lean != null: for e: Array in q.lean.more: if e[0] == Shades.mesh("wallPost"): o.append(q.X * (e[1] as Transform3D))
	return o

func _clashes() -> int:
	var n := 0
	for p: Build.Piece in faces("hung"):
		var r: Rect2 = Faces.SIZE[p.v]
		for post: Transform3D in _posts_at():
			var l := p.inv * post.origin
			if absf(l.z) < 0.8 and l.x > r.position.x - 0.06 and l.x < r.end.x + 0.06 and l.y < r.end.y and l.y + 2.7 > r.position.y and post.basis.z.dot(p.X.basis.z) > 0.9: n += 1
	return n

## A long side has round posts at every second joint: nothing hangs in one, and where something hangs no post comes.
func _on_posts() -> void:
	await house("flat", "log", 0.25)
	want(not _posts_at().is_empty(), "the long house has posts of itself: %d" % _posts_at().size())
	take_hold("hung")
	for v in 4:
		Decor.take("hung", v)
		for p: Build.Piece in faces(): Build.take(p)
		await step(4)
		var some := 0
		for post: Transform3D in _posts_at():
			before([Vector3(post.origin.x, O.y, post.origin.z), atan2(post.basis.z.x, post.basis.z.z)], 3.4, 0.1)
			await see(post.origin + Vector3(0, 1.5, 0))
			click()
			await step(5)
			if Build.parts[-1].k == "hung": some += 1
		want(_clashes() == 0, "%s: looked for at the posts, %d hang, none of them in a post" % [Faces.NAME[v], some])
	# hung at every joint of a side before it is long enough to have posts
	main.building(false)
	Build.clear()
	_stand("flat", 0.25)
	floors("floorP", -4, 4, -2, 2)
	for x: int in [-3, -1, 1]: put("wall", x, 0, 2)
	for x: int in [-2, 0]: Build.place("hung", O.x + x, O.y + 1.5, O.z + 2, 0.0, 0, null, 0)
	put("wall", 3, 0, 2)
	await step(6)
	want(faces("hung").size() == 2 and _clashes() == 0, "a side grown long after shields were hung on it: %d of 2, %d posts, none through a shield" % [faces("hung").size(), _posts_at().size()])
	for p: Build.Piece in faces("hung"): Build.take(p)
	await step(6)
	want(not _posts_at().is_empty(), "and the posts come when they are gone: %d" % _posts_at().size())

# ---- he goes about there

func _on_walk() -> void:
	await dressed()
	var d: Build.Piece
	for p in Build.parts: if p.k == "door": d = p
	Build.swing(d)
	await secs(0.8)
	var n := (d.X.basis.z if Faces.side_of(d, d.at) > 0.0 else -d.X.basis.z)
	await walk(d.at + n * 4.0, d.at - n * 2.0, 1.7)
	want((h().p - d.at).dot(n) < -0.7 and h().p.y > O.y - 0.1, "in through the door under its small roof: %.2f past it" % -(h().p - d.at).dot(n))
	h().place(d.at + n * 1.0 - Vector3(0, d.y - Land.height(d.x + n.x, d.z + n.z), 0), atan2(n.x, n.z))
	await step(4)
	var top: float = h().p.y
	tap(KEY_SPACE)
	var high := 0.0
	for i in 50:
		await step()
		high = maxf(high, h().p.y - top)
	want(high > 0.8, "he leaps under it and knocks his head on nothing: %.2f up" % high)
	var p: Build.Piece = faces("prop").filter(func(q: Build.Piece) -> bool: return absf(q.z - O.z) < 2.0)[0]
	var foot := p.X * Vector3(0, 0, p.deep[5])
	await walk(foot + p.X.basis.x * 1.0 + Vector3(0, -9, 0) - p.X.basis.z * 0.3, foot - p.X.basis.x * 3.0 - p.X.basis.z * 0.3, 1.0)
	var off: float = (h().p - foot).dot(p.X.basis.x)
	want(off > 0.1 and off < 0.7, "close along the wall a prop stops him: he stands %.2f from it" % off)
	await walk(foot + p.X.basis.x * 3.0 + p.X.basis.z * 0.9 + Vector3(0, -9, 0), foot - p.X.basis.x * 5.0 + p.X.basis.z * 0.9, 2.0)
	want((h().p - foot).dot(p.X.basis.x) < -1.5, "and goes free along the house past their feet: %.2f" % (h().p - foot).dot(p.X.basis.x))

# ---- what it takes to find a place

func _on_cost() -> void:
	await dressed("log")
	for k: String in ["prop", "hood", "hung"]:
		take_hold(k)
		h().place(O + Vector3(7, 0, 9) - Vector3(0, O.y - Land.height(O.x + 7, O.z + 9), 0), 0.0)
		main.view.y = NAN
		await see(O + Vector3(3, 1.4, 4))
		var most := 0
		var all := 0
		for i in 120:
			var a := i / 120.0
			var o: Vector3 = main.cam.global_position
			var to := O + Vector3(4.0 - 5.0 * a, 0.5 + 2.0 * a, 5.0)
			var w := (to - o).normalized()
			var at := Build.look(o, w, h().p, 8.0)
			var t := Time.get_ticks_usec()
			Build.aim(k, at, o, w, h().p)
			t = Time.get_ticks_usec() - t
			if i > 5:
				all += t
				most = maxi(most, t)
		want(all / 114.0 < 3000.0, "%s among %d pieces: %.2f ms to find its place, at most %.2f" % [k, Build.parts.size(), all / 114000.0, most / 1000.0])

## In a game of his own: what hangs costs what it is made of, and gives it back.
func _on_price() -> void:
	Play.S.seen.builds = 2
	for i: String in ["wood", "leather", "antler", "fiber", "fish"]: Play.give(i, 20)
	want(["prop", "hood", "hung"].all(func(k: String) -> bool: return Builder.may(k)), "he may build them once he may build at all")
	O = Vector3(h().p.x, h().p.y, h().p.z)
	for v in 4:
		want(Builder.price("hung", 0, v) == Faces.COST[v] and Builder.price("hung", 1, v) == Faces.COST[v], "%s costs %s" % [Faces.NAME[v], Builder.price("hung", 0, v)])
	want(Builder.price("hung", 1, Faces.FISH) == Faces.COST[Faces.FISH], "and is given back by what it is, not by what he has in hand")
