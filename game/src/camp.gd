class_name Camp
## Building comes after the village's blót (Robin, 2026-12-30: "moving the whole Building mechanic to after the bigger island, maybe after the Blot. So that you start of using the villages fires/workbench/beds etc before you
## can make your own"). Until then B gives six things to get by with and no more ("like 5-6 basic building stuff that you need to get around, like workbench, a fire and what else there could be?"). Which six is mine: what he
## makes things at, a fire, a bed and a roof over it, a chest, a light. Arnor's house is mended with walls and thatch as before, and only that.

const KIT := ["bench", "hearth", "bed", "leanTo", "chest", "torch"]

## Whether he builds houses: since the storm wrote his rune, in a game that began later, on the grounds for trying things, and in a game from before 2026-12-30 where he already did.
static func builds() -> bool:
	return Grounds.gratis() or Play.S.seen.has("builds") or Play.S.c1.get("blot", 0) > 2

static func may(k: String) -> bool:
	return builds() or k in KIT or Play.S.q == "house" and k in Play.OF_HIS

## What the board shows, in its groups: a camp's, and Arnor's house while he mends it.
static func groups() -> Array:
	if builds(): return Builder.GROUPS
	return [["For a camp", KIT]] + ([["Arnor's house", Play.OF_HIS]] if Play.S.q == "house" else [])

## The blót is over: all of the board is his. His six are those of a house again, unless he has chosen others; the first B after this opens the board, so that he sees what there is.
static func open_up() -> void:
	if Play.S.seen.has("builds"): return
	Play.S.seen.builds = 2
	if Play.S.belt is Array and Play.S.belt.all(func(k: Variant) -> bool: return k in KIT): Play.S.belt = []
	Play.did("builds")
	Play.later(9.0, _tell)      # when the rune has been told of

## Said over the picture once nothing else stands there.
static func _tell() -> void:
	if UI.quest_news or UI.cards or Play.talk != null: Play.later(0.8, _tell)
	else: UI.card(Text.file("ui")["card.builds"], Text.file("ui")["card.builds.line"])

## The first time he takes the mallet since then.
static func first_look() -> bool:
	if Play.S.seen.get("builds", 0) != 2 or Grounds.on(): return false
	Play.S.seen.builds = 1
	return true

## A game from before this keeps what it could: whoever had laid a workbench built what he liked.
static func take_over(F: Dictionary, d: Dictionary) -> void:
	if not d.get("seen", {}).has("camp") and (F.seen.has("bench") or F.quests.has("quest.home")): F.seen.builds = 1
	F.seen.camp = 1
