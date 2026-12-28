extends "res://tests/wayne.gd"
## Wayne, QA: chapter 1 as a player lives it, with the bag and the clothes the first island left him (the save of `wayne cross`). He walks and rows every way himself, fights every
## fight with keys and mouse and sees a blow coming a third of a second late; nothing is given him, nobody heals him, and no hour is moved but by sleep. In legs, each from where the last saved:
##   sh tools/play.sh wayne1 village C:/folder [every=12] [react=0.33] [from=101 to=102]
## After each it tells how far he went, who hurt him, and how long nothing happened. The saves are user://trial_saves/101.save and on, never the player's.

const WAYS := ["village", "errand", "cave", "wolf", "blot", "salt", "stone", "house", "sail", "flax", "pines", "loom", "fish", "ship", "out"]
const FIRST := 100

var react := 0.33         ## so late he does something about a blow he sees
var metres := 0.0
var rowed := 0.0
var hurt := {}            ## health lost, by whom
var falls := []
var seen_ := []           ## what he came upon on the way
var _was := Vector3.ZERO
var _hp := 100.0
var _down := false
var _sig := 0
var _met := {}
var _t_do := 0.0          ## when he last did something, and when he last saw something
var _t_see := 0.0
var _most := {"do": [0.0, ""], "see": [0.0, ""]}

func play() -> void:
	every = float(main.args.get("every", "12"))
	frame = int(main.args.get("frame", "6"))
	react = float(main.args.get("react", "0.33"))
	var leg: String = main.args.get("only", "village")
	var i := maxi(0, WAYS.find(leg))
	Play.trial = true
	if not opened:
		opened = true
		main.load_game(int(main.args.get("from", 79 if i == 0 else FIRST + i)))
		return
	Play.slot = FIRST + 50 + i
	_was = h().p
	_hp = Play.S.hp
	say("== %s: day %d, %.1f o'clock, %s, health %.0f; bag %s; worn %s; quests %s" % [leg, Play.S.day.n, Play.S.day.t, Play.S.season, Play.S.hp, bag(), Play.S.gear.values(), _open()])
	await secs(1.0)
	await idle()
	await call("leg_" + leg)
	Play.slot = int(main.args.get("to", FIRST + i + 1))
	Play.save()
	_gap("do", _t_do)
	_gap("see", _t_see)
	say("-- %s: %.1f minutes; on foot %.0f m, rowed %.0f m; hurt by %s; fell %s; day %d, %.1f o'clock, health %.0f" % [leg, secs_played / 60.0, metres, rowed, hurt, falls, Play.S.day.n, Play.S.day.t, Play.S.hp])
	say("-- longest with nothing to do or take: %.0f s %s; with nothing even seen: %.0f s %s" % [_most.do[0], _most.do[1], _most.see[0], _most.see[1]])
	say("-- on the way: %s" % [seen_])
	say("saved %d: %s; worn %s; quests %s" % [Play.slot, bag(), Play.S.gear.values(), _open()])

# ---- what is kept count of ----

func step(n := 1) -> void:
	for i in n:
		main.step(F)
		secs_played += F
		_n += 1
		_note()
		if _n % frame == 0: await get_tree().process_frame
		if every > 0.0 and secs_played >= _next and not _shooting:
			_next = secs_played + every
			await eye()

func _note() -> void:
	var p: Vector3 = h().p
	var d := Vector2(p.x - _was.x, p.z - _was.z).length()
	if d < 3.0:
		if Play.S.aboard: rowed += d
		else: metres += d
	_was = p
	if Play.S.hp < _hp - 0.4:
		var l := _foes(30.0)
		var who: String = l[0].k if l else "no one"
		hurt[who] = hurt.get(who, 0.0) + _hp - Play.S.hp
	_hp = Play.S.hp
	if h().down and not _down:
		var l := _foes(30.0)
		falls.append("%.1f min, %s" % [secs_played / 60.0, l.map(func(b): return "%s %.0f" % [b.k, b.hp])])
		say("** he falls, to %s, at %.0f, %.0f" % [l.map(func(b): return "%s with %.0f left" % [b.k, b.hp]), p.x, p.z])
	_down = h().down
	if _n % 15: return
	var c := 0
	for s in Play.S.slots: if s: c += s.n
	var sig := hash([Play.S.did.size(), Play.S.quests.size(), c, Play.S.held.size(), Play.S.c1.size(), Play.S.seen.size(), Build.pieces.size(), Play.S.arrows, Play.S.gear.size()])
	if sig != _sig or Play.talk != null or Fight.hunted(20.0) or UI.is_open() != "":
		_sig = sig
		_gap("do", _t_do)
		_gap("see", _t_see)
		_t_do = secs_played
		_t_see = secs_played
	var to: float = main.view.yaw
	for q in Beasts.list + Folk.list:
		if q.d > 32.0 or _met.has(q) or q is Foe and not q.alive or absf(angle_difference(to, atan2(q.x - p.x, q.z - p.z))) > 0.9: continue
		_met[q] = true
		var n: String = q.k if q is Foe else q.n
		seen_.append("%s %.1f" % [n, secs_played / 60.0])
		_gap("see", _t_see)
		_t_see = secs_played

