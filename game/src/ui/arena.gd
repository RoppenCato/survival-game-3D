class_name UiArena
extends UiPanel
## The arena's board (Robin, 2026-12-28: "Update the arena so I can try combat with other humans to get a feel"): whom he meets, what he has and wears, how hard they are, all seen at once.
## A press on a man brings one more of him, the right button takes one away. It comes up when the arena is chosen on the start screen, and on Esc in the ring; Enter begins, and fights again.

const FOE := Vector2(104, 100)
const ARM := Vector2(74, 74)
const W := 1180.0
const H := 864.0
const D := 52.0              ## what the trolls' row takes
## The weapons lie by their kind, in two rows of three heaps that stand under each other.
const HEAPS := [["Blades", ["woodSword", "ironSword", "longSword", "seax"]], ["Axes", ["stoneAxe", "flintAxe", "raidAxe", "daneAxe", "throwAxe"]], ["In the other hand", ["torch", "shield"]],
	["Spears", ["stoneSpear", "flintSpear", "raidSpear"]], ["Clubs", ["cudgel", "morningStar", "maul"]], ["Bows", ["bow", "elmBow", "crossbow"]]]
const L := 40.0              ## from the board's edge
const SEEN := Vector2(96, 74)      ## his picture on the tile
const MOST := 8              ## in the ring at once
const HARDS := [["still", "They stand still"], ["mild", "Mild"], ["game", "As in the game"], ["fierce", "Fierce"]]
const WEARS := [["rags", "Rags"], ["leather", "Leather"], ["wolf", "Wolf-skin"], ["bear", "The bear cape"]]

var _show: UiSlate
var _tiles: Array[Button] = []
var _chips: Array = []
var _sets: Array[Button] = []
var _fight: Button
var _heads: Array = []       ## [words, place]
var _words: Array = []       ## the same for the heaps of weapons

func build() -> void:
	dim = 0.34
	_show = UiSlate.on(self, _paint)
	for q: Array in Arena.KINDS + Arena.TROLLS:
		var k: String = q[0]
		_tile(k, FOE, _paint_foe, _more.bind(k), _less.bind(k))
	for s: Array in Arena.SETS:
		var b := button(self, s[0], func() -> void:
			Arena.O.who = s[1].duplicate()
			refresh(), "Chip")
		b.toggle_mode = true
		b.set_meta("who", s[1])
		_sets.append(b)
	for k: String in Arena.ARMS + ["shield"]: _tile(k, ARM, _paint_arm, _hold.bind(k), _hold.bind(k))
	for q: Array in [["wear", WEARS], ["hard", HARDS], ["turns", [[1, "One"], [2, "Two"], [3, "Three"]]], ["safe", [[false, "He can fall"], [true, "He cannot fall"]]]]:
		var row := chips(self, q[1], func() -> Variant: return Arena.O[q[0]], func(v: Variant) -> void: Arena.O[q[0]] = v)
		_chips.append(row)
	_fight = button(self, "Fight", go_at_it)
	_fight.add_theme_font_size_override("font_size", 28)
	for q: Array in [["Round after round", _rounds], ["Settings", func() -> void: UI.open("menu")], ["Start screen", _to_start], ["Runes", func() -> void: UI.open("runes", "try")]]:
		var b := button(self, q[0], q[1])
		b.name = String(q[0]).to_pascal_case()

func _tile(k: String, s: Vector2, paint: Callable, press: Callable, other: Callable) -> void:
	var b := button(self, "", press, "Bare")
	b.size = s
	b.name = "tile_" + k
	b.set_meta("k", k)
	b.draw.connect(paint.bind(b, k))
	b.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: other.call())
	if s == FOE:
		var pic_ := TextureRect.new()      # he himself, as he stands in the ring (_bake)
		pic_.position = Vector2(4, 4)
		pic_.size = SEEN
		pic_.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic_.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://ui/shader/figure.gdshader")
		pic_.material = m
		b.add_child(pic_)
	for g: Signal in [b.mouse_entered, b.mouse_exited]: g.connect(b.queue_redraw)
	_tiles.append(b)

## A picture of each of them, made once: they stand a moment in the ring where no eye but these sees them, each before one of his own.
static var _faces := {}

