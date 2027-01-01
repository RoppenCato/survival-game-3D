class_name Decor
## What makes a house a home (Robin, 2026-12-31: "Add some more decorations ... Give those things a 'decoration' cathegory in the menu"): fourteen tiles on the building board and no more, each one idea. What it is there depends on
## where he looks (TILES: on a wall, at a door or a window, under a beam, on a table, on the floor, on the bare ground), and the wheel goes through what there is of it for that place; what does not fit there, or what he does not
## know yet, is not among them. Alt and the wheel turn what stands or lies. Every form is a kind of piece of its own (FORMS, read into Build.KIND), with a price, a name and a row in the save; Builder.k is the tile he has in hand, the
## ghost's k the form. On a wall they are the faces' (faces.gd), on a floor things as others are. The shapes are tools/sculpt/decor.py's or the villages' own, in the colours they were made in.

enum {SIDE, WALL, OVER, TABLE, FLOOR, SOIL}      ## at a joint, a door, a window or a wall's middle; anywhere on a wall; under a beam, a floor or a roof; on a table; on a floor or the ground; on the bare ground only

## The tiles in their order: each the kind it is known by (its picture), what it is called on the board, and its forms: [the kind, which of its looks, where].
const TILES := {
	"prop": {"n": "Leaning prop", "of": [["prop", 0, SIDE], ["prop", 1, SIDE], ["prop", 2, SIDE]], "needs": "outside"},
	"hood": {"n": "Over a door", "of": [["hood", 0, SIDE], ["hood", 1, SIDE], ["hood", 2, SIDE], ["hood", 3, SIDE], ["frame", 0, SIDE]], "needs": "opening"},
	"hung": {"n": "Hung on a wall", "of": [["hung", 0, WALL], ["hung", 1, WALL], ["hung", 2, WALL], ["hung", 3, WALL], ["rackW", 0, WALL], ["wreath", 0, WALL], ["pikeW", 0, WALL]], "needs": "a_wall"},
	"weave": {"n": "Hanging, banner", "of": [["weave", 0, WALL], ["clothB", 0, WALL], ["clothC", 0, WALL], ["bannerA", 0, WALL], ["bannerB", 0, WALL], ["poleA", 0, SOIL], ["poleB", 0, SOIL]], "needs": "a_wall"},
	"shelfP": {"n": "Shelf, pegs", "of": [["shelfP", 0, WALL], ["shelfB", 0, WALL], ["toolsW", 0, WALL], ["pegs", 0, WALL], ["dishA", 0, TABLE], ["dishB", 0, TABLE], ["taflB", 0, TABLE]], "needs": "a_wall"},
	"lampW": {"n": "Lamp", "of": [["lampW", 0, WALL], ["bowlW", 0, WALL], ["copperLamp", 0, WALL], ["lampO", 0, OVER], ["bowlO", 0, OVER], ["lampT", 0, TABLE], ["lampT", 0, FLOOR], ["lampP", 0, SOIL]], "needs": "wall_or_beam"},
	"onions": {"n": "Under a beam", "of": [["onions", 0, OVER], ["herbsO", 0, OVER], ["hams", 0, OVER], ["potO", 0, OVER]], "needs": "over"},
	"mat": {"n": "Rug", "of": [["mat", 0, FLOOR], ["rug", 0, FLOOR], ["bearRug", 0, FLOOR]], "needs": "a_floor"},
	"benchW": {"n": "Wall bench", "of": [["benchW", 0, FLOOR], ["benchB", 0, FLOOR]], "needs": "a_floor"},
	"tubA": {"n": "Flowers, climbers", "of": [["boxA", 0, SIDE], ["boxB", 0, SIDE], ["hops", 0, SIDE], ["woodbine", 0, SIDE], ["tubA", 0, FLOOR], ["tubB", 0, FLOOR], ["rose", 0, SOIL], ["patch", 0, SOIL], ["bedA", 0, SOIL], ["juniper", 0, SOIL]], "needs": "a_floor"},
	"stackA": {"n": "Heap by a wall", "of": [["stackA", 0, FLOOR], ["stackB", 0, FLOOR], ["casks", 0, FLOOR], ["sacks", 0, FLOOR], ["tools", 0, FLOOR]], "needs": "a_floor"},
	"herbs": {"n": "Planted bed", "of": [["herbs", 0, SOIL], ["kale", 0, SOIL], ["plot", 0, SOIL]], "needs": "bare"},
	"dryF": {"n": "Drying rack", "of": [["dryF", 0, SOIL], ["dryH", 0, SOIL], ["wash", 0, SOIL]], "needs": "bare"},
	"postH": {"n": "For the yard", "of": [["postH", 0, SOIL], ["prowP", 0, SOIL], ["runeS", 0, SOIL], ["runeT", 0, SOIL], ["skullP", 0, SOIL], ["whites", 0, SOIL], ["skeps", 0, SOIL]], "needs": "bare"}}

