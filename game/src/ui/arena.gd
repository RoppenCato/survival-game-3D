class_name UiArena
extends UiPanel
## The arena's board (Robin, 2026-12-28: "Update the arena so I can try combat with other humans to get a feel"): whom he meets, what he has and wears, how hard they are, all seen at once.
## Four leaves (since 2026-12-29, when chapter 2's arms came): whom he meets, the trolls (who come by night: src/arena.gd), the weapons, the clothes; everything lies there as a tile, in heaps by its kind.
## A press on a man brings one more of him, the right button takes one away. It comes up when the arena is chosen on the start screen, and on Esc in the ring; Enter begins, and fights again.

const FOE := Vector2(104, 128)
const ARM := Vector2(74, 74)
const W := 1180.0
const H := 812.0
const LEAVES := [["foes", "The others"], ["trolls", "Trolls"], ["arms", "Weapons"], ["wear", "Clothes"]]
## What lies there by its kind: [its name, the things, the row, how far in].
const HEAPS := [["Blades", ["woodSword", "ironSword", "plainSword", "waveSword", "jarlSword", "longSword", "shortSeax", "seax"], 0, 0.0], ["Clubs", ["cudgel", "ironMace", "morningStar", "maul"], 0, 700.0],
	["Axes", ["stoneAxe", "flintAxe", "copperAxe", "raidAxe", "beardedAxe", "daneAxe", "throwAxe"], 1, 0.0], ["Bows", ["bow", "elmBow", "hornBow", "crossbow"], 1, 700.0],
	["Spears", ["stoneSpear", "flintSpear", "raidSpear", "broadSpear", "longSpear", "javelin"], 2, 0.0], ["In the quiver", ["arrow", "flintArrow", "ironArrow", "bodkinArrow"], 2, 700.0],
	["In the other hand", ["torch", "shield", "paintShield", "ironShield", "hideShield"], 3, 0.0], ["Its paint", ["paint_whirl", "paint_spokes", "paint_halves", "paint_waves", "paint_cross", "paint_star", "paint_raven", "paint_knot", "paint_serpents", "paint_rays"], 4, 0.0]]
const CLOTHES := [["On his head", ["wolfHood", "woolHood", "reindeerHood", "ironCap", "nasalHelm", "spectacleHelm", "crestedHelm", "jarlHelm"], 0, 0.0],
	["On his body", ["tunic", "wolfTunic", "paddedCoat", "lamellarCoat", "mailShirt", "mailCoat", "jarlCoat", "reindeerCoat", "trollCoat"], 1, 0.0],
	["Legs", ["trousers", "boundLegs"], 2, 0.0], ["Feet", ["shoes", "highBoots", "furBoots"], 2, 184.0], ["Hands", ["bracers", "furGloves"], 2, 448.0], ["Cloaks", ["woolCloak", "wolfCloak", "bearCape", "jarlCloak"], 3, 0.0]]
const ROW := 110.0           ## from one row of heaps to the next
const SEES := Rect2(790, 74, 350, 600)      ## the window he stands in
const DYED := [["hood", "Hood"], ["tunic", "Coat"], ["trousers", "Legs"], ["cloak", "Cloak"]]
const THEY := [["", "Their own clothes"], ["raider", "Raiders"], ["reaver", "Reavers"], ["guard", "Guards"], ["housecarl", "Housecarls"], ["northman", "The north"], ["trollvin", "Troll hide"]]
const L := 40.0              ## from the board's edge
const SEEN := Vector2(96, 98)      ## his picture on the tile
const MOST := 8              ## in the ring at once
const HARDS := [["still", "They stand still"], ["mild", "Mild"], ["game", "As in the game"], ["fierce", "Fierce"]]
const WEARS := [["rags", "Rags"], ["leather", "Leather"], ["wolf", "Wolf-skin"], ["bear", "The bear cape"], ["padded", "Padded coat"], ["plates", "Hide plates"], ["mail", "Mail"], ["long", "Long mail"], ["jarl", "The jarl's"], ["north", "Furs"], ["troll", "Troll hide"]]

