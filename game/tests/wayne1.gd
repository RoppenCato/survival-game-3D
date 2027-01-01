extends "res://tests/wayne.gd"
## Wayne, QA: chapter 1 as a player lives it, with the bag and the clothes the first island left him (the save of `wayne cross`). He walks and rows every way himself, fights every
## fight with keys and mouse and sees a blow coming a third of a second late; nothing is given him, nobody heals him, and no hour is moved but by sleep. In legs, each from where the last saved:
##   sh tools/play.sh wayne1 village C:/folder [every=12] [react=0.33] [from=101 to=102]
## After each it tells how far he went, who hurt him, and how long nothing happened. The saves are user://trial_saves/101.save and on, never the player's.

const WAYS := ["village", "errand", "cave", "wolf", "blot", "salt", "flint", "hunt", "pack", "stone", "house", "sail", "flax", "pines", "fish", "loom", "ship", "out", "oldman", "open", "board"]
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
	var leg: String = main.args.get("only", "village")      # several go on in one another: cave+wolf
	var i := maxi(0, WAYS.find(leg.get_slice("+", 0)))
	var j := maxi(0, WAYS.find(leg.get_slice("+", leg.get_slice_count("+") - 1)))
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
	for l in leg.split("+"):
		if l != leg: say("-- now " + l)
		await call("leg_" + l)
	Play.slot = int(main.args.get("to", FIRST + j + 1))
	Play.save()
	_gap("do", _t_do)
	_gap("see", _t_see)
	say("-- %s: %.1f minutes; on foot %.0f m, rowed %.0f m; hurt by %s; fell %s; day %d, %.1f o'clock, health %.0f" % [leg, secs_played / 60.0, metres, rowed, hurt, falls, Play.S.day.n, Play.S.day.t, Play.S.hp])
	say("-- longest with nothing to do or take: %.0f s %s; with nothing even seen: %.0f s %s" % [_most.do[0], _most.do[1], _most.see[0], _most.see[1]])
	say("-- on the way: %s" % [seen_])
	say("saved %d: %s; worn %s; quests %s" % [Play.slot, bag(), Play.S.gear.values(), _open()])

# ---- what is kept count of ----

## All of a kind told once.
func bag() -> String:
	var o := {}
	for s in Play.S.slots: if s: o[s.it] = o.get(s.it, 0) + s.n
	return ", ".join(o.keys().map(func(k): return "%s %d" % [k, o[k]])) + ", arrows %d/%d, slots free %d" % [Play.S.arrows, Play.S.flints, Play.S.slots.count(null)]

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
	var l: Array = Beasts.list.filter(func(b): return b.alive and b.K.has("foe") and b.d < within and not b.calm() and not b.st in ["flee", "leave"] and (b.d < 4.0 or absf(b.p.y - h().p.y) < 3.5 + b.d * 0.12))      # not one on another turn of a cliff path
	l.sort_custom(func(a, b): return a.d < b.d)
	return l

# ---- his ways ----

## The way a man with the map would take: round water, houses and what is too steep. sea: the boat's.
func _plan(a: Vector2, b: Vector2, sea := false, blocked := []) -> Array:
	var far := a.distance_to(b)
	var s := 8.0 if sea else 2.0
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
			if up > 1.05 or not main.clear(x, z) or _wall(x, z) or blocked.any(func(q): return q.distance_to(Vector2(x, z)) < 2.5): g.set_point_solid(c)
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

## A house's wall so near that the way would go through it.
func _wall(x: float, z: float) -> bool:
	for w in Things.walls_near(x, z):
		if Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(w[0], w[1]), Vector2(w[2], w[3])).distance_to(Vector2(x, z)) < 1.45: return true
	return false

## Goes there on foot, looking where he goes, running while he has breath, taking what he passes. What comes at him is fought. True if he got there.
func walk(x: float, z: float, r := 2.0, most := 240.0, take := true) -> bool:
	take = take and Play.S.slots.count(null) > 5      # room is kept for what he is out for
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
		if main.args.has("tell") and _met.get("st") != b.st:
			_met["st"] = b.st
			say("      %.2f %s %s did %s at %.1f m, hp %.0f, he %.0f" % [secs_played - t0, b.k, b.st, b.did, b.d, b.hp, Play.S.hp])
		for f: Foe in l:
			var at_it: bool = f.st == "wind" or f.st in ["strike", "gore"] and not f.did or f.st == "charge" and f.d < 5.5      # did: still the last blow's while it winds up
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
			if q.has("done"):
				if hold > 0.0: hold = maxf(hold, 0.12)      # held until the blow has gone by
				continue
			q.done = true
			if f.k == "wolf" and Play.S.get("torch_on") and f.d < 3.2 and randf() < 0.6:      # the fire in its face
				button(MOUSE_BUTTON_RIGHT)
				await step(2)
				click()
				hold = 0.4
			elif Play.S.gear.get("shield") and not (f.st == "charge" and randf() < 0.4):
				button(MOUSE_BUTTON_RIGHT)
				hold = 0.6
				if main.args.has("tell"): say("      %s %s at %.1f m: guard asked %.2f s in, rmb %s, one %s" % [f.k, f.st, f.d, f.t, Fight.rmb, h().one.get("n", "-")])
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
		if Play.S.hp < 45.0 and l.size() > 1 and b.k == "wolf" and not b.cave and Play.count("torch") and not Play.S.get("torch_on"):      # too many for him: fire, and a bite of meat behind it
			_stop()
			button(MOUSE_BUTTON_RIGHT, false)
			hold = 0.0
			tap(KEY_T)
			await secs(1.0)
			var t1 := secs_played
			while Play.S.hp < 80.0 and secs_played - t1 < 25.0 and not h().down:
				if Digest.owed < 1.0: await eat()
				await secs(0.5)
			say("   behind his torch for %.0f s, health %.0f" % [secs_played - t1, Play.S.hp])
			if Play.S.get("torch_on"): tap(KEY_T)
			await secs(0.3)
			continue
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
func _before() -> Variant: return Folk.near(h().p, h().yaw, Quests.marks().map(func(m): return m.get("q")))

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
	# he remembers Hallveig: the last wolf he felled lies nearer than the first
	var l: Array = Beasts.list.filter(func(b): return b.k == "wolf" and not b.alive)
	if not want(not l.is_empty(), "a dead wolf lies about: %s" % [l.map(func(b): return "%.0f m" % b.d)]): return
	l.sort_custom(func(a, b): return a.d < b.d)
	if not await under(l[0].x, l[0].z, 1.1):
		say("   he stands at %.1f, %.1f, %.1f, %.1f m from the rock; the wolf lies at %.1f, %.1f, %.1f, %.1f m from it" % [h().p.x - Cave.AT.x, h().p.y - Cave.AT.y, h().p.z, Cave._wide_at(h().p.x, h().p.z), l[0].x - Cave.AT.x, l[0].p.y - Cave.AT.y, l[0].z, Cave._wide_at(l[0].x, l[0].z)])
		return
	look(l[0].x, l[0].z)
	await step(6)
	want(await use("Take it up"), "he takes up the wolf: " + label())
	await idle()
	await secs(0.6)
	await eye("shoulders")
	var O: Dictionary = Cave.oak()
	await under(O.x, O.z, 2.0)
	look(O.x, O.z)
	await step(5)
	await eye("oak")
	want(await use("Climb"), "out by the oak with the wolf on his shoulders: " + label())
	await until(func(): return not Cave.inside() and UI.fading == null, 8.0)
	await secs(1.0)
	await eye("out")
	if Play.S.get("torch_on"): tap(KEY_T)

