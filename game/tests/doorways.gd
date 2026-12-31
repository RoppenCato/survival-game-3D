extends Bot
## Whether a man comes through every doorway up on the walls when he walks at it as people do: W held, his eye on what is beyond it, from straight before it and from beside it, never a step aside and no leap.
##   LIGHT=1 T=170 GODOT="--headless --fixed-fps 60" sh tools/run.sh water=south bot=doorways [ring=x,z,metres] [dt=0.0083] [houses=1: the houses' doors instead] most=165
## A doorway is two walls that end over against each other with nothing between them and floor on both sides. (bot=walls stuck in a gatehouse's by chance only, 8 times of 14: 2026-12-31.)

const TALL := 1.7
const WIDE := 2.8

func play() -> void:
	var dt := float(main.args.get("dt", str(F)))
	var ring := str(main.args.get("ring", "0,0,99999")).split_floats(",")
	if main.args.has("houses"):
		await _houses(ring)
		return
	var D := _doors(ring)
	if not want(D.size() > 0, "%d doorways on the walls" % D.size()): return
	await secs(6.0)      # the first seconds of a run he does not go
	var bad := 0
	var all := 0
	var tight := INF
	var slow := []
	for d: Dictionary in D:
		var held := []
		var lost := 0.0
		for way: float in [1.0, -1.0]:
			for deep: float in [1.3, 0.7]:
				for off: float in [-1.0, -0.6, -0.3, 0.0, 0.3, 0.6, 1.0]:
					for turn: float in [-0.2, 0.2]:
						var n: Vector2 = d.n * way
						var u := Vector2(-n.y, n.x)
						var at: Vector2 = d.m - n * deep + u * off
						if not _free(at, d.y, 0.33) or absf(Things.slab_at(at.x, at.y, d.y) - d.y) > 0.3: continue
						var to: Vector2 = d.m + n * 1.2 + u * turn      # where he looks: past the opening, a hand's breadth beside its middle at most
						var got: float = await _through(at, to, d, n, dt)
						all += 1
						if got < 0.0: held.append([off, turn, -got])
						else: lost = maxf(lost, got - (deep + 0.75) / h().MOVE.run)
		tight = minf(tight, d.free)
		slow.append([lost, d])
		if held.is_empty(): continue
		bad += 1
		want(false, "the doorway at %.1f, %.1f (y %.1f), %.2f m free, holds him %d times, first from %.2f aside, looking %.2f aside" % [d.m.x, d.m.y, d.y, d.free, held.size(), held[0][0], held[0][1]])
	slow.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for q: Array in slow.slice(0, 6): say("   at %.1f, %.1f (y %.1f), %.2f m free, he loses %.2f s at worst" % [q[1].m.x, q[1].m.y, q[1].y, q[1].free, q[0]])
	say("%d doorways, %d walks at them, %d hold him; the narrowest leaves %.2f m, he is %.2f m wide" % [D.size(), all, bad, tight, h().MOVE.r * 2.0])

## The seconds until he is through, or less than 0 if he is not after three.
func _through(at: Vector2, to: Vector2, d: Dictionary, n: Vector2, dt: float) -> float:
	h().p = Vector3(at.x, d.y + 0.02, at.y)
	h().drawn = h().p.y
	h().v = Vector3.ZERO
	h().yaw = atan2(to.x - at.x, to.y - at.y)
	main.view.y = NAN
	main.view.yaw = h().yaw
	await step(4)
	h().p = Vector3(at.x, h().p.y, at.y)
	key(KEY_W)
	var t := 0.0
	var ok := false
	while t < 3.0 and not ok:
		look(to.x, to.y)
		main.step(dt)
		secs_played += dt
		t += dt
		_n += 1
		if _n % 30 == 0: await get_tree().process_frame
		ok = (Vector2(h().p.x, h().p.z) - d.m).dot(n) > 0.75
	key(KEY_W, false)
	await step(2)
	return t if ok else -t

