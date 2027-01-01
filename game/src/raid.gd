class_name Raid
extends RefCounted
## A guarded place and what goes on in it once he is there: who knows what, how a noise carries, how the alarm runs. The men are src/raid_men.gd. docs/raid-3d.md says why; docs/state/raids.md how it stands.
## One idea: a place that wakes up. Nobody knows what he has not seen, heard or been told.

## How far a noise is heard in the open, metres. A wall between takes four tenths off; who sleeps hears less than half of it.
const NOISE := {"bent": 2.0, "walk": 5.0, "run": 10.0, "fall": 6.0, "clash": 22.0, "shout": 30.0, "door": 32.0, "bark": 28.0, "horn": 110.0}
const WALL := 0.6
const ASLEEP := 0.45
const LOUD := ["clash", "shout", "door", "horn"]      ## these tell everybody what is afoot; the others only make him wonder

static var men: Array = []        ## RaidMen of this place, the living
static var plan := "hunt"         ## what they do when roused: hunt, hall, gate
static var gather := Vector2.INF  ## where they come together (hall), or stand (gate)
static var roused := -1.0         ## when the first one cried out; -1: all is quiet
static var clock := 0.0
static var _step := 0.0
static var here := ""             ## the id of the place he is in
static var last := {}             ## how the last raid went, for the reckoning: {place, how: "away" or "fell", home, of, secs, dead, men}
static var _men := 0              ## how many there were at the beginning who bear arms; and all of them
static var _all := 0
static var fallen: Array = []     ## where the place's own lie: {at, b, told: somebody has seen it}
static var refuge: Array = []     ## where the people run: the church, the wood
static var line: Array = []       ## the places in the shield wall: {at, by: RaidMen or null}
static var line_face := 0.0
static var line_state := ""       ## "" not asked for, forms, holds, broken
static var _look := 0.0
static var _said := {}
static var _said_at := -99.0
static var _down := 0.0
static var help := {}             ## those over the hill: {after: seconds from the first cry, from: Vector2, men: [kinds]}
static var burnt: Array = []      ## the rooms that are ashes
static var beasts: Array = []     ## the sheep and the like that are there only while it is
static var gates: Array = []      ## its gates (RaidWall.gates)
static var wary := false          ## it was raided a few days ago: they know him on sight, and are quick to it
static var came := {}             ## his fellows of the game who came ashore, and how they are: {id: whole, hurt}
static var lost: Array = []       ## the names of those of his who did not come home from this one

## The world is new: nobody is anywhere.
static func start() -> void:
	Wits.start()
	Fellow.start()
	UiRaidHud.start()
	open()

## A place comes to life: nothing of the one before is left. His fellows stay as they are.
static func open() -> void:
	for m: RaidMen in men.duplicate(): if is_instance_valid(m.b): Beasts.gone(m.b)
	for q: Dictionary in fallen: if is_instance_valid(q.b): Beasts.gone(q.b)
	for b: Variant in beasts: if is_instance_valid(b): Beasts.gone(b)
	beasts = []
	men = []
	gates = []
	wary = false
	_given = false
	_had_captain = false
	here = ""
	plan = "hunt"
	gather = Vector2.INF
	roused = -1.0
	clock = 0.0
	_step = 0.0
	_men = 0
	_all = 0
	_down = 0.0
	fallen = []
	burnt = []
	help = {}
	lost = []
	refuge = []
	came = {}
	_cheered = false
	line = []
	line_state = ""
	_said = {}
	_said_at = -99.0
	RaidLoot.start()
	WaysIn.start()
	Hook.start()
	RaidFire.start()
	Melee.start()

## A man of the place at his post. o: see RaidMen.setup
static func man(kind: String, x: float, z: float, o := {}) -> RaidMen:
	var b := Beasts.make(kind, x, z, {"once": true, "keep": true, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[x, z]], "wk": 1.0, "look": Beasts.clothes(kind, int(o.get("i", 0)))})
	if Grounds.on(): for k: String in Arena.HARD[RaidGround.O.hard]: b.set(k, Arena.HARD[RaidGround.O.hard][k])      # how hard they are, as chosen on the board
	if o.get("name", "") == "hemming":
		b.look = Garb.look("jarl").merged({"arms": Foes.MEN[kind].arms, "tall": 1.05})
		Beasts.dress(b)
	b.rng.seed = randi()           # by itself it goes by where he stands, and every raid would be the same one
	b.st = "graze"
	var m := RaidMen.new(b)
	m.setup(o)
	men.append(m)
	_men += 1
	_all += 1
	_had_captain = _had_captain or b.K.has("boss")
	return m

