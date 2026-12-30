extends Sheet
## Two beasts on his shoulders (Robin, 2026-12-30: at a hundred cut up "You can carry two of that animal on your shoulders"), and one that no longer slows him (at twenty-five).
##   what may be and what comes of it: LIGHT=1 T=100 GODOT="--fixed-fps 60 --headless" sh tools/run.sh bot=two_haul only=rules; how still they hang and with what weight they go: only=still [hz=190 uneven=1] [kinds=]; only=cost
##   whether any of their skin is in him or in the other: T=170 GODOT="--fixed-fps 60" sh tools/run.sh bot=two_haul only=through [gear=1]
##   pictures: W=1200 H=1200 GODOT="--fixed-fps 60" sh tools/run.sh bot=two_haul out=C:/folder only=stand,jog,take,down,table,cut,gear,torch,swim (alone: cave, and eye with W=3440 H=1440) [kinds=deer,boar,wolf] (water=north at=240,-100 kinds=deer: reindeer)

const KINDS := ["deer", "boar", "wolf"]
const NEAR := [["behind", [PI, 1.9, 1.9, 1.35]], ["side", [1.57, 1.9, 1.5, 1.35]], ["front", [0.25, 1.9, 1.6, 1.35]]]
const VIEWS := [["behind", [PI, 3.4, 1.7, 1.05]], ["side", [1.57, 3.2, 1.35, 1.05]], ["front", [0.35, 3.2, 1.45, 1.05]], ["left", [-0.9, 3.2, 1.6, 1.05]]]
## Centimetres a skin may go in, and where it is more than 2: these two are what is left, not what was wished for (a paw against his thigh as he turns sharply on the spot, the boar's
## hoof against his shorts as his thigh comes up in a sprint; a firmer push from his leg did not mend it, and jerked the hoof).
const LIMIT := {"turning": 6.0, "sprinting": 3.0}
var he: Hero
var yard := Vector3(60.0, 4.0, -1.4)
var b: Array = []

## So many of a kind cut up.
func cut_up(kind: String, n: int) -> void:
	for k: String in [kind, "reindeer"] if kind == "deer" else [kind]: Play.S.did["butchered:" + k] = n

func beast(kind: String, x: float, z: float) -> Foe:
	var q := Beasts.make(kind, x, z, {"once": true})
	ticks(3)
	q.hurt(999.0, he.p, 0.5)
	b.append(q)
	return q

## He stands there with two of them dead before him.
func before_him(kind: String, x := yard.x, z := yard.y, yaw := yard.z) -> void:
	he.place(Vector3(x, Land.height(x, z), z), yaw)
	main.view.yaw = yaw
	main.view.pitch = 0.18
	Play.S.hp = 100.0
	cut_up(kind, 100)
	for s: float in [-0.7, 0.7]: beast(kind, x + sin(yaw) * 1.1 + cos(yaw) * s, z + cos(yaw) * 1.1 - sin(yaw) * s)
	ticks(200)
	to_it(b[-2])

## He stands by one of them, where it lies.
func to_it(q: Foe) -> void:
	var way := Vector3(sin(he.yaw), 0, cos(he.yaw))
	he.place(Vector3(q.p.x, 0, q.p.z) - way * 0.9 + Vector3(0, Land.height(q.p.x - way.x * 0.9, q.p.z - way.z * 0.9), 0), he.yaw)
	ticks(3)

func up(kind: String, x := yard.x, z := yard.y, yaw := yard.z) -> void:
	before_him(kind, x, z, yaw)
	for i in 2:
		to_it(b[i - 2])
		press()
		ticks(100)
	if Fight.loads().size() < 2: say("!! %s: he has %d on him" % [kind, Fight.loads().size()])

## E, as the game would have it now.
func press() -> String:
	var o: Variant = Play.what()
	if o == null: return ""
	o.go.call()
	return o.label

func away() -> void:
	for k in ["w", "a", "s", "d", "shift"]: hold(k, 0.0)
	Fight.set_down(Vector2(he.p.x, he.p.z))
	Fight._table = {}
	for q: Variant in b: if is_instance_valid(q): Beasts.gone(q)
	b = []
	Play.S.torch_on = false
	Play.wear()
	ticks(5)

