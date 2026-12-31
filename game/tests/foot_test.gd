extends "res://tests/panels_test.gd"
## What he lays at the foot of a wall himself (skirts.gd; Robin, 2026-12-31: "It should be done by the player with "panel"-options"), with the keys and the mouse as he would: round a house on flat ground and on a slope, every look the wheel
## has there, the stone before the door by itself, the corners, a wall pushed out, what falls, what goes along with G, the price, the save, and what stood in a save from before.
##   T=290 LIGHT=1 GODOT="--fixed-fps 60 --headless" sh tools/run.sh ground=build bot=foot_test most=270 [part=none,round,wheel,held,corner,before,push,fall,along,price,walk,save,free]

const FEET := ["none", "round", "wheel", "held", "corner", "before", "push", "fall", "along", "price", "walk", "save", "free"]

func play() -> void:
	for part: String in str(main.args.get("part", ",".join(FEET))).split(","):
		say("== " + part)
		Build.clear()
		Builder._deeds = []
		Looks.chosen.clear()
		main.building(false)
		await call("_do_" + part)
		for k in [KEY_W, KEY_SHIFT, KEY_CTRL]: key(k, false)

## Every outer wall on the ground: [the middle of its foot, the turn it looks out at, the wall].
func feet() -> Array:
	var o := []
	for q in Build.parts:
		if q.K.fam != "W": continue
		var e := Skirts.foot_of(q, Build.near(q.x, q.z, 3.6), O + (q.at - O) * 2.0)
		if e != null: o.append([e.at, e.a, q])
	return o

func what() -> int: return Skirts.number(Builder.ghost.k, Builder.ghost.v) if Builder.ghost != null else -1

func panels() -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "U")

func choose(n: int) -> void:
	Looks.chosen[Skirts.TILE] = [n, 0]
	take_hold(Skirts.TILE)

## Nothing at his walls' feet that he has not laid.
func _do_none() -> void:
	for part: String in ["plank", "log", "stone"]:
		await house("flat", part, 0.02)
		var n := 0
		for p in Build.parts: for q: Array in p.lean.more if p.K.fam == "W" else []: if q[0] in [Shades.mesh("footRow0"), Shades.mesh("footRow1"), Shades.mesh("footRow2"), Shades.mesh("footStep")]: n += 1
		want(n == 0, "%s: no stone that he has not laid: %d" % [part, n])

## Round the house: each look at each wall, at the first look and at one press.
func _do_round() -> void:
	for where: String in str(main.args.get("place", "flat,slope")).split(","):
		for part: String in str(main.args.get("only", "plank,log")).split(","):
			for n: int in ([5, 0, 4] if where == "flat" else [5, 4]):
				await house(where, part, 0.02 if where == "flat" else -0.55)
				choose(n)
				var L := feet()
				var good := 0
				var laid := 0
				for q: Array in L:
					stand_before(q, 3.6)
					await see(q[0] + Vector3(0, 0.15, 0))
					var due := Skirts.DOORSTEP if (q[2] as Build.Piece).k == "door" else n
					if right(q) and what() == due: good += 1
					else: say("   at %s (%s) %d and not %d: %s" % [(q[0] - O).snapped(Vector3.ONE * 0.01), q[2].k, what(), due, _took()])
					var was := Build.parts.size()
					click()
					await step(6)
					if Build.parts.size() == was + 1: laid += 1
				want(L.size() > 0 and good == L.size() and laid == L.size(), "%s, %s, %s: of %d walls right at the first look %d, laid %d" % [where, part, Skirts.NAMES[n], L.size(), good, laid])
				_on_the_ground()
				main.building(false)

## A row lies on the ground from its one end to its other, a panel goes into it; and neither stands in the wall's own face.
func _on_the_ground() -> void:
	var worst := 0.0
	var light := 1e9
	for p: Build.Piece in panels():
		var D := p.deep
		if D.size() < 6: continue      # it hangs under the floor
		for i in 9:
			var w := p.X * Vector3(lerpf(D[3], D[4], i / 8.0), 0, D[5])
			var g := Build.ground_at(w.x, w.z) - p.y
			if Skirts.number(p.k, p.v) == Skirts.ROW: worst = maxf(worst, absf(lerpf(D[6], D[7], i / 8.0) - g))
			elif p.v >= Skirts.RAISED: light = minf(light, g + D[0] - D[8])
	want(worst < 0.12, "   a row is never more than %.2f from the ground under it" % worst)
	if light < 1e8: want(light > 0.05, "   a panel goes at least %.2f into it" % light)

