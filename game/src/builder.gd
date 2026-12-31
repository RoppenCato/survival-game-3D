class_name Builder
extends Node3D
## Building as he does it: the piece in his hand, the six at his belt, where it would stand, laying, taking away, and Arnor's house (the browser version's main.js, "bd").
##
## Main calls: Builder.start(node), Builder.open(on, kind), Builder.input(e) -> bool while hands.build is on, Builder.aim(dt) when the eye has moved.
## The menus read: Builder.on, Builder.k (the piece in hand), Builder.belt (six), Builder.GROUPS (what the board shows, in its order), Builder.may(k), Builder.label(k),
## Builder.price(k), Builder.is_open (the board is up), Builder.state ("good", "bad", "dear"), Builder.why (why it will not stand there, in words, "" when it will).
## A decoration in hand is a tile of decor.gd; which of its forms it is where he looks, the ghost says (form).
## They call: Builder.choose(k), Builder.put_in(i, k), Builder.close_board(); the board says in Builder.over which piece the pointer is on.

const GROUPS := [["Floors and timbers", ["floorP", "skirt", "stair", "post"]], ["Walls", ["wall", "daub", "logs", "stoneT", "window", "door", "gable"]], ["Roofs", ["roof", "roofT", "roofL"]],
	["Out of doors", ["leanTo", "fence", "pier", "butch", "altarO", "claim"]], ["The ground", ["earth"]],
	["In the house", ["bench", "hearth", "bed", "table", "seat", "chest", "torch", "loom", "smithHearth"]],
	["Decorations", ["prop", "hood", "hung", "weave", "shelfP", "lampW", "onions", "mat", "benchW", "tubA", "stackA", "herbs", "dryF", "postH"]]]      ## tiles, each with more behind it (sorts.gd)
const BELT := ["floorP", "wall", "door", "window", "roof", "gable"]
const BELT_FILE := "user://belt.json"      ## where the six were kept before each game had its own
static func _tap() -> void:   ## one knock of the mallet
	Main.it.hero.act("overhead", {"track": Strokes.TRACK.knock, "from": 0.36, "to": 0.98, "dur": 0.26, "hit": 0.42, "k": 60.0, "slow": 0.7})
const KEEP := 0.22          ## pressed a moment before the place is right: kept so long

static var on := false
static var is_open := false
static var k := "bench"
static var part := Sorts.WHOLE           ## how much of it: all, half its width, a quarter (sorts.gd)
static var belt: Array = BELT.duplicate()
static var slot := -1                    ## which of the six he has in hand: it is that one the wheel changes. -1: none of them
static var _parts := [0, 0, 0, 0, 0, 0]  ## and how much of each
static var turned: Variant = null        ## the way he has turned it with the wheel; null: it finds its own
static var wreck := false                ## F: he takes down what he looks at, as in the 2D game (Robin, 2026-12-29: "in the 2D version, while building there is F for destruction")
static var with: Array[Build.Piece] = [] ## and what would come down with it
static var freely := false                 ## X: it lies exactly where he looks, and nothing pulls at it (Snap.loosely)
static var ghost: Snap.Ghost             ## where it would stand
static var sight: Snap.Sight             ## what he looks at
static var state := "good"
static var why := ""

static var over := ""                    ## the tile on the board the pointer is on: 1 to 6 puts it in that place of the six (Robin, 2026-12-29)
static var fresh_in := {}                ## a place of the six just filled -> when, for the glass to show

static var _down := false                ## the button is held
static var _row: Build.Piece             ## the first piece laid since it was pressed
static var _again := 0.0
static var _still := 0.0                 ## how long the ghost has stood in one place
static var _spot := ""
static var _form := ""
static var _kept := -1.0
static var _deeds: Array = []            ## what he did last, for Z: {"laid": the numbers of what one press laid}, {"gone": [[its number, its row as a save has it]], "cut": what others had cut (Build.cut_by_others)}, {"pushed": .., "was": ..}, {"boards": [[number, what they were]]} or {"moved": the same as gone}, forty of them
static var _pen: Variant = null          ## where the brush was
static var _save_in := -1.0
static var _quiet := 0.0                 ## until then a press is nothing: he has just set something down
static var _wait := 0                    ## a dear look is not taken every frame
static var _clock := 0.0
static var _notched := -9.0              ## when the wheel last went a notch with Ctrl held
static var _shapes := 0.0

static func start(_into: Node = null) -> void:
	on = false
	is_open = false
	k = "bench"
	part = Sorts.WHOLE
	slot = -1
	_parts = [0, 0, 0, 0, 0, 0]
	Sorts.start()
	turned = null
	wreck = false
	with = []
	_eyed = null
	freely = false
	ghost = null
	sight = null
	state = "good"
	why = ""
	over = ""
	fresh_in = {}
	_down = false
	_row = null
	Rows.stop()
	_again = 0.0
	_kept = -1.0
	_deeds = []
	_pen = null
	_save_in = -1.0
	_shapes = 6.0
	_clock = 0.0
	_quiet = 0.0
	_notched = -9.0
	looks = []
	_looked = ""
	Snap.lift = 0.0
	Snap.level = null
	Points.auto()
	Looks.chosen = {}
	Decor.start()
	Moved.start()
	belt = BELT.duplicate()

static func is_belt(b: Variant) -> bool:
	return b is Array and b.size() == 6 and b.all(func(q: Variant) -> bool: return q is String and (Build.KIND.has(q) or is_brush(q)))

## The six of this game. One from before 2026-12-29 has the six he had for all his games.
static func _own_belt() -> void:
	var b: Variant = Play.S.get("belt")
	if not is_belt(b) and Play.keep and not Grounds.on() and FileAccess.file_exists(BELT_FILE): b = JSON.parse_string(FileAccess.get_file_as_string(BELT_FILE))
	belt = b.duplicate() if is_belt(b) else BELT.duplicate()
	for i in 6: belt[i] = Decor.tile_of(belt[i])      # a rug has shared its place with the bearskin since 2026-12-31
	for i in 6: if Decor.has(belt[i]) and belt.find(belt[i]) < i: belt[i] = BELT.filter(func(q: String) -> bool: return not q in belt)[0]

# ---------------------------------------------------------------- what he can build

static func is_brush(q: String) -> bool:
	return Paint.BRUSH is Dictionary and Paint.BRUSH.has(q)

