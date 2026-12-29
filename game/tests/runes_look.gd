extends "res://tests/runes_test.gd"
## The runes that need more than the ring to be seen, one moment after another on a sheet:   W=1600 H=900 GODOT="--fixed-fps 60" sh tools/run.sh bot=runes_look out=C:/folder [only=goat,seal,landing,sight,tracker,archer,unfallen,hare,moves] [age=0]
## only=moves rune=whirl,rain,pin: any of the blows and shots in the ring

func _ready() -> void:
	if not Main.it.args.has("only"): Main.it.args.only = "goat,seal,landing,sight,tracker,archer,unfallen,hare"
	super()

func _bare(id: String, arms: Array, shield := true) -> void:
	await step(2)
	with(id, int(main.args.get("age", "0")), arms, shield)
	Play.S.arrows = 40
	Play.S.gear.quiver = "quiver"
	main.sky.hour = 11.0

## n moments, `gap` frames between; `wide`: of the picture's middle, in points.
func film(name_: String, n: int, gap: int, wide := 700, high := 700, up_ := 0) -> void:
	var sheet: Image
	for i in n:
		for q in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var m := get_viewport().get_texture().get_image()
		var c := Vector2i(m.get_width() / 2, m.get_height() / 2 - up_)
		m = m.get_region(Rect2i((c - Vector2i(wide, high) / 2).clamp(Vector2i.ZERO, m.get_size() - Vector2i(wide, high)), Vector2i(wide, high)))
		if sheet == null: sheet = Image.create_empty(wide * mini(n, 4), high * ceili(n / 4.0), false, m.get_format())
		sheet.blit_rect(m, Rect2i(0, 0, wide, high), Vector2i(i % 4 * wide, i / 4 * high))
		await step(gap)
	sheet.save_jpg("%s/look_%s.jpg" % [out, name_], 0.88)

func _goat() -> void:
	await _bare("goat", ["ironSword"])
	var at: Variant = _rock()
	print("the rock: ", at)
	main.hero.place(at.p, at.yaw)
	main.view.yaw = at.yaw + 0.7
	main.view.pitch = 0.05
	await step(20)
	main.hands.k.w = 0.0
	main.view.yaw = at.yaw
	main.hands.k.w = 1.0
	Fight.dash()
	await film("goat", 8, 8)
	main.hands.k.w = 0.0

func _seal() -> void:
	await _bare("seal", ["ironSword"])
	var w := _shore()
	main.hero.place(w, 0.0)
	main.view.yaw = _open(w)
	main.view.pitch = 0.12
	await step(60)
	Fight.dash()
	await film("seal", 8, 7)

## The way in which the water goes on.
func _open(p: Vector3) -> float:
	var best := 0.0
	var m := -1e9
	for i in 24:
		var a := i / 24.0 * TAU
		var k := 0.0
		for far: float in [5.0, 10.0, 15.0]:
			var c := Land.coast(p.x + sin(a) * far, p.z + cos(a) * far)
			k -= absf(c + 5.0)
		if k > m:
			m = k
			best = a
	return best

func _landing() -> void:
	await _bare("landing", ["ironSword"])
	var a := post("farmer", 1.8)
	more("farmer", 1.5, 1.0)
	await step(5)
	main.hero.p.y = Arena.at.y + 5.0
	main.hero.ground = false
	await step(30)
	await film("landing", 8, 4)
	want(a.alive, "he lands")

func _sight() -> void:
	await _bare("sight", ["ironSword"])
	Arena.clear()
	Arena.here = false
	await tp(0.0, 13.0, 0.0, 24.0)
	await step(180)
	await film("sight", 1, 1, 1400, 800)

func _tracker() -> void:
	await _bare("tracker", ["ironSword"])
	Arena.clear()
	Arena.here = false      # (in the ring there are no beasts to track)
	var d := Beasts.make("deer", 60.0, 90.0, {"once": true})
	await tp(60.0, 60.0, 60.0, 90.0)
	main.view.pitch = 0.45
	await step(60)
	var here_was: bool = RuneGifts._prints != null and RuneGifts._prints.visible
	want(here_was, "tracks lie before him (in the ring: %s)" % Arena.here)
	await film("tracker", 1, 1, 1400, 800)
	Beasts.gone(d)