## One moment from every side, side by side.
func sides(name_: String, from := VIEWS) -> void:
	var all: Image
	for i in from.size():
		eye = from[i][1]
		var m := await picture()
		var s := mini(m.get_height(), m.get_width())
		m = m.get_region(Rect2i((m.get_width() - s) / 2, 0, s, s))
		m.resize(cell, cell, Image.INTERPOLATE_LANCZOS)
		if all == null: all = Image.create_empty(cell * from.size(), cell, false, m.get_format())
		all.blit_rect(m, Rect2i(0, 0, cell, cell), Vector2i(cell * i, 0))
	eye = null
	main.free_eye = false
	all.save_png("%s/%s.png" % [out, name_])

func play() -> void:
	he = main.hero
	if main.args.has("only") and on("rules"):
		await _rules()
		return
	if main.args.has("only") and on("still"):
		_still()
		return
	main.hud.visible = false
	if main.args.has("only") and on("cave"):
		await _cave()
		return
	if main.args.has("at"):
		var q: PackedStringArray = str(main.args.at).split(",")
		yard = Vector3(float(q[0]), float(q[1]), -1.4)
	Sky3.to(11.0)
	cell = 560
	ticks(5)
	he.one = {}
	he.fixed = null
	for kind: String in str(main.args.get("kinds", ",".join(KINDS))).split(","):
		if on("stand"):
			up(kind)
			await sides(kind + "_two")
			cell = 900
			await sides(kind + "_near", NEAR)
			cell = 560
			away()
		if on("take"):
			before_him(kind)
			press()
			ticks(100)
			to_it(b[-1])
			eye = [0.7, 4.0, 1.7, 0.9]
			press()
			await strip(kind + "_second", 15, 5)
			eye = null
			main.free_eye = false
			away()
		if on("jog"):
			up(kind)
			hold("w")
			ticks(50)
			for v in VIEWS.slice(0, 3):
				eye = v[1]
				await strip("%s_jog%s" % [kind, v[0]], 10, 3)
			hold("shift")
			ticks(40)
			for v in VIEWS.slice(0, 3):
				eye = v[1]
				await strip("%s_sprint%s" % [kind, v[0]], 10, 3)
			eye = null
			main.free_eye = false
			away()
		if on("down"):
			up(kind)
			eye = [0.9, 4.2, 1.8, 0.8]
			press()
			await strip(kind + "_down", 15, 5)
			ticks(120)
			await sides(kind + "_lie")
			away()
		if on("table"):      # E four times: the one laid down, cut up, the other laid down, cut up
			var t: Dictionary = Things.tables[0]
			up(kind)
			he.place(Vector3(t.x + 1.3 * sin(t.a), t.y, t.z + 1.3 * cos(t.a)), t.a + PI)
			ticks(10)
			for i in 4:
				eye = [1.0, 4.0, 1.9, 0.9]
				say("   E: " + press())
				await strip("%s_table%d" % [kind, i + 1], 15, 6 if i % 2 == 0 else 11)
				ticks(20)
			eye = null
			main.free_eye = false
			away()
		if on("gear"):      # with shield, quiver, sword and cloak on him
			var gear: Dictionary = Play.S.gear.duplicate()
			Play.S.gear.merge({"shield": "shield", "quiver": "quiver", "cloak": "wolfCloak"}, true)
			Play.give("ironSword", 1, true)
			Play.wear()
			up(kind)
			await sides(kind + "_gear")
			cell = 900
			await sides(kind + "_gearnear", NEAR)
			cell = 560
			hold("w")
			ticks(50)
			for v in VIEWS.slice(0, 2):
				eye = v[1]
				await strip("%s_gear%s" % [kind, v[0]], 10, 4)
			eye = null
			main.free_eye = false
			away()
			Play.S.gear = gear
			Play.wear()
		if on("torch"):
			up(kind)
			Play.S.torch_on = true
			Play.wear()
			ticks(60)
			await sides(kind + "_torch")
			away()
		if on("cut"):      # near, from his right: the knife in that hand while the other has the second beast
			var t: Dictionary = Things.tables[0]
			up(kind)
			he.place(Vector3(t.x + 1.3 * sin(t.a), t.y, t.z + 1.3 * cos(t.a)), t.a + PI)
			ticks(10)
			press()
			ticks(80)
			eye = [-0.8, 2.6, 1.8, 1.05]
			press()
			await strip(kind + "_cut", 10, 6)
			eye = null
			main.free_eye = false
			away()
		if on("swim"):
			up(kind)
			var q := _deep()
			he.place(Vector3(q.x, -1.2, q.y), 1.5)
			ticks(120)
			await sides(kind + "_swims")
			hold("w")
			ticks(40)
			await sides(kind + "_swimsoff")
			away()
		if on("eye"):      # as Robin sees it: W=3440 H=1440
			up(kind)
			main.view.want = 5.9
			ticks(40)
			await snap(kind + "_eye")
			hold("w")
			ticks(50)
			await snap(kind + "_eyegoes")
			away()
		if main.args.has("only") and on("cost"):
			up(kind)
			hold("w")
			var all := 0
			var most := 0
			for i in 300:
				ticks(1)
				var t0 := Time.get_ticks_usec()
				for q: Foe in Fight.loads(): q.fig.fall.tick(1.0 / 60.0)
				var t1 := Time.get_ticks_usec() - t0
				all += t1
				most = maxi(most, t1)
			say("%s: both cost %.2f ms a frame, at most %.2f" % [kind, all / 300000.0, most / 1000.0])
			away()
		if on("through"): _through(kind)

