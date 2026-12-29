extends "res://tests/people_moves.gd"
## Where the hands of folk lie who stand about: each way of Ways.STANDS, five people, from before and from the side.   W=1900 H=700 sh tools/run.sh bot=hands out=C:/folder [only=belt,fold]
## Told of each hand: how far it is from the middle line, how high and how far out before the body.

func play() -> void:
	var h: Hero = main.hero
	var mid := spot(2.0)
	stage(mid)
	h.fixed = {"x": mid.x + 9.0, "y": Y, "z": mid.z, "yaw": -1.57, "clip": "idle"}
	mark = func() -> Array: return [mid, 1.57]
	eye = [0.0, 7.0, 1.45, 1.12]
	lens = 13.5
	Sky3.to(11.0)
	main.hud.visible = false
	var looks: Array = [LOOKS[2], LOOKS[3], LOOKS[0], Garb.look("guard", 0), {"wear": LOOKS[3].wear + ["cloak", "cloak_trim"]}]
	for i in 5:
		var q := One.new()
		q.fig = Fig.person(looks[i])
		q.role = ["merchant", "merchant", "farmer", "smith", "weaver"][i]
		q.p = spot(i)
		q.yaw = 1.57
		main.add_child(q.fig)
		row.append(q)
	for n: String in Ways.STANDS:
		if not on(n) or n.ends_with("F"): continue
		for turn: float in [0.0, 0.75]:
			for q in row: q.yaw = 1.57 - turn
			var show := func(dt: float) -> void:
				for q in row:
					Man.worker(q, dt, h, {"floor": level})
					var m := Man.of(q.fig)
					m._ways = [n + "F" if q.fig.parts.has("armsF") and Ways.STANDS.has(n + "F") else n]
					q.fig.position = q.p
			for i in 90:
				show.call(S)
				ticks(1)
			await rows("%s%d" % [n, int(turn * 10)], 1, 30, show)
		for i in 2:
			var t := ""
			for s: String in ["R", "L"]:
				var at: Vector3 = row[i].fig.to_local(row[i].fig.place(s).global_position)
				t += "  %s %.3f %.3f %.3f" % [s, at.x, at.y, at.z]
			say("%s, %s%s" % [n, ["he", "she"][i], t])
	clear()
