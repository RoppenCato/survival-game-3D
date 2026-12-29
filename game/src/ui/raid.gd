class_name UiRaid
extends UiPanel
## The raids' board (raid_ground.gd), before one and on Esc in it: which place, at what hour, in what weather, and how he comes there. Everything is seen at once, as chips (Robin, 2026-11-15).

const W := 860.0
const H := 624.0
const L := 44.0
const HOURS := [[4.6, "Dawn"], [13.0, "Midday"], [20.5, "Dusk"], [0.5, "Night"]]
const SKIES := [["clear", "Clear"], ["overcast", "Overcast"], ["rain", "Rain"], ["fog", "Fog"], ["storm", "Storm"]]
const WAYS := [["land", "By land"], ["sea", "From the shore"]]

static var fresh := true          ## he has not begun yet: the board is up before the raid
var _show: UiSlate
var _rows: Array = []             ## [heading, chips]
var _go: Button
var _back: Button
var _on: Button

func build() -> void:
	dim = 0.30
	_show = UiSlate.on(self, _paint)
	var places := RaidPlaces.ids().map(func(id: String) -> Array: return [id, RaidPlaces.name_of(id)])
	for q: Array in [["The place", places, "place"], ["The hour", HOURS, "hour"], ["The weather", SKIES, "sky"], ["He comes", WAYS, "by"]]:
		var k: String = q[2]
		_rows.append([q[0], chips(self, q[1], func() -> Variant: return RaidGround.O[k], func(v: Variant) -> void: RaidGround.O[k] = v)])
	_go = button(self, "Raid", _begin)
	_go.add_theme_font_size_override("font_size", 28)
	_on = button(self, "Go on", func() -> void: UI.shut(true))
	_back = button(self, "Start screen", _to_start)

func enter(_id: Variant) -> void:
	_lay_out()
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _go: _lay_out()

func _at() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()

func _lay_out() -> void:
	var o := _at()
	for i in _rows.size():
		_rows[i][1].position = o + Vector2(L, 78 + i * 84)
		_rows[i][1].size = Vector2(W - 2.0 * L, 44)
	_back.position = o + Vector2(L, H - 92)
	_back.size = Vector2(160, 50)
	_on.position = o + Vector2(L + 172, H - 92)
	_on.size = Vector2(130, 50)
	_go.position = o + Vector2(W - L - 220, H - 98)
	_go.size = Vector2(220, 62)
	_show.queue_redraw()

func refresh() -> void:
	for r: Array in _rows: r[1].get_meta("show").call()
	_on.visible = not fresh
	_go.text = "Raid" if fresh else "Raid anew"
	_show.queue_redraw()

func _begin() -> void:
	fresh = false
	RaidGround.go()

func _to_start() -> void:
	fresh = true
	Grounds.over()
	UI.leave_for(func() -> void: Main.it.get_tree().reload_current_scene())

func _paint(c: Control) -> void:
	var o := _at()
	UiLook.board(c, Rect2(o, Vector2(W, H)))
	var w := UiLook.wide("The raids", 26, UiLook.bold) + 56.0
	UiLook.nine(c, "plaque", Rect2(o.x + W / 2.0 - w / 2.0, o.y - 20.0, w, 46.0))
	UiLook.write(c, "The raids", Vector2(o.x + W / 2.0, o.y + 12.0), 26, UiLook.GOLD, UiLook.bold, 0.5)
	for i in _rows.size(): UiLook.write(c, _rows[i][0], o + Vector2(L, 66 + i * 84), 18, UiLook.OCHRE, UiLook.bold)
	if fresh and Raid.last.size(): _reckoning(c, o)

## How the last one went: in few words, along the foot of the board.
func _reckoning(c: Control, o: Vector2) -> void:
	var q := Raid.last
	c.draw_line(o + Vector2(L, 420), o + Vector2(W - L, 420), Color(1.0, 0.88, 0.66, 0.14), 1.0)
	UiLook.write(c, "%s: %s" % [RaidPlaces.name_of(q.place), "home" if q.how == "away" else "he fell"], o + Vector2(L, 450), 20, UiLook.GOLD, UiLook.bold)
	var m := int(q.secs)
	var words := ["Carried home  %d of %d" % [q.home, q.of], "Fallen  %d of %d" % [q.dead, q.men], "%d:%02d" % [m / 60, m % 60]]
	if not q.roused: words.append("Nobody woke")
	for i in words.size(): UiLook.write(c, words[i], o + Vector2(L + i * 200, 480), 18, UiLook.CREAM, UiLook.bold)
