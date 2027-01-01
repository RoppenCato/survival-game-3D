class_name Build
extends Node3D
## Building, piece by piece: what stands, what holds it up, what comes down, what he can walk on and what stops him.
## The rules of the pieces are the browser version's (Data.rules().pieces); a side is two metres, a wall 2.8, a roof rises as much as it runs.
## Where a piece goes when he looks somewhere is in snap.gd; the piece in his hand, the keys and the price in builder.gd; how a piece is cut to fit where there is less room than it needs, in fit.gd.

const WALL := 2.8
const CELL := 4.0
const POP := 0.20          ## seconds a new piece takes to spring into its place
const TOUCH := 0.16        ## two pieces hold on to each other within this
## which pieces may not stand in one place, by family; and how many ways round a family looks the same
const FAMILY := {"wall": "W", "daub": "W", "logs": "W", "stoneT": "W", "half": "W", "window": "W", "door": "W", "gate": "W", "logBig": "W", "elmW": "W",
	"stoneW": "E", "fence": "E", "wattle": "E", "rail": "E", "floorBig": "F", "floorE": "F", "pier": "F", "yardP": "F", "floor": "F", "floorP": "F", "found": "F", "floorS": "f",
	"roof": "R", "roofT": "R", "roofL": "R", "roofS": "r", "roofO": "H", "roofTO": "H", "roofLO": "H", "roofI": "V", "roofTI": "V", "roofLI": "V",
	"gable": "G", "gableL": "G", "ridge": "I", "ridgeL": "I", "post": "P", "postS": "P", "beam": "B", "rake": "K", "rakeL": "K", "stair": "S", "skirt": "U", "skirtS": "U", "prop": "N", "hood": "N", "hung": "N"}
const ALIKE := {"W": 2, "E": 2, "B": 2, "I": 2, "F": 4, "f": 4, "P": 8}
const STONE := ["skirtS", "found", "stoneW", "stoneT", "hearth", "hearthB", "fireC", "fireS", "claim", "claim2", "claim3", "altarO"]
const BEDS := ["bed", "bedC", "benchW", "benchB"]          ## what he can sleep in
const STRAW := ["bed", "rug", "bearRug"]      ## what his feet and the mallet hear
const ON_GROUND := ["floor", "floorP", "floorS", "floorBig", "floorE", "found", "stair", "hearth", "hearthB", "fireC", "fireS", "bed", "rug", "bearRug", "claim", "claim2", "claim3"]
const NO_GRASS := ["smokeH", "floor", "floorP", "floorS", "floorBig", "floorE", "found", "hearth", "hearthB", "fireC", "fireS", "bed", "rug", "bearRug", "claim", "claim2", "claim3"]
const EDGE := 0.35             ## nor so far beside these: a bit of the ground's picture is half a metre wide, and blades lean
const SHELVES := ["table", "elmTable", "chest", "barrel", "bench", "butch", "seat", "elmBench"]      ## a thing may stand on these
const OPEN_WORK := ["fence", "wattle", "rail", "stoneW", "prop", "hood", "hung"]   ## the eye goes over and through these
## Pieces that are not the browser version's. floorP: a level floor on uneven ground, its posts as long as the ground asks (Robin, 2026-12-28: "a floor with legs ... so you can build on uneven terrain").
const OURS := {"gate": Gate.OF, "floorP": {"like": "floor", "n": "Floor on posts", "loss": 12.0, "legs": 5.0, "y": 0.35, "c": {"wood": 3}, "vars": 3, "after": "floor"},
	# what covers the legs under a floor, and what stands at a wall's foot (skirts.gd): one tile, and what it is goes by the wheel
	"skirt": {"like": "beam", "n": "Panel", "s": [[-1, 0, 0], [1, 0, 0]], "m": [], "b": [[0, -0.6, 0.035, 1, 0.55, 0.05]], "loss": 0.5, "c": {"wood": 1}, "vars": 4, "after": "floorP", "r": 1.6},
	"skirtS": {"like": "beam", "n": "Stone foot", "s": [[-1, 0, 0], [1, 0, 0]], "m": [], "b": [[0, -0.6, 0, 1, 0.55, 0.25]], "loss": 0.5, "c": {"stone": 2}, "vars": 2, "after": "skirt", "r": 1.6},
	# what stands and hangs on the face of a wall (faces.gd)
	"prop": {"like": "beam", "n": "Leaning prop", "s": [[0, 0, 0]], "m": [], "b": [[0, 1.15, 0.7, 0.1, 1.2, 0.1]], "loss": 0.5, "c": {"wood": 3}, "vars": 3, "after": "gableL", "r": 2.6},
	"hood": {"like": "beam", "n": "Small roof", "s": [[0, 0, 0]], "m": [], "b": [[0, 2.23, 0.5, 0.86, 0.1, 0.55]], "loss": 0.5, "c": {"wood": 3}, "vars": 4, "after": "prop", "r": 2.9},
	"hung": {"like": "beam", "n": "Hung on a wall", "s": [[0, 0, 0]], "m": [], "b": [[0, 0, 0.1, 0.44, 0.44, 0.07]], "loss": 0.5, "c": {"wood": 2, "leather": 1}, "vars": 4, "after": "hood", "r": 1.1},
	"yardP": {"like": "pier", "n": "Yard on a pier", "c": {"timber": 2, "wood": 6, "rope": 1}, "vars": 1, "after": "slip"},      ## the head of a pier where ships are built (src/shipyard.gd)
	"rakeL": {"like": "rake", "n": "Gable beam", "s": [[-1, 0, 0], [1, 1, 0], [0, 0.5, 0]], "vars": 3, "after": "rake"},      ## the same for a low roof: he has one of them in hand, the roof says which (timbers.gd)
	# the other fires he can have, on one tile with the ring of stones (src/hearths.gd): a raised bed, a fireplace of clay, one of stone
	"hearthB": {"like": "hearth", "n": "Raised hearth", "thing": "fireBed", "c": {"stone": 10}, "vars": 1, "after": "hearth", "b": [[0, 0.17, 0, 0.78, 0.17, 0.62]], "w": [[-0.36, 0.36, 0, 0.34, 0.46]], "r": 1.05, "at": 0.33, "fire": 0.95},
	"fireC": {"like": "hearth", "n": "Clay fireplace", "thing": "fireplaceClay", "c": {"stone": 10, "wood": 4, "fiber": 4}, "vars": 1, "after": "hearthB", "b": [[0, 0.2, 0.02, 0.76, 0.2, 0.44], [0, 1.72, -0.08, 0.70, 0.62, 0.34]], "w": [[-0.44, 0.44, 0, 2.3, 0.36]], "r": 2.4, "at": 0.42, "out": 0.06, "fire": 0.72},
	"fireS": {"like": "hearth", "n": "Stone fireplace", "thing": "fireplaceStone", "c": {"stone": 24}, "vars": 1, "after": "fireC", "b": [[0, 0.2, 0.02, 0.80, 0.2, 0.46], [0, 1.72, -0.08, 0.74, 0.62, 0.36]], "w": [[-0.46, 0.46, 0, 2.3, 0.38]], "r": 2.4, "at": 0.42, "out": 0.06, "fire": 0.72},
	# chapter 2: the smithy (src/smithy.gd)
	# a roof over a bed before he builds houses (src/camp.gd): poles and spruce boughs, open to the front
	"leanTo": {"like": "bench", "n": "Shelter", "thing": "leanTo", "c": {"wood": 8, "fiber": 6}, "vars": 1, "after": "chest", "b": [[0, 1.02, -0.14, 1.26, 0.10, 1.56, -0.70], [0, 2.0, 1.02, 1.3, 0.08, 0.08]],
		"w": [[-1.24, -1.24, 0, 2.1, 0.09, 1.04, 1.04], [1.24, 1.24, 0, 2.1, 0.09, 1.04, 1.04], [-1.24, 1.24, 0, 0.95, 0.10, -0.62, -0.62]], "d": [1.30, -1.26, 1.10, 0.28, 2.18], "r": 1.75},
	# what his craftsmen ask for (src/crafts.gd)
	"hookB": {"like": "bench", "n": "Meat hooks", "thing": "hookBeam", "c": {"wood": 8, "rope": 1}, "vars": 1, "after": "butch", "b": [[0, 2.35, 0, 1.38, 0.14, 0.12], [-1.25, 1.2, 0, 0.12, 1.2, 0.5], [1.25, 1.2, 0, 0.12, 1.2, 0.5]], "w": [[-1.25, -1.25, 0, 2.4, 0.14, -0.4, 0.4], [1.25, 1.25, 0, 2.4, 0.14, -0.4, 0.4]], "r": 1.7},
	"smokeH": {"like": "bench", "n": "Smoking hut", "thing": "smokeHut", "c": {"wood": 14, "stone": 8, "fiber": 6}, "vars": 1, "after": "hookB", "b": [[0, 0.95, 0, 0.85, 0.95, 0.85], [0, 2.15, 0, 0.5, 0.28, 0.9]], "w": [[-0.35, 0.35, 0, 2.4, 0.5, -0.35, 0.35]], "r": 1.7},
	"charClamp": {"like": "bench", "n": "Charcoal clamp", "thing": "charClamp", "c": {"wood": 8, "stone": 4}, "vars": 1, "after": "butch", "b": [[0, 0.42, 0, 0.85, 0.42, 0.85]], "w": [[0, 0, 0, 0.86, 0.90]], "r": 1.5},
	"furnace": {"like": "bench", "n": "Furnace", "thing": "furnace", "c": {"stone": 18, "wood": 4}, "vars": 1, "after": "charClamp", "b": [[0, 0.58, 0, 0.42, 0.58, 0.42]], "w": [[0, 0, 0, 1.16, 0.46]], "r": 1.3},
	"smithHearth": {"like": "bench", "n": "Smith's hearth", "thing": "smithHearth", "c": {"stone": 16, "wood": 6, "leather": 3}, "vars": 1, "after": "loom", "b": [[0, 0.40, 0, 0.56, 0.40, 0.45], [1.15, 0.45, 0, 0.45, 0.45, 0.26]], "w": [[-0.16, 0.16, 0, 0.80, 0.44], [0.95, 1.45, 0, 0.95, 0.26]], "r": 1.9, "out": 1.2},      # out: its smoke gathers under the roof before it (forge.gd)
	"anvil": {"like": "bench", "n": "Anvil", "thing": "anvil", "c": {"wood": 4, "stone": 4, "copperBar": 2}, "vars": 1, "after": "smithHearth", "b": [[0, 0.38, 0, 0.27, 0.38, 0.25]], "w": [[0, 0, 0, 0.78, 0.27]], "r": 0.9},
	"grindS": {"like": "bench", "n": "Grindstone", "thing": "grindstone", "c": {"wood": 4, "stone": 6}, "vars": 1, "after": "anvil", "b": [[0.07, 0.4, 0, 0.3, 0.4, 0.36]], "w": [[0, 0, 0, 0.78, 0.32]], "r": 0.95},
	# Skuggaby's lamp, the thanks for the bell (quest.bell): one is his in every home, more for copper
	"copperLamp": {"like": "torch", "n": "Copper lamp", "thing": "", "c": {"copperBar": 1, "leather": 1}, "loss": 5.0, "vars": 1, "after": "torch", "b": [[0, -0.13, 0.17, 0.13, 0.22, 0.19]], "w": null, "r": 0.4, "fire": 0.15, "at": -0.236, "out": 0.25},
	# what the achievements give (src/feats.gd)
	"bedC": {"like": "bed", "n": "Carved bed", "thing": "bedC", "c": {"wood": 12, "fiber": 10, "leather": 3}, "vars": 1, "after": "bed", "b": [[0, 0.32, 0, 1.06, 0.32, 0.62], [0, 1.2, 0, 1.06, 0.56, 0.12]],
		"w": [[-1.02, -1.02, 0, 1.6, 0.10, -0.5, 0.5], [1.02, 1.02, 0, 1.6, 0.10, -0.5, 0.5], [-0.75, 0.75, 0, 0.62, 0.52]], "r": 1.45},
	"prowP": {"like": "bench", "n": "Ship's post", "thing": "dragonPost", "c": {"wood": 6}, "vars": 1, "after": "stoneW", "b": [[0, 1.4, 0, 0.16, 1.4, 0.16], [0, 2.7, 0.28, 0.14, 0.25, 0.32]], "w": [[0, 0, 0, 2.8, 0.20]], "r": 1.7},
	"highS": {"like": "seat", "n": "High seat", "thing": "highSeat", "c": {"wood": 14, "leather": 3, "wolfPelt": 1}, "vars": 1, "after": "elmBench", "b": [[0, 0.5, 0.07, 0.50, 0.5, 0.44], [0, 1.5, -0.25, 0.50, 0.46, 0.10]], "w": [[-0.30, 0.30, 0, 1.9, 0.30]], "r": 1.2},
	"lampP": {"like": "torch", "n": "Lantern on a post", "thing": "lampPost", "c": {"wood": 3, "leather": 1}, "vars": 1, "after": "pier", "b": [[0, 1.1, 0, 0.12, 1.1, 0.12]], "w": [[0, 0, 0, 2.2, 0.10]], "r": 1.4, "fire": 0.10, "at": 1.63, "out": 0.40}}
const OF_YARD := {"slip": "yardSlip", "yardP": "yardHead", "copperLamp": "copperLamp"}      ## these have their shape under another name
const HUNG := ["copperLamp"]      ## these hang on a wall, their +z out from it (Snap._on_the_wall), and come down with it
const DEEP := 5.0          ## the longest its posts can be
const COURSES := 3         ## the stone footing goes down so many courses more, a metre each
const POSTS: Array[Vector3] = [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(1, 0, 1), Vector3(-1, 0, 1)]

## One kind of piece: what it is called, costs, how it holds on, what it stops and what can be walked on.
class Kind:
	var k := ""
	var n := ""
	var c := {}                      ## its price
	var loss := 0.0                  ## how much of what holds it is lost through it
	var s := PackedVector3Array()    ## the points that take hold
	var m := PackedVector3Array()    ## middles, which only timbers and small pieces take
	var box_inv: Array[Transform3D] = []   ## its boxes: into the box's own axes,
	var box_half := PackedVector3Array()   ## and half its size
	var w: Array = []                ## what stops a man: from x, to x, foot, top, how thick, from z, to z
	var deck := false                ## he can stand on it: half its width, from z to z, the heights there
	var dx := 0.0
	var dz0 := 0.0
	var dz1 := 0.0
	var dy0 := 0.0
	var dy1 := 0.0
	var y := 0.0                     ## how far clear of the ground it lies
	var legs := 0.32                 ## how high over the ground it still stands on it
	var r := 0.0                     ## how far it reaches from its middle
	var up := 0.0                    ## how high a corner of a roof rises
	var corner := 0                  ## 1: a hip, 2: a valley, 3: both slopes in one, over what was left of a gap (fit.gd)
	var ox := 0.0                    ## the middle of its deck, aside,
	var oz := 0.0                    ## and along (corner 3: where its top is),
	var rz := 1.0                    ## and how far each slope runs
	var oy := 0.0                    ## how much higher or lower a small roof sits (faces.gd)
	var cut: Fit.Cut                 ## how much of it is left, if not all
	var askew := false               ## cut by a wall that stands askew to it (askew.gd)
	var fam := ""
	var alike := 1
	var fine := false
	var leaf := false
	var thing := ""
	var fire := 0.0
	var fire_at := 0.12
	var fire_out := 0.0              ## and how far out from its middle
	var stuff := "wood"
	var vars := 1
	var some := 1                    ## of so many the place chooses, the rest are his to take with the wheel
	var line_a := Vector3.ZERO       ## the line through it that his look is measured to
	var line_b := Vector3.ZERO
	var tall := Vector2.INF          ## from where to where it reaches, foot and head (Build.tall)

	## how high a corner piece is at a point over it
	func roof_at(u: float, v: float) -> float:
		if corner == 3: return up * (1.0 - clampf(absf(v - oz) / rz, 0.0, 1.0))
		var a := 1.0 - clampf(v, -1.0, 1.0)
		var b := 1.0 - clampf(u, -1.0, 1.0)
		return up / 2.0 * (minf(a, b) if corner == 1 else maxf(a, b))

