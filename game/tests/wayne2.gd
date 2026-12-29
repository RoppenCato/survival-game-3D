extends "res://tests/wayne1.gd"
## Wayne, QA: chapter 2 as a stranger plays it, from the start screen on. As wayne1: he walks, sails, fights, talks and buys by the player's own keys and mouse, and each leg goes on from where the last one saved:
##   sh tools/play.sh wayne2 title C:/folder [every=12] [react=0.33] [from=301 to=302]
## A crossing to another water opens the game anew: the rest of the leg goes on by itself (`then_<leg>`). The saves are user://trial_saves/301.save and on, never the player's.

const LEGS2 := ["title", "home", "south", "city", "jarl", "market", "skarvik", "raid", "after", "men", "home2", "north", "below", "lodger", "hill", "cairn", "map", "helm", "loot", "bedfall", "blade", "skuggaby", "apples", "voices", "lodger2", "raid3", "leave", "law", "smith"]
const FIRST2 := 300

static var stage := 0             ## how often the game has been opened anew in this leg
static var total := 0.0           ## seconds of play in this leg before that

func play() -> void:
	every = float(main.args.get("every", "12"))
	frame = int(main.args.get("frame", "6"))
	react = float(main.args.get("react", "0.33"))
	var leg: String = main.args.get("only", "title")
	var i := LEGS2.find(leg.get_slice("+", 0))
	var j := LEGS2.find(leg.get_slice("+", leg.get_slice_count("+") - 1))
	Play.trial = true
	_count = stage * 1000
	if leg != "title" and not opened:
		opened = true
		main.load_game(int(main.args.get("from", FIRST2 + i)))
		return
	Play.slot = FIRST2 + 50 + maxi(i, 0)
	_was = h().p
	_hp = Play.S.hp
	if stage == 0 and leg != "title": _state(leg)
	stage += 1
	if stage > 1: await _on(leg.get_slice("+", 0))
	else:
		for l in leg.split("+"):
			if l != leg: say("-- now " + l)
			await call("leg_" + l)
	await until(func(): return not h().down and UI.fading == null, 25.0)      # who lies fallen is not written down
	Play.slot = int(main.args.get("to", FIRST2 + j + 1))
	Play.save()
	_sum(leg)
	say("saved %d: %s; worn %s; quests %s" % [Play.slot, bag(), Play.S.gear.values(), _open()])

func _on(leg: String) -> void: await call("then_" + leg)

func _state(leg: String) -> void:
	say("== %s: in %s, day %d, %.1f o'clock, %s, health %.0f; bag %s; worn %s; quests %s" % [leg, Waters.now, Play.S.day.n, Play.S.day.t, Play.S.season, Play.S.hp, bag(), Play.S.gear.values(), _open()])

func _sum(leg: String) -> void:
	_gap("do", _t_do)
	_gap("see", _t_see)
	say("-- %s: %.1f minutes; on foot %.0f m, at sea %.0f m; hurt by %s; fell %s; day %d, %.1f o'clock, health %.0f" % [leg, secs_played / 60.0, metres, rowed, hurt, falls, Play.S.day.n, Play.S.day.t, Play.S.hp])
	say("-- longest with nothing to do or take: %.0f s %s; with nothing even seen: %.0f s %s" % [_most.do[0], _most.do[1], _most.see[0], _most.see[1]])
	say("-- on the way: %s" % [seen_])

func step(n := 1) -> void:
	for i in n:
		if not is_inside_tree(): await _never      # another water: the next one goes on
		await super(1)

## What the corner of the picture says he is after.
func followed() -> String:
	var id := Quests.followed()
	for q in Quests.open_list(): if q.id == id: return "%s: %s" % [q.title, q.line]
	return "(nothing)"

func marks_() -> void: say("   marks: %s" % [Quests.marks().map(func(m): return "%s%s %.0f m" % [m.id, m.w, dist(m.x, m.z)])])

# ---- the start screen ----

func leg_title() -> void:
	if stage == 1:
		UI.open("title")
		await secs(1.5)
		await eye("title")
		await press_on("New game")
		await secs(0.5)
		await eye("new")
		await press_on("Chapter 2")
		await secs(0.4)
		await eye("chapter2")
		await press_on("Begin")
		await secs(20.0)
		say("!! Begin did not begin")

## He is there: what he sees, in the order his eye goes.
func then_title() -> void:
	_state("title")
	for k in [0.3, 2.0, 4.0, 6.0]:
		await secs(k)
		await eye("first")
	say("   he follows " + followed())
	say("   marks: %s" % [Quests.marks().map(func(m): return m.id + m.w)])
	await turn(TAU, 9.0)
	say("   the prompt: " + label())
	await secs(2.0)

func leg_home() -> void:
	await hints(3)
	await eye("hint")
	await panel(KEY_TAB, "bag")
	await panel(KEY_L, "book")
	await panel(KEY_M, "map")
	if Main.it.smith:
		await walk(Main.it.smith.x, Main.it.smith.z, 2.0, 40.0, false)
		look(Main.it.smith.x, Main.it.smith.z)
		await step(6)
		say("   by Arnor: " + label())
		await talk("Talk")

# ---- at sea ----

## On foot to his ship and up to her helm, by the prompt.
func aboard() -> bool:
	if Play.S.aboard == 3: return true
	var b: Variant = Ship.at()
	if b == null:
		say("!! he has no ship here")
		return false
	await walk(b.x, b.z, 4.5, 200.0, false)
	for i in 12:
		look(b.x, b.z)
		await step(4)
		if label() == "Go aboard" or label().begins_with("Take the helm") or label().begins_with("Board"): break
		key(KEY_W)
		await secs(0.35)
		key(KEY_W, false)
	say("   by the ship, %.1f m off: '%s'" % [dist(b.x, b.z), label()])
	await eye("by_ship")
	tap(KEY_E)
	var ok := await until(func(): return Play.S.aboard == 3 and not Hull.leaping(), 14.0)
	await secs(1.0)
	return want(ok, "he has the helm")

## The way for a ship: deep water, well off the shores.
func _deep_way(a: Vector2, b: Vector2) -> Array:
	var s := 10.0
	var r := Rect2(a, Vector2.ZERO).expand(b).grow(260.0 if a.distance_to(b) < 700.0 else 900.0)
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, ceili(r.size.x / s), ceili(r.size.y / s))
	g.cell_size = Vector2(s, s)
	g.offset = r.position
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for j in g.region.size.y:
		for i in g.region.size.x:
			var p := r.position + Vector2(i, j) * s
			var k := Land.coast(p.x, p.y)
			var deep := Land.height(p.x, p.y)
			if k > -7.0 or deep > -1.0 or k > -40.0 and _jetty(p): g.set_point_solid(Vector2i(i, j))
			elif k > -40.0 or deep > -1.5: g.set_point_weight_scale(Vector2i(i, j), 8.0 if k > -16.0 or deep > -1.5 else 3.0)
	var at := func(q: Vector2) -> Vector2i:
		var c := Vector2i(((q - r.position) / s).round()).clamp(Vector2i.ZERO, g.region.size - Vector2i.ONE)
		for n in 12:
			for dx in range(-n, n + 1):
				for dy in range(-n, n + 1):
					var e := c + Vector2i(dx, dy)
					if maxi(absi(dx), absi(dy)) == n and g.is_in_boundsv(e) and not g.is_point_solid(e): return e
		return c
	var path := Array(g.get_point_path(at.call(a), at.call(b), true))
	var out_ := []
	for i in path.size():
		if i % 4 == 0 and i > 0 or i == path.size() - 1: out_.append(path[i])
	return out_