## houses=1: in and out at every house's door that can be opened, E and then W. In a city some stand so close to the next wall that nobody can stand before them: from inside only.
func _houses(ring: PackedFloat64Array) -> void:
	await secs(6.0)
	var D: Array = Data.home().v_doors.filter(func(q: Dictionary) -> bool: return q.has("a") and Vector2(q.x - ring[0], q.z - ring[1]).length() < ring[2])
	var shut := 0
	for d: Dictionary in D:
		var n := Vector2(sin(d.a), cos(d.a))
		var m := Vector2(d.x, d.z)
		var got := []
		for way: float in [1.0, -1.0]:
			var at := m + n * 1.1 * way
			if not _free(at, d.y, 0.33): continue
			await tp(at.x, at.y, m.x, m.y)
			if absf(h().p.y - d.y) > 0.7: continue
			await secs(0.3)
			if "Open" in label(): tap(KEY_E)
			await secs(0.6)
			var ok := false
			for off: float in [0.0, 0.12, -0.12]:      # straight, and a little to either side
				h().p = Vector3(at.x, h().p.y, at.y)
				h().v = Vector3.ZERO
				var to := m - n * 1.4 * way + Vector2(-n.y, n.x) * off
				key(KEY_W)
				for i in 60:
					look(to.x, to.y)
					await step()
					ok = (Vector2(h().p.x, h().p.z) - m).dot(n) * way < -0.6
					if ok: break
				key(KEY_W, false)
				await step(2)
				if ok: break
			got.append([way, ok, h().p.snappedf(0.1), label()])
		if got.is_empty() or got.any(func(g: Array) -> bool: return g[1]): continue
		shut += 1
		say("   shut: %s %s at %.1f, %.1f (y %.1f): %s" % [d.lot.id, d.q[0], d.x, d.z, d.y, got])
	want(shut == 0, "%d doors of houses, %d of them he cannot come through" % [D.size(), shut])

func _doors(ring: PackedFloat64Array) -> Array:
	var D := []
	var W: Array = Data.home().walls.filter(func(q: Array) -> bool: return Vector2(q[0] - ring[0], q[1] - ring[1]).length() < ring[2])
	for i in W.size():
		for j in range(i + 1, W.size()):
			var a: Array = W[i]
			var b: Array = W[j]
			if absf(a[0] - b[0]) > 12.0 or absf(a[1] - b[1]) > 12.0 or a[4] >= 1.0 or b[4] >= 1.0: continue
			for k in 4:
				var p := Vector2(a[(k & 1) * 2], a[(k & 1) * 2 + 1])
				var q := Vector2(b[(k >> 1) * 2], b[(k >> 1) * 2 + 1])
				var l := p.distance_to(q)
				if l < 0.7 or l > WIDE: continue
				var u := (q - p) / l
				var pa := (p - Vector2(a[2 - (k & 1) * 2], a[3 - (k & 1) * 2])).normalized()
				var qa := (q - Vector2(b[2 - (k >> 1) * 2], b[3 - (k >> 1) * 2])).normalized()
				if pa.dot(u) < 0.6 or qa.dot(u) > -0.6: continue
				var m: Vector2 = (p + u * a[4] + q - u * b[4]) / 2.0
				var y: float = Things.slab_at(m.x, m.y, minf(a[5], b[5]) - 1.0)
				if y < maxf(a[6], b[6]) - 0.6 or y < Land.height(m.x, m.y) + 0.8 or minf(a[5], b[5]) < y + TALL: continue
				var n := Vector2(-u.y, u.x)
				if not Things.on_stone(m.x, m.y, y) or not _free(m, y, 0.2): continue
				if not [1.0, -1.0].all(func(s: float) -> bool: return absf(Things.slab_at(m.x + n.x * s * 1.3, m.y + n.y * s * 1.3, y) - y) < 0.3): continue
				if D.any(func(o: Dictionary) -> bool: return o.m.distance_to(m) < 0.5 and absf(o.y - y) < 1.0): continue
				D.append({"m": m, "n": n, "y": y, "free": l - a[4] - b[4]})
	return D

func _free(p: Vector2, y: float, r: float) -> bool:
	for q in Things.walls_near(p.x, p.y):
		if y > q[5] - 0.3 or y + TALL < q[6]: continue
		if Geometry2D.get_closest_point_to_segment(p, Vector2(q[0], q[1]), Vector2(q[2], q[3])).distance_to(p) < q[4] + r: return false
	return true