## The forms that are kinds of their own. on: which part of a wall they go to (none: a thing); of: their shapes, [name, x, y, z, turn, size]; rect: what of a wall it takes, [x, y, wide, high] from its place; deep: how far it stands out;
## size: half its width, its height, half its depth; w: what stops him (as Build.OURS); need: what he must have held once to know it; fire, at, out: its flame. Each costs a handful, only the carved frame is dear (Angus, GD, 2026-12-31).
const FORMS := {
	"rackW": {"n": "Weapon rack", "on": "wall", "of": [["decoRack"]], "rect": [-0.74, -0.54, 1.66, 0.95], "deep": 0.15, "c": {"wood": 3, "flint": 1}, "need": ["flint"]},
	"wreath": {"n": "Wreath", "on": "wall", "of": [["decoWreath"]], "rect": [-0.30, -0.30, 0.60, 0.66], "deep": 0.14, "c": {"fiber": 2}, "stuff": "straw"},
	"pikeW": {"n": "Long Gudrun's head", "on": "wall", "of": [["gudrunHead"]], "rect": [-0.14, -0.25, 0.28, 0.44], "deep": 0.45, "c": {"gudrunHead": 1}, "need": ["gudrunHead"]},
	"pegs": {"n": "Pegs for a thing", "on": "wall", "of": [["decoPegs"]], "rect": [-0.60, -0.24, 1.20, 0.46], "deep": 0.16, "c": {"wood": 1}},
	"weave": {"n": "Long hanging", "on": "wall", "of": [["decoWeave"]], "rect": [-1.48, -0.40, 2.96, 0.80], "deep": 0.07, "c": {"flax": 4, "berries": 1}, "need": ["flax"], "stuff": "straw"},
	"clothB": {"n": "Hanging, horses", "on": "wall", "of": [["wallHanging_2", 0, 0.325, 0]], "rect": [-1.40, -0.43, 2.80, 0.86], "deep": 0.08, "c": {"flax": 4, "berries": 1}, "need": ["flax"], "stuff": "straw"},
	"clothC": {"n": "Hanging, a tree", "on": "wall", "of": [["wallHanging_3", 0, 0.89, 0]], "rect": [-0.57, -0.99, 1.14, 1.98], "deep": 0.08, "c": {"flax": 3, "berries": 1}, "need": ["flax"], "stuff": "straw"},
	"bannerA": {"n": "Banner, a raven", "on": "wall", "of": [["decoBannerA"]], "rect": [-0.47, -0.95, 0.94, 1.87], "deep": 0.08, "c": {"flax": 4, "berries": 1}, "need": ["flax"], "stuff": "straw"},
	"bannerB": {"n": "Banner, a ship", "on": "wall", "of": [["decoBannerB"]], "rect": [-0.47, -0.95, 0.94, 1.87], "deep": 0.08, "c": {"flax": 4, "berries": 1}, "need": ["flax"], "stuff": "straw"},
	"shelfP": {"n": "Small shelf", "on": "wall", "of": [["decoShelf"]], "rect": [-0.50, -0.39, 1.0, 0.72], "deep": 0.23, "c": {"wood": 2}},
	"shelfB": {"n": "Two shelves", "on": "wall", "of": [["bShelf", 0, -1.25, 0]], "rect": [-0.80, -0.51, 1.60, 1.02], "deep": 0.34, "c": {"wood": 3}},
	"toolsW": {"n": "Peg rail", "on": "wall", "of": [["iTools"]], "rect": [-0.85, -0.64, 1.70, 1.12], "deep": 0.29, "c": {"wood": 3}},
	"lampW": {"n": "Horn lantern", "on": "wall", "of": [["decoLampW"]], "rect": [-0.13, -0.36, 0.26, 0.62], "deep": 0.37, "c": {"wood": 2, "leather": 1}, "fire": 0.09, "at": -0.305, "out": 0.255},
	"bowlW": {"n": "Oil bowl", "on": "wall", "of": [["decoBowlW"]], "rect": [-0.12, -0.22, 0.24, 0.48], "deep": 0.34, "c": {"stone": 1, "fiber": 1}, "fire": 0.13, "at": -0.125, "out": 0.29, "stuff": "stone"},
	"frame": {"n": "Carved frame", "on": "door", "of": [["decoFrame0"]], "deep": 0.16, "c": {"wood": 10}},
	"boxA": {"n": "Window box, red", "on": "window", "of": [["decoBoxA"]], "rect": [-0.62, 0.46, 1.26, 0.34], "deep": 0.44, "c": {"wood": 2, "fiber": 1}},
	"boxB": {"n": "Window box, blue", "on": "window", "of": [["decoBoxB"]], "rect": [-0.62, 0.46, 1.26, 0.34], "deep": 0.44, "c": {"wood": 2, "fiber": 1}},
	"hops": {"n": "Hops", "on": "middle", "of": [["decoHops"]], "rect": [-0.84, 0.0, 1.68, 2.50], "deep": 0.32, "c": {"fiber": 3, "wood": 1}, "stuff": "straw"},
	"woodbine": {"n": "Honeysuckle", "on": "middle", "of": [["decoWoodbine"]], "rect": [-0.84, 0.0, 1.68, 2.38], "deep": 0.32, "c": {"fiber": 3, "wood": 1}, "stuff": "straw"},
	"lampO": {"n": "Hanging lantern", "on": "under", "of": [["decoLampO"]], "wide": 0.13, "tall": 0.56, "cord": true, "c": {"wood": 2, "leather": 1}, "fire": 0.09, "at": -0.51},
	"bowlO": {"n": "Hanging oil bowl", "on": "under", "of": [["iLamp", 0, 0, 0, 0, 0.75]], "wide": 0.13, "tall": 0.81, "cord": true, "c": {"stone": 1, "fiber": 1}, "fire": 0.13, "at": -0.77, "stuff": "stone"},
	"onions": {"n": "Onions and dried fish", "on": "under", "of": [["iFood_2", -0.04, 0, 0, 0, 0.92]], "wide": 0.54, "tall": 0.67, "c": {"fiber": 2, "wood": 1}, "stuff": "straw"},
	"herbsO": {"n": "Herbs to dry", "on": "under", "of": [["hHerb_1", -0.42, -0.17, 0], ["hHerb_2", -0.14, -0.17, 0, 0.8], ["hHerb_3", 0.14, -0.17, 0, 2.0], ["hHerb_1", 0.42, -0.17, 0, 2.9]], "wide": 0.50, "tall": 0.58, "c": {"fiber": 2}, "stuff": "straw"},
	"hams": {"n": "Hams and sausages", "on": "under", "of": [["decoHams"]], "wide": 0.58, "tall": 0.59, "c": {"boarMeat": 1, "wood": 1}, "need": ["boarMeat"]},
	"potO": {"n": "Pot on a chain", "on": "under", "of": [["decoPot"]], "wide": 0.19, "tall": 0.80, "c": {"stone": 3}, "stuff": "stone"},
	"dishA": {"n": "A meal laid out", "of": [["iSpread_1", -0.035]], "size": [0.58, 0.18, 0.23], "c": {"wood": 1}},
	"dishB": {"n": "Bowls and spoons", "of": [["iSpread_2", 0.015, 0, 0.03]], "size": [0.52, 0.18, 0.19], "c": {"wood": 1}},
	"taflB": {"n": "Tafl board", "of": [["life_tafl", 0, 0, 0, 0.12, 1.3]], "size": [0.31, 0.08, 0.31], "c": {"wood": 2, "stone": 1}},
	"lampT": {"n": "Standing lantern", "of": [["decoLampT"]], "size": [0.12, 0.37, 0.12], "c": {"wood": 2, "leather": 1}, "fire": 0.09, "at": 0.075},
	"mat": {"n": "Rush mat", "of": [["decoMat"]], "size": [0.88, 0.02, 0.88], "c": {"fiber": 3}, "stuff": "straw"},
	"benchW": {"n": "Bench with furs", "of": [["decoBench0"]], "size": [0.99, 0.44, 0.35], "w": [[-0.80, 0.80, 0, 0.44, 0.30]], "c": {"wood": 4, "leather": 1}, "need": ["leather"]},
	"benchB": {"n": "Bench with a blanket", "of": [["decoBench1"]], "size": [0.99, 0.44, 0.35], "w": [[-0.80, 0.80, 0, 0.44, 0.30]], "c": {"wood": 4, "fiber": 2}},
	"tubA": {"n": "Tub of flowers, red", "of": [["decoTubA"]], "size": [0.37, 0.80, 0.37], "w": [[0, 0, 0, 0.75, 0.30]], "c": {"wood": 2, "fiber": 1}},
	"tubB": {"n": "Tub of flowers, blue", "of": [["decoTubB"]], "size": [0.37, 0.80, 0.37], "w": [[0, 0, 0, 0.75, 0.30]], "c": {"wood": 2, "fiber": 1}},
	"patch": {"n": "Flowers in the grass", "of": [["decoPatch", 0.035]], "size": [0.92, 0.50, 0.80], "c": {"fiber": 2}, "stuff": "straw"},
	"bedA": {"n": "Flower bed", "of": [["flowerBed_1"]], "size": [1.15, 0.60, 0.50], "c": {"stone": 3, "fiber": 2}, "stuff": "stone"},
	"rose": {"n": "Dog rose", "of": [["decoRose", 0.075, 0, 0.09]], "size": [0.80, 1.25, 0.80], "c": {"fiber": 3}, "stuff": "straw"},
	"juniper": {"n": "Juniper", "of": [["juniper_1"]], "size": [0.50, 1.45, 0.45], "c": {"fiber": 2}, "stuff": "straw"},
	"stackA": {"n": "Firewood", "of": [["decoStack0", 0, 0, -0.25]], "size": [0.91, 1.20, 0.24], "w": [[-0.75, 0.75, 0, 1.2, 0.22]], "c": {"wood": 4}},
	"stackB": {"n": "Firewood, half as high", "of": [["decoStack1", 0, 0, -0.25]], "size": [0.91, 0.80, 0.24], "w": [[-0.75, 0.75, 0, 0.8, 0.22]], "c": {"wood": 3}},
	"casks": {"n": "Barrels and baskets", "of": [["barrel2", -0.44, 0, -0.06, 0.4], ["barrel", 0.36, 0, -0.08, 2.0], ["basket", 0.02, 0, 0.32, 0.5], ["bucket", 0.62, 0, 0.32, 1.2]], "size": [0.84, 1.10, 0.48], "w": [[-0.44, 0.36, 0, 1.0, 0.36, -0.06, -0.06]], "c": {"wood": 4}},
	"sacks": {"n": "Sacks and apples", "of": [["iNook_1", 0.79, 0, -0.60]], "size": [0.74, 0.92, 0.55], "w": [[-0.35, 0.35, 0, 0.9, 0.36, -0.15, -0.15]], "c": {"fiber": 3}, "stuff": "straw"},
	"tools": {"n": "Oars, rake and nets", "of": [["iNook_2", 0.575, 0, -0.60]], "size": [0.48, 1.30, 0.50], "w": [[-0.12, 0.12, 0, 1.3, 0.30, -0.15, -0.15]], "c": {"wood": 3, "fiber": 1}},
	"herbs": {"n": "Bed of herbs", "of": [["decoHerbs"]], "size": [1.15, 0.80, 0.60], "c": {"wood": 2, "fiber": 2}},
	"kale": {"n": "Bed of kale and onions", "of": [["decoKale"]], "size": [1.15, 0.75, 0.62], "c": {"wood": 2, "fiber": 2}},
	"plot": {"n": "Cabbages and leeks", "of": [["kitchenPlot", 0, 0, 0, 1.5708]], "size": [1.55, 0.44, 1.03], "c": {"wood": 3, "fiber": 3}},
	"dryF": {"n": "Fish to dry", "of": [["dryingRack"]], "size": [1.02, 1.58, 0.36], "w": [[-0.95, 0.95, 0, 1.5, 0.18]], "c": {"wood": 3, "fish": 1}, "need": ["fish"]},
	"dryH": {"n": "Hide on a frame", "of": [["hideFrame"]], "size": [0.74, 1.72, 0.06], "w": [[-0.64, 0.64, 0, 1.7, 0.09]], "c": {"wood": 3, "leather": 1}, "need": ["leather"]},
	"wash": {"n": "Washing", "of": [["decoWash"]], "size": [1.60, 1.74, 0.12], "w": [[-1.52, -1.52, 0, 1.7, 0.08], [1.52, 1.52, 0, 1.7, 0.08]], "c": {"wood": 2, "fiber": 2}},
	"skeps": {"n": "Bee skeps", "of": [["beeSkeps", -0.01]], "size": [0.97, 1.05, 0.33], "w": [[-0.75, 0.75, 0, 1.0, 0.24]], "c": {"wood": 2, "fiber": 3}},
	"postH": {"n": "Horse-head post", "of": [["decoPostH"]], "size": [0.20, 2.20, 0.22], "w": [[0, 0, 0, 2.1, 0.13]], "c": {"wood": 4}},
	"runeS": {"n": "Small rune stone", "of": [["runestone_1", 0, 0, 0, 0, 0.62]], "size": [0.36, 1.12, 0.22], "w": [[-0.18, 0.18, 0, 1.1, 0.14]], "c": {"stone": 5}, "stuff": "stone"},
	"runeT": {"n": "Tall rune stone", "of": [["runestone_2"]], "size": [0.61, 1.96, 0.36], "w": [[-0.30, 0.30, 0, 1.9, 0.20]], "c": {"stone": 14}, "stuff": "stone"},
	"skullP": {"n": "Antlers on a post", "of": [["cold_horn_post"]], "size": [0.40, 3.50, 0.40], "w": [[0, 0, 0, 2.0, 0.16]], "c": {"wood": 3, "antler": 1}},
	"poleA": {"n": "Raven on a pole", "of": [["decoPoleA"]], "size": [0.20, 4.10, 0.20], "w": [[0, 0, 0, 3.6, 0.10]], "c": {"wood": 2, "flax": 4}, "need": ["flax"]},
	"poleB": {"n": "Ship on a pole", "of": [["decoPoleB"]], "size": [0.20, 4.10, 0.20], "w": [[0, 0, 0, 3.6, 0.10]], "c": {"wood": 2, "flax": 4}, "need": ["flax"]},
	"whites": {"n": "White stones", "vars": 2, "of": [["decoWhites0"]], "size": [1.0, 0.19, 0.13], "c": {"stone": 2}, "stuff": "stone"}}

