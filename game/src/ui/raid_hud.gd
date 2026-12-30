class_name UiRaidHud
extends Control
## What stands on the glass in a raid, and no more: what is called out, over the head of who calls it; his fellows' names, with how they are, under his own bars; and the row of orders while G has it up.

const TILE := Vector2(92, 84)
const NAMES := {"with": "With me", "hold": "Hold here", "charge": "At them", "door": "The door", "carry": "Carry", "ship": "To the ship", "wall": "Shield wall", "ashore": "Ashore", "home": "As you like"}
const STAYS := 3.4                ## seconds a call stands

static var it: UiRaidHud
static var calls: Array = []      ## {b: who, s, t, ours}
static var _went := 0.0           ## the reckoning stands so long yet
static var up := 0.0              ## the row of orders is up, so long yet

static func start() -> void:
	calls = []
	up = 0.0
	_went = 0.0
	UiReckoning.start()
	UiSides.start()

static func _there() -> void:
	if it != null and is_instance_valid(it) or UI.it == null: return
	it = UiRaidHud.new()
	it.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	it.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.it.hud.add_child(it)
	UI.it.hud.move_child(it, 1)

static func call_out(b: Foe, s: String, ours := false) -> void:
	_there()
	for q: Dictionary in calls.duplicate(): if is_same(q.b, b): calls.erase(q)
	if calls.size() > 2: calls.pop_front()
	calls.append({"b": b, "s": s, "t": 0.0, "ours": ours})

## G: the orders come up, and go again; a number gives one.
static func turn() -> void:
	if Fellow.crew.is_empty() and not Hird.can_call(): return
	_there()
	up = 0.0 if up > 0.0 else 4.0

static func pick(n: int) -> bool:
	if up <= 0.0: return false
	up = 0.0
	var L := Fellow.words()
	if n < L.size(): Fellow.tell(L[n])
	return true

## He sails from a place: how it went stands at the edge of the glass a while.
static func reckon() -> void:
	_there()
	_went = 11.0

static func tick(real: float) -> void:
	UiSides.tick(real)
	_went = maxf(0.0, _went - real)
	for q: Dictionary in calls.duplicate():
		q.t += real
		if q.t > STAYS or not is_instance_valid(q.b): calls.erase(q)
	up = maxf(0.0, up - real)
	if it != null and is_instance_valid(it): it.queue_redraw()
	elif Fellow.crew.size(): _there()

func _draw() -> void:
	if UI.is_open() != "" or Main.it.view.shows != null: return
	var cam: Camera3D = Main.it.cam
	for q: Dictionary in calls:
		if not is_instance_valid(q.b): continue
		var p: Vector3 = q.b.position + Vector3(0, 2.25 if q.b.alive else 0.8, 0)
		if cam.is_position_behind(p): continue
		var at := cam.unproject_position(p)
		if not Rect2(Vector2(40, 40), size - Vector2(80, 160)).has_point(at): continue
		var a := smoothstep(0.0, 0.15, q.t) * (1.0 - smoothstep(STAYS - 0.5, STAYS, q.t))
		var L := UiLook.evenly(q.s, 330.0, 19)
		for i in L.size(): UiLook.write(self, L[i], at - Vector2(0, (L.size() - 1 - i) * 23.0 + 6.0), 19, Color(Color("d8e4b8") if q.ours else UiLook.CREAM, a), UiLook.bold, 0.5, 2.4)
	if Raid.here != "" or up > 0.0 or Fellow.crew.any(func(f: Fellow) -> bool: return f.foe != null): _crew()
	if up > 0.0: _orders()
	if _went > 0.0 and Raid.last.size():
		var w := 470.0
		var high := UiReckoning.high(Raid.last, w)
		var o := Vector2(58.0, size.y / 2.0 - high / 2.0 - 10.0)      # to the left: to the right stands the quest he follows
		modulate.a = smoothstep(0.0, 1.2, _went) * smoothstep(0.0, 0.5, 11.0 - _went)
		UiLook.board(self, Rect2(o - Vector2(26, 22), Vector2(w + 52, high + 44)))
		UiReckoning.paint(self, Raid.last, o, w)
	else: modulate.a = 1.0

