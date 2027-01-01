extends Bot
## Whether people and beasts a long way off go as smoothly as those close by (Robin, 2026-12-31: "their frame rate seem to be a lot lower ... its making me a bit nauseous to look at").
## Somebody walks across before him at 10, 25, 45, 70 and 110 m, the game goes on in steps of a 120th and a 240th, and it is noted in every step how far he himself, his hands and his feet have come.
## "largest": the longest step over the middle one; "uneven": how much one step differs from the next, on the whole (0 a glide, 2 he stands still between leaps). At 10 m he has always been posed in every picture: that is the measure.
## "a foot": how fast each still goes, of his own speed, in the steps where it goes least (a fifth of all): so much it slides while it stands.
##   LIGHT=1 GODOT="--headless" T=170 L=200 sh tools/run.sh ground=build bot=far_walk most=160 [only=folk,beasts,pets] [hz=120,240] [at=10,25,45,70,110]
##   LIGHT=1 GODOT="--headless" T=170 L=200 sh tools/run.sh ground=raid place=vesterborg crew=8 hour=13 bot=far_walk only=raid most=160      everybody in a raid, by how far off he is
##   LIGHT=1 GODOT="--headless" T=170 L=200 sh tools/run.sh [water=south] bot=far_walk only=place at_=x,z,fx,fz most=160                    everybody in sight there
##       ... still=1: those who stay where they are and do something, by their hands; slowly=0: with a pose for them in every picture as well, to compare; names=1: who is uneven, and at what
##   T=120 W=1720 H=720 sh tools/run.sh ground=build bot=far_walk only=sheet out=C:/folder most=110                                       eight pictures in a row of him at 25 and 45 m (the folder must be there)

const MAN := ["LeftHand", "RightHand", "LeftFoot", "RightFoot"]
const BEAST := ["fL_ft", "fR_ft", "hL_ft", "hR_ft"]

func on(n: String) -> bool: return n in str(main.args.get("only", "folk,beasts,pets")).split(",")

func play() -> void:
	await secs(0.5)
	if main.args.has("slowly"): Folk.slowly = float(main.args.slowly)
	Play.S.day.t = 11.0
	if on("folk"): await _folk()
	if on("beasts"): await _beasts()
	if on("pets"): await _pets()
	if on("raid"): await _raid()
	if on("place"): await _place()
	if on("sheet"): await _sheet()
	if on("cost"): await _cost()

func _hz() -> Array: return Array(str(main.args.get("hz", "120,240")).split_floats(","))
func _ats() -> Array: return Array(str(main.args.get("at", "10,25,45,70,110")).split_floats(","))

# ---- what is noted

class Trace:
	var f: Fig
	var bones: Array
	var way := {}                 ## root and each bone: where it was in every step
	var d := 0.0                  ## how far from the eye, the mean
	var n := 0
	var least := 0.3              ## metres a second under which it hardly goes
	func _init(f_: Fig) -> void:
		f = f_
		bones = MAN if f.S.at.has("LeftHand") else BEAST.filter(func(b: String) -> bool: return f.S.at.has(b))
		for k: String in ["root"] + bones: way[k] = PackedVector3Array()
	func note() -> void:
		way.root.append(f.global_position)
		for k: String in bones: way[k].append(f.bone(k).origin)
		d += f.global_position.distance_to(Fig.eye)
		n += 1
	## [the largest step over the middle one, how uneven, metres a second], or [] where he hardly went
	func tells(k: String, hz: float, from := 0, to := -1) -> Array:
		var L: PackedVector3Array = way[k]
		if to < 0: to = L.size()
		var sum := 0.0
		var most := 0.0
		var off := 0.0
		var was := -1.0
		for i in range(from + 1, to):
			var s := L[i].distance_to(L[i - 1])
			sum += s
			most = maxf(most, s)
			if was >= 0.0: off += absf(s - was)
			was = s
		var mean := sum / maxi(1, to - from - 1)
		return [most / mean, off / sum, mean * hz] if mean * hz > least else []

	func slides() -> float:
		var on_ := 0.0
		var feet := bones.filter(func(b: String) -> bool: return not b.ends_with("Hand"))
		for k: String in feet:
			var L: PackedVector3Array = way[k]
			var S := PackedFloat32Array()
			for i in range(1, L.size()): S.append(L[i].distance_to(L[i - 1]))
			S.sort()
			on_ += S[int(S.size() * 0.2)]
		var R: PackedVector3Array = way.root
		return on_ / feet.size() / (R[0].distance_to(R[R.size() - 1]) / (R.size() - 1))

