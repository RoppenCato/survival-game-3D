class_name UiRunes
extends UiPanel
## His runes: he himself in the doorway of a picture stone, his four moves at one side of him and the four gifts of his body at the other, a rune stone in each; and beside it a sheet of vellum about the
## place he has pressed: the runes that fit it, what the chosen one does (a small scene in ink, src/ui/rune_tales.gd) and how far it has grown.
## Opened with "see" (from the book and the bag, anywhere: it only shows), "wake" (E at his altar: a sleeping rune is woken there with his blood) or "try" (the arena: every rune there is, as he likes).
## The stone itself is made by tools/ui/runeart.py, whose numbers DOOR, NICHE and the hollows' places are.

const W := 1216.0
const H := 800.0
const DOOR := Rect2(244, 196, 224, 470)
const NICHE := Vector2(84, 104)
const SHEET := Rect2(738, 30, 478, 740)
const PAD := 34.0
const RED := Color("a8261c")
const CUT := Color(0.10, 0.075, 0.055)

var mode := "see"
var place := "heavy"
var pick := ""
var man: UiFigure
var _all: Control            ## everything, in units of its own, made smaller where the glass is narrow
var _show: UiSlate
var _over: UiSlate
var _niches: Array[Button] = []
var _stones: Array[Button] = []
var _wake: Button
var _steps: Control
var _full: Control
var _crown: Button
var _filling := {}           ## {id, t}: his blood running into the sign
var _t := 0.0

static func places() -> Array: return Runes.MOVES + Runes.GIFTS
static func niche(i: int) -> Vector2: return Vector2(136.0 if i < 4 else 576.0, 196.0 + (i % 4) * 141.0)

func build() -> void:
	dim = 0.36
	_all = Control.new()
	_all.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_all.size = Vector2(W, H)
	add_child(_all)
	UiSlate.on(_all, _paint_rock, Rect2(0, 0, W, H))
	man = UiFigure.new()
	_all.add_child(man)
	man.position = DOOR.position + Vector2(0, 28)      # his feet on the sill
	man.size = DOOR.size
	_show = UiSlate.on(_all, _paint, Rect2(0, 0, W, H))
	for i in 8:
		var b := button(_all, "", _to.bind(places()[i]), "Bare")
		b.name = "place_" + places()[i]
		b.position = niche(i) - NICHE / 2.0 - Vector2(4, 4)
		b.size = NICHE + Vector2(8, 34)
		_niches.append(b)
	_crown = button(_all, "", _to.bind("crown"), "Bare")
	_crown.name = "place_crown"
	_crown.position = Vector2(286, 76)
	_crown.size = Vector2(140, 104)
	for i in 6:
		var b := button(_all, "", _choose.bind(i), "Bare")
		b.name = "stone_%d" % (i + 1)
		_stones.append(b)
	for b: Button in _niches + _stones + [_crown]:
		b.mouse_entered.connect(_show.queue_redraw)
		b.mouse_exited.connect(_show.queue_redraw)
	_wake = button(_all, "Wake it with your blood", wake)
	_wake.add_theme_font_size_override("font_size", 21)
	_steps = chips(_all, [[0, Runes.AGE[0]], [1, Runes.AGE[1]], [2, Runes.AGE[2]]], func() -> Variant: return Arena.O.runes.step, func(v: Variant) -> void:
		Arena.O.runes.step = v
		refresh())
	_full = chips(_all, [[true, "Full at once"], [false, "Filled by blood"]], func() -> Variant: return Arena.O.runes.full, func(v: Variant) -> void: Arena.O.runes.full = v)
	_over = UiSlate.on(_all, _paint_over, Rect2(0, 0, W, H))
	resized.connect(_lay_out)

func _lay_out() -> void:
	var k := minf(1.0, minf((size.y - 16.0) / H, (size.x - 40.0) / W))
	_all.scale = Vector2(k, k)
	_all.position = ((size - Vector2(W, H) * k) / 2.0).round()

