class_name Satchels
extends RefCounted
## The bags he hangs on himself besides the one he always has (Robin, 2026-12-29: "You can have more bags in slots. These are equipped in the character panel", as in World of Warcraft).
## His own bag is the first Play.SLOTS places of S.slots, the bar of six the top row of it. Each bag hung on adds its own places after those, in the order they hang (S.bags), so that everything that looks through
## S.slots finds what lies in them without knowing of bags. A bag is taken off only when what lies in it finds room in the others.

const PLACES := 4
const ITEM := {      # holds: how many places (the pouch four: Robin, 2026-12-29; the sack six: Robin, 2026-12-30, "Sailcloth sack needs nerfed, make it 6 slot"; it was twelve). Which bags there are, what the others hold and what they cost: mine
	"beltPouch": {"n": "Belt pouch", "max": 1, "holds": 4, "model": "beltPouch"},
	"clothSack": {"n": "Sailcloth sack", "max": 1, "holds": 6, "model": "clothSack"},
	"handleBag": {"n": "Merchant's bag", "max": 1, "holds": 20, "model": "handleBag"}}
const ONCE := {"beltPouch": 6, "clothSack": 12, "handleBag": 18}      ## how many places a bag had until 2026-12-29: a save from then has so many (take_over)
const SACK := 12      ## and a sack until 2026-12-30
const RECIPES := [{"it": "beltPouch", "c": {"leather": Goods.LEATHER, "sinew": 1}, "key": "leather"},
	{"it": "clothSack", "c": {"sailcloth": 2, "rope": 1}, "at": "loom", "key": "sailcloth"}]

# ---- what a bag is for (Robin, 2026-12-29: "you mouse1 the puch when it is equipped and you get a select menu where you can choose different kinds of items ... so you can make the sort button automatically
# sort to the pouches"). Play.S.bag_for: for each peg the kinds chosen, none: anything. A bag taken off forgets it. ----

## The kinds, each thing in one of them and no more (which is in which: mine). What is not named here goes by what it is (kind).
const KINDS := {
	"timber": ["Wood and stone", ["wood", "elmWood", "timber", "stone", "flint"]],
	"food": ["Food", ["salt"]],
	"beast": ["Hides and meat", ["leather", "sinew", "antler", "wolfPelt", "bearPelt", "reindeerHide", "trollHide", "trollTooth", "tusk", "wolfFang", "heartBone", "gudrunHead", "wolfBlood", "bearHeart", "trollHeart"]],
	"plant": ["Plants and cloth", ["fiber", "flax", "roseroot", "rope", "cloth", "sailcloth"]],
	"arms": ["Weapons and armour", ["beardedAxe", "raidAxe", "bolt"]],
	"tool": ["Tools", ["stoneAxe", "flintAxe", "copperAxe", "adze", "hookRope"]],
	"ware": ["Metal and wares", ["copperOre", "copperBar", "ironBar", "charcoal", "silver", "tar", "rivet", "amberNecklace", "fangNecklace", "bell", "thorgunnaKeys", "loomParts", "beltPouch", "clothSack", "handleBag", "hookNotch", "hookTwist"]]}
static var _kinds := {}

static func kind(it: String) -> String:
	if _kinds.is_empty(): for k: String in KINDS: for q: String in KINDS[k][1]: _kinds[q] = k
	if not _kinds.has(it):
		var I: Dictionary = Play.ITEM.get(it, {})
		_kinds[it] = "food" if I.has("food") else "beast" if I.has("raw") else "tool" if I.get("hand", "") in ["pick", "torch", "rod"] else "arms" if I.has("hand") or I.has("gear") or it in Goods.ARROWS else "ware"
	return _kinds[it]

static func meant(k: int) -> Array: return Play.S.bag_for[k] if Play.S.bags[k] else []

## The kinds in words: "wood and stone, food".
static func said(l: Array) -> String: return ", ".join(l.map(func(q: String) -> String: return KINDS[q][0].to_lower()))

## A kind ticked or unticked for the bag on that peg; "" for anything.
static func mean(k: int, q: String) -> void:
	var l: Array = Play.S.bag_for[k]
	if q == "": l.clear()
	elif q in l: l.erase(q)
	else:
		l.append(q)
		l.sort_custom(func(a: String, b: String) -> bool: return KINDS.keys().find(a) < KINDS.keys().find(b))
	UI.dirty()

