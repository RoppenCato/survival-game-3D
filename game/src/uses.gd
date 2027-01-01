class_name Uses
extends RefCounted
## How things are used (Robin, 2026-12-31: "Its great if the same system can then also be used for your own village"; how is mine). The thing knows it, not the person: whatever stands in a village by rule, or is set down
## at his own home, is in use at once by whoever lives there. Plain data by the thing's name; who comes, when and why is src/acts.gd's, and src/offers.gd lays out a ground by both.
##
## A thing has one row or several, each something it is good for:
##   is     what it offers, the word an errand asks for (`to` in src/acts.gd): "water", "pile", "fire", "seat" ...
##   at     [[x, z, turned], ...]: where one stands or sits, in the thing's own measures (its front is +z), and which way one looks in degrees (180: back at a thing one stands before)
##   do     what one does there, by the name src/doings_of.gd or Ways.DO knows it by; an errand may ask for something else
##   tool   what is held at it, where the doing brings none of its own
##   sit    one sits there: high, how high the seat is
##   up     how much higher or lower than DoingsOf.PLACE says the hands find it (`bot=uses_look` shows them at it)
##   own    it has of its own what the doing would bring: a hearth with bellows by it
##   most   how many at once at the whole thing (one, if it does not say)
##   out    only where it stands under the open sky
##   full   it can be full or empty: a line with washing on it (Errand.Thing.full)