## A jetty stands there or close by, which he sees and his chart does not know.
func _jetty(p: Vector2) -> bool:
	for i in 9: if Build.deck(p.x + (i % 3 - 1) * 4.0, p.y + (i / 3 - 1) * 4.0, 1.6) > 0.1: return true
	return false

## Under sail to a place, by the open water between, sail taken in as he comes near. True if she came within r. A crossing on the way opens the game anew.
func sail(x: float, z: float, r := 25.0, most := 600.0, night := false) -> bool:
	var b: Variant = Ship.at()
	var t0 := secs_played
	var from := Vector2(b.x, b.z)
	var way: Array = _deep_way(from, Vector2(x, z))
	if Waters.now == "south":      # straight out from between the jetties, and straight in again: his chart does not know them, his eyes would
		var quay := func(q: Vector2) -> bool: return absf(q.x) < 170.0 and q.y > 370.0 and q.y < 450.0
		if quay.call(from): way = [Vector2(from.x, 475.0)] + _deep_way(Vector2(from.x, 475.0), Vector2(x, z))
		if quay.call(Vector2(x, z)): way = way.filter(func(q: Vector2) -> bool: return not quay.call(q)) + [Vector2(x, 478.0)]
	say("   under sail to %.0f, %.0f: %.0f m as the gull flies" % [x, z, from.distance_to(Vector2(x, z))])
	var long := 0.0
	for i in way.size(): long += (from if i == 0 else way[i - 1]).distance_to(way[i])
	if long > 0.0: say("   %.0f m by water" % long)
	var top := 0.0
	var sands := 0
	var still := 0.0
	for i in way.size() + 1:
		var last := i == way.size()
		var q: Vector2 = Vector2(x, z) if last else way[i]
		while Play.S.aboard == 3 and secs_played - t0 < most and Vector2(b.x - q.x, b.z - q.y).length() > (r if last else 22.0):
			var left := Vector2(b.x - x, b.z - z).length()
			var d := wrapf(atan2(q.x - b.x, q.y - b.z) - b.yaw, -PI, PI)
			key(KEY_A, d > 0.06)
			key(KEY_D, d < -0.06)
			var want_ := 1 if left < r + 60.0 or absf(d) > 1.2 else 2
			if b.on > 0.004 and absf(b.v) < 0.15:
				sands += 1
				say("   on the sand at %.0f, %.0f" % [b.x, b.z])
				while b.sail or b.rows: tap(KEY_S)
				key(KEY_S)
				if absf(d) > 0.4: key(KEY_D if d > 0.0 else KEY_A)      # her stern the other way, so that her bow comes round
				var since := secs_played
				await until(func(): return secs_played - since > 14.0 and Land.coast(b.x, b.z) < -24.0, 24.0)
				key(KEY_S, false)
				if sands > 4: return want(false, "she lies on the sand at %.0f, %.0f" % [b.x, b.z])
			if b.sail < want_ and int(secs_played * 30.0) % 20 == 0: tap(KEY_W)
			elif b.sail > want_: tap(KEY_S)
			await step()
			top = maxf(top, b.v)
			still = still + 1.0 / 60.0 if absf(b.v) < 0.3 else 0.0
			if still > 5.0 and still < 5.02:      # against something: astern a little, as anybody would
				say("   held at %.0f, %.0f, astern" % [b.x, b.z])
				while b.sail or b.rows: tap(KEY_S)
				key(KEY_S)
				await secs(8.0)
				key(KEY_S, false)
			if still > 25.0:
				await eye("lies_still")
				return want(false, "she comes no further at %.0f, %.0f, '%s'" % [b.x, b.z, label()])
	key(KEY_A, false)
	key(KEY_D, false)
	for i in 5: if b.sail or b.rows: tap(KEY_S)
	await until(func(): return absf(b.v) < 0.8, 12.0)
	say("   at %.0f, %.0f after %.0f s, at best %.1f m a second, %d times on the sand, %.1f o'clock" % [b.x, b.z, secs_played - t0, top, sands, Play.S.day.t])
	return Vector2(b.x - x, b.z - z).length() < r + 15.0

## Ashore by E, wherever that sets him.
func ashore() -> bool:
	for i in 16:
		if label().begins_with("Step") or label() == "Ashore": break
		await secs(0.4)
	for i in 12:      # not near enough yet: in a little by the oars
		if label().begins_with("Step") or label() == "Ashore": break
		if Ship.at().rows == false and Ship.at().sail == 0: tap(KEY_W)
		await secs(1.0)
	while Ship.at().sail or Ship.at().rows: tap(KEY_S)
	var l := label()
	tap(KEY_E)
	await until(func(): return not Play.S.aboard and not Hull.leaping() and h().ground, 14.0)
	await secs(0.8)
	return want(not Play.S.aboard and not h().swim, "ashore by '%s' at %.0f, %.0f, %.1f up" % [l, h().p.x, h().p.z, h().p.y])

## On and on past the last land until the mist takes him, by the compass alone.
func out_by(way: Vector2, most := 500.0) -> void:
	var b: Variant = Ship.at()
	var t0 := secs_played
	var at := Vector2(b.x, b.z)
	var goal := at + way * 200.0
	for i in 200:      # the last open water that way from where she lies
		if Land.coast(goal.x, goal.y) < -(Ship.OUT + 4.0): break
		goal += way * 20.0
	say("   past the last land %.0f m off" % at.distance_to(goal))
	await sail(goal.x, goal.y, 5.0, most)
	key(KEY_W)
	await secs(20.0)
	say("!! no crossing: at %.0f, %.0f, %.0f from land, mist %.2f, %.0f s" % [b.x, b.z, Land.coast(b.x, b.z), Crossing.mist, secs_played - t0])

func leg_south() -> void:
	if not await aboard(): return
	await eye("helm")
	await out_by(Vector2(0, 1))

func then_south() -> void:
	_state("south")
	want(Waters.now == "south", "he is in %s" % Waters.now)
	await secs(3.0)
	await eye("mist")
	await secs(4.0)
	await eye("landfall")
	say("   he follows " + followed())
	await panel(KEY_M, "map")
	await sail(6.0, 420.0, 12.0, 300.0)
	await eye("quay")
	await ashore()
	await eye("ashore")

# ---- the city ----

static var _net_: AStar2D = null

