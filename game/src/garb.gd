class_name Garb
extends RefCounted
## What is worn since chapter 2 (Robin, 2026-12-29: "Make new armor and weapons"): which meshes of game/models/armoury.glb each thing is, what lies under it, what can be dyed and in what colours,
## and how whole men are dressed by a name (`look`): guards, raiders, a jarl, fellows. The things themselves and their numbers are in Goods; docs/state/arms.md has the tables.
## The rule of it is the design's: what he wears gives something (armour, a blow in ten turned by a helm, warmth), and takes neither breath nor speed. Only mail is heard further when he sneaks.

## on: its meshes; off: what of the older clothes is under it and not drawn; dye: the mesh that takes a dye, and the colour it has until he chooses another; also: a mesh that takes the same dye, and is not drawn under a cloak; tuck: his hair is not seen in it; sleeve: how thick it is on his arm, in metres
const PIECE := {
	"ironCap": {"on": ["ironCap"], "helm": true}, "nasalHelm": {"on": ["nasalHelm"], "helm": true}, "spectacleHelm": {"on": ["spectacleHelm"], "helm": true, "curtain": true},
	"crestedHelm": {"on": ["crestedHelm"], "helm": true, "curtain": true}, "jarlHelm": {"on": ["jarlHelm"], "helm": true},
	"woolHood": {"on": ["woolHood", "woolHood_cape"], "also": "woolHood_cape", "dye": ["woolHood", "walnut"]}, "reindeerHood": {"on": ["reindeerHood"], "tuck": true},
	"paddedCoat": {"sleeve": 0.016, "on": ["paddedCoat", "paddedCoat_trim"], "dye": ["paddedCoat", "linen"]}, "lamellarCoat": {"sleeve": 0.012, "on": ["lamellarCoat", "lamellarCoat_trim"], "dye": ["lamellarCoat", "slate"]},
	"mailShirt": {"sleeve": 0.010, "on": ["mailShirt", "mailShirt_trim"], "dye": ["mailShirt", "moss"], "clinks": 1.25}, "mailCoat": {"sleeve": 0.010, "on": ["mailCoat", "mailCoat_trim"], "dye": ["mailCoat", "woad"], "clinks": 1.35},
	"jarlCoat": {"sleeve": 0.014, "on": ["jarlCoat"], "clinks": 1.35}, "reindeerCoat": {"sleeve": 0.022, "on": ["reindeerCoat"]}, "trollCoat": {"sleeve": 0.018, "on": ["trollCoat"]},
	"boundLegs": {"on": ["boundLegs", "boundLegs_trim"], "dye": ["boundLegs", "walnut"]}, "highBoots": {"on": ["highBoots"]}, "furBoots": {"on": ["furBoots"]},
	"bracers": {"sleeve": 0.008, "on": ["bracers"]}, "furGloves": {"sleeve": 0.016, "on": ["furCuffs"], "glove": "7a6248"},
	"woolCloak": {"on": ["woolCloak", "woolCloak_trim"], "dye": ["woolCloak", "woad"]}, "jarlCloak": {"on": ["jarlCloak"]}}
## The wool hood lies down on his shoulders (Robin, 2026-12-29: "more discreet and basic. And be down so you can see his head/hair"). Drawn up it is no thing of its own, only how those who stand watch and the north's people wear theirs (mine).
const UP := {"on": ["woolHoodUp", "woolHoodUp_trim"], "tuck": true, "dye": ["woolHoodUp", "walnut"]}
## Drawn up it is cut in three ways (armoury.py): over a man's coat; closer, for a woman's shoulders and a gown; and short, for under a cloak, which is pinned over it.
const UP_CLOSE := ["woolHoodUpF", "woolHoodUpF_trim"]
const UP_UNDER := ["woolHoodUpC", "woolHoodUpC_trim"]
## A thick coat needs more room under the cape than there is: so much, in metres.
const ROOM := {"reindeerCoat": 0.016, "trollCoat": 0.026, "jarlCoat": 0.014}

