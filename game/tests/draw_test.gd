extends Sheet
## The bow drawn on the move is the bow drawn standing, whatever he wears and carries and whatever his feet do (Robin, 2026-12-29: "it should have the same animation as standing still, just leaning slightly";
## 2026-12-30: "he's now changing weird when moving and aiming, he should be pulling the same when moving"). Each piece is played twice, once with his feet still, and laid beside that frame by frame:
## chest, head and bow turned from where they were, both hands and elbows moved against his chest, and whether anything of him jumps from one sixtieth to the next.
## (Until 2026-12-30 only the plain man was measured, going evenly. With a shield on his back his hands sank a foot as soon as he took a step.)
##   LIGHT=1 T=170 GODOT="--fixed-fps 60 --headless" sh tools/run.sh bot=draw_test most=160 [only=ways,things,bows,ground,shot,leap,near] [set=plain] [of=w,strafes] [say=1: every piece, not only what is wrong] [every=1: every frame]
##   pictures: W=1200 H=1200 GODOT="--fixed-fps 60" sh tools/run.sh bot=draw_test only=look out=C:/folder [set=shield] [of=w,strafes] [leap=1]; only=game: with the game's own eye (W=3440 H=1440)

const YARD := Vector3(60.0, 4.0, -1.4)
const UP := 100                     ## frames until the bow is full
const LONG := 210                   ## and until the piece ends
const TURNED := 5.0                 ## so many degrees his chest, his head and the bow may be off: he leans a little
const MOVED := 0.045                ## and so many metres his hands and elbows, against his chest
const HIGHER := 0.075              ## he goes with his knees a little bent; so much may the bow go up or down for that
const LEAPS := 0.022                ## and so much further a hand may go in one sixtieth than it does as he stands
const LOW_LEAPS := 0.026            ## sneaking he comes down from higher in his first step (it was 45 mm)

## What he does with his feet: frame -> keys held (small letters; ^ Shift, x walk, c sneak). `from`: the frame from which the draw is looked at (he comes up into it out of a run in 0.4 s).
## Each has a twin that stands: the same with no letters.
var WAYS := {
	"w": func(i: int) -> String: return "w" if i >= UP else "",
	"s": func(i: int) -> String: return "s" if i >= UP else "",
	"a": func(i: int) -> String: return "a" if i >= UP else "",
	"d": func(i: int) -> String: return "d" if i >= UP else "",
	"wa": func(i: int) -> String: return "wa" if i >= UP else "",
	"wd": func(i: int) -> String: return "wd" if i >= UP else "",
	"sa": func(i: int) -> String: return "sa" if i >= UP else "",
	"sd": func(i: int) -> String: return "sd" if i >= UP else "",
	"drawn as he goes": func(_i: int) -> String: return "w",
	"drawn going back": func(_i: int) -> String: return "s",
	"drawn out of a sprint": func(_i: int) -> String: return "w^",
	"starts and stops": func(i: int) -> String: return "w" if i >= UP and (i - UP) / 14 % 2 == 0 else "",
	"strafes": func(i: int) -> String: return "" if i < UP else "a" if (i - UP) / 12 % 2 == 0 else "d",
	"forth and back": func(i: int) -> String: return "" if i < UP else "w" if (i - UP) / 12 % 2 == 0 else "s",
	"all round": func(i: int) -> String: return "" if i < UP else ["w", "wd", "d", "sd", "s", "sa", "a", "wa"][(i - UP) / 9 % 8],
	"turning the eye": func(i: int) -> String: return "w" if i >= UP else "",
	"walking": func(i: int) -> String: return "xw" if i >= UP else "x",
	"sneaking": func(i: int) -> String: return "cw" if i >= UP else "c"}

