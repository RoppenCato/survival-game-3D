class_name UiBag
extends UiPanel
## What he carries and himself. Two ways of laying it out, chosen in the settings (Robin, 2026-12-29: "We can try some ideas but keep the original in case it doesnt work out"):
##   "right" (as in World of Warcraft): his bag low at the right, the bar of six its top row, and left of it a second one with all he has hung on, each bag its own rows in it (Robin, 2026-12-30: "maybe it should be
##      like a "second bag" window where they have their respective rows? So its less cluttered"). At the left, with Tab, the great board: himself with what he wears, the extra things and his numbers, or, by the
##      flap under it, the making; so what one makes and what one has are seen side by side. A pot or a bench stands at the left as well.
##   "left": as it was, after the 2D game (2026-12-28): himself and the bag at the left, the making at the right; the second bag right of his own.
## A chest opens in the middle of the glass in both (Robin, 2026-12-30: "in the center of the screen, or wherever it looks best").
## Each board is a thing: he stands in a carved doorway of oak with what he wears let into it, the bag is a sewn satchel with a belt across for the six at hand, a chest is seen from above
## (Robin, the same day: "The Bag and Character Panel needs updating so it looks better. It looks to plain and "AI" right now"). They are cut by tools/ui/carve.py, which keeps the same numbers as stand here.
## The middle is the world, and he walks about in it (Main.roams); there the mouse, held and drawn, turns the eye, and the wheel brings it nearer.
##   left button: take up and lay down, held or pressed twice; with Ctrl half of it; with Shift it goes over at once
##   right button: use it, eat it, put it on; while something is held: lay one of it down
##   1 to 6 over a thing: to that place in the bar; Q sorts; at a chest Z puts in what it holds already and V fills up what he carries (Robin's keys from the 2D game, 2026-10-26)

const CELL := 58.0
const STEP := 63.0
const W := 444.0
const GEAR := 420.0          ## how high the board with himself is, the bag, the making and the chest
const PACK := 376.0
const MAKE := 596.0
const CHEST := 216.0
const EDGE := 24.0           ## from the edge of the glass
const WINDOW := Rect2(127, 41, 190, 324)      ## in the board he stands in
const SHELF := Rect2(20, 374, 404, 30)
const FLAPS := ["Gear", "Craft", "Stats", "Runes"]      ## what can be crafted has a flap where the bags hang at the right, his numbers where they do not; the last fills itself (leaf)
const BIG := Vector2(640, 596)      ## the great board: the making's size, so that a flap turns one over to the other
const HIGH := 172.0                 ## where its upper edge is
const SHEET := Rect2(444, 28, 172, 540)      ## on it: his numbers
const NECK := Vector2(40, 478)      ## the place round his neck, and the four pegs a bag hangs on
const PEG := Vector2(152, 478)
const STRIP := Vector2(98, 372)     ## the same on a narrow board of its own, the old way
## The second bag: from its edge to its pockets, a bag's narrow corner before them (HEAD: its cogwheel, and small under it the signs of what it is for), over its first row, under its last, between two bags, between
## two rows of them side by side. With four pouches it is as high as his own bag, its first row in line with the belt's, its last with the last there.
const SIDE := 35.5
const HEAD := 41.0
const TOP := 34.0
const FOOT := 72.0
const SEAM := 23.0 / 3.0
const POST := 40.0
const FOUR := 4                     ## pockets across: every bag holds a multiple of four, so no row is ever short
const DEEP := 8                     ## with more rows than this the bags stand side by side in two, where there is room
const COG := 25.0                   ## how large the cogwheel in a bag's corner is
const GAP := 8.0                    ## between two boards that belong together
const AIR := 14.0                   ## and between a chest and the bags
const SIDES := {"hood": [0, 0, "head"], "tunic": [0, 1, "chest"], "trousers": [0, 2, "legs"], "shoes": [0, 3, "feet"], "cloak": [1, 0, "cloak"], "shield": [1, 1, "shield"], "quiver": [1, 2, "quiver"], "hands": [1, 3, "hands"]}

var chest := ""             ## the chest's name in the save, or ""
var hearth := ""            ## the fire he cooks at: the bag and the cooking board alone
var station := ""           ## the thing he works at, opened with E: "bench", "loom", "clamp", "furnace", "anvil"
var alone := false          ## the bags and nothing else: what stood beside them has gone
var held := {}              ## {k, i, it, n}: what is on the pointer; it lies in its place until it is laid down
var _pressed := false       ## the button that took it up is still down
var _from := Vector2.ZERO
var _moved := false
var over: Variant = null    ## the cell under the pointer
var making: UiMaking
var asks: UiPurpose         ## what a hung bag is for: the small board its cogwheel opens
var man: UiFigure
var _show: UiSlate
var _hand: UiSlate
var _all: Button
var _into: Button
var _full: Button
var _tidy: Button
var _split: Button
var undo: UiApart            ## whether he will take a thing apart, and what it gives
var splits := false          ## "Take apart" is pressed: the next press is on the thing
var _flap := {}
var leaf := {}                ## the flaps that fill themselves: {name: UiFlap}
var page := "Gear"
var turning := 0            ## the mouse's button that turns the eye just now
var _asked := 0.0

func build() -> void:
	dim = 0.0
	_show = UiSlate.on(self, _paint)
	man = UiFigure.new()
	add_child(man)
	making = UiMaking.new()
	add_child(making)
	making.laid = func(): if held: _lay(point())
	leaf = {"Runes": UiRuneFlap.new()}
	for f: String in leaf:
		leaf[f].visible = false
		add_child(leaf[f])
	_all = button(self, "Take all", take_all, "Chip")
	_into = button(self, "Stack in  Z", stack_in, "Chip")
	_full = button(self, "Fill up  V", fill_up, "Chip")
	_tidy = button(self, "Sort  Q", tidy.bind(true), "Chip")
	_split = button(self, "Take apart", _press_split, "Chip")
	for f: String in FLAPS:
		_flap[f] = button(self, f, turn_to.bind(f), "Bare")
	_hand = UiSlate.on(self, _paint_held)
	_hand.z_index = 10
	asks = UiPurpose.new()
	add_child(asks)
	undo = UiApart.new()
	add_child(undo)

static func beside() -> bool: return UI.choices.bags == "right"
var covers := false              ## a board reaches up where the small map is (it steps aside: src/ui/mini.gd)

## Where the pointer is in the screen's own units: with more hung on than the glass has room for it is all drawn smaller (_lay_out).
func point() -> Vector2: return UI.at / scale.x