const MAT := {"lampW": "lit", "lampO": "lit", "lampT": "lit", "lampP": "lit", "copperLamp": "lit", "skullP": "lit", "poleA": "cloth", "poleB": "cloth", "wash": "cloth", "juniper": "bush"}      ## these are drawn with another of the things' materials: panes that shine, cloth in the wind, needles
const LANTERNS := ["lampP", "lampW", "lampO", "lampT"]      ## a flame behind horn: it throws a still light, far
const LIGHTS := ["copperLamp", "lampP", "lampW", "bowlW", "lampO", "bowlO", "lampT"]
const BOWLS := ["copperLamp", "bowlW", "bowlO"]      ## an open flame between its chains: what holds it throws no shadow of its own, which would fill the room
const FILLS := ["stackA", "stackB", "benchW", "benchB"]      ## these fill the wall between two posts: they stand in its middle, or half a wall on
const LIES := ["mat", "bedA", "stackA", "stackB", "benchW", "benchB", "casks", "sacks", "tools", "herbs", "kale", "plot", "tubA", "tubB"]      ## no grass comes up through these
const SAME := ["prop", "hood"]            ## one of these looks as the last laid beside it, until he turns the wheel
const OVERS := ["B", "F", "f", "R", "r", "H", "V", "I"]      ## what a thing can hang under
const OWN := ["copperLamp", "rug", "piece.rug.0", "piece.bearRug.0", "decoCord"]      ## shapes in the colours they were made in, beside those of the forms