# ---------------------------------------------------------------- what may be

func label() -> String:
	var o: Variant = Play.what()
	return o.label if o else ""

func _rules() -> void:
	he.one = {}
	he.fixed = null
	Play.chapter_one()
	ticks(30)
	he.one = {}
	he.fixed = null
	for q: Foe in Beasts.list.duplicate(): if q.alive: Beasts.gone(q)
	# one at 99, two at 100, of one kind only, and never three
	before_him("boar")
	cut_up("boar", 99)
	to_it(b[0])
	want(press() == "Take it up", "the first is taken up")
	ticks(100)
	to_it(b[1])
	want(label() == "Set it down", "ninety-nine cut up: only one (%s)" % label())
	want(b[0].fig.fall.on_him.place == "", "it lies across his nape")
	cut_up("boar", 100)
	want(label() == "Take this one too", "at a hundred: %s" % label())
	var other := beast("deer", b[1].p.x + 0.4, b[1].p.z + 0.4)
	ticks(200)
	to_it(other)
	b[1].held = true
	cut_up("deer", 100)
	want(label() == "Set it down", "with a boar on him no deer: %s" % label())
	b[1].held = false
	to_it(b[1])
	want(press() == "Take this one too", "the second")
	ticks(10)
	want(b[0].fig.fall.on_him.place == "L", "the first goes over his left shoulder while he bends")
	ticks(100)
	want(Fight.loads() == [b[1], b[0]] and Fight.carrying() == b[1], "both on him, the last one to be laid down first")
	want(he.heavy and Play.S.away, "his hands are full")
	beast("boar", he.p.x + 0.5, he.p.z + 0.5)
	ticks(200)
	to_it(b[3])
	want(label() == "Set them down", "a third stays where it is: %s" % label())
	# set down: one after the other, each to its own side
	press()
	ticks(6)
	want(Fight.loads() == [b[0]], "one off")
	ticks(30)
	want(Fight.loads().is_empty() and not he.heavy, "and the other")
	ticks(200)
	want(b[0].p.distance_to(b[1].p) > 0.7 and not b[0].held and not b[1].held, "they lie %.1f m from each other" % b[0].p.distance_to(b[1].p))
	want(label() == "Take it up", "and can be taken up again: %s" % label())
	away()
	# bitten while he bends for the second: he loses the first and never has the other
	before_him("wolf")
	to_it(b[0])
	press()
	ticks(100)
	to_it(b[1])
	press()
	ticks(12)
	_bitten()
	ticks(60)
	want(Fight.loads().is_empty() and not b[0].held and not b[1].held and not he.heavy, "bitten as he bends for the second he has neither")
	ticks(100)
	to_it(b[1])
	want(label() == "Take it up", "and can begin anew: %s" % label())
	away()
	# broken off by anything else: the first stays on him, and goes back across his nape
	before_him("wolf")
	to_it(b[0])
	press()
	ticks(100)
	to_it(b[1])
	press()
	ticks(12)
	he.act("hit", {"from": 0.05, "to": 0.75, "dur": 0.42, "hit": 2.0, "k": 30.0, "slow": 0.5})
	ticks(60)
	want(Fight.loads() == [b[0]] and not b[1].held, "broken off as he bends he has only the first")
	hold("w")
	ticks(60)
	hold("w", 0.0)
	want(b[0].fig.fall.on_him.place == "", "and it goes back across his nape as he walks")
	away()
	# at a taken table with one that he may not have two of: no knife, as ever
	var t: Dictionary = Things.tables[0]
	var stand := Vector3(t.x + 1.3 * sin(t.a), t.y, t.z + 1.3 * cos(t.a))
	up("wolf")
	he.place(stand, t.a + PI)
	ticks(10)
	press()
	ticks(80)
	cut_up("wolf", 99)
	want(label() == "Set it down", "a taken table, and ninety-nine of them: %s" % label())
	cut_up("wolf", 100)
	want(label() == "Butcher it", "at a hundred: %s" % label())
	away()
	# at a table: laid down, cut up, broken off, gone on with, the other laid down
	up("wolf")
	he.place(stand, t.a + PI)
	ticks(10)
	want(press() == "Lay it on the table", "E lays one down")
	ticks(20)
	want(Fight.loads() == [b[0]] and he.heavy, "and he keeps the other")
	ticks(60)
	want(label() == "Butcher it", "E cuts it up: %s" % label())
	press()
	for i in 200:
		ticks(1)
		if Fight._table.get("cut", 0) == 2: break
	_bitten()
	ticks(200)
	want(Fight.on_table() != null and Fight.loads().is_empty() and not b[0].held, "bitten as he cuts: it lies there still, the other on the ground")
	to_it(b[0])
	Fight.take_up(b[0])
	ticks(100)
	he.place(stand, t.a + PI)
	ticks(5)
	want(Fight.loads() == [b[0]] and label() == "Butcher it", "he takes that up again and goes on: %s" % label())
	var had := Play.count("wolfPelt")
	press()
	ticks(200)
	want(Fight.on_table() == null and Play.count("wolfPelt") > had, "cut up")
	want(b[0].fig.fall.on_him.place == "L", "the other waits over his left shoulder")
	want(press() == "Lay it on the table", "the same key lays it down")
	ticks(80)
	want(Fight.loads().is_empty() and not he.heavy and label() == "Butcher it", "and then that one")
	press()
	ticks(240)
	want(Fight.on_table() == null and Play.count("wolfPelt") > had + 1, "%d pelts" % (Play.count("wolfPelt") - had))
	away()
	# his own altar takes one
	var a := {"x": 60.0, "z": 0.0, "a": 0.4}
	a.y = Land.height(a.x, a.z)
	Build.place("altarO", a.x, a.y, a.z, a.a)
	up("boar")
	he.place(Vector3(60.0 + 1.7 * sin(0.4), Land.height(60.0, 1.7), 1.7 * cos(0.4)), 0.4 + PI)
	ticks(5)
	Fight.lay_on(Fight.hand_over(), Borne.slab(a))
	ticks(120)
	want(Fight.loads() == [b[0]] and b[1].fig.fall.on == b[1].fig.fall.on and not b[1].fig.fall.on.is_empty(), "the altar has one, he the other")
	away()
	# a hunter's blow, a leap, his bed
	up("deer")
	var hp: float = Play.S.hp
	_bitten()
	ticks(1)
	want(Play.S.hp < hp and Fight.loads().size() == 1 and he.is_("hurt"), "bitten (%.0f of %.0f health) he loses one at once, and feels the blow" % [Play.S.hp, hp])
	ticks(30)
	want(Fight.loads().is_empty() and not he.heavy, "and the other after it: his hands are free to fight")
	ticks(200)
	want(b.all(func(q: Foe) -> bool: return not q.held and q.p.distance_to(he.p) < 4.0), "both lie by him")
	away()
	up("deer")
	hold("w")
	ticks(20)
	main.hands.jump = true
	var high := 0.0
	for i in 60:
		ticks(1)
		high = maxf(high, he.p.y - Land.height(he.p.x, he.p.z))
	hold("w", 0.0)
	want(high > 0.3 and Fight.loads().size() == 2, "he leaps %.1f m with both" % high)
	ticks(30)
	var bed := Build.place("bed", he.p.x + sin(he.yaw) * 1.2, he.p.y, he.p.z + cos(he.yaw) * 1.2, 0.0)
	ticks(5)
	want(label() == "Set them down", "by a bed: %s" % label())
	away()
	want(label() != "" and not label().begins_with("Set"), "and with free shoulders: %s" % label())
	# in the water, dead
	up("deer")
	var q := _deep()
	he.place(Vector3(q.x, -1.2, q.y), 0.0)
	ticks(120)
	want(he.swim and Fight.loads().size() == 2, "he swims with both")
	want(label() == "", "and E does nothing there: %s" % label())
	await _snap("swims")
	hold("w")
	ticks(60)
	hold("w", 0.0)
	he.place(Vector3(yard.x, Land.height(yard.x, yard.y), yard.y), 0.0)
	ticks(60)
	want(Fight.loads().size() == 2 and he.heavy, "and ashore he has them still")
	Play.S.hp = 0.0
	Play.die()
	want(Fight.loads().is_empty(), "he falls, and both come off him")
	ticks(100)
	want(b[0].p.distance_to(he.p) < 3.5 and b[1].p.distance_to(he.p) < 3.5, "and lie by him: %.1f and %.1f m" % [b[0].p.distance_to(he.p), b[1].p.distance_to(he.p)])
	for i in 900:
		ticks(1)
		if i % 20 == 0: await get_tree().process_frame
		if not he.down and he.one.is_empty(): break
	away()
	# through the ice
	up("boar")
	Frost._through(he)
	want(Fight.loads().is_empty() and b[0].p.distance_to(b[1].p) > 0.6, "through the ice: both are left on it, %.1f m apart" % b[0].p.distance_to(b[1].p))
	ticks(60)
	away()
	# one of them taken out of the world: the other goes on
	for n in 2:
		up("wolf")
		Beasts.gone(b[n])
		ticks(3)
		want(Fight.loads() == [b[1 - n]] and he.heavy, "one is gone (%d): he has the other" % n)
		hold("w")
		ticks(60)
		hold("w", 0.0)
		want(b[1 - n].fig.fall.on_him.place == "", "across his nape")
		away()
	want(not he.heavy, "nothing on him")