## id: a chest's name; "fire:" and a fire's; "at:" and what he works at ("make": whatever of that is at hand); "runes" that flap; else himself, or the crafting if there is something new to make by hand.
func enter(id: Variant) -> void:
	var what := str(id) if id else ""
	hearth = what.trim_prefix("fire:") if what.begins_with("fire:") else ""
	station = what.trim_prefix("at:") if what.begins_with("at:") else _at_hand() if what == "make" else ""
	alone = false
	chest = what if what and not hearth and not station and not what in ["make", "runes"] else ""
	making.hearth = hearth
	making.at = "fire" if hearth else station
	if page in leaf and not leaf[page].there() or beside() and page == "Stats" or not beside() and page == "Craft": page = "Gear"
	if beside() and not hearth and not station and UiMaking.news(""): page = "Craft"
	if what == "runes" and leaf.Runes.there(): page = "Runes"
	held = {}
	over = null
	turning = 0
	asks.shut()
	undo.shut()
	_splits(false)
	_lay_out()
	man.wake()
	_show_making()

func leave() -> void:
	held = {}
	asks.shut()
	undo.shut()
	_splits(false)
	turning = 0
	man.sleep()
	making.leave()
	_show_leaf(false)

## Tab with the bags alone: the great board comes to them.
func all_of_it() -> void:
	alone = false
	_lay_out()
	_show_making()
	refresh()

## The crafting board stands there: at a fire or a bench about that, else about his own hands.
func _makes() -> bool:
	if hearth or station: return true
	return chest == "" and not alone and not UiMaking.of("").is_empty() and (page == "Craft" or not beside() and _leaf() == null)

## The flap that fills itself, if it is turned to one.
func _leaf() -> UiFlap: return leaf.get(page)

func _show_leaf(on := true) -> void:
	for f: String in leaf:
		var q: UiFlap = leaf[f]
		var up: bool = on and f == page and _leaf_at().has_area()
		if up == q.visible: continue
		q.visible = up
		if up: q.enter()
		else: q.leave()

## Where it stands: in his own stead, or the old way of the screen in the crafting's.
func _leaf_at() -> Rect2: return Rect2() if chest or hearth or station else left if beside() else right

func _show_making() -> void:
	_show_leaf()
	making.visible = _makes()
	if making.visible: making.enter()
	else: making.breaking = ""

func refresh() -> void:
	if held and _n_at(held.k, held.i) < held.n: held = {}
	_lay_out()
	man.dress()
	_show.queue_redraw()
	_hand.queue_redraw()
	if making.visible: making.refresh()
	if _leaf() and _leaf().visible: _leaf().refresh()

var left := Rect2()          ## himself
var pack := Rect2()          ## the bag
var right := Rect2()         ## what can be made, or the chest
var extra := Rect2()         ## the old way: the narrow board with what hangs round his neck and the pegs
var second := Rect2()        ## the second bag, with all he has hung on
var wins := {}               ## each bag's own ground in it, its head and its rows: {peg: ground}
var _posts: Array = []       ## how the bags stand in it: one row of pegs, or two side by side

## How high a bag's rows are, and how large the second bag is with its bags standing so.
static func rows_of(k: int) -> int: return ceili(Satchels.size(k) / float(FOUR))      # the sack's second row has two
static func high(l: Array) -> float: return l.reduce(func(n: float, k: int) -> float: return n + rows_of(k) * STEP + SEAM, -SEAM - (STEP - CELL))
const WIDE := HEAD + FOUR * STEP - (STEP - CELL)
static func second_size(posts: Array) -> Vector2:
	return Vector2(2.0 * SIDE + posts.size() * (WIDE + POST) - POST, TOP + posts.map(high).max() + FOOT)

## The bags on two sides as evenly as it goes, in the order of their pegs: down the left one, then down the right.
static func shared(hung: Array) -> Array:
	var best: Array = [hung.slice(0, 1), hung.slice(1)]
	for i in range(2, hung.size()):
		var l := [hung.slice(0, i), hung.slice(i)]
		if second_size(l).y < second_size(best).y: best = l
	return best

## A bag's corner, left of its pockets: what is laid down there goes into it, and at its top is its cogwheel.
func head(k: int) -> Rect2: return Rect2(wins[k].position, Vector2(HEAD - 6.0, wins[k].size.y))

## The cogwheel (Robin, 2026-12-30: "a small cogwheel in the left corner of the bag (so it doesnt take up much space). click on that to choose what setting to have for the bag"): a press asks what it is for.
func cog(k: int) -> Rect2: return Rect2(wins[k].position + Vector2(HEAD - 7.0 - COG, 0) / 2.0 + Vector2(-1.0, 0.5), Vector2(COG, COG))

var _laying := false

## Everything has its place; with more hung on than the glass has room for, the whole screen is drawn as much smaller as it takes (large letters on a narrow glass).
func _lay_out() -> void:
	if _laying: return
	_laying = true
	var glass: Vector2 = get_parent_control().size
	for i in 11:
		var k := 1.0 - i * 0.05
		scale = Vector2(k, k)
		if size != glass / k: size = glass / k
		if _places(): break
	_laying = false
	var map := Rect2(glass.x - 256.0, 0, 256, 256)
	covers = boards().any(func(r: Rect2) -> bool: return Rect2(r.position * scale, r.size * scale).intersects(map))
	_seat()

func _places() -> bool:
	extra = Rect2()
	right = Rect2()
	var hung := range(Satchels.PLACES).filter(func(k: int) -> bool: return Satchels.size(k) > 0)
	return _places_right(hung) if beside() else _places_left(hung)

func _places_left(hung: Array) -> bool:
	var works := _makes() or _leaf() != null
	left = Rect2(EDGE, 36.0, W, GEAR)
	pack = Rect2(EDGE, left.end.y + 44.0, W, PACK)
	if hearth: left = Rect2()
	else: extra = Rect2(Vector2(left.end.x + 10.0, left.position.y + 24.0), STRIP)
	if works and not chest: right = Rect2(size.x - EDGE - BIG.x, size.y - EDGE - BIG.y, BIG.x, BIG.y)
	var end := right.position.x - GAP if right.has_area() else size.x - EDGE
	var ok := _hang_up(hung, pack.end.x + GAP, 1, end, extra.end.y + GAP) or _hang_up(hung, maxf(pack.end.x, extra.end.x) + GAP, 1, end, 22.0)      # beside the narrow board with the pegs when it is higher than its foot
	if chest: ok = _middle() and ok
	return ok and pack.end.y < size.y - 8.0

## As in World of Warcraft: his own bag low at the right, the second beside it to the left.
func _places_right(hung: Array) -> bool:
	pack = Rect2(size.x - EDGE - W, size.y - EDGE - PACK, W, PACK)
	var y := HIGH if size.y > HIGH + BIG.y + 44.0 else maxf(22.0, (size.y - BIG.y - 36.0) / 2.0)      # under his health and what is at work in him, where there is room for it
	var board := Rect2(Vector2(EDGE, y), BIG)
	var works := hearth or station
	left = Rect2() if alone or chest or works else board
	var end := board.end.x + 10.0 if left.has_area() or works else EDGE
	var ok := _hang_up(hung, pack.position.x - GAP, -1, end, 22.0) and end < pack.position.x
	right = board if works else left if page != "Gear" else Rect2()
	if chest: ok = _middle() and ok
	return ok