func _archer() -> void:
	await _bare("archer", ["bow"], false)
	var a := post("farmer", 16.0)
	await step(5)
	_look_at(a)
	Fight.guard(true)
	await step(100)
	_look_at(a)
	await step(2)
	await film("archer", 1, 1, 1400, 800)
	Fight.guard(false)
	await _bare("archer", ["throwAxe"], false)
	a = post("farmer", 9.0)
	Fight.guard(true)
	await step(40)
	await film("archer2", 1, 1, 1400, 800)
	Fight.guard(false)

func _unfallen() -> void:
	await _bare("einherjar", ["ironSword"])
	var a := post("axeman", 1.6)
	more("farmer", 1.8, 0.6)
	await step(5)
	Play.S.hp = 2.0
	Fight.struck(60.0, a, {})
	await film("unfallen", 8, 5)

func _hare() -> void:
	await _bare("hare", ["ironSword"])
	post("farmer", 6.0)
	await step(5)
	main.hands.k.w = 1.0
	Fight.dash()
	await film("hare", 8, 7, 700, 700, 60)
	main.hands.k.w = 0.0

func _moves() -> void:
	for id: String in str(main.args.get("rune", "whirl,reaper,thor,rain,pin,homing")).split(","):
		var slot: String = Runes.DEF[id].slot
		var bow := slot == "shot" and id != "homing"
		await _bare(id, ["elmBow" if bow else "throwAxe" if slot == "shot" else "ironSword"], slot == "guard")
		var far := 9.0 if slot == "shot" else 6.0 if id in ["hook", "cast", "ram", "hawk"] else 1.8
		var a := post("farmer", far)
		more("farmer", 1.5, far + 0.4)
		more("farmer", -1.7, far + 1.2)
		await step(5)
		_look_at(a)
		main.view.pitch = 0.32
		if slot == "shot":
			Fight.guard(bow)
			await step(110 if bow else 2)
			_look_at(a)
			main.view.pitch += 0.02
			Fight.press(true)
			Fight.press(false)
			await step(22)
		elif slot == "heavy":
			Fight.press(true)
			await step(48)
			Fight.press(false)
			await step(4)
		else:
			Fight.guard(true)
			await step(12)
			Fight.press(true)
			Fight.press(false)
			await step(6)
		await film("move_" + id, 8, 5, 800, 700)
		Fight.guard(false)
		await step(60)

# ---------------------------------------------------------------- all of them on living men and beasts

## Every rune used on something that fights back (or on the wild itself), measured, and four moments of it on a sheet for each place:   only=all [slot=heavy,guard,dash,shot,hand,foot,eye,heart]
func _all() -> void:
	for slot: String in str(main.args.get("slot", ",".join(Runes.MOVES + Runes.GIFTS))).split(","):
		var rows: Array[Image] = []
		for id: String in Runes.of(slot):
			_row = null
			_at = 0
			await call("_on_" + (id if has_method("_on_" + id) else slot), id)
			rows.append(_row)
			_leave()
		var sheet := Image.create_empty(rows[0].get_width(), rows[0].get_height() * rows.size(), false, rows[0].get_format())
		for i in rows.size(): sheet.blit_rect(rows[i], Rect2i(Vector2i.ZERO, rows[i].get_size()), Vector2i(0, rows[0].get_height() * i))
		sheet.save_jpg("%s/all_%s.jpg" % [out, slot], 0.9)

var _row: Image
var _at := 0
## The whole picture, a quarter of it in each direction less, beside the last one.
func shows(after := 0) -> void:
	await step(after)
	for q in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var m := get_viewport().get_texture().get_image()
	m.resize(760, 760 * m.get_height() / m.get_width(), Image.INTERPOLATE_LANCZOS)
	if _row == null: _row = Image.create_empty(760 * 4, m.get_height(), false, m.get_format())
	if _at < 4: _row.blit_rect(m, Rect2i(Vector2i.ZERO, m.get_size()), Vector2i(_at * 760, 0))
	_at += 1

func _leave() -> void:
	for k: String in ["w", "shift"]: main.hands.k[k] = 0.0
	main.hands.sneak_on = false
	Fight.guard(false)
	Fight.press(false)
	Arena.clear()

## Somebody who means it, so far off and so far aside.
func foe(kind: String, far: float, side := 0.0) -> Foe:
	Arena.O.hard = "game"
	var b := Arena.put(kind, Arena.at.x - side, Arena.at.z - far)
	Arena.foes.append(b)
	return b

