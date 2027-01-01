class_name Text
extends RefCounted
## The words of the game, as Lorne, LD writes them (game/text/*.json): what people say, the quests, the book, the interface.

static var _files := {}
static var _of := ""            ## the world they are read for: its places have names of their own (Spots.told)

static func file(name: String) -> Dictionary:
	if _of != Waters.world:
		_of = Waters.world
		_files.clear()
	if not _files.has(name):
		var path := "res://text/%s.json" % name
		var d = JSON.parse_string(Spots.told(FileAccess.get_file_as_string(path))) if FileAccess.file_exists(path) else null
		_files[name] = d if d is Dictionary else {}
	return _files[name]

## What is said in a situation: the lines in their order, with the slots filled ({name}, {place}, {lack}, {dead}).
static func lines(id: String, slots := {}) -> Array:
	var d := file("lines")
	var a: Array = d.get("lines", d).get(id, [])
	if a.is_empty(): push_warning("no words for " + id)
	var into := {"name": Play.S.get("name", "")}
	into.merge(slots, true)
	return a.map(func(s): return str(s).format(into))
