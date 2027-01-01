class_name Wayside
extends Node3D
## People met outside the villages (Robin, 2026-12-31: "Sparingly outside of villages/towns cause thats the "heros workplace". But some ideas outside of villages: poor people at a smaller camp in the woods; fishermen on a boat or by water;
## women picking flowers in the mountains/forest"). Where they may be is a rule's (tools/world/wayside.py, wayside.json of each water), who they are and what they do plain data (src/wayside_of.gd), what stands about them src/wayside_sets.gd,
## what they say the lore's (game/text/life.json, `wayside`). Here is when: the wild stays quiet. How and all numbers are mine; docs/state/wayside.md.
##
## The rule of silence, in three:
##   a day has few of them: those who stay, and TODAY others, never two within APART of each other;
##   after one has been met, whoever he does not know yet stays away for QUIET seconds of going about;
##   nobody comes or goes nearer than AWAY before his eyes.
## They go on the villages' errands (src/errand.gd) over a small ground of their own; Folk moves them, and does not know them otherwise: they are in none of its lists.

const TODAY := [2, 3]            ## so many beside those who stay, from and to
const APART := 130.0              ## metres between two on the same day: in the woods neither is seen from the other
const QUIET := 420.0
const NEAR := 42.0               ## he has met them when he has been so near
const AWAY := 112.0
const WAKE := 185.0              ## so far off they are there and at what they do
const SLEEP := 205.0
const ROOM := 17.0               ## his own ground and what he has built is no nearer to any of them
const FLEES := 4.2               ## a blow struck so near them, and they go
const LONG := 150.0              ## seconds they are at most on their way home before they are gone

class Meet:
	var id := ""
	var K := {}                  ## of WaysideOf.KIND
	var words := {}              ## of life.json
	var all: Array = []          ## its places
	var n := -1                  ## which of them it has today; -1: it is not here today
	var at := {}
	var site: WaysideSets.Site = null
	var v: Folk.Place = null
	var boat: WaysideBoat = null
	var way: WaysideWay = null
	var herd: WaysideHerd = null
	var d := 1e9
	var was := 1e9
	var out := false             ## they are there
	var dog: Pets.Pet = null
	var runs := false            ## he has struck at them: they run
	var goes := 0.0              ## seconds they have been on their way home; 0: they are not
	var held := false            ## he came too near while the place was empty: it stays so until he has gone
	var called := false          ## the first word has been said this time
	var begun := false           ## and this time counts as met
	var souls: Array[Folk.Soul]:
		get: return v.who if v else ([] as Array[Folk.Soul])

static var it: Wayside
static var list: Array[Meet] = []
static var _day := -1
static var _year := ""            ## the season their places stand in
static var _t := 0.0
static var _fresh := true        ## the first moments of a game: whoever is near is simply there
static var _calls: Array = []    ## what is called just now: [who, the words, seconds it has stood, how long it stands], one after another
static var _glass: UiSlate
static var _wet := false

# ---------------------------------------------------------------- the beginning

const NO_BOAR := 45.0             ## as near one of their places no boar, wolf or bear has its bed: it wanders 24 metres from it and sees him ten off

static var _by := {}              ## the water: [Vector2 ...]
## Whether somebody has his place here, whom a beast's bed would leave no peace (Ch1._let_live, before the wayside is set out).
static func lives_by(x: float, z: float) -> bool:
	var w := Waters.now
	if not _by.has(w):
		_by[w] = []
		var f := Waters.path("wayside.json")
		if FileAccess.file_exists(f): for q: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(f)):
			if WaysideOf.KIND.has(q.id): for a: Dictionary in q.at: if not a.has("way"): _by[w].append(Vector2(a.x, a.z))
	return _by[w].any(func(p: Vector2) -> bool: return p.distance_to(Vector2(x, z)) < NO_BOAR)

static func start() -> void:
	it = null
	list = []
	_calls = []
	_glass = null
	_day = -1
	_t = 0.0
	_fresh = true
	_wet = false
	_year = ""
	WaysideSets._turf = {}
	var f := Waters.path("wayside.json")
	if not FileAccess.file_exists(f) or Arena.here or Grounds.on(): return
	it = Wayside.new()
	it.name = "Wayside"
	Main.it.add_child(it)
	WaysideDoings.lay()
	Acts.more.merge(WaysideOf.laid(), true)
	var told := {}
	for w: Dictionary in Text.file("life").get("wayside", []): told[w.id] = w
	for q: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(f)):
		if not WaysideOf.KIND.has(q.id) or not told.has(q.id): continue
		var m := Meet.new()
		m.id = q.id
		m.K = WaysideOf.KIND[q.id]
		m.words = told[q.id]
		m.all = q.at
		list.append(m)
		if m.K.get("sea"):
			m.boat = WaysideBoat.new()
			it.add_child(m.boat)
		it._people(m)
		if m.K.has("walks"):
			m.way = WaysideWay.new(m)
			m.way.seats(m.all[0])
		if m.K.has("herd"): m.herd = WaysideHerd.new()
		if m.K.has("dog"): m.dog = _dog(m)
	for m in list:
		if m.id == "herbs": for at: Dictionary in m.all: if _free(at): WaysideSets.meadow(at, [])
		if m.K.get("stays") and _free(m.all[0]): m.site = WaysideSets.lay(m.id, m.all[0], mem(m.id))