## The second bag from x outwards (way: -1 to the left), no further than end and no higher than top, its foot in line with that of his own. False when there is no room for it.
func _hang_up(hung: Array, x: float, way: int, end: float, top: float) -> bool:
	second = Rect2()
	wins = {}
	_posts = []
	if hung.is_empty(): return true
	var ways: Array = [[hung]]
	if hung.size() > 1: ways.append(shared(hung))
	var deep: bool = hung.reduce(func(n: int, k: int) -> int: return n + rows_of(k), 0) > DEEP
	if hung.size() > 1 and (deep or chest and pack.end.y - second_size([hung]).y < 22.0 + CHEST + AIR): ways.reverse()      # and lower where a chest is to stand over it
	for posts: Array in ways:
		var s := second_size(posts)
		if s.x > (end - x) * way or pack.end.y - s.y < top: continue
		second = Rect2(x - (s.x if way < 0 else 0.0), pack.end.y - s.y, s.x, s.y)
		_posts = posts
		for i in posts.size():
			var at := second.position + Vector2(SIDE + i * (WIDE + POST), TOP)
			for k: int in posts[i]:
				wins[k] = Rect2(at, Vector2(WIDE, rows_of(k) * STEP - (STEP - CELL)))
				at.y += wins[k].size.y + STEP - CELL + SEAM
		return true
	return false

## A chest opens in the middle of the glass, just over the line of the bags: nearer the hand than higher up, and he and what he stands at are seen under it (the very middle hid them, and there it had to move for four
## pouches). Where the second bag leaves no room over it, over his own bag, or beside the second in the old way. False when it has no place on the glass.
func _middle() -> bool:
	var top := minf(pack.position.y, second.position.y) if second.has_area() else pack.position.y
	right = Rect2(roundf((size.x - W) / 2.0), top - AIR - CHEST, W, CHEST)
	if right.position.y >= 22.0: return true
	right.position = Vector2(pack.position.x, pack.position.y - AIR - CHEST) if beside() else Vector2(second.end.x + AIR, pack.end.y - CHEST)
	return right.end.x <= size.x - EDGE + 1.0

## The buttons, the flaps, he himself and the crafting, where the boards now stand.
func _seat() -> void:
	making.position = right.position
	making.size = right.size
	if _leaf(): _leaf().position = _leaf_at().position
	_tidy.position = Vector2(pack.end.x - 138.0, pack.end.y - 57.0)
	_tidy.size = Vector2(102, 34)
	_tidy.text = "Sort" if chest else "Sort  Q"
	_split.position = Vector2(pack.end.x - 262.0, pack.end.y - 57.0)
	_split.size = Vector2(118, 34)
	var x := right.position.x + 36.0
	for q in [[_into, 126.0], [_full, 116.0], [_all, 112.0]]:
		q[0].visible = chest != ""
		q[0].position = Vector2(x, right.end.y - 55.0)
		q[0].size = Vector2(q[1], 34)
		x += q[1] + 9.0
	x = left.position.x + 32.0
	for n: String in FLAPS:
		var f: Button = _flap[n]
		f.visible = left.has_area() and _has_flap(n)
		f.add_theme_color_override("font_color", UiLook.GOLD if page == n else UiLook.DIM)
		if not f.visible: continue
		f.position = Vector2(x, left.end.y - 4.0)
		f.size = Vector2(96, 36)
		x += 104.0
	man.position = left.position + WINDOW.position
	man.size = WINDOW.size
	man.visible = left.has_area() and _himself()

## He himself stands on the board at the left: with Gear, and the old way of the screen whatever flap fills the other side.
func _himself() -> bool: return page == "Gear" or not beside() and page != "Stats"

func _has_flap(n: String) -> bool:
	match n:
		"Craft": return beside() and not UiMaking.of("").is_empty()
		"Stats": return not beside()
		"Runes": return UiRuneFlap.there()
	return true

func turn_to(f: String) -> void:
	page = f
	_lay_out()
	_show_making()
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and visible and making: refresh()
	elif w == NOTIFICATION_APPLICATION_FOCUS_OUT: turning = 0      # the button may be let go where the game does not hear it

# ---- where things lie ----

func cells() -> Array:
	var o := []
	var x0 := pack.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0
	var y0 := pack.position.y
	for i in Play.SLOTS:
		var row := i / 6
		o.append({"k": "bag", "i": i, "r": Rect2(x0 + (i % 6) * STEP, y0 + (120.0 + (row - 1) * STEP if row else 34.0), CELL, CELL)})
	for k: int in wins:
		for j in Satchels.size(k):
			o.append({"k": "bag", "i": Satchels.from(k) + j, "r": Rect2(wins[k].position + Vector2(HEAD + (j % FOUR) * STEP, (j / FOUR) * STEP), Vector2(CELL, CELL))})
	for g in SIDES if _himself() and left.has_area() else {}:
		var q: Array = SIDES[g]
		var x := left.position.x + (24.0 if q[0] == 0 else W - 24.0 - CELL)
		o.append({"k": "gear", "i": g, "r": Rect2(x, left.position.y + 100.0 + q[1] * 66.0, CELL, CELL)})
	if extra.has_area() or _himself() and left.has_area():
		for i in Satchels.PLACES + 1:
			var at: Vector2 = extra.position + Vector2((STRIP.x - CELL) / 2.0, 22.0 + i * 66.0 + (10.0 if i else 0.0)) if extra.has_area() else left.position + (PEG + Vector2((i - 1) * STEP, 0) if i else NECK)
			o.append({"k": "peg" if i else "gear", "i": i - 1 if i else "neck", "r": Rect2(at, Vector2(CELL, CELL))})
	if chest:
		for i in 12:
			o.append({"k": "chest", "i": i, "r": Rect2(right.get_center().x - (STEP * 6.0 - (STEP - CELL)) / 2.0 + (i % 6) * STEP, right.position.y + 27.0 + (i / 6) * STEP, CELL, CELL)})
	return o

func cell_at(p: Vector2) -> Variant:
	for c in cells():
		if c.r.grow(2.5).has_point(p): return c
	for k: int in wins:
		if cog(k).grow(4.0).has_point(p): return {"k": "cog", "i": k, "r": head(k)}
		if held and head(k).has_point(p): return {"k": "cog", "i": k, "r": head(k)}      # with something in his hand all of the corner takes it
	return null

func _list(k: String) -> Array: return Play.chest(chest) if k == "chest" else Play.S.slots

func _at(k: String, i: Variant) -> Variant:
	if k == "cog": return null
	if k == "gear": return {"it": Play.S.gear[i], "n": 1} if Play.S.gear.get(i) else null
	if k == "peg": return {"it": Play.S.bags[i], "n": 1} if Play.S.bags[i] else null
	return _list(k)[i]

func _n_at(k: String, i: Variant) -> int:
	var s = _at(k, i)
	return int(s.n) if s else 0

## Whether a point of the glass is on one of the boards; beside them is the world.
func on_board(p: Vector2) -> bool: return boards().any(func(r: Rect2) -> bool: return r.grow(6.0).has_point(p))