func hurt(l: Array) -> float: return l.reduce(func(a: float, b: Variant) -> float: return a + (b.most - maxf(0.0, b.hp) if is_instance_valid(b) else 0.0), 0.0)

func _begin(id: String, arms: Array, shield := true) -> void:
	await _bare(id, arms, shield)
	Arena.clear()
	Arena.here = true
	main.hero.place(Arena.at, PI)
	main.view.yaw = PI
	Play.S.hp = 100.0
	Play.S.st = 100.0
	Fight._slipped = 0.0

func _on_heavy(id: String) -> void:
	await _begin(id, ["ironSword"])
	var far := 5.5 if id == "hawk" else 3.4
	var l := [foe("axeman", far), foe("farmer", far + 0.6, 1.4), foe("spearman", far + 1.0, -1.5)]
	await step(2)
	_look_at(l[0])
	main.view.pitch = 0.3
	Fight.press(true)
	await step(46)
	Fight.press(false)
	for t: int in [8, 7, 9, 16]: await shows(t)
	await step(30)
	want(hurt(l) > 8.0 and Play.S.blood.heavy < 0.9, "%s bites living men: %.0f" % [Runes.called(id), hurt(l)])

func _on_guard(id: String) -> void:
	await _begin(id, ["ironSword"])
	var far := 6.5 if id in ["hook", "cast"] else 4.0
	var l := [foe("axeman", far), foe("farmer", far + 1.0, 1.6), foe("spearman", far + 1.6, -1.7)]
	await step(2)
	_look_at(l[0])
	main.view.pitch = 0.3
	var was: float = l[0].p.distance_to(main.hero.p)
	Fight.guard(true)
	await step(10)
	Fight.press(true)
	Fight.press(false)
	for t: int in [8, 8, 9, 16]: await shows(t)
	var near: float = l[0].p.distance_to(main.hero.p) if is_instance_valid(l[0]) else 0.0
	var fear: int = l.filter(func(b: Foe) -> bool: return b.marks.has("afraid")).size()
	match id:
		"hook": want(near < was - 2.5, "the Hook draws him in from %.1f to %.1f m" % [was, near])
		"cry": want(fear > 1, "the War-cry frightens %d of three" % fear)
		_: want(hurt(l) > 6.0, "%s bites living men: %.0f" % [Runes.called(id), hurt(l)])
	await step(60)

func _on_shot(id: String) -> void:
	var axe := id == "homing"
	await _begin(id, ["throwAxe" if axe else "elmBow"], axe)
	var l := [foe("axeman", 13.0), foe("farmer", 14.0, 1.8), foe("farmer", 14.4, -1.9)]
	for b: Foe in l: b.dummy = true      # they come when it is loosed, or no two trials would be the same
	await step(2)
	_look_at(l[0])
	if not axe: Fight.guard(true)
	await step(4 if axe else 110)
	_look_at(l[0])
	for b: Foe in l: b.dummy = false
	Fight.press(true)
	Fight.press(false)
	for t: int in [20, 12, 14, 24]: await shows(t)
	await step(40)
	want(hurt(l) > 6.0 and Play.S.blood.shot < 0.9, "%s bites living men: %.0f, he stands %.1f m from where he shot" % [Runes.called(id), hurt(l), main.hero.p.distance_to(Arena.at)])

func _on_dash(id: String) -> void:      # hare, shadow, raven; the others have their own place
	await _begin(id, ["ironSword"])
	var l := [foe("axeman", 5.0), foe("spearman", 6.0, 1.5)]
	await step(2)
	_look_at(l[0])
	main.view.pitch = 0.25
	main.hands.k.w = 1.0
	Fight.dash()
	var high := 0.0
	for t: int in [8, 12, 12, 14]:
		await shows(t)
		high = maxf(high, main.hero.p.y - Land.height(main.hero.p.x, main.hero.p.z))
	match id:
		"shadow": want(RuneMoves.unseen > 0.0 and l.all(func(b: Foe) -> bool: return b.st != "strike"), "the Shadow: gone from their eyes")
		_: want(high > (1.6 if id == "hare" else 2.5), "%s bears him %.1f m up" % [Runes.called(id), high])
	await step(120)