## The meshes of a hood drawn up for one who wears this (names of meshes); the first takes the dye.
static func up(wear: Array) -> Array:
	if ["cloak", "woolCloak", "jarlCloak"].any(func(n: String) -> bool: return wear.has(n)): return UP_UNDER
	return UP_CLOSE if (wear.has("armsF") or wear.has("robe")) and not ROOM.keys().any(func(n: String) -> bool: return wear.has(n)) else UP.on

## The cape of the one he has on made as roomy as his coat asks.
static func room(f: Fig) -> void:
	for c: String in ROOM: if f.parts.has(c): for n: String in UP.on: if f.parts.has(n): (f.parts[n] as MeshInstance3D).set_instance_shader_parameter("swell", -ROOM[c])

## The dyer's colours: what was had in the north from roots, leaves, lichen and bark. Laid over cloth painted pale.
const DYES := {"linen": ["Undyed", "c9b48c"], "madder": ["Madder red", "8c3a2c"], "woad": ["Woad blue", "3f6d8a"], "weld": ["Weld yellow", "c39a3e"], "moss": ["Moss green", "6f7f44"],
	"walnut": ["Walnut brown", "7a6a55"], "slate": ["Slate blue", "5c6f84"], "heather": ["Heather", "7c5a72"], "soot": ["Soot", "4a4742"], "chalk": ["Bleached", "ded5bf"]}

static func dyed(it: String) -> String:
	var D: Array = PIECE.get(it, {}).get("dye", [])
	return Play.S.get("dye", {}).get(it, D[1]) if D else ""

static func can_dye(it: Variant) -> bool: return it != null and PIECE.get(it, {}).has("dye")

static func colour(d: String) -> Color: return Color(DYES.get(d, DYES.linen)[1])

## All that he wears together: `what` as a thing in Goods has it (armour, warm).
static func sum(what: String) -> float:
	var n := 0.0
	for g: String in UiBag.SIDES:
		var it: Variant = Play.S.gear.get(g)
		if it: n += Play.ITEM.get(it, {}).get(what, 0.0)
	return n

## Armour is points (Robin, 2026-12-30: "It should be armor numbers"), counted as in the 2D game and in Zite: of a blow he feels HARD / (HARD + points). So every point is worth one more health in a
## hundred, the first as much as the last, and there is no most. The points were set so that each whole set keeps off what it did when a piece took a share of a blow (docs/state/arms.md, "Armour").
const HARD := 100.0

static func armour() -> int: return roundi(sum("armour"))

## What so many points keep off a blow, 0 to 1.
static func off(points: float) -> float: return points / (HARD + points)

static func worn() -> float: return off(sum("armour"))

## How warm he is dressed: 0 in rags or leather, some 4 in the north's furs from head to foot. What the cold takes is less by it, to a third at the least; and on cold ground his breath comes back quicker.
static func warmth() -> float: return sum("warm") + Play._buffs("warm")      # and what he has eaten

## In winter, and in the north all the year: how much quicker he gets his breath back for being dressed for it, a quarter at the most.
static func eased() -> float: return 1.0 + minf(0.25, warmth() * 0.06) if Sky3.season == "winter" or float(Waters.it.get("snow", 0.0)) > 0.3 else 1.0

static func cold(n: float) -> float: return n * maxf(0.34, 1.0 - warmth() * 0.17)

## How much further he is heard when he sneaks.
static func clinks() -> float: return PIECE.get(Play.S.gear.get("tunic"), {}).get("clinks", 1.0)

const TURNS := 0.1           ## so often a helm turns a blow aside
const GLANCE := 0.35         ## and so much of it is felt then

static func helm_on() -> bool: return PIECE.get(Play.S.gear.get("hood"), {}).has("helm")

# ---------------------------------------------------------------- whole men