## All that lie there now, in its own units (`scale`).
func boards() -> Array: return ([left, pack, second, extra] + ([] if right == left else [right])).filter(func(r: Rect2) -> bool: return r.has_area())

# ---- the pointer ----

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and held.is_empty() and not on_board(e.position):
		if e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]: turning = e.button_index
		elif e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: Main.it.nearer(e.button_index == MOUSE_BUTTON_WHEEL_UP)
		return
	if turning: return
	if e is InputEventMouseMotion:
		over = cell_at(e.position)
		if held and e.position.distance_to(_from) > 7.0: _moved = true
		_show.queue_redraw()
		_hand.queue_redraw()
	elif e is InputEventMouseButton:
		over = cell_at(e.position)
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: _down(e)
			else: _up(e)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed: _second()
		_show.queue_redraw()
		_hand.queue_redraw()

## Pressed with something in his hand it is about that; else the next press says what (Robin, 2026-12-30: "You should be able to disasbmle any bag/weapon/armor to get half the cost back").
func _press_split() -> void:
	if held: _ask_split(held)
	else: _splits(not splits)

func _splits(on: bool) -> void:
	splits = on
	_split.add_theme_color_override("font_color", UiLook.GOLD if on else UiLook.CREAM)
	_hand.queue_redraw()

func _ask_split(q: Dictionary) -> void:
	var s: Variant = _at(q.k, q.i)
	held = {}
	_splits(false)
	if s == null: return
	if Crafting.gives_back(s.it).is_empty():
		UI.note("That cannot be taken apart")
		return
	var by := cells().filter(func(c: Dictionary) -> bool: return c.k == q.k and str(c.i) == str(q.i))
	undo.about(q.k, q.i, s.it, by[0].r if by else _split.get_rect())

func _down(e: InputEventMouseButton) -> void:
	if undo.visible: undo.shut()
	if splits:
		if over and _at(over.k, over.i) != null: _ask_split(over)
		else: _splits(false)
		return
	if held:                                   # the second press lays it down
		_lay(e.position)
		return
	if over and over.k == "cog":              # what the bag is for; a press on another bag's brings the small board there, one more shuts it
		asks.about(over.i, over.r)
		return
	if asks.visible: return asks.shut()
	if over == null: return
	var s = _at(over.k, over.i)
	if s == null: return
	if e.shift_pressed:
		send(over.k, over.i)
		return
	held = {"k": over.k, "i": over.i, "it": s.it, "n": maxi(1, ceili(s.n / 2.0)) if e.ctrl_pressed else int(s.n)}
	_pressed = true
	_moved = false
	_from = e.position
	Snd.say("take", 0.3, 1.2)

func _up(e: InputEventMouseButton) -> void:
	if not _pressed: return
	_pressed = false
	if held and _moved: _lay(e.position, true)

## Laid down where the pointer is. Beside the boards it is thrown down at his feet, but only by a press of its own, never by letting go of the button there.
func _lay(p: Vector2, let_go := false) -> void:
	if asks.visible: asks.shut()
	if _split.get_rect().has_point(p): _ask_split(held)
	elif over:
		put(held.k, held.i, "peg" if over.k == "cog" else over.k, over.i, held.n)      # on a bag's corner is as on its peg: into it
		held = {}
	elif making.breaking and right.has_point(p):
		Play.apart(held.i)
		held = {}
		UI.dirty()
	elif on_board(p): held = {}
	elif not let_go: _throw()

func _throw() -> void:
	var s = _at(held.k, held.i)
	var a: Dictionary = held
	held = {}
	if s == null or not Play.may_drop(s.it): return
	if a.k == "peg":      # it is not thrown away with all that lies in it: taken off first
		Satchels.off(a.i)
		return
	if a.k == "gear":
		Play.S.gear[a.i] = null
		Lying.add(s.it, 1)
	else:
		Lying.add(s.it, mini(int(a.n), int(s.n)))
		s.n -= a.n
		if s.n <= 0: _list(a.k)[a.i] = null
	Snd.say("lay", 0.4)
	_done()

func _second() -> void:
	if asks.visible: asks.shut()
	if undo.visible: undo.shut()
	if splits: return _splits(false)
	if held:                                   # one of them laid down
		if over and over.k in ["bag", "chest"] and held.k in ["bag", "chest"]:
			var s = _at(over.k, over.i)
			if (s == null or s.it == held.it and s.n < Play.ITEM[held.it].max) and not (over.k == held.k and over.i == held.i):
				put(held.k, held.i, over.k, over.i, 1)
				held.n -= 1
				if held.n <= 0 or _at(held.k, held.i) == null: held = {}
		return
	if over == null: return
	match over.k:
		"gear": Play.off(over.i)
		"peg": Satchels.off(over.i)
		"bag":
			if chest: send("bag", over.i)
			else: Play.use(over.i)
		"chest": send("chest", over.i)
	UI.dirty()

func _input(e: InputEvent) -> void:
	if not visible: return
	if turning:
		if e is InputEventMouseMotion: Main.it.view.look(UI.aimed(e.screen_relative))
		elif e is InputEventMouseButton and not e.pressed and e.button_index == turning: turning = 0
		return
	if not e is InputEventKey or not e.pressed or e.echo: return
	var c: int = e.physical_keycode
	if _leaf() and _leaf().visible and _leaf().key(c):
		get_viewport().set_input_as_handled()
		return
	if (asks.visible or undo.visible or splits) and c in [KEY_ESCAPE, KEY_TAB]:
		asks.shut()
		undo.shut()
		_splits(false)
		get_viewport().set_input_as_handled()
		return
	match c:
		KEY_Q: tidy()
		KEY_Z: if chest: stack_in()
		KEY_V: if chest: fill_up()
		_:
			var i := c - KEY_1
			if i < 0 or i > 5: return
			if over and over.k == "bag" and _at("bag", over.i) and held.is_empty():
				Play.swap(over.i, i)
				Snd.say("take", 0.3, 1.1)
			elif over == null and held.is_empty(): Play.use(i)
	get_viewport().set_input_as_handled()

# ---- moving things ----

## n of what lies in one place to another: onto the same it grows, into an empty place it goes, with something else it changes places (whole piles only).
func put(ak: String, ai: Variant, bk: String, bi: Variant, n: int) -> void:
	if ak == bk and ai == bi: return
	var a = _at(ak, ai)
	if a == null: return
	if ak == "peg" or bk == "peg":
		if ak == bk: Satchels.change(ai, bi)
		elif ak == "peg": Satchels.off(ai, bi if bk == "bag" else -1)
		elif ak == "bag" and Satchels.holds(a.it): Satchels.hang(ai, bi)
		elif ak in ["bag", "chest"] and Play.S.bags[bi]: _down_in(bi, ak, ai, n)
		return
	Snd.say("lay", 0.35, 1.25)
	if bk == "gear":
		if Play.ITEM[a.it].get("gear", "") == bi and ak != "gear": _wear(ak, ai, bi)
		return
	if ak == "gear":
		_take_off(ai, bk, bi)
		return
	var b = _at(bk, bi)
	var A := _list(ak)
	var B := _list(bk)
	if ak == "bag" and bk == "bag" and n >= a.n:
		Play.swap(ai, bi)
		return
	if b and b.it == a.it:
		var k := mini(n, int(Play.ITEM[a.it].max) - int(b.n))
		if k <= 0: return
		b.n += k
		a.n -= k
	elif b == null:
		B[bi] = {"it": a.it, "n": n}
		a.n -= n
	elif n >= a.n:
		A[ai] = b
		B[bi] = a
	if a.n <= 0: A[ai] = null
	_done()

