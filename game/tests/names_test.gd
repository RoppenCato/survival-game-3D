extends Bot
## The names over people (src/ui/names.gd; Robin, 2026-12-31):   GODOT="--fixed-fps 60" T=170 sh tools/run.sh bot=names_test [only=near,sides,...] [out=C:/folder] most=160
## Pictures:   W=3440 H=1440 T=170 sh tools/run.sh [water=south] bot=names_test see="name:hour:@Gorm:2.5[:how far to the side in degrees[:winter]]; name:hour:x,z:look x,look z" out=C:/folder most=160
## The rules are looked at in Brynjasmark, with Gorm, Dagny and the others put where each asks for them.

const ALL := "near,sides,behind,wall,two,mark,talk,past,sleep,known,quiet,choices,cost"
var A := Vector2.ZERO      ## open ground in the village, and where he looks from there
var to := Vector2.ZERO

func play() -> void:
	if main.args.has("see"):
		await _see()
		return
	Play.S.day.t = 12.0
	Play.S.did["talk:arnor:meet"] = 1
	await _open_ground()
	for p: String in String(main.args.get("only", ALL)).split(","):
		say("== " + p)
		UI.choices.names = "one"
		for q: Folk.Soul in Folk.list: if q.post and q.v.on: Folk.put(q.n, A.x - to.x * 45.0, A.y - to.y * 45.0)
		await tp(A.x, A.y, A.x + to.x, A.y + to.y)
		main.view.pitch = 0.16
		await on(1.0)
		await call("_" + p)

## Somewhere in the village with nothing for eight metres before him, and nobody else there.
func _open_ground() -> void:
	var g: Folk.Soul = Folk.by_name("Gorm")
	await tp(g.v.p.focus[0], g.v.p.focus[1])
	await until(func() -> bool: return g.v.laid, 30.0)
	var c := Vector2(g.v.p.focus[0], g.v.p.focus[1])
	for r in range(6, 60, 3): for i in 24:
		var p := c + Vector2.from_angle(TAU * i / 24.0) * r
		for k in 8:
			var d := Vector2.from_angle(TAU * k / 8.0)
			var ok := true
			for s in range(-6, 10):
				for w: float in [-3.2, 0.0, 3.2]:
					var o := p + d * s + d.orthogonal() * w
					if absf(Land.height(o.x, o.y) - Land.height(p.x, p.y)) > 0.7 or Land.coast(o.x, o.y) < 3.0 or Things.walls_near(o.x, o.y).size() or Things.solids.any(func(q: Array) -> bool: return absf(q[0] - o.x) < 1.0 and absf(q[1] - o.y) < 1.0): ok = false
					if not ok: break
				if not ok: break
			if ok:
				A = p
				to = d
				say("on open ground at %.1f, %.1f" % [p.x, p.y])
				for q: Folk.Soul in g.v.who: Folk.put(q.n, p.x - d.x * 45.0, p.y - d.y * 45.0)
				return
	want(false, "open ground in the village")

## The game goes on so long, and then a picture of it is drawn, for what stands on the glass is told by the picture.
func on(s: float) -> void:
	await secs(s)
	for i in 2: await get_tree().process_frame

## One set so far before him, and so far to the side (degrees, from him).
func before(n: String, d: float, off := 0.0) -> void:
	var w := to.rotated(deg_to_rad(off)) * d
	Folk.put(n, A.x + w.x, A.y + w.y, atan2(-w.x, -w.y))

func over(n: String) -> Variant:
	for q: Dictionary in UiNames.shown: if q.name == n: return q
	return null

func names() -> String: return ", ".join(UiNames.shown.map(func(q: Dictionary) -> String: return "%s (%s) %.2f" % [q.name, q.calling, q.a]))