func _exit_tree() -> void:
	WaysideMore._blue = null
	for m in list:      # they hold on to one another, as a village's do (Folk._exit_tree)
		if m.way:
			if m.way.cart: m.way.cart.w = null
			m.way.m = null
		if m.herd: m.herd.m = null
		if m.site and m.site.cuts >= 0: WorkerThreadPool.wait_for_task_completion(m.site.cuts)
		if m.v == null: continue
		if m.v.task >= 0: WorkerThreadPool.wait_for_task_completion(m.v.task)
		m.v.task = -1
		for q in m.v.who:
			if q.e:
				if m.v.ground: Errand.drop(m.v.ground, q.e)
				q.e.who = null
			Things.movers.erase(q.solid)
			UiNames.more.erase(q)
			q.e = null
			q.v = null
			q.mate = null
			q.by = null
		m.v.ground = null
		m.v.who = []
	if it == self:
		it = null
		list = []

## Those of a meeting, as Folk has its own: figures made while the game loads, so that nothing halts when he comes near.
func _people(m: Meet) -> void:
	var v := Folk.Place.new()
	v.i = -1      # no village: neither the rite nor a feast asks for them
	v.p = {"name": "", "i": -1, "focus": [0.0, 0.0]}
	m.v = v
	for w: Dictionary in m.words.who:
		var K: Dictionary = WaysideOf.WHO.get(w.name, {})
		var q := Folk.Soul.new()
		q.n = w.name
		q.role = K.get("role", "farmer")
		q.woman = w.woman
		q.i = v.who.size()
		q.v = v
		q.more = {"calling": w.calling, "unknown": true, "id": "way:" + str(w.name).to_lower(), "look": K.get("look", {})}
		q.fig = figure(q, K.get("look", {}))
		q.fig.visible = false
		add_child(q.fig)
		q.pace = K.get("pace", 1.3)
		q.e = Errand.One.new()
		q.e.who = q
		q.e.n = q.n
		q.e.seed_ = hash(q.n) % 9973
		q.e.tags = PackedStringArray(["child" if w.has("age") and w.age < 13 else q.role, "woman" if q.woman else "man"])
		q.e.can = PackedStringArray(K.get("does", []))
		q.e.plan = K.get("plan", []).map(func(p: Array) -> Array: return [p[0], p[1], -1])
		q.e.shift = 0.1 * (q.i - 1)
		q.solid[6] = 100000 + q.i
		Things.movers.append(q.solid)
		v.who.append(q)
	UiNames.more.append_array(v.who)

## A dog of their own, as the villages have them (src/pets.gd): it smells whoever comes, and may be patted.
static func _dog(m: Meet) -> Pets.Pet:
	if Pets.it == null: return null
	var q := Pets.Pet.new()
	q.kind = "dog"
	q.name_ = m.K.dog[0]
	q.coat = m.K.dog[1]
	q.who = m.v.who[0]
	q.v = m.v
	var had := int(Play.S.get("here", {}).get("pets", {}).get(q.key(), 0))
	q.knows = had > 0
	q.told = had > 1 or int(mem(m.id).met) > 0      # whoever keeps it has said its name
	Pets.list.append(q)
	return q

static func figure(q: Folk.Soul, look: Dictionary) -> Fig:
	if look.has("wear"):      # a child, dressed by hand
		var t := {}
		for k: String in look.get("tint", {}): t[k] = Color(look.tint[k])
		return Fig.person({"file": look.get("file", "people"), "wear": look.wear, "tint": t, "tall": look.get("tall", 1.0), "hat": look.get("hat", "")})
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash(q.n)
	var i := q.i
	q.i = look.get("i", i)      # in the north what they have on hangs on their number (Folk._warm)
	var L := Folk._looks(q, rnd)
	q.i = i
	if look.has("hat"): L.hat = look.hat
	return Fig.person(L)

# ---------------------------------------------------------------- what is kept

## What he has heard of them and given them: {met: how often, first: the day he met them, day: when last, told: which news, fed: the day, roof, turned (what they were at is done), gave, fled: the day}. In the save; an older one has none.
static func mem(id: String) -> Dictionary:
	var W: Dictionary = Play.S.wayside
	if not W.has("of"): W.of = {}
	if not W.of.has(id): W.of[id] = {"met": 0, "day": 0, "told": []}
	return W.of[id]