## A piece that stands.
class Piece:
	var k := ""
	var K: Kind
	var K0: Kind                     ## a wall: the kind it is where it is not pushed out or in,
	var out := 0                     ## how far it is pushed along its own z, in steps of Dress.STEP,
	var bay: Dress.Bay               ## and how it is closed then (dress.gd)
	var base: Fit.Cut                ## a wall or a post cut by a roof laid over it since: what it was before
	var inward := false              ## a door whose leaf would shut the porch before it: it opens into the room (Fit.swings_in)
	var dressed := 0                 ## what was last drawn round it, as a number
	var rim := []                    ## the edges of a floor that look into a stair's opening (Dress.wells)
	var looks_out := true            ## a floor by a stair: something of its edge has nothing beside it, or it has not been asked yet (Dress.wells)
	var x := 0.0
	var y := 0.0
	var z := 0.0
	var a := 0.0
	var open := 0
	var loose := false               ## he laid it freely (X): it cuts nothing and nothing cuts it, and whatever it touches holds it (Snap.loosely)
	var h := 0.0                     ## how firmly it is held: 100 on the ground
	var rests := false               ## it stands on the ground or on Arnor's rafters
	var v := -1                      ## which of its kind's shapes; -1: not said yet
	var skin := ""                   ## a window or a door: the wall it is set in (opening.gd); a low wall laid dry on the ground (masonry.gd)
	var ends := Vector2i.ZERO        ## how it ends on its left and its right: with a post of its own, or against what stands there (joinery.gd)
	var lie := PackedFloat32Array()  ## a round timber: how thick, how long, how it ends (timbers.gd)
	var mesh: Mesh                   ## what is drawn of it
	var id := 0
	var at := Vector3.ZERO
	var X := Transform3D.IDENTITY
	var inv := Transform3D.IDENTITY
	var bi: Array[Transform3D] = []  ## from the world into each of its boxes
	var t: Array[Piece] = []         ## the pieces that hold on to it
	var rid := RID()
	var leaf_rid := RID()
	var leaf_two := RID()            ## the gate's other leaf (gate.gd)
	var swung := 0.0                 ## how far its door stands open, as shown
	var pop := -1.0
	var flame: Node3D
	var slot := -1                   ## which place on Arnor's rafters it fills
	var tone := 1.0
	var rock: Array = []             ## [name, number] of the rock it was set on: it stands no longer than that
	var walls: Array = []            ## what stops a man at it, as Things.walls has them
	var more: Array[RID] = []        ## its other half (corner 3), the courses under a footing
	var crest := RID()               ## the thatch over the top where two slopes meet, borne by one of them,
	var bends := 0                   ## and at which of its ends it goes on round a corner of the house (Eaves.bends); of an outer corner: whether a ridge goes round over its peak
	var eaves := 0                   ## where a roof ends and leans out (eaves.gd),
	var boards := 0                  ## what boards he has chosen for its gable: 1 carved, -1 plain, 0 as Eaves.carved says
	var past := Vector4.ZERO         ## how far he can stand past its edges there,
	var lean := Eaves.Look.new()     ## and what the card draws of it
	var lean_crest := false
	var unders: Array[Vector4] = []      ## the lower roofs its ends come down on (Eaves.unders)
	var trim: Array[RID] = []
	var deep := PackedFloat32Array() ## how far down each of its posts goes; 0: another floor's post stands there
	var foot := 0.0                  ## a stair: how much farther down than its own rise it goes (treads.gd),
	var far := 0.0                   ## and how much farther out
	var holds := ""                  ## what of his hangs on it: pegs (decor.gd)
	var d := {}                      ## how the others know it: {id, k, x, y, z, a, open, h}

	## Where its body stands: on its line of the grid, or aside from it.
	func face() -> Transform3D: return X if out == 0 else X.translated_local(Vector3(0, 0, out * Dress.STEP))

	func show_as() -> void:
		d.merge({"id": id, "k": k, "x": x, "y": y, "z": z, "a": a, "open": open, "h": h}, true)

static var it: Build
static var KIND := {}
static var LIST: Array[String] = []
static var parts: Array[Piece] = []      ## what stands,
static var pieces: Array = []            ## and the same in the same order as the others know it: {id, k, x, y, z, a, open, h}
static var _by_id := {}
static var slabs: Array = []             ## the rungs of the villages' ladders among what others have laid to walk on (Things.add_slab): the hero climbs them
static var version := 0                  ## goes up when anything is laid or taken
static var frame: Array[Dictionary] = [] ## the places on Arnor's bare rafters: k, x, y, z, a, i, s, by (the piece there)

static var _cells := {}                  ## Vector2i -> Array of pieces
static var _decks := {}                  ## the same, those he can stand on
static var _uid := 1
static var _pops: Array[Piece] = []
static var _swings: Array[Piece] = []
static var _falls: Array[Dictionary] = []
static var _rocks: Array[Piece] = []     ## the pieces that stand on a rock,
static var _rocks_in := 1.0              ## and when they are next asked whether it is still there
static var _ground_new := false
static var _cover_next := false
static var _warm: Array[String] = []
static var _mat: Material

# ---------------------------------------------------------------- the kinds

static func _read_kinds() -> void:
	KIND = {}
	LIST = []
	var src: Dictionary = Data.rules().pieces
	var vars: Dictionary = Data.rules().piece_vars
	for k: String in Data.rules().piece_list:
		LIST.append(k)
		KIND[k] = _kind(k, src[k], int(vars.get(k, 1)))
	for k: String in OURS:
		var q: Dictionary = src[OURS[k].like].duplicate()
		q.merge(OURS[k], true)
		LIST.insert(LIST.find(OURS[k].after) + 1, k)
		KIND[k] = _kind(k, q, int(q.vars))
	var more := Decor.kinds()      # the decorations (decor.gd)
	for k: String in more:
		var q: Dictionary = src[more[k].like].duplicate()
		q.erase("d")
		q.merge(more[k], true)
		LIST.append(k)
		KIND[k] = _kind(k, q, int(q.vars))
	Timbers.set_up(KIND)
	Masonry.set_up(KIND)
	Skirts.set_up(KIND)
	KIND.found.legs = COURSES + 0.32
	KIND.roofS.vars = 4      # two of thatch, two of turf (Looks.PAIRS)
	KIND.rug.n = "Woven rug"      # and no wolf goes into it since 2026-12-31
	KIND.rug.c = {"flax": 5, "berries": 1}
	KIND.slip.legs = Shipyard.LEGS + 1.0      # it stands on posts of its own (Shipyard.legs)

static func _kind(k: String, q: Dictionary, vars: int) -> Kind:
	var K := Kind.new()
	K.k = k
	K.n = q.get("n", k)
	for i: String in q.get("c", {}): K.c[i] = int(q.c[i])
	K.loss = q.get("loss", 0.0)
	for p: Array in q.s: K.s.append(Vector3(p[0], p[1], p[2]))
	for p: Array in q.get("m", []): K.m.append(Vector3(p[0], p[1], p[2]))
	for b: Array in q.b:
		var lean := Basis.IDENTITY
		if b.size() > 6: lean = Basis(Vector3.RIGHT, b[6])
		if b.size() > 7: lean = lean * Basis(Vector3.BACK, b[7])
		K.box_inv.append(Transform3D(lean, Vector3(b[0], b[1], b[2])).affine_inverse())
		K.box_half.append(Vector3(b[3], b[4], b[5]))
	if q.get("w") != null:
		for w: Array in q.w:
			K.w.append([w[0], w[1], w[2], w[3], w[4] if w.size() > 4 else 0.09, w[5] if w.size() > 5 else 0.0, w[6] if w.size() > 6 else 0.0])
	if q.has("d"):
		K.deck = true
		K.dx = q.d[0]
		K.dz0 = q.d[1]
		K.dz1 = q.d[2]
		K.dy0 = q.d[3]
		K.dy1 = q.d[4]
	K.y = q.get("y", 0.0)
	K.legs = q.get("legs", 0.32)
	K.r = q.get("r", 0.0)
	K.up = q.get("up", 0.0)
	K.fam = FAMILY.get(k, q.get("fam", ""))
	K.alike = ALIKE.get(K.fam, 1)
	K.corner = 1 if K.fam == "H" else 2 if K.fam == "V" else 0
	K.fine = q.has("fine")
	K.leaf = q.has("leaf")
	K.thing = q.get("thing", "")
	K.fire = q.get("fire", 0.0)
	K.fire_at = q.get("at", 0.12)
	K.fire_out = q.get("out", 0.0)
	K.stuff = "stone" if k in STONE else "straw" if k in STRAW or k.begins_with("roof") or k.begins_with("ridge") else q.get("stuff", "wood")
	K.vars = vars
	K.some = vars
	_line(K)
	return K

## The line through a piece that his look is measured to: where he looks along any of it, that is the place he means.
static func _line(K: Kind) -> void:
	var top := K.s[K.s.size() - 1].y if K.s.size() else 0.0
	match K.fam:
		"W": K.line_a = Vector3(0, 0.05, 0); K.line_b = Vector3(0, top - 0.3, 0)
		"E": K.line_a = Vector3(0, 0.1, 0); K.line_b = Vector3(0, 0.9, 0)
		"P": K.line_a = Vector3(0, 0.1, 0); K.line_b = Vector3(0, K.w[0][3] - 0.1, 0)
		"R": K.line_a = Vector3(0, 0.2, 0.8); K.line_b = Vector3(0, K.s[2].y, -0.9)
		"r": K.line_a = Vector3(0, 0.2, 0.3); K.line_b = Vector3(0, K.s[2].y, -0.4)
		"H", "V": K.line_a = Vector3(0.3, K.up * 0.35 + 0.1, 0.3); K.line_b = Vector3(-0.3, K.up * 0.65 + 0.1, -0.3)
		"G": K.line_a = Vector3(-0.5, 0.1, 0); K.line_b = Vector3(-0.5, K.s[2].y / 2.0, 0)
		"B", "I", "U": K.line_a = Vector3(-0.6, 0, 0); K.line_b = Vector3(0.6, 0, 0)
		"K": K.line_a = Vector3(-0.6, 0.4, 0); K.line_b = Vector3(0.6, 1.6, 0)
		"S": K.line_a = Vector3(0, 0.1, 1.1); K.line_b = Vector3(0, WALL - 0.2, -1)

## Every piece of a kind is one of a few: which, its place says, so that the ghost shows the one that will stand there.
static func which(K: Kind, x: float, y: float, z: float) -> int:
	if K.some < 2: return 0
	var s := sin(roundf(x * 4.0) * 12.99 + roundf(z * 4.0) * 78.23 + roundf(y * 4.0) * 37.7) * 43758.5
	return int((s - floorf(s)) * Looks.PAIRS.get(K.k, K.some))

static func shape_of(k: String, v := 0) -> ArrayMesh:
	return Masonry.by_itself(k, v) if k in Joinery.STONES else Footing.by_itself(v) if k == "found" else Opening.by_itself(k, v) if Opening.knows(k) else Joinery.shape(k, v) if Joinery.knows(k) else Timbers.shape(k, v) if Timbers.knows(k) else Skirts.shape(k, v) if Skirts.knows(k) else Faces.shape(k, v) if Faces.knows(k) else Decor.shape(k, v) if Decor.knows(k) else Fit.on_posts(v) if k == "floorP" else Shades.mesh(shape_name(k, v))

## What is drawn of a piece: laid out for its width and for what it meets, if it is one of those (joinery.gd).
static func mesh_of(p: Piece) -> ArrayMesh:
	return Fit.under_ridge(p.k, p.v) if p.bends and p.K.corner == 1 else Masonry.mesh_of(p) if Masonry.is_(p) else Footing.mesh_of(p) if p.k == "found" else Opening.mesh_of(p) if Opening.knows(p.k) else Joinery.shape(p.k, p.v, p.K.cut, p.ends.x, p.ends.y) if Joinery.knows(p.k) else Timbers.mesh_of(p) if Timbers.knows(p.k) else Skirts.mesh_of(p) if Skirts.knows(p.k) else Faces.mesh_of(p) if Faces.knows(p.k) else Treads.mesh_of(p) if Treads.knows(p.k) else Fit.gable_shape(p.K.cut) if p.K.fam == "G" and p.K.cut != null else Askew.shape(p) if p.K.askew and p.K.fam == "R" else Fit.on_posts(p.v, p.K.cut) if p.k == "floorP" else shape_of(p.k, p.v)

## Whether the card has to cut a piece: what the joinery lays out for its width only where a slope lies over it.
static func to_cut(k: String, c: Fit.Cut) -> bool: return c != null and not Timbers.knows(k) and not Skirts.knows(k) and (not Joinery.knows(k) or c.top.x < 98.0 or c.top.z < 98.0 or c.askew())

## Whether its shape is made for its width, so that only a slope over it is for the card to cut.
static func laid_out(k: String, c: Fit.Cut) -> bool: return Joinery.knows(k) or k == "floorP" and Sorts.part_of(c) != Sorts.WHOLE

## A piece of our own that is a thing by itself (the anvil) has that thing's shape.
static func shape_name(k: String, v := 0) -> String:
	return OF_YARD[k] if OF_YARD.has(k) else Decor.FORMS[k].of[0][0] if Decor.knows(k) else "gableA%d" % v if k == "gable" else "gableLA0" if k == "gableL" else KIND[k].thing if OURS.has(k) and OURS[k].has("thing") else "piece.%s.%d" % [k, v]

# ---------------------------------------------------------------- where things are

static func _cell(x: float, z: float) -> Vector2i:
	return Vector2i(floori(x / CELL), floori(z / CELL))

## The pieces whose middles lie within r of a place, and some a little farther.
static func near(x: float, z: float, r: float) -> Array[Piece]:
	var o: Array[Piece] = []
	var a := _cell(x - r, z - r)
	var b := _cell(x + r, z + r)
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var c = _cells.get(Vector2i(i, j))
			if c != null: o.append_array(c)
	return o