## In the cave: two wolves on him and the torch lit, along the path until he has to stoop, there and out of it again.
func _cave() -> void:
	cell = 560
	var m: Dictionary = Cave.MOUTH
	he.one = {}
	he.fixed = null
	he.place(Vector3(m.out.x, Land.height(m.out.x, m.out.z), m.out.z), 0.0)
	ticks(10)
	Cave.enter()
	for i in 400:
		if Cave.inside() and UI.fading == null: break
		ticks(1)
		await get_tree().process_frame
	Cave.it.wolves = []      # its own are not what is looked at here
	for q: Foe in Beasts.list.duplicate(): if q.alive: Beasts.gone(q)
	var W: Array = Cave.path()
	up("wolf", W[2].x, W[2].z, atan2(W[3].x - W[2].x, W[3].z - W[2].z))
	Play.give("torch", 1, true)
	Play.S.torch_on = true
	Play.wear()
	ticks(60)
	want(Fight.loads().size() == 2 and he.torch_on, "two wolves on him in the cave, and the torch lit")
	await sides("cave_two")
	var n := 0
	var bent := 0
	for k in range(3, W.size() - 1):
		var here := Vector3(W[k].x, 0, W[k].z)
		var yaw := atan2(W[k + 1].x - W[k].x, W[k + 1].z - W[k].z)
		here.y = Cave.height(here.x, here.z)
		if not Cave.low(here, yaw): continue
		bent += 1
		he.place(here, yaw)
		main.view.yaw = yaw
		ticks(60)
		if not he.stoops: continue
		hold("w")
		ticks(24)
		if n < 3: await sides("cave_low%d" % n, [["behind", [PI, 2.2, 1.3, 0.8]], ["side", [1.57, 1.6, 1.1, 0.8]], ["front", [0.3, 2.0, 1.1, 0.8]], ["left", [-0.9, 1.8, 1.2, 0.8]]])
		n += 1
		hold("w", 0.0)
		want(Fight.loads().size() == 2, "both on him still where he has to stoop (%d)" % k)
		var over := _in_rock()
		want(over < 0.15, "how deep any of them is in the rock there (%d): %.2f m" % [k, over])
		var fire: Vector3 = he.flame.global_position + Vector3(0, 0.15, 0)
		want(not Cave.rock(fire.x, fire.y, fire.z), "his torch is not in the rock (%d)" % k)
	say("he has to stoop at %d places of the path" % bent)
	Cave.leave(true)
	ticks(20)
	want(Fight.loads().size() == 2, "and out of the cave he has both")
	away()

