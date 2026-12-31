extends Sheet
## His first step, his stop, his turning about at a run and his turning on the spot (src/footwork.gd), old over new: sheets of ten pictures from behind by the game's own eye and from the side, and how far a
## foot that stands goes over the ground meanwhile.
##   GODOT="--fixed-fps 60" T=200 W=900 H=1440 sh tools/run.sh bot=steps_look most=190 out=C:/folder [only=start_run,stop_run,...] [eyes=behind,side] [with=ironSword|daneAxe|torch|elmBow shield=1 load=wolf] [pic=0] [phases=4] [gap=2] [tag=_x]

const Footwork := preload("res://src/footwork.gd")
var YARD := Vector3(60.0, 4.0, -1.4)
## before: what he does until then; then: what the keys do; how many sixtieths between two pictures
const WAYS := {
	"start_run": ["stand", "run", 2], "start_sprint": ["stand", "sprint", 2], "start_walk": ["stand", "walk", 3], "start_back": ["stand", "back_run", 2], "start_aside": ["stand", "aside", 2],
	"steady_run": ["run", "run", 2], "steady_sprint": ["sprint", "sprint", 2],
	"stop_run": ["run", "stand", 2], "stop_sprint": ["sprint", "stand", 2], "stop_walk": ["walk", "stand", 3],
	"about_run": ["run", "back_run", 2], "about_sprint": ["sprint", "back_sprint", 2], "about_walk": ["walk", "back_walk", 3], "corner_run": ["run", "aside", 2],
	"taps": ["stand", "taps", 3], "to_and_fro": ["aside", "fro", 3], "strike": ["stand", "strike", 2], "leap": ["run", "leap", 2], "dodge": ["run", "dodge", 2],
	"spot_guard": ["guard", "spin", 2], "spot_half": ["guard", "spin_half", 3], "spot_slow": ["guard", "spin_slow", 5]}
const LOW := 0.012      ## so near the ground a foot is on it

func pace(g: String) -> void:
	for k in ["w", "s", "a", "d", "shift"]: hold(k, 0.0)
	main.hands.walk_on = g.ends_with("walk")
	Fight.guard(g == "guard" or g.begins_with("spin"))
	if g.ends_with("sprint"): hold("shift")
	if g.begins_with("back"): hold("s")
	elif g == "aside": hold("d")
	elif g in ["run", "walk", "sprint"]: hold("w")

func armed(it: String, shield := false) -> void:
	Play.S.gear.shield = "shield" if shield else null
	if it and not Play.count(it): Play.give(it, 1, true)
	Play.S.hand = Play.S.slots.find_custom(func(s: Variant) -> bool: return s != null and s.it == it) if it else -1
	Play.wear()
	ticks(40)

## Set there anew, as far into his stride as `phase` says.
func begin(w: Array, phase: float) -> void:
	pace("stand")
	seed(3)
	main.hero.gait = 0.0
	set_at(YARD.x, YARD.y, YARD.z)
	main.view.pitch = 0.16
	ticks(50)
	pace(w[0])
	ticks(30 if w[0] != "stand" else 10)
	var all := 40 if w[0] != "stand" else 10
	_stood_at = 0.0
	for i in all:
		ticks(1)
		_stood_at += _hips() / all
	if not w[0] in ["stand", "guard"]:
		for i in 90:
			if absf(wrapf(main.hero.gait - phase, -0.5, 0.5)) < 0.016: break
			ticks(1)

