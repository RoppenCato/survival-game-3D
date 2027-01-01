class_name Keels
extends RefCounted
## The ships there are to build: what each is like, what she costs, how she goes, and what she can wear. The measures of the models (where people sit, oars go and ropes are made fast) come with the
## models themselves (data/ships.json, written by tools/sculpt/ships.py); everything here is mine, first settings, to be felt and changed.

const ORDER := ["faering", "karve", "karve2", "snekke", "skeid", "knarr"]

## n: her name for us; kind: what the board says of her; sail: the most she makes under half and all her sail, oars: with a hand at every oar (metres a second); turn: how readily she comes round;
## way: how soon she gathers it and how long she keeps it; heel; hold: great things she carries; cost: for each of the seven parts she is built of; from: who tells him of such a one (Shipyard.known).
const KIND := {
	"faering": {"n": "Faering", "t": "Light and quick. One man can sail her.", "sail": [4.8, 7.6], "oars": 3.8, "turn": 1.75, "way": 0.55, "heel": 0.17, "hold": 2, "from": "aslak",
		"cost": [{"timber": 3, "wood": 4}, {}, {"timber": 6, "wood": 4}, {}, {"wood": 6, "sailcloth": 2, "rope": 3}, {}, {"tar": 2}]},
	"karve": {"n": "Small karve", "t": "Eight oars. Room for a crew.", "sail": [6.2, 9.6], "oars": 4.0, "turn": 1.0, "way": 0.30, "heel": 0.10, "hold": 2, "from": "rane",
		"cost": [{"timber": 6, "wood": 6}, {"timber": 5, "wood": 3}, {"wood": 5, "rope": 1}, {"timber": 5, "wood": 3}, {"timber": 2, "wood": 3, "rope": 1}, {"sailcloth": 6, "leather": 4, "rope": 4}, {"tar": 3}]},
	"karve2": {"n": "Great karve", "t": "Fourteen oars. Goes far, carries well.", "sail": [6.8, 10.6], "oars": 4.6, "turn": 0.80, "way": 0.25, "heel": 0.09, "hold": 4, "from": "rivets",
		"cost": [{"timber": 8, "wood": 8}, {"timber": 8, "rivet": 4}, {"timber": 3, "wood": 8}, {"timber": 8, "rivet": 4}, {"timber": 6, "wood": 6}, {"timber": 2, "sailcloth": 9, "rope": 6}, {"tar": 4}]},
	"snekke": {"n": "Longship", "t": "Twenty oars. Low, narrow and fast.", "sail": [7.8, 12.4], "oars": 6.0, "turn": 0.72, "way": 0.24, "heel": 0.12, "hold": 4, "from": "rivets",
		"cost": [{"timber": 10, "wood": 8}, {"timber": 8, "rivet": 6}, {"timber": 4, "wood": 8}, {"timber": 8, "rivet": 6}, {"timber": 6, "wood": 8}, {"timber": 2, "sailcloth": 10, "rope": 8}, {"tar": 5}]},
	"skeid": {"n": "Great longship", "t": "Thirty oars. No ship is faster.", "sail": [8.4, 14.0], "oars": 6.8, "turn": 0.56, "way": 0.19, "heel": 0.11, "hold": 6, "from": "rivets",
		"cost": [{"timber": 14, "wood": 10}, {"timber": 12, "rivet": 10}, {"timber": 6, "wood": 12}, {"timber": 12, "rivet": 10}, {"timber": 10, "wood": 10}, {"timber": 3, "sailcloth": 16, "rope": 12}, {"tar": 8}]},
	"knarr": {"n": "Knarr", "t": "Broad and deep, for cargo.", "sail": [5.8, 9.0], "oars": 2.6, "turn": 0.62, "way": 0.20, "heel": 0.07, "hold": 12, "from": "rivets",
		"cost": [{"timber": 12, "wood": 8}, {"timber": 10, "rivet": 6}, {"timber": 6, "wood": 10}, {"timber": 10, "rivet": 6}, {"timber": 8, "wood": 8}, {"timber": 2, "sailcloth": 12, "rope": 8}, {"tar": 6}]}}