func _near() -> void:
	before("Gorm", 9.0)
	await on(1.0)
	want(UiNames.shown.is_empty(), "at 9 m nothing stands over him " + names())
	before("Gorm", 6.6)
	await on(1.0)
	want(over("Gorm") == null, "nor at 6.6 m " + names())
	before("Gorm", 5.7)
	await on(0.2)
	want(over("Gorm") == null, "it does not come at once")
	await on(1.0)
	var far: Variant = over("Gorm")
	want(far != null and far.a > 0.45 and far.a < 0.72, "at 5.7 m his name, at about half its strength: " + names())
	want(far != null and far.calling == "farmer", "and what he is")
	before("Gorm", 3.0)
	await on(1.0)
	var by: Variant = over("Gorm")
	want(by != null and by.a > 0.95, "at 3 m at its full strength: " + names())
	want(by != null and far != null and absf(by.r.size.x - far.r.size.x) < 0.5, "as large near as far")
	before("Gorm", 6.9)
	await on(1.0)
	want(over("Gorm") != null, "it stays to 7.5 m: " + names())
	before("Gorm", 7.8)
	await on(0.25)
	var going: Variant = over("Gorm")
	want(going != null and going.a > 0.05, "it goes softly " + names())
	await on(0.7)
	want(over("Gorm") == null, "and is gone after half a second " + names())

func _sides() -> void:
	for q: Array in [[0.0, true], [20.0, true], [84.0, false], [120.0, false], [180.0, false]]:
		before("Gorm", 4.0, 180.0)
		await on(1.0)
		before("Gorm", 5.0, q[0])
		await on(1.2)
		want((over("Gorm") != null) == q[1], "%d degrees off where he looks: %s" % [q[0], "his name" if q[1] else "none"])

## Who stands behind his back, between him and the eye.
func _behind() -> void:
	before("Gorm", 3.1, 180.0)
	await on(1.2)
	want(over("Gorm") == null, "none for one behind his back, though the eye sees him " + names())

func _wall() -> void:
	before("Gorm", 4.0)
	await on(1.2)
	want(over("Gorm") != null, "he stands there")
	var m := A + to * 2.4
	var s := to.orthogonal() * 4.0
	var g := Land.height(m.x, m.y)
	var w := [m.x - s.x, m.y - s.y, m.x + s.x, m.y + s.y, 0.1, g + 2.9, g - 1.0]
	Things.add_wall(w)
	await on(1.6)
	want(over("Gorm") == null, "behind a wall as high as a house's: none " + names())
	Things.drop_wall(w)
	w[5] = g + 0.9
	Things.add_wall(w)
	await on(1.2)
	want(over("Gorm") != null, "over a low one it is seen")
	Things.drop_wall(w)
	# in his house, from outside it and from in there
	var o: Variant = null
	var in_it := Vector2.ZERO
	for r: Dictionary in Houses.rooms:
		var mid := Houses.box(r).get_center()
		if mid.distance_to(A) < 80.0 and (o == null or (r.x1 - r.x0) * (r.z1 - r.z0) < (o.x1 - o.x0) * (o.z1 - o.z0)):
			o = r
			in_it = mid
	if not want(o != null, "a house to look into"): return
	Folk.put("Gorm", in_it.x, in_it.y)
	var saw := 0
	for i in 8:
		var p := in_it + Vector2.from_angle(TAU * i / 8.0) * 6.8
		if Houses.room_at(p.x, p.y) != null or not Houses.between(p.x, p.y, in_it.x, in_it.y, Land.height(in_it.x, in_it.y)): continue
		await tp(p.x, p.y, in_it.x, in_it.y)
		await on(1.4)
		if over("Gorm") != null:
			saw += 1
			say("  seen from %s, %s %s" % [p, in_it, Houses.between(p.x, p.y, in_it.x, in_it.y, Land.height(in_it.x, in_it.y))])
	want(saw == 0, "in his house, from outside: none (%d of 8)" % saw)
	await tp(in_it.x + 0.9, in_it.y + 0.9, in_it.x, in_it.y)
	await on(1.2)
	want(over("Gorm") != null, "in the room with him: his name")

func crossed() -> bool:
	var L := UiNames.shown
	for a in L.size(): for b in a: if (L[a].r as Rect2).grow(-2.0).intersects((L[b].r as Rect2).grow(-2.0)) and L[a].a > 0.25 and L[b].a > 0.25: return true
	return false