func _gap(k: String, from: float) -> void:
	var g := secs_played - from
	if g > _most[k][0]: _most[k] = [g, "to %.1f min at %.0f, %.0f" % [secs_played / 60.0, h().p.x, h().p.z]]

func _foes(within: float) -> Array:
	var l: Array = Beasts.list.filter(func(b): return b.alive and b.K.has("foe") and b.d < within and not b.calm() and not b.st in ["flee", "leave"])
	l.sort_custom(func(a, b): return a.d < b.d)
	return l

# ---- his ways ----

## The way a man with the map would take: round water, houses and what is too steep. sea: the boat's.
func _plan(a: Vector2, b: Vector2, sea := false, blocked := []) -> Array:
	var far := a.distance_to(b)
	var s := 8.0 if sea else 2.0 if far < 160.0 else 3.0
	var r := Rect2(a, Vector2.ZERO).expand(b).grow(minf(280.0, 90.0 + far * 0.4) if sea else minf(110.0, 25.0 + far * 0.35))
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, ceili(r.size.x / s), ceili(r.size.y / s))
	g.cell_size = Vector2(s, s)
	g.offset = r.position
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for j in g.region.size.y:
		for i in g.region.size.x:
			var x := r.position.x + i * s
			var z := r.position.y + j * s
			var c := Vector2i(i, j)
			var k := Land.coast(x, z)
			if sea:
				if k > -4.5: g.set_point_solid(c)
				elif k > -14.0: g.set_point_weight_scale(c, 1.6)
				continue
			if k < 1.0:
				if k < -6.0: g.set_point_solid(c)
				else: g.set_point_weight_scale(c, 4.0)
				continue
			var y := Land.height(x, z)
			var up := Vector2(Land.height(x + 1.0, z) - y, Land.height(x, z + 1.0) - y).length()
			if up > 1.05 or not main.clear(x, z) or blocked.any(func(q): return q.distance_to(Vector2(x, z)) < 2.5): g.set_point_solid(c)
			else:
				var w = Land.fresh(x, z)
				g.set_point_weight_scale(c, 1.0 + up * 2.5 + (3.0 if w != null and w - y > 0.5 else 0.0))
	var at := func(q: Vector2) -> Vector2i:
		var c := Vector2i(((q - r.position) / s).round()).clamp(Vector2i.ZERO, g.region.size - Vector2i.ONE)
		for n in 12:      # the nearest open square
			for dx in range(-n, n + 1):
				for dy in range(-n, n + 1):
					var e := c + Vector2i(dx, dy)
					if maxi(absi(dx), absi(dy)) == n and g.is_in_boundsv(e) and not g.is_point_solid(e): return e
		return c
	var path := Array(g.get_point_path(at.call(a), at.call(b), true))
	# only its corners
	var out_ := []
	for i in path.size():
		if i == 0: continue
		if i < path.size() - 1 and out_ and (path[i] - out_[-1]).length() < s * 5.0 and absf((path[i + 1] - path[i]).angle_to(path[i] - path[i - 1])) < 0.1: continue
		out_.append(path[i])
	return out_