const LEGS := ["floorP", "stair", "found"]      ## what goes down to the ground from where it lies
const CLEAR := 0.7                              ## so far over another or under it one piece can still matter to the other
static var asks_all := false                    ## (for mends_test part=near: everything near is asked, as it was before)

## From where to where a piece reaches, up and down.
static func tall(p: Piece) -> Vector2:
	var K := p.K
	if K.tall == Vector2.INF:
		var lo := 0.0
		var hi := 0.0
		for i in K.box_inv.size():
			var B := (K.box_inv[i] as Transform3D).affine_inverse()
			var h: Vector3 = K.box_half[i]
			var up := absf(B.basis.x.y) * h.x + absf(B.basis.y.y) * h.y + absf(B.basis.z.y) * h.z
			lo = minf(lo, B.origin.y - up)
			hi = maxf(hi, B.origin.y + up)
		if p.k in LEGS or K.fam == "U": lo -= 9.0
		K.tall = Vector2(lo, hi)
	return Vector2(p.y + K.tall.x, p.y + K.tall.y)

## Whether two pieces stand too far apart, aside or a storey over each other, for one to end or be dressed otherwise because of the other. What is near is all that stands in the cells round a place, every storey of a keep: to ask each of those anew cost 10 ms a piece there.
static func _apart(p: Piece, q: Piece, r: float) -> bool:
	if asks_all: return false
	if absf(q.x - p.x) > r or absf(q.z - p.z) > r: return true
	var a := tall(p)
	var b := tall(q)
	return b.x > a.y + CLEAR or a.x > b.y + CLEAR

static func _into(d: Dictionary, p: Piece) -> void:
	var c := _cell(p.x, p.z)
	if not d.has(c):
		var l: Array[Piece] = []
		d[c] = l
	d[c].append(p)

static func _out_of(d: Dictionary, p: Piece) -> void:
	var c := _cell(p.x, p.z)
	if d.has(c):
		d[c].erase(p)
		if d[c].is_empty(): d.erase(c)

## What is walked on is looked for near a piece's middle: a stair that goes far down is known at its foot as well.
static func _deck_in(p: Piece) -> void:
	_into(_decks, p)
	p.far = Treads.far(p)
	if p.far > 0.3: _foot_in(p)

static func _foot_in(p: Piece) -> void:
	var w := Treads.foot_at(p)
	var c := _cell(w.x, w.z)
	if c == _cell(p.x, p.z): return
	if not _decks.has(c):
		var l: Array[Piece] = []
		_decks[c] = l
	_decks[c].append(p)

static func _deck_out(p: Piece) -> void:
	_out_of(_decks, p)
	if p.far <= 0.3: return
	var w := Treads.foot_at(p)
	var c := _cell(w.x, w.z)
	if not _decks.has(c): return
	_decks[c].erase(p)
	if _decks[c].is_empty(): _decks.erase(c)

## A piece not yet laid, with its axes worked out: a ghost to be tried, or one about to stand.
static func make(k: String, x: float, y: float, z: float, a: float, cut: Fit.Cut = null) -> Piece:
	var p := Piece.new()
	p.k = k
	p.K = Fit.kind(k, cut) if cut != null else KIND[k]
	p.K0 = p.K
	p.x = x
	p.y = y
	p.z = z
	p.a = a
	p.at = Vector3(x, y, z)
	p.X = Transform3D(Basis(Vector3.UP, a), p.at)
	p.inv = p.X.affine_inverse()
	if Treads.knows(k): Treads.settle(p)
	else: _fit_boxes(p)
	return p

static func _fit_boxes(p: Piece) -> void:
	p.bi.clear()
	for b in p.K.box_inv: p.bi.append(b * p.inv)

## Whether a point is within r of a piece's body.
static func _by(p: Piece, at: Vector3, r: float) -> bool:
	var K := p.K
	if K.corner:
		return dist(p, at) < r
	if K.askew:
		var l := p.inv * at
		if not Askew.within(K.cut.sides, l.x, l.z, r): return false
	for i in p.bi.size():
		var q := ((p.bi[i] * at).abs() - K.box_half[i]).max(Vector3.ZERO)
		if q.length_squared() < r * r: return true
	return false

## How far a point is from a piece; nought or under it: inside.
static func dist(p: Piece, at: Vector3) -> float:
	var K := p.K
	if K.corner:
		var l := p.inv * at
		var q := Vector3(absf(l.x - K.ox) - K.dx, absf(l.y - 0.05 - K.roof_at(l.x, l.z)) * (0.707 if K.up / K.rz > (1.0 if K.corner < 3 else 0.7) else 0.894) - 0.12, absf(l.z - K.oz) - K.rz)
		return q.max(Vector3.ZERO).length() + minf(0.0, maxf(q.x, maxf(q.y, q.z)))
	var best := 1e9
	for i in p.bi.size():
		var q := (p.bi[i] * at).abs() - K.box_half[i]
		best = minf(best, q.max(Vector3.ZERO).length() + minf(0.0, maxf(q.x, maxf(q.y, q.z))))
	return best

## The ground, and the floors of Arnor's house and of the storehouse.
static func ground_at(x: float, z: float) -> float:
	var h := Land.height(x, z)
	if Waters.at_home() and absf(x) < 3.6 and (z > 7.5 and z < 16.5 or z > 19.5 and z < 28.5): h = maxf(h, 3.2)
	return h

## The same with what stands on it that a piece may stand on: a rock, a stump, a table (bed.gd).
static func bed_at(x: float, z: float) -> float: return maxf(ground_at(x, z), Bed.top(x, z))

# ---------------------------------------------------------------- what holds it up

static func touches(a: Piece, b: Piece) -> bool:
	if a.loose or b.loose: return _meet(a, b)
	if a.K.fam == "U": return b.K.fam != "U" and Skirts.hangs(a, b)
	if b.K.fam == "U": return Skirts.hangs(b, a)
	if a.K.fam == "N": return b.K.fam != "N" and Faces.hangs(a, b)
	if b.K.fam == "N": return Faces.hangs(b, a)
	var r := a.K.r + b.K.r + 0.2
	if a.at.distance_squared_to(b.at) > r * r: return false
	for q in a.K.s:
		if _by(b, a.X * q, TOUCH): return true
	for q in b.K.s:
		if _by(a, b.X * q, TOUCH): return true
	return false

const NEAR := 0.07         ## what is laid freely is held by what its body comes so near to,
const PAST := 0.5          ## and so near to a roof, whose straw goes on past it (eaves.gd)

## Whether the bodies of two pieces meet, however they are turned.
static func _meet(a: Piece, b: Piece) -> bool:
	var r := a.K.r + b.K.r + 0.4
	if a.at.distance_squared_to(b.at) > r * r: return false
	if a.K.corner or b.K.corner:      # a roof that goes round a corner has no plain sides
		var c := a if a.K.corner else b
		var o := b if a.K.corner else a
		for q in c.K.s + c.K.m: if _by(o, c.X * q, TOUCH): return true
		for i in o.K.box_half.size():
			var X := o.X * o.K.box_inv[i].affine_inverse()
			var h := o.K.box_half[i]
			for x in 5: for y in 5: for z in 3: if dist(c, X * (Vector3(x / 2.0 - 1.0, y / 2.0 - 1.0, z - 1.0) * h)) < NEAR: return true
		return false
	for i in a.bi.size():
		for j in b.K.box_half.size():
			if _boxes_meet(a.bi[i] * b.X * b.K.box_inv[j].affine_inverse(), a.K.box_half[i], b.K.box_half[j], PAST if a.K.fam == "R" or b.K.fam == "R" else NEAR): return true
	return false

## Two boxes, the second as it stands before the first: apart if some line there is that they lie apart on.
static func _boxes_meet(X: Transform3D, h: Vector3, g: Vector3, near_ := NEAR) -> bool:
	var t := X.origin
	var A := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var B := [X.basis.x, X.basis.y, X.basis.z]
	var L := A + B
	for u: Vector3 in A: for v: Vector3 in B: if u.cross(v).length_squared() > 1e-4: L.append(u.cross(v).normalized())
	for n: Vector3 in L:
		var m := n.abs()
		if absf(t.dot(n)) > m.x * h.x + m.y * h.y + m.z * h.z + absf(n.dot(B[0])) * g.x + absf(n.dot(B[1])) * g.y + absf(n.dot(B[2])) * g.z + near_: return false
	return true

## Whether it is held by what it touches, and not by standing on a floor: all that is built, and a thing laid freely.
static func _hangs(p: Piece) -> bool: return p.K.thing == "" or p.loose

## How firmly a piece is held through one held so firmly. What he has laid freely is always held a little by what it touches.
static func _through(h: float, q: Piece) -> float: return maxf(h - q.K.loss, minf(h, 30.0)) if q.loose else h - q.K.loss

static func rests_on_ground(p: Piece) -> bool:
	if p.K.fam in ["U", "N"] and not p.loose: return false
	if p.K.fam == "U":      # it goes down to the ground by itself, or to a floor of his that bears it
		var foot := p.at - Vector3(0, p.deep[0] if p.deep else 0.0, 0)
		return foot.y < ground_at(foot.x, foot.z) and deck(foot.x, foot.z, p.y - 1.0) < foot.y
	if _slot(p) >= 0: return true
	for q in p.K.s:
		var w := p.X * q
		if w.y < ground_at(w.x, w.z) + p.K.legs: return true
	return _on_rock(p) != null

## The rock, the stump or whatever it is that bears a piece, or null. A floor may lie with its middle on it and its corners free.
static func _on_rock(p: Piece) -> Bed.Lump:
	if p.K.fam == "I" or p.K.corner == 3: return null
	for L: PackedVector3Array in [p.K.s, p.K.m, MIDDLE if p.K.fam in ["E", "B"] else PackedVector3Array()]:
		for q in L:
			if q.y > 0.5: continue
			var w := p.X * q
			for s: Bed.Lump in Bed.bodies(w.x, w.z):
				if s.bears and w.y < s.top + p.K.legs and w.y > s.bottom - 0.5 and w.y < Bed.high(s, w.x, w.z) + p.K.legs: return s
	return null

## The top of a table, a chest or a barrel of his there: another thing may stand on it. -1e9: none. It is no higher than y.
const TOPS := {"table": 0.76, "bench": 0.83, "butch": 0.85}      ## what lies on these lies lower than their highest corner

static func top_of(p: Piece) -> float: return TOPS.get(p.k, p.K.box_half[0].y * 2.0)

static func shelf(x: float, z: float, y := 1e9, but: Piece = null) -> float:
	var m := -1e9
	for p in near(x, z, 1.5):
		if p == but or not p.k in SHELVES: continue
		var h := p.K.box_half[0]
		var l := p.inv * Vector3(x, p.y, z)
		if absf(l.x) < h.x and absf(l.z) < h.z and p.y + top_of(p) < y: m = maxf(m, p.y + top_of(p))
	return m

## What holds a piece not yet laid: 100 on the ground, less through every piece on the way, nought: nothing.
static func hold(p: Piece) -> float:
	if p.loose and p.K.fam == "U": Skirts.settle(p)
	elif p.loose and p.K.fam == "N": Faces.settle(p)
	if rests_on_ground(p): return 100.0
	if p.K.thing != "" and (not p.loose or _on_deck(p)):
		return 60.0 if _on_deck(p) else 0.0
	var m := 0.0
	for q in near(p.x, p.z, p.K.r + 3.2):
		if _hangs(q) and not q.K.fam in ["U", "N"] and q != p and _through(q.h, p) > m and touches(p, q): m = _through(q.h, p)
	return m

## Whether a thing stands on a floor, or on a table.
static func _on_deck(p: Piece) -> bool:
	return absf(deck(p.x, p.z, p.y + 0.05) - p.y) < 0.2 or absf(shelf(p.x, p.z, p.y + 0.18, p) - p.y) < 0.18

## A piece more: what stands on it may be held more firmly than before.
static func _spread(from: Piece) -> void:
	var line: Array[Piece] = [from]
	var i := 0
	while i < line.size():
		var p := line[i]
		i += 1
		for q in p.t:
			var v := _through(p.h, q)
			if v > q.h + 0.01:
				q.h = v
				q.d.h = v
				line.append(q)

## A piece less: all that hung together with it is held anew, and what nothing holds comes down.
static func _let_go(from: Array[Piece]) -> void:
	var all := {}
	var line: Array[Piece] = []
	for p in from:
		if not all.has(p):
			all[p] = true
			line.append(p)
	var i := 0
	while i < line.size():
		for q in line[i].t:
			if not all.has(q):
				all[q] = true
				line.append(q)
		i += 1
	var firm: Array[Piece] = []
	for p in line:
		p.h = 100.0 if p.rests else 60.0 if p.K.thing != "" and _on_deck(p) else 0.0
		if p.h > 0.0: firm.append(p)
	i = 0
	while i < firm.size():
		var p := firm[i]
		i += 1
		for q in p.t:
			var v := _through(p.h, q)
			if v > q.h + 0.01:
				q.h = v
				firm.append(q)
	var down: Array[Piece] = []
	for p in line:
		p.d.h = p.h
		if p.h <= 0.0: down.append(p)
	_bring_down(down)

## What would come down if this one were taken: as _let_go reckons it, and nothing is touched.
static func hung_on(gone: Piece) -> Array[Piece]:
	var out: Array[Piece] = []
	var firm: Array[Piece] = []
	var held := {gone: 0.0}
	var line: Array[Piece] = [gone]
	var i := 0
	while i < line.size():
		for q in line[i].t:
			if held.has(q): continue
			held[q] = 100.0 if q.rests or Treads.knows(q.k) and Treads.lands(q, gone) or q.K.thing != "" and _on_deck(q) and not _stands_on(q, gone) else 0.0
			line.append(q)
			if held[q] > 0.0: firm.append(q)
		i += 1
	i = 0
	while i < firm.size():
		var p := firm[i]
		i += 1
		for q in p.t:
			if q == gone: continue
			var v: float = _through(held[p], q)
			if v > held[q] + 0.01:
				held[q] = v
				firm.append(q)
	for p in line: if p != gone and held[p] <= 0.0: out.append(p)
	for p: Piece in [gone] + out:      # and the things that stand on what goes
		if not p.K.deck and not p.k in SHELVES: continue
		for q in near(p.x, p.z, 3.5):
			if q.K.thing != "" and not q.rests and q != gone and not out.has(q) and _stands_on(q, p): out.append(q)
	return out

static func _stands_on(q: Piece, p: Piece) -> bool:
	var at: Vector3 = p.X.affine_inverse() * q.at
	var half := p.K.box_half[0]
	if p.K.deck and p.K0.cut != null and not p.k in SHELVES: return at.y > -0.3 and at.y < half.y * 2.0 + 0.4 and _top(p, q.at, 0.05, 0.03) > -1e8      # one that was cut to its room lies to one side of its middle: a bench in a round tower was lost with the floor under it
	return absf(at.x) < half.x + 0.05 and absf(at.z) < half.z + 0.05 and at.y > (top_of(p) - 0.2 if p.k in SHELVES else -0.3) and at.y < half.y * 2.0 + 0.4      # (a rug under a table is not on it)