func _two() -> void:
	before("Gorm", 3.4, -9.0)
	before("Dagny", 3.4, 9.0)
	await on(1.2)
	want(UiNames.shown.size() == 1, "of two before him one has a name: " + names())
	var most := 0
	var bad := 0
	for i in 5 * 60:      # his eyes go to and fro between them
		main.view.yaw = atan2(to.x, to.y) + sin(i / 60.0 * 2.2) * 0.5
		await step()
		for k in 2: await get_tree().process_frame
		most = maxi(most, UiNames.shown.size())
		if crossed(): bad += 1
	want(most <= 2, "never more than two at once as he looks from one to the other (%d)" % most)
	want(bad == 0, "and they never lie on each other (%d pictures)" % bad)
	UI.choices.names = "near"
	main.view.yaw = atan2(to.x, to.y)
	before("Eyvind", 5.2, 2.0)
	before("Bera", 5.3, -5.0)
	before("Ketil", 4.6, 14.0)
	before("Gunnhild", 5.0, -14.0)
	await on(1.5)
	want(UiNames.shown.size() > 1 and UiNames.shown.size() <= UiNames.CROWD, "all near him, four at the most: " + names())
	want(not crossed(), "and none on another")
	await pic("two")

func _mark() -> void:
	Play.S.did.erase("talk:arnor:meet")
	var q: Smith = main.smith
	await tp(q.x + sin(q.yaw) * 3.4, q.z + cos(q.yaw) * 3.4, q.x, q.z)
	main.view.pitch = 0.3
	await on(1.8)
	var L: Array = UI.marks().filter(func(o: Dictionary) -> bool: return o.get("q") == q)
	if not want(L.size() == 1, "Arnor wants something of him"): return
	if not want(UiNames.shown.size() == 1 and UiNames.shown[0].who == q, "what he is stands under the sign: " + names()): return
	for d: float in [5.4, 3.4, 2.2]:
		await tp(q.x + sin(q.yaw) * d, q.z + cos(q.yaw) * d, q.x, q.z)
		await on(1.4)
		if UiNames.shown.is_empty(): continue
		var t: Dictionary = UiNames.shown[0]
		var m: Dictionary = L[0]
		var at: Vector2 = main.hud.seen(Vector3(m.x, m.y + 0.22, m.z))
		var foot := at.y + 11.0 - main.hud.names.raises(q, at.y + 11.0)
		want(foot <= t.r.position.y + 1.0, "at %.1f m the sign stands over it (%.0f over %.0f)" % [d, foot, t.r.position.y])
	await pic("mark")
	Play.S.did["talk:arnor:meet"] = 1

func _talk() -> void:
	before("Gorm", 2.0)
	await on(1.2)
	var t: Variant = over("Gorm")
	want(main.hud.hint and main.hud.hint.label == "Talk", "he can be spoken to")
	want(t != null and not (t.r as Rect2).grow(-1.0).intersects(main.hud.stood), "the name stands clear of what E does")
	var him: Variant = main.hud._taken(h().p, 1.75)
	want(t != null and him and not (t.r as Rect2).grow(-3.0).intersects(him), "and of himself")
	await pic("talk")
	# the way up to him: nothing leaps
	await tp(A.x - to.x * 4.0, A.y - to.y * 4.0, A.x, A.y)
	await on(0.5)
	var was := Vector2.INF
	var leap := 0.0
	key(KEY_W, true)
	for i in 80:
		await step()
		await get_tree().process_frame
		t = over("Gorm")
		var p: Vector2 = t.r.position if t else Vector2.INF
		if t and was != Vector2.INF: leap = maxf(leap, absf(p.y - was.y))
		was = p
	key(KEY_W, false)
	want(leap < 9.0, "as he walks up to him it glides (%.1f units in a frame at the most)" % leap)
	await tp(A.x, A.y, A.x + to.x, A.y + to.y)
	await on(1.0)
	tap(KEY_E)
	await on(0.3)
	want(Play.talk != null and UiNames.shown.is_empty(), "as they talk it is gone " + names())
	Play.hush()
	await on(1.2)
	want(over("Gorm") != null, "and comes again after")