var _show: UiSlate
var _tiles: Array[Button] = []
var _chips: Array = []
var _sets: Array[Button] = []
var _fight: Button
var _heads: Array = []       ## [words, place]
var _words: Array = []       ## the same for the heaps of weapons
var leaf := "foes"
var _leaves: HFlowContainer
var _hues: Array[Button] = []
var man: UiFigure

func build() -> void:
	dim = 0.34
	_show = UiSlate.on(self, _paint)
	for q: Array in Arena.KINDS + Arena.TROLLS:
		var k: String = q[0]
		_tile(k, FOE, _paint_foe, _more.bind(k), _less.bind(k), "trolls" if q in Arena.TROLLS else "foes")
	for s: Array in Arena.SETS:
		var b := button(self, s[0], func() -> void:
			Arena.O.who = s[1].duplicate()
			refresh(), "Chip")
		b.toggle_mode = true
		b.set_meta("who", s[1])
		_sets.append(b)
	for q: Array in HEAPS: for k: String in q[1]: _tile(k, ARM, _paint_arm, _hold.bind(k), _hold.bind(k), "arms")
	for q: Array in CLOTHES: for k: String in q[1]: _tile(k, ARM, _paint_arm, _don.bind(k), _don.bind(k), "wear")
	for q: Array in [["they", THEY], ["hard", HARDS], ["turns", [[1, "One"], [2, "Two"], [3, "Three"]]], ["safe", [[false, "He can fall"], [true, "He cannot fall"]]], ["wear", WEARS]]:
		var row := chips(self, q[1], func() -> Variant: return Arena.O[q[0]], func(v: Variant) -> void:
			Arena.O[q[0]] = v
			if q[0] == "wear": _dressed())
		_chips.append(row)
	_leaves = chips(self, LEAVES, func() -> String: return leaf, turn_to)
	man = UiFigure.new()
	add_child(man)
	for i in DYED.size() * Garb.DYES.size():
		var b := button(self, "", _dye.bind(i), "Bare")
		b.size = Vector2(32, 30)
		b.name = "dye%d" % i
		b.draw.connect(_paint_dye.bind(b, i))
		_hues.append(b)
	_fight = button(self, "Fight", go_at_it)
	_fight.add_theme_font_size_override("font_size", 28)
	for q: Array in [["Round after round", _rounds], ["Settings", func() -> void: UI.open("menu")], ["Start screen", _to_start], ["Runes", func() -> void: UI.open("runes", "try")]]:
		var b := button(self, q[0], q[1])
		b.name = String(q[0]).to_pascal_case()

func _tile(k: String, s: Vector2, paint: Callable, press: Callable, other: Callable, of := "foes") -> void:
	var b := button(self, "", press, "Bare")
	b.size = s
	b.name = "tile_" + k
	b.set_meta("k", k)
	b.set_meta("leaf", of)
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
		for b in _tiles: if b.get_meta("leaf") in ["foes", "trolls"] and _faces.has(b.get_meta("k")): b.get_child(0).texture = _faces[b.get_meta("k")]
		return
	var stand := []
	var all := Arena.KINDS + Arena.TROLLS
	for i in all.size():
		var k: String = all[i][0]
		var two := UiFigure.window()
		var v: SubViewport = two[0]
		v.size = Vector2i(SEEN * UiPieces.cell(100.0) / 100.0)
		add_child(v)
		if i >= Arena.KINDS.size():      # a troll: only his figure, for some lie down by day and some hide
			var n_ := i - Arena.KINDS.size()
			var f := Trolls.dress(Fig.beast("troll_" + ("stokk" if k == "tussar" else k)))
			Main.it.add_child(f)
			f.position = Arena.at + Vector3(40.0, 0, n_ * 40.0 - 100.0)
			f.play_at("idle", 0.4, 0.0)
			for n in 3: f.tick(0.03)
			_only(f)
			var high: float = {"brute": 3.7, "crawler": 1.9, "jutul": 4.5, "thurs": 10.8, "old": 31.0, "tussar": 2.5}[k]
			var c := f.position + Vector3(0, high * {"crawler": 0.36, "old": 0.60}.get(k, 0.62), 0)
			two[1].far = high * 6.0
			two[1].look_at_from_position(c + Vector3(sin(0.5), 0.02, cos(0.5)) * high * {"crawler": 1.9, "old": 1.7, "jutul": 1.5}.get(k, 1.6), c)
			v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			stand.append([k, f, v])
			continue
		var b := Arena.put(k, Arena.at.x - 48.0 + (i % 5) * 4.0, Arena.at.z - 7.0 + (i / 5) * 8.0, i)
		b.dummy = true
		b.st = "rest"
		b.t = 9.0
		for n in 30: b.tick(1.0 / 60.0)
		_only(b)
		var far: float = {"bear": 5.7, "boar": 3.9, "wolf": 4.0}.get(k, 3.4)
		var at_ := b.p + Vector3(0, {"bear": 0.85, "boar": 0.42, "wolf": 0.5}.get(k, 1.32), 0)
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
		if is_instance_valid(q[1]) and q[1] is Foe: Beasts.gone(q[1])
		elif is_instance_valid(q[1]): q[1].queue_free()
	_bake()