const HEADS := ["head_m1", "head_m3", "head_m2", "head_m1", "head_m3", "head_m4"]
const PLAIN := {"tunicA": ["tunicA", "tunicA_trim"], "tunicB": ["tunicB", "tunicB_trim"], "legs": ["trousers"], "boots": ["boots"], "arms": ["arms"], "cloak": ["cloak", "cloak_trim"]}

## name: a man is one of its ways of dressing, by his number. w: what he wears (names of PIECE or PLAIN), c: the colours his coat may have, k: those of his cloak or hood
const MEN := {
	# the south: a jarl's household in his blue and his red, town guards in quilted linen, their captain in long mail
	"guard": [{"w": ["paddedCoat", "ironCap", "boundLegs", "highBoots"], "c": ["linen", "chalk"]}, {"w": ["paddedCoat", "woolHood", "boundLegs", "boots"], "c": ["linen", "slate"], "k": ["woad", "slate"]}, {"w": ["lamellarCoat", "ironCap", "boundLegs", "highBoots"], "c": ["slate", "woad"]}],
	"spearguard": [{"w": ["mailShirt", "ironCap", "boundLegs", "highBoots"], "c": ["woad", "slate"]}, {"w": ["paddedCoat", "nasalHelm", "boundLegs", "highBoots"], "c": ["linen", "slate"]}],
	"housecarl": [{"w": ["mailCoat", "nasalHelm", "boundLegs", "highBoots", "bracers"], "c": ["madder", "woad"]}, {"w": ["mailCoat", "spectacleHelm", "boundLegs", "highBoots", "woolCloak"], "c": ["woad", "madder"], "k": ["madder", "woad"]}],
	"jarl": [{"w": ["jarlCoat", "jarlHelm", "jarlCloak", "boundLegs", "highBoots"]}],
	# who comes in ships
	"raider": [{"w": ["lamellarCoat", "boundLegs", "boots"], "c": ["walnut", "soot"]}, {"w": ["paddedCoat", "ironCap", "boundLegs", "boots"], "c": ["walnut", "slate"]}, {"w": ["tunicB", "ironCap", "boundLegs", "boots", "bracers"], "c": ["madder", "moss"]}, {"w": ["tunicB", "woolHood", "boundLegs", "boots"], "c": ["walnut", "slate"], "k": ["soot", "moss"]}],
	"reaver": [{"w": ["mailShirt", "nasalHelm", "boundLegs", "highBoots", "bracers"], "c": ["madder", "soot"]}, {"w": ["lamellarCoat", "spectacleHelm", "boundLegs", "highBoots"], "c": ["soot", "madder"]}],
	"captain": [{"w": ["mailCoat", "spectacleHelm", "woolCloak", "boundLegs", "highBoots"], "c": ["madder"], "k": ["soot"]}],
	"bowman": [{"w": ["tunicA", "woolHood", "boundLegs", "boots", "bracers"], "c": ["moss", "walnut"], "k": ["moss", "madder", "slate"]}],
	# the north's people
	"northman": [{"w": ["reindeerCoat", "reindeerHood", "boundLegs", "furBoots"]}, {"w": ["reindeerCoat", "woolHoodUp", "boundLegs", "furBoots"], "k": ["woad", "madder"]}],
	"trollvin": [{"w": ["trollCoat", "boundLegs", "furBoots"]}, {"w": ["trollCoat", "reindeerHood", "boundLegs", "furBoots"]}],
	# his own: one colour on them all, and nobody else who fights wears it (Robin, 2026-12-29: "It needs to be easier to see which hirdmen are with you"); the shields: Fellow.looks
	"fellow": [{"w": ["tunicB", "boundLegs", "boots", "bracers"], "c": ["weld"]}, {"w": ["paddedCoat", "boundLegs", "boots"], "c": ["weld"]}, {"w": ["tunicA", "woolCloak", "boundLegs", "boots"], "c": ["weld"], "k": ["weld"]}],
	"fellow2": [{"w": ["paddedCoat", "ironCap", "boundLegs", "highBoots"], "c": ["weld"]}, {"w": ["lamellarCoat", "ironCap", "boundLegs", "highBoots", "bracers"], "c": ["weld"]}],
	"fellow3": [{"w": ["mailShirt", "nasalHelm", "boundLegs", "highBoots", "bracers"], "c": ["weld"]}, {"w": ["mailCoat", "ironCap", "boundLegs", "highBoots"], "c": ["weld"]}]}

