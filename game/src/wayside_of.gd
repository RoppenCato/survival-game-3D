class_name WaysideOf
extends RefCounted
## Who is met in the wild, as plain data (src/wayside.gd has the rules, src/wayside_sets.gd what stands about them; the words are the lore's, game/text/life.json, `wayside`). All numbers are mine.

## One row a meeting:
##   stays   what stands there stands every day, and whoever knows them finds them; the others are here one day and there another
##   chance  how gladly the day brings them, beside the others
##   hours   from when to when they are about; after that they go home, those who stay sit by their fire and sleep there
##   when    the seasons, if not all
##   wet     true: rain does not send them home
##   calls   metres at which the first word comes
##   half    half the side of the square they go about in
##   talks   metres from which he can talk with them (over water), if not as with anybody
##   sea     they are in a boat
##   walks   they are met on the way itself (src/wayside_way.gd): metres a second, and what they do at each of their rests
##   herd    the beasts with them (src/wayside_herd.gd): [kind, how many, metres each strays from its own place, metres the herd strays from hers]
##   dog     a dog of their own: [its name, its coat]
##   draws   (of walks) what is drawn along with them (src/wayside_cart.gd)
##   home    false: what stands there every day is theirs, but of an evening they go home to the village
const KIND := {
	"camp": {"stays": true, "hours": [0.0, 24.0], "when": ["spring", "summer", "autumn"], "wet": true, "calls": 15.0, "half": 24.0},
	"herbs": {"chance": 1.3, "hours": [6.8, 17.6], "when": ["spring", "summer", "autumn"], "wet": true, "calls": 13.0, "half": 24.0},
	"boat": {"chance": 1.0, "hours": [4.6, 19.2], "when": ["spring", "summer", "autumn"], "calls": 38.0, "talks": 38.0, "sea": true, "half": 0.0},
	"goats": {"chance": 1.1, "hours": [6.4, 17.4], "when": ["spring", "summer", "autumn"], "calls": 15.0, "half": 24.0, "herd": ["goat", 6, 5.5, 11.0]},
	"charcoal": {"stays": true, "hours": [0.0, 24.0], "when": ["spring", "summer", "autumn"], "wet": true, "calls": 14.0, "half": 24.0},
	"woodcutter": {"stays": true, "home": false, "hours": [6.6, 17.8], "calls": 16.0, "half": 24.0},
	"pedlar": {"chance": 1.0, "hours": [7.2, 17.6], "wet": true, "calls": 17.0, "half": 0.0, "walks": {"pace": 1.25, "load": "pack", "rest": 0.75, "does": [["whittle", 26], ["eat_bowl", 22], ["whittle", 20]],
		"lays": [["life_pack", -0.62, 0.12, 0.36, 0.5], ["way_wares", 0.05, 1.05, 0.03, 0.0], ["life_crook", 0.52, 0.05, 0.02, 0.3, 1.45]]}},
	# ---- the south
	"shepherd": {"chance": 1.1, "hours": [5.6, 18.8], "wet": true, "calls": 17.0, "half": 24.0, "herd": ["sheep", 9, 3.0, 13.0, 5.0], "dog": ["Moss", "pied"]},
	"eels": {"chance": 1.0, "hours": [4.8, 19.4], "when": ["spring", "summer", "autumn"], "wet": true, "calls": 15.0, "half": 16.0},
	"skald": {"chance": 0.9, "hours": [8.2, 18.4], "calls": 11.0, "half": 16.0},
	"pilgrims": {"chance": 1.0, "hours": [7.2, 17.6], "wet": true, "calls": 15.0, "half": 0.0, "walks": {"pace": 1.05, "loads": {"Leofgyth": "way_staff", "Tibba": "basket_arm"}, "rest": 0.55, "does": [["bench", 24], ["eat_bowl", 20], ["bench", 20]],
		"lays": [["basket", -0.60, 0.16, 0.0, 0.5], ["life_stick", 0.62, 0.10, 0.03, 0.3, 1.45]]}},
	"carter": {"chance": 1.0, "hours": [6.6, 18.2], "wet": true, "calls": 18.0, "half": 0.0, "walks": {"pace": 0.95, "load": "way_led", "rest": 0.5, "does": [["eat_bowl", 24], ["bench", 20], ["doze", 40]],
		"draws": {"thing": "way_cart", "ox": "cow", "wheels": ["way_wheel", 0.56, 0.52], "long": 2.80, "solids": 2, "solid_at": [-0.55, 0.60], "r": 0.66, "tall": 1.2, "sound": "cart", "loud": 0.4, "rope": [[]], "thick": 0.007}}},
	# ---- the north
	"herder": {"chance": 1.1, "hours": [7.0, 17.6], "wet": true, "calls": 17.0, "half": 24.0, "herd": ["reindeer", 8, 3.2, 15.0, 7.0]},
	"icefisher": {"chance": 1.0, "hours": [6.8, 18.4], "when": ["winter"], "wet": true, "calls": 15.0, "half": 0.0, "walks": {"pace": 1.1, "rest": 24.0, "does": [["way_jig", 46], ["way_jig", 38], ["warm_sit", 9], ["way_jig", 52], ["bench", 10]]}},
	"sledge": {"chance": 1.0, "hours": [7.0, 16.8], "wet": true, "calls": 16.0, "half": 0.0, "walks": {"pace": 0.95, "load": "way_rope", "rest": 0.4, "does": [["eat_bowl", 22], ["bench", 18]],
		"draws": {"thing": "way_sledge", "load": "way_rope", "at": "drawn", "long": 1.65, "solids": 1, "solid_at": [0.0], "r": 0.5, "tall": 0.6, "with": [["hornLantern", [0.0, 0.98, -1.06]]], "lamp": [0.0, 0.95, -1.06], "sound": "slide", "loud": 0.0,
			"rope": [[[0.24, 0.22, -0.90], [-0.02, 1.33, -0.10]], [[-0.24, 0.22, -0.90], [-0.10, 1.33, -0.10]], [[-0.06, 1.40, 0.13]]]}}},
}

