class_name Goods
extends RefCounted
## What chapter 2 brings into the bag (Robin, 2026-12-29: "Make new armor and weapons"): the metals, the weapons that are forged of them, painted shields, what is worn, and the things the quests ask for.
## `Arms.lay_over()` lays them over the browser version's items as it does its own. What a weapon does otherwise than its kind stands in `arm`; the words under a name are in game/text/ui.json (item.<id>).
## The numbers, what they are measured against and how each is come by: docs/state/arms.md. All of them mine, to be tried.
##
## Marks a weapon can have in `arm`, beside Fight.ARM's own:
##   hook: caught by a raised shield twice running it pulls it down, for so many seconds   crush: caught by one it wears the guard down so much of 100; and mail helps little against it   back: so much harder from behind, or on one who has noticed nothing
## A shield: guard, how much of a blow comes through it; breath, what a caught blow and a bash cost his breath, against another's 1.
## and an arrow in `arrow`: m, how much harder than a wooden one; pierce, how much of a man's mail it does not feel.

const ITEM := {
	# what things are made of
	"copperOre": {"n": "Copper ore", "max": 50, "model": "copperOre"},
	"copperBar": {"n": "Copper bar", "max": 30, "model": "copperBar"},
	"ironBar": {"n": "Iron bar", "max": 30, "model": "ironBar"},
	"charcoal": {"n": "Charcoal", "max": 50, "model": "charcoal"},
	"silver": {"n": "Silver", "max": 999, "model": "silver"},
	# food, and what the quests ask for
	"apple": {"n": "Apples", "max": 20, "model": "apple", "food": {"heal": 14, "st": 8, "for": 240}},
	"thorgunnaKeys": {"n": "Thorgunna's keys", "max": 1, "model": "thorgunnaKeys", "keep": true},
	# a man cannot carry a bear or a troll to his altar: its heart he can (Runes.HEART)      LORE?
	"bearHeart": {"n": "A bear's heart", "max": 3, "model": "bearHeart"},
	"trollHeart": {"n": "A troll's heart", "max": 3, "model": "bearHeart"},
	"bell": {"n": "A church bell", "max": 1, "model": "bell", "keep": true},
	# tools of copper and iron
	"copperAxe": {"n": "Copper axe", "max": 1, "hand": "axe", "model": "copperAxe", "pw": 1.75},
	"copperPick": {"n": "Copper pickaxe", "max": 1, "hand": "pick", "model": "copperPick", "pw": 1.8},
	"ironPick": {"n": "Iron pickaxe", "max": 1, "hand": "pick", "model": "ironPick", "pw": 2.3},
	# blades
	"plainSword": {"n": "Forged sword", "max": 1, "hand": "sword", "model": "plainSword", "pw": 1.85},
	"waveSword": {"n": "Wave-forged sword", "max": 1, "hand": "sword", "model": "waveSword", "pw": 2.1, "arm": {"quick": 1.08, "cost": 4.5}},
	"jarlSword": {"n": "The jarl's sword", "max": 1, "hand": "sword", "model": "jarlSword", "pw": 2.4, "arm": {"reach": 1.58, "bal": 1.25}},
	"shortSeax": {"n": "Short seax", "max": 1, "hand": "sword", "model": "shortSeax", "pw": 1.7, "arm": {"d": 5.2, "reach": 1.05, "k": 0.55, "cost": 2.5, "quick": 1.55, "open": 2.6, "back": 2.6}},
	# axes
	"beardedAxe": {"n": "Bearded axe", "max": 1, "hand": "axe", "model": "beardedAxe", "pw": 2.1, "arm": {"hook": 1.5}},
	# spears
	"broadSpear": {"n": "Broad spear", "max": 1, "hand": "spear", "model": "broadSpear", "pw": 2.15, "arm": {"reach": 2.1, "arc": 0.85, "k": 1.05, "cost": 6.0, "quick": 0.92}},
	"longSpear": {"n": "Long spear", "max": 1, "hand": "spear", "model": "longSpear", "pw": 1.95, "arm": {"reach": 2.85, "arc": 0.42, "cost": 6.0, "quick": 0.82, "chain": 2}},
	"javelin": {"n": "Javelins", "max": 6, "hand": "throw", "model": "javelin", "pw": 1.2, "throw": {"stroke": "throwSpear", "speed": 30.0, "drop": 10.0, "sure": 25.0, "spin": 0.0}},
	# clubs
	"ironMace": {"n": "Iron mace", "max": 1, "hand": "club", "model": "ironMace", "pw": 2.0, "arm": {"crush": 36.0, "bal": 1.5}},
	# bows and what they send
	"hornBow": {"n": "Horn-tipped bow", "max": 1, "hand": "bow", "model": "hornBow", "pw": 1.65},
	"ironArrow": {"n": "Iron arrows", "max": 40, "model": "ironArrow", "arrow": {"m": 1.5}},
	"bodkinArrow": {"n": "Bodkin arrows", "max": 40, "model": "bodkinArrow", "arrow": {"m": 1.4, "pierce": 0.8}},
	# shields
	"paintShield": {"n": "Painted shield", "max": 1, "gear": "shield", "model": "paint", "guard": 0.16},
	"ironShield": {"n": "Iron-bound shield", "max": 1, "gear": "shield", "model": "paint+shieldIron", "guard": 0.10},
	"hideShield": {"n": "Reindeer-hide shield", "max": 1, "gear": "shield", "model": "hideShield", "guard": 0.17, "breath": 0.6}}

