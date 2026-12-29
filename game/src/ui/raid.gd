class_name UiRaid
extends UiPanel
## The raids' board (raid_ground.gd): which place, at what hour, in what weather, how he comes there, who goes with him and with what, what he has himself, how hard they are. Everything is seen at once, as tiles and
## chips (Robin, 2026-11-15). Up before a raid and on Esc in it; when one is over the same board shows how it went first, with "Again" and "Another".

const W := 1240.0
const H := 742.0
const L := 40.0
const PLACE := Vector2(160, 152)
const MATE := Vector2(90, 108)
const ARM := Vector2(66, 66)
const SEEN := Vector2(82, 78)
const HOURS := [[4.6, "Dawn"], [13.0, "Midday"], [20.5, "Dusk"], [0.5, "Night"]]
const SKIES := [["clear", "Clear"], ["overcast", "Overcast"], ["rain", "Rain"], ["fog", "Fog"], ["storm", "Storm"]]
const WAYS := [["sea", "From the shore"], ["land", "By land"]]
const HARDS := [["mild", "Mild"], ["game", "As in the game"], ["fierce", "Fierce"]]
const WEARS := [["rags", "Rags"], ["leather", "Leather"], ["wolf", "Wolf-skin"], ["padded", "Padded"], ["mail", "Mail"]]
const KITS := [["own", "Each his own"], ["shields", "Axes and shields"], ["spears", "Spears"], ["bows", "Bows"]]
const HANDS := ["ironSword", "raidAxe", "raidSpear", "daneAxe", "seax", "elmBow", "throwAxe", "torch", "hookRope", "shield"]
const MOST := 6

static var fresh := true          ## he has not begun yet: the board is up before the raid
static var _views := {}           ## the places' pictures
static var went := false          ## and it shows how the last one went
static var _faces := {}

var _show: UiSlate
var _places: Array[Button] = []
var _mates: Array[Button] = []
var _arms: Array[Button] = []
var _rows: Array = []             ## [heading, chips, x, y, width]
var _crews: Array[Button] = []
var _foot := {}

func build() -> void:
	dim = 0.34
	_show = UiSlate.on(self, _paint)
	for id: String in RaidPlaces.ids(): _places.append(_tile(PLACE, _paint_place.bind(id), _go_to.bind(id)))
	for q: Dictionary in Text.file("waters").get("fellows", []):
		var b := _tile(MATE, _paint_mate.bind(q), _with.bind(q.id))
		b.set_meta("id", q.id)
		var t := TextureRect.new()
		t.position = Vector2(4, 4)
		t.size = SEEN
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://ui/shader/figure.gdshader")
		t.material = m
		b.add_child(t)
		_mates.append(b)
	for k: String in HANDS: _arms.append(_tile(ARM, _paint_arm.bind(k), _hold.bind(k)))
	for q: Array in [["The hour", HOURS, "hour", 0.0, 236.0, 400.0], ["The weather", SKIES, "sky", 396.0, 236.0, 500.0], ["He comes", WAYS, "by", 900.0, 236.0, 300.0], ["Armed", KITS, "kit", 654.0, 312.0, 520.0],
			["On him", WEARS, "wear", 722.0, 510.0, 446.0], ["They are", HARDS, "hard", 722.0, 586.0, 446.0]]:
		var k: String = q[2]
		_rows.append([q[0], chips(self, q[1], func() -> Variant: return RaidGround.O[k], func(v: Variant) -> void:
			RaidGround.O[k] = v
			refresh()), q[3], q[4], q[5]])
	for q: Array in [["Nobody", 0], ["As many as it takes", -1], ["All twelve", 12]]:
		var b := button(self, q[0], func() -> void:
			var all := RaidGround.everybody()
			RaidGround.O.crew = all.slice(0, int(RaidPlaces.rows()[RaidGround.O.place].fits) if q[1] < 0 else q[1])
			refresh(), "Chip")
		_crews.append(b)
	for q: Array in [["go", "Raid", _begin], ["on", "Go on", func() -> void: UI.shut(true)], ["start", "Start screen", _to_start], ["set", "Settings", func() -> void: UI.open("menu")],
			["again", "Again", _begin], ["other", "Another", _another], ["home", "Start screen", _to_start]]:
		var b := button(self, q[1], q[2])
		b.name = "raid_" + q[0]
		_foot[q[0]] = b
	_foot.go.add_theme_font_size_override("font_size", 28)
	_foot.again.add_theme_font_size_override("font_size", 24)