## Through the cave along its way to a place in it.
func under(x: float, z: float, r := 1.2) -> bool:
	var W := Cave.path()
	var at := func(X: float, Z: float) -> int:
		var best := 0
		for i in W.size(): if Vector2(W[i].x - X, W[i].z - Z).length() < Vector2(W[best].x - X, W[best].z - Z).length(): best = i
		return best
	var a: int = at.call(h().p.x, h().p.z)
	var b: int = at.call(x, z)
	if a != b:
		for i in range(a, b + signi(b - a), signi(b - a)): await go(W[i].x, W[i].z, 1.4, 14.0)
	return want(await go(x, z, r, 14.0), "he comes to %.0f, %.0f under ground: %.1f m off" % [x - Cave.AT.x, z, dist(x, z)])

## Down again with the wolf on his shoulders and onto the stones, and Hogni's adze to his brother.
func leg_wolf() -> void:
	var a: Dictionary = Ch1.altar()
	var t := secs_played
	say("   to the stones: %.0f m, straight" % dist(a.x, a.z))
	await walk(a.x, a.z, 2.8, 240.0, false)
	look(a.x, a.z)
	await step(5)
	want(await use("Lay it on the altar"), "the wolf on the stones after %.0f s: %s" % [secs_played - t, label()])
	while Play.talk:
		tap(KEY_E)
		await step(10)
	await secs(0.8)
	await eye("laid")
	await meet("Old Aslak")
	await secs(0.6)
	say("   his board: %s" % UI.is_open())
	await eye("board")
	if UI.is_open() == "store": await press_on("Learn")
	want(Play.S.held.has("l_ship"), "the shipwright's craft, paid with what he had: " + bag())
	await secs(0.6)
	UI.shut()

func leg_blot() -> void:
	var a: Dictionary = Ch1.altar()
	await walk(a.x, a.z, 2.6, 60.0)
	look(a.x, a.z)
	await step(5)
	if not want(await use("Wait for dusk"), "he waits for dusk: " + label()): return
	await until(func(): return Ch1.riting(), 6.0)
	await rite_over()
	await secs(1.5)
	await eye("after")
	say("   after the rite: prompt %s, %.1f o'clock" % [label(), Play.S.day.t])
	var s: Dictionary = Ch1._stone
	await walk(s.x, s.z, 1.5, 20.0)
	look(s.x, s.z)
	await step(5)
	await talk("Lay your hand on the stone")
	want(Play.S.runes.has("ar"), "the first rune")
	await secs(1.5)
	await eye("rune")
	await secs(3.0)
	await hints(1)
	await bed()

## To the nearest bed a stranger may have, and up again in the morning.
func bed() -> void:
	var l: Array = Village.beds.duplicate()
	if Ch1.home(): l = [Ch1.home().bed]
	l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	var t := secs_played
	for b in l.slice(0, 6):
		await outdoors()
		if not await indoors(b): continue
		look(b.x, b.z)
		await step(5)
		if not label().begins_with("Sleep"):
			say("   at a bed: %s, %.1f o'clock" % [label(), Play.S.day.t])
			if label() != "Talk": break
			continue
		await eye("bed")
		await use(label())
		await until(func(): return UI.fading == null and Play.S.day.t < 9.0 and Play.S.day.t > 5.9, 14.0)
		await secs(4.0)
		say("   he slept at %.0f, %.0f, found in %.0f s; day %d, %.1f o'clock" % [b.x, b.z, secs_played - t, Play.S.day.n, Play.S.day.t])
		await eye("morning")
		return
	say("!! no bed for the night: %s; he stands at %.1f, %.1f, %.1f over the ground" % [label(), h().p.x, h().p.z, h().p.y - Land.height(h().p.x, h().p.z)])
	await eye("nobed")

## In by the door of the house a thing stands in, if it stands in one.
func indoors(q: Dictionary) -> bool:
	for d in Village.doors:
		var L: Dictionary = d.lot
		if absf(q.x - L.x) > L.w / 2.0 or absf(q.z - L.z) > L.d / 2.0: continue
		var in_it: bool = absf(h().p.x - L.x) < L.w / 2.0 and absf(h().p.z - L.z) < L.d / 2.0
		if in_it: break
		await walk(d.x, d.z + 1.6, 0.8, 60.0)
		look(d.x, d.z)
		await step(5)
		if label().begins_with("Open"): await use("Open")
		await secs(0.6)
		await go(d.x, d.z - 1.4, 0.6, 6.0)
		break
	return await go(q.x, q.z, 1.3, 12.0)

