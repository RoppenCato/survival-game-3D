extends Sheet
## His blows as a whole body makes them: in what order hips, chest, hand and point come, how the arm bends and opens, whether the blade trails the hand and whips past it, and pictures.
##   W=480 H=270 GODOT="--fixed-fps 60" sh tools/run.sh bot=cuts out=C:/folder [only=stands,runs,steps,heavy,runheavy,club,men,rows] [bare=1 no shield] [torch=1 a torch in that hand] [at=wolf one to strike at] [pic=1 [eye=back,side,front,game] [gap=1]]

const EYES := {"game": null, "back": [PI - 0.45, 3.6, 2.0, 1.15], "side": [-1.57, 3.4, 1.35, 1.1], "front": [-0.6, 3.4, 1.4, 1.1]}

func _yaw(i: int) -> float:
	var e: Vector3 = (main.hero.body.G[i] * main.hero.body.back[i]) * Vector3(0, 0, 1)
	return atan2(e.x, e.z)

## Where all is now, in his own measure.
func now() -> Dictionary:
	var B: Body = main.hero.body
	var hand: Vector3 = B.right.lp
	var y: Vector3 = B.right.lq * Vector3.UP
	var a := B.P[Body.R_ARM]
	var e := B.P[Body.R_FORE]
	var w := B.P[Body.R_HAND]
	var out_ := hand - B.P[Body.SPINE2]
	return {"hy": _yaw(0), "hz": B.P[0].z, "h_y": B.P[0].y, "cy": _yaw(Body.SPINE2), "hand": hand, "tip": hand + y * 0.80, "el": rad_to_deg((a - e).angle_to(w - e)),
		"lag": rad_to_deg(angle_difference(atan2(out_.x, out_.z), atan2(y.x, y.z))) if Vector2(y.x, y.z).length() > 0.25 else NAN, "at": main.hero.one.get("t", -1.0), "sp": main.hero.speed,
		"fl": B.P[Body.L_FOOT], "fr": B.P[Body.R_FOOT]}

func begin(n: String) -> void:
	match n:
		"heavy":
			Fight.press(true)
			ticks(26)
			Fight.press(false)
			for i in 6:
				if main.hero.is_("full") or main.hero.one.get("name") == "heavy": break
				ticks(1)
		_:
			Fight.press(true)
			Fight.press(false)

## The blow followed frame by frame; when each part of him goes quickest, in thousandths of a second from the blow's own (0: as it lands).
func follow(what: String, name_: String, frames := 26) -> void:
	begin(name_)
	var was := now()
	var best := {}
	var el := [180.0, 0.0]
	var lags := []
	var o: Dictionary = main.hero.one
	var T: float = o.get("dur", 0.4) * o.get("hit", 0.33)
	if o.has("lead"): frames = maxi(frames, ceili((T + o.next - o.t) * 60.0) + 1)
	var low := 9.0
	var hz := [9.0, -9.0]
	var cy := [9.0, -9.0]
	var hy := [9.0, -9.0]
	var meets := {}
	var least := 9.0
	var mark_ := ""
	for i in frames:
		ticks(1)
		var q := now()
		var t: float = o.t - T
		var v := {"hips": absf(angle_difference(was.hy, q.hy)) * 60.0, "chest": absf(angle_difference(was.cy, q.cy)) * 60.0, "hand": (q.hand as Vector3).distance_to(was.hand) * 60.0, "point": (q.tip as Vector3).distance_to(was.tip) * 60.0}
		if t > -0.10 and t < 0.10 or name_ != "heavy" and t < 0.10 and t > -T + 0.04:
			for k: String in v:
				if v[k] > best.get(k, [0.0, 0.0])[0]: best[k] = [v[k], t]
		if t < 0.12:
			el = [minf(el[0], q.el), maxf(el[1], q.el)]
			if not is_nan(q.lag): lags.append("%.0f" % q.lag)
		low = minf(low, q.h_y)
		_meets(q, meets, t)
		least = minf(least, (q.tip as Vector3).y)
		if mark_ == "" and t >= -0.001: mark_ = "%.2f to %.2f" % [((q.hand as Vector3) * 0.4 + (q.tip as Vector3) * 0.6).y, (q.tip as Vector3).y]
		for z: Array in [[hz, q.hz], [cy, rad_to_deg(q.cy)], [hy, rad_to_deg(q.hy)]]:
			z[0][0] = minf(z[0][0], z[1])
			z[0][1] = maxf(z[0][1], z[1])
		was = q
	say("%-16s quickest, ms from the blow: hips %4.0f (%.0f/s)  chest %4.0f (%.0f/s)  hand %4.0f (%.1f m/s)  point %4.0f (%.1f m/s)" % [what, best.hips[1] * 1000, rad_to_deg(best.hips[0]), best.chest[1] * 1000, rad_to_deg(best.chest[0]), best.hand[1] * 1000, best.hand[0], best.point[1] * 1000, best.point[0]])
	say("%-16s hips %.0f to %.0f, %.2f forth, down to %.2f; chest %.0f to %.0f; elbow %.0f to %.0f; the blade before the hand by, frame by frame: %s" % ["", hy[0], hy[1], hz[1] - hz[0], low, cy[0], cy[1], el[0], el[1], " ".join(PackedStringArray(lags))])
	say("%-16s at the blow the blade's outer half is %s m over the ground; its point is never lower than %.2f" % ["", mark_, least])
	if meets: say("%-16s the blade goes through %s" % ["", ", ".join(PackedStringArray(meets.values()))])

