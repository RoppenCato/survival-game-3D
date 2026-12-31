extends "res://tests/panels_look.gd"
## The panels under a floor (skirts.gd), laid by looking and pressing as he would who goes round the house: on flat ground, on a slope, in the rough, round an inner corner; how many come right at the first look, that
## nothing shows under their foot, that they stop him and let him up a stair, that they fall with their floor, and that a save keeps them.
##   T=290 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=panels_test most=270 [part=lay,hand,row,half,after,fall,walls,beasts,wet,swim,cost] [place=flat,slope,rough] [only=plank,two] [with=skirt,skirtS]          part=plants without ground=build

const PARTS := ["lay", "hand", "row", "half", "after", "fall", "walls", "beasts", "wet", "swim"]

func play() -> void:
	for part: String in str(main.args.get("part", ",".join(PARTS))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Looks.chosen.clear()
		main.building(false)
		await call("_do_" + part)
		for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]: key(k, false)

func see(to: Vector3) -> void:
	for i in 40:
		await step()
		var w: Vector3 = (to - main.cam.global_position).normalized()
		var d: Vector3 = -main.cam.global_basis.z
		var dy := wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI)
		var dp := asin(w.y) - asin(d.y)
		main.view.yaw += dy * 0.8
		main.view.pitch = clampf(main.view.pitch - dp * 0.8, -1.05, 1.45)
		if absf(dy) < 0.003 and absf(dp) < 0.003: break
	await step(3)

func house(where: String, part := "plank", up := 0.15) -> void:
	Build.clear()
	Looks.chosen.clear()
	_stand(where, up)
	call("_" + part)
	for p in Build.parts: p.pop = 1.0
	await step(3)

## Every open edge there is something to cover under: [its middle, the turn, half as long as it is, how far down].
func all_open() -> Array:
	var o := []
	for q in Build.parts:
		if not q.k in Skirts.HOSTS: continue
		for e in Skirts.edges(q):
			for i in Skirts.open(e, Build.near(q.x, q.z, 3.2)):
				var c := e.at + e.way * (i.x + i.y) / 2.0
				var g := Skirts.gap(Transform3D(Basis(Vector3.UP, e.a), c), -(i.y - i.x) / 2.0, (i.y - i.x) / 2.0, 0.06)
				if g.y >= Skirts.LEAST: o.append([c, e.a, (i.y - i.x) / 2.0, g.y])
	return o

func take_hold(k: String) -> void:
	if k == "skirtS":      # one tile with the others: the wheel brings it
		k = "skirt"
		Looks.chosen.skirt = [Skirts.LAID, 0]
	if not main.hands.build: main.building(true, k)
	Builder.choose(k)

func right(q: Array) -> bool:
	var g := Builder.ghost
	return g != null and Builder.state == "good" and g.at().distance_to(q[0]) < 0.05 and cos(g.a - q[1]) > 0.99

func _took() -> String:
	var g := Builder.ghost
	return "%s at %s turned %.2f held %s taken %s %s: %s" % [g.k, (g.at() - O).snapped(Vector3.ONE * 0.01), g.a, g.held, g.taken, Builder.state, Builder.why] if g else "nothing"

func stand_before(q: Array, far := 4.6, aside := 0.25) -> void:
	var out := Vector3(sin(q[1]), 0, cos(q[1])).rotated(Vector3.UP, aside)
	var s: Vector3 = q[0] + out * far
	if Build.near(s.x, s.z, 1.6).any(func(p: Build.Piece) -> bool: return p.K.fam == "F"):      # there the house goes round a corner
		out = Vector3(sin(q[1]), 0, cos(q[1])).rotated(Vector3.UP, -aside)
		s = q[0] + out * far
	h().place(Vector3(s.x, Land.height(s.x, s.z), s.z), atan2(-out.x, -out.z))
	main.view.y = NAN

# ---- laid by looking