## Out by the door again, if he is in a house.
func outdoors() -> void:
	for d in Village.doors:
		var L: Dictionary = d.lot
		if absf(h().p.x - L.x) > L.w / 2.0 or absf(h().p.z - L.z) > L.d / 2.0: continue
		await go(d.x, d.z - 1.2, 0.6, 12.0)
		look(d.x, d.z + 3.0)
		await step(5)
		if label().begins_with("Open"): await use("Open")
		await secs(0.6)
		await go(d.x, d.z + 1.8, 0.6, 6.0)
		return

## Autumn. Hallveig has a word for him; then over to Saltvik by the question mark, flint off its beaches, and salt for it.
func leg_salt() -> void:
	await outdoors()
	await eye("autumn")
	await meet("Hallveig")
	await secs(1.0)
	await hints(1)
	await panel(KEY_L, "book")
	var J = Folk.by_name("Jorunn")
	await row(J.v.p.focus[0], J.v.p.focus[1])
	await eye("ashore")
	await meet("Jorunn")
	await secs(0.8)
	await eye("trade")
	say("   she takes: %s" % [Data.items().SWAPS.map(func(s): return "%s %d for %s" % [s.it, s.n, s.c])])
	UI.shut()
	await pick("flint", 16, ["flint"])
	await tools()
	await meet("Jorunn")
	await secs(0.6)
	for i in 3: if UI.is_open() == "shop" and Play.count("flint") > 5: await press_on("Swap")
	UI.shut()

## Gathers what lies on this island by hand, the nearest first, on foot between them all.
func pick(it: String, n: int, kinds: Array, most := 200.0) -> bool:
	var t := secs_played
	var m := metres
	var had := Play.count(it)
	var here = Land.land_at(h().p.x, h().p.z)
	while Play.count(it) < n and secs_played - t < most and not h().down:
		var l := near(func(g): return g.k in kinds and not g.has("lost") and Land.land_at(g.x, g.z) == here)
		if l.is_empty(): break
		var g: Dictionary = l[0]
		if not await walk(g.x, g.z, 1.1, 60.0):
			g.lost = true
			continue
		if g.off: continue      # taken as he came by
		look(g.x, g.z)
		await step(4)
		if not await use(Gather.HAND[g.k][0]):
			g.lost = true
			say("   no prompt at a %s %.1f m off but %s" % [g.k, dist(g.x, g.z), label()])
			continue
		await secs(0.2)
	say("   %s: %d more in %.0f s, over %.0f m" % [it, Play.count(it) - had, secs_played - t, metres - m])
	return Play.count(it) >= n

## What a man makes when he first has flint in his bag.
func tools() -> void:
	for it in ["flintAxe", "flintSpear", "flintArrow", "flintArrow"]:
		var r: Array = Play.known().filter(func(q): return q.it == it)
		if r and Play.can(r[0].c): await make(it)
		else: say("   not %s: %s" % [it, r[0].c if r else "unknown to him"])

## Nothing to pay with, and no flint on her beach: the nearest island he has not been on, by sight, then back to her.
func leg_flint() -> void:
	await outdoors()
	await row(-275.0, -272.0)
	await eye("skerry")
	await pick("flint", 26, ["flint"])
	await tools()
	var J = Folk.by_name("Jorunn")
	await row(J.v.p.focus[0], J.v.p.focus[1])
	await meet("Jorunn")
	await secs(0.6)
	for i in 3: if UI.is_open() == "shop" and Play.count("flint") > 1: await press_on("Swap")
	await secs(0.4)
	await eye("swapped")
	UI.shut()
	want(Play.count("salt") >= 8, "salt for the ship: " + bag())

## The nearest beast of a kind on this island: boars by the weapon in his hand, deer by the bow, crept up to. Then to a table with it.
func hunt(kind: String, most := 200.0) -> bool:
	var t := secs_played
	var m := metres
	var here = Land.land_at(h().p.x, h().p.z)
	while secs_played - t < most and not h().down:
		var l: Array = Beasts.list.filter(func(q): return q.k == kind and q.alive and not q.wait > 0 and Land.land_at(q.p.x, q.p.z) == here)
		if l.is_empty():
			say("   no %s on this island" % kind)
			return false
		l.sort_custom(func(a, b): return a.d < b.d)
		var b: Foe = l[0]
		var how := b.d
		if kind == "boar":
			await walk(b.x, b.z, 9.0, 90.0)
			if b.alive and not h().down:
				if _foes(14.0).is_empty(): await walk(b.x, b.z, 2.6, 12.0, false)
				await brawl()
		else:
			if Play.S.arrows + Play.S.flints < 1:
				say("   he is out of arrows")
				return false
			await walk(b.x, b.z, 27.0, 90.0)
			await hand("bow")
			tap(KEY_C)
			var t1 := secs_played
			key(KEY_W)
			while b.alive and b.d > 13.0 and secs_played - t1 < 30.0 and not b.st == "flee":
				look(b.x, b.z)
				await step()
			key(KEY_W, false)
			if b.st != "flee" or b.d < 20.0:
				button(MOUSE_BUTTON_RIGHT)
				var off := Vector2(randfn(0.0, 0.010), randfn(0.0, 0.010))      # a hand on a mouse
				for i in 52:
					var c: Vector3 = main.cam.global_position
					var to := Vector3(b.x, b.y + b.K.tall * 0.62, b.z) - c
					main.view.yaw = atan2(to.x, to.z) + off.x
					main.view.pitch = atan2(-to.y, Vector2(to.x, to.z).length()) + off.y
					await step()
				click()
				await secs(1.1)
				button(MOUSE_BUTTON_RIGHT, false)
			if main.hands.sneak_on: tap(KEY_C)
			main.view.pitch = 0.16
			if b.alive: say("   the deer got away at %.0f m, %s" % [b.d, b.st])
		if h().down: return false
		if b.alive: continue
		say("   a %s down, %.0f s and %.0f m from when he set out; it was %.0f m off" % [kind, secs_played - t, metres - m, how])
		return await cut(b)
	return false