func _on_goat(id: String) -> void:
	await _begin(id, ["ironSword"])
	Arena.here = false
	var at: Dictionary = _rock()
	main.hero.place(at.p, at.yaw)
	main.view.yaw = at.yaw + 0.5
	main.view.pitch = 0.1
	await step(20)
	main.view.yaw = at.yaw
	main.hands.k.w = 1.0
	Fight.dash()
	for t: int in [8, 10, 12, 20]: await shows(t)
	want(main.hero.p.y > at.p.y + 3.0, "the Goat's foot: %.1f m up the mountain's side" % (main.hero.p.y - at.p.y))

func _on_seal(id: String) -> void:
	await _begin(id, ["ironSword"])
	Arena.here = false
	var w := _shore()
	main.hero.place(w, 0.0)
	main.view.yaw = _open(w)
	main.view.pitch = 0.16
	await step(60)
	var was: Vector3 = main.hero.p
	Fight.dash()
	for t: int in [6, 10]: await shows(t)
	await step(20)
	want(main.hero.p.distance_to(was) > 5.0, "the Seal's way in the sea: %.1f m" % main.hero.p.distance_to(was))
	Arena.here = true
	main.hero.place(Arena.at, PI)
	Play.S.blood.dash = 1.0
	var a := foe("axeman", 4.0)
	await step(20)
	_look_at(a)
	main.hands.k.w = 1.0
	Fight.dash()
	await shows(9)
	await shows(12)
	want(a.open > 0.0 or hurt([a]) > 0.0, "and on land it takes the legs from under a man")

func _on_hand(id: String) -> void:
	await _begin(id, ["ironSword"])
	Play.S.hp = 40.0
	var a := foe("farmer" if id == "bloodlust" else "axeman", 7.0 if id == "running" else 2.0)
	if id == "bloodlust": a.hp = 3.0
	if id == "tooth": a.hp = 400.0
	if id == "tooth": a.most = 400.0
	await step(2)
	_look_at(a)
	main.view.pitch = 0.25
	if id == "running":
		a.dummy = true
		main.hands.k.w = 1.0
		main.hands.k.shift = 1.0
		await step(44)
		a.dummy = false
	if id == "height":
		main.hands.jump = true
		await step(10)
	var n := 0
	var from: Vector3 = a.p
	while n < (5 if id == "tooth" else 1) and is_instance_valid(a) and not a.marks.has("bleeding"):
		n += 1
		Fight.press(true)
		Fight.press(false)
		if id != "tooth": await shows(12)
		else: await step(34)
	main.hands.k.w = 0.0
	main.hands.k.shift = 0.0
	for t: int in [8, 10, 18]: await shows(t)
	match id:
		"bloodlust": want(Fight.hp() > 43.0 and not a.alive, "the Raven-feeder: from 40 to %.0f as he falls" % Fight.hp())
		"running": want(a.p.distance_to(from) > 1.0 and hurt([a]) > 10.0, "the Running blade: %.0f, and thrown %.1f m" % [hurt([a]), a.p.distance_to(from)])
		"height": want(a.open > 0.2 or not a.alive, "the High hand: down he goes, %.0f" % hurt([a]))
		"tooth": want(n <= 4 and a.marks.has("bleeding"), "the Wolf's tooth: he bleeds at blow %d" % n)

func _on_catFoot(id: String) -> void:
	var near := {}
	for on_: bool in [false, true]:
		await _begin(id, ["ironSword"])
		if not on_: Play.S.bound = {}
		Arena.here = false
		var a := Beasts.make("deer", Arena.at.x, Arena.at.z - 16.0, {"once": true})
		a.yaw = PI
		main.hero.place(Arena.at, PI)
		main.view.yaw = PI
		main.view.pitch = 0.2
		main.hands.sneak_on = true
		main.hands.k.w = 1.0
		var least := 99.0
		for i in 4:
			for j in 60:
				await step(1)
				if is_instance_valid(a) and a.calm(): least = minf(least, a.p.distance_to(main.hero.p))
			if on_: await shows()
		near[on_] = least
		main.hands.k.w = 0.0
		Beasts.gone(a)
	want(near[true] < near[false] - 1.0, "the Cat's Hush: a deer lets him within %.1f m, without it %.1f" % [near[true], near[false]])

