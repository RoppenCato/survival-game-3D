class_name Acts
extends RefCounted
## What people are about (Robin, 2026-12-31: "good idle activities for village/city people ... That they walk around the village and do things"; which, and all numbers, are mine, after docs/reference-life.md). Plain data:
## a new errand is a new row, never new code. An errand is a small story in steps, each at a place one can see, with something in the hands; src/errand.gd runs it, src/uses.gd says what is done at which thing.
##
## A row:
##   who    who does it: callings, groups (OF), "man", "woman", "old", "child", "all"; not: who never does
##   own    whose work it is before others': three times as often
##   w      how often by day, against the others (1 is usual); eve: how often of an evening; wet: how often in the rain; 0 (never) if it does not say
##   h      the hours it may begin, by each one's own clock; best: the hours it mostly does, three times as often
##   fair   how often in the market's hours, where there is a market (Errand.fair); with it the row is only that hour's when w is 0
##   when   the seasons, if not all
##   again  hours before the same one does it again (3); day: how often a day at the most
##   with   so many may be at it at once in one view, together; else one within ALIKE metres. Whoever sees others at it comes rather
##   rain   the steps that take the place of the rest when it begins to rain while he carries something
##   twice  he may do it twice running
##   key    the situation, for what is said meanwhile (game/text/life.json), if not the row's own name
##   steps  one after another:
##     to     what he goes to (`is` in uses.gd, or a kind of ground: offers.gd); "one": somebody who has time for a word
##     do     what he does there, if not what the thing says; tool, hold: what he has in his hand there, and on the way there as well
##     t      seconds there, from and to
##     load   what he carries on the way there; gait: how fast he goes, against his own pace
##     or     else to this (or these, in their order), where there is none of the other
##     by     near what it is looked for: "home", or "last" (the step before; the first step from where he stands), as it is if it does not say; r: no further off than that (70)
##     own    in or by his own house; other: another thing than the steps before; same_as: the very place of that step (0 is the first); open: under the sky; roof: under a roof
##     unless  only if that step was left out; least: no nearer than that
##     later  the place is somebody's still, who gives it up when he comes (a stall taken over)
##     maybe  left out where there is none; full: only where the thing is full (a line with washing), or, false, empty
##     leave  what it leaves behind when it is done (src/traces.gd); begins: the same as he begins
##     asks   whoever is at one of these places close by comes to the other end of it too (the keeper of a stall, to shake hands); left out when nobody is there
##     two    [a, b]: two do it over one thing, the first who comes a and the other b (a game on a board). Who is there first waits and calls somebody over (Errand._halves); `do` is what he does till then (nothing that is done once: the step would last no longer)
##     (of the row) needs    [doings]: it can only begin near somebody who does one of these, and ends with him (one listens where a tale is told); hearers n: only near so many who sit together (Errand._them)
##     wakes  with "to": "one": he goes to somebody who dozes, close up to him; what follows with same_as is said to one who is awake
##     talk   false: nobody stops him for a word there
##     run    he runs there
##   game   two of an age play: so many turns of a way both run, one after the other (Errand._game); it has no steps of its own
##   Of children (Folk makes them): "child", and "small" (five to seven) or "big" (eight to eleven). They go with their `kin` and look at somebody's `work`.

## Who is what. A calling may be in several. "counter": of the house of one who trades, and old enough to mind his stall (Folk).
const OF := {
	"sea": ["fisher", "fisherman", "fishwife", "tarburner", "shipwright", "netmaker"],
	"field": ["farmer", "woodcutter", "goatherd", "shepherd", "beekeeper", "dairy"],
	"cloth": ["weaver", "dyer", "washerwoman", "furrier", "tanner", "ropemaker"],
	"iron": ["smith"],
	"wood": ["cooper", "mason", "roofer", "shipwright", "carter", "combmaker", "woodcutter", "tarburner", "thatcher"],
	"trade": ["merchant", "salt", "trader", "baker", "potter", "brewer", "innkeeper"],
	"kitchen": ["cook", "baker", "brewer", "innkeeper", "dairy"],
	"arms": ["guard", "gateman", "captain"],
	"great": ["jarl", "lady", "lord", "godi", "priest", "head", "captain", "guest"]}      ## they carry no water

const ALIKE := 45.0               ## metres within which no two do the same, but for what is done together