static var chosen := {}                   ## what he has chosen with the wheel: the tile and the kind of place -> [the kind, the look]
static var latest := {}                   ## the form of a tile he chose last, wherever: its picture and its price on the board
static var only: Array = []               ## a thing he has taken up (moved.gd): [its kind, its look], and nothing else is in his hand
static var turns := 0                     ## goes up with each choice
static var _tile := {}                    ## a form -> its tile
static var _raw := {}
static var _why := ""                     ## why it will not stand where he looks (why.gd),
static var _who: Array = []               ## and what is in the way there
static var _made := {}

static func knows(k: String) -> bool: return FORMS.has(k)

static func has(k: String) -> bool: return TILES.has(k)

static func start() -> void:
	chosen = {}
	latest = {}
	only = []
	turns += 1

## Which part of a wall a form goes to; "" for a thing.
static func how(k: String) -> String: return FORMS[k].get("on", "") if FORMS.has(k) else ""

## The tile a piece that stands is taken up again by; the kind itself where it is of no tile.
static func tile_of(k: String) -> String:
	if _tile.is_empty():
		for t: String in TILES: for e: Array in TILES[t].of: _tile[e[0]] = t
		_tile["skirtS"] = Skirts.TILE      # all panels are one tile (skirts.gd)
	return _tile.get(k, k)

## Whether a shape keeps the colours it was made in (shades.gd).
static func raw(n: String) -> bool:
	if _raw.is_empty():
		for q: String in OWN: _raw[q] = true
		for k: String in FORMS: for q: Array in FORMS[k].of: _raw[q[0]] = true
	return _raw.has(n)

## All their shapes, to be read beside the game (Build.warm).
static func names() -> Array[String]:
	var o: Array[String] = []
	for k: String in FORMS: for q: Array in FORMS[k].of: if not q[0] in o: o.append(q[0])
	return o

## The kinds as Build reads them, beside what a piece of the browser version has.
static func kinds() -> Dictionary:
	var o := {}
	for k: String in FORMS:
		var F: Dictionary = FORMS[k]
		var q := F.duplicate()
		var side: bool = F.has("on")
		q.merge({"like": "beam" if side else "bench", "vars": 1, "loss": 0.5 if side else 100.0, "s": [[0, 0, 0]], "m": [], "w": [], "fam": "N" if side else "", "thing": "" if side else k, "r": 2.9})
		if F.has("size"):
			var s: Array = F.size
			q.b = [[0, s[1] / 2.0, 0, s[0], s[1] / 2.0, s[2]]]
			q.r = Vector3(s[0], s[1], s[2]).length()
		elif side: q.b = [[0, 0, 0.1, 0.3, 0.3, 0.1]]
		o[k] = q
	return o

static func rect(k: String) -> Rect2:
	var r: Array = FORMS[k].get("rect", [0, 0, 0, 0])
	return Rect2(r[0], r[1], r[2], r[3])

# ---------------------------------------------------------------- what he may lay, what it is called and costs

## Whether he knows a form: once he may build houses, and has held what it is made of.
static func may(k: String) -> bool:
	if Play.S.is_empty() or Grounds.gratis(): return true
	if not Play.may_build(k): return false
	return not FORMS.has(k) or not FORMS[k].has("need") or FORMS[k].need.any(func(q: String) -> bool: return Play.S.held.has(q))

## The forms of a tile for one kind of place, those he knows.
static func of(tile: String, place: int) -> Array:
	var o := []
	for e: Array in TILES[tile].of: if e[2] == place and (may(e[0]) if only.is_empty() else e[0] == only[0] and (e[1] == only[1] or not e[0] in Faces.KINDS)): o.append([e[0], e[1]])
	return o

## All the forms he knows of a tile, for whatever place.
static func known(tile: String) -> Array:
	return TILES[tile].of.filter(func(e: Array) -> bool: return may(e[0])).map(func(e: Array) -> Array: return [e[0], e[1]])