## What stood on a floor that is gone falls with it.
static func _things_near(at: Vector3) -> void:
	var down: Array[Piece] = []
	for p in near(at.x, at.z, 3.5):
		if p.K.thing == "" or p.rests: continue
		p.h = 60.0 if _on_deck(p) else p.h if p.loose and p.t.any(func(q: Piece) -> bool: return q.h > 0.0) else 0.0
		if p.h <= 0.0: down.append(p)
	_bring_down(down)

static func _bring_down(down: Array[Piece]) -> void:
	for p in down: _drop(p)
	for p in down:
		_falls.append({"p": p, "t": -(_falls.size() % 7) * 0.05 - randf() * 0.06, "v": Vector3.ZERO, "hit": 0.0, "struck": 0})
	for p in down:
		p.t = []
		if p.K.deck or p.k in SHELVES: _things_near(p.at)

static var MIDDLE := PackedVector3Array([Vector3.ZERO])
const FLAT := ["rug", "bearRug", "mat"]
const UNDER := ["seat", "elmBench"]      ## these are pushed in under a table
const OVER := ["leanTo"]                 ## and other things stand under this

## The thing another thing would stand in, with more of it than an elbow; null: there is room.
static func in_thing(p: Piece) -> Piece:
	if p.k in FLAT or p.k == "slip": return null
	for q in near(p.x, p.z, p.K.r + 2.0):
		if q == p or q.K.thing == "" and q.K.fam != "W" or q.k in FLAT or absf(q.y - p.y) > 2.6: continue
		if (p.k in OVER) != (q.k in OVER) and q.K.thing != "": continue
		if (p.k in UNDER) != (q.k in UNDER) and q.K.thing != "" and (p.k.ends_with("able") or q.k.ends_with("able")): continue
		if q.K.r + p.K.r < _flat_off(q, p) or q.k in SHELVES and p.y > q.y + top_of(q) - 0.05 or p.k in SHELVES and q.y > p.y + top_of(p) - 0.05: continue      # it stands on it
		if q.K.thing == "":
			if _share(p, q) > 7: return q
		elif maxi(_share(p, q), _share(q, p)) > 5: return q
	return null

## How many of twenty-five points through a thing lie in another piece.
static func _share(p: Piece, q: Piece) -> int:
	var h := p.K.box_half[0]
	var n := 0
	for i in 25:
		var w := p.X * Vector3(h.x * ((i % 5) - 2) * 0.45, h.y, h.z * ((i / 5) - 2) * 0.45)
		if dist(q, w) < 0.0 or q.K.thing != "" and dist(q, w - Vector3(0, h.y * 0.7, 0)) < 0.0: n += 1
	return n

static func _flat_off(a: Piece, b: Piece) -> float: return Vector2(a.x - b.x, a.z - b.z).length()

# ---------------------------------------------------------------- Arnor's bare rafters

## Two rows of thatch up each side of his roof: a piece laid there is borne by the house. Over the top it closes by itself (Robin, 2026-12-28: "Building roof shouldnt need that top piece").
static func _make_frame() -> void:
	frame = []
	if not Waters.at_home(): return
	var b: Dictionary = Data.rules().bones
	var mid: float = (b.z0 + b.z1) / 2.0
	for i in 5:
		var z := mid - 4.0 + i * 2.0
		for s: int in [-1, 1]:
			for r in 2:
				frame.append({"k": "roof", "x": b.x + s * (3.0 - 2.0 * r), "y": b.y + b.hw - 4.0 + 2.0 * r, "z": z, "a": s * PI / 2.0, "i": i, "s": s, "by": null})

static func _of_frame(k: String, _f: Dictionary) -> bool:
	return k == "roof" or k == "roofT"

## Which place on his rafters a piece lies in, -1: none.
static func _slot(p: Piece) -> int:
	if p.K.fam != "R" or frame.is_empty(): return -1
	if absf(p.x - frame[0].x) > 6.0 or absf(p.z - 24.0) > 6.0: return -1
	for i in frame.size():
		var f := frame[i]
		if absf(f.x - p.x) > 0.1 or absf(f.y - p.y) > 0.1 or absf(f.z - p.z) > 0.1 or not _of_frame(p.k, f): continue
		if cos(f.a - p.a) > 0.98: return i
	return -1

## A piece of what stands from what the others know it as (or from its number), null when it is gone.
static func of(p: Variant) -> Piece:
	if p is Piece: return p if _by_id.get(p.id) == p else null
	if p is Dictionary: return _by_id.get(p.get("id", -1))
	return null

## Whether a piece, or one that might be laid, is part of Arnor's roof.
static func framed(p: Variant) -> bool:
	if p is Piece: return p.slot >= 0 or _slot(p) >= 0
	return KIND.has(p.k) and _slot(make(p.k, p.x, p.y, p.z, p.a)) >= 0

## What his roof still lacks.
static func lacks() -> Array[Dictionary]:
	var o: Array[Dictionary] = []
	for f in frame:
		if f.by == null: o.append(f)
	return o

## Lays what his roof lacks at once (a save from after it was mended); which: a func(place) -> bool.
static func fill(only := Callable()) -> int:
	var n := 0
	for f in lacks():
		if only.is_valid() and not only.call(f): continue
		var p := make(f.k, f.x, f.y, f.z, f.a)
		p.h = 100.0
		_put(p)
		n += 1
	return n

# ---------------------------------------------------------------- laying and taking

## Lays a piece; null when nothing would hold it.
static func place(k: String, x: float, y: float, z: float, a := 0.0, open := 0, cut: Fit.Cut = null, v := -1, out := 0, loose := false) -> Piece:
	if not KIND.has(k): return null
	if cut != null and KIND[k].fam == "G":
		var q := Fit.by_its_foot(cut)
		x += cos(a) * q[0]
		z -= sin(a) * q[0]
		cut = q[1]
	var p := make(k, x, y, z, a, cut)
	p.out = out
	p.v = v
	p.open = open
	p.loose = loose
	p.h = hold(p)
	if p.h <= 0.0: return null
	_put(p)
	p.pop = 0.0
	_pops.append(p)
	_pose(p)
	return p

## What it is by itself for what stands round it, before its body is asked for: a window set in its wall, a breastwork with its merlons. For the one in his hand too.
static func settle(p: Piece) -> void:
	if Opening.knows(p.k):
		if Opening.settle(p):
			p.K = p.K0
			_fit_boxes(p)
	elif p.k == "stoneW":
		p.skin = "dry" if p.rests and Masonry.look(p.k, p.v) == 0 else ""      # as fences of stone are, in the fields
		if Masonry.gaps(p.k, p.v):
			p.K = Masonry.kind(p.K0, p.v)
			_fit_boxes(p)

static func _put(p: Piece) -> void:
	version += 1
	if p.id == 0:      # (one that is back has its own number yet)
		p.id = _uid
		_uid += 1
	if p.K.fam == "B" and p.v < 0 and _reading: p.v = Timbers.UNDER      # until all of them stand (Timbers.settle)
	if p.v < 0 or not Looks.is_one(p.K, p.v): p.v = which(p.K, p.x, p.y, p.z) if _reading else Looks.which(p.K, p.X, near(p.x, p.z, 3.2))
	if p.K.fam == "B" and p.v != Timbers.UNDER:
		p.K = Timbers.kind(p.K, p.v)
		_fit_boxes(p)
	if p.K.fam == "U": Skirts.settle(p)
	elif p.K.fam == "N": Faces.settle(p)
	p.rests = rests_on_ground(p)
	if not _reading: settle(p)
	elif p.k == "stoneW": settle(p)
	if p.out: _aside(p)
	p.slot = _slot(p)
	if p.rests and p.slot < 0:
		var s := _on_rock(p)
		if s != null and s.no >= 0:
			p.rock = [s.name, s.no]
			_rocks.append(p)
	p.swung = p.open
	var f := sin(p.id * 91.7) * 43758.5
	p.tone = 0.92 + 0.16 * (f - floorf(f))
	if p.slot >= 0: frame[p.slot].by = p
	if p.loose: loosened += 1
	if _hangs(p):
		for q in near(p.x, p.z, p.K.r + 3.2):
			if _hangs(q) and touches(p, q):
				p.t.append(q)
				q.t.append(p)
	p.show_as()
	var i := parts.size()
	while i > 0 and parts[i - 1].id > p.id: i -= 1      # and is as old as it was
	parts.insert(i, p)
	pieces.insert(i, p.d)
	_by_id[p.id] = p
	_into(_cells, p)
	if p.K.deck: _deck_in(p)
	if p.K.fam == "R" and p.K.cut != null and p.K.corner == 0 and not p.loose: _lean(p)
	Snap.add(p)
	_down_to_earth(p)
	_solid(p)
	if p.k in ON_GROUND or p.k in Decor.LIES:
		_ground_new = true
		_bare.append(p.at)
	if p.K.fam == "U": _cover_next = true
	if p.k == "hood": Faces.turn_leaf(p)
	if p.out: _bare.append(p.at)
	if _reading: return
	p.ends = _ends(p)
	_draw(p)
	_go_under(p)
	_give_way(p)
	_round(p)
	if _hangs(p): _spread(p)

static var loosened := 0         ## how many of what stands he has laid freely
static var _all_go := false      ## nothing is looked at anew while everything is taken
static func _drop(p: Piece) -> void:
	version += 1
	var i := parts.find(p)
	parts.remove_at(i)
	pieces.remove_at(i)
	_by_id.erase(p.id)
	_out_of(_cells, p)
	if p.loose: loosened -= 1
	if p.K.deck: _deck_out(p)
	Snap.remove(p)
	if p.slot >= 0: frame[p.slot].by = null
	for q in p.t: q.t.erase(p)
	if p.k == "hood": Faces.turn_leaf(p)
	_unsolid(p)
	_undraw(p)
	if not _all_go:
		_go_under(p)
		_give_way(p)
		_round(p)
	if p.k in ON_GROUND or p.k in Decor.LIES:
		_ground_new = true
		_bare.append(p.at)
	if p.K.fam == "U": _cover_next = true
	if p.out: _bare.append(p.at)

## Takes a piece away; what hung on it alone comes down.
static func take(q: Variant) -> void:
	var p := of(q)
	if p == null: return
	var by := p.t.duplicate()
	_drop(p)
	p.t = []
	_let_go(by)
	if p.K.deck or p.k in SHELVES: _things_near(p.at)

## One thing made another where it stands: a stone carved, a stone raised.
static func turn_into(one: Variant, k: String) -> Dictionary:
	var p := of(one)
	if p == null: return {}
	_drop(p)
	var q := make(k, p.x, p.y, p.z, p.a)
	q.h = 100.0
	_put(q)
	q.pop = 0.0
	_pops.append(q)
	return q.d

static func swing(one: Variant) -> void:
	var p := of(one)
	if p == null: return
	p.open = 0 if p.open else 1
	p.d.open = p.open
	# the same row with new numbers: whoever has kept the walls near him sees it open
	if p.k == "gate":
		var L := Gate.stops(p)
		for i in 2:
			var g: Vector3 = p.X * (L[i][1] as Vector3)
			_turn(p.walls[i - 2], g)
	else:
		_turn(p.walls[-1], p.face() * _leaf_end(p))
	if not _swings.has(p): _swings.append(p)

static func _turn(w: Array, to: Vector3) -> void:
	TheirGround.set_by(w, false)
	Things.turn_wall(w, to.x, to.z)
	TheirGround.set_by(w, true)

static func clear() -> void:
	Moved.start()
	_all_go = true
	for p: Piece in parts.duplicate(): _drop(p)
	_all_go = false
	for f in _falls:
		if f.has("rid"): RenderingServer.free_rid(f.rid)
	_falls.clear()
	_pops.clear()
	_swings.clear()

## The door he stands by, or null.
static func door(x: float, y: float, z: float) -> Variant:
	var b: Piece = null
	var m := 1.9
	for p in near(x, z, 3.4):
		if not p.K.leaf: continue
		var d := p.at.distance_to(Vector3(x, y, z)) if p.k != "gate" else Gate.far(p, Vector3(x, y, z)) - 0.5
		if d < m:
			m = d
			b = p
	return b.d if b else null

# ---------------------------------------------------------------- saved and read again

## What he has taken up and not yet set down is in it, where it stood, and what stood round it is as it was then (moved.gd).
static func save() -> Array:
	if not Moved.on(): return parts.map(row)
	var L := parts.map(func(p: Piece) -> Array: return [p.id, Moved.stood[p.id].duplicate(true) if Moved.stood.has(p.id) else row(p)]) + Moved.rows.duplicate(true)      # (who saves may lay the rows over)
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return L.map(func(q: Array) -> Array: return q[1])

## One piece as a save has it.
static func row(p: Piece) -> Array:
	var o := [p.k, snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001), snappedf(p.a, 0.0001), p.open + (LOOSE if p.loose else 0)]
	var K := p.K0 if p.out else p.K
	o.append(K.cut.row() if K.cut != null else 0)
	o.append(p.v if p.K.fam != "B" else p.v + ROUND)
	if p.out or p.boards or p.holds != "" or p.base != null: o.append(p.boards if Eaves.knows(p.K) else p.out)
	if p.holds != "" or p.base != null: o.append(p.holds)
	if p.base != null: o.append(p.base.row())      # what it was before the roof over it came: whole again when that goes (a save from before 2026-12-31 has none, and there it stays as it is)
	return o

const LOOSE := 2       ## added to whether a door stands open: he laid it freely
const ROUND := 10      ## added to how a beam lies, in a save: one from before they were round says nothing of it

static func _read(r: Array) -> Piece:
	var p := make(r[0], r[1], r[2], r[3], r[4], Fit.read(r[6]) if r.size() > 6 and r[6] is Array else null)
	if r.size() > 9 and p.k == "pegs" and Play.ITEM.has(r[9]): p.holds = r[9]
	p.open = int(r[5]) & 1 if r.size() > 5 else 0
	p.loose = r.size() > 5 and int(r[5]) & LOOSE != 0
	if r.size() > 7: p.v = int(r[7]) - (ROUND if p.K.fam == "B" else 0)
	if r.size() > 8 and Dress.can(p.k): p.out = clampi(int(r[8]), -Dress.MOST, Dress.MOST)
	if r.size() > 8 and Eaves.knows(p.K): p.boards = clampi(int(r[8]), -1, 1)
	if r.size() > 10 and r[10] is Array: p.base = Fit.read(r[10])
	return p

## Whether a piece is on its way down.
static func falling(id: int) -> bool: return _falls.any(func(f: Dictionary) -> bool: return f.p.id == id)

## A piece from its row under the number it had, where it has not stood before; null: nothing would hold it.
static func stand(id: int, r: Array) -> Piece:
	var p := _read(r)
	p.h = hold(p)
	if p.h <= 0.0: return null
	_again(id, p)
	return p

