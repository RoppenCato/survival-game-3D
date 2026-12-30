extends Bot
## Whether he can get out through the rock of the cave: from the edge of its floor, every metre and a half of it, he is sent straight at the wall, at a run and in a leap.
## only=houses at=x,z: the same with the dead before every wall of the houses there.
## And whether the dead can: beasts and men are struck down before the wall by a blow that drives them at it, two dozen at a time.
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=cave_leaks [at=x,z,r: only near there] [only=him,dead] [part=0/3: a third of them, for three runs side by side] most=140
const EVERY := 1.5

func play() -> void:
	if part_on("houses"):
		await _houses()
		return
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 12.0), "he is in"): return
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	Cave.it.wolves.clear()
	var only: PackedStringArray = str(main.args.get("at", "0,0,999")).split(",")
	var part: PackedStringArray = str(main.args.get("part", "0/1")).split("/")
	var P := []
	var fs: float = Cave._fs
	var step_ := maxi(1, roundi(EVERY / fs))
	for j in range(2, Cave._fh - 2, step_):
		for i in range(2, Cave._fw - 2, step_):
			var w: float = Cave._wide[j * Cave._fw + i]
			if w < 0.45 or w > 0.45 + EVERY * 1.2: continue
			var x := Cave.AT.x + Cave._fx + i * fs
			var z := Cave.AT.z + Cave._fz + j * fs
			if Vector2(x - Cave.AT.x - float(only[0]), z - Cave.AT.z - float(only[1])).length() > float(only[2]): continue
			var out := Vector2(Cave._wide_at(x - 0.4, z) - Cave._wide_at(x + 0.4, z), Cave._wide_at(x, z - 0.4) - Cave._wide_at(x, z + 0.4))
			if out.length() < 0.1: continue
			P.append([x, z, out.normalized()])
	P = range(P.size()).filter(func(k: int) -> bool: return k % int(part[1]) == int(part[0])).map(func(k: int) -> Array: return P[k])
	if part_on("dead"): await _dead(P)
	if not part_on("him"): return
	var holes := []
	for q: Array in P:
		Play.S.hp = Play.max_hp()
		for leaps: bool in [false, true]:
			var yaw := atan2(q[2].x, q[2].y)
			h().place(Vector3(q[0], Cave.height(q[0], q[1]) + 0.05, q[1]), yaw)
			h().v = Vector3.ZERO
			main.view.yaw = yaw
			main.hands.k.w = 1.0
			main.hands.k.shift = leaps
			for n in 75:
				if leaps and n % 25 == 12: main.hands.jump = true
				main.step(F)
				if not Cave.inside(): break
			main.hands.k.w = 0.0
			main.hands.k.shift = false
			if not Cave.inside():
				Cave.enter()
				await until(func(): return Cave.inside() and UI.fading == null, 12.0)
				continue
			var left := Cave._wide_at(h().p.x, h().p.z)
			# on top of a wide slab he is nowhere near the rock, though the floor's plan has a hole there
			if Cave.it.dress.solids.any(func(o: Array) -> bool: return Vector2(o[0] - h().p.x, o[1] - h().p.z).length() < o[2] + 0.1 and h().p.y > o[3] - 0.15) and not Cave.rock(h().p.x, h().p.y + 1.0, h().p.z): continue
			if left < -0.8 and Cave.deck(h().p.x, h().p.z) == -INF and not h().swim and Cave._read(Cave._high, h().p.x, h().p.z) > Cave.ABYSS:
				say("   he stands on %s at %.2f, the floor there %.2f" % [h().on.name if h().on else "the floor", h().p.y - Cave.AT.y, Cave.height(h().p.x, h().p.z) - Cave.AT.y])
				if str(main.args.get("out", "")) != "": await pic("in_the_rock")
				holes.append([q[0] - Cave.AT.x, q[1] - Cave.AT.z, left, leaps, h().p.x - Cave.AT.x, h().p.y - Cave.AT.y, h().p.z - Cave.AT.z])
		await get_tree().process_frame
	holes.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	for o: Array in holes.slice(0, 40): say("   from %.1f, %.1f %s he comes %.1f m into the rock, to %.1f, %.1f, %.1f" % [o[0], o[1], "in a leap" if o[3] else "at a run", -o[2], o[4], o[5], o[6]])
	want(holes.is_empty(), "%d places at the foot of the walls tried, %d ways through the rock" % [P.size(), holes.size()])

func part_on(k: String) -> bool: return k in str(main.args.get("only", "him,dead")).split(",")