## The wheel gives there what there is for that place, and the name and the price go with it.
func _do_wheel() -> void:
	await house("flat", "plank", 0.02)
	take_hold(Skirts.TILE)
	var L := feet()
	var q: Array = L.filter(func(r: Array) -> bool: return r[2].k == "wall")[0]
	stand_before(q, 3.6)
	await see(q[0] + Vector3(0, 0.15, 0))
	var seen := [what()]
	for i in 6:
		await wheel(1)
		seen.append(what())
	want(seen == [5, 0, 1, 2, 3, 4, 5], "at a wall's foot on the ground field stones first, then the wheel goes through the others: %s" % [seen])
	want(Builder.label(Builder.k) == "Field stones", "it is called so: %s" % Builder.label(Builder.k))
	want(Builder.looks[1].size() == 6, "six are shown over the bar: %d" % Builder.looks[1].size())
	q = L.filter(func(r: Array) -> bool: return r[2].k == "door")[0]
	stand_before(q, 3.6)
	await see(q[0] + Vector3(0, 0.15, 0))
	want(what() == Skirts.DOORSTEP and Builder.label(Builder.k) == "Doorstep", "before a door it is the stone: %s" % Builder.label(Builder.k))
	await wheel(1)
	want(what() == Skirts.DOORSTEP, "and nothing else goes there")
	# under a floor on posts, a wall over its edge, a door
	await house("flat", "plank", 0.6)
	Looks.chosen.clear()
	take_hold(Skirts.TILE)
	var todo := all_open()
	q = todo.filter(func(r: Array) -> bool: return not Build.parts.any(func(p: Build.Piece) -> bool: return p.k == "door" and p.at.distance_to(r[0]) < 0.1))[0]
	stand_before(q)
	await see(q[0] + Vector3(0, -0.3, 0))
	seen = [[what(), Builder.ghost.v]]
	for i in 6:
		await wheel(1)
		seen.append([what(), Builder.ghost.v])
	want(seen.map(func(e: Array) -> int: return e[0]) in [[0, 1, 2, 3, 4, 5, 0], [0, 1, 2, 3, 4, 0, 1]] and seen.all(func(e: Array) -> bool: return e[1] < Skirts.RAISED), "under a floor they hang: %s" % [seen])

## The button held along a side with a door in it.
func _do_held() -> void:
	await house("flat", "log", 0.02)
	choose(5)
	var side := feet().filter(func(r: Array) -> bool: return cos(r[1]) > 0.9)
	side.sort_custom(func(a: Array, b: Array) -> bool: return a[0].x < b[0].x)
	stand_before(side[side.size() / 2], 5.0, 0.0)
	await see(side[0][0] + Vector3(-0.3, 0.1, 0))
	button(MOUSE_BUTTON_LEFT, true)
	for i in 70:
		await see_quick(side[0][0].lerp(side[-1][0], i / 69.0) + Vector3(0, 0.1, 0))
	await step(10)
	button(MOUSE_BUTTON_LEFT, false)
	await step(6)
	var N := panels().map(func(p: Build.Piece) -> int: return Skirts.number(p.k, p.v))
	want(N.size() == side.size() and N.count(6) == 1 and N.count(5) == side.size() - 1, "the button held along %d walls: %s" % [side.size(), N])

func end(p: Build.Piece, i: int) -> Vector3: return p.X * Vector3(p.deep[4 if i else 3], 0, p.deep[5])

## Round a corner: the two meet out there, whichever is laid first; inward as well.
func _do_corner() -> void:
	for part: String in ["plank", "two", "log"]:
		for n: int in [5, 0, 4]:
			await house("flat", part, 0.02)
			for q: Array in feet():
				var R := Build.near(q[2].x, q[2].z, 3.6)
				var e := Skirts.foot_of(q[2], R)
				Looks.chosen[Skirts.TILE] = [n, 0]
				var F := Skirts._forms(e, Vector2(-1, 1), null, q[2], e, Vector2.ZERO, R)
				var f: Array = F[Skirts._pick(F, q[2], R)]
				Build.place(f[0], e.at.x, e.at.y, e.at.z, e.a, 0, null, f[1])
			var far := 0.0
			var met := 0
			for p: Build.Piece in panels(): for i in 2: for q: Build.Piece in panels(): for j in 2:
				if q.id <= p.id or Timbers._flat(p.X * p.K.s[i], q.X * q.K.s[j]) > Timbers.NEAR or Skirts.DOORSTEP in [Skirts.number(p.k, p.v), Skirts.number(q.k, q.v)]: continue
				if n < 4 and Skirts._at_post(p, p.X * p.K.s[i], Build.near(p.x, p.z, 3.6)): continue      # wood ends against a post of his
				met += 1
				far = maxf(far, Vector2(end(p, i).x - end(q, j).x, end(p, i).z - end(q, j).z).length())
			want(met >= (4 if n > 3 else 2) and far < 0.03, "%s, %s: %d times two meet, %.2f apart at the most" % [part, Skirts.NAMES[n], met, far])

