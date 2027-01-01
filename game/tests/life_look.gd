extends Bot
## The life of a village seen as he sees it, from behind his own back, with all that stands on the glass (Norman, 2026-12-31):
##   GODOT="--fixed-fps 60" W=3440 H=1440 T=300 sh tools/run.sh bot=life_look part=blade at=Brynjasmark most=290 out=C:/folder
## part: blade (a sword drawn beside the children, how soon they are in, how long until they are out again), arrow (shafts past a child and at it, a swing, a thrown axe), lines (what is said in passing, how often,
## who is over whom, and whether it stands on anything else that is written: mins=4 spots=3), near (whoever is about looked at from three metres: kind=rain), stand (three ways to look: water=, eye=x,z hours=12,19),
## beds (two in one bed, a child in bed, a hide on the floor, each looked down on from its foot: n=8, by day so that there is light to see by; dark=1 as the night has it, and who is up then)

func play() -> void:
	h().one = {}
	if out: DirAccess.make_dir_recursive_absolute(out)
	await call("_" + str(main.args.get("part", "lines")))

func _place() -> Folk.Place:
	var n: String = str(main.args.get("at", "Brynjasmark")).replace("_", " ")
	for v: Folk.Place in Folk._places: if v.p.name == n: return v
	return Folk._places[0]

func _comes(v: Folk.Place, hour: float) -> void:
	Play.S.day.t = hour
	Sky3.set_kind(str(main.args.get("kind", "clear")))
	await tp(v.p.focus[0] + 2.0, v.p.focus[1] + 2.0)
	for i in 1200:
		if v.laid: break
		main.step(F)
		await get_tree().process_frame
	await secs(6.0)

func _kids(v: Folk.Place) -> Array: return v.who.filter(func(q: Folk.Soul) -> bool: return q.more.has("child"))
func _about(q: Folk.Soul) -> String: return "%s %s, %s, %.0f m%s" % [q.n, q.e.act if q.e and q.e.act else "-", q.st, q.d, " INDOORS" if Houses.room_at(q.x, q.z) != null else ""]

## A child out of doors, he so far from it with nothing between, looking at it.
func _by_a_child(v: Folk.Place, far: float) -> Folk.Soul:
	for go in 60:
		for q: Folk.Soul in _kids(v):
			if Houses.room_at(q.x, q.z) != null or q.st == "stay" and q.spot != null and q.spot.bed != null: continue
			for i in 16:
				var a := i * TAU / 16.0
				var x := q.x + sin(a) * far
				var z := q.z + cos(a) * far
				if Houses.between(x, z, q.x, q.z, q.y) or Houses.room_at(x, z) != null or Things.near(x, z).any(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(Vector2(x, z)) < o[2] + 0.5): continue
				await tp(x, z, q.x, q.z)
				await secs(0.4)
				return q
		await secs(3.0)
	return null

func _blade() -> void:
	var v := _place()
	await _comes(v, float(main.args.get("hour", "10.2")))
	Play.give("ironSword" if Play.ITEM.has("ironSword") else "flintSword", 1, true)
	Play.give("flintAxe", 1, true)
	var sword: String = "ironSword" if Play.ITEM.has("ironSword") else "flintSword"
	await hand("flintAxe")
	say("children: %s" % [_kids(v).map(_about)])
	var q := await _by_a_child(v, 7.0)
	if not want(q != null, "a child is out"): return
	await secs(3.0)
	say("an axe in his hand: %s" % _about(q))
	want(q.e.act != "in", "nobody is frightened of an axe")
	look(q.x, q.z)
	await pic("blade_0")
	await hand(sword)
	var t0 := secs_played
	var inside := -1.0
	for i in 60:
		look(q.x, q.z)
		key(KEY_W, q.d > 7.0 and q.e.act != "in")      # it has gone on meanwhile: he goes after it with the sword
		if i in [1, 3, 6, 10, 16]: await pic("blade_%d" % (i + 1))
		if i % 6 == 0: say("   %.1f s: %s" % [secs_played - t0, " | ".join(_kids(v).map(_about))])
		if inside < 0.0 and Houses.room_at(q.x, q.z) != null: inside = secs_played - t0
		await secs(0.5)
	key(KEY_W, false)
	want(inside > 0.0, "%s is in after %.1f s" % [q.n, inside])
	tap(KEY_1 + int(Play.S.hand))      # the same number again puts it away
	await secs(0.5)
	want(not Raid.blade(), "the sword is away")
	t0 = secs_played
	var out_ := -1.0
	for i in 240:
		if out_ < 0.0 and q.e.act != "in":
			out_ = secs_played - t0
			break
		await secs(0.5)
	want(out_ >= 0.0, "with the sword away %s goes about again after %.1f s: %s" % [q.n, out_, _about(q)])