static func may_tile(tile: String) -> bool: return TILES[tile].of.any(func(e: Array) -> bool: return may(e[0]))

## The form a tile stands for where nothing is aimed at: on the board.
static func first(tile: String) -> Array:
	if latest.has(tile) and may(latest[tile][0]): return latest[tile]
	for e: Array in TILES[tile].of: if may(e[0]): return [e[0], e[1]]
	return [tile, 0]

static func name_of(k: String, v: int) -> String: return Faces.name_of(k, v) if Faces.knows(k) else Build.KIND[k].n

## Every form there is, each with its look: they have pictures of their own on the board's sheet.
static func forms() -> Array:
	var o := []
	for t: String in TILES: for e: Array in TILES[t].of: if not o.has([e[0], e[1]]): o.append([e[0], e[1]])
	return o

# ---------------------------------------------------------------- the wheel

## Where a choice holds: beside a window is another place than against a bare wall.
static func _key(tile: String, mode: int, k: String) -> String: return "%s %d%s" % [tile, mini(mode, FLOOR), "window" if mode == SIDE and how(k) == "window" else ""]

## A form comes to hand with its tile: the next one laid at such a place is that.
static func take(k: String, v: int) -> void:
	var t := tile_of(k)
	if not TILES.has(t): return
	latest[t] = [k, maxi(v, 0)]
	for e: Array in TILES[t].of: if e[0] == k and (e[1] == v or not k in Faces.KINDS): chosen[_key(t, e[2], k)] = [e[0], e[1]]
	turns += 1

static func forget(tile: String) -> void:
	latest.erase(tile)
	for q: String in chosen.keys(): if q.get_slice(" ", 0) == tile: chosen.erase(q)
	turns += 1

## The next form for the place he looks at. False: there is but one.
static func turn(tile: String, g: Snap.Ghost, by: int) -> bool:
	if g.kinds.size() < 2: return false
	var i := 0
	for j in g.kinds.size(): if g.kinds[j][0] == g.k and (g.kinds[j][1] == g.v or not g.k in Faces.KINDS): i = j
	var e: Array = g.kinds[posmod(i + by, g.kinds.size())]
	chosen[_key(tile, g.mode, e[0])] = e
	latest[tile] = [e[0], maxi(e[1], 0)]
	turns += 1
	return true

## Whether Alt and the wheel turn it: what stands, lies or hangs free.
static func turns_round(g: Snap.Ghost) -> bool: return g.mode in [OVER, TABLE, FLOOR]

static func _pick(tile: String, mode: int, L: Array, q: Build.Piece) -> Array:
	if only: return L[0]
	var c: Variant = chosen.get(_key(tile, mode, L[0][0]))
	if c != null and L.has(c): return c
	if tile in SAME: return [L[0][0], -1]
	if tile == "stackA" and q != null and q.k == "window" and L.has(["stackB", 0]): return ["stackB", 0]      # it would hide the window
	return L[0]

# ---------------------------------------------------------------- where he means

static func why(g: Snap.Ghost, tile: String) -> String:
	if _why == "" and Faces.knows(g.k) and Faces._why != "":
		Why.who = Faces._who
		return Faces._why
	if _why == "": return Why.of(g) if g.taken else Why.say("needs", TILES[tile].needs)
	Why.who = _who
	return _why

static func _no(why_: String) -> void:
	_why = why_
	_who = Why.who

## Where the tile in his hand goes, and which of its forms: the ghost has them as k, v, mode and kinds.
static func aim(tile: String, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant, free: bool, was: Snap.Ghost, row: Build.Piece) -> Snap.Ghost:
	_why = ""
	_who = []
	Faces.look_anew()
	var q := wall_of(at.p)
	var wall := q != null and q.K.fam in ["W", "G"]
	if q != null and q.K.fam in OVERS and d.y > (-0.12 if q.K.fam == "B" else 0.05) and at.y > him.y + 1.4:      # (a low beam he looks at straight on)
		var L := of(tile, OVER)
		if L: return _as(_overhead(tile, L, q, at, him, a), OVER, L)
	if q != null and q.k in Build.SHELVES:
		var L := of(tile, TABLE)
		if L: return _as(_on_table(_pick(tile, TABLE, L, q)[0], q, at, him, a), TABLE, L)
	if wall:
		var L := of(tile, WALL)
		if L:
			var e := _pick(tile, WALL, L, q)
			return _as(Snap._on_the_wall(Build.KIND[e[0]], at, him) if e[0] in Build.HUNG else Faces.on_wall(e[0], e[1], at, him, was), WALL, L)
	var ground := of(tile, FLOOR) + of(tile, SOIL)
	var side := of(tile, SIDE)
	if ground: side = side.filter(func(e: Array) -> bool: return wall and Faces.goes(e[0], q))
	if side:
		var e := _pick(tile, SIDE, side, q)
		var g := Faces.beside(e[0], e[1], at, o, d, him, was)
		if g != null and (g.h > 0.0 or g.taken or ground.is_empty()): return _as(g, SIDE, side)
	if ground:
		var on := at
		if wall: on = _at_its_foot(q, at, him)
		elif q != null and q.k in Build.SHELVES: on = _down(at.x, at.z, him.y)
		var L := of(tile, SOIL) + of(tile, FLOOR) if _bare(on.x, on.z) else of(tile, FLOOR)
		if L.is_empty():
			_no(Why.say("needs", "bare"))
			L = of(tile, SOIL)
		var e := _pick(tile, FLOOR, L, q)
		return _as(_laid(e[0], on, d, him, a, free), FLOOR, L)
	# nothing it could hang on or stand against
	side = of(tile, SIDE)
	var mode := SIDE
	var L := side
	for m: int in [WALL, OVER, TABLE]:
		if L: break
		mode = m
		L = of(tile, m)
	var e := _pick(tile, mode, L, null)
	var g := Snap._ghost(e[0], Vector3(at.x, at.y + (0.0 if side else 1.9 if mode == OVER else 1.0) * float(at.ground), at.z), atan2(him.x - at.x, him.z - at.z), 0.0)
	g.v = e[1] if e[1] >= 0 else Faces.which(e[0], Build.near(at.x, at.z, 3.2))
	return _as(g, mode, L)