func _dead(P: Array) -> void:
	var door: Dictionary = Cave.path()[0]
	P = P.filter(func(q: Array) -> bool: return Vector2(q[0] - door.x, q[1] - door.z).length() > 14.0)      # by its mouth he would go out, and the cave with him
	var out := 0
	var worst := 0.0
	var n := 0
	for i in range(0, P.size(), 24):
		var L := []
		for k in range(i, mini(i + 24, P.size())):
			var q: Array = P[k]
			var kind: String = ["wolf", "boar", "wolf", "sword"][k % 4]
			var b := Beasts.make(kind, q[0] - q[2].x * 0.4, q[1] - q[2].y * 0.4, {"cave": true})
			b.yaw = atan2(q[2].x, q[2].y) + [0.0, 1.5, -1.2, 3.1][k / 4 % 4]
			b.d = 5.0
			L.append([b, q])
		h().place(Vector3(P[i][0] - P[i][2].x * 3.0, Cave.height(P[i][0], P[i][1]), P[i][1] - P[i][2].y * 3.0), 0.0)
		for k in 6: main.step(F)
		if not want(Cave.inside(), "he is still in the cave"): return
		L = L.filter(func(o: Array) -> bool: return is_instance_valid(o[0]))
		for o: Array in L:
			var b: Foe = o[0]
			if not b.alive: continue
			b.push = Vector3(o[1][2].x, 0, o[1][2].y) * 5.0
			b.hurt(9999.0, b.p - Vector3(o[1][2].x, 0, o[1][2].y), 1.6, {})
		for k in 150:
			for o: Array in L: if is_instance_valid(o[0]) and o[0].fig: o[0].fig.visible = true
			main.step(F)
		for o: Array in L:
			if not is_instance_valid(o[0]) or o[0].fig == null or o[0].fig.fall == null: continue
			var b: Foe = o[0]
			n += 1
			var at: Vector3 = b.fig.fall.place()
			var left := Cave._wide_at(at.x, at.z)
			worst = minf(worst, left)
			var up := at.y - Cave.height(at.x, at.z)
			if left < -0.8 or left > 0.3 and up > 1.2:      # half of it in the rock is as far as it may stick
				out += 1
				if out < 12: say("   a %s from %.1f, %.1f lies %.1f m in the rock, %.1f m over the floor there" % [b.k, o[1][0] - Cave.AT.x, o[1][1] - Cave.AT.z, -left, up])
		for o: Array in L: if is_instance_valid(o[0]): Beasts.gone(o[0])
		await get_tree().process_frame
	want(n > P.size() / 2 and out == 0, "%d struck down at the foot of the walls, %d of them gone into the rock (the deepest %.2f m)" % [n, out, -worst])

func _houses() -> void:
	var at: PackedStringArray = str(main.args.get("at", "0,0")).split(",")
	await tp(float(at[0]), float(at[1]))
	await secs(2.0)
	for b: Foe in Beasts.list.duplicate(): Beasts.gone(b)
	var P := []
	for w: Array in Things.walls:
		if w[4] > 0.6 or w[5] - Land.height(w[0], w[1]) < 1.6: continue      # over a fence they may fall
		var a := Vector2(w[0], w[1])
		var b := Vector2(w[2], w[3])
		if a.distance_to(b) < 1.2 or a.distance_to(Vector2(h().p.x, h().p.z)) > 45.0: continue
		var off := (b - a).orthogonal().normalized()
		for side: float in [-1.0, 1.0]:
			for u: float in [0.3, 0.7]:
				var q := a.lerp(b, u) + off * side * (0.65 + float(w[4]))
				if Things.near(q.x, q.y).any(func(o: Array) -> bool: return Vector2(o[0] - q.x, o[1] - q.y).length() < o[2] + 0.5): continue
				if Things.walls_near(q.x, q.y).any(func(o: Array) -> bool: return not is_same(o, w) and Geometry2D.get_closest_point_to_segment(q, Vector2(o[0], o[1]), Vector2(o[2], o[3])).distance_to(q) < 0.6): continue
				P.append([q, -off * side, w])
	var n := 0
	var out := 0
	for i in range(0, P.size(), 20):
		var L := []
		for k in range(i, mini(i + 20, P.size())):
			var q: Array = P[k]
			var b := Beasts.make(["sword", "wolf", "sword", "boar"][k % 4], q[0].x, q[0].y)
			b.yaw = atan2(q[1].x, q[1].y) + [0.0, 1.5, -1.2, 3.1][k / 4 % 4]
			L.append([b, q])
		main.step(F)
		for o: Array in L:
			var u := Vector3(o[1][1].x, 0, o[1][1].y)
			o.append(_side(o[0].p, o[1][2]))
			o[0].push = u * 5.0
			o[0].hurt(9999.0, o[0].p - u, 1.6, {})
		for k in 150: main.step(F)
		for o: Array in L:
			if not is_instance_valid(o[0]) or o[0].fig == null or o[0].fig.fall == null: continue
			n += 1
			var p: Vector3 = o[0].fig.fall.place()
			if _side(p, o[1][2]) * o[2] < -0.05:
				out += 1
				if out < 30: say("   a %s at %.1f, %.1f lies %.2f m beyond the wall (%.1f m long, %.2f thick, from %.1f to %.1f over the ground, struck %.1f along it, lies %.1f along) %s" % [o[0].k, o[1][0].x, o[1][0].y, absf(_side(p, o[1][2])), Vector2(o[1][2][2] - o[1][2][0], o[1][2][3] - o[1][2][1]).length(), o[1][2][4], o[1][2][6] - Land.height(p.x, p.z), o[1][2][5] - Land.height(p.x, p.z), _along(Vector3(o[1][0].x, 0, o[1][0].y), o[1][2]), _along(p, o[1][2]), o[1][2].slice(7)])
		for o: Array in L: if is_instance_valid(o[0]): Beasts.gone(o[0])
		await get_tree().process_frame
	want(n > 5 and out == 0, "%d struck down before the walls of houses (of %d), %d of them lie beyond the wall" % [n, P.size(), out])

func _side(p: Vector3, w: Array) -> float:
	var e := Vector2(w[2] - w[0], w[3] - w[1]).normalized()
	return Vector2(p.x - w[0], p.z - w[1]).dot(Vector2(-e.y, e.x))

func _along(p: Vector3, w: Array) -> float:
	return Vector2(p.x - w[0], p.z - w[1]).dot(Vector2(w[2] - w[0], w[3] - w[1]).normalized())