## What the blade goes through, and how deep: his shield, his left arm, his legs, his head.
func _meets(q: Dictionary, all: Dictionary, t: float) -> void:
	var B: Body = main.hero.body
	var a: Vector3 = q.hand + ((q.tip as Vector3) - q.hand) * 0.14
	var z: Vector3 = q.tip
	var see := func(n: String, deep: float) -> void:
		if deep > 0.0 and deep > float((all.get(n, "0 0") as String).split(" ")[-2] if all.has(n) else 0.0): all[n] = "%s at %.0f ms by %.2f m" % [n, t * 1000, deep]
	for w: Array in [["his left arm", Body.L_ARM, Body.L_FORE, 0.05], ["his left forearm", Body.L_FORE, Body.L_HAND, 0.045], ["his left thigh", Body.L_THIGH, Body.L_SHIN, 0.08], ["his left shin", Body.L_SHIN, Body.L_FOOT, 0.055], ["his right thigh", Body.R_THIGH, Body.R_SHIN, 0.08], ["his right shin", Body.R_SHIN, Body.R_FOOT, 0.055], ["his head", Body.HEAD, Body.HEAD, 0.10], ["his chest", Body.SPINE1, Body.SPINE2, 0.13]]:
		var e: Vector3 = B.P[w[2]] + (Vector3(0, 0.09, 0) if w[1] == w[2] else Vector3.ZERO)
		var p := Geometry3D.get_closest_points_between_segments(a, z, B.P[w[1]], e)
		see.call(w[0], float(w[3]) - p[0].distance_to(p[1]))
	if main.hero.in_hand.has("arm") and main.hero.sling.shield.node:
		var T: Transform3D = Transform3D(Basis(B.K), Vector3.ZERO) * main.hero.sling.shield.node.transform
		var m := T.affine_inverse()
		var f := m * a
		var g := m * z
		if f.y * g.y < 0.0:
			var c := f.lerp(g, f.y / (f.y - g.y))
			see.call("his shield", 0.31 - Vector2(c.x, c.z).length())

func ready_(run: bool) -> void:
	main.hero.one = {}
	hold("w", 0.0)
	Arena.clear()
	Fight.let_go()
	set_at(Arena.at.x, Arena.at.z + (4.0 if run else 0.0), PI)
	Fight.chain = 0
	Fight.chain_t = 0.0
	Play.S.st = 100.0
	Fight.aware = 3.0
	if main.args.has("at"):      # at=wolf, at=sword: one who stands there and takes it
		var b := Arena.put(str(main.args.at), Arena.at.x, main.hero.p.z - (3.6 if run else 1.9))
		b.dummy = true
		b.st = "rest"
		b.t = 99.0
		b.see = 0.0
		b.yaw = 0.0
		b.hp = 9999.0
		b.most = 9999.0
		Arena.foes = [b]
	ticks(40)
	if run:
		hold("w")
		ticks(40)