## One of the people who live there. o: see RaidFolk.setup
static func folk(x: float, z: float, o := {}) -> RaidFolk:
	var b := Beasts.make("farmer", x, z, {"once": true, "keep": true, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[x, z]], "wk": 1.0, "look": RaidFolk.robed(int(o.get("i", 0))) if o.has("priest") else RaidFolk.looks(o.get("woman", false), int(o.get("i", 0)))})
	b.K = b.K.merged({"arms": {}, "hp": 30.0, "n": "Priest" if o.has("priest") else "One of the village"}, true)
	b.hp = 30.0
	b.most = 30.0
	b.rng.seed = randi()
	b.st = "graze"
	var m := RaidFolk.new(b)
	m.setup(o)
	men.append(m)
	_all += 1
	return m

## Whether he comes as an enemy, to whoever sees him: always in a trial and where they know him or are awake; else with a blade in his hand, with something of theirs in his arms, or with armed men ashore. Else he is a
## stranger on the path, and a town at peace lets him walk in.
static func threat() -> bool:
	return Grounds.on() or wary or roused >= 0.0 or blade() or RaidLoot.held() != null or Fellow.order.k != "ship" and Fellow.standing().size() > 0

## Something to strike with in his hand: a torch, a rod or a pick is none.
static func blade() -> bool:
	var i: int = int(Play.S.get("hand", -1))
	if i < 0 or Play.S.get("away", false) or Play.S.slots[i] == null: return false
	return not Play.ITEM[Play.S.slots[i].it].get("hand", "") in ["", "torch", "rod", "pick"]

## Those of them who bear arms.
static func fighters() -> Array: return men.filter(func(m: RaidMen) -> bool: return not m is RaidFolk and not m is RaidDog)

## Where one runs to from there: the refuge furthest from him who came.
static func refuge_from(at: Vector2) -> Vector2:
	var h: Hero = Main.it.hero
	var best := at
	var m := -1e9
	for q: Vector2 in refuge:
		var s := q.distance_to(Vector2(h.p.x, h.p.z)) - 0.6 * q.distance_to(at)
		if s > m:
			m = s
			best = q
	return best

## Said aloud by one of them (studios/lore: line.raid.<what>), when he is near enough to hear it; not one on top of the other.
static func says(who: RaidMen, what: String) -> void:
	if clock - _said_at < 4.0 or _said.get(what, -99.0) > clock - 14.0 or who.b.d > 16.0: return
	var L := Text.lines("line.raid." + what)
	if L.is_empty(): return
	_said_at = clock
	_said[what] = clock
	var s: String = L[randi() % L.size()]
	if s.begins_with("("): s = s.substr(s.find(")") + 2)
	UiRaidHud.call_out(who.b, s)

# ---------------------------------------------------------------- the line, and when it is lost

## A shield wall of n men across a gate or before a door. at: its middle; face: the way they look.
static var _thin := 0.0
static func wall_at(at: Vector2, face: float, n: int) -> void:
	line = []
	_thin = 0.0
	line_face = face
	line_state = "forms"
	var across := Vector2(cos(face), -sin(face))
	for i in n: line.append({"at": at + across * (i - (n - 1) / 2.0) * 0.92, "by": null})

static func holds() -> bool: return line_state == "forms" or line_state == "holds"

static func _watch_line() -> void:
	if not holds() or roused < 0.0: return
	for m: RaidMen in fighters():      # who has a shield and knows of it takes the nearest free place
		if m.mood != "roused" or m.slot != null or not m.b.K.has("block"): continue
		var best: Variant = null
		var far := 1e9
		for q: Dictionary in line:
			if q.by != null and Raid.men.has(q.by): continue
			var l: float = m.here().distance_to(q.at)
			if l < far:
				far = l
				best = q
		if best != null:
			best.by = m
			m.slot = best
	var there := 0
	for q: Dictionary in line: if q.by != null and men.has(q.by) and q.by.here().distance_to(q.at) < 1.6: there += 1
	if line_state == "forms" and there >= mini(3, line.size()):
		line_state = "holds"
		Snd.at("shields_beat", Vector3(line[0].at.x, Main.it.hero.p.y + 1.2, line[0].at.y), 1.2)
	if line_state != "holds": return
	# broken when half of it is gone, or when somebody has come round behind it
	var mid: Vector2 = (line[0].at + line[-1].at) / 2.0
	var out := Vector2(sin(line_face), cos(line_face))
	var behind := false
	var h: Hero = Main.it.hero
	for p: Vector3 in [h.p] + Wits.all.filter(func(w: Wits) -> bool: return w.b.team == 1 and w.b.alive).map(func(w: Wits) -> Vector3: return w.b.p):
		var e := Vector2(p.x, p.z) - mid
		if e.dot(out) < -1.0 and e.length() < 10.0: behind = true
	_thin = _thin + 0.25 if there < ceili(line.size() / 2.0) else 0.0      # who was beaten out of his place is back in it in a moment, if nobody goes through the gap meanwhile
	if _thin > 2.5 or behind:
		line_state = "broken"
		for m: RaidMen in men: m.slot = null