## The steps she is built in, in the order of the model's own (tools/sculpt/ships.py): what the board and E call them, and what is said when it stands.
const STEPS := [["Lay the keel", "The keel is laid"], ["Lay the lower strakes", "She has a bottom"], ["Set the ribs", "The ribs are in"], ["Raise the sides", "She has her sides"],
	["Lay the deck", "The deck is down"], ["Step the mast", "The mast stands"], ["Tar and paint her", "She is ready"]]
const DONE := 7
## The first ship is plainer to build: her seven parts go up two at a time, in four steps (Robin, 2026-12-30: "To build the first ship should be relatively easy"). [how much of her stands after it, its words, what is said].
const SHORT := {"faering": [[2, "Lay the keel", "The keel is laid"], [4, "Raise her sides", "She has her sides"], [6, "Set mast and sail", "The mast stands"], [7, "Tar her", "She is ready"]]}

## The steps such a ship is built in, each [how much of her stands after it, its words, what is said when it stands].
static func steps(kind: String) -> Array:
	return SHORT[kind] if SHORT.has(kind) else range(DONE).map(func(i: int) -> Array: return [i + 1, STEPS[i][0], STEPS[i][1]])

## The step that comes next for one of whom so much stands.
static func step(kind: String, laid: int) -> Array:
	for q: Array in steps(kind): if int(q[0]) > laid: return q
	return [DONE, "", ""]

static var _marks := {}
static func marks(kind: String) -> Dictionary:
	if _marks.is_empty(): _marks = JSON.parse_string(FileAccess.get_file_as_string("res://data/ships.json"))
	return _marks.get(kind, _marks.karve)

## A place in the marks (across, along, up) in the ship's own measure: +x her port side, y up, +z her bow.
static func v(q: Array) -> Vector3: return Vector3(q[0], q[2], q[1])

## How far inside her side one can stand, how high her rail is, her deck and her keel there, so far along: [half the deck, half to the rail, the rail, the deck, the keel].
static func side(M: Dictionary, z: float) -> Array:
	var S: Array = M.side
	var n := S.size()
	var u := clampf((z - S[0][0]) / (S[n - 1][0] - S[0][0]) * (n - 1), 0.0, n - 1.001)
	var i := int(u)
	var k := u - i
	return range(1, 6).map(func(j: int) -> float: return lerpf(S[i][j], S[i + 1][j], k if j != 4 else roundf(k)))

static var _kinds := {}
## Her as a hull that floats (src/hull.gd): the small karve's springs, stretched to every other's length and breadth so that a longer one rises and falls more slowly.
static func hull(kind: String) -> Hull.Kind:
	if _kinds.has(kind): return _kinds[kind]
	var M := marks(kind)
	var k := Hull.Kind.new()
	var B: float = M.wl[0]
	var L: float = M.wl[1]
	var fore := L * 0.84
	k.points = [[0.0, fore, rise(M, fore)], [0.0, -fore, rise(M, -fore)], [B * 0.80, L * 0.22, 0.0], [-B * 0.80, L * 0.22, 0.0], [B * 0.80, -L * 0.26, 0.0], [-B * 0.80, -L * 0.26, 0.0]]
	if L > 6.0: k.points.append_array([[0.0, L * 0.55, 0.02], [0.0, -L * 0.55, 0.02]])
	k.keel = M.draft + 0.10
	k.lift = 15.0
	k.deep = 0.7
	k.high = 0.6
	k.hard = 180.0
	k.dull = 8.0
	var along := 0.0
	var across := 0.0
	for q: Array in k.points:
		along += q[1] * q[1]
		across += q[0] * q[0]
	var size: float = M.L / 10.8
	k.pitch = 1.9 / along / pow(size, 0.75)
	k.roll = 1.38 / across / pow(M.B / 2.78, 0.6)
	k.calm = Vector3(2.4, 2.4, 1.7)
	k.upright = 4.0
	k.most = Vector2(0.22 / maxf(1.0, pow(size, 0.6)), 0.26)
	k.solid = []
	var n := maxi(3, roundi(L * 2.0 / 1.35))
	for i in n:
		var z := lerpf(-L * 0.9, L * 0.9, i / (n - 1.0))
		k.solid.append([z, clampf(side(M, z)[1] * 0.96, 0.3, 2.3)])
	k.tall = side(M, 0.0)[2] + 0.28
	n = maxi(3, roundi(L / 1.1) | 1)
	k.ends = []
	for i in n: k.ends.append(lerpf(L * 0.88, -L * 0.88, i / (n - 1.0)))
	k.broad = B * 0.94
	k.wide = k.ends.map(func(z: float) -> float: return clampf(side(M, z)[1] * 0.92, 0.32, B * 0.94))
	k.half = Vector2(L, B)
	k.fine = M.wl[2]
	k.out = maxf(8.5, L + 9.0)
	_kinds[kind] = k
	return k