func _do_lay() -> void:
	for where: String in str(main.args.get("place", "flat,slope,rough")).split(","):
		for part: String in str(main.args.get("only", "plank,two" if where == "rough" else "plank")).split(","):
			for k: String in str(main.args.get("with", "skirt,skirtS")).split(","):
				await house(where, part, 0.6 if where == "flat" else 0.15)
				take_hold(k)
				var todo := all_open()
				var some := todo.size()
				var at_first := {"the edge": 0, "the legs": 0, "the ground": 0}
				var never := 0
				for q: Array in todo:
					stand_before(q)
					var good := 0
					for t: Array in [["the edge", -0.10], ["the legs", -minf(q[3], Skirts.MOST) * 0.5], ["the ground", -minf(q[3], Skirts.MOST) + 0.05]]:
						await see(q[0] + Vector3(0, t[1], 0))
						if right(q):
							at_first[t[0]] += 1
							good += 1
						elif main.args.has("why"): say("   %s, looked at %s, %.2f deep: %s" % [(q[0] - O).snapped(Vector3.ONE * 0.01), t[0], q[3], _took()])
					if good == 0: never += 1
					var n := Build.parts.size()
					if not right(q): await see(q[0] + Vector3(0, -0.10, 0))
					click()
					await step(6)
					if Build.parts.size() != n + 1:
						want(false, "%s: a press at %s lays one: %s" % [k, (q[0] - O).snapped(Vector3.ONE * 0.01), _took()])
						Build.place(k, q[0].x, q[0].y, q[0].z, q[1])
				want(some > 0 and never == 0 and at_first["the legs"] == some and at_first["the edge"] == some, "%s, %s, %s: of %d edges right at the first look: %s" % [where, part, k, some, at_first])
				want(all_open().is_empty(), "   and nothing under it is open any more: %d left" % all_open().size())
				_foot(k)
				if main.args.has("part") and str(main.args.part).contains("kept") or where != "flat": await _kept(k)
				main.building(false)

## No light under a panel: along its whole length, its outer and its inner side, it goes into the ground.
func _foot(k: String) -> void:
	var least := 1e9
	var tops := 0.0
	var at := Vector3.ZERO
	for p in Build.parts:
		if p.K.fam != "U": continue
		var m := p.mesh.get_aabb()
		tops = maxf(tops, absf(m.end.y))
		for i in 41:
			for z: float in [-0.1, 0.0, 0.1, 0.28]:
				var w := p.X * Vector3(lerpf(p.K.s[0].x, p.K.s[1].x, i / 40.0), 0, z)
				var wet: Variant = Land.fresh(w.x, w.z)
				var g := maxf(Land.height(w.x, w.z), (wet if wet != null else 0.0) - Skirts.WATER + 0.18)
				var into := g - (p.y - minf(p.deep[0], -m.position.y))
				if into < least:
					least = into
					at = w - O
	want(least > 0.05, "   no light under one of them: the least goes %.2f m into the ground (at %s); their tops within %.2f of the floor's" % [least, at.snapped(Vector3.ONE * 0.01), tops])

func rows() -> Array:
	return Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "U").map(func(p: Build.Piece) -> Array: return [p.at, p.deep[0], [p.k, p.v, p.ends if Skirts.stone(p.k) else Vector2i.ZERO, p.walls.size(), p.K.cut.row() if p.K.cut else ""]])

func _kept(k: String) -> void:
	var before := rows()
	var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
	var n := Build.parts.size()
	Build.clear()
	Build.load_saved(L)
	await step(4)
	var after := rows()
	var same := 0
	for r: Array in before:
		if after.any(func(q: Array) -> bool: return q[0].distance_to(r[0]) < 0.02 and absf(q[1] - r[1]) < 0.26 and str(q[2]) == str(r[2])): same += 1
		elif main.args.has("why"): say("   not so any more: %s" % [r])
	want(Build.parts.size() == n and same == before.size(), "   %s: after a save and a load %d of %d pieces, %d of %d panels as they were" % [k, Build.parts.size(), n, same, before.size()])

# ---- the wheel, V, Z

func wheel(n: int) -> void:
	for i in absi(n):
		button(MOUSE_BUTTON_WHEEL_DOWN if n > 0 else MOUSE_BUTTON_WHEEL_UP)
		button(MOUSE_BUTTON_WHEEL_DOWN if n > 0 else MOUSE_BUTTON_WHEEL_UP, false)
		await step(4)

