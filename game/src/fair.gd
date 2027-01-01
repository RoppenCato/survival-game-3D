class_name Fair
extends RefCounted
## Who comes to a town's market from the quarters round it (Angus, GD, 2027-01-01: "from 9.5 to 14 the city's people come there from the quarters round it"; how, and the numbers, mine). Nobody is made up for it: from nine o'clock those who
## have neither a post, a stall nor a part in any story leave their own quarter by its own ways, one after another till the market is full; where the grounds of the two quarters lie over each other they go over into the other's (Folk.Soul.v),
## and are at the market what everybody is there (Errand.fair): buyers and talkers out on the paving. When it is over, or it rains, they go home the same way. Where the hero sees neither end of it they are there at once.
##   tick(dt)     after everybody's step (Folk.tick): who sets out, who goes over
##   sends(q)     Folk._pick asks it: where he is to go for that now, or null
##   comes(q)     he is at the place where the two grounds meet

const NEAR := 170.0               ## metres from middle to middle: that is a quarter of the same town
const OUT := [8.8, 13.0]          ## the hours they set out in: a quarter to an hour's walk before it begins
const MOST := 6
const ROOM := 26                  ## no more of them set out while so many are there, or on their way
const STAYS := 0.35               ## so many of a quarter stay there whatever is on
const HERE := ["market", "knot", "bite", "word", "rest", "look_on", "chase", "follow", "eaves", "cloth", "indoors", "in", "sell", "relieve"]      ## (who trades at home may mind a stall here)

static var out: Array[Folk.Soul] = []        ## those who are away, or on their way there or back. Soul.more.fair: {host, from: quarters, at: where the two meet, st: "goes", "there", "back", ...}
static var _over: Array[Folk.Soul] = []
static var _ways := {}            ## where the grounds of two quarters meet, Vector2.INF: nowhere
static var _t := 0.0

static func forget() -> void:
	out.clear()
	_over.clear()
	_ways.clear()

static func tick(dt: float) -> void:
	for q in _over: _goes_over(q)
	_over.clear()
	_t -= dt
	if _t > 0.0: return
	_t = 0.5
	for q: Folk.Soul in out.duplicate():
		var f: Dictionary = q.more.fair
		if f.st == "goes" and not (f.from.on and f.host.on): _stays(q)
		elif f.st != "goes" and not f.host.on: _home_at_once(q)      # he has gone so far from the market that it sleeps
		elif f.st == "there" and _late(q) and not _in_sight(Vector2(q.x, q.z)) and not _in_sight(f.at): _home_at_once(q)
	if Play.S.day.t < OUT[0] or Play.S.day.t > OUT[1] or Folk._was_wet: return
	for v: Folk.Place in Folk._places:
		if v.on and v.laid and v.ground != null and v.ground.stalls.size() >= Errand.STALLS: _calls(v)      # (those under Skuggaby have no ground)

static func _calls(host: Folk.Place) -> void:
	for turn in 3:
		if out.size() >= MOST or _full(host): return
		var best: Folk.Place = null
		var m := STAYS
		for w: Folk.Place in Folk._places:      # out of whichever quarter has most of its people at home
			if w == host or not w.on or not w.laid or w.ground == null or Vector2(w.p.focus[0] - host.p.focus[0], w.p.focus[1] - host.p.focus[1]).length() > NEAR or not w.who.any(_may) or _way(host, w) == Vector2.INF: continue
			var home := w.who.filter(func(q: Folk.Soul) -> bool: return not q.more.has("fair")).size()
			var part := home / float(home + out.filter(func(q: Folk.Soul) -> bool: return q.more.fair.from == w).size()) + randf() * 0.1
			if part > m:
				m = part
				best = w
		if best == null: return
		var L := best.who.filter(_may)
		if L.is_empty(): return
		var q: Folk.Soul = L.pick_random()
		var at := _way(host, best)
		for o: Folk.Soul in [q] + best.who.filter(func(c: Folk.Soul) -> bool: return c.more.has("child") and q.e in c.e.kin and _free(c)):      # a child goes with whoever's it is
			o.more.fair = {"host": host, "from": best, "at": at, "st": "goes", "tries": 0}
			out.append(o)
			if not _in_sight(Vector2(o.x, o.z)) and (not _in_sight(Vector2(host.p.focus[0], host.p.focus[1])) or not _in_sight(at)): _there_at_once(o)

static func _full(host: Folk.Place) -> bool:
	var n := out.filter(func(q: Folk.Soul) -> bool: return q.more.fair.host == host and q.more.fair.st == "goes").size()
	for q in host.who: n += int(Vector2(q.x, q.z).distance_to(host.ground.mid) < 25.0)
	return n >= ROOM