const THEIRS := 0.3

## A man of a name for Fig.person (and Beasts.make's "look"), `i` which of them; `head` when he has one of his own ("head_gorm"). What he bears is not in it. mail: how much of a blow his clothes take (Foe._mail): three tenths of the points they would give the hero.
static func look(name: String, i := 0, head := "") -> Dictionary:
	i = absi(i)
	var ways: Array = MEN.get(name, MEN.raider)
	return dressed(ways[i % ways.size()], i / ways.size(), head if head else HEADS[(i * 5 + 1) % HEADS.size()])

## How the fighting men of a water are dressed, by their kind (Foes.MEN), and the shields of the place; home water's are as they were (Beasts.clothes).
const BY := {"south": {"axeman": "guard", "spearman": "spearguard", "sword": "housecarl", "captain": "captain", "archer": "bowman"},
	"north": {"farmer": "northman", "axeman": "northman", "spearman": "northman", "sword": "northman", "archer": "northman", "berserk": "trollvin", "captain": "trollvin"}}
const BOARDS := {"guard": "paint_halves", "spearguard": "paint_halves", "housecarl": "paint_cross", "captain": "paint_cross", "northman": "hideShield", "trollvin": "hideShield"}

static func of(kind: String, i: int, water := "") -> Dictionary:
	var n: String = BY.get(water if water else Waters.now, {}).get(kind, "")
	if n == "": return {}
	var o := look(n, i)
	o.arms = Foes.MEN[kind].arms.duplicate()
	if o.arms.has("arm"): o.arms.arm = BOARDS.get(n, o.arms.arm)
	if o.arms.get("arm", "") == Fellow.board(): o.arms.arm = "paint_rays" if Fellow.board() != "paint_rays" else "paint_halves"      # never what his own bear
	if kind == "captain": o.tall = 1.05
	return o

## One way of dressing made into meshes and their colours. Hair is cut at a helm's rim, and not seen at all in a hood that is up.
static func dressed(m: Dictionary, i: int, head: String) -> Dictionary:
	var wear := [head]
	var tint := {}
	var hair := true
	var helm := false
	var points := 0.0
	var sleeve := 0.0
	for p: String in m.w:
		if PIECE.has(p) or p == "woolHoodUp":
			var P: Dictionary = PIECE.get(p, UP)
			wear.append_array(P.on)
			points += float(Goods.ITEM[p if PIECE.has(p) else "woolHood"].armour)
			sleeve += P.get("sleeve", 0.0)
			if P.has("tuck"): hair = false
			if P.has("helm"): helm = true
			if P.has("dye"):
				var from: Array = m.get("k" if p in ["woolHood", "woolHoodUp", "woolCloak"] else "c", []) if p != "boundLegs" else ["walnut", "soot", "linen"]
				tint[P.dye[0]] = colour(from[i % from.size()] if from else P.dye[1])
				if P.has("also"): tint[P.also] = tint[P.dye[0]]
		else:
			wear.append_array(PLAIN[p])
			if p.begins_with("tunic"):
				var c: Array = m.get("c", ["walnut"])
				tint[p] = colour(c[i % c.size()])
	if hair and Fig.src("people").meshes.has(head + "_hair"): wear.append(head + "_hair")
	if not "arms" in wear: wear.append("arms")
	if wear.any(func(n: String) -> bool: return n in ["cloak", "woolCloak", "jarlCloak"]): wear.erase("woolHood_cape")
	return {"wear": wear, "tint": tint, "helm": helm, "sleeve": sleeve, "mail": off(points * THEIRS), "tall": 0.98 + (i % 4) * 0.015}