func _tile(s: Vector2, paint: Callable, press: Callable) -> Button:
	var b := button(self, "", press, "Bare")
	b.size = s
	b.draw.connect(func() -> void: paint.call(b))
	for g: Signal in [b.mouse_entered, b.mouse_exited]: g.connect(b.queue_redraw)
	return b

func enter(_id: Variant) -> void:
	_bake()
	_lay_out()
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _foot.size(): _lay_out()

func _at() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()

func _spread(L_: Array[Button], y: float, w: float) -> void:
	var o := _at()
	for i in L_.size(): L_[i].position = (o + Vector2(L + i * (L_[i].size.x + (w - L_.size() * L_[i].size.x) / maxf(1.0, L_.size() - 1.0)), y)).round()

func _lay_out() -> void:
	var o := _at()
	_spread(_places, 58.0, W - 2.0 * L)
	_spread(_mates, 368.0, W - 2.0 * L)
	_spread(_arms, 524.0, 698.0)
	for r: Array in _rows:
		r[1].position = o + Vector2(L + r[2], r[3] + 10.0)
		r[1].size = Vector2(r[4], 40)
	var x := o.x + L + 116.0
	for b in _crews:
		b.reset_size()
		b.position = Vector2(x, o.y + 322.0)
		x += b.size.x + 8.0
	_foot.go.size = Vector2(300, 62)
	_foot.go.position = o + Vector2(W - L - 300, H - 92)
	for q: Array in [["start", 0.0, 170.0], ["set", 182.0, 140.0], ["on", 334.0, 130.0]]:
		_foot[q[0]].position = o + Vector2(L + q[1], H - 86)
		_foot[q[0]].size = Vector2(q[2], 50)
	var c := _went_at()
	var i := 0
	for q: Array in [["again", 200.0], ["other", 180.0], ["home", 170.0]]:
		_foot[q[0]].size = Vector2(q[1], 54)
		_foot[q[0]].position = Vector2(c.end.x - 34.0 - [200.0, 392.0, 576.0][i], c.end.y - 82.0)
		i += 1
	_show.queue_redraw()

func refresh() -> void:
	for b in _places + _mates + _arms:
		b.visible = not went
		b.queue_redraw()
	for r: Array in _rows:
		r[1].visible = not went
		r[1].get_meta("show").call()
	for b in _crews: b.visible = not went
	for k: String in _foot: _foot[k].visible = (k in ["again", "other", "home"]) == went
	if not went: _foot.on.visible = not fresh
	_foot.go.text = "Raid" if fresh else "Raid anew"
	_show.queue_redraw()

# ---------------------------------------------------------------- chosen

func _go_to(id: String) -> void:
	RaidGround.O.place = id
	refresh()

func _with(id: String) -> void:
	var C: Array = RaidGround.O.crew
	if C.has(id): C.erase(id)
	else: C.append(id)
	refresh()

func _hold(k: String) -> void:
	if k == "shield": RaidGround.O.shield = not RaidGround.O.shield
	elif k in RaidGround.O.arms: RaidGround.O.arms.erase(k)
	elif RaidGround.O.arms.size() < MOST - 1: RaidGround.O.arms.append(k)
	refresh()

## What the weapon under the pointer is and does; who the fellow is.
func step(_dt: float) -> void:
	for i in _arms.size(): if _arms[i].visible and _arms[i].is_hovered(): UI.it.tip.show_for(UiFacts.of(HANDS[i], false))