const OF := {
	# water, fire, food
	"well": [{"is": "water", "at": [[0.0, 1.1, 180], [1.1, 0.0, -90], [0.0, -1.1, 0], [0.88, 0.88, -135], [0.88, -0.88, -45], [-0.88, 0.88, 135], [-0.88, -0.88, 45]], "do": "haul", "most": 2}, {"is": "well", "at": [[0.0, 1.1, 180], [0.0, -1.1, 0]], "do": "draw"}],
	"city_well_1": [{"is": "water", "at": [[0.0, 1.55, 180], [0.0, -1.55, 0]], "do": "haul", "most": 2}],
	"trough": [{"is": "pour", "at": [[0.0, 0.75, 180], [0.0, -0.75, 0]], "do": "pour"}, {"is": "tub", "at": [[0.0, 1.0, 180], [0.0, -1.0, 0]], "do": "wash"}],
	"city_trough_1": [{"is": "pour", "at": [[0.0, 0.92, 180], [0.0, -0.92, 0]], "do": "pour", "up": 0.2}, {"is": "tub", "at": [[0.0, 1.4, 180], [0.0, -1.4, 0]], "do": "wash"}],
	"brineTub": [{"is": "pour", "at": [[-0.2, 0.92, 180], [-0.92, 0.0, 90]], "do": "pour", "up": 0.35}],
	"city_tub_1": [{"is": "pour", "at": [[0.0, 1.17, 180], [1.17, 0.0, -90]], "do": "pour", "up": 0.25}],
	"city_butt_1": [{"is": "pour", "at": [[0.0, 1.35, 180]], "do": "pour", "up": 0.4}],
	"cauldron": [{"is": "pot", "at": [[0.0, 0.82, 180], [0.82, 0.0, -90], [-0.82, 0.0, 90], [0.0, -0.82, 0]], "do": "stir", "most": 1, "up": 0.14}],
	"hearth_base": [{"is": "pot", "at": [[0.0, 0.80, 180], [0.0, -0.80, 0]], "do": "stir", "most": 1, "up": 0.02}, {"is": "fire", "at": [[0.35, 0.98, 180], [-0.35, -0.98, 0], [1.2, 0.0, -90], [-1.2, 0.0, 90]], "do": "feed_fire", "most": 1}],
	"campfire_base": [{"is": "fire", "at": [[0.0, 0.98, 180], [0.98, 0.0, -90], [-0.98, 0.0, 90], [0.0, -0.98, 0]], "do": "feed_fire", "most": 1}],
	"cold_kettle": [{"is": "great_pot", "at": [[0.0, 0.98, 180], [0.98, 0.0, -90], [-0.98, 0.0, 90]], "do": "stir", "most": 2, "up": 0.40}, {"is": "bowls", "at": [[1.35, 1.35, -135], [-1.5, 1.2, 129], [1.8, -0.9, -63], [-1.8, -0.8, 66], [0.3, -1.9, -9]], "do": "eat_stand", "most": 5}],
	"foodTable": [{"is": "board", "at": [[-0.5, 0.75, 180], [0.5, -0.75, 0]], "do": "cut"}],
	"butcherTable": [{"is": "board", "at": [[0.0, 0.8, 180], [0.0, -0.8, 0]], "do": "cut"}],
	"elmTable": [{"is": "dough", "at": [[-0.45, 0.70, 180], [0.45, -0.70, 0]], "do": "knead", "up": -0.03}],
	"city_oven_1": [{"is": "oven", "at": [[0.0, 1.55, 180]], "do": "take_up"}],
	"quern": [{"is": "quern", "at": [[0.70, 0.0, -90]], "do": "grind"}],
	# wood
	"choppingBlock": [{"is": "block", "at": [[0.0, 1.05, 180], [1.05, 0.0, -90], [-1.05, 0.0, 90], [0.0, -1.05, 0]], "do": "split", "tool": "stoneAxe"}],
	"woodpile": [{"is": "pile", "at": [[-0.3, 0.8, 180], [0.3, 0.8, 180]], "do": "stack", "up": 0.22}],
	"woodshed": [{"is": "pile", "at": [[-0.7, 1.08, 180], [-0.1, 1.08, 180]], "do": "stack", "up": 0.5}],
	"city_woodStack_1": [{"is": "pile", "at": [[-0.5, 0.78, 180], [0.5, 0.78, 180]], "do": "stack", "up": 0.45}],
	"decoStack0": [{"is": "pile", "at": [[0.0, 0.88, 180]], "do": "stack", "up": 0.55}],
	"decoStack1": [{"is": "pile", "at": [[0.0, 0.88, 180]], "do": "stack", "up": 0.15}],
	# fish and nets
	"fishRack": [{"is": "rack", "at": [[-0.8, 1.02, 180], [0.8, 1.02, 180], [0.0, -1.02, 0]], "do": "hang_fish", "most": 2, "up": -0.5}],
	"dryingRack": [{"is": "rack", "at": [[0.0, 0.42, 180], [0.0, -0.42, 0]], "do": "hang_fish", "up": -0.12}],
	"netRack": [{"is": "net", "at": [[-0.45, 0.62, 180], [0.3, -0.58, 0]], "do": "mend", "most": 2}],
	"beachedBoat": [{"is": "hull", "at": [[1.12, -0.55, -90], [-1.12, 0.45, 90], [-1.12, -0.65, 90]], "do": "tar"}],
	# hens and flowers
	"city_henhouse_1": [{"is": "eggs", "at": [[0.0, 1.74, 180]], "do": "pick_bend"}],
	"flowerBed_1": [{"is": "flowers", "at": [[-0.5, 1.10, 180], [0.5, -1.10, 0]], "do": "pick"}],
	"flowerBed_2": [{"is": "flowers", "at": [[0.0, 1.30, 180], [1.40, 0.0, -90]], "do": "pick"}],
	# cloth
	"city_vats_1": [{"is": "vat", "at": [[0.25, 0.80, 180], [-1.05, 0.92, 180]], "do": "vat"}],
	"washLine_1": [{"is": "line", "at": [[-1.0, 0.37, 180], [0.9, 0.37, 180], [0.0, -0.37, 0]], "do": "hang", "full": true, "up": 0.07}],
	"washLine_2": [{"is": "line", "at": [[-1.0, 0.37, 180], [0.9, 0.37, 180], [0.0, -0.37, 0]], "do": "hang", "full": true, "up": 0.07}],
	"loom": [{"is": "loom", "at": [[0.0, 0.54, 180]], "do": "weave"}],
	# iron
	"forge": [{"is": "bellows", "at": [[1.45, 0.75, 180]], "do": "bellows", "own": true}, {"is": "anvil", "at": [[-1.2, 1.03, 180], [-1.95, 0.35, 90], [-1.75, 0.95, 135], [-1.2, -0.45, 0]], "do": "forge_iron"}, {"is": "quench", "at": [[0.75, 1.15, 180]], "do": "quench"}],
	"anvil": [{"is": "anvil", "at": [[0.0, 0.62, 180], [0.0, -0.62, 0], [0.62, 0.0, -90], [-0.62, 0.0, 90]], "do": "forge_iron"}],
	"grindstone": [{"is": "stone", "at": [[0.72, 0.0, -90], [-0.72, 0.0, 90], [0.0, 0.78, 180]], "do": "hone"}],
	"workbench": [{"is": "bench", "at": [[0.0, 0.75, 180], [0.0, -0.75, 0]], "do": "knock", "tool": "mallet"}],
	# hay
	"haystack_1": [{"is": "hay", "at": [[0.0, 1.78, 180], [1.78, 0.0, -90], [-1.78, 0.0, 90], [0.0, -1.78, 0]], "do": "fork", "most": 2}],
	"hayRack": [{"is": "hay", "at": [[-1.2, 1.35, 180], [1.2, 1.35, 180], [0.0, -1.35, 0]], "do": "fork", "most": 2}],
	"hayHeap": [{"is": "hay", "at": [[0.0, 1.28, 180], [1.5, 0.0, -90], [0.0, -1.28, 0]], "do": "fork"}],
	# the plots by the houses
	"kitchenPlot": [{"is": "bed", "at": [[1.32, 0.4, -90], [-1.32, -0.4, 90], [0.0, 1.87, 180], [0.0, -1.87, 0]], "do": "weed"}],
	"city_plot_1": [{"is": "bed", "at": [[1.5, 0.4, -90], [-1.5, -0.4, 90], [0.0, 2.1, 180], [0.0, -2.1, 0]], "do": "weed"}],
	"city_plot_2": [{"is": "bed", "at": [[1.5, 0.4, -90], [-1.5, -0.4, 90], [0.0, 2.1, 180], [0.0, -2.1, 0]], "do": "weed"}],
	"city_plot_3": [{"is": "bed", "at": [[1.5, 0.4, -90], [-1.5, -0.4, 90], [0.0, 2.1, 180], [0.0, -2.1, 0]], "do": "weed"}],
	"decoHerbs": [{"is": "bed", "at": [[0.0, 0.95, 180], [0.0, -0.95, 0]], "do": "weed"}],
	"decoKale": [{"is": "bed", "at": [[0.0, 0.95, 180], [0.0, -0.95, 0]], "do": "weed"}],
	# where one sits
	"bench": [{"is": "seat", "at": [[-0.36, 0.04, 0], [0.36, 0.04, 0]], "sit": true, "most": 2, "high": 0.458, "out": true}],
	"decoBench0": [{"is": "seat", "at": [[-0.45, 0.08, 0], [0.45, 0.08, 0]], "sit": true, "most": 2, "high": 0.44, "out": true}],
	"decoBench1": [{"is": "seat", "at": [[-0.45, 0.08, 0], [0.45, 0.08, 0]], "sit": true, "most": 2, "high": 0.44, "out": true}],
	"cold_bench": [{"is": "seat", "at": [[-0.5, 0.05, 0], [0.5, 0.05, 0]], "sit": true, "most": 2, "high": 0.46, "out": true}],
	"city_benchStone_1": [{"is": "seat", "at": [[-0.45, 0.05, 0], [0.45, 0.05, 0]], "sit": true, "most": 2, "high": 0.49, "out": true}],
	"logSeat": [{"is": "seat", "at": [[-0.28, 0.02, 0], [0.28, 0.02, 0]], "sit": true, "most": 2, "high": 0.33, "out": true}],
	"treeBench_1": [{"is": "seat", "at": [[0.0, 1.16, 0], [-1.16, 0.0, -90], [-0.82, 0.82, -45], [0.82, 0.82, 45]], "sit": true, "most": 3, "high": 0.477, "out": true}],
	# the jarl's men: a man of straw they strike at
	"practice": [{"is": "practice", "at": [[0.0, 1.0, 180], [1.0, 0.0, -90], [-1.0, 0.0, 90], [0.0, -1.0, 0]], "do": "duel", "tool": "woodSword", "most": 2}],
	# trade
	"stall_1": [{"is": "wares", "at": [[-0.55, 1.02, 180], [0.55, 1.02, 180]], "do": "look_wares", "most": 2}, {"is": "deal", "at": [[1.85, 0.53, 180], [1.85, -0.52, 0], [-1.85, 0.53, 180], [-1.85, -0.52, 0]], "do": "bargain", "most": 5}, {"is": "behind", "at": [[0.0, -0.84, 0]], "do": "show_wares"}],
	"stall_2": [{"is": "wares", "at": [[-0.55, 1.02, 180], [0.55, 1.02, 180]], "do": "look_wares", "most": 2}, {"is": "deal", "at": [[1.85, 0.53, 180], [1.85, -0.52, 0], [-1.85, 0.53, 180], [-1.85, -0.52, 0]], "do": "bargain", "most": 5}, {"is": "behind", "at": [[0.0, -0.84, 0]], "do": "show_wares"}],
}