## Goes there on foot, looking where he goes, running while he has breath, taking what he passes. What comes at him is fought. True if he got there.
func walk(x: float, z: float, r := 2.0, most := 240.0, take := true) -> bool:
	var blocked := []
	var t0 := secs_played
	while secs_played - t0 < most and not h().down:
		var way := _plan(Vector2(h().p.x, h().p.z), Vector2(x, z), false, blocked)
		way.append(Vector2(x, z))
		var jam := 0
		for i in way.size():
			var q: Vector2 = way[i]
			var least := r if i == way.size() - 1 else 1.8
			var was: Vector3 = h().p
			var t := 0.0
			while dist(q.x, q.y) > least and secs_played - t0 < most and not h().down:
				if dist(x, z) <= r: break
				if _foes(12.0):
					_stop()
					await brawl()
					if h().down: return false
				var to := atan2(q.x - h().p.x, q.y - h().p.z)
				main.view.yaw = lerp_angle(main.view.yaw, to, 0.13)
				key(KEY_W)
				key(KEY_SHIFT, Fight.carrying() == null and (Play.S.st > 70.0 or main.hands.k.shift > 0.0 and Play.S.st > 22.0))
				if take and Fight.carrying() == null and Play.what() and Play.what().has("g") and not Play.what().g.k in ["loose"]: tap(KEY_E)
				await step()
				t += F
				if fmod(t, 0.8) < F:
					if (h().p - was).length() < 0.7:
						jam += 1
						var s := KEY_A if randf() < 0.5 else KEY_D
						key(s)
						if randf() < 0.5: tap(KEY_SPACE)
						await secs(0.5 + randf() * 0.5)
						key(s, false)
						if jam > 3:
							say("   held up at %.0f, %.0f on the way to %.0f, %.0f: %s" % [h().p.x, h().p.z, x, z, label()])
							await eye("heldup")
							blocked.append(Vector2(h().p.x, h().p.z) + Vector2(sin(to), cos(to)) * 1.5)
							break
					was = h().p
			if jam > 3 or dist(x, z) <= r: break
		_stop()
		if dist(x, z) <= r: return true
	_stop()
	await step(2)
	if dist(x, z) > r: say("!! not at %.0f, %.0f after %.0f s but at %.0f, %.0f" % [x, z, secs_played - t0, h().p.x, h().p.z])
	return dist(x, z) <= r

func _stop() -> void:
	for k in [KEY_W, KEY_S, KEY_A, KEY_D, KEY_SHIFT]: key(k, false)

## To his boat, and in her to the shore nearest a place.
func row(x: float, z: float, most := 420.0, hard := true) -> bool:
	var bo = Boat.at()
	if not Play.S.aboard:
		if not await walk(bo.x, bo.z, 2.7): return false
		look(bo.x, bo.z)
		await step(5)
		if not await use("Take the oars"):
			say("!! cannot board: %s at %.1f m" % [label(), dist(bo.x, bo.z)])
			return false
		await secs(1.0)
	var t0 := secs_played
	var from := Vector2(bo.x, bo.z)
	var way := _plan(from, Vector2(x, z), true)
	say("   by boat to %.0f, %.0f: %.0f m as the gull flies" % [x, z, from.distance_to(Vector2(x, z))])
	var top := 0.0
	key(KEY_W)
	if hard: key(KEY_SHIFT)
	for i in way.size() + 1:
		var last := i == way.size()
		var q: Vector2 = Vector2(x, z) if last else way[i]
		while Play.S.aboard and secs_played - t0 < most and (last or Vector2(bo.x - q.x, bo.z - q.y).length() > 11.0):
			var d := wrapf(atan2(q.x - bo.x, q.y - bo.z) - bo.yaw, -PI, PI)
			key(KEY_A, d > 0.10)
			key(KEY_D, d < -0.10)
			if last and label().begins_with("Step") and (absf(bo.v) < 1.4 or bo.on > 0.0):
				tap(KEY_E)
				await secs(0.5)
			await step()
			top = maxf(top, bo.v)
	_stop()
	await secs(0.6)
	say("   %s at %.0f, %.0f after %.0f s, at best %.1f m a second" % ["ashore" if not Play.S.aboard else "!! still aboard", h().p.x, h().p.z, secs_played - t0, top])
	return not Play.S.aboard

# ---- his fights ----

const ARMS := ["flintSpear", "stoneSpear", "woodSword", "cudgel", "flintAxe", "stoneAxe"]

func best_arm() -> String:
	for w in ARMS: if Play.count(w): return w
	return ""

func eat() -> bool:
	for it in ["healingDrink", "boarStew", "venisonBerries", "fishSoup", "roastBoar", "roastVenison", "cookedMeat", "grilledFish", "mushroom", "angelica", "berries"]:
		if not Play.count(it): continue
		var had: float = Play.S.hp
		for i in Play.SLOTS:
			if Play.S.slots[i] and Play.S.slots[i].it == it:
				if i < 6: tap(KEY_1 + i)
				else: Play.use(i)
				break
		await secs(1.2)
		if Play.S.hp > had + 3.0:
			say("   he eats %s: health %.0f to %.0f" % [it, had, Play.S.hp])
			return true
	return false