const ALL := {
	# ---- water, fire, food
	"water": {"who": ["all"], "not": ["great", "arms", "child"], "own": ["washerwoman", "cook"], "w": 1.3, "wet": 0.8, "h": [5.6, 19.4], "best": [6.0, 8.6], "again": 3.0, "steps": [
		{"to": "door", "own": true, "do": "take_up_yoke", "t": [5, 6], "maybe": true},
		{"to": "well", "or": ["water"], "load": "yoke_empty", "t": [11, 15], "leave": "wet"},
		{"to": "pour", "by": "home", "load": "yoke", "do": "pour_yoke", "t": [4, 6], "leave": "wet", "r": 60},
		{"to": "door", "own": true, "load": "yoke_empty", "do": "set_down_yoke", "t": [5, 6], "maybe": true}]},
	"fetch": {"who": ["big"], "w": 1.0, "h": [6.4, 18.8], "best": [6.4, 9.0], "again": 5.0, "key": "water", "steps": [
		{"to": "water", "load": "bucket", "t": [7, 10], "leave": "wet"},
		{"to": "pour", "by": "home", "load": "bucket", "t": [4, 6], "leave": "wet", "r": 60}]},
	"split": {"who": ["man"], "not": ["great", "arms", "old", "priest"], "own": ["field", "wood"], "w": 1.0, "h": [6.4, 18.2], "again": 4.0, "steps": [
		{"to": "block", "t": [26, 44], "leave": "chips", "talk": false},
		{"to": "pile", "by": "last", "load": "firewood", "do": "stack", "t": [6, 9], "r": 40, "maybe": true},
		{"to": "block", "same_as": 0, "do": "take_up", "t": [2, 3]},
		{"to": "pile", "same_as": 1, "load": "firewood", "do": "stack", "t": [6, 9], "maybe": true}]},
	"firewood": {"who": ["woman", "old", "child", "kitchen"], "not": ["great", "arms"], "w": 1.0, "wet": 1.0, "eve": 0.7, "h": [5.4, 20.4], "best": [16.5, 18.6], "again": 3.0, "steps": [
		{"to": "pile", "do": "take_up", "t": [2, 3]},
		{"to": "fire", "by": "last", "load": "firewood", "do": "feed_fire", "t": [8, 12], "leave": "flare", "r": 60}]},
	"pot": {"who": ["woman", "kitchen"], "not": ["great"], "own": ["cook", "kitchen"], "w": 1.3, "wet": 1.6, "h": [7.6, 18.9], "best": [16.4, 18.6], "again": 3.5, "steps": [
		{"to": "bed", "by": "home", "do": "weed", "t": [9, 14], "r": 40, "maybe": true, "open": true},
		{"to": "pot", "by": "last", "load": "basket", "t": [28, 45], "leave": "steam"}]},
	"fish": {"who": ["sea"], "w": 1.6, "h": [6.4, 18.0], "again": 3.0, "steps": [
		{"to": "ship", "do": "take_up", "t": [2, 3], "maybe": true},
		{"to": "rack", "by": "last", "load": "fish_basket", "t": [24, 38], "r": 90, "leave": "gulls"}]},
	# the great pot in the round hall of Skuggaby, for whoever comes: there is always one who stirs it, and some about it with a bowl
	"great_pot": {"who": ["woman", "kitchen", "old"], "not": ["great", "child"], "w": 9.0, "wet": 9.0, "eve": 9.0, "h": [7.0, 21.8], "again": 1.6, "with": 2, "twice": true, "steps": [{"to": "great_pot", "t": [90, 140], "r": 160, "leave": "steam"}]},
	"bowl": {"who": ["all"], "not": ["great"], "w": 2.2, "wet": 4.0, "eve": 5.0, "h": [8.0, 21.6], "best": [11.4, 13.4], "again": 3.5, "with": 4, "steps": [{"to": "bowls", "t": [40, 65], "r": 110}]},
	"angle": {"who": ["sea"], "w": 2.2, "wet": 1.0, "h": [5.0, 21.0], "best": [5.4, 8.6], "when": ["spring", "summer", "autumn"], "again": 5.0, "steps": [
		{"to": "angle", "do": "angle", "t": [90, 150], "r": 95}]},
	"grind": {"who": ["woman", "field"], "not": ["great", "arms"], "w": 0.7, "wet": 1.2, "h": [6.6, 18.0], "again": 5.0, "steps": [{"to": "quern", "t": [32, 48]}]},
	"cut": {"who": ["woman", "field", "kitchen"], "not": ["great", "arms"], "w": 0.8, "h": [7.0, 18.6], "best": [15.5, 18.4], "again": 4.0, "steps": [
		{"to": "bed", "do": "weed", "t": [8, 12], "maybe": true, "r": 45},
		{"to": "board", "by": "last", "load": "basket", "t": [24, 38]}]},
	"sweep": {"who": ["woman", "old", "big", "kitchen"], "not": ["great", "arms"], "w": 1.3, "h": [6.0, 19.0], "best": [6.2, 9.4], "when": ["spring", "summer", "autumn"], "again": 6.0, "day": 2, "with": 2, "steps": [      # each before his own door
		{"to": "door", "own": true, "t": [1.0, 1.6]},
		{"to": "sill", "own": true, "hold": "broom", "do": "sweep", "t": [32, 50]}]},
	"shovel": {"who": ["man", "woman", "big"], "not": ["great", "arms"], "w": 2.4, "h": [6.6, 17.0], "best": [6.8, 10.0], "when": ["winter"], "again": 5.0, "day": 2, "with": 3, "steps": [
		{"to": "door", "own": true, "t": [1.0, 1.6]},
		{"to": "sill", "own": true, "hold": "spade", "do": "dig", "t": [30, 46], "talk": false}]},
	"bake": {"who": ["woman", "kitchen"], "not": ["great", "sea"], "own": ["baker", "cook"], "w": 1.2, "h": [6.6, 17.6], "best": [7.0, 10.8], "again": 6.0, "day": 1, "with": 2, "steps": [
		{"to": "dough", "own": true, "t": [34, 52]},
		{"to": "oven", "or": ["fire"], "by": "last", "load": "bowl_arm", "do": "bake", "t": [48, 70], "open": true, "r": 90},
		{"to": "door", "own": true, "load": "basket_arm", "do": "set_down", "t": [1.2, 1.8], "maybe": true}]},
	"hens": {"who": ["woman", "child", "old"], "not": ["great", "small"], "w": 1.5, "wet": 0.5, "h": [6.0, 18.6], "best": [6.2, 9.0], "again": 5.0, "steps": [
		{"to": "door", "own": true, "do": "take_up", "t": [1.2, 1.8], "maybe": true},
		{"to": "hens", "load": "bowl_arm", "begins": "grain", "t": [26, 38], "r": 90},
		{"to": "eggs", "by": "last", "load": "basket_arm", "t": [9, 14], "r": 30, "maybe": true},
		{"to": "door", "own": true, "load": "basket_arm", "do": "set_down", "t": [1.2, 1.8], "maybe": true}]},
	# ---- field and meadow
	"mow": {"who": ["man"], "not": ["great", "arms", "old", "iron", "trade"], "own": ["field"], "w": 1.1, "h": [6.6, 18.0], "when": ["summer"], "with": 2, "again": 3.5, "steps": [
		{"to": "meadow", "hold": "scythe", "do": "mow", "t": [34, 50], "talk": false, "leave": "mown"},
		{"to": "meadow", "by": "last", "hold": "scythe", "do": "mow", "t": [28, 42], "r": 16, "other": true, "maybe": true, "talk": false, "leave": "mown"}]},
	"rake": {"who": ["woman", "field", "big"], "not": ["great", "arms", "kitchen"], "own": ["field"], "w": 1.0, "h": [7.4, 18.4], "when": ["summer"], "with": 3, "again": 3.0, "steps": [
		{"to": "meadow", "hold": "rake", "do": "rake", "t": [28, 44]},
		{"to": "hay", "by": "last", "load": "hay", "do": "fork", "t": [10, 16], "r": 70, "maybe": true}]},
	"weed": {"who": ["woman", "field", "child", "old"], "not": ["great", "arms"], "own": ["field"], "w": 1.0, "h": [6.6, 18.4], "when": ["spring", "summer", "autumn"], "with": 2, "again": 2.5, "steps": [
		{"to": "bed", "t": [26, 42]},
		{"to": "bed", "by": "last", "other": true, "r": 14, "t": [16, 26], "maybe": true}]},
	"hay": {"who": ["man", "field"], "not": ["great", "arms", "old", "trade"], "own": ["field"], "w": 0.8, "h": [6.0, 18.6], "best": [6.0, 8.0], "again": 5.0, "steps": [
		{"to": "hay", "t": [16, 24]},
		{"to": "pour", "by": "last", "load": "hay", "do": "set_down", "t": [2, 3], "r": 60, "maybe": true}]},
	# ---- cloth
	"spin": {"who": ["woman"], "not": ["great", "kitchen"], "own": ["cloth"], "w": 1.2, "h": [7.0, 19.8], "again": 2.0, "steps": [
		{"to": "stroll", "hold": "spindle", "do": "spin", "gait": 0.72, "t": [16, 26], "r": 34},
		{"to": "stroll", "by": "last", "hold": "spindle", "do": "spin", "gait": 0.72, "t": [16, 26], "r": 34, "other": true}]},
	"wash": {"who": ["woman"], "not": ["great", "trade"], "own": ["washerwoman", "cloth"], "w": 1.2, "h": [6.8, 14.5], "best": [7.0, 10.5], "again": 9.0, "with": 2, "day": 1, "steps": [
		{"to": "door", "own": true, "do": "take_up", "t": [1.2, 1.8], "maybe": true},
		{"to": "shore", "load": "washing", "do": "wash", "t": [36, 52], "leave": "wet", "r": 110, "or": "tub", "open": true},
		{"to": "line", "by": "last", "load": "washing", "do": "hang", "t": [18, 26], "full": false, "maybe": true, "r": 120, "leave": "line"},
		{"to": "door", "own": true, "load": "washing", "do": "set_down", "t": [1.2, 1.8], "unless": 2, "maybe": true}], "rain": [{"to": "door", "own": true, "load": "washing", "do": "set_down", "t": [1.2, 1.8]}]},
	"wool": {"who": ["woman"], "not": ["great", "kitchen"], "own": ["cloth", "old"], "w": 1.3, "h": [7.6, 18.6], "best": [12.0, 16.0], "again": 4.0, "with": 2, "steps": [
		{"to": "door", "own": true, "do": "take_up", "t": [1.2, 1.8], "maybe": true},
		{"to": "seat", "load": "basket", "do": "wool", "t": [52, 80], "open": true, "r": 45},
		{"to": "stroll", "by": "last", "hold": "spindle", "do": "spin", "gait": 0.72, "t": [18, 28], "r": 26, "least": 5}]},
	"dye": {"who": ["cloth", "woman"], "not": ["great", "kitchen", "washerwoman"], "own": ["dyer"], "w": 0.9, "h": [8.0, 17.4], "when": ["spring", "summer", "autumn"], "again": 5.0, "day": 1, "steps": [
		{"to": "vat", "load": "washing", "t": [36, 54], "talk": false},
		{"to": "line", "by": "last", "load": "washing", "do": "hang", "t": [18, 26], "full": false, "maybe": true, "r": 90, "leave": "line"}]},
	"take_in": {"who": ["woman", "old", "man"], "not": ["great", "arms"], "w": 1.6, "wet": 9.0, "eve": 3.0, "h": [16.6, 21.0], "wet_h": [5.4, 21.4], "again": 0.0, "steps": [
		{"to": "line", "do": "take_in", "t": [9, 13], "full": true, "begins": "bare", "r": 90},
		{"to": "door", "own": true, "load": "washing", "do": "set_down", "t": [1.2, 1.8]}]},
	"weave": {"who": ["cloth", "woman"], "not": ["great", "kitchen", "sea"], "own": ["weaver"], "w": 0.8, "wet": 2.0, "h": [6.8, 18.4], "again": 2.5, "steps": [{"to": "loom", "t": [40, 60]}]},
	# ---- iron, wood, craft
	"smith": {"who": ["iron"], "w": 5.0, "wet": 6.0, "h": [6.6, 18.0], "again": 0.0, "twice": true, "steps": [
		{"to": "bellows", "t": [10, 16], "leave": "sparks"},
		{"to": "anvil", "by": "last", "r": 9, "t": [20, 32], "talk": false},
		{"to": "quench", "by": "last", "r": 9, "t": [4, 6], "leave": "hiss", "maybe": true},
		{"to": "anvil", "same_as": 1, "t": [12, 20], "talk": false}]},
	"tool": {"who": ["man"], "not": ["great", "arms", "iron", "trade", "old"], "w": 0.5, "wet": 0.6, "h": [8.0, 17.5], "again": 9.0, "day": 1, "key": "smith", "steps": [      # an edge of one's own put right, where there is a hearth and no smith at it
		{"to": "bellows", "t": [8, 12], "leave": "sparks"},
		{"to": "anvil", "by": "last", "r": 9, "t": [16, 24], "talk": false},
		{"to": "quench", "by": "last", "r": 9, "t": [4, 6], "leave": "hiss", "maybe": true}]},
	"bench": {"who": ["iron", "wood"], "w": 1.6, "wet": 2.0, "h": [6.6, 18.2], "again": 2.0, "steps": [{"to": "bench", "t": [26, 44]}]},
	"net": {"who": ["sea", "old"], "own": ["sea"], "w": 1.4, "h": [7.0, 19.0], "again": 3.0, "with": 2, "steps": [{"to": "net", "do": "mend", "t": [36, 56]}]},
	"lapnet": {"who": ["sea", "old"], "own": ["sea"], "w": 0.9, "h": [7.0, 19.0], "again": 3.0, "key": "net", "steps": [{"to": "seat", "do": "net", "t": [40, 60]}]},
	"jetty": {"who": ["sea", "old"], "own": ["sea"], "w": 1.5, "h": [6.6, 20.0], "again": 3.0, "steps": [{"to": "jetty", "do": "net", "load": "net", "t": [55, 85]}]},
	"tar": {"who": ["sea", "wood"], "not": ["great", "woman", "roofer", "mason"], "own": ["tarburner", "shipwright", "fisher", "fisherman"], "w": 1.6, "h": [7.6, 18.0], "best": [9.6, 15.0], "when": ["spring", "summer", "autumn"], "again": 5.0, "day": 2, "steps": [      # one side of her, then the other
		{"to": "hull", "t": [36, 54], "talk": false},
		{"to": "hull", "by": "last", "r": 5, "least": 0.8, "t": [30, 46], "maybe": true}]},
	"whittle": {"who": ["man", "old"], "not": ["great", "arms"], "own": ["old", "wood"], "w": 0.8, "wet": 1.4, "h": [8.0, 20.8], "best": [12.0, 13.4], "again": 4.0, "steps": [{"to": "seat", "do": "whittle", "t": [34, 54], "leave": "shavings"}]},
	# ---- trade and the shore
	"stall": {"who": ["trade", "keeper"], "own": ["keeper"], "w": 6.0, "wet": 2.0, "h": [7.2, 18.8], "again": 0.0, "with": 99, "twice": true, "key": "keeps_shop", "steps": [{"to": "mine", "t": [80, 140]}]},
	"sell": {"who": ["trade", "counter"], "not": ["keeper"], "w": 0.0, "h": [7.0, 19.0], "again": 0.0, "with": 99, "twice": true, "key": "keeps_shop", "steps": [      # never by lot: whoever is free goes to a stall that has nobody (Errand._to_the_stall)
		{"to": "behind", "do": "show_wares", "t": [22, 36]},
		{"to": "stool", "by": "last", "r": 3, "t": [40, 70], "maybe": true},      # nobody buys: a seat, and something for the hands (Errand._at_the_stall)
		{"to": "behind", "same_as": 0, "do": "show_wares", "t": [16, 28]}]},
	"relieve": {"who": ["trade", "counter"], "not": ["keeper"], "w": 0.0, "h": [7.0, 19.0], "again": 0.0, "with": 99, "twice": true, "key": "keeps_shop", "steps": [      # and one comes to take it over from him who has had it for a while
		{"to": "wares", "do": "", "t": [3.4, 4.6]},
		{"to": "behind", "later": true, "do": "show_wares", "t": [22, 36]},
		{"to": "stool", "later": true, "t": [40, 70], "maybe": true}]},
	"wares": {"who": ["all"], "not": ["keeper", "arms", "child"], "own": ["great", "woman"], "w": 1.0, "fair": 0.0, "h": [8.4, 18.4], "best": [9.6, 12.0], "again": 3.5, "steps": [
		{"to": "wares", "load": "basket", "t": [16, 26], "r": 170},
		{"to": "deal", "by": "last", "r": 4, "do": "bargain", "asks": ["behind", "mine"], "t": [4, 8], "maybe": true},
		{"to": "wares", "by": "last", "load": "basket", "other": true, "t": [14, 22], "maybe": true, "r": 40},
		{"to": "door", "own": true, "load": "basket", "do": "set_down", "t": [1.2, 1.8], "maybe": true}]},
	# ---- the market's hours (Errand.fair): out on the paving, where there are so many stalls that it is a market
	"market": {"who": ["all"], "not": ["keeper", "arms", "child"], "w": 0.0, "fair": 15.0, "h": [8.6, 14.4], "again": 0.0, "twice": true, "key": "wares", "steps": [
		{"to": "wares", "load": "basket", "t": [22, 36], "r": 170},
		{"to": "deal", "by": "last", "r": 4, "do": "bargain", "asks": ["behind", "mine"], "t": [4, 8], "maybe": true},
		{"to": "wares", "by": "last", "load": "basket", "other": true, "t": [20, 32], "maybe": true, "r": 50}]},
	"knot": {"who": ["all"], "not": ["keeper", "arms", "child"], "w": 0.0, "fair": 10.0, "h": [8.6, 14.4], "again": 0.0, "twice": true, "with": 99, "key": "word", "steps": [{"to": "paving", "do": "chat", "t": [30, 54], "r": 170}]},      # two or three together, wherever there is room
	"bite": {"who": ["all"], "not": ["keeper", "arms"], "w": 0.0, "fair": 0.8, "h": [9.0, 14.4], "again": 2.0, "with": 6, "key": "meal", "steps": [
		{"to": "wares", "do": "", "t": [4, 7], "r": 170},
		{"to": "paving", "by": "last", "do": "eat_stand", "t": [26, 40], "r": 60}]},      # bought hot, and eaten on one's feet
	"goods": {"who": ["man"], "not": ["great", "old", "iron", "arms", "keeper"], "own": ["sea", "merchant", "trader", "carter"], "w": 0.9, "wet": 0.7, "h": [6.8, 18.0], "with": 2, "again": 3.0, "steps": [
		{"to": "ship", "do": "take_up", "t": [2, 3]},
		{"to": "store", "by": "last", "load": "sack", "do": "set_down", "t": [2, 3], "r": 130},
		{"to": "ship", "same_as": 0, "do": "take_up", "t": [2, 3]},
		{"to": "store", "same_as": 1, "load": "sack", "do": "set_down", "t": [2, 3]}]},
	"cart": {"who": ["man"], "not": ["great", "old", "iron", "arms", "keeper"], "own": ["carter", "farmer", "merchant", "woodcutter"], "w": 1.8, "wet": 0.5, "h": [7.0, 18.2], "best": [8.0, 11.5], "when": ["spring", "summer", "autumn"], "again": 4.0, "steps": [      # there is one, and it stands where he who last had it has left it
		{"to": "shafts", "full": true, "t": [1.6, 2.4], "leave": "empties", "r": 120},
		{"to": "stand", "full": false, "by": "last", "least": 12, "load": "cart", "gait": 0.82, "begins": "fills", "do": "", "t": [1.8, 2.6], "r": 120, "talk": false},
		{"to": "cartside", "by": "last", "r": 3.4, "do": "take_up", "t": [2, 3]},
		{"to": "store", "or": ["door"], "by": "last", "load": "sack", "do": "set_down", "t": [2, 3], "r": 90},
		{"to": "cartside", "same_as": 2, "do": "take_up", "t": [2, 3]},
		{"to": "store", "same_as": 3, "load": "sack", "do": "set_down", "t": [2, 3]}]},
	"deliver": {"who": ["man"], "not": ["great", "old", "iron", "arms", "keeper"], "own": ["merchant", "trader", "carter", "sea"], "w": 1.0, "fair": 2.0, "h": [7.0, 17.6], "with": 3, "again": 2.0, "steps": [      # what is sold has to be brought to the stalls
		{"to": "store", "or": ["door"], "do": "take_up", "t": [2, 3], "r": 130},
		{"to": "deal", "load": "sack", "do": "set_down", "t": [3, 4], "r": 170},
		{"to": "store", "same_as": 0, "do": "take_up", "t": [2, 3]},
		{"to": "deal", "load": "sack", "other": true, "do": "set_down", "t": [3, 4], "r": 170}]},
	# ---- those who carry arms and are off duty
	"drill": {"who": ["guard"], "w": 2.0, "h": [7.0, 18.0], "with": 2, "again": 1.5, "steps": [{"to": "practice", "t": [26, 40]}]},
	"round": {"who": ["arms", "great"], "w": 1.4, "wet": 1.0, "h": [6.0, 21.0], "again": 0.8, "steps": [
		{"to": "stroll", "t": [3.2, 4.8], "least": 8, "r": 45},
		{"to": "stroll", "t": [3.2, 4.8], "least": 8, "r": 45, "other": true},
		{"to": "stroll", "t": [3.2, 4.8], "least": 8, "r": 45, "other": true}]},
	# ---- rest, and one another
	"sun": {"who": ["old"], "w": 2.6, "h": [7.0, 18.0], "again": 1.5, "steps": [{"to": "seat", "do": "sun", "t": [60, 95], "open": true}]},
	"comb": {"who": ["all"], "not": ["child"], "w": 0.8, "wet": 0.5, "h": [5.4, 21.0], "best": [5.4, 8.0], "again": 9.0, "day": 1, "steps": [{"to": "seat", "do": "comb", "t": [18, 28]}]},
	"rest": {"who": ["all"], "with": 2, "w": 0.7, "fair": 2.5, "wet": 0.6, "h": [10.0, 20.6], "best": [12.0, 13.3], "again": 2.5, "steps": [{"to": "seat", "t": [24, 40]}]},
	"doze": {"who": ["old", "man"], "not": ["great", "arms", "keeper"], "own": ["old"], "w": 0.8, "h": [12.2, 17.4], "best": [12.4, 14.4], "when": ["spring", "summer", "autumn"], "again": 9.0, "day": 1, "steps": [{"to": "seat", "do": "doze", "t": [70, 110], "open": true}]},
	"wake": {"who": ["woman", "big", "old"], "not": ["great"], "w": 9.0, "h": [12.6, 18.6], "again": 5.0, "key": "word", "steps": [      # a hand on the shoulder of one who has dozed off, and a word when he has his eyes open
		{"to": "one", "wakes": true, "do": "shoulder", "t": [5, 5.4]},
		{"to": "one", "same_as": 0, "do": "talk", "t": [9, 15]}]},
	"morning": {"who": ["all"], "not": ["child", "great"], "w": 1.4, "h": [5.3, 8.4], "best": [5.3, 7.4], "again": 12.0, "day": 1, "with": 3, "steps": [      # out on his doorstep, his arms over his head, and what weather is it
		{"to": "door", "own": true, "t": [0.6, 1.0]},
		{"to": "sill", "own": true, "do": "stretch", "t": [5, 6]},
		{"to": "sill", "own": true, "same_as": 1, "do": "sky", "t": [5, 6]}]},
	"flowers": {"who": ["woman", "child"], "not": ["great"], "w": 0.8, "h": [8.0, 19.0], "when": ["spring", "summer"], "again": 5.0, "day": 1, "with": 2, "steps": [
		{"to": "flowers", "t": [22, 34]},
		{"to": "door", "own": true, "load": "basket_arm", "do": "set_down", "t": [1.2, 1.8], "maybe": true}]},
	"word": {"who": ["all"], "w": 2.2, "wet": 0.6, "eve": 0.8, "h": [6.4, 20.8], "again": 1.2, "with": 6, "steps": [{"to": "one", "do": "talk", "t": [18, 34]}]},
	"look": {"who": ["all"], "w": 0.35, "h": [6.4, 20.6], "again": 3.0, "steps": [{"to": "view", "least": 5, "do": "look", "t": [4.5, 6.5]}]},
	# ---- two over one thing, and those who look on
	"dice": {"who": ["man"], "not": ["great", "keeper"], "own": ["sea", "arms"], "w": 0.35, "eve": 1.6, "h": [11.8, 21.6], "again": 5.0, "day": 2, "with": 2, "steps": [{"to": "dice", "two": ["dice", "dice_other"], "do": "waits", "t": [66, 100], "talk": false}]},
	"tafl": {"who": ["man", "old"], "not": ["keeper"], "own": ["old", "great"], "w": 0.6, "eve": 2.0, "h": [11.5, 21.4], "again": 5.0, "day": 2, "with": 2, "steps": [{"to": "tafl", "two": ["tafl", "tafl_other"], "do": "tafl", "t": [80, 130], "talk": false}]},
	"glima": {"who": ["man"], "not": ["great", "old", "keeper", "trade"], "own": ["arms", "iron", "sea"], "w": 0.7, "h": [11.5, 19.6], "best": [16.5, 18.6], "again": 7.0, "day": 1, "with": 2, "steps": [{"to": "glima", "two": ["glima", "glima"], "do": "waits", "t": [34, 50], "talk": false}]},
	"cheer": {"who": ["all"], "not": ["great", "keeper"], "own": ["child"], "w": 7.0, "h": [11.5, 19.8], "again": 1.0, "with": 3, "needs": ["glima"], "steps": [{"to": "ringside", "t": [16, 28]}]},
	"ball": {"who": ["child"], "w": 6.0, "h": [7.6, 19.4], "again": 1.6, "with": 2, "steps": [{"to": "ball", "two": ["ball", "ball"], "do": "waits", "t": [40, 65], "r": 60, "gait": 1.3}]},
	# ---- children
	"chase": {"who": ["child"], "game": [7, 11], "w": 12.0, "h": [7.4, 19.4], "again": 1.0, "steps": []},
	"cones": {"who": ["child"], "w": 5.0, "h": [7.6, 19.4], "again": 1.6, "with": 3, "steps": [{"to": "cones", "t": [50, 80], "r": 60, "gait": 1.2}]},      # farms and cattle of cones and sticks, two or three about it
	"follow": {"who": ["child"], "own": ["small"], "w": 1.0, "h": [6.4, 19.6], "again": 0.7, "with": 9, "steps": [
		{"to": "kin", "gait": 1.25, "t": [22, 38], "r": 90}, {"to": "kin", "gait": 1.25, "t": [22, 38], "r": 90, "maybe": true}, {"to": "kin", "gait": 1.25, "t": [16, 28], "r": 90, "maybe": true}, {"to": "kin", "gait": 1.25, "t": [16, 28], "r": 90, "maybe": true}]},
	"look_on": {"who": ["child"], "w": 1.4, "h": [6.6, 19.0], "again": 1.6, "steps": [{"to": "work", "t": [20, 34], "r": 50}]},
	"in": {"who": [], "w": 0.0, "wet": 1.0, "h": [0.0, 24.0], "with": 99, "steps": [{"to": "hearth", "or": ["door", "seat"], "own": true, "run": true, "t": [16, 28], "r": 300}]},      # there is a blade out
	"bless": {"who": ["godi"], "w": 5.0, "wet": 3.0, "h": [6.0, 19.0], "again": 1.0, "steps": [{"to": "altar", "do": "bless", "t": [26, 44]}]},
	# ---- in the rain
	"eaves": {"who": ["all"], "not": ["great", "child"], "w": 0.0, "wet": 3.0, "h": [6.0, 21.0], "again": 0.6, "with": 2, "steps": [{"to": "eaves", "do": "chat", "t": [24, 40], "r": 50}]},
	"cloth": {"who": ["all"], "not": ["great", "child"], "w": 0.0, "wet": 1.2, "h": [8.0, 18.4], "again": 2.0, "steps": [{"to": "behind", "do": "shelters", "t": [26, 44], "r": 50}]},      # under a stall's cloth, till it is over
	"indoors": {"who": ["all"], "w": 0.0, "wet": 1.6, "h": [5.2, 22.5], "again": 0.0, "with": 99, "twice": true, "steps": [{"to": "hearth", "or": ["seat", "eaves", "door"], "t": [30, 60], "r": 160}]},
	# ---- meals, evening, morning: by each one's plan (DAY) and when the day's work is over
	"up": {"who": ["all"], "w": 0.0, "h": [5.2, 9.0], "with": 99, "again": 9.0, "steps": [{"to": "hearth", "t": [10, 40], "r": 220}]},
	"meal": {"who": ["all"], "w": 0.0, "h": [8.8, 12.0], "with": 99, "again": 5.0, "steps": [{"to": "logs", "or": ["hearth", "seat"], "do": "eat_bowl", "t": [45, 65], "r": 220}]},
	"supper": {"who": ["all"], "w": 0.0, "h": [18.2, 20.6], "with": 99, "again": 5.0, "steps": [{"to": "logs", "or": ["hearth", "seat"], "do": "eat_bowl", "t": [70, 110], "r": 220}]},
	"fireside": {"who": ["all"], "w": 0.0, "eve": 3.0, "h": [18.6, 21.6], "with": 99, "again": 0.0, "twice": true, "steps": [{"to": "logs", "t": [40, 70]}]},
	"fire_whittle": {"who": ["man", "old"], "not": ["great"], "w": 0.0, "eve": 0.9, "h": [18.6, 21.6], "again": 4.0, "key": "whittle", "steps": [{"to": "logs", "do": "whittle", "t": [45, 70]}]},
	"fire_comb": {"who": ["woman"], "not": ["great"], "w": 0.0, "eve": 0.6, "h": [18.6, 21.6], "again": 9.0, "key": "comb", "steps": [{"to": "logs", "do": "comb", "t": [20, 30]}]},
	"lyre": {"who": ["man", "woman"], "not": ["arms"], "own": ["great", "innkeeper", "merchant"], "w": 0.0, "eve": 1.6, "h": [18.8, 21.4], "again": 20.0, "day": 1, "key": "tale", "steps": [{"to": "logs", "do": "lyre", "t": [90, 140], "talk": false}]},
	"tell": {"who": ["old", "sea", "woman"], "not": ["great", "arms"], "own": ["old"], "w": 0.0, "eve": 1.6, "h": [18.8, 21.6], "again": 20.0, "day": 1, "key": "tale", "hearers": 2, "steps": [{"to": "logs", "do": "tell", "t": [70, 110], "talk": false}]},
	"listen": {"who": ["all"], "w": 0.0, "eve": 9.0, "h": [18.8, 21.6], "with": 9, "again": 0.0, "twice": true, "needs": ["tell", "lyre"], "steps": [{"to": "logs", "do": "listen", "t": [40, 60], "r": 40}]},
	"light": {"who": ["man", "woman", "old"], "not": ["great", "arms"], "w": 5.0, "eve": 5.0, "h": [18.2, 20.8], "again": 14.0, "day": 1, "with": 4, "steps": [      # a lantern hung out by the door at dusk; it is taken in in the morning
		{"to": "door", "own": true, "t": [1.0, 1.6]},
		{"to": "nail", "own": true, "full": false, "load": "lantern", "do": "hang_lantern", "t": [5, 6], "leave": "fills"}]},
	"light_in": {"who": ["man", "woman", "old"], "not": ["great", "arms"], "w": 7.0, "wet": 7.0, "h": [5.4, 10.0], "again": 9.0, "with": 4, "steps": [
		{"to": "nail", "own": true, "full": true, "do": "take_lantern", "t": [4, 5], "leave": "empties"},
		{"to": "door", "own": true, "load": "lantern", "do": "set_down", "t": [1.2, 1.8]}]},
	"lantern": {"who": ["all"], "not": ["child"], "w": 0.0, "eve": 3.0, "h": [18.6, 21.4], "with": 99, "again": 0.0, "twice": true, "key": "word", "steps": [{"to": "eve", "do": "chat", "t": [22, 40]}]},
	"home": {"who": ["all"], "w": 0.0, "h": [18.6, 23.0], "with": 99, "again": 0.0, "twice": true, "steps": [{"to": "hearth", "own": true, "t": [40, 80], "r": 300}]}}