## Their captain is down and more than half of them: the rest give it up.
static func _watch_heart() -> void:
	if _men < 3 or _given: return
	var left := fighters()
	var led: bool = left.any(func(m: RaidMen) -> bool: return m.b.K.has("boss"))
	if led or left.size() * 2 > _men or not _had_captain and left.size() * 4 > _men: return
	_given = true
	for m: RaidMen in left: if m.mood == "roused": m.gives_up()
## They have heard the cry over the hill, and come all together, with a torch if it is dark.
static func _help_comes() -> void:
	if help.is_empty() or roused < 0.0 or clock - roused < help.after: return
	var from: Vector2 = help.from
	var L: Array = help.men
	help = {}
	for i in L.size():
		var p := from + Vector2(cos(i * 2.4), sin(i * 2.4)) * (1.2 + 0.5 * i)
		var k: int = Wits.net.near(p.x, p.y, 8.0) if Wits.net else -1
		if k >= 0: p = Wits.net.place(k)
		var m := man(L[i], p.x, p.y, {"i": 20 + i})
		m.mood = "roused"
		m.spot = Vector2(Main.it.hero.p.x, Main.it.hero.p.z)
		if i == 0:
			Snd.at("feet_many", m.b.p, 1.3)
			m.cry()
			Raid.says(m, "look")

static var _given := false
static var _cheered := false
static var _had_captain := false

## A roof burns: whoever sees it or is near runs to put it out. It says nothing of who lit it.
static func fire(r: Dictionary) -> void:
	for m: RaidMen in men.duplicate():
		if m.b.p.distance_to(r.at) < (24.0 if m.mood == "asleep" else 70.0): m.sees_fire(r)

## A door or a gate has been broken in.
static func broken(b: Dictionary) -> void:
	if b.kind == "gate" and here != "": Feats.count("way", "gate")

## He has sailed from a place with something of its own aboard. The story hears of it (Ch2, Angus, GD), and the quests: raided:<id>, raided:any.
static func raided(id: String) -> void:
	var q: Dictionary = Play.S.get_or_add("raids", {}).get_or_add(id, {})
	q.n = int(q.get("n", 0)) + 1
	q.day = int(Play.S.day.n)
	Ch2.c().last = id
	Play.did("raided:" + id)
	Play.did("raided:any")

## Something of the place's is in his hands: who has him in sight knows him for what he is.
static func seen_taking(_at: Vector3) -> void:
	for m: RaidMen in men.duplicate():
		if m.mood != "roused" and m.sees(Main.it.hero.p, Fight.sneaking(), Fight.torch_lit()) > 0.0:
			m.spot = Vector2(Main.it.hero.p.x, Main.it.hero.p.z)
			m.rouse_him(true)

## One of his fellows has a great thing in his arms: whoever sees that knows them for what they are.
static func seen_carrying(who: Fellow) -> void:
	for m: RaidMen in men.duplicate():
		if m.mood != "roused" and m.sees(who.b.p, false, false) > 0.0:
			m.spot = who.here()
			m.rouse_him(true)

## He may leave whenever he likes, with much or with nothing.
static func sailable() -> bool: return here != "" and not Main.it.hero.down

static func away() -> void:
	if not sailable(): return
	RaidLoot.all_aboard()
	for id: String in came: if Hird.has(id): Hird._kept()[id].raids = int(Hird._kept()[id].get("raids", 0)) + 1
	for f: Fellow in Fellow.left_behind():
		lost.append(f.name_)
		if f.id != "": Hird.lose(f.id)
	if RaidLoot.taken():
		raided(here)
		if roused < 0.0: Feats.count("way", "quiet")
	RaidSite.remember()
	_close("away")

static func how_he_is(b: Foe, mood: String) -> String: return "hurt" if mood == "down" or b.hp < b.most * 0.5 else "whole"