## Laid down on a bag's head: into that bag, onto its own kind first, then the first place that is empty. What finds no room stays where it was.
func _down_in(k: int, ak: String, ai: int, n: int) -> void:
	if ak == "bag" and Satchels.of(ai) == k: return
	var a: Dictionary = _at(ak, ai)
	var L := _list("bag")
	var most := int(Play.ITEM[a.it].max)
	var was := n
	for empty in [false, true]:
		for j in range(Satchels.from(k), Satchels.from(k) + Satchels.size(k)):
			if n <= 0 or (L[j] != null) == empty or L[j] and L[j].it != a.it: continue
			var m := mini(n, most - (int(L[j].n) if L[j] else 0))
			if m <= 0: continue
			if L[j]: L[j].n += m
			else: L[j] = {"it": a.it, "n": m}
			n -= m
	a.n -= was - n
	if a.n <= 0: _list(ak)[ai] = null
	if n == was: UI.note("The bag is full")
	else: Snd.say("lay", 0.35, 1.25)
	_done()

func _wear(k: String, i: int, g: String) -> void:
	var L := _list(k)
	var s: Dictionary = L[i]
	var was = Play.S.gear.get(g)
	Play.S.gear[g] = s.it
	s.n -= 1
	if s.n <= 0: L[i] = {"it": was, "n": 1} if was else null
	elif was: Play.give(was, 1, true)
	Play.did("worn:" + str(Play.S.gear[g]))
	_done()

func _take_off(g: String, k: String, i: int) -> void:
	var L := _list(k)
	var it: String = Play.S.gear[g]
	if L[i] == null: L[i] = {"it": it, "n": 1}
	elif Play.ITEM[L[i].it].get("gear", "") == g:
		var other: String = L[i].it
		L[i] = {"it": it, "n": 1}
		Play.S.gear[g] = other
		_done()
		return
	else:
		Play.off(g)
		return
	Play.S.gear[g] = null
	_done()

func _done() -> void:
	var news := false      # what came out of a chest he has held now, and knows what it is good for
	for s in Play.S.slots:
		if s and not Play.S.held.has(s.it):
			Play.S.held[s.it] = int(s.n)
			news = true
	if news:
		UI.fresh()
		Quests.look()
	Play._hand_right()
	Play.wear()
	UI.dirty()

## Over at once: to the chest and back, or, with no chest, between the bar and the rest. What finds no room stays.
func send(k: String, i: Variant) -> void:
	if k == "gear":
		Play.off(i)
		return
	if k == "peg":
		Satchels.off(i)
		return
	var a = _at(k, i)
	if a == null: return
	var to := "bag" if k == "chest" else "chest" if chest else "bag"
	var B := _list(to)
	var from := 0
	var till := B.size()
	if k == "bag" and to == "bag":
		from = 6 if i < 6 else 0
		till = B.size() if i < 6 else 6
	var most := int(Play.ITEM[a.it].max)
	if k == "chest":      # into his bags as anything he picks up: first where it is meant to be
		a.n = Play.stow(a.it, int(a.n))
		from = till
	for j in range(from, till):
		if a.n > 0 and B[j] and B[j].it == a.it and B[j].n < most:
			var n := mini(a.n, most - int(B[j].n))
			B[j].n += n
			a.n -= n
	for j in range(from, till):
		if a.n > 0 and B[j] == null:
			if to == "bag" and k == "bag" and a.n == _n_at("bag", i):
				Play.swap(i, j)
				Snd.say("take", 0.4, 1.1)
				return
			B[j] = {"it": a.it, "n": a.n}
			a.n = 0
	if a.n <= 0: _list(k)[i] = null
	else: UI.note("The chest is full" if to == "chest" else "The bag is full")
	Snd.say("take", 0.4, 1.1)
	_done()

## The same things laid together and in their order, the bar left as it is, and what a hung bag is meant for into that bag first (Satchels.sort); Q with a chest open sorts the chest (Robin, 2026-10-26),
## the button on the bag always the bags.
func tidy(bag := false) -> void:
	held = {}
	if chest != "" and not bag: Satchels.sort(_list("chest"), range(12), false)
	else: Satchels.sort(Play.S.slots, range(6, Play.S.slots.size()), true)
	Snd.say("take", 0.4, 0.95)
	_done()

## n of what lies in s into the places of L: onto the same first, then, if he may, into the empty ones. How many went.
static func _pour(s: Dictionary, L: Array, empty: bool) -> int:
	var most := int(Play.ITEM[s.it].max)
	var was := int(s.n)
	for q in L:
		if s.n > 0 and q and q.it == s.it and q.n < most:
			var n := mini(int(s.n), most - int(q.n))
			q.n += n
			s.n -= n
	for j in L.size():
		if empty and s.n > 0 and L[j] == null:
			L[j] = {"it": s.it, "n": int(s.n)}
			s.n = 0
	return was - int(s.n)

## What the chest already holds goes in with the rest of its kind, from the rows under the bar.
func stack_in() -> void:
	held = {}
	var C := _list("chest")
	var has := {}
	for q in C: if q: has[q.it] = 1
	var n := 0
	var B := _list("bag")
	for i in range(6, B.size()):
		if B[i] and has.has(B[i].it) and int(Play.ITEM[B[i].it].max) > 1:
			n += _pour(B[i], C, true)
			if B[i].n <= 0: B[i] = null
	var more := Feats.stow(chest, B)
	n += more
	UI.note(("%d put away in your chests" if more else "%d put in the chest") % n if n else "Nothing here the chest holds")
	if n: Snd.say("take", 0.4, 1.1)
	_done()

## What he carries is filled up from the chest.
func fill_up() -> void:
	held = {}
	var C := _list("chest")
	var n := 0
	for j in range(C.size() - 1, -1, -1):
		if C[j] == null: continue
		if C[j].it in Goods.ARROWS:
			n += int(C[j].n)
			Play.give(C[j].it, int(C[j].n))
			C[j].n = 0
		else: n += _pour(C[j], _list("bag"), false)
		if C[j].n <= 0: C[j] = null
	UI.note("%d taken to fill what you carry" % n if n else "Nothing in the chest fills what you carry")
	if n: Snd.say("take", 0.4, 1.1)
	_done()

