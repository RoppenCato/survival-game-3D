class_name Meals
extends RefCounted
## Food and drink (Robin, 2026-12-30: "The food shouldnt stack, it should use the buff of the latest food you eat", "You can have one food buff and one water buff. Food generally gives +hp and drink +stamina",
## "Better meat = More hp", "Better drink = More stamina", "Recipes then add more ingredients to also give extra boosts ... These need to be VERY BALANCED. They can not be overpowered. They should be small buffs",
## "it should be hard to survive without eating and drinking"). One place for a meal and one for a drink; the latest takes the place of the one before. Every number is mine, and all of them stand here.
##
## What is in him: Play.S.buffs.food and Play.S.buffs.drink = {"it", hp, st, the small extras, "t": seconds left, "long"}. Beside them stand Rested (rested.gd: how fast all this comes back) and a rune's berries.
## Raw things (berries, an apple, a mushroom) are a mouthful: they heal a little and take no place. The healing drink closes wounds and takes none either.
##
## The small extras a dish or a drink can have:
##   mend: health won back in 5 seconds, in a fight as well    wind: his breath comes back so much faster    ease: a sprint takes so much less of it    run: he goes so much faster
##   leap: he jumps so much higher    warm: against the cold (Garb)

const HP := 60.0             ## what he is without a meal (80 until 2027-01-01, every dish 20 less: fed he is what he was). With a plain roast in him he is the 100 every beast and man in the game was weighed against
const ST := 80.0             ## and without a drink: the simplest of them gives the 100 back
const MEND := 0.2            ## health a second out in the wild: 1 in 5 seconds (Robin's number)
const BY_FIRE := 1.0         ## and by a fire, when nothing hunts him: "slow but steady"
const BREATH := 24.0         ## breath a second when he does not spend it
const JUMP := 6.0            ## what a leap takes of it (Robin, the same day: "If you jump while running you dont spend stamina. Thats not right")
const AGAIN := 0.6           ## the same dish again does nothing for him while so much of the last is left, unless he is hurt

const FOOD := {
	# raw, a mouthful
	"berries": {"heal": 8, "wait": 120}, "apple": {"heal": 12, "wait": 60}, "mushroom": {"heal": 4, "wait": 30}, "angelica": {"heal": 5, "wait": 30}, "healingDrink": {"heal": 80},
	# meals: the better the meat, the more health; the more in the pot, the more besides
	"grilledFish": {"of": "food", "heal": 18, "hp": 32, "for": 600},
	"roastBoar": {"of": "food", "heal": 25, "hp": 40, "for": 720},
	"roastVenison": {"of": "food", "heal": 25, "hp": 44, "for": 720},
	"smokedFish": {"of": "food", "heal": 20, "hp": 40, "for": 1500, "mend": 1},
	"fishSoup": {"of": "food", "heal": 32, "hp": 46, "for": 900, "mend": 1},
	"cookedMeat": {"of": "food", "heal": 35, "hp": 52, "for": 900},
	"leafRoast": {"of": "food", "heal": 32, "hp": 50, "for": 1080, "ease": 0.10},
	"venisonBerries": {"of": "food", "heal": 35, "hp": 52, "for": 900, "run": 0.03},
	"boarStew": {"of": "food", "heal": 40, "hp": 54, "for": 900, "mend": 2},
	"reindeerStew": {"of": "food", "heal": 42, "hp": 60, "for": 1200, "warm": 1.6, "mend": 1},
	"boarApples": {"of": "food", "heal": 45, "hp": 64, "for": 1080, "ease": 0.08},
	"smokedHam": {"of": "food", "heal": 25, "hp": 50, "for": 2400},
	"sausage": {"of": "food", "heal": 30, "hp": 54, "for": 1200, "mend": 1},
	"sausagePot": {"of": "food", "heal": 42, "hp": 60, "for": 1200, "mend": 2},
	"feastRoast": {"of": "food", "heal": 50, "hp": 65, "for": 1500, "ease": 0.08},
	# drinks
	"berryDrink": {"of": "drink", "heal": 0, "st": 20, "for": 720},
	"angelicaBroth": {"of": "drink", "heal": 8, "st": 28, "for": 900, "wind": 0.10},
	"roseTea": {"of": "drink", "heal": 8, "st": 34, "for": 900, "leap": 0.06},
	"hotBerry": {"of": "drink", "heal": 8, "st": 36, "for": 1200, "warm": 1.2, "mend": 1},
	"cider": {"of": "drink", "heal": 0, "st": 42, "for": 1080, "run": 0.03}}

