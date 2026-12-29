class_name UiFlap
extends Control
## What stands on the great board of the Tab screen (640 by 596 units) when one of its flaps is turned to, beside Gear and Craft: the bag (ui/bag.gd) gives it its place, shows and hides it, and passes the
## keys on; what is on it is its own. A new flap: a class that extends this one, its name in UiBag.FLAPS and a line in UiBag.leaf. How to fill one: docs/state/menus.md, "A flap of the Tab screen".
##
## The measures are those of Craft, so that the boards look like one: at the left a sunk well for a list (LIST; its rows: UiRow.make), at the right a card of vellum about the thing chosen (CARD), under it
## one large button (FOOT). `well` and `card` say whether the board itself draws them; a flap laid out in another way turns them off and has the oak alone.

const BOARD := Vector2(640, 596)
const RIM := 24.0                                ## the rope along the edge: nothing stands on it
const LIST := Rect2(24, 28, 260, 540)            ## the well
const ROWS := Rect2(30, 36, 246, 524)            ## in it, where the rows go (a ScrollContainer of this size)
const CARD := Rect2(296, 28, 316, 466)
const FOOT := Rect2(296, 508, 316, 58)

var well := true
var card := true

## Whether he has any use for it yet: without it the flap is not there at all.
static func there() -> bool: return true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = BOARD
	build()

func _draw() -> void:
	UiBag._lay_board(self, "make", Rect2(Vector2.ZERO, BOARD))
	if well: UiLook.nine(self, "well", LIST)
	if card: UiLook.box_on(get_canvas_item(), CARD, "vellum", "card", false)

func build() -> void: pass                       ## once: its buttons and slates (UiPanel.button, UiSlate.on)
func enter() -> void: pass                       ## it is turned to
func leave() -> void: pass                       ## another flap is, or the board shuts
func refresh() -> void: pass                     ## something he has changed (UI.dirty)
func step(_dt: float) -> void: pass              ## each frame while it stands there
func key(_code: int) -> bool: return false       ## a key pressed while it stands there; true: it was for this board and nobody else hears it. WASD, Shift, Space, C and X stay his legs'