func take_all() -> void:
	for i in 12: if Play.chest(chest)[i]: send("chest", i)

# ---- drawn ----

## What he can work at where he stands, the nearest first in the order of UiMaking.PLACES; "" for nothing. A fire is Cooking's own.
static func _at_hand() -> String:
	for q: Array in UiMaking.PLACES: if q[0] and q[0] != "fire" and Play.by_what({"at": q[0]}): return q[0]
	return ""

func _leaves() -> bool:
	for b in Things.chests + Play.pieces("chest"):
		if Play.chest_id(b) == chest: return Vector2(b.x - Main.it.hero.p.x, b.z - Main.it.hero.p.z).length() > 2.6
	return false

func _look_about() -> void:
	if hearth and not Play.fires().any(func(f: Dictionary) -> bool: return f.id == hearth and Vector2(f.x - Main.it.hero.p.x, f.z - Main.it.hero.p.z).length() < 3.4):
		UI.shut()
		return
	if station and not Play.by_what({"at": station}):      # he has left the bench: nothing more can be made there
		UI.shut()
		return
	if chest and _leaves():
		if held and held.k == "chest": held = {}
		chest = ""
		alone = beside()      # what he had at the left is gone; his bags stay
		_show_making()
		Snd.say("tap", 0.4)
		refresh()

func step(dt: float) -> void:
	_asked -= dt
	if _asked <= 0.0:
		_asked = 0.2
		_look_about()
	if page == "Stats" or beside() and man.visible: _show.queue_redraw()
	if man.visible: man.tick(dt)
	if _leaf() and _leaf().visible: _leaf().step(dt)
	if making.visible:
		making.hold(held.it if held and held.k == "bag" and station == "bench" and UiMaking.gives_back(held.it) else "")
		making.tick(dt)
	var s: Variant = _at(over.k, over.i) if over else null
	if asks.visible or undo.visible: pass
	elif splits and s != null and held.is_empty(): UI.it.tip.show_for(_back_of(s.it))
	elif over and held.is_empty() and over.k == "cog": UI.it.tip.show_for(_told(over.i))
	elif s != null and held.is_empty(): UI.it.tip.show_for(about(s.it))
	elif over and held.is_empty() and (over.k == "peg" or str(over.i) == "neck"): UI.it.tip.show_for({"name": "Round your neck" if over.k == "gear" else "A bag can hang here", "sub": "" if over.k == "gear" else "It gives you more places."})
	elif _himself() and left.has_area() and held.is_empty():
		var p := point() - left.position - SHELF.position
		if Rect2(Vector2.ZERO, SHELF.size).has_point(p): UI.it.tip.show_for(short()[clampi(int(p.x / SHELF.size.x * 3.0), 0, 2)][2])

func _title(c: Control, r: Rect2, words: String, middle := true, px := 22) -> void:
	var w := UiLook.wide(words, px, UiLook.bold) + px * 2.0
	var x := r.get_center().x if middle else r.position.x + 30.0 + w / 2.0
	var h := px * 1.82
	UiLook.nine(c, "plaque", Rect2(x - w / 2.0, r.position.y - 17.0, w, h))
	UiLook.write(c, words, Vector2(x, r.position.y - 17.0 + h * 0.6875), px, UiLook.GOLD, UiLook.bold, 0.5)

func _paint(c: Control) -> void:
	if left.has_area(): _paint_him(c)
	_lay_board(c, "pack", pack)
	if second.has_area(): _paint_second(c)
	if chest:
		_lay_board(c, "chest", right)
	for q in cells(): _cell(c, q)

## The card while "Take apart" is pressed: what the thing under the pointer gives.
func _back_of(it: String) -> Dictionary:
	var got := Crafting.gives_back(it)
	return {"name": Play.ITEM[it].n, "sub": "Taken apart it gives" if got else "It cannot be taken apart", "rows": got.keys().map(func(k: String) -> Array: return [Play.ITEM[k].n, str(got[k]), ""]), "now": ""}

## The card at a bag's cogwheel: which bag it is, how many places, what he has set it aside for.
func _told(k: int) -> Dictionary:
	var it: String = Play.S.bags[k]
	var l := Satchels.meant(k)
	return {"name": Play.ITEM[it].n, "sub": "For " + Satchels.said(l) if l else "For anything", "rows": [["Places", str(Satchels.holds(it)), ""]], "now": ""}

## The second bag: of the same leather as his own, laid together out of its pieces (tools/ui/carve.py, second), so that it is whole at any size. A thin seam between two bags.
func _paint_second(c: Control) -> void:
	UiLook.nine(c, "shadow", second.grow(12.0))
	UiLook.tile_on(c.get_canvas_item(), "bags_hide", second.grow(-7.0))
	UiLook.sewn(c, "bags_rim", second)
	UiLook.sewn(c, "bags_plait", Rect2(second.position.x + SIDE - 2.0, second.end.y - 52.0, second.size.x - 2.0 * SIDE + 4.0, 24.0))
	for i in _posts.size():
		var x := second.position.x + SIDE + i * (WIDE + POST)
		if i: UiLook.sewn(c, "bags_seam_up", Rect2(x - POST / 2.0 - 8.0, second.position.y + 16.0, 16.0, second.size.y - FOOT - 8.0))
		for k: int in _posts[i].slice(1):
			UiLook.sewn(c, "bags_seam", Rect2(x - 18.0, wins[k].position.y - (SEAM + STEP - CELL) / 2.0 - 8.0, WIDE + 36.0, 16.0))
	for k: int in wins: _paint_corner(c, k)
	for q in cells(): if q.k == "bag" and q.i >= Play.SLOTS: UiLook.put(c, "bags_pocket", q.r.get_center())

## A bag's corner: the cogwheel, and under it the signs of what the bag is for: one, or two abreast; those there is no room for are told as a number.
func _paint_corner(c: Control, k: int) -> void:
	var r := cog(k)
	var hot: bool = over != null and over.k == "cog" and over.i == k or asks.visible and asks.peg == k
	var into: bool = hot and not held.is_empty()
	if into: UiLook.nine(c, "bag_over", head(k).grow_individual(4.0, 2.0, 0.0, 2.0))
	UiLook.put(c, "cog_over" if hot else "cog", r.get_center(), COG / 22.0 * (1.06 if hot else 1.0))
	var l := Satchels.meant(k)
	if l.is_empty(): return
	var one := 25.0 if l.size() == 1 else 17.5
	var most := 1 if l.size() == 1 else 2 * int((wins[k].size.y - COG - 2.0) / one)
	var shown := l if l.size() <= most else l.slice(0, most - 1)
	for i in shown.size():
		var x := 0.0 if l.size() == 1 or i == l.size() - 1 and i % 2 == 0 else (i % 2 - 0.5) * one
		UiLook.put(c, "for_" + shown[i], Vector2(r.get_center().x + x, r.end.y + 3.0 + (i / 2 + 0.5) * one), one / 24.0)
	if shown.size() < l.size(): UiLook.write(c, "+%d" % (l.size() - shown.size()), Vector2(r.get_center().x + 0.5 * one, r.end.y + 3.0 + ((most - 1) / 2 + 0.5) * one + 5.0), 14, UiLook.CREAM, UiLook.bold, 0.5, 1.5)

