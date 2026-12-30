class_name Trade
extends RefCounted
## Buying and selling for silver (chapter 2). A merchant is plain data: what he has, how many, what he wants, and a few rare things of which some lie out by turns. `Trade.open(id)` lays the board out
## (src/ui/market.gd); ids as in game/text/waters.json. A price is what a thing is worth in WORTH; he gives a share of that for what he wants, and nothing for the rest, and says so by leaving it unpriced.
## In the save: Play.S.trade[id] = {day: when it was last filled, left: {thing: how many}}.
## The numbers are mine, measured so that a raid's silver buys one good thing, not all of them (docs/state/arms.md).

## In silver, for one; under one: so many go for a piece of silver (LOT).
const WORTH := {
	"wood": 0.1, "stone": 0.1, "fiber": 0.1, "flint": 0.5, "leather": 2, "sinew": 2, "antler": 3, "salt": 2, "rope": 3, "flax": 0.5, "elmWood": 0.5, "timber": 2, "sailcloth": 6, "wolfPelt": 6, "bearPelt": 40,
	"copperOre": 3, "copperBar": 7, "ironBar": 10, "charcoal": 0.5, "rivet": 1, "tar": 1, "wolfBlood": 6,
	"apple": 1, "berries": 0.2, "mushroom": 0.5, "angelica": 1, "roseroot": 2, "fish": 1, "boarMeat": 1, "venison": 1, "meat": 2, "roastBoar": 2, "roastVenison": 2, "cookedMeat": 3, "grilledFish": 2, "smokedFish": 3,
	"boarStew": 5, "venisonBerries": 5, "angelicaBroth": 4, "fishSoup": 5, "healingDrink": 8, "leafRoast": 5, "reindeerStew": 7, "berryDrink": 2, "roseTea": 6, "cider": 6, "hotBerry": 6, "boarApples": 7, "amberNecklace": 45,
	"arrow": 0.1, "flintArrow": 0.3, "ironArrow": 1, "bodkinArrow": 1.5,
	"woodSword": 1, "stoneAxe": 1, "stonePick": 1, "stoneSpear": 1, "flintAxe": 3, "flintPick": 3, "flintSpear": 3, "throwAxe": 0.5, "cudgel": 1, "bow": 3, "elmBow": 12, "hornBow": 45,
	"ironSword": 40, "raidAxe": 30, "raidSpear": 28, "copperAxe": 22, "copperPick": 22, "ironPick": 34, "plainSword": 60, "waveSword": 150, "jarlSword": 320, "seax": 34, "shortSeax": 24, "beardedAxe": 40, "daneAxe": 75,
	"broadSpear": 52, "longSpear": 44, "javelin": 6, "ironMace": 48, "maul": 95, "morningStar": 85, "longSword": 180, "crossbow": 160,
	"beltPouch": 12, "clothSack": 18, "handleBag": 70, "shield": 5, "paintShield": 28, "ironShield": 60, "hideShield": 40, "quiver": 9, "tunic": 11, "trousers": 10, "shoes": 9, "wolfHood": 14, "wolfTunic": 26, "wolfCloak": 20, "bearCape": 90,
	"cloth": 3, "reindeerHide": 6, "trollHide": 30, "trollTooth": 14, "tusk": 9, "wolfFang": 5, "heartBone": 14, "tuskDagger": 13, "fangNecklace": 17, "ironCap": 22, "nasalHelm": 34, "spectacleHelm": 55, "crestedHelm": 160, "jarlHelm": 200, "woolHood": 9, "reindeerHood": 18, "paddedCoat": 34, "lamellarCoat": 48, "mailShirt": 90,
	"mailCoat": 150, "jarlCoat": 340, "reindeerCoat": 46, "trollCoat": 180, "boundLegs": 14, "highBoots": 16, "furBoots": 20, "bracers": 17, "furGloves": 10, "woolCloak": 22, "jarlCloak": 120}

const SHARE := 0.5            ## what he pays of a thing's worth
const DAYS := 2.0             ## a shelf is full again after so many days
const TURN := 3               ## and other rare things lie out