func _arrow() -> void:
	var v := _place()
	await _comes(v, float(main.args.get("hour", "10.2")))
	Play.give("bow", 1, true)
	Play.S.gear.quiver = "quiver"
	Play.S.arrows = 20
	Play.give("flintAxe", 1, true)
	for w: Array in [["past", 0.7], ["at", 0.0]]:
		var q := await _by_a_child(v, 14.0)      # nearer than eleven metres she is in before the bow is up
		if q == null: return say("!! no child is out")
		await hand("bow")
		var side := Vector2(-cos(h().yaw), sin(h().yaw)) * float(w[1])
		button(MOUSE_BUTTON_RIGHT)
		for i in 80:
			look(q.x + side.x, q.z + side.y)
			await step()
		main.view.pitch = 0.06
		await step(20)
		var n := Fight._arrows.size()
		click()
		var near := 9.0
		for i in 60:
			await step()
			if Fight._arrows.size() > n: near = minf(near, (Fight._arrows[-1].p as Vector3).distance_to(Vector3(q.x, q.y + 0.6, q.z)))
			if i == 6: await pic("arrow_" + w[0])
		button(MOUSE_BUTTON_RIGHT, false)
		var a: Variant = Fight._arrows[-1] if Fight._arrows.size() > n else null
		say("an arrow %s %s: nearest %.2f m, then %s; the child: %s" % [w[0], q.n, near, "it stands %.1f m beyond" % Vector2(a.p.x - q.x, a.p.z - q.z).length() if a else "gone", _about(q)])
		await secs(1.5)
		say("   a moment later: %s" % _about(q))
	var q := await _by_a_child(v, 1.4)
	if q == null: return
	await hand("flintAxe")
	look(q.x, q.z)
	click()
	await step(14)
	await pic("arrow_swing")
	await secs(1.0)
	say("a swing at 1.4 m: %s" % _about(q))

# ---- what is said ----

var _was := ""
var _t_end := -1.0
var _over := {}
var _said := []

func _listens(v: Folk.Place) -> void:
	var now: String = Murmurs._said if Murmurs.who else ""
	if now != "" and now != _was:
		_said.append(secs_played)
		say("   %5.1f s, %4.1f after the last ended: %s (%s, %.1f m): \"%s\"" % [secs_played, secs_played - _t_end if _t_end >= 0.0 else 0.0, Murmurs.who.n, Murmurs.who.e.act if Murmurs.who.e else "-", Murmurs.who.d, now])
	if now == "" and _was != "": _t_end = secs_played
	_was = now
	if now == "" or Murmurs._drawn < Murmurs._t - 0.1 or Murmurs._t < 0.1: return      # not drawn yet as it is now
	for t: Dictionary in main.hud.names.shown: if t.a > 0.3 and t.who != Murmurs.who and Murmurs.rect.size.x > 0.0 and (t.r as Rect2).intersects(Murmurs.rect) and not _over.has(now + t.name):
		_over[now + t.name] = 1
		say("!! \"%s\" stands on the name of %s" % [now, t.name])
		await pic("name_%d" % _over.size())
	var also := {}
	if UiSays.busy(): also["a line of UiSays"] = Rect2(0, 0, 9999, 9999)
	if Play.talk != null: also["a talk"] = Rect2(0, 0, 9999, 9999)
	var R := Murmurs.rect
	if R.size.x <= 0.0: return
	var c := main.hud.size as Vector2
	if UI.quest_news: also["the plaque of a quest"] = Rect2(c.x / 2.0 - 260.0, 40.0, 520.0, 160.0)
	if main.hud.stood.size.x > 0.0 and main.hud.hint: also["what E does"] = main.hud.stood
	if Quests.tracked().size(): also["the tracked quest"] = Rect2(c.x - 20.0 - UiTracker.W, UiTracker.TOP, UiTracker.W, UiTracker.high - UiTracker.TOP)
	also["the little map"] = Rect2(c.x - 280.0, 0.0, 280.0, 300.0)
	also["the bar of six"] = Rect2(c.x / 2.0 - 330.0, c.y - 125.0, 660.0, 125.0)
	for k: String in also:
		if not (also[k] as Rect2).intersects(R): continue
		var id := k + now
		if not _over.has(id):
			_over[id] = 0
			say("!! \"%s\" stands on %s: %s on %s" % [now, k, R, also[k]] if _over.size() < 14 else "   and again on %s" % k)
			if out and _over.size() < 6: await pic("over_%d" % _over.size())
		_over[id] += 1