static func _today() -> int: return int(Play.S.day.n)

# ---------------------------------------------------------------- who is out today

## Whether the place is still theirs: he has claimed no ground there and built nothing near it.
static func _free(at: Dictionary) -> bool:
	if at.has("way"): return true
	var p := Vector2(at.x, at.z)
	if Ch1.mine({"x": at.x, "z": at.z}): return false
	var l := Land.land_at(p.x, p.y)
	if l and not l.changed.is_empty():      # ground he has painted is his as well
		for j in range(-12, 13, 1):
			for i in range(-12, 13, 1):
				var q := (floori((p.y + j - l.z0) / l.bit) * l.pw + floori((p.x + i - l.x0) / l.bit)) * 4
				if l.changed.has(q) and l.paint.slice(q, q + 4) != l.own.slice(q, q + 4): return false
	return not Build.pieces.any(func(o: Dictionary) -> bool: return absf(o.x - p.x) < ROOM and absf(o.z - p.y) < ROOM and Vector2(o.x, o.z).distance_to(p) < ROOM)

static func _middle(at: Dictionary) -> Vector2: return Vector2(at.x, at.z)

## Once a day, and kept with the save: a day begun again has the same people in the same places. Whoever he has not met yet comes the sooner.
static func _deal() -> void:
	_day = _today()
	var W: Dictionary = Play.S.wayside
	if W.get("day", -1) != _day or W.get("water", "") != Waters.now or not W.has("out"):
		var r := RandomNumberGenerator.new()
		r.seed = hash([_day, Waters.now, Play.S.name])
		var out := {}
		var taken: Array[Vector2] = []
		for m in list:
			if not m.K.get("stays") or not _season(m) and not m.K.has("chance"): continue
			if m.K.has("chance") and r.randf() > m.K.chance: continue
			out[m.id] = 0
			taken.append(_middle(m.all[0]))
		var L := list.filter(func(m: Meet) -> bool: return not m.K.get("stays") and _season(m))
		var left := r.randi_range(mini(TODAY[0], maxi(1, L.size() - 1)), mini(TODAY[1], L.size()))      # where there are only two, as in the north's summer, not both every day
		while left > 0 and L:
			var i := r.rand_weighted(PackedFloat32Array(L.map(func(m: Meet) -> float: return m.K.get("chance", 1.0) * (3.0 if mem(m.id).met == 0 else 1.0))))
			var m: Meet = L[i]
			L.remove_at(i)
			var P := range(m.all.size()).filter(func(n: int) -> bool: return _free(m.all[n]) and (m.all[n].has("way") or not taken.any(func(t: Vector2) -> bool: return t.distance_to(_middle(m.all[n])) < APART)))
			if P.is_empty(): continue
			out[m.id] = P[r.randi() % P.size()]
			if not m.all[out[m.id]].has("way"): taken.append(_middle(m.all[out[m.id]]))
			left -= 1
		W.day = _day
		W.water = Waters.now
		W.out = out
	for m in list:
		m.called = false
		m.begun = false
		var n := int(W.out.get(m.id, -1))
		if n != m.n and m.out: it._gone(m)
		m.n = n if n < m.all.size() else -1
		if m.n >= 0: m.at = m.all[m.n]
		if m.way and m.n >= 0: m.way.day(m.at)
		if m.site: m.site.left(not _season(m))

static func _season(m: Meet) -> bool: return Sky3.season in m.K.get("when", ["spring", "summer", "autumn", "winter"])

## Whether they would be about now.
static func _would(m: Meet) -> bool:
	if m.n < 0 or not _season(m) or mem(m.id).get("fled", -1) == _today(): return false
	var t: float = Play.S.day.t
	if t < m.K.hours[0] or t > m.K.hours[1]: return false
	if not m.K.get("wet") and Weather.sheltered(): return false
	if m.K.get("sea") and (Sky3.now.wind > 1.8 or Ice.grown > 0.0): return false
	return Raid.here == "" or Raid.roused < 0.0      # nobody sits and plays beside a fight

## The wild has been quiet long enough for another.
static func _quiet(m: Meet) -> bool:
	if _known(m): return true
	if not _fresh and Play.S.played - Play.S.wayside.get("last", -1e6) < QUIET: return false
	return not list.any(func(o: Meet) -> bool: return o != m and o.out and not _known(o))      # one at a time, though he may never come to that one

## They live there, and he knows it: they are where he left them.
static func _known(m: Meet) -> bool: return m.K.get("stays", false) and mem(m.id).met > 0

# ---------------------------------------------------------------- each frame