## What he has on him.
const THINGS := {
	"plain": {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "quiver": "quiver"},
	"shield": {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "quiver": "quiver", "shield": "shield"},
	"robin's": {"tunic": "tunic", "trousers": "trousers", "shoes": "shoes", "hood": "woolHood", "quiver": "quiver", "shield": "shield", "bags": ["beltPouch", "clothSack", "handleBag"], "has": ["flintAxe", "flintSword"]},
	"wolf": {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "shoes", "hood": "wolfHood", "cloak": "wolfCloak", "quiver": "quiver", "shield": "shield"},
	"bear": {"tunic": "wolfTunic", "trousers": "trousers", "shoes": "highBoots", "cloak": "bearCape", "quiver": "quiver"},
	"mail": {"tunic": "mailCoat", "trousers": "boundLegs", "shoes": "highBoots", "hood": "nasalHelm", "cloak": "woolCloak", "hands": "bracers", "quiver": "quiver", "shield": "paintShield", "has": ["ironSword", "ironAxe"]},
	"jarl": {"tunic": "jarlCoat", "trousers": "boundLegs", "shoes": "highBoots", "cloak": "jarlCloak", "hands": "furGloves", "quiver": "quiver", "shield": "ironShield"},
	"rags": {"quiver": "quiver"}}

var worst := {}
var place := YARD

func rot(i: int) -> Quaternion: return (main.hero.body.G[i] * main.hero.body.back[i]).normalized()

## He as he is held now: [chest, head, right hand, left hand, right elbow, left elbow (against his chest), the bow, right hand and left hand from where he stands, and in the world]
func held() -> Array:
	var B: Body = main.hero.body
	var c := rot(Body.SPINE2)
	var ci := c.inverse()
	var o := P(Body.SPINE2)
	return [c, rot(Body.HEAD), ci * (P(Body.R_HAND) - o), ci * (P(Body.L_HAND) - o), ci * (P(Body.R_FORE) - o), ci * (P(Body.L_FORE) - o), ci * B.left.lq, P(Body.R_HAND), P(Body.L_HAND), B.world(Body.R_HAND), B.world(Body.L_HAND)]

func P(i: int) -> Vector3: return main.hero.body.P[i]

func dressed(n: String) -> void:
	var g: Dictionary = THINGS[n]
	for k: String in ["tunic", "trousers", "shoes", "hood", "cloak", "hands", "quiver", "shield"]: Play.S.gear[k] = g.get(k)
	for i in 4: Play.S.bags[i] = null
	for it: String in g.get("has", []): if Data.items().ITEM.has(it) and not Play.count(it): Play.give(it, 1, true)
	if g.has("bags"):
		for i in g.bags.size():
			Play.S.bags[i] = g.bags[i]
			Play.S.slots.resize(Play.S.slots.size() + int(Satchels.ITEM[g.bags[i]].holds))

func armed(it: String) -> void:
	if not Play.count(it): Play.give(it, 1, true)
	Play.S.hand = Play.S.slots.find_custom(func(s: Variant) -> bool: return s != null and s.it == it)
	Play.S.arrows = 40
	Play.wear()
	ticks(30)

func keys(s: String) -> void:
	for c: String in "wasd": hold(c, 1.0 if c in s else 0.0)
	hold("shift", 1.0 if "^" in s else 0.0)
	main.hands.walk_on = "x" in s
	main.hands.sneak_on = "c" in s

