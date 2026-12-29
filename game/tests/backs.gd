extends Sheet
## How his back lives as he goes (Robin, 2026-12-29: "He still looks a bit stiff, like his back is stiff"): the turn, the bend forward and the lean aside of hips, spine, neck and head over a stride, in degrees,
## when in the stride each is furthest, how high his hips go, and whether anything jumps; with pictures from behind him.
##   GODOT="--fixed-fps 60" T=110 W=900 H=900 sh tools/run.sh bot=backs most=100 out=C:/folder [only=raw,go,over,look] [gaits=walk,run,sprint] [way=stops,...] [pic=1] [with=ironSword shield=1 wear=bear] [every=1] [old=1: the movements as they are]

var YARD := Vector3(60.0, 4.0, -1.4)
const BONES := [["hips", Body.HIPS], ["spine", Body.SPINE], ["spine1", Body.SPINE1], ["chest", Body.SPINE2], ["neck", Body.NECK], ["head", Body.HEAD]]
## keys, sprint, walk, sneak, guard
const GAITS := {"walk": ["w", 0, 1, 0, 0], "run": ["w", 0, 0, 0, 0], "sprint": ["w", 1, 0, 0, 0], "sneak": ["w", 0, 0, 1, 0], "guard": ["w", 0, 0, 0, 1], "backs": ["s", 0, 0, 0, 1], "aside": ["d", 0, 0, 0, 1], "stand": ["", 0, 0, 0, 0]}
const EYES := {"back": [PI, 2.9, 1.5], "side": [-1.57, 2.9, 1.1], "front": [0.4, 2.9, 1.2], "quarter": [2.5, 2.9, 1.5]}

func rot(i: int) -> Quaternion: return main.hero.body.G[i] * main.hero.body.back[i]
static func deg(q: Quaternion) -> Vector3:      # turned to the left, bent forward, leaning to the left
	var f := q * Vector3(0, 0, 1)
	var u := q * Vector3.UP
	var y := atan2(f.x, f.z)
	var v := u.rotated(Vector3.UP, -y)
	return Vector3(y, asin(clampf(v.z, -1, 1)), asin(clampf(v.x, -1, 1))) * (180.0 / PI)

func armed(it: String, shield := false) -> void:
	Play.S.gear.shield = "shield" if shield else null
	if it and not Play.count(it): Play.give(it, 1, true)
	Play.S.hand = Play.S.slots.find_custom(func(s: Variant) -> bool: return s != null and s.it == it) if it else -1
	Play.wear()
	ticks(40)

func pace(g: String, off := false) -> void:
	var a: Array = GAITS[g]
	if a[4]: Fight.guard(not off)
	if a[0]: hold(a[0], 0.0 if off else 1.0)
	hold("shift", 0.0 if off else float(a[1]))
	main.hands.walk_on = a[2] and not off
	main.hands.sneak_on = a[3] and not off

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	var kit := {"tunic": null, "trousers": null, "shoes": null, "hood": null, "cloak": null, "quiver": null}
	kit.merge(Arena.WEAR[main.args.get("wear", "leather")], true)
	if main.args.has("quiver"): kit.quiver = "quiver"
	Play.S.gear.merge(kit, true)
	if main.args.has("ground"): YARD = Vector3(main.hero.p.x, main.hero.p.z, 0.6)
	set_at(YARD.x, YARD.y, YARD.z)
	armed(main.args.get("with", ""), main.args.has("shield"))
	for p: String in String(main.args.get("only", "go")).split(","): await call("_" + p)

## What the movements themselves have.
func _raw() -> void:
	var S_: Fig.Src = main.hero.fig.S
	var B: Body = main.hero.body
	for n: String in ["walk", "jog", "run", "sneak_walk", "idle"]:
		var c: Fig.Clip = S_.clips[n]
		say("-- %s: %d poses, %.2f s" % [n, c.n, c.t])
		var rows_ := {}
		for j in c.n:
			var G: Array[Quaternion] = []
			for i in Fig.OWN:
				var v := c.q[j * S_.own + i]
				var q := Quaternion(v.x, v.y, v.z, v.w).normalized()
				G.append(q if S_.par[i] < 0 else G[S_.par[i]] * q)
			for b: Array in BONES: rows_.get_or_add(b[0], []).append(deg(G[b[1]] * B.back[b[1]]))
			rows_.get_or_add("height", []).append(c.p[j] * 100.0)
		_table(rows_, c.n)

