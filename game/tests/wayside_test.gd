extends Bot
## The meetings in the wild (src/wayside.gd):   LIGHT=1 T=280 GODOT="--headless --fixed-fps 60" sh tools/run.sh bot=wayside_test most=260 [only=deal,walks,paths,camp,herbs,boat,goats,charcoal,woodcutter,pedlar,shepherd,eels,skald,pilgrims,carter,herder,icefisher,sledge,hours,harm,his,old,cost,saved] [water=south]
## deal    four hundred days dealt out: how many a day, how far apart, where they lie
## walks   ten minutes at his run over each island there are any on, many times over: how many he meets, how far between
## paths   ten walks at his run along the ways between home's three villages, there and back: how many he meets each way
## camp    the poor family met twice, a meal given, their roof the next day, what the child gives; herbs, boat: met twice, and what is heard
## goats   her herd comes and goes with her; charcoal, woodcutter: what they were at is done the day after; pedlar: he goes on his way, halts for him, rests, and gives way to what is built on it
## shepherd, herder: as goats; carter, sledge: what they draw comes after them, stands when they stand and is gone with them; eels: she stands by water; icefisher: a hole, and he on the ice
## hours   who is there by day, by night, in rain, in winter
## harm    a blow beside them, and the day after
## his     his claim stone, a piece of his or ground he has painted: they give way
## old     a save without them, and one of a day long past
## cost    what they cost a picture, far and near
## saved   saved beside them and opened again (a run of its own: the game is opened anew)

const AT := {"pedlar": 8.4, "pilgrims": 7.6, "carter": 8.3, "sledge": 10.8}      ## the hour somebody is on the way, where eleven is not good

static var leg := ""
static var kept := {}

func play() -> void:
	if leg == "saved":
		await _saved_after()
		return
	if not want(Wayside.it != null, "there are meetings in this water"): return
	Play.S.day.t = 11.0
	var only: PackedStringArray = main.args.get("only", "deal,walks,paths,camp,herbs,boat,goats,charcoal,woodcutter,pedlar,shepherd,eels,skald,pilgrims,carter,herder,icefisher,sledge,hours,harm,his,old,cost,saved").split(",")
	for n in only:
		if Wayside.list.any(func(m: Wayside.Meet) -> bool: return m.id == n) and has_method("_" + n) or n in ["deal", "walks", "paths", "hours", "harm", "his", "old", "cost", "saved"]:
			say("---- " + n)
			_clear()
			await call("_" + n)

func meet(id: String) -> Wayside.Meet:
	for m in Wayside.list: if m.id == id: return m
	return null

## Nobody out, nothing known, the weather fair and the day young.
func _clear(day := 4) -> void:
	if Play.talk: Play.hush()
	for m in Wayside.list: if m.out: Wayside.it._gone(m)
	var turned := Wayside.list.filter(func(m: Wayside.Meet) -> bool: return m.site != null and (Wayside.mem(m.id).has("turned") or Wayside.mem(m.id).has("roof")))
	Play.S.wayside = {}
	for m: Wayside.Meet in turned:      # as it stood before he had met them
		if m.site.tree: m.site.tree.off = false
		m.site.clear()
		m.site = WaysideSets.lay(m.id, m.all[0], Wayside.mem(m.id))
	Play.S.day = {"n": day, "t": 11.0}
	Weather.set_kind("clear")
	Sky3.now.rain = 0.0
	Wayside._day = -1
	Wayside._fresh = false

## This one and no other is out today, at that one of its places; nobody has been met of late.
func _only(id: String, n := 0) -> Wayside.Meet:
	Play.S.wayside.merge({"day": int(Play.S.day.n), "water": Waters.now, "out": {id: n}, "last": -1e6}, true)
	Wayside._day = -1
	Wayside._deal()
	var m := meet(id)
	if m.out: Wayside.it._gone(m)
	m.d = 1e9
	m.held = false
	if AT.has(id) and Play.S.day.t == 11.0:
		Play.S.day.t = AT[id]
		m.way.day(m.at)
	return m

func _at(m: Wayside.Meet) -> Vector2:
	if m.way: return m.way.at()
	return m.boat.at() if m.boat and m.out and m.boat.b else Vector2(m.at.x, m.at.z)

## He comes on foot from far off, by the open side; what is written down: how far off he was when they were there, and when he was first called to.
func _come(m: Wayside.Meet, to := 5.0) -> Dictionary:
	var by := _at(m)
	var u := Vector2(sin(m.at.get("yaw", 0.0)), cos(m.at.get("yaw", 0.0)))
	var from := 230.0
	await _stand(by + u * from, by)
	var R := {"out": -1.0, "call": -1.0, "before": 0}
	while from > to:
		from -= 4.4 * F * (3.0 if from > 60.0 else 1.0)
		if m.way: by = _at(m)
		elif m.boat == null and m.out and m.v.laid and from < 40.0:      # to whoever is nearest: they go about
			var q := Wayside.nearest(m)
			if q: by = by.move_toward(Vector2(q.x, q.z), 0.2)
		var p := by + u * from
		h().p = Vector3(p.x, maxf(Land.height(p.x, p.y), 0.0) if m.boat == null else 0.4, p.y)
		h().v = Vector3.ZERO
		h().yaw = atan2(by.x - p.x, by.y - p.y)
		main.view.yaw = h().yaw
		await step()
		if m.v and m.v.task >= 0: OS.delay_msec(2)
		if m.out and R.out < 0.0: R.out = m.d
		if Wayside._calls and R.call < 0.0: R.call = m.d if m.boat else Wayside.nearest(m).d
		if m.boat and m.d < 24.0: break
	return R