func _lines() -> void:
	var v := _place()
	await _comes(v, float(main.args.get("hour", "9.5")))
	for id: String in ["quest.saltvik"]: if not Play.S.quests.has(id): Play.S.quests[id] = {"s": "open", "shown": [], "day": 1}
	var t0 := secs_played
	var mins := float(main.args.get("mins", "4"))
	for s in int(main.args.get("spots", "3")):
		# where most of them are just now, and he walks up to them, stands a while, and speaks to one
		var best: Folk.Soul = null
		var most := -1
		for q: Folk.Soul in v.who:
			if Houses.room_at(q.x, q.z) != null: continue
			var n := v.who.filter(func(o: Folk.Soul) -> bool: return Vector2(o.x - q.x, o.z - q.z).length() < 8.0).size()
			if n > most:
				most = n
				best = q
		if best == null: break
		say("spot %d at %.1f o'clock: by %s with %d about" % [s, Play.S.day.t, best.n, most])
		await tp(best.x + sin(best.yaw) * 3.4, best.z + cos(best.yaw) * 3.4, best.x, best.z)
		var took := false
		for i in int(mins * 60.0 / float(main.args.get("spots", "3")) / F):
			await step()
			await _listens(v)
			if Murmurs.who and not took and Murmurs._t > 0.8:
				took = true
				look(Murmurs.who.x, Murmurs.who.z)
				await step(20)
				await pic("line_%d" % s)
			if i == 1500: UI.quest("Something found", true, [])      # a plaque comes while they talk
	for k: String in _over: say("   %d frames: %s" % [_over[k], k])
	var L := []
	for i in range(1, _said.size()): L.append(snappedf(_said[i] - _said[i - 1], 0.1))
	say("%d lines in %.1f minutes; from line to line %s" % [_said.size(), (secs_played - t0) / 60.0, L])

# ---- looked at ----

func _near() -> void:
	var v := _place()
	await _comes(v, float(main.args.get("hour", "11")))
	await secs(30.0)
	if Weather.sheltered(): say("in the wet: " + ", ".join(v.who.map(func(q: Folk.Soul) -> String: return "%s %s (%s)" % [q.n, "in" if Houses.room_at(q.x, q.z) != null else "hood up" if q.hood and q.fig.parts.has(Garb.up(q.fig.parts.keys())[0]) else "BARE", ", ".join(q.fig.parts.keys().filter(func(k: String) -> bool: return k.begins_with("head") or k.contains("ood")))])))
	var n := 0
	for q: Folk.Soul in v.who:
		if Houses.room_at(q.x, q.z) != null or n >= int(main.args.get("n", "5")): continue
		if q.st == "stay" and q.spot != null and q.spot.bed != null: continue
		await tp(q.x + sin(q.yaw + 0.5) * 3.0, q.z + cos(q.yaw + 0.5) * 3.0, q.x, q.z)
		await secs(1.0)
		look(q.x, q.z)
		main.view.yaw += float(main.args.get("aside", "0.42"))      # he himself does not hide them
		await step(20)
		say("%d: %s" % [n, _about(q)])
		await pic("near_%d" % n, {"dist": float(main.args.get("dist", "2.6")), "pitch": 0.1})
		n += 1