func _only(n: Node) -> void:
	if n is GeometryInstance3D: n.layers = UiFigure.LAYER
	for c in n.get_children(): _only(c)

func enter(_id: Variant) -> void:
	_bake()
	turn_to(leaf)

func leave() -> void: man.sleep()

func turn_to(to: String) -> void:
	leaf = to
	_lay_out()
	refresh()
	if leaf == "wear": _dressed()
	else: man.sleep()

## What he picks he has on at once, and is seen in it.
func _dressed() -> void:
	Play.S.gear = Arena.worn()
	Play.wear()
	if leaf == "wear": man.wake()
	refresh()

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and _fight: _lay_out()

func _at() -> Vector2: return ((size - Vector2(W, H)) / 2.0).round()

func _lay_out() -> void:
	var o := _at()
	var foes := leaf in ["foes", "trolls"]
	_heads = [["Against", o + Vector2(L, 98)], ["They wear", o + Vector2(L, 322)], ["They are", o + Vector2(L, 404)], ["So many strike at once", o + Vector2(L, 486)], ["And", o + Vector2(L + 560, 486)], ["You have", o + Vector2(L, 578)]] if foes else []
	if leaf == "trolls":
		_heads[0][0] = "Against, by night"
		_heads.remove_at(1)
	if leaf == "wear": _heads = [["All of it", o + Vector2(L, 574)]]
	_leaves.position = o + Vector2(L, 34)
	_leaves.size = Vector2(700, 40)
	var x := o.x + L
	for b in _tiles:
		b.visible = b.get_meta("leaf") == leaf
		if not foes or b.get_meta("leaf") != leaf: continue
		b.position = Vector2(x, o.y + 110)
		x += FOE.x + (W - 2.0 * L - FOE.x * Arena.KINDS.size()) / (Arena.KINDS.size() - 1.0)
	x = o.x + L
	for b in _sets:
		b.visible = leaf == "foes"
		b.reset_size()
		b.position = Vector2(x, o.y + 246)
		x += b.size.x + 8.0
	_words = []
	for q: Array in {"arms": HEAPS, "wear": CLOTHES}.get(leaf, []):
		var from := o + Vector2(L + q[3], 88.0 + q[2] * ROW)
		_words.append([q[0], from + Vector2(0, 14)])
		for b in _tiles: if b.get_meta("leaf") == leaf and b.get_meta("k") in q[1]: b.position = from + Vector2(q[1].find(b.get_meta("k")) * (ARM.x + 6.0), 20)
	for i in _chips.size():
		_chips[i].visible = foes == (i < 4) and not (leaf == "trolls" and i == 0)
		_chips[i].position = o + [Vector2(L, 334), Vector2(L, 416), Vector2(L, 498), Vector2(L + 560, 498), Vector2(L, 586)][i]
		_chips[i].size = Vector2(1100 if i < 2 else 540 if i < 4 else 730, 40)
	if leaf == "arms": _chips[4].visible = false
	for i in _hues.size():
		var n := Garb.DYES.size()
		_hues[i].visible = leaf == "wear"
		_hues[i].position = o + Vector2(L + 410.0 + (i % n) * 33.0, 88.0 + 3 * ROW - 8.0 + (i / n) * 28.0)
	man.visible = leaf == "wear"
	man.position = o + SEES.position
	man.size = SEES.size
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
	for r: Control in _chips + [_leaves]: r.get_meta("show").call()
	for b in _hues: b.queue_redraw()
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
	if Play.ITEM.get(k, {}).get("gear", "") == "shield": Arena.O.shield = false if _shield() == k else k
	elif k.begins_with("paint_"):
		Play.S.paint = k.trim_prefix("paint_")
		if not _shield() in Goods.PAINTED: Arena.O.shield = "paintShield"
	elif Play.ITEM[k].has("arrow"): Arena.O.arrows = k
	elif k in Arena.O.arms: Arena.O.arms.erase(k)
	elif Arena.O.arms.size() < 6: Arena.O.arms.append(k)
	refresh()

