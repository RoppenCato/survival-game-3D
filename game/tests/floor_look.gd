extends Bot
## Where a floor on posts may lie in a copy of a save, and how the ground goes under what he built:   sh tools/run.sh bot=floor_look save=C:/a/copy.save [out=C:/folder]
static var leg := 0

func play() -> void:
	leg += 1
	if leg == 1:
		Play.trial = true
		DirAccess.make_dir_recursive_absolute(Play.folder())
		var f := FileAccess.open(Play.path(74), FileAccess.WRITE)
		f.store_string(FileAccess.get_file_as_string(main.args.save))
		f.close()
		main.load_game(74)
		return
	await secs(2.0)
	var F := Build.pieces.filter(func(p: Variant) -> bool: return p.k == "floorP")
	for p: Variant in F:
		var g := Snap._ghost("floorP", Vector3(p.x, p.y, p.z), p.a, 0.0)
		var h := Snap.heights(g)
		var c := []
		for q: Vector3 in Build.POSTS:
			var w: Vector3 = Basis(Vector3.UP, p.a) * q
			c.append("%.2f/%.2f" % [Land.height(p.x + w.x, p.z + w.z), Build.bed_at(p.x + w.x, p.z + w.z)])
		print("FL %.1f %.1f at %.2f may %.2f to %.2f  land/bed at its posts %s" % [p.x, p.z, p.y, h.x, h.y, c])
	# the first floor that stepped up is taken away, and one is aimed where it lay, from the pier
	for p: Variant in Build.pieces.filter(func(q: Variant) -> bool: return q.x > 290.5 and q.x < 301.0 or q.k == "stair"): Build.take(p)
	await secs(0.5)
	await tp(288.4, 109.2, 293.0, 109.2)
	main.building(true, "floorP")
	var K: Build.Kind = Build.KIND["floorP"]
	var at := Vector3(292.134, 0.85, 109.182)
	var R := Build.near(at.x, at.z, 3.2)
	var f := Build.make("floorP", at.x, at.y, at.z, 1.5708, null)
	print("AIM there: taken %s, fit %s, hold %.0f, in way %s, rests %s" % [Snap.taken(K, at, 1.5708, R), Fit.at(K, at, 1.5708, R) == Fit.NO, Build.hold(f), Bed.in_way(f), Build.rests_on_ground(f)])
	# the height set by the wheel, as he had it from the pier: the floors go on level into the shore until one would be wholly in it
	Snap.level = 0.85
	for to: Array in [[292.1, 0.30], [294.1, 0.22], [296.1, 0.16]]:
		await tp(288.4, 109.2, to[0], 109.2)
		main.view.pitch = to[1]
		await secs(0.6)
		var g: Variant = Builder.ghost
		var h := Snap.heights(g)
		print("AIM toward %.0f: ghost %.2f %.2f %.2f, may %.2f to %.2f, state %s '%s'" % [to[0], g.x, g.y, g.z, h.x, h.y, Builder.state, Builder.why])
		if absf(g.x - 292.134) < 0.1 and Builder.state == "good":
			tap(KEY_J)
			await secs(0.5)
	if main.args.has("out"): await pic("aim", {"dist": 7.0, "pitch": 0.45})
	main.building(false)
	if main.args.has("out"):
		await tp(297.6, 118.6, 302.0, 110.0)
		await pic("a", {"dist": 14.0, "pitch": 0.35})
		await tp(288.0, 116.0, 296.0, 110.0)
		await pic("b", {"dist": 12.0, "pitch": 0.3})
