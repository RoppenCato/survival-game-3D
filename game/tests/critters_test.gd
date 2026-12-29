extends "res://tests/pets_test.gd"
## The small beasts of the open land (src/critters.gd): each comes where and when it should, is seen, and is gone before he is upon it; what they cost.
##   sh tools/run.sh bot=critters_test out=C:/folder [only=mouse,crab,walk,cost]

const MEADOW := Vector2(-152.0, -56.0)

func _free() -> void:
	for k in Critters.all: Critters.all[k].clear()
	Critters.lone.clear()
	Wild.flocks.clear()

## Goes about till one of a kind is there; then pictures from him and from near, and he walks at it.
func see(k: String, at: Vector2, to: Vector2, hour: float, season := "summer", o := {}) -> void:
	Play.S.season = season
	Play.S.day.t = hour
	await tp(at.x, at.y, to.x, to.y)
	await secs(1.0)
	_free()
	Critters.only = k
	Critters._in[k] = 0.0
	var there := func() -> bool: return Critters.all[k].size() > 0 or Critters.lone.any(func(q): return q.kind == k)
	var moved := 0.0
	var run: bool = o.get("walks", false)
	for i in 900:
		if there.call(): break
		if run or i > 90:
			key(KEY_W)
			if i % 40 == 0: look(to.x, to.y)
		await step()
	key(KEY_W, false)
	if not want(there.call(), "%s: one comes" % k): return
	await secs(o.get("wait", 1.2))
	var where := func() -> Vector3:
		if Critters.all[k].size(): return Critters.all[k][0].p
		for q in Critters.lone: if q.kind == k: return q.b.p
		return Vector3.INF
	var p: Vector3 = where.call()
	if p == Vector3.INF:
		say("  %s: it was gone at once" % k)
		return
	look(p.x, p.z)
	say("  %s: %s, %.1f m from him, %s" % [k, Critters.state(), dist(p.x, p.z), Critters.all[k].map(func(q): return "%s %.2f" % [q.st, q.grow])])
	await pic(k)
	p = where.call()
	if p != Vector3.INF:
		var r: float = o.get("near", 0.7)
		var a := atan2(h().p.x - p.x, h().p.z - p.z) + 0.5
		var c := p + Vector3(0, o.get("up", 0.04), 0)
		await close_(k + "_near", c, Vector3(c.x + sin(a) * r, maxf(Land.height(c.x + sin(a) * r, c.z + cos(a) * r) + 0.12, c.y + r * o.get("high", 0.45)), c.z + cos(a) * r))
	if o.get("stay", false): return
	# he goes straight at it
	var least := 1e9
	var fled := 0
	for i in 260:
		p = where.call()
		if p == Vector3.INF: break
		look(p.x, p.z)
		key(KEY_W)
		await step()
		least = minf(least, dist(p.x, p.z))
		fled = fled + 1 if Critters.all[k].any(func(q): return q.st in ["flee", "dart", "up", "ball"]) else fled
		if (fled == int(o.fled) if o.has("fled") else i == int(o.get("snap", 40))): await pic(k + "_flees")
	key(KEY_W, false)
	say("  the nearest he came: %.1f m; %s" % [least, "it is gone" if where.call() == Vector3.INF else "it is still there, %.1f m off" % dist(p.x, p.z)])

## A place by the water of some depth near here.
func shore(x: float, z: float) -> Vector2:
	for r in range(2, 90):
		for i in 24:
			var a := i * TAU / 24.0
			var s := Vector2(x + sin(a) * r, z + cos(a) * r)
			var k := Land.coast(s.x, s.y)
			if k > 1.2 and k < 2.2 and Land.height(s.x, s.y) < 0.8 and Land.height(s.x, s.y) > 0.05 and Wild._steep(s.x, s.y) < 0.3: return s
	return Vector2(x, z)

