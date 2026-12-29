class_name UiReckoning
extends RefCounted
## How a raid went, in pictures and few words: what came home and what still lies there, who went and how they are, how many of theirs lie, and how long it took. On the raids' board after a trial, and as a
## board at the edge of the glass when he sails from a place in the game (ui/raid_hud.gd). q: Raid.last.

const KINDS := ["chest", "barrel", "sack", "crate", "bale", "ham", "cross", "bell"]
static var _sheet: Array = []      ## [the things in their light, the same with their ink line]
static var _cell := 128.0

static func start() -> void: _sheet = []

static func _bake() -> void:
	if _sheet.size() and is_instance_valid(_sheet[1]): return
	_cell = UiPieces.cell(74.0)
	_sheet = UiPieces.sheet(KINDS.size(), 1, _cell)
	for i in KINDS.size():
		var g: Dictionary = RaidLoot.GREAT[KINDS[i]]
		var n: Node3D = RaidDress.shape(g.shape) if g.has("shape") else Fig.thing(g.model)
		if n == null: continue
		var turn := Basis(Vector3.RIGHT, 0.40) * Basis(Vector3.UP, -0.62)
		var all: Array = [n] + n.find_children("*", "MeshInstance3D", true, false)
		var box := AABB()
		for m: Node in all: if m is MeshInstance3D and m.mesh: box = UiPieces._seen(m.mesh.get_aabb(), turn) if box.size == Vector3.ZERO else box.merge(UiPieces._seen(m.mesh.get_aabb(), turn))
		for m: Node in all: if m is MeshInstance3D and m.mesh: UiPieces.stand(_sheet[0], m.mesh, turn, box, 0.84 / maxf(box.size.x, box.size.y), Vector2(i, 0))
		n.free()

## A great thing's picture about a point.
static func thing(c: CanvasItem, k: String, at: Vector2, w: float, tint := Color.WHITE) -> void:
	_bake()
	var i := KINDS.find(k)
	RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), _sheet[1].get_texture().get_rid(), Rect2(i * _cell, 0, _cell, _cell), tint)

const LINE := 74.0

## Its height for so many rows; w wide.
static func high(q: Dictionary, w: float) -> float: return 108.0 + _rows(q, w) * LINE + _crew(q, w).size() * 28.0 + (12.0 if q.get("crew", []).size() else 0.0)
## Those who went, row by row.
static func _crew(q: Dictionary, w: float) -> Array:
	var o := []
	var x := w
	for p: Array in q.get("crew", []):
		var l := 40.0 + UiLook.wide(p[0], 17, UiLook.bold)
		if x + l - 14.0 > w:
			o.append([])
			x = 0.0
		o[-1].append([p, x])
		x += l
	return o
static func _rows(q: Dictionary, w: float) -> int: return maxi(1, ceili(_all(q).size() / floorf(w / LINE)))

## [picture, how many, whether it came home]: the great things one by one, the small ones heaped.
static func _all(q: Dictionary) -> Array:
	var o := []
	for it: String in q.get("small", {}): if int(q.small[it]) > 0: o.append([it, int(q.small[it]), true, false])
	for g: Array in q.get("great", []): if g[1]: o.append([g[0], 1, true, true])
	for g: Array in q.get("great", []): if not g[1]: o.append([g[0], 1, false, true])
	return o

static func paint(c: CanvasItem, q: Dictionary, o: Vector2, w: float) -> void:
	var fell: bool = q.how == "fell"
	UiLook.write(c, RaidPlaces.name_of(q.place), o + Vector2(0, 26), 28, UiLook.GOLD, UiLook.bold)
	var x := o.x + UiLook.wide(RaidPlaces.name_of(q.place), 28, UiLook.bold) + 16.0
	UiLook.write(c, "he fell" if fell else "home again" if q.home > 0 else "home with nothing", Vector2(x, o.y + 26), 20, Color("e0a08c") if fell else UiLook.CREAM, UiLook.italic)
	var m := int(q.secs)
	UiLook.write(c, "%d:%02d" % [m / 60, m % 60], o + Vector2(w, 26), 20, UiLook.DIM, UiLook.bold, 1.0)
	# what it was worth: a bar, full where all of the place came home
	var bar := Rect2(o + Vector2(0, 42), Vector2(w - 96.0, 13))
	c.draw_rect(bar.grow(1.5), Color(0.13, 0.08, 0.05, 0.85))
	c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(float(q.home) / maxf(1.0, q.of), 0.0, 1.0), bar.size.y)), UiLook.GOLD)
	UiLook.draw_icon(c, "silver", o + Vector2(w - 74.0, 48), 30.0)
	UiLook.write(c, "%d" % q.home, o + Vector2(w - 54.0, 56), 20, UiLook.BRIGHT, UiLook.bold)
	UiLook.write(c, "of %d" % q.of, o + Vector2(w, 55), 15, UiLook.DIM, UiLook.bold, 1.0)
	var y := o.y + 70.0
	var per := int(w / LINE)
	var L := _all(q)
	for i in L.size():
		var at := Vector2(o.x + (i % per + 0.5) * LINE, y + (i / per + 0.5) * LINE)
		var tint := Color.WHITE if L[i][2] else Color(0.25, 0.22, 0.20, 0.55)      # what is still there: a shadow
		if L[i][3]: thing(c, L[i][0], at, 66.0, tint)
		else:
			UiLook.draw_icon(c, L[i][0], at, 54.0, tint)
			UiLook.write(c, str(L[i][1]), at + Vector2(27, 26), 17, UiLook.BRIGHT, UiLook.bold, 1.0, 2.2)
	y += _rows(q, w) * LINE + 10.0
	# who went, and how they are
	for L_: Array in _crew(q, w):
		for e: Array in L_:
			var p: Array = e[0]
			var col: Color = {"whole": Color("a8c47a"), "hurt": Color("d8ba5c"), "lost": Color("d5735b")}[p[1]]
			_man(c, Vector2(o.x + e[1] + 11, y + 14), 1.15, col, p[1] == "lost")
			UiLook.write(c, p[0], Vector2(o.x + e[1] + 26, y + 20), 17, col, UiLook.bold)
		y += 28.0
	if q.get("crew", []).size(): y += 12.0
	# theirs: a man for each, dark where he lies
	var step := minf(27.0, (w - 130.0) / maxf(1.0, q.men))
	for i in int(q.men): _man(c, Vector2(o.x + 9 + i * step, y + 12), 0.95 * minf(1.0, step / 25.0), Color("cf5a45") if i < int(q.dead) else Color(0.86, 0.78, 0.62, 0.55), i < int(q.dead))
	if not q.roused and not fell: UiLook.write(c, "Nobody woke", Vector2(o.x + w, y + 18), 19, UiLook.GOLD, UiLook.bold, 1.0)
	elif q.men: UiLook.write(c, "%d of %d lie there" % [q.dead, q.men], Vector2(o.x + w, y + 18), 16, UiLook.DIM, UiLook.italic, 1.0)

## A man in a few strokes; lies: he is down.
static func _man(c: CanvasItem, o: Vector2, s: float, col: Color, lies: bool) -> void:
	var P := [Vector2(-5, 9), Vector2(-4.4, -1.5), Vector2(0, -4), Vector2(4.4, -1.5), Vector2(5, 9)]
	var turn := func(v: Vector2) -> Vector2: return o + (Vector2(v.y, v.x + 5.0) if lies else v) * s
	c.draw_colored_polygon(PackedVector2Array(P.map(turn)), col)
	c.draw_circle(turn.call(Vector2(0, -8.2)), 3.6 * s, col)
