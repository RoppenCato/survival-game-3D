class_name UiFeat
extends RefCounted
## An achievement on the glass: the plaque when one is won, and the small sign at the foot of the picture when one has begun. In the book: src/ui/book.gd. What they are: src/feats.gd.

## One has begun: a word low at the left, where new things to make are told of.
static func sign_(q: Dictionary, n: int) -> void:
	UI.made_news.append({"title": "%s  %d of %d" % [q.goal, n, Feats.need(q.id)] if not q.has("ticks") else q.goal, "over": "AN ACHIEVEMENT", "its": [], "feat": q.id, "done": false, "age": 0.0, "long": 4.2, "of": []})
	UI.moving = true

## A save from before there were any has reached some of them already: said once.
static func told(n: int) -> void:
	UI.made_news.append({"title": "%d reached already" % n if n > 1 else "One reached already", "over": "ACHIEVEMENTS", "its": [], "feat": "", "done": false, "age": 0.0, "long": 5.0, "of": []})
	UI.moving = true

## One is won, or a step of one that goes on (`step`: what it gives).
static func plaque(q: Dictionary, step := "") -> void:
	UI.quest_news.append({"title": q.name, "feat": q.id, "done": true, "gifts": ([step] if step else q.gift.what).map(func(t: String) -> Dictionary: return {"t": t}), "age": 0.0, "long": 5.6})
	UI.moving = true

# ---- drawn ----

const SIGNS := "res://ui/feat/%s.png"

## Its medal: bronze when it is won, dark oak while it is under way. k: how large beside the picture's own 132.
static func medal(c: CanvasItem, id: String, at: Vector2, k: float, a := 1.0) -> void:
	var won := Feats.some(id)
	UiLook.put(c, "medal" if won else "medal_wait", at, k, 0.0, Color(1, 1, 1, a))
	sign_on(c, id, at, 74.0 * k, Color(1, 1, 1, a if won else a * 0.86))

## What it is known by (tools/art/plates.py): a beast's head, a door, a fish.
static func sign_on(c: CanvasItem, id: String, at: Vector2, w: float, tint := Color.WHITE) -> void:
	var t := UiPlates.of(SIGNS % id) if UI.is_open() == "book" else UiPlates.now(SIGNS % id)
	if t: UiLook.picture(c, t, at, w, tint)

## How far it has come, on vellum.
static func bar(c: CanvasItem, r: Rect2, f: float) -> void:
	c.draw_rect(r, Color(UiLook.INK, 0.16))
	if f > 0.0:
		var b := Rect2(r.position, Vector2(maxf(3.0, r.size.x * clampf(f, 0.0, 1.0)), r.size.y))
		c.draw_rect(b, Color("b3452f"))
		c.draw_rect(Rect2(b.position, Vector2(b.size.x, b.size.y * 0.42)), Color(1.0, 0.86, 0.66, 0.22))
	c.draw_rect(r, Color(UiLook.INK, 0.75), false, 1.3)

## The plaque: a carved board with the medal let into its end, at the top of the picture. q: what stands in UI.quest_news.
static func board(c: Control, q: Dictionary, wide: float) -> void:
	var a := smoothstep(0.0, 1.0, clampf(minf(q.age / 0.28, (q.long - q.age) / 0.6), 0.0, 1.0))
	var own := Color(1, 1, 1, a)
	var o := Vector2(wide / 2.0 - 313.0, 26.0 - 14.0 * (1.0 - a))
	UiLook.lay(c, "feat_board", Rect2(o, UiLook.measure("feat_board")), own)
	var pop := maxf(0.0, 1.0 - q.age * 3.6)
	medal(c, q.feat, o + Vector2(75, 82), 1.0 + 0.42 * pop * pop, a)
	var x := o.x + 156.0
	var gift: Array = UiLook.evenly(" ".join(q.gifts.map(func(g: Dictionary) -> String: return g.t)), 316.0, 18, UiLook.medium)
	var y := o.y + (56.0 if gift.size() > 1 else 63.0)
	UiLook.spaced(c, "ACHIEVEMENT", Vector2(x + UiLook.spaced_width("ACHIEVEMENT", 13, 2.2) / 2.0, y), 13, 2.2, Color("e8c060", a))
	UiLook.write(c, q.title, Vector2(x, y + 28.0), 28, Color(UiLook.BRIGHT, a), UiLook.bold, 0.0, 2.0)
	for i in gift.size(): UiLook.write(c, gift[i], Vector2(x, y + 52.0 + 21.0 * i), 18, Color(UiLook.CREAM, a), UiLook.medium, 0.0, 1.5)