## What a piece is called; of the one in his hand, how much higher or lower he has set it, and by which of its points he holds it.
static func label(q: String) -> String:
	if is_brush(q): return Paint.BRUSH[q].n
	var n: String = Decor.TILES[q].n if Decor.has(q) else Build.KIND[q].n
	if q != k or not on or ghost == null or is_open and Decor.has(q): return n
	if Decor.has(q): n = Decor.name_of(ghost.k, ghost.v)
	elif not is_open and looks and Decor.tile_of(looks[1][looks[0]][0]) == q:      # as the look he has there: a battlement, an arrow slit
		var e: Array = looks[1][looks[0]]
		n = Looks.name_of(e[0], e[1], e[2])
	if not is_open and part: n += ", " + said()
	if Moved.along: n += ", and what is on it"
	if Decor.has(q) and ghost.mode != Decor.FLOOR and not ghost.loose: return n
	if Snap.level != null and Snap.levels(Build.KIND[q]): n += ", %.1f m up" % maxf(0.0, ghost.y - Snap.heights(ghost).x + 0.05)
	elif absf(Snap.lift) > 0.01: n += ", %.1f m %s" % [absf(Snap.lift), "up" if Snap.lift > 0.0 else "down"]
	if Points.pick >= 0: n += ", by its " + Points.word(Snap.of_size(q), Points.pick, ghost.a, Main.it.view.yaw if Main.it else 0.0)
	return n

## Which piece the thing in his hand is where he looks, and which of its looks: [kind, look].
static func form(q: String) -> Array:
	if q == Skirts.TILE: return Skirts.FORMS[Skirts.number(ghost.k, ghost.v) if q == k and on and not is_open and ghost != null and Skirts.knows(ghost.k) else Looks.chosen.get(q, [0])[0]]
	if not Decor.has(q): return [q, -1]
	return [ghost.k, ghost.v] if q == k and on and not is_open and ghost != null and Decor.tile_of(ghost.k) == q else Decor.first(q)

## What is said of the size of the piece in his hand, "" where its name says it.
static func said() -> String:
	var S := Sorts.sizes(k, part, look())
	return S[0][S[1]][0]

## Which look of the piece in his hand he has chosen; -1: none.
static func look() -> int: return Looks.chosen[k][0] if Looks.chosen.has(k) else -1

static func tile() -> String: return Sorts.tile_of(k, look())

## How much of the piece in that place of his six.
static func size_of(i: int) -> int: return _parts[i]

static func price(q: String, stood := 0, v := -1, much := -1) -> Dictionary:      # v: which of its looks, of a piece that stands, and much: how much of it (Sorts.part_of); -1: as he has it in hand
	if v < 0 and q == k and Moved.on(): return {}      # it is his already
	if much < 0: much = part if v < 0 and q == k else Sorts.WHOLE
	if v < 0:
		var f := form(q)
		q = f[0]
		v = f[1]
	if q == "copperLamp" and Play.pieces(q).size() <= stood: return {}      # the one that was given him
	return {} if is_brush(q) or Grounds.gratis() else Faces.cost(maxi(v, 0)) if q == "hung" else Skirts.cost(q, v) if Skirts.knows(q) else Sorts.price(Build.KIND[q].c, much)

## What a piece that stands is worth: all it cost. stood: how many of it stand (the copper lamp that was given him).
static func worth(p: Build.Piece, stood := 0) -> Dictionary: return price(p.k, stood, p.v, Sorts.part_of(p.base if p.base != null else p.K0.cut))

static func may(q: String) -> bool:
	if not Build.KIND.has(q) and not is_brush(q): return false
	if Play.S.is_empty() or Grounds.gratis(): return true
	return Decor.may_tile(q) if Decor.has(q) else Decor.may(q)

## The six as they are shown and picked: where one of his own waits for the blót or for a thing, what he may build already stands in its place.
static func six() -> Array:
	var out := belt.duplicate()
	var more: Array = GROUPS.reduce(func(a: Array, g: Array) -> Array: return a + g[1].map(func(t: String) -> String: return Sorts.last(t)), Camp.KIT + ["claim"]).filter(func(q: String) -> bool: return may(q) and q not in belt)
	for i in 6:
		if may(out[i]) or more.is_empty(): continue
		out[i] = more[0]
		more = more.filter(func(q: String) -> bool: return q != out[i])
	return out

## A piece put in one of the six places; one that was in another of them changes places with what was here.
static func put_in(i: int, q: String) -> void:
	if not may(q): return
	var s := six()
	var j := s.find(q)
	if j >= 0:
		s[j] = s[i]
		_parts[j] = _parts[i]
	s[i] = q
	_parts[i] = part if q == k else 0
	belt = s
	slot = s.find(k)
	Play.S.belt = belt.duplicate()
	fresh_in[i] = Time.get_ticks_msec()
	_save_in = 2.5
	if UI.it: UI.it.panels.build.again()

## The piece in his hand from now on. The six stay as he has set them.
## Whether a piece that stands is of the kind he has in hand: the beam over a gable is one to him, whichever way the roof leans.
static func _in_hand(q: String) -> bool: return q == k or q == "rakeL" and k == "rake" or Decor.tile_of(q) == k

## i: which of his six he took it from, if he took it there: it comes in the size he had it in.
static func choose(q: String, i := -1) -> void:
	Moved.put_back()
	if not may(q): return
	wreck = false
	if q != k: _anew()
	_eyed = null
	Build.show_gone(null)
	k = q
	slot = i if i >= 0 else six().find(q)
	part = _parts[i] if i >= 0 else Sorts.WHOLE
	if slot >= 0: _parts[slot] = part
	looks = []
	_looked = ""
	Sorts.took(k, look())
	_down = false
	_row_ends()
	_kept = -1.0
	UI.dirty()

## The piece finds its own place again: not turned, not raised, held by no point of his choosing.
static func _anew() -> void:
	turned = null
	out = 0
	Snap.lift = 0.0
	Snap.level = null
	Points.auto()
	ghost = null

# ---------------------------------------------------------------- begun and ended