## The streets and roads of the south as a net (data/south/ways.json): a man on a street sees where it goes.
func net() -> AStar2D:
	if _net_ != null: return _net_
	_net_ = AStar2D.new()
	var n := 0
	var ends := []
	for w: Array in JSON.parse_string(FileAccess.get_file_as_string("res://data/south/ways.json")):
		if (w[0] as String).begins_with("ashore net"): continue
		var last := -1
		var first := n
		var was := Vector2.INF
		for q: Array in w[1]:
			var p := Vector2(q[0], q[1])
			for k in (maxi(1, ceili(was.distance_to(p) / 3.2)) if was != Vector2.INF else 1):      # long legs in between
				var u := p if was == Vector2.INF else was.lerp(p, (k + 1) / float(maxi(1, ceili(was.distance_to(p) / 3.2))))
				_net_.add_point(n, u)
				if last >= 0: _net_.connect_points(n, last)
				last = n
				n += 1
			was = p
		ends.append([first, n])
	for q: Array in ends:      # the end of one way is by another, if a few steps off
		for e: int in [q[0], q[1] - 1]:
			var best := -1
			for j in n: if (j < q[0] or j >= q[1]) and _net_.get_point_position(e).distance_to(_net_.get_point_position(j)) < (14.0 if best < 0 else _net_.get_point_position(e).distance_to(_net_.get_point_position(best))): best = j
			if best >= 0: _net_.connect_points(e, best)
	for i in n:
		for j in range(i + 1, n):
			if absf(_net_.get_point_position(i).x - _net_.get_point_position(j).x) < 4.2 and _net_.get_point_position(i).distance_to(_net_.get_point_position(j)) < 4.2 and absf(_high(i) - _high(j)) < 1.0: _net_.connect_points(i, j)      # never over the edge of a terrace
	return _net_

func _high(i: int) -> float: return Land.height(_net_.get_point_position(i).x, _net_.get_point_position(i).y)

## Along the streets when it is far, over the ground for the rest. In the north and at home as wayne1.
func walk(x: float, z: float, r := 2.0, most := 240.0, take := true) -> bool:
	if Waters.now != "south" or Vector2(h().p.x, h().p.z).length() > 620.0 or dist(x, z) < 20.0: return await super(x, z, r, most, take)
	var g := net()
	var a := g.get_closest_point(Vector2(h().p.x, h().p.z))
	var b := g.get_closest_point(Vector2(x, z))
	if g.get_point_position(a).distance_to(Vector2(h().p.x, h().p.z)) > 40.0 or g.get_point_position(b).distance_to(Vector2(x, z)) > 60.0: return await super(x, z, r, most, take)
	var t0 := secs_played
	var way := g.get_point_path(a, b)
	if way.is_empty():
		say("   no street from here to %.0f, %.0f" % [x, z])
		return await super(x, z, r, most, take)
	if way[0].distance_to(Vector2(h().p.x, h().p.z)) > 6.0 and h().p.y > 0.0 and Land.coast(h().p.x, h().p.z) > 2.0: await super(way[0].x, way[0].y, 2.5, 60.0, take)
	var ok := await along(way, func() -> bool: return dist(x, z) < maxf(r, 4.0), most)
	if dist(x, z) <= r: return true
	return await super(x, z, r, maxf(12.0, most - (secs_played - t0)), take) and ok

## Runs along a line of points, a few metres ahead of himself, until something is so. False if he was held up for good.
func along(way: PackedVector2Array, done := Callable(), most := 240.0) -> bool:
	var i := 0
	var t0 := secs_played
	var was := Vector2(h().p.x, h().p.z)
	var held := 0
	var stood := 0.0
	key(KEY_W)
	while i < way.size() and secs_played - t0 < most and not h().down:
		while i < way.size() and dist(way[i].x, way[i].y) < 2.2: i += 1
		if i >= way.size() or done.is_valid() and done.call(): break
		if _foes(12.0):
			_stop()
			await brawl()
			key(KEY_W)
		main.view.yaw = lerp_angle(main.view.yaw, atan2(way[i].x - h().p.x, way[i].y - h().p.z), 0.16)
		key(KEY_SHIFT, Play.S.st > 70.0 or main.hands.k.shift > 0.0 and Play.S.st > 22.0)
		key(KEY_W)
		await step()
		var now := Vector2(h().p.x, h().p.z)
		if now.distance_to(was) > 0.5:
			was = now
			stood = 0.0
			continue
		stood += F
		if stood < 1.2: continue
		stood = 0.0
		held += 1
		say("   held up on the street at %.1f, %.1f before %.1f, %.1f: %s" % [now.x, now.y, way[i].x, way[i].y, label()])
		await eye("heldup")
		if held > 6: break
		key(KEY_W, false)      # a step back and to the side, as anyone does who has run into a stall
		key(KEY_S)
		await secs(0.3)
		key(KEY_S, false)
		var s := KEY_A if held % 2 else KEY_D
		key(s)
		await secs(0.5)
		key(s, false)
	_stop()
	return held <= 6

## Whoever stands nearest and has not been spoken with, as one talks with people on a quay. so many of them.
func chat(n: int, within := 40.0, more := false) -> void:
	for i in n:
		var l: Array = Folk.list.filter(func(q): return dist(q.x, q.z) < within and absf(q.y - h().p.y) < 3.0 and not _met.has("said:" + q.n) and not q.get("post"))
		if l.is_empty(): return
		l.sort_custom(func(a, b): return dist(a.x, a.z) < dist(b.x, b.z))
		_met["said:" + l[0].n] = true
		if not await meet(l[0].n, 40.0) and not more: say("   gives up on " + l[0].n)
		if UI.is_open() == "market":
			await eye("wares")
			UI.shut()
		await secs(0.4)

## Up and always up, as one goes who has only been told that the jarl sits at the top: at every corner the street that climbs most and that he has not gone.
func climb(done: Callable, most := 420.0) -> bool:
	var g := net()
	var t0 := secs_played
	var m0 := metres
	var been := {}
	var at := g.get_closest_point(Vector2(h().p.x, h().p.z))
	var back: Array[int] = []
	var turns := 0
	while secs_played - t0 < most and not done.call():
		been[at] = true
		var best := -1
		var worth := -1e9
		for q in g.get_point_connections(at):
			if been.has(q): continue
			var u := g.get_point_position(q)
			# how high it goes within the next steps that way
			var top := Land.height(u.x, u.y)
			var seen := {at: true, q: true}
			var line := [q]
			for k in 6:
				var more := []
				for m in line:
					for o in g.get_point_connections(m):
						if seen.has(o) or been.has(o): continue
						seen[o] = true
						more.append(o)
						top = maxf(top, Land.height(g.get_point_position(o).x, g.get_point_position(o).y))
				line = more
			if top > worth:
				worth = top
				best = q
		if best < 0:
			if back.is_empty(): break
			at = back.pop_back()
			turns += 1
		else:
			back.append(at)
			for q in g.get_point_connections(at): if g.get_point_position(q).distance_to(g.get_point_position(best)) < 2.5: been[q] = true
			at = best
		var p := g.get_point_position(at)
		if dist(p.x, p.y) > 5.0: await along(PackedVector2Array([p]), done, 12.0)
	_stop()
	say("   always up: %.0f s, %.0f m, to %.0f, %.0f, %.0f m high; %d steps back out of blind ways" % [secs_played - t0, metres - m0, h().p.x, h().p.z, h().p.y, turns])
	return done.call()

func leg_city() -> void:
	if not Play.S.away: tap(KEY_R)
	await secs(0.5)
	await turn(TAU, 8.0)
	await chat(3)
	await walk(0.0, 366.0, 3.0, 60.0, false)
	say("   before the gate: %s; he follows %s" % [Village.place_at(h().p.x, h().p.z).get("name"), followed()])
	await eye("gate")
	await meet("Ubbe", 30.0)
	await walk(0.0, 340.0, 3.0, 40.0, false)
	await secs(3.0)
	await eye("inside")
	say("   he follows " + followed())
	await hints(1)
	await secs(1.0)
	await eye("hint")
	await panel(KEY_M, "map")