## A row lies before a panel that hangs under a floor; two that cover do not stand in one place.
func _do_before() -> void:
	await house("flat", "plank", 0.6)
	choose(0)
	var q: Array = all_open().filter(func(r: Array) -> bool: return cos(r[1] - PI / 2.0) > 0.9)[0]
	stand_before(q)
	await see(q[0] + Vector3(0, -0.3, 0))
	click()
	await step(8)
	want(panels().size() == 1 and panels()[0].v == 0, "boards under the floor")
	await see(q[0] + Vector3(0, -0.3, 0))
	want(Builder.state == "bad" and Builder.why == "There is one there already", "and no others there: %s" % _took())
	choose(5)
	await step(4)
	await see(q[0] + Vector3(0, -0.5, 0))
	want(right(q) and what() == 5, "field stones before them: %s" % _took())
	click()
	await step(8)
	want(panels().size() == 2, "they lie there")
	await see(q[0] + Vector3(0, -0.5, 0))
	want(Builder.state == "bad", "and a second row does not: %s" % Builder.why)
	choose(4)
	await step(4)
	await see(q[0] + Vector3(0, -0.5, 0))
	want(Builder.state == "bad" or not right(q), "nor laid stone: %s" % Builder.why)

## A wall pushed out takes what stands at its foot along, and back.
func _do_push() -> void:
	for n: int in [5, 0, 4]:
		await house("flat", "log", 0.02)
		var w: Build.Piece = feet().filter(func(r: Array) -> bool: return r[2].k == "logs" and absf(r[0].z - O.z) < 0.1 or r[2].k == "logs" and absf(r[0].z - O.z - 2.0) < 0.1 and r[0].x < O.x)[0][2]
		var e := Skirts.foot_of(w, Build.near(w.x, w.z, 3.6))
		choose(n)
		stand_before([e.at, e.a], 3.6)
		await see(e.at + Vector3(0, 0.15, 0))
		click()
		await step(6)
		var p: Build.Piece = panels()[0]
		var was := p.deep.duplicate()
		var no := Build.push(w.d, 2 * int(signf(w.X.basis.z.dot(p.X.basis.z))))
		await step(3)
		want(no == "" and Build.of(p) == p and absf(p.deep[5] - was[5] - 0.6) < 0.02 and p.deep[4] - p.deep[3] > 2.05, "%s: it goes out with its wall: %s" % [Skirts.NAMES[n], p.deep])
		Build.push(w.d, -2 * int(signf(w.X.basis.z.dot(p.X.basis.z))))
		await step(3)
		want(p.deep == was, "   and back as it was")

## It falls with its wall, and F says so; Z brings both back.
func _do_fall() -> void:
	await house("flat", "plank", 0.02)
	foot(5)
	await step(3)
	var n := panels().size()
	var wrong := 0
	for r: Array in feet():
		var L := Build.parts.filter(func(p: Build.Piece) -> bool: return p.K.fam == "U" and Skirts.hangs(p, r[2]))
		if L.size() != 1 or (L[0].k == "skirtS" and L[0].v == 3) != (r[2].k == "door") or not Build.hung_on(r[2]).has(L[0]) and not Build.parts.any(func(p: Build.Piece) -> bool: return p.K.fam == "F" and Skirts.hangs(L[0], p)): wrong += 1
	want(n == feet().size() and wrong == 0, "each of the %d belongs to one wall (stones to the floor's edge as well), the doorstep to the door" % n)
	var w: Build.Piece = feet().filter(func(r: Array) -> bool: return r[2].k == "door")[0][2]
	var stood := Build.parts.size()
	main.building(true, "wall")
	tap(KEY_F)
	stand_before([w.at, 0.0], 3.6)
	await see(w.at + Vector3(0.4, 1.2, 0))
	await step(6)
	want(Builder._eyed == w and Builder.with.any(func(p: Build.Piece) -> bool: return p.K.fam == "U"), "F at the door: %s (%s), he at %s, the door at %s %d" % [Builder.goes(), (Builder._eyed.at - O).snapped(Vector3.ONE * 0.01) if Builder._eyed else "", (h().p - O).snapped(Vector3.ONE * 0.01), (w.at - O).snapped(Vector3.ONE * 0.01), w.open])
	click()
	await secs(1.5)
	want(Build.parts.size() < stood - 1 and not panels().any(func(p: Build.Piece) -> bool: return p.v == 3), "it is gone with its stone: %d of %d" % [Build.parts.size(), stood])
	tap(KEY_Z)
	await secs(0.4)
	want(Build.parts.size() == stood and panels().size() == n, "Z: all is back: %d of %d" % [Build.parts.size(), stood])

