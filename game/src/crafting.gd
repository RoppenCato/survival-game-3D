class_name Crafting
## The work of his hands: one thing at a time, and it takes a while (as in the 2D game: Robin, 2026-10-21, "as in Valheim"; asked for again 2026-12-28, "crafting time"). A press pays; the thing is his
## when the time is up; called off, or broken off by a blow, all that went into it comes back. Five at once take half the time five would. By hand he goes about meanwhile, with the bag open or shut;
## at a bench or a loom he stays by it with the board open. Cooking is Cooking's own.
##
## In the save: Play.S.making, what went into the work under way, so that a game left in the middle of it loses nothing.

const TIME := {"": 1.0, "bench": 1.5, "loom": 1.5, "clamp": 4.0, "furnace": 4.0, "anvil": 4.0}      ## seconds for one
const MANY := 5
const BATCH := 0.5
const SOUND := {"": "make_hand", "bench": "make_bench", "loom": "make_loom", "clamp": "smith.clamp", "furnace": "smith.furnace", "anvil": "smith.strike"}

static var job := {}             ## {r: the recipe, n: how many, t: how long he has been at it, dur, since}; empty when he makes nothing
static var _struck := 0          ## how many of the lot he has begun: each has its own sound

static func start() -> void:
	job = {}
	Smithy.rest()
	if Play.S.making:      # the game was left in the middle of it
		var c: Dictionary = Play.S.making
		Play.S.making = {}
		_back(c)

static func _back(c: Dictionary) -> void:
	for k: String in c:
		var left := Play.stow(k, int(c[k]))
		if left: Lying.add(k, left)      # he has filled the bag meanwhile: it lies at his feet

static func place(r: Dictionary) -> String: return str(r.at) if r.get("at") else ""

static func seconds(r: Dictionary, n := 1) -> float:
	var one: float = TIME.get(place(r), 1.0) * Smithy.quick(place(r))
	return one if n <= 1 else one * n * BATCH

## How many he has what it takes for.
static func most(r: Dictionary) -> int:
	var n := 99
	for k: String in r.c: n = mini(n, Play.count(k) / int(r.c[k]))
	return n

## How many a press makes: one, or with Shift five, or as many as he has what it takes for.
static func many(r: Dictionary, shift: bool) -> int:
	return clampi(most(r), 1, MANY) if shift else 1

static func begin(r: Dictionary, n := 1) -> bool:
	if job or place(r) == "fire" or not Play.by_what(r) or most(r) < n or Main.it.hero.down: return false
	var c := {}
	for k: String in r.c: c[k] = int(r.c[k]) * n
	Play.pay(c)
	Play.S.making = c
	job = {"r": r, "n": n, "t": 0.0, "dur": seconds(r, n), "since": Play.now}
	_struck = 0
	UI.dirty()
	return true

## Called off: what went into it is his again.
static func stop(word := "") -> void:
	if job.is_empty(): return
	var c: Dictionary = Play.S.making
	job = {}
	Play.S.making = {}
	Smithy.rest()
	_back(c)
	if word: UI.note(word)
	for k: String in SOUND.values() + ["make_hand"]: Snd.cut(k, 0.1)
	Snd.say("lay", 0.5, 0.9)
	UI.dirty()

# ---- taken apart again ----

## What is not made but bought or taken from somebody: what it would take, for whoever takes it apart (mine).
const SCRAP := {
	"ironSword": {"ironBar": 3, "leather": 1}, "raidAxe": {"ironBar": 2, "wood": 3}, "raidSpear": {"ironBar": 2, "wood": 4}, "longSword": {"ironBar": 8, "leather": 2}, "morningStar": {"ironBar": 5, "wood": 3},
	"crossbow": {"elmWood": 5, "ironBar": 3, "sinew": 3}, "jarlSword": {"ironBar": 8, "copperBar": 4}, "hideShield": {"wood": 6, "leather": 3}, "crestedHelm": {"ironBar": 6, "copperBar": 2, "leather": 1},
	"jarlHelm": {"ironBar": 6, "copperBar": 4}, "jarlCoat": {"ironBar": 12, "copperBar": 4, "cloth": 3}, "jarlCloak": {"cloth": 6, "copperBar": 2}, "handleBag": {"leather": 10, "rope": 2, "copperBar": 1}}