## What everybody does at a fixed hour, each by a clock of his own (Errand.One.shift), before anything else: [hour, errand]. Two meals, as they had them.
const DAY := [[5.2, "up"], [9.1, "meal"], [18.5, "supper"]]

## The habits by which one comes to know somebody: three or four a day, at an hour. By hand for home water's people and for those of the south one has to do with; everybody else has his by number (Errand.plan).
const HABIT := {
	"Hallveig": [[6.4, "bless"], [11.2, "wares"], [17.4, "bless"]], "Gorm": [[6.6, "hay"], [10.2, "water"], [15.0, "split"]], "Eyvind": [[7.2, "weave"], [12.2, "whittle"], [16.8, "look"]],
	"Gunnhild": [[6.2, "water"], [10.0, "weed"], [16.6, "pot"]], "Arnfinn": [[6.7, "smith"], [12.4, "rest"], [17.6, "bench"]], "Dagny": [[7.4, "wash"], [13.2, "spin"], [17.4, "take_in"]],
	"Ketil": [[6.5, "fish"], [12.6, "net"], [17.8, "net"]], "Bera": [[6.0, "comb"], [7.9, "water"], [14.2, "weave"], [17.0, "firewood"]],
	"Frida": [[6.2, "angle"], [8.8, "fish"], [11.4, "net"], [17.2, "pot"]], "Halla": [[7.3, "comb"], [13.0, "word"]], "Thorir": [[7.0, "goods"], [12.5, "whittle"]], "Liv": [[6.2, "water"], [13.4, "spin"]],
	"Ingolf": [[6.6, "hay"], [10.4, "mow"], [15.6, "split"]], "Sigrun": [[7.2, "wash"], [12.8, "spin"], [17.6, "take_in"]],
	"Vigdis": [[6.0, "water"], [10.6, "weed"], [16.8, "pot"]], "Mundi": [[6.8, "split"], [12.4, "net"], [17.0, "look"]], "Nanna": [[7.5, "wash"], [11.0, "weave"], [17.5, "take_in"]],
	"Jorunn": [[7.2, "sell"], [12.6, "spin"], [17.0, "pot"]], "Asa": [[7.0, "wash"], [13.0, "spin"], [17.3, "take_in"]], "Hakon": [[6.4, "fish"], [12.2, "net"], [16.0, "goods"]], "Eadric": [[8.0, "goods"], [12.8, "rest"], [17.6, "look"]],
	"Gamli": [[6.3, "angle"], [8.6, "fish"], [11.0, "sun"], [13.6, "net"], [17.6, "sun"]],
	# those of the households (text/households.json)
	"Herdis": [[6.4, "hay"], [9.8, "word"], [15.6, "cut"]], "Hrapp": [[6.8, "net"], [11.0, "sun"], [16.2, "look"]], "Torfi": [[7.0, "split"], [12.4, "rest"], [15.4, "tool"]], "Steinvor": [[7.0, "wash"], [13.0, "wares"], [17.4, "take_in"]],
	"Bjalfi": [[7.4, "net"], [13.0, "lapnet"], [16.4, "word"]], "Gerd": [[7.2, "spin"], [12.8, "word"], [16.0, "spin"]], "Bergthora": [[6.4, "water"], [10.8, "pot"], [16.6, "pot"]], "Vestein": [[6.6, "hay"], [12.6, "rest"], [16.6, "look"]],
	"Alfdis": [[7.4, "weed"], [12.8, "word"], [16.0, "weed"]], "Thorbrand": [[8.0, "sun"], [11.2, "word"], [16.0, "look"]], "Hrani": [[6.6, "firewood"], [12.6, "rest"], [16.8, "goods"]], "Dotta": [[6.4, "hay"], [11.0, "grind"], [16.4, "pot"]],
	"Finna": [[7.4, "comb"], [11.2, "sun"], [15.8, "sun"]], "Bork": [[6.8, "split"], [12.4, "whittle"], [15.0, "split"]], "Thorkatla": [[7.6, "sun"], [13.2, "word"], [16.6, "weed"]], "Hallfred": [[6.6, "mow"], [12.5, "whittle"], [15.4, "hay"]],
	# the south
	"Aldith": [[6.8, "wash"], [13.0, "comb"], [17.0, "take_in"]], "Leofric": [[7.2, "goods"], [12.4, "rest"], [15.4, "word"]], "Viggo": [[6.7, "smith"], [12.6, "rest"], [15.2, "smith"]], "Amund": [[7.4, "sun"], [11.0, "word"], [15.6, "sun"]],
	"Osgyth": [[7.6, "water"], [13.0, "spin"]], "Tove": [[6.6, "fish"], [15.0, "wares"]], "Toke": [[6.4, "fish"], [13.0, "net"]], "Trued": [[7.6, "net"], [15.2, "goods"]], "Aage": [[7.0, "bench"], [12.8, "whittle"]],
	"Godwin": [[7.0, "bench"], [12.3, "rest"]], "Eadwin": [[8.2, "word"], [13.4, "sun"]], "Germund": [[6.6, "smith"], [12.6, "rest"]], "Gudrod": [[7.0, "water"], [10.8, "pot"], [15.4, "firewood"]], "Tyra": [[6.6, "water"], [13.0, "spin"], [16.8, "pot"]],
	"Esbern": [[6.8, "mow"], [12.4, "whittle"], [15.2, "split"]], "Leofrun": [[7.2, "wash"], [13.2, "weave"], [17.4, "take_in"]], "Oswy": [[6.6, "hay"], [12.5, "rest"], [15.4, "split"]], "Wynfled": [[6.3, "water"], [10.6, "weed"], [16.7, "pot"]],
	"Gyrid": [[7.4, "wash"], [13.0, "spin"], [17.3, "take_in"]], "Asfrid": [[6.6, "fish"], [16.4, "pot"]], "Bo": [[7.0, "net"], [15.0, "goods"]], "Mildrith": [[7.3, "wash"], [13.1, "spin"], [17.2, "take_in"]], "Rane": [[7.0, "split"], [12.7, "whittle"]],
	"Ethelfled": [[6.8, "firewood"], [13.0, "comb"], [16.6, "pot"]],
	# the north
	"Olvir": [[7.4, "water"], [16.0, "pot"]], "Skeggi": [[8.0, "split"], [13.0, "whittle"]], "Ulfhild": [[7.0, "smith"], [15.0, "bench"]], "Bergljot": [[7.0, "firewood"], [11.0, "pot"], [16.4, "pot"]], "Eilif": [[7.0, "fish"], [13.2, "net"]], "Yrsa": [[7.2, "fish"], [14.0, "spin"]],
	"Torgrim": [[8.0, "net"], [15.6, "look"]], "Alfhild": [[7.6, "weave"], [13.0, "spin"]], "Signy": [[8.4, "weave"], [15.0, "water"]], "Hallbjorn": [[9.6, "sun"], [15.0, "word"]]}

