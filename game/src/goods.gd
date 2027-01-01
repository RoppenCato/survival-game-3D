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
	"apple": {"n": "Apples", "max": 20, "model": "apple"},      # what any food does: Meals.FOOD
	# what the small quests teach him to cook, and what one of them leaves him with (Tasks; Robin, 2026-12-29: "Reward: New cooking recipe", "You keep the necklace, something simple like +10 hp stats")
	"leafRoast": {"n": "Venison in leaves", "max": 10, "model": "leafRoast"},
	"reindeerStew": {"n": "Reindeer stew", "max": 10, "model": "reindeerStew"},
	"amberNecklace": {"n": "Amber necklace", "max": 1, "gear": "neck", "hp": 10, "model": "necklace"},
	"cloakPin": {"n": "Silver cloak pin", "max": 1, "gear": "neck", "st": 12, "model": "cloakPin"},      # for six who asked him for something (feats.gd)
	"thorgunnaKeys": {"n": "Thorgunna's keys", "max": 1, "model": "thorgunnaKeys", "keep": true},
	# a man cannot carry a bear or a troll to his altar: its heart he can (Runes.HEART)
	"bearHeart": {"n": "Bear's heart", "max": 3, "model": "bearHeart"},
	"trollHeart": {"n": "Troll's heart", "max": 3, "model": "bearHeart"},
	"bell": {"n": "A church bell", "max": 1, "model": "bell", "keep": true},
	# tools of copper and iron
	"copperAxe": {"n": "Copper axe", "max": 1, "hand": "axe", "model": "copperAxe", "pw": 1.75},
	"copperPick": {"n": "Copper pickaxe", "max": 1, "hand": "pick", "model": "copperPick", "pw": 1.8},
	"ironPick": {"n": "Iron pickaxe", "max": 1, "hand": "pick", "model": "ironPick", "pw": 2.3},
	# blades
	"plainSword": {"n": "Forged sword", "max": 1, "hand": "sword", "model": "plainSword", "pw": 1.85},
	"waveSword": {"n": "Wave-forged sword", "max": 1, "hand": "sword", "model": "waveSword", "pw": 2.1, "arm": {"quick": 1.08, "cost": 9.0}},
	"jarlSword": {"n": "The jarl's sword", "max": 1, "hand": "sword", "model": "jarlSword", "pw": 2.4, "arm": {"reach": 1.58, "bal": 1.9}},
	"shortSeax": {"n": "Short seax", "max": 1, "hand": "sword", "model": "shortSeax", "pw": 1.7, "arm": {"knife": true, "d": 5.9, "reach": 1.05, "k": 0.55, "cost": 3.0, "open": 2.6, "back": 2.6, "slight": 1.4, "stop": 0.85}},
	# axes
	"beardedAxe": {"n": "Bearded axe", "max": 1, "hand": "axe", "model": "beardedAxe", "pw": 2.1, "arm": {"hook": 1.5}},
	# spears
	"broadSpear": {"n": "Broad spear", "max": 1, "hand": "spear", "model": "broadSpear", "pw": 2.15, "arm": {"reach": 2.1, "arc": 0.85, "k": 1.05, "cost": 6.0, "quick": 0.92}},
	"longSpear": {"n": "Long spear", "max": 1, "hand": "spear", "model": "longSpear", "pw": 1.95, "arm": {"reach": 2.85, "arc": 0.42, "cost": 6.0, "quick": 0.82, "chain": 2}},
	"javelin": {"n": "Javelins", "max": 6, "hand": "throw", "model": "javelin", "pw": 1.2, "throw": {"stroke": "throwSpear", "speed": 30.0, "drop": 10.0, "sure": 25.0, "spin": 0.0}},
	# clubs
	"ironMace": {"n": "Iron mace", "max": 1, "hand": "club", "model": "ironMace", "pw": 2.0, "arm": {"crush": 47.0, "bal": 1.95}},
	# bows and what they send
	"hornBow": {"n": "Horn-tipped bow", "max": 1, "hand": "bow", "model": "hornBow", "pw": 1.65},
	"ironArrow": {"n": "Iron arrows", "max": 40, "model": "ironArrow", "arrow": {"m": 1.5}},
	"bodkinArrow": {"n": "Bodkin arrows", "max": 40, "model": "bodkinArrow", "arrow": {"m": 1.4, "pierce": 0.8}},
	# shields
	"paintShield": {"n": "Painted shield", "max": 1, "gear": "shield", "model": "paint", "guard": 0.16},
	"ironShield": {"n": "Iron-bound shield", "max": 1, "gear": "shield", "model": "paint+shieldIron", "guard": 0.10},
	"hideShield": {"n": "Reindeer-hide shield", "max": 1, "gear": "shield", "model": "hideShield", "guard": 0.17, "breath": 0.6},
	# what is worn is made of. The hides come off the north's beasts and trolls, cloth from who weaves it
	"cloth": {"n": "Wool cloth", "max": 20},
	"reindeerHide": {"n": "Reindeer hide", "max": 20},
	"trollHide": {"n": "Troll hide", "max": 10, "model": "bearPelt"},
	"trollTooth": {"n": "Troll tooth", "max": 10, "model": "trollTooth"},      # to sell, and to show
	# what a beast gives now and then (Robin, 2026-12-30: "Boar should have a chance to give a tusk"; the fang and the bone in a stag's heart after it). Made of them: Arms.ITEM.tuskDagger, and the fangs on a cord
	"tusk": {"n": "Boar's tusk", "max": 10, "model": "tusk", "rare": true},
	"wolfFang": {"n": "Wolf's fang", "max": 10, "model": "wolfFang", "rare": true},
	"heartBone": {"n": "Stag's heart bone", "max": 10, "model": "heartBone", "rare": true},
	# what hung in Long Gudrun's lip, and her head (src/gudrun.gd)
	"hookNotch": {"n": "Old hook, notched", "max": 1, "model": "hookNotch"}, "hookTwist": {"n": "Old hook, twisted", "max": 1, "model": "hookTwist"},
	"gudrunHead": {"n": "Long Gudrun's head", "max": 1, "model": "gudrunHead"},
	"fangNecklace": {"n": "Fang necklace", "max": 1, "gear": "neck", "st": 10, "model": "fangNecklace"},
	# on the head. armour: points, added up over all he wears (Garb.armour; WORN has those of home water); warm: against the cold; which meshes and colours, and what a helm does: Garb
	"ironCap": {"n": "Iron cap", "max": 1, "gear": "hood", "armour": 11}, "nasalHelm": {"n": "Nasal helm", "max": 1, "gear": "hood", "armour": 16},
	"spectacleHelm": {"n": "Spectacle helm", "max": 1, "gear": "hood", "armour": 24}, "crestedHelm": {"n": "Old kings' helm", "max": 1, "gear": "hood", "armour": 25},
	"jarlHelm": {"n": "The jarl's helm", "max": 1, "gear": "hood", "armour": 28},
	"hookRope": {"n": "Rope and hook", "max": 1, "icon": "rope", "t": "Over a wall"},
	"woolHood": {"n": "Wool hood", "max": 1, "gear": "hood", "armour": 6, "warm": 0.6}, "reindeerHood": {"n": "Reindeer hood", "max": 1, "gear": "hood", "armour": 8, "warm": 1.0},
	# on the body
	"paddedCoat": {"n": "Padded coat", "max": 1, "gear": "tunic", "armour": 36, "warm": 0.6}, "lamellarCoat": {"n": "Plated hide coat", "max": 1, "gear": "tunic", "armour": 42},
	"mailShirt": {"n": "Mail shirt", "max": 1, "gear": "tunic", "armour": 49}, "mailCoat": {"n": "Long mail", "max": 1, "gear": "tunic", "armour": 72},
	"jarlCoat": {"n": "The jarl's mail", "max": 1, "gear": "tunic", "armour": 97}, "reindeerCoat": {"n": "Reindeer coat", "max": 1, "gear": "tunic", "armour": 34, "warm": 1.6},
	"trollCoat": {"n": "Troll-hide coat", "max": 1, "gear": "tunic", "armour": 71, "warm": 0.8, "firm": 14.0},
	# legs, feet, hands, shoulders
	"boundLegs": {"n": "Bound trousers", "max": 1, "gear": "trousers", "armour": 19, "warm": 0.4}, "highBoots": {"n": "High boots", "max": 1, "gear": "shoes", "armour": 10, "warm": 0.2},
	"furBoots": {"n": "Fur boots", "max": 1, "gear": "shoes", "armour": 10, "warm": 0.6}, "bracers": {"n": "Arm guards", "max": 1, "gear": "hands", "armour": 6},
	"furGloves": {"n": "Fur gloves", "max": 1, "gear": "hands", "armour": 2, "warm": 0.4}, "woolCloak": {"n": "Wool cloak", "max": 1, "gear": "cloak", "armour": 13, "warm": 0.6},
	"jarlCloak": {"n": "The jarl's cloak", "max": 1, "gear": "cloak", "armour": 24, "warm": 0.6}}