static func tick(dt: float, h: Hero) -> void:
	if it == null or dt <= 0.0: return
	WaysideMore.tick()
	_t += dt
	if _day != _today() and not list.any(func(m: Meet) -> bool: return m.out and m.d < AWAY): _deal()
	elif _day < 0: _deal()
	if _year != Sky3.season:      # another season: whoever has gone for the winter has left it
		_year = Sky3.season
		for m in list: if m.site and not m.out: m.site.left(not _season(m))
	for m in list: it._meet(m, dt, h)
	if _t > 1.5: _fresh = false
	it._say(dt)
	_wet = Weather.sheltered()

func _meet(m: Meet, dt: float, h: Hero) -> void:
	if m.at.is_empty(): return
	var at := m.boat.at() if m.boat and m.out else m.way.at() if m.way else Vector2(m.at.x, m.at.z)
	m.was = m.d
	m.d = Vector2(h.p.x - at.x, h.p.z - at.y).length() if h.p.x < Land.UNDER else 1e9
	if not m.out:
		if m.d > SLEEP: m.held = false
		if m.d > WAKE or m.held: return
		var there := _fresh or m.was > WAKE + 20.0      # he has been set down here (a game loaded, a bed left): they are simply there
		if m.d < AWAY and not there:
			m.held = true
			return
		if not _would(m) or not _quiet(m): return
		if not _free(m.at) or m.way and m.way.L.is_empty():
			m.n = -1
			m.at = {}
			if m.site: m.site.clear()
			m.site = null
			return
		_comes(m)
		return
	if m.d > SLEEP and m.goes == 0.0: return _gone(m)
	if m.boat: m.boat.moves(dt, h)
	elif m.way and m.goes == 0.0: m.way.moves(dt, h)
	elif not _laid(m): return
	else:
		for q in m.v.who:
			if q.fig.visible or q.st != "gone": _one(m, q, dt, h)
	if m.herd: m.herd.tick(dt)
	if m.goes > 0.0: return _going(m, dt)
	if not _would(m): return _leave(m, h)
	_hears(m, h)

## They come out: their ground is looked over, off to the side of the game, and then they are in the middle of what they do.
func _comes(m: Meet) -> void:
	m.out = true
	m.goes = 0.0
	m.called = false
	m.begun = false
	_better(m)
	if m.boat: return m.boat.comes(m)
	if m.way: return m.way.comes()
	if m.site == null: m.site = WaysideSets.lay(m.id, m.at, mem(m.id))
	if m.site.at != m.at:
		m.site.clear()
		m.site = WaysideSets.lay(m.id, m.at, mem(m.id))
	m.v.p.focus = [m.at.x, m.at.z]
	m.v.laid = false
	var r: float = m.K.half
	var box := Rect2(m.at.x - r, m.at.z - r, r * 2.0, r * 2.0)
	var on := Folk.what_stands(box)
	var l := Land.land_at(m.at.x, m.at.z)
	var v := m.v
	var site := m.site
	v.task = WorkerThreadPool.add_task(func() -> void:
		v.net = Net.new(l, box, on[0], on[1], on[2], on[3], Vector2(site.x, site.z))
		v.ground = WaysideSets.ground(v.net, l, site), false, "the ground of " + m.id)

## His meal has done them good, or what they were at is done: what stands there is of another day now. Only when nobody sees it.
static func _better(m: Meet) -> void:
	var S := mem(m.id)
	var is_new := false
	if S.has("fed") and not S.has("roof") and _today() > int(S.fed):
		S.roof = _today()
		is_new = true
	if m.id in WaysideOf.TURNS and S.met > 0 and not S.has("turned") and _today() > int(S.get("first", S.day)):
		S.turned = _today()
		is_new = true
	if is_new and m.site:
		m.site.clear()
		m.site = null

func _laid(m: Meet) -> bool:
	var v := m.v
	if m.site and m.site.cuts >= 0 and WorkerThreadPool.is_task_completed(m.site.cuts):
		WorkerThreadPool.wait_for_task_completion(m.site.cuts)
		m.site.cuts = -1
		Things.it.carve(m.site.tree.thing, m.site.carved)
	if v.laid or m.way: return true
	if v.task < 0 or not WorkerThreadPool.is_task_completed(v.task): return false
	WorkerThreadPool.wait_for_task_completion(v.task)
	v.task = -1
	v.laid = true
	var g := v.ground
	v.fire.assign(g.has.get("logs", []))
	v.home.assign(g.has.get("hearth", []))
	Errand.neighbours(g)
	g.leaves = func(what: String, at: Errand.Place, o: Errand.One) -> void: Traces.leave(what, at, o.who.y)
	g.who.clear()
	for q in v.who:
		q.e.home = null
		g.who.append(q.e)
		q.bed = null
		if m.site.beds.has(q.n):
			var b: Array = m.site.beds[q.n]
			var p := m.site.to(b[0], b[1])
			q.bed = Folk._here(p.x, p.y, m.site.yaw + b[2])
			q.bed.bed = {"x": p.x, "z": p.y, "y": Land.height(p.x, p.y) - 0.36, "a": m.site.yaw + b[2]}
	var things := {}
	for s: Errand.Place in g.has.get("line", []): if s.thing: things[s.thing] = true
	Traces.hang(things.keys(), Play.S.day.t > 9.0 and Play.S.day.t < 17.4 and not Weather.sheltered())
	m.site.show(true)
	m.v.on = true      # the dog (src/pets.gd) is there when its owner is
	if m.herd: m.herd.comes(m)
	for q in v.who:
		q.x = m.site.x      # what he does first is looked for from here
		q.z = m.site.z
		q.y = 0.0
		Folk._wakes(q)
	return true