## On his shoulders to the nearest table, and cut up.
func cut(b: Foe) -> bool:
	var t := secs_played
	var kind := b.k
	var L: Array = Things.tables + Play.pieces("butch")
	for i in 4:
		if not is_instance_valid(b) or b.off: return false
		await walk(b.p.x, b.p.z, 1.2, 40.0, false)
		look(b.p.x, b.p.z)
		await secs(0.6)
		if not await use("Take it up"):
			say("!! cannot take the %s up: %s, %.1f m" % [b.k, label(), dist(b.p.x, b.p.z)])
			return false
		await idle()
		await secs(0.5)
		L.sort_custom(func(a, c): return dist(a.x, a.z) < dist(c.x, c.z))
		var T: Dictionary = L[0]
		var far := dist(T.x, T.z)
		await walk(T.x, T.z, 2.2, 260.0, false)
		if Fight.carrying() == null: continue      # something struck him on the way
		look(T.x, T.z)
		await step(5)
		if not await use("Lay it on the table"):
			say("!! cannot lay it: %s" % label())
			return false
		await idle()
		await secs(0.4)
		await use("Butcher it")
		await until(func(): return Fight.on_table() == null and not Fight._cutting, 9.0)
		await secs(1.0)
		say("   the %s cut up at a table %.0f m away, %.0f s after it fell: %s" % [kind, far, secs_played - t, bag()])
		return true
	return false

## Home over the water; then meat and leather for what is to come, until dark.
func leg_hunt() -> void:
	var w: Dictionary = Ch1.altar()
	await row(w.x, w.z)
	while Play.count("wood") < 12 and Play.S.day.t < 20.0: await fell()
	for i in 3: if Play.count("fiber") > 2 and Play.count("wood") > 4 and Play.S.arrows < 20: await make("arrow")
	var n := 0
	while Play.S.day.t < 19.5 and n < 5 and not h().down:
		n += 1
		if Play.S.hp < 50.0: await eat()
		if not await hunt("deer" if n % 2 or Play.S.hp < 60.0 else "boar"): break
	say("   leather %d, antlers %d, sinew %d at %.1f o'clock" % [Play.count("leather"), Play.count("antler"), Play.count("sinew"), Play.S.day.t])

## The nearest tree felled with the best axe he has.
func fell(it := "wood", sp := "") -> bool:
	await hand("flintAxe" if Play.count("flintAxe") else "stoneAxe")
	var here = Land.land_at(h().p.x, h().p.z)
	var l := near(func(g): return g.k == "tree" and (g.sp == sp if sp else not g.sp in ["elm", "oldPine"]) and not g.has("lost") and Land.land_at(g.x, g.z) == here)
	if l.is_empty(): return false
	var g: Dictionary = l[0]
	var far := dist(g.x, g.z)
	if not await walk(g.x, g.z, 1.6, 90.0):
		g.lost = true
		return false
	look(g.x, g.z)
	await step(4)
	var had := Play.count(it)
	var t := secs_played
	button(MOUSE_BUTTON_LEFT)
	await until(func(): return g.off, 20.0)
	button(MOUSE_BUTTON_LEFT, false)
	if not g.off:
		g.lost = true
		await eye("stands")
		say("!! the %s does not fall: %.1f left, %.1f m off, he looks %.2f past it, breath %.0f, in hand %s, prompt %s" % [g.sp, g.hp, dist(g.x, g.z), angle_difference(h().yaw, atan2(g.x - h().p.x, g.z - h().p.z)), Play.S.st, Play.in_hand(), label()])
		return false
	await until(func(): return not Gather.busy(), 8.0)
	await secs(1.2)
	if not _met.has(g.sp):
		_met[g.sp] = true
		say("   a %s %.0f m off: %.1f s until its wood is his, %d %s" % [g.sp, far, secs_played - t, Play.count(it) - had, it])
	return true

## The bench in Dagnysnes, a roast or three at its fire, wood until dark; then out on purpose without a torch, for a wolf's blood.
func leg_pack() -> void:
	var B: Dictionary = Things.benches[2]
	await walk(B.x, B.z, 1.7, 120.0)
	look(B.x, B.z)
	await step(5)
	say("   at the bench: %s; %s" % [label(), Play.known().filter(func(r): return r.get("at") == "bench").map(func(r): return "%s %s" % [r.it, r.c])])
	for it in ["shield", "tunic", "trousers", "bow"]:
		var r: Array = Play.known().filter(func(q): return q.it == it)
		if Play.count(it) or Play.S.gear.values().has(it) or not Play.can(r[0].c): continue
		await make(it)
	for it in ["shield", "tunic", "trousers"]: await wear(it)
	await eye("clad")
	await roast(3)
	while Play.S.day.t < 21.0 and Play.count("wood") < 60: if not await fell(): break
	await pick("stone", 24, ["loose"], 120.0)
	while Play.S.day.t < 20.2: if not await hunt("deer"): break
	while Play.S.day.t < 21.4: await pick("stone", Play.count("stone") + 2, ["loose"], 60.0)
	say("   %.1f o'clock, wood %d, stone %d; he goes out into the dark" % [Play.S.day.t, Play.count("wood"), Play.count("stone")])
	if Play.S.hp < 80.0: await eat()
	if Play.S.get("torch_on"): tap(KEY_T)      # they keep off a lit one
	await secs(0.5)
	var t := secs_played
	var beat := 0
	while Play.count("wolfBlood") < 2 and secs_played - t < 420.0 and not h().down and (Play.S.day.t > 18.0 or Play.S.day.t < 4.6):
		var a := beat * 0.9
		beat += 1
		await walk(470.0 + sin(a) * 60.0, 60.0 + cos(a) * 45.0, 4.0, 40.0, false)
		var L: Array = Beasts.list.filter(func(b): return b.k == "wolf" and not b.alive and b.d < 40.0 and not b.held)
		if L: say("   %.1f o'clock: %d wolves lie dead, %.0f s after he went out; health %.0f" % [Play.S.day.t, L.size(), secs_played - t, Play.S.hp])
		while L and not h().down and Play.count("wolfBlood") < 3:
			L = L.filter(func(b): return is_instance_valid(b) and not b.off and not b.held)
			if L.is_empty(): break
			await eye("felled")
			if not await cut(L.pop_front()): break
	if h().down:
		await secs(9.0)
		say("   he wakes at %.0f, %.0f, day %d %.1f, health %.0f" % [h().p.x, h().p.z, Play.S.day.n, Play.S.day.t, Play.S.hp])
	await bed()