## The game goes on for so many steps, and all of these are looked at in each.
func follow(L: Array, steps: int, hz: float, each := Callable()) -> void:
	for i in steps:
		main.step(1.0 / hz)
		secs_played += 1.0 / hz
		if each.is_valid(): each.call()
		for t: Trace in L: t.note()
		if i % 120 == 0: await get_tree().process_frame

var _bad := {}
## A line for one who has been followed, and whether he glided. The bounds are those of a figure posed in every picture, and a little.
func tell(name_: String, t: Trace, hz: float, root := 1.35, limb := 4.5, even := 0.35) -> void:
	var r := t.tells("root", hz)
	if r.is_empty():
		say("!! %s went nowhere" % name_)
		return
	var most := 0.0
	var off := 0.0
	for k: String in t.bones:
		var q := t.tells(k, hz)
		if q.is_empty(): continue
		most = maxf(most, q[0])
		off = maxf(off, q[1])
	want(r[0] < root and r[1] < even and most < limb and off < even, "%-22s %3.0f a second: he himself largest %5.2f, uneven %.2f; hands and feet largest %5.2f, uneven %.2f; a foot %.2f (%.1f m a second)" % [name_, hz, r[0], r[1], most, off, t.slides(), r[2]])

# ---- one of the village

func _walker(z: float, role: String) -> Folk.Soul:
	for v: Folk.Place in Folk._places.duplicate():
		if v.i < 900: continue
		for q in v.who: q.fig.queue_free()
		for q in v.who: Folk.list.erase(q)
		Folk._places.erase(v)
	var x: float = h().p.x
	var v := Folk.Place.new()
	v.i = 900
	v.laid = true
	v.p = {"name": "Trial", "i": 900, "focus": [x, h().p.z + z * 0.5]}
	Folk._places.append(v)
	Folk._born(v, 0, ["Walker", role, false, {"beat": [[x - 9.0, h().p.z + z, 0.0], [x + 9.0, h().p.z + z, 0.0]]}])
	v.who[0].stale = true
	return v.who[0]

func _folk() -> void:
	for role: String in ["farmer", "guard"]:
		for z: float in _ats():
			for hz: float in _hz():
				var q := _walker(z, role)
				look(h().p.x, h().p.z + z)
				await secs(0.3)
				q.x = h().p.x - 8.0
				Folk._round(q)
				await secs(1.0)
				var t := Trace.new(q.fig)
				await follow([t], int(hz * 4.0), hz)
				tell("%s at %.0f m" % [role, z], t, hz)

# ---- beasts at peace, and one that flees

func _beasts() -> void:
	await tp(0, -50, 0, 0)      # room before him: they do not walk into the water
	for kind: String in ["cow", "deer", "wolf"]:
		for z: float in _ats():
			if z < 20.0 and kind != "cow": continue      # they would run from him, or at him
			z = minf(z, 92.0)
			for hz: float in _hz():
				var b := Beasts.make(kind, h().p.x - 5.0, h().p.z + z)
				look(h().p.x, h().p.z + z)
				var goes := func() -> void:
					if b.st != "graze": return
					b.go = 1.0
					b.t = 5.0
					b.want = PI / 2.0
					b.eats = true
				for i in 45:
					goes.call()
					await step()
				var t := Trace.new(b.fig)
				await follow([t], int(hz * 3.0), hz, goes)
				tell("%s at %.0f m" % [kind, z], t, hz, 1.35, 5.5)
				if main.args.has("say"): say("  %s %s, %.1f m a second, stood at %s" % [b.st, b.a, b.v, b.p - h().p])
				Beasts.gone(b)
				await step(2)

# ---- a dog and a cat, by themselves on the grass

func _pets() -> void:
	for kind: String in ["dog", "cat"]:
		for z: float in [6.0, 14.0, 22.0, 32.0, 50.0]:
			for hz: float in _hz():
				var q := Pets.Pet.new()
				q.kind = kind
				q.coat = Pets.COATS[kind][0]
				q.fig = Fig.new()
				q.fig._build(Fig.src(kind), ["%s_%s" % [kind, q.coat]])
				Pets.it.add_child(q.fig)
				q.yaw = PI / 2.0
				q.speed = Pets.CAT.walk if kind == "cat" else Pets.DOG.walk
				q.d = z
				q.x = h().p.x - 2.0
				q.z = h().p.z + z
				look(q.x, q.z)
				await secs(0.3)
				var goes := func() -> void:
					q.x += q.speed / hz
					q.y = Land.height(q.x, q.z)
					q.level = q.y
					Pets._show(q, 1.0 / hz, h())
				for i in int(hz): goes.call()
				var t := Trace.new(q.fig)
				await follow([t], int(hz * 3.0), hz, goes)
				tell("%s at %.0f m" % [kind, z], t, hz, 1.35, 5.5)
				q.fig.queue_free()