## Those who are old, beside the elders: they sit in the sun.
const OLD := ["Old Aslak", "Gamli", "Amund", "Alfric", "Hallbjorn"]

## A name src/doings_of.gd does not have yet is played by what stands (Ways.DO, a movement, a load). Whatever comes under its own name there is taken by itself (how).
const AS := {"pour": "weed", "dip": "haul", "stack": "weed", "take_up": "", "set_down": "", "feed_fire": "weed", "stir": "grind", "hang_fish": "hang", "take_in": "hang", "whet": "mend", "mow": "fork", "rake": "fork", "spin": "mend", "wash": "weed", "wring": "hang", "bellows": "knock",
	"forge_iron": "knock", "quench": "weed", "net": "mend", "whittle": "", "look_wares": "", "show_wares": "", "bargain": "", "comb": "", "sun": "", "eat_bowl": "", "angle": ""}
const TOOL := {"forge_iron": "mallet", "bellows": "mallet"}      ## what the old ones are held with
const LOAD := {"yoke": "bucket", "washing": "basket", "fish_basket": "basket", "sack": "basket", "hay": "firewood"}
const HELD := {"scythe": "", "rake": "", "spindle": ""}
const CLIP := ["bless", "eat", "tend", "greet"]      ## movements of the figure itself, not works

