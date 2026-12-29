extends "res://tests/wrists.gd"
## What his empty left arm does while the right one strikes (Robin, 2026-12-29: "His left arm is just hanging dead when attacking. That also looks weird"): every one-handed blow, standing, out of a run and out of
## a leap, the throws, and the same with a torch in that hand. Of the hand: how high over his hips it is at the least, how far it goes about his chest, how near the axis of his trunk it comes, the angle in the
## elbow, and how far it goes in one sixtieth.
##   GODOT="--fixed-fps 60" T=170 W=480 H=270 sh tools/run.sh bot=free_hand most=160 out=C:/folder [with=ironSword,stoneAxe,cudgel,flintSpear] [torch=0,1] [ways=ready,run,sprint] [every=1]

var _was := Vector3.ZERO
var _lay := Vector3.ZERO
var _known := false

func now() -> Array:
	var B: Body = main.hero.body
	var a := B.P[Body.L_ARM]
	var e := B.P[Body.L_FORE]
	var w := B.P[Body.L_HAND]
	var chest := Transform3D(Basis((B.G[Body.SPINE2] * B.back[Body.SPINE2]).normalized()), B.P[Body.SPINE2])
	var h := w + (B.G[Body.L_HAND] * Vector3(0, 0.07, 0))
	var at_ := chest.affine_inverse() * h
	var n := (B.P[Body.NECK] - B.P[Body.HIPS]).normalized()
	var off := h - B.P[Body.HIPS]
	var step := minf(_was.distance_to(at_), _lay.distance_to(h)) if _known else 0.0      # one that rides with the chest goes far as he turns, one that is held still goes far as the chest sees it: neither is a jump
	_was = at_
	_lay = h
	_known = true
	return [off.y, at_, (off - n * off.dot(n)).length(), rad_to_deg((a - e).angle_to(w - e)), step]

## The next n sixtieths, or until the blow is over.
func follow(what: String, most := 80, torch := false) -> void:
	var o: Dictionary = main.hero.one
	var low := 9.0
	var near := 9.0
	var el := [180.0, 0.0]
	var box := AABB()
	var quick := [0.0, 0]
	var i := 0
	_known = false
	now()
	while i < most:
		ticks(1)
		i += 1
		var q := now()
		if main.args.has("every"): say("   %2d %s q %.2f  up %.2f  from the chest %s  from the axis %.2f  bent %.0f  step %.3f" % [i, o.get("name"), o.get("q", 0.0), q[0], q[1], q[2], q[3], q[4]])
		if not is_same(main.hero.one, o): break
		if i > 4:      # it has come up by then
			box = AABB(q[1], Vector3.ZERO) if box.size == Vector3.ZERO and i == 5 else box.expand(q[1])
			low = minf(low, q[0])
			el = [minf(el[0], q[3]), maxf(el[1], q[3])]
		near = minf(near, q[2])
		if q[4] > quick[0]: quick = [q[4], i]
	say("%-34s up %.2f  goes %.2f  from the axis %.2f  bent %3.0f to %3.0f  quickest %.3f @%d of %d" % [what, low, box.size.length(), near, el[0], el[1], quick[0], quick[1], i])
	want(low > -0.05, "%s: the hand does not hang (%.2f m over his hips at the least)" % [what, low])
	if i > 20: want(box.size.length() > (0.10 if torch else 0.16), "%s: and takes part (%.2f m about his chest)" % [what, box.size.length()])
	want(near > 0.15, "%s: and does not go into him (%.2f m from his axis)" % [what, near])
	want(el[1] < 150.0 and el[0] > 35.0, "%s: the elbow is bent (%.0f to %.0f degrees)" % [what, el[0], el[1]])
	want(quick[0] < 0.10, "%s: no jump (%.3f m in a sixtieth)" % [what, quick[0]])

func lit(on: bool) -> void:
	if on and not Play.count("torch"): Play.give("torch", 1, true)
	Play.S.torch_on = on
	Play.wear()
	ticks(20)

func strike() -> void:
	Fight.press(true)
	Fight.press(false)
	ticks(1)

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	Arena.O.wear = "leather"
	Arena.start()
	for t: String in str(main.args.get("torch", "0,1")).split(","):
		var fire := t == "1"
		for it: String in str(main.args.get("with", "ironSword,stoneAxe,cudgel,flintSpear")).split(","):
			var w := "%s%s" % [it, " + torch" if fire else ""]
			for g: String in str(main.args.get("ways", "ready,run,sprint")).split(","):
				if it == "flintSpear": break      # its thrust has both hands on the shaft
				arms(it, false)
				lit(fire)
				ready_(g)
				for i in 3:
					strike()
					var n: String = main.hero.one.get("name", "")
					if n == "": break
					follow("%s, %s, %s" % [w, g, n], 80, fire)
			if it != "flintSpear":
				ready_("ready")
				Fight.press(true)
				ticks(40)
				Fight.press(false)
				for i in 8: if main.hero.one.get("name", "") != "heavy": ticks(1)
				follow("%s, heavy" % w, 80, fire)
			ready_("ready")
			main.hands.jump = true
			ticks(5)
			strike()
			follow("%s, out of a leap: %s" % [w, main.hero.one.get("name", "?")], 80, fire)
			ticks(30)
	lit(false)
	for it: String in ["flintSpear", "throwAxe"]:
		arms(it, false)
		ready_("ready")
		Fight.guard(true)
		ticks(40)
		strike()
		if main.hero.one.has("throws"): follow("%s, thrown" % it)
		Fight.guard(false)
		ticks(40)
