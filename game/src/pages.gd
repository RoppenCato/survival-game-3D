class_name Pages
extends RefCounted
## What the book holds of people, places, beasts and fish (Robin, the night of 2026-12-29: "Places Tab could have a little picture of the place from the map", "Beasts should have pictures"). A page: {id, tab, title, under:
## the small line beneath it, text, opens: what has to have happened (Quests.met), of: which water it belongs to, at: the place he lives in or it stands on}. Those of chapters 0 and 1 are written out in
## game/text/book.json; the south's and the north's are made here of what the lore says of them in game/text/waters.json. How it looks: src/ui/book.gd and src/ui/lore.gd; docs/state/menus.md.

## The places of the other waters that have a page: not every ward and quay, and no island beside the one village on it.
const AT := ["akkerey", "steinborg", "inn", "church", "humleby", "epleton", "sildevik", "tarwick", "skarvik", "alderholt", "kirkholm", "havrestad", "torgnes", "vesterborg",
	"kaldey", "skuggafjord", "skuggaby", "stair", "hetta", "rimfonn", "hut", "kobbey", "vrakey", "vardey"]
const IN := {"quay": "steinborg", "undergate": "steinborg", "overgate": "steinborg", "silverhall": "steinborg", "warmhall": "stair", "redhall": "stair", "icehall": "stair", "thirdstair": "stair"}      ## what lies within another shows that one
const HEAD := {"head": "Head of Skuggaby"}
## The beasts: under what name they are counted when they fall (`fell`), and are cut up or broken (`cut`), and which table says what they give.
const BEAST := {"boar": {"fell": "boar", "cut": "boar"}, "deer": {"fell": "deer", "cut": "deer"}, "wolf": {"fell": "wolf", "cut": "wolf"}, "reindeer": {"cut": "reindeer"}, "old-man": {"fell": "oldman"},
	"brute": {"fell": "brute", "stone": "brute"}, "crawler": {"fell": "crawler", "stone": "crawler"}, "jutul": {"fell": "jutul", "stone": "jutul"}, "thurs": {"fell": "thurs", "stone": "thurs"}, "old": {}}
## The fish: a page for each kind he has had in his hands. Under which heading, and where each stands, in words (Fishes.KIND.at).
const SEA := ["herring", "flounder", "cod", "garfish", "turbot", "ling"]
const WET := {"sea": "The sea", "sweet": "Lakes and rivers"}
const STANDS := {"reeds": "reeds", "stones": "stones", "sand": "sand", "deep": "deep water", "lake": "lakes", "river": "rivers", "mouth": "river mouths", "high": "cold lakes", "ice": "under the ice"}
const NEAR := 26.0               ## so near he has met it, when it is in the picture

static var _all := []

static func all() -> Array:
	if _all: return _all
	for p: Dictionary in Text.file("book").pages:
		var q := p.duplicate()
		q.of = Waters.HOME if not p.has("of") else p.of
		_all.append(q)
	var W := Text.file("waters")
	var home := _all.map(func(p: Dictionary) -> String: return p.id)
	for id: String in AT:
		var q: Dictionary = W.places[id]
		_all.append({"id": "place." + id, "tab": "places", "title": q.name, "under": str(q.kind).capitalize(), "text": q.under, "opens": {"any": ["seen:" + id, "landed:" + id]}, "of": q.water})
	for q: Dictionary in W.people:
		if not q.get("about") or "person." + q.id in home: continue
		var at: String = IN.get(q.at, q.at)
		_all.append({"id": "person." + q.id, "tab": "people", "title": q.get("title", q.name), "under": HEAD.get(q.calling, str(q.calling).capitalize()), "text": q.about, "who": q.id, "opens": "raided:" + at, "of": W.places[q.at].water, "at": at})
	for q: Dictionary in W.trolls:
		var under: String = str(q.who).left(1).to_upper() + str(q.who).substr(1)
		if q.at == "warmhall": _all.append({"id": "person." + q.id, "tab": "people", "title": q.name, "under": under, "text": q.about, "who": q.id, "opens": "raided:-", "of": "north", "at": "stair"})
		else: _all.append({"id": "beast." + q.id, "tab": "beasts", "title": q.name, "under": under, "text": q.about, "opens": {"any": ["met:" + q.id, "seen:" + q.id, "killed:" + q.id]}, "of": "north"})
	for k: String in Fishes.ORDER: _all.append({"id": "fish." + k, "tab": "fish", "title": Fishes.title(k), "under": stands(k), "text": Text.lines("line.fish." + k)[0], "opens": null, "of": "sea" if k in SEA else "sweet"})
	return _all