static func _again(id: int, p: Piece) -> void:
	p.id = 0 if _by_id.has(id) else id
	_put(p)
	p.pop = 0.0
	_pops.append(p)
	_pose(p)

## Pieces that stood a moment ago stand again as they did, each under its own number: [[number, row]]. What is still falling is taken out of the air.
static func put_back(L: Array) -> void:
	for q: Array in L:
		for i in range(_falls.size() - 1, -1, -1):
			if _falls[i].p.id != q[0]: continue
			if _falls[i].has("rid"): RenderingServer.free_rid(_falls[i].rid)
			_falls.remove_at(i)
	var left := L.duplicate()
	var going := true
	while going or left:      # those that nothing holds yet wait for what holds them
		var force := not going
		going = false
		for q: Array in left.duplicate():
			var r: Array = q[1]
			var p := _read(r)
			p.h = hold(p)
			if p.h <= 0.0:
				if not force: continue
				p.h = 1.0      # it stood: a rule that has changed since does not take it from him
			_again(q[0], p)
			left.erase(q)
			going = true
		if left.is_empty(): break

## What a roof or a wall beside it has cut, by its number: its row. Asked before a piece is taken: only these change with it.
static func cut_by_others() -> Dictionary:
	var o := {}
	for p in parts: if p.base != null: o[p.id] = row(p)
	return o

## What stood round a piece that is back has the room it had, by its number: its row then. (Which of two roofs cut a post hangs on the order they were laid in, so it is not worked out again.)
static func as_it_was(rows: Dictionary) -> void:
	for id: int in rows:
		var q: Piece = _by_id.get(id)
		var r: Array = rows[id]
		if q == null: continue
		var now := row(q)
		if [now[6], now.slice(10)] == [r[6], r.slice(10)]: continue
		var o := _read(r)
		q.base = o.base
		_fit_anew(q, Fit.read(r[6]) if r[6] is Array else null)
		_round(q)

## Arnor's roof as it is saved once all of it lies.
static func arnors_roof() -> Array:
	var o := []
	for f in frame: o.append([f.k, snappedf(f.x, 0.001), snappedf(f.y, 0.001), snappedf(f.z, 0.001), snappedf(f.a, 0.0001), 0])
	return o

static var _reading := false      ## a save is being read: what each piece meets is looked at once all of them stand

static func load_saved(a: Array) -> void:
	clear()
	_reading = true
	var old: Array[Piece] = []
	var beams: Array[Piece] = []
	for q: Array in a:
		if q.size() < 5 or not KIND.has(q[0]): continue
		var p := _read(q)
		if p.k == "ridge" and frame and absf(p.x - frame[0].x) < 4.0 and absf(p.z - 24.0) < 5.0 and absf(p.y - frame[0].y - 4.0) < 0.6: continue      # Arnor's roof closes by itself now
		if p.K.fam == "B":
			if p.v < 0: beams.append(p)
			if p.v < 0 and p.K.cut == null: _part(p)
		elif p.v < 0: old.append(p)
		if p.v < 0 and p.K.fam in ["W", "E"] and p.K.cut == null: _part(p)
		_put(p)
	_reading = false
	Looks.agree(old)
	Timbers.settle(beams)
	for p in parts: if Opening.knows(p.k) and Opening.settle(p):      # the walls beside it stand now
		_unsolid(p)
		_aside(p)
		_solid(p)
		for q in near(p.x, p.z, p.K.r + 3.2):      # it is of another size than when it was put there: what it touches is seen to again, or it would hold less than it did
			if q != p and q.K.thing == "" and not p.t.has(q) and touches(p, q):
				p.t.append(q)
				q.t.append(p)
	for p in parts: if Treads.knows(p.k): _foot_anew(p)      # what it stands on is there now
	for p in parts:
		if p.K.fam == "U": _hang_anew(p)      # the floors under it stand now, and the stairs before it
		p.ends = _ends(p)
	for p in parts: if not p.rid.is_valid(): _draw(p)
	for p in parts: if p.K.leaf: _door_anew(p)
	for p in parts: if p.k == "floorP" or p.K.fam in ["R", "r"]: _round_there(p)
	for p in parts: if p.out: _dress(p)
	Eaves.at_once(true)
	for p in parts: if Eaves.knows(p.K): _eaves(p)
	Eaves.at_once(false)
	for p in parts: if p.K.fam == "W": _dress(p)
	for p in parts: if p.k in Dress.JOISTS and (not p.rests or p.k == "floorP"):
		p.rim = Dress.wells(p)
		_joists(p)
	for p in parts: if p.K.fam == "N": Faces.anew(p)      # the walls it hangs on and the eaves over them stand now
	for p in parts: p.h = 100.0 if p.rests else 0.0
	for p in parts:
		if p.rests and _hangs(p): _spread(p)
	for p in parts:   # what was saved stood: nothing falls because a rule has changed since
		if p.K.thing != "" and not p.rests: p.h = 60.0
		p.h = maxf(p.h, 1.0)
		p.d.h = p.h

## Two walls of an old save stood half in each other: the later one ends now where the first begins.
static func _part(p: Piece) -> void:
	var c := Fit.at(p.K, p.at, p.a, near(p.x, p.z, 3.2), true)
	if c == null or c == Fit.NO: return
	p.K = Fit.kind(p.k, c)
	p.K0 = p.K
	_fit_boxes(p)

# ---------------------------------------------------------------- what stops him, what he stands on

static func _wall(p: Piece, a: Vector3, b: Vector3, thick: float, foot: float, top: float) -> void:
	var w := [a.x, a.z, b.x, b.z, thick, p.y + top, p.y + foot, 1 if p.K.fam == "E" else 0]
	if p.k == "window": w.append(1)      # nobody goes through it; an arrow does, where its hole is (sight)
	p.walls.append(w)
	Things.add_wall(w)
	TheirGround.set_by(w, true)

static func _solid(p: Piece) -> void:
	Perch.learn(p)
	if p.K.fam == "U":
		for w: Array in Skirts.walls(p): _wall(p, p.X * Vector3(w[0], 0, w[4]), p.X * Vector3(w[1], 0, w[4]), w[5], w[2], w[3])
		return
	if p.K.fam == "N":
		for w: Array in Faces.walls(p): _wall(p, p.X * Vector3(0, 0, w[0]), p.X * Vector3(0, 0, w[1]), 0.08, w[2], w[3])
		return
	for w: Array in (Shipyard.stops(p) if p.k == "slip" else p.K.w):
		_wall(p, p.X * Vector3(w[0], 0, w[5]), p.X * Vector3(w[1], 0, w[6]), w[4], w[2], w[3])
	if p.k == "gate": for l: Array in Gate.stops(p): _wall(p, p.X * (l[0] as Vector3), p.X * (l[1] as Vector3), 0.06, 0.0, Gate.HIGH)
	elif p.K.leaf: _wall(p, p.face() * Vector3(-0.5, 0, 0), p.face() * _leaf_end(p), 0.05, 0.0, 2.2)
	if p.K.fire > 0.0: for q: Array in Flues.stops(p): _wall(p, Vector3(q[0] - 0.02, 0, q[1]), Vector3(q[0] + 0.02, 0, q[1]), Flues.HALF - 0.02, q[2] - p.y, q[3] - p.y)
	for i in p.deep.size():
		if p.k == "found":
			if p.deep[i] > 1.0:
				_wall(p, p.X * (corner(p.K.cut, i) * 0.9), p.X * (corner(p.K.cut, (i + 1) % 4) * 0.9), 0.12, -p.deep[i], -0.98)
		elif p.deep[i] > 0.7: _wall(p, p.X * (corner(p.K.cut, i) * 0.98), p.X * corner(p.K.cut, i), 0.10, -p.deep[i], -0.12)

static func _leaf_end(p: Piece) -> Vector3:
	return Vector3(-0.5, 0, 0.98 * _leaf_side(p)) if p.open else Vector3(0.52, 0, 0)

## Which way a door opens: out, or in where a small roof hangs before it or the porch there is narrow.
static func _leaf_side(p: Piece) -> float: return -1.0 if p.inward or Faces.over(p) else 1.0

## The doors by a piece just laid or taken: which way there is room for their leaves now.
static func _doors_by(p: Piece) -> void:
	for q in near(p.x, p.z, 3.4): if q.K.leaf and (q == p or not _apart(p, q, 4.6) and Fit.in_the_way(q, p)) and of(q) != null: _door_anew(q)

static func _door_anew(q: Piece) -> void:
	if q.k == "gate": return      # its leaves always open inward
	var was := q.inward
	q.inward = Fit.swings_in(q, near(q.x, q.z, 3.4))
	if q.inward == was: return
	_unsolid(q)
	_solid(q)
	if q.rid.is_valid(): _pose(q)

static func _unsolid(p: Piece) -> void:
	Perch.forget(p)
	for w in p.walls:
		Things.drop_wall(w)
		TheirGround.set_by(w, false)
	p.walls = []

## What a man can stand on under him: the highest that is no higher than a step above his feet; -1e9: nothing laid.
static func deck(x: float, z: float, y: float) -> float: return maxf(built(x, z, y), Things.slab_at(x, z, y))

## The same of what he has built alone.
static func built(x: float, z: float, y: float) -> float:
	var m := -1e9
	if _decks.is_empty(): return m
	var a := _cell(x - 2.3, z - 2.3)
	var b := _cell(x + 2.3, z + 2.3)
	var at := Vector3(x, 0, z)
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var c = _decks.get(Vector2i(i, j))
			if c == null: continue
			for p: Piece in c:
				if absf(p.x - x) > 2.3 + p.far or absf(p.z - z) > 2.3 + p.far or p.y > y + 0.5 + p.foot: continue
				var h := _top(p, at, 0.04, 0.03) if p.eaves <= 0 else _over_the_edge(p, at)
				if h > m and h <= y + 0.5: m = h
	return m

## How high a piece that can be stood on is over a place; -1e9: it is not there. How far past its edge still counts, aside and along.
static func _top(p: Piece, at: Vector3, aside: float, along: float) -> float:
	var K := p.K
	var l := p.inv * at
	if absf(l.x - K.ox) > K.dx + aside: return -1e9
	var t := (l.z - K.dz0) / (K.dz1 - K.dz0)
	if t < -along or t > 1.0 + along or K.askew and not Askew.within(K.cut.sides, l.x, l.z, aside): return -1e9
	if K.corner: return p.y + 0.05 + K.roof_at(l.x, l.z)
	return p.y + K.dy0 + (K.dy1 - K.dy0) * clampf(t, 0.0, 1.0)

## The same for a roof that leans out past its edges (eaves.gd).
static func _over_the_edge(p: Piece, at: Vector3) -> float:
	var K := p.K
	var l := p.inv * at
	if l.x < K.ox - K.dx - 0.04 - p.past.x or l.x > K.ox + K.dx + 0.04 + p.past.y: return -1e9
	var out := l.z - K.dz0
	var most := p.past.z
	if K.corner == 3 and K.dz1 - l.z > 0.0:
		out = K.dz1 - l.z
		most = p.past.w
	elif K.corner == 1 and l.x > l.z:
		out = l.x - 1.0
	var past := absf(l.x - K.ox) - K.dx
	if past > 0.04 and p.eaves & (Eaves.ROUND_L if l.x < K.ox else Eaves.ROUND_R):      # round the corner of the house: the lower of the two slopes that meet there
		return p.y + K.dy1 - maxf(past, minf(l.z, K.dz0) - K.dz1) * Fit._pitch(p.k) - maxf(0.0, l.z - K.dz0) * 0.6
	if out <= 0.03 or out > most + 0.03: return _top(p, Vector3(at.x - (p.X.basis.x * (l.x - clampf(l.x, K.ox - K.dx, K.ox + K.dx))).x, at.y, at.z - (p.X.basis.x * (l.x - clampf(l.x, K.ox - K.dx, K.ox + K.dx))).z), 0.04, 0.03)
	return p.y + (K.dy0 if K.corner == 0 else 0.05) - out * Fit._pitch(p.k) * 0.6

## The same for him, who keeps his balance on what is narrow as well: walls, posts, beams, a table (perch.gd). Nothing is laid there and nobody else walks there.
static func footing(x: float, z: float, y: float) -> float: return maxf(deck(x, z, y), Perch.top(x, z, y))

## The ground or what is laid over it, whichever he would stand on with his feet at y; without y the ground alone.
static func floor_at(x: float, z: float, y := NAN) -> float:
	return ground_at(x, z) if is_nan(y) else maxf(ground_at(x, z), deck(x, z, y))

## The underside over his head: a jump ends there, and a bed under it has a roof. 1e9: the open sky.
static func ceiling(x: float, z: float, y: float) -> float:
	var m := 1e9
	if _decks.is_empty(): return m
	var a := _cell(x - 1.6, z - 1.6)
	var b := _cell(x + 1.6, z + 1.6)
	var at := Vector3(x, 0, z)
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var c = _decks.get(Vector2i(i, j))
			if c == null: continue
			for p: Piece in c:
				if absf(p.x - x) > 1.6 + p.far or absf(p.z - z) > 1.6 + p.far: continue
				var h := _top(p, at, 0.0, 0.0) - 0.15
				if h > y + 0.9 and h < m: m = h
	return m

## What he would walk into there with his feet at y, too high to step up on and too low to go under: a stair from below, a floor's edge on a slope. null: nothing.
static func bars(x: float, z: float, y: float) -> Piece:
	if _decks.is_empty(): return null
	var a := _cell(x - 1.6, z - 1.6)
	var b := _cell(x + 1.6, z + 1.6)
	var at := Vector3(x, 0, z)
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var c = _decks.get(Vector2i(i, j))
			if c == null: continue
			for p: Piece in c:
				if absf(p.x - x) > 1.6 + p.far or absf(p.z - z) > 1.6 + p.far: continue
				var h := _top(p, at, 0.0, 0.0)
				if h > y + 0.5 and h - 0.15 < y + 1.6: return p
	return null

## Whether no grass stands there: a floor, a hearth or a rug lies on the ground.
static func covers(x: float, z: float) -> bool:
	for p in near(x, z, 1.6):
		if p.bay != null and p.bay.sill and p.y - Land.height(x, z) < 0.7:      # what a wall pushed out has made of floor, and so far round it as a blade leans in
			var q := p.inv * Vector3(x, p.y, z)
			if absf(q.x - p.K.ox) < p.K.dx + EDGE and q.z > p.K.dz0 - EDGE and q.z < p.K.dz1 + EDGE: return true
		if not p.k in NO_GRASS and not p.k in Decor.LIES or absf(p.x - x) > 1.6 or absf(p.z - z) > 1.6 or p.y - Land.height(x, z) > 0.7: continue
		var l := p.bi[0] * Vector3(x, p.y, z)
		var b := p.K.box_half[0]
		if absf(l.x) < b.x + EDGE and absf(l.z) < b.z + EDGE: return true
	return Lying.covers(x, z) or Beasts.covers(x, z)