## The armour of what home water has to wear; its other numbers come with the browser version's things, where a share of a blow stood (`wear`).
const WORN := {"tunic": 17, "trousers": 10, "shoes": 6, "wolfHood": 8, "wolfTunic": 33, "wolfCloak": 21, "bearCape": 47}

## What the weapons that came before do more than before, now that they are had in the world as well as in the arena.
const MORE := {"daneAxe": {"arm": {"hook": 1.8}}, "maul": {"arm": {"k": 2.0, "arc": 0.9, "bal": 2.4, "crush": 83.0}}, "morningStar": {"arm": {"cost": 9.0, "bal": 2.1, "crush": 47.0}},
	"wolfHood": {"warm": 0.6}, "wolfTunic": {"warm": 0.6}, "wolfCloak": {"warm": 0.6}, "bearCape": {"warm": 0.8}}

## clamp, furnace, anvil: where it is made (Crafting, Play.by_what); what is made over a fire: Meals.RECIPES. `key`: what he must have held for it to be known, `need`: and this.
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
	{"it": "hookRope", "c": {"rope": 2, "ironBar": 1}, "key": "ironBar", "need": "rope", "at": "anvil"},
	{"it": "maul", "c": {"ironBar": 6, "wood": 5, "charcoal": 3}, "key": "ironBar", "need": "ironMace", "at": "anvil"},
	{"it": "ironArrow", "n": 10, "c": {"ironBar": 1, "wood": 2, "fiber": 2}, "key": "ironBar", "at": "anvil"},
	{"it": "bodkinArrow", "n": 10, "c": {"ironBar": 1, "charcoal": 1, "wood": 2, "fiber": 2}, "key": "ironBar", "need": "ironArrow", "at": "anvil"},
	{"it": "hornBow", "c": {"elmWood": 4, "antler": 2, "sinew": 2}, "key": "elmBow", "need": "antler", "at": "bench"},
	{"it": "paintShield", "c": {"wood": 6, "leather": 2, "copperBar": 1}, "key": "copperBar", "at": "bench"},
	{"it": "ironShield", "c": {"wood": 6, "leather": 2, "ironBar": 2, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "fangNecklace", "c": {"wolfFang": 3, "sinew": 1}, "key": "wolfFang"},
	# clothes: sewn at the bench, ringed and beaten at the anvil
	{"it": "paddedCoat", "c": {"sailcloth": 3, "flax": 8, "leather": 1}, "key": "sailcloth", "need": "copperOre", "at": "bench"},
	{"it": "lamellarCoat", "c": {"leather": 8, "antler": 2, "sinew": 3, "copperBar": 1}, "key": "copperBar", "at": "bench"},
	{"it": "bracers", "c": {"leather": 4, "copperBar": 1}, "key": "copperBar", "at": "bench"},
	{"it": "highBoots", "c": {"leather": 4, "sinew": 1, "fiber": 2}, "key": "copperBar", "at": "bench"},
	{"it": "woolHood", "c": {"cloth": 2}, "key": "cloth", "at": "bench"},
	{"it": "boundLegs", "c": {"cloth": 3, "leather": 1}, "key": "cloth", "at": "bench"},
	{"it": "woolCloak", "c": {"cloth": 5, "copperBar": 1}, "key": "cloth", "at": "bench"},
	{"it": "ironCap", "c": {"ironBar": 2, "leather": 1, "charcoal": 1}, "key": "ironBar", "at": "anvil"},
	{"it": "nasalHelm", "c": {"ironBar": 3, "copperBar": 1, "leather": 1, "charcoal": 2}, "key": "ironBar", "need": "ironCap", "at": "anvil"},
	{"it": "spectacleHelm", "c": {"ironBar": 5, "leather": 1, "charcoal": 3}, "key": "ironBar", "need": "nasalHelm", "at": "anvil"},
	{"it": "mailShirt", "c": {"ironBar": 7, "cloth": 2, "leather": 1, "charcoal": 3}, "key": "ironBar", "need": "ironCap", "at": "anvil"},
	{"it": "mailCoat", "c": {"ironBar": 11, "cloth": 3, "leather": 2, "charcoal": 5}, "key": "ironBar", "need": "mailShirt", "at": "anvil"},
	{"it": "reindeerCoat", "c": {"reindeerHide": 4, "sinew": 2}, "key": "reindeerHide", "at": "bench"},
	{"it": "reindeerHood", "c": {"reindeerHide": 1, "wolfPelt": 1}, "key": "reindeerHide", "at": "bench"},
	{"it": "furBoots", "c": {"reindeerHide": 2, "sinew": 1}, "key": "reindeerHide", "at": "bench"},
	{"it": "furGloves", "c": {"reindeerHide": 1, "sinew": 1}, "key": "reindeerHide", "at": "bench"},
	{"it": "trollCoat", "c": {"trollHide": 3, "sinew": 4, "rope": 1}, "key": "trollHide", "at": "bench"}]

