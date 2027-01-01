extends "res://tests/people_moves.gd"
## Whether the hands meet the thing: everything src/uses.gd knows, with somebody at each place of it doing what is done there, from the side and from half before. One sheet a thing, a pair of pictures a place.
##   W=640 H=640 sh tools/run.sh bot=uses_look out=C:/folder [only=cauldron,trough] [do=stir] [n=3: so many moments of it]

func play() -> void:
	var h: Hero = main.hero
	var mid := spot(2.0)
	stage(mid)
	h.fixed = {"x": mid.x + 11.0, "y": Y, "z": mid.z + 11.0, "yaw": -1.57, "clip": "idle"}
	Sky3.to(11.0)
	main.hud.visible = false
	lens = 36.0
	var many := int(main.args.get("n", 2))
	for n: String in Uses.OF:
		if not on(n): continue
		var t := Fig.thing(n)
		if t == null: continue
		t.position = mid
		main.add_child(t)
		var jobs := []
		for u: Dictionary in Uses.OF[n]:
			for i in (u.at.size() if main.args.has("all") else mini(u.at.size(), 2)):
				for w: String in DOES.get(u.is, [u.get("do", "")]): if not main.args.has("do") or w == main.args.do: jobs.append([u, u.at[i], w])
		var sheet: Image
		for j in jobs.size():
			var u: Dictionary = jobs[j][0]
			var a: Array = jobs[j][1]
			var work: String = jobs[j][2]
			var woman: bool = work in ["stir", "wash", "hang", "take_in", "comb", "spin", "weave", "grind", "knead", "bake", "pick", "pick_bend", "vat"]
			var q := One.new()
			q.fig = Fig.person(LOOKS[3 if woman else 4 if u.is in ["anvil", "bellows", "quench"] else 0])
			q.role = "farmer"
			q.p = mid + Vector3(a[0], 0, a[1])
			q.yaw = deg_to_rad(a[2])
			main.add_child(q.fig)
			var tool := Acts.held(work, u.get("tool", ""))
			if tool: q.fig.hold("R", tool)
			mark = func() -> Array: return [q.p + Vector3(sin(q.yaw), 0, cos(q.yaw)) * 0.4, q.yaw]
			var o := {"work": Acts.plays(work), "floor": level, "up": u.get("up", 0.0), "sit": u.get("sit", false), "rate": 0.35}
			if work in Acts.CLIP: o.clip = work
			for k in many:
				for i in 60 * (3 if k == 0 else 4):
					Man.worker(q, S, h, o)
					q.fig.position = q.p + Vector3(0, u.get("high", 0.45) - 0.45 if u.get("sit") else 0.0, 0)
					ticks(1)
				for side in 2:
					eye = [[1.57, 0.6][side], 3.3, 1.25, 0.85]
					var m := await picture()
					m.resize(m.get_width() * 3 / 4, m.get_height() * 3 / 4, Image.INTERPOLATE_LANCZOS)
					if sheet == null: sheet = Image.create_empty(m.get_width() * 2 * many, m.get_height() * jobs.size(), false, m.get_format())
					sheet.blit_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i((k * 2 + side) * m.get_width(), j * m.get_height()))
			q.fig.queue_free()
		if sheet: sheet.save_png("%s/use_%s.png" % [out, n])
		say("%s: %s" % [n, ", ".join(jobs.map(func(x: Array) -> String: return "%s at %s" % [x[2], x[1]]))])
		t.queue_free()

## What else an errand has them do there (src/acts.gd).
const DOES := {"seat": ["whittle", "comb"], "fire": ["feed_fire", "bake"], "oven": ["bake"], "wares": ["look_wares"]}