# ---- everybody in a place, by how far off he is

## Of all who go anywhere, in stretches of a quarter of a second: how uneven they themselves and their limbs are, the middle and the worst twentieth.
func _crowd(figs: Array, hz: float, secs_: float, each := Callable()) -> void:
	var L := figs.map(func(f: Fig) -> Trace: return Trace.new(f))
	if main.args.has("still"): for t: Trace in L: t.least = 0.08
	var part := int(hz / 4.0)
	var by := {}
	for i in int(secs_ * 4.0):
		for t: Trace in L:
			t.d = 0.0
			t.n = 0
			for k: String in t.way: t.way[k].clear()
		await follow(L, part, hz, each)
		for t: Trace in L:
			if not is_instance_valid(t.f) or not t.f.is_visible_in_tree() or not t.f.seen(): continue
			var r := t.tells("root", hz)
			if main.args.has("still"):
				if not r.is_empty() and r[2] > 0.1: continue
			elif r.is_empty() or r[2] < 0.6 or r[2] > 9.0: continue
			var d := t.d / t.n
			var band := "to 12 m" if d < 12.0 else "12 to 24 m" if d < 24.0 else "24 to 44 m" if d < 44.0 else "44 to 85 m" if d < 85.0 else "beyond"
			var most := 0.0
			var off := 0.0
			var leap := 0.0      # the largest step over the mean one, in pixels of a picture 1440 high
			for k: String in t.bones:
				var q := t.tells(k, hz)
				if q.is_empty(): continue
				most = maxf(most, q[0])
				off = maxf(off, q[1])
				leap = maxf(leap, (q[0] - 1.0) * q[2] / hz * 1413.0 / d)
			if main.args.has("still"):
				if most == 0.0: continue
				r = [1.0, 0.0]
			by.get_or_add(band, []).append([r[0], r[1], most, off])
			if main.args.has("names") and (off > 0.7 or leap > 0.5): for q in Folk.list: if q.fig == t.f: say("  %s, %.0f m: %s %s, step %d, %.1f and %.2f; %.2f of a pixel" % [q.n, d, q.st, Folk._does(q) if q.st == "stay" else q.load, q.e.k if q.e else -1, most, off, leap])
	for band: String in ["to 12 m", "12 to 24 m", "24 to 44 m", "44 to 85 m", "beyond"]:
		if not by.has(band): continue
		var M: Array = by[band]
		var at := func(i: int, u: float) -> float:
			var S := M.map(func(m: Array) -> float: return m[i])
			S.sort()
			return S[int((S.size() - 1) * u)]
		var ok: bool = at.call(1, 0.5) < 0.12 and at.call(1, 0.9) < 0.5 and at.call(3, 0.5) < 0.2
		want(ok, "%-11s %4d stretches at %3.0f: he himself largest %5.2f (one in ten %5.2f), uneven %.2f (%.2f); hands and feet largest %5.2f (%5.2f), uneven %.2f (%.2f)" % [band, M.size(), hz,
			at.call(0, 0.5), at.call(0, 0.9), at.call(1, 0.5), at.call(1, 0.9), at.call(2, 0.5), at.call(2, 0.9), at.call(3, 0.5), at.call(3, 0.9)])

func _raid() -> void:
	var g := RaidSite.at
	await tp(g.x, g.y + 30.0, g.x, g.y)
	for q: Fellow in Fellow.crew: q.b.p = Vector3(g.x + randf_range(-9.0, 9.0), 0.0, g.y + randf_range(14.0, 26.0))
	for m: RaidMen in Raid.fighters(): m.rouse_him(true)
	await secs(2.0)
	for hz: float in _hz():
		say("theirs:")
		await _crowd(Raid.men.filter(func(m: RaidMen) -> bool: return is_instance_valid(m.b) and m.b.alive).map(func(m: RaidMen) -> Fig: return m.b.fig), hz, 6.0, func() -> void: Play.S.hp = 100.0)
		say("his own:")
		await _crowd(Fellow.crew.map(func(q: Fellow) -> Fig: return q.b.fig), hz, 4.0, func() -> void: Play.S.hp = 100.0)

