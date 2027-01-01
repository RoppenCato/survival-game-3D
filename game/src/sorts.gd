class_name Sorts
## Which pieces share a tile on the building board, and what the wheel goes through with one of them in hand (Robin, 2026-12-31: "If we can make it even more easy like that, for example group similar pieces like that in
## scroll menu, that would be even better"; "Maybe also some building pieces etc could be sized differently too with some key + scroll"). Eighty-three tiles became forty-four; which goes with which is mine.
##
## The wheel means the same with every piece (mine): the wheel alone, which of its sort it is (its kinds here, and the looks of each, looks.gd); Shift, how deep a wall stands, out or in (dress.gd), and of anything else its
## size, smaller or larger; Ctrl and Shift, a wall's size; Ctrl, higher or lower; Alt, how it is turned. A piece there is only one of is turned by the wheel alone.
##
## A new kind of a thing (another hearth, a finer bed) is one more name in its tile's "of" here, and a kind in Build.OURS: the board, the wheel, the row of pictures, the price and the six keys follow by themselves, and
## the wheel passes over it for as long as Builder.may says no. If it is another LOOK of the same kind, its number goes into Looks.OF instead. What a save has of a piece is its kind's own name: the tiles are the board's
## and the wheel's alone, and may be changed at any time.
##
## The decorations have tables of their own, for what they are goes with the place as well (decor.gd), and so have the panels (Skirts.FORMS).

## A tile, known by the first of its kinds: what it is called when he knows more than one of them, and the kinds in the order the wheel goes through them.
const TILES := {
	"floorP": {"n": "Floor", "of": ["floorP", "floor", "floorE", "floorBig", "found"]},
	"post": {"n": "Post, beam", "of": ["post", "beam", "rake"]},
	"wall": {"n": "Board wall", "of": ["wall", "elmW"]},
	"logs": {"n": "Log wall", "of": ["logs", "logBig"]},
	"stoneT": {"n": "Stone wall", "of": ["stoneT"]},
	"door": {"n": "Door, gate", "of": ["door"]},
	"gable": {"n": "Gable", "of": ["gable", "gableL"]},
	"roof": {"n": "Thatched roof", "of": ["roof", "roofO", "roofI", "ridge"]},
	"roofT": {"n": "Turf roof", "of": ["roofT", "roofTO", "roofTI"]},
	"roofL": {"n": "Low roof", "of": ["roofL", "roofLO", "roofLI", "ridgeL"]},
	"fence": {"n": "Fence, railing", "of": ["fence", "wattle", "rail"]},
	"pier": {"n": "Pier, shipyard", "of": ["pier", "yardP", "slip"]},
	"hearth": {"n": "Fire", "of": ["hearth", "hearthB", "fireC", "fireS"]},
	"bed": {"n": "Bed", "of": ["bed", "bedC"]},
	"table": {"n": "Table", "of": ["table", "elmTable"]},
	"seat": {"n": "Seat", "of": ["seat", "elmBench", "highS"]},
	"chest": {"n": "Chest, barrel", "of": ["chest", "barrel"]},
	"smithHearth": {"n": "Smithy", "of": ["smithHearth", "anvil", "furnace", "charClamp", "grindS"]},
	"butch": {"n": "For the butcher", "of": ["butch", "hookB", "smokeH"]},
	"earth": {"n": "The ground", "of": ["earth", "gravel", "moss", "grass"]}}

