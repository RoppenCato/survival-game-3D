extends Sheet
## How far his wrists are bent against the forearm, and the forearm turned against the elbow, with every thing in his hand: at every gait and in every blow. A line with !! is more than a wrist does.
##   W=480 H=270 GODOT="--fixed-fps 60" sh tools/run.sh bot=wrists out=C:/folder [only=go,blows,wind] [with=woodSword,stoneAxe] [arm=shield,bare] [gaits=run,sprint] [all=1 every line] [pic=1 [eye=side,front,back] [cells=8]]
## bend: + to the palm, - to the back of the hand (a wrist: 60 to -60); side: + to the thumb, - to the little finger (25 to -40, the haft leans 20 forward by itself); roll: how the thumb stands to the
## plane of the elbow, + the palm turned up, - down (85 to -85; not counted when the arm is nearly straight, for then the shoulder turns it); strays: how far the thing points from where it was told to, because no wrist goes there.

const THINGS := ["woodSword", "stoneAxe", "stonePick", "cudgel", "flintSpear", "torch", "elmBow"]
const GAITS := ["stand", "walk", "run", "sprint", "sneak"]
const EYES := {"side": [-1.75, 1.75, 1.35, 1.10], "left": [1.75, 1.75, 1.35, 1.10], "front": [-0.45, 1.9, 1.45, 1.10], "back": [PI - 0.5, 2.1, 1.7, 1.10], "game": [PI - 0.05, 3.4, 2.2, 1.2], "head": [-0.5, 1.2, 1.75, 1.60], "head2": [-1.7, 1.2, 1.75, 1.60], "wside": [-1.75, 3.7, 1.35, 1.0], "wleft": [1.75, 3.7, 1.35, 1.0], "wfront": [-0.45, 3.8, 1.5, 1.0], "wback": [PI - 0.45, 3.8, 1.9, 1.0],
	"R1": ["R", -1.6, 0.05], "R2": ["R", -0.3, 0.25], "R3": ["R", -2.6, 0.35], "L1": ["L", 1.6, 0.05], "L2": ["L", 0.3, 0.25], "L3": ["L", -0.6, 0.30]}      # close to a hand
const MOST := {"bend": [62.0, -62.0], "side": [28.0, -46.0], "roll": [95.0, -95.0]}

## [bend, side, roll] of a hand: "R" or "L"
func wrist(s: String) -> Array:
	var B: Body = main.hero.body
	var A: Body.Hand = B.right if s == "R" else B.left
	var a := B.P[A.up]
	var e := B.P[A.up + 1]
	var w := B.P[A.up + 2]
	var n := (w - e).normalized()
	var g := (B.G[A.up + 2] * A.gq).normalized()
	var hx := (g * Vector3(0.94, 0.34, 0)).normalized()
	var hy := (g * Vector3(-0.34, 0.94, 0)).normalized()
	var hb := g * Vector3(0, 0, 1.0 if s == "R" else -1.0)
	var up := (a - e)
	up -= n * up.dot(n)
	var th := hy - n * hy.dot(n)
	var roll := NAN
	if up.length() > 0.16 and th.length() > 0.2: roll = rad_to_deg(up.normalized().signed_angle_to(th.normalized(), n)) * (1.0 if s == "R" else -1.0)
	return [rad_to_deg(asin(clampf(n.dot(hb), -1, 1))), rad_to_deg(atan2(-n.dot(hy), n.dot(hx))), roll, rad_to_deg(A.strays)]

class Span:
	var lo := [999.0, 999.0, 999.0]
	var hi := [-999.0, -999.0, -999.0]
	var when_ := [[0, 0], [0, 0], [0, 0]]
	var off := 0.0
	var off_at := 0
	func add(v: Array, i: int) -> void:
		if v[3] > off:
			off = v[3]
			off_at = i
		for k in 3:
			if is_nan(v[k]): continue
			if v[k] < lo[k]:
				lo[k] = v[k]
				when_[k][0] = i
			if v[k] > hi[k]:
				hi[k] = v[k]
				when_[k][1] = i
	func bad() -> bool:
		return hi[0] > MOST.bend[0] or lo[0] < MOST.bend[1] or hi[1] > MOST.side[0] or lo[1] < MOST.side[1] or hi[2] > MOST.roll[0] or lo[2] < MOST.roll[1]
	func words(at_ := false) -> String:
		var o := PackedStringArray()
		for k in 3: o.append("%s %4.0f%s to %4.0f%s" % [["bend", "side", "roll"][k], lo[k], " @%d" % when_[k][0] if at_ else "", hi[k], " @%d" % when_[k][1] if at_ else ""])
		return "  ".join(o) + ("  strays %.0f" % off + (" @%d" % off_at if at_ else "") if off > 4.0 else "")

func arms(thing: String, shield: bool) -> void:
	Arena.O.arms = [thing] if thing != "none" else []
	Arena.O.shield = shield
	Arena.gear()

func ready_(gait: String) -> void:
	var h: Hero = main.hero
	h.one = {}
	for k in ["w", "shift"]: hold(k, 0.0)
	main.hands.walk_on = false
	main.hands.sneak_on = false
	Arena.clear()
	Fight.let_go()
	Fight.rmb = false
	Fight.chain = 0
	Fight.chain_t = 0.0
	Play.S.st = 100.0
	set_at(Arena.at.x, Arena.at.z + (0.0 if gait == "stand" or gait == "ready" else 7.0), PI)
	Fight.aware = 3.0 if gait == "ready" else 0.0
	match gait:
		"walk": main.hands.walk_on = true
		"sprint": hold("shift")
		"sneak": main.hands.sneak_on = true
	if gait != "stand" and gait != "ready": hold("w")
	ticks(50)