func _do_hand() -> void:
	await house("flat", "plank", 0.9)
	take_hold("skirt")
	var todo := all_open()
	var q: Array = todo[0]
	stand_before(q)
	await see(q[0] + Vector3(0, -0.4, 0))
	var seen := [Skirts.number(Builder.ghost.k, Builder.ghost.v)]
	for i in 5:
		await wheel(1)
		seen.append(Skirts.number(Builder.ghost.k, Builder.ghost.v))
	want(seen in [[0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 0], [0, 1, 2, 3, 4, 6]], "the wheel goes through its looks: %s" % [seen])
	await wheel(-3 if seen[-1] else 2)
	click()
	await step(6)
	var p := Build.parts[-1]
	want(p.k == "skirt" and p.v == 2, "laid as it was seen: %s %d" % [p.k, p.v])
	var next: Array = all_open().filter(func(r: Array) -> bool: return cos(r[1] - q[1]) > 0.9 and (r[0] as Vector3).distance_to(q[0]) < 2.2)[0]
	stand_before(next)
	await see(next[0] + Vector3(0, -0.4, 0))
	want(right(next) and Builder.ghost.v == 2, "the next beside it takes its look: %d, %s" % [Builder.ghost.v, Builder.state])
	Looks.chosen.clear()
	Builder.choose("wall")
	Builder.choose("skirt")
	await see(next[0] + Vector3(0, -0.5, 0))
	want(right(next) and Builder.ghost.v == 2, "and so it does another day: %d" % Builder.ghost.v)
	click()
	await step(6)
	var n := Build.parts.size()
	await see(next[0] + Vector3(0, -0.5, 0))
	want(Builder.state == "bad" and Builder.why == "There is one there already" or Builder.ghost.at().distance_to(next[0]) > 1.0, "where one hangs there is no second: %s" % _took())
	click()
	await step(8)
	tap(KEY_Z)
	await step(8)
	want(Build.parts.size() <= n, "Z takes the last away: %d, %d" % [n, Build.parts.size()])
	take_hold("wall")
	await see(q[0] + Vector3(0, -0.5, 0))
	tap(KEY_V)
	await step(6)
	want(Builder.k == "skirt", "V takes the one he looks at in hand: %s" % Builder.k)
	# what would not do
	await house("flat", "plank", 0.02)
	Build.clear()
	Build.place("floor", O.x, Land.height(O.x, O.z) + 0.03, O.z)
	h().place(Vector3(O.x, Land.height(O.x, O.z + 4.0), O.z + 4.0), PI)
	main.view.y = NAN
	await see(O + Vector3(0, 0.0, 1.0))
	want(Builder.state == "bad", "a floor flat on the ground has nothing under it: %s" % _took())

## The button held, and his look goes along the house.
func _do_row() -> void:
	for k: String in ["skirt", "skirtS"]:
		await house("rough", "plank", 0.9)
		take_hold(k)
		var side: Array = all_open().filter(func(r: Array) -> bool: return cos(r[1] - PI / 2) > 0.9)
		side.sort_custom(func(a: Array, b: Array) -> bool: return a[0].z < b[0].z)
		stand_before(side[side.size() / 2], 5.5, 0.0)
		await see(side[0][0] + Vector3(0, -0.4, -0.3))
		var n := Build.parts.size()
		button(MOUSE_BUTTON_LEFT, true)
		for i in 60:
			await see_quick(side[0][0].lerp(side[-1][0], i / 59.0) + Vector3(0, -0.4, 0))
		await step(10)
		button(MOUSE_BUTTON_LEFT, false)
		await step(6)
		want(Build.parts.size() == n + side.size(), "%s: held along a side of %d edges: %d laid" % [k, side.size(), Build.parts.size() - n])

func see_quick(to: Vector3) -> void:
	var w: Vector3 = (to - main.cam.global_position).normalized()
	var d: Vector3 = -main.cam.global_basis.z
	main.view.yaw += wrapf(atan2(w.x, w.z) - atan2(d.x, d.z), -PI, PI) * 0.8
	main.view.pitch = clampf(main.view.pitch - (asin(w.y) - asin(d.y)) * 0.8, -1.05, 1.45)
	await step()

