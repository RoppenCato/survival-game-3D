class_name UiLore
extends RefCounted
## The book's right-hand page for somebody, a place, a beast or an achievement: its picture, its name with the small line under it, what is told of it, and what else belongs there. The quests have a page of their own (src/ui/log.gd).
## Drawn in a leaf of the book (r). What on it can be pressed (those who live in a place, the place somebody lives in) are tiles of their own: links() says where, book.gd lays them.

const LEFT := 46.0
const TOP := 38.0
const FACE := Vector2(226, 268)

static func paint(c: Control, r: Rect2, tab: String, q: Dictionary) -> void:
	match tab:
		"people": _person(c, r, q)
		"places": _place(c, r, q)
		"beasts": _beast(c, r, q)
		"fish": _fish(c, r, q)
		"feats": _feat(c, r, q)

## [[where, what it is called, tab, the page's id], ...]
static func links(r: Rect2, tab: String, q: Dictionary) -> Array:
	var x := r.position.x + LEFT
	if tab == "people":
		var home := Pages.one("place." + str(q.get("at", "")))
		if home.is_empty() or not Pages.knows(home.id): return []
		var side := x + FACE.x + 24.0
		var w := r.end.x - LEFT - side + 5.0
		return [[Rect2(side - 5.0, r.position.y + TOP + FACE.y - w * 0.56 - UiTile.NAME + 5.0, w, w * 0.56 + UiTile.NAME), home.title, "places", home.id]]
	if tab == "places":
		var o := []
		var L := Pages.living(Pages.short(q))
		for i in mini(6, L.size()): o.append([Rect2(x - 5.0 + i * 76.0, r.end.y - 134.0, 74.0, 100.0), L[i].title, "people", L[i].id])
		return o
	return []

## Where a place's picture is laid on its page: the picture itself is a piece of the glass under the frame (UiPlates.map).
static func map_at(r: Rect2) -> Rect2: return Rect2(r.position + Vector2(LEFT, TOP), UiPlates.SHAPE)

static func framed(c: Control, r: Rect2) -> void: UiLook.nine(c, "frame", r.grow(8.0))

## A title with its first letter in red, broken where it has to be; gives the foot of it.
static func title(c: Control, words: String, x: float, y: float, w: float, big: int, mid := false) -> float:
	var first := int(big * 1.34)
	while big > 24 and (words.get_slice_count(" ") == 1 or UiLook.evenly(words, w - 12.0, big, UiLook.bold).size() > 2) and UiLook.wide(words, big, UiLook.bold) > w - 12.0:
		big -= 1
		first = int(big * 1.34)
	var L := UiLook.evenly(words, w - 12.0, big, UiLook.bold)
	for i in L.size():
		var s: String = L[i]
		var at := x
		if mid: at += (w - UiLook.wide(s, big, UiLook.bold) - (8.0 if i == 0 else 0.0)) / 2.0
		if i == 0:
			UiLook.write(c, s[0], Vector2(at, y), first, UiLook.RUBRIC, UiLook.bold)
			at += UiLook.wide(s[0], first, UiLook.bold) + 1.0
			s = s.substr(1)
		UiLook.write(c, s, Vector2(at, y), big, UiLook.INK, UiLook.bold)
		if i < L.size() - 1: y += big * 1.10
	return y

static func text(c: Control, words: String, x: float, y: float, w: float, big := 23, f: Font = null, own := UiLook.INK) -> float:
	var p := TextParagraph.new()
	p.width = w
	p.line_spacing = 3.0
	p.add_string(words, f if f else UiLook.font, big)
	p.draw(c.get_canvas_item(), Vector2(x, y), own)
	return y + p.get_size().y

# ---- somebody ----

static func _person(c: Control, r: Rect2, q: Dictionary) -> void:
	var x := r.position.x + LEFT
	var end := r.end.x - LEFT
	var b := Rect2(Vector2(x, r.position.y + TOP), FACE)
	UiPlates.face(c, UiPlates.of(Pages.picture(q)), b, 1.0 if Pages.short(q) in UiPlates.WHOLE else 0.76)
	framed(c, b)
	var side := b.end.x + 24.0
	var y := title(c, q.title, side, b.position.y + 42.0, end - side, 32)
	if q.get("under"):
		for l: String in UiLook.evenly(q.under, end - side, 20, UiLook.italic):
			y += 27.0
			UiLook.write(c, l, Vector2(side, y), 20, UiLook.SOFT, UiLook.italic)
	y = b.end.y + 34.0
	UiLog.braid(c, x, end, y, Color(UiLook.INK, UiLog.BOLD))
	text(c, q.text, x, y + 22.0, end - x)

# ---- a place ----

static func _place(c: Control, r: Rect2, q: Dictionary) -> void:
	var b := map_at(r)
	UiLook.tile_on(c.get_canvas_item(), "vellum", b, Color(0.95, 0.93, 0.87))
	_told(c, b, q)