func shots(name_: String, n: int, gap: int, each := Callable()) -> void:
	var h: Hero = main.hero
	mark = func(): return [Vector3(h.p.x, h.drawn, h.p.z), h.yaw]
	var eyes: PackedStringArray = str(main.args.get("eye", "side")).split(",")
	var sheet := Image.create_empty(cell * n, cell * eyes.size(), false, Image.FORMAT_RGB8)
	lens = 40.0
	for i in n:
		ticks(gap)
		if each.is_valid(): each.call()
		for r in eyes.size():
			eye = EYES[eyes[r]]
			if eye[0] is String:
				var B: Body = main.hero.body
				var at_: Vector3 = B.world(B.right.up + 2 if eye[0] == "R" else B.left.up + 2)
				mark = func(): return [at_, h.yaw]
				eye = [eye[1], 0.62, eye[2], 0.0]
			else: mark = func(): return [Vector3(h.p.x, h.drawn, h.p.z), h.yaw]
			var m := await picture()
			var s := m.get_height()
			m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
			m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
			m.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(i * cell, r * cell))
	eye = null
	main.free_eye = false
	sheet.save_png("%s/%s.png" % [out, name_])

func tell(what: String, r: Span, l: Span, at_ := false) -> void:
	var b := r.bad()
	var c := l.bad()
	if b or c or main.args.has("all"): say("%s %-30s R %s%s | L %s%s" % ["!" if b or c else " ", what, r.words(at_), " <<" if b else "", l.words(at_), " <<" if c else ""])

func gaits() -> void:
	for a: String in str(main.args.get("arm", "shield,bare")).split(","):
		for t: String in str(main.args.get("with", ",".join(THINGS))).split(","):
			arms(t, a == "shield")
			for g: String in str(main.args.get("gaits", ",".join(GAITS))).split(","):
				ready_(g)
				if main.args.has("pic"):
					await shots("go_%s_%s_%s" % [t, a, g], int(main.args.get("cells", "8")), 5)
					continue
				var r := Span.new()
				var l := Span.new()
				for i in 60:
					ticks(1)
					r.add(wrist("R"), i)
					l.add(wrist("L"), i)
				tell("%s %s %s" % [t, a, g], r, l)

const BLOWS := {"woodSword": ["cut1", "cut2", "last", "heavy"], "tuskDagger": ["cut1", "cut2", "last", "heavy"], "stoneAxe": ["club"], "stonePick": ["club"], "cudgel": ["club"], "flintSpear": ["stab", "stab2", "stabh", "heavy"], "torch": ["brand"], "none": ["fist", "fist2"]}

func begin(n: String) -> void:
	Fight.press(true)
	if n == "heavy" or n == "stabh":
		ticks(26)
		Fight.press(false)
		for i in 6:
			if main.hero.is_("full") or not main.hero.one.is_empty(): break
			ticks(1)
	else: Fight.press(false)

func blows() -> void:
	for a: String in str(main.args.get("arm", "shield,bare")).split(","):
		for t: String in str(main.args.get("with", ",".join(BLOWS.keys()))).split(","):
			arms(t, a == "shield")
			for g: String in str(main.args.get("gaits", "ready,run")).split(","):
				ready_(g)
				for c: String in BLOWS[t]:
					begin(c)
					var o: Dictionary = main.hero.one
					var T: float = o.get("dur", 0.4)
					var n := ceili(T * 60.0) + (10 if c == BLOWS[t][-1] else 0)
					if c in ["cut1", "cut2", "stab", "stab2", "fist"]: n = 17 if not o.has("lead") else ceili((T * o.hit + o.next - o.t) * 60.0) + 1      # until the next of the row may begin
					if main.args.has("pic"):
						await shots("blow_%s_%s_%s_%s" % [t, a, g, c], n / int(main.args.get("gap", "2")), int(main.args.get("gap", "2")))
						continue
					var r := Span.new()
					var l := Span.new()
					var all := PackedStringArray()
					for i in n:
						ticks(1)
						var q := wrist("R")
						var z := wrist("L")
						r.add(q, i)
						l.add(z, i)
						if main.args.has("frames"): all.append("%d:%.0f/%.0f/%.0f,%.0f/%.0f/%.0f" % [i, q[0], q[1], q[2], z[0], z[1], z[2]])
					tell("%s %s %s %s (%s, mark @%.0f)" % [t, a, g, c, o.get("name", "?"), T * o.get("hit", 0.3) * 60.0], r, l, true)
					if all: say("      " + " ".join(all))

func wind() -> void:
	for a: String in str(main.args.get("arm", "shield,bare")).split(","):
		for t: String in str(main.args.get("with", "woodSword,flintSpear")).split(","):
			arms(t, a == "shield")
			for g: String in str(main.args.get("gaits", "ready,run")).split(","):
				ready_(g)
				Fight.press(true)
				if main.args.has("pic"):
					await shots("wind_%s_%s_%s" % [t, a, g], 10, 3)
					Fight.press(false)
					continue
				var r := Span.new()
				var l := Span.new()
				for i in 40:
					ticks(1)
					r.add(wrist("R"), i)
					l.add(wrist("L"), i)
				tell("%s %s %s wind" % [t, a, g], r, l, true)
				Fight.press(false)
				ticks(40)

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	Arena.O.wear = "leather"
	Arena.start()
	Sky3.to(11.0)
	for q in main.get_children(): if q is Small: q.visible = false
	if on("go"): await gaits()
	if on("blows"): await blows()
	if on("wind"): await wind()