static func _close(how: String) -> void:
	var home := how == "away"
	last = {"place": here, "how": how, "home": RaidLoot.home() if home else 0, "of": RaidLoot.wealth(), "secs": clock, "dead": _men - fighters().size() + int(RaidSite._half.get("dead", 0)), "men": _men + int(RaidSite._half.get("dead", 0)), "roused": roused >= 0.0, "with": Fellow.crew.size(), "lost": lost.duplicate(),
		"small": RaidLoot.small() if home else {}, "great": RaidLoot.great.map(func(g: Dictionary) -> Array: return [g.k, home and g.stowed]),
		"crew": Fellow.crew.map(func(f: Fellow) -> Array: return [f.name_ if f.name_ else str(f.b.K.n), "lost" if lost.has(f.name_) else how_he_is(f.b, f.mood)])}
	for id: String in came: if not Fellow.crew.any(func(f: Fellow) -> bool: return f.id == id): last.crew.append([Hird.about(id).name, came[id]])      # who sits in the ship already
	last["with"] = last.crew.size()
	here = ""
	if Grounds.on(): RaidGround.closed()
	else: UiRaidHud.reckon()

## He is far from it again, on foot or by sea, and it goes to sleep: in the game it remembers.
static func gone_from() -> void:
	if RaidSite.begun(): RaidSite.remember()
	RaidSite.souls_back()
	here = ""
	open()
	Wits.net = null

## So many metres from the ship on the way inland. (He woke in her bow, and stuck there: tests/raid_fall.gd.)
static func by_the_ship(off: float) -> Vector3:
	var at: Vector3 = RaidLoot.ship.at
	if Wits.net == null: return at
	var way: PackedVector2Array = Wits.net.path(Vector2(at.x, at.z), RaidSite.at)
	var p := Vector2(at.x, at.z)
	for q: Vector2 in way:
		var l := p.distance_to(q)
		if l >= off:
			p = p.lerp(q, off / l)
			break
		off -= l
		p = q
	var y := Land.height(p.x, p.y)
	return Vector3(p.x, maxf(y, Things.slab_at(p.x, p.y, maxf(y, at.y) + 0.5)), p.y)

static func tick(dt: float) -> void:
	clock += dt
	RaidLoot.tick()
	WaysIn.tick(dt)
	RaidFire.tick(dt)
	Melee.tick(dt)
	_look -= dt
	if _look <= 0.0:
		_look = 0.25
		_watch_line()
		_watch_heart()
		_help_comes()
		if not _cheered and roused >= 0.0 and _men > 2 and help.is_empty() and Fellow.standing().size() > 1 and not men.any(func(m: RaidMen) -> bool: return m.fights() and not m.mood in ["yields", "flees", "asleep"] and not m is RaidDog):
			_cheered = true      # it is theirs
			Snd.at("cheer", Fellow.standing()[0].b.p + Vector3(0, 1.6, 0), 1.0)
	var h: Hero = Main.it.hero
	Fellow.tick(dt)
	if h.down and here != "":
		var some := Fellow.standing().size() > 0
		if _down == 0.0: Play._later.clear()      # he does not wake as he else does: his fellows drag him to the ship, or he is alone, and it is over
		_down += dt
		if _down > 3.0 and some:
			UI.fade(func() -> void:
				RaidLoot.lose_what_he_has()
				h.one = {}
				Play.S.hp = roundf(Play.max_hp() * 0.6)
				Play.S.st = Play.max_st()
				var at := by_the_ship(3.0)
				Play.wake_at(at.x, at.z)
				h.p.y = at.y
				h.drawn = at.y
				for f: Fellow in Fellow.standing():
					var q := by_the_ship(4.6 + f.i / 3)
					var k: int = Wits.net.near(q.x + (f.i % 3 - 1.0) * 1.3, q.z, 4.0) if Wits.net else -1
					if k >= 0: f.b.p = Vector3(Wits.net.place(k).x, at.y, Wits.net.place(k).y)
					f.foe = null
				Fellow.order = {"k": "with"}, 1.0)
			_down = -9.0
		elif _down > 3.0 and Grounds.on(): _close("fell")
		elif _down > 3.0:
			_down = -9.0
			UI.fade(RaidSite.adrift, 1.0)
	elif not h.down: _down = 0.0
	if h.down or h.speed < 0.3: return
	_step -= dt * h.speed
	if _step > 0.0: return
	_step = 1.6
	noise(h.p, "bent" if Fight.sneaking() else "walk" if h.speed < 2.6 else "run")

## Something is heard at a place. by: whose voice or blow it is, who does not hear himself.
static func noise(at: Vector3, what: String, by: Variant = null) -> void:
	var far: float = NOISE[what]
	for m: RaidMen in men.duplicate():
		if by is Wits and is_same(m, by): continue
		var d := m.b.p.distance_to(at)
		if d > far: continue
		var reach := far * (ASLEEP * (1.6 if m.light else 1.0) if m.mood == "asleep" else 1.0)
		if d > reach * WALL and Houses.between(m.b.p.x, m.b.p.z, at.x, at.z, m.b.p.y): reach *= WALL
		if d <= reach: m.hears(at, what)