func each(w: Array, i: int) -> void:
	if i == 0: pace(w[1])
	match w[1]:
		"taps": hold("w", 1.0 if i % 14 < 5 else 0.0)      # the key touched for a twelfth of a second, over and over
		"fro":
			hold("d", 1.0 if i / 11 % 2 else 0.0)
			hold("a", 0.0 if i / 11 % 2 else 1.0)
		"strike", "leap", "dodge":      # he turns about, and four sixtieths later he does something else
			if i == 0: hold("w" if w[1] == "strike" else "s")
			if i == 4:
				if w[1] == "leap": main.hands.jump = true
				elif w[1] == "dodge": Fight.dash()
				else:
					Fight.press(true)
					Fight.press(false)
	var by: float = {"spin": deg_to_rad(150.0) / 12.0, "spin_half": deg_to_rad(70.0) / 10.0, "spin_slow": deg_to_rad(110.0) / 50.0}.get(w[1], 0.0)
	if by and i < {"spin": 12, "spin_half": 10, "spin_slow": 50}[w[1]]: main.view.yaw += by

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	if not main.args.has("grass"): for c in main.get_children(): if c is Small: c.visible = false      # his feet are to be seen
	var kit := {"tunic": null, "trousers": null, "shoes": null, "hood": null, "cloak": null, "quiver": null}
	kit.merge(Arena.WEAR[main.args.get("wear", "leather")], true)
	Play.S.gear.merge(kit, true)
	set_at(YARD.x, YARD.y, YARD.z)
	armed(main.args.get("with", ""), main.args.has("shield"))
	if main.args.has("load"):
		var b := Beasts.make(main.args.load, main.hero.p.x, main.hero.p.z - 1.0, {"once": true})
		b.hurt(9999.0, main.hero.p, 0.0, {})
		ticks(150)
		Fight.take_up(b)
		ticks(100)
	if main.args.has("ms"): return _cost()
	var pics := int(main.args.get("pic", "1")) > 0
	for n: String in WAYS:
		if not on(n): continue
		var w: Array = WAYS[n]
		var phases := int(main.args.get("phases", "4")) if not w[0] in ["stand", "guard"] else 1
		if not main.args.has("nofeet"): for old: bool in [true, false]:
			Footwork.off = old or main.args.has("both")      # (both=old: is what differs the steps' doing?)
			var slid := 0.0
			var worst := 0.0
			var most := 0.0
			var deep := [0.0, 0.0, 0.0, 0.0]
			at_bone = ""
			for ph in phases:
				if main.args.has("phase") and absf(ph / float(phases) - float(main.args.phase)) > 0.01: continue
				begin(w, ph / float(phases))
				at_phase = "%s %s %.2f" % [n, "old" if old else "new", ph / float(phases)]
				var q := _feet(w, int(main.args.get("for", "40" if w[1] == "stand" else "14")))
				slid += q[0] / phases
				worst = maxf(worst, q[0])
				most = maxf(most, q[1])
				deep[1] += _low[0] / phases
				if _low[0] > deep[0]: deep = [_low[0], deep[1], _low[1], _low[2]]
			say("%-13s %s: his hips come down %.0f cm at the most (%.0f in the middle) from where they are as he runs; then his legs reaching take %.0f and Footwork %.0f" % [n, "old" if old else "new", deep[0] * 100.0, deep[1] * 100.0, deep[2] * 100.0, deep[3] * 100.0])
			say("%-13s %s: feet on the ground slid %.0f cm in all (at the most %.0f), the quickest bone turned %.0f degrees in a sixtieth (%s)" % [n, "old" if old else "new", slid * 100.0, worst * 100.0, most, at_bone])
		if not pics: continue
		for e: String in String(main.args.get("eyes", "behind,side")).split(","):
			for ph in String(main.args.get("at", "0.25")).split(","):
				var sheet: Image
				for old: bool in [true, false]:
					Footwork.off = old or main.args.has("both")      # (both=old: is what differs the steps' doing?)
					begin(w, float(ph))
					await _film(w, e, 0 if old else 1, sheet)
					if sheet == null: sheet = _sheet
				sheet.save_png("%s/%s_%s%s%s.png" % [out, n, e, "" if ph == "0.25" else "_" + ph, main.args.get("tag", "")])
	Footwork.off = false
	pace("stand")

## ms=1: what he costs a frame, all of him, without and with, by turns, so that whatever else the computer does weighs on both alike.
func _cost() -> void:
	for n: String in ["steady_run", "to_and_fro"]:
		var took := {true: [], false: []}
		for turn in 24:
			var old := turn % 2 == 0
			Footwork.off = old
			begin(WAYS[n], 0.25)
			for i in 66:
				each(WAYS[n], i)
				var t := Time.get_ticks_usec()
				main.hero.tick(1.0 / 60.0)
				took[old].append(Time.get_ticks_usec() - t)
		for old: bool in [true, false]: took[old].sort()
		say("COST %-11s all of him, ms a frame: without %.3f, with %.3f (the middle one of %d); the slowest of a hundred %.3f and %.3f" % [n, took[true][took[true].size() / 2] / 1000.0, took[false][took[false].size() / 2] / 1000.0, took[true].size(),
			took[true][took[true].size() * 99 / 100] / 1000.0, took[false][took[false].size() * 99 / 100] / 1000.0])
	Footwork.off = false