static func open(yes: bool, kind := "") -> void:
	var hands: Variant = Main.it.hands if Main.it else null
	if not yes: Moved.put_back()
	if yes and not on:
		_own_belt()
		slot = six().find(k)
	if yes and kind != "" and may(kind) or yes and not may(k): choose(kind if kind != "" and may(kind) else "bench")
	if on == yes: return
	on = yes
	wreck = false
	is_open = false
	_down = false
	_row_ends()
	_kept = -1.0
	ghost = null
	sight = null
	freely = false
	if hands:
		hands.build = yes
		hands.lmb = false
		hands.rmb = false
	if yes:
		if not may(k): choose("bench")
		Play.work("mallet")
		if kind == "" and Camp.first_look(): open_board()      # all that is new to him, at once
	else:
		Play.work(null)
		Looks.chosen = {}
		Decor.start()
		Build.show_gone(null)
		Build.show_ghost(null)
		Paint.show_brush(null)
		UiPoints.show_marks({})
		if _save_in >= 0.0:
			_save_in = -1.0
			_keep()
	UI.dirty()

## What stands is kept: in his game, or in the building ground's own file.
static func _keep() -> void:
	if Grounds.on(): Grounds.over()
	else: Play.save()

## What the keys do for the piece in his hand just here, and no others: [[the key, what it does, whether it is on]]. The quiet row at the glass's low edge (ui/pieces.gd).
static func keys() -> Array:
	if not on or is_open or wreck or not may(k): return []
	if is_brush(k): return [["Wheel", "ground", false], ["Ctrl", "width", false]]
	if ghost == null: return hints
	var decor := Decor.has(k)
	var turns := ghost.loose or not Skirts.knows(k) and (not decor or Decor.turns_round(ghost))
	var many: bool = ghost.kinds.size() > 1 if decor else looks.size() > 0 and looks[1].size() > 1
	var o := []
	if many or turns: o.append(["Wheel", "kind" if many else "turn", false])
	var deep := Dress.can(k) and not ghost.loose
	if deep: o.append(["Shift", "depth", out != 0])
	if _sizes() > 1: o.append(["Ctrl+Shift" if Dress.can(k) else "Shift", "size", false])
	if ghost.loose or not Skirts.knows(k) and (not decor or ghost.mode == Decor.FLOOR): o.append(["Ctrl", "height", false])
	if many and turns: o.append(["Alt", "turn", false])
	if not ghost.loose and Eaves.knows(Build.KIND[k]) and sight != null and sight.p != null and to_boards(sight.p): o.append(["Ctrl+Shift", "gable boards", false])
	if Snap.frees(k): o.append(["X", "free", freely])
	return o

static var hints: Array = []       ## the same as it was drawn last

## The keys stand beside the belt until he has built something, and until he has once raised a piece, once turned to another point of it and once taken up what stood.
static func shows_keys() -> bool: return Build.parts.size() < 16 or Moved.on() or not ["raises", "points", "takes"].all(func(q: String) -> bool: return Play.S.get("seen", {}).has(q))

static func board_open() -> bool:
	return is_open

static func open_board() -> void:
	Moved.put_back()
	is_open = true
	_down = false
	_row_ends()
	_eyed = null
	Build.show_gone(null)
	Build.show_ghost(null)
	Paint.show_brush(null)
	UiPoints.show_marks({})
	Snd.say("page", 0.3)
	UI.dirty()

static func close_board() -> void:
	is_open = false
	over = ""
	UI.dirty()

# ---------------------------------------------------------------- the mouse and the keys

## True if it was for the building.
static func input(e: InputEvent) -> bool:
	if not on: return false
	if e is InputEventMouseButton: return _mouse(e)
	if e is InputEventKey and e.pressed and not e.echo: return _key(e.physical_keycode, e.shift_pressed)
	return false

static func _mouse(e: InputEventMouseButton) -> bool:
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			_down = e.pressed and not wreck
			if not e.pressed and _row != null: out = 0      # a row is laid as far out as its first; the next wall stands on its line again
			if wreck:
				if e.pressed: _tear()
			elif e.pressed: _press()
			else: _row_ends()
		MOUSE_BUTTON_MIDDLE:
			if e.pressed: take_away()
		MOUSE_BUTTON_RIGHT:
			if e.pressed: open_board()
		MOUSE_BUTTON_WHEEL_UP:
			if e.pressed: _wheel(-1.0, e.ctrl_pressed, e.alt_pressed, e.shift_pressed)
		MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed: _wheel(1.0, e.ctrl_pressed, e.alt_pressed, e.shift_pressed)
		_: return false
	return true

## The button is let go, or the row can go no farther.
static func _row_ends() -> void:
	_row = null
	_wait = 1
	Rows.stop()
	UiArrows.show_all([], 0.0)

static func _press() -> void:
	_row_ends()
	_pen = null
	_again = 0.0
	if is_brush(k) and state == "bad": _told(why)
	if is_brush(k) or _clock < _quiet: return
	_again = 0.26
	lay()

static func _key(c: int, back := false) -> bool:
	match c:
		KEY_B: open(false)
		KEY_F: _to_wreck(not wreck)
		KEY_ESCAPE:
			if is_open: close_board()
			elif wreck: _to_wreck(false)
			elif Moved.on(): take_up()
			else: open(false)
		KEY_TAB:
			if is_open: close_board()
			else: open_board()
		KEY_X: _to_free()
		KEY_DELETE: take_away()
		KEY_Q: _next_point(-1 if back else 1)
		KEY_V: same()
		KEY_G: take_up()
		KEY_Z: undo()
		KEY_R:
			_anew()
			if Moved.on(): return true
			Looks.chosen.erase(k)
			Decor.forget(k)
			UI.dirty()
		KEY_J:
			if not wreck: lay()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			if is_open and over != "":
				Snd.say("lay", 0.3, 1.25)
				put_in(c - KEY_1, over if Decor.has(over) else Sorts.last(over))
				return true
			choose(six()[c - KEY_1], c - KEY_1)
			if is_open: close_board()
		_: return false
	return true

## X: the piece lies exactly where he looks, or finds its place beside what stands again. It keeps its turn, and its form.
static func _to_free() -> void:
	if wreck or is_open or is_brush(k): return
	if not Snap.frees(k):
		Snd.say("block", 0.2)
		return
	freely = not freely
	Snd.say("tap", 0.4, 1.3 if freely else 0.95)
	Points.auto()
	Snap.lift = 0.0
	Snap.level = null
	out = 0
	turned = null
	if freely and ghost != null:
		if not Decor.has(k): turned = ghost.a
		else:
			if Decor.turns_round(ghost): turned = ghost.a
			Decor.latest[k] = [ghost.k, maxi(ghost.v, 0)]
	_wait = 1
	UI.dirty()

# ---- taking down ----

