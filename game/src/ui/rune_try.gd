class_name UiRuneTry
extends UiPanel
## The arena's board of runes: the leaf of the Tab screen (ui/rune_flap.gd) with every rune there is, any three of them, and whether they have to wait here.

var leaf: UiRuneFlap
var _waits: Control
var _back: Button

func build() -> void:
	dim = 0.36
	leaf = UiRuneFlap.new()
	add_child(leaf)
	_waits = chips(self, [[false, "They wait as in the game"], [true, "No waiting"]], func() -> Variant: return Arena.O.runes.full, func(v: Variant) -> void: Arena.O.runes.full = v)
	_back = button(self, "Back", back)
	resized.connect(_lay_out)

func _lay_out() -> void:
	leaf.position = ((size - UiFlap.BOARD) / 2.0).round() - Vector2(0, 24)
	_waits.position = leaf.position + Vector2(4, UiFlap.BOARD.y + 12.0)
	_waits.size = Vector2(440, 40)
	_back.size = Vector2(120, 44)
	_back.position = leaf.position + UiFlap.BOARD - Vector2(124, -10.0)

func enter(_id: Variant) -> void:
	if Arena.here: Arena.runes()
	_waits.visible = Arena.here
	_lay_out()
	leaf.enter()
	_waits.get_meta("show").call()

func back() -> void:
	if Arena.here: UI.open("arena")
	else: UI.shut()

func refresh() -> void: leaf.refresh()
func step(dt: float) -> void: leaf.step(dt)