func play() -> void:
	var todo := func(k: String) -> bool: return main.args.get("only", "") == "" or k in (main.args.only as String).split(",")
	await secs(1.0)
	var m := MEADOW
	var p: Dictionary = Village.places[0]
	var f := Vector2(p.focus[0], p.focus[1])
	var b := shore(h().p.x, h().p.z)
	var o := Wild._out(b.x, b.y)
	var along := b + Vector2(-o.y, o.x) * 30.0
	say("  the meadow %s, the beach %s" % [m, b])
	if todo.call("hopper"): await see("hopper", m, m + Vector2(30, 10), 13.0, "summer", {"walks": true, "wait": 0.12, "near": 0.5, "snap": 5})
	if todo.call("bee"):
		var g: Array = Things.grow.filter(func(q): return q.k == "berry" and Vector2(q.x, q.z).distance_to(m) < 90.0)
		var at := Vector2(g[0].x, g[0].z)
		await see("bee", at + Vector2(1.9, 0.5), at, 11.0, "summer", {"wait": 6.0, "near": 0.4, "up": 0.0, "stay": true})
	if todo.call("firefly"):
		await see("firefly", m, m + Vector2(30, 10), 23.6, "summer", {"wait": 9.0, "stay": true})
	if todo.call("mouse"): await see("mouse", f + Vector2(26, 3), f + Vector2(-20, 0), 14.0, "summer", {"walks": true, "wait": 0.45, "near": 0.6, "snap": 10})
	if todo.call("rat"): await see("rat", f + Vector2(0, -14), f + Vector2(4, -30), 21.6, "summer", {"wait": 0.4, "near": 0.9, "snap": 8})
	if todo.call("crab"): await see("crab", b, along, 12.0, "summer", {"near": 0.7, "fled": 22})
	if todo.call("fry"): await see("fry", b, along, 12.0, "summer", {"near": 1.2, "up": 0.2, "high": 0.9, "fled": 8, "wait": 2.0})
	if todo.call("lake"):      # the same in the still water of the meadow's pond
		var l := m
		for q in range(2, 40):
			for i in 16:
				var c := m + Vector2(sin(i * TAU / 16.0), cos(i * TAU / 16.0)) * q
				if l == m and Land.fresh(c.x, c.y) != null and Waves.depth(c.x, c.y) > 0.5: l = c
		var d := l
		while Land.fresh(d.x, d.y) != null: d += (m - l).normalized() * 0.3
		await see("fry", d + (m - l).normalized() * 0.8, l, 12.0, "summer", {"near": 1.0, "up": 0.1, "high": 0.9, "fled": 6, "wait": 2.0})
	if todo.call("squirrel"): await see("squirrel", m, m + Vector2(-30, 20), 10.0, "summer", {"near": 1.0, "up": 0.12, "fled": 25})
	if todo.call("hedgehog"): await see("hedgehog", f + Vector2(16, 5), f + Vector2(-4, 2), 20.4, "summer", {"near": 0.9, "up": 0.08, "fled": 30, "wait": 3.0})
	if main.args.get("only", "") == "posts":      # what a fence is made of, and how high its posts are
		await tp(f.x + 12.0, f.y, f.x, f.y)
		var L := Critters.posts(f.x, f.y, 60.0)
		say("  %d posts" % L.size())
		for n in ["bFence_1", "bFence_2", "bFence_3"]:
			var top := {}
			var A: PackedVector3Array = Data.mesh(n, 0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for a in A:
				var k := roundi(a.x / 0.1)
				top[k] = maxf(top.get(k, -9.0), a.y)
			var ks := top.keys()
			ks.sort()
			say("  %s box %s, tops along it: %s" % [n, Things.box(n), ks.map(func(k): return "%.1f:%.2f" % [k * 0.1, top[k]])])
		if L.size(): await close_("post", L[0], L[0] + Vector3(1.2, 0.5, 1.2))
	if todo.call("robin"):
		var W: Array = Things.walls_in(Rect2(f.x - 60.0, f.y - 60.0, 120.0, 120.0)).filter(func(q): return q.size() > 7 and q[7] == 1.0)
		W.sort_custom(func(a, c): return Vector2(a[0], a[1]).distance_to(f) < Vector2(c[0], c[1]).distance_to(f))
		var w := Vector2(W[0][0], W[0][1])
		var to_f := (f - w).normalized()
		await see("robin", w + to_f * 9.0, w, 9.0, "summer", {"near": 0.9, "up": 0.05, "snap": 60, "wait": 5.0})
	if todo.call("wagtail"): await see("wagtail", f + Vector2(16, 6), f, 9.0, "summer", {"near": 0.9, "up": 0.08, "snap": 60, "wait": 5.0})
	Critters.only = ""
	if todo.call("sparrow"):
		Play.S.day.t = 10.0
		await tp(f.x + 9.0, f.y + 6.0, f.x, f.y)
		_free()
		await until(func(): return Wild.flocks.any(func(q): return q.kind == "sparrow" and q.st == "down"), 40.0)
		var S := Wild.flocks.filter(func(q): return q.kind == "sparrow")
		if want(S.size() > 0, "sparrows come down in the yard: %s" % Wild.state()):
			var q: Wild.Bird = S[0].L[0]
			look(q.p.x, q.p.z)
			await pic("sparrow")
			await close_("sparrow_near", q.p, q.p + Vector3(0.7, 0.5, 0.7))
	if todo.call("winter"):
		Play.S.season = "winter"
		await tp(m.x, m.y, m.x + 30.0, m.y)
		_free()
		for i in 60 * 30:
			if i % 200 == 0: look(m.x + 30.0 * cos(i * 0.01), m.y + 30.0 * sin(i * 0.01))
			await step()
		var s := Critters.state()
		want(not ["hopper", "bee", "firefly", "mouse", "crab", "fry", "hedgehog", "wagtail"].any(func(k): return s.has(k)), "in winter only what stays: %s" % s)
		Play.S.season = "summer"
	if todo.call("walk"):
		# what he meets, as he goes: through the meadow and the wood, along the beach, about the village
		Play.S.day.t = 9.0
		for w in [["the meadow and the wood", m, m + Vector2(50, 30)], ["the beach", b, along], ["the village", f + Vector2(30, 5), f + Vector2(-25, -5)]]:
			var seen := {}
			await tp(w[1].x, w[1].y, w[2].x, w[2].y)
			_free()
			for k in WHENS(): Critters._in[k] = randf() * float(Critters.WHEN[k].every[1])
			var was := {}
			for i in 90 * 30:
				if i % 30 == 0:
					var a := sin(i / 700.0) * 1.3
					var u: Vector2 = (w[2] - w[1]) * (1.0 if int(i / 900) % 2 == 0 else -1.0)
					look(h().p.x + u.x * cos(a) - u.y * sin(a), h().p.z + u.x * sin(a) + u.y * cos(a))
				key(KEY_W)
				await step()
				for k in Critters.all:
					for q in Critters.all[k]: if Critters._far(q) < 16.0: was[q] = k
				for q in Critters.lone: was[q] = q.kind
				for q in Wild.flocks: was[q] = q.kind
				for q in Wild.hares: was[q] = "hare"
			key(KEY_W, false)
			for q in was: seen[was[q]] = seen.get(was[q], 0) + 1
			say("  in 90 seconds, %s: %s" % [w[0], seen])
	if todo.call("cost"):
		Play.S.day.t = 11.0
		for w in [["meadow", m], ["beach", b], ["village", f + Vector2(12, 4)]]:
			await tp(w[1].x, w[1].y, w[1].x + 5.0, w[1].y)
			for k in WHENS(): Critters._in[k] = 0.0
			var n := 0
			var all := 0
			var most := 0
			for i in 600:
				if i % 60 < 45: key(KEY_W)
				else: key(KEY_W, false)
				if i % 90 == 0: look(h().p.x + sin(i * 0.02) * 9.0, h().p.z + cos(i * 0.02) * 9.0)
				await step()
				var was := Critters._in.duplicate()
				var t0 := Time.get_ticks_usec()
				Critters.tick(1.0 / 240.0)
				var t := Time.get_ticks_usec() - t0
				all += t
				if t > 500: say("    %d in one frame: looks %s, %s" % [t, Critters._look > 1.09, was.keys().filter(func(k): return was[k] != Critters._in[k] + 1.0 / 240.0 and absf(was[k] - Critters._in[k]) > 0.01)])
				most = maxi(most, t)
				n += 1
			key(KEY_W, false)
			say("  %s: %d microseconds a frame, the dearest %d; %s" % [w[0], all / n, most, Critters.state()])

func WHENS() -> Array: return Critters.WHEN.keys()