static func _to_wreck(yes: bool) -> void:
	Moved.put_back()
	if is_open: close_board()
	wreck = yes
	_down = false
	_row_ends()
	_kept = -1.0
	_eyed = null
	ghost = null
	Build.show_ghost(null)
	Build.show_gone(null)
	Paint.show_brush(null)
	UiPoints.show_marks({})
	Snd.say("tap", 0.5, 0.8 if yes else 1.1)
	UI.dirty()

## Pressed: what he looks at comes down, with a blow of the mallet.
static func _tear() -> void:
	if sight == null or sight.p == null:
		Snd.say("swish", 0.25, 0.9)
		_tap()
		return
	var n := Build.parts.size()
	take_away()
	if Build.parts.size() < n: _tap()

static var _eyed: Build.Piece          ## what he looked at last with the mallet turned round,
static var _stood := -1                ## and what stood then

## The piece he looks at reddens, and more faintly what would fall with it.
static func _wrecking() -> void:
	ghost = null
	var p := sight.p
	if p == _eyed and _stood == Build.version: return
	_eyed = p
	_stood = Build.version
	with = Build.hung_on(p) if p != null else ([] as Array[Build.Piece])
	Build.show_gone(p, with)
	UI.dirty()

## All that comes back into his bag when it is taken down.
static func back() -> Dictionary:
	var o := {}
	if _eyed == null or Build.of(_eyed) == null: return o
	for p: Build.Piece in [_eyed] + with:
		var c := worth(p, 1)
		for q: String in c: o[q] = o.get(q, 0) + int(c[q])
	return o

## In words: "Plank wall, and 3 more with it".
static func goes() -> String:
	if _eyed == null or Build.of(_eyed) == null: return "Look at what is to go"
	return (Looks.name_of(_eyed.k, _eyed.v, _eyed.skin) if Looks.has(_eyed.k) else _eyed.K.n) + (", and %d more with it" % with.size() if with.size() else "")

const HIGH := 9.0          ## and freely laid so far over or under where he looks at the most
const NOTCH := 0.1         ## with Ctrl held a piece goes up or down so much for each notch of the wheel; twice as much when the notches come fast

## The wheel means the same with every piece (sorts.gd): alone, which of its sort it is, and a piece there is but one of it turns; Alt, how it is turned; Ctrl, higher or lower; Shift, how far a wall is pushed out or in
## (Robin, 2026-12-31: "What happens with the whole shift+scroll to create depth? That dissapperad, it was a good feature"), and the size of what cannot be pushed; Ctrl and Shift, a wall's size.
## With a brush: alone or with Shift, which ground; Ctrl, how wide it paints.
static func _wheel(s: float, ctrl := false, alt := false, shift := false) -> void:
	if wreck or is_open: return
	if is_brush(k):
		if ctrl:
			Paint.wider(-s)
			UI.dirty()
			return
		var L := Sorts.of(tile())
		_becomes(L[posmod(L.find(k) + int(s), L.size())], 0)
		return
	if ghost == null: return
	var deep := Dress.can(k)
	if ctrl and shift:
		if deep: _size(int(-s))
		else: _push(int(-s))
	elif ctrl: _raise(-s)
	elif shift and not alt:
		if deep: _push(int(-s))
		elif _sizes() > 1 or not _push(int(-s)): _size(int(-s))
	elif alt or not _next(int(s)): _turn(s, shift)

## In how many sizes there is what he has in hand.
static func _sizes() -> int: return 1 if Moved.on() or Decor.has(k) else Sorts.sizes(k, part, look())[0].size()

## The wheel with the pointer on a tile of the board: which of its sort the tile stands for.
static func turn_tile(by: int) -> void:
	if over == "" or not Sorts.turn(over, by): return
	Snd.say("swish", 0.12, 1.8)
	UI.it.panels.build.again()

static func _swish() -> void:
	_wait = 1
	Snd.say("swish", 0.12, 1.8)
	UI.dirty()

const TURNS := {"beside": PI / 4.0, "open": PI / 8.0, "free": PI / 36.0, "fine": PI / 180.0}      ## a notch turns it so far: beside what stands, in the open, laid freely, and freely with Shift held as well

static func _turn(s: float, fine := false) -> void:
	if not ghost.loose and (Decor.has(k) and not Decor.turns_round(ghost) or Skirts.knows(k) and Points.pick < 0): return      # how it hangs is not his to turn
	turned = ghost.a + s * (TURNS.fine if ghost.loose and fine else TURNS.free if ghost.loose else TURNS.beside if ghost.held and Points.pick < 0 and not Decor.has(k) else TURNS.open)
	_swish()

## The next of its sort. False: there is but one.
static func _next(by: int) -> bool:
	if Decor.has(k):      # what there is of it for that place
		if not Decor.turn(k, ghost, by): return false
		_swish()
		return true
	var L := Sorts.all(k, part, look(), ghost, by_hand())
	if L.size() < 2: return false
	var i := _which(L)
	var e: Array = L[posmod(i + by, L.size())]
	_becomes(e[0], e[1], e[2], e[3])
	return true

## Which of those (Sorts.all) he has in hand.
static func _which(L: Array) -> int:
	var i := 0
	for j in L.size():
		var e: Array = L[j]
		if _in_hand(e[0]) and e[1] == part and (e[2] < 0 or e[2] == Looks._first(ghost.k, ghost.v) and (e[3] == ghost.inward or not Looks._two(k, e[2]))): i = j
	return i

## Shift and the wheel, or with a wall Ctrl and Shift: the same a size larger or smaller.
static func _size(by: int) -> void:
	var e := [] if Moved.on() or Decor.has(k) else Sorts.sized(k, part, look(), by)
	if e.is_empty(): Snd.say("tap", 0.14, 1.4)
	else: _becomes(e[0], e[1], e[2])

## The piece in his hand is another of its sort from now on, and so is the place among his six he took it from.
static func _becomes(q: String, much: int, v := -1, inward := 0) -> void:
	var other: bool = q != k or much != part
	if other and Points.pick >= 0: Points.auto()
	k = q
	part = much
	if v >= 0: Looks.chosen[k] = [v, inward]
	if not is_brush(k) and not Dress.can(k): out = 0
	Sorts.took(k, look())
	if slot >= 0:
		belt = six()
		belt[slot] = k
		_parts[slot] = part
		Play.S.belt = belt.duplicate()
	_kept = -1.0
	_swish()

## Whether he has turned it himself where nothing holds it, or holds it by a point of his choosing: then it has no better face of its own accord (Looks.put).
static func by_hand() -> bool: return Points.pick >= 0 or freely or ghost != null and not ghost.held and turned != null

