extends Sheet
## How he holds himself, measured and in strips of pictures: the bow drawn as he goes every way, the blow wound up, the shield arm in every gait and stroke, and bent under a low roof (Robin, 2026-12-29).
##   GODOT="--fixed-fps 60" T=170 W=900 H=900 sh tools/run.sh bot=postures most=160 out=C:/folder [only=bow,sure,charge,arm,stoop] [pic=1] [with=woodSword,...] [ways=still,w,...]

const YARD := Vector3(60.0, 4.0, -1.4)
const B := preload("res://src/body.gd")
const EYES := [["back", PI, 3.0, 1.5], ["right", -1.57, 3.0, 1.2], ["front", 0.4, 3.0, 1.2]]
const WAYS := ["still", "w", "s", "a", "d", "wa", "wd", "sa", "sd"]

func bone(i: int) -> Vector3: return main.hero.body.Ki * main.hero.body.P[i]
func rot(i: int) -> Quaternion: return main.hero.body.G[i] * main.hero.body.back[i]      # as he stands turned to his yaw, at rest nothing
func pose_of() -> Array: return [rot(Body.HIPS), rot(Body.SPINE2), rot(Body.HEAD), main.hero.body.P[Body.HIPS], main.hero.body.P[Body.SPINE2], main.hero.body.P[Body.R_ARM + 2], main.hero.body.P[Body.L_ARM + 2]]
func deg(q: Quaternion) -> Vector3:      # yaw, lean forward, lean aside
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

func keys(way: String, off := false) -> void:
	for c in way if way != "still" else "": hold(c, 0.0 if off else 1.0)