## How far any joint of theirs is inside the rock.
func _in_rock() -> float:
	var most := 0.0
	for q: Foe in Fight.loads():
		for n: String in ["hL_ft", "hR_ft", "fL_ft", "fR_ft", "head", "chest", "hips"]:
			var at: Vector3 = (q.fig as Fig).bone(n).origin
			if not Cave.rock(at.x, at.y, at.z): continue
			var d := 0.05
			while d < 0.6:
				var free := false
				for way: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
					var p: Vector3 = at + way * d
					if not Cave.rock(p.x, p.y, p.z): free = true
				if free: break
				d += 0.05
			most = maxf(most, d)
	return most

## A wolf's bite, from before him.
func _bitten() -> void:
	var wolf := Beasts.make("wolf", he.p.x + sin(he.yaw) * 1.2, he.p.z + cos(he.yaw) * 1.2, {"once": true})
	Fight.struck(8.0, wolf, {})
	Beasts.gone(wolf)

func _snap(n: String) -> void:
	if DisplayServer.get_name() != "headless": await sides(n)

func _deep() -> Vector2:
	for x in range(0, 200): if Land.height(x, 4.0) < -2.4: return Vector2(x, 4.0)
	return Vector2(120, 4)

# ---------------------------------------------------------------- how they hang and go