## By a point (Q): it can cover half of an edge, and what is left is covered by the next.
func _do_half() -> void:
	await house("flat", "plank", 0.9)
	take_hold("skirt")
	var q: Array = all_open().filter(func(r: Array) -> bool: return cos(r[1]) > 0.9)[0]
	stand_before(q, 4.0, 0.0)
	await see(q[0] + Vector3(0, -0.02, 0))
	for i in 3:
		tap(KEY_Q)
		await step(6)
		if Points.pick == 0: break
	want(Points.pick == 0, "Q: it is held by a point: %d, %s" % [Points.pick, _took()])
	var n := Build.parts.size()
	click()
	await step(6)
	if want(Build.parts.size() == n + 1, "and hangs by it: %s" % _took()):
		var p := Build.parts[-1]
		say("   from %.2f to %.2f, at %s" % [p.K.s[0].x, p.K.s[1].x, (p.at - O).snapped(Vector3.ONE * 0.01)])
	Builder._anew()
	await step(4)
	var left := all_open().filter(func(r: Array) -> bool: return cos(r[1]) > 0.9 and r[2] < 0.9)
	if want(left.size() >= 1, "half an edge is left open: %s" % [left.map(func(r: Array) -> float: return r[2])]):
		stand_before(left[0], 4.0, 0.0)
		await see(left[0][0] + Vector3(0, -0.4, 0))
		want(right(left[0]) and Builder.ghost.cut != null, "and the next one takes just that: %s" % _took())
		click()
		await step(6)
		want(all_open().filter(func(r: Array) -> bool: return r[2] < 0.9).is_empty(), "then nothing is left of it")

# ---- held by the floor

func _do_fall() -> void:
	for k: String in ["skirt", "skirtS"]:
		await house("rough", "plank", 0.9)
		cover(k)
		var n := 0
		for p in Build.parts.duplicate():
			if p.K.fam != "U": continue
			n += 1
			if not Build.hung_on(p).is_empty(): want(false, "nothing hangs on a panel")
		var wrong := 0
		var some := 0
		var rows_ := Build.save()
		for q in Build.parts.duplicate():
			if q.k != "floorP": continue
			var due := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "U" and Skirts.hangs(p, q)).size()
			var said := Build.hung_on(q).filter(func(p: Build.Piece) -> bool: return p.K.fam == "U").size()
			some += due
			if due != said: wrong += 1
		want(wrong == 0 and some == n, "%s: each of the %d panels hangs on one floor and is said to fall with it" % [k, n])
		var q: Build.Piece
		for p in Build.parts: if p.k == "floorP" and p.x > O.x and p.z > O.z + 1.0: q = p
		main.building(true, "wall")
		tap(KEY_F)
		h().place(q.at + Vector3(-1.4, 0.1, -1.4), 0.6)
		main.view.y = NAN
		await see(q.at)
		await step(6)
		want(Builder._eyed == q and Builder.with.any(func(p: Build.Piece) -> bool: return p.K.fam == "U"), "F, and he looks at the floor: %s; %s" % [Builder.goes(), Builder.back()])
		var stood := Build.parts.size()
		var going := 1 + Builder.with.size()
		click()
		await secs(2.0)
		want(Build.parts.size() == stood - going and Build.parts.all(func(p: Build.Piece) -> bool: return p.K.fam != "U" or Build.parts.any(func(f: Build.Piece) -> bool: return Skirts.hangs(p, f))), "a press, and it is gone with its panels: %d of %d" % [stood - Build.parts.size(), going])
		tap(KEY_Z)
		await secs(0.4)
		want(Build.parts.size() == stood and Build.save().size() == rows_.size(), "Z: all of it hangs again: %d of %d" % [Build.parts.size(), stood])
		# and one panel by itself
		for p in Build.parts: if p.K.fam == "U" and cos(p.a) > 0.9: q = p
		stand_before([q.at, q.a], 4.0)
		await see(q.at + Vector3(0, -0.5, 0.05))
		await step(6)
		want(Builder._eyed == q and Builder.with.is_empty(), "he looks at a panel: %s, nothing falls with it" % (Builder._eyed.k if Builder._eyed else "nothing"))
		click()
		await secs(0.6)
		want(Build.parts.size() == stood - 1, "and a press takes just that")
		tap(KEY_F)
		main.building(false)

# ---- he and the beasts

func walk(from_: Vector3, to: Vector3, secs_: float) -> void:
	h().place(Vector3(from_.x, maxf(from_.y if from_.y > O.y - 5.0 else -99.0, Land.height(from_.x, from_.z)), from_.z), atan2(to.x - from_.x, to.z - from_.z))
	main.view.y = NAN
	await step(3)
	look(to.x, to.z)
	key(KEY_W)
	for i in roundi(secs_ / F):
		look(to.x, to.z)
		await step()
	key(KEY_W, false)
	await step(6)

