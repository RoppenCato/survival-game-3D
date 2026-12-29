class_name Satchels
extends RefCounted
## The bags he hangs on himself besides the one he always has (Robin, 2026-12-29: "You can have more bags in slots. These are equipped in the character panel", as in World of Warcraft).
## His own bag is the first Play.SLOTS places of S.slots, the bar of six the top row of it. Each bag hung on adds its own places after those, in the order they hang (S.bags), so that everything that looks through
## S.slots finds what lies in them without knowing of bags. A bag is taken off only when what lies in it finds room in the others.

const PLACES := 4
const ITEM := {      # holds: how many places. Which bags there are, what they hold and cost: mine
	"beltPouch": {"n": "Belt pouch", "max": 1, "holds": 6, "model": "beltPouch"},
	"clothSack": {"n": "Sailcloth sack", "max": 1, "holds": 12, "model": "clothSack"},
	"handleBag": {"n": "Merchant's bag", "max": 1, "holds": 18, "model": "handleBag"}}
const RECIPES := [{"it": "beltPouch", "c": {"leather": 3, "sinew": 1}, "key": "leather"},
	{"it": "clothSack", "c": {"sailcloth": 2, "rope": 1}, "at": "loom", "key": "sailcloth"}]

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
	Play.S.bags[k] = it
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
static func take_over(F: Dictionary) -> void:
	F.bags.resize(PLACES)
	var n := Play.SLOTS
	for k in PLACES:
		if not (F.bags[k] is String and Play.ITEM.has(F.bags[k]) and Play.ITEM[F.bags[k]].has("holds")): F.bags[k] = null
		n += holds(F.bags[k])
	F.slots.resize(n)

static func lay_over(all: Dictionary) -> void:
	for k: String in ITEM:
		all.ITEM[k] = ITEM[k].duplicate(true)
		all.ITEM[k].t = ""
	all.RECIPES.append_array(RECIPES.duplicate(true))