## His fellows under his own bars, on the same dark wood: a name and how much is left of each. More than six stand in two rows beside each other.
func _crew() -> void:
	var L := Fellow.crew.filter(func(f: Fellow) -> bool: return is_instance_valid(f.b))
	if L.is_empty(): return
	var rows := mini(6, L.size())
	var wide := 0.0
	for f: Fellow in L: wide = maxf(wide, UiLook.wide(f.name_ if f.name_ else f.b.K.n, 19, UiLook.bold))
	var w := wide + 126.0
	var o := Vector2(18, 106 if UiVitals.in_corner() else 16)
	UiLook.box_on(get_canvas_item(), Rect2(o, Vector2(w * ceilf(L.size() / 6.0) + 26.0, rows * 28.0 + 26.0)), "wood", "board", false)
	for n in L.size():
		var f: Fellow = L[n]
		var at := o + Vector2(20.0 + w * (n / 6), 15.0 + 28.0 * (n % 6))
		var down: bool = f.mood == "down"
		UiLook.write(self, f.name_ if f.name_ else f.b.K.n, at + Vector2(0, 20), 19, Color("f0a48c") if down else UiLook.CREAM, UiLook.bold)
		if down: UiLook.write(self, "is down", at + Vector2(wide + 12.0, 20), 18, Color("f0a48c"), UiLook.bold)
		else:
			var r := Rect2(at + Vector2(wide + 12.0, 8), Vector2(92, 11))
			draw_rect(r.grow(2.0), Color(0.09, 0.05, 0.03, 0.95))
			draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(f.b.hp / f.b.most, 0.0, 1.0), r.size.y)), Color("83ab4c") if f.b.hp > f.b.most * 0.35 else Color("cc5540"))

func _orders() -> void:
	var L := Fellow.words()
	var n := L.size()
	var o := Vector2(size.x / 2.0 - n * (TILE.x + 8.0) / 2.0 + 4.0, size.y - 214.0 - UiVitals.lift())
	var a := smoothstep(0.0, 0.12, up) * smoothstep(0.0, 0.10, 4.0 - up)
	for i in n:
		var k: String = L[i]
		var r := Rect2(o + Vector2(i * (TILE.x + 8.0), 0), TILE)
		draw_rect(r, Color(0.13, 0.08, 0.05, 0.86 * a))
		draw_rect(r, Color(UiLook.GOLD, (0.95 if Fellow.order.k == k else 0.35) * a), false, 2.0)
		UiLook.write(self, str(i + 1), r.position + Vector2(8, 18), 15, Color(UiLook.OCHRE, a), UiLook.bold)
		glyph(self, k, r.position + Vector2(TILE.x / 2.0, 36), Color(UiLook.GOLD, a))
		UiLook.write(self, NAMES[k], r.position + Vector2(TILE.x / 2.0, TILE.y - 9), 14, Color(UiLook.CREAM, a), UiLook.bold, 0.5)

## Each order as a few strokes.
static func glyph(c: CanvasItem, k: String, o: Vector2, col: Color) -> void:
	var line := func(L: Array, w := 2.6) -> void: c.draw_polyline(PackedVector2Array(L.map(func(q: Array) -> Vector2: return o + Vector2(q[0], q[1]))), col, w, true)
	var man := func(x: float, y: float, s: float) -> void:
		c.draw_circle(o + Vector2(x, y - 9.0 * s), 4.2 * s, col)
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(x - 6 * s, y + 9 * s), o + Vector2(x - 5 * s, y - 2 * s), o + Vector2(x, y - 4.5 * s), o + Vector2(x + 5 * s, y - 2 * s), o + Vector2(x + 6 * s, y + 9 * s)]), col)
	match k:
		"with", "ashore":
			man.call(0.0, 0.0, 1.15)
			man.call(-17.0, 5.0, 0.8)
			man.call(17.0, 5.0, 0.8)
		"hold":
			c.draw_arc(o, 15.0, 0.0, TAU, 40, col, 2.6, true)
			c.draw_circle(o, 4.5, col)
			line.call([[-15, 0], [-5, 0]])
			line.call([[5, 0], [15, 0]])
		"charge":
			line.call([[-14, 13], [12, -13]], 3.0)
			line.call([[14, 13], [-12, -13]], 3.0)
			line.call([[4, -14], [13, -14], [13, -5]], 3.0)
			line.call([[-4, -14], [-13, -14], [-13, -5]], 3.0)
		"door":
			line.call([[-9, 15], [-9, -13], [9, -13], [9, 15]], 3.0)
			line.call([[-3, -13], [-3, 15]], 1.6)
			line.call([[3, -13], [3, 15]], 1.6)
			line.call([[-15, 2], [15, -4]], 4.0)
		"carry":
			line.call([[-15, -2], [-15, 13], [15, 13], [15, -2], [-15, -2]])
			line.call([[-15, -2], [-11, -10], [11, -10], [15, -2]])
			c.draw_rect(Rect2(o + Vector2(-3, -1), Vector2(6, 7)), col)
		"wall":
			for x: float in [-14.0, 0.0, 14.0]:
				c.draw_circle(o + Vector2(x, 1), 9.0, Color(col, col.a * 0.30))
				c.draw_arc(o + Vector2(x, 1), 9.0, 0.0, TAU, 28, col, 2.4, true)
				c.draw_circle(o + Vector2(x, 1), 2.6, col)
		"home":
			line.call([[-14, 14], [-14, -2], [0, -15], [14, -2], [14, 14], [-14, 14]])
			line.call([[-4, 14], [-4, 3], [4, 3], [4, 14]], 1.8)
		"ship":
			line.call([[-19, 1], [-14, 11], [14, 11], [19, 1]], 3.0)
			line.call([[0, 10], [0, -16]])
			line.call([[-10, -13], [10, -13], [8, 1], [-8, 1], [-10, -13]], 1.8)