## dear: {thing: what he asks for one}, where it is not what the thing is worth: Oddny's two apples have come all the way from the south (Wayne, QA: twenty minutes of sailing for Mosa's one); what is dear there is not bought there.
## sells: {thing: how many when the shelf is full}; rare: of these `out` lie there at a time; wants: what he buys.
const WHO := {
	"skjalm": {"sub": "Arms", "sells": {"ironArrow": 60, "javelin": 9, "shortSeax": 2, "seax": 2, "raidAxe": 2, "raidSpear": 2, "ironSword": 2, "paintShield": 2, "ironCap": 2}, "out": 3,
		"rare": ["crestedHelm", "nasalHelm", "mailShirt", "longSword", "crossbow", "morningStar", "waveSword", "bodkinArrow", "daneAxe"],
		"wants": ["arms", "shields", "wolfPelt", "bearPelt", "trollHide", "trollTooth", "tusk", "wolfFang", "heartBone"]},
	"estrid": {"sub": "Cloth", "sells": {"cloth": 24, "sailcloth": 6, "leather": 20, "flax": 40, "woolHood": 2, "boundLegs": 1, "woolCloak": 1, "handleBag": 2}, "out": 1, "rare": ["paddedCoat", "highBoots", "wolfCloak"], "wants": ["worn", "leather", "wolfPelt", "bearPelt", "trollHide", "flax", "sailcloth"]},
	"bodil": {"sub": "Food", "sells": {"apple": 24, "smokedFish": 8, "salt": 20, "boarStew": 4, "cider": 6, "mushroom": 12}, "out": 1, "rare": ["healingDrink", "boarApples", "roseTea"], "wants": ["food", "raw", "salt"]},
	"eadric": {"sub": "Smith's gear", "sells": {"ironBar": 16, "copperBar": 12, "charcoal": 40, "copperAxe": 1, "copperPick": 1}, "out": 1, "rare": ["ironPick", "beardedAxe", "ironMace"],
		"wants": ["copperOre", "copperBar", "ironBar", "charcoal", "arms", "antler"]},
	"palne": {"sub": "Ship's fittings", "sells": {"rope": 12, "sailcloth": 12, "timber": 24, "salt": 20, "ironBar": 4, "rivet": 40, "tar": 16}, "out": 1, "rare": ["elmWood"], "wants": ["rope", "sailcloth", "timber", "salt", "elmWood", "smokedFish"]},
	"oddny": {"sub": "For the trolls", "sells": {"reindeerHide": 12, "copperOre": 30, "hideShield": 1, "furGloves": 1, "furBoots": 1, "mushroom": 20, "wolfPelt": 6, "apple": 2}, "dear": {"apple": 8}, "out": 1, "rare": ["reindeerCoat", "bearPelt", "roseroot", "reindeerHood"], "wants": ["food", "raw", "antler", "salt", "flax"]}}

static var last := ""         ## who was last open

static func who(id: String) -> Dictionary: return WHO.get(id, {})

static func called(id: String) -> String:
	for p: Dictionary in Text.file("waters").get("people", []): if p.get("id") == id: return p.name
	return id.capitalize()

static func open(id: String) -> void:
	if not WHO.has(id): return
	last = id
	fill(id)
	var s := _of(id)
	var q = Folk.by_name(called(id))
	if q != null and not s.has("at"):      # from now on his shop is on the map
		s.at = [snappedf(q.x, 0.1), snappedf(q.z, 0.1)]
		s.of = Waters.now
	UI.open("market", id)

## The shops he has been in, for the maps: {ware: what stands for it, x, z, name}.
const STANDS_FOR := {"skjalm": "ironSword", "estrid": "cloth", "bodil": "apple", "eadric": "ironBar", "palne": "rope", "oddny": "reindeerHide"}
static func shops() -> Array:
	var T: Dictionary = Play.S.get("trade", {})
	return T.keys().filter(func(id: String) -> bool: return T[id].has("at") and T[id].get("of") == Waters.now).map(func(id: String) -> Dictionary:
		return {"ware": STANDS_FOR.get(id, "silver"), "x": T[id].at[0], "z": T[id].at[1], "name": "%s, %s" % [called(id), str(who(id).get("sub", "")).to_lower()], "over": true})

# ---- the shelf ----

static func _of(id: String) -> Dictionary: return Play.S.get_or_add("trade", {}).get_or_add(id, {"day": -99.0, "left": {}})

static func today() -> float: return float(Play.S.day.n) + float(Play.S.day.t) / 24.0

## The rare things that lie out these days: other ones every third day, each merchant by his own count.
static func out(id: String) -> Array:
	var W := who(id)
	var r: Array = W.get("rare", [])
	if r.is_empty(): return []
	var from := (int(Play.S.day.n) / TURN + id.length()) * int(W.out)
	return range(int(W.out)).map(func(i: int) -> String: return r[(from + i) % r.size()])

static func full(id: String, it: String) -> int:
	return int(who(id).sells.get(it, 1 if worth(it) >= 5.0 else 20))