## Put on out of the bag.
func wear(it: String) -> void:
	for i in Play.SLOTS:
		if Play.S.slots[i] and Play.S.slots[i].it == it:
			Play.use(i)
			await secs(0.3)
			return

## So many roasts at the nearest fire.
func roast(n: int) -> void:
	var F: Array = Play.fires()
	F.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
	var f: Dictionary = F.filter(func(q): return q.get("big") or q.id == "yard" or not q.has("big"))[0]
	await walk(f.x, f.z, 1.9, 60.0)
	look(f.x, f.z)
	await step(5)
	var t := secs_played
	while label().begins_with("Taste"):
		await talk("Taste")
		await secs(0.5)
		UI.shut()
		await secs(0.7)
	var L := Cooking.dishes().filter(func(r: Dictionary) -> bool: return Cooking.most(r) > 0 and r.c.size() == 1)
	if L.is_empty() or not await cook(L[0].it, 0): say("   nothing to roast: " + label())
	else:
		await until(func(): return Cooking.now(f.id) == null, Cooking.EACH * 21.0)
		if not await use("Take the"): say("   the roasts are not to be had: " + label())
		await secs(0.4)
	say("   %d roasted in %.0f s; %s" % [n, secs_played - t, label()])

# ---- ground of his own ----

## Out of the bag what he has no more use for, thrown down where he stands; what lies by him he takes up instead.
func shed(what: Array) -> void:
	for i in Play.SLOTS:
		if Play.S.slots[i] and Play.S.slots[i].it in what: Play.drop(i)
	await secs(0.4)

func heap(x: float, z: float) -> void:
	await walk(x, z, 1.4, 60.0, false)
	look(x, z)
	await step(4)
	var l := label()
	await use(l)
	await secs(0.6)
	say("   '%s': %s" % [l, bag()])

## Laid as he would lay it, with the walk to it and about the time the hand takes to turn and place a piece.
func lay(k: String, x: float, z: float, a := 0.0, y = null) -> bool:
	var g := {"k": k, "x": x, "y": Land.height(x, z) if y == null else y, "z": z, "a": a}
	if dist(x, z) > 5.0: await walk(x, z, 4.0, 60.0, false)
	await secs(2.0)
	if not Builder.may(k):
		say("!! %s may not be built" % k)
		return false
	var why := Ch1.refuse(g)
	if why or not Play.can(Builder.price(k)):
		say("!! %s is not laid: '%s', costs %s, has %s" % [k, why, Builder.price(k), bag()])
		return false
	if Build.place(k, g.x, g.y, g.z, a) == null:
		say("!! %s does not stand there" % k)
		return false
	Play.pay(Builder.price(k))
	Quests.look()
	return true

func more(it: String, n: int) -> void:
	var bad := 0
	while Play.count(it) < n and bad < 4:
		if it in ["wood", "timber"]:
			if not await fell(it, "oldPine" if it == "timber" else ""): bad += 1
			continue
		await pick(it, n, ["loose"] if it == "stone" else ["bush", "grass"], 200.0)
		return

## The stone, by a beach near the first village where a ship can be laid down.
func leg_stone() -> void:
	await outdoors()
	hints(3)
	var T: Dictionary = Things.tables.filter(func(t): return Vector2(t.x - 500.0, t.z - 168.0).length() < 12.0)[0]
	await shed(["woodSword", "stoneAxe", "berries", "angelica"])
	var L: Array = Play.S.get("lying", [])
	for q in L: say("   lies at %.0f, %.0f: %s" % [q.x, q.z, q.its])
	for q in L.filter(func(q): return q.its.has("wolfBlood") or q.its.has("blood")): await heap(q.x, q.z)
	say("   a claim stone costs %s; known %s" % [Builder.price("claim"), Builder.may("claim")])
	tap(KEY_B)
	await secs(0.6)
	await eye("board1")
	tap(KEY_B)
	await secs(0.4)
	await more("stone", int(Builder.price("claim").get("stone", 0)))
	var s := _by_the_water()
	say("   level ground by a beach at %.0f, %.0f, %.0f m from him" % [s.x, s.y, dist(s.x, s.y)])
	await walk(s.x, s.y + 2.5, 2.0, 240.0)
	await eye("ground")
	if not await lay("claim", s.x, s.y): return
	await walk(s.x, s.y + 1.2, 0.6, 12.0, false)
	look(s.x, s.y)
	await idle()
	await secs(0.5)
	say("   the stone lies %s, he at %.1f, %.1f; prompt '%s'" % [Build.pieces.filter(func(q): return q.k.begins_with("claim")).map(func(q): return [q.k, q.x, q.y, q.z]), h().p.x, h().p.z, label()])
	await eye("laid")
	var t := secs_played
	want(await use("Carve your name"), "his name in it: " + label())
	await secs(6.0)
	want(await use("Pour blood"), "blood in the runes: " + label())
	await idle()
	await secs(0.5)
	await use("Raise it")
	await idle()
	await secs(1.2)
	await eye("raised")
	want(Ch1.land() != null, "his stone stands, %.0f s for the rite of it" % (secs_played - t))
	hints(3)