const BURNT := ["charcoal"]      ## what went up in smoke does not come back

## Half of what went into a bag, a weapon, a tool or a piece of clothing (Robin, 2026-12-30: "You should be able to disasbmle any bag/weapon/armor to get half the cost back"): {thing: how many}; empty when it cannot be taken
## apart. Of what there was an odd number of the dearest comes back first, until half of it all is there.
static func gives_back(it: String) -> Dictionary:
	var I: Dictionary = Play.ITEM[it]
	if not (I.has("holds") or I.has("hand") or I.has("gear")): return {}
	var c: Dictionary = SCRAP.get(it, {})
	for r: Dictionary in Play.RECIPES: if r.it == it and c.is_empty(): c = r.c
	var o := {}
	var odd := []
	var all := 0
	for k: String in c:
		if k in BURNT: continue
		var n := int(c[k])
		all += n
		if n > 1: o[k] = n / 2
		if n % 2: odd.append(k)
	odd.sort_custom(func(a: String, b: String) -> bool: return Trade.WORTH.get(a, 0.0) > Trade.WORTH.get(b, 0.0))
	var left: int = ceili(all / 2.0) - o.values().reduce(func(sum: int, n: int) -> int: return sum + n, 0)
	for k: String in odd.slice(0, left): o[k] = o.get(k, 0) + 1
	return o

## One of what lies in that place (where: bag, chest, gear, peg), and only if it is still what he was asked about. A bag hung on him must be empty.
static func apart(where: String, i: Variant, it: String) -> bool:
	var got := gives_back(it)
	if got.is_empty(): return false
	match where:
		"peg":
			if Play.S.bags[i] != it: return false
			if Play.S.slots.slice(Satchels.from(i), Satchels.from(i) + Satchels.size(i)).any(func(q: Variant) -> bool: return q != null):
				UI.note("Empty it first")
				return false
			Satchels._taken_out(i)
			Play.S.bags[i] = null
			Play.S.bag_for[i] = []
		"gear":
			if Play.S.gear.get(i) != it: return false
			Play.S.gear[i] = null
		_:
			var L: Array = UI.it.panels.bag._list(where)
			if L[i] == null or L[i].it != it: return false
			L[i].n -= 1
			if L[i].n <= 0: L[i] = null
	Play._hand_right()
	Play.wear()
	for k: String in got:
		var left := Play.stow(k, got[k])
		if left: Lying.add(k, left)
	Snd.say("break", 0.5, 1.2)
	Play.did("apart:" + it)
	UI.dirty()
	Play.save()
	return true

static func far() -> float: return clampf(job.t / job.dur, 0.0, 1.0) if job else 0.0

static func tick(dt: float) -> void:
	if job.is_empty() or dt <= 0.0: return
	var h: Variant = Main.it.hero
	if Play._hurt_at > job.since or h.down or Play.S.hp <= 0.0:
		stop("The blow broke off your work")
		return
	if h.swim:
		stop("Not in the water")
		return
	if place(job.r) != "" and (UI.is_open() != "bag" or not Play.by_what(job.r)):
		stop("You left your work")
		return
	job.t += dt
	if _struck < job.n and job.t >= job.dur * _struck / float(job.n):
		_struck += 1
		_sound(SOUND.get(place(job.r), "make_hand"), "chop", 0.35, 1.3)
	Smithy.work(job)
	if job.t < job.dur: return
	var r: Dictionary = job.r
	var n: int = job.n
	job = {}
	Play.S.making = {}
	Smithy.rest()
	_sound("make_done", "chop", 0.3, 1.4)
	Play.made(r, n)
	UI.dirty()

## A sound of its own, or while there is none the one that stood there before.
static func _sound(n: String, other: String, v: float, rate: float) -> void:
	if Snd.it and not Snd.it._entry("sounds", n).is_empty(): Snd.say(n)
	else: Snd.say(other, v, rate)
