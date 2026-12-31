extends Bot
## What the cross lies on is what glows (F): looks from all about at a house, and what is taken there compared with what is drawn there, triangle by triangle; and by the keys, near and far.
##   W=3440 H=1440 sh tools/run.sh ground=build bot=cross_test out=C:/folder

func play() -> void:
	var c := Grounds.spot(0.0, 20.0)
	Build.clear()
	for q: Array in House.great(c.x, c.z): Build.place(q[0], q[1], q[2], q[3], q[4])
	for i in 3: Build.place(["fence", "rail", "wattle"][i], c.x + 8.0 + i * 2.0, c.y, c.z + 6.0)
	Build.place("post", c.x + 9.0, c.y, c.z + 3.0)
	Build.place("chest", c.x + 11.0, c.y, c.z + 3.0)
	for p in Build.parts: p.pop = 1.0
	await step(5)
	var faces := []      # [the piece, its place, its triangles, what is cut from it]
	for p in Build.parts:
		if p.mesh == null: continue
		var cut: Fit.Cut = p.K.cut if Build.to_cut(p.k, p.K.cut) else null
		faces.append([p, p.X * Fit.stretch(p.K), p.mesh.get_faces(), cut])
		if p.K.corner == 3: faces.append([p, p.X * Fit.other_half(p.K), p.mesh.get_faces(), cut])
		if p.k == "found": for i in p.more.size(): faces.append([p, p.X.translated(Vector3(0, -1.0 - i, 0)), Build.shape_of(p.k, (p.v + i + 1) % p.K.vars).get_faces(), null])
		if p.crest.is_valid(): faces.append([p, p.X * Fit.crest(p.K), Fit.crest_shape(p.K, p.id).get_faces(), null])
		if p.K.leaf: faces.append([p, Build._leaf_at(p), Build.shape_of("leaf").get_faces(), null])
	seed(5)
	var n := 0
	var plain := 0
	var wrong := {}
	var none := 0
	var t := 0
	var most := 0
	var by_far := {"near": [0, 0], "far": [0, 0]}
	for i in 420:
		var on: Build.Piece = Build.parts[randi() % Build.parts.size()]
		var to := on.at + Vector3(randf_range(-0.9, 0.9), randf_range(0.0, 2.6) if on.K.fam in ["W", "P"] else 0.3, randf_range(-0.9, 0.9))
		var far := randf_range(2.0, 9.0)
		var eye := to + Vector3.FORWARD.rotated(Vector3.RIGHT, randf_range(-0.5, 0.9)).rotated(Vector3.UP, randf() * TAU) * far
		if eye.y < Land.height(eye.x, eye.z) + 0.5: continue
		var d := (to - eye).normalized()
		var him := eye + d * 1.0 - Vector3.UP
		var t0 := Time.get_ticks_usec()
		var s := Build.look(eye, d, him, 8.0, true)
		var u := Time.get_ticks_usec() - t0
		if i > 40:
			t += u
			most = maxi(most, u)
		if s.p == null: continue
		# what is drawn there
		var best := 1e9
		var who: Build.Piece = null
		for q: Array in faces:
			var p: Build.Piece = q[0]
			if p.at.distance_to(eye) > 14.0: continue
			var X: Transform3D = q[1]
			var o := X.affine_inverse() * eye
			var w := X.basis.inverse() * d
			var F: PackedVector3Array = q[2]
			var cut: Fit.Cut = q[3]
			for f in range(0, F.size(), 3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(o, w, F[f], F[f + 1], F[f + 2])
				if hit == null: continue
				if cut and (hit.x < cut.x0 or hit.x > cut.x1 or hit.z < cut.z0 or hit.z > cut.z1 or hit.y > cut.high(hit.x)): continue
				var e := (X * (hit as Vector3) - eye).dot(d)
				if e > 0.9 and e < best:
					best = e
					who = p
		if who == null or best > 8.9 or best < 1.0:      # past his reach, or before he begins: what is nearly hit may count
			none += 1
			continue
		n += 1
		var side: Array = by_far.near if far < 5.0 else by_far.far
		side[0] += 1
		if Build.look(eye, d, him, 8.0).p != who: plain += 1
		if s.p != who and not (who.k == s.p.k and absf(s.t - best) < 0.03):
			side[1] += 1
			wrong[who.k + " taken for " + s.p.k] = wrong.get(who.k + " taken for " + s.p.k, 0) + 1
	say("%d looks at something drawn, %d at none (near a thin thing); by the boxes alone %d would be another piece; %.2f ms a look, at most %.2f; %s" % [n, none, plain, t / 1000.0 / 380.0, most / 1000.0, by_far])
	want(wrong.size() == 0, "what glows is what the cross lies on: %s" % [wrong])
	if main.args.get("only") != "door": await _built(c)
	await _door()
	main.building(false)

## F at a door and at a gate, shut and open, at the very middle of what shuts it, with a wall behind: it is the door he takes and not the wall (Murdoch's fault of 2026-12-31: the leaf hangs farther from the cheeks than the first glance goes).
func _door() -> void:
	for k: String in ["door", "gate"]:
		var c := Grounds.spot(0.0, 20.0)
		Build.clear()
		for i in [-1, 0, 1]: Build.place("wall", c.x + i * 2.0, c.y, c.z - 3.0)
		var p := Build.place(k, c.x, c.y, c.z)
		for q in Build.parts: q.pop = 1.0
		main.building(true, "wall")
		await tp(c.x, c.z + 5.0, c.x, c.z)
		for at: Vector3 in [Vector3(0.0, 1.1, 0.0), Vector3(0.2, 1.5, 0.0), Vector3(-0.25, 0.7, 0.0), Vector3(0.0, 1.9, 0.0)]:
			if k == "gate": at.x += 0.6      # (not in the crack between its leaves)
			await _aim(c + at)
			tap(KEY_F)
			await step(4)
			want(Builder.wreck and Builder.sight.p == p, "F at the middle of a shut %s, %s: %s" % [k, at, Builder.goes()])
			tap(KEY_F)
			await step(3)
		Build.swing(p)
		await secs(1.5)
		await _aim(c + Vector3(0.0, 1.1, 0.0))
		tap(KEY_F)
		await step(4)
		want(Builder.sight.p != null and Builder.sight.p.k == "wall", "   and through it when it stands open the wall behind: %s" % Builder.goes())
		tap(KEY_F)
		await step(3)

## He looks there.
func _aim(to: Vector3) -> void:
	for i in 14:
		var d := (to - main.cam.global_position).normalized()
		var w := -main.cam.global_basis.z
		main.view.yaw += angle_difference(atan2(w.x, w.z), atan2(d.x, d.z))
		main.view.pitch = clampf(main.view.pitch + asin(w.y) - asin(d.y), -1.2, 1.3)
		await step(2)

func _built(c: Vector3) -> void:
	# by the keys
	main.building(true, "wall")
	for q: Array in [["wall", Vector3(0, 1.6, 9.0)], ["roof", Vector3(0.6, 1.0, 0.8)], ["fence", Vector3(8.0, 0.0, 10.0)], ["post", Vector3(9.0, 0.0, 9.0)]]:
		await tp(c.x + q[1].x, c.z + q[1].z, c.x, c.z)
		var L := Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == q[0])
		L.sort_custom(func(a: Build.Piece, b: Build.Piece) -> bool: return a.at.distance_to(h().p) < b.at.distance_to(h().p))
		var p: Build.Piece = L[0]
		await _aim(p.X * Vector3(0.0, 1.0 if p.K.fam in ["W", "P"] else 0.55 if p.K.fam == "E" else 0.0, 0.0))
		await pic("build_" + q[0])
		tap(KEY_F)
		await step(4)
		say("%s: %s" % [q[0], Builder.goes()])
		await pic("tear_" + q[0])
		tap(KEY_F)
		await step(3)