## Each of them: role (how he stands: src/ways.gd, HANDS), look (as Folk.SET has it, and `file` for a child, `hat`), does: what he may do, plan: his own hours, pace.
const WHO := {
	"Groa": {"role": "weaver", "look": {"head": "head_f2", "body": "dress", "dye": "8d7a5e", "hat": "life_kerchief_3", "tall": 0.93}, "pace": 1.25, "does": ["way_pot", "way_feed", "way_hang", "way_take", "way_wash", "way_mend", "way_plant", "word", "indoors", "fireside"],
		"plan": [[5.6, "way_feed"], [9.1, "meal"], [11.0, "way_hang"], [16.8, "way_pot"], [17.6, "way_take"], [18.5, "supper"]]},
	"Skapti": {"role": "farmer", "look": {"head": "head_m2", "body": "tunicA", "dye": "7b8576", "hat": "life_cap_1", "tall": 1.0}, "pace": 1.3, "does": ["split", "way_pot", "way_dig", "way_snares", "way_net", "way_whittle", "way_roof", "word", "indoors", "fireside", "fire_whittle"],
		"plan": [[6.0, "way_snares"], [9.1, "meal"], [10.2, "way_dig"], [15.0, "split"], [18.5, "supper"]]},
	"Aud": {"role": "child", "look": {"file": "youth", "tall": 0.93, "wear": ["head_girl_1", "head_girl_1_hair", "dress", "dress_shift", "armsF", "boots"], "tint": {"dress": "a9764a"}}, "pace": 1.45, "does": ["way_farm", "way_sticks", "way_sees", "way_poke", "way_beside", "indoors", "fireside"],
		"plan": [[6.6, "way_farm"], [9.1, "meal"], [17.0, "way_sticks"], [18.5, "supper"]]},
	"Gudny": {"role": "merchant", "look": {"head": "head_f3", "body": "dress", "dye": "a3553c", "hat": "life_kerchief_1", "apron": true, "tall": 0.95}, "pace": 1.2, "does": ["way_pick", "way_sort", "way_chat", "way_look", "indoors"], "plan": []},
	"Alof": {"role": "weaver", "look": {"head": "head_f1", "body": "dress", "dye": "5f7f98", "tall": 0.92}, "pace": 1.2, "does": ["way_pick", "way_pick_far", "way_look", "indoors"], "plan": []},
	"Ref": {"role": "farmer", "look": {"head": "head_m1", "body": "tunicA", "dye": "9a5a3c", "hat": "life_cap_4", "tall": 1.0}},
	"Halli": {"role": "farmer", "look": {"head": "head_m4", "body": "tunicB", "dye": "6d7a86", "hat": "life_cap_2", "tall": 1.02}},
	"Dalla": {"role": "child", "look": {"file": "youth", "tall": 1.07, "wear": ["head_girl_1", "head_girl_1_hair", "dress", "dress_shift", "armsF", "boots"], "tint": {"dress": "7f8f5a", "head_girl_1_hair": "8a5a34"}, "hat": "life_kerchief_2"}, "pace": 1.35,
		"does": ["way_lean", "way_flute", "way_goes", "way_flower", "way_waves", "way_cup"], "plan": [[12.0, "way_cup"]]},
	"Kolgrim": {"role": "farmer", "look": {"head": "head_m3", "body": "tunicA", "dye": "57504a", "hat": "life_cap_3", "tall": 1.0}, "pace": 1.15, "does": ["way_patch", "way_round", "way_ear", "way_doze", "way_brew", "way_feed", "way_wood", "way_whittle", "indoors", "fireside"],
		"plan": [[6.4, "way_round"], [9.6, "way_brew"], [12.4, "meal"], [18.4, "supper"], [20.4, "way_round"]]},
	"Kalf": {"role": "farmer", "look": {"head": "head_m4", "body": "tunicB", "dye": "8a6a3e", "hat": "life_cap_4", "tall": 1.05}, "pace": 1.3, "does": ["way_fell", "way_trees", "way_limb", "way_pause", "way_wood", "way_eyes"], "plan": [[12.0, "way_pause"]]},
	"Cuthwin": {"role": "farmer", "look": {"head": "head_m3", "body": "tunicB", "dye": "8d8874", "cloak": "6b6a4e", "hat": "life_straw", "tall": 1.02}, "pace": 1.2, "does": ["way_lean", "way_goes", "way_count", "way_carve", "way_cup", "way_dog"], "plan": [[12.2, "way_cup"], [17.4, "way_count"]]},
	"Leofgyth": {"role": "elder", "look": {"head": "head_f3", "body": "robe", "dye": "8a8175", "cloak": "5b5648", "hat": "life_kerchief_3", "tall": 0.95}, "pace": 1.05},
	"Tibba": {"role": "merchant", "look": {"head": "head_f2", "body": "dress", "dye": "9a6a44", "cloak": "7a4a3c", "hat": "life_kerchief_4", "tall": 0.91}, "pace": 1.05},
	"Hroar": {"role": "farmer", "look": {"head": "head_m2", "body": "tunicA", "dye": "7d5a3a", "hat": "life_straw", "tall": 1.03}, "pace": 0.95},
	"Ymme": {"role": "farmer", "look": {"head": "head_f1", "body": "tunicA", "dye": "6f7f6a", "hat": "life_kerchief_2", "tall": 0.96}, "pace": 1.1, "does": ["way_eels", "way_pots", "way_twine", "way_reeds"], "plan": [[12.0, "way_twine"]]},
	"Thorarin": {"role": "farmer", "look": {"head": "head_m1", "body": "tunicB", "dye": "6e4a78", "cloak": "a3553c", "tall": 1.0}, "pace": 1.15, "does": ["way_lyre", "way_verse", "way_nap", "way_paces"], "plan": []},
	"Elle": {"role": "farmer", "look": {"head": "head_f2", "body": "tunicA", "dye": "5b6f86", "tall": 0.95, "i": 6}, "pace": 1.2, "does": ["way_lean", "way_goes", "way_count", "way_tea", "way_warms", "way_feed_snow"], "plan": [[12.4, "way_warms"]]},
	"Brusi": {"role": "farmer", "look": {"head": "head_m4", "body": "tunicB", "dye": "6a5a4a", "tall": 1.02, "i": 21}, "pace": 1.1},
	"Bolli": {"role": "farmer", "look": {"head": "head_m1", "body": "tunicA", "dye": "7a5a3c", "tall": 1.04, "i": 1}, "pace": 0.95},
	"Teit": {"role": "pedlar", "look": {"head": "head_m2", "body": "tunicA", "dye": "3f6480", "hat": "life_cap_1", "tall": 0.97}, "pace": 1.25},
}