func leg_jarl() -> void:
	marks_()
	var o: Variant = Folk.by_name("Onund")
	say("   the jarl is at %s, %s, %.1f o'clock" % [[o.x, o.z] if o else null, o.st if o else null, Play.S.day.t])
	var ok := await climb(func() -> bool:
		var q: Variant = Folk.by_name("Onund")
		return q != null and dist(q.x, q.z) < 14.0, 500.0)
	want(ok, "he finds the jarl by going up")
	await eye("top")
	await panel(KEY_M, "map")
	if not ok:
		await hints(1)
		o = Folk.by_name("Onund")
		await walk(o.x, o.z, 3.0, 300.0, false)
	await meet("Onund")
	await eye("jarl")
	await secs(4.0)
	say("   he follows " + followed())
	await hints(3)
	await eye("hint")
	await meet("Onund")
	await meet("Onund")
	marks_()
	await panel(KEY_M, "map")
	await panel(KEY_L, "book")
	await chat(3)

# ---- the market ----

## All that lies on a merchant's board and what it costs; what he is given for what he carries.
func wares_(id: String) -> void:
	var had := Play.count("silver")
	say("   %s has: %s" % [id, ", ".join(Trade.wares(id).map(func(it: String) -> String: return "%s%s %d" % ["%d " % Trade.lot(it) if Trade.lot(it) > 1 else "", it, Trade.price(it)]))])
	var mine := {}
	for q in Play.S.slots: if q and Trade.wants(id, q.it): mine[q.it] = "%s: %d for %d, has %d" % [q.it, Trade.offer(q.it).n, Trade.offer(q.it).s, Play.count(q.it)]
	say("      wants of his: %s; he has %d silver" % [", ".join(mine.values()), had])

## A press on the board, as with the mouse. his: a ware; else a thing out of his own bag.
func deal(it: String, his := true, times := 1) -> bool:
	var m: UiMarket = UI.it.panels.market
	var at := Vector2(-1, -1)
	if his:
		var i := m.wares().find(it)
		if i >= 0: at = m.tile(i).get_center()
	else:
		for i in Play.SLOTS: if at.x < 0.0 and Play.S.slots[i] and Play.S.slots[i].it == it: at = m.cell(i).get_center()
	if at.x < 0.0: return false
	var was := [Play.count(it), Play.count("silver")]
	for i in times:
		var e := InputEventMouseMotion.new()
		e.position = m.get_global_transform() * at
		e.global_position = e.position
		get_viewport().push_input(e, true)
		await secs(0.15)
		click_at(e.position)
		await secs(0.2)
	say("      %s %s: %d to %d, silver %d to %d; '%s'" % ["buys" if his else "sells", it, was[0], Play.count(it), was[1], Play.count("silver"), m.said])
	return Play.count("silver") != was[1]

func click_at(at: Vector2) -> void:
	button(MOUSE_BUTTON_LEFT, true, at)
	button(MOUSE_BUTTON_LEFT, false, at)

## To a merchant, by the way he finds, and the board open.
func shop(who: String) -> bool:
	if not await meet(who, 200.0): return false
	await until(func(): return UI.is_open() == "market", 3.0)
	if not want(UI.is_open() == "market", "%s lays out the wares" % who): return false
	await secs(0.4)
	await eye("wares_" + who)
	return true

func leg_market() -> void:
	for who in ["Estrid", "Skjalm", "Bodil", "Eadric", "Palne"]:
		if not await shop(who): continue
		var id: String = Trade.last
		wares_(id)
		if who == "Bodil":
			await deal("roastVenison", false, 6)
			await deal("apple")
		if who == "Skjalm": await deal("flintAxe", false)
		if who == "Palne": await deal("timber", false, 2)
		await eye("dealt_" + who)
		UI.shut()
		await secs(0.4)
	await eye("quay")

# ---- a raid ----

## Where one lands by a guarded place, and the way out from it.
func landing(id: String) -> Array:
	var P := RaidPlaces.of(id)
	var land := RaidPlaces.middle(id) + Vector2(P.land[0], P.land[1])
	var out_ := Vector2(sin(P.land[2] + PI), cos(P.land[2] + PI))
	var p := land
	while Land.height(p.x, p.y) > -0.7: p += out_ * 0.5
	return [land, p, out_]

## By the ground its people know (Wits.net), bent or not. What comes at him is fought. True if he got there.
func trek(to: Vector2, near := 1.0, most := 90.0) -> bool:
	if Wits.net == null: return await walk(to.x, to.y, near, most, false)
	var t0 := secs_played
	var way: PackedVector2Array = Wits.net.path(Vector2(h().p.x, h().p.z), to)
	var i := 1
	var stood := 0.0
	var was := Vector2(h().p.x, h().p.z)
	var held := 0
	while secs_played - t0 < most and not h().down:
		var at := Vector2(h().p.x, h().p.z)
		if at.distance_to(to) < near: break
		if _foes(14.0) and RaidLoot.held() == null:
			_stop()
			await brawl()
			way = Wits.net.path(Vector2(h().p.x, h().p.z), to) if Wits.net else PackedVector2Array()
			i = 1
			continue
		while i < way.size() and at.distance_to(way[i]) < 0.5: i += 1
		var next: Vector2 = way[i] if i < way.size() else to
		main.view.yaw = lerp_angle(main.view.yaw, atan2(next.x - at.x, next.y - at.y), 0.3)
		key(KEY_W)
		await step()
		if at.distance_to(was) > 0.4:
			was = at
			stood = 0.0
		else: stood += F
		if stood > 1.6:
			stood = 0.0
			held += 1
			if held == 1: say("   held up at %.1f, %.1f on his way to %.1f, %.1f: %s" % [at.x, at.y, to.x, to.y, label()])
			if held > 6: break
			if label() in ["Open", "Open the gate", "Lift the bar", "Work the bar up"]:
				say("   at a door: " + label())
				tap(KEY_E)
				await secs(3.6)
			else:
				tap(KEY_SPACE)
				var s := KEY_A if randf() < 0.5 else KEY_D
				key(s)
				await secs(0.5)
				key(s, false)
			way = Wits.net.path(Vector2(h().p.x, h().p.z), to) if Wits.net else PackedVector2Array()
			i = 1
	_stop()
	return Vector2(h().p.x, h().p.z).distance_to(to) < near + 0.1

func how_it_is() -> String:
	return "roused %s, %d of them stand: %s; his: %s; health %.0f; taken %s, stowed %s" % ["no" if Raid.roused < 0.0 else "for %.0f s" % (Raid.clock - Raid.roused), Raid.fighters().size(), Raid.men.map(func(m: RaidMen) -> String: return m.mood),
		Fellow.crew.map(func(f: Fellow) -> String: return "%s %s" % [f.name_, f.mood]), Play.S.hp, RaidLoot.got, RaidLoot.great.filter(func(q): return q.stowed).map(func(q): return q.k)]

## To where one lands by the place he was told of.
func to_place(id: String) -> bool:
	if not await aboard(): return false
	await panel(KEY_M, "map")
	var L := landing(id)
	var off: Vector2 = L[1] + L[2] * 55.0
	if not want(await sail(off.x, off.y, 14.0, 400.0), "off %s" % id): return false
	await eye("off_" + id)
	say("   it is %.1f o'clock; %s awake to him: '%s'" % [Play.S.day.t, id, Raid.here])
	return true

