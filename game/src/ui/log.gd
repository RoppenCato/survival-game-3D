class_name UiLog
extends RefCounted
## The quest log, the first part of the book, laid out as the one in classic World of Warcraft (Robin, 2026-12-28: "Maybe something similar to classic world of warcraft"): at the left all he has taken on, under the
## place it belongs to, each heading folded by a press; at the right the page of the one chosen: what was said, what is asked, what he gets for it, and from whom.
## Small quests count ("1/3"); the older ones say what is asked in words, without a number.

const PLACE := {"arnor": "thorgunnastad", "aslak": "brynjasmark", "hallveig": "brynjasmark", "gamli": "tangholm", "jorunn": "saltvik"}      ## where the story's people live; the small quests tell it themselves
const OWN := "My own"          ## the heading for what nobody asked of him
const DONE := "Done"
const BOLD := 0.45             ## how strong a rule is drawn on the vellum

static var _shut := {DONE: true}

## A small quest's page is Quests.page's; that of the story's is made here, of what quests.json says.
static func page(id: String) -> Dictionary:
	var p := Quests.page(id).duplicate()
	var q := Quests._quest(id)
	if q:
		p = {"title": q.title, "text": q.line, "goals": _goals(q), "done": Quests._state(id) == "done", "giver": "Arnor" if q.get("from") == "arnor" else Quests.NAMES.get(q.get("from"), ""),
			"place": _place(str(q.get("from")))}
		if p.done: p.after = q.get("more", "")
		p.gifts = Quests.gifts(q)
	for k: Array in [["title", ""], ["text", ""], ["goals", []], ["gifts", []], ["giver", ""], ["place", ""], ["small", false], ["done", false], ["after", ""]]: if not p.has(k[0]): p[k[0]] = k[1]
	return p

## Where they live who asked it of him.
static func _place(who: String) -> String:
	if PLACE.has(who): return Text.file("ui").get("place." + PLACE[who], "")
	var at := str(Ch2.by_id(who).get("at", ""))
	return Ch2.place(Ch2.place(at).get("in", at)).get("name", "")

## What an older quest waits for, in words (game/text/ui.json, "goal.<condition>"): [{t, met}].
static func _goals(q: Dictionary) -> Array:
	var o := []
	var own: Variant = Text.file("ui").get("goal." + q.id)
	if own: return [{"t": own, "met": Quests._state(q.id) == "done"}]
	for c: String in _leaves(q.done):
		var t: String = Text.file("ui").get("goal." + c, "")
		if t: o.append({"t": t, "met": Quests.met(c) or Quests._state(q.id) == "done"})
	return o

static func _leaves(c: Variant) -> Array:
	if c is String: return ["claimed", "home"] if c == "home" else [c]
	if c is Dictionary:
		if c.has("any"): return _leaves(c["any"][0])
		var o := []
		for x: Variant in c["all"]: o.append_array(_leaves(x))
		return o
	return []

static func met(g: Dictionary) -> bool: return g.met if g.has("met") else int(g.get("have", 0)) >= int(g.get("need", 1))

## All is done that was asked, and it only waits to be told.
static func ready(p: Dictionary) -> bool: return not p.done and p.small and not p.goals.is_empty() and p.goals.all(met)

## [heading, the ids under it, folded], those still open by the place they belong to, then all that is done.
static func groups() -> Array:
	var o := []
	var at := {}
	for q: Dictionary in Quests.open_list():
		var p := page(q.id)
		var h: String = p.place if p.place else OWN
		if not at.has(h):
			at[h] = o.size()
			o.append([h, [], _shut.get(h, false)])
		o[at[h]][1].append(q.id)
	var done := Quests.done_list().map(func(q: Dictionary) -> String: return q.id)
	done.reverse()
	if done: o.append([DONE, done, _shut.get(DONE, true)])
	return o

static func fold(h: String) -> void: _shut[h] = not _shut.get(h, h == DONE)