func _by_the_water() -> Vector2:
	for r in range(60, 230, 5):
		for i in 48:
			var x := 378.0 + sin(i * 0.131) * r
			var z := 110.0 + cos(i * 0.131) * r
			if Land.coast(x, z) < 15.0 or Land.coast(x, z) > 26.0 or Ch1.refuse({"k": "claim", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}) or not main.clear(x, z): continue
			if _slipway(Vector2(x, z)) == null: continue
			var y := Land.height(x, z)
			if [[8, 0], [-8, 0], [0, 8], [0, -8], [6, 3]].all(func(q): return absf(Land.height(x + q[0], z + q[1]) - y) < 1.2 and main.clear(x + q[0], z + q[1])): return Vector2(x, z)
	say("!! no level ground by a beach for a ship")
	return Vector2(h().p.x, h().p.z)

func _slipway(s: Vector2) -> Variant:
	for r in range(6, 30, 2):
		for i in 24:
			var x := s.x + sin(i * 0.262) * r
			var z := s.y + cos(i * 0.262) * r
			var g := {"k": "slip", "x": x, "y": Land.height(x, z), "z": z, "a": 0.0}
			Shipyard.settle(g)
			if Shipyard.refuse(g) == "" and TheirGround.why(g.x, g.z) == "": return g
	return null

## The smallest home: one room, a bed, a fire, two chests and a bench.
func leg_house() -> void:
	var s: Dictionary = Ch1.land()
	var all := {}
	for q in ["wall", "wall", "wall", "door", "floor", "bed", "hearth", "chest", "chest", "bench", "butch"]:
		var c: Dictionary = Builder.price(q)
		for k in c: all[k] = all.get(k, 0) + c[k]
	say("   a small home costs %s in all; has %s" % [all, bag()])
	if Play.count("wood") < 70: await more("wood", mini(70, int(all.get("wood", 0))))
	await more("fiber", int(all.get("fiber", 0)))
	await more("stone", int(all.get("stone", 0)))
	var y: float = 0.0
	var at := Vector2.ZERO
	for i in 24:
		var q := Vector2(s.x + sin(i * 0.262) * 7.0, s.z + cos(i * 0.262) * 7.0)
		if main.clear(q.x, q.y) and at == Vector2.ZERO:
			at = q
			y = Land.height(q.x, q.y)
	await walk(at.x + 3.0, at.y + 3.0, 1.5, 60.0, false)
	var t := secs_played
	await lay("bench", s.x - 3.5, s.z - 1.0)
	for q in [[0, -1, 0.0], [0, 1, 0.0], [-1, 0, PI / 2.0]]: await lay("wall", at.x + q[0], at.y + q[1], q[2], y)
	await lay("door", at.x + 1.0, at.y, PI / 2.0, y)
	if not await lay("floor", at.x, at.y, 0.0, y + 2.8): await lay("floor", at.x, at.y, 0.0, y + 2.9)
	await lay("bed", at.x, at.y)
	await lay("hearth", s.x + 2.4, s.z + 3.0)
	await step(20)
	want(Ch1.home() != null, "a home: roof, bed and fire on his ground")
	for q in [["chest", -2.0, 2.0], ["chest", -2.0, 4.0], ["butch", 4.0, 5.0]]:
		var c := Builder.price(q[0])
		if c.has("wood"): await more("wood", c.wood)
		await lay(q[0], s.x + q[1], s.z + q[2])
	await walk(s.x + 6.0, s.z + 10.0, 2.0, 20.0, false)
	look(at.x, at.y)
	await eye("home")
	say("   built in %.0f s" % (secs_played - t))
	hints(3)
	await stow(["flintAxe", "stonePick", "flintSpear", "bow", "roastBoar", "torch", "leather", "antler", "fiber", "flint", "wolfPelt", "salt"])

## Into his chests with what he does not need just now.
func stow(keep: Array) -> void:
	for c in Build.pieces.filter(func(q): return q.k == "chest"):
		await walk(c.x, c.z, 1.7, 60.0, false)
		var L := Play.chest(Play.chest_id(c))
		await secs(2.0)
		for i in Play.SLOTS:
			var s = Play.S.slots[i]
			if s and not s.it in keep and L.find(null) >= 0:
				L[L.find(null)] = s
				Play.S.slots[i] = null
	UI.dirty()
	say("   the chests filled; in the bag " + bag())

func fetch(what: Array) -> void:
	for c in Build.pieces.filter(func(q): return q.k == "chest"):
		await walk(c.x, c.z, 1.7, 60.0, false)
		await secs(1.0)
		var L := Play.chest(Play.chest_id(c))
		for i in L.size():
			if L[i] and L[i].it in what and Play.S.slots.has(null):
				Play.S.slots[Play.S.slots.find(null)] = L[i]
				L[i] = null
	UI.dirty()

## Old Aslak's second craft.
func leg_sail() -> void:
	await meet("Old Aslak")
	await secs(0.6)
	say("   his board: %s; held back: '%s'" % [UI.is_open(), Ch1.sail_why()])
	if UI.is_open(): await eye("aslak")
	var c := {"fiber": 12, "leather": 3, "antler": 1}
	if not Play.can(c):
		say("   lacks for the sail: %s" % [c.keys().filter(func(k): return Play.count(k) < c[k])])
		UI.shut()
		await more("fiber", 14)
		if Play.count("leather") < 3 or Play.count("antler") < 1: await hunt("deer")
		await meet("Old Aslak")
	want(await press_on("Learn"), "the sail can be paid for")
	want(Play.S.held.has("l_sail"), "and is learnt")
	UI.shut()
	hints(3)

# ---- the ship's stuff, from three islands ----