## Where it stands, the two it likes best: "Reeds and lakes".
static func stands(kind: String) -> String:
	var at: Dictionary = Fishes.KIND[kind].at
	var L := at.keys()
	L.sort_custom(func(a: String, b: String) -> bool: return at[a] > at[b])
	var o: String = STANDS[L[0]] + (" and " + STANDS[L[1]] if L.size() > 1 and at[L[1]] > 0.3 * at[L[0]] else "")
	return o.left(1).to_upper() + o.substr(1)

static func one(id: String) -> Dictionary:
	for p: Dictionary in all(): if p.id == id: return p
	return {}

static var _known := []
static var _known_at := []

## Those he has come upon. Asked many times while the book is laid out: made out once a frame.
static func known() -> Array:
	var now := [Engine.get_process_frames(), Play.S.did.size(), Play.S.held.size(), Play.S.fish.size()]
	if now == _known_at: return _known
	_known_at = now
	var talked := {}
	for d: String in Play.S.did:
		if d.begins_with("talk:") or d.begins_with("spoke:") or d.begins_with("met:"): talked[d.get_slice(":", 1)] = 1
	_known = all().filter(func(p: Dictionary) -> bool: return Play.S.fish.has(short(p)) if p.tab == "fish" else p.has("who") and talked.has(p.who) or Quests.met(p.opens))
	return _known

static func knows(id: String) -> bool: return known().any(func(p: Dictionary) -> bool: return p.id == id)

static func short(p: Dictionary) -> String: return p.id.get_slice(".", 1)

## Where its picture lies.
static func picture(p: Dictionary) -> String:
	var n := short(p)
	match p.tab:
		"people": return "res://ui/portrait/%s.png" % n
		"places": return "res://ui/place/%s.webp" % n
		"fish": return "res://ui/fish/%s.png" % n
	return "res://ui/beast/%s.png" % n

## Which of those he knows live there.
static func living(place: String) -> Array: return known().filter(func(p: Dictionary) -> bool: return p.tab == "people" and p.get("at", "") == place)

## How many he has brought down.
static func felled(p: Dictionary) -> int:
	var b: Dictionary = BEAST.get(short(p), {})
	return int(Play.S.did.get("killed:" + b.get("fell", "-"), 0))

## What it gives, once he has had it from one: {thing: how many}.
static func gives(p: Dictionary) -> Dictionary:
	var b: Dictionary = BEAST.get(short(p), {})
	if b.has("cut") and Play.S.did.has("butchered:" + b.cut): return Data.items().CUTS[b.cut]
	if b.has("stone") and Play.S.did.has("looted:" + b.stone): return Trolls.IN_STONE.get(b.stone, {})
	if short(p) == "old-man" and (Play.S.held.has("bearPelt") or Play.S.held.has("bearHeart")): return Data.items().CUTS.bear
	return {}

## Somebody he speaks with (Ch2.words), and once a second whatever beast stands before him.
static func meet(id: String) -> void: if not Play.S.did.has("met:" + id): Play.did("met:" + id)

static func look_round() -> void:
	var eye: Camera3D = Main.it.get_viewport().get_camera_3d()
	if eye == null or Grounds.on() or Arena.here: return
	for b: Foe in Beasts.list:
		if not b.alive or b.d > NEAR * (2.5 if b.k in ["thurs", "old"] else 1.0): continue
		var k := Butchery.kind(b)
		if BEAST.has(k) and not Play.S.did.has("met:" + k) and eye.is_position_in_frustum(b.p + Vector3(0, 0.6, 0)): meet(k)
