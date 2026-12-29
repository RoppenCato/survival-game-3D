extends Sheet
## The shield on his arm as he goes, and on its way to his back when he works: how far it swings beside the free hand, whether anything of him goes through it, and whether it ever jumps.
##   GODOT="--fixed-fps 60" sh tools/run.sh bot=shield_moves out=C:/folder [only=gaits,ways,work,snap] [pic=1]

const GOES := [["stands", "", 0.0], ["sneaks", "w", 0.0], ["walks", "w", 0.0], ["runs", "w", 0.0], ["sprints", "w", 1.0], ["on guard", "w", 0.0], ["on guard aside", "a", 0.0], ["backs", "s", 0.0]]
const YARD := Vector3(60.0, 4.0, -1.4)

var worst := 0.0                 ## the longest way the shield went in a sixtieth, seen from him, in metres; and how far it turned
var turned := 0.0
var chest := 0.0                 ## and what of it his chest did
var _chest := Vector3.ZERO
var _was := Transform3D.IDENTITY
var _known := false

func shield() -> Transform3D: return main.hero.sling.shield.node.transform

func bone(i: int) -> Vector3: return main.hero.body.Ki * main.hero.body.P[i]

func arm(it: String, on_arm := true) -> void:
	Play.S.gear.shield = "shield" if on_arm else null
	if it and not Play.count(it): Play.give(it, 1, true)
	Play.S.hand = Play.S.slots.find_custom(func(s: Variant) -> bool: return s != null and s.it == it) if it else -1
	Play.wear()
	ticks(40)

## n sixtieths, each looked at.
func watch(n: int, each := Callable()) -> void:
	for i in n:
		ticks(1)
		var t := shield()
		if _known:
			worst = maxf(worst, t.origin.distance_to(_was.origin))
			chest = maxf(chest, _seat(t).distance_to(_chest))
			turned = maxf(turned, rad_to_deg(t.basis.get_rotation_quaternion().angle_to(_was.basis.get_rotation_quaternion())))
		_was = t
		_chest = _seat(t)
		_known = true
		if each.is_valid(): each.call(t)

## Where a thing a foot to the left of his breast would be, if his chest alone carried it.
func _seat(_t: Transform3D) -> Vector3:
	var B: Body = main.hero.body
	return B.Ki * (B.P[Body.SPINE2] + (B.G[Body.SPINE2] * B.back[Body.SPINE2]) * Vector3(0.33, -0.13, 0.12))

func said(what: String) -> void:
	say("%-34s at most %.3f m and %.0f degrees in a sixtieth, his chest %.3f" % [what, worst, turned, chest])
	chest = 0.0
	worst = 0.0
	turned = 0.0

