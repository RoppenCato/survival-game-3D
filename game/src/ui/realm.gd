class_name UiRealm
extends Control
## All the waters on one sheet: drawn out beyond the edge of the map he comes to it, in again to the water he is in (Robin's chapter 2; the look is mine). A water he has been in shows what he has
## seen of it; one he has only heard of is a name on bare paper, in the direction folk point.

const GAP := 260.0            ## metres of open sea between two of them on the paper

var _sheets := {}             ## water: ColorRect
var _where := {}              ## water: Rect2 on the paper
var _names: UiSlate
var _k := 1.0
var _list := []               ## [water, whether he has been there]

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	UiSlate.on(self, _bare)
	_names = UiSlate.on(self, _paint)

func open(size_: Vector2) -> void:
	size = size_
	_list = Waters.known()
	_place()
	for q: Array in _list: if q[1]: _lay(q[0])
	_names.move_to_front()
	_names.queue_redraw()

## Each where it lies from home water, as near to the others as their islands allow.
func _place() -> void:
	var box := Rect2()
	var at := {}
	for q: Array in _list:
		var W := Waters.about(q[0])
		var half := Vector2(W.reach[0], W.reach[1]) if q[1] else Vector2(520, 300)
		var way := Vector2(W.way[0], W.way[1])
		var home := Vector2(Waters.IS.reach[0], Waters.IS.reach[1])
		var mid := way * (home + half + Vector2(GAP, GAP) if way else Vector2.ZERO)
		at[q[0]] = Rect2(mid - half, half * 2.0)
		box = at[q[0]] if box.size == Vector2.ZERO else box.merge(at[q[0]])
	_k = minf((size.x - 900.0) / maxf(1.0, box.size.x), (size.y - 156.0) / maxf(1.0, box.size.y))
	_where = {}
	for w: String in at: _where[w] = Rect2((at[w].position - box.get_center()) * _k + size / 2.0 + Vector2(0, 52), at[w].size * _k)

func _lay(w: String) -> void:
	var r: Rect2 = _where[w]
	var W := Waters.about(w)
	if not _sheets.has(w):
		var q := ColorRect.new()
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://ui/shader/realm.gdshader")
		q.material = m
		add_child(q)
		_sheets[w] = q
		var far := Vector4(Land.FX, Land.FZ, Land.FS, 0)
		var n := Vector2(Land.FW, Land.FN)
		if w == Waters.now: m.set_shader_parameter("far", Land.far)
		else:
			var f: Dictionary = JSON.parse_string(Data.unpack(Waters.path("info.json", w)).get_string_from_utf8()).far
			far = Vector4(f.x0, f.z0, f.s, 0)
			n = Vector2(f.w, f.h)
			m.set_shader_parameter("far", ImageTexture.create_from_image(Image.create_from_data(int(f.w), int(f.h), false, Image.FORMAT_RGF, Data.unpack(Waters.path("far.bin", w)))))
		m.set_shader_parameter("far_at", far)
		m.set_shader_parameter("far_n", n)
		m.set_shader_parameter("part", Vector4(W.heart[0] - W.reach[0], W.heart[1] - W.reach[1], W.reach[0] * 2.0, W.reach[1] * 2.0))
		m.set_shader_parameter("seen_at", Vector3(W.seen[0], W.seen[1], W.seen[2]))
		m.set_shader_parameter("cold", float(W.snow) if W.season != "winter" else 1.0)
		m.set_shader_parameter("here", 1.0 if w == Waters.now else 0.0)
	var o: ShaderMaterial = _sheets[w].material
	o.set_shader_parameter("snow", 1.0 if (W.season if W.season else Play.S.get("season", "summer")) == "winter" else 0.0)
	if w == Waters.now: o.set_shader_parameter("seen", UiChart.texture())
	else:
		var there: Dictionary = Play.S.places.get(w, {})
		o.set_shader_parameter("seen", ImageTexture.create_from_image(Image.create_from_data(UiChart.SQUARES, UiChart.SQUARES, false, Image.FORMAT_RG8, UiChart.spread(str(there.get("fog", "")).get_slice("|", 0)))))
	_sheets[w].position = r.position
	_sheets[w].size = r.size

func _bare(c: Control) -> void:
	UiLook.tile_on(c.get_canvas_item(), "vellum", Rect2(Vector2.ZERO, size), Color(1.03, 1.02, 0.94))

func _paint(c: Control) -> void:
	for q: Array in _list:      # the ways between them, as they are sailed
		if q[0] == Waters.HOME or not _where.has(Waters.HOME): continue
		var a: Vector2 = _where[Waters.HOME].get_center()
		var b: Vector2 = _where[q[0]].get_center()
		var u := (b - a).normalized()
		var s: float = absf(u.y) * _where[Waters.HOME].size.y / 2.0 + absf(u.x) * _where[Waters.HOME].size.x / 2.0
		var e: float = a.distance_to(b) - absf(u.y) * _where[q[0]].size.y / 2.0 - absf(u.x) * _where[q[0]].size.x / 2.0
		var t := s - 34.0
		while t < e + 34.0:
			c.draw_line(a + u * t, a + u * (t + 7.0), Color(UiLook.INK, 0.62 if q[1] else 0.30), 2.0)
			t += 15.0
	for q: Array in _list:
		var r: Rect2 = _where[q[0]]
		var been: bool = q[1]
		var name_: String = Waters.title(q[0]).to_upper()
		var at := r.get_center()
		if been:      # beside its islands: home's to the left, the others' to the right
			var wide := UiLook.spaced_width(name_, 27, 6.0, UiLook.bold) / 2.0 + 26.0
			at.x = r.position.x - wide if q[0] == Waters.HOME else r.end.x + wide
		UiLook.spaced(c, name_, at, 27 if been else 23, 6.0, UiLook.INK if been else Color(UiLook.INK, 0.62), UiLook.bold)
		var under := Waters.under(q[0])
		if under: UiLook.write(c, under, at + Vector2(0, 23), 18, UiLook.SOFT, UiLook.italic, 0.5)
		if q[0] == Waters.now:
			var W := Waters.about(q[0])
			var h := UiChart.here() if not Cave.inside() else Vector2(Cave.MOUTH.x, Cave.MOUTH.z)
			var way := UiChart.heading()
			UiLook.put(c, "hero", (h - Vector2(W.heart[0] - W.reach[0], W.heart[1] - W.reach[1])) * _k + r.position, 1.1, atan2(way.x, -way.y))