## What has come in since he was here last.
static func fill(id: String) -> void:
	var s := _of(id)
	var part := clampf((today() - float(s.day)) / DAYS, 0.0, 1.0)
	var turn := int(Play.S.day.n) / TURN
	for it: String in wares(id):
		var rare: bool = not who(id).sells.has(it)
		if not s.left.has(it) or rare and s.get("turn", -1) != turn: s.left[it] = full(id, it)
		elif part > 0.25: s.left[it] = mini(full(id, it), int(s.left[it]) + maxi(1, roundi(full(id, it) * part)))      # of a thing he has one of, one: rounded down it never came back to one who looks in each day
	if part > 0.25: s.day = today()
	s.turn = turn
	if int(s.get("back_day", -1)) != int(Play.S.day.n): s.erase("back")

static func _stock(id: String) -> Array: return who(id).sells.keys().filter(func(it: String) -> bool: return Keeps.sells(id, it)) + out(id)
static func wares(id: String) -> Array: return _stock(id) + _back(id).keys()

static func left(id: String, it: String) -> int: return int(_back(id).get(it, _of(id).left.get(it, 0)))

## What he has been sold today and does not deal in himself: it lies out at the end of the board for just what he gave, so that a slip of the finger does not cost a man his axe. {thing: how many}, the last four kinds.
const BACK := 4
static func _back(id: String) -> Dictionary: return _of(id).get("back", {})

# ---- what it costs ----

static func worth(it: String) -> float: return float(WORTH.get(it, 0.0))

## So many change hands at a time: cheap things go by the handful.
static func lot(it: String) -> int:
	var w := worth(it)
	if it in Goods.ARROWS: return 10
	if w > 0.0 and w < 1.0: return 10 if w <= 0.5 else 5
	return 1

static func price(it: String) -> int: return maxi(1, roundi(worth(it) * lot(it)))

## The same for one merchant's board: what he was sold today goes back as it came.
static func lot_of(id: String, it: String) -> int: return int(offer(it).n) if _back(id).has(it) else lot(it)
static func price_of(id: String, it: String) -> int: return int(offer(it).s) if _back(id).has(it) else int(who(id).get("dear", {}).get(it, price(it)))

static func _is(it: String, kind: String) -> bool:
	var I: Dictionary = Play.ITEM[it]
	match kind:
		"arms": return I.has("hand") and not I.hand in ["rod", "torch"] or it in Goods.ARROWS
		"shields": return I.get("gear") == "shield"
		"worn": return I.has("gear") and not I.gear in ["shield", "quiver"]
		"food": return I.has("food")
		"raw": return I.has("raw")
	return it == kind

static func wants(id: String, it: String) -> bool:
	return it != "silver" and worth(it) > 0.0 and not Play.ITEM[it].get("keep", false) and not who(id).get("dear", {}).has(it) and who(id).wants.any(func(k: String) -> bool: return _is(it, k))

## What he gives for how many: {n, s}. Nothing under one piece of silver is weighed: then more of them are asked for at a time.
static func offer(it: String) -> Dictionary:
	var each := worth(it) * SHARE
	var n := 1 if each >= 1.0 else ceili(1.0 / each)
	return {"n": n, "s": maxi(1, floori(each * n + 0.01))}

# ---- the deal itself: "" when it is done, or why not: "poor", "full", "gone", "few" ----

static func buy(id: String, it: String, times := 1) -> String:
	var why := ""
	for i in times:
		var n := mini(lot_of(id, it), left(id, it))
		if n < 1: why = "gone"
		elif Play.count("silver") < price_of(id, it): why = "poor"
		elif not _fits(it, n): why = "full"
		if why: return "" if i > 0 else why
		Play.spend("silver", price_of(id, it))
		if not _back(id).has(it): _of(id).left[it] = left(id, it) - n
		elif left(id, it) > n: _of(id).back[it] = left(id, it) - n
		else: _of(id).back.erase(it)
		Play.give(it, n, true)
	Play.did("bought:" + it, times)
	return ""

static func sell(id: String, it: String, times := 1) -> String:
	var o := offer(it)
	for i in times:
		if not wants(id, it) or Play.count(it) < o.n: return "" if i > 0 else "few"
		Play.spend(it, o.n)
		Play.give("silver", o.s, true)
		var s := _of(id)
		if it in _stock(id): s.left[it] = int(s.left.get(it, 0)) + int(o.n)      # and it can be had back
		else:
			var b: Dictionary = s.get_or_add("back", {})
			var had: int = int(b.get(it, 0))
			b.erase(it)
			b[it] = had + int(o.n)
			if b.size() > BACK: b.erase(b.keys()[0])
			s.back_day = int(Play.S.day.n)
	Play.did("sold:" + it, times)
	return ""

static func _fits(it: String, n: int) -> bool:
	if it in Goods.ARROWS: return true
	var room := 0
	for s: Variant in Play.S.slots: room += int(Play.ITEM[it].max) if s == null else maxi(0, int(Play.ITEM[it].max) - int(s.n)) if s.it == it else 0
	return room >= n