## n pictures, two sixtieths apart, the middle of each: near for the player's own eye.
func shots(name_: String, n: int, near: float, gap := 2) -> void:
	var sheet := Image.create_empty(cell * n, cell, false, Image.FORMAT_RGB8)
	for i in n:
		ticks(gap)
		var m := await picture()
		var s := int(m.get_height() * near)
		m = m.get_region(Rect2i((m.get_width() - s) / 2, int((m.get_height() - s) * (0.62 if near < 1.0 else 0.5)), s, s))
		m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
		m.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(i * cell, 0))
	sheet.save_png("%s/%s.png" % [out, name_])

## The other men's blows: how near his chest their blade comes, frame by frame round the one that counts (at 45 m a second a point goes 0.7 m from one frame to the next).
func men() -> void:
	Arena.O.hard = "game"
	Arena.O.arms = ["woodSword"]
	Arena.gear()
	for kind: String in ["axeman", "sword", "berserk", "captain"]:
		var K: Dictionary = Beasts.KIND[kind]
		for k: int in K.atk.size():
			for far: float in [K.atk[k].least + 1.7, K.atk[k].from + K.r - 0.05]:
				Arena.begin({kind: 1})
				ticks(20)
				Play.S.hp = 100.0
				await Arena.act("at", str(far), "wind%d" % k)
				var b := Arena.mark()
				var all := PackedStringArray()
				var after := -1
				for i in 120:
					var was: float = Play.S.hp
					ticks(1)
					if Play.S.hp < was and after < 0: after = 0
					var c: Vector3 = main.hero.p + Vector3(0, 1.2, 0)
					var near := 9.0
					for hand: String in ["arm"] if b.a.has("bash") else ["R", "L"]: near = minf(near, _reach(b.fig.grip.get(hand), c))
					all.append(("[%.2f]" if after == 0 else "%.2f") % near)
					if after >= 0: after += 1
					if after > 4: break
				say("%-8s blow %d from %.1f m: %s" % [kind, k + 1, far, " ".join(all.slice(-10)) if after > 0 else "it did not count"])

## How near a point the thing in this hand comes, from the hand to its tip.
func _reach(g: Node3D, c: Vector3) -> float:
	if g == null: return 9.0
	var long := 0.0
	for q: Node in g.find_children("*", "MeshInstance3D", true, false):
		if q.is_visible_in_tree(): long = maxf(long, (g.global_transform.affine_inverse() * q.global_transform * q.mesh.get_aabb()).end.y)
	return Geometry3D.get_closest_point_to_segment(c, g.global_position, g.global_transform * Vector3(0, long, 0)).distance_to(c) if long > 0.0 else 9.0

