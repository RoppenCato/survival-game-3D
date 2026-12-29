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

func _charge() -> void: pass
func _arm() -> void: pass
func _stoop() -> void: pass