## What was not there before; the rest have their name and picture from the browser version.
const ITEM := {
	"berryDrink": {"n": "Berry drink", "max": 10, "model": "cup"}, "roseTea": {"n": "Roseroot tea", "max": 10, "model": "cup"}, "cider": {"n": "Cider", "max": 10, "model": "cup"},
	"hotBerry": {"n": "Hot berry drink", "max": 10, "model": "cup"}, "boarApples": {"n": "Boar with apples", "max": 10, "model": "leafRoast"}}
const NAME := {"venisonBerries": "Venison skewers"}      ## a roast has berries with it now, so that name says nothing any more

## All that is made over a fire: one piece of meat to a dish, whichever it is (Robin, 2026-12-30: "Food is still one meat per food, cause you will need a lot"). `key`: what he must have held for it to be known: the raw thing itself, or the lesson of it (d_...: a pot, a quest, a fisherman).
const RECIPES := [
	{"it": "roastBoar", "c": {"boarMeat": 1, "berries": 4}, "key": "boarMeat"}, {"it": "roastVenison", "c": {"venison": 1, "berries": 4}, "key": "venison"},      # Robin, 2026-12-30: "4 berries 1 meat"
	{"it": "berryDrink", "c": {"berries": 4}, "key": "berries"},
	{"it": "grilledFish", "c": {"fish": 1}, "key": "fish"}, {"it": "cookedMeat", "c": {"meat": 1, "berries": 4}, "key": "meat"},
	{"it": "fishSoup", "c": {"fish": 2, "berries": 2}, "key": "l_soup"}, {"it": "smokedFish", "c": {"fish": 3, "wood": 2, "salt": 1}, "key": "d_smokedFish"},
	{"it": "boarStew", "c": {"boarMeat": 1, "mushroom": 1, "berries": 2, "salt": 1}, "key": "d_boarStew"}, {"it": "venisonBerries", "c": {"venison": 1, "berries": 4, "salt": 1}, "key": "d_venisonBerries"},
	{"it": "angelicaBroth", "c": {"angelica": 2, "mushroom": 1}, "key": "d_angelicaBroth"}, {"it": "leafRoast", "c": {"venison": 1, "angelica": 2}, "key": "d_leafRoast"},
	{"it": "roseTea", "c": {"roseroot": 1, "berries": 3}, "key": "d_roseTea"}, {"it": "healingDrink", "c": {"roseroot": 2, "berries": 2}, "key": "roseroot"},
	{"it": "reindeerStew", "c": {"venison": 1, "mushroom": 2}, "key": "d_reindeerStew"}, {"it": "hotBerry", "c": {"berries": 4, "angelica": 1}, "key": "d_hotBerry"},
	{"it": "boarApples", "c": {"boarMeat": 1, "apple": 2, "salt": 1}, "key": "d_boarApples"}, {"it": "cider", "c": {"apple": 4}, "key": "d_cider"},
	{"it": "sausagePot", "c": {"sausage": 1, "mushroom": 2}, "key": "d_sausagePot"}]

## What is in a village's pot, by whose fire it stands over: he learns it by a taste (Ch1._pot). By the place's key (Spots.key).
## One dish to an island's pots, the same in each, and one more from a quest there (Robin, 2026-12-30: "There should be max one recipe to learn from a cooking pot on an island", "You can get one recipe from a pot, and one for a
## quest on the island"). Which, is mine. The quests' are in Tasks.TEACHES, and the fisherman's soup is Tangholm's.
const POTS := {"brynjasmark": ["boarStew"], "dagnysnes": ["boarStew"], "torstensdal": ["boarStew"], "saltvik": ["smokedFish"],
	"epleton": ["cider"], "humleby": ["cider"], "torgnes": ["cider"], "havrestad": ["venisonBerries"], "alderholt": ["roseTea"], "skuggaby": ["hotBerry"]}

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM: all.ITEM[k] = ITEM[k].duplicate(true)
	for k: String in NAME: all.ITEM[k].n = NAME[k]
	for k: String in FOOD: all.ITEM[k].food = FOOD[k].duplicate(true)
	all.RECIPES = all.RECIPES.filter(func(r: Dictionary) -> bool: return r.get("at") != "fire")
	for r: Dictionary in RECIPES:
		var q := r.duplicate(true)
		q.at = "fire"
		all.RECIPES.append(q)

static func of(it: String) -> String: return FOOD.get(it, {}).get("of", "")

static func drinks(it: String) -> bool: return of(it) == "drink" or it == "healingDrink"