func _bake() -> void:
	if not _faces.is_empty():
		for b in _tiles: if _faces.has(b.get_meta("k")): b.get_child(0).texture = _faces[b.get_meta("k")]
		return
	var stand := []
	var all := Arena.KINDS + Arena.TROLLS
	for i in all.size():
		var k: String = all[i][0]
		var b := Arena.put(k, Arena.at.x - 8.0 + (i % 5) * 4.0, Arena.at.z - 7.0 + (i / 5) * 8.0, i)
		b.dummy = true
		b.st = "rest"
		b.t = 9.0
		for n in 30: b.tick(1.0 / 60.0)
		_only(b)
		var two := UiFigure.window()
		var v: SubViewport = two[0]
		v.size = Vector2i(SEEN * UiPieces.cell(100.0) / 100.0)
		add_child(v)
		var far: float = {"bear": 5.7, "boar": 3.9, "wolf": 4.0}.get(k, b.K.tall * 2.3 if b is Troll else 3.4)
		var at_ := b.p + Vector3(0, {"bear": 0.85, "boar": 0.42, "wolf": 0.5}.get(k, b.K.tall * 0.54 if b is Troll else 1.32), 0)
		var a: float = b.yaw + (0.75 if far > 3.5 else 0.42)
		two[1].far = far + 2.5
		two[1].look_at_from_position(at_ + Vector3(sin(a), 0.10, cos(a)) * far, at_)
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		stand.append([k, b, v])
	for i in 3: await RenderingServer.frame_post_draw
	for q: Array in stand:
		var m: Image = q[2].get_texture().get_image()
		_faces[q[0]] = ImageTexture.create_from_image(m)
		q[2].queue_free()
		if is_instance_valid(q[1]): Beasts.gone(q[1])
	_bake()

func _only(n: Node) -> void:
	if n is GeometryInstance3D: n.layers = UiFigure.LAYER
	for c in n.get_children(): _only(c)

func enter(_id: Variant) -> void:
	_bake()
	_lay_out()
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _fight: _lay_out()

func _at() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()

func _lay_out() -> void:
	var o := _at()
	_heads = [["Against", o + Vector2(L, 52)], ["Trolls, by night", o + Vector2(L, 185)], ["In hand, up to six", o + Vector2(L, 280 + D)], ["On him", o + Vector2(L, 538 + D)], ["They are", o + Vector2(L + 560, 538 + D)],
		["So many strike at once", o + Vector2(L, 618 + D)], ["And", o + Vector2(L + 560, 618 + D)]]
	var x := o.x + L
	var by: float = FOE.x + (W - 2.0 * L - FOE.x * Arena.KINDS.size()) / (Arena.KINDS.size() - 1.0)
	for b in _tiles:
		if b.size.x < 100.0: continue
		var i := Arena.TROLLS.find_custom(func(q: Array) -> bool: return q[0] == b.get_meta("k"))
		b.position = Vector2(x, o.y + 64) if i < 0 else o + Vector2(L + i * by, 192)
		x += by
	var at_ := Vector2(L + 7.0 * by, 180)      # the ready-made sets, in the room beside the trolls
	for b in _sets:
		b.reset_size()
		if at_.x + b.size.x > W - L: at_ = Vector2(L + 7.0 * by, at_.y + 39.0)
		b.position = o + at_
		at_.x += b.size.x + 6.0
	x = o.x + L
	_words = []
	var had := []
	for i in HEAPS.size() + 1:
		var last_ := i == HEAPS.size()
		var from: float = x + [0.0, 380.0, 836.0][i % 3]
		var y := o.y + (290.0 if i < 3 else 400.0) + D
		if not last_: _words.append([HEAPS[i][0], Vector2(from, y + 17.0)])
		else: from += 4.0 * (ARM.x + 6.0)      # one the board does not know yet lies behind the rest
		for b in _tiles:
			var k: String = b.get_meta("k")
			if b.size.x > 100.0 or k in had or not last_ and not k in HEAPS[i][1]: continue
			had.append(k)
			b.position = Vector2(from + (0 if last_ else HEAPS[i][1].find(k)) * (ARM.x + 6.0), y + 24.0)
			if last_: from += ARM.x + 6.0
	for i in _chips.size():
		_chips[i].position = o + [Vector2(L, 548 + D), Vector2(L + 560, 548 + D), Vector2(L, 628 + D), Vector2(L + 560, 628 + D)][i]
		_chips[i].size = Vector2(540, 40)
	_fight.position = o + Vector2(W - L - 300, H - 98)
	_fight.size = Vector2(300, 62)
	for q: Array in [["StartScreen", L, 170], ["Settings", L + 182, 140], ["RoundAfterRound", W - L - 300 - 212, 200], ["Runes", L + 334, 96]]:
		var b: Button = get_node(q[0])
		b.position = o + Vector2(q[1], H - 92)
		b.size = Vector2(q[2], 50)
	_show.queue_redraw()

func refresh() -> void:
	for b in _tiles: b.queue_redraw()
	for b in _sets: b.set_pressed_no_signal(b.get_meta("who") == Arena.O.who)
	for r: Control in _chips: r.get_meta("show").call()
	_fight.disabled = _all() == 0
	_show.queue_redraw()

func _all() -> int: return Arena.O.who.values().reduce(func(n: int, q: int) -> int: return n + q, 0)

func _more(k: String) -> void:
	if _all() >= MOST: return
	Arena.O.who[k] = Arena.O.who.get(k, 0) + 1
	refresh()