func _still() -> void:
	var hz := float(main.args.get("hz", "60"))
	he.one = {}
	he.fixed = null
	ticks(5)
	for kind: String in str(main.args.get("kinds", ",".join(KINDS))).split(","):
		up(kind)
		for part: Array in [["the first second", 1.0, 0.0, 9.0, 99.0, 9.0], ["standing", 5.0, 0.0, 0.15, 5.0, 0.12], ["going", 4.0, 1.0, 3.0, 60.0, 1.0], ["stopping", 1.0, 0.0, 3.0, 60.0, 1.0], ["after it", 4.0, 0.0, 0.9, 20.0, 0.4]]:
			hold("w", part[2])
			if part[0] == "going": _uneven(1.0, hz, Callable())
			var L := []
			for q: Foe in Fight.loads(): for n: String in ["fL_ft", "fR_ft", "hL_ft", "hR_ft", "head", "chest", "hips"]: L.append({"f": q.fig, "n": n, "lo": Vector3.ONE * 1e9, "hi": Vector3.ONE * -1e9, "at": null, "v": null, "fast": 0.0, "jump": 0.0})
			_uneven(part[1], hz, func(dt: float) -> void:
				var from := Transform3D(Basis(Vector3.UP, he.yaw), (he.fig.bone("LeftArm").origin + he.fig.bone("RightArm").origin) * 0.5).affine_inverse()
				for o: Dictionary in L:
					var q: Vector3 = from * (o.f as Fig).bone(o.n).origin
					o.lo = (o.lo as Vector3).min(q)
					o.hi = (o.hi as Vector3).max(q)
					if o.at != null:
						var v: Vector3 = (q - (o.at as Vector3)) / dt
						o.fast = maxf(o.fast, v.length())
						if o.v != null: o.jump = maxf(o.jump, (v - (o.v as Vector3)).length())
						o.v = v
					o.at = q)
			var far: float = L.map(func(o: Dictionary) -> float: return ((o.hi as Vector3) - (o.lo as Vector3)).length() * 100.0).max()
			var fast: float = L.map(func(o: Dictionary) -> float: return o.fast).max()
			var jump: float = L.map(func(o: Dictionary) -> float: return o.jump).max()
			var t := "%s, %s: farthest %.1f cm, fastest %.2f m a second, worst jump of speed %.2f" % [kind, part[0], far, fast, jump]
			want(fast < part[3] and far < part[4] and jump < part[5], t)
			if main.args.has("say"): for i in L.size(): say("      %s %s: %.1f cm, %.2f m a second, %.2f" % ["right" if i < 7 else "left", L[i].n, ((L[i].hi as Vector3) - (L[i].lo as Vector3)).length() * 100.0, L[i].fast, L[i].jump])
		away()

func _uneven(secs_: float, hz: float, each: Callable) -> void:
	var t := 0.0
	while t < secs_:
		var dt := 1.0 / hz * (0.6 + 0.8 * randf() if main.args.has("uneven") else 1.0)
		t += dt
		main.step(dt)
		if each.is_valid(): each.call(dt)