## Fights what is at him with sword and shield, or springs aside without one. He sees a blow begin `react` seconds late, one in six not at all, more when there are several, and none behind him.
func brawl(most := 80.0) -> bool:
	var arm := best_arm()
	if arm and Play.in_hand() != arm: await hand(arm)
	elif Play.S.away: tap(KEY_X)
	var reach: float = Fight.ARM[Fight.hand_kind() if Fight.hand_kind() else "fist"].reach
	var t0 := secs_played
	var hp0: float = Play.S.hp
	var who := _foes(26.0).map(func(b): return b.k)
	var aware := {}
	var click_t := 0.3
	var hold := 0.0
	var side := 0
	var n := 0
	var still := 0.0
	var ate := -99.0
	Fight.stat.merge({"hits": 0, "parry": 0, "block": 0, "slip": 0, "taken": 0.0})
	var was: Dictionary = Fight.stat.duplicate()
	while secs_played - t0 < most and not h().down:
		var l := _foes(26.0)
		if l.is_empty():
			still += F
			if still > 1.2: break
			_stop()
			await step()
			continue
		still = 0.0
		var b: Foe = l[0]
		main.view.yaw += angle_difference(main.view.yaw, atan2(b.p.x - h().p.x, b.p.z - h().p.z)) * 0.16
		var danger := false
		for f: Foe in l:
			var at_it: bool = f.st in ["wind", "strike", "gore"] and not f.did or f.st == "charge" and f.d < 5.5
			if not at_it:
				aware.erase(f)
				continue
			if not aware.has(f):
				var sees: bool = f.d < 10.0 and absf(angle_difference(main.view.yaw, atan2(f.p.x - h().p.x, f.p.z - h().p.z))) < 0.95
				aware[f] = {"t": maxf(0.18, randfn(react if f.st != "charge" else react * 0.6, 0.07)), "sees": sees and randf() < (0.85 if l.size() == 1 else 0.65)}
			var q: Dictionary = aware[f]
			q.t -= F
			if q.t > 0.0 or not q.sees: continue
			danger = true
			if q.has("done"): continue
			q.done = true
			if Play.S.gear.get("shield") and not (f.st == "charge" and randf() < 0.4):
				button(MOUSE_BUTTON_RIGHT)
				hold = 0.6
			else:
				side = KEY_A if randf() < 0.5 else KEY_D
				_stop()
				key(side)
				tap(KEY_Q)
				await step(3)
				key(side, false)
		if hold > 0.0:
			hold -= F
			if hold <= 0.0: button(MOUSE_BUTTON_RIGHT, false)
		click_t -= F
		key(KEY_W, b.d > reach + b.K.r + 0.15 and hold <= 0.0 and not (b.st in ["warn", "charge"]) and not danger)
		if hold <= 0.0 and not danger and click_t <= 0.0 and b.d < reach + b.K.r + 0.55 and Play.S.st > 16.0:
			click()
			n += 1
			click_t = 0.75 if n % 3 == 0 else 0.32 + randf() * 0.14
		if Play.S.hp < 42.0 and secs_played - ate > 6.0 and b.d > 3.0:
			ate = secs_played
			await eat()
		await step()
	_stop()
	button(MOUSE_BUTTON_RIGHT, false)
	var s := Fight.stat
	say("   fight with %s, %s in hand: %.0f s, health %.0f to %.0f, landed %d, caught %d, thrown back %d, slipped %d%s" % [who, Play.in_hand(), secs_played - t0, hp0, Play.S.hp, s.hits - was.hits, s.block - was.block, s.parry - was.parry, s.slip - was.slip, "; HE FELL" if h().down else ""])
	return not h().down

# ---- people ----

## Whom E would talk to.
func _before() -> Variant: return Folk.near(h().p, h().yaw, Quests.marks().map(func(m): return m.q))