func _table(rows_: Dictionary, n: int) -> void:
	for k: String in rows_:
		var a: Array = rows_[k]
		var s := ""
		for ax in 3:
			var lo := 1e9
			var hi := -1e9
			var at := 0
			var mid := 0.0
			for j in a.size():
				mid += a[j][ax] / a.size()
				if a[j][ax] > hi:
					hi = a[j][ax]
					at = j
				lo = minf(lo, a[j][ax])
			s += "  %s %5.1f about %5.1f (most at %.2f)" % [(["turn", "bend", "lean"] if k != "height" else ["x cm", "y cm", "z cm"])[ax], hi - lo, mid, at / float(n)]
		say("%-7s%s" % [k, s])

func _go() -> void:
	var B: Body = main.hero.body
	for g: String in String(main.args.get("gaits", "walk,run,sprint")).split(","):
		set_at(YARD.x, YARD.y, YARD.z)
		pace(g)
		ticks(100)
		var rows_ := {}
		var feet := []
		for i in 200:
			if main.hero.gait <= 0.05 or g == "stand": break
			ticks(1)
		var last: float = main.hero.gait
		var gone := 0.0      # the part of a stride since then, forward or back
		var n := 0
		var most := {}
		var was := {}
		while (gone < 1.0 or g == "stand") and n < 240:
			for b: Array in BONES:
				var q := rot(b[1])
				rows_.get_or_add(b[0], []).append(deg(q))
				if was.has(b[0]): most[b[0]] = maxf(most.get(b[0], 0.0), rad_to_deg(q.angle_to(was[b[0]])))
				was[b[0]] = q
			rows_.get_or_add("height", []).append(B.P[0] * 100.0)
			feet.append([B.P[Body.L_FOOT], B.P[Body.R_FOOT], B.world(Body.L_FOOT), B.world(Body.R_FOOT)])
			n += 1
			ticks(1)
			gone += absf(wrapf(main.hero.gait - last, -0.5, 0.5))
			last = main.hero.gait
		say("-- %s: %.2f m/s, a stride of %d sixtieths; most in one sixtieth: %s" % [g, main.hero.speed, n, most.values().map(func(x: float) -> float: return snappedf(x, 0.1))])
		_table(rows_, n)
		var slid := 0.0      # a foot near the ground stands: how fast it goes over it in the world
		var stood := 0
		var worst := 0.0
		for f in 2:
			var low := 9.0
			for q: Array in feet: low = minf(low, q[f].y)
			for j in range(1, n):
				if feet[j][f].y > low + 0.025 or feet[j - 1][f].y > low + 0.025: continue
				var d: Vector3 = feet[j][f + 2] - feet[j - 1][f + 2]
				slid += Vector2(d.x, d.z).length() * 60.0
				worst = maxf(worst, Vector2(d.x, d.z).length() * 60.0)
				stood += 1
		if stood: say("the foot that stands goes %.2f m/s over the ground, %.2f at the most (%d sixtieths)" % [slid / stood, worst, stood])
		if main.args.has("every"):
			for j in n:
				var l := ""
				for b: Array in BONES: l += "%5.1f %5.1f %5.1f | " % [rows_[b[0]][j].x, rows_[b[0]][j].y, rows_[b[0]][j].z]
				say("%3d %sheight %.1f  left foot %.2f %.2f right %.2f %.2f" % [j, l, rows_.height[j].y, feet[j][0].z, feet[j][0].y, feet[j][1].z, feet[j][1].y])
		if main.args.has("pic"):
			for e: String in String(main.args.get("eyes", "back,side")).split(","):
				eye = EYES[e]
				lens = 42.0
				while main.hero.gait > 0.05: ticks(1)
				var sheet: Image
				var each := int(main.args.get("n", 8))
				for i in each:
					var m := await picture()
					var h := m.get_height()
					var z := Vector2i(roundi(h * 0.50), h)
					m = m.get_region(Rect2i(Vector2i((m.get_width() - z.x) / 2, 0), z))
					if sheet == null: sheet = Image.create_empty(z.x * each, z.y, false, m.get_format())
					sheet.blit_rect(m, Rect2i(Vector2i.ZERO, z), Vector2i(i * z.x, 0))
					ticks(roundi((i + 1) * n / float(each)) - roundi(i * n / float(each)))
				sheet.save_png("%s/%s_%s%s.png" % [out, g, e, main.args.get("tag", "")])
			eye = null
		pace(g, true)
		ticks(30)