func _place() -> void:
	var a := str(main.args.get("at_", "372,116,360,100")).split_floats(",")
	await tp(a[0], a[1], a[2], a[3])
	await secs(8.0)
	for q in Folk.list: if q.st == "stay" and q.d < 150.0: q.t = randf() * 4.0      # on their feet, as many as will
	await secs(4.0)
	for hz: float in _hz(): await _crowd(Folk.list.filter(func(q: Folk.Soul) -> bool: return q.d < 150.0).map(func(q: Folk.Soul) -> Fig: return q.fig), hz, 6.0)

func _sheet() -> void:
	for z: float in [25.0, 45.0]:
		var q := _walker(z, "farmer")
		look(h().p.x, h().p.z + z)
		await secs(0.3)
		q.x = h().p.x - 3.0
		Folk._round(q)
		await secs(1.0)
		for i in 8:
			for k in 2: main.step(1.0 / 60.0)
			await pic("walk%.0f_%d" % [z, i])

## What they cost the processor there, in milliseconds for each picture: everybody of the villages, all beasts and men who fight, and the whole game. Run the old and the new in turn: others use the computer too.
func _cost() -> void:
	seed(7)
	for b in Beasts.list: b.rng.seed = b.get_index()
	if RaidSite.at != Vector2.ZERO and Raid.men.size():
		var g := RaidSite.at
		await tp(g.x, g.y + 24.0, g.x, g.y)
		for q: Fellow in Fellow.crew: q.b.p = Vector3(g.x + randf_range(-9.0, 9.0), 0.0, g.y + randf_range(14.0, 26.0))
		for m: RaidMen in Raid.fighters(): m.rouse_him(true)
		await secs(float(main.args.get("wait", "1.0")))      # wait=0: the alarm itself, when they all start up at once
	else:
		var a := str(main.args.get("at_", "372,116,360,100")).split_floats(",")
		await tp(a[0], a[1], a[2], a[3])
		await secs(20.0)
	var by := {}
	for q in Folk.list:
		if not q.fig.is_visible_in_tree(): continue
		var k := "behind him" if not q.fig.seen() else "to 18 m" if q.d < 18.0 else "18 to 38" if q.d < 38.0 else "38 to 80" if q.d < 80.0 else "beyond"
		by[k] = by.get(k, 0) + 1
	say("of the villages: %s, walking %d" % [by, Folk.list.filter(func(q: Folk.Soul) -> bool: return q.fig.is_visible_in_tree() and q.st == "walk").size()])
	say("beasts and men who fight: %d, seen %d" % [Beasts.list.size(), Beasts.list.filter(func(b: Foe) -> bool: return b.fig != null and b.fig.is_visible_in_tree() and b.fig.seen()).size()])
	for hz: float in _hz():
		var L := {"folk": PackedFloat32Array(), "beasts": PackedFloat32Array(), "all": PackedFloat32Array()}
		for i in int(hz * float(main.args.get("long", "6"))):
			Play.S.hp = 100.0
			var t := Time.get_ticks_usec()
			main.step(1.0 / hz)
			var u := Time.get_ticks_usec()
			Folk.tick(1.0 / hz, h())
			var v := Time.get_ticks_usec()
			Beasts.tick(1.0 / hz)
			var w := Time.get_ticks_usec()
			L.all.append((u - t) / 1000.0)
			L.folk.append((v - u) / 1000.0)
			L.beasts.append((w - v) / 1000.0)
			if i % 60 == 0: await get_tree().process_frame
		for k: String in L:
			var S: PackedFloat32Array = L[k]
			var sum := 0.0
			for x in S: sum += x
			var parts := []      # the quarter seconds by themselves: in the quickest of them nobody else had the processor
			for i in int(S.size() * 4.0 / hz):
				var s := 0.0
				for j in range(int(i * hz / 4.0), int((i + 1) * hz / 4.0)): s += S[j]
				parts.append(s * 4.0 / hz)
			parts.sort()
			S.sort()
			say("COST %-6s at %3.0f a second: mean %.3f ms, middle %.3f, one in twenty %.3f, one in a hundred %.3f; the quickest quarter %.3f" % [k, hz, sum / S.size(), S[S.size() / 2], S[int(S.size() * 0.95)], S[int(S.size() * 0.99)], parts[parts.size() / 4]])