func _stand(p: Vector2, to: Vector2) -> void: await tp(p.x, p.y, to.x, to.y)

func _by(q: Folk.Soul) -> void:
	await tp(q.x + sin(q.yaw) * 1.5, q.z + cos(q.yaw) * 1.5, q.x, q.z)

## The whole talk heard out; what was said.
func _talk(m: Wayside.Meet) -> Array:
	var q := Wayside.nearest(m)
	if m.boat == null: await _by(q)
	else:      # from the beach
		var by := _at(m)
		var best := Vector2(1e6, 0)
		for i in 720:
			var p := by + Vector2.from_angle(i * 0.1) * (4.0 + i * 0.06)
			if Land.height(p.x, p.y) > 0.25 and p.distance_to(by) < best.distance_to(by): best = p
		await _stand(best, by)
		await secs(0.5)
		say("   the beach is %.0f m from them: %s" % [best.distance_to(by), label()])
	await step(4)
	var l := label()
	if not (l.begins_with("Talk") or l.begins_with("Call to them")):
		want(false, "%s can be spoken to: %s" % [m.id, l])
		return []
	tap(KEY_E)
	await step(3)
	if Play.talk == null:
		want(false, "%s: E begins the talk" % m.id)
		return []
	var T: Array = Play.talk.t.duplicate()
	for i in T.size() + 1:
		if Play.talk == null: break
		tap(KEY_E)
		await step(4)
	want(Play.talk == null, "%s: the talk comes to its end (%d lines)" % [m.id, T.size()])
	await secs(1.2)
	return T

static func words(T: Array) -> Array: return T.map(func(l: Variant) -> String: return l[1] if l is Array else str(l))

## A night slept: another day, he far off, and they come out anew.
func _next_day(m: Wayside.Meet, n := 0) -> Wayside.Meet:
	var by := _at(m)
	await _stand(by + Vector2(sin(m.at.get("yaw", 0.0)), cos(m.at.get("yaw", 0.0))) * 230.0, by)
	await step(3)
	want(not m.out, "%s: gone from the world when he is far off" % m.id)
	Play.S.day.n += 1
	Play.S.day.t = 11.0
	return _only(m.id, n)

# ---------------------------------------------------------------- the rule

func _deal() -> void:
	for m in Wayside.list: for i in m.all.size():      # what lives in the wild near them, where it has its bed
		if m.all[i].has("way"): continue
		var B := Beasts.list.filter(func(b: Foe) -> bool: return not b.K.get("tame") and Vector2(b.hx - m.all[i].x, b.hz - m.all[i].z).length() < 60.0).map(func(b: Foe) -> String: return "%s %.0f m" % [b.k, Vector2(b.hx - m.all[i].x, b.hz - m.all[i].z).length()])
		say("%s %d: %s" % [m.id, i, B])
	var many := {}
	var each := {}
	var least := 1e9
	for day in 400:
		Play.S.day.n = day + 1
		Play.S.wayside.erase("out")
		if day == 200: for m in Wayside.list: Wayside.mem(m.id).met = 1      # the second half: he knows them all
		Wayside._deal()
		var P := []
		var n := 0
		for m in Wayside.list:
			if m.n < 0: continue
			n += 1
			each[m.id] = each.get(m.id, 0) + 1
			if m.at.has("way"): continue
			for p: Vector2 in P: least = minf(least, p.distance_to(Wayside._middle(m.at)))
			P.append(Wayside._middle(m.at))
		many[n] = many.get(n, 0) + 1
	want(least >= Wayside.APART, "never two near each other: %.0f m at the least; so many a day %s; each on so many days of 400 %s" % [least, many, each])
	# never on the steading's island, never by what stands
	for m in Wayside.list:
		for at: Dictionary in m.all:
			if at.has("way"): continue
			var near := 1e9
			for v in Folk._places: near = minf(near, Vector2(v.p.focus[0], v.p.focus[1]).distance_to(Vector2(at.x, at.z)) if v.p.has("focus") else 1e9)
			say("%s at %.0f, %.0f on land %d, %.0f m from the nearest village's middle" % [m.id, at.x, at.z, at.get("l", -1), near])
			if Waters.at_home(): want(Vector2(at.x, at.z).length() > 330.0, "%s is not on the first island" % m.id)