func leg_skarvik() -> void:
	say("   he follows " + followed())
	await hints(3)
	await tp(0.0, 392.0, 0.0, 410.0)      # down through the streets he has come up by
	await to_place("skarvik")

## In by the shore, and what there is to be had; as one who has never done it.
func plunder(id: String, most := 600.0, share := 1.0) -> void:
	var t0 := secs_played
	var L := landing(id)
	var b: Variant = Ship.at()
	key(KEY_W)      # slowly in
	key(KEY_W, false)
	while secs_played - t0 < 60.0 and Vector2(b.x - L[1].x, b.z - L[1].y).length() > 6.0 and b.on < 0.004:
		var d := wrapf(atan2(L[1].x - b.x, L[1].y - b.z) - b.yaw, -PI, PI)
		key(KEY_A, d > 0.06)
		key(KEY_D, d < -0.06)
		if Vector2(b.x - L[1].x, b.z - L[1].y).length() < 16.0: while b.sail or b.rows: tap(KEY_S)
		await step()
	_stop()
	for i in 4: if b.sail or b.rows: tap(KEY_S)
	await secs(2.0)
	if not await ashore(): return
	await secs(1.5)
	await eye("landed")
	say("   " + how_it_is())
	if Hird.can_call():
		tap(KEY_G)
		await secs(0.3)
		await eye("orders")
		tap(KEY_1)
		await secs(7.0)
		say("   his men: " + how_it_is())
	tap(KEY_C)
	var tried := {}
	while secs_played - t0 < most and not h().down and Raid.here != "":
		if _foes(16.0): await brawl()
		if Play.S.hp < 50.0: await eat()
		if main.args.has("carry") and Fellow.crew.size() and Fellow.order.k != "carry" and Raid.roused >= 0.0 and Raid.fighters().all(func(q: RaidMen) -> bool: return q.b.p.distance_to(h().p) > 25.0):      # nobody hinders them: G, and the number of "Carry"
			tap(KEY_G)
			await secs(0.4)
			for i in Fellow.words().size(): if Fellow.words()[i] == "carry": tap(KEY_1 + i)
			await secs(0.4)
			say("   the word is " + str(Fellow.order.k))
			await eye("carry")
		var best: Variant = null
		var m := 1e9
		for c: Dictionary in RaidLoot.chests:
			if c.open or tried.has(str(c.at)) or c.get("hidden", false) and not Play.S.did.has("heard:" + id): continue
			var d := dist(c.at.x, c.at.z)
			if d < m:
				m = d
				best = c
		if best == null:
			for q: Dictionary in RaidLoot.great:
				if q.stowed or q.by != null or tried.has(str(q.at)): continue
				var d := dist(q.at.x, q.at.z) + 200.0
				if d < m:
					m = d
					best = q
		if best == null: break
		if RaidLoot.home() >= RaidLoot.wealth() * share: break
		tried[str(best.at)] = true
		var ok := await trek(Vector2(best.at.x, best.at.z), 1.3)
		look(best.at.x, best.at.z)
		await step(4)
		var l := label()
		if not ok or l == "(nothing)":
			say("   no use: %s at %.0f, %.0f, prompt %s, %.1f m off" % [best.get("label", best.get("k", "?")), best.at.x, best.at.z, l, dist(best.at.x, best.at.z)])
			await eye("nouse")
			continue
		if l.begins_with("Work"):
			tap(KEY_E)
			await secs(4.0)
			await trek(Vector2(best.at.x, best.at.z), 1.3)
			l = label()
		tap(KEY_E)
		await secs(0.7)
		say("   %s: '%s'; %s" % [best.get("label", best.get("k", "?")), l, how_it_is()])
		await eye("took")
		if RaidLoot.held() != null:
			await trek(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z), 2.6, 120.0)
			say("   by the ship with it: " + label())
			if not await use("Stow"): await eye("nostow")
			await secs(0.5)
	main.hands.sneak_on = false
	say("   %.0f s ashore; %s" % [secs_played - t0, how_it_is()])
	if h().down: await secs(12.0)
	if Play.S.aboard != 3:
		if Fellow.crew.size():
			tap(KEY_G)
			await step(4)
			await eye("orders2")
			for i in Fellow.words().size(): if Fellow.words()[i] == "ship": tap(KEY_1 + i)
		await trek(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z), 2.0, 60.0)
		await aboard()
	var b2: Variant = Ship.at()
	var out_: Vector2 = Vector2(b2.x, b2.z) + L[2] * 130.0
	await sail(out_.x, out_.y, 20.0, 90.0)
	await eye("reckoning")
	say("   it gave %s of %s; %s; silver %d; in the ship %s; raids %s" % [Raid.last.get("home"), Raid.last.get("of"), Raid.last.get("how"), Play.count("silver"), Ship.at().rec.get("loot", []), Play.S.get("raids")])

## The sea he has sailed once already: off a guarded place with her, he at the helm.
func off_place(id: String, hour: float) -> void:
	var L := landing(id)
	var off: Vector2 = L[1] + L[2] * 55.0
	Ship.put(off.x, off.y, atan2(-L[2].x, -L[2].y))
	Ship.helm()
	Play.S.day.t = hour
	Main.it.sky.hour = hour
	await secs(4.0)

func leg_raid() -> void:
	if Play.S.aboard != 3: await off_place("skarvik", 22.5)
	await plunder("skarvik")

# ---- left at sea, and opened again ----

static var _lay := Vector3.ZERO

func leg_helm() -> void:
	await tp(0.0, 392.0, 0.0, 410.0)
	if not await aboard(): return
	await sail(6.0, 560.0, 20.0, 60.0)
	_lay = Vector3(Ship.at().x, Ship.at().z, Ship.at().yaw)
	Play.slot = 370
	Play.save()
	main.load_game(370)
	await secs(30.0)

func then_helm() -> void:
	await secs(1.0)
	var b: Variant = Ship.at()
	want(Play.S.aboard == 3 and Vector2(b.x - _lay.x, b.z - _lay.y).length() < 6.0, "opened again he is at her helm: aboard %s, she %.0f m from where she lay, he at %.0f, %.0f" % [Play.S.aboard, Vector2(b.x - _lay.x, b.z - _lay.y).length(), h().p.x, h().p.z])
	await eye("helm_again")
	await sail(6.0, 412.0, 12.0, 60.0)
	await ashore()
	Play.save()
	want(Play.S.helm == null and Play.S.p != null, "and ashore the save has him ashore")

## Back to the jarl with it.
func leg_after() -> void:
	say("   he follows " + followed())
	await hints(2)
	Ship.put(9.0, 480.0, PI)      # the way back, sailed once already
	Ship.helm()
	await secs(1.0)
	await sail(9.0, 412.0, 12.0, 120.0)
	await ashore()
	await secs(1.0)
	await walk(Ship.at().x, Ship.at().z, 5.0, 20.0, false)
	look(Ship.at().x, Ship.at().z)
	await step(6)
	say("   by the ship: %s" % label())
	marks_()
	if not Play.S.away: tap(KEY_R)
	await tp(44.0, 46.0, 0.0, 40.0)      # up through the streets he knows
	await meet("Onund", 400.0)
	if Quests._state("quest.raid") != "done":      # he sleeps: morning is waited for, and he tries again
		say("   by his bed: " + label())
		Play.S.day.t = 8.0
		Main.it.sky.hour = 8.0
		await secs(20.0)
		await meet("Onund", 60.0)
	await secs(5.0)
	say("   he follows " + followed())
	await eye("after")
	marks_()
	await panel(KEY_L, "book")