## Setting off, stopping, changing pace, turning: does anything jump?
func _over() -> void:
	for w: Array in [["sets off", "run", ""], ["sprints", "run", "sprint"], ["back to a run", "sprint", "run"], ["to a walk", "run", "walk"], ["walks off", "walk", ""], ["stops", "run", "stop"], ["stops out of a sprint", "sprint", "stop"], ["turns about", "run", "turn"], ["to guard", "run", "guard"], ["leaps", "run", "leap"], ["strikes", "run", "strike"]]:
		if main.args.has("way") and not (w[0] as String).replace(" ", "_") in String(main.args.way).split(","): continue
		set_at(YARD.x, YARD.y, YARD.z)
		if w[2] != "":
			pace(w[1])
			ticks(90)
		if w[2] == "stop": pace(w[1], true)
		elif w[2] == "turn": main.view.yaw += PI
		elif w[2] == "leap": main.hands.jump = true
		elif w[2] == "strike":
			Fight.press(true)
			Fight.press(false)
		else:
			if w[2] != "": pace(w[1], true)
			pace(w[2] if w[2] != "" else w[1])
		if main.args.has("pic"):
			eye = EYES[main.args.get("eyes", "side")]
			lens = 42.0
			var sheet: Image
			for i in 10:
				var m := await picture()
				var h := m.get_height()
				var z := Vector2i(roundi(h * 0.50), h)
				m = m.get_region(Rect2i(Vector2i((m.get_width() - z.x) / 2, 0), z))
				if sheet == null: sheet = Image.create_empty(z.x * 10, z.y, false, m.get_format())
				sheet.blit_rect(m, Rect2i(Vector2i.ZERO, z), Vector2i(i * z.x, 0))
				ticks(int(main.args.get("gap", 5)))
			sheet.save_png("%s/over_%s%s.png" % [out, (w[0] as String).replace(" ", "_"), main.args.get("tag", "")])
			eye = null
		var most := {}
		var was := {}
		for i in 80:
			if main.args.has("every"): say("  %2d %s" % [i, " ".join(BONES.map(func(b: Array) -> String: return str((rot(b[1]).get_euler(EULER_ORDER_YXZ) * 180.0 / PI).snappedf(0.1))))])
			for b: Array in BONES:
				var q := rot(b[1])
				if was.has(b[0]): most[b[0]] = maxf(most.get(b[0], 0.0), rad_to_deg(q.angle_to(was[b[0]])))
				was[b[0]] = q
			ticks(1)
		say("%-22s most in a sixtieth, hips to head: %s" % [w[0], most.values().map(func(x: float) -> float: return snappedf(x, 0.1))])
		for g: String in GAITS: pace(g, true)
		ticks(60)

## As Robin sees him: the game's own eye, whole size, moments along the stride.
func _look() -> void:
	for g: String in String(main.args.get("gaits", "walk,run,sprint")).split(","):
		set_at(YARD.x, YARD.y, YARD.z)
		pace(g)
		ticks(100)
		eye = null
		main.free_eye = false
		main.view.pitch = 0.12
		ticks(40)
		var n: int = {"walk": 54, "run": 52, "sprint": 33}.get(g, 48)
		var sheet: Image
		for i in 8:
			ticks(roundi(n / 8.0))
			var m := await picture()
			var h := m.get_height()
			var s := Vector2i(roundi(h * 0.25), roundi(h * 0.40))
			m = m.get_region(Rect2i(Vector2i((m.get_width() - s.x) / 2, roundi(h * 0.33)), s))
			if sheet == null: sheet = Image.create_empty(s.x * 8, s.y, false, m.get_format())
			sheet.blit_rect(m, Rect2i(Vector2i.ZERO, s), Vector2i(i * s.x, 0))
		sheet.save_png("%s/look_%s%s.png" % [out, g, main.args.get("tag", "")])
		pace(g, true)
		ticks(20)