## He wanders over one island after another as the rule sees it: only the meetings are reckoned, ten times a second.
func _walks() -> void:
	var L := {}
	for m in Wayside.list: for at: Dictionary in m.all: if at.get("l", -1) >= 0: L[int(at.l)] = true
	for l: int in L:
		var all := []
		var gaps := []
		var home := []
		var none := 0
		var many := {}
		for turn in 24:
			seed(turn + 1)
			_clear(2 + turn)
			Play.S.day.t = 7.0 + turn % 9
			Play.S.played = 0.0
			Play.S.wayside.last = -1e6
			if turn % 2: for m in Wayside.list: Wayside.mem(m.id).merge({"met": 1, "day": 1}, true)
			Wayside._fresh = true
			Wayside._t = 0.0
			var isle: Land.Isle = Land.isles[l]
			var p := _dry(isle)
			var yaw := randf() * TAU
			var met := []
			for i in 6000:
				Play.S.played += 0.1
				Play.S.day.t += 0.1 / 95.0
				yaw += randfn(0.0, 0.035)
				var q := p + Vector2(sin(yaw), cos(yaw)) * 0.44
				if Land.height(q.x, q.y) < 0.35 or Land.normal(q.x, q.y).y < 0.72: yaw += 0.5
				else: p = q
				h().p = Vector3(p.x, Land.height(p.x, p.y), p.y)
				h().yaw = yaw
				Wayside.tick(0.1, h())
				for m in Wayside.list:
					while m.v and m.v.task >= 0 and not WorkerThreadPool.is_task_completed(m.v.task): OS.delay_usec(300)
					if m.out and m.begun and not met.any(func(e: Array) -> bool: return e[0] == m.id): met.append([m.id, i / 600.0])
				Wayside._calls.clear()
			all.append(met.size())
			if main.args.has("tell"): say("%d: %s" % [turn, met])
			many[met.size()] = many.get(met.size(), 0) + 1
			if met.is_empty(): none += 1
			for i in range(1, met.size()):      # those who live out there stay where they are, once he knows them: to them he goes by himself
				(home if turn % 2 and meet(met[i][0]).K.get("stays") else gaps).append(met[i][1] - met[i - 1][1])
			await get_tree().process_frame
		var sum := 0.0
		for n: int in all: sum += n
		gaps.sort()
		home.sort()
		var say_ := func(L_: Array) -> String: return "never two" if L_.is_empty() else "%.1f min at the least, %.1f in the middle (%d times)" % [L_[0], L_[L_.size() / 2], L_.size()]
		want(all.max() <= 4 and sum / 24.0 <= 1.5 and (gaps.is_empty() or gaps[0] >= 6.0), "island %d (%.0f by %.0f m): %.2f met in ten minutes, walks by how many %s; between two: %s; to those who live there and are known: %s" % [l, isle_size(l).x, isle_size(l).y, sum / 24.0, many, say_.call(gaps), say_.call(home)])

## By the trodden ways from Brynjasmark by Dagnysnes to Torstensdal, there and back after half an hour in the village, ten days; every other day he knows them all.
func _paths() -> void:
	if not Waters.at_home(): return
	var V := ["Brynjasmark", "Dagnysnes", "Torstensdal"].map(func(n: String) -> Dictionary: return Village.places.filter(func(p: Dictionary) -> bool: return p.name == n)[0])
	var L := PackedVector2Array()
	for i in V.size():
		var a := Vector2(V[i].focus[0], V[i].focus[1])
		if L.is_empty(): L.append(a)
		else: for p: Vector2 in _trodden(L[-1], a, int(V[i].l)): L.append(p)
	var long := 0.0
	for i in range(1, L.size()): long += L[i - 1].distance_to(L[i])
	var all := []
	var seen_ := []
	for turn in 10:
		seed(turn + 1)
		_clear(2 + turn)
		Play.S.day.t = 7.0 + turn
		Play.S.played = 0.0
		Play.S.wayside.last = -1e6
		if turn % 2: for m in Wayside.list: Wayside.mem(m.id).merge({"met": 1, "day": 1}, true)
		Wayside._fresh = true
		Wayside._t = 0.0
		for back in 2:
			if back:
				L.reverse()
				Play.S.day.t += 0.5
			var met := {}
			var sees := {}
			var go := 0.0
			var i := 1
			var p := L[0]
			while i < L.size():
				Play.S.played += 0.1
				Play.S.day.t += 0.1 / 95.0
				var left := 0.44
				while left > 0.001 and i < L.size():
					var to := p.move_toward(L[i], left)
					left -= p.distance_to(to)
					p = to
					if p.distance_to(L[i]) < 0.01: i += 1
				go += 0.1
				h().p = Vector3(p.x, Land.height(p.x, p.y), p.y)
				if i < L.size(): h().yaw = atan2(L[i].x - p.x, L[i].y - p.y)
				Wayside.tick(0.1, h())
				for m in Wayside.list:
					while m.v and m.v.task >= 0 and not WorkerThreadPool.is_task_completed(m.v.task): OS.delay_usec(300)
					if m.out and m.begun and not met.has(m.id): met[m.id] = snappedf(go / 60.0, 0.1)
					if m.out and m.d < 100.0: sees[m.id] = roundi(minf(m.d, sees.get(m.id, 1e9)))
				Wayside._calls.clear()
			for m in Wayside.list: m.begun = false
			all.append(met.size())
			seen_.append(sees.size())
			say("day %d %s, %.1f min: met %s; within a hundred metres %s" % [turn, "back" if back else "there", go / 60.0, met, sees])
			await get_tree().process_frame
		L.reverse()
	var sum := 0.0
	for n: int in all: sum += n
	want(all.max() <= 2, "the paths, %.0f m from the first village to the third: %.2f met on one way, %d at the most; out within a hundred metres %d at the most" % [long, sum / all.size(), all.max(), seen_.max()])

## The way between two villages as people have worn it: from one place to the next where the ground is barest.
func _trodden(a: Vector2, b: Vector2, l: int) -> PackedVector2Array:
	var n := AStarGrid2D.new()
	n.region = Rect2i(int(minf(a.x, b.x) / 2.0) - 40, int(minf(a.y, b.y) / 2.0) - 40, int(absf(a.x - b.x) / 2.0) + 80, int(absf(a.y - b.y) / 2.0) + 80)
	n.cell_size = Vector2(2, 2)
	n.update()
	var isle: Land.Isle = Land.isles[l]
	for x in range(n.region.position.x, n.region.end.x): for z in range(n.region.position.y, n.region.end.y):
		var p := Vector2(x, z) * 2.0
		if Land.height(p.x, p.y) < 0.4 or Land.normal(p.x, p.y).y < 0.75: n.set_point_solid(Vector2i(x, z))
		else: n.set_point_weight_scale(Vector2i(x, z), lerpf(8.0, 1.0, smoothstep(0.1, 0.6, Land.worn_on(isle, p.x, p.y))))
	return n.get_point_path(Vector2i((a / 2.0).round()), Vector2i((b / 2.0).round()), true)