## He runs by them.
func _past() -> void:
	before("Gorm", 5.0, 24.0)
	await tp(A.x - to.x * 6.0, A.y - to.y * 6.0, A.x, A.y)
	var most := 0.0
	key(KEY_SHIFT, true)
	key(KEY_W, true)
	for i in 110:
		await step()
		await get_tree().process_frame
		for q: Dictionary in UiNames.shown: most = maxf(most, q.a)
	key(KEY_W, false)
	key(KEY_SHIFT, false)
	say("as he sprints by, four steps to the side: %.2f at the most" % most)

func _sleep() -> void:
	var q: Folk.Soul = Folk.by_name("Gorm")
	before("Gorm", 3.0)
	await on(1.0)
	want(over("Gorm") != null, "awake")
	q.spot.bed = {"x": q.x, "y": q.y, "z": q.z, "a": 0.0}
	await on(1.0)
	want(over("Gorm") == null, "asleep: none " + names())
	q.spot.bed = null

func _known() -> void:
	var q: Folk.Soul = Folk.by_name("Gorm")
	q.more = {"unknown": true}
	before("Gorm", 2.4)
	await on(1.2)
	want(UiNames.shown.size() == 1 and UiNames.shown[0].name == "" and UiNames.shown[0].calling == "farmer", "who has not said his name: what he is, alone " + names())
	await pic("unknown")
	tap(KEY_E)
	await on(0.4)
	Play.hush()
	await on(1.2)
	want(over("Gorm") != null, "after they have talked, the name")
	Play.S.did.erase("knows:Gorm")
	q.more = {"doing": "mending nets"}
	await on(0.5)
	want(over("Gorm") != null and over("Gorm").calling == "mending nets", "what he is doing, where that is told")
	q.more = {}
	Play.S.did.erase("talk:arnor:meet")
	want(UiNames.called(main.smith) == {"name": "", "calling": "smith"}, "the man at the wall before he has said who he is")
	Play.S.did["talk:arnor:meet"] = 1
	want(UiNames.called(main.smith) == {"name": "Arnor", "calling": "smith"}, "and after")
	for w: String in ["Hallveig", "Old Aslak", "Jorunn", "Gamli", "Frida"]: say("%s: %s" % [w, UiNames.called(Folk.by_name(w))])
	var bare := []
	for s: Folk.Soul in Folk.list: if s.n and UiNames.called(s).calling == "": bare.append(s.n)
	want(bare.is_empty(), "everybody here is something " + str(bare))

func _quiet() -> void:
	before("Gorm", 3.0)
	await on(1.2)
	want(over("Gorm") != null, "there it is")
	for q: Array in [["his bag is open", func() -> void: UI.open("bag"), func() -> void: UI.shut()], ["the map is open", func() -> void: UI.open("map"), func() -> void: UI.shut()],
			["he sneaks", func() -> void: main.hands.sneak_on = true, func() -> void: main.hands.sneak_on = false], ["he builds", func() -> void: Builder.on = true, func() -> void: Builder.on = false]]:
		q[1].call()
		await on(0.7)
		want(UiNames.shown.is_empty() or not main.hud.names.visible, "none while " + q[0])
		q[2].call()
		await on(1.2)
		want(over("Gorm") != null and main.hud.names.visible, "  and again after")
	var b: Foe = Beasts.add(Foe.new("boar", A.x + to.x * 14.0, A.y + to.y * 14.0, {}))
	b.st = "chase"
	await on(0.7)
	want(UiNames.shown.is_empty(), "none while something is after him " + names())
	Beasts.list.erase(b)
	b.queue_free()

func _choices() -> void:
	before("Gorm", 3.0)
	UI.choices.names = "none"
	await on(1.2)
	want(UiNames.shown.is_empty(), "none where he wants none")
	UI.choices.names = "one"
	await on(1.2)
	want(over("Gorm") != null, "and again when he does")

## What it takes with everybody about him.
func _cost() -> void:
	var L: Array = Folk.by_name("Gorm").v.who
	for i in L.size(): before(L[i].n, 3.0 + i * 0.35, -40.0 + i * 10.0)
	await on(1.0)
	_measure("in the village, %d about him" % L.size())
	UI.choices.names = "near"
	await on(1.0)
	_measure("the same, all near him")

