class_name UiSlips
extends RefCounted
## On the glass while he goes about: what he has pinned up from the crafting board, each a slip of vellum with what it takes and what he has of it; and the work of his hands, if he goes on with it with the bag shut.

const W := 232.0
const H := 60.0

static func shown() -> bool:
	return UI.is_open() == "" and not Builder.on and UI.said.is_empty() and Main.it.hud.back > 0.0 and not Fight.hunted(15.0)

static func paint(c: Control) -> void:
	var at := Vector2(18.0, 178.0 if UiVitals.in_corner() else 18.0)
	for it: String in Play.S.slips:
		var r: Variant = null
		for q: Dictionary in Play.known(): if q.it == it: r = q
		if r == null: continue
		_slip(c, at, r)
		at.y += H + 10.0

static func _slip(c: Control, at: Vector2, r: Dictionary) -> void:
	var box := Rect2(at, Vector2(W, H))
	UiLook.nine(c, "shadow", box.grow(14.0), Color(1, 1, 1, 0.55))
	UiLook.tile_on(c.get_canvas_item(), "vellum", box)
	c.draw_rect(box, UiLook.INK, false, 1.6)
	UiLook.picture(c, UiLook.icon(r.it), at + Vector2(31, H / 2.0), 44.0)
	UiLook.write(c, Play.ITEM[r.it].n, at + Vector2(60, 23), 18, UiLook.INK, UiLook.bold)
	if Play.can(r.c):
		UiLook.write(c, {"bench": "ready, at a workbench", "loom": "ready, on the loom", "fire": "ready, over a fire", "clamp": "ready, at a charcoal clamp", "furnace": "ready, at a furnace", "anvil": "ready, at an anvil"}.get(UiMaking.place_of(r), "ready to craft"), at + Vector2(60, 46), 17, Color("4d6b2c"), UiLook.bold_italic)
	else:
		var x := at.x + 58.0
		for k: String in r.c:
			var got := Play.count(k)
			var words := "%d/%d" % [mini(got, 99), int(r.c[k])]
			UiLook.picture(c, UiLook.icon(k), Vector2(x + 11.0, at.y + 41.0), 24.0)
			UiLook.write(c, words, Vector2(x + 25.0, at.y + 46.5), 16, UiLook.INK if got >= r.c[k] else UiLook.RUBRIC, UiLook.bold)
			x += 31.0 + UiLook.wide(words, 16, UiLook.bold)
	UiMaking.draw_pin(c, at + Vector2(W - 13.0, 12.0), true)

## What he makes by hand as he walks: its picture in a ring that fills, beside the bar of six; over his runes, if he has any there.
static func work(c: Control) -> void:
	if Crafting.job.is_empty() or UI.is_open() != "": return
	var p := Vector2(c.size.x / 2.0 - 236.0, c.size.y - (122.0 if Play.S.get("rune_on", []).size() or not UiVitals.in_corner() and Main.it.hud.buffs_at() else 56.0))
	UiLook.put(c, "badge", p, 1.12)
	UiLook.draw_icon(c, Crafting.job.r.it, p, 34.0)
	c.draw_arc(p, 23.1, -PI / 2.0, -PI / 2.0 + TAU * Crafting.far(), 48, UiLook.GOLD, 3.2, true)
	if Crafting.job.n > 1: UiLook.write(c, "x%d" % Crafting.job.n, p + Vector2(0, 42), 16, UiLook.BRIGHT, UiLook.bold, 0.5, 2.2)