## The sizes of a tile beside its own, from the smallest to the largest: [what is said of it, before or after its own ("less", "more"), what there is of it so: [the kind, how much of it (PART), which look alone]].
const SIZES := {
	"floorP": [["a quarter", "less", [["floorP", 2], ["floorS", 0], ["floorE", 2], ["floorBig", 2], ["found", 2]]], ["half as wide", "less", [["floorP", 1], ["floor", 1], ["floorE", 1], ["floorBig", 1], ["found", 1]]]],
	"post": [["short", "less", [["postS", 0], ["beam", 1]]]],
	"wall": [["", "less", [["half", 0]]], ["half as wide", "less", [["wall", 1], ["elmW", 1]]]],
	"daub": [["half as wide", "less", [["daub", 1]]]],
	"logs": [["half as wide", "less", [["logs", 1], ["logBig", 1]]]],
	"stoneT": [["", "less", [["stoneW", 0]]], ["half as wide", "less", [["stoneT", 1]]]],
	"door": [["", "more", [["gate", 0]]]],
	"roof": [["", "less", [["roofS", 0, 0]]], ["half as wide", "less", [["roof", 1]]]],
	"roofT": [["", "less", [["roofS", 0, 1]]], ["half as wide", "less", [["roofT", 1]]]],
	"roofL": [["half as wide", "less", [["roofL", 1]]]],
	"fence": [["half as wide", "less", [["fence", 1], ["wattle", 1], ["rail", 1]]]]}

enum {WHOLE, HALF, QUARTER}      ## PART: all of a piece, half its width (a metre), a quarter of a floor
const SIDE := 0.5

static var _tile := {}           ## a kind -> its tile
static var _took := {}           ## the tile, and which of its sizes -> the kind of it he had last

const SMALL := {"floor": "floorS", "wall": "half", "post": "postS", "roof": "roofS", "roofT": "roofS", "stoneT": "stoneW", "door": "gate"}      ## what a kind is in the other size, where that is a kind of its own

static func start() -> void: _took = {}

# ---------------------------------------------------------------- which tile

static func _learn() -> void:
	for t: String in SIZES: for s: Array in SIZES[t]: for e: Array in s[2]: if not _tile.has(e[0]): _tile[e[0]] = t
	for t: String in TILES: for k: String in TILES[t].of: _tile[k] = t
	_tile.rakeL = "post"

## The tile a kind is on; the kind itself where it stands alone. look: a short roof is of thatch or of turf.
static func tile_of(k: String, look := -1) -> String:
	if _tile.is_empty(): _learn()
	return "roofT" if k == "roofS" and look == 1 else _tile.get(k, Decor.tile_of(k))

## Its kinds in the wheel's order, those he may build.
static func of(tile: String) -> Array: return (TILES[tile].of if TILES.has(tile) else [tile]).filter(func(k: String) -> bool: return Builder.may(k))

static func may(tile: String) -> bool: return not of(tile).is_empty()

## The kind a tile stands for: the one he had last, or the first he knows.
static func last(tile: String) -> String:
	var L := of(tile)
	var k: String = _took.get(tile, "")
	return k if k != "" and Builder.may(k) else L[0] if L else tile

static func took(k: String, look := -1) -> void: _took[tile_of(k, look)] = k

## With the pointer on it on the board: the next of its kinds stands there. False: there is but one.
static func turn(tile: String, by: int) -> bool:
	if tile == Skirts.TILE:
		Looks.chosen[tile] = [posmod((Looks.chosen[tile][0] if Looks.chosen.has(tile) else 0) + by, Skirts.FORMS.size()), 0]
		return true
	var L := Decor.known(tile) if Decor.has(tile) else of(tile)
	if L.size() < 2: return false
	if Decor.has(tile):
		var e: Array = Decor.first(tile)
		var i := 0
		for j in L.size(): if L[j][0] == e[0] and (L[j][1] == e[1] or not e[0] in Faces.KINDS): i = j
		Decor.latest[tile] = L[posmod(i + by, L.size())]
	else: _took[tile] = L[posmod(L.find(last(tile)) + by, L.size())]
	return true

## What it is called on the board: the one piece's own name where he knows but one of it.
static func name_of(tile: String) -> String:
	var L := of(tile)
	var more: bool = L.size() > 1 or SIZES.get(tile, []).any(func(s: Array) -> bool: return s[0] == "" and Builder.may(s[2][0][0]))
	return TILES[tile].n if TILES.has(tile) and more else Decor.TILES[tile].n if Decor.has(tile) else Paint.BRUSH[L[0]].n if Builder.is_brush(tile) else Build.KIND[L[0] if L else tile].n

## How many there are of it, for the board to show that there are more.
static func many(tile: String) -> int:
	if Decor.has(tile): return Decor.known(tile).size()
	var n := 0
	for k in of(tile): n += Looks.OF.get(k, 1)
	return n