func isle_size(l: int) -> Vector2:
	var e: Land.Isle = Land.isles[l]
	return Vector2(e.x1 - e.x0, e.z1 - e.z0)

func _dry(e: Land.Isle) -> Vector2:
	for i in 400:
		var p := Vector2(e.x0 + randf() * e.pw * e.bit, e.z0 + randf() * e.ph * e.bit)
		if Land.height(p.x, p.y) > 1.0 and Land.normal(p.x, p.y).y > 0.85: return p
	return Vector2(e.x0, e.z0)

# ---------------------------------------------------------------- met, and met again

func _twice(id: String, n := 0) -> Wayside.Meet:
	var m := _only(id, n)
	var R := await _come(m, 4.0 if m.boat == null else 20.0)
	want(m.out and R.out > Wayside.AWAY, "%s: they were there while he was still %.0f m off" % [id, R.out])
	want(R.call > 0.0 and R.call < m.K.calls + 1.0, "%s: called to at %.0f m" % [id, R.call])
	var T := words(await _talk(m))
	want(T.size() >= 2 and T.any(func(l: String) -> bool: return m.words.news.any(func(w: Dictionary) -> bool: return Wayside._parted(w.line)[1] == l)), "%s: the first talk ends in a piece of news: %s" % [id, T[-1] if T else ""])
	var again := words(await _talk(m))
	want(again.size() == 1, "%s: the same day one line more: %s" % [id, again])
	await _next_day(m, n)
	await _come(m, 4.0 if m.boat == null else 20.0)
	var T2 := words(await _talk(m))
	want(T2 and T2[-1] != (T[-1] if T else "") and T2.size() < T.size(), "%s: the next day another: %s" % [id, T2])
	want(int(Wayside.mem(id).met) == 2, "%s: met twice in what is kept: %s" % [id, Wayside.mem(id)])
	return m

func _camp() -> void:
	var m := await _twice("camp")
	Play.give("roastVenison", 2, true)
	Play.give("wood", 4, true)
	await _by(Wayside.nearest(m))
	await step(6)
	var a: Array = Play.S.slots.filter(func(s: Variant) -> bool: return s != null and s.it == "roastVenison")
	var had := Play.count("roastVenison")
	want(a.size() > 0 and Wayside._dish() == "roastVenison", "he has something to share: %s" % Wayside._dish())
	Wayside._feed(m, Wayside.nearest(m), Wayside._dish())
	want(Play.talk != null and words(Play.talk.t) == words(m.words.meal.map(func(l: String) -> Array: return ["", Wayside._parted(l)[1]])), "they thank him for it")
	for i in 5:
		if Play.talk: tap(KEY_E)
		await step(4)
	await secs(9.0)
	want(Play.count("roastVenison") == had - 1 and m.souls.any(func(q: Folk.Soul) -> bool: return q.e.act == "meal"), "one dish is gone and they sit down to it: %s" % [m.souls.map(func(q: Folk.Soul) -> String: return q.e.act)])
	want(Wayside._dish() != "" and not _offers("Share"), "nor is it asked of him again")
	await _next_day(m)
	await _come(m)
	want(Wayside.mem("camp").has("roof") and m.site.things.any(func(t: Things.Thing) -> bool: return t != null and t.name == "leanTo"), "the day after there is a better roof")
	var T := words(await _talk(m))
	want(T and T[0] == Wayside._parted(m.words.roof[0])[1], "and they say so: %s" % [T])
	want(Play.count("tusk") == 1 and Wayside.mem("camp").has("gave"), "the child has given him what she found: %d" % Play.count("tusk"))
	var n := Play.count("tusk")
	await _talk(m)
	want(Play.count("tusk") == n, "once and no more")

func _offers(w: String) -> bool: return label().begins_with(w)

func _herbs() -> void:
	for n in meet("herbs").all.size():
		_clear()
		await _twice("herbs", n)

func _boat() -> void:
	for n in meet("boat").all.size():
		_clear()
		var m := await _twice("boat", n)
		var b := m.boat.b
		want(absf(b.y - Waves.level(b.x, b.z)) < 0.6, "she lies in the waves: %.2f over them" % (b.y - Waves.level(b.x, b.z)))
		# of an evening they row home
		Play.S.day.t = 19.5
		var from := m.boat.at()
		var t := 0.0
		var B: Array = m.at.get("berth", [])
		var berth := Vector2(B[0], B[1]) if B else Vector2.INF
		var under := 0      # her keel, or either of them in her, under the boards of a jetty
		var wet := 0        # and one of them in the water, or in the air
		while m.out and not m.boat.ashore() and t < 200.0:
			var at := m.boat.at()
			await _stand(at + (Vector2(0, 40).rotated(t * 0.01) if at.distance_to(berth) > 45.0 else Vector2(-30, 0)), at)
			await step(6)
			t += (6 + 6) * F
			under += m.boat.b._over(m.boat.at(), Vector2(sin(m.boat.b.yaw), cos(m.boat.b.yaw)))
			for i in 2: if m.boat.foot[i] >= 0.0 and (m.souls[i].y < m.boat.b.y - 0.3 or m.souls[i].y > 1.4): wet += 1
			if m.out and Land.height(m.boat.b.x, m.boat.b.z) > 0.1:
				want(false, "she does not row ashore: %.0f, %.0f" % [m.boat.b.x, m.boat.b.z])
				return
		want(m.boat.ashore() and m.boat.at().distance_to(berth) < 0.6 and under == 0 and wet == 0, "of an evening they row home: %.0f m in %.0f s, she lies %.1f m from her place, %d times under the boards, %d out of place" % [from.distance_to(m.boat.at()), t, m.boat.at().distance_to(berth), under, wet])
		var low := INF
		for go in 24:
			await _stand(berth + Vector2(-30, 0), berth)
			await step(60)
			for q in m.souls: if q.fig.visible: low = minf(low, q.y - maxf(0.0, Land.height(q.x, q.z)))
		var in_ := m.souls.map(func(q: Folk.Soul) -> float: return berth.distance_to(Vector2(q.x, q.z)))
		want(low > -0.1 and in_.min() > 14.0 and m.boat.body.visible, "and go in to the village, by the boards: %s m from her now, never under %.2f; she lies there" % [in_.map(func(l: float) -> int: return int(l)), low])
		await _stand(berth + Vector2(0, 260), berth + Vector2(0, 400))
		await step(60)
		want(not m.out and not m.boat.body.visible, "and is gone when nobody sees her")