static func rise(M: Dictionary, z: float) -> float: return maxf(0.0, side(M, z)[4] + M.draft)

# ---------------------------------------------------------------- what they cost

## What the yard needs besides what the woods give: each with the way it is made (Data.items() gets them as Arms.lay_over gives it the weapons of our own).
const ITEM := {
	"tar": {"n": "Pine tar", "max": 20, "model": "tarPot"},
	"rivet": {"n": "Rivets", "max": 40, "model": "rivets"}}

## Tar is burnt out of pine wood (mine: at the bench, till there is a tar pit). Rivets are bought, taken, or forged once there is a smith.
const RECIPES := [{"it": "tar", "c": {"wood": 6}, "key": "l_ship", "at": "bench"},
	{"it": "rivet", "n": 8, "c": {"copperBar": 1}, "key": "copperBar", "at": "anvil"}]

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM:
		if not all.ITEM.has(k): all.ITEM[k] = ITEM[k].duplicate(true)
	all.RECIPES.append_array(RECIPES.duplicate(true))
	all.LESSONS[0].t = "A slip on a shore of your own, a faering to build on it, rope and tar."

## What a part of hers costs.
static func cost(kind: String, part: int) -> Dictionary: return KIND[kind].cost[part] if part < DONE else {}

static func whole(kind: String, from := 0) -> Dictionary:
	var o := {}
	for i in range(from, DONE):
		for k: String in cost(kind, i): o[k] = o.get(k, 0) + int(cost(kind, i)[k])
	return o

# ---------------------------------------------------------------- what she can wear

const CLOTH := {
	"bone": {"n": "White", "c": "f1ecdf"}, "red": {"n": "Madder red", "c": "96392c"}, "blue": {"n": "Woad blue", "c": "35587f"}, "yellow": {"n": "Weld yellow", "c": "c9973a"},
	"green": {"n": "Green", "c": "4a6f3e"}, "brown": {"n": "Walnut brown", "c": "5f4029"}, "black": {"n": "Black", "c": "2a272b"}, "purple": {"n": "Lichen purple", "c": "74406a"}}
const PATTERN := {"plain": {"n": "Plain"}, "stripes": {"n": "Stripes"}, "checks": {"n": "Checks"}, "border": {"n": "Border"}, "lozenge": {"n": "Lozenges"}, "sun": {"n": "The sun's wheel"}}      ## in the order the sail's shader numbers them
const PAINT := {
	"red": {"n": "Red ochre", "c": "96392c"}, "bone": {"n": "Chalk white", "c": "d8ccb0"}, "yellow": {"n": "Yellow ochre", "c": "c9973a"}, "blue": {"n": "Blue", "c": "35587f"},
	"green": {"n": "Green", "c": "4a6f3e"}, "black": {"n": "Tar black", "c": "2a272b"}}
const RAIL := {"shields": {"n": "Shields"}, "bare": {"n": "Bare"}}
const HEAD := {"curl": {"n": "A curl", "m": "stemCurl"}, "dragon": {"n": "A dragon", "m": "stemDragon"}, "snake": {"n": "A snake", "m": "stemSnake"}, "bear": {"n": "A bear", "m": "stemBear"}}
const TAR := {"oiled": {"n": "Oiled oak", "c": "a88559"}, "pine": {"n": "Pine tar", "c": "7d5836"}, "dark": {"n": "Old tar", "c": "523d2c"}, "black": {"n": "Black tar", "c": "332c28"}}
const TRIM := {"none": {"n": "As the hull", "c": ""}, "red": {"n": "Red ochre", "c": "96392c"}, "yellow": {"n": "Yellow ochre", "c": "c9973a"}, "bone": {"n": "Chalk white", "c": "d8ccb0"},
	"blue": {"n": "Blue", "c": "35587f"}, "green": {"n": "Green", "c": "4a6f3e"}, "black": {"n": "Tar black", "c": "2a272b"}}