static var looks: Array = []        ## what the wheel goes through where he looks (Sorts.row): [which of them he has, all of them]; for the row over the bar
static var _looked := ""

static func _see_looks(him: Vector3, spot: String) -> void:
	var to := "%s %s %d %d %d %d %d %d %s" % [k, spot, part, ghost.v, ghost.inward, ghost.out, int(by_hand()), Build.version, (him - ghost.at()).dot(Vector3(sin(ghost.a), 0, cos(ghost.a))) >= 0.0]
	if to == _looked: return
	_looked = to
	var all := Sorts.all(k, part, look(), ghost, by_hand())
	var L := [_which(all), Looks.row(all, ghost, him)]
	if L != looks: UI.dirty()
	looks = L

static var out := 0          ## how far the wall in his hand is pushed, away from him (dress.gd)

## Shift and the wheel: a wall is pushed away from him or drawn toward him, a foot at a time (Robin, 2026-12-30, of a wall pushed out or in: "Yeah 1,6 and the best of 2 sounds good"): the one in his hand, or with
## anything else in it (which has sizes: Ctrl and Shift then) the one he looks at. False: there is none.
static func _push(by: int) -> bool:
	if Dress.can(k):
		if ghost.loose:      # it stands where he looks, and on no line it could be pushed from
			Snd.say("tap", 0.14, 1.4)
			UI.note(Why.say("free"))
			return true
		var was := out
		out = clampi(out + by, -Dress.MOST, Dress.MOST)
		_wait = 1
		Snd.say("swish" if out != was else "tap", 0.14, 1.4 + 0.1 * absi(out))
		return true
	var p: Build.Piece = sight.p if sight != null else null
	if p != null and to_boards(p): return _boards(p)
	if p == null or not Dress.can(p.k): return false
	var was := p.out
	var end := Why.say("no_farther")
	var no := Build.push(p.d, by * _away(p.X))
	if no != "":
		Snd.say("block", 0.2)
		if p.out == was and no != end: _told(no)
		return true
	_note({"pushed": p.id, "was": was})
	Play.S.seen.pushes = 1
	knock(p.k, 0.7)
	_puff(p, "dust", 2)
	ghost = null
	_dirty()
	return true

## The end of a roof that leans out past its gable: pushed as a wall is (Ctrl and Shift with a roof in hand) gives all of that gable carved boards and horns, or plain boards (which it has by itself: Eaves.carved).
static func to_boards(p: Build.Piece) -> bool: return p.K.fam in ["R", "r"] and p.eaves & (Eaves.LEFT | Eaves.RIGHT) != 0 and p.slot < 0

static func _boards(p: Build.Piece) -> bool:
	var L := Eaves.gable_of(p)
	var was := L.map(func(q: Build.Piece) -> Array: return [q.id, q.boards])
	Build.board(L, 1 if p.eaves & Eaves.PLAIN else -1)
	_note({"boards": was})
	Play.S.seen.pushes = 1
	knock(p.k, 0.7)
	_puff(p, "dust", 2)
	_dirty()
	return true

## Which way of a wall's own is away from him.
static func _away(X: Transform3D) -> int: return 1 if (X.affine_inverse() * Main.it.hero.p).z < 0.0 else -1

## Ctrl and the wheel: any piece higher or lower than it would lie of itself (Robin, 2026-12-28 and 29: "raised and lowered with holding in ctrl and scrolling, so that you can decide the
## height, within reason"; "Maybe ctrl+scrolling can help"). A floor remembers the height itself, so that a whole floor comes out level; anything else how much, until it is laid.
static func _raise(s: float) -> void:
	if not ghost.loose and (Decor.has(k) and ghost.mode != Decor.FLOOR or Skirts.knows(k) and Points.pick < 0): return      # what hangs has its height from where he looks
	var by := s * NOTCH * (2.0 if _clock - _notched < 0.045 else 0.5 if ghost.loose else 1.0)
	_notched = _clock
	Play.S.seen.raises = 1
	if ghost.loose: Snap.lift = snappedf(clampf(Snap.lift + by, -HIGH, HIGH), 0.01)
	elif Snap.levels(Build.KIND[k]):
		var h := Snap.heights(ghost)
		Snap.level = clampf(clampf(Snap.level if Snap.level != null else ghost.y, h.x, h.y) + by, h.x, h.y)
	else: Snap.lift = snappedf(clampf(Snap.lift + by, -1.4, Build.WALL), 0.01)
	UI.dirty()
	Snd.say("swish", 0.12, 1.5 + s * 0.2)
	_wait = 1

## Q: he takes hold of the piece by its next point, and that point goes to the points of what stands (points.gd). The first press leaves it where it is.
static func _next_point(by: int) -> void:
	if is_brush(k) or ghost == null or Decor.has(k): return
	if freely: _to_free()      # held by a point it goes to what stands
	Play.S.seen.points = 1
	if Points.pick < 0:
		turned = ghost.a
		Points.begin(ghost, Snap._last[1], Snap._last[2])
	else: Points.next(Snap.of_size(k), by)
	_wait = 1
	Snd.say("tap", 0.35, 1.15)
	UI.dirty()

# ---------------------------------------------------------------- each frame