func _goats() -> void: await _herds("goats", 17.6)
func _shepherd() -> void:
	await _herds("shepherd", 19.0)
	_clear()
	var m := _only("shepherd")
	await _come(m)
	var d: Pets.Pet = m.dog
	want(d != null and d.fig.visible and Vector2(d.x - m.at.x, d.z - m.at.z).length() < 26.0, "Moss is with him, and out: %s" % [d.fig.visible if d else null])
	await _next_day(m)
	want(not d.fig.visible, "and gone when he is")
func _herder() -> void: await _herds("herder", 17.8)

func _herds(id: String, eve: float) -> void:
	for n in meet(id).all.size():
		_clear()
		var m := await _twice(id, n)
		var L := m.herd.L.duplicate()
		want(L.size() == m.K.herd[1] and L.all(func(b: Foe) -> bool: return b.alive and Vector2(b.p.x - m.at.x, b.p.z - m.at.z).length() < 26.0), "%d beasts about her: %s" % [L.size(), L.map(func(b: Foe) -> float: return snappedf(Vector2(b.p.x - m.at.x, b.p.z - m.at.z).length(), 0.1))])
		want(L.all(func(b: Foe) -> bool: return absf(b.p.y - Land.height(b.p.x, b.p.z)) < 0.6), "all of them on the ground")
		Play.S.day.t = eve      # down again
		await secs(40.0)
		if m.out and m.souls[0].st != "gone":
			var q := m.souls[0]
			var far := m.herd.L.map(func(b: Foe) -> float: return Vector2(b.p.x - q.x, b.p.z - q.z).length())
			want(Vector2(q.x - m.at.x, q.z - m.at.z).length() > 12.0 and far.min() < 9.0, "she goes home, %.0f m on her way, they after her: %s" % [Vector2(q.x - m.at.x, q.z - m.at.z).length(), far.map(func(x: float) -> float: return snappedf(x, 0.1))])
		await _stand(Vector2(m.at.x + 230.0, m.at.z), Vector2(m.at.x, m.at.z))
		await step(6)
		want(not m.out and L.all(func(b: Variant) -> bool: return not is_instance_valid(b) or not b in Beasts.list), "and are gone with her")

func _charcoal() -> void:
	var m := _only("charcoal")
	want(m.site != null and m.site.fixed.size() == 3, "his heap stands there and smokes though he has not been met")
	await _twice("charcoal")
	want(m.site.fixed.size() == 1 and (m.site.fixed[0] as MeshInstance3D).material_override == WaysideMore.blue(), "the day after it smokes blue: %d" % m.site.fixed.size())
	var hut := m.site.to(-4.35, -2.35)
	var was: Vector3 = h().p
	want(m.site.solids.all(func(q: Array) -> bool: return Things.is_solid(q)) and hut.distance_to(Vector2(was.x, was.z)) > 0.5, "one does not go through his hut")

func _woodcutter() -> void:
	var m := _only("woodcutter")
	await _come(m)
	for i in 200:
		if m.site.cuts < 0: break
		OS.delay_msec(10)
		await step()
	var g: Dictionary = m.site.tree
	want(g and not g.off and Things.it.carved.size() == 1, "she stands, with a mouth in her")
	await _twice("woodcutter")
	want(m.site.down and g.off and Things.it.carved.is_empty() and m.site.things.any(func(t: Things.Thing) -> bool: return t != null and t.name == "way_oak"), "the day after she lies there")
	want(not Play.S.gone.has(g.id), "and nobody says the hero felled her")

func _eels() -> void:
	var m := await _twice("eels")
	var by: Array = m.site.spots.filter(func(e: Array) -> bool: return e[0] == "mud")
	var wet := func(e: Array) -> bool:
		var u := Vector2(sin(e[1].yaw), cos(e[1].yaw))
		return range(4, 20).any(func(i: int) -> bool: return Land.fresh(e[1].x + u.x * i * 0.1, e[1].z + u.y * i * 0.1) != null and Land.height(e[1].x + u.x * i * 0.1, e[1].z + u.y * i * 0.1) < Land.fresh(e[1].x + u.x * i * 0.1, e[1].z + u.y * i * 0.1) - 0.1)
	want(by.size() == 3 and by.all(wet), "her fork goes into water from all of her three places")

func _skald() -> void: await _twice("skald")
func _pilgrims() -> void:
	await _twice("pilgrims")
	await _goes("pilgrims")

func _carter() -> void:
	await _twice("carter")
	await _goes("carter")
	await _drawn("carter")

func _sledge() -> void:
	await _twice("sledge")
	await _goes("sledge")
	await _drawn("sledge")

