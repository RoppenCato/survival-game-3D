class_name Raid
extends RefCounted
## A guarded place and what goes on in it once he is there: who knows what, how a noise carries, how the alarm runs. The men are src/raid_men.gd. docs/raid-3d.md says why; docs/state/raids.md how it stands.
## One idea: a place that wakes up. Nobody knows what he has not seen, heard or been told.

## How far a noise is heard in the open, metres. A wall between takes four tenths off; who sleeps hears less than half of it.
const NOISE := {"bent": 2.0, "walk": 5.0, "run": 10.0, "fall": 6.0, "clash": 22.0, "shout": 30.0, "door": 32.0}
const WALL := 0.6
const ASLEEP := 0.45
const LOUD := ["clash", "shout", "door"]      ## these tell everybody what is afoot; the others only make him wonder

static var men: Array = []        ## RaidMen of this place, the living
static var plan := "hunt"         ## what they do when roused: hunt, hall, gate
static var gather := Vector2.INF  ## where they come together (hall), or stand (gate)
static var roused := -1.0         ## when the first one cried out; -1: all is quiet
static var clock := 0.0
static var _step := 0.0
static var here := ""             ## the id of the place he is in
static var last := {}             ## how the last raid went, for the reckoning: {place, how: "away" or "fell", home, of, secs, dead, men}
static var _men := 0
static var _down := 0.0

static func start() -> void:
	men = []
	here = ""
	plan = "hunt"
	gather = Vector2.INF
	roused = -1.0
	clock = 0.0
	_step = 0.0
	_men = 0
	_down = 0.0
	Wits.start()
	RaidLoot.start()

## A man of the place at his post. o: see RaidMen.setup
static func man(kind: String, x: float, z: float, o := {}) -> RaidMen:
	var b := Beasts.make(kind, x, z, {"once": true, "see": 0.0, "leash": 1e9, "home": 0.0, "den": [[x, z]], "wk": 1.0, "look": Beasts.clothes(kind, int(o.get("i", 0)))})
	b.rng.seed = randi()           # by itself it goes by where he stands, and every raid would be the same one
	b.st = "graze"
	var m := RaidMen.new(b)
	m.setup(o)
	men.append(m)
	_men += 1
	return m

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

## He may leave whenever he likes, with much or with nothing.
static func sailable() -> bool: return here != "" and not Main.it.hero.down

static func away() -> void:
	if not sailable(): return
	if RaidLoot.taken(): raided(here)
	_close("away")

static func _close(how: String) -> void:
	last = {"place": here, "how": how, "home": RaidLoot.home() if how == "away" else 0, "of": RaidLoot.wealth(), "secs": clock, "dead": _men - men.size(), "men": _men, "roused": roused >= 0.0}
	here = ""
	if Grounds.on(): RaidGround.closed()

static func tick(dt: float) -> void:
	clock += dt
	RaidLoot.tick()
	var h: Hero = Main.it.hero
	if h.down and here != "" and Grounds.on():
		if _down == 0.0: Play._later.clear()      # on a ground of its own he does not wake at home
		_down += dt
		if _down > 3.0: _close("fell")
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