## The ground there is looked at again: something was laid on it or taken off it.
static func look_again(at: Vector3) -> void: _bare.append(at)

## Whether a point is in a wall, a floor or a roof (fences do not count).
static func within(x: float, y: float, z: float, r := 0.12) -> bool:
	var at := Vector3(x, y, z)
	for p in near(x, z, 3.0):
		if p.K.thing != "" or p.k in OPEN_WORK or Decor.knows(p.k): continue
		var far := p.K.r + r
		if p.at.distance_squared_to(at) < far * far and _by(p, at, r): return true
	return false

## How far a look from o along d (length 1) goes before a wall, a floor or a roof stops it, at most `far`: for the eye behind him, and for arrows, which a low wall of stone stops as well.
static func sight(o: Vector3, d: Vector3, far: float, r := 0.12, arrow := false) -> float:
	var hit := far
	var e := o + d * far
	var mid := (o + e) / 2.0
	for p in near(mid.x, mid.z, maxf(absf(e.x - o.x), absf(e.z - o.z)) / 2.0 + 3.0):
		if p.K.thing != "" or p.k in OPEN_WORK and not (arrow and p.k == "stoneW") or Decor.knows(p.k): continue
		var t := ray(p, o, d, 0.0, hit, r)
		if t < hit: hit = t
	return hit

## Where a line enters a piece, between t0 and t1; 1e9: it does not. r: how much wider than it is.
static func ray(p: Piece, o: Vector3, d: Vector3, t0: float, t1: float, r: float) -> float:
	var q := p.at - o
	var along := q.dot(d)
	var far := p.K.r + r
	if along < t0 - far or along > t1 + far or q.length_squared() - along * along > far * far: return 1e9
	var best := 1e9
	for i in p.bi.size():
		var bo := p.bi[i] * o
		var bd := p.bi[i].basis * d
		var half := p.K.box_half[i] + Vector3(r, r, r)
		var a := t0
		var b := t1
		for x in 3:
			if absf(bd[x]) < 1e-7:
				if absf(bo[x]) > half[x]:
					b = -1.0
					break
				continue
			var u := (-half[x] - bo[x]) / bd[x]
			var v := (half[x] - bo[x]) / bd[x]
			a = maxf(a, minf(u, v))
			b = minf(b, maxf(u, v))
			if a > b: break
		if a > b: continue
		if p.K.corner:   # within its box the slopes themselves
			while a <= b and dist(p, o + d * a) > r: a += 0.05
			if a > b: continue
		elif p.K.askew:
			while a <= b and not _by(p, o + d * a, r + 0.001): a += 0.05
			if a > b: continue
		best = minf(best, a)
	return best

## The same on what is drawn of it, and not on its boxes: between two rails of a fence the look goes on. For what he takes down (Builder.wreck): what glows is what lies under the cross (Robin, 2026-12-29).
static func touch(p: Piece, o: Vector3, d: Vector3, most: float) -> float:
	if p.mesh == null: return ray(p, o, d, 0.0, most, 0.0)
	var t := _touch(p.mesh, p.face() * Fit.stretch(p.K), p.K.cut if to_cut(p.k, p.K.cut) else null, laid_out(p.k, p.K.cut) or p.k == "found" and not Footing.old(p), o, d, most, p.k)
	if p.K.corner == 3: t = minf(t, _touch(p.mesh, p.X * Fit.other_half(p.K), p.K.cut, false, o, d, most))
	if p.leaf_rid.is_valid(): for i in 2 if p.k == "gate" else 1: t = minf(t, _touch(leaf_of(p, i == 1), _leaf_at(p, i == 1), null, false, o, d, most))
	if p.crest.is_valid(): t = minf(t, _touch(Fit.crest_shape(p.K, p.id, Looks.turf(p.k, p.v), p.bends), p.X * Fit.crest(p.K), null, false, o, d, most))
	if p.k == "found": for i in p.more.size(): t = minf(t, _touch(Footing.rubble(p.v + i + 1), p.X.translated(Vector3(0, -1.0 - i, 0)), null, false, o, d, most))
	if p.k == "floorP": t = minf(t, ray(p, o, d, 0.0, most, 0.0))
	if p.bay != null: for q: Array in p.lean.more: t = minf(t, _touch(q[0], p.X * (q[1] as Transform3D), null, false, o, d, most))
	return t

static func _touch(m: Mesh, X: Transform3D, c: Fit.Cut, only_top: bool, o: Vector3, d: Vector3, most: float, k := "") -> float:
	var sides := Askew.card(k, c) if c != null and c.askew() else Askew.NONE
	var tri := m.generate_triangle_mesh()
	if tri == null: return 1e9
	var inv := X.affine_inverse()
	var from := inv * o
	var way := (inv.basis * d).normalized()
	for i in 8:
		var hit := tri.intersect_ray(from, way)
		if hit.is_empty(): return 1e9
		var q: Vector3 = hit.position
		var off := c != null and (q.y > c.top.x + c.top.y * q.x or q.y > c.top.z + c.top.w * q.x or not only_top and (q.x < c.x0 or q.x > c.x1 or q.z < c.z0 or q.z > c.z1) or not Askew.within(sides, q.x, q.z))
		if not off:
			var t := (X * q - o).dot(d)
			return t if t <= most else 1e9
		from = q + way * 0.004
	return 1e9

static func leaf_of(p: Piece, two := false) -> ArrayMesh: return Gate.leaf(two) if p.k == "gate" else shape_of("leaf")
static func _leaf_at(p: Piece, two := false) -> Transform3D: return Gate.leaf_at(p, two) if p.k == "gate" else Transform3D(Basis(Vector3.UP, p.a - p.swung * 1.52 * _leaf_side(p)), p.face() * Vector3(-0.51, 0, 0.03))

static func fire_id(p: Piece) -> String: return fire_name(p.x, p.y, p.z)

## The name his cooking knows a fire by: where it lies; and one a storey over another how high as well, so that each has its own pot.
static func fire_name(x: float, y: float, z: float) -> String:
	var id := "h%.1f%.1f" % [x, z]
	for q in _burning: if q.y < y - 0.5 and absf(q.x - x) < 0.1 and absf(q.z - z) < 0.1 and q.k in Hearths.HOT and "h%.1f%.1f" % [q.x, q.z] == id: return id + "o%.0f" % y
	return id

## His fires that burn: where, how large, and whether he can cook there.
static func fires(_l = null) -> Array:
	var o := []
	for p in _burning:
		var w := p.X * Vector3(0, 0, p.K.fire_out)
		o.append({"id": fire_id(p), "x": w.x, "y": w.y, "z": w.z, "k": 1.0, "size": p.K.fire, "at": p.K.fire_at, "hearth": p.k in Hearths.HOT, "lamp": p.k in Decor.LANTERNS})
	return o

static var _burning: Array[Piece] = []

# ---------------------------------------------------------------- how it is drawn

static var _mat_cut: Material      ## the same for what is cut to fit or stands on posts

static func _instance(m: Mesh, cut := false) -> RID:
	var i := RenderingServer.instance_create2(m.get_rid(), it.get_world_3d().scenario)
	RenderingServer.instance_geometry_set_material_override(i, (_mat_cut if cut else _mat).get_rid())
	RenderingServer.instance_geometry_set_visibility_range(i, 0.0, 420.0, 0.0, 0.0, RenderingServer.VISIBILITY_RANGE_FADE_DISABLED)
	return i

static func _draw(p: Piece) -> void:
	if it == null: return
	p.mesh = Shipyard.shape(p) if p.k == "slip" else mesh_of(p)      # the slipway follows the slope of the shore, on posts where it falls away; the lean-to stands upright
	if p.K.thing != "" and not p.rests and p.mesh.get_aabb().position.y < -Fit.BOARDS and Hearths._boards(p.at) != null: p.mesh = Fit.on_boards(p.mesh)
	p.rid = _instance(p.mesh, to_cut(p.k, p.K.cut) or p.k == "floorP")
	var own := Decor.mat(p.k)      # its horn shines of an evening, its cloth moves in the wind
	if own != null: RenderingServer.instance_geometry_set_material_override(p.rid, own.get_rid())
	if p.k in Decor.BOWLS: RenderingServer.instance_geometry_set_cast_shadows_setting(p.rid, RenderingServer.SHADOW_CASTING_SETTING_OFF)
	if p.K.leaf: p.leaf_rid = _instance(leaf_of(p))
	if p.k == "gate": p.leaf_two = _instance(leaf_of(p, true))
	if p.K.corner == 3: p.more.append(_instance(shape_of(p.k, p.v), true))
	p.eaves = -1
	if p.k == "found" and Footing.old(p): for i in _courses(p): p.more.append(_instance(Footing.rubble(p.v + i + 1), to_cut(p.k, p.K.cut)))
	_shown_so(p)
	_pose(p)
	if p.K.fire > 0.0:
		p.flame = Flame.make(p.K.fire)
		p.flame.position = p.X * Vector3(0, p.K.fire_at, p.K.fire_out)
		it.add_child(p.flame)
		_burning.append(p)

static func _undraw(p: Piece) -> void:
	for r: RID in [p.rid, p.leaf_rid, p.leaf_two, p.crest] + p.more + p.trim:
		if r.is_valid(): RenderingServer.free_rid(r)
	p.trim = []
	p.rid = RID()
	p.leaf_rid = RID()
	p.leaf_two = RID()
	p.crest = RID()
	p.more = []
	if p.flame:
		p.flame.queue_free()
		p.flame = null
		_burning.erase(p)

## What the card must know of a piece that is cut to fit, or that stands on posts.
static func _shown_so(p: Piece) -> void:
	if not p.rid.is_valid(): return
	for r: RID in [p.rid] + (p.more if p.K.corner == 3 or p.k == "found" else []):
		if to_cut(p.k, p.K.cut): _cut_so(r, p.K.cut, laid_out(p.k, p.K.cut) or p.k == "found" and not Footing.old(p), p.k)
	if p.k == "floorP": RenderingServer.instance_geometry_set_shader_parameter(p.rid, "reach", Vector4(p.deep[0], p.deep[1], p.deep[2], p.deep[3]))

static func _cut_so(r: RID, c: Fit.Cut, only_top := false, k := "") -> void:
	if c.askew(): RenderingServer.instance_geometry_set_shader_parameter(r, "cutSide", Askew.card(k, c))
	if not only_top: RenderingServer.instance_geometry_set_shader_parameter(r, "cutBox", c.box())
	RenderingServer.instance_geometry_set_shader_parameter(r, "cutTop", c.top)

## Where the post under each corner of a floor stands: a half or a quarter of one (Sorts.SIZES) has them under its own corners.
static func corner(c: Fit.Cut, i: int) -> Vector3:
	var q := POSTS[i]
	return q if c == null or Sorts.part_of(c) == Sorts.WHOLE else Vector3(clampf(q.x, c.x0, c.x1), 0, clampf(q.z, c.z0, c.z1))

static func _courses(p: Piece) -> int:
	return clampi(ceili(maxf(maxf(p.deep[0], p.deep[1]), maxf(p.deep[2], p.deep[3])) - 1.0), 0, COURSES)

## How far down it is to what a floor on posts, or a footing, would stand on, under each of its corners.
static func depths(X: Transform3D, k: String, c: Fit.Cut = null) -> PackedFloat32Array:
	var o := PackedFloat32Array()
	for i in 4:
		var q := corner(c, i)
		var w := X * (q if k == "floorP" else q * 0.95)
		if k == "floorP" and _borne(w):
			o.append(0.0)
			continue
		var rock := Bed.top(w.x, w.z)
		var g := maxf(maxf(Land.height(w.x, w.z), rock if rock < X.origin.y else -1e9), deck(w.x, w.z, X.origin.y - 0.8 if k == "floorP" else -1e9))
		o.append(clampf(X.origin.y - g + 0.12, 0.0, DEEP + 0.4))
	return o

## A wall, a post or a beam bears that corner of a floor: no post of its own there.
static func _borne(w: Vector3) -> bool:
	for q in near(w.x, w.z, 1.6):
		if (q.K.fam == "W" or q.K.fam == "P" or q.K.fam == "B") and q.y < w.y - 0.3 and _by(q, w - Vector3(0, 0.12, 0), 0.14): return true
	return false

static func _down_to_earth(p: Piece) -> void:
	if p.k != "floorP" and p.k != "found": return
	p.deep = depths(p.X, p.k, p.K.cut)
	if p.k == "found": return
	# one post where the corners of several floors meet: the first laid of them has it
	for i in 4:
		var w := p.X * corner(p.K.cut, i)
		for q in near(w.x, w.z, 1.6):
			if q.k == "floorP" and q.id < p.id and absf(q.y - p.y) < 0.1 and range(4).any(func(j: int) -> bool: return (q.X * corner(q.K.cut, j)).distance_squared_to(w) < 0.01): p.deep[i] = 0.0

## A slope laid against another that went on past where they meet: that one ends there too.
static func _lean(p: Piece) -> void:
	for q in near(p.x, p.z, 3.2):
		if q == p or q.K.fam != "R" or q.K.corner == 3 or cos(q.a - p.a) > -0.98 or q.slot >= 0 or q.loose: continue
		var all: Array[Piece] = [p]
		var c := Fit.at(KIND[q.k], q.at, q.a, all)
		if c == null or c == Fit.NO or is_nan(c.peak) and c.z0 < -8.0: continue
		if q.K.cut != null:
			c.x0 = maxf(c.x0, q.K.cut.x0)
			c.x1 = minf(c.x1, q.K.cut.x1)
		Snap.remove(q)
		_unsolid(q)
		_undraw(q)
		q.K = Fit.kind(q.k, c)
		q.K0 = q.K
		_fit_boxes(q)
		Snap.add(q)
		_solid(q)
		_draw(q)

## How a roof ends, whenever something beside it is laid or taken: where it leans out, what hangs and stands there (eaves.gd).
static func _eaves(p: Piece) -> void:
	if it == null or not p.rid.is_valid(): return
	var R := near(p.x, p.z, 3.6)
	var e := Eaves.ends_of(p)
	var crest := p.crest.is_valid()
	var under := Eaves.unders(p, e, R)
	if e == p.eaves and crest == p.lean_crest and under == p.unders: return
	p.eaves = e
	p.unders = under
	p.lean_crest = crest
	p.past = Eaves.reach(e, p.K.corner)
	p.lean = Eaves.look(p, e, crest, under)
	for r in p.trim: RenderingServer.free_rid(r)
	p.trim = []
	for i in 1 + int(p.K.corner == 3):
		var r := p.rid if i == 0 else p.more[0]
		var v := p.lean.half if i else p.lean.own
		RenderingServer.instance_geometry_set_material_override(r, (_mat_cut if v != Vector4.ZERO or e & Eaves.WALLED or to_cut(p.k, p.K.cut) else _mat).get_rid())
		RenderingServer.instance_geometry_set_shader_parameter(r, "lean", v)
		if p.K.fam == "R" and p.K.corner == 0:
			var box := p.K.cut.box() if p.K.cut != null else Eaves.NO_CUT
			if e & Eaves.WALLED: box.z = p.K.s[2].z + 0.01
			RenderingServer.instance_geometry_set_shader_parameter(r, "cutBox", box)
	for q: Array in p.lean.more:
		var r := _instance(q[0], q[2] != Vector4.ZERO or q[3] != Eaves.NO_CUT)
		if q[2] != Vector4.ZERO: RenderingServer.instance_geometry_set_shader_parameter(r, "lean", q[2])
		if q[3] != Eaves.NO_CUT: RenderingServer.instance_geometry_set_shader_parameter(r, "cutBox", q[3])
		if q.size() > 4 and q[4] != Eaves.WHOLE: RenderingServer.instance_geometry_set_shader_parameter(r, "cutTop", q[4])
		p.trim.append(r)
	_pose(p)