const SEEN := ["forge_iron", "quench", "split", "stack", "net", "mend", "whittle", "hang_fish", "mow", "whet", "weave", "grind", "stir", "bargain", "duel", "knock", "angle", "tar", "vat", "bake", "lyre", "draw", "tafl", "dice"]      ## work a child stops to look at
const HELPS := ["weed"]           ## and what one takes part in, beside one's own
const KEEPS := ["up", "meal", "supper", "home", "in", "indoors", "sell", "relieve"]      ## nobody is called away from these to play

const GOES_ON := ["spin", "whittle", "stir", "grind", "mend", "whet", "net", "wash", "weave", "comb", "sun", "bargain", "show_wares", "angle", "draw", "pour_yoke", "wool", "bake", "vat", "tar", "lyre", "tafl", "tafl_other", "dice", "dice_other", "glima", "ball"]      ## the hands go on with these while one talks
## Movements so wide that one sees them across a field: he is shown at them as far off as 70 m.
const WIDE := ["mow", "rake", "split", "saw", "fork", "dig", "stack", "hammer", "sweep", "draw", "scatter", "dance", "glima", "pour_yoke", "tar", "bake", "stretch", "ball", "clap"]

## Rows somebody else brings for people of his own (src/wayside.gd: who lives in the wild), by names no row here has. Their `who` need not be said: he fills One.can and One.plan himself.
static var more := {}