func enter(id: Variant) -> void:
	mode = str(id) if id in ["see", "wake", "try"] else "see"
	_filling = {}
	_lay_out()
	var l := places().filter(func(p: String) -> bool: return sits(p) != "")
	if mode != "try":      # what is new comes first, then what he had last
		for p: String in places(): if Runes.of(p).any(_new): l = [p]
		if l.is_empty() and not Play.S.runes.is_empty(): l = ["crown"]
		if place != "crown" and not (l.size() == 1 and Runes.of(l[0]).any(_new)) and sits(place): l = [place]
	place = l[0] if l else place if place != "crown" else "heavy"
	pick = _first()
	man.wake()
	man.turn = 0.0
	refresh()

func leave() -> void:
	man.sleep()
	if not _filling.is_empty(): _woken()

# ---- what he has, or in the arena what he tries ----

func _has(id: String) -> bool: return mode == "try" or Runes.has(id)
func sits(p: String) -> String: return Arena.O.runes.on.get(p, "") if mode == "try" else Runes.in_place(p)
func _step(id: String) -> int: return int(Arena.O.runes.step) if mode == "try" else Runes.step(id)
func _new(id: String) -> bool: return mode != "try" and (Runes.has(id) or Play.S.runes.has(id)) and not Play.S.seen.has("b_rune." + id)

func _blood(p: String) -> float:
	if sits(p) == "": return 0.0
	return 1.0 if p in Runes.GIFTS or mode == "try" else RuneMoves.blood(p)

## The runes of the place he looks at.
func of() -> Array:
	if place == "crown": return Runes.ALWAYS.filter(func(id: String) -> bool: return Play.S.runes.has(id))
	return Runes.of(place).filter(func(id: String) -> bool: return _has(id) or not Runes.DEF[id].has("world"))      # one that no altar gives is not hinted at

func _first() -> String:
	if place == "crown": return of()[0] if of() else ""
	for id: String in of(): if _new(id): return id
	if sits(place): return sits(place)
	for id: String in of(): if _has(id): return id
	return ""

func _to(p: String) -> void:
	if p == "crown" and Play.S.runes.is_empty(): return
	place = p
	pick = _first()
	refresh()

func _choose(i: int) -> void:
	if i >= of().size() or place == "crown" and i >= of().size(): return
	var id: String = of()[i]
	if place != "crown" and not _has(id): return
	var again := pick == id
	pick = id
	if not again: Snd.say("rune." + id, 0.4)      # each stone has its own voice
	if mode == "try" and place != "crown":
		if sits(place) == id and again: Arena.O.runes.on.erase(place)
		else: Arena.O.runes.on[place] = id
	refresh()

func refresh() -> void:
	if not visible: return
	if pick and mode != "try": Play.S.seen["b_rune." + pick] = 1
	var n := of().size()
	for i in _stones.size():
		var b := _stones[i]
		b.visible = i < n
		b.position = _seat(i, n) - Vector2(36, 48)
		b.size = Vector2(72, 96)
	_crown.visible = mode != "try" and not Play.S.runes.is_empty()
	_wake.visible = mode == "wake" and place != "crown" and pick != "" and sits(place) != pick and _filling.is_empty()
	_wake.size = Vector2(280, 48)
	_wake.position = Vector2(SHEET.get_center().x - 140.0, SHEET.end.y - 80.0)
	for q: Array in [[_steps, 118.0], [_full, 76.0]]:
		q[0].visible = mode == "try"
		q[0].position = Vector2(SHEET.position.x + PAD, SHEET.end.y - q[1])
		q[0].size = Vector2(SHEET.size.x - PAD * 2.0, 40)
		q[0].get_meta("show").call()
	_show.queue_redraw()

func _seat(i: int, n: int) -> Vector2:
	return Vector2(SHEET.position.x + PAD + 36.0 + i * minf(84.0, (SHEET.size.x - PAD * 2.0 - 72.0) / maxf(1.0, n - 1.0)), SHEET.position.y + 152.0)

# ---- by keys ----