## What they give him for a kindness. The boars come through there at dusk, says Groa: Aud has found what one of them left.
const GIFT := {"camp": "tusk"}

## Those whose work is done the day after he has met them (WaysideMore): the heap burns blue, the old oak lies.
const TURNS := ["charcoal", "woodcutter"]

## What they go home with, if not a basket.
const HOMEWARD := {"goats": "way_crook", "shepherd": "way_crook", "herder": "way_crook", "eels": "way_fork", "skald": "sack", "woodcutter": "firewood"}

## What they are about, beside the rows of src/acts.gd (as there). Whatever is not there yet of their movements is played by the word after the "|".
const ROWS := {
	# ---- the camp
	"way_pot": {"w": 1.6, "wet": 1.0, "h": [5.4, 20.0], "again": 1.4, "key": "pot", "steps": [{"to": "pot", "do": "stir", "t": [22, 38], "leave": "steam"}]},
	"way_feed": {"w": 1.0, "wet": 1.0, "eve": 0.6, "h": [5.2, 21.0], "again": 2.0, "key": "firewood", "steps": [
		{"to": "pile", "do": "take_up", "t": [2, 3]},
		{"to": "hearthside", "by": "last", "load": "firewood", "do": "feed_fire", "t": [8, 12], "leave": "flare"}]},
	"way_hang": {"w": 0.8, "h": [7.0, 15.0], "again": 5.0, "day": 1, "key": "wash", "steps": [
		{"to": "tub", "do": "wash|weed", "t": [16, 26], "leave": "wet"},
		{"to": "line", "load": "washing", "do": "hang", "full": false, "t": [18, 26], "leave": "line"}]},
	"way_take": {"w": 0.9, "wet": 9.0, "eve": 3.0, "h": [16.4, 21.0], "wet_h": [5.4, 21.4], "again": 0.0, "key": "wash", "steps": [
		{"to": "line", "do": "take_in", "full": true, "t": [9, 13], "leave": "bare"},
		{"to": "store", "load": "washing", "do": "set_down", "t": [1.4, 2.0]}]},
	"way_wash": {"w": 0.8, "h": [6.4, 18.0], "again": 2.0, "key": "wash", "steps": [{"to": "tub", "do": "wash|weed", "t": [18, 28], "leave": "wet"}]},
	"way_mend": {"w": 1.0, "eve": 0.7, "h": [8.0, 20.6], "again": 2.2, "key": "net", "steps": [{"to": "seat", "do": "net|", "t": [30, 50]}]},
	"way_plant": {"w": 0.8, "h": [7.0, 18.0], "again": 2.6, "key": "weed", "steps": [{"to": "earth", "do": "weed", "t": [16, 28]}]},
	"way_dig": {"w": 1.2, "h": [6.6, 18.2], "again": 1.6, "steps": [
		{"to": "earth", "do": "dig|way_dig|fork", "t": [24, 38], "talk": false},
		{"to": "earth", "by": "last", "other": true, "do": "dig|way_dig|fork", "t": [16, 26], "maybe": true, "talk": false}]},
	"way_snares": {"w": 0.9, "h": [5.4, 19.4], "again": 2.4, "steps": [
		{"to": "snare", "do": "way_snare", "t": [9, 14]},
		{"to": "snare", "by": "last", "other": true, "do": "way_snare", "t": [9, 14]},
		{"to": "snare", "by": "last", "other": true, "do": "look", "t": [3, 5], "maybe": true}]},
	"way_net": {"w": 0.8, "h": [9.0, 19.0], "again": 3.0, "key": "net", "steps": [{"to": "seat", "do": "net|", "t": [34, 52]}]},
	"way_whittle": {"w": 0.6, "eve": 0.8, "h": [10.0, 21.0], "again": 3.0, "key": "whittle", "steps": [{"to": "seat", "do": "whittle", "t": [26, 42], "leave": "shavings"}]},
	"way_roof": {"w": 0.7, "h": [8.0, 17.6], "again": 3.0, "key": "roof", "steps": [{"to": "roof", "do": "way_bind", "t": [16, 28]}]},
	"way_farm": {"w": 2.0, "h": [6.4, 19.6], "again": 0.4, "key": "play", "steps": [{"to": "farm", "do": "play_ground|weed", "t": [24, 46]}]},
	"way_sticks": {"w": 1.2, "h": [6.6, 19.0], "again": 1.2, "key": "firewood", "steps": [
		{"to": "twigs", "do": "pick|weed", "t": [5, 8]},
		{"to": "twigs", "by": "last", "other": true, "r": 9, "load": "firewood", "do": "pick|weed", "t": [4, 7], "maybe": true},
		{"to": "pile", "load": "firewood", "do": "stack", "t": [4, 6]}]},
	"way_sees": {"w": 0.8, "h": [6.4, 19.4], "again": 1.2, "steps": [{"to": "snare", "do": "look", "t": [5, 8]}, {"to": "farm", "do": "play_ground|weed", "t": [14, 24], "maybe": true}]},
	"way_poke": {"w": 0.7, "eve": 0.8, "h": [6.0, 21.0], "again": 1.6, "steps": [{"to": "hearthside", "do": "poke_fire|", "t": [9, 16], "leave": "flare"}]},
	"way_beside": {"w": 0.5, "eve": 0.6, "h": [8.0, 21.0], "again": 1.2, "steps": [{"to": "seat", "do": "", "t": [12, 22]}]},
	# ---- those who pick
	"way_pick": {"w": 3.0, "h": [5.0, 20.0], "again": 0.0, "twice": true, "with": 3, "steps": [
		{"to": "flower", "load": "basket_arm|basket", "do": "pick_bend|weed", "t": [8, 14]},
		{"to": "flower", "by": "last", "r": 8, "other": true, "load": "basket_arm|basket", "do": "pick|weed", "t": [12, 20]},
		{"to": "flower", "by": "last", "r": 8, "other": true, "load": "basket_arm|basket", "do": "pick_bend|weed", "t": [8, 13]},
		{"to": "cloth", "load": "basket_arm|basket", "do": "way_sort", "t": [8, 14]}]},
	"way_pick_far": {"w": 1.2, "h": [5.0, 20.0], "again": 0.3, "with": 3, "steps": [
		{"to": "flower", "least": 9, "load": "basket_arm|basket", "do": "pick|weed", "t": [16, 28]},
		{"to": "flower", "by": "last", "r": 9, "other": true, "load": "basket_arm|basket", "do": "pick|weed", "t": [12, 20]}]},
	"way_sort": {"w": 1.0, "h": [5.0, 20.0], "again": 0.4, "steps": [{"to": "cloth", "do": "way_sort", "t": [18, 30]}]},
	"way_chat": {"w": 1.6, "h": [5.0, 20.0], "again": 0.2, "key": "word", "steps": [{"to": "one", "do": "talk", "t": [16, 30]}]},
	"way_look": {"w": 0.4, "h": [5.0, 20.0], "again": 0.8, "steps": [{"to": "outlook", "do": "look", "t": [4, 7]}]},
	# ---- the goat girl
	"way_lean": {"w": 1.8, "wet": 1.6, "h": [5.0, 20.0], "again": 0.2, "key": "herd", "steps": [{"to": "outlook", "load": "way_crook", "do": "lean", "t": [20, 34]}]},
	"way_goes": {"w": 1.2, "wet": 1.0, "h": [5.0, 20.0], "again": 0.2, "key": "herd", "steps": [
		{"to": "herd", "load": "way_crook", "do": "lean", "t": [7, 12]},
		{"to": "herd", "by": "last", "other": true, "load": "way_crook", "do": "lean", "t": [7, 12]}]},
	"way_flute": {"w": 1.7, "h": [7.0, 20.0], "again": 0.6, "key": "tune", "steps": [{"to": "rock", "load": "way_crook", "do": "flute", "t": [26, 44]}]},
	"way_flower": {"w": 0.8, "h": [6.0, 19.0], "again": 0.8, "steps": [{"to": "flower", "do": "pick", "t": [8, 14]}, {"to": "rock", "do": "bench", "t": [12, 20]}]},
	"way_waves": {"w": 0.6, "h": [7.0, 18.0], "again": 1.6, "steps": [{"to": "outlook", "do": "lookout", "t": [5, 8]}, {"to": "outlook", "same_as": 0, "do": "wave", "t": [3, 5]}]},
	"way_cup": {"w": 0.5, "wet": 0.3, "h": [6.0, 19.0], "again": 1.8, "key": "meal", "steps": [{"to": "rock", "do": "eat_bowl", "t": [16, 26]}]},
	# ---- the shepherd, and the herder in the snow
	"way_count": {"w": 1.0, "wet": 0.8, "h": [5.0, 20.0], "again": 1.1, "key": "herd", "steps": [
		{"to": "outlook", "do": "point", "t": [3, 4]}, {"to": "outlook", "same_as": 0, "do": "lookout", "t": [6, 9]}, {"to": "outlook", "same_as": 0, "do": "scratch", "t": [3, 4]}]},
	"way_carve": {"w": 0.9, "h": [7.0, 18.0], "again": 1.6, "key": "whittle", "steps": [{"to": "rock", "load": "way_crook", "do": "whittle", "t": [26, 42], "leave": "shavings"}]},
	"way_dog": {"w": 0.6, "wet": 0.5, "h": [5.0, 20.0], "again": 1.0, "steps": [{"to": "rock", "load": "way_crook", "do": "bench", "t": [18, 30]}]},
	"way_tea": {"w": 0.9, "wet": 0.9, "h": [5.0, 21.0], "again": 2.0, "key": "pot", "steps": [{"to": "pot", "do": "stir", "t": [14, 22], "leave": "steam"}]},
	"way_warms": {"w": 1.0, "wet": 1.0, "eve": 1.6, "h": [5.0, 21.0], "again": 1.2, "steps": [{"to": "sledge", "do": "warm_sit|bench", "t": [22, 38]}, {"to": "sledge", "same_as": 0, "do": "eat_bowl", "t": [16, 24], "maybe": true}]},
	"way_feed_snow": {"w": 0.8, "wet": 0.6, "h": [7.0, 18.0], "again": 1.4, "steps": [{"to": "herd", "do": "pick|weed", "t": [7, 11]}, {"to": "herd", "by": "last", "other": true, "load": "way_crook", "do": "lean", "t": [8, 12]}]},
	# ---- the eel fisher
	"way_eels": {"w": 3.0, "wet": 3.0, "h": [4.0, 20.0], "again": 0.0, "twice": true, "steps": [
		{"to": "mud", "load": "way_fork", "do": "way_eel", "t": [22, 36]},
		{"to": "mud", "by": "last", "other": true, "load": "way_fork", "do": "way_eel", "t": [18, 30]},
		{"to": "basket", "load": "way_fork", "do": "pick|weed", "t": [5, 7], "maybe": true}]},
	"way_pots": {"w": 0.8, "wet": 0.6, "h": [6.0, 19.0], "again": 1.8, "steps": [{"to": "pots", "do": "weed", "t": [12, 20]}]},
	"way_twine": {"w": 0.9, "h": [6.0, 19.0], "again": 1.6, "steps": [{"to": "stool", "do": "twine", "t": [28, 44]}]},
	"way_reeds": {"w": 0.5, "wet": 0.8, "h": [5.0, 20.0], "again": 1.2, "steps": [{"to": "mud", "load": "way_fork", "do": "brow", "t": [3, 4]}, {"to": "mud", "same_as": 0, "do": "sky", "t": [5, 7]}]},
	# ---- the skald
	"way_lyre": {"w": 2.0, "h": [8.0, 19.0], "again": 0.4, "key": "tune", "steps": [{"to": "logs", "do": "lyre", "t": [30, 50]}, {"to": "logs", "same_as": 0, "do": "bench", "t": [10, 16]}]},
	"way_verse": {"w": 1.4, "h": [8.0, 19.0], "again": 0.5, "steps": [{"to": "logs", "do": "tell", "t": [16, 28]}, {"to": "logs", "same_as": 0, "do": "lyre", "t": [16, 26]}]},
	"way_nap": {"w": 0.7, "h": [11.0, 17.0], "again": 2.0, "steps": [{"to": "logs", "do": "doze", "t": [36, 60]}]},
	"way_paces": {"w": 1.0, "h": [8.0, 19.0], "again": 0.6, "steps": [
		{"to": "pace", "do": "sky", "t": [4, 6]}, {"to": "pace", "by": "last", "other": true, "do": "scratch", "t": [3, 4]}, {"to": "pace", "by": "last", "other": true, "do": "point", "t": [3, 4], "maybe": true}]},
	# ---- the charcoal burner
	"way_patch": {"w": 1.8, "wet": 0.8, "h": [5.4, 20.0], "again": 0.7, "steps": [
		{"to": "turf", "hold": "spade", "do": "dig", "t": [14, 24], "talk": false},
		{"to": "heap", "hold": "spade", "do": "way_pat", "t": [12, 20]},
		{"to": "heap", "by": "last", "other": true, "hold": "spade", "do": "way_pat", "t": [8, 14], "maybe": true}]},
	"way_round": {"w": 1.2, "wet": 1.0, "eve": 1.0, "h": [0.0, 24.0], "again": 0.8, "steps": [
		{"to": "heap", "do": "look", "t": [3, 5]},
		{"to": "heap", "by": "last", "other": true, "do": "warm", "t": [5, 8]},
		{"to": "heap", "by": "last", "other": true, "do": "look", "t": [3, 5], "maybe": true}]},
	"way_ear": {"w": 0.9, "h": [6.0, 20.0], "again": 1.6, "steps": [{"to": "heap", "do": "way_hark", "t": [8, 13]}]},
	"way_doze": {"w": 1.5, "eve": 0.6, "h": [10.0, 21.4], "again": 1.2, "steps": [{"to": "stool", "do": "doze", "t": [36, 60]}]},
	"way_brew": {"w": 0.8, "wet": 0.6, "h": [5.4, 20.0], "again": 2.6, "key": "pot", "steps": [{"to": "pot", "do": "stir", "t": [16, 26], "leave": "steam"}]},
	# ---- wood
	"way_wood": {"w": 1.0, "h": [6.6, 18.2], "again": 1.8, "key": "split", "steps": [
		{"to": "block", "do": "split", "t": [20, 34], "leave": "chips", "talk": false},
		{"to": "pile", "by": "last", "load": "firewood", "do": "stack", "t": [6, 9]}]},
	"way_fell": {"w": 3.0, "h": [6.0, 18.0], "again": 0.0, "twice": true, "key": "fell", "steps": [
		{"to": "trunk", "do": "way_chop", "t": [22, 36], "leave": "chips", "talk": false},
		{"to": "way_off", "do": "sky", "t": [5, 8]}]},
	"way_trees": {"w": 1.0, "h": [6.0, 18.0], "again": 0.8, "steps": [{"to": "bark", "do": "way_hand", "t": [9, 15]}]},
	"way_limb": {"w": 3.0, "h": [6.0, 18.0], "again": 0.0, "twice": true, "key": "split", "steps": [
		{"to": "limbs", "do": "way_limb", "t": [18, 30], "leave": "chips", "talk": false},
		{"to": "limbs", "by": "last", "other": true, "do": "way_limb", "t": [14, 24], "leave": "chips", "maybe": true, "talk": false},
		{"to": "lops", "load": "sticks", "do": "set_down", "t": [1.4, 2.0], "maybe": true}]},
	"way_pause": {"w": 0.9, "h": [8.0, 18.0], "again": 1.4, "key": "meal", "steps": [{"to": "logs", "do": "eat_bowl", "t": [18, 30]}]},
	"way_eyes": {"w": 0.6, "h": [6.4, 18.0], "again": 1.0, "steps": [{"to": "way_off", "do": "brow", "t": [3, 4]}, {"to": "way_off", "same_as": 0, "do": "sky", "t": [5, 8]}]},
}

static var rows := {}

## The rows as src/errand.gd can run them today: of "pick|weed" the first where there is such a movement by now, else the other.
static func laid() -> Dictionary:
	if rows: return rows
	for n: String in ROWS:
		var r: Dictionary = ROWS[n].duplicate(true)
		for s: Dictionary in r.steps:
			if s.has("do"): s.do = _either(s.do, func(w: String) -> bool: return Ways.DO.has(w) or Doings.has(w))
			if s.has("load"): s.load = _either(s.load, func(w: String) -> bool: return Ways.LOAD.has(w) or Doings.has_load(w))
		rows[n] = r
	return rows

static func _either(s: String, there: Callable) -> String:
	var L := s.split("|")
	for w in L: if there.call(w): return w
	return L[-1]