func _do_walls() -> void:
	for k: String in ["skirt", "skirtS"]:
		Build.clear()
		_stand("flat", 2.5)
		floors("floorP", -2, 2, -3, 3)
		var d := DOOR.plank as Vector3
		await walk(O + Vector3(1, -9, 6.5), O + Vector3(1, 0, 0), 2.0)
		want(h().p.z < O.z + 2.0, "%s: with nothing there he goes in under the floor: %.2f" % [k, h().p.z - O.z])
		cover(k)
		await walk(O + Vector3(1, -9, 6.5), O + Vector3(1, 0, 0), 2.0)
		want(h().p.z > O.z + 3.2 and h().p.y < O.y - 0.8, "   and a panel stops him: %.2f before the edge" % (h().p.z - O.z - 3.0))
		await walk(O + Vector3(5.5, -9, 0.2), O + Vector3(0, 0, 0.2), 2.0)
		want(h().p.x > O.x + 2.2, "   on the long side as well: %.2f" % (h().p.x - O.x - 2.0))
		# a stair up over it
		put("stair", d.x, -Build.WALL, d.z + 1.2)
		await step(4)
		var low: Array = []
		for p in Build.parts: if p.K.fam == "U": for w: Array in Skirts.walls(p): if w[3] < -0.5: low.append(snappedf(w[1] - w[0], 0.01))
		want(not low.is_empty(), "   behind a stair it is lower: %s" % [low])
		for how: String in ["with the panel behind it", "without"]:
			if how == "without": for p in Build.parts.duplicate(): if p.K.fam == "U": Build.take(p)
			await walk(O + d + Vector3(0, -9, 4.4), O + d + Vector3(0, 0, -3.0), 1.9)
			want(h().p.y > O.y - 0.05 and h().p.z < O.z + 2.8, "   up the stair onto the floor, %s: %.2f from its height, %.2f in from its edge" % [how, h().p.y - O.y, O.z + 3.0 - h().p.z])
			var from_: Vector3 = h().p
			await walk(from_, O + d + Vector3(0, 0, 6), 1.9)
			want(h().p.y < O.y - 1.6 and h().p.z > O.z + 4.0, "   and down it again: %.2f, %.2f out" % [h().p.y - O.y, h().p.z - O.z - 3.0])
		cover(k)
		# taken away, the panel is whole again
		for p in Build.parts.duplicate(): if p.k == "stair": Build.take(p)
		await step(3)
		low = []
		for p in Build.parts: if p.K.fam == "U": for w: Array in Skirts.walls(p): if w[3] < -0.5: low.append(w)
		want(low.is_empty(), "   without the stair it is whole")
	# a low one he steps up on
	Build.clear()
	_stand("flat", 0.30)
	floors("floorP", -2, 2, -3, 3)
	cover("skirtS")
	await walk(O + Vector3(1, -9, 6.0), O + Vector3(1, 0, 0), 1.4)
	want(h().p.y > O.y - 0.1 and h().p.z < O.z + 2.6, "a floor a step high he goes up on, panel and all: %.2f, %.2f" % [h().p.y - O.y, h().p.z - O.z])
	# up on a higher one with a leap
	Build.clear()
	_stand("flat", 1.0)
	floors("floorP", -2, 2, -3, 3)
	for with: String in ["", "skirt", "skirtS"]:
		if with != "": cover(with)
		var s := O + Vector3(1, -9, 4.0)
		h().place(Vector3(s.x, Land.height(s.x, s.z), s.z), PI)
		main.view.y = NAN
		await step(4)
		look(O.x + 1.0, O.z)
		key(KEY_W)
		await secs(0.12)
		tap(KEY_SPACE)
		await secs(1.3)
		key(KEY_W, false)
		await secs(0.3)
		want(h().p.y > O.y - 0.1, "a floor %.1f m up, %s: a leap brings him up: %.2f, %.2f" % [O.y - Land.height(O.x + 1, O.z + 3), with if with else "nothing under it", h().p.y - O.y, h().p.z - O.z])
		for p in Build.parts.duplicate(): if p.K.fam == "U": Build.take(p)

func _do_wet() -> void:
	for k: String in ["skirt", "skirtS"]:
		await house("pond", "plank", 0.3)
		var n := cover(k)
		var most := 0.0
		for p in Build.parts: if p.K.fam == "U": most = maxf(most, p.deep[0])
		want(n > 0, "%s: at the pond %d panels, the deepest %.2f" % [k, n, most])
		_foot(k)
	# too far down for any
	Build.clear()
	_stand("flat", 0.6)
	var up := O.y + 4.9
	for i in 3: Build.place("post", O.x, O.y - 0.6 + i * 2.8, O.z)
	var f := Build.place("floor", O.x, O.y + 7.8, O.z + 1.0)
	take_hold("skirt")
	h().place(Vector3(O.x, Land.height(O.x, O.z + 6.0), O.z + 6.0), PI)
	main.view.y = NAN
	if f != null: await see(f.at + Vector3(0, -0.05, 1.0))
	want(f == null or Builder.state == "bad", "a floor eight metres up: %s" % _took())
	if up > 0.0: main.building(false)