static func show(id: String) -> void:
	for g: Array in groups(): if id in g[1]: _shut[g[0]] = false

## What stands at the right of its line in the list: how far a small one has come.
static func how_far(p: Dictionary) -> String:
	if p.done or not p.small: return ""
	if ready(p): return "ready"
	var g: Array = p.goals.filter(func(x: Dictionary) -> bool: return x.has("need"))
	if g.is_empty(): return ""
	return "%d/%d" % [g.reduce(func(n: int, x: Dictionary) -> int: return n + mini(int(x.have), int(x.need)), 0), g.reduce(func(n: int, x: Dictionary) -> int: return n + int(x.need), 0)]

# ---- the page ----

static func _para(words: String, f: Font, big: int, w: float) -> TextParagraph:
	var p := TextParagraph.new()
	p.width = w
	p.add_string(words, f, big)
	p.line_spacing = 2.0
	return p

## A small heading with a rule after it; gives where what is under it begins.
static func _head(c: Control, words: String, x: float, y: float, end: float) -> float:
	UiLook.write(c, words, Vector2(x, y + 20.0), 21, UiLook.RUBRIC, UiLook.bold)
	c.draw_line(Vector2(x + UiLook.wide(words, 21, UiLook.bold) + 12.0, y + 14.0), Vector2(end, y + 14.0), Color(UiLook.INK, 0.35), 1.1, true)
	return y + 34.0

## Two strands plaited, from x to end, with a knot in the middle: the rule under a title.
static func braid(c: Control, x: float, end: float, y: float, own: Color) -> void:
	var mid := (x + end) / 2.0
	for s: float in [-1.0, 1.0]:
		c.draw_line(Vector2(mid + s * 40.0, y), Vector2(x if s < 0.0 else end, y), own, 1.2, true)
		for i in 2:
			var p := PackedVector2Array()
			for k in 33:
				var u := k / 32.0
				p.append(Vector2(mid + s * u * 40.0, y + sin(u * PI * 3.0 + PI * i) * 4.6 * (1.0 - u * 0.25)))
			c.draw_polyline(p, own, 1.5, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(mid, y - 5), Vector2(mid + 5, y), Vector2(mid, y + 5), Vector2(mid - 5, y)]), UiLook.RUBRIC)