const LOOK := {"sail_a": "red", "pattern": "stripes", "sail_b": "bone", "rail": "shields", "paint_a": "red", "paint_b": "bone", "head": "curl", "tar": "pine", "trim": "none"}   ## a ship of other men, unless it is said what she wears
## As his own are launched, before he has bought anything for them (Robin, 2026-12-30: "It should be simple for the first ship ... No shields. White sails").
const PLAIN := {"sail_a": "bone", "pattern": "plain", "sail_b": "bone", "rail": "bare", "paint_a": "bone", "paint_b": "red", "head": "curl", "tar": "pine", "trim": "none"}
## What anybody can give her: three browns for the hull ("Maybe choose between 3 basic colors, brownish").
const FREE := {"sail_a": ["bone"], "pattern": ["plain"], "sail_b": ["bone"], "tar": ["oiled", "pine", "dark"], "trim": ["none"], "rail": ["bare"], "paint_a": ["bone", "red"], "paint_b": ["bone", "red"], "head": ["curl"]}

## Everything else is a thing of its own in Old Aslak's store, one colour or one shape each, and dear (Robin, the same day: "You buy like "Black sails" and so on"). Which, what for and when is mine.
## gives: the rows of her looks it opens a choice in, and which (a pattern brings a second colour with it). when: with the craft, once he has sailed to deeper waters, or once a greater ship than the first is
## his. cloth, stem, boards: what its picture is of (UiShip.picture).
const EXTRA := [
	{"id": "x_red", "n": "Red sails", "t": "Madder root, twice in the vat. They'll see you a long way off.", "c": {"wolfPelt": 3, "berries": 15}, "gives": {"sail_a": "red", "sail_b": "red"}, "when": "craft", "cloth": "red"},
	{"id": "x_black", "n": "Black sails", "t": "Oak gall and iron water. They won't see you at all.", "c": {"wolfPelt": 4, "mushroom": 8}, "gives": {"sail_a": "black", "sail_b": "black"}, "when": "craft", "cloth": "black"},
	{"id": "x_stripes", "n": "A striped sail", "t": "Walnut brown between the white, in long strips.", "c": {"leather": 12, "sailcloth": 2}, "gives": {"pattern": "stripes", "sail_b": "brown"}, "when": "craft", "cloth": "stripes"},
	{"id": "x_shields", "n": "Shields along her rail", "t": "Red and white, every other one.", "c": {"wood": 40, "leather": 12}, "gives": {"rail": "shields"}, "when": "craft", "boards": "shields"},
	{"id": "x_dragon", "n": "A dragon's head", "t": "Take it off when you come to a friend's shore.", "c": {"timber": 3, "antler": 4, "wolfPelt": 2}, "gives": {"head": "dragon"}, "when": "craft", "stem": "dragon"},
	{"id": "x_strake", "n": "A red strake", "t": "One plank of her in red ochre, end to end.", "c": {"wolfPelt": 1, "berries": 15}, "gives": {"trim": "red"}, "when": "craft", "boards": "red"},
	{"id": "x_blue", "n": "Blue sails", "t": "Woad. It comes out of the vat green, and turns.", "c": {"silver": 24, "sailcloth": 2}, "gives": {"sail_a": "blue", "sail_b": "blue"}, "when": "sailed", "cloth": "blue"},
	{"id": "x_yellow", "n": "Yellow sails", "t": "Weld, from the south. Dear by the time it gets here.", "c": {"silver": 24, "sailcloth": 2}, "gives": {"sail_a": "yellow", "sail_b": "yellow"}, "when": "sailed", "cloth": "yellow"},
	{"id": "x_checks", "n": "A chequered sail", "t": "Small squares, a great many of them. My eyes hurt.", "c": {"silver": 18, "leather": 16}, "gives": {"pattern": "checks", "sail_b": "brown"}, "when": "sailed", "cloth": "checks"},
	{"id": "x_snake", "n": "A snake's head", "t": "Narrow, and it looks to both sides.", "c": {"silver": 20, "timber": 3}, "gives": {"head": "snake"}, "when": "sailed", "stem": "snake"},
	{"id": "x_blacktar", "n": "Black tar", "t": "Boiled down three times. The whole hull of her.", "c": {"silver": 12, "tar": 6}, "gives": {"tar": "black"}, "when": "sailed", "boards": "tar"},
	{"id": "x_bluepaint", "n": "Blue paint", "t": "For the strake, and for shields.", "c": {"silver": 16, "berries": 15}, "gives": {"trim": "blue", "paint_a": "blue", "paint_b": "blue"}, "when": "sailed", "boards": "blue"},
	{"id": "x_green", "n": "Green sails", "t": "Yellow first, and then blue over it.", "c": {"silver": 36, "sailcloth": 3}, "gives": {"sail_a": "green", "sail_b": "green"}, "when": "great", "cloth": "green"},
	{"id": "x_purple", "n": "Purple sails", "t": "Lichen off the rocks, a boatload of it.", "c": {"silver": 60, "sailcloth": 3}, "gives": {"sail_a": "purple", "sail_b": "purple"}, "when": "great", "cloth": "purple"},
	{"id": "x_border", "n": "A bordered sail", "t": "One colour, and another all round it.", "c": {"silver": 30, "leather": 16}, "gives": {"pattern": "border", "sail_b": "brown"}, "when": "great", "cloth": "border"},
	{"id": "x_lozenge", "n": "A sail of lozenges", "t": "As the great men have them.", "c": {"silver": 45, "leather": 20}, "gives": {"pattern": "lozenge", "sail_b": "brown"}, "when": "great", "cloth": "lozenge"},
	{"id": "x_bear", "n": "A bear's head", "t": "It took me a winter, that one.", "c": {"silver": 45, "timber": 4, "antler": 4}, "gives": {"head": "bear"}, "when": "great", "stem": "bear"},
	{"id": "x_yellowpaint", "n": "Yellow paint", "t": "For the strake, and for shields.", "c": {"silver": 24, "berries": 20}, "gives": {"trim": "yellow", "paint_a": "yellow", "paint_b": "yellow"}, "when": "great", "boards": "yellow"},
	{"id": "x_greenpaint", "n": "Green paint", "t": "For the strake, and for shields.", "c": {"silver": 24, "mushroom": 8}, "gives": {"trim": "green", "paint_a": "green", "paint_b": "green"}, "when": "great", "boards": "green"}]