## A piece laid or gone: whose posts stand at the shared corners, and where two slopes meet at the top now.
static func _round(p: Piece) -> void:
	for q in Opening.touched(p):      # the windows and doors beside it are set in another wall now, before how anything ends is asked
		q.ends = _ends(q)
		_aside_anew(q)
		_round_there(q)
		_dress(q)
	_round_there(p)
	_doors_by(p)
	var R := near(p.x, p.z, 3.6)
	var L := near(p.x, p.z, 4.2).filter(func(q: Piece) -> bool: return q.K.fam == "W" and not _apart(p, q, 4.2))
	for q: Piece in L: if q.out: _dress(q)      # how a pushed wall is closed, before the eaves over it
	Eaves.at_once(true)
	for q in R: if Eaves.knows(q.K) and Eaves.sees(q, p): _eaves(q)
	if p.K.fam in ["R", "r", "H", "V", "W", "G"]: for q in near(p.x, p.z, Eaves.SEEKS + 1.0): if q.eaves and Eaves.turns(q): _eaves(q)
	Eaves.at_once(false)
	for q: Piece in L: _dress(q)
	_trims_by(p, R)
	if p.K.fam == "W": for s: float in [-1.0, 1.0]: for q in Dress.row(p, s): if not q in L: _dress(q)      # the posts of a long side
	Faces.refresh(p)      # last: it asks how far a wall stands out, and where its posts are

# ---- walls: what is round them, and how far they are pushed (dress.gd) ----

## A wall's kind for how far it is pushed, by what is round it now.
static func _aside(p: Piece) -> void:
	p.bay = Dress.bay(p, near(p.x, p.z, 3.6)) if p.out else null
	p.K = Dress.kind(p.K0, p.bay) if p.out else p.K0
	_fit_boxes(p)

## The same for one that stands: what stops him at it, what he stands on in it and what is drawn go with it.
static func _aside_anew(p: Piece) -> void:
	_unsolid(p)
	if p.K.deck: _out_of(_decks, p)
	_aside(p)
	if p.K.deck: _into(_decks, p)
	_solid(p)
	_ground_new = true
	_bare.append(p.at)
	var was := p.pop
	_undraw(p)
	_draw(p)
	p.pop = was

## Stones at its foot, posts, and what closes it where it is pushed: anew if anything beside it has changed.
static func _dress(p: Piece) -> void:
	var R := near(p.x, p.z, 3.6)
	if p.out and (p.bay == null or Dress.bay(p, R).key() != p.bay.key()): _aside_anew(p)
	if it == null or not p.rid.is_valid(): return
	var L := Dress.look(p, p.bay, R)
	var say := hash(L.more.map(func(q: Array) -> Array: return [q[0].get_instance_id(), q[1]]))
	if say == p.dressed and p.trim.size() == L.more.size(): return
	p.dressed = say
	p.lean = L
	for r in p.trim: RenderingServer.free_rid(r)
	p.trim = []
	for q: Array in L.more: p.trim.append(_instance(q[0]))
	_pose(p)

## The beam across the ends of an upper floor's joists where nothing else is.
static func _joists(p: Piece) -> void:
	if it == null or not p.rid.is_valid(): return
	var e := Dress.edges(p, near(p.x, p.z, 2.6))
	var F := p.rim
	if F: e |= (hash(F) & 0xffffff) << 2
	if e == maxi(p.dressed, 0) and (p.trim.size() > 0) == (e > 0): return
	p.dressed = e
	p.lean = Dress.trimmers(p, e, F)
	for r in p.trim: RenderingServer.free_rid(r)
	p.trim = []
	for q: Array in p.lean.more: p.trim.append(_instance(q[0]))
	_pose(p)

static func _trims_by(p: Piece, R: Array[Piece]) -> void:
	if not p.K.fam in ["F", "f", "W", "B", "S"]: return
	var top := p.y + (p.K0.s[2].y if p.K.fam == "W" else WALL if p.K.fam == "S" else 0.0)
	for q in R: if q.k in Dress.JOISTS and (not q.rests or q.k == "floorP") and absf(q.y - top) < 0.3 and not _apart(p, q, 2.6): _joists(q)
	if p.K.fam != "B": _by_stairs.append(p)

## What has been laid or taken since, and the floors that may have a stair's opening before them for it: asked a few each frame (Dress.wells), for a frame of planks comes as well two frames later, and a piece is laid at once.
static var _by_stairs: Array[Piece] = []
static var _openings := {}
const ASK := 400                  ## so many microseconds a frame

static func _see_openings(all := false) -> void:
	if _by_stairs.is_empty() and _openings.is_empty(): return
	var t := Time.get_ticks_usec()
	while not _by_stairs.is_empty():
		_who_sees(_by_stairs.pop_back())
		if not all and Time.get_ticks_usec() - t > ASK: return
	for q: Piece in _openings.keys():
		_openings.erase(q)
		if of(q) == q and q.rid.is_valid():
			var F := Dress.wells(q)
			if F != q.rim:
				q.rim = F
				_joists(q)
		if not all and Time.get_ticks_usec() - t > ASK: return

static func _who_sees(p: Piece) -> void:
	var top := p.y + (p.K0.s[2].y if p.K.fam == "W" else WALL if p.K.fam == "S" else 0.0)
	var L := near(p.x, p.z, 6.5)
	var S: Array[Piece] = []
	for q in L: if Treads.knows(q.k): S.append(q)
	var is_stair := Treads.knows(p.k)
	if is_stair: S.append(p)
	if S.is_empty(): return
	for q in L:
		if not q.k in Dress.JOISTS or q.rests and q.k != "floorP" or not (q.looks_out or is_stair or not _apart(p, q, 2.6)): continue
		if absf(q.y - top) < 0.3 or p.K.fam == "W" and absf(q.y - p.y) < 0.3: for s in S: if absf(s.y + WALL - q.y) < 0.15 and absf(s.x - q.x) + absf(s.z - q.z) < 9.0:
			_openings[q] = true
			break

## A gable gets the boards he wants for it: 1 carved, -1 plain, 0 what it has by itself. What it has by itself is not kept, so that it goes on by the house.
static func board(L: Array[Piece], to: int) -> void:
	version += 1
	for p in L: p.boards = 0
	Eaves.at_once(true)
	for p in L: if to and Eaves.carved(p, p.eaves) != (to > 0): p.boards = to
	Eaves.at_once(true)
	for p in L: _eaves(p)
	Eaves.at_once(false)

## One that stands is pushed a step along its own z (by: 1 or -1). Gives why not, or nothing.
static func push(one: Variant, by: int) -> String:
	var p := of(one)
	if p == null or not Dress.can(p.k): return Why.say("stays")
	var was := p.out
	p.out = clampi(p.out + by, -Dress.MOST, Dress.MOST)
	if p.out == was: return Why.say("no_farther")
	if Opening.knows(p.k): Opening.settle(p)
	var no := Dress.why(p, near(p.x, p.z, 3.6))
	if no != "":
		p.out = was
		if Opening.knows(p.k): Opening.settle(p)
		return no
	version += 1
	p.ends = _ends(p)
	_aside_anew(p)
	no = Faces.hinders(p)      # what hangs on it has no room as it stands now: back again
	if no != "":
		p.out = was
		if Opening.knows(p.k): Opening.settle(p)
		p.ends = _ends(p)
		_aside_anew(p)
		_dress(p)
		_pose(p)
		return no
	for q in near(p.x, p.z, 1.6):      # what hangs on it goes with it
		if not q.k in HUNG: continue
		var l := p.inv * q.at
		if absf(l.x) > 1.0 or l.y < 0.0 or l.y > 2.9 or absf(l.z - was * Dress.STEP) > 0.3: continue
		_drop(q)
		var w := q.at + p.X.basis.z * (p.out - was) * Dress.STEP
		var r := make(q.k, w.x, w.y, w.z, q.a)
		r.h = q.h
		_put(r)
	_round(p)
	_pose(p)
	return ""

## A roof laid over walls and posts that stand there already: they end under it, as they do when they are laid under one; and are as they were when it is taken again (Fit.beneath).
static func _go_under(p: Piece) -> void:
	if p.loose: return
	var roof := p.K.fam in ["R", "r", "H", "V"]
	if not roof and not p.K.fam in ["B", "F", "f", "G", "W", "P", "I"]: return
	var gone := of(p) == null
	for q in near(p.x, p.z, 3.2):
		if q == p or q.slot >= 0 or q.loose or q.k == "gate" or q.K.fam != "W" and q.K.fam != "P" and q.k != "rail": continue
		if roof: if gone and q.base == null or q.y + float(KIND[q.k].w[0][3]) < p.y + 0.05: continue
		if not roof and not Fit.on_top(q, p): continue      # a beam laid on its head: it bears that and is whole, at once and not when the next roof is laid near it (the smithy's ridge, 2026-12-31)
		var now := q.K0.cut if q.K0.cut != null else Fit.Cut.new()
		var was := q.base if q.base != null else now
		var c := Fit.beneath(q, was, near(q.x, q.z, 3.2))
		if c.same(now): continue
		q.base = null if c.same(was) else was
		_fit_anew(q, null if c.whole() else c)
		_round(q)      # and what lies on it or ends at it is asked again, however far from p that is

## A wall or a window laid into a gable that fills the half of a hall: the gable ends beside it, and fills the place again when it is taken.
static func _give_way(p: Piece) -> void:
	if p.K.fam != "W" or p.loose: return
	var gone := of(p) == null
	for q in near(p.x, p.z, 4.4):
		if q.K.fam != "G" or q.loose or (q.base == null if gone else q.K0.cut == null) or absf(sin(q.a - p.a)) > 0.05 or absf((q.inv * p.at).z) > 0.12: continue
		var c := Fit.at(KIND[q.k], q.at, q.a, near(q.x, q.z, 4.4))
		if c == Fit.NO: continue
		var now := q.K0.cut if q.K0.cut != null else Fit.Cut.new()
		var then := c if c != null else Fit.Cut.new()
		if then.same(now): continue
		if q.base == null: q.base = now
		elif q.base.same(then): q.base = null
		_fit_anew(q, c)

## One that stands, with another room for it: its corners, its body, what holds on to it and what is drawn are anew.
static func _fit_anew(q: Piece, c: Fit.Cut) -> void:
	Snap.remove(q)
	_unsolid(q)
	if q.K.deck: _deck_out(q)
	for o in q.t: o.t.erase(q)
	q.t = []
	q.K0 = Fit.kind(q.k, c) if c != null else KIND[q.k]
	if Opening.knows(q.k): Opening.settle(q)      # set in its wall as before
	_aside(q)
	if q.K.deck: _deck_in(q)
	Snap.add(q)
	_solid(q)
	for o in near(q.x, q.z, q.K.r + 3.2):
		if o != q and _hangs(o) and touches(q, o):
			q.t.append(o)
			o.t.append(q)
	if not q.rid.is_valid(): return
	var was := q.pop
	q.dressed = 0
	q.lie = PackedFloat32Array()      # a round post is as long as it is now
	q.ends = _ends(q)
	_undraw(q)
	_draw(q)
	q.pop = was

## A stair, when a floor has been laid or taken where its foot is: how far down it goes now, what it touches and what holds it.
static func _foot_anew(q: Piece) -> void:
	if absf(Treads.foot(q) - q.foot) < 0.01: return
	Snap.remove(q)
	_unsolid(q)
	_deck_out(q)
	for o in q.t: o.t.erase(q)
	q.t = []
	Treads.settle(q)
	_deck_in(q)
	Snap.add(q)
	_solid(q)
	for o in near(q.x, q.z, q.K.r + 3.2):
		if o != q and _hangs(o) and touches(q, o):
			q.t.append(o)
			o.t.append(q)
	q.rests = rests_on_ground(q)
	q.h = maxf(1.0, hold(q))
	q.d.h = q.h
	if not q.rid.is_valid(): return
	q.mesh = mesh_of(q)
	RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())

static func _round_there(p: Piece) -> void:
	if p.K.deck and p.K.fam in ["F", "f"]:
		for q in near(p.x, p.z, 4.5): if Treads.knows(q.k) and q != p and of(q) != null: _foot_anew(q)
	if p.k == "floorP" or p.K.fam == "W" or p.K.fam == "P" or p.K.fam == "B":
		for q in near(p.x, p.z, 3.2):
			if q.k != "floorP" or q == p: continue
			var was := q.deep.duplicate()
			_down_to_earth(q)
			if was == q.deep: continue
			_unsolid(q)
			_solid(q)
			_shown_so(q)
	elif p.K.fam in ["R", "r", "H", "V", "I"]:
		for q in near(p.x, p.z, 3.2):
			if q.K.fam in ["R", "r"]: _close(q)
			elif q.K.fam == "H" and Eaves.under_ridge(q) != (q.bends > 0) and q.rid.is_valid():
				q.bends = 1 - q.bends
				q.mesh = mesh_of(q)
				RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())
	if p.K.thing == "" and not p.k in Joinery.OPEN:      # its post serves the wall beside it, or that one needs its own again; and how high and how deep a round one goes
		var wide := p.k == "gate" or p.k == "found"
		for q in near(p.x, p.z, 3.4 if wide or p.K.fam == "W" or p.K.fam == "E" else 2.4):
			if q == p or q.K.fam != "W" and q.K.fam != "E" and (q.k != "found" or p.k != "found" and p.K.fam != "W" and p.K.fam != "E") or not q.rid.is_valid() or _apart(p, q, 3.4 if wide or q.k == "gate" or q.k == "found" else 2.4): continue
			var e := _ends(q)
			if e == q.ends: continue
			q.ends = e
			q.mesh = mesh_of(q)
			RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())
	if p.K.thing == "":
		for q in near(p.x, p.z, 3.4):
			if q == p or _apart(p, q, 3.4): continue
			if Timbers.knows(q.k): _lie_anew(q)
			elif q.K.fam == "U" and (p.K.fam in ["U", "F", "f", "S"] or q.k == "skirtS" and Masonry.is_(p) or p.K.fam in ["W", "P"] and Skirts.at_foot(q.k, q.v)): _hang_anew(q)