## One piece played: every frame from the button on. turns: the eye goes round as he draws; uneven: pictures of any length, as on a real screen (the same ones for the twin); shot: he looses in this frame.
func played(way: Callable, o := {}) -> Array:
	keys("")
	Fight.guard(false)
	ticks(1)
	set_at(place.x, place.y, place.z)
	main.view.pitch = o.get("pitch", 0.0)
	main.hero.body.breath = 0.0
	main.hero.body.t = 0.0
	Play.S.arrows = 40
	Play.S.hp = 100.0
	for b: Foe in Beasts.list.duplicate(): if b.alive: Beasts.gone(b)      # nothing throws him down in the middle of it
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var early: String = way.call(0)
	keys(early)
	for i in 45 if early else 5: ticks(1)
	Fight.guard(true)
	var a := []
	for i in LONG:
		keys(way.call(i))
		if o.has("turns") and i >= UP: main.view.yaw += (1.0 if (i - UP) / 40 % 2 == 0 else -1.0) * 3.5 * S
		if i == o.get("leap", -1): main.hands.jump = true
		if i == o.get("shot", -1):
			Fight.press(true)
			Fight.press(false)
		if o.has("uneven"):
			var n := rng.randi_range(1, 5)
			for j in n: one(S / n)
		else: ticks(1)
		a.append(held())
		if main.args.has("every") and (not main.hero.ground or main.hero.swim or main.hero.stance == null or not main.hero.one.is_empty()): say("     %d: ground %s, swims %s, stance %s, does %s, down %s" % [i, main.hero.ground, main.hero.swim, main.hero.stance != null, main.hero.one.get("name", ""), main.hero.down])
		if o.has("each"): await o.each.call(i)
	keys("")
	Fight.guard(false)
	ticks(12)
	return a

func one(dt: float) -> void:
	main.step(dt)
	secs_played += dt

## A piece beside its twin: how far each part is off at the most, and what leaps.
func beside(what: String, way: Callable, o := {}) -> void:
	var still := await played(func(i: int) -> String: return "".join((way.call(i) as String).split("")).replace("w", "").replace("a", "").replace("s", "").replace("d", "").replace("^", ""), o)
	var goes := await played(way, o)
	var most := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var when := [0, 0, 0, 0, 0, 0, 0]
	var leap := 0.0
	var leapt := 0
	var high := 0.0
	for i in range(o.get("from", 26), LONG):
		var p: Array = still[i]
		var q: Array = goes[i]
		for j in 7:
			var d: float = rad_to_deg((p[j] as Quaternion).angle_to(q[j])) if p[j] is Quaternion else (p[j] as Vector3).distance_to(q[j])
			if d > most[j]:
				most[j] = d
				when[j] = i
		if i > o.get("from", 26) + 20 and absf(q[8].y - p[8].y) > absf(high): high = q[8].y - p[8].y
		for j in [7, 8]:
			var d := INF      # a leap is quick both from where he stands and in the world: as he sets off at his full pace in one frame his body comes a little after, and that is none
			for k: int in [j, j + 2]: d = minf(d, (q[k] as Vector3).distance_to(goes[i - 1][k]) - (p[k] as Vector3).distance_to(still[i - 1][k]))
			if d > leap:
				leap = d
				leapt = i
		if main.args.has("every"): say("  %3d chest %.1f head %.1f hands %.3f %.3f bow %.1f; the right hand %.3f %.3f %.3f from where he stands; %.0f mm in the world, %.0f from him" % [i, rad_to_deg((p[0] as Quaternion).angle_to(q[0])), rad_to_deg((p[1] as Quaternion).angle_to(q[1])), (p[2] as Vector3).distance_to(q[2]), (p[3] as Vector3).distance_to(q[3]), rad_to_deg((p[6] as Quaternion).angle_to(q[6])), q[7].x, q[7].y, q[7].z, (q[9] as Vector3).distance_to(goes[i - 1][9]) * 1000, (q[7] as Vector3).distance_to(goes[i - 1][7]) * 1000])
	var bad: bool = most[0] > TURNED or most[1] > TURNED or most[6] > TURNED or maxf(maxf(most[2], most[3]), maxf(most[4], most[5])) > MOVED or leap > float(o.get("leaps", LOW_LEAPS if what.ends_with("sneaking") else LEAPS)) or absf(high) > float(o.get("higher", HIGHER))
	var t := "%s: chest %.1f, head %.1f, bow %.1f degrees; hands %.0f and %.0f mm, elbows %.0f and %.0f; the bow %+.0f mm in height; a hand's biggest leap %.0f mm (frames %s, %d)" % [what, most[0], most[1], most[6], most[2] * 1000, most[3] * 1000, most[4] * 1000, most[5] * 1000, high * 1000, leap * 1000, when, leapt]
	if bad: say("!! not the same draw, " + t)
	elif main.args.has("say"): say("   ok: " + t)
	var k: String = what.get_slice(":", 0)
	if not worst.has(k): worst[k] = [0.0, 0.0, 0.0, 0]
	worst[k] = [maxf(worst[k][0], maxf(maxf(most[0], most[1]), most[6])), maxf(worst[k][1], maxf(maxf(most[2], most[3]), maxf(most[4], most[5]))), maxf(worst[k][2], leap), worst[k][3] + 1]
	await get_tree().process_frame