func _begin() -> void:
	fresh = false
	went = false
	RaidGround.go()

func _another() -> void:
	went = false
	refresh()

func _to_start() -> void:
	fresh = true
	went = false
	Grounds.over()
	UI.leave_for(func() -> void: Main.it.get_tree().reload_current_scene())

# ---------------------------------------------------------------- their pictures

## Each of the twelve as he is, with what he fights with: made once, as the arena's (ui/arena.gd).
func _bake() -> void:
	if _faces.has(RaidGround.O.kit): return _set_faces()
	var kit: String = RaidGround.O.kit
	_faces[kit] = {}
	var stand := []
	var h: Vector3 = Main.it.hero.p
	for i in _mates.size():
		var id: String = _mates[i].get_meta("id")
		var q := Hird.about(id)
		var kind := Fellow.kind_of(q, kit, i)
		var b := Beasts.make(kind, h.x + (i % 4) * 7.0 - 10.0, h.z + (i / 4) * 7.0 - 7.0, {"once": true, "keep": true, "look": Fellow.looks(q, kind, i)})
		b.dummy = true
		b.st = "rest"
		b.t = 9.0
		for n in 20: b.tick(1.0 / 60.0)
		_only(b)
		var two := UiFigure.window()
		var v: SubViewport = two[0]
		v.size = Vector2i(SEEN * UiPieces.cell(100.0) / 100.0)
		add_child(v)
		var at_ := b.p + Vector3(0, 1.47, 0)
		var a: float = b.yaw + 0.42
		two[1].far = 4.0
		two[1].look_at_from_position(at_ + Vector3(sin(a), 0.05, cos(a)) * 1.95, at_)
		v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		stand.append([id, b, v])
	for i in 3: await RenderingServer.frame_post_draw
	for q: Array in stand:
		_faces[kit][q[0]] = ImageTexture.create_from_image(q[2].get_texture().get_image())
		q[2].queue_free()
		if is_instance_valid(q[1]): Beasts.gone(q[1])
	_set_faces()

func _set_faces() -> void:
	for b in _mates: (b.get_child(0) as TextureRect).texture = _faces[RaidGround.O.kit].get(b.get_meta("id"))

func _only(n: Node) -> void:
	if n is GeometryInstance3D: n.layers = UiFigure.LAYER
	for c in n.get_children(): _only(c)

# ---------------------------------------------------------------- drawn

## The board of how it went.
func _went_at() -> Rect2:
	var w := 640.0
	var h_ := (UiReckoning.high(Raid.last, w) if Raid.last.size() else 200.0) + 148.0
	return Rect2(((size - Vector2(w + 80.0, h_)) / 2.0).round(), Vector2(w + 80.0, h_))

func _plaque(c: Control, words: String, at: Vector2) -> void:
	var w := UiLook.wide(words, 26, UiLook.bold) + 56.0
	UiLook.nine(c, "plaque", Rect2(at.x - w / 2.0, at.y - 20.0, w, 46.0))
	UiLook.write(c, words, at + Vector2(0, 12), 26, UiLook.GOLD, UiLook.bold, 0.5)

func _paint(c: Control) -> void:
	if went and Raid.last.size():
		var r := _went_at()
		UiLook.board(c, r)
		UiReckoning.paint(c, Raid.last, r.position + Vector2(40, 34), r.size.x - 80.0)
		return
	var o := _at()
	UiLook.board(c, Rect2(o, Vector2(W, H)))
	_plaque(c, "The raids", o + Vector2(W / 2.0, 0))
	UiLook.write(c, "The place", o + Vector2(L, 46), 18, UiLook.OCHRE, UiLook.bold)
	UiLook.write(c, "His fellows", o + Vector2(L, 348), 18, UiLook.OCHRE, UiLook.bold)
	UiLook.write(c, "In his hand, and what he has with him", o + Vector2(L, 510), 18, UiLook.OCHRE, UiLook.bold)
	for r: Array in _rows: UiLook.write(c, r[0], o + (Vector2(L + r[2] - 62.0, 348) if r[0] == "Armed" else Vector2(L + r[2], r[3])), 18, UiLook.OCHRE, UiLook.bold)
	for y: float in [312.0, 488.0]: c.draw_line(o + Vector2(L, y), o + Vector2(W - L, y), Color(1.0, 0.88, 0.66, 0.14), 1.0)