static func aim(dt: float) -> void:
	if not on: return
	_clock += dt
	if _save_in >= 0.0:
		_save_in -= dt
		if _save_in < 0.0: _keep()
	var h: Variant = Main.it.hero
	var cam: Camera3D = Main.it.cam
	_again -= dt
	# he turns to the work
	if h.speed < 0.3 and not h.swim and h.one.is_empty(): h.yaw += angle_difference(h.yaw, Main.it.view.yaw) * (1.0 - exp(-7.0 * dt))
	var o := cam.global_position
	var d := -cam.global_basis.z
	sight = Build.look(o, d, h.p, 11.0 if wreck else 8.0, wreck or freely)
	if wreck:
		UiPoints.show_marks({}, 3 if sight.p != null else 2)
		_wrecking()
		return
	if is_brush(k):
		UiPoints.show_marks({}, 1)
		_paint(h.p)
		return
	Paint.show_brush(null)
	Snap.part = part
	# the button held: the next one lies where the row goes on, and nowhere else
	var goes: Snap.Ghost = Rows.aim(dt, k, part, look(), o, d, h.p) if _down and _row != null and not Moved.on() else null
	# among hundreds of pieces a look may take some milliseconds: then only every other frame has one, unless he has just turned it
	_wait = 0 if ghost == null or _wait > 0 or _shapes < 1.5 else 1
	if goes != null: ghost = goes
	elif _wait == 0:
		var t := Time.get_ticks_usec()
		ghost = Build.aim(k, sight, o, d, h.p, turned, freely, ghost, _row if _down and _row != null and _in_hand(_row.k) else null)
		if ghost.loose and turned == null and not (sight.p != null and sight.p.K.fam in ["W", "G"] and (Faces.knows(ghost.k) or ghost.k in Build.HUNG)): turned = ghost.a      # it does not turn with him as he looks about
		if Moved.on(): Moved.dress(ghost)
		_shapes = lerpf(_shapes, (Time.get_ticks_usec() - t) / 1000.0, 0.2)
	ghost.out = out * _away(Transform3D(Basis(Vector3.UP, ghost.a), ghost.at())) if out and Dress.can(k) else 0
	_judge(Rows.ready)
	var spot := "%s %.1f %.1f %.1f %.1f" % [ghost.k, ghost.x, ghost.y, ghost.z, cos(ghost.a)]
	if Decor.has(k):      # another form has come to hand, or another place where others go
		var form_ := "%s %d %d %d" % [ghost.k, ghost.v, ghost.mode, ghost.kinds.size()]
		if form_ != _form: UI.dirty()
		_form = form_
	else: _see_looks(h.p, spot)
	_still = _still + dt if spot == _spot else 0.0
	_spot = spot
	var now := keys()
	if now != hints:
		hints = now
		UI.dirty()
	Build.show_ghost(ghost if goes != null or not _down or not Rows.shown() else null, state, sight)
	_marks()
	if _down or UiArrows.any(): UiArrows.show_all(Rows.arrows() if _down and not Moved.on() else [], dt)
	if _kept >= 0.0:
		_kept -= dt
		if state == "good": lay()
		elif _kept < 0.0: _will_not()
	if not _down or _row == null or Moved.on() or _again > 0.0: return
	if Rows.ways:
		if Rows.ready:
			if state == "bad": _will_not()
			else: lay()
			_again = Rows.EVERY
		elif Rows.dwells(): _told(why)
	# what has no line of its own goes on to the next place he looks at
	elif Rows.moved(d, h.p) and _still > 0.035 and ghost.held and state == "good" and ghost.e < 0.75 and _past(): lay()

## With the button held the next piece comes when his look has gone out over the edge of the last, toward it: from low down the place beyond a floor lies almost in line with the floor
## itself, and a press held a moment too long laid two.
static func _past() -> bool:
	if _row == null or sight.p == null or sight.p.id < _row.id or not _in_hand(sight.p.k): return true
	var way := Vector2(ghost.x - sight.p.x, ghost.z - sight.p.z)
	if way.length() < 0.3: return true
	return (Vector2(sight.x - sight.p.x, sight.z - sight.p.z)).dot(way.normalized()) > minf(0.86, way.length() * 0.43)

## The point he holds the piece by, lit on the ghost as it is drawn just now.
static func _marks() -> void:
	var g: Ghosts = Build.it.ghost if Build.it else null
	var m := Points.marks(Transform3D(Basis(Vector3.UP, g.a), g.at), Snap.of_size(k), Main.it.cam.global_position) if g and Points.pick >= 0 and not is_open and not (_down and Rows.shown()) else {}      # (a row by its arrows asks for no point)
	UiPoints.show_marks(m, 0 if is_open else 1)
	if g: g.light(m.get("at"))

## Whether it would stand, why not (why.gd), and whether he has what it costs. now: he has pressed.
static func _judge(now := false) -> void:
	why = ""
	Why.who = []
	var g := as_dict(ghost)
	if Grounds.gratis(): why = Shipyard.refuse(g) if k in Shipyard.YARDS else ""
	else:
		var no: Variant = Ch1.theirs(g.x, g.z)
		if no == "": no = Ch1.refuse(g)
		why = no if no else ""
	if why == "" and ghost.h <= 0.0:
		if ghost.block != null: why = Why.way(ghost.block)
		elif ghost.loose: why = Why.say("same" if ghost.taken else "holds")
		elif Decor.has(k): why = Decor.why(ghost, k)
		elif Skirts.knows(k): why = Skirts.why(ghost)
		else: why = Why.of(ghost, now)
	if why == "" and not ghost.loose and Build.KIND[k].thing != "" and Eaves.through(Build.KIND[k], Transform3D(Basis(Vector3.UP, ghost.a), ghost.at())):
		var lean := Why.roof(ghost.at(), Build.near(ghost.x, ghost.z, 3.6).filter(func(q: Build.Piece) -> bool: return q.past != Vector4.ZERO))
		why = Why.way(lean) if lean != null else Why.say("way", "roof")
	if why == "" and ghost.out:
		var p := Build.make(ghost.k, ghost.x, ghost.y, ghost.z, ghost.a, ghost.cut)
		p.out = ghost.out
		why = Dress.why(p, Build.near(p.x, p.z, 3.6))
	if why == "": why = Flues.hinders(ghost, now or _kept >= 0.0)
	if why == "" and _drowned(): why = Why.say("way", "ice") if Ice.at(ghost.x, ghost.z) > 0.0 else Why.say("water")
	state = "bad" if why else "good" if Moved.on() or Play.can(price(k)) else "dear"

## Things stand on the dry, or in no more than a hand of water; posts and planks may go down in it, but not when the ice lies over it.
static func _drowned() -> bool:
	var level = Land.fresh(ghost.x, ghost.z)
	if ghost.y > (level if level != null else 0.0) - 0.25: return false
	return Build.KIND[ghost.k].thing != "" or Ice.at(ghost.x, ghost.z) > 0.0

static func as_dict(g: Snap.Ghost) -> Dictionary:
	var o := {"k": g.k, "x": g.x, "y": g.y, "z": g.z, "a": g.a, "h": g.h, "held": g.held}
	return o

## Pressed, and the place did not come right in time: the ghost shakes its head, he is told why, and what is in the way is lit a little more. said: what he is told if it is not the place itself that is wrong.
static func _will_not(said := "") -> void:
	_kept = -1.0
	_down = false
	if said == "": _judge(true)
	else: why = said
	Build.refuse()
	_told(why)
	Snd.say("block", 0.22, 1.2)

## What he does cannot be done: the line, and the light round what is in the way of it.
static func _told(x: String) -> void:
	UI.note(x)
	Build.show_way(Why.who)