static func _may(q: Folk.Soul) -> bool: return not q.more.has("child") and _free(q)
## He has nothing that keeps him: no post, no stall, no name in the lore (a quest may look for him there), no beast that goes about with him.
static func _free(q: Folk.Soul) -> bool:
	return q.e != null and q.post == null and q.talk is int and not q.talk and not (q.more.has("fair") or q.more.has("beat") or q.more.has("id") or q.more.has("late")) and not q.e.tags.has("keeper") and not Pets.list.any(func(p: Pets.Pet) -> bool: return p.who == q)

## Where one of the places along the streets of either lies on the ground of both, with a way to it from the two middles. Worked out once.
static func _way(host: Folk.Place, w: Folk.Place) -> Vector2:
	var k := Vector2i(host.i, w.i)
	if _ways.has(k): return _ways[k]
	var a := Vector2(host.p.focus[0], host.p.focus[1])
	var b := Vector2(w.p.focus[0], w.p.focus[1])
	var L: Array[Vector2] = []
	for v: Folk.Place in [host, w]: for s: Errand.Place in v.ground.has.get("stroll", []): if host.net.is_free(s.x, s.z) and w.net.is_free(s.x, s.z): L.append(Vector2(s.x, s.z))
	L.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.distance_to(a) + p.distance_to(b) < q.distance_to(a) + q.distance_to(b))
	_ways[k] = Vector2.INF
	for p in L.slice(0, 4):
		if host.net.path(p, a).size() > 1 and w.net.path(p, b).size() > 1:
			_ways[k] = p
			break
	return _ways[k]

static func _late(q: Folk.Soul) -> bool: return Folk._was_wet or Play.S.day.t > Errand.FAIR[1] + 0.6 * fposmod(q.i * 0.618, 1.0) or Play.S.day.t < OUT[0]

static func sends(q: Folk.Soul) -> Folk.Spot:
	if not q.more.has("fair") or q.e.act != "" and q.e.k + 1 < q.e.steps.size(): return null
	var f: Dictionary = q.more.fair
	if f.st == "there" and _late(q): f.st = "back"
	if f.st == "there": return null
	f.tries += 1
	if f.tries > 4:      # there is no way after all
		if f.st == "goes": _stays(q)
		else: f.st = "there"
		return null
	var s := Folk._here(f.at.x, f.at.y, q.yaw)
	s.is_ = "goes_over"
	return s

static func comes(q: Folk.Soul) -> void:
	q.t = 0.3
	if q.more.has("fair") and not q in _over: _over.append(q)

static func _stays(q: Folk.Soul) -> void:
	q.more.erase("fair")
	out.erase(q)

static func _goes_over(q: Folk.Soul) -> void:
	var f: Dictionary = q.more.get("fair", {})
	if f.is_empty(): return
	var there: bool = f.st == "goes"
	var to: Folk.Place = f.host if there else f.from
	Folk._off(q)
	q.v.who.erase(q)
	q.v.ground.who.erase(q.e)
	q.v = to
	var k := 0
	while k < to.who.size() and to.who[k].i < q.i: k += 1
	to.who.insert(k if not there else to.who.size(), q)      # at home everybody keeps his place in the row
	to.ground.who.append(q.e)
	q.spot = null
	q.t = 0.0
	if there:
		f.st = "there"
		f.tries = 0
		f.merge({"can": q.e.can, "plan": q.e.plan, "home": q.e.home})
		q.e.can = PackedStringArray(Array(q.e.can).filter(func(n: String) -> bool: return n in HERE))
		q.e.plan = []
		q.e.home = null
		return
	q.e.can = f.can
	q.e.plan = f.plan
	q.e.home = f.home
	_stays(q)
	if not to.on:
		q.fig.visible = false
		q.d = 1e9
		q.solid[1] = -9999.0
		q.stale = true

static func _put(q: Folk.Soul, at: Vector2) -> void:
	q.x = at.x
	q.z = at.y
	q.st = "stay"
	q.path = PackedVector2Array()
	q.y = 0.0
	q.level = Folk._floor(q)
	q.y = q.level

## Nobody sees it: he is in the middle of something at the market already, or, where that would be before the hero's eyes, just coming in to it.
static func _there_at_once(q: Folk.Soul) -> void:
	var f: Dictionary = q.more.fair
	_goes_over(q)
	_put(q, f.at)
	var s := Folk._pick(q, true)
	if s == null: return
	if _in_sight(Vector2(s.x, s.z)): Folk._go(q, s)
	else: Folk._stand_at(q, s)

static func _home_at_once(q: Folk.Soul) -> void:
	var f: Dictionary = q.more.fair
	f.st = "back"
	_goes_over(q)
	_put(q, f.at)

static func _in_sight(p: Vector2) -> bool:
	var to := p - Folk._him
	return to.length() < 12.0 or to.length() < 80.0 and to.normalized().dot(Vector2(Folk._ahead.x, Folk._ahead.z).normalized()) > 0.3