## Shapes used as another is.
const LIKE := {"city_stall_1": "stall_1", "city_stall_2": "stall_1", "city_stall_3": "stall_1", "city_stall_4": "stall_1", "city_stall_5": "stall_1", "city_stall_6": "stall_1", "city_stall_7": "stall_1", "city_stall_8": "stall_1",
	"bBench": "workbench", "bButch": "butcherTable", "bLoom": "loom", "elmBench": "workbench", "wash": "washLine_1", "dryF": "dryingRack"}

## His own building pieces (Build.KIND), by the kind: the same rows as the villages' things. A ground of his own gives its pieces by these (offers.gd, `lay`).
const PIECE := {"grindS": "grindstone", "bench": "workbench", "elmBench": "workbench", "butch": "butcherTable", "loom": "loom", "anvil": "anvil", "benchW": "decoBench0", "benchB": "decoBench1", "stackA": "decoStack0", "stackB": "decoStack1",
	"herbs": "decoHerbs", "kale": "decoKale", "plot": "kitchenPlot", "wash": "washLine_1", "dryF": "dryingRack", "seat": "logSeat"}

static func of(n: String) -> Array: return OF.get(LIKE.get(n, n), [])
static func has(n: String) -> bool: return OF.has(LIKE.get(n, n))

## The houses whose things are anybody's. What stands in any other is used by those who live there.
const SHARED := ["store", "smithy", "byre", "boathouse", "lean", "stable", "shed", "barracks", "warehouse", "inn", "shop", "church", "chapel", "hall"]