func _shield() -> String: return Arena.O.shield if Arena.O.shield is String else "shield" if Arena.O.shield else ""

## Put on, or taken off when he has it on already.
func _don(k: String) -> void:
	var w := Arena.worn()
	var g: String = Play.ITEM[k].gear
	if w.get(g) == k: w.erase(g)
	else: w[g] = k
	for q in ["shield", "quiver"]: w.erase(q)
	Arena.O.on = w
	Arena.O.wear = "own"
	Snd.say("take", 0.5, 0.8)
	_dressed()

func _dye(i: int) -> void:
	var it: Variant = Arena.worn().get(DYED[i / Garb.DYES.size()][0])
	if not Garb.can_dye(it): return
	Play.S.get_or_add("dye", {})[it] = Garb.DYES.keys()[i % Garb.DYES.size()]
	Snd.say("lay", 0.35, 1.2)
	_dressed()

func _paint_dye(b: Button, i: int) -> void:
	var it: Variant = Arena.worn().get(DYED[i / Garb.DYES.size()][0])
	var k: String = Garb.DYES.keys()[i % Garb.DYES.size()]
	var can := Garb.can_dye(it)
	var on: bool = can and Garb.dyed(it) == k
	var mid := Vector2(16, 15)
	if on or can and b.is_hovered(): b.draw_circle(mid, 13.4, UiLook.GOLD if on else Color(UiLook.GOLD, 0.5), true, -1.0, true)
	b.draw_circle(mid, 11.4, Color(UiLook.INK, 1.0 if can else 0.35), true, -1.0, true)
	b.draw_circle(mid, 10.0, Color(Garb.colour(k), 1.0 if can else 0.22), true, -1.0, true)

## What the thing under the pointer is and does.
func step(dt: float) -> void:
	if leaf == "wear": man.tick(dt)
	for b in _tiles:
		if not b.visible or b.get_meta("leaf") in ["foes", "trolls"] or not b.is_hovered(): continue
		var k: String = b.get_meta("k")
		UI.it.tip.show_for({"name": Goods.PAINTS[k.trim_prefix("paint_")]} if k.begins_with("paint_") else UiFacts.of(k, false))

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
	for q: Array in _words: UiLook.write(c, q[0], q[1], 18, UiLook.OCHRE, UiLook.bold)
	for y: float in ([297.0, 552.0, 684.0] if leaf in ["foes", "trolls"] else [684.0]): c.draw_line(o + Vector2(L, y), o + Vector2(W - L, y), Color(1.0, 0.88, 0.66, 0.14), 1.0)
	if leaf == "wear":
		UiLook.lay(c, "window", Rect2(o + SEES.position, SEES.size))
		for i in DYED.size(): UiLook.write(c, DYED[i][1], o + Vector2(L + 402.0, 88.0 + 3 * ROW + 12.0 + i * 28.0), 15, UiLook.DIM if Garb.can_dye(Arena.worn().get(DYED[i][0])) else Color(UiLook.DIM, 0.35), UiLook.italic, 1.0)
	if leaf in ["foes", "trolls"]: _mine(c, o + Vector2(L, 590.0))
	if Arena.last: UiLook.write(c, Arena.last, Vector2(o.x + W / 2.0, o.y + 704.0), 17, UiLook.DIM, UiLook.italic, 0.5)