## Ulfar's island: flax for six sails' worth of cloth, among which somebody lives.
func leg_flax() -> void:
	await outdoors()
	await row(675.0, -598.0)
	await eye("ulfar")
	say("   %d flax on the island; the Old Man %s m off" % [Things.grow.filter(func(g): return g.k == "flax" and int(g.l) == 3 and not g.off).size(), "%.0f" % Ch1.old_man().d if Ch1.old_man() else "gone"])
	var tries := 0
	while Play.count("flax") < 36 and tries < 4:
		tries += 1
		await pick("flax", 36, ["flax"], 220.0)
		if h().down:
			await secs(9.0)
			say("   he wakes at %.0f, %.0f, day %d %.1f, health %.0f, flax %d; the boat at %.0f, %.0f" % [h().p.x, h().p.z, Play.S.day.n, Play.S.day.t, Play.S.hp, Play.count("flax"), Boat.at().x, Boat.at().z])
			return
	var o = Ch1.old_man()
	if o and not o.alive:
		await walk(o.p.x, o.p.z, 2.2, 60.0, false)
		look(o.p.x, o.p.z)
		await use("Skin the Old Man")
		await secs(6.0)
		var r = Play.S.c1.get("om_at")
		if r:
			await walk(r[0], r[1], 1.6, 20.0, false)
			look(r[0], r[1])
			await talk("Take up the stone")
			await secs(1.0)
			UI.shut()
		say("   the Old Man's hide %d, his rune %s" % [Play.count("bearPelt"), Play.S.runes.has("strong")])

## The old pines, far out east.
func leg_pines() -> void:
	await outdoors()
	await row(1217.0, 337.0)
	await eye("pines")
	var t := secs_played
	await more("timber", 18)
	say("   timber %d in %.0f s; %s" % [Play.count("timber"), secs_played - t, bag()])
	await eye("felled")

## The Old Man sought out, by a sensible player: fed first, shield and flint spear, and no shame in running.
func leg_oldman() -> void:
	for i in 3:
		var o: Foe = Ch1.old_man()
		if o == null or not o.alive: break
		if Play.S.hp < 100.0: await eat()
		await secs(4.0)
		var hp := o.hp
		var t := secs_played
		await walk(o.home_x if "home_x" in o else o.p.x, o.home_z if "home_z" in o else o.p.z, 9.0, 120.0, false)
		await eye("bear")
		await brawl(120.0)
		say("   try %d: the Old Man from %.0f to %.0f of his health in %.0f s, %.0f m from him now" % [i + 1, hp, o.hp if is_instance_valid(o) else 0.0, secs_played - t, o.d if is_instance_valid(o) else 0.0])
		if h().down:
			await secs(9.0)
			say("   he wakes at %.0f, %.0f, day %d %.1f" % [h().p.x, h().p.z, Play.S.day.n, Play.S.day.t])
			break

## Gamli's lesson, and ten fish for the ship. A hand on the button that is a third of a second late, and now and then looks elsewhere.
func leg_fish() -> void:
	await outdoors()
	var G = Folk.by_name("Gamli")
	if main.args.has("near"): await tp(G.v.p.focus[0], G.v.p.focus[1] + 4.0)      # only the fishing is to be tried
	else: await row(G.v.p.focus[0], G.v.p.focus[1])
	await meet("Gamli")
	await secs(0.4)
	UI.shut()
	hints(3)
	if Play.count("rod") < 1:
		if Play.count("wood") < 3: await fell()
		await make("rod")
	await meet("Gamli")
	await secs(0.4)
	UI.shut()
	want(Play.S.c1.get("gamli") == 2, "Gamli's lesson")
	await hand("rod")
	var e: Dictionary = Village.places.filter(func(p): return int(p.i) == 5)[0].pier
	await walk(e.x - e.dx, e.z - e.dz, 1.0, 60.0, false)
	look(e.x + e.dx * 10.0, e.z + e.dz * 10.0)
	await secs(0.5)
	await eye("pier")
	var t0 := secs_played
	var casts := 0
	var parted := 0
	var late := 0
	while Play.count("fish") < 10 and casts < 40 and secs_played - t0 < 480.0 and not (Play.S.day.t > 23.0):
		casts += 1
		var had := Play.count("fish")
		click()
		await secs(2.0)
		if not await until(func(): return Fish.state() == null or Fish.state().bite > 0, 40.0) or Fish.state() == null: continue
		await secs(randfn(react + 0.12, 0.10) + (0.9 if randf() < 0.1 else 0.0))      # he looked at a gull
		if Fish.state() == null or Fish.state().bite <= 0.0:
			late += 1
			if Fish.state(): await until(func(): return Fish.state() == null or Fish.state().bite > 0, 12.0)
			if Fish.state() == null: continue
			await secs(react)
		if casts == 2: await eye("bite")
		var t := secs_played
		await fish_led(react)
		t = secs_played - t
		if casts < 4: say("   cast %d: %.1f s with it on, %d fish more" % [casts, t, Play.count("fish") - had])
		await secs(3.0)
		if t > 0.2 and Play.count("fish") == had: parted += 1
	want(Play.count("fish") >= 10, "%d fish in %d casts, %.0f s; lost %d, too late for the float %d; %.1f o'clock" % [Play.count("fish"), casts, secs_played - t0, parted, late, Play.S.day.t])

	Fish.stop()
	await walk(Gamli.FIRE.x - 2.0, Gamli.FIRE.y + 8.0, 2.0, 90.0, false)
	await secs(20.0)
	await meet("Gamli")
	await secs(0.4)
	UI.shut()
	want(Quests._state("quest.fish") == "done", "the soup by his fire, and the quest is done")