var _sheet: Image
func _film(w: Array, e: String, row: int, sheet: Image) -> void:
	var way := YARD.z
	eye = null if e == "behind" else [-1.57, 3.6, 1.15, 0.92]
	lens = 42.0
	mark = func(): return [Vector3(main.hero.p.x, main.hero.p.y, main.hero.p.z), way]
	var gap := int(main.args.get("gap", w[2]))
	for i in 10:
		var m := await picture()
		var h := m.get_height()
		var z := Vector2i(roundi(h * 0.30), roundi(h * 0.42)) if e == "behind" else Vector2i(roundi(h * 0.60), roundi(h * 0.84))
		m = m.get_region(Rect2i(Vector2i((m.get_width() - z.x) / 2, roundi(h * 0.42) if e == "behind" else roundi(h * 0.09)), z))
		if e != "behind": m.resize(z.x / 2, z.y / 2, Image.INTERPOLATE_LANCZOS)
		var c := m.get_size()
		if sheet == null:
			sheet = Image.create_empty(c.x * 10, c.y * 2, false, m.get_format())
			_sheet = sheet
		sheet.blit_rect(m, Rect2i(Vector2i.ZERO, c), Vector2i(i * c.x, row * c.y))
		for j in gap:
			each(w, i * gap + j)
			ticks(1)
	eye = null
	main.free_eye = false

## How far his feet go over the ground while they are on it, and how much any bone turns in one sixtieth at the most.
const TOE := 0.02
func _place(b: int) -> Vector3:      # (a toe's place is reckoned anew: Body turns the foot after it has set it)
	var B: Body = main.hero.body
	if not b in [Body.L_TOE, Body.R_TOE]: return B.world(b)
	return B.Fp + B.Fq * ((B.P[b - 1] + B.G[b - 1] * B.offs[b]) * main.hero.fig.size)
func _pitch(q: Quaternion) -> float:
	var f := q * Vector3(0, 0, 1)
	var u := q * Vector3(0, 1, 0)
	return rad_to_deg(atan2(-f.y, u.y))
var at_bone := ""
var at_phase := ""
var _stood_at := 0.0             ## how high his hips are on the whole before it
var _low := [0.0, 0.0, 0.0]      ## how far his hips came down from the middle of their stride before it, and what of it his legs' reach and Footwork took just then
func _hips() -> float:
	var B: Body = main.hero.body
	return B.P[0].y * main.hero.fig.size
func _feet(w: Array, n: int) -> Array:
	var B: Body = main.hero.body
	_low = [-9.0, 0.0, 0.0]
	var slid := 0.0
	var most := 0.0
	# the ankle and the ball of each foot: it stands on the one or the other, and slides when neither keeps its place
	var J := [[Body.L_FOOT, Body.L_TOE], [Body.R_FOOT, Body.R_TOE]]
	var was := J.map(func(j: Array) -> Array: return j.map(func(b: int) -> Vector3: return _place(b)))
	var low := [9.0, 9.0]
	var q0: Array[Quaternion] = main.hero.fig.q.duplicate()
	var log_ := ""
	for i in n:
		each(w, i)
		ticks(1)
		if _stood_at - _hips() > _low[0]: _low = [_stood_at - _hips(), B.sunk, B.steps.sunk]
		log_ += "E %s %2d|" % [at_phase, i]
		for f in 2:
			var a: Array = J[f].map(func(b: int) -> Vector3: return _place(b))
			var u: float = minf(_up(a[0]) - Body.ANKLE, _up(a[1]) - TOE)
			var d := minf(Vector2(a[0].x - was[f][0].x, a[0].z - was[f][0].z).length(), Vector2(a[1].x - was[f][1].x, a[1].z - was[f][1].z).length())
			if u < LOW and low[f] < LOW: slid += d
			log_ += " %4.0f/%2.0f" % [d * 100.0, u * 100.0]
			if f: log_ += " " + " ".join([Body.L_SHIN, Body.L_FOOT, Body.L_TOE, Body.R_SHIN, Body.R_FOOT, Body.R_TOE].map(func(b: int) -> String: return "%3.0f" % rad_to_deg(q0[b].angle_to(main.hero.fig.q[b]))))
			if f and main.args.has("why"):
				for l in B.steps.legs: log_ += "  %d t%.2f h%.2f r%.2f c%.2f f%.2f heel%.0f" % [l.does, l.t, l.o.hold, l.o.rise, l.o.clear, l.o.flat, l.o.heel]
				log_ += " left%.2f down%.0f reach%.0f own%.0f dip%.0f" % [B.steps._left, (_stood_at - _hips()) * 100.0, B.sunk * 100.0, B.steps.sunk * 100.0, B.dip * 100.0]
			if f: log_ += "\n"
			was[f] = a
			low[f] = u
		for b in range(0, 22):
			var t := rad_to_deg(q0[b].angle_to(main.hero.fig.q[b]))
			if t > most:
				most = t
				at_bone = "%s, %d" % [main.hero.fig.S.bones[b], i]
		q0 = main.hero.fig.q.duplicate()
	if main.args.has("every"): print(log_)
	return [slid, most]

func _up(a: Vector3) -> float: return a.y - main.hero.floor_at(a.x, a.z)