## Into which places a thing goes, in this order: [those of the bags meant for it, his own and the bags for anything, those meant for something else]. The bar of six is in none.
static func ways(it: String) -> Array:
	var o := [[], range(6, Play.SLOTS), []]
	for k in PLACES:
		if size(k) == 0: continue
		var l := meant(k)
		o[1 if l.is_empty() else 0 if kind(it) in l else 2].append_array(range(from(k), from(k) + size(k)))
	return o

## What he picks up: the places in the order they are tried, group by group; in each it goes onto its own kind before it takes an empty one. With no bag meant for it the bar comes first for what is held in the
## hand or eaten, last for the rest, as it always was.
static func order(it: String) -> Array:
	var w := ways(it)
	var bar := range(6)
	return [w[0], bar + w[1] + w[2] if Play.ITEM[it].has("hand") or Play.ITEM[it].has("food") else w[1] + w[2] + bar]

## All that lies in those places of L, piled up and in the order of the goods; his bags (bags) with an eye to what each is for: first what has a bag of its own, then the rest.
static func sort(L: Array, of: Array, bags: bool) -> void:
	var pool := {}
	for i: int in of:
		if L[i]: pool[L[i].it] = int(pool.get(L[i].it, 0)) + int(L[i].n)
		L[i] = null
	var all: Array = Play.ITEM.keys()
	var kinds := pool.keys()
	kinds.sort_custom(func(a: String, b: String) -> bool: return all.find(a) < all.find(b))
	for own in [true, false] if bags else [false]:
		for it: String in kinds:
			var w := ways(it) if bags else [[], of, []]
			for i: int in w[0] if own else w[1] + w[2] + w[0]:
				if pool[it] <= 0: break
				if L[i]: continue
				L[i] = {"it": it, "n": mini(int(Play.ITEM[it].max), pool[it])}
				pool[it] -= L[i].n

static func holds(it: Variant) -> int: return int(Play.ITEM[it].get("holds", 0)) if it and Play.ITEM.has(it) else 0

static func hung() -> Array: return Play.S.bags

## Where the places of the k-th begin, and how many they are.
static func from(k: int) -> int:
	var n := Play.SLOTS
	for i in k: n += holds(Play.S.bags[i])
	return n

static func size(k: int) -> int: return holds(Play.S.bags[k])

static func whole() -> int: return from(PLACES)

## Which bag a place of S.slots is in; -1 his own.
static func of(i: int) -> int:
	for k in PLACES: if size(k) and i >= from(k) and i < from(k) + size(k): return k
	return -1

## Hung on: from place i of what he carries, onto peg k, or the first that is free, or in the stead of a smaller one. True when it hangs.
static func hang(i: int, k := -1) -> bool:
	var s: Variant = Play.S.slots[i]
	if s == null or holds(s.it) == 0: return false
	if k < 0:
		k = Play.S.bags.find(null)
		if k < 0:
			for j in PLACES: if size(j) < holds(s.it) and (k < 0 or size(j) < size(k)): k = j
			if k < 0:
				UI.note("You have no peg free for it")
				return false
	if of(i) == k: return false      # a bag cannot hang where it lies in it
	var it: String = s.it
	var was: Variant = Play.S.bags[k]
	var lies := _taken_out(k)
	Play.S.slots[i if i < from(k) else i - holds(was)] = null
	Play.S.bags[k] = it      # what the peg's bag was for the larger one in its stead is for too
	var at := from(k)
	for j in holds(it): Play.S.slots.insert(at + j, lies[j] if j < lies.size() else null)
	var over: Array = lies.slice(holds(it))
	if was: over.append({"it": was, "n": 1})
	for q: Dictionary in over:
		var left := Play.stow(q.it, int(q.n))
		if left: Lying.add(q.it, left)
	Snd.say(Fight._either("bag_hang", "take"), 0.6, 0.85)
	Play.did("worn:" + it)
	_moved()
	return true