## Jorunn's loom, home with it, and the cloth.
func leg_loom() -> void:
	var J = Folk.by_name("Jorunn")
	await row(J.v.p.focus[0], J.v.p.focus[1])
	if Play.S.day.t > 21.0 or Play.S.day.t < 5.0:
		say("   %.1f o'clock: the hamlet sleeps" % Play.S.day.t)
		await bed()
		await outdoors()
	await meet("Jorunn")
	await secs(0.5)
	var c := {}
	for q in Data.items().SWAPS: if q.it == "loomParts": c = q.c
	say("   the loom's parts cost %s; can he: %s" % [c, Play.can(c)])
	await eye("shop")
	if Play.can(c):
		for q in Data.items().SWAPS: if q.it == "loomParts": Ch1._swap(q)      # that row pressed
	await secs(0.5)
	UI.shut()
	want(Play.count("loomParts") == 1, "the loom's parts: " + bag())
	if Play.S.day.t > 19.5: await bed()
	await outdoors()
	var s: Dictionary = Ch1.land()
	await row(s.x, s.z)
	await walk(s.x + 4.0, s.z - 0.5, 1.5, 200.0)
	var p := Builder.price("loom")
	say("   a loom costs %s" % [p])
	await fetch(["wood"])
	await more("wood", int(p.get("wood", 0)))
	await lay("loom", s.x + 4.0, s.z - 3.0)
	await walk(s.x + 4.0, s.z - 1.6, 0.6, 20.0, false)
	look(s.x + 4.0, s.z - 3.0)
	await step(5)
	want(label() == "Weave", "at the loom: " + label())
	await eye("loom")
	var t := secs_played
	for i in 6: if Play.count("sailcloth") < 6: await make("sailcloth")
	want(Play.count("sailcloth") == 6, "sailcloth: %d in %.0f s, flax left %d" % [Play.count("sailcloth"), secs_played - t, Play.count("flax")])

## Rope, the slip on the beach by his stone, and the three times he works on her.
func leg_ship() -> void:
	var s: Dictionary = Ch1.land()
	await outdoors()
	hints(3)
	await fetch(["wood", "fiber", "stone"])
	await more("fiber", 30)
	for i in 6: if Play.count("rope") < 6: await make("rope")
	var g: Variant = _slipway(Vector2(s.x, s.z))
	if g == null:
		say("!! no slip can be laid by his stone")
		return
	say("   a slip costs %s, %.0f m from his stone" % [Builder.price("slip"), Vector2(g.x - s.x, g.z - s.z).length()])
	for k in Builder.price("slip"): await more(k, int(Builder.price("slip")[k]))
	if not await lay("slip", g.x, g.z, g.a): return
	for i in 3:
		var K: Dictionary = Data.items().KARVE[i].c
		if K.has("wood"): await more("wood", int(K.wood))
		for k in K: if Play.count(k) < K[k]: say("   lacks %s: %d of %d" % [k, Play.count(k), K[k]])
		if Play.count("leather") < K.get("leather", 0): await hunt("deer")
		await walk(g.x + cos(g.a) * 2.8, g.z - sin(g.a) * 2.8, 0.7, 120.0, false)
		await idle()
		var t := secs_played
		want(await shipwright(i + 1), "stage %d: %.0f s" % [i + 1, secs_played - t])
		await secs(1.5)
		await eye("stage%d" % (i + 1))
	want(Ship.at() != null, "she floats")

## Out past the last island.
func leg_out() -> void:
	hints(3)
	var b: Hull = Ship.at()
	await walk(b.x, b.z, 3.2, 90.0, false)
	look(b.x, b.z)
	await step(5)
	say("   by the ship, %.1f m off: '%s'" % [dist(b.x, b.z), label()])
	if label().begins_with("Take") or label().begins_with("Board") or label().begins_with("Step") or label().begins_with("Go ab"): await use(label())
	await secs(2.0)
	if Play.S.aboard != 3: say("!! not aboard: %s" % label())
	await eye("aboard")
	var t0 := secs_played
	var goal: float = b.yaw
	var n := 0
	while Play.S.aboard == 3 and not Play.S.c1.get("sailed") and secs_played - t0 < 420.0:
		if b.on > 0.004 and absf(b.v) < 0.1:
			key(KEY_A, false)
			key(KEY_D, false)
			while b.sail: tap(KEY_S)
			key(KEY_S)
			await secs(9.0)
			key(KEY_S, false)
			key(KEY_D)
			await secs(6.0)
			n += 1
		if int((secs_played - t0) * 60.0) % 15 == 0:
			goal = _open_way(b)
			if not b.sail: tap(KEY_W)
		var d := wrapf(goal - b.yaw, -PI, PI)
		key(KEY_A, d > 0.15)
		key(KEY_D, d < -0.15)
		await step()
	_stop()
	say("   sailed out: %s after %.0f s, at %.0f, %.0f, %.1f o'clock; %d times on the sand" % [Play.S.c1.get("sailed"), secs_played - t0, b.x, b.z, Play.S.day.t, n])
	await secs(1.0)
	await eye("open")
	await secs(8.0)
	await eye("after")

## The heading with the longest open water before her, the way to the edge of home water.
func _open_way(b: Hull) -> float:
	var best := b.yaw
	var m := -1e9
	for i in 48:
		var a := i * TAU / 48.0
		var u := 0.0
		for r in range(8, 420, 8):
			if Land.coast(b.x + sin(a) * r, b.z + cos(a) * r) > -7.0: break
			u = r
		var out_ := Vector2(b.x + sin(a) * u, b.z + cos(a) * u).length() - Vector2(b.x, b.z).length()
		var v := u + out_ * 0.6 - absf(wrapf(a - b.yaw, -PI, PI)) * 40.0
		if v > m:
			m = v
			best = a
	return best

## The first seconds after a save is opened: every tenth of a second a picture.
func leg_open() -> void:
	for i in 12:
		await eye("t%02d" % i)
		await secs(0.35)

## What he sees who presses B without ever having built a bench.
func leg_board() -> void:
	tap(KEY_B)
	await secs(4.0)
	await eye("belt")
	say("   the six: %s; may be built: %s" % [Builder.belt, Builder.belt.map(func(k): return Builder.may(k))])
	button(MOUSE_BUTTON_RIGHT)
	await step(3)
	button(MOUSE_BUTTON_RIGHT, false)
	await secs(1.0)
	await eye("pieces")