func play() -> void:
	var h: Hero = main.hero
	h.one = {}
	h.fixed = null
	main.hud.visible = false
	Play.S.gear.merge({"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "quiver": "quiver"}, true)
	set_at(YARD.x, YARD.y, YARD.z)
	for p: String in String(main.args.get("only", "bow,sure,charge,arm,stoop")).split(","): await call("_" + p)

func _bow() -> void:
	armed("bow")
	Play.S.arrows = 20
	var still := []
	for pitch: float in [0.0, -0.45, 0.45] if not main.args.has("level") else [0.0]:
		for way: String in String(main.args.get("ways", ",".join(WAYS))).split(","):
			set_at(YARD.x, YARD.y, YARD.z)
			main.view.pitch = pitch
			Fight.guard(true)
			ticks(120)
			keys(way)
			ticks(45)
			var a := []
			for i in 90:
				ticks(1)
				a.append(pose_of())
			if way == "still": still = a[0]
			var most := [0.0, 0.0, 0.0, 0.0]
			var y := [9.0, -9.0]
			for q: Array in a:
				for j in 2: most[j] = maxf(most[j], rad_to_deg(q[j + 1].angle_to(still[j + 1])))
				for j in 2: most[j + 2] = maxf(most[j + 2], (q[5 + j] - q[4]).distance_to(still[5 + j] - still[4]))
				y = [minf(y[0], q[6].y), maxf(y[1], q[6].y)]
			say("bow %-5s looking %.2f: hips %s chest %s; off from standing: chest %.0f, head %.0f degrees, right hand %.2f, left %.2f m; the bow goes up and down %.3f m; at %.1f m/s" % [way, -pitch, deg(a[0][0]).round(), deg(a[0][1]).round(), most[0], most[1], most[2], most[3], y[1] - y[0], main.hero.speed])
			if main.args.has("pic"):
				for e: Array in EYES:
					eye = e.slice(1)
					await strip("bow_%s_%s_%d" % [way, e[0], roundi(pitch * 10)], 5, 6)
			keys(way, true)
			Fight.guard(false)
			ticks(20)
	main.view.pitch = 0.1
	eye = null

## How true he shoots: standing, going, just stopped, in a leap (Robin, 2026-12-29: "Aim should be worse when moving and shooting").
func _sure() -> void:
	armed("bow")
	for w: Array in [["standing", "", 0], ["half drawn", "", 0], ["going", "w", 0], ["aside", "d", 0], ["stopped half a second ago", "w", 32], ["in a leap", "w", -1]]:
		var a := []
		for i in 24:
			set_at(YARD.x, YARD.y, YARD.z)
			main.view.pitch = 0.02
			Play.S.arrows = 20
			Play.S.st = 100.0
			Fight.guard(true)
			if w[1]: hold(w[1])
			ticks(45 if w[0] == "half drawn" else 105)
			if w[1] and w[2] >= 0 and w[2] > 0: hold(w[1], 0.0)
			ticks(maxi(0, w[2]))
			if w[2] < 0:
				main.hands.jump = true
				ticks(14)
			var n := Fight._arrows.size()
			var to := Flight.mark(main.hero)
			var k := Fight.draw
			Fight.press(true)
			Fight.press(false)
			for j in 3:
				if Fight._arrows.size() > n: break
				ticks(1)
			if Fight._arrows.size() == n: continue
			var o: Dictionary = Fight._arrows[-1]
			var true_ := Flight.toward(o.start, to, Fight.BOW.speed * (0.55 + 0.45 * k), Fight.BOW.drop, Fight.BOW.sure * (0.4 + 0.6 * k))
			a.append(rad_to_deg((o.v as Vector3).angle_to(true_)))
			if w[1]: hold(w[1], 0.0)
			Fight.guard(false)
			ticks(30)
		a.sort()
		if a.is_empty(): say("!! no arrow left the bow: " + w[0])
		else: say("%s: %d arrows, off by %.2f degrees in the middle, %.2f at the most (%.1f m at 25 m)" % [w[0], a.size(), a[a.size() / 2], a[-1], tan(deg_to_rad(a[-1])) * 25.0])
		if a and w[0] in ["standing", "stopped half a second ago"]: want(a[-1] < 0.35, "and that is where the mark points")
	set_at(YARD.x, YARD.y, YARD.z)
	Fight.guard(true)
	ticks(120)
	var row := []
	hold("w")
	for i in 90:
		if i == 45: hold("w", 0.0)
		ticks(1)
		if i % 6 == 0: row.append(snappedf(rad_to_deg(Flight.spread()), 0.1))
	say("the mark as he sets off and stops, each tenth of a second: %s" % [row])
	if main.args.has("pic"):      # as he sees it
		main.hud.visible = true
		eye = null
		_aim()
		await snap("mark_still")
		hold("w")
		ticks(40)
		await snap("mark_going")
		hold("w", 0.0)
		main.hud.visible = false
	Fight.guard(false)

## The square in the middle of what is seen, for a sheet.
func _cell(e: Variant, high := 0.0) -> Image:
	eye = e
	if e == null: main.free_eye = false
	ticks(1)
	var m := await picture()
	var s := mini(m.get_height(), m.get_width())
	var k := float(main.args.get("near", 1.0))      # so much of it, round the middle and a little under it
	if e == null: s = int(s * k)
	m = m.get_region(Rect2i((m.get_width() - s) / 2, clampi(int(m.get_height() * 0.53) - s / 2, 0, m.get_height() - s), s, s))
	m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
	return m

func _sheet(name_: String, l: Array, across: int) -> void:
	var o := Image.create_empty(cell * across, cell * ceili(l.size() / float(across)), false, (l[0] as Image).get_format())
	for i in l.size(): o.blit_rect(l[i], Rect2i(0, 0, cell, cell), Vector2i(i % across * cell, i / across * cell))
	o.save_png("%s/%s.png" % [out, name_])

func _held(it: String, how: String) -> void:
	if how == "torch": Play.S.torch_on = true
	if how == "torch" and not Play.count("torch"): Play.give("torch", 1, true)
	armed(it, how == "shield")
	if how != "torch": Play.S.torch_on = false
	Play.wear()
	ticks(40)

## The blow wound up: from his own eye looking up, level and down, from the front and both sides; then as it is let go; and in every gait.
func _charge() -> void:
	for it: String in String(main.args.get("with", "ironSword,woodSword,seax,raidSpear,daneAxe,maul,longSword")).split(","):
		for how: String in String(main.args.get("how", "bare,shield,torch")).split(","):
			if how != "bare" and Play.ITEM[it].get("kind", "") in Arms.TWO: continue
			set_at(YARD.x, YARD.y, YARD.z)
			_held(it, how)
			if how != "bare" and Fight.hand_kind() in Arms.TWO: continue
			var l := []
			Play.S.st = 100.0
			main.view.pitch = 0.12
			ticks(20)
			Fight.press(true)
			ticks(55)
			var W: float = Fight.wind
			for pitch: float in [-0.5, 0.0, 0.25, 0.6]:
				main.view.pitch = pitch
				main.free_eye = false
				eye = null
				ticks(30)
				if main.args.has("pic"): l.append(await _cell(null))
			for e: Array in [[0.0, 2.6, 1.3], [-1.57, 2.8, 1.3], [1.57, 2.8, 1.3], [-0.8, 2.6, 1.3]]: if main.args.has("pic"): l.append(await _cell(e))
			main.view.pitch = 0.12
			var B: Body = main.hero.body
			var a := bone(Body.R_ARM)
			var e_ := bone(Body.R_ARM + 1)
			var w := bone(Body.R_ARM + 2)
			var haft: Vector3 = (main.hero.fig.place("R").transform.basis.y as Vector3).normalized()
			say("%s, %s: wound up %.2f s; the elbow bent %.0f, the haft to the forearm %.0f degrees, the hand %.2f from his chest at %s" % [it, how, W, rad_to_deg((e_ - a).angle_to(w - e_)), rad_to_deg((w - e_).angle_to(haft)), w.distance_to(bone(Body.SPINE2)), (w - bone(Body.SPINE2)).snappedf(0.01)])
			var fold := rad_to_deg((w - e_).angle_to(haft))
			want(fold > 50.0 and fold < 105.0, "%s, %s: his wrist is no more bent than a wrist is that holds something up (%.0f)" % [it, how, fold])
			if main.args.has("pic"): _sheet("charge_%s_%s" % [it, how], l, 4)
			if main.args.has("pic") and main.args.has("go"):
				for e: Array in [["back", PI, 2.9, 1.6], ["side", -1.57, 2.9, 1.3]]:
					Play.S.st = 100.0
					Fight.press(true)
					ticks(50)
					Fight.press(false)
					eye = e.slice(1)
					await strip("charge_%s_%s_go_%s" % [it, how, e[0]], 10, 3)
					ticks(60)
			Fight.press(false)
			ticks(70)
			eye = null
			if not main.args.has("moves"): continue
			var went := []
			for way: String in ["w", "wd", "d", "s", "a", "turn"]:
				set_at(YARD.x, YARD.y, YARD.z)
				Play.S.st = 100.0
				if way != "turn": keys(way)
				Fight.press(true)
				ticks(50)
				var was := NAN
				var jump := 0.0
				var bob := [9.0, -9.0]
				for i in 60:
					if way == "turn": main.view.yaw += 0.05
					ticks(1)
					var r := bone(Body.R_ARM + 2) - bone(Body.SPINE2)
					var tall := bone(Body.R_ARM + 2).y
					bob = [minf(bob[0], tall), maxf(bob[1], tall)]
					if not is_nan(was): jump = maxf(jump, absf(tall - was))
					was = tall
					if i % 12 == 0 and main.args.has("pic"): went.append(await _cell(null if i < 36 else [-0.9, 2.8, 1.3]))
					if i == 59: say("   %-4s his hand goes %.3f m up and down, at most %.3f in a sixtieth, and is %s from his chest" % [way, bob[1] - bob[0], jump, r.snappedf(0.01)])
				Fight.press(false)
				if way != "turn": keys(way, true)
				ticks(70)
			if went: _sheet("charge_%s_%s_moves" % [it, how], went, 5)

const GAITS := [["stands", "", 0], ["walks", "w", 1], ["runs", "w", 0], ["sprints", "w", 2], ["sneaks", "w", 3], ["backs", "s", 0], ["runs aside", "d", 0], ["turns", "", 4], ["leaps", "w", 5], ["guards", "", 6], ["guards going", "w", 6], ["guards aside", "a", 6]]

## His left arm over some time: how far the elbow is open (180: straight), the hand's way seen from his chest, its longest step in a sixtieth and how sharply it changes its way.
class Arm:
	var lo := 999.0
	var hi := 0.0
	var a := Vector3.INF
	var b := -Vector3.INF
	var step_ := 0.0
	var jerk := 0.0
	var clash := 0.0             ## how far within the shield's rim the blade goes through it
	var at_ := -1
	var _was := Vector3.INF
	var _v := Vector3.INF
	func add(open: float, p: Vector3, i: int, cl := 0.0) -> void:
		lo = minf(lo, open)
		hi = maxf(hi, open)
		a = a.min(p)
		b = b.max(p)
		if _was != Vector3.INF:
			var v := p - _was
			step_ = maxf(step_, v.length())
			if _v != Vector3.INF: jerk = maxf(jerk, v.distance_to(_v))
			_v = v
		_was = p
		if cl > clash:
			clash = cl
			at_ = i
	func words() -> String:
		var s := b - a
		return "elbow %3.0f to %3.0f, the hand %.2f aside %.2f up %.2f forth from his chest's place, a step %.3f, a jerk %.3f%s" % [lo, hi, s.x, s.y, s.z, step_, jerk, ", the BLADE THROUGH THE SHIELD by %.2f (@%d)" % [clash, at_] if clash > 0.0 else ""]

func _look_arm(A: Arm, i := 0) -> void:
	var B: Body = main.hero.body
	var s := bone(B.left.up)
	var e := bone(B.left.up + 1)
	var w := bone(B.left.up + 2)
	var q := (B.G[Body.SPINE2] * B.back[Body.SPINE2]).normalized()
	var cl := 0.0
	var h: Hero = main.hero
	if h.bears() and h.in_hand.has("R"):
		var t: Transform3D = h.sling.shield.node.transform.affine_inverse()
		var r: Transform3D = h.fig.place("R").transform
		var p0 := t * r.origin
		var p1 := t * (r.origin + r.basis.y.normalized() * 0.85)
		if p0.y * p1.y < 0.0:
			var m := p0.lerp(p1, p0.y / (p0.y - p1.y))
			cl = maxf(0.0, 0.40 - Vector2(m.x, m.z).length())
	if main.args.has("trace"):
		var o: Dictionary = h.one
		var z_ := q * Vector3(0, 0, 1)
		var at: Vector3 = q.inverse() * (B.P[B.left.up + 2] - B.P[Body.SPINE2])
		say("  %3d %s t %.2f elbow %.0f hand %.2v (%.3v) step %.3f clash %.2f chest %.0f/%.0f dy %.2f %s" % [i, o.get("name", "-"), o.get("t", -1.0), rad_to_deg((s - e).angle_to(w - e)), at, B.P[B.left.up + 2], at.distance_to(A._was) if A._was != Vector3.INF else 0.0, cl, rad_to_deg(atan2(z_.x, z_.z)), rad_to_deg(asin(z_.y)), B.dy, "rides" if B.left.rode else ""])
	A.add(rad_to_deg((s - e).angle_to(w - e)), q.inverse() * (B.P[B.left.up + 2] - B.P[Body.SPINE2]), i, cl)

func _arm() -> void:
	var h: Hero = main.hero
	if main.args.has("bones"):
		var B: Body = h.body
		var qi := (B.G[Body.SPINE2] * B.back[Body.SPINE2]).normalized().inverse()
		for i: int in [B.left.up, B.left.up + 1, B.left.up + 2, Body.HEAD, Body.L_THIGH]: say("%d %s from the chest, its bone %.3f" % [i, (qi * (B.P[i] - B.P[Body.SPINE2])).snappedf(0.001), B.offs[i].length()])
		return
	var hows := String(main.args.get("how", "shield,bare,torch")).split(",")
	if not main.args.has("strokes"):
		for how: String in hows:
			_held(String(main.args.get("with", "ironSword")).split(",")[0], how)
			for g: Array in GAITS:
				if main.args.has("gait") and not (g[0] as String).replace(" ", "_") in String(main.args.gait).split(","): continue
				if how != "shield" and g[2] == 6: continue
				set_at(YARD.x, YARD.y, YARD.z)
				ticks(20)
				main.hands.walk_on = g[2] == 1
				main.hands.sneak_on = g[2] == 3
				Play.S.st = 100.0
				hold("shift", 1.0 if g[2] == 2 else 0.0)
				if g[1]: keys(g[1])
				if g[2] == 6: Fight.guard(true)
				ticks(50)
				var A := Arm.new()
				for i in 100:
					if g[2] == 4: main.view.yaw += 0.045 if i < 50 else -0.045
					if g[2] == 5 and i == 10: main.hands.jump = true
					ticks(1)
					_look_arm(A, i)
				say("%-6s %-13s %s" % [how, g[0], A.words()])
				if how == "shield":
					var way_ := A.b - A.a
					want(A.lo > 70.0 and A.hi < 122.0 and A.hi - A.lo < 14.0, "%s: the arm that bears the shield stays bent (%.0f to %.0f degrees)" % [g[0], A.lo, A.hi])
					want(maxf(way_.x, maxf(way_.y, way_.z)) < 0.08 and A.step_ < 0.015, "%s: and is carried by his chest (%.2f m, %.3f in a sixtieth)" % [g[0], maxf(way_.x, maxf(way_.y, way_.z)), A.step_])
				if main.args.has("pic"):
					for e: Array in [["back", PI - 0.35, 2.7, 1.5], ["left", 1.57, 2.7, 1.2], ["front", 0.5, 2.7, 1.2]]:
						eye = e.slice(1)
						if g[2] == 5:
							ticks(30)
							main.hands.jump = true
						await strip("arm_%s_%s_%s" % [how, (g[0] as String).replace(" ", "_"), e[0]], 10, 4)
				eye = null
				Fight.guard(false)
				if g[1]: keys(g[1], true)
				hold("shift", 0.0)
				main.hands.walk_on = false
				main.hands.sneak_on = false
				ticks(30)
		return
	for it: String in String(main.args.get("with", "ironSword,stoneAxe,cudgel,raidSpear")).split(","):
		for how: String in hows:
			_held(it, how)
			for n: String in String(main.args.strokes).split(","):
				if n == "heavy" and not Fight.hand_kind() in Fight.HELD: continue
				for e: Array in [["", null], ["back", PI - 0.35, 2.9, 1.5], ["left", 1.57, 2.9, 1.2], ["front", 0.5, 2.9, 1.2]] if main.args.has("pic") else [["", null]]:
					set_at(YARD.x, YARD.y, YARD.z)
					h.one = {}
					Fight.chain = 0
					Play.S.st = 100.0
					Fight.aware = 3.0
					ticks(50)
					if n == "heavy":
						Fight.press(true)
						ticks(40)
					if n == "bash" or n == "parry": Fight.guard(true)
					if n == "bash": ticks(25)
					var go_ := func(i: int) -> void:
						match n:
							"cuts": if i % int(main.args.get("gap", 24)) == 0 and i < 90:
								Fight.press(true)
								Fight.press(false)
							"heavy": if i == 0: Fight.press(false)
							"bash": if i == 0:
								Fight.press(true)
								Fight.press(false)
							"hurt": if i == 0: h.act("idle", {"track": Strokes.TRACK.flinch, "side": 1.0, "dur": 0.30, "hit": 2.0, "slow": 0.55, "hurt": true})
					if e[1] == null:
						var A := Arm.new()
						for i in 110:
							go_.call(i)
							ticks(1)
							_look_arm(A, i)
						say("%-10s %-6s %-6s %s" % [it, how, n, A.words()])
						if how == "shield":
							want(A.lo > 60.0 and A.hi < 125.0, "%s, %s: the shield's arm bent all the way (%.0f to %.0f)" % [it, n, A.lo, A.hi])
							want(A.clash <= 0.06, "%s, %s: the blade beside the shield, not through it (%.2f)" % [it, n, A.clash])
						Fight.guard(false)
						continue
					eye = e.slice(1)
					var l := []
					for i in 100:
						go_.call(i)
						ticks(1)
						if i % (5 if n == "cuts" else 3) == 2 and l.size() < 20: l.append(await _cell(eye))
					_sheet("arm_%s_%s_%s_%s" % [it, how, n, e[0]], l, 10)
					eye = null
					main.free_eye = false
					Fight.guard(false)

## Into the cave, as its door does it.
func _down() -> void:
	var a: Hero = main.hero
	if Cave.inside(): return
	var m: Dictionary = Cave.MOUTH
	a.place(Vector3(m.out.x, Land.height(m.out.x, m.out.z), m.out.z), 0.0)
	await step(10)
	Cave.enter()
	for i in 400:
		if Cave.inside() and UI.fading == null: break
		await step()
	want(Cave.inside(), "he is in the cave")

## Bent under the cave's low roofs, with all he can have in his hands: the arm's bend, whether what he carries goes into the rock, and pictures as the game shows him and from beside him.
func _stoop() -> void:
	var h: Hero = main.hero
	await _down()
	var spots := []
	var many := [0, 0, 0, 0]
	for i in Cave._clear.size(): if Cave._wide[i] > 0.0:
		many[0] += 1
		if Cave._wide[i] > 0.05: many[1] += 1
		if Cave._clear[i] / 51.0 < Cave.BENT: many[2] += 1
		if Cave._wide[i] > 0.05 and Cave._clear[i] / 51.0 < Cave.BENT: many[3] += 1
	say("cells of floor %d, wide enough %d, low %d, both %d, each %.2f m" % (many + [Cave._fs]))
	for j in range(0, Cave._fh, 6): for i in range(0, Cave._fw, 6):
		var x := Cave.AT.x + Cave._fx + i * Cave._fs
		var z := Cave.AT.z + Cave._fz + j * Cave._fs
		if Cave._wide_at(x, z) < 0.12: continue
		for t in 8:      # low so far as he goes in the time it takes
			var way := t * PI / 4.0
			if range(9).all(func(k: int) -> bool:
				var at := Vector3(x + sin(way) * k * 0.4, 0, z + cos(way) * k * 0.4)
				Cave._stooped = false
				return Cave._wide_at(at.x, at.z) > 0.05 and Cave.low(at, way)):
				spots.append([{"x": x, "z": z}, way, Cave._clear[j * Cave._fw + i] / 51.0])
				break
	say("%d places are low; the lowest roof %.2f m over the floor" % [spots.size(), spots.reduce(func(m: float, e: Array) -> float: return minf(m, e[2]), 9.0)])
	if spots.is_empty(): return
	var s: Array = spots[int(main.args.get("spot", spots.size() / 2))]
	for t: String in String(main.args.get("with", "ironSword+shield,ironSword+torch,ironSword+bare,none+shield,elmBow+bare,raidSpear+shield,raidSpear+bare,daneAxe+bare")).split(","):
		var it := t.get_slice("+", 0)
		_held("" if it == "none" else it, t.get_slice("+", 1))
		for go_: bool in [false, true]:
			for b: Foe in Beasts.list.duplicate(): if b.alive and b.k == "wolf": Beasts.gone(b)
			Cave.it.wolves = []
			h.place(Vector3(s[0].x, Cave.stands(s[0].x, s[0].z), s[0].z), s[1])
			main.view.yaw = s[1]
			main.view.pitch = 0.1
			ticks(60)
			if main.args.has("foe"): Fight.aware = 9.0
			if main.args.has("guard"): Fight.guard(true)
			if go_: hold("w")
			ticks(20)
			var A := Arm.new()
			var bad := 0
			var l := []
			for i in 80:
				ticks(1)
				if main.args.has("strike") and i % 40 == 3:
					Fight.press(true)
					Fight.press(false)
				if h.stoops: _look_arm(A, i)
				else: bad += 1
				if main.args.has("pic") and i % 16 == 8: l.append(await _cell(null))
				elif main.args.has("pic") and i % 16 == 0: l.append(await _cell([1.35, 1.5, 0.9, 0.75]))
			if go_: hold("w", 0.0)
			Fight.guard(false)
			if t.get_slice("+", 1) == "shield": want(h.bears() == (main.args.has("foe") or main.args.has("guard")), "%s: the shield on his %s" % [t, "arm" if h.bears() else "back"])
			say("%-20s %-6s %s%s" % [t, "goes" if go_ else "stands", A.words(), "; upright %d of 80" % bad if bad else ""])
			if l: _sheet("stoop_%s_%s" % [t.replace("+", "_"), "goes" if go_ else "stands"], l, 5)