func _paint_him(c: Control) -> void:
	for on in [false, true]:      # the flaps hang from under the board: the one in force last
		for f: String in FLAPS:
			if (f == page) != on: continue
			var b: Button = _flap[f]
			if not b.visible: continue
			var r := Rect2(b.position - Vector2(0, 8), b.size + Vector2(0, 10 if on else 5))
			c.draw_set_transform(Vector2(0, r.get_center().y * 2.0), 0.0, Vector2(1, -1))
			UiLook.nine(c, "flap_on" if on else "flap", r)
			c.draw_set_transform(Vector2.ZERO)
			if f == "Craft" and not on and UiMaking.news(""): c.draw_circle(b.position + Vector2(88, 16), 4.2, UiLook.GOLD, true, -1.0, true)      # something new to make
	if beside() and page != "Gear": return      # its board is its own
	_lay_board(c, "himself" if beside() else "gear_bare" if page == "Stats" else "gear", left)
	_title(c, left if not beside() else Rect2(left.position, Vector2(W, left.size.y)), Play.S.get("name", "") if Play.S.get("name", "") else "You")
	if page == "Stats": _stats(c)
	else:
		UiLook.lay(c, "window", Rect2(man.position, man.size))
		_shelf(c)
	if beside():
		_numbers(c)
		for q: Array in [["Neck", NECK.x + CELL / 2.0], ["Bags", PEG.x + (STEP * 4.0 - (STEP - CELL)) / 2.0]]:
			UiLook.write(c, q[0], left.position + Vector2(q[1], NECK.y - 17.0), 18, UiLook.DIM, UiLook.italic, 0.5)
	elif extra.has_area(): _lay_board(c, "extra", extra)

static func _lay_board(c: Control, n: String, r: Rect2) -> void:
	UiLook.nine(c, "shadow", r.grow(12.0 if n == "pack" else 9.0 if n.begins_with("bag") else 20.0))      # the satchel has round corners
	UiLook.lay(c, n, r)

## The three numbers a fight turns on, on the shelf under his feet: [sign, number, the card that tells of it].
static func short() -> Array:
	var N := {}
	for r: Array in numbers_of_him(): if r.size() > 1: N[r[0]] = r
	return [["blow", N.blow[2], {"name": N.blow[1], "sub": "What it takes from one who is struck."}],
		["chest", N.chest[2], {"name": "Armour %s" % N.chest[2], "sub": UiLook.first_up(softer()) + "." if Garb.armour() else "What you wear is no help against a blow."}],
		["boot", N.boot[2].replace(" m a second", ""), {"name": "%s at a run" % N.boot[2], "sub": ""}]]

func _shelf(c: Control) -> void:
	var r := Rect2(left.position + SHELF.position, SHELF.size)
	var i := 0
	for q: Array in short():
		var x := r.position.x + r.size.x * (i + 0.5) / 3.0
		var w := 30.0 + UiLook.wide(q[1], 21, UiLook.bold)
		UiLook.put(c, "sketch_" + q[0], Vector2(x - w / 2.0 + 11.0, r.get_center().y), 0.66, 0.0, Color(1.15, 1.15, 1.15, 1.7))
		UiLook.write(c, q[1], Vector2(x - w / 2.0 + 30.0, r.get_center().y + 7.0), 21, UiLook.BRIGHT, UiLook.bold, 0.0, 1.6)
		if i: c.draw_line(Vector2(r.position.x + r.size.x * i / 3.0, r.position.y + 7.0), Vector2(r.position.x + r.size.x * i / 3.0, r.end.y - 7.0), Color(0.08, 0.04, 0.02, 0.6), 1.4)
		i += 1

## What his armour does about a blow, said quietly beside the points (Robin, 2026-12-30: "It should be armor numbers").
static func softer() -> String: return "%d in 100 off every blow" % roundi(Garb.worn() * 100.0)

## His numbers, in the 2D game's four groups. [its sign, words, number, {bar}]
static func numbers_of_him() -> Array:
	var k: String = Play.hand_kind() if Play.hand_kind() else "fist"
	var it = Play.in_hand()
	var arm: Dictionary = Fight.arm(it)
	var pw: float = Play.ITEM[it].get("pw", 1.0) if it else 1.0
	var bow := 0.0
	var best := {"axe": 0.0, "pick": 0.0}
	for s in Play.S.slots:
		if s == null: continue
		var h: String = Play.ITEM[s.it].get("hand", "")
		if h in Arms.SHOOTS: bow = maxf(bow, (Fight.CROSS if h == "cross" else Fight.BOW).d * Play.ITEM[s.it].get("pw", 1.0))
		if best.has(h): best[h] = maxf(best[h], Play.ITEM[s.it].get("pw", 1.0))
	var tool := func(v: float) -> String: return "none" if v == 0.0 else "x%.1f" % v
	return [
		["Life"],
		["heart", "Health", "%d of %d" % [ceili(Play.S.hp), roundi(Play.max_hp())], Color("b8443a"), Play.S.hp / Play.max_hp()],
		["wind", "Breath", "%d of %d" % [roundi(Play.S.st), roundi(Play.max_st())], Color("8fa04a"), Play.S.st / Play.max_st()],
		["Fighting"],
		["blow", "A blow with " + ("your fists" if it == null or k == "fist" or k in Arms.SHOOTS else "the " + str(Play.ITEM[it].n).to_lower()), "%.0f" % (Fight.ARM.fist.d if it == null or k in Arms.SHOOTS else arm.d * pw)],
		["bow", "An arrow", "%.0f" % bow if bow else "no bow"],
		["chest", "Armour", str(Garb.armour())],
		["shield", "On guard", "a shield" if Fight.shielded() else "your bare arms" if it == null else "what you hold"],
		["Moving"],
		["boot", "At a run", "%.1f m a second" % (Hero.MOVE.run * RuneGathering.quick())],
		["Work"],
		["axe", "Felling", tool.call(best.axe)],
		["pick", "Breaking stone", tool.call(best.pick)]]