static func has(n: String) -> bool: return ALL.has(n) or more.has(n)
static func row(n: String) -> Dictionary: return ALL[n] if ALL.has(n) else more.get(n, {})

## How long what is done only once takes (pour, dip, hang, set down), or 0.
static func once(n: String) -> float: return float(DoingsOf.PLACE[n][3]) if DoingsOf.PLACE.has(n) and DoingsOf.ALL.get(n, {}).has("first") and DoingsOf.ALL[n].plan[-1][1] >= 999 else 0.0
## What is in the hands as something is taken up or set down, as src/doings_of.gd knows it; "" when it has none such yet.
static func lays(load: String) -> String: return load if DoingsOf.WHAT.has(load) else ""

## The name a work goes by now, for Man.worker.
static func plays(n: String) -> String: return n if Ways.DO.has(n) or Doings.has(n) else AS.get(n, "")
## What he holds at it, where the work brings nothing of its own.
static func held(n: String, tool: String) -> String: return "" if Doings.has(n) else tool if tool else TOOL.get(n, "")
## The name a load goes by now.
static func carries(n: String) -> String: return n if n == "" or Ways.LOAD.has(n) or Doings.has_load(n) else LOAD.get(n, HELD.get(n, ""))

## Whether a calling, or one who is `tags`, is among those named.
static func among(tags: Array, L: Array) -> bool:
	for s: String in L:
		if s == "all" or s in tags: return true
		if OF.has(s): for t: String in tags: if t in OF[s]: return true
	return false

## Which errands one of these may ever go on.
static func open_to(tags: Array) -> PackedStringArray:
	var o := PackedStringArray()
	for n: String in ALL: if among(tags, ALL[n].who) and not among(tags, ALL[n].get("not", [])): o.append(n)
	return o