static func paint(c: Control, r: Rect2, id: String) -> void:
	var p := page(id)
	var x := r.position.x + 46.0
	var end := r.end.x - 42.0
	var y := r.position.y + 34.0
	# from whom, with the face if there is one
	var face: Texture2D = UI.face(p.giver) if p.giver else null
	var wide := end - x
	if face:
		var b := Rect2(end - 104.0, y, 104.0, 122.0)
		UiLook.tile_on(c.get_canvas_item(), "vellum", b, Color(0.84, 0.88, 0.80))
		var s := face.get_size()
		c.draw_texture_rect_region(face, b.grow(-2.0), Rect2(s.x * 0.18, s.y * 0.05, s.x * 0.64, s.x * 0.64 * (b.size.y - 4.0) / (b.size.x - 4.0)))
		c.draw_rect(b, UiLook.INK, false, 2.0)
		c.draw_rect(b.grow(3.5), Color(UiLook.INK, 0.45), false, 1.0)
		wide -= 128.0
	var title := UiLook.evenly(p.title, wide - 14.0, 33, UiLook.bold)
	y += 34.0 if title.size() > 1 or not face else 46.0
	for i in title.size():
		var l: String = title[i]
		var from := x
		if i == 0:
			UiLook.write(c, l[0], Vector2(x, y), 45, UiLook.RUBRIC, UiLook.bold)
			from += UiLook.wide(l[0], 45, UiLook.bold) + 1.0
			l = l.substr(1)
		UiLook.write(c, l, Vector2(from, y), 33, UiLook.INK, UiLook.bold)
		if i < title.size() - 1: y += 37.0
	y += 30.0
	var who: String = "%s, %s" % [p.giver, p.place] if p.giver and p.place else p.giver + p.place
	if who: UiLook.write(c, who, Vector2(x, y), 20, UiLook.SOFT, UiLook.italic)
	y = maxf(y + 22.0, r.position.y + 34.0 + 122.0 + 22.0 if face else 0.0)
	braid(c, x, end, y, Color(UiLook.INK, BOLD))
	y += 18.0
	# what was said
	for q: Array in [[p.text, UiLook.INK], [p.after, UiLook.SOFT]]:
		if q[0] == "": continue
		var t := _para(q[0], UiLook.font, 22, end - x)
		t.draw(c.get_canvas_item(), Vector2(x, y), q[1])
		y += t.get_size().y + 12.0
	y += 6.0
	# what is asked, each with its mark
	if p.goals:
		y = _head(c, "What was asked" if p.done else "What is asked", x, y, end)
		for g: Dictionary in p.goals:
			var ok := met(g)
			var b := Rect2(x + 3.0, y + 5.0, 16.0, 16.0)
			c.draw_rect(b, Color(UiLook.INK, 0.65), false, 1.5)
			if ok: c.draw_polyline(PackedVector2Array([b.position + Vector2(2.5, 8), b.position + Vector2(7, 13), b.position + Vector2(16.5, -2)]), UiLook.RUBRIC, 2.6, true)
			UiLook.write(c, g.t, Vector2(x + 32.0, y + 20.0), 21, UiLook.SOFT if ok else UiLook.INK, UiLook.medium)
			if g.has("need") and int(g.need) > 0: UiLook.write(c, "%d/%d" % [mini(int(g.have), int(g.need)), int(g.need)], Vector2(end, y + 20.0), 21, UiLook.SOFT if ok else UiLook.INK, UiLook.bold, 1.0)
			y += 31.0
		y += 8.0
	var hints := _hints(id)
	if hints and not p.done:
		for h: String in hints:
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + 10, y + 7), Vector2(x + 15, y + 13), Vector2(x + 10, y + 19), Vector2(x + 5, y + 13)]), Color(UiLook.RUBRIC, 0.8))
			for l: String in UiLook.evenly(h, end - x - 34.0, 20, UiLook.italic):
				UiLook.write(c, l, Vector2(x + 32.0, y + 20.0), 20, UiLook.INK, UiLook.italic)
				y += 26.0
			y += 5.0
		y += 8.0
	# what he gets for it
	if p.gifts:
		y = _head(c, "What you get" if not p.done else "What you got", x, y, end)
		var i := 0
		for g: Dictionary in p.gifts:
			if not g.has("it"): continue
			var b := Rect2(x + (i % 2) * (end - x) / 2.0, y + (i / 2) * 64.0, 56.0, 56.0)
			UiLook.nine(c, "slot", b)
			UiLook.draw_icon(c, g.it, b.get_center(), 45.0)
			if int(g.get("n", 1)) > 1: UiLook.write(c, str(int(g.n)), b.end - Vector2(5, 6), 18, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
			UiLook.write(c, Play.ITEM[g.it].n, Vector2(b.end.x + 11.0, b.get_center().y + 6.0), 19, UiLook.INK, UiLook.medium)
			i += 1
		y += ((i + 1) / 2) * 64.0
		for g: Dictionary in p.gifts:
			if g.has("it"): continue
			c.draw_colored_polygon(PackedVector2Array([Vector2(x + 10, y + 8), Vector2(x + 16, y + 14), Vector2(x + 10, y + 20), Vector2(x + 4, y + 14)]), UiLook.RUBRIC)
			UiLook.write(c, g.t, Vector2(x + 32.0, y + 21.0), 20, UiLook.INK, UiLook.medium)
			y += 30.0
	if p.done: UiLook.put(c, "seal", Vector2(r.end.x - 74.0, r.end.y - 62.0), 1.7, -0.12)

static func _hints(id: String) -> Array:
	for q: Dictionary in Quests.open_list(): if q.id == id: return q.get("hints", [])
	return []