## The lessons of before 2026-12-30 opened a row whole: who has had one keeps all of it.
const ONCE := {"l_dyes": ["sail_a", "sail_b"], "l_patterns": ["pattern"], "l_paints": ["trim", "paint_a", "paint_b"], "l_heads": ["head"]}

## Whether he can give her that: it is free, bought, learnt in the old way, or she wears it already; the sun's wheel nobody sells (Feats, "waters").
static func may(row: String, choice: String) -> bool:
	if choice in FREE[row] or Grounds.gratis(): return true
	if choice == "sun": return Feats.won("waters")
	if row == "sail_b" and choice == "red" and Feats.won("waters"): return true      # or it would be white on white
	var held: Dictionary = Play.S.held
	for l: String in ONCE: if held.has(l) and row in ONCE[l]: return true
	for x: Dictionary in EXTRA:
		if held.has(x.id) and x.gives.has(row) and choice in (x.gives[row] if x.gives[row] is Array else [x.gives[row]]): return true
	return false

static func ink(c: String) -> Vector3:
	var q := Color(c).srgb_to_linear()
	return Vector3(q.r, q.g, q.b)

# ---------------------------------------------------------------- her fittings

## What she is fitted out for: one of them at a time (Robin's roles by fittings, 2026-10-22; what they do is mine).
const FIT := {
	"none": {"n": "Plain", "t": "As she was built"},
	"raider": {"n": "Raider", "t": "The oars pull harder, and she comes off a beach at once", "c": {"leather": 6, "timber": 2, "rivet": 4}},
	"cargo": {"n": "Cargo", "t": "Room for half as much again", "c": {"timber": 6, "rope": 4}},
	"voyager": {"n": "Voyager", "t": "A tent, a kettle, and she holds her way in any wind", "c": {"sailcloth": 4, "wood": 6, "rope": 2}}}