func play() -> void:
	var h: Hero = main.hero
	h.one = {}
	h.fixed = null
	main.hud.visible = false
	Play.S.gear.merge({"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "quiver": "quiver"}, true)
	set_at(YARD.x, YARD.y, YARD.z)
	arm("woodSword")
	if on("gaits"):
		for g: Array in GOES:
			set_at(YARD.x, YARD.y, YARD.z)
			main.hands.sneak_on = g[0] == "sneaks"
			main.hands.walk_on = g[0] == "walks"
			if (g[0] as String).begins_with("on guard"): Fight.guard(true)
			if g[1]: hold(g[1])
			hold("shift", g[2])
			ticks(50)
			_known = false
			var a := [Vector3.INF, -Vector3.INF, Vector3.INF, -Vector3.INF, 1e9, -1e9, 1e9, -1e9]
			var through := {}
			watch(90, func(t: Transform3D) -> void:
				var s := t.origin - bone(Body.SPINE2)
				var r := bone(Body.R_ARM + 2) - bone(Body.R_ARM)
				a[0] = (a[0] as Vector3).min(s)
				a[1] = (a[1] as Vector3).max(s)
				a[2] = (a[2] as Vector3).min(r)
				a[3] = (a[3] as Vector3).max(r)
				var n := t.basis.y      # its face; z is the forearm's way, turned about
				a[4] = minf(a[4], rad_to_deg(atan2(n.x, n.z)))
				a[5] = maxf(a[5], rad_to_deg(atan2(n.x, n.z)))
				var x := t.basis.z
				a[6] = minf(a[6], rad_to_deg(asin(clampf(x.y, -1, 1))))
				a[7] = maxf(a[7], rad_to_deg(asin(clampf(x.y, -1, 1))))
				for q: Array in [["his head", bone(Body.HEAD) + Vector3(0, 0.08, 0), 0.10], ["his left thigh", bone(Body.L_THIGH).lerp(bone(Body.L_THIGH + 1), 0.6), 0.075], ["his left knee", bone(Body.L_THIGH + 1), 0.06], ["his right knee", bone(Body.R_THIGH + 1), 0.06], ["his left shoulder", bone(Body.L_ARM), 0.05]]:
					var l := t.affine_inverse() * (q[1] as Vector3)
					if Vector2(l.x, l.z).length() < 0.42 and l.y > -float(q[2]): through[q[0]] = snappedf(maxf(through.get(q[0], 0.0), float(q[2]) + l.y), 0.01))
			var s: Vector3 = a[1] - a[0]
			var r: Vector3 = a[3] - a[2]
			say("%-15s the shield %.2f forth and back, %.2f up and down, %.2f aside; faces %.0f to %.0f, rolls %.0f; the right hand %.2f, %.2f, %.2f%s" % [g[0], s.z, s.y, s.x, a[4], a[5], a[7] - a[6], r.z, r.y, r.x, "; through it: %s" % through if through else ""])
			if main.args.has("pic"):
				for e: Array in [["back", PI, 2.8, 1.5], ["side", 1.57, 2.8, 1.2], ["front", 0.5, 2.8, 1.2]]:
					eye = e.slice(1)
					await strip("%s_%s" % [(g[0] as String).replace(" ", "_"), e[0]], 10, 4)
			Fight.guard(false)
			hold("shift", 0.0)
			if g[1]: hold(g[1], 0.0)
			main.hands.sneak_on = false
			main.hands.walk_on = false
			ticks(30)
	if on("ways"):
		set_at(YARD.x, YARD.y, YARD.z)
		_known = false
		worst = 0.0
		turned = 0.0
		hold("w")
		watch(40)
		said("sets off")
		hold("shift")
		watch(40)
		said("and sprints")
		main.view.yaw += PI
		watch(40)
		said("turns about")
		main.hands.jump = true
		watch(60)
		said("leaps and lands")
		hold("w", 0.0)
		hold("shift", 0.0)
		watch(40)
		said("stops")
		main.hero.want_dash = true
		watch(50)
		said("dodges")
		Fight.guard(true)
		watch(30)
		said("guards")
		Fight.guard(false)
		watch(40)
		said("lowers it")
		for i in 3:
			Fight.press(true)
			Fight.press(false)
			watch(30)
		said("three blows of the sword")
		watch(60)
		for it in ["stoneAxe", "stonePick"]:      # one hand's, at a tree as in a fight; the other keeps the shield (Robin, 2026-12-28)
			arm(it)
			_known = false
			ticks(40)
			var n := "chop" if it == "stoneAxe" else "mine"
			for i in 3:
				h.act(n, {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE[n]))
				var far := [9.0]
				watch(44, func(_t: Transform3D) -> void:
					far[0] = minf(far[0], (h.body.Ki * h.body.P[h.body.left.up + 2]).distance_to(h.fig.place("R").transform.origin)))
				want(h.sling.shield.u <= 0.0 and not h.slung, "%s: the shield stays on his arm (%.2f)" % [it, h.sling.shield.u])
				want(far[0] > 0.22, "and that hand never comes to the haft (%.2f m)" % far[0])
			said("%s, three blows" % it)
			watch(60)
		arm("woodSword")      # the hammer wants both
		ticks(40)
		_known = false
		for i in 3:
			h.act("overhead", {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE.knock))
			watch(26)
			if i: want(h.sling.shield.u >= 1.0 and h.in_hand.has("arm"), "he hammers: the shield is on his back, and the rules still know of it (%.2f)" % h.sling.shield.u)
		said("hammering, to his back")
		Fight.guard(true)
		watch(9)
		want(h.sling.shield.u <= 0.0, "nine sixtieths after he guards it is on his arm (%.2f)" % h.sling.shield.u)
		watch(20)
		said("home to his arm for the guard")
		Fight.guard(false)
		watch(20)
		h.act("overhead", {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE.knock))
		watch(int(Hero.WORK * 60.0) + 70)
		want(not h.slung and h.sling.shield.u <= 0.0, "%.1f seconds after the last blow it is on his arm again" % Hero.WORK)
		said("and home by itself")
		arm("woodSword")
		_known = false
		Play.S.torch_on = true
		if not Play.count("torch"): Play.give("torch", 1, true)
		Play.wear()
		watch(40)
		want(h.sling.shield.u >= 1.0, "a torch in his left hand: the shield on his back")
		said("the torch lit")
		Play.S.torch_on = false
		Play.wear()
		watch(40)
		want(h.sling.shield.u <= 0.0, "and home when it is out")
		said("the torch out")
	if on("work") and main.args.has("pic"):      # the pick and the hammer, from behind and from his left
		set_at(YARD.x, YARD.y, YARD.z)
		for g: Array in [["pick", "stonePick", "mine"], ["hammer", "woodSword", "knock"]]:
			for e: Array in [["back", PI - 0.5, 3.0, 1.5], ["left", 1.57, 3.0, 1.2]]:
				arm(g[1])
				if g[2] == "knock": h.give("R", "mallet")
				Fight.guard(true)      # it comes home first
				ticks(30)
				Fight.guard(false)
				ticks(30)
				eye = e.slice(1)
				h.act("overhead" if g[2] == "knock" else g[2], {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE[g[2]]))
				await strip("%s_%s" % [g[0], e[0]], 10, 4)
				ticks(60)
		arm("woodSword")
		for n: String in ["pickup", "interact"]:
			for e: Array in [["back", PI - 0.5, 3.0, 1.5], ["left", 1.57, 3.0, 1.2]]:
				ticks(60)
				eye = e.slice(1)
				h.act(n, {})
				await strip("%s_%s" % [n, e[0]], 10, 5)
	if on("snap"):      # right mouse pressed: how far the shield is from its place, each sixtieth; as he stands, before a foe, as he runs, off his back
		for g: String in ["stands", "foe", "runs", "back"]:
			set_at(YARD.x, YARD.y, YARD.z)
			arm("woodSword")
			if g == "runs": hold("w")
			ticks(60)
			for e: Array in [[], ["behind", PI - 0.45, 3.0, 1.5], ["left", 1.57, 3.0, 1.2]] if main.args.has("pic") else [[]]:
				if g == "foe": Fight.aware = 2.0
				if g == "back":
					h.act("overhead", {"blow": true, "k": 42.0, "kind": "axe", "end": false}.merged(Fight.STROKE.knock))
					ticks(30)
				ticks(20)
				if e:
					eye = e.slice(1)
					Fight.guard(true)
					await strip("snap_%s_%s" % [g, e[0]], 20, 1)
				else:
					var way: Array[Transform3D] = []
					Snd.heard.clear()
					var y: Array[float] = []
					Fight.guard(true)
					for i in 40:
						ticks(1)
						way.append(shield())
						y.append(rad_to_deg(asin(clampf(way[i].basis.y.y, -1, 1))))
					var home := way[39]
					want(Snd.heard.count("shieldup") == 1, "%s: it is heard once as it locks (%d)" % [g, Snd.heard.count("shieldup")])
					Fight.guard(false)
					ticks(30)
					Snd.heard.clear()
					Fight.guard(true)
					ticks(5)
					Fight.guard(false)
					ticks(30)
					want(not "shieldup" in Snd.heard, "%s: and not at all when he only taps the button" % g)
					say("%-7s cm from its place: %s" % [g, " ".join(way.slice(0, 24).map(func(t: Transform3D) -> String: return "%.0f" % (100.0 * t.origin.distance_to(home.origin))))])
					say("        its face up or down: %s" % " ".join(y.slice(0, 24).map(func(a: float) -> String: return "%.0f" % a)))
					want(way[9].origin.distance_to(home.origin) < 0.09, "%s: ten sixtieths after the button it is there" % g)
					want(way[22].origin.distance_to(home.origin) < 0.025 or g == "runs", "%s: and after twenty-three it is still" % g)
				Fight.guard(false)
				ticks(40)
			if g == "runs": hold("w", 0.0)