## True when the key was for this board (Main._pressed asks it first).
func key(c: int) -> bool:
	match c:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8: _to(places()[c - KEY_1])
		KEY_UP, KEY_W, KEY_DOWN, KEY_S:
			var i: int = places().find(place)
			_to(places()[0] if i < 0 else places()[posmod(i + (1 if c in [KEY_DOWN, KEY_S] else -1), 8)])
		KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
			var l := of().filter(func(id: String) -> bool: return place == "crown" or _has(id))
			if l.size() < 2: return true
			pick = l[posmod(l.find(pick) + (1 if c in [KEY_RIGHT, KEY_D] else -1), l.size())]
			refresh()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if mode == "try": _choose(of().find(pick))
			else: wake()
			return true
		KEY_ESCAPE:
			if mode != "try": return false
			UI.open("arena")
		KEY_E, KEY_TAB, KEY_L:
			if mode != "try": return false
			UI.open("arena")
		_: return false
	Snd.say("tap", 0.4)
	return true

# ---- waking ----

func wake() -> void:
	if mode != "wake" or place == "crown" or pick == "" or sits(place) == pick or not _filling.is_empty(): return
	if Fight.hp() <= Runes.COST + 1.0: return UI.note("You have no blood to spare")
	_filling = {"id": pick, "t": 0.0}
	Fight.heal_to(Fight.hp() - Runes.COST)
	Snd.say("drip", 6.0)
	Snd.say(Fight._either("rune_fill", "drip"), 2.0)
	refresh()

func _woken() -> void:
	var id: String = _filling.id
	_filling = {}
	Runes.bind(id)
	Runes._sig = ""
	Snd.say(Fight._either("rune_take", "wake"), 3.0)
	Play.save()
	refresh()

func step(dt: float) -> void:
	_t += dt
	man.tick(dt)
	if not _filling.is_empty():
		_filling.t += dt / 1.35
		if _filling.t >= 1.0: _woken()
		_show.queue_redraw()
	_over.queue_redraw()

# ---- drawn ----

## A rune's stone about its middle, h high: its sign cut in it, and red as far up as `fill`. The toolbar, the book's leaf and the arena's board draw theirs with this too.
static func stone(c: CanvasItem, id: String, at: Vector2, h: float, fill := 0.0, a := 1.0, light := 1.0) -> void:
	var k := h / 92.0
	UiLook.put(c, "stone_%d" % (1 + maxi(0, Runes.DEF.keys().find(id)) % 3), at, k, 0.0, Color(light, light, light, a))
	var t := Runes.sign(id)
	if t == null: return
	var s := h * 0.56 / 252.0
	var r := Rect2(at - Vector2(116, 152) * s + Vector2(0, h * 0.005), Vector2(232, 304) * s)
	c.draw_texture_rect(t, Rect2(r.position + Vector2(1.1, 1.3) * k, r.size), false, Color(1, 0.98, 0.9, 0.30 * a))
	c.draw_texture_rect(t, r, false, Color(CUT, 0.80 * a))
	if fill <= 0.0: return
	var y := lerpf(280.0, 24.0, clampf(fill, 0.0, 1.0))
	c.draw_texture_rect_region(t, Rect2(r.position + Vector2(0, y * s), Vector2(232, 304 - y) * s), Rect2(0, y, 232, 304 - y), Color(RED, a))

## One not found yet: a stone with nothing on it.
static func blank(c: CanvasItem, i: int, at: Vector2, h: float, a := 0.34) -> void:
	UiLook.put(c, "stone_%d" % (1 + i % 3), at, h / 92.0, 0.0, Color(1, 1, 1, a))

## A rune's age as three short cuts, red for those it has.
static func age(c: CanvasItem, at: Vector2, n: int, h := 9.0, dark := CUT) -> void:
	for i in 3:
		var x := at.x + (i - 1) * h * 0.95
		c.draw_line(Vector2(x + h * 0.14, at.y - h / 2.0), Vector2(x - h * 0.14, at.y + h / 2.0), Color(1, 1, 1, 0.16) if dark == CUT else Color(dark, 0.0), h * 0.52, true)
		c.draw_line(Vector2(x + h * 0.14, at.y - h / 2.0), Vector2(x - h * 0.14, at.y + h / 2.0), Color("c23a2a") if i <= n else Color(dark, 0.55), h * 0.34, true)