static func _as(g: Snap.Ghost, mode: int, L: Array) -> Snap.Ghost:
	g.mode = mode
	g.kinds = L
	return g

## The wall something hangs on, or the piece itself.
static func wall_of(p: Build.Piece) -> Build.Piece:
	if p != null and (p.K.fam == "N" or p.k in Build.HUNG): for w in p.t: if w.K.fam in ["W", "G"]: return w
	return p

static func _down(x: float, z: float, y: float) -> Snap.Sight:
	var s := Snap.Sight.new()
	s.x = x
	s.z = z
	s.y = maxf(Build.ground_at(x, z), Build.deck(x, z, y + 0.3))
	s.ground = true
	return s

## He looks at a wall with what stands: at its foot then, on the side he is.
static func _at_its_foot(q: Build.Piece, at: Snap.Sight, him: Vector3) -> Snap.Sight:
	var X := q.face()
	var l := X.affine_inverse() * Vector3(at.x, at.y, at.z)
	var w := X * Vector3(clampf(l.x, -0.95, 0.95), 0.0, 0.32 if (q.inv * (him + Vector3.UP)).z >= Dress.out(q) else -0.32)
	return _down(w.x, w.z, maxf(q.y, him.y))

## The earth itself lies open there.
static func _bare(x: float, z: float) -> bool:
	var g := Build.ground_at(x, z)
	return Build.deck(x, z, g + 0.3) < g + 0.02

## A thing on the floor or the ground.
static func _laid(k: String, at: Snap.Sight, d: Vector3, him: Vector3, a: Variant, free: bool) -> Snap.Ghost:
	var K: Build.Kind = Build.KIND[k]
	var g := Snap._in_the_open(K, at, d, him, a, free)
	if not free:
		if k in FILLS: _along(K, g)
		if k == "whites": _end_to_end(K, g, a == null)
	if K.vars > 1: g.v = Build.which(K, g.x, g.y, g.z)
	if absf(Snap.lift) > 0.005: Snap._to_height(g, g.y + Snap.lift)
	var soil: bool = TILES[tile_of(k)].of.any(func(e: Array) -> bool: return e[0] == k and e[2] == SOIL)
	if _why == "" and soil and not _open_ground(K, g): _no(Why.say("needs", "bare"))
	if _why == "":
		var door := in_doorway(K, g)
		if door != null: _no(Why.way(door))
	if _why != "": g.h = 0.0
	elif not g.taken: Snap._in_way(g)
	return g

## What fills a wall goes by halves of it, so that one stands flush beside the next.
static func _along(K: Build.Kind, g: Snap.Ghost) -> void:
	for p in Build.near(g.x, g.z, 2.5):
		if p.K.fam != "W" or absf(p.y - g.y) > 1.0 or absf(sin(p.a - g.a)) > 0.02: continue
		var l := p.face().affine_inverse() * Vector3(g.x, p.y, g.z)
		if absf(l.x) > 1.01 or absf(l.z) > K.box_half[0].z + 0.2: continue
		var w := p.face() * Vector3(roundf(l.x * 2.0) / 2.0, 0, l.z)
		g.x = w.x
		g.z = w.z
		g.y = maxf(Build.ground_at(g.x, g.z), Build.deck(g.x, g.z, g.y + 0.3))
		g.h = Build.hold(Build.make(g.k, g.x, g.y, g.z, g.a))
		g.held = true
		return

## A row of stones goes on where another ends, straight on unless he has turned it.
static func _end_to_end(K: Build.Kind, g: Snap.Ghost, straight: bool) -> void:
	var best := 0.75
	var to := Vector3.ZERO
	var a := g.a
	for p in Build.near(g.x, g.z, 3.0):
		if p.k != g.k or absf(p.y - g.y) > 1.2: continue
		var turn_ := p.a + roundf((g.a - p.a) / PI) * PI if straight and absf(sin(g.a - p.a)) < 0.45 else g.a
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				var end := p.X * Vector3(s * K.box_half[0].x, 0, 0)
				var mine := g.at() + Basis(Vector3.UP, turn_) * Vector3(t * K.box_half[0].x, 0, 0)
				var e := Vector2(end.x - mine.x, end.z - mine.z).length()
				if e >= best: continue
				best = e
				to = g.at() + end - mine
				a = turn_
	if best > 0.74: return
	g.x = to.x
	g.z = to.z
	g.a = wrapf(a, -PI, PI)
	g.y = maxf(Build.ground_at(g.x, g.z), Build.deck(g.x, g.z, g.y + 0.3))