## One of them, by Folk's own step. Where Folk asks a village something, he has it here.
func _one(m: Meet, q: Folk.Soul, dt: float, h: Hero) -> void:
	if q.st == "stay" and _wet != Weather.sheltered() and q.e.act and not Errand.turns(m.v.ground, q.e): q.t = minf(q.t, randf() * 4.0)
	Folk._one(q, dt, h)

## Gone at once: he is far off, or sees none of them.
func _gone(m: Meet) -> void:
	m.out = false
	m.goes = 0.0
	if m.boat: return m.boat.gone()
	if m.herd: m.herd.gone()
	if m.way: m.way.gone()
	if m.v.task >= 0:
		WorkerThreadPool.wait_for_task_completion(m.v.task)
		m.v.task = -1
	m.v.laid = false
	m.v.on = false
	for q in m.v.who:
		q.fig.visible = false
		q.d = 1e9
		q.solid[1] = -9999.0
		q.st = "stay"
		if q.fig.man: Doings.end(q.fig.man)      # his hands are empty: next time he begins anew
		if m.v.ground: Folk._off(q)
	if m.site:
		m.site.show(false)
		if not m.K.get("stays"):
			m.site.clear()
			m.site = null

# ---------------------------------------------------------------- the way home

## The day is over, or it rains on those who do not stand it, or he has struck at them: they take up what is theirs and go, by the way they came (`home` in wayside.json).
func _leave(m: Meet, h: Hero, runs := false) -> void:
	if m.d > AWAY and not runs or not m.boat and not m.way and not m.v.laid: return _gone(m)
	m.goes = 0.001
	m.runs = runs
	if m.boat: return m.boat.leaves()
	var way: Array = m.way.home(h) if m.way else m.at.get("home", [])
	if m.way: m.way._take_up()
	var by := nearest(m)
	var here := Vector2(by.x, by.z) if by else Vector2(m.at.x, m.at.z)
	for q in m.v.who:
		Folk._off(q)
		q.talk = 0
		var L := PackedVector2Array([Vector2(q.x, q.z)])
		var k := 0
		while k < way.size() and Vector2(way[k][0], way[k][1]).distance_to(here if m.way else Vector2(m.at.x, m.at.z)) < (2.0 if m.way else 9.0): k += 1
		var him := Vector2(h.p.x, h.p.z)
		if k < way.size():
			var to := Vector2(way[k][0], way[k][1]) + Vector2(0.55 * (q.i - 0.5), 0.4 * q.i)
			if m.v.net: L = m.v.net.path(L[0], to)
			if L.is_empty(): L = PackedVector2Array([Vector2(q.x, q.z)])
			for p: Array in way.slice(k): L.append(Vector2(p[0], p[1]) + Vector2(0.55 * (q.i - 0.5), 0.0))
			if runs and _nears(L, him): L = _away(m, L[0], (L[0] - him).normalized())      # the way home leads past him: off into the wood, then
		elif m.way: pass      # he is in the village, where his way ends: he stands there until nobody looks
		else:      # no way is known: away from him, to where the wood is
			var u := (Vector2(q.x, q.z) - Vector2(h.p.x, h.p.z)).normalized()
			L.append(L[0] + u * 40.0)
		q.path = L
		q.pi = 0 if L.size() < 2 else 1
		q.spot = Folk._here(L[-1].x, L[-1].y, 0.0)
		q.st = "walk"
		q.t = 1e9
		q.e.gait = 2.5 if runs else 1.05
		q.load = m.way._load(q) if m.way else "" if runs or m.K.get("stays") else Acts.carries(WaysideOf.HOMEWARD.get(m.id, "basket"))