## Walks up to somebody and hears them out. again: once more after that, if there is something new.
func meet(who: String, most := 150.0) -> bool:
	var q = Folk.by_name(who)
	if q == null:
		say("!! nobody is called " + who)
		return false
	var t0 := secs_played
	if dist(q.x, q.z) > 24.0: await walk(q.x, q.z, 14.0, most)
	for i in 9:
		await walk(q.x, q.z, 2.0 if i < 3 else 1.3, 25.0, false)
		look(q.x, q.z)
		await step(6)
		if label() == "Talk" and _before() == q: break
		if i == 2: say("   %s stands %.1f m off, %s, but the prompt is %s, for %s" % [who, dist(q.x, q.z), q.st, label(), _before().n if _before() else "nobody"])
		if i == 2: await eye("wrongone")
		await secs(1.5)
	if label() != "Talk" or _before() != q:
		say("!! cannot talk to %s, %.1f m off, %s: %s" % [who, dist(q.x, q.z), q.st, label()])
		await eye("notalk")
		return false
	say("   %s, found in %.0f s:" % [who, secs_played - t0])
	await talk()
	return true

func hints(n := 3) -> void:
	for i in n:
		tap(KEY_H)
		await secs(1.4)
	var id := Quests.followed()
	for q in Quests.open_list(): if q.id == id: say("   he follows \"%s\"; asked for: %s" % [q.title, q.hints])

# ---- the legs ----

## He has just seen the village. Those with a ! over them first, then two others, the pot, the book, the map.
func leg_village() -> void:
	say("   marks: %s" % [Quests.marks().map(func(m): return m.id + m.w)])
	await hints(1)
	for i in 4:
		var l := Quests.marks().filter(func(m): return m.w == "!" and m.id != "Arnor")
		if l.is_empty(): break
		l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
		if not await meet(l[0].id): break
		await secs(1.0)
	for who in ["Old Aslak", "Hallveig", "Gorm", "Dagny"]:
		if not Play.S.did.keys().any(func(k): return k.begins_with("talk:" + who.to_lower().replace("old ", ""))): await meet(who)
	await panel(KEY_L, "book")
	await panel(KEY_M, "map")
	await hints(3)
	var f: Dictionary = Village.fires.filter(func(q): return q.get("big"))[0]
	await walk(f.x, f.z, 1.9, 40.0)
	look(f.x, f.z)
	await step(5)
	for i in 2:      # what is raw in his bag comes first, and hides the pot from him
		if not label().begins_with("Roast"): break
		say("   by the pot: " + label())
		await use("Roast")
		await secs(0.5)
		if label().begins_with("Taste"):
			await talk("Taste")
			UI.shut()
		await until(func(): return label() == "Take the roast", 20.0)
		await use("Take the roast")
		await secs(0.5)
	if label().begins_with("Taste"):
		await talk("Taste")
		await secs(0.6)
		await eye("pot")
		UI.shut()
	else: say("   by the pot: " + label())
	say("   can make now: %s" % [Play.known().filter(func(r): return Play.can(r.c)).map(func(r): return r.it + (" at " + r.at if r.get("at") else ""))])

## Up to the wolves' cave by the question mark on his map.
func leg_errand() -> void:
	await hints(3)
	if Play.count("torch") == 0: await make("torch")
	var m: Dictionary = Cave.MOUTH
	say("   the cave lies %.0f m off, straight" % dist(m.x, m.z))
	await walk(m.out.x, m.out.z, 2.2, 300.0)
	look(m.x, m.z)
	await secs(1.0)
	await eye("mouth")
	say("   at the mouth: " + label())

func leg_cave() -> void:
	var m: Dictionary = Cave.MOUTH
	if not await use("Go in"): await go(m.x, m.z - 0.7, 0.2, 5.0, func(): return Cave.inside())
	if not want(await until(func(): return Cave.inside() and UI.fading == null, 8.0), "he is in"): return
	await secs(1.0)
	await eye("dark")
	tap(KEY_T)
	await secs(1.0)
	await eye("torch")
	for q in Cave.path():
		for k in 5:
			if h().down: break
			if _foes(12.0): await brawl()
			if await go(q.x, q.z, 1.2, 14.0, func(): return not _foes(11.0).is_empty() or h().down): break
		if h().down: break
		if Play.S.hp < 45.0: await eat()
	if h().down:
		await secs(8.0)
		say("   he wakes at %.0f, %.0f, day %d %.1f, health %.0f" % [h().p.x, h().p.z, Play.S.day.n, Play.S.day.t, Play.S.hp])
		return
	var H: Dictionary = Cave.hogni()
	await go(H.x + sin(H.yaw) * 1.7, H.z + cos(H.yaw) * 1.7, 0.7, 15.0)
	look(H.x, H.z)
	await step(5)
	await eye("hogni")
	await talk("Look closer")
	want(Play.count("adze") == 1, "Hogni's adze is his")