## The name, the small line at its right (or under it, where there is no room), the braid and the words; gives their foot.
static func _told(c: Control, b: Rect2, q: Dictionary) -> float:
	var x := b.position.x
	var end := b.end.x
	var y := title(c, q.title, x, b.end.y + 54.0, end - x, 36)
	var under: String = q.get("under", "")
	if under:
		if UiLook.wide(q.title, 36, UiLook.bold) + UiLook.wide(under, 20, UiLook.italic) + 40.0 > end - x:
			y += 26.0
			UiLook.write(c, under, Vector2(x, y), 20, UiLook.SOFT, UiLook.italic)
		else: UiLook.write(c, under, Vector2(end, y), 20, UiLook.SOFT, UiLook.italic, 1.0)
	y += 20.0
	UiLog.braid(c, x, end, y, Color(UiLook.INK, UiLog.BOLD))
	return text(c, q.text, x, y + 18.0, end - x)

# ---- a beast ----

static func _beast(c: Control, r: Rect2, q: Dictionary) -> void:
	var b := Rect2(r.position + Vector2(LEFT, TOP), Vector2(UiPlates.SHAPE.x, 250))
	var x := b.position.x
	var end := b.end.x
	UiLook.tile_on(c.get_canvas_item(), "vellum", b, Color(0.93, 0.91, 0.85))
	var t := UiPlates.of(Pages.picture(q))
	if t: c.draw_texture_rect_region(t, b, UiPlates.part(t, b.size, 0.4))
	framed(c, b)
	var y := _told(c, b, q)
	var gives := Pages.gives(q)
	var n := Pages.felled(q)
	if gives.is_empty() and n == 0: return
	y = maxf(y + 14.0, r.end.y - 146.0)
	if n: UiLook.write(c, "Brought down  %d" % n, Vector2(end, y + 20.0), 19, UiLook.SOFT, UiLook.italic, 1.0)
	if gives.is_empty(): return
	UiLook.write(c, "What it gives", Vector2(x, y + 20.0), 21, UiLook.RUBRIC, UiLook.bold)
	y += 34.0
	var i := 0
	for it: String in gives:
		var s := Rect2(x + i * 64.0, y, 54.0, 54.0)
		UiLook.nine(c, "slot", s)
		UiLook.draw_icon(c, it, s.get_center(), 43.0)
		if int(gives[it]) > 1: UiLook.write(c, str(int(gives[it])), s.end - Vector2(5, 6), 17, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
		i += 1

# ---- a fish ----

const STICK := 170.0          ## the notched stick he measures on, in centimetres

## What folk say of it; and of the longest he has had: a mark on a notched stick, where it was and when.
static func _fish(c: Control, r: Rect2, q: Dictionary) -> void:
	var b := Rect2(r.position + Vector2(LEFT, TOP), Vector2(UiPlates.SHAPE.x, 262))
	var x := b.position.x
	var end := b.end.x
	UiLook.tile_on(c.get_canvas_item(), "vellum", b, Color(0.93, 0.91, 0.85))
	var t := UiPlates.of(Pages.picture(q))
	if t: c.draw_texture_rect_region(t, b, UiPlates.part(t, b.size, 0.5))
	framed(c, b)
	var o := Fishes.had(Pages.short(q))
	if o.is_empty(): return
	_told(c, b, q)
	var y := r.end.y - 152.0
	var hers: bool = Pages.short(q) == "pike" and Gudrun.over() and float(o.cm) >= Gudrun.CM
	UiLook.write(c, Gudrun.NAME if hers else "The longest", Vector2(x, y), 21, UiLook.RUBRIC, UiLook.bold)
	UiLook.write(c, "%d cm" % roundi(o.cm), Vector2(end, y), 27, UiLook.INK, UiLook.bold, 1.0)
	y += 15.0
	var s := Rect2(x, y, end - x, 15.0)
	c.draw_rect(s, Color("a9834f"))
	c.draw_rect(Rect2(s.position, Vector2(s.size.x * minf(1.0, float(o.cm) / STICK), 15.0)), Color("b8573f"))
	for i in range(1, int(STICK / 10.0)):
		var at := x + s.size.x * i * 10.0 / STICK
		c.draw_line(Vector2(at, y), Vector2(at, y + (15.0 if i % 5 == 0 else 7.0)), Color(UiLook.INK, 0.85 if i % 5 == 0 else 0.6), 1.4, true)
	c.draw_rect(s, Color(UiLook.INK, 0.85), false, 1.5)
	var hour := float(o.get("hour", 12.0))
	var part := "night" if hour < 4.5 or hour > 22.5 else "morning" if hour < 10.0 else "day" if hour < 17.0 else "evening"
	UiLook.write(c, "%s, %s %s %s, day %d" % [o.get("at", ""), "an" if o.get("season", "summer") == "autumn" else "a", o.get("season", "summer"), part, int(o.get("day", 1))], Vector2(x, y + 41.0), 19, UiLook.SOFT, UiLook.italic)
	UiLook.write(c, "Caught  %d" % int(o.n), Vector2(end, y + 41.0), 19, UiLook.SOFT, UiLook.italic, 1.0)

# ---- an achievement ----

static func _feat(c: Control, r: Rect2, q: Dictionary) -> void:
	var x := r.position.x + LEFT
	var end := r.end.x - LEFT
	var mid := (x + end) / 2.0
	var won := Feats.won(q.id)
	var L_ := Feats.steps(q.id)
	var low: float = 1.0 if q.has("ticks") or L_ else 0.0      # a list takes more room: its medal is smaller
	UiFeat.medal(c, q.id, Vector2(mid, r.position.y + 132.0 - low * 30.0), 1.36 - low * 0.36)
	var y := title(c, q.name, x, r.position.y + 268.0 - low * 60.0, end - x, 35, true)
	y += 26.0
	for l: String in UiLook.evenly(q.line, end - x - 20.0, 20, UiLook.italic):
		y += 6.0
		UiLook.write(c, l, Vector2(mid, y), 20, UiLook.SOFT, UiLook.italic, 0.5)
		y += 21.0
	y += 2.0
	UiLog.braid(c, x, end, y, Color(UiLook.INK, UiLog.BOLD))
	y += 16.0
	# what is asked: a list ticked off, or a count and its bar
	if q.has("ticks"):
		y = UiLog._head(c, q.ask, x, y, end)
		var T := Feats.ticks(q.id)
		var down := ceili(T.size() / 2.0)
		for i in T.size():
			var b := Rect2(x + 3.0 + (i / down) * (end - x) / 2.0, y + (i % down) * 28.0 + 3.0, 15.0, 15.0)
			c.draw_rect(b, Color(UiLook.INK, 0.65), false, 1.5)
			if T[i].on: c.draw_polyline(PackedVector2Array([b.position + Vector2(2.5, 7), b.position + Vector2(6.5, 12), b.position + Vector2(15.5, -2)]), UiLook.RUBRIC, 2.6, true)
			UiLook.write(c, T[i].t, Vector2(b.end.x + 10.0, b.end.y), 19, UiLook.INK if T[i].on else UiLook.SOFT, UiLook.medium)
		y += down * 28.0 + 8.0
	else:
		UiLook.write(c, q.ask, Vector2(x, y + 21.0), 21, UiLook.INK, UiLook.medium)
		UiLook.write(c, "%d/%d" % [Feats.have(q.id), Feats.need(q.id)], Vector2(end, y + 21.0), 22, UiLook.INK, UiLook.bold, 1.0)
		UiFeat.bar(c, Rect2(x, y + 33.0, end - x, 14.0), float(Feats.have(q.id)) / Feats.need(q.id))
		y += 62.0
	# one that goes on: every step with what it gives, ticked off (Robin, 2026-12-30)
	if L_:
		y = UiLog._head(c, "What you got" if won else "What you get", x, y, end)
		for i in L_.size():
			var has: bool = won or i < Feats.at(q.id)
			var next: bool = not won and i == Feats.at(q.id)
			var ink := UiLook.INK if has or next else UiLook.SOFT
			UiLook.write(c, str(int(L_[i].n)), Vector2(x + 38.0, y + 19.0), 20, UiLook.RUBRIC if next else ink, UiLook.bold, 1.0)
			if has: c.draw_polyline(PackedVector2Array([Vector2(x + 50, y + 11), Vector2(x + 55, y + 17), Vector2(x + 66, y + 2)]), UiLook.RUBRIC, 2.6, true)
			UiLook.write(c, L_[i].t, Vector2(x + 78.0, y + 19.0), 19, ink, UiLook.bold if next else UiLook.medium)
			y += 28.0
		return
	# and what it gives
	y = UiLog._head(c, "What you got" if won else "What you get", x, y, end)
	var shown := UiPlates.of(UiFeat.SIGNS % ("gift_" + q.piece)) if q.has("piece") else UiLook.lit(q.shows) if q.has("shows") else null
	if shown:
		var s := Rect2(x, y + 4.0, 84.0, 84.0)
		UiLook.nine(c, "slot", s)
		UiLook.picture(c, shown, s.get_center(), 70.0)
		var L := UiLook.evenly(q.gift.what[0], end - s.end.x - 18.0, 21, UiLook.medium)
		var at := s.get_center().y + 7.0 - (L.size() - 1) * 13.5
		for l: String in L:
			UiLook.write(c, l, Vector2(s.end.x + 18.0, at), 21, UiLook.INK, UiLook.medium)
			at += 27.0
	else: for g: String in q.gift.what:
		c.draw_colored_polygon(PackedVector2Array([Vector2(x + 10, y + 8), Vector2(x + 16, y + 14), Vector2(x + 10, y + 20), Vector2(x + 4, y + 14)]), UiLook.RUBRIC)
		for l: String in UiLook.evenly(g, end - x - 34.0, 21, UiLook.medium):
			UiLook.write(c, l, Vector2(x + 32.0, y + 21.0), 21, UiLook.INK, UiLook.medium)
			y += 27.0
		y += 4.0
	if won: UiLook.write(c, "Day %d" % int(Play.S.feats.won[q.id]), Vector2(end, r.end.y - 50.0), 19, UiLook.SOFT, UiLook.italic, 1.0)