## G: a wall with its stones to another place, and the stones by themselves.
func _do_along() -> void:
	Build.clear()
	_stand("flat", 0.02)
	put("wall", 0, 0, 0)
	put("door", 6, 0, 0)
	Looks.chosen[Skirts.TILE] = [5, 0]
	main.building(true, Skirts.TILE)
	h().place(O + Vector3(0, 0, 3.6), PI)
	main.view.y = NAN
	await see(O + Vector3(0, 0.15, 0))
	want(what() == 5 and Builder.state == "good", "before a wall that stands alone, on the side he stands on: %s" % _took())
	click()
	await step(6)
	want(panels().size() == 1 and cos(panels()[0].a) > 0.99, "it looks toward him")
	var w: Build.Piece = Build.parts[0]
	await see(O + Vector3(0, 1.6, 0))
	tap(KEY_G)
	await step(4)
	want(Moved.on() and Moved.rows.size() == 2, "G at the wall takes both: %d" % Moved.rows.size())
	h().place(O + Vector3(3.0, 0, 7.0), 0.0)
	await see(O + Vector3(3.0, 0.0, 10.5))
	click()
	await step(6)
	var p: Build.Piece = panels()[0] if panels() else null
	want(not Moved.on() and p != null and Build.near(p.x, p.z, 1.0).any(func(q: Build.Piece) -> bool: return q.k == "wall" and q.at.distance_to(p.at) < 0.05) and p.at.distance_to(w.at) > 5.0, "set down with its stones: %s" % [(p.at - O).snapped(Vector3.ONE * 0.01) if p else "none"])
	if p == null: return
	# the row alone: only where a row can lie
	h().place(p.X * Vector3(0, 0, 3.4), p.a + PI)
	main.view.y = NAN
	await see(p.X * Vector3(0, p.deep[6] + 0.1, p.deep[5]))
	tap(KEY_G)
	await step(4)
	want(Moved.on() and Moved.rows.size() == 1 and what() == 5, "G at the stones takes them: %s" % _took())
	h().place(O + Vector3(6, 0, 3.6), PI)
	main.view.y = NAN
	await see(O + Vector3(6, 0.15, 0))
	want(Builder.state == "bad", "before a door they do not go: %s" % Builder.why)
	tap(KEY_G)
	await step(4)
	want(not Moved.on() and panels().size() == 1, "G again: back where they were")

func _do_price() -> void:
	for f: Array in [["skirt", 0, "wood", 1], ["skirt", 6, "wood", 1], ["skirtS", 0, "stone", 2], ["skirtS", 1, "stone", 2], ["skirtS", 4, "stone", 2], ["skirtS", 2, "stone", 1], ["skirtS", 3, "stone", 2]]:
		want(Skirts.cost(f[0], f[1]) == {f[2]: f[3]}, "%s: %s" % [Skirts.name_of(f[0], f[1]), Skirts.cost(f[0], f[1])])
	want(Decor.tile_of("skirtS") == "skirt" and Decor.tile_of("skirt") == "skirt", "all of it is one tile")
	want(Builder.GROUPS.any(func(g: Array) -> bool: return "skirt" in g[1]) and not Builder.GROUPS.any(func(g: Array) -> bool: return "skirtS" in g[1]), "and one on the board")

## He goes in and out over the stone before the door, over a row of stones up to the wall, and stands before what covers.
func _do_walk() -> void:
	await house("flat", "plank", 0.02)
	foot(5)
	var q: Array = feet().filter(func(r: Array) -> bool: return r[2].k == "door")[0]
	Build.swing((q[2] as Build.Piece).d)
	await secs(0.7)
	var held := []
	for a: int in [0, 20, -20]:
		for s: int in [1, -1]:
			var way := Vector3(sin(q[1] + PI + deg_to_rad(a)), 0, cos(q[1] + PI + deg_to_rad(a))) * s
			if not await _goes(q[0] - way * 1.5, way, 2.4): held.append([a, s])
	want(held.is_empty(), "in and out over the doorstep, straight and aslant; held: %s" % [held])
	for n: int in [5, 0, 4]:
		for p in panels(): Build.take(p)
		foot(n)
		var w: Array = feet().filter(func(r: Array) -> bool: return r[2].k == "wall")[0]
		var out := Vector3(sin(w[1]), 0, cos(w[1]))
		await _goes(w[0] + out * 2.0, -out, 5.0, 1.2)
		var off: float = (h().p - (w[0] as Vector3)).dot(out)
		var front: float = Build.near(w[0].x, w[0].z, 1.0).filter(func(p: Build.Piece) -> bool: return p.K.fam == "U" and p.at.distance_to(w[0]) < 0.1)[0].deep[5]
		say("   %s: he stands %.2f before the wall's line, it %.2f" % [Skirts.NAMES[n], off, front])
		want(off > 0.2 and off < 0.9 and (n == 5 or off > front), "and before the wall he stands")