func _edge(b: Button, s: Vector2, on: bool) -> void:
	if on: b.draw_rect(Rect2(Vector2.ZERO, s).grow(-1.5), UiLook.GOLD, false, 2.6)

func _paint_place(b: Button, id: String) -> void:
	var on: bool = RaidGround.O.place == id
	var over := b.is_hovered()
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, PLACE), Color(1.35, 1.28, 1.15) if over else Color.WHITE)
	var f := "res://ui/raid/%s.webp" % id
	if not _views.has(id): _views[id] = load(f) if ResourceLoader.exists(f) else null      # kept: a picture nobody holds is gone again before it is drawn, and all white
	if _views[id]: b.draw_texture_rect(_views[id], Rect2(5, 5, PLACE.x - 10, 92), false, Color.WHITE if on or over else Color(1, 1, 1, 0.78))
	UiLook.write(b, RaidPlaces.name_of(id), Vector2(PLACE.x / 2.0, 118), 18, UiLook.BRIGHT if on else UiLook.CREAM, UiLook.bold, 0.5)
	var row: Dictionary = RaidPlaces.rows()[id]
	var hour: float = RaidGround.O.hour
	var men: int = row["night" if (hour < 5.0 or hour > 21.5) and row.night.size() else "men"].size()
	# who guards it, what it has, and how many it takes
	UiReckoning._man(b, Vector2(20, 136), 1.0, Color("cf5a45"), false)
	UiLook.write(b, str(men), Vector2(30, 142), 17, UiLook.CREAM, UiLook.bold)
	UiLook.draw_icon(b, "silver", Vector2(72, 135), 22.0)
	UiLook.write(b, str(int(RaidPlaces.MORE[id].get("wealth", row.wealth))), Vector2(84, 142), 17, UiLook.CREAM, UiLook.bold)
	UiReckoning._man(b, Vector2(126, 136), 1.0, Color("a8c47a"), false)
	UiLook.write(b, str(1 + int(row.fits)), Vector2(136, 142), 17, UiLook.CREAM, UiLook.bold)
	_edge(b, PLACE, on)

func _paint_mate(b: Button, q: Dictionary) -> void:
	var on: bool = q.id in RaidGround.O.crew
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, MATE), Color(1.35, 1.28, 1.15) if b.is_hovered() else Color.WHITE)
	if b.get_child_count(): b.get_child(0).modulate = Color.WHITE if on or b.is_hovered() else Color(1, 1, 1, 0.62)
	UiLook.write(b, q.name, Vector2(MATE.x / 2.0, MATE.y - 11.0), 16, UiLook.BRIGHT if on else UiLook.DIM, UiLook.bold, 0.5)
	_edge(b, MATE, on)

func _paint_arm(b: Button, k: String) -> void:
	var i: int = RaidGround.O.arms.find(k)
	var on: bool = RaidGround.O.shield if k == "shield" else i >= 0
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, ARM), Color(1.35, 1.28, 1.15) if b.is_hovered() else Color.WHITE)
	UiLook.draw_icon(b, k, ARM / 2.0, 52.0, Color.WHITE if on or b.is_hovered() else Color(1, 1, 1, 0.62))
	_edge(b, ARM, on)
	if i >= 0: UiLook.write(b, str(i + 1), Vector2(7.0, 19.0), 16, UiLook.GOLD, UiLook.bold, 0.0, 1.8)