## What he takes into the ring, as it was picked on the other leaves.
func _mine(c: Control, at: Vector2) -> void:
	var w := Arena.worn()
	var l: Array = Arena.O.arms + [""] + ["shield", "hood", "tunic", "hands", "trousers", "shoes", "cloak"].map(func(g: String) -> Variant: return w.get(g))
	var x := at.x
	for k: Variant in l:
		if k == "" or k == null:
			x += 18.0 if k == "" else 0.0
			continue
		UiLook.nine(c, "slot", Rect2(x, at.y, 66, 66))
		UiLook.draw_icon(c, k, Vector2(x + 33.0, at.y + 33.0), 54.0)
		x += 72.0

func _paint_foe(b: Button, k: String) -> void:
	var n: int = Arena.O.who.get(k, 0)
	var over := b.is_hovered()
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, FOE), Color(1.35, 1.28, 1.15) if over else Color.WHITE)
	var a := Color.WHITE if n or over else Color(1, 1, 1, 0.8)
	b.get_child(0).modulate = a
	UiLook.write(b, (Arena.KINDS + Arena.TROLLS).filter(func(q: Array) -> bool: return q[0] == k)[0][1], Vector2(FOE.x / 2.0, FOE.y - 13.0), 17, UiLook.BRIGHT if n else UiLook.CREAM if over else UiLook.DIM, UiLook.medium, 0.5)
	if n:
		b.draw_rect(Rect2(Vector2.ZERO, FOE).grow(-1.5), UiLook.GOLD, false, 2.4)
		UiLook.write(b, str(n), Vector2(FOE.x - 10.0, 28.0), 26, UiLook.GOLD, UiLook.bold, 1.0, 2.4)

func _paint_arm(b: Button, k: String) -> void:
	var i: int = Arena.O.arms.find(k)
	var I: Dictionary = Play.ITEM.get(k, {})
	var on: bool = i >= 0
	if k.begins_with("paint_"): on = _shield() in Goods.PAINTED and Play.S.get("paint", "whirl") == k.trim_prefix("paint_")
	elif I.get("gear") == "shield": on = _shield() == k
	elif I.has("gear"): on = Arena.worn().get(I.gear) == k
	elif I.has("arrow"): on = Arena.O.arrows == k
	UiLook.nine(b, "slot", Rect2(Vector2.ZERO, ARM), Color(1.35, 1.28, 1.15) if b.is_hovered() else Color.WHITE)
	UiLook.draw_icon(b, k, ARM / 2.0, 60.0, Color.WHITE if on or b.is_hovered() else Color(1, 1, 1, 0.68))
	if not ResourceLoader.exists("res://ui/icon/%s.png" % k) and not k in Goods.PAINTED:      # no picture of its own yet: its name tells it from the one that stands in for it
		var l := UiLook.evenly(Play.ITEM[k].n, ARM.x - 6.0, 13, UiLook.bold)
		for j in l.size(): UiLook.write(b, l[j], Vector2(ARM.x / 2.0, ARM.y - 8.0 - (l.size() - 1 - j) * 13.0), 13, UiLook.BRIGHT if on else UiLook.CREAM, UiLook.bold, 0.5, 2.4)
	if on: b.draw_rect(Rect2(Vector2.ZERO, ARM).grow(-1.5), UiLook.GOLD, false, 2.4)
	if i >= 0: UiLook.write(b, str(i + 1), Vector2(7.0, 19.0), 16, UiLook.GOLD, UiLook.bold, 0.0, 1.8)