# ---- three fellows ----

func leg_men() -> void:
	say("   he follows " + followed())
	await hints(3)
	await tp(0.0, 380.0, -19.0, 370.0)
	for who in ["Sven", "Eskil", "Dunstan"]:
		var n: int = Hird.all().size()
		if not await meet(who, 400.0): continue
		await secs(1.0)
		await eye("joined_" + who)
		want(Hird.all().size() > n, "%s is his: %s" % [who, Hird.all()])
	await eye("epleton")
	for q in Folk.list: if q.d < 40.0: say("      here: %s, %s" % [q.n, q.role])
	say("   by an apple tree: %d apples" % Play.count("apple"))
	marks_()
	await panel(KEY_L, "book")

# ---- home with it, and copper ----

func leg_home2() -> void:
	if not await aboard(): return
	await secs(2.0)
	await eye("crew_aboard")
	await out_by(Vector2(0, -1), 900.0)

func then_home2() -> void:
	_state("home2")
	want(Waters.now == "home", "home water: %s" % Waters.now)
	await secs(4.0)
	await eye("home_water")
	say("   he follows " + followed())
	var s := HirdHome.stone()
	await panel(KEY_M, "map")
	await sail(s.x, s.y + 40.0, 18.0, 500.0)
	await ashore()
	await secs(6.0)
	await eye("home_shore")
	var b: Variant = Ship.at()
	await walk(b.x, b.z, 5.0, 60.0, false)
	look(b.x, b.z)
	await step(6)
	var had := Play.count("silver")
	say("   by the ship: '%s'; under deck %s" % [label(), b.rec.get("loot", [])])
	if b.rec.get("loot", []): await use("Bring the loot ashore")
	await secs(1.5)
	await eye("loot_ashore")
	say("   silver %d to %d; %s" % [had, Play.count("silver"), bag()])
	for i in 3:
		await walk(Main.it.smith.x, Main.it.smith.z, 2.0, 120.0, false)
		look(Main.it.smith.x, Main.it.smith.z)
		await step(6)
		await talk("Talk")
		await secs(0.6)
	say("   he follows " + followed())
	await hints(3)
	await panel(KEY_F, "build")
	if UI.is_open(): UI.shut()
	marks_()

# ---- the north ----

func leg_north() -> void:
	if not await aboard(): return
	say("   he follows " + followed())
	if main.args.has("sailed"): Ship.put(559.0, -1000.0, PI)      # six minutes round the big island, sailed once already
	await out_by(Vector2(0, -1), 900.0)

func then_north() -> void:
	_state("north")
	want(Waters.now == "north", "he is in the north: %s" % Waters.now)
	await secs(3.0)
	await eye("mist_north")
	await secs(4.0)
	await eye("landfall_north")
	say("   he follows " + followed())
	await hints(3)
	await panel(KEY_M, "map")
	await sail(20.0, 130.0, 25.0, 600.0)
	await eye("fjord")
	await sail(12.0, 60.0, 14.0, 240.0)
	await eye("skuggaby_sea")
	await leg_skuggaby()

func leg_skuggaby() -> void:
	await sail(34.0, 12.0, 5.0, 60.0)
	if not await ashore(): return
	await secs(2.0)
	await eye("skuggaby")
	await meet("Grima", 300.0)
	await secs(3.0)
	say("   he follows " + followed())
	await hints(3)
	await meet("Grima")
	marks_()
	await chat(3)
	await panel(KEY_M, "map")

## Into the hall under the hill, by its own mouth.
func below(on: bool) -> bool:
	var m: Dictionary = Data.home().mouth
	if on: await walk(m.out.x, m.out.z, 2.0, 200.0, false)
	else: await under(Cave.AT.x, Cave.AT.z - 1.0, 1.2)
	await secs(0.5)
	say("   at the mouth: " + label())
	await eye("mouth")
	if Cave.inside() != on: tap(KEY_E)
	var ok := want(await until(func(): return Cave.inside() == on and UI.fading == null, 20.0), "under the mountain" if on else "out in the snow")
	return ok

func leg_below() -> void:
	if not await below(true): return
	await secs(2.0)
	await eye("warmhall_first")
	var q: Variant = Folk.by_name("Mosa")
	say("   Mosa is at %s" % [[q.x, q.z] if q else null])
	if q: await under(q.x, q.z, 2.4)
	await eye("mosa")
	await meet("Mosa", 60.0)
	await secs(2.0)
	say("   he follows " + followed())
	await hints(3)
	await meet("Mosa", 60.0)
	say("   apples %d, copper ore %d; he follows %s" % [Play.count("apple"), Play.count("copperOre"), followed()])
	await below(false)

## Down past the Red Hall to him who does not pay, with a torch in the shield's hand; and back to Mosa.
func leg_lodger() -> void:
	if not Cave.inside() and not await below(true): return
	await secs(1.0)
	if not Play.count("apple") and not Play.S.did.has("gave:apple:mosa"): Play.give("apple", 3)      # the voyage south and back for them is sailed: legs home2 and north, and Epleton in "apples"
	var q: Variant = Folk.by_name("Mosa")
	if q: await under(q.x, q.z, 2.4)
	for i in 3: await meet("Mosa", 60.0)
	say("   apples %d, copper ore %d" % [Play.count("apple"), Play.count("copperOre")])
	say("   he follows " + followed())
	await hints(3)
	var torch: Variant = Play.count("torch")
	say("   torches %s" % torch)
	tap(KEY_T)
	await secs(1.0)
	var W := Cave.path()
	var t0 := secs_played
	for i in W.size():
		if h().down or secs_played - t0 > 200.0: break
		if Beasts.list.any(func(b): return b.k == "brute" and b.alive and b.d < 16.0): break
		await go(W[i].x, W[i].z, 1.4, 16.0, func(): return not _foes(9.0).is_empty())
		if _foes(9.0):
			_stop()
			say("   %s at %.0f, %.0f" % [_foes(9.0).map(func(b): return b.k), h().p.x - Cave.AT.x, h().p.z - Cave.AT.z])
			await eye("met_below")
			await brawl(150.0)
	say("   %.0f s down; %s" % [secs_played - t0, Beasts.list.filter(func(b): return b.alive and b.d < 40.0).map(func(b): return "%s %.0f m hp %.0f" % [b.k, b.d, b.hp])])
	await eye("lodger")
	if _foes(26.0): await brawl(200.0)
	await eye("lodger_after")
	if falls:      # and once more, as anybody would
		await until(func(): return not h().down and UI.fading == null, 25.0)
		await secs(4.0)
		say("   he wakes at %.0f, %.0f with %.0f health, the lodger has %s left" % [h().p.x, h().p.z, Play.S.hp, Beasts.list.filter(func(b): return b.k == "brute").map(func(b): return roundf(b.hp))])
	say("   the lodger is %s; health %.0f; fell %s" % ["dead" if Play.S.did.has("killed:brute") else "there still", Play.S.hp, falls])