func _on_landing(id: String) -> void:
	await _begin(id, ["ironSword"])
	var l := [foe("axeman", 2.0), foe("farmer", 1.8, 1.4)]
	main.view.yaw = PI
	main.view.pitch = 0.3
	main.hero.p.y = Arena.at.y + 5.0
	main.hero.ground = false
	for t: int in [24, 18, 7, 14]: await shows(t)
	await step(20)
	want(hurt(l) > 8.0, "the Heavy landing: %.0f, they stand %.1f and %.1f m off" % [hurt(l), l[0].p.distance_to(main.hero.p), l[1].p.distance_to(main.hero.p)])

func _on_hunterStride(id: String) -> void:
	var got := {}
	for on_: bool in [false, true]:
		await _begin(id, ["ironSword"])
		if not on_: Play.S.bound = {}
		foe("wolf", 6.0)
		foe("wolf", 7.0, 2.0)
		await step(2)
		main.view.yaw = PI
		main.view.pitch = 0.25
		for i in 4:
			await step(75)
			if on_: await shows()
		got[on_] = Fight.hp()
	want(got[true] > 99.0 and got[false] < 99.0, "the Hunter's stride: two wolves leave him his health (%.0f), without it %.0f" % [got[true], got[false]])

func _on_ull(id: String) -> void:
	var went := {}
	for on_: bool in [false, true]:
		await _begin(id, ["ironSword"])
		if not on_: Play.S.bound = {}
		Arena.here = false
		var at: Dictionary = _slope()
		var down: Vector3 = at.p + Vector3(sin(at.yaw), 0, cos(at.yaw)) * 12.0      # from the top of it
		down.y = Land.height(down.x, down.z)
		main.hero.place(down, at.yaw + PI)
		main.view.yaw = at.yaw + PI
		main.view.pitch = 0.2
		await step(30)
		main.hands.k.w = 1.0
		for i in 4:
			await step(17)
			if on_: await shows()
		went[on_] = Vector2(main.hero.p.x - down.x, main.hero.p.z - down.z).length()
		main.hands.k.w = 0.0
	want(went[true] > went[false] * 1.08, "Ull's shoes, downhill: %.1f m against %.1f" % [went[true], went[false]])

## Open ground that rises steadily.
func _slope() -> Dictionary:
	for r in range(10, 260, 5):
		for i in 24:
			var p := Vector3(Ch1.LOOKOUT.x + sin(i / 24.0 * TAU) * r, 0, Ch1.LOOKOUT.y + cos(i / 24.0 * TAU) * r)
			p.y = Land.height(p.x, p.z)
			for j in 12:
				var u := Vector3(sin(j / 12.0 * TAU), 0, cos(j / 12.0 * TAU))
				var fine := true
				for k in range(1, 13):
					var q := p + u * k
					var g := (Land.height(q.x + u.x, q.z + u.z) - Land.height(q.x, q.z))
					if g < 0.22 or g > 0.5 or not Things.near(q.x, q.z).all(func(s: Array) -> bool: return Vector2(s[0] - q.x, s[1] - q.z).length() > s[2] + 0.6): fine = false
					if not fine: break
				if fine: return {"p": p, "yaw": j / 12.0 * TAU}
	return {"p": Arena.at, "yaw": 0.0}

func _on_sugar(id: String) -> void:
	await _begin(id, ["ironSword"])
	Arena.here = false
	var l: Array = Gather.by_id.values().filter(func(q: Variant) -> bool: return q.k == "berry")
	for g: Variant in l:
		await tp(g.x, g.z + 1.3, g.x, g.z)
		await step(6)
		if label() == "Pick the berries": break
	await shows()
	var was := Runes.quick()
	want(await use("Pick the berries"), "he picks a bush")
	for t: int in [10, 30, 30]: await shows(t)
	want(Runes.quick() > was * 1.08, "Berry-blood: his step from %.2f to %.2f" % [was, Runes.quick()])

func _on_tracker(id: String) -> void:
	await _begin(id, ["ironSword"])
	Arena.here = false
	var d := Beasts.make("deer", 60.0, 92.0, {"once": true})
	await tp(60.0, 60.0, 60.0, 90.0)
	main.view.pitch = 0.4
	await step(60)
	want(RuneGifts._prints != null and RuneGifts._prints.visible, "the Tracker: prints before him, and a deer %.0f m off at their end" % d.p.distance_to(main.hero.p))
	await shows()
	main.hands.k.w = 1.0
	for t: int in [60, 80, 80]: await shows(t)
	Beasts.gone(d)