## Whether whoever goes this way comes nearer to him than they are, in the first forty metres of it.
static func _nears(L: PackedVector2Array, him: Vector2) -> bool:
	var left := 40.0
	var least := minf(L[0].distance_to(him) - 1.0, 30.0)
	for i in range(1, L.size()):
		if left <= 0.0: break
		var to := L[i - 1].move_toward(L[i], left)
		left -= L[i - 1].distance_to(to)
		if Geometry2D.get_closest_point_to_segment(him, L[i - 1], to).distance_to(him) < least: return true
	return false

## From here so far off that he sees them no more, the way that leads most from him and over ground one can run on.
func _away(m: Meet, from: Vector2, u: Vector2) -> PackedVector2Array:
	for turn: float in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2]:
		var v := u.rotated(turn)
		if range(1, 9).any(func(i: int) -> bool: return Land.height(from.x + v.x * i * 6.0, from.y + v.y * i * 6.0) < 0.6 or Land.normal(from.x + v.x * i * 6.0, from.y + v.y * i * 6.0).y < 0.74): continue
		var L := PackedVector2Array()
		if m.v.net: L = m.v.net.path(from, from + v * 14.0)
		if L.is_empty(): L = PackedVector2Array([from])
		L.append(from + v * 48.0)
		return L
	return PackedVector2Array([from, from + u * 48.0])

func _going(m: Meet, dt: float) -> void:
	m.goes += dt
	if m.boat and not m.boat.ashore():
		if m.d > AWAY and not m.boat.seen() or m.goes > LONG * 3.0: _gone(m)
		return
	var left := false
	for q in m.v.who:
		if not q.fig.visible: continue
		if q.st != "walk" or q.d > 95.0 or q.d > 38.0 and Folk._unseen(q) or m.goes > LONG and not m.boat:
			if q.d < (95.0 if m.boat else 38.0) and not Folk._unseen(q):      # he has gone along with them: they wait for him to look elsewhere
				left = true
				continue
			q.fig.visible = false
			q.solid[1] = -9999.0
			q.st = "gone"
			q.d = 1e9
		else: left = true
	if m.way and m.way.cart:
		m.way.cart.tick(dt, m.way._nearest(Vector2(m.souls[0].x, m.souls[0].z)), left and not m.runs)
		if m.way.cart.seen(): left = true      # she stands there with her cart as long as he looks at her
	if m.boat and m.d < 240.0 and (m.boat.seen() or m.d < AWAY and _day == _today()): left = true      # she lies at the jetty until he is away, or has slept
	if not left: _gone(m)

# ---------------------------------------------------------------- he comes near

func _hears(m: Meet, h: Hero) -> void:
	var by := nearest(m)
	if by == null: return
	var d := m.d if m.boat else by.d
	if d < NEAR and not m.boat or d < m.K.calls + 6.0:
		if not m.begun:
			m.begun = true
			mem(m.id).seen = _today()
			_makes_way(m)
		Play.S.wayside.last = Play.S.played
	if h.one.get("blow") and by.d < FLEES and Folk.near(h.p) == null and not Fight.hunted(9.0) and cos(angle_difference(h.yaw, atan2(by.x - h.p.x, by.z - h.p.z))) > 0.3: return _flee(m, h)
	if m.called or d > m.K.calls or Play.talk != null or Fight.hunted() or h.down or _asleep(m): return
	if absf(angle_difference(h.yaw, atan2(by.x - h.p.x, by.z - h.p.z))) > 1.9 and d > 6.0: return
	m.called = true
	if m.way: m.way.called(h)
	var S := mem(m.id)
	if S.met == 0: for l: String in _said(m.words.first): _call(m, l)
	elif int(S.day) != _today() and not _wants_talk(m): _call(m, m.words.again[0])

## He has met one: whoever else was about, and has not been near him yet, stays away for now.
func _makes_way(m: Meet) -> void:
	for o in list:
		if o == m or not o.out or o.begun or _known(o) or o.d < AWAY or o.d < 150.0 and (o.boat.seen() if o.boat else not o.souls.all(func(q: Folk.Soul) -> bool: return Folk._unseen(q))): continue
		_gone(o)
		o.held = true

## A blow struck at them (or beside them): it never bites, but they do not stay to see the next. They back away and go, and are not there again that day.
func _flee(m: Meet, h: Hero) -> void:
	mem(m.id).fled = _today()
	_calls.clear()
	if Play.talk and Play.talk.q in m.v.who: Play.hush()
	_leave(m, h, true)

static func nearest(m: Meet) -> Folk.Soul:
	var best: Folk.Soul = null
	for q in m.souls: if q.st != "gone" and (best == null or q.d < best.d): best = q
	return best

static func _asleep(m: Meet) -> bool: return m.souls.all(func(q: Folk.Soul) -> bool: return abed(q))
static func abed(q: Folk.Soul) -> bool: return q.st == "stay" and q.spot != null and q.spot.bed != null

