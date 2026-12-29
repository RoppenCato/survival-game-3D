extends Bot
## The small beasts of the cave, each brought out and watched: do they stay on their ground, do they go when they should, are they back the next time.
## And whether what is laid in the cave stands on its floor (only=stands).
##   sh tools/run.sh bot=cave_beasts out=C:/folder [only=bats,rat]

func stand(x: float, z: float, tox: float, toz: float) -> void:
	h().p = Vector3(Cave.AT.x + x, Cave.height(Cave.AT.x + x, Cave.AT.z + z), Cave.AT.z + z)
	h().v = Vector3.ZERO
	h().yaw = atan2(tox - x, toz - z)
	main.view.yaw = h().yaw
	main.view.pitch = 0.16
	Play.S.hp = 100.0
	hold()

## The wolves, also those that were put out since: out of the way with them.
func hold() -> void:
	for b: Foe in Beasts.list:
		b.held = true
		if b.d < 60.0: b.p.x += 500.0

## Beside a place, so far from it, where there is floor all the way there and behind him for the eye, and he is well inside the cave; is there none, false.
func by(c: Vector3, r: float) -> bool:
	var best := 0.0
	var at := Vector3.ZERO
	for i in 24:
		var d := Vector3(cos(i * TAU / 24.0), 0, sin(i * TAU / 24.0))
		var room := 9.0
		for t: float in [r, r * 0.7, r + 1.5, r + 3.0]: room = minf(room, CaveSmall._in(c.x + d.x * t, c.z + d.z * t) + (0.0 if t <= r else 0.3))
		if room > best and c.z + d.z * r > 8.0:
			best = room
			at = c + d * r
	if best < 0.3: return false
	stand(at.x, at.z, c.x, c.z)
	return true

## How far the lowest of each thing's sides hangs over the floor: its foot in eight directions. What hangs from the roof or sits on a wall is left out.
func _stands() -> void:
	var lay: Dictionary = Cave._res.get_meta("lay")
	var bad := {}
	var worst := []
	var all := 0
	for n: String in lay:
		if n.ends_with(".1"): continue
		if not ["cave_mite", "cave_slab", "cave_scree", "cave_rim", "cave_heap", "cave_snag", "cave_ribs", "cave_bones", "cave_skull", "cave_bucket", "cave_fire", "cave_pack", "cave_drift", "cave_rope", "cave_pot"].any(func(k): return n.begins_with(k)): continue
		var V: PackedVector3Array = Data.mesh(n, 0).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var A: PackedFloat32Array = lay[n]
		for i in range(0, A.size(), 16):
			var t := Transform3D(Basis(Vector3(A[i], A[i + 4], A[i + 8]), Vector3(A[i + 1], A[i + 5], A[i + 9]), Vector3(A[i + 2], A[i + 6], A[i + 10])), Vector3(A[i + 3], A[i + 7], A[i + 11]))
			var low := []
			low.resize(8)
			low.fill(9.0)
			for v in V:
				var q := t * v
				var k := posmod(floori(atan2(q.z - t.origin.z, q.x - t.origin.x) / TAU * 8.0), 8)
				low[k] = minf(low[k], q.y - CaveSmall._floor(q.x, q.z))
			var gap: float = low.max()
			all += 1
			if gap > 0.08 and gap < 8.0:
				bad[n] = bad.get(n, 0) + 1
				worst.append([gap, n, t.origin])
	worst.sort_custom(func(a, b): return a[0] > b[0])
	for w: Array in worst.slice(0, 14): say("  %.2f m  %s at %.1f, %.1f, %.1f" % [w[0], w[1], w[2].x, w[2].y, w[2].z])
	for i in mini(6, worst.size()):
		var c: Vector3 = worst[i][2]
		if not by(c, 2.6): continue
		await step(4)
		await close_("stands_%d_%s" % [i, worst[i][1]], c + Vector3.UP * 0.2, c + (h().p - Cave.AT - c).normalized() * 2.2 + Vector3.UP * 0.7)
	say("  of %d, over the floor on one side: %s" % [all, bad])

func main_torch() -> Vector4: return Cave.it.small.mats[0].get_shader_parameter("torch")

## The eye close to a thing, him out of the way.
func close_(name_: String, c: Vector3, from: Vector3) -> void:
	if out == "": return
	var cam := get_viewport().get_camera_3d()
	main.step(0.001)
	cam.global_position = Cave.AT + from
	cam.look_at(Cave.AT + c)
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [out, name_], 0.92)