func _paint_rock(c: Control) -> void:
	UiLook.lay(c, "bildstone", Rect2(6, 12, 712, 800), Color(0, 0, 0, 0.30))      # its shadow
	UiLook.lay(c, "bildstone", Rect2(0, 0, 712, 800))
	c.draw_set_transform(Vector2(356, 652), 0.0, Vector2(1.0, 0.16))
	for i in 4: c.draw_circle(Vector2.ZERO, 66.0 - i * 9.0, Color(0.08, 0.07, 0.06, 0.13), true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)

func _paint(c: Control) -> void:
	for i in 8:
		var p: String = places()[i]
		var at := niche(i)
		var id := sits(p)
		var here := p == place
		var over := _niches[i].is_hovered()
		if here or over:
			var l := _niche_line(at, 5.0)
			c.draw_polyline(l, Color(CUT, 0.9 if here else 0.4), 6.5, true)
			c.draw_polyline(l, UiLook.GOLD if here else Color(UiLook.GOLD, 0.55), 3.0, true)
		if id:
			var f := _blood(p)
			if not _filling.is_empty() and _filling.id in Runes.of(p): f = 0.0
			stone(c, id, at + Vector2(0, -7), 82.0, f, 1.0, 1.12 if over else 1.0)
			age(c, at + Vector2(0, 41), _step(id))
		elif here and pick and not _filling.is_empty(): pass
		if Runes.of(p).any(_new): UiLook.put(c, "new", at + Vector2(38, -46), 1.5)
		var on := here or over
		UiLook.write(c, Runes.PLACE[p], at + Vector2(0, 74), 19, Color("fff6dd") if on else Color("f3ead2") if id else Color("cfc8b8"), UiLook.bold, 0.5, 2.2, Color(0.13, 0.10, 0.08, 0.85))
	# Ár, and Bear strength once the Old Man has given it, over his head
	var up := Runes.ALWAYS.filter(func(id: String) -> bool: return Play.S.runes.has(id)) if mode != "try" else []
	if up.any(_new): UiLook.put(c, "new", Vector2(356.0 + up.size() * 33.0, 92.0), 1.5)
	for i in up.size(): stone(c, up[i], Vector2(356.0 + (i - (up.size() - 1) / 2.0) * 66.0, 128.0), 78.0, 1.0, 1.0, 1.15 if _crown.is_hovered() or place == "crown" else 1.0)
	_paint_sheet(c)

func _niche_line(at: Vector2, grow: float) -> PackedVector2Array:
	var w := NICHE.x / 2.0 + grow
	var h := NICHE.y / 2.0 + grow
	var l := PackedVector2Array([at + Vector2(-w, h)])
	for i in 17: l.append(at + Vector2(-cos(i / 16.0 * PI) * w, -h + w - sin(i / 16.0 * PI) * w))
	l.append(at + Vector2(w, h))
	l.append(at + Vector2(-w, h))
	return l