# ---------------------------------------------------------------- what is said

## Who says a line, and the line without his name before it.
static func _parted(l: String) -> Array:
	if not l.begins_with("("): return ["", l]
	var k := l.find(")")
	return [l.substr(1, k - 1), l.substr(k + 2)]

static func soul(m: Meet, n: String) -> Folk.Soul:
	for q in m.souls: if q.n == n: return q
	return m.souls[0] if m.souls else null

## In a world that is not home nobody speaks of home's places.
static func _said(L: Array) -> Array:
	if not Waters.now.begins_with("new"): return L
	var own := ["Torstensdal", "Brynjasmark", "Dagnysnes", "Saltvik", "Tangholm", "Vigdis", "Ulfar", "Humleby", "Epleton", "Torgnes", "Sildevik", "Kirkholm", "Steinborg", "Skuggaby"]
	return L.filter(func(l: String) -> bool: return not own.any(func(w: String) -> bool: return w in l))

static func _call(m: Meet, l: String) -> void:
	var p := _parted(l)
	_calls.append([soul(m, p[0]), p[1], 0.0, 2.6 + 0.045 * p[1].length()])

func _say(dt: float) -> void:
	if _calls.is_empty():
		if _glass and _glass.visible: _glass.visible = false
		return
	if Play.talk != null or Rite.on():      # he has begun to talk with them: what was called need not be heard out
		_calls.clear()
		return
	var c: Array = _calls[0]
	c[2] += dt
	if c[0] and c[0].d < 12.0 and not c[0].sits: c[0].eye = maxf(c[0].eye, 1.0)
	if c[2] > c[3] or c[0] == null or c[0].d > 60.0:
		_calls.pop_front()
		return
	if _glass == null and Main.it.hud: _glass = UiSlate.on(Main.it.hud.world, _write)
	if _glass:
		_glass.visible = true
		_glass.queue_redraw()

## Over the head of whoever calls, as the men at sea do it (src/rowers.gd): it waits at the edge of the glass when he looks elsewhere.
static func _write(c: Control) -> void:
	if _calls.is_empty() or _calls[0][0] == null: return
	var q: Folk.Soul = _calls[0][0]
	var said: String = _calls[0][1]
	var a := smoothstep(0.0, 1.0, clampf(minf(_calls[0][2] / 0.25, (_calls[0][3] - _calls[0][2]) / 0.6), 0.0, 1.0))
	var cam: Camera3D = Main.it.cam
	var over := Vector3(q.x, q.y + (1.45 if q.sits else 2.02) * q.fig.size + 0.12, q.z)
	var o := cam.global_transform.affine_inverse() * over
	var at := Vector2(signf(o.x) * 1e5, c.size.y * 0.4)
	if o.z < -0.4: at = cam.unproject_position(over)
	var w := UiLook.wide(said, 25, UiLook.medium)
	at.x = clampf(at.x, w / 2.0 + 44.0, c.size.x - w / 2.0 - 44.0)
	at.y = clampf(at.y, 84.0, c.size.y * 0.7)
	c.draw_texture_rect(Main.it.hud._soft, Rect2(at.x - w / 2.0 - 60.0, at.y - 40.0, w + 120.0, 64.0), false, Color(1, 1, 1, a * 0.8))
	UiLook.write(c, said, at, 25, Color(UiLook.BRIGHT, a), UiLook.medium, 0.5, 2.6)

## What E does by one of them (Play.what).
static func what(add: Callable, p: Vector3) -> void:
	if it == null: return
	for m in list:
		if not m.out or m.goes > 0.0 or m.d > 60.0 or m.boat: continue
		for q in m.v.who:
			if q.d > 2.7 or absf(q.y - p.y) > 1.4 or abed(q) or Houses.between(p.x, p.z, q.x, q.z, p.y): continue
			var waits := int(mem(m.id).day) != _today() and cos(angle_difference(Main.it.hero.yaw, atan2(q.x - p.x, q.z - p.z))) > 0.8      # he faces somebody he has not spoken with today: that comes before his own meat over their fire
			add.call("Talk", q.x, q.y + (1.35 if q.sits else 2.0) * q.fig.size, q.z, q.d * 0.7 - (1.8 if waits else 0.0), talk_to.bind(m, q), {"who": q})
			_meal(m, q, add)

## Over the water: from the shore, or out of his own boat.
static func over_water(p: Vector3) -> Variant:
	if it == null: return null
	for m in list:
		if m.boat == null or not m.out or m.goes > 0.0 or m.d > m.K.talks or absf(p.y) > 6.0: continue
		var q := m.v.who[0]
		if cos(angle_difference(Main.it.view.yaw, atan2(q.x - p.x, q.z - p.z))) < 0.72: continue
		return {"label": "Call to them", "x": q.x, "y": q.y + 1.75, "z": q.z, "go": talk_to.bind(m, q), "who": q}
	return null

