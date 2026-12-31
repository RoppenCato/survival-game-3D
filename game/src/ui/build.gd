class_name UiBuild
extends UiPanel
## The board of pieces, up while Builder.is_open: every kind he can build as a picture with its price, in groups, all at once. A press takes it in hand
## and he is back at his building; 1 to 6 with the pointer on one puts it in that place of his six. The right button, Tab or Escape shuts it.

const TILE := Vector2(104, 102)
const GAP := 6.0
const HEAD := 25.0
const MOST := 13          ## tiles across
const ROWS := [["Floors and stairs", "Timbers"], ["Walls"], ["Turf roof", "Roof", "Low roof"], ["In the house"], ["Out of doors", "The ground"], ["Decorations"]]

var _s := 1.0                   ## how large all of it is drawn: smaller where there are more rows, or longer ones, than the glass has room for
var _board := Rect2()
var _heads: Array = []          ## [words, place]
var _tiles: Array[Button] = []
var _plate: UiSlate

func build() -> void:
	dim = 0.22
	_plate = UiSlate.on(self, _paint)
	resized.connect(func(): if visible: refresh())
	gui_input.connect(_on_glass)

func _on_glass(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed): return
	if e.button_index == MOUSE_BUTTON_RIGHT: Builder.close_board()
	elif e.button_index == MOUSE_BUTTON_LEFT:
		for i in 6:
			if Rect2(UiPieces.belt_at(size, i) - Vector2.ONE * 33.0, Vector2.ONE * 66.0).has_point(e.position) and Builder.may(Builder.six()[i]): _take(Builder.six()[i])

func enter(_id: Variant) -> void:
	UiPieces.bake()
	refresh()

func leave() -> void:
	Play.S.seen["pieces"] = 1
	for t in _tiles: Play.S.seen["p_" + t.get_meta("k")] = 1

func _take(k: String) -> void:
	Snd.say("take", 0.5)
	Builder.choose(k)
	Builder.close_board()

## The six have changed: drawn anew where they lie, so that the pointer keeps the tile it is on.
func again() -> void:
	for t in _tiles: t.queue_redraw()
	_plate.queue_redraw()

func refresh() -> void:
	for t in _tiles:
		remove_child(t)
		t.queue_free()
	_tiles.clear()
	_heads.clear()
	# the rows, without what he cannot build yet; short ones share a line
	var groups := {}
	var all := Camp.groups()
	for g in all:
		var of: Array = g[1].filter(func(k): return Builder.may(k))
		if of: groups[g[0]] = of
	var rows: Array = []
	for r in ROWS + [all.map(func(g): return g[0]).filter(func(n): return not ROWS.any(func(q): return n in q))]:
		var line: Array = r.filter(func(n): return groups.has(n))
		if line.is_empty(): continue
		if rows and _across(rows[-1] + line, groups) <= MOST and groups.values().reduce(func(n, l): return n + l.size(), 0) < 34: rows[-1].append_array(line)
		else: rows.append(line)
	var wide := 0.0
	for r in rows: wide = maxf(wide, _wide(r, groups))
	var high := rows.size() * (HEAD + TILE.y + 9.0) - 9.0
	var room := size.y - 150.0
	_s = minf(1.0, minf((room - 60.0) / high, (size.x - 76.0) / wide))
	wide *= _s
	high *= _s
	_board = Rect2(((size.x - wide) / 2.0 - 28.0), maxf(10.0, (room - high - 48.0) / 2.0), wide + 56.0, high + 48.0)
	_board.position = _board.position.round()
	var y := _board.position.y + 22.0
	for r in rows:
		var x := _board.position.x + 28.0
		for n in r:
			_heads.append([n, Vector2(x + 2.0, y + 17.0 * _s)])
			for k in groups[n]:
				_tile(k, Vector2(x, y + HEAD * _s))
				x += (TILE.x + GAP) * _s
			x += 20.0 * _s
		y += (HEAD + TILE.y + 9.0) * _s
	move_child(_plate, 0)
	_plate.queue_redraw()

func _across(r: Array, groups: Dictionary) -> int:
	return r.reduce(func(n, g): return n + groups[g].size(), 0)

func _wide(r: Array, groups: Dictionary) -> float:
	return _across(r, groups) * (TILE.x + GAP) - GAP + (r.size() - 1) * 20.0

func _tile(k: String, at: Vector2) -> void:
	var b := button(self, "", _take.bind(k), "Bare")
	b.position = at
	b.size = TILE * _s
	b.set_meta("k", k)
	b.name = "piece_" + k
	b.draw.connect(_paint_tile.bind(b, k))
	b.mouse_entered.connect(func():
		Builder.over = k
		Snd.say("tap", 0.14, 1.5))
	b.mouse_exited.connect(func(): if Builder.over == k: Builder.over = "")
	for s in [b.mouse_entered, b.mouse_exited]: s.connect(b.queue_redraw)
	_tiles.append(b)

func _paint(c: Control) -> void:
	UiLook.board(c, _board)
	for h in _heads: UiLook.write(c, h[0], h[1], roundi(17.0 * maxf(_s, 0.88)), UiLook.OCHRE, UiLook.bold)
	UiPieces.belt(c, size, true)

func _paint_tile(b: Button, k: String) -> void:
	var r := Rect2(Vector2.ZERO, TILE)
	b.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_s, _s))
	var cost := Builder.price(k)
	var can := Play.can(cost)
	var over := b.is_hovered()
	UiLook.nine(b, "slot", r, Color(1.35, 1.28, 1.15) if over else Color.WHITE)
	UiPieces.put(b, k, Vector2(TILE.x / 2.0, 33.0), 70.0 if over else 66.0, Color.WHITE if can else Color(1, 1, 1, 0.62))
	var name := Builder.label(k)
	var big := 15
	while big > 11 and UiLook.wide(name, big, UiLook.medium) > TILE.x - 8.0: big -= 1
	UiLook.write(b, name, Vector2(TILE.x / 2.0, 76.0), big, UiLook.BRIGHT if over else UiLook.CREAM if can else UiLook.DIM, UiLook.medium, 0.5)
	var w := -7.0
	for i in cost: w += 19.0 + UiLook.wide(str(cost[i]), 14, UiLook.bold) + 7.0
	var x := (TILE.x - w) / 2.0
	for i in cost:
		UiLook.draw_icon(b, i, Vector2(x + 9.0, 89.0), 19.0)
		UiLook.write(b, str(cost[i]), Vector2(x + 19.0, 94.0), 14, UiLook.BRIGHT if Play.count(i) >= cost[i] else UiLook.SHORT, UiLook.bold, 0.0, 1.6)
		x += 19.0 + UiLook.wide(str(cost[i]), 14, UiLook.bold) + 7.0
	var place := Builder.six().find(k)
	if place >= 0: UiLook.write(b, str(place + 1), Vector2(8.0, 18.0), 14, Color(UiLook.GOLD, 0.95), UiLook.bold, 0.0, 1.5)
	if k == Builder.k: b.draw_rect(r.grow(-1.5), UiLook.GOLD, false, 2.4)
	if Play.S.seen.has("pieces") and not Play.S.seen.has("p_" + k): UiLook.put(b, "new", Vector2(TILE.x - 11.0, 12.0), 0.9)