## A round timber, when something beside it has been laid or taken: how it ends and how long it is now.
static func _lie_anew(q: Piece) -> void:
	if not q.rid.is_valid(): return
	var l := Timbers.lie(q)
	if l == q.lie: return
	q.lie = l
	q.mesh = mesh_of(q)
	RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())

## How a piece ends on its left and its right, by what stands there.
static func _ends(p: Piece) -> Vector2i: return Skirts.meets(p, near(p.x, p.z, 2.4)) if p.K.fam == "U" else Masonry.meets(p, near(p.x, p.z, 3.4)) if Masonry.is_(p) else Footing.meets(p, near(p.x, p.z, 3.4)) if p.k == "found" else Joinery.meets(p, near(p.x, p.z, 2.4))

## A panel, when another, a stair or a floor beside it or under it has been laid or taken, or the wall it stands before has been pushed: how deep it goes, how it ends, where he comes up over it.
static func _hang_anew(q: Piece) -> void:
	var was := q.deep.duplicate()
	Skirts.settle(q)
	var l := Skirts.walls(q)
	if l.size() != q.walls.size() or was != q.deep:
		_unsolid(q)
		_solid(q)
	var e := _ends(q)
	if not q.rid.is_valid() or e == q.ends and was == q.deep: return
	q.ends = e
	q.mesh = mesh_of(q)
	RenderingServer.instance_set_base(q.rid, q.mesh.get_rid())

## Where two slopes meet at the top the thatch closes over them by itself, unless he has laid a ridge there.
static func _close(p: Piece) -> void:
	if it == null or not p.rid.is_valid(): return
	var K := p.K
	var top := p.X * (Fit.crest(K).origin)
	if Askew.pointed(K): return
	var R := near(top.x, top.z, 3.2)
	var on := (K.corner == 3 or K.corner == 0 and Eaves.closes(p, top, R)) and not Eaves.ridged(p, top, R)
	var bends := Eaves.bends(p, R) if on and K.corner == 0 else 0
	if on == p.crest.is_valid() and bends == p.bends: return
	p.bends = bends
	if p.crest.is_valid(): RenderingServer.free_rid(p.crest)
	p.crest = RID()
	if on:
		p.crest = _instance(Fit.crest_shape(K, p.id, Looks.turf(p.k, p.v), bends))
		_pose(p)

## A piece just laid springs into its place and is brighter while it does.
static func _pose(p: Piece) -> void:
	if not p.rid.is_valid(): return
	var u := 1.0 if p.pop < 0.0 else p.pop / POP
	var s := 1.0 if u >= 1.0 else 1.0 - 0.16 * exp(-4.2 * u) * cos(u * 8.5)
	var t := (1.0 if p.k == "found" or Masonry.is_(p) or Opening.like(p) in Joinery.LOGS else p.tone) * (1.0 + 0.55 * (1.0 - u) * (1.0 - u))
	var tint := Vector4(t, t * 0.995, t * 0.985, 1.0)
	var X := Transform3D(p.X.basis * Basis.from_scale(Vector3(s, 1.0 + (s - 1.0) * 1.5, s)), p.at)
	RenderingServer.instance_set_transform(p.rid, X * Fit.stretch(p.K) if p.out == 0 else X.translated_local(Vector3(0, 0, Dress.out(p))))
	RenderingServer.instance_geometry_set_shader_parameter(p.rid, "tint", tint)
	for i in p.more.size():
		RenderingServer.instance_set_transform(p.more[i], X * Fit.other_half(p.K) if p.K.corner == 3 else X.translated(Vector3(0, -1.0 - i, 0)))
		RenderingServer.instance_geometry_set_shader_parameter(p.more[i], "tint", tint)
	if p.crest.is_valid():
		RenderingServer.instance_set_transform(p.crest, X * Fit.crest(p.K))
		RenderingServer.instance_geometry_set_shader_parameter(p.crest, "tint", tint)
	for i in p.trim.size():
		RenderingServer.instance_set_transform(p.trim[i], X * (p.lean.more[i][1] as Transform3D))
		RenderingServer.instance_geometry_set_shader_parameter(p.trim[i], "tint", tint)
	if p.leaf_rid.is_valid():
		RenderingServer.instance_set_transform(p.leaf_rid, _leaf_at(p) * Transform3D(Basis.from_scale(Vector3(s, s, s)), Vector3.ZERO))
		RenderingServer.instance_geometry_set_shader_parameter(p.leaf_rid, "tint", tint)
	if p.leaf_two.is_valid():
		RenderingServer.instance_set_transform(p.leaf_two, _leaf_at(p, true) * Transform3D(Basis.from_scale(Vector3(s, s, s)), Vector3.ZERO))
		RenderingServer.instance_geometry_set_shader_parameter(p.leaf_two, "tint", tint)

# ---------------------------------------------------------------- where he looks (snap.gd)

static func look(o: Vector3, d: Vector3, him: Vector3, reach := 8.0, truly := false) -> Snap.Sight:
	return Snap.look(o, d, him, reach, truly)

static func aim(k: String, at: Snap.Sight, o: Vector3, d: Vector3, him: Vector3, a: Variant = null, free := false, was: Snap.Ghost = null, row: Piece = null) -> Snap.Ghost:
	return Snap.aim(k, at, o, d, him, a, free, was, row)

static func show_ghost(g: Snap.Ghost, state := "good", at: Snap.Sight = null) -> void:
	if it: it.ghost.show_at(g, state, at)

## What he would take down, and what would fall with it (Builder.wreck); null: nothing.
static func show_gone(p: Piece, with: Array[Piece] = []) -> void:
	if it: it.ghost.show_gone(p, with)

## The ghost shakes its head: it will not go there.
static func refuse() -> void:
	if it: it.ghost.shake()

## What is in the way of what he would do is lit for a moment (why.gd).
static func show_way(who: Array) -> void:
	if it: it.ghost.told(who)

# ---------------------------------------------------------------- begun, and each frame

var ghost: Ghosts

static func start(main: Node3D = null) -> void:
	if KIND.is_empty(): _read_kinds()
	TheirGround.start()
	Perch.start()
	Hearths.start()
	Forge.start()
	Trodden.start()
	version += 1
	parts = []
	pieces = []
	_by_id = {}
	_cells = {}
	_decks = {}
	_pops = []
	_swings = []
	_falls = []
	_by_stairs = []
	_openings = {}
	_burning = []
	_cover_next = false
	_bare = []
	slabs = Data.home().slabs.filter(func(q): return q.has("rung"))
	Snap.clear()
	_make_frame()
	for f in frame: Snap.add_slot(f)
	if main == null: return
	it = Build.new()
	main.add_child(it)
	var things: Variant = main.get("things")
	_mat = things.mats.thing if things != null and things.get("mats") is Dictionary and things.mats.has("thing") else Data.shader("thing", "", ["FADE", "GRAIN .25", "INK 1."])
	_mat_cut = Data.shader("thing", "cull_disabled", ["CUT", "FADE", "GRAIN .25", "INK 1."])
	it.ghost = Ghosts.new()
	it.add_child(it.ghost)
	_warm = Decor.names()      # the last to be read: the pieces of a house come first
	_coming = ""
	_come = null
	for k in LIST:
		if not OURS.has(k) and not Timbers.knows(k) and not Decor.knows(k) and not k in Joinery.STONES: for v in KIND[k].some: _warm.append("joined.%s.%d" % [k, v] if Joinery.knows(k) else shape_name(k, v))
	_warm.append("piece.leaf.0")
	for i in 3: _warm.append_array(["roundA%d" % i, "roundB%d" % i])
	_warm.append_array(Skirts.names())
	_warm.append_array(Dress.NAMES)
	_warm.append_array(Hearths.NAMES)

func _exit_tree() -> void:
	TheirGround.start()
	for p in parts: _undraw(p)
	for f in _falls:
		if f.has("rid"): RenderingServer.free_rid(f.rid)
	_falls = []
	if it == self: it = null

## The grass off what lies on the ground now, though no piece was laid (a wall of Arnor's mended).
static func touch_ground() -> void:
	_ground_new = true

## No grass under what he has laid, and grass again where it is gone: only the ground round what has changed is looked at (Land.trim does it for the whole island: a third of
## a second among six hundred pieces).
static var _bare: Array[Vector3] = []
static func _trim() -> void:
	var some := {}
	for at in _bare:
		var l: Variant = Land.land_at(at.x, at.z)
		if l == null: continue
		some[l] = true
		for j in range(maxi(0, floori((at.z - 1.7 - l.z0) * l.res)), mini(l.ah, ceili((at.z + 1.7 - l.z0) * l.res))):
			for i in range(maxi(0, floori((at.x - 1.7 - l.x0) * l.res)), mini(l.aw, ceili((at.x + 1.7 - l.x0) * l.res))):
				var k: int = (j * l.aw + i) * 4 + 1
				if covers((i + 0.5) / l.res + l.x0, (j + 0.5) / l.res + l.z0):
					l.shade[k] = 255
					l.bare[k] = true
				elif l.bare.has(k):
					l.shade[k] = Trodden.short(l, k)
					l.bare.erase(k)
	_bare = []
	for l in some: l.at.update(Image.create_from_data(l.aw, l.ah, false, Image.FORMAT_RGBA8, l.shade))

static func tick(dt: float, _x := 0.0, _y := 0.0, _z := 0.0) -> void:
	# what follows when the ground is laid with something, a piece of it each frame
	if _cover_next:
		_cover_next = false
		if Things.it: Things.cover(pieces)
	elif _ground_new:
		_ground_new = false
		_cover_next = true
		_trim()
	elif _bare: _trim()      # a heap or a body laid down or taken up
	for i in range(_pops.size() - 1, -1, -1):
		var p := _pops[i]
		p.pop += dt
		if p.pop >= POP:
			p.pop = -1.0
			_pops.remove_at(i)
		_pose(p)
	for i in range(_swings.size() - 1, -1, -1):
		var p := _swings[i]
		p.swung = move_toward(lerpf(p.swung, p.open, 1.0 - exp(-7.0 * dt)), p.open, dt * 0.25)
		if is_equal_approx(p.swung, p.open): _swings.remove_at(i)
		_pose(p)
	for i in range(_falls.size() - 1, -1, -1):
		if _fall(_falls[i], dt): _falls.remove_at(i)
	_rocks_in -= dt
	if _rocks_in < 0.0:
		_rocks_in = 1.0
		_ask_rocks()
	if it: it.ghost.tick(dt)
	Perch.tick(dt)
	_see_openings()      # the frame round a stair's opening,
	Hearths.tick(dt)      # what a fire brings with it,
	Forge.tick(dt)
	Trodden.tick(dt)      # and the ground round the house
	if not _warm.is_empty(): warm()

## A rock he built on has been broken: what stood on nothing else comes down.
static func _ask_rocks() -> void:
	var free: Array[Piece] = []
	for i in range(_rocks.size() - 1, -1, -1):
		var p := _rocks[i]
		if of(p) == null: _rocks.remove_at(i)
		elif not Bed.stands(p.rock[0], p.rock[1]):
			_rocks.remove_at(i)
			p.rests = rests_on_ground(p)
			if not p.rests: free.append(p)
	if free.is_empty(): return
	var things := free.filter(func(p: Piece) -> bool: return p.K.thing != "")
	_let_go(free.filter(_hangs))
	for p: Piece in things: if of(p) != null: _things_near(p.at)

## The shapes are read beside the game once he may build, one after another, so that the first of a kind costs him nothing (4 to 16 ms each if read when it is wanted).
static var _coming := ""
static var _come: Resource = null
static func warm() -> void:
	if _coming == "":
		if Builder.may("wall"):
			_coming = _warm.back()
			ResourceLoader.load_threaded_request("res://shapes/%s.0.res" % _coming)
		return
	if _come == null:
		var f := "res://shapes/%s.0.res" % _coming
		if ResourceLoader.load_threaded_get_status(f) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		_come = ResourceLoader.load_threaded_get(f)
	if _come != null and not Shades.beside(_coming): return
	_come = null
	if _coming.begins_with("piece.found."): Footing._cobbles(_coming.right(1).to_int())      # or the first one laid would take that long
	_warm.pop_back()
	_coming = ""

## It tips the way it leans, turns as it drops, strikes the ground, hops and lies; then it breaks. True when it is over.
static func _fall(f: Dictionary, dt: float) -> bool:
	var p: Piece = f.p
	if it == null: return true
	if not f.has("rid"):
		f.rid = _instance(p.mesh if p.mesh else shape_of(p.k, p.v), to_cut(p.k, p.K.cut) or p.k == "floorP")
		RenderingServer.instance_set_transform(f.rid, p.X)
		if to_cut(p.k, p.K.cut): _cut_so(f.rid, p.K.cut, laid_out(p.k, p.K.cut), p.k)
		var q := p.id * 2.4
		f.w = Vector3(sin(q) * 1.5, sin(q * 1.7) * 0.5, cos(q) * 1.5)
		f.v = Vector3(sin(q * 3.1) * 0.7, 0, cos(q * 3.1) * 0.7)
		f.X = Transform3D(p.X.basis, p.X * p.K.box_inv[0].affine_inverse().origin)   # it turns about its middle
		f.off = p.X.basis.inverse() * (p.at - f.X.origin)
	f.t += dt
	if f.t < 0.0: return false
	f.v.y -= 9.8 * dt
	var X: Transform3D = f.X
	X.origin += f.v * dt
	var w: Vector3 = f.w
	if w.length() > 0.001: X.basis = (Basis(w.normalized(), w.length() * dt) * X.basis).orthonormalized()
	# the lowest of its corners is what strikes
	var half := p.K.box_half[0]
	var reach := absf(X.basis.x.y) * half.x + absf(X.basis.y.y) * half.y + absf(X.basis.z.y) * half.z
	var g := maxf(Land.height(X.origin.x, X.origin.z), deck(X.origin.x, X.origin.z, X.origin.y + 0.3))
	if X.origin.y - reach < g:
		X.origin.y = g + reach
		var hard: float = -f.v.y
		if hard > 1.0:
			p.at = X.origin - Vector3(0, reach, 0)
			Builder.fell(p, hard, f.struck == 0, false)
			f.struck += 1
			f.v.y = hard * 0.24
			# it lies down flat rather than on its edge
			var axis := X.basis.z if half.z < half.y and half.z < half.x else X.basis.y
			f.w = axis.cross(Vector3.UP * signf(axis.y if absf(axis.y) > 0.01 else 1.0)) * minf(5.0, hard * 0.8)
		else: f.v.y = 0.0
		var k := exp(-8.0 * dt)
		f.v = Vector3(f.v.x * k, f.v.y, f.v.z * k)
		f.w *= exp(-3.0 * dt)
	if f.struck: f.hit += dt
	f.X = X
	RenderingServer.instance_set_transform(f.rid, Transform3D(X.basis, X * f.off))
	if f.hit > 0.75 or f.t > 6.0:
		p.at = X.origin
		Builder.fell(p, 0.0, false, true)
		RenderingServer.free_rid(f.rid)
		return true
	return false