# ---------------------------------------------------------------- laying and taking away

static func lay() -> void:
	if ghost == null or not Moved.on() and not may(k): return
	if state == "bad":
		if ghost.h > 0.0 or ghost.taken or ghost.block != null: _will_not()   # no waiting for what no turn of his head will mend
		elif _kept < 0.0: _kept = KEEP
		return
	_kept = -1.0
	if Moved.on():
		_set_down()
		return
	var c := price(k)
	if not Play.can(c):
		Build.refuse()
		Snd.say("block", 0.25)
		_told(Why.short(c))
		_down = false
		return
	var g := ghost
	var p := Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, g.v, g.out, g.loose)
	if p == null: return
	Play.pay(c)
	knock(p.k, 1.3)
	_puff(p, "dust", 3)
	if p.K.stuff == "wood": _puff(p, "chip", 2)
	_again = 0.16
	_still = 0.0
	if _row != null and _down and _deeds.size() and _deeds[-1].has("laid") and _deeds[-1].laid[-1] == Rows.newest.id: _deeds[-1].laid.append(p.id)      # one press, one deed: Z takes back the whole row
	else: _note({"laid": [p.id]})
	var cam: Camera3D = Main.it.cam
	if _row != null: Rows.laid(p)
	elif _down: Rows.begin(p, k, part, look(), cam.global_position, -cam.global_basis.z, Main.it.hero.p)
	if _row == null: _row = p
	_tap()
	if not g.loose: Snap.lift = 0.0      # the next one finds its own height beside this one
	if turned != null and g.held and Points.pick < 0 and Askew.bends(p): turned = null      # it began or goes on with a round: the next goes on by itself as this one bent
	if Grounds.gratis():
		ghost = null
		_dirty()
		return
	Play.did("built:" + p.k)
	if not may(k): choose("bench")      # there is only one of these, and it stands: it does not stay in his hand
	ghost = null
	_dirty()

## G: what he looks at comes to hand as it stands, and G once more puts it back where it was (moved.gd).
static func take_up() -> void:
	_down = false
	_kept = -1.0
	if Moved.on():
		Moved.put_back()
		Snd.say("lay", 0.5, 0.9)
		UI.dirty()
		return
	if is_open: return
	if wreck: _to_wreck(false)
	var p := _under_cross()
	if p == null:
		Snd.say("swish", 0.25, 0.9)
		return
	var no := Moved.why_not(p)
	if no != "":
		Snd.say("block", 0.22)
		_told(no)
		return
	Play.S.seen.takes = 1
	Moved.take_up(p)
	Snd.say("take", 0.6, 0.9)
	_puff(p, "dust", 3)
	UI.dirty()

static func _set_down() -> void:
	var g := ghost
	var no := Moved.set_down(g)
	if no != "":
		_will_not(no)
		return
	var p := Build.of({"id": _deeds[-1].moved[0][0]})
	knock(p.k, 1.0)
	_puff(p, "dust", 4)
	_tap()
	_down = false
	_quiet = _clock + 0.35      # a second click would lay what he had in hand before
	_dirty()

## Saved a little after the last piece, not at every knock.
static func _dirty() -> void:
	_save_in = 2.5
	UI.dirty()

## The piece he looks at taken away, and all it cost given back. noted: Z brings it back. mute: one of a whole row, whose first has been heard.
static func take_away(p: Build.Piece = null, noted := true, mute := false) -> void:
	if Moved.on():
		take_up()
		return
	if p == null: p = _under_cross()
	if p == null or Build.of(p) == null: return
	if Play.his(p.d):
		Snd.say("block", 0.25)
		UI.note(Why.theirs("their_roof", "Arnor"))
		return
	if p.k in Shipyard.YARDS and Fleet.at_yard(p):
		Snd.say("block", 0.25)
		UI.note(Why.say("way", "ship"))
		return
	if p.k == "altarO" and (Play.S.c1.has("own") or Runes.riting()) or p.k == "butch" and _beast_on(p):
		Snd.say("block", 0.25)
		UI.note(Why.say("way", "beast"))
		return
	var c := worth(p, 1)
	for q in c:
		if not Play.room(q): return
	_empty(p)
	var stood := Build.parts.duplicate()
	var cut := Build.cut_by_others() if noted else {}
	Build.take(p)
	if noted: _note({"gone": stood.filter(func(q: Build.Piece) -> bool: return Build.of(q) == null).map(func(q: Build.Piece) -> Array: return [q.id, Build.row(q)]), "cut": cut})
	for q in c: Play.give(q, c[q])
	if mute: pass
	elif p.K.stuff in ["stone", "straw"]: knock(p.k, 1.0, true)
	else: Snd.say("unlay", 1.0, 0.94 + randf() * 0.12)
	_puff(p, "stone" if p.K.stuff == "stone" else "chip", 5)
	_puff(p, "dust", 3)
	ghost = null
	_dirty()

static func _beast_on(p: Build.Piece) -> bool:
	return Fight._table and Vector2(Fight._table.x - p.x, Fight._table.z - p.z).length() < 0.3

## A thing goes, taken away or fallen: what lay in it, on it or over it is still his.
static func _empty(p: Build.Piece) -> void:
	match p.k:
		"chest":
			var id := Play.chest_id(p.d)
			for s in Play.S.chest.get(id, []):
				if s: Lying.add(s.it, int(s.n), p.at)
			Play.S.chest.erase(id)
		"pegs": Decor.let_go(p)
		"hearth", "hearthB", "fireC", "fireS":
			Cooking.empty(Build.fire_id(p))
		"butch":
			if _beast_on(p):
				Beasts.set_down(Fight._table.b, p.at.x, p.at.z)
				Fight._table = {}
		"altarO":
			Runes.let_go()
			Offered.clear(p.at)

static func _note(d: Dictionary) -> void:
	_deeds.append(d)
	if _deeds.size() > 40: _deeds.pop_front()