## A whole row of blows, one pressed for as soon as the last allows, and what is left of the last: whether the blade ever stands still in it (below 0.7 m a second at its point), what it goes through, and with pic=1
## all of it in pictures, `gap` sixtieths apart, twelve in a line. rows= so many blows; bare=1, torch=1, at=wolf as for the others.
func whole_row(w: String) -> void:
	var gap := int(main.args.get("gap", "3"))
	var pic: bool = main.args.has("pic")
	Arena.O.arms = [w]
	Arena.gear()
	for e: String in (str(main.args.get("eye", "side,back")).split(",") if pic else PackedStringArray(["none"])):
		eye = null
		ready_(main.args.has("run"))
		ticks(30)
		if pic: eye = EYES[e]
		var most := int(main.args.get("rows", "3"))
		var n := 0
		var was := now()
		var still := 0
		var longest := 0
		var at_ := ""
		var meets := {}
		var lands := PackedStringArray()
		var speeds := PackedStringArray()
		var all: Array[Image] = []
		var o := {}
		var after := 0
		for i in 400:
			if n < most and (o.is_empty() or o.get("did", false)) and Fight._want <= 0.0:
				Fight.press(true)
				Fight.press(false)
			ticks(1)
			if not is_same(main.hero.one, o) and main.hero.one.has("blow"):
				o = main.hero.one
				n += 1
			var q := now()
			var v := (q.tip as Vector3).distance_to(was.tip) * 60.0
			was = q
			speeds.append("%.0f" % v)
			var t: float = o.t - o.dur * o.hit if o else -1.0
			if o.get("did", false) and not o.has("told"):
				o.told = true
				lands.append("%.2f" % ((i + 1) / 60.0))
			_meets(q, meets, i / 60.0)
			still = still + 1 if v < 0.7 and Fight.pause <= 0.0 and o else 0
			if still > longest:
				longest = still
				at_ = "%s at %.2f" % [o.get("name", "-"), t]
			if pic and i % gap == 0:
				var m := await picture()
				var s := int(m.get_height() * 0.9)
				m = m.get_region(Rect2i((m.get_width() - s) / 2, (m.get_height() - s) * 62 / 100, s, s))
				m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
				m.convert(Image.FORMAT_RGB8)
				all.append(m)
			if n >= most and main.hero.one.is_empty():
				after += 1
				if after > 9: break
		say("%s: they land at %s; the point is slowest %d frames together (%s)" % [w, ", ".join(lands), longest, at_])
		say("  its point, m a second: " + " ".join(speeds))
		if meets: say("  it goes through " + ", ".join(PackedStringArray(meets.values())))
		if pic:
			var sheet := Image.create_empty(cell * 12, cell * ceili(all.size() / 12.0), false, Image.FORMAT_RGB8)
			for i in all.size(): sheet.blit_rect(all[i], Rect2i(0, 0, cell, cell), Vector2i(i % 12 * cell, i / 12 * cell))
			sheet.save_png("%s/row_%s_%s.png" % [out, w, e])
	eye = null

func play() -> void:
	var h: Hero = main.hero
	h.one = {}
	h.fixed = null
	main.hud.visible = false
	Arena.O.wear = "leather"
	Arena.O.shield = not main.args.has("bare")
	Arena.start()
	Sky3.to(11.0)
	for q in main.get_children(): if q is Small: q.visible = false
	if main.args.has("torch"):      # in the hand that has no shield
		if not Play.count("torch"): Play.give("torch", 1, true)
		Play.S.torch_on = true
		Play.wear()
	if on("men") and main.args.has("only"): await men()
	if on("rows") and main.args.has("only"):
		for w: String in str(main.args.get("arms", "woodSword")).split(","): await whole_row(w)
		return
	var eyes: PackedStringArray = str(main.args.get("eye", "game,side")).split(",")
	for S_: Array in [["stands", "woodSword", false, ["cut1", "cut2", "last"]], ["runs", "woodSword", true, ["cut1", "cut2", "last"]], ["steps", "woodSword", false, ["cut1", "cut2", "last"]], ["heavy", "woodSword", false, ["heavy"]], ["runheavy", "woodSword", true, ["heavy"]],
			["club", "cudgel", false, ["club"]]]:
		if not on(S_[0]): continue
		Arena.O.arms = [S_[1]]
		Arena.gear()
		var step_in := func() -> void:      # as if a foe stood a metre further than his reach
			if S_[0] == "steps": h.step = {"x": sin(h.yaw) * 0.9 / 0.134, "z": cos(h.yaw) * 0.9 / 0.134, "t": 0.134}
		if not main.args.has("pic"):
			ready_(S_[2])
			for c: String in S_[3]:
				step_in.call()
				follow("%s %s" % [S_[0], c], c, 16 if c != "last" and c != "heavy" and c != "club" else 34)
			continue
		for e in eyes:
			eye = null
			main.free_eye = false
			main.view.want = 5.9
			main.view.pitch = 0.16
			ready_(S_[2])
			ticks(60)
			eye = EYES[e]
			for c: String in S_[3]:
				begin(c)
				step_in.call()
				var gap := int(main.args.get("gap", "2"))
				var n := 15 if c == "cut1" or c == "cut2" else 26
				if h.one.has("lead"): n = maxi(n, ceili((h.one.dur * h.one.hit + h.one.next - h.one.t) * 60.0) + 1)
				await shots("%s_%s_%s" % [S_[0], c, e], n / gap, 0.45 if e == "game" else 0.9, gap)
				ticks(n - n / gap * gap)
			hold("w", 0.0)
	eye = null