## Why he will not have it now, or "".
static func why_not(it: String) -> String:
	var F: Dictionary = FOOD[it]
	if F.has("wait") and Play.S.wait.get(it, 0.0) > 0.0: return "Not yet"
	var hale: bool = Play.S.hp >= Play.max_hp() or not F.get("heal")
	if not F.has("of"): return "Not hungry" if hale else ""
	var b: Dictionary = Play.S.buffs.get(F.of, {})
	return ("Not thirsty" if F.of == "drink" else "Not hungry") if hale and b.get("it") == it and b.t > b.long * AGAIN else ""

## It is in him from now on, in the place of what was there.
static func take(it: String) -> void:
	var F: Dictionary = FOOD[it]
	var heals := float(F.heal)
	if F.has("wait"): Play.S.wait[it] = float(F.wait)
	if F.has("of"):
		var b := F.duplicate()
		for k: String in ["of", "heal", "for"]: b.erase(k)
		b.it = it
		b.long = RuneUtility.lasts(float(F["for"]))
		b.t = b.long
		var was := Play.max_hp()
		Play.S.buffs[F.of] = b
		if F.of == "drink": Play.S.st = minf(Play.max_st(), Play.S.st + float(F.st))
		else: heals = maxf(heals, Play.max_hp() - was)      # who was whole without a meal is whole with it
	Digest.eat(it, heals)

## He goes into a trial (the arena, the ring where beasts are weighed) with a plain meal and a plain drink in him, and they do not run out.
static func fed(meal := "roastBoar", drink := "berryDrink") -> void:
	for it: String in [meal, drink]:
		take(it)
		Play.S.buffs[of(it)].merge({"t": 1e6, "long": 1e6}, true)

## A save from when every dish was at work beside the others: the one that has longest left stays, and so does a drink.
static func read(S: Dictionary) -> void:
	if not S.get("seen", {}).has("meals"):      # Gamli taught to smoke fish then; now it is in Saltvik's pot
		S.get_or_add("seen", {}).meals = 1
		if S.get("held", {}).has("l_fish"): S.held.d_smokedFish = 1
	if S.get("held", {}).has("l_fish") and not S.get("fishing", {}).has("lesson"): S.held.l_soup = 1      # the soup came with the word on hazel then; now it is a lesson of its own (Gamli)
	for k: String in S.buffs.keys():
		if not FOOD.has(k) or S.buffs[k].has("run") and k == "berries": continue
		var was: Dictionary = S.buffs[k]
		S.buffs.erase(k)
		var kind := of(k)
		if kind == "" or S.buffs.has(kind) and S.buffs[kind].t >= was.t: continue
		var b: Dictionary = FOOD[k].duplicate()
		for q: String in ["of", "heal", "for"]: b.erase(q)
		b.merge({"it": k, "t": float(was.t), "long": float(was.get("long", FOOD[k]["for"]))}, true)
		S.buffs[kind] = b
	if FOOD.has(S.buffs.get("food", {}).get("it")): S.buffs.food.hp = FOOD[S.buffs.food.it].hp      # a dish eaten when it gave less
	Rested.read(S)

# ---- what it does ----

static func wind() -> float: return 1.0 + Play._buffs("wind")
static func ease() -> float: return 1.0 - Play._buffs("ease")
static func run() -> float: return 1.0 + Play._buffs("run")
static func leap() -> float: return sqrt(1.0 + Play._buffs("leap"))      ## so much more speed off the ground for that much more height

## Health a second, when nothing has struck him for a while; and what a meal gives whether he fights or not.
static func mends(quiet: bool, by_fire: bool) -> float: return ((BY_FIRE if by_fire else MEND) if quiet else 0.0) + Play._buffs("mend") / 5.0

## In words and numbers, for the cards: [[words, number]].
static func rows(F: Dictionary) -> Array:
	var o := []
	if F.get("hp"): o.append(["Health", "+%d" % F.hp])
	if F.get("st"): o.append(["Breath", "+%d" % F.st])
	if F.get("mend"): o.append(["Health in 5 seconds", "+%d" % F.mend])
	for q: Array in [["wind", "Breath comes back", "faster"], ["ease", "A sprint takes", "less"], ["run", "You run", "faster"], ["leap", "You jump", "higher"]]:
		if F.get(q[0]): o.append([q[1], "%d%% %s" % [roundi(F[q[0]] * 100.0), q[2]]])
	if F.get("warm"): o.append(["The cold", "bites less"])
	return o