func _paint_sheet(c: Control) -> void:
	var r := SHEET
	var x := r.position.x + PAD
	var y := r.position.y
	var w := r.size.x - PAD * 2.0
	UiLook.box_on(c.get_canvas_item(), r, "vellum", "card", true)
	var crown := place == "crown"
	UiLook.write(c, "Always with you" if crown else Runes.PLACE[place], Vector2(x, y + 50.0), 31, UiLook.INK, UiLook.bold)
	if not crown:
		var how: Variant = Runes.HOW[place]
		if how is String: UiLook.write(c, how, Vector2(x + w, y + 48.0), 19, UiLook.SOFT, UiLook.italic, 1.0)
		else: _keys(c, how, Vector2(x + w, y + 41.0))
		UiLook.write(c, "Filled by the blood you draw." if place in Runes.MOVES else "Always with you.", Vector2(x, y + 77.0), 18, UiLook.SOFT, UiLook.italic)
	var l := of()
	for i in l.size():
		var at := _seat(i, l.size())
		var id: String = l[i]
		if not crown and not _has(id):
			blank(c, i, at, 78.0)
			continue
		var on := crown or sits(place) == id
		if pick == id:
			c.draw_style_box(_ring(), Rect2(at - Vector2(37, 47), Vector2(74, 94)))
		stone(c, id, at, 86.0, clampf((_filling.t - 0.18) / 0.8, 0.0, 1.0) if not _filling.is_empty() and _filling.id == id else 1.0 if on and _filling.is_empty() else 0.0, 1.0, 1.1 if _stones[i].is_hovered() else 1.0)
		if _new(id): UiLook.put(c, "new", at + Vector2(30, -40), 1.4)
	_rule(c, x, y + 212.0, w)
	if pick == "":
		var words := UiLook.evenly("No rune of this place has come to you yet.", w - 40.0, 20, UiLook.italic)
		for i in words.size(): UiLook.write(c, words[i], Vector2(x + w / 2.0, y + 250.0 + i * 26.0), 20, UiLook.SOFT, UiLook.italic, 0.5)
		return
	var words_ := Text.file("ui")
	var D: Dictionary = Runes.DEF.get(pick, {"n": words_.get("rune." + pick, Runes.called(pick)), "x": words_["rune.%s.gives" % pick]} if crown else {})
	UiLook.write(c, D.n if crown else Runes.called(pick), Vector2(x, y + 246.0), 27, UiLook.INK, UiLook.bold)
	var now := crown or sits(place) == pick and _filling.is_empty()
	if now and mode != "try": UiLook.write(c, "awake", Vector2(x + w, y + 245.0), 20, UiLook.RUBRIC, UiLook.italic, 1.0)
	var top := y + 262.0
	if not crown: top += w * UiRuneTales.HIGH / UiRuneTales.WIDE + 4.0      # the scene itself moves and is drawn over it (_paint_over)
	for s: String in UiLook.evenly(D.x, w, 20):
		top += 25.0
		UiLook.write(c, s, Vector2(x, top), 20, UiLook.INK)
	if crown: return
	if D.has("lays") or D.has("bites"):
		top += 32.0
		var at := x
		if D.has("lays"): at = _marks(c, "Leaves them", D.lays, Vector2(at, top)) + 18.0
		if D.has("bites"): _marks(c, "Worse for the", D.bites, Vector2(at, top))
	top += 18.0
	_rule(c, x, top, w)
	# how far it has grown: what it is, and what the two next ages bring
	var n := _step(pick)
	for i in 2:
		var has_ := n > i
		var lines := UiLook.evenly(D.up[i], w - 118.0, 18)
		top += 25.0
		age(c, Vector2(x + 13.0, top - 6.0), i + 1, 11.0, UiLook.INK)
		UiLook.write(c, Runes.AGE[i + 1], Vector2(x + 34.0, top), 18, UiLook.RUBRIC if has_ else UiLook.SOFT, UiLook.medium)
		for j in lines.size():
			if j: top += 21.0
			UiLook.write(c, lines[j], Vector2(x + 118.0, top), 18, UiLook.INK if has_ else Color(UiLook.SOFT, 0.85), null if has_ else UiLook.italic)
	if mode != "try" and n < 2:      # so far on its way there, as a cut that fills
		top += 17.0
		var u := Runes.grown(pick)
		c.draw_line(Vector2(x, top), Vector2(x + w, top), Color(UiLook.SOFT, 0.30), 4.0, true)
		if u > 0.01: c.draw_line(Vector2(x, top), Vector2(x + w * u, top), UiLook.RUBRIC, 4.0, true)
	# what folk tell of it, at the foot of the sheet, if there is room for it
	var told := UiLook.evenly(Runes.tale(pick), w - 30.0, 18, UiLook.italic) if Runes.tale(pick) else []
	var foot := r.end.y - (134.0 if mode == "try" else 100.0) - 23.0 * (told.size() - 1)      # two rows of buttons stand there where he tries them
	if foot > top + 34.0: for i in told.size(): UiLook.write(c, told[i], Vector2(x + w / 2.0, foot + 23.0 * i), 18, UiLook.SOFT, UiLook.italic, 0.5)
	if mode != "try" and not now and _filling.is_empty() and not _wake.visible:
		UiLook.write(c, "Asleep. Your blood wakes it, at your altar.", Vector2(x + w / 2.0, r.end.y - 38.0), 18, UiLook.SOFT, UiLook.italic, 0.5)