func _measure(where: String) -> void:
	var N: UiNames = main.hud.names
	N.tick(0.0166, true)
	var t := Time.get_ticks_usec()
	for i in 600: N.tick(0.0166, true)
	var one := (Time.get_ticks_usec() - t) / 600.0
	t = Time.get_ticks_usec()
	for i in 100: N._look()
	var look_ := (Time.get_ticks_usec() - t) / 100.0
	var part := {}
	for q: String in ["_see", "_choose", "_place"]:
		t = Time.get_ticks_usec()
		for i in 300:
			if q == "_see": N._see()
			else: N.call(q, 0.0166)
		part[q] = (Time.get_ticks_usec() - t) / 300.0
	t = Time.get_ticks_usec()
	for i in 100: UiNames.busy()
	part.busy = (Time.get_ticks_usec() - t) / 100.0
	say(str(part))
	say("%s: %.1f us a frame, %.0f us when it looks about, ten times a second; %d names" % [where, one, look_, N.tags.size()])
	want(one < (100.0 if UI.choices.names == "near" else 50.0), "under 0.05 ms, under 0.1 with all near him")

# ---------------------------------------------------------------- pictures

func _see() -> void:
	for one: String in main.args.see.split(";"):
		var q := one.strip_edges().split(":")
		Play.S.day.t = float(q[1])
		var winter := q.has("winter")
		if winter != (Play.S.season == "winter"):
			Play.S.season = "winter" if winter else "summer"
			Sky3.set_season(Play.S.season, true)
		UI.choices.names = "near" if q.has("near") else "one"
		if q[2].begins_with("his,"):      # chapter=2, "name:hour:his,sven:2.5": one of his fellows, at his home
			if Fellow.crew.is_empty():
				for id: String in ["sven", "eskil", "dunstan", "signe"]: Play.S.get_or_add("hird", {})[id] = {"n": 1, "day": 20}
				Play.S.hird_home = 1
				sails("karve")
				await secs(30.0)
			var f: Variant = null
			for o: Fellow in Fellow.crew: if o.id == q[2].substr(4): f = o
			if not want(f != null, "%s lives at his home" % q[2]): continue
			var to_ := Vector2(sin(f.b.yaw), cos(f.b.yaw)) * float(q[3])
			await tp(f.x + to_.x, f.z + to_.y, f.x, f.z)
		elif q[2].begins_with("@"):
			var who: Variant = main.smith if q[2] == "@Arnor" else Folk.by_name(q[2].substr(1))
			if who == null:
				say("nobody is called " + q[2])
				continue
			await tp(who.x, who.z)
			if who is Folk.Soul:
				await until(func() -> bool: return who.v.laid, 30.0)
				Folk._stand_at(who, Folk._pick(who))
			await secs(1.0)
			var d := float(q[3])
			var turn := deg_to_rad(float(q[4])) if q.size() > 4 and q[4].is_valid_float() else 0.0
			var p := Vector2.INF
			for i in 24:      # before him, or the nearest side from which he can be seen
				var a: float = who.yaw + turn + (ceili(i / 2.0) * TAU / 24.0) * (1 if i % 2 else -1)
				var o := Vector2(who.x + sin(a) * d, who.z + cos(a) * d)
				if Houses.between(o.x, o.y, who.x, who.z, who.y) or Things.solids.any(func(s: Array) -> bool: return Vector2(s[0], s[1]).distance_to(o) < s[2] + 0.35 and s.size() > 5 and s[5] != "folk"): continue
				p = o
				break
			if p == Vector2.INF: p = Vector2(who.x + sin(who.yaw) * d, who.z + cos(who.yaw) * d)
			await tp(p.x, p.y, who.x, who.z)
		else:
			var e := q[2].split_floats(",")
			var l := q[3].split_floats(",")
			await tp(e[0], e[1], l[0], l[1])
			await until(func() -> bool: return Folk._places.all(func(v: Folk.Place) -> bool: return not v.on or v.laid), 30.0)
			await secs(3.0)
		main.view.pitch = 0.16
		await on(2.0)
		say("%s: %s" % [q[0], names()])
		await pic(q[0])
		if q.has("cost"): _measure(q[0])