# ---------------------------------------------------------------- sizes

## So much of a kind of piece, cut in its middle.
static func kind(k: String, part: int) -> Build.Kind:
	if part == WHOLE or not Build.KIND.has(k): return Build.KIND.get(k)
	var K := Fit.kind(k, cut(part))
	K.fine = true      # it goes to the middle of an edge as well
	if K.fam == "F" and part == HALF: K.alike = 2
	return K

static func cut(part: int) -> Fit.Cut:
	var c := Fit.Cut.new()
	if part == WHOLE: return c
	c.x0 = -SIDE
	c.x1 = SIDE
	if part == QUARTER:
		c.z0 = -SIDE
		c.z1 = SIDE
	return c

## How much of its kind a piece is that he laid so; what a wall beside it has cut is all of it still, and was paid for.
static func part_of(c: Fit.Cut) -> int:
	if c == null or c.x0 < -SIDE - 0.01 or c.x1 > SIDE + 0.01: return WHOLE
	return QUARTER if c.z0 > -SIDE - 0.01 and c.z1 < SIDE + 0.01 else HALF

static func price(c: Dictionary, part: int) -> Dictionary:
	if part == WHOLE: return c
	var o := {}
	for i: String in c: o[i] = ceili(c[i] / (2.0 if part == HALF else 4.0))
	return o

## All the sizes there are of a kind, from the smallest: [[what is said of it, [[kind, part, look or -1], ..]], ..], and which of them it has.
static func sizes(k: String, part: int, look := -1) -> Array:
	var t := tile_of(k, look)
	var L := []
	for when: String in ["less", "", "more"]:
		if when == "": L.append(["", of(t).map(func(q: String) -> Array: return [q, WHOLE, -1])])
		else: for s: Array in SIZES.get(t, []): if s[1] == when: L.append([s[0], s[2].filter(func(e: Array) -> bool: return Builder.may(e[0])).map(func(e: Array) -> Array: return [e[0], e[1], e[2] if e.size() > 2 else -1])])
	L = L.filter(func(s: Array) -> bool: return s[1].size() > 0)
	var now := 0
	for i in L.size(): for e: Array in L[i][1]: if e[0] == k and e[1] == part and (e[2] < 0 or e[2] == look): now = i
	return [L, now]

## The same thing a size larger or smaller: [kind, part, look or -1], or [] where there is none. It stays the kind it is if it can; else it is what that kind is in the other size, or what he had in hand there before.
static func sized(k: String, part: int, look: int, by: int) -> Array:
	var S := sizes(k, part, look)
	var t := tile_of(k, look)
	var i: int = S[1]
	var j := clampi(i + by, 0, S[0].size() - 1)
	if j == i: return []
	_took["%s %d" % [t, i]] = k
	var L: Array = S[0][j][1]
	var before: String = _took.get("%s %d" % [t, j], "")
	var here := func(q: String) -> bool: return S[0][i][1].any(func(e: Array) -> bool: return e[0] == q)
	for want: String in [k, SMALL.get(k, ""), before if before != "" and not here.call(before) else ""] + SMALL.keys().filter(func(q: String) -> bool: return SMALL[q] == k and tile_of(q) == t): for e: Array in L: if e[0] == want: return e
	return L[0]

## What the wheel goes through with it in hand, in order: [[kind, part, which look, turned in], ..]. g: the ghost (a window has more looks where several kinds of wall meet); by_hand: he turns it himself, and it has no better face to turn.
static func all(k: String, part: int, look: int, g: Snap.Ghost, by_hand: bool) -> Array:
	var S := sizes(k, part, look)
	var o := []
	for e: Array in ([[k, part, -1]] if Moved.on() else S[0][S[1]][1]):
		if e[2] >= 0 or not Looks.has(e[0]): o.append([e[0], e[1], e[2], 0])
		else: for l: Array in Looks.all(e[0], g): if l[1] == 0 or not by_hand: o.append([e[0], e[1], l[0], l[1]])
	return o