## What the weapons that came before do more than before, now that they are had in the world as well as in the arena.
const MORE := {"daneAxe": {"arm": {"hook": 1.8}}, "maul": {"arm": {"k": 2.0, "arc": 0.9, "bal": 1.8, "crush": 52.0}}, "morningStar": {"arm": {"cost": 7.0, "bal": 1.6, "crush": 36.0}},
	"seax": {"arm": {"d": 6.5, "reach": 1.2, "k": 0.7, "cost": 3.5, "quick": 1.3, "open": 2.2, "back": 2.0}}}

## clamp, furnace, anvil: where it is made (Crafting, Play.by_what). `key`: what he must have held for it to be known, `need`: and this.
const RECIPES := [
	{"it": "charcoal", "n": 4, "c": {"wood": 6}, "key": "copperOre", "at": "clamp"},
	{"it": "copperBar", "c": {"copperOre": 2, "charcoal": 1}, "key": "copperOre", "at": "furnace"},
	{"it": "copperAxe", "c": {"copperBar": 2, "wood": 3}, "key": "copperBar", "at": "anvil"},
	{"it": "copperPick", "c": {"copperBar": 2, "wood": 3}, "key": "copperBar", "at": "anvil"},
	{"it": "ironPick", "c": {"ironBar": 2, "wood": 3, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "shortSeax", "c": {"ironBar": 1, "antler": 1, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "seax", "c": {"ironBar": 2, "antler": 1, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "plainSword", "c": {"ironBar": 4, "leather": 1, "charcoal": 2}, "key": "ironBar", "at": "anvil"},
	{"it": "waveSword", "c": {"ironBar": 7, "copperBar": 1, "charcoal": 5, "leather": 1}, "key": "ironBar", "need": "plainSword", "at": "anvil"},
	{"it": "beardedAxe", "c": {"ironBar": 2, "wood": 3, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "daneAxe", "c": {"ironBar": 4, "wood": 5, "charcoal": 2}, "key": "ironBar", "at": "anvil"},
	{"it": "broadSpear", "c": {"ironBar": 3, "wood": 4, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "longSpear", "c": {"ironBar": 2, "wood": 6, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "javelin", "n": 3, "c": {"ironBar": 1, "wood": 3}, "key": "ironBar", "at": "anvil"},
	{"it": "ironMace", "c": {"ironBar": 3, "wood": 2, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "maul", "c": {"ironBar": 6, "wood": 5, "charcoal": 3}, "key": "ironBar", "need": "ironMace", "at": "anvil"},
	{"it": "ironArrow", "n": 10, "c": {"ironBar": 1, "wood": 2, "fiber": 2}, "key": "ironBar", "at": "anvil"},
	{"it": "bodkinArrow", "n": 10, "c": {"ironBar": 1, "charcoal": 1, "wood": 2, "fiber": 2}, "key": "ironBar", "need": "ironArrow", "at": "anvil"},
	{"it": "hornBow", "c": {"elmWood": 4, "antler": 2, "sinew": 2}, "key": "elmBow", "need": "antler", "at": "bench"},
	{"it": "paintShield", "c": {"wood": 6, "leather": 2, "copperBar": 1}, "key": "copperBar", "at": "bench"},
	{"it": "ironShield", "c": {"wood": 6, "leather": 2, "ironBar": 2, "charcoal": 1}, "key": "ironBar", "at": "anvil"}]

## The arrows, the best first: what lies in the quiver, each kind with its number.
const ARROWS := ["bodkinArrow", "ironArrow", "flintArrow", "arrow"]
const FLINT := {"m": 1.25}

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM: all.ITEM[k] = ITEM[k].duplicate(true)
	for k: String in MORE: all.ITEM[k].merge(MORE[k].duplicate(true), true)
	all.ITEM.arrow.arrow = {"m": 1.0}
	all.ITEM.flintArrow.arrow = FLINT
	for k: String in ["ironSword", "raidAxe", "raidSpear"]: all.ITEM[k].t = ""
	all.RECIPES.append_array(RECIPES.duplicate(true))

# ---- the pattern on his shield ----

const PAINTS := {"whirl": "The whirl", "spokes": "Black and yellow", "halves": "Two moons", "waves": "The sea", "cross": "The cross", "star": "The star", "raven": "The raven", "knot": "The knot", "serpents": "The serpents", "rays": "The sun"}

## The shape of a shield, or of anything else he wears or holds: the paint he chose stands in for "paint".
static func shape(it: String, S := {}) -> String:
	var m: String = Data.items().ITEM[it].get("model", it)
	if m == "paint" or m.begins_with("paint+"):
		var p: String = (S if S else Play.S).get("paint", "whirl")
		return "paint_" + (p if PAINTS.has(p) else "whirl") + m.trim_prefix("paint")
	return m

## The chosen paint also in the bag's pictures.
static func icon(it: String) -> String:
	if it in ["paintShield", "ironShield"]: return "paint_" + str(Play.S.get("paint", "whirl"))
	return it