func play() -> void:
	await tp(Cave.MOUTH.out.x, Cave.MOUTH.out.z)
	await secs(1.0)
	Cave.enter()
	await secs(2.0)
	Play.S.torch_on = true
	Play.wear()
	var s: CaveSmall = Cave.it.small
	var only: PackedStringArray = (main.args.get("only", "") as String).split(",", false)
	var todo := func(k: String) -> bool: return only.is_empty() or k in only

	if todo.call("stands"): await _stands()

	if todo.call("frog"):
		var f: CaveSmall.Frog = s._frogs[0]
		want(by(f.home, 3.4), "one can stand by it")
		await secs(0.6)
		want(f.t < 0.0, "the frog sits while he is far from it")
		await pic("frog_sits")
		await close_("frog_close", f.home + Vector3.UP * 0.06, f.home + (h().p - Cave.AT - f.home).normalized() * 0.9 + Vector3.UP * 0.5)
		by(f.home, 2.0)
		await step(10)
		await pic("frog_leaps")
		await secs(0.8)
		want(f.t >= 1.0, "it has gone into the water")
		await pic("frog_gone")

	if todo.call("rat"):
		for k: Array in [["low", 69, 77, 69, 84], ["pool", 60, 50, 56, 45], ["deep", 50, 96, 40, 104]]:
			stand(k[1], k[2], k[3], k[4])
			await step(2)
			s._rat_next = 0.0
			await step(4)
			var got: bool = s._rats.any(func(r): return r.on)
			if not want(got, "a rat finds a place by the wall: " + k[0]): continue
			var worst := 0.0
			var gone := 0.0
			for i in 1100:      # it may nose about for a while first
				await step()
				hold()
				if i in [20, 80]: await pic("rat_%s_%d" % [k[0], i])
				if i in [30, 90]:
					for r in s._rats:
						if r.on: await close_("rat_%s_%d_close" % [k[0], i], r.p + Vector3.UP * 0.05, r.p + (h().p - Cave.AT - r.p).normalized() * 1.1 + Vector3.UP * 0.4)
				var any := false
				for r in s._rats:
					if not r.on: continue
					any = true
					worst = minf(worst, s._in(r.p.x, r.p.z))
				gone += F
				if not any: break
			say("  %s: gone after %.1f s, at the most %.2f m into the wall" % [k[0], gone, -worst])
			want(worst > -0.35, "it keeps to the foot of the wall")
			for i in s._rats.size():
				s._rats[i].on = false
				s._away("rat", i)

	if todo.call("beetles"):
		var q: Vector3 = s._spots[0][0]
		for b in s._beetles: b.life = -1.0      # those met on the way here
		for w: Array in s._spots: w[1] = true
		s._spots[0][1] = false
		want(by(q, 2.2), "one can stand by the bones")
		await step(8)
		want(s._beetles.any(func(b): return b.life > 0.0), "beetles about the bones")
		await secs(0.9)
		for b in s._beetles:
			if b.life <= 0.0: continue
			await close_("beetles", b.p, b.p + Vector3(0.5, 0.6, 0.5))
			break
		for i in 12:
			await secs(1.0)
			hold()
		var left := s._beetles.filter(func(b): return b.life > 0.0).size()
		say("  %d of them still about after 13 s" % left)
		for i in 34:
			await secs(1.0)
			hold()
		want(not s._beetles.any(func(b): return b.life > 0.0), "and they are gone after a while")

	if todo.call("moths"):
		stand(10, 55, 4, 58)
		s._moths = -0.1
		await secs(4.0)
		await pic("moths")
		await close_("moths_close", s._flame(main_torch()), s._flame(main_torch()) + Vector3(0.9, 0.2, 0.9))
		await secs(1.3)
		await pic("moths_2")

	if todo.call("fish"):
		stand(66.5, 52.0, 62, 60)
		await secs(2.0)
		for f in s._fish: say("  a fish at %.1f %.1f, %.2f under the water, %.2f over the floor" % [f.p.x, f.p.z, s.plain.pool.y - f.p.y, f.p.y - s._floor(f.p.x, f.p.z)])
		await pic("fish")
		# from the shore, some way from one of them
		for f in s._fish:
			var mid := Vector2(s.plain.pool.x - f.p.x, s.plain.pool.z - f.p.z).normalized()
			var at := Vector3(f.p.x - mid.x * 3.3, 0, f.p.z - mid.y * 3.3)
			for t in 12:
				var d := -mid.rotated((t / 2) * 0.22 * (1.0 if t % 2 else -1.0)) * 3.3
				at = Vector3(f.p.x + d.x, 0, f.p.z + d.y)
				if s._in(at.x, at.z) > 0.4: break
			if s._in(at.x, at.z) < 0.4: continue
			stand(at.x, at.z, f.p.x - mid.y * 1.6, f.p.z + mid.x * 1.6)
			await step(20)
			await pic("fish_shore")
			var cam := get_viewport().get_camera_3d()
			say("  on the screen at %s, %.1f m from him" % [cam.unproject_position(Cave.AT + f.p), Vector2(f.p.x - at.x, f.p.z - at.z).length()])
			break

	if todo.call("bats"):
		var a: Array = s._asleep[0]
		stand(a[0] - 4.2, a[2] - 0.6, a[0], a[2])
		await secs(0.5)
		want(s._fly.visible_instance_count == 0, "they sleep while he is not under them")
		await pic("bats_0")
		stand(a[0] - 2.2, a[2] - 0.3, a[0] + 2, a[2])
		for i in 14:
			await step(12)
			if i in [2, 4, 7, 10]: await pic("bats_%d" % (i + 1))
		await secs(5.0)
		want(s._gone and s._burst < 0.0 and s._fly.visible_instance_count == 0, "they have flown, and none is left hanging in the air")
		var pos := h().p as Vector3
		s.quiet()
		h().p = pos
		want(not s._gone, "and sleep there again when he comes another time")

	if todo.call("webs"):
		say("  %d webs" % s._webs.size())
		var k := 0
		for i in s._webs.size():
			if i % 3 == 2 or k == 4: continue
			var w := s._webs[i]
			var c := w.at + w.out * (w.wide * 0.4) + Vector3.DOWN * w.wide * 0.35
			if not by(c, 3.0): continue
			await step(5)
			await pic("web_%d" % i)
			await close_("web_%d_close" % i, c, c + (w.out.cross(Vector3.UP) * (1.0 if w.out.cross(Vector3.UP).dot(h().p - Cave.AT - c) > 0.0 else -1.0) as Vector3) * 1.1 + w.out * 0.4)
			k += 1