## On the great board they stand beside him, short: the sign, a word, the number.
const SHORT := {"heart": "Health", "wind": "Breath", "blow": "Blow", "bow": "Arrow", "chest": "Armour", "boot": "Run", "axe": "Felling", "pick": "Stone"}
func _numbers(c: Control) -> void:
	var sheet := Rect2(left.position + SHEET.position, SHEET.size)
	UiLook.nine(c, "shadow", sheet.grow(11.0), Color(1, 1, 1, 0.7))
	UiLook.box_on(c.get_canvas_item(), sheet, "vellum", "card", false)
	for q: Vector2 in [sheet.position + Vector2(11, 11), Vector2(sheet.end.x - 11.0, sheet.position.y + 11.0), sheet.end - Vector2(11, 11), Vector2(sheet.position.x + 11.0, sheet.end.y - 11.0)]: UiLook.put(c, "nail", q)
	var x := sheet.position.x + 18.0
	var end := sheet.end.x - 18.0
	var y := sheet.position.y + 16.0
	for r in numbers_of_him():
		if r.size() == 1:
			y += 34.0
			UiLook.write(c, r[0], Vector2(x, y), 18, UiLook.RUBRIC, UiLook.bold)
			c.draw_line(Vector2(x + UiLook.wide(r[0], 18, UiLook.bold) + 8.0, y - 5.0), Vector2(end, y - 5.0), Color(UiLook.INK, 0.35), 1.1, true)
			y += 4.0
			continue
		if not SHORT.has(r[0]): continue
		y += 27.0
		UiLook.put(c, "ink_" + r[0], Vector2(x + 9.0, y - 6.0), 0.55)
		UiLook.write(c, SHORT[r[0]], Vector2(x + 25.0, y), 18, UiLook.INK)
		var n: String = r[2]
		for q: Array in [[" m a second", " m/s"], ["no bow", "none"]]: n = n.replace(q[0], q[1])
		if r.size() > 3: n = n.get_slice(" of ", 1) if r[4] >= 0.999 else n.replace(" of ", "/")
		UiLook.write(c, n, Vector2(end, y), 18, UiLook.INK, UiLook.bold, 1.0)
		if r[0] == "chest" and Garb.armour():
			y += 17.0
			UiLook.write(c, "%d in 100 off a blow" % roundi(Garb.worn() * 100.0), Vector2(end, y), 14, Color(UiLook.INK, 0.62), UiLook.italic, 1.0)
		if r.size() > 3:
			var bar := Rect2(x + 1.0, y + 6.0, end - x - 1.0, 7.0)
			c.draw_rect(bar, Color(UiLook.INK, 0.18))
			c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(r[4], 0.0, 1.0), bar.size.y)), r[3])
			c.draw_rect(bar, UiLook.INK, false, 1.2)
			y += 11.0

## They are written on a sheet nailed to the board.
func _stats(c: Control) -> void:
	var sheet := Rect2(left.position + Vector2(24, 34), Vector2(W - 48.0, GEAR - 60.0))
	UiLook.nine(c, "shadow", sheet.grow(13.0), Color(1, 1, 1, 0.8))
	UiLook.box_on(c.get_canvas_item(), sheet, "vellum", "card", false)
	for q: Vector2 in [sheet.position + Vector2(13, 13), Vector2(sheet.end.x - 13.0, sheet.position.y + 13.0), sheet.end - Vector2(13, 13), Vector2(sheet.position.x + 13.0, sheet.end.y - 13.0)]: UiLook.put(c, "nail", q)
	var x := sheet.position.x + 26.0
	var end := sheet.end.x - 26.0
	var y := sheet.position.y + 9.0
	for r in numbers_of_him():
		if r.size() == 1:
			y += 26.0
			UiLook.write(c, r[0], Vector2(x, y), 18, UiLook.RUBRIC, UiLook.bold)
			c.draw_line(Vector2(x + UiLook.wide(r[0], 18, UiLook.bold) + 10.0, y - 5.0), Vector2(end, y - 5.0), Color(UiLook.INK, 0.35), 1.1, true)
			y += 3.0
			continue
		y += 23.2
		UiLook.put(c, "ink_" + r[0], Vector2(x + 11.0, y - 6.0), 0.58)
		UiLook.write(c, r[1], Vector2(x + 32.0, y), 19, UiLook.INK)
		if r[0] == "chest" and Garb.armour(): UiLook.write(c, softer(), Vector2(end - 52.0, y), 16, Color(UiLook.INK, 0.62), UiLook.italic, 1.0)
		if r.size() > 3:
			var bar := Rect2(end - 104.0, y - 12.5, 104.0, 13.0)
			c.draw_rect(bar, Color(UiLook.INK, 0.18))
			c.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(r[4], 0.0, 1.0), bar.size.y)), r[3])
			c.draw_rect(bar, UiLook.INK, false, 1.5)
			UiLook.write(c, r[2], Vector2(bar.position.x - 10.0, y), 19, UiLook.INK, UiLook.bold, 1.0)
		else: UiLook.write(c, r[2], Vector2(end, y), 19, UiLook.INK, UiLook.bold, 1.0)

## What lies in a place; the places themselves are cut into the boards.
func _cell(c: Control, q: Dictionary) -> void:
	var s = _at(q.k, q.i)
	var mid: Vector2 = q.r.get_center()
	var hot: bool = over != null and over.k == q.k and str(over.i) == str(q.i)
	var fits: bool = held.is_empty() or q.k in ["bag", "chest"] or (Satchels.holds(held.it) > 0 if q.k == "peg" else Play.ITEM[held.it].get("gear", "") == q.i)
	if s and held and held.k == q.k and str(held.i) == str(q.i): s = {"it": s.it, "n": s.n - held.n} if s.n > held.n else null
	if q.k in ["gear", "peg"] and s == null: UiLook.put(c, "sketch_" + ("bag" if q.k == "peg" else "neck" if q.i == "neck" else SIDES[q.i][2]), mid, 1.05)
	Hud.slot(c, mid, s, CELL, "")
	if q.k == "gear" and q.i == "quiver" and s:
		var n := Play.all_arrows()
		UiLook.write(c, str(n), mid + Vector2(23, 23), 18, UiLook.BRIGHT if n else UiLook.SHORT, UiLook.bold, 1.0, 2.0)
	if q.k == "bag" and q.i < 6:
		if Play.S.hand == q.i and not Play.S.away: UiLook.put(c, "pocket_now", mid)
		UiLook.write(c, str(q.i + 1), mid + Vector2(-22.5, -13.0), 14, Color(UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
	if hot and fits or held and q.k in ["gear", "peg"] and fits: UiLook.put(c, "pocket_over", mid)

func _paint_held(c: Control) -> void:
	if splits: UiLook.write(c, "Take apart: press on a thing", point() + Vector2(0, 44), 18, UiLook.GOLD, UiLook.medium, 0.5, 2.2)
	if held.is_empty(): return
	var p := point()
	UiLook.draw_icon(c, held.it, p + Vector2(2, 3), 56.0, Color(0, 0, 0, 0.35))
	UiLook.draw_icon(c, held.it, p, 56.0)
	if held.n > 1: UiLook.write(c, str(held.n), p + Vector2(27, 25), 19, UiLook.BRIGHT, UiLook.bold, 1.0, 2.2)
	if not on_board(p) and not _pressed:
		UiLook.write(c, "Throw away", p + Vector2(0, 50), 19, UiLook.SHORT, UiLook.medium, 0.5, 2.2)

# ---- what a thing is and does (src/ui/facts.gd) ----

static func about(it: String) -> Dictionary: return UiFacts.of(it)