## The arrows, the best first: what lies in the quiver, each kind with its number.
const ARROWS := ["bodkinArrow", "ironArrow", "flintArrow", "arrow"]
const FLINT := {"m": 1.25}

## What a beast gives at a table, in the stead of what the browser version has. The boar's is Robin's (2026-12-30: "Butcher one boar should give 4 leather, 4 meat, 2 sinew"), the deer's and the reindeer's meat after it are
## mine; in place it is half (Butchery.FIELD).
const CUTS := {"boar": {"boarMeat": 4, "leather": 4, "sinew": 2}, "deer": {"venison": 4, "leather": 4, "antler": 1}, "reindeer": {"venison": 4, "reindeerHide": 2, "antler": 1}}
## "Making one piece of leather gear should cost about one kill, so 4 leather" (the same day): what he wears that is of leather and nothing else to speak of. Which these are: mine.
const LEATHER := 4
const OF_LEATHER := ["shoes", "trousers", "tunic", "quiver", "bracers", "highBoots"]      ## and the belt pouch (Satchels)

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM: all.ITEM[k] = ITEM[k].duplicate(true)
	for k: String in MORE: all.ITEM[k].merge(MORE[k].duplicate(true), true)
	for k: String in WORN:
		all.ITEM[k].armour = WORN[k]
		all.ITEM[k].erase("wear")
	for k: String in Crafts.ITEM: all.ITEM[k] = Crafts.ITEM[k].duplicate(true)      # what his craftsmen make
	all.CUTS.merge(CUTS.duplicate(true), true)      # the reindeer is the north's own (Butchery.kind)
	all.ITEM.arrow.arrow = {"m": 1.0}
	all.ITEM.flintArrow.arrow = FLINT
	for k: String in ["ironSword", "raidAxe", "raidSpear"]: all.ITEM[k].t = ""
	all.RECIPES.append_array(RECIPES.duplicate(true))
	for r: Dictionary in all.RECIPES: if r.it in OF_LEATHER: r.c.leather = LEATHER

# ---- the pattern on his shield ----

const PAINTS := {"whirl": "The whirl", "spokes": "Black and yellow", "halves": "Two moons", "waves": "The sea", "cross": "The cross", "star": "The star", "raven": "The raven", "knot": "The knot", "serpents": "The serpents", "rays": "The sun"}

const PAINTED := ["paintShield", "ironShield"]

## The shape of a shield, or of anything else he wears or holds: the paint he chose stands in for "paint".
static func shape(it: String, S := {}) -> String:
	var m: String = Data.items().ITEM[it].get("model", it)
	if m == "paint" or m.begins_with("paint+"):
		var p: String = (S if S else Play.S).get("paint", "whirl")
		return "paint_" + (p if PAINTS.has(p) else "whirl") + m.trim_prefix("paint")
	return m

## The chosen paint also in the bag's pictures.
static func icon(it: String) -> String:
	if it in PAINTED: return "paint_" + str(Play.S.get("paint", "whirl"))
	return it
