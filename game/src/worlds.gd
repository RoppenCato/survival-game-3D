class_name Worlds
extends RefCounted
## Which home water a new game gets. The same one again, unless a new one is asked for where the game is begun (Robin, 2027-01-01: "i think we should keep this world im playing at (even when i restart) ... New worlds should be a
## choice"). A new one (docs/generated-home.md; how is mine) is drawn from a stock of worlds made out of numbers and played through beforehand (data/stock.json, tools/world/stock.py), for a world is some minutes' work to make and has to be tried. The one that has always stood is one of them. Never one that
## another of the three games has, and of the others the one that is longest ago. A game keeps its world in its save ("world").

const STOCK := "res://data/stock.json"
const ALWAYS := ""              ## the one that has always stood (data/home)

static func there(w: String) -> bool: return w == ALWAYS or FileAccess.file_exists("%shome%s/home.json.gz" % [Waters.DIR, w])

## What a world is called where it is chosen: its seed.
static func said(w: String) -> String: return "The first" if w == ALWAYS else w

static func stock() -> Array:
	var a: Array = JSON.parse_string(FileAccess.get_file_as_string(STOCK)) if FileAccess.file_exists(STOCK) else []
	return ([ALWAYS] + a.map(func(n: Variant) -> String: return str(int(n)))).filter(there)

## in_use: the worlds of the other games; had: those drawn before, the latest last.
static func pick(from: Array, in_use: Array, had: Array) -> String:
	var L := from.filter(func(w: String) -> bool: return not w in in_use)
	if L.is_empty(): L = from
	var never := L.filter(func(w: String) -> bool: return not w in had)
	if never: return never.pick_random()
	L.sort_custom(func(a: String, b: String) -> bool: return had.rfind(a) < had.rfind(b))
	return L[0]

## asked: the very one he wants, by its seed (the first one is ""); null: any.
static func draw(slot: int, asked: Variant = null) -> String:
	var in_use := []
	for n: int in [1, 2, 3]:
		var d: Variant = Play.read(n) if n != slot else null
		if d: in_use.append(str(d.get("world", "")))
	var c := ConfigFile.new()
	c.load(UI.CFG)
	var had: Array = c.get_value("worlds", "had", [ALWAYS])      # whoever has played before this has had the first one
	var w: String = asked if asked != null and asked in stock() else pick(stock(), in_use, had)
	had.erase(w)
	had.append(w)
	c.set_value("worlds", "had", had)
	if Play.keep: c.save(UI.CFG)
	return w
