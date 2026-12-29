extends "res://tests/backs.gd"
## Where his arms go as he goes (Robin, 2026-12-29: "His arms are moving a little behind his body when running, it looks a bit weird"): each hand and elbow against his own trunk over a whole stride, how far
## the elbow is bent, and whether both are ever behind him at once.
##   GODOT="--fixed-fps 60" T=110 W=480 H=270 sh tools/run.sh bot=swing most=100 out=C:/folder ground=build [gaits=walk,run,sprint,back,left,right,slantback,sneak_walk] [with=bare,ironSword,stoneAxe,flintSpear,torch,ironSword+shield,elmBow] [every=1] [old=1] [at=x,z,yaw | slope=0.3]
##   pictures: pic=1 W=700 H=700 [eyes=back,side,left,front] [n=8]; as Robin sees him: game=1 W=3440 H=1440
## At a run and a sprint it is a fault if an arm hangs back (the upper arm's middle more than 22 degrees, the hand's less than 8 cm before him) or both hands are behind him at once.
## z: before (+) or behind (-) the middle of his trunk at that height, x: outward from it, both in cm; arm: the upper arm against his trunk, + forward; bent: the angle in the elbow, 180 straight.

const MORE := {"left": [1.57, 2.9, 1.1], "over": [2.75, 2.9, 1.75]}

## A stretch near him that climbs evenly at about so steep a slope, for eighteen metres and with no trees on it: x, z and the way up.
func slope(how: float) -> Vector3:
	var best := Vector3.ZERO
	var least := 1e9
	var h: Vector3 = main.hero.p
	for r: float in range(10, 170, 5): for a in 24:
		var x := h.x + sin(TAU * a / 24.0) * r
		var z := h.z + cos(TAU * a / 24.0) * r
		if Land.height(x, z) < 1.2: continue
		for b in 12:
			var w := TAU * b / 12.0
			var off_ := 0.0
			for i in 7: off_ += absf(Land.height(x + sin(w) * i * 3.0, z + cos(w) * i * 3.0) - Land.height(x, z) - how * i * 3.0)
			if off_ < least:
				least = off_
				best = Vector3(x, z, w)
	say("a slope of %.2f at %.0f, %.0f, off by %.2f m" % [how, best.x, best.y, least / 7.0])
	return best

## One arm now: [hand z, hand x, hand y over the hips, elbow z, elbow x, upper arm's angle, elbow's angle]
func arm(up: int, side: float) -> Array:
	var B: Body = main.hero.body
	var a := B.P[up]
	var e := B.P[up + 1]
	var h := B.P[up + 2] + (B.G[up + 2] * Vector3(0, 0.07, 0))
	var lo := B.P[Body.HIPS]
	var hi := B.P[Body.NECK]
	var n := (hi - lo).normalized()
	var c := B.G[Body.SPINE1] * B.back[Body.SPINE1]
	var f := (c * Vector3(0, 0, 1))
	f = (f - n * f.dot(n)).normalized()
	var l := n.cross(f).normalized()
	var u := e - a
	return [(h - lo).dot(f) * 100.0, (h - lo).dot(l) * side * 100.0, (h - lo).dot(n) * 100.0, (e - lo).dot(f) * 100.0, (e - lo).dot(l) * side * 100.0, rad_to_deg(atan2(u.dot(f), -u.dot(n))), rad_to_deg((a - e).angle_to(B.P[up + 2] - e))]

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	Play.S.gear.merge({"tunic": null, "trousers": null, "shoes": null, "hood": null, "cloak": null, "quiver": null}.merged(Arena.WEAR[main.args.get("wear", "leather")], true), true)
	for g: String in ["hood", "cloak"]: if main.args.has(g): Play.S.gear[g] = main.args[g]
	if main.args.has("quiver"): Play.S.gear.quiver = "quiver"
	if main.args.has("ground"): YARD = Vector3(main.hero.p.x, main.hero.p.z, 0.6)
	if main.args.has("at"):
		var a := str(main.args.at).split(",")
		YARD = Vector3(float(a[0]), float(a[1]), float(a[2]))
	if main.args.has("slope"): YARD = slope(float(main.args.slope))
	main.hands.build = false
	Play.tool = null
	await _go()

func kit(k: String) -> void:
	var s := k.ends_with("+shield")
	var it := k.trim_suffix("+shield").trim_suffix("+torch")
	armed("" if it in ["bare", "shield", "torch"] else it, s or it == "shield")
	if it == "bare" or it == "shield" or it == "torch": Play.S.hand = Play.S.slots.find(null)
	if it == "torch" and not Play.count("torch"): Play.give("torch", 1, true)
	Play.S.torch_on = it == "torch" or k.ends_with("+torch")
	Play.wear()
	ticks(40)

func set_off(g: String) -> void:
	if g == "left": hold("a")
	elif g == "right": hold("d")
	elif g == "back": hold("s")
	elif g == "slantback":
		hold("s")
		hold("a")
	else: pace(g)

func rest_() -> void:
	for k: String in ["w", "a", "s", "d", "shift"]: hold(k, 0.0)
	main.hands.walk_on = false
	main.hands.sneak_on = false
	Fight.guard(false)
	ticks(40)