## The hill that walks: told of by Grima, looked for by night with those he has.
func leg_hill() -> void:
	if not Play.S.did.has("killed:brute"):
		say("   (the lodger counts as beaten from here on)")
		Play.did("killed:brute")
	if not Cave.inside(): await below(true)
	var q: Variant = Folk.by_name("Mosa")
	if q: await under(q.x, q.z, 2.4)
	await meet("Mosa", 60.0)
	say("   copper ore %d" % Play.count("copperOre"))
	await below(false)
	Play.S.hp = Play.max_hp()
	await meet("Grima", 200.0)
	say("   he follows " + followed())
	await hints(3)
	marks_()
	say("   clues: %s" % [Ch2.clues().map(func(m): return m.l)])
	Play.S.day.t = 20.5
	Main.it.sky.hour = 20.5
	await secs(4.0)
	if Hird.can_call():
		tap(KEY_G)
		await secs(6.0)
	say("   with him: %s" % [Fellow.crew.map(func(f): return f.name_)])
	var m: Array = Waters.it.marks.thurs
	await walk(m[0] - 60.0, m[1] + 10.0, 8.0, 300.0)
	await eye("rimfonn")
	for i in 40:
		var L := Beasts.list.filter(func(b): return b.k == "thurs")
		if L:
			look(L[0].p.x, L[0].p.z)
			if i % 8 == 0:
				say("   %.1f o'clock: the hill %.0f m off, %s, health %.0f" % [Play.S.day.t, L[0].d, L[0].st, L[0].hp])
				await eye("hill_%d" % i)
			if Play.S.did.has("seen:thurs") and L[0].d < 30.0: break
		await secs(1.5)
	if _foes(40.0): await brawl(150.0)
	await eye("rimfonn_after")
	say("   the hill %s; fell %s, health %.0f" % [Beasts.list.filter(func(b): return b.k == "thurs").map(func(b): return "%.0f left" % b.hp), falls, Play.S.hp])

## The map of the city by itself, and the board of keys.
func leg_map() -> void:
	for q in [[0.0, 330.0], [12.0, 250.0], [40.0, 160.0], [-40.0, 200.0], [90.0, 260.0], [-90.0, 280.0], [20.0, 60.0]]:
		await tp(q[0], q[1])
		await secs(0.4)
	await tp(12.0, 250.0, 12.0, 200.0)
	await secs(1.0)
	await eye("small")
	await panel(KEY_M, "map")

# ---- the odd ways ----

## What came of the raid, brought ashore at home: where he can do it, and what it is worth.
func leg_loot() -> void:
	var b: Variant = Ship.at()
	say("   under deck %s; silver %d" % [b.rec.get("loot", []), Play.count("silver")])
	if dist(b.x, b.z) > 40.0: await tp(b.x - 9.0, b.z, b.x, b.z)      # down through the streets he knows
	for r: float in [10.0, 7.0, 5.0, 3.5]:
		await walk(b.x, b.z, r, 40.0, false)
		look(b.x, b.z)
		await step(8)
		say("   %.0f m off: '%s'" % [dist(b.x, b.z), label()])
		if label().begins_with("Bring"): break
	await eye("loot_prompt")
	tap(KEY_E)
	await secs(3.0)
	await eye("loot_done")
	say("   silver %d; under deck %s; %s" % [Play.count("silver"), b.rec.get("loot", []), bag()])

## He has slept at the inn in Steinborg, raids another island and falls there: his bed is in the south, his ship by the raided place.
func leg_bedfall() -> void:
	var beds: Array = Village.beds.filter(func(q): return q.x > -400.0 and q.z > 0.0)
	var q: Dictionary = beds[0]
	Play.S.bed = {"x": q.x, "y": q.get("y", Land.height(q.x, q.z)), "z": q.z}
	say("   his bed is at %.0f, %.0f" % [q.x, q.z])
	await off_place("skarvik", 22.5)
	var L := landing("skarvik")
	await sail(L[0].x, L[0].y, 12.0, 200.0, true)
	if not await ashore(): return
	await secs(12.0)
	say("   raided %s; she at %.0f, %.0f" % [Raid.here, Ship.at().x, Ship.at().z])
	Play.S.hp = 1.0
	Play.die()
	await secs(14.0)
	var b: Variant = Ship.at()
	want(not h().down, "up again at %.0f, %.0f, health %.0f; she at %.0f, %.0f: %.0f m off" % [h().p.x, h().p.z, Play.S.hp, b.x, b.z, dist(b.x, b.z)])
	want(Land.land_at(h().p.x, h().p.z) == Land.land_at(b.x, b.z) or dist(b.x, b.z) < 200.0, "and she lies by the island he wakes on")
	await eye("woke")

## Blows in the air at the folk of the city, and a blade drawn before the watchman: what is said.
func leg_blade() -> void:
	await tp(0.0, 392.0, 0.0, 380.0)
	await secs(3.0)
	hand("flintSpear")
	for i in 5:
		var L: Array = Folk.list.filter(func(q): return q.d < 60.0 and absf(q.y - h().p.y) < 2.0)
		L.sort_custom(func(a, b): return a.d < b.d)
		if L.is_empty(): break
		await go(L[0].x, L[0].z, 1.6, 14.0)
		look(L[0].x, L[0].z)
		await step(4)
		click()
		await secs(0.7)
		await eye("struck_%d" % i)
		say("   a blow at %s: \"%s\" %s" % [L[0].n, UI.said.get("who", ""), UI.said.get("x", "")])
		await secs(5.5)

## Does Epleton have more apples than it wants?
func leg_apples() -> void:
	var had := Play.count("apple")
	say("   clues: %s" % [Ch2.clues().map(func(m): return m.l)])
	for n: String in ["Oswy", "Wynfled", "Gyrid"]: if Folk.by_name(n): await meet(n, 60.0)
	want(Play.count("apple") == had + 3, "apples %d to %d, once a day" % [had, Play.count("apple")])

## What his fellows say on the way: the last stretch out of the south, over, and in to the shore at home.
var _heard := ""

func _listen() -> void:
	var t: String = UI.said.get("x", "")
	if t != "" and t != _heard: say("   %.0f s, %s: \"%s\"" % [secs_played, UI.said.get("who", ""), t])
	_heard = t

func leg_voices() -> void:
	await tp(0.0, 392.0, 0.0, 410.0)
	if not await aboard(): return
	Ship.put(430.0, -150.0, PI)
	Ship.helm()
	get_tree().process_frame.connect(_listen)
	await out_by(Vector2(-0.4, -0.9), 400.0)

func then_voices() -> void:
	get_tree().process_frame.connect(_listen)
	want(Waters.now == "home", "home water: %s" % Waters.now)
	var s := HirdHome.stone()
	await sail(s.x, s.y + 75.0, 14.0, 300.0)
	await secs(16.0)

## Again, as one who has fallen to him once: what is left of him, and does the torch help?
func leg_lodger2() -> void:
	say("   he wakes at %.0f, %.0f with %.0f health; %s" % [h().p.x, h().p.z, Play.S.hp, bag()])
	Play.S.hp = maxf(Play.S.hp, 60.0)
	await leg_lodger()

## With three men, by the keys: first they come along, then they carry.
func leg_raid3() -> void:
	await off_place("alderholt", 22.5)
	await plunder("alderholt", 360.0)