## Taken off peg k and laid among the rest, or into that place of it. False, and told why, when there is no room.
static func off(k: int, to := -1) -> bool:
	var it: Variant = Play.S.bags[k]
	if it == null: return false
	var a := from(k)
	var n := size(k)
	if to >= a and to < a + n or to >= 0 and Play.S.slots[to] != null: to = -1
	var free := 0
	for i in Play.S.slots.size(): if (i < a or i >= a + n) and Play.S.slots[i] == null: free += 1
	var in_it: Array = Play.S.slots.slice(a, a + n).filter(func(q: Variant) -> bool: return q != null)
	if free < in_it.size() + 1:
		UI.note("Empty it first")
		Snd.say("block", 0.25)
		return false
	if to >= a + n: to -= n
	_taken_out(k)
	Play.S.bags[k] = null
	Play.S.bag_for[k] = []
	if to < 0: to = _free_place()
	Play.S.slots[to] = {"it": it, "n": 1}
	for q: Dictionary in in_it: Play.stow(q.it, int(q.n))
	Snd.say(Fight._either("bag_hang", "take"), 0.5, 1.1)
	_moved()
	return true

## Two pegs changed about, with all that lies in them.
static func change(a: int, b: int) -> void:
	if a == b: return
	var lies := []
	for k in PLACES: lies.append(Play.S.slots.slice(from(k), from(k) + size(k)))
	var x: Variant = Play.S.bags[a]
	Play.S.bags[a] = Play.S.bags[b]
	Play.S.bags[b] = x
	var z: Array = Play.S.bag_for[a]
	Play.S.bag_for[a] = Play.S.bag_for[b]
	Play.S.bag_for[b] = z
	var y: Array = lies[a]
	lies[a] = lies[b]
	lies[b] = y
	Play.S.slots.resize(Play.SLOTS)
	for L: Array in lies: Play.S.slots.append_array(L)
	Snd.say(Fight._either("bag_hang", "take"), 0.5)
	_moved()

static func _free_place() -> int:
	for i in range(6, Play.S.slots.size()): if Play.S.slots[i] == null: return i
	return Play.S.slots.find(null)

## The places of peg k go out of the row; gives back what lay in them.
static func _taken_out(k: int) -> Array:
	var a := from(k)
	var o := []
	for j in size(k):
		var q: Variant = Play.S.slots[a]
		if q: o.append(q)
		Play.S.slots.remove_at(a)
	return o

static func _moved() -> void:
	Play._hand_right()
	Play.wear()
	UI.dirty()

## A save as it was read: only bags there are hang there, and there are as many places as they hold. One from before the bags has its twenty-four and none hung.
## One from when a pouch had six places (anew: false): what lay in the two it has no more goes into an empty place of what he carries, and if there is none it is laid among what his hands were at work with (S.making), which is
## given back to him when the game stands, into the bag or at his feet (Crafting.start). Nothing is lost.
static func take_over(F: Dictionary, anew := true) -> void:
	F.bags.resize(PLACES)
	for k in PLACES: if not (F.bags[k] is String and Play.ITEM.has(F.bags[k]) and Play.ITEM[F.bags[k]].has("holds")): F.bags[k] = null
	var lies := []      # what lay in each
	var at := Play.SLOTS
	var now: int = F.bags.reduce(func(n: int, b: Variant) -> int: return n + holds(b), Play.SLOTS)
	var wide: bool = F.slots.size() > now      # there are more places than the bags have now: the sacks are of the old size
	for k in PLACES:
		var had := holds(F.bags[k])
		if F.bags[k] != null and not anew: had = int(ONCE.get(F.bags[k], had))
		elif F.bags[k] == "clothSack" and wide: had = SACK
		lies.append(F.slots.slice(at, at + had))
		at += had
	F.bag_for.resize(PLACES)
	for k in PLACES: F.bag_for[k] = F.bag_for[k].filter(func(q: Variant) -> bool: return KINDS.has(q)) if F.bag_for[k] is Array and F.bags[k] else []
	F.slots.resize(Play.SLOTS)
	var over := []
	for k in PLACES:
		over.append_array(lies[k].slice(holds(F.bags[k])))
		lies[k].resize(holds(F.bags[k]))
		F.slots.append_array(lies[k])
	for q: Variant in over:
		if not (q is Dictionary and Play.ITEM.has(q.get("it"))): continue
		var free: int = F.slots.find(null, 6)
		if free >= 0: F.slots[free] = q
		else: F.making[q.it] = int(F.making.get(q.it, 0)) + int(q.n)

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM:
		all.ITEM[k] = ITEM[k].duplicate(true)
		all.ITEM[k].t = ""
	all.RECIPES.append_array(RECIPES.duplicate(true))
