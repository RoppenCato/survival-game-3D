extends Bot
## The trees past the last switch (156 m), as they are and as they ought to look: from each eye one picture as it is and one with the middle shape carried on to 330 m, which no card would bear in play.
##   W=3440 H=1440 T=59 sh tools/run.sh bot=trees_far out=C:/folder [at="sea:170,3,60,1.6,0;top:509,150,-131,0.3,0.25"] [clock=11] [season=winter] [only=as]

func play() -> void:
	main.hud.visible = false
	main.free_eye = true
	Sky3.pace = 0.0
	Sky3.set_season(main.args.get("season", "summer"), true)
	Sky3.set_kind("clear")
	Sky3.to(float(main.args.get("clock", "11")), 1)
	for q: String in (main.args.get("at", "sea:170,3,60,1.6,0;far:60,3,20,1.6,0;hill:509,150,-131,0.3,0.25") as String).split(";"):
		var v := q.get_slice(":", 1).split_floats(",")
		var T: Things = main.things
		_eye(v)
		for i in 3: T.tick(main.cam.global_position, true)
		await _take(q.get_slice(":", 0) + "_as")
		if main.args.get("only") == "as": continue
		for g: int in T.rids.keys(): T._unmake(g)
		await _take("")
		var made := 0
		var ends := {}
		for g in Things.kind_of.size():
			var k: Things.Kind = Things._list[Things.kind_of[g]]
			if not k.tree or Things.off[g] != 0: continue
			var to := Vector2(Things.raw[g * 16 + 9] - v[0], Things.raw[g * 16 + 11] - v[2])
			if to.length() > 330.0 or to.length() > 40.0 and absf(angle_difference(atan2(to.x, to.y), v[3])) > 0.6: continue      # the card's table holds no more
			if not ends.has(k):
				ends[k] = k.end
				k.end = 340.0
				T._load(k)
			T._make(g)
			made += 1
		for m: Things.Many in T._changed: RenderingServer.multimesh_set_buffer(m.mm.get_rid(), m.buf)
		T._changed.clear()
		await _take(q.get_slice(":", 0) + "_near")
		say("%s: %d trees carried on" % [q.get_slice(":", 0), made])
		for k: Things.Kind in ends: k.end = ends[k]
		for g: int in T.rids.keys(): T._unmake(g)
		T._seen = Vector3(1e9, 0, 0)
		for s: Things.Square in T._live.keys(): s.live = [0, 0, 0, 0]

func _eye(v: PackedFloat64Array) -> void:
	main.cam.global_transform = Transform3D(Basis.from_euler(Vector3(-v[4], v[3] + PI, 0)), Vector3(v[0], v[1], v[2]))
	RenderingServer.global_shader_parameter_set("uHero", Vector3(v[0], v[1] + 40.0, v[2]))
	Land.tick(0.0, v[0], v[2])
	main.light_up()

func _take(n: String) -> void:
	for i in 12: await get_tree().process_frame
	if n == "": return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