## He lands with them, calls them ashore, and sails off alone.
func leg_leave() -> void:
	await off_place("alderholt", 22.5)
	var L := landing("alderholt")
	await sail(L[1].x, L[1].y, 8.0, 60.0)
	if not await ashore(): return
	await secs(1.0)
	say("   by the ship: " + how_it_is())
	tap(KEY_G)
	await secs(0.3)
	tap(KEY_1)
	await secs(9.0)
	say("   his men: " + how_it_is())
	tap(KEY_G)
	await secs(0.3)
	tap(KEY_2)      # hold here
	await secs(1.0)
	var at := h().p as Vector3
	var b: Variant = Ship.at()
	await trek(Vector2(RaidLoot.ship.at.x, RaidLoot.ship.at.z) if RaidLoot.ship else Vector2(b.x, b.z), 2.0, 60.0)
	look(b.x, b.z)
	await step(6)
	say("   by her: '%s'" % label())
	await eye("leave_prompt")
	if not await aboard(): return
	await sail(b.x + L[2].x * 150.0, b.z + L[2].y * 150.0, 20.0, 90.0)
	await secs(4.0)
	say("   off with %s of his %s; along %s; crew ashore %s; last raid %s" % [Hird.figs.keys(), Hird.all(), Hird.along(), Fellow.crew.map(func(f): return f.name_), Raid.last])
	await eye("left")

## A blow at one of the tussar, and at a man of Skuggaby.
func leg_law() -> void:
	if not await below(true): return
	hand("flintSpear")
	for n: String in ["Mosa", "Kvist", "Grastein"]:
		var q: Variant = Folk.by_name(n)
		if q == null: continue
		await under(q.x, q.z, 1.7)
		look(q.x, q.z)
		await step(4)
		click()
		await secs(0.8)
		say("   a blow at %s: \"%s\" %s" % [n, UI.said.get("who", ""), UI.said.get("x", "")])
		await eye("blow_" + n)
		await secs(6.0)
	say("   health %.0f, foes %s" % [Play.S.hp, _foes(30.0).map(func(b): return b.k)])

## Home with Mosa's copper: Arnor, and a smithy by what he and the corner say. Stone and wood are given him (gathered often enough in chapter 1); the way from the north is sailed once already.
func leg_smith() -> void:
	for q: Array in [["copperOre", 32], ["stone", 44], ["wood", 24], ["leather", 3]]: Play.give(q[0], q[1], true)
	await secs(2.0)
	say("   he follows " + followed())
	await hints(2)
	marks_()
	if Play.S.day.t > 17.0 or Play.S.day.t < 7.0:
		Play.S.day.t = 8.5
		Main.it.sky.hour = 8.5
		await secs(10.0)
	await _arnor()
	await eye("arnor")
	await secs(4.0)
	await hints(3)
	var asked := {}
	for k: String in ["charClamp", "furnace", "smithHearth", "anvil"]:
		say("   %s: may %s, costs %s" % [k, Builder.may(k), Builder.price(k)])
		for it: String in Builder.price(k): asked[it] = int(asked.get(it, 0)) + int(Builder.price(k)[it])
	say("   the four ask for %s; he has %s" % [asked, bag()])
	tap(KEY_F)
	await secs(0.8)
	await eye("board")
	tap(KEY_F)
	await secs(0.4)
	var c: Variant = Play.pieces("claim")[0] if not Play.pieces("claim").is_empty() else h().p
	var t0 := secs_played
	var free: Array[Vector2] = []
	for r: float in [6.0, 8.0, 10.0, 12.0, 14.0]:
		for i in 16:
			var g := Vector2(c.x + sin(i * PI / 8.0) * r, c.z + cos(i * PI / 8.0) * r)
			if free.all(func(f: Vector2) -> bool: return f.distance_to(g) > 2.9) and Ch1.refuse({"k": "furnace", "x": g.x, "y": Land.height(g.x, g.y), "z": g.y, "a": 0.0}) == "" and not Build.bars(g.x, g.y, Land.height(g.x, g.y) + 0.5): free.append(g)
	var hearth_at := Vector2.INF
	for k: String in ["charClamp", "furnace", "smithHearth"]:
		if free.is_empty(): break
		var g: Vector2 = free.pop_front()
		await _laid(k, g)
		if k == "smithHearth": hearth_at = g
	for w: Array in [["charClamp", "charcoal", 1], ["furnace", "copperBar", 4]]:
		var q: Variant = Play.pieces(w[0])[0] if not Play.pieces(w[0]).is_empty() else null
		if q == null: continue
		await walk(q.x, q.z, 1.9, 40.0, false)
		look(q.x, q.z)
		await step(6)
		say("   at the %s: '%s'" % [w[0], label()])
		await eye(w[0])
		tap(KEY_E)
		await secs(0.8)
		await eye(w[0] + "_open")
		for i in int(w[2]): await _worked(w[1])
		if UI.is_open(): tap(KEY_TAB)
		await secs(0.4)
	free.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(hearth_at) < b.distance_to(hearth_at))
	if not free.is_empty(): await _laid("anvil", free[0])
	var v: Variant = Play.pieces("anvil")[0] if not Play.pieces("anvil").is_empty() else null
	if v:
		if not await walk(v.x, v.z, 1.8, 12.0, false):      # round the bench and the stones, which this bot does not find
			for i in 12:
				var p := Vector2(v.x + sin(i * PI / 6.0) * 1.5, v.z + cos(i * PI / 6.0) * 1.5)
				if Build.bars(p.x, p.y, Land.height(p.x, p.y) + 0.5) == null:
					await tp(p.x, p.y, v.x, v.z)
					break
		look(v.x, v.z)
		await step(6)
		say("   at the anvil: '%s'; the hearth %.1f m off" % [label(), hearth_at.distance_to(Vector2(v.x, v.z))])
		tap(KEY_E)
		await secs(0.8)
		await eye("anvil_open")
		await _worked("copperAxe")
		await eye("axe")
		if UI.is_open(): tap(KEY_TAB)
	await secs(3.0)
	say("   %.0f s of work; %s; he follows %s" % [secs_played - t0, bag(), followed()])
	await _arnor()
	await eye("done")

## Over to Arnor, E, and what he says.
func _arnor() -> void:
	var a: Variant = Main.it.smith
	await until(func(): return Main.it.smith != null, 20.0)
	a = Main.it.smith
	if a == null: return say("!! no Arnor at home")
	await walk(a.x, a.z, 2.0, 90.0, false)
	look(a.x, a.z)
	await step(6)
	say("   by Arnor (%s): '%s'" % [a.get("at"), label()])
	await talk("Talk")

func _laid(k: String, g: Vector2) -> void:
	await walk(g.x, g.y, 3.0, 40.0, false)
	await secs(2.0)
	var o := {"k": k, "x": g.x, "y": Land.height(g.x, g.y), "z": g.y, "a": 0.0}
	if not Builder.may(k) or not Play.can(Builder.price(k)):
		say("!! %s: may %s, costs %s, has %s" % [k, Builder.may(k), Builder.price(k), bag()])
		return
	if Build.place(k, o.x, o.y, o.z, 0.0) == null: say("!! %s does not stand there" % k)
	else: Play.pay(Builder.price(k))

## Begun on the open board and waited for.
func _worked(it: String) -> void:
	var R := Play.known().filter(func(r: Dictionary) -> bool: return r.it == it)
	if R.is_empty() or not Crafting.begin(R[0]):
		say("!! %s: %s; %s" % [it, "not known" if R.is_empty() else "not begun, asks for %s" % [R[0].c], bag()])
		return
	var t := secs_played
	await until(func(): return Crafting.job.is_empty(), 60.0)
	say("   %s in %.0f s" % [it, secs_played - t])