func play() -> void:
	main.hero.one = {}
	main.hero.fixed = null
	main.hud.visible = false
	var of: Array = String(main.args.get("only", "ways,things,bows,ground,shot,leap,near")).split(",")
	for n: String in of: await call("_" + n)
	for k: String in worst: say("%s, %d pieces: off by %.1f degrees and %.0f mm at the most, no leap over %.0f mm" % [k, worst[k][3], worst[k][0], worst[k][1] * 1000, worst[k][2] * 1000])

## Everything he does with his feet, plain and with his shield.
func _ways() -> void:
	for t: String in String(main.args.get("set", "plain,shield")).split(","):
		dressed(t)
		armed("bow")
		for n: String in WAYS:
			if main.args.has("of") and not n in String(main.args.of).split(","): continue
			await beside("%s: %s" % [t, n], WAYS[n], {"turns": true} if n == "turning the eye" else {})

## Everything he can have on him.
func _things() -> void:
	for t: String in THINGS:
		if t in ["plain", "shield"]: continue
		dressed(t)
		armed("bow")
		for n: String in ["w", "strafes", "drawn as he goes"]: await beside("%s: %s" % [t, n], WAYS[n])

## The other bows; up and down; and with pictures of any length.
func _bows() -> void:
	dressed("shield")
	for b: String in ["elmBow", "hornBow"]:
		armed(b)
		for n: String in ["d", "drawn as he goes"]: await beside("%s: %s" % [b, n], WAYS[n])
	armed("bow")
	for p: float in [-0.45, 0.45]: await beside("looking %s: forth" % ("up" if p < 0.0 else "down"), WAYS.w, {"pitch": p})
	for n: String in ["starts and stops", "strafes", "drawn as he goes"]: await beside("uneven pictures: " + n, WAYS[n], {"uneven": true})

## Up, down and along a slope; in the shallows.
func _ground() -> void:
	dressed("shield")
	armed("bow")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var isle: Land.Isle = Land.isles[0]
	var had := 0
	for tries in 40000:
		if had >= 3: break
		var x := rng.randf_range(isle.x0 + 5, isle.x0 + isle.W * isle.step - 5)
		var z := rng.randf_range(isle.z0 + 5, isle.z0 + isle.N * isle.step - 5)
		if Land.coast(x, z) < 6.0 or Land.height(x, z) < 2.0 or Land.fresh(x, z) != null: continue
		var g := Vector2(Land.height(x + 3, z) - Land.height(x - 3, z), Land.height(x, z + 3) - Land.height(x, z - 3)) / 6.0
		if g.length() < 0.25 or g.length() > 0.6 or Things.walls_near(x, z).size() > 0: continue
		if range(-10, 11).any(func(k: int) -> bool: return [g.normalized(), g.normalized().orthogonal()].any(func(u: Vector2) -> bool:
			var q := Vector2(x, z) + u * k * 0.5
			var e := Vector2(Land.height(q.x + 1, q.y) - Land.height(q.x - 1, q.y), Land.height(q.x, q.y + 1) - Land.height(q.x, q.y - 1)) / 2.0
			return e.distance_to(g) > 0.14 or Things.near(q.x, q.y).any(func(t: Array) -> bool: return Vector2(t[0] - q.x, t[1] - q.y).length() < float(t[2]) + 0.6))): continue
		had += 1
		for way: Array in [["up", 0.0], ["down", PI], ["across", PI / 2.0]]:
			place = Vector3(x, z, atan2(g.x, g.y) + way[1])
			if main.args.has("say"): say("at %.0f, %.0f, %.1f m over the sea" % [x, z, Land.height(x, z)])
			await beside("a slope of %.2f: %s" % [g.length(), way[0]], WAYS.w, {"higher": 0.12})      # (his hips go down to the lower foot as he stands there)
	for r in range(60, 260):      # the first shallows south of the yard
		var z := YARD.y + r
		if Sea.over(YARD.x, z, Land.height(YARD.x, z)) - Land.height(YARD.x, z) > 0.45:
			place = Vector3(YARD.x, z, PI / 2.0)
			await beside("the shallows: along", WAYS.w)
			break
	place = YARD