## A talk. The first time all they have to say and one piece of news; another day a word and the next; the same day again one line, by turns.
static func talk_to(m: Meet, q: Folk.Soul) -> void:
	var S := mem(m.id)
	var L := []
	var first: bool = S.met == 0
	if _wants_talk(m):      # what his meal has made of the place
		L = m.words.roof.duplicate()
		S.told_roof = true
		if _gift(m): L += m.words.gives
	elif _gift(m): L = m.words.gives.duplicate()
	elif first:
		if not m.called: L += _said(m.words.first)
		L += _said(m.words.lines)
		L += _news(m, S)
	elif int(S.day) != _today():
		L += _said(m.words.again.slice(0 if not m.called else 1))
		L += _news(m, S)
	else:
		var T := _said(m.words.lines.slice(1))
		S.n = int(S.get("n", -1)) + 1
		L = [T[int(S.n) % T.size()]]
	if L.is_empty(): L = [m.words.again[0]]
	m.called = true
	m.begun = true
	_calls.clear()
	if first or int(S.day) != _today(): S.met = int(S.met) + 1
	if first: S.first = _today()
	if m.dog: m.dog.told = true
	S.day = _today()
	Play.S.wayside.last = Play.S.played
	_speak(m, q, L, first, _gives.bind(m) if _gift(m) else Callable())

## There is something new they want to show him, once.
static func _wants_talk(m: Meet) -> bool: return m.words.has("roof") and mem(m.id).has("roof") and not mem(m.id).has("told_roof")

static func _news(m: Meet, S: Dictionary) -> Array:
	for i in m.words.get("news", []).size():
		var w: Dictionary = m.words.news[i]
		if float(i) in S.told or i in S.told or w.has("until") and Quests.met(w.until) or _said([w.line]).is_empty(): continue
		S.told.append(i)
		return [w.line]
	return []

## The lines with who says them over each: what they are called by until somebody has said the name, then the name.
static func _speak(m: Meet, q: Folk.Soul, L: Array, first: bool, then := Callable()) -> void:
	var known := {}
	if not first: for o in m.souls: known[o.n] = true
	var T := []
	for l: String in L:
		var p := _parted(l)
		var o := soul(m, p[0]) if p[0] else q
		T.append([o.n if known.has(o.n) else o.more.calling, p[1]])
		for w in m.souls: if w.n in p[1]: known[w.n] = true
	for o in m.souls: if o != q: o.eye = 2.0 + 2.5 * T.size()
	Play.converse(T[0][0], T, then, q)

# ---------------------------------------------------------------- a meal for those who have little

static func _meal(m: Meet, q: Folk.Soul, add: Callable) -> void:
	if not m.words.has("meal") or mem(m.id).met == 0 or mem(m.id).has("fed") or q != nearest(m): return
	var dish := _dish()
	if dish: add.call("Share your %s" % Play.ITEM[dish].n.to_lower(), q.x, q.y + 1.55 * q.fig.size, q.z, q.d * 0.7 + 0.35, _feed.bind(m, q, dish), {"who": q})

## What he would share: the plainest dish he has with him.
static func _dish() -> String:
	var best := ""
	var m := INF
	for s: Variant in Play.S.slots:
		if s == null or not Meals.FOOD.has(s.it) or Meals.of(s.it) != "food": continue
		var v: float = Meals.FOOD[s.it].get("hp", 0.0)
		if v < m:
			m = v
			best = s.it
	return best

static func _feed(m: Meet, q: Folk.Soul, dish: String) -> void:
	if Play.count(dish) < 1 or mem(m.id).has("fed"): return
	Play.spend(dish, 1)
	mem(m.id).fed = _today()
	Snd.say("take", 0.8)
	_speak(m, q, m.words.meal, false, func() -> void:
		for o in m.souls:      # they do as they said: they sit down and eat it while it is warm
			if o.v.ground == null or m.goes > 0.0: continue
			Folk._off(o)
			Folk._now(o.v)
			o.e.x = o.x
			o.e.z = o.z
			var s := Errand._begin(o.v.ground, o.e, "meal")
			if s: Folk._go(o, s))

## They have something for him, once he has seen the roof his meal has made, and his bag has room for it.
static func _gift(m: Meet) -> bool:
	var S := mem(m.id)
	return m.words.has("gives") and S.has("told_roof") and not S.has("gave") and WaysideOf.GIFT.has(m.id) and Play.room(WaysideOf.GIFT[m.id])

static func _gives(m: Meet) -> void:
	if not _gift(m): return
	mem(m.id).gave = _today()
	Play.give(WaysideOf.GIFT[m.id], 1)