## No floor lies where what grows is to stand.
static func _open_ground(K: Build.Kind, g: Snap.Ghost) -> bool:
	var h := K.box_half[0] * 0.8
	var b := Basis(Vector3.UP, g.a)
	for q: Vector2 in [Vector2.ZERO, Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var w := g.at() + b * Vector3(q.x * h.x, 0, q.y * h.z)
		if not _bare(w.x, w.z): return false
	return true

## A thing that would stop him before a door or behind it.
static func in_doorway(K: Build.Kind, g: Snap.Ghost) -> Build.Piece:
	if K.w.is_empty(): return null
	var h := K.box_half[0]
	var b := Basis(Vector3.UP, g.a)
	for q in Build.near(g.x, g.z, K.r + 1.4):
		if not q.K.leaf or absf(q.y - g.y) > 1.2: continue
		for i in 25:
			var l := q.face().affine_inverse() * (g.at() + b * Vector3(h.x * ((i % 5) - 2) * 0.5, 0, h.z * ((i / 5) - 2) * 0.5))
			if absf(l.x) < 0.5 and absf(l.z) < 0.95: return q
	return null

## On a table, a chest, a bench of his: where he looks, no nearer its edge than it is wide.
static func _on_table(k: String, q: Build.Piece, at: Snap.Sight, him: Vector3, a: Variant) -> Snap.Ghost:
	var K: Build.Kind = Build.KIND[k]
	var h := K.box_half[0]
	var b := q.K.box_half[0]
	var turn_: float = a if a != null else q.a + (0.0 if (q.inv * him).z >= 0.0 else PI)
	if a == null and b.z > b.x: turn_ += PI / 2.0
	var c := absf(cos(turn_ - q.a))
	var s := absf(sin(turn_ - q.a))
	var room := Vector2(b.x - h.x * c - h.z * s, b.z - h.x * s - h.z * c) 
	var l := q.inv * Vector3(at.x, at.y, at.z)
	var g := Snap._ghost(k, q.X * Vector3(clampf(l.x, -maxf(room.x, 0.0), maxf(room.x, 0.0)), Build.top_of(q), clampf(l.z, -maxf(room.y, 0.0), maxf(room.y, 0.0))), wrapf(turn_, -PI, PI), 0.0)
	if k == "taflB" and q.k == "table": _no(Why.say("needs", "free_top", [q]))      # somebody's supper stands on the plain one, and is part of its shape
	elif minf(room.x, room.y) < -0.08: _no(Why.say("needs", "room", [q]))
	else:
		g.h = 60.0
		g.held = true
		Snap._in_way(g)
	return g

# ---------------------------------------------------------------- under a beam, a floor or a roof

const FOOT := 2.05         ## a lamp's cord is as long as brings its foot down to this over the floor,
const HEADROOM := 1.6     ## and nothing hangs lower than this,
const LAMP_ROOM := 1.5     ## but what is no wider than a lamp
const CORD := 1.6          ## the longest cord

## Along the middle of a beam, or anywhere under a floor or a roof, by quarters of a metre.
static func _overhead(tile: String, L: Array, q: Build.Piece, at: Snap.Sight, him: Vector3, a: Variant) -> Snap.Ghost:
	var e := _pick(tile, OVER, L, q)
	var l := q.inv * Vector3(at.x, at.y, at.z)
	var g := Snap._ghost(e[0], Vector3(at.x, at.y, at.z), a if a != null else q.a, 0.0)
	g.v = e[1]
	g.held = true
	var first := []
	for off: float in [0.0, -0.25, 0.25, -0.5, 0.5]:      # what is in its way there leaves room a little farther along
		for step: float in [Faces.GRID, 0.01]:
			var w := q.X * Vector3(roundf(l.x / step) * step, 0.0, 0.0 if q.K.fam == "B" else roundf(l.z / step) * step) + Vector3(cos(g.a), 0, -sin(g.a)) * off
			var y := underside(q, w.x, w.z, at.y)
			if y > 1e8: continue
			g.x = w.x
			g.y = snappedf(y, 0.001)
			g.z = w.z
			break
		_no(_room_there(g, q, him))
		if _why == "":
			g.h = maxf(1.0, q.h - 0.5)
			return g
		if off == 0.0: first = [_why, _who]
	_why = first[0]
	_who = first[1]
	g.taken = _who.size() > 0 and how(_who[0].k) == "under"
	return g

## Why it cannot hang there; "": it can.
static func _room_there(g: Snap.Ghost, q: Build.Piece, him: Vector3) -> String:
	var F: Dictionary = FORMS[g.k]
	var X := Transform3D(Basis(Vector3.UP, g.a), g.at())
	Why.who = []
	if room_under(g.at(), him.y) - F.tall < (HEADROOM if F.wide > 0.2 else LAMP_ROOM):
		return Why.say("needs", "height")
	for p in Build.near(g.x, g.z, 3.4):
		if how(p.k) == "under":
			if absf(p.y - g.y) < 1.2 and _too_near(X, F.wide, p): return Why.way(p)
			continue
		if p == q or p.K.fam in ["N", "K"]: continue
		for x: float in ([0.0] if F.wide < 0.2 else [-F.wide, 0.0, F.wide]):
			for y: float in [0.25, F.tall]: if Build._by(p, X * Vector3(x, -y, 0), 0.03): return Why.way(p)
	return ""

## Two things that hang would hang in each other: each is a bar so long, and a hand or two thick.
static func _too_near(X: Transform3D, wide: float, p: Build.Piece) -> bool:
	var l := X.affine_inverse() * p.at
	var c := absf(cos(p.a - X.basis.get_euler().y))
	var s := absf(sin(p.a - X.basis.get_euler().y))
	var its: float = FORMS[p.k].wide
	return absf(l.x) < wide + its * c + 0.12 * s - 0.05 and absf(l.z) < 0.12 + its * s + 0.12 * c

## The underside of a piece over a place, by what is drawn of it; 1e9: it is not there.
static func underside(q: Build.Piece, x: float, z: float, y: float) -> float:
	var from := Vector3(x, y - 1.2, z)
	var t := Build.touch(q, from, Vector3.UP, 3.0)
	return from.y + t if t < 1e8 else 1e9

## How far it is from there down to the floor.
static func room_under(at: Vector3, y := -1e9) -> float:
	return at.y - maxf(Build.ground_at(at.x, at.z), Build.deck(at.x, at.z, maxf(at.y - 1.6, y)))

## How long a lamp's cord is.
static func cord(k: String, at: Vector3) -> float:
	return clampf(snappedf(room_under(at) - FORMS[k].tall - FOOT, 0.05), 0.0, CORD) if FORMS[k].has("cord") else 0.0

## Whether a thing hangs under this piece.
static func under(p: Build.Piece, q: Build.Piece) -> bool:
	if not q.K.fam in OVERS or absf(q.x - p.x) > 1.7 or absf(q.z - p.z) > 1.7 or absf(q.y - p.y) > 3.2: return false
	var from := p.at - Vector3(0, 0.35, 0)
	return (Build.touch(q, from, Vector3.UP, 0.60) if q.mesh != null else Build.ray(q, from, Vector3.UP, 0.0, 0.60, 0.15)) < 1e8

# ---------------------------------------------------------------- the shapes

## A form by itself; holds: what hangs on the pegs, long: a lamp's cord.
static func shape(k: String, v := 0, holds := "", long := 0.0) -> ArrayMesh:
	var F: Dictionary = FORMS[k]
	if k in ["whites", "frame"]: return Data.mesh((F.of[0][0] as String).trim_suffix("0") + str(clampi(v, 0, 1 if k == "whites" else 3)))
	if F.of.size() == 1 and F.of[0].size() == 1 and holds == "" and long < 0.02: return Data.mesh(F.of[0][0])
	var key := "%s %s %.2f" % [k, holds, long]
	if _made.has(key): return _made[key]
	if _made.size() > 90: _made.erase(_made.keys()[0])
	var o := Faces._empty()
	for q: Array in F.of:
		var s: float = q[5] if q.size() > 5 else 1.0
		Faces._add(o, q[0], Transform3D(Basis(Vector3.UP, q[4] if q.size() > 4 else 0.0) * Basis.from_scale(Vector3(s, s, s)), Vector3(q[1] if q.size() > 1 else 0.0, (q[2] if q.size() > 2 else 0.0) - long, q[3] if q.size() > 3 else 0.0)), true)
	if long >= 0.02: Faces._add(o, "decoCord", Transform3D(Basis.from_scale(Vector3(1, long, 1)), Vector3.ZERO), true)
	if holds != "":
		var lie := _lying(holds)
		for part: String in holds.split("+"): Faces._add(o, part, lie, true)
	_made[key] = Faces._mesh(o)
	return _made[key]

static func mesh_of(p: Build.Piece) -> ArrayMesh:
	if p.k == "whites": return _row_on(p)
	if p.k == "frame": return shape(p.k, int(p.deep[1]) if p.deep.size() > 1 else 0)
	return shape(p.k, p.v, Goods.shape(p.holds) if p.holds != "" else "", p.deep[0] if how(p.k) == "under" and p.deep.size() else 0.0)

## A row of stones each of which lies on the ground there is.
static func _row_on(p: Build.Piece) -> ArrayMesh:
	var h := PackedFloat32Array()
	for i in 5:
		var w := p.X * Vector3((i - 2) * 0.5, 0, 0)
		h.append(clampf(snappedf(maxf(Build.ground_at(w.x, w.z), Build.deck(w.x, w.z, p.y + 0.3)) - p.y, 0.02), -0.6, 0.6))
	if not Array(h).any(func(q: float) -> bool: return absf(q) > 0.03): return shape(p.k, p.v)
	var key := "%s %d %s" % [p.k, p.v, h]
	if _made.has(key): return _made[key]
	if _made.size() > 90: _made.erase(_made.keys()[0])
	var a := shape(p.k, p.v).surface_get_arrays(0)
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	for i in V.size():
		var t := clampf((V[i].x + 1.0) * 2.0, 0.0, 3.999)
		V[i].y += lerpf(h[int(t)], h[int(t) + 1], fposmod(t, 1.0))
	a[Mesh.ARRAY_VERTEX] = V
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Data.COLOUR)
	_made[key] = m
	return m

