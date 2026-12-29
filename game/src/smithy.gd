class_name Smithy
extends RefCounted
## His smithy (chapter 2): charcoal burnt in a clamp, ore smelted in the furnace, and what is forged at the anvil, with the hearth beside it that keeps the iron hot. Arnor tells him how
## (`talk:arnor:copper`); from then on he may build all four. The recipes are Goods.RECIPES, the time and the sounds Crafting's.
## What makes the work go quicker, nothing that is demanded: a roof over it, and a smith at hand (mine; "reward, don't punish").

const KIND := {"clamp": "charClamp", "furnace": "furnace", "anvil": "anvil"}
const REACH := 2.9
const HEARTH := 6.0           ## the anvil wants a hearth so near
const ROOFED := 0.75
const HELPED := 0.6
const SPARE := 4              ## with a smith at hand one bar of so many is saved

static func may() -> bool: return Play.S.did.has("talk:arnor:copper") or Play.S.held.has("ironBar")

## The clamp, the furnace or the anvil he stands at, or null. An anvil with no hearth near is a block of iron.
static func by(at: String) -> Variant:
	var q: Variant = Play.near(Play.pieces(KIND[at]), REACH)
	return q if at != "anvil" or q == null or hearth(q) != null else null

static func hearth(of: Variant) -> Variant:
	for h: Variant in Play.pieces("smithHearth"): if Vector2(h.x - of.x, h.z - of.z).length() < HEARTH: return h
	return null

## A smith who lives where he lives stands by him.
static func helped() -> bool:
	var A: Variant = Main.it.smith if Main.it else null
	return A != null and A.get("at") == "home" and Vector2(A.x - Main.it.hero.p.x, A.z - Main.it.hero.p.z).length() < 40.0

static func quick(place: String) -> float:
	if not KIND.has(place) or Main.it == null: return 1.0
	var q: Variant = by(place)
	return (ROOFED if q and Ch1._roofed({"x": q.x, "y": q.y, "z": q.z}) else 1.0) * (HELPED if place != "clamp" and helped() else 1.0)

## Something is finished at one of them.
static func made(r: Dictionary) -> void:
	if r.get("at") != "anvil": return
	Play.did("forged")
	var bars := 0
	for k: String in ["ironBar", "copperBar"]: bars += int(r.c.get(k, 0))
	if helped() and bars >= SPARE: Play.give("ironBar" if r.c.has("ironBar") else "copperBar", 1)