static var _box: StyleBoxFlat
static func _ring() -> StyleBoxFlat:
	if _box == null:
		_box = StyleBoxFlat.new()
		_box.bg_color = Color(0.45, 0.28, 0.12, 0.16)
		_box.border_color = Color(UiLook.RUBRIC, 0.85)
		_box.set_border_width_all(2)
		_box.set_corner_radius_all(9)
		_box.anti_aliasing_size = 0.8
	return _box

static func _rule(c: CanvasItem, x: float, y: float, w: float) -> void:
	c.draw_line(Vector2(x, y), Vector2(x + w, y), Color(UiLook.SOFT, 0.35), 1.2, true)

func _keys(c: Control, how: Array, at: Vector2) -> void:
	var x := at.x
	if how[-1] == "held":
		UiLook.write(c, "held", at + Vector2(0, 7), 19, UiLook.SOFT, UiLook.italic, 1.0)
		x -= UiLook.wide("held", 19, UiLook.italic) + 8.0
		how = how.slice(0, -1)
	for i in range(how.size() - 1, -1, -1):
		var w := UiLook.key(c, how[i], Vector2.ZERO, 1.0, true)
		UiLook.key(c, how[i], Vector2(x - w / 2.0, at.y))
		x -= w + 6.0

func _marks(c: Control, words: String, l: Array, at: Vector2) -> float:
	UiLook.write(c, words, at, 18, UiLook.SOFT, UiLook.italic)
	var x := at.x + UiLook.wide(words, 18, UiLook.italic) + 19.0
	for m: String in l:
		RuneMarks.sign_of(c, m, Vector2(x, at.y - 5.0), 0.72, 1.0, 0.0)
		UiLook.write(c, m, Vector2(x + 15.0, at.y), 18, UiLook.INK, UiLook.medium)
		x += UiLook.wide(m, 18, UiLook.medium) + 40.0
	return x - 18.0

## What moves: the scene, and his blood on its way.
func _paint_over(c: Control) -> void:
	if pick and place != "crown":
		var x := SHEET.position.x + PAD
		var w := SHEET.size.x - PAD * 2.0
		var k := w / UiRuneTales.WIDE
		var r := Rect2(x, SHEET.position.y + 260.0, w, UiRuneTales.HIGH * k)
		c.draw_rect(r, Color(1.0, 0.98, 0.90, 0.30))
		c.draw_set_transform(r.position, 0.0, Vector2(k, k))
		UiRuneTales.draw(c, pick, Vector2.ZERO, _t)
		c.draw_set_transform(Vector2.ZERO)
		c.draw_rect(r, Color(UiLook.SOFT, 0.55), false, 1.4, true)
	if _filling.is_empty(): return
	var to := niche(places().find(place)) + Vector2(0, -7)
	var from := DOOR.get_center() + Vector2(-34.0 if to.x < 356.0 else 34.0, 26.0)
	var u: float = _filling.t
	stone(c, _filling.id, to, 82.0, clampf((u - 0.18) / 0.8, 0.0, 1.0), 1.0)
	for i in 9:
		var q := (u - i * 0.075) / 0.26
		if q <= 0.0 or q >= 1.0: continue
		var at := from.lerp(to + Vector2((i % 3 - 1) * 9.0, 8.0), q) - Vector2(0, sin(q * PI) * 46.0)
		c.draw_circle(at, 5.4 - (i % 3) * 0.9, Color(CUT, 0.9), true, -1.0, true)
		c.draw_circle(at, 4.0 - (i % 3) * 0.8, RED.lightened(0.1), true, -1.0, true)