func _stand() -> void:
	var F_: Array = _place().p.focus
	var P := str(main.args.get("eye", "%s,%s" % [F_[0], F_[1]])).split_floats(",")
	for hour_: String in str(main.args.get("hours", "12,19")).split(","):
		Play.S.day.t = float(hour_)
		Sky3.set_kind(str(main.args.get("kind", "clear")))
		await tp(P[0], P[1], P[0], P[1] + 5.0)
		for i in 300:
			main.step(F)
			await get_tree().process_frame
		await secs(8.0)
		for i in int(main.args.get("ways", "3")):
			main.view.yaw = deg_to_rad(float(main.args.get("yaw", "0"))) + i * TAU / float(main.args.get("ways", "3"))
			await secs(0.5)
			await pic("stand_%s_%d" % [hour_, i])
		say("%s o'clock: %d within 25 m" % [hour_, Folk.list.filter(func(q: Folk.Soul) -> bool: return q.d < 25.0).size()])

## Who lies two in a bed, a child, one on a hide: from over the foot of the bed.
func _beds() -> void:
	var v := _place()
	await _comes(v, 12.0 if not main.args.has("dark") else 1.5)      # by night they have gone to bed by themselves
	if not main.args.has("dark"): for q: Folk.Soul in v.who: Folk.abed(q)
	else: for q: Folk.Soul in v.who:
		var lies := q.st == "stay" and q.spot != null and q.spot.bed != null
		if not lies: say("up at half past one: %s (%s), %s, %s" % [q.n, q.more.get("calling", q.role), q.e.act, q.st])
		elif q.fig and q.fig.held.keys().any(func(k: String) -> bool: return k != "head"): say("!! %s sleeps with %s" % [q.n, q.fig.held.keys()])
	h().visible = false
	main.hud.visible = false
	var had: Array = []
	for q: Folk.Soul in v.who:
		if q.bed == null:
			say("%s%s (%s) has nothing to lie on" % ["" if q.role in ["guard", "gateman"] else "!! ", q.n, q.role])
			continue
		var b: Dictionary = q.bed.bed
		var of: Dictionary = b.get("of", b)
		var two: Array = v.who.filter(func(o: Folk.Soul) -> bool: return o.bed != null and is_same(o.bed.bed.get("of", o.bed.bed), of))
		if had.any(func(o: Dictionary) -> bool: return is_same(o, of)): continue
		had.append(of)
		var what := "hide" if b.get("hide") else "two" if two.size() > 1 else "child" if q.more.has("child") else "one"
		say("%d %s: %s%s" % [had.size(), what, " and ".join(two.map(func(o: Folk.Soul) -> String: return "%s (%s%s)" % [o.n, o.more.get("calling", o.role), ", %d years" % o.more.child if o.more.has("child") else ""])), "" if b.get("made", Bedclothes.made(b)) else ", no fur"])
		if two.size() > 2: say("!! more than two in it")
		if had.size() > int(main.args.get("n", "8")) or out == "": continue
		await tp(of.x + sin(of.a) * 1.6, of.z + cos(of.a) * 1.6)
		for i in 90:
			main.step(F)
			await get_tree().process_frame
		main.free_eye = true
		var c := Vector3(of.x, of.y + 0.6, of.z)
		main.cam.global_position = c + Vector3(sin(of.a) * 1.9 + cos(of.a) * 0.5, 1.75, cos(of.a) * 1.9 - sin(of.a) * 0.5)
		main.cam.look_at(c - Vector3(sin(of.a), 0, cos(of.a)) * 0.45)
		main.step(F)
		await pic("bed_%02d_%s" % [had.size(), what])
		main.free_eye = false