func _goes(id: String) -> void:
	_clear()
	var m := _only(id)
	await _come(m, 30.0)
	var a := _at(m)
	for i in 8:
		await _stand(_at(m) + Vector2(0, 30), _at(m))
		await secs(1.0)
	want(_at(m).distance_to(a) > 5.0, "%s: on the way: %.1f m in eight seconds, %s" % [id, _at(m).distance_to(a), m.way.mode])

## What is drawn is behind who draws it, on the ground, all the while; it halts with him, and goes when he goes.
func _drawn(id: String) -> void:
	_clear()
	var m := _only(id)
	await _come(m, 26.0)
	var c := m.way.cart
	want(c != null and c.body != null and c.body.visible, "%s: something is drawn" % id)
	var worst := 0.0
	var off := 0.0
	for i in 40:
		await _stand(_at(m) + Vector2(0, 26), _at(m))
		await secs(0.4)
		var p := c.body.global_position
		worst = maxf(worst, Vector2(c.bears.x - m.souls[0].x, c.bears.y - m.souls[0].z).length())
		off = maxf(off, absf(p.y - Land.height(p.x, p.z)))
	want(worst < c.K.long + 1.6 and off < 0.35, "%s: never farther behind than %.1f m, never more than %.2f m off the ground" % [id, worst, off])
	await _by(m.souls[0])
	await secs(1.6)
	var was := c.body.global_position
	await secs(1.8)
	want(c.body.global_position.distance_to(was) < 0.12, "%s: it stands when he stands to talk (%.2f m)" % [id, c.body.global_position.distance_to(was)])
	var o := c.ox
	await _next_day(m)
	want(not c.body.visible and c.ox == null and (o == null or not is_instance_valid(o) or not o in Beasts.list), "%s: gone with him" % id)
	if o == null: return
	_clear()
	m = _only(id)
	Play.S.day.t = 9.2      # he sits on his stone (the plan: the look's first line says it)
	m.way.day(m.at)
	await _come(m, 9.0)
	await secs(8.0)
	var turned := absf(angle_difference(c.ox.yaw, atan2(c.hitch.x - c.bears.x, c.hitch.y - c.bears.y))) if c.ox else 9.0
	want(m.way.mode == "rests" and turned < 0.3, "%s: while he %s she stands between the shafts (%.2f)" % [id, m.way.mode, turned])

func _icefisher() -> void:
	for n in meet("icefisher").all.size():
		_clear()
		await secs(14.0)      # the lakes' ice is laid some time after the start
		var m := await _twice("icefisher", n)
		var q := m.souls[0]
		var y: float = Land.fresh(q.x, q.z)
		want(q.sits and q.y > y and q.y < y + 0.7, "he sits on the ice, %.2f m over its water" % (q.y - y))
		var at := m.site.to(0.0, 0.96)
		want(Ice.in_hole(at.x, at.y), "a hole before him")
		await tp(at.x + 0.8, at.y + 1.5, at.x, at.y)
		await secs(2.0)
		want(h().p.y > y - 0.05 and absf(h().p.y - y) < 0.7, "the ice bears whoever comes: %.2f" % (h().p.y - y))

func _pedlar() -> void:
	var m := await _twice("pedlar")
	_clear()
	m = _only("pedlar")
	await _come(m, 30.0)
	var a := _at(m)
	for i in 8:
		await _stand(_at(m) + Vector2(0, 30), _at(m))
		await secs(1.0)
	want(_at(m).distance_to(a) > 7.0, "he goes on his way: %.1f m in eight seconds, %s" % [_at(m).distance_to(a), m.way.mode])
	Play.S.day.t = 9.6
	_only("pedlar")
	m.way.day(m.at)
	await _come(m, 24.0)
	want(m.way.mode == "rests" and m.souls[0].sits and m.way.laid.size() == 3, "he rests on his stone, his wares before him: %s, %d things" % [m.way.mode, m.way.laid.size()])
	Play.S.day.t = 10.5
	m.way.t = 80.0
	await secs(4.0)
	want(m.way.mode == "goes" and m.way.laid.is_empty(), "and takes it all up and goes on: %s" % m.way.mode)
	# what is built on his way
	Wayside.it._gone(m)
	var L: Array = m.all[0].way
	var p: Array = L[L.size() * 2 / 3]
	var o: Variant = Build.place("chest", p[0], Land.height(p[0], p[1]), p[1])
	want(o != null, "a chest set down on his way")
	m.way.day(m.at)
	want(m.way.L.size() < L.size() and (m.way.L.is_empty() or range(m.way.L.size()).all(func(i: int) -> bool: return m.way.L[i].distance_to(Vector2(p[0], p[1])) > 1.0)), "he goes no farther than to it: %d of %d points" % [m.way.L.size(), L.size()])
	if o: Build.take(o)

# ---------------------------------------------------------------- when they are not there