## What they cost: a shape laid out for the first time and one that is known, a look with a panel in hand beside a great house, all of a house covered.
func _do_cost() -> void:
	Build.clear()
	var c := Grounds.spot(62.0, 6.0)
	for q: Array in House.great(c.x, c.z): Build.place("floorP" if q[0] == "floor" else q[0], q[1], q[2] + 0.8, q[3], q[4])
	await step(10)
	say("%d pieces" % Build.parts.size())
	for k: String in ["skirt", "skirtS"]:
		for v in (4 if k == "skirt" else 1):
			Skirts._made.clear()
			for d: float in [0.75, 1.5, 3.0, 5.5]:
				var t := Time.get_ticks_usec()
				var m := Skirts.mesh(k, v, 0, -1.0, 1.0, d, Skirts.OWN, Skirts.OWN)
				var ms := (Time.get_ticks_usec() - t) / 1000.0
				say("   %s %d, %.2f deep: %.2f ms, %d corners, %d faces" % [k, v, d, ms, m.surface_get_array_len(0), m.surface_get_array_index_len(0) / 3])
		take_hold(k)
		var some := all_open()
		var worst := 0.0
		var all := 0.0
		var n := 0
		for i in 60:
			var q: Array = some[i * 7 % some.size()]
			if i % 4 == 0: stand_before(q)
			await step(2)
			var o: Vector3 = main.cam.global_position
			var d: Vector3 = (q[0] + Vector3(sin(i * 1.3), -0.3, 0) - o).normalized()
			var t := Time.get_ticks_usec()
			var s := Build.look(o, d, h().p, 8.0)
			var t1 := Time.get_ticks_usec()
			Build.aim(k, s, o, d, h().p, null, false, null, null)
			var ms := (Time.get_ticks_usec() - t1) / 1000.0
			worst = maxf(worst, ms)
			all += ms
			n += 1
		say("   %s: finding its place %.2f ms, %.2f at most" % [k, all / n, worst])
		var t := Time.get_ticks_usec()
		var m := cover(k)
		say("   %d laid in %.1f ms, %.2f each, all at once" % [m, (Time.get_ticks_usec() - t) / 1000.0, (Time.get_ticks_usec() - t) / 1000.0 / m])
		main.building(false)
		for p in Build.parts.duplicate(): if p.K.fam == "U": Build.take(p)

## Everything else goes on being laid at an edge that is covered as at an open one: the same looks with and without the panels.
func _do_after() -> void:
	var said := {}
	for with: String in ["", "skirt", "skirtS"]:
		Build.clear()
		_stand("rough", 1.0)
		floors("floorP", -2, 2, -3, 3)
		if with != "": cover(with)
		for p in Build.parts: p.pop = 1.0
		for k: String in ["stair", "wall", "door", "stoneT", "floorP", "floor", "post", "beam", "fence"]:
			take_hold(k)
			var other := 0
			var line := ""
			for e: Array in [[Vector3(-1, 0, 3), 0.0], [Vector3(2, 0, 0), PI / 2], [Vector3(1, 0, -3), PI]]:
				for y: float in [0.0, -0.12, -0.5]:
					stand_before([O + e[0], e[1]], 4.0, 0.2)
					Snap.lift = 0.0
					Builder._anew()
					await see(O + e[0] + Vector3(0, y, 0))
					var g := Builder.ghost
					var is_ := "%s %s %s" % [Builder.state, (g.at() - O).snapped(Vector3.ONE * 0.1), snappedf(cos(g.a), 0.1)]
					var key_ := "%s %s %s" % [k, e, y]
					if with == "": said[key_] = is_
					elif k == "stair":      # straight up to it, however low he looks
						var out := Vector3(sin(e[1]), 0, cos(e[1]))
						if Builder.state != "good" or cos(g.a - e[1]) < 0.99 or absf((g.at() - O - e[0]).dot(out) - 1.2) > 0.05:
							line += "\n        %.2f at %s: %s; open it was %s" % [y, e[0], is_, said[key_]]
							other += 1
					elif said[key_] != is_:
						line += "\n        %.2f at %s: %s; open it was %s" % [y, e[0], is_, said[key_]]
						if y > -0.3: other += 1
			if with != "": want(other == 0, "%s with %s under the edge comes where it did%s" % [k, with, line])
		main.building(false)