func _go() -> void:
	var B: Body = main.hero.body
	var names := ["hand z", "hand x", "hand y", "elbow z", "elbow x", "arm", "bent"]
	for w: String in str(main.args.get("with", "bare")).split(","):
		kit(w)
		for g: String in str(main.args.get("gaits", "walk,run,sprint")).split(","):
			set_at(YARD.x, YARD.y, YARD.z)
			set_off(g)
			ticks(100)
			var L := []
			var R := []
			var both := 0
			var foot := [[], []]
			var last: float = main.hero.gait
			var gone := 0.0
			var jump := 0.0
			var was := [Vector3.ZERO, Vector3.ZERO]
			while gone < 1.0 and L.size() < 200:
				var l := arm(Body.L_ARM, 1.0)
				var r := arm(Body.R_ARM, -1.0)
				if l[0] < 0.0 and r[0] < 0.0: both += 1
				var now_ := [Vector3(l[0], l[1], l[2]), Vector3(r[0], r[1], r[2])]
				if L.size(): for i in 2: jump = maxf(jump, (now_[i] as Vector3).distance_to(was[i]))
				was = now_
				foot[0].append(B.P[Body.L_FOOT].z)
				foot[1].append(B.P[Body.R_FOOT].z)
				L.append(l)
				R.append(r)
				ticks(1)
				gone += absf(wrapf(main.hero.gait - last, -0.5, 0.5))
				last = main.hero.gait
			want(both == 0 or g not in ["run", "sprint"], "%s, %s: never both hands behind him" % [w, g])
			say("-- %s, %s: %.2f m/s, %d sixtieths a stride; both hands behind him in %d of them; the quickest hand %.1f cm in one" % [w, g, main.hero.speed, L.size(), both, jump])
			for s: Array in [["left", L, foot[1]], ["right", R, foot[0]]]:      # when the hand is furthest before him, against the other side's foot, in parts of a stride: + after it
				var o := "  %+.2f" % wrapf((_most(s[1].map(func(v: Array) -> float: return v[0])) - _most(s[2])) / float(L.size()), -0.5, 0.5)
				for j in names.size():
					var lo := 1e9
					var hi := -1e9
					var mid := 0.0
					for v: Array in s[1]:
						lo = minf(lo, v[j])
						hi = maxf(hi, v[j])
						mid += v[j] / (s[1] as Array).size()
					o += "  %s %.0f to %.0f (%.0f)" % [names[j], lo, hi, mid]
				say("   %-5s%s" % [s[0], o])
				var mid := func(j: int) -> float: return (s[1] as Array).reduce(func(n: float, v: Array) -> float: return n + v[j], 0.0) / s[1].size()
				var back_: float = (s[1] as Array).reduce(func(n: float, v: Array) -> float: return minf(n, v[0]), 1e9)
				if g in ["run", "sprint"]: want(mid.call(5) > -22.0 and mid.call(0) > 8.0 and back_ > -8.0, "%s, %s: the %s arm goes beside and before him, not behind: the arm %.0f, the hand %.0f cm in the middle, %.0f at the least" % [w, g, s[0], mid.call(5), mid.call(0), back_])
				if main.args.has("every"): for v: Array in s[1]: say("        %s" % " ".join(v.map(func(x: float) -> String: return "%6.1f" % x)))
			if main.args.has("pic"): await _film(w, g, L.size())
			if main.args.has("game"): await _seen(w, g, L.size())
			rest_()

static func _most(a: Array) -> int: return a.find(a.max())

func _film(w: String, g: String, n: int) -> void:
	for e: String in str(main.args.get("eyes", "back,side")).split(","):
		eye = MORE.get(e, EYES.get(e))
		lens = 42.0
		var t := 0
		while main.hero.gait > 0.05 and t < 200:
			ticks(1)
			t += 1
		var each := int(main.args.get("n", 8))
		var sheet: Image
		for i in each:
			var m := await picture()
			var h := m.get_height()
			var z := Vector2i(roundi(h * 0.52), h)
			m = m.get_region(Rect2i(Vector2i((m.get_width() - z.x) / 2, 0), z))
			if sheet == null: sheet = Image.create_empty(z.x * each, z.y, false, m.get_format())
			sheet.blit_rect(m, Rect2i(Vector2i.ZERO, z), Vector2i(i * z.x, 0))
			ticks(roundi((i + 1) * n / float(each)) - roundi(i * n / float(each)))
		sheet.save_png("%s/%s_%s_%s%s.png" % [out, w, g, e, main.args.get("tag", "")])
	eye = null

func _seen(w: String, g: String, n: int) -> void:
	eye = null
	main.free_eye = false
	main.view.pitch = 0.12
	ticks(50)
	var each := int(main.args.get("n", 8))
	var sheet: Image
	for i in each:
		ticks(roundi((i + 1) * n / float(each)) - roundi(i * n / float(each)))
		var m := await picture()
		var h := m.get_height()
		var at: Vector2 = main.cam.unproject_position(main.hero.p + Vector3(0, 0.95, 0)) * (float(h) / main.get_viewport().get_visible_rect().size.y)
		var s := Vector2i(roundi(h * 0.22), roundi(h * 0.40))
		m = m.get_region(Rect2i(Vector2i(int(at.x) - s.x / 2, clampi(int(at.y) - s.y / 2, 0, h - s.y)), s))
		if sheet == null: sheet = Image.create_empty(s.x * each, s.y, false, m.get_format())
		sheet.blit_rect(m, Rect2i(Vector2i.ZERO, s), Vector2i(i * s.x, 0))
	sheet.save_png("%s/seen_%s_%s%s.png" % [out, w, g, main.args.get("tag", "")])