func _hours() -> void:
	var own: String = Play.S.season
	for q: Array in [["shepherd", 11.0, "summer", "rain", true], ["shepherd", 21.0, "summer", "clear", false], ["eels", 6.0, "summer", "rain", true], ["eels", 11.0, "winter", "clear", false], ["skald", 11.0, "summer", "clear", true], ["skald", 11.0, "summer", "rain", false],
			["pilgrims", 7.6, "summer", "rain", true], ["pilgrims", 21.0, "summer", "clear", false], ["carter", 8.3, "winter", "clear", true], ["carter", 20.0, "summer", "clear", false],
			["herder", 11.0, "winter", "snow", true], ["herder", 21.5, "winter", "clear", false], ["icefisher", 11.0, "winter", "snow", true], ["icefisher", 21.5, "winter", "clear", false], ["sledge", 10.8, "winter", "snow", true], ["sledge", 22.0, "winter", "clear", false],
			["camp", 11.0, "summer", "clear", true], ["camp", 23.5, "summer", "clear", true], ["camp", 11.0, "summer", "rain", true], ["herbs", 11.0, "summer", "clear", true], ["herbs", 21.0, "summer", "clear", false],
			["herbs", 11.0, "summer", "rain", true], ["boat", 9.0, "summer", "clear", true], ["boat", 22.0, "summer", "clear", false], ["boat", 9.0, "summer", "rain", false], ["boat", 9.0, "winter", "clear", false], ["camp", 11.0, "winter", "clear", false], ["herbs", 11.0, "winter", "clear", false],
			["goats", 11.0, "summer", "clear", true], ["goats", 20.0, "summer", "clear", false], ["goats", 11.0, "winter", "clear", false], ["charcoal", 23.5, "summer", "clear", true], ["charcoal", 11.0, "summer", "rain", true], ["charcoal", 11.0, "winter", "clear", false],
			["woodcutter", 11.0, "winter", "clear", true], ["woodcutter", 20.0, "summer", "clear", false], ["pedlar", 8.4, "summer", "rain", true], ["pedlar", 20.0, "summer", "clear", false], ["pedlar", 8.4, "winter", "clear", true]]:
		if meet(q[0]) == null: continue
		_clear()
		Play.S.day.t = q[1]
		Play.S.season = q[2]
		Weather.set_kind(q[3])
		await step(4)
		var m := _only(q[0])
		await _come(m, 60.0)
		want(m.out == q[4], "%s at %.1f in %s, %s: %s (%s)" % [q[0], q[1], q[2], q[3], "there" if m.out else "not there", "rain %.1f" % Sky3.now.rain])
		if m.out and m.boat == null:
			await _come(m, 9.0)
			await secs(24.0)
			var how := m.souls.map(func(s: Folk.Soul) -> String: return "%s %s%s" % [s.n, "abed" if Wayside.abed(s) else s.e.act, " (sits)" if s.sits else ""])
			if q[1] > 23.0: want(Wayside._asleep(m) and not _offers("Talk"), "asleep, and not to be woken: %s" % [how])
			else: say("   %s" % [how])
	Weather.set_kind("clear")
	for id: String in ["camp", "charcoal"]:      # what is left of them in winter, and in spring again
		if meet(id) == null: continue
		var bare := []
		for year: String in ["summer", "winter", "spring"]:
			Play.S.season = year
			await step(4)
			var m := _only(id)
			var S := m.site
			var away := year == "winter"
			var l := Land.land_at(S.x, S.z)
			var sum := 0
			for k: int in S.turf: sum += l.paint[k]
			bare.append(sum)
			want(S.empty == away and S.burns.is_empty() and S.fixed.all(func(f: Node3D) -> bool: return f.visible != away) and S.theirs.size() > 4 and S.theirs.all(func(t: Things.Thing) -> bool: return (Things.off[Things._g(t)] & 1 == 1) == away), "%s in %s: %s of what is theirs is %s" % [id, year, S.theirs.size(), "gone with them" if away else "there"])
		want(bare[1] < bare[0] * 0.6 and bare[2] == bare[0], "%s: turf and snow over their trodden ground in winter, bare again in spring: %s" % [id, bare])
	Play.S.season = own
	await step(4)

func _harm() -> void:
	for id: String in Wayside.list.map(func(e: Wayside.Meet) -> String: return e.id):
		if id == "boat": continue
		_clear()
		var m := _only(id)
		await _come(m)
		await _talk(m)
		var q := Wayside.nearest(m)
		await _by(q)
		look(q.x, q.z)
		h().yaw = main.view.yaw
		var hp := m.souls.size()
		Play.S.hand = 0
		Play.S.slots[0] = {"it": "woodSword", "n": 1}
		Play.wear()
		await step(10)
		click()
		await secs(0.8)
		if m.goes == 0.0 and m.way and Folk.near(h().p) != null:
			say("   %s is in a village just now, among others: nobody runs there from him alone" % id)
			continue
		if m.goes == 0.0: say("   hunted %s, folk near %s, blow %s, beasts within 30 m: %s" % [Fight.hunted(9.0), Folk.near(h().p) != null, h().one, Beasts.list.filter(func(b: Foe) -> bool: return b.p.distance_to(h().p) < 30.0).map(func(b: Foe) -> String: return "%s %.0f %s" % [b.k, b.p.distance_to(h().p), b.st])])
		want(m.goes > 0.0 and int(Wayside.mem(id).get("fled", -1)) == int(Play.S.day.n), "%s: a blow beside them and they go (%.1f s on their way)" % [id, m.goes])
		var far := m.souls.map(func(s: Folk.Soul) -> float: return Vector2(s.x - h().p.x, s.z - h().p.z).length())
		await secs(5.0)
		var now := m.souls.map(func(s: Folk.Soul) -> float: return 99.0 if s.st == "gone" else Vector2(s.x - h().p.x, s.z - h().p.z).length())
		want(range(hp).all(func(i: int) -> bool: return now[i] > far[i] + 3.0), "%s: all of them away from him: %s, five seconds later %s" % [id, far.map(func(x: float) -> float: return snappedf(x, 0.1)), now.map(func(x: float) -> float: return snappedf(x, 0.1))])
		want(not _offers("Talk") or m.way != null, "and none to talk with: " + label())      # (he may be in a village, among others)
		await secs(30.0)
		want(not m.out or m.souls.all(func(s: Folk.Soul) -> bool: return s.d > 60.0), "%s: gone or far off after half a minute: %s" % [id, m.souls.map(func(s: Folk.Soul) -> String: return "%s %.0f m" % [s.st, s.d])])
		await _next_day(m)
		await _come(m)
		want(m.out and not (await _talk(m)).is_empty(), "%s: the day after they are there and speak with him" % id)