## He looses and draws again as he goes: the same as standing.
func _shot() -> void:
	for t: String in ["plain", "shield"]:
		dressed(t)
		armed("bow")
		for n: String in ["w", "d", "drawn as he goes", "sneaking"]: await beside("loosed: %s, %s" % [t, n], WAYS[n], {"shot": UP + 12})

## He leaps with the bow drawn: the arrow stays on its mark in the air too.
func _leap() -> void:
	dressed("shield")
	armed("bow")
	for n: String in ["w", "d", "drawn as he goes"]: await beside("in a leap: " + n, WAYS[n], {"leap": UP + 20, "higher": 0.12, "leaps": 0.06})      # (his knees give as he lands)

## By Arnor, and with a wolf before him: he looks along his arrow and at nobody.
func _near() -> void:
	dressed("shield")
	armed("bow")
	if main.smith:
		var s: Variant = main.smith
		place = Vector3(s.x + 2.0, s.z + 2.0, PI / 2.0)
		main.hero.look = null
		await played(func(_i: int) -> String: return "")
		Fight.guard(true)
		ticks(80)
		want(main.hero.look == null, "Arnor by him, he aims: he looks along his arrow")
		Fight.guard(false)
	place = YARD

# ---------------------------------------------------------------- pictures

const EYES := [["back", PI, 3.0, 1.5], ["right", -1.57, 3.0, 1.2], ["front", 0.4, 3.0, 1.2]]
## Sheets along time, each the standing one first: only=look [set=shield] [of=w,strafes]
func _look() -> void:
	cell = 380
	dressed(main.args.get("set", "shield"))
	armed(main.args.get("with", "bow"))
	for n: String in String(main.args.get("of", "w,strafes")).split(","):
		for e: Array in EYES:
			if main.args.has("eye") and not e[0] in String(main.args.eye).split(","): continue
			eye = e.slice(1)
			var sheet: Array = [Image.create_empty(cell * 9, cell, false, Image.FORMAT_RGB8)]
			var at := [0]
			var o := {"each": _frame.bind(sheet, at)}
			if n == "turning the eye": o.turns = true
			if main.args.has("leap"): o.leap = UP
			await played(WAYS[n], o)
			sheet[0].save_png("%s/draw_%s_%s_%s.png" % [out, main.args.get("set", "shield"), n.replace(" ", "_"), e[0]])
	eye = null
	main.free_eye = false

const SHOWN := [20, 60, 98, 106, 114, 122, 134, 150, 190]
func _frame(i: int, sheet: Array, at: Array) -> void:
	if not i in SHOWN: return
	var m := await picture()
	var s := mini(m.get_height(), m.get_width())
	m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
	m.convert(Image.FORMAT_RGB8)
	m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
	(sheet[0] as Image).blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(at[0] * cell, 0))
	at[0] += 1

## As he sees himself: the game's own eye, whole pictures.
func _game() -> void:
	dressed(main.args.get("set", "shield"))
	armed(main.args.get("with", "bow"))
	main.hud.visible = true
	eye = null
	for n: String in String(main.args.get("of", "w")).split(","):
		await played(WAYS[n], {"each": func(i: int) -> void: if i in [96, 130]: await snap("game_%s_%s_%d" % [main.args.get("set", "shield"), n.replace(" ", "_"), i])})
	main.hud.visible = false
