class_name Arms
extends RefCounted
## The weapons this game has made for itself, beside those that came out of the browser version (game/data/home/items.json.gz, which is made and never edited):
## `Data.items()` lays them over it. Robin, 2026-12-28: a "Simple Throwing Axe" as a beginner's weapon, of wood and stone; and the others, "like 2handed mace, axe, sword,
## crossbow, morning star etc", to try in the arena (they are found nowhere in the world yet). What each kind does in a fight is Fight.ARM; `arm` here is what this one does otherwise.

const ITEM := {
	"throwAxe": {"n": "Throwing axe", "max": 5, "hand": "throw", "model": "throwAxe"},
	"daneAxe": {"n": "Dane axe", "max": 1, "hand": "great", "model": "daneAxe", "pw": 1.7},
	"maul": {"n": "Great mace", "max": 1, "hand": "great", "model": "maul", "pw": 1.55, "arm": {"k": 2.0, "arc": 0.9, "bal": 2.4}},
	"longSword": {"n": "Two-handed sword", "max": 1, "hand": "long", "model": "longSword", "pw": 1.7},
	"morningStar": {"n": "Morning star", "max": 1, "hand": "club", "model": "morningStar", "pw": 2.1, "arm": {"cost": 9.0, "bal": 2.1}},
	"seax": {"n": "Seax", "max": 1, "hand": "sword", "model": "seax", "pw": 1.6, "arm": {"knife": true, "d": 7.2, "reach": 1.2, "k": 0.7, "cost": 4.2, "open": 2.2, "back": 2.0, "slight": 1.4, "stop": 0.85}},
	"tuskDagger": {"n": "Tusk dagger", "max": 1, "hand": "sword", "model": "tuskDagger", "arm": {"knife": true, "d": 9.0, "reach": 1.1, "k": 0.5, "cost": 4.2, "open": 2.0, "back": 2.0, "slight": 1.6, "stop": 0.85}},      # the first knife there is (Robin, 2026-12-30: "Tusk can make a dagger thats better than the wooden sword, faster")
	"crossbow": {"n": "Crossbow", "max": 1, "hand": "cross", "model": "crossbow"},
	"bolt": {"n": "Bolts", "max": 40, "model": "bolt"}}

const RECIPES := [{"it": "throwAxe", "c": {"wood": 2, "stone": 1}, "key": "stone"}, {"it": "tuskDagger", "c": {"tusk": 1, "leather": 1, "sinew": 1, "wood": 1}, "key": "tusk", "at": "bench"}]

## What takes both his hands: no shield on the arm, no torch in the other hand.
const TWO := ["great", "long", "cross"]
## What is aimed and let go with the right button held.
const SHOOTS := ["bow", "cross"]

## Until the Art Director's shapes are there an older one stands in for them.
const STAND_IN := {"throwAxe": "stoneAxe", "daneAxe": "raidAxe", "maul": "cudgel", "longSword": "ironSword", "morningStar": "cudgel", "seax": "ironSword", "tuskDagger": "woodSword", "crossbow": "cudgel", "bolt": "arrow"}

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM:
		var I: Dictionary = ITEM[k].duplicate(true)
		if not ResourceLoader.exists("res://shapes/%s.0.res" % I.model): I.model = STAND_IN[k]
		all.ITEM[k] = I
	all.RECIPES.append_array(RECIPES.duplicate(true))
	Goods.lay_over(all)
	Satchels.lay_over(all)
	Meals.lay_over(all)