## Z (or Ctrl and Z): what he did last is undone, laid or taken away, one after another. What came down with a piece he took comes back with it, and costs what he had back for it.
static func undo() -> void:
	if Moved.on():
		take_up()
		return
	while _deeds.size():
		var d: Dictionary = _deeds[-1]
		if d.has("moved"):
			_deeds.pop_back()
			if not Moved.undo(d): continue
			knock(d.moved[0][1][0], 0.8)
			ghost = null
			_dirty()
			return
		if d.has("laid"):
			_down = false
			var some := false
			while d.laid.size():      # the whole of a row, the last one first
				var last := {"id": d.laid[-1]}
				var p := Build.of(last)
				if p != null:
					take_away(p, false, some)
					if Build.of(last) != null: return      # it stands yet (his bag is full): it is still the last
					some = true
				d.laid.pop_back()
			_deeds.pop_back()
			if some: return
			continue
		if d.has("boards"):
			_deeds.pop_back()
			var some := false
			for q: Array in d.boards:
				var p := Build.of({"id": q[0]})
				if p == null or p.boards == q[1]: continue
				Build.board([p] as Array[Build.Piece], q[1])
				some = true
			if not some: continue
			knock("roof", 0.7)
			_dirty()
			return
		if d.has("pushed"):
			_deeds.pop_back()
			var p := Build.of({"id": d.pushed})
			if p == null or p.out == d.was: continue
			Build.push(p.d, d.was - p.out)
			knock(p.k, 0.7)
			ghost = null
			_dirty()
			return
		var c := {}
		for q: Array in d.gone:
			if Build.falling(q[0]): continue      # it has not come down yet: he has had nothing back for it
			if q[1].size() > 9: q[1][9] = ""      # nor does what hung on it, which he has, come back with it
			var r: Array = q[1]
			var had: Variant = r[10] if r.size() > 10 else r[6]
			var one := price(r[0], 0, int(r[7]), Sorts.part_of(Fit.read(had) if had is Array else null))
			for it_: String in one: c[it_] = c.get(it_, 0) + one[it_]
		if not Play.can(c):
			Snd.say("block", 0.25)
			UI.note(Why.short(c))
			return
		Play.pay(c)
		_deeds.pop_back()
		Build.put_back(d.gone)
		Build.as_it_was(d.cut)
		knock(d.gone[0][1][0], 1.0)
		ghost = null
		_dirty()
		return

## All of it gone at once (the building ground's board): one deed, and Z brings it all back.
static func wipe() -> void:
	Moved.put_back()
	if Build.parts.is_empty(): return
	_note({"gone": Build.parts.map(func(q: Build.Piece) -> Array: return [q.id, Build.row(q)]), "cut": Build.cut_by_others()})
	Build.clear()
	ghost = null
	UI.dirty()

## The piece that lies under the cross as it is drawn.
static func _under_cross() -> Build.Piece:
	if sight == null: return null
	if wreck: return sight.p
	var cam: Camera3D = Main.it.cam
	return Build.look(cam.global_position, -cam.global_basis.z, Main.it.hero.p, 11.0, true).p

## The same as that: the piece he looks at comes to hand.
static func same() -> void:
	Moved.put_back()
	var p := _under_cross()
	if p == null or not may(p.k): return
	choose("rake" if p.k == "rakeL" else Decor.tile_of(p.k))
	part = Sorts.part_of(p.base if p.base != null else p.K0.cut) if not Skirts.knows(p.k) else Sorts.WHOLE
	if slot >= 0: _parts[slot] = part
	Looks.like(p)
	Decor.take(p.k, p.v)
	out = p.out * _away(p.X)
	Snd.say("take", 0.5)

# ---------------------------------------------------------------- what it sounds like, what flies

static func knock(q: String, v: float, down := false) -> void:
	var r := 0.94 + randf() * 0.12
	match Build.KIND[q].stuff:
		"stone":
			Snd.say("stone", 0.75 * v, r)
			Snd.say("thud", 0.35 * v, 1.2 * r)
		"straw":
			Snd.say("cut", 0.6 * v, 0.8 * r)
			Snd.say("lay", 0.7 * v, r)
		_:
			Snd.say("chop", 0.45 * v, (0.95 if down else 1.25) * r)
			Snd.say("lay", 0.8 * v, 1.1 * r)

## Dust or chips from along its foot.
static func _puff(p: Build.Piece, kind: String, n: int) -> void:
	if p.K.thing != "":
		Bits.burst(kind, p.at + Vector3(0, 0.06, 0), n, 0.5)
		return
	var low := INF
	for q in p.K.s: low = minf(low, q.y)
	for q in p.K.s:
		if q.y <= low + 0.1: Bits.burst(kind, p.X * q + Vector3(0, 0.06, 0), n, 0.5)

## What nothing held has come down: it knocks where it strikes, breaks, and what it was made of comes to him.
static func fell(p: Build.Piece, v: float, first: bool, end: bool) -> void:
	if not end:
		if first: Snd.at("tumble", p.at, minf(1.3, 0.3 + v / 6.0))
		Bits.burst("dust", p.at, mini(10, int(v * 1.5)), 1.6)
		return
	Bits.burst("stone" if p.K.stuff == "stone" else "chip", p.at + Vector3(0, 0.15, 0), 14, 1.4)
	Bits.burst("dust", p.at + Vector3(0, 0.1, 0), 6, 1.4)
	if not Play.S.is_empty(): _empty(p)
	var i := 0
	var c := worth(p)
	for q: String in c:
		for n in int(c[q]):
			var from := p.at + Vector3(randf() - 0.5, 0.2, randf() - 0.5)
			if Bits.it: Bits.it.to_him(Bits.shape_of(q), from, func(): Play.give(q, 1), i * 0.05)
			elif not Play.S.is_empty(): Play.give(q, 1)
			i += 1
	_dirty()

# ---------------------------------------------------------------- the brush

static func _paint(_him: Vector3) -> void:
	Build.show_ghost(null)
	var s := sight
	var whose := "" if Grounds.gratis() else Ch1.theirs(s.x, s.z)
	var can: bool = not s.air and s.p == null and Land.height(s.x, s.z) > 0.12 and whose == ""
	state = "good" if can else "bad"
	why = "" if can else whose if whose and not s.air else Why.say("needs", "nearer") if s.air else Why.say("needs", "bare")
	Paint.show_brush(s, k, can)
	if not _down or not can:
		_pen = null
		return
	var at := Vector2(s.x, s.z)
	if Paint.stroke(_pen, at, k) and _again <= 0.0:
		_again = 0.24
		Snd.say("stone" if k == "gravel" else "cut", 0.35, 0.8 + randf() * 0.2)
		Bits.burst("stone" if k == "gravel" else "dust" if k == "earth" else "leaf", Vector3(s.x, Land.height(s.x, s.z) + 0.05, s.z), 3, Paint.size.r)
		_dirty()
	_pen = at