## In a wood (without ground=build): a bush that stands where a panel comes is hidden, the ones before it are not, and it is back when the panel is gone.
func _do_plants() -> void:
	var it := Things.it
	var some := 0
	var hid := 0
	var back := 0
	for g in Things.kind_of.size():
		if some >= 12: break
		var n: String = Things._list[Things.kind_of[g]].name
		if not (n.contains("ush") or n.begins_with("juniper") or n.begins_with("fern")) or Things.off[g]: continue
		var at := Vector3(Things.raw[g * 16 + 9], Things.raw[g * 16 + 10], Things.raw[g * 16 + 11])
		if absf(at.x) > 250.0 or absf(at.z) > 250.0 or at.y < 1.0 or absf(Land.height(at.x, at.z) - at.y) > 0.5: continue
		some += 1
		await tp(at.x + 6.0, at.z + 6.0)
		Build.clear()
		await step(4)
		Build.place("floorP", at.x, at.y + 2.6, at.z - 1.0)
		await step(4)
		var before := Things.off[g] & 2
		var p := Build.place("skirt", at.x, at.y + 2.6, at.z)
		await step(4)
		if before == 0 and p != null and Things.off[g] & 2: hid += 1
		else: say("   %s at %s: %d before, %s, %d after" % [n, at, before, p, Things.off[g] & 2])
		if p: Build.take(p)
		await step(4)
		if Things.off[g] & 2 == 0: back += 1
	want(some > 5 and hid == some and back == some, "of %d bushes and ferns in the line of a panel %d are hidden, and %d back when it is gone" % [some, hid, back])
	if it == null: return

## Out of the water onto a pier: with panels under it as without.
func _do_swim() -> void:
	var z := 96.0
	while z < 130.0 and Land.height(Grounds.spot(0, z).x, Grounds.spot(0, z).z) > -2.2: z += 1.0
	O = Grounds.spot(0.0, z)
	O.y = 0.8
	for with: String in ["", "skirt", "skirtS"]:
		Build.clear()
		for i in 5: Build.place("pier", O.x, O.y, O.z - i * 2.0)
		if with != "": cover(with)
		h().place(Vector3(O.x + 0.2, 0.0, O.z + 4.0), PI)
		main.view.y = NAN
		await secs(1.0)
		var swam: bool = h().swim
		look(O.x, O.z)
		key(KEY_W)
		await secs(2.0)
		for i in 3:
			tap(KEY_SPACE)
			await secs(0.8)
		key(KEY_W, false)
		await secs(0.3)
		want(with == "" or swam and absf(h().p.y - O.y) < 0.05, "%.1f m of water, %d panels, %s: he swam %s, and stands %.2f from its height, %.2f in" % [-Land.height(O.x, O.z + 2.0), Build.parts.size() - 5, with if with else "none", swam, h().p.y - O.y, O.z + 1.0 - h().p.z])

## A boar and a wolf outside, he under the floor: open they come in to him, covered all round they do not.
func _do_beasts() -> void:
	for with: String in ["", "skirt", "skirtS"]:
		for kind: String in ["boar", "wolf"]:
			Build.clear()
			_stand("flat", 2.5)
			floors("floorP", -2, 2, -3, 3)
			if with != "": cover(with)
			h().place(Vector3(O.x, Land.height(O.x, O.z), O.z), 0.0)
			main.view.y = NAN
			var b: Foe = Beasts.make(kind, O.x + 1.0, O.z + 7.0)
			var near_ := 9.0
			var most := -9.0
			for i in 420:
				Play.S.hp = 100.0
				b.grudge = 9.0
				await step()
				near_ = minf(near_, dist(b.p.x, b.p.z))
				most = maxf(most, minf(2.0 - absf(b.p.x - O.x), 3.0 - absf(b.p.z - O.z)))
			want(most > 0.2 if with == "" else most < 0.05, "%s, %s: it comes %.2f m in under the floor, %.1f from him" % [kind, with if with else "open", most, near_])
			Beasts.list.erase(b)
			b.queue_free()