## Another material than the pieces' own, or null.
static func mat(k: String) -> Material: return Things.it.mats[MAT[k]] if MAT.has(k) and Things.it != null else null

# ---------------------------------------------------------------- pegs for one thing of his own

const REACH := 1.9
const LONG := 2.4          ## nothing longer than this goes on them

## How a thing lies on the pegs: a shield with its face out, all else along them, its edge down.
static func _lying(n: String) -> Transform3D:
	var b := AABB()
	for part: String in n.split("+"):
		var m := Data.mesh(part)
		if m != null: b = b.merge(m.get_aabb()) if b.size != Vector3.ZERO else m.get_aabb()
	if b.size.y < 0.25 and minf(b.size.x, b.size.z) > 0.4: return Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(-b.get_center().x, -0.06 + b.get_center().z, 0.05 - b.position.y))
	return Transform3D(Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK), Vector3(-b.get_center().y, 0.030, 0.095))

## Whether a thing may hang on them: what one holds in the hand or on the arm.
static func hangs_up(it: Variant) -> bool:
	if not it is String or not Play.ITEM.has(it): return false
	var I: Dictionary = Play.ITEM[it]
	if I.get("keep") or int(I.get("max", 1)) > 1 or not (I.has("hand") or I.get("gear") == "shield"): return false
	for part: String in Goods.shape(it).split("+"):
		var m := Data.mesh(part)
		if m == null or maxf(m.get_aabb().size.y, m.get_aabb().size.x) > LONG: return false
	return true

## What E does by the pegs: what he has in his hand goes up (his shield, if his hand is empty), and comes down again.
static func what(add: Callable, p: Vector3) -> void:
	if not Play.S.has("slots"): return
	for q in Build.near(p.x, p.z, REACH):
		if q.k != "pegs" or absf(q.y - 1.3 - p.y) > 1.6: continue
		var far := Vector2(q.x - p.x, q.z - p.z).length()
		if far > REACH or (q.inv * (p + Vector3.UP)).z < 0.0: continue
		var it: Variant = q.holds if q.holds != "" else Play.in_hand()
		if q.holds == "" and not hangs_up(it): it = Play.S.gear.get("shield") if it == null else null
		if it == null or q.holds == "" and not hangs_up(it): continue
		var n: String = Play.ITEM[it].n
		n = n.trim_prefix("The ").trim_prefix("A ")
		n = n[0].to_lower() + n.substr(1)
		add.call("Take the " + n if q.holds != "" else "Hang up the " + n, q.x, q.y + 0.25, q.z, far - 0.1, (take_down.bind(q) if q.holds != "" else hang_up.bind(q, it)))

static func hang_up(p: Build.Piece, it: String) -> void:
	if Build.of(p) == null or p.holds != "": return
	if Play.count(it): Play.spend(it, 1)
	elif Play.S.gear.get("shield") == it: Play.S.gear.shield = null
	else: return
	Play.wear()
	_holds(p, it)
	Snd.say("lay", 0.5, 1.2)

static func take_down(p: Build.Piece) -> void:
	if p.holds == "" or not Play.room(p.holds): return
	Play.stow(p.holds, 1)
	_holds(p, "")
	Snd.say("take", 0.5)

## The pegs go: what hung on them is his still.
static func let_go(p: Build.Piece) -> void:
	if p.holds == "": return
	if Play.S.is_empty() or Play.stow(p.holds, 1) > 0: Lying.add(p.holds, 1, p.at)
	p.holds = ""
	UI.dirty()

static func _holds(p: Build.Piece, it: String) -> void:
	p.holds = it
	Builder._dirty()
	if not p.rid.is_valid(): return
	p.mesh = Build.mesh_of(p)
	RenderingServer.instance_set_base(p.rid, p.mesh.get_rid())
	Build._pose(p)