func _goes(from_: Vector3, way: Vector3, far: float, most := 1.5) -> bool:
	h().place(Vector3(from_.x, Build.ground_at(from_.x, from_.z), from_.z), atan2(way.x, way.z))
	main.view.y = NAN
	await step(2)
	var to := from_ + way * (far + 1.0)
	key(KEY_W)
	var ok: bool = await until(func() -> bool:
		look(to.x, to.z)
		return (h().p - from_).dot(way) > far, most)
	key(KEY_W, false)
	await step(3)
	return ok

## A save keeps all of it, and one from before has its panels as they were.
## X: each of them exactly where he looks, on the ground, on a slope and on a floor of his, held by what is there; it goes along nothing and nothing goes along it.
func _do_free() -> void:
	main.building(true, Skirts.TILE)
	tap(KEY_X)
	await step(3)
	want(Builder.freely, "X: he lays it freely")
	for land: String in ["flat", "slope"]:
		_stand(land, 0.02)
		for n in Skirts.FORMS.size():
			Build.clear()
			h().place(O + Vector3(0, 0, 4.2), PI)
			main.view.y = NAN
			Looks.chosen[Skirts.TILE] = [n, 0]
			var to := O + Vector3(-1.5 + 0.5 * n, 0, 0.3 * n - 0.6)
			to.y = Build.ground_at(to.x, to.z)
			await see(to)
			await see(to)
			Builder.turned = PI / 2.0 if n == Skirts.ROW else null
			await step(3)
			want(what() == n and Builder.state == "good" and Builder.looks and Builder.looks[1].size() == 7, "%s, %s: %s" % [land, Skirts.NAMES[n], _took()])
			click()
			await step(6)
			var p: Build.Piece = Build.parts[-1] if Build.parts else null
			if p == null: continue
			var l := p.X * p.K.s[0]
			want(p.loose and Build.parts.size() == 1 and Vector2(p.x - to.x, p.z - to.z).length() < 0.12 and absf(p.y - to.y - (0.0 if n >= Skirts.ROW else 1.0)) < 0.12, "it stands where he looked: %s" % (p.at - to))
			if n == Skirts.ROW: want(absf(p.deep[6] - (Build.ground_at(l.x, l.z) - p.y)) < 0.12, "and along the ground: %s, %.2f" % [p.deep, Build.ground_at(l.x, l.z) - p.y])
			await _kept(Skirts.NAMES[n])
			want(panels().size() == 1 and panels()[0].loose and Skirts.number(panels()[0].k, panels()[0].v) == n, "and is as it was laid")
	Build.clear()
	# on a floor over the ground
	_stand("flat", 1.2)
	put("floorP", 0, 0, 0)
	h().place(O + Vector3(0, 0, 4.4), PI)
	main.view.y = NAN
	Looks.chosen[Skirts.TILE] = [5, 0]
	await see(O + Vector3(0, 0.05, 0.3))
	click()
	await step(6)
	var s: Build.Piece = Build.parts[-1]
	want(s.loose and s.h > 0.0 and absf(s.y - O.y) < 0.12 and s.deep[6] == 0.0, "on a floor a row lies level on it: %s %s" % [s.at - O, s.deep])
	tap(KEY_X)
	await step(3)

func _do_save() -> void:
	for n: int in [5, 1, 4]:
		await house("slope", "log", -0.55)
		foot(n)
		await _kept(Skirts.NAMES[n])
	await house("flat", "plank", 0.6)
	cover("skirtS")
	for p: Build.Piece in panels(): p.v = p.id % 2      # as they stood in one: which of two alike
	var L: Array = JSON.parse_string(JSON.stringify(Build.save()))
	Build.clear()
	Build.load_saved(L)
	await step(3)
	want(panels().all(func(p: Build.Piece) -> bool: return not Skirts.at_foot(p.k, p.v) and p.deep.size() == 3 and Skirts.name_of(p.k, p.v) == "Laid stone"), "laid stone under a floor is what it was")