func _his() -> void:
	for id: String in ["camp", "herbs", "shepherd", "eels", "herder"]:
		if meet(id) == null: continue
		for how: String in ["a piece", "painted ground"]:
			_clear()
			var m := meet(id)
			var at: Dictionary = m.all[0]
			want(Wayside._free(at), "%s: free at first" % id)
			var paint := Land.painted()
			var o: Variant = null
			if how == "a piece":
				var p := Vector2(at.x + 12.0, at.z + 6.0)
				o = Build.place("chest", p.x, Land.height(p.x, p.y), p.y)
				want(o != null, "a chest set down there")
			else: Land.paint(at.x + 6.0, at.z - 4.0, 1.6, "gravel")
			want(not Wayside._free(at), "%s: %s of his within %.0f m, and the place is his" % [id, how, Wayside.ROOM])
			if o:
				_only(id)
				await _come(m, 30.0)
				want(not m.out, "%s: nobody comes there" % id)
				Build.take(o)
				await step(3)
			Land.paint_back(paint)

func _old() -> void:
	var d: Dictionary = str_to_var(var_to_str(Play.S))
	d.erase("wayside")
	Play.take_over(d)
	want(Play.S.wayside == {}, "a save from before them has none")
	Wayside._day = -1
	await step(5)
	want(Play.S.wayside.has("out"), "and gets its day dealt: %s" % [Play.S.wayside.get("out")])
	Play.S.wayside = {"day": 1, "water": "nowhere", "out": {"camp": 0, "nobody": 3, "herbs": 77}, "of": {"nobody": {"met": 3}}}
	Wayside._day = -1
	await step(5)
	want(Play.S.wayside.water == Waters.now, "one of another water's day is dealt anew")
	Play.S.wayside.out = {"nobody": 3, "herbs": 77}
	Wayside._day = -1
	await step(5)
	want(meet("herbs") == null or meet("herbs").n == -1, "a place there is no longer: nobody comes")

func _cost() -> void:
	for id in Wayside.list.map(func(m: Wayside.Meet) -> String: return m.id):
		_clear()
		var m := _only(id)
		var by_ := _at(m)
		h().p = Vector3(by_.x + 150.0, 2.0, by_.y)
		var worst := 0.0
		for i in 200:      # the one picture in which their ground is laid
			var t0 := Time.get_ticks_usec()
			Wayside.tick(1.0 / 60.0, h())
			worst = maxf(worst, (Time.get_ticks_usec() - t0) / 1000.0)
			if m.out and (m.way or m.boat or m.v.laid): break
			OS.delay_msec(5)
		say("   %s: they come out in %.1f ms at the most in one picture" % [id, worst])
		await _come(m, 8.0 if m.boat == null else 22.0)
		await secs(3.0)
		var t := Time.get_ticks_usec()
		for i in 600: Wayside.tick(1.0 / 60.0, h())
		var near := (Time.get_ticks_usec() - t) / 600.0
		var by := _at(m)
		await _stand(by + Vector2(0, 260), by)
		await step(4)
		t = Time.get_ticks_usec()
		for i in 600: Wayside.tick(1.0 / 60.0, h())
		var far := (Time.get_ticks_usec() - t) / 600.0
		want(far < 60.0 and near < 1000.0, "%s: %.0f millionths of a second a picture beside them, %.0f from afar" % [id, near, far])

# ---------------------------------------------------------------- kept

func _saved() -> void:
	var id: String = "camp" if meet("camp") else "shepherd" if meet("shepherd") else Wayside.list[0].id
	var m := _only(id)
	await _come(m)
	await _talk(m)
	if id == "camp":
		Play.give("roastVenison", 1, true)
		Wayside._feed(m, Wayside.nearest(m), "roastVenison")
		Play.hush()
	await step(5)
	Play.S.day.n += 1
	kept = {"id": id, "of": var_to_str(Wayside.mem(id)), "pos": [h().p.x, h().p.z]}
	leg = "saved"
	Play.trial = true
	Play.slot = 73
	Play.save()
	Main.pending = {"slot": 73}
	get_tree().reload_current_scene()

func _saved_after() -> void:
	leg = ""
	await step(10)
	var m := meet(kept.id)
	want(m != null and int(Wayside.mem(m.id).met) == 1, "opened again he has met them: %s" % [Wayside.mem(m.id)])
	if m.id != "camp":
		if not m.out and m.at.is_empty(): m = _only(m.id)      # a new day, dealt anew: it need not be theirs
		for i in 40:
			if m.out and m.v.laid: break
			OS.delay_msec(20)
			await step(2)
		await _next_day(m)
		await _come(m)
		var again := words(await _talk(m))
		want(again and m.words.again.any(func(l: String) -> bool: return Wayside._parted(l)[1] == again[0]), "%s: and is known again: %s" % [m.id, again])
		return
	want(Wayside.mem("camp").has("fed"), "and fed them")
	for i in 60:
		if m.out and m.v.laid: break
		OS.delay_msec(20)
		await step(2)
	want(m.out and m.souls.all(func(q: Folk.Soul) -> bool: return q.fig.visible), "and they are there about him at once")
	want(Wayside.mem("camp").has("roof"), "with the roof of the day after")
	var T := words(await _talk(m))
	want(T and T[0] == Wayside._parted(m.words.roof[0])[1], "of which they tell him: %s" % [T])