func _on_archer(id: String) -> void:
	await _begin(id, ["elmBow"], false)
	var a := foe("farmer", 18.0)
	a.dummy = true
	await step(2)
	_look_at(a)
	Fight.guard(true)
	await shows(20)
	await shows(90)
	_look_at(a)
	await shows(2)
	Fight.press(true)
	Fight.press(false)
	await shows(30)
	want(hurt([a]) > 0.0, "the Archer's eye: where it says, there it strikes, %.0f" % hurt([a]))

func _on_keenEye(id: String) -> void:
	await _begin(id, ["ironSword"])
	foe("wolf", 14.0, 6.0)
	foe("boar", 18.0, -8.0)
	for i in 4: await shows(40)
	want(used("keenEye") > 0.0, "the Keen Eye shows them on the small map")

func _on_sight(id: String) -> void:
	await _begin(id, ["ironSword"])
	Arena.here = false
	await tp(0.0, 13.0, 0.0, 24.0)
	await step(20)
	await shows()
	for t: int in [70, 70]: await shows(t)
	want(RuneGifts._seen.has(main.smith.fig), "the Raven's sight: Arnor through the wall")
	main.hands.k.w = 1.0
	await shows(50)
	want(RuneGifts._sees < 0.2, "and no more as he walks: %.2f" % RuneGifts._sees)

func _on_bloodDebt(id: String) -> void:
	var got := {}
	for on_: bool in [false, true]:
		await _begin(id, ["ironSword"])
		if not on_: Play.S.bound = {}
		var a := foe("farmer", 1.7)
		a.dummy = true
		a.most = 500.0
		a.hp = 500.0
		await step(2)
		_look_at(a)
		Fight.struck(40.0, a, {})
		if on_: await shows(3)
		await step(24)
		for i in 3:
			a.open = 1.0      # what he deals one who stands open comes back to him
			Fight.press(true)
			Fight.press(false)
			await step(34)
			if on_: await shows()
		got[on_] = Fight.hp()
	want(got[true] > got[false] + 3.0, "the Blood-debt: struck for 40 he has %.0f after three blows, without it %.0f" % [got[true], got[false]])

func _on_grudge(id: String) -> void:
	await _begin(id, ["ironSword"])
	Play.S.lib = {"thor": 1, "hare": 1, "grudge": 1}
	Play.S.bound = {"heavy": "thor", "dash": "hare", "heart": "grudge"}
	Play.S.blood = {}
	Fight._slipped = 0.0
	foe("axeman", 2.2)
	await shows(4)
	for i in 3:
		for j in 400:
			await step(1)
			if RuneMoves.blood("heavy") > 0.09 * (i + 1): break
		await shows(2)
	want(RuneMoves.blood("heavy") > 0.09, "the Grudge: a real blow filled his moves to %.2f, he has %.0f left" % [RuneMoves.blood("heavy"), Fight.hp()])

func _on_stoneGuard(id: String) -> void:
	var got := {}
	for on_: bool in [false, true]:
		await _begin(id, ["ironSword"])
		if not on_: Play.S.bound = {}
		var a := foe("axeman", 2.2)
		await step(2)
		_look_at(a)
		main.view.pitch = 0.25
		Fight.guard(true)
		var n := 0
		var was := Fight.hp()
		for j in 1500:
			await step(1)
			Play.S.st = 100.0
			if Fight.hp() < was - 0.05:
				was = Fight.hp()
				n += 1
				if on_: await shows()
			if n >= 4: break
		got[on_] = (100.0 - was) / maxf(1.0, n)
	want(got[true] < got[false] * 0.8, "the Stone guard: %.1f through his shield a blow, without it %.1f" % [got[true], got[false]])

func _on_einherjar(id: String) -> void:
	await _begin(id, ["ironSword"])
	var l := [foe("axeman", 1.8), foe("farmer", 2.0, 1.4)]
	await step(2)
	_look_at(l[0])
	main.view.pitch = 0.3
	Play.S.hp = 3.0
	await shows()
	for j in 900:
		await step(1)
		if Play.S.hp > 10.0 or main.hero.down: break
	for t: int in [3, 12, 24]: await shows(t)
	want(not main.hero.down and Fight.hp() > 15.0, "the Unfallen: the axe should have felled him, he stands with %.0f" % Fight.hp())