func _less(k: String) -> void:
	if not Arena.O.who.has(k): return
	Snd.say("tap", 0.5, 0.8)
	Arena.O.who[k] -= 1
	if Arena.O.who[k] < 1: Arena.O.who.erase(k)
	refresh()

func _hold(k: String) -> void:
	if k == "shield": Arena.O.shield = not Arena.O.shield
	elif k in Arena.O.arms: Arena.O.arms.erase(k)
	elif Arena.O.arms.size() < 6: Arena.O.arms.append(k)
	refresh()

## What the weapon under the pointer is and does.
func step(_dt: float) -> void:
	for b in _tiles: if b.size.x < 100.0 and b.is_hovered(): UI.it.tip.show_for(UiFacts.of(b.get_meta("k"), false))

func go_at_it() -> void:
	if _all() == 0: return
	UI.shut(true)
	Arena.fight()

func _rounds() -> void:
	UI.shut(true)
	Arena.gear()
	Arena.rounds()

func _to_start() -> void: UI.leave_for(func() -> void: Main.it.get_tree().reload_current_scene())

# ---- drawn ----

func _paint(c: Control) -> void:
	var o := _at()
	UiLook.board(c, Rect2(o, Vector2(W, H)))
	var w := UiLook.wide("The arena", 26, UiLook.bold) + 56.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - w / 2.0, o.y - 20.0, w, 46.0))
	UiLook.write(c, "The arena", Vector2(o.x + W / 2.0, o.y + 12.0), 26, UiLook.GOLD, UiLook.bold, 0.5)
	for q: Array in _heads: UiLook.write(c, q[0], q[1], 18, UiLook.OCHRE, UiLook.bold)
	var on := UiRunes.places().filter(func(p: String) -> bool: return Arena.O.runes.on.has(p))      # those he tries (src/ui/runes.gd), beside their button
	for i in on.size(): UiRunes.stone(c, Arena.O.runes.on[on[i]], o + Vector2(L + 452.0 + i * minf(26.0, 140.0 / on.size()), H - 67.0), 46.0, 1.0)
	for q: Array in _words: UiLook.write(c, q[0], q[1], 16, UiLook.DIM, UiLook.italic)
	for y: float in [254.0 + D, 512.0 + D, 684.0 + D]: c.draw_line(o + Vector2(L, y), o + Vector2(W - L, y), Color(1.0, 0.88, 0.66, 0.14), 1.0)
	if Arena.last: UiLook.write(c, Arena.last, Vector2(o.x + W / 2.0, o.y + 704.0 + D), 17, UiLook.DIM, UiLook.italic, 0.5)

func _paint_foe(b: Button, k: String) -> void:
	var n: int = Arena.O.who.get(k, 0)
	var over := b.is_hovered()
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, FOE), Color(1.35, 1.28, 1.15) if over else Color.WHITE)
	var a := Color.WHITE if n or over else Color(1, 1, 1, 0.8)
	b.get_child(0).modulate = a
	UiLook.write(b, (Arena.KINDS + Arena.TROLLS).filter(func(q: Array) -> bool: return q[0] == k)[0][1], Vector2(FOE.x / 2.0, FOE.y - 9.0), 16, UiLook.BRIGHT if n else UiLook.CREAM if over else UiLook.DIM, UiLook.medium, 0.5)
	if n:
		b.draw_rect(Rect2(Vector2.ZERO, FOE).grow(-1.5), UiLook.GOLD, false, 2.4)
		UiLook.write(b, str(n), Vector2(FOE.x - 10.0, 28.0), 26, UiLook.GOLD, UiLook.bold, 1.0, 2.4)

func _paint_arm(b: Button, k: String) -> void:
	var i: int = Arena.O.arms.find(k)
	var on: bool = Arena.O.shield if k == "shield" else i >= 0
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, ARM), Color(1.35, 1.28, 1.15) if b.is_hovered() else Color.WHITE)
	UiLook.draw_icon(b, k, ARM / 2.0, 60.0, Color.WHITE if on or b.is_hovered() else Color(1, 1, 1, 0.68))
	if not ResourceLoader.exists("res://ui/icon/%s.png" % k):      # no picture of its own yet: its name tells it from the one that stands in for it
		var l := UiLook.evenly(Play.ITEM[k].n, ARM.x - 6.0, 13, UiLook.bold)
		for j in l.size(): UiLook.write(b, l[j], Vector2(ARM.x / 2.0, ARM.y - 8.0 - (l.size() - 1 - j) * 13.0), 13, UiLook.BRIGHT if on else UiLook.CREAM, UiLook.bold, 0.5, 2.4)
	if on: b.draw_rect(Rect2(Vector2.ZERO, ARM).grow(-1.5), UiLook.GOLD, false, 2.4)
	if i >= 0: UiLook.write(b, str(i + 1), Vector2(7.0, 19.0), 16, UiLook.GOLD, UiLook.bold, 0.0, 1.8)