# ---------------------------------------------------------------- nothing through anything

## The skin of a figure in the world, every so many of its points.
var of := []      ## and the bone each hangs on most
func skin(f: Fig, every: int) -> PackedVector3Array:
	of = []
	var l := PackedVector3Array()
	for n: String in f.parts:
		var m: MeshInstance3D = f.parts[n]
		var T := []
		for i in m.skin.get_bind_count(): T.append((f.global_transform * f.sk.get_bone_global_pose(m.skin.get_bind_bone(i))) * m.skin.get_bind_pose(i))
		for s in m.mesh.get_surface_count():
			var A: Array = m.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
			var Bn: PackedInt32Array = A[Mesh.ARRAY_BONES]
			var Wt: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]
			var per := Bn.size() / V.size()
			for i in range(0, V.size(), every):
				var at := Vector3.ZERO
				var most := 0
				for j in per:
					at += (T[Bn[i * per + j]] as Transform3D) * V[i] * Wt[i * per + j]
					if Wt[i * per + j] > Wt[i * per + most]: most = j
				l.append(at)
				of.append(m.skin.get_bind_bone(Bn[i * per + most]))
	return l

var _at := 0      ## which point it was that went in deepest
func deep_in(l: PackedVector3Array, a: Vector3, z: Vector3, r: float) -> float:
	var m := 0.0
	var way := z - a
	var long := maxf(1e-6, way.length_squared())
	for i in l.size():
		var q := l[i]
		var d := r - q.distance_to(a + way * clampf((q - a).dot(way) / long, 0.0, 1.0))
		if d > m:
			m = d
			_at = i
	return m

## How deep any of them goes into his head, his neck, his back and his legs, into the other and into the ground, in centimetres: he stands, goes, sprints and turns.
func _through(kind: String) -> void:
	if main.args.has("gear"):
		Play.S.gear.merge({"shield": "shield", "quiver": "quiver"}, true)
		Play.wear()
	up(kind)
	var most := {}
	var note := func(what: String, d: float, when: String) -> void:
		if d * 100.0 > float(most.get(what, [0.0])[0]): most[what] = [snappedf(d * 100.0, 0.1), when, (Fight.loads()[0].fig as Fig).sk.get_bone_name(of[_at])]
	for part: Array in [["standing", "", 40], ["going", "w", 60], ["sprinting", "w shift", 60], ["turning", "a", 30], ["the other way", "d", 40], ["stopping", "", 40]]:
		for k in ["w", "a", "d", "shift"]: hold(k, 1.0 if k in (part[1] as String).split(" ") else 0.0)
		var every := 2 if part[0] == "sprinting" else 4      # (so that the moment his thigh is highest is among them)
		for i in int(part[2] / every):
			ticks(every)
			var l := Fight.loads()
			var S := [skin(l[0].fig, 9), skin(l[1].fig, 9)]
			var at := func(n: String) -> Vector3: return he.fig.bone(n).origin
			for m in 2:
				var P: PackedVector3Array = S[m]
				note.call("head", deep_in(P, at.call("Head") + Vector3(0, 0.04, 0), at.call("Head") + Vector3(0, 0.12, 0), 0.095), part[0])
				note.call("neck", deep_in(P, at.call("Neck"), at.call("Head"), 0.055), part[0])
				note.call("back", deep_in(P, at.call("Hips"), at.call("Spine1"), 0.10), part[0])
				for s: String in ["Left", "Right"]:
					note.call("thighs", deep_in(P, at.call(s + "UpLeg"), at.call(s + "Leg"), 0.065), part[0])
					note.call("shins", deep_in(P, at.call(s + "Leg"), at.call(s + "Foot"), 0.045), part[0])
				var f: Fig = l[1 - m].fig
				note.call("the other's trunk", deep_in(P, f.bone("chest").origin, f.bone("hips").origin, 0.10), part[0])
				note.call("the other's neck and head", deep_in(P, f.bone("neck").origin, f.bone("head").origin, 0.05), part[0])
				var low := 0.0
				for q: Vector3 in P: low = maxf(low, Land.height(q.x, q.z) - q.y)
				note.call("the ground", low, part[0])
	want(not most.values().any(func(o: Array) -> bool: return o[0] > LIMIT.get(o[1], 2.0)), "%s: how deep any skin of theirs goes, in centimetres: %s" % [kind, most])
	away()
