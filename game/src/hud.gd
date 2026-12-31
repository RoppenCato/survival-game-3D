class_name Hud
extends Control
## What stands on the glass while he plays: health and breath, what he has at hand, the prompt at the thing itself, talk, marks, news, the hour and the
## small map (src/ui/mini.gd). UI keeps what is to be shown; here it is drawn. Every part is a slate that is drawn anew only when it has changed.

var cam: Camera3D:
	get: return Main.it.cam
var fps := false
var ms := 0.0

var mini: UiMini
var bars: UiSlate
var numbers: UiNumbers       ## what his blows take, beside those they meet
var names: UiNames           ## who it is he looks at from near by, over their head
var vitals: UiVitals         ## his health and breath low on the glass, where they do not stand in the corner
var belt: UiSlate
var stones: UiSlate          ## the runes of his moves (src/ui/charge.gd)
var world: UiSlate
var words: UiSlate
var news: UiSlate
var slips: UiSlate
var tracker: UiSlate
var edges: ColorRect
var hint: Variant = null        ## what E would do
var asked: Variant = null       ## a test's own prompt
var _hint_a := 0.0
var _hint_t := 0.0
var _hp := 100.0
var _st := 100.0
var _lost := 100.0              ## what was his before the blow, running after
var _drawn := Vector4()
var _placed := true
var _fills := {}
var _pill: StyleBoxFlat
var _soft: GradientTexture2D    ## a dark breath behind small letters over the world

const BELT := 6
const CELL := 58.0
const STEP := 63.0
const STRAP := Vector2(17, 11)  ## how far the belt reaches past its six pockets (tools/ui/carve.py, BELT6)

func _ready() -> void:
	UiLook.start()
	theme = UiLook.theme
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for q in [["foe", "cf5a45", "9c2f27"]]:
		_fills[q[0]] = _fill(Color(q[1]), Color(q[2]))
	_pill = StyleBoxFlat.new()
	_pill.bg_color = Color(0.13, 0.08, 0.05, 0.84)
	_pill.border_color = Color(UiLook.GOLD, 0.45)
	_pill.set_border_width_all(1)
	_pill.set_corner_radius_all(18)
	_pill.shadow_color = Color(0, 0, 0, 0.28)
	_pill.shadow_size = 5
	_soft = GradientTexture2D.new()
	_soft.gradient = Gradient.new()
	_soft.gradient.set_color(0, Color(0.09, 0.055, 0.03, 0.52))
	_soft.gradient.set_color(1, Color(0.09, 0.055, 0.03, 0.0))
	_soft.gradient.add_point(0.45, Color(0.09, 0.055, 0.03, 0.40))
	_soft.width = 128
	_soft.height = 64
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)
	edges = ColorRect.new()
	edges.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://ui/shader/edges.gdshader")
	edges.material = m
	add_child(edges)
	names = UiNames.new()
	names.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(names)
	world = UiSlate.on(self, _draw_world)
	mini = UiMini.new()
	add_child(mini)
	slips = UiSlate.on(self, UiSlips.paint)
	tracker = UiSlate.on(self, UiTracker.paint)
	bars = UiSlate.on(self, _draw_bars)
	numbers = UiNumbers.new()
	numbers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(numbers)
	vitals = UiVitals.new()
	add_child(vitals)
	belt = UiSlate.on(self, _draw_belt)
	stones = UiSlate.on(self, UiCharge.paint)
	words = UiSlate.on(self, _draw_words)
	news = UiSlate.on(self, _draw_news)

static func _fill(light: Color, deep: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, light)
	g.set_color(1, deep.darkened(0.12))
	g.add_point(0.5, deep)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 4
	t.height = 32
	t.fill_to = Vector2(0, 1)
	return t

func hp() -> float: return float(Play.S.hp)
func st() -> float: return float(Play.S.st)

## Everything that is only about playing goes while a panel stands over it.
func tick(dt: float) -> void:
	if Main.it == null or Play.S.is_empty(): return
	cam = Main.it.cam
	ms = lerpf(ms, dt * 1000.0, 0.05)
	var panel := UI.is_open()
	var scene: bool = Main.it.view.shows != null or Rite.quiet()
	var playing: bool = panel == "" and Main.it.view.shows == null      # while something is shown to him the glass is clear
	back = move_toward(back, 0.0 if scene else 1.0, dt * 1.8)
	bars.visible = panel in ["", "bag", "shop"] and back > 0.0 and not Builder.board_open()
	belt.visible = playing and back > 0.0 and UI.said.is_empty() and not Builder.board_open()
	stones.visible = belt.visible
	if not UiVitals.in_corner() and not UI.said.is_empty(): bars.visible = false      # what a meal gave him stands low then, where he is spoken to
	if stones.visible: UiCharge.tick(dt, stones)
	world.visible = playing
	words.visible = panel in ["", "shop"]
	news.visible = panel in ["", "bag", "shop"]
	_health(dt)
	vitals.tick(dt, self)
	numbers.tick(dt, playing and back > 0.0 or panel == "bag")
	_ask(dt)
	names.tick(dt, playing and back > 0.0)
	mini.tick(dt)
	for c: Control in [bars, vitals, belt, stones, mini, tracker, slips]: c.modulate.a = back
	if world.visible: world.queue_redraw()
	if UI.moving or fps or Crafting.job or _worked: news.queue_redraw()
	_worked = not Crafting.job.is_empty()
	slips.visible = UiSlips.shown()
	tracker.visible = mini.visible and UiTracker.shown()
	if tracker.visible and UiTracker.lit(): tracker.queue_redraw()
	if not UI.said.is_empty() or not UI.told_keys.is_empty() or _words_on: words.queue_redraw()

var _worked := false
var back := 1.0              ## 0 while a scene has the glass, 1 when it is his again: his bars, the belt and the map go and come softly, all together

func fresh() -> void:
	slips.queue_redraw()
	tracker.queue_redraw()
	bars.queue_redraw()
	belt.queue_redraw()
	stones.queue_redraw()
	words.queue_redraw()
	news.queue_redraw()

func _health(dt: float) -> void:
	_hp = lerpf(_hp, hp(), 1.0 - exp(-14.0 * dt))
	_st = lerpf(_st, st(), 1.0 - exp(-18.0 * dt))
	_lost = maxf(_hp, _lost - dt * 26.0) if _lost > _hp + 0.2 else _hp
	var now := Vector4(roundf(_hp * 4.0), roundf(_st * 4.0), roundf(_lost * 4.0), Play.max_hp() + Play.max_st())
	var place := UiVitals.in_corner()
	if now != _drawn or place != _placed or not Play.S.buffs.is_empty():
		_drawn = now
		_placed = place
		bars.queue_redraw()
	var f: Dictionary = UI.flashes
	var part := hp() / Play.max_hp()
	var low := smoothstep(0.27, 0.10, part) * (0.72 + 0.18 * sin(UI.clock * 3.2)) if hp() > 0.0 else 0.0
	var red := maxf(f.get("hurt", 0.0) * (0.7 if part > 0.25 else 1.0), low)
	var mat: ShaderMaterial = edges.material
	mat.set_shader_parameter("red", red)
	mat.set_shader_parameter("white", f.get("white", 0.0))
	edges.visible = red > 0.004 or f.get("white", 0.0) > 0.004

# ---- health and breath, and what a meal gave him ----

# Two carved staves come out from behind his shield, with the pattern he paints his own with (tools/ui/carve.py, staves: the numbers are the same there). They grow with his health.
const STAVES := Vector2(484, 86)
const SHIELD := Vector2(44, 43)         ## its middle
const HEALTH := Rect2(86, 18, 42, 22)   ## where its bar begins, how far from the staves' end it stops, how high it is
const BREATH := Rect2(86, 55, 69, 13)

func _long() -> float: return 306.0 + clampf((Play.max_hp() - 100.0) * 1.3, 0.0, STAVES.x - 306.0)

func _draw_bars(c: Control) -> void:
	if UiVitals.in_corner(): _draw_staves(c)
	_draw_buffs(c)

func _draw_staves(c: Control) -> void:
	var at := _bars_at()
	var w := _long()
	var cap := 74.0      # their two ends with the knots, laid on after the rest
	for q: Array in [[Color(0, 0, 0, 0.30), Vector2(0, 3)], [Color.WHITE, Vector2.ZERO]]:
		_cut(c, "staves", Rect2(at + q[1], Vector2(w - cap, STAVES.y)), 0.0, q[0])
		_cut(c, "staves", Rect2(at + q[1] + Vector2(w - cap, 0), Vector2(cap, STAVES.y)), STAVES.x - cap, q[0])
	_track(c, at, w, HEALTH, _hp / Play.max_hp(), "fill_hp", _lost / Play.max_hp())
	_track(c, at, w, BREATH, _st / Play.max_st(), "fill_low" if st() < 22.0 else "fill_st", 0.0)
	UiLook.write(c, str(ceili(maxf(0.0, hp()))), at + Vector2(w - HEALTH.size.x - 7.0, 35.5), 20, UiLook.BRIGHT, UiLook.bold, 1.0, 2.0)
	UiLook.write(c, str(roundi(maxf(0.0, st()))), at + Vector2(w - BREATH.size.x - 7.0, 66.8), 16, UiLook.BRIGHT, UiLook.bold, 1.0, 1.8)
	for i in 4: c.draw_circle(at + SHIELD + Vector2(0, 2.5), 45.0 - i * 1.0, Color(0, 0, 0, 0.09), true, -1.0, true)
	UiLook.picture(c, UiLook.icon("paint_" + str(Play.S.get("paint", "whirl"))), at + SHIELD, 84.0)

func _draw_buffs(c: Control) -> void:
	var on := over_buff(UI.at) if UI.pointing() else ""
	for q: Array in buffs_at():
		var k: String = q[0]
		var p: Vector2 = q[1]
		var b: Dictionary = Play.S.buffs[k]
		if k == on: c.draw_arc(p, 25.0, 0.0, TAU, 48, UiLook.BRIGHT, 1.6, true)
		UiLook.put(c, "badge", p, 0.92)
		var icon: String = b.get("it", b.get("icon", k))
		if Play.ITEM.has(icon): UiLook.draw_icon(c, icon, p, 28.0)
		var long: float = b.get("long", 600.0)
		c.draw_arc(p, 19.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(b.t / long, 0.0, 1.0), 40, UiLook.GOLD, 2.6, true)
		if b.t < 1e5: UiLook.write(c, "%d" % ceili(b.t / 60.0), p + Vector2(0, 34), 15, UiLook.CREAM, UiLook.bold, 0.5, 2.0)

## A piece of a picture as wide as r, from x on, at its own size: nothing of it is stretched.
static func _cut(c: CanvasItem, name: String, r: Rect2, x: float, tint := Color.WHITE) -> void:
	RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), r, UiLook.pic(name).get_rid(), Rect2(Vector2(x, 0), r.size), tint)

## At the upper left; where a board of his bag lies there, at the first place beside one that is clear of them all and of the small map. If there is none (large letters, a small glass, four great bags) it is put away until he shuts them.
func _bars_at() -> Vector2:
	var usual := Vector2(18, 16)
	if UI.is_open() != "bag": return usual
	var B: UiBag = UI.it.panels.bag
	var need := Vector2(_long() + 6.0, 98.0 if Play.S.buffs.is_empty() else 150.0)
	var lie: Array = B.boards().map(func(r: Rect2) -> Rect2: return Rect2(r.position * B.scale, r.size * B.scale))
	var at := [usual] + lie.map(func(r: Rect2) -> Vector2: return Vector2(r.end.x + 22.0, 16.0))
	at.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	for p: Vector2 in at:
		if p.x + need.x < size.x - (0.0 if B.covers else 280.0) and not lie.any(func(r: Rect2) -> bool: return r.intersects(Rect2(p, need))): return p
	return Vector2(-4000, 16)

## What is at work in him, and where each stands under his health: [its name, its middle]. What has nothing left to give is not shown.
func buffs_at() -> Array:
	var o := []
	var low := not UiVitals.in_corner()
	var p := Vector2(UiCharge.free_from(self) - 30.0, belt_at(0).y - 8.0) if low else _bars_at() + Vector2(26.0, 112.0)      # low: at the left of the bar of six and of his runes, as the arrows stand at its right
	var all: Array = Play.S.buffs.keys()
	all.sort_custom(func(a: String, b: String) -> bool: return _first(a) < _first(b))      # his meal and his drink always in the same two places
	for k: String in all:
		var b: Dictionary = Play.S.buffs[k]
		if not (b.get("hp") or b.get("st") or b.get("run")): continue
		o.append([k, p])
		p.x += -50.0 if low else 50.0
	return o

static func _first(k: String) -> int: return {"food": 0, "drink": 1}.get(k, 2)

## The one the pointer is on, or "". Its card: UiFacts.buff.
func over_buff(at: Vector2) -> String:
	if bars.visible:
		for q: Array in buffs_at(): if at.distance_to(q[1] + Vector2(0, 6)) < 28.0: return q[0]
	return ""

func _track(c: Control, at: Vector2, w: float, r: Rect2, u: float, fill: String, was: float) -> void:
	var long := w - r.position.x - r.size.x
	for q: Array in [["fill_lost", was], [fill, u]]:
		var n := long * clampf(q[1], 0.0, 1.0)
		if n > 0.5: RenderingServer.canvas_item_add_texture_rect_region(c.get_canvas_item(), Rect2(at + r.position, Vector2(n, r.size.y)), UiLook.pic(q[0]).get_rid(), Rect2(0, 0, n, 24))
		if n > 0.5 and n < long - 0.5: c.draw_rect(Rect2(at + r.position + Vector2(n, 0), Vector2(1.6, r.size.y)), UiLook.EDGE)

# ---- the bar of six ----

func belt_at(i: int) -> Vector2:
	return Vector2(size.x / 2.0 - (BELT * STEP - (STEP - CELL)) / 2.0 + i * STEP + CELL / 2.0, size.y - 16.0 - STRAP.y - CELL / 2.0)

func _draw_belt(c: Control) -> void:
	if Builder.on:
		UiPieces.belt(c, size, Builder.shows_keys())
		return
	var r := Rect2(belt_at(0) - Vector2.ONE * CELL / 2.0 - STRAP, UiLook.measure("belt6"))
	UiLook.nine(c, "shadow", r.grow(9.0), Color(1, 1, 1, 0.8))
	UiLook.lay(c, "belt6", r)
	for i in BELT:
		var on: bool = Play.S.hand == i and not Play.S.away
		slot(c, belt_at(i), Play.S.slots[i], CELL, "")
		if on: UiLook.put(c, "pocket_now", belt_at(i))
		UiLook.write(c, str(i + 1), belt_at(i) + Vector2(-CELL / 2.0 + 5.5, -CELL / 2.0 + 15.0), 14, Color(UiLook.GOLD if on else UiLook.DIM, 0.95), UiLook.bold, 0.0, 1.5)
	_draw_arrows(c)

func _draw_arrows(c: Control) -> void:
	var it = Play.in_hand()
	if not Play.hand_kind_of(it) in Arms.SHOOTS: return
	var p := belt_at(BELT - 1) + Vector2(CELL / 2.0 + STRAP.x + 38.0, 0)
	var has: bool = Play.S.gear.get("quiver") != null
	var next := Play.nocked()
	var kinds := Goods.ARROWS.filter(func(k: String) -> bool: return Play.count(k) > 0 and k != next)
	kinds.push_front(next if next else "arrow")      # the one he draws stands first; V turns to the next
	if kinds.size() > 1: UiLook.key(c, "V", p + Vector2(-11.0, -44.0), 0.85)
	for k: String in kinds:
		var n := Play.count(k)
		UiLook.put(c, "pocket", p, 0.80)
		UiLook.draw_icon(c, k, p, 38.0, Color.WHITE if n and has else Color(0.6, 0.55, 0.5, 0.55))
		UiLook.write(c, str(n), p + Vector2(20, 20), 18, UiLook.BRIGHT if n else UiLook.SHORT, UiLook.bold, 1.0, 2.0)
		p.x += 60.0

## A slot with what lies in it; the bag, the chest and the shop draw theirs with it too.
static func slot(c: CanvasItem, at: Vector2, s: Variant, w: float, frame := "slot", tint := Color.WHITE) -> void:
	if frame: UiLook.nine(c, frame, Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)), tint)
	if s == null: return
	if Play.ITEM[s.it].get("rare"): c.draw_rect(Rect2(at - Vector2(w, w) / 2.0, Vector2(w, w)).grow(-w * 0.075), Color(UiTip.RARE_LIT, 0.85 * tint.a), false, maxf(1.6, w * 0.035))
	UiLook.draw_icon(c, s.it, at, w * 0.80, tint)
	var wait: float = Play.S.wait.get(s.it, 0.0)
	if wait > 0.0:
		var long: float = maxf(1.0, float(Play.ITEM[s.it].get("food", {}).get("wait", 120.0)))
		var h := (w - 8.0) * clampf(wait / long, 0.0, 1.0)
		c.draw_rect(Rect2(at.x - w / 2.0 + 4.0, at.y + w / 2.0 - 4.0 - h, w - 8.0, h), Color(0.05, 0.03, 0.02, 0.62))
	if s.n > 1: UiLook.write(c, str(int(s.n)), at + Vector2(w / 2.0 - 5.0, w / 2.0 - 6.0), int(w * 0.31), Color(UiLook.BRIGHT, tint.a), UiLook.bold, 1.0, 2.0)

# ---- what stands in the world: the prompt, marks over heads, a beast's health, the bow's aim ----

func _ask(dt: float) -> void:
	_hint_t -= dt
	if _hint_t <= 0.0:
		_hint_t = 0.08
		var was = hint
		if asked: hint = asked
		else: hint = null if UI.is_open() != "" or UI.fading != null or Main.it.hands.build else Play.what()
		if hint and hint.has("g") and _pressed(): hint = null
		Folk.had = hint.who if hint and hint.label == "Talk" else null
		if hint and hint.get("who") != null:      # where over them it hangs; the same one as before keeps its place, and rises or sinks softly as they get up or sit down
			hint.off = Vector3(hint.x, hint.y, hint.z) - _at(hint.who)
			if was and was.get("who") == hint.who: _over = was.off
			else: _over = hint.off
			_to = hint.off
	if hint and hint.get("who") != null and hint.has("off"):      # what moves takes it along, every frame (it is asked for only twelve times a second)
		_over = _over.lerp(_to, 1.0 - exp(-10.0 * dt))
		hint.off = _over
		var p := _at(hint.who) + _over
		hint.x = p.x
		hint.y = p.y
		hint.z = p.z
	_hint_a = move_toward(_hint_a, 1.0 if hint else 0.0, dt * 9.0)

var _over := Vector3.ZERO
var _to := Vector3.ZERO
static func _at(q: Variant) -> Vector3: return q.p if q is Hero else Vector3(q.x, q.y, q.z)

## A foe is at him: what lies in the grass can wait.
func _pressed() -> bool:
	for b in Beasts.list:
		if b.alive and b.d < 6.0 and b.K.has("foe") and not b.calm(): return true
	return false

var held: Array[Rect2] = []      ## the small signs that stood in the world in the last picture: a name makes room for them (ui/names.gd)

func _draw_world(c: Control) -> void:
	held = []
	if Rite.quiet():
		if hint and hint.has("x"): _prompt(c)
		return
	for m in UI.marks(): _mark(c, m)
	_thrown(c)
	if not Play.S.cook.is_empty(): _over_fires(c)
	_foes(c)
	RuneCombat.draw(c, seen)
	if hint and hint.has("x"): _prompt(c)
	else: _whose = ""
	var line = {"tight": _reel_test[0], "near": _reel_test[1]} if _reel_test else Fish.gauge()
	if line: _reel(c, line.tight, line.near)
	var bow = 0.7 if Fight.aiming() else Fight.drawing()
	if Main.it.hands.aim or bow or Fight.aiming(): _aim(c, float(bow) if bow is float or bow is int else 1.0)

## Where the spear or the axe is that he threw: its picture, small, over the spot, for in high grass it is not found again.
func _thrown(c: Control) -> void:
	for q: Dictionary in Lying.thrown():
		var far: float = Vector2(q.x - Main.it.hero.p.x, q.z - Main.it.hero.p.z).length()
		var a := smoothstep(1.2, 2.4, far) * (1.0 - smoothstep(38.0, 44.0, far)) * 0.92
		var spot = seen(Vector3(q.x, q.y + 0.95, q.z)) if a > 0.0 else null
		if spot == null: continue
		var at: Vector2 = spot
		var k := lerpf(1.0, 0.72, smoothstep(5.0, 25.0, far))
		at.y += sin(UI.clock * 2.6) * 2.0
		c.draw_circle(at, 17.0 * k, Color(0.12, 0.075, 0.045, 0.62 * a), true, -1.0, true)
		c.draw_arc(at, 17.0 * k, 0.0, TAU, 40, Color(UiLook.GOLD, 0.75 * a), 1.6 * k, true)
		var tip := at + Vector2(0, 25.0 * k)
		c.draw_colored_polygon([tip, tip + Vector2(-5.0, -7.0) * k, tip + Vector2(5.0, -7.0) * k], Color(UiLook.GOLD, 0.75 * a))
		UiLook.draw_icon(c, q.its.keys()[0], at, 25.0 * k, Color(1, 1, 1, a))
		held.append(Rect2(at - Vector2.ONE * 18.0 * k, Vector2(36.0, 44.0) * k))

## What is over a fire near him, small: the dish, how many of them are done, and how far the next has come (Robin, 2026-12-28: "a small timer of how many are done like 5/10").
func _over_fires(c: Control) -> void:
	for f: Dictionary in Play.fires():
		var q := Cooking.rows(f.id)
		if q.is_empty(): continue
		var far: float = Vector2(f.x - Main.it.hero.p.x, f.z - Main.it.hero.p.z).length()
		var a := 1.0 - smoothstep(15.0, 20.0, far)
		var at = seen(Vector3(f.x, f.y + 1.95, f.z)) if a > 0.0 else null
		if at == null: continue
		var r: Variant = Cooking.now(f.id)
		if r == null: r = q[-1]
		var words_ := "%d/%d" % [int(r.n), int(r.of)]
		var w := 62.0 + UiLook.wide(words_, 19, UiLook.bold)
		if hint and Rect2(at.x - w / 2.0, at.y - 19.0, w, 38.0).intersects(stood.grow(4.0)): at.y = stood.position.y - 25.0      # over what E would do, not behind it
		c.draw_set_transform(at, 0.0, Vector2.ONE * lerpf(1.0, 0.78, smoothstep(5.0, 16.0, far)))
		held.append(Rect2(at.x - w / 2.0, at.y - 19.0, w, 38.0))
		_pill.bg_color.a = 0.84 * a
		c.draw_style_box(_pill, Rect2(-w / 2.0, -19.0, w, 38.0))
		_pill.bg_color.a = 0.84
		UiLook.draw_icon(c, r.it, Vector2(-w / 2.0 + 24.0, 0), 31.0, Color(1, 1, 1, a))
		if r.n < r.of: c.draw_arc(Vector2(-w / 2.0 + 24.0, 0), 17.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(Play.S.cook[f.id].t / Cooking.EACH, 0.0, 1.0), 32, Color(UiLook.GOLD, a), 2.6, true)
		UiLook.write(c, words_, Vector2(-w / 2.0 + 48.0, 6.6), 19, Color(UiLook.GOLD if r.n == r.of else UiLook.BRIGHT, a), UiLook.bold)
		c.draw_set_transform(Vector2.ZERO)

## Where a point of the world is on the glass, or null if it is behind the eye.
func seen(p: Vector3) -> Variant:
	return null if cam.is_position_behind(p) else cam.unproject_position(p)

func _mark(c: Control, m: Dictionary) -> void:
	var p := Vector3(m.x, m.y + 0.22, m.z)
	var d := cam.global_position.distance_to(p)
	var q = seen(p)
	if d > 80.0 or q == null: return
	var k := clampf(9.0 / d, 0.42, 1.0)
	var a := clampf((80.0 - d) / 15.0, 0.0, 1.0)
	var t := UiLook.small("ask_new" if m.w == "!" else "ask_done")      # drawn, not written: as a letter it was thin, and on the maps cut flat on top (Robin, 2026-12-30: "like they are cut off")
	var s := Vector2(t.get_size()) * k
	q.y -= names.raises(m.get("q"), q.y + 11.0 * k)
	var r := Rect2(q + Vector2(-s.x / 2.0, 8.0 * k - s.y + sin(UI.clock * 2.6) * 3.0 * k), s)
	c.draw_texture_rect(t, r, false, Color(1, 1, 1, a))
	if m.get("q") == null: held.append(r)

## Neither he nor the eye sees them: a man's name does not stand on the outside of the house he is in.
func _behind_a_wall(b: Foe) -> bool:
	var h: Vector3 = Main.it.hero.p
	var e := cam.global_position
	return Houses.between(h.x, h.z, b.x, b.z, b.y) and Houses.between(e.x, e.z, b.x, b.z, b.y)

var foe_bars: Array[Rect2] = []      ## where they stand now
func _foes(c: Control) -> void:
	foe_bars = []
	var l := []
	for b in Beasts.list:
		var K: Dictionary = Beasts.KIND.get(b.k, {})
		var most: float = b.most
		if most <= 0.0 or b.hp <= 0.0 or b.hp >= most or b.d > 22.0 or b.team or UiSides.has(b): continue      # how his own are stands beside their names (ui/raid_hud.gd)
		if _behind_a_wall(b): continue
		var boss: bool = K.get("boss", false) == true
		l.append({"p": Vector3(b.x, b.y + float(K.get("top", K.get("tall", 1.6))) + 0.35, b.z), "u": b.hp / most, "d": b.d, "w": 190.0 if boss else 84.0, "n": K.get("n", "") if boss else ""})
	l.sort_custom(func(a, b): return a.d < b.d)
	for f in l.slice(0, 6):
		var q = seen(f.p)
		if q == null: continue
		var r := Rect2(q.x - f.w / 2.0, q.y - 6.0, f.w, 12.0)
		UiLook.nine(c, "thin", r)
		foe_bars.append(r)
		c.draw_texture_rect(_fills.foe, Rect2(r.position + Vector2(3, 3), Vector2((f.w - 6.0) * clampf(f.u, 0.0, 1.0), 6.0)), false)
		if f.n:
			UiLook.write(c, f.n, q + Vector2(0, -14), 21, UiLook.BRIGHT, UiLook.bold, 0.5, 2.4)
			var wide := UiLook.wide(f.n, 21, UiLook.bold)
			foe_bars.append(Rect2(q.x - wide / 2.0, q.y - 32.0, wide, 24.0))

# Where the prompt stands: at the thing itself, but never on him or on anybody else. It goes to the free place nearest the thing, over or beside who is in the way;
# with none near enough, and for what he does with what he carries, it stands low under the middle of the picture.
const LOW := 122.0             ## how high over the lower edge that is
const STRAY := 230.0           ## so far from the thing it still belongs to it
var stood := Rect2()           ## where it stands, for the tests
var _whose := ""               ## the prompt that stands there now, how far from the thing, 0 to 1 how much it stands low, how long a nearer place has been free
var _off := Vector2.ZERO
var _low := 0.0
var _down := false
var _free_t := 0.0
var _asked_at := 0.0

## What of the picture somebody takes up, or null.
func _taken(p: Vector3, tall: float) -> Variant:
	var a = seen(p)
	var b = seen(p + Vector3.UP * tall)
	if a == null or b == null: return null
	var deep := -(cam.global_transform.affine_inverse() * (p + Vector3.UP * tall * 0.5)).z
	var one := size.y / 2.0 / tan(deg_to_rad(cam.fov / 2.0)) / maxf(0.3, deep)      # a metre there
	var top := minf(a.y, b.y) - 0.06 * one
	return Rect2(minf(a.x, b.x) - 0.33 * one, top, absf(a.x - b.x) + 0.66 * one, maxf(a.y, b.y) - top)

func _bodies() -> Array:
	var o := []
	var h = Main.it.hero
	if h.fig.visible: o.append(_taken(h.p, 1.85))
	var who: Array = []
	who.append_array(Folk.list.filter(func(q): return q.d < 16.0))
	if Main.it.smith and Main.it.smith.d < 16.0: who.append(Main.it.smith)
	for q in who:
		var sits: bool = q.sits if q is Folk.Soul else q.at == "fire"
		o.append(_taken(Vector3(q.x, q.y, q.z), 1.4 if sits else 1.85))
	if vitals.visible and UiVitals.how() == "side": o.append(Rect2(vitals.position, vitals.size).grow_individual(-6.0, -14.0, -20.0, 0.0))      # nor on his health beside him
	return o.filter(func(r): return r != null and r.size.y > 60.0)

## The middle of the first line for a prompt that would stand at q and takes up box about that point.
func _place_for(q: Vector2, box: Rect2) -> Vector2:
	var dt := clampf(UI.clock - _asked_at, 0.0, 0.1)
	_asked_at = UI.clock
	var it_ := "%s %s" % ["bed" if hint.has("rows") else hint.label, hint.who.get_instance_id() if hint.get("who") is Object else ""]
	var new_: bool = _whose != it_
	var glass := Rect2(12.0, 40.0, size.x - 24.0, size.y - 40.0 - 112.0 - UiVitals.lift())
	var low := Vector2(size.x / 2.0, size.y - LOW - UiVitals.lift() - maxf(0.0, box.end.y - 19.0))
	var in_way := _bodies()
	var to = null
	var h = Main.it.hero
	if not hint.get("soft", false) and Vector2(hint.x - h.p.x, hint.z - h.p.z).length() > 0.3:
		var across := [q.x]
		var up := [q.y]
		for r: Rect2 in in_way:
			across.append_array([r.position.x + box.position.x - 8.0, r.end.x + box.end.x + 8.0])
			up.append(r.position.y - box.end.y - 8.0)
		var tries: Array[Vector2] = []
		for x in across: for y in up: if Vector2(x, y).distance_to(q) < STRAY: tries.append(Vector2(x, y).clamp(glass.position - box.position, glass.end - box.end))
		var best := STRAY
		for t in tries:
			var far := t.distance_to(q) + (0.0 if new_ or _down else 0.4 * t.distance_to(q + _off))
			if far < best and t.distance_to(q) < STRAY and not in_way.any(func(r): return r.intersects(Rect2(t + box.position, box.size))):
				best = far
				to = t
		# low, but beside whoever fills the picture there
		for r: Rect2 in in_way:
			if not r.intersects(Rect2(low + box.position, box.size)): continue
			var sides := [r.position.x + box.position.x - 8.0, r.end.x + box.end.x + 8.0].filter(func(x): return x > size.x * 0.25 and x < size.x * 0.75 and not in_way.any(func(q_): return q_.intersects(Rect2(Vector2(x, low.y) + box.position, box.size))))
			if sides: low.x = sides[0] if sides.size() == 1 or absf(sides[0] - q.x) < absf(sides[1] - q.x) else sides[1]
	_free_t = 0.0 if to == null or new_ else _free_t + dt
	_down = to == null or _down and not new_ and _free_t < 0.35      # up again only when the place stays free
	if to != null and not _down: _off = (to - q) if new_ else _off.lerp(to - q, 1.0 - exp(-14.0 * dt))
	_low = (1.0 if _down else 0.0) if new_ else move_toward(_low, 1.0 if _down else 0.0, dt * 7.0)
	_whose = it_
	return (q + _off).lerp(low, smoothstep(0.0, 1.0, _low))

func _prompt(c: Control) -> void:
	var q = seen(Vector3(hint.x, hint.y, hint.z))
	if q == null:
		if not hint.get("soft", false): return
		q = size / 2.0
	var dull: bool = hint.get("dull", false)
	if hint.has("rows"): return _rows(c, q)
	var w := UiLook.wide(hint.label, 21, UiLook.medium) + (30.0 if dull else 64.0)
	var box := Rect2(-w / 2.0, -19.0, w, 38.0)
	if hint.get("sub"):
		var l := UiMini._broken(hint.sub, 340.0, 19)
		box = box.merge(Rect2(-187.0, 25.0, 374.0, 14.0 + l.size() * 23.0) if l.size() > 1 else Rect2(-UiLook.wide(l[0], 19, UiLook.italic) / 2.0 - 17.0, 25.0, UiLook.wide(l[0], 19, UiLook.italic) + 34.0, 37.0))
	if hint.get("c"):
		var pw := price(c, hint.c, Vector2.ZERO, true) + 26.0
		box = box.merge(Rect2(-pw / 2.0, 25.0, pw, 38.0))
	q = _place_for(q, box)
	stood = Rect2(q + box.position, box.size)
	c.modulate.a = 1.0
	c.draw_style_box(_pill, Rect2(q.x - w / 2.0, q.y - 19.0, w, 38.0))
	if not dull: UiLook.key(c, "E", Vector2(q.x - w / 2.0 + 23.0, q.y))
	if Main.it.holds > 0.0: c.draw_arc(Vector2(q.x - w / 2.0 + 23.0, q.y), 18.0, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, Main.it.holds), 32, UiLook.GOLD, 3.4, true)
	UiLook.write(c, hint.label, Vector2(q.x - w / 2.0 + (15.0 if dull else 45.0), q.y + 6.8), 21, UiLook.DIM if dull else UiLook.BRIGHT, UiLook.medium)
	if hint.get("sub"):   # what it does, in small letters under it
		var lines := UiMini._broken(hint.sub, 340.0, 19)
		var sw := 0.0
		for l in lines: sw = maxf(sw, UiLook.wide(l, 19, UiLook.italic))
		sw += 34.0
		var sx := clampf(q.x, sw / 2.0 + 12.0, size.x - sw / 2.0 - 12.0)
		c.draw_style_box(_pill, Rect2(sx - sw / 2.0, q.y + 25.0, sw, 14.0 + lines.size() * 23.0))
		for i in lines.size(): UiLook.write(c, lines[i], Vector2(sx, q.y + 48.0 + i * 23.0), 19, UiLook.DIM if dull else UiLook.CREAM, UiLook.italic, 0.5)
	if hint.get("c"):
		var cw := price(c, hint.c, Vector2(q.x, q.y + 44.0), true)
		c.draw_style_box(_pill, Rect2(q.x - cw / 2.0 - 13.0, q.y + 25.0, cw + 26.0, 38.0))
		price(c, hint.c, Vector2(q.x, q.y + 44.0))

## Several things in one prompt, one under the other (a bed's: rest.gd): the lit one has the E, the wheel goes to the next. What cannot be done now stands there darker.
func _rows(c: Control, q: Vector2) -> void:
	var L: Array = hint.rows
	var w: float = L.reduce(func(m: float, r: Dictionary) -> float: return maxf(m, UiLook.wide(r.t, 21, UiLook.medium)), 0.0) + 92.0
	var box := Rect2(-w / 2.0, -19.0, w, 12.0 + L.size() * 32.0)
	q = _place_for(q, box)
	stood = Rect2(q + box.position, box.size)
	c.modulate.a = 1.0
	c.draw_style_box(_pill, stood)
	for i in L.size():
		var y := stood.position.y + 22.0 + i * 32.0
		var on: bool = i == Rest.pick
		if on:
			UiLook.nine(c, "row_over", Rect2(stood.position.x + 5.0, y - 16.0, w - 10.0, 32.0))
			UiLook.key(c, "E", Vector2(stood.position.x + 24.0, y))
			for s: float in [-1.0, 1.0]:      # the wheel, up and down
				var t := Vector2(stood.end.x - 20.0, y + s * 4.0)
				c.draw_colored_polygon(PackedVector2Array([t + Vector2(-5.0, 0.0), t + Vector2(5.0, 0.0), t + Vector2(0.0, s * 6.0)]), UiLook.GOLD)
		UiLook.write(c, L[i].t, Vector2(stood.position.x + 46.0, y + 6.8), 21, Color(UiLook.DIM, 0.75) if L[i].why else UiLook.BRIGHT if on else UiLook.CREAM, UiLook.medium)

## What a thing costs, in a row about a point: each with what he has of it over what it takes, red where he is short.
static func price(c: CanvasItem, cost: Dictionary, at: Vector2, only_measure := false, gain := false) -> float:
	var words_ := {}
	var w := -14.0
	for k in cost:
		words_[k] = "+%d" % int(cost[k]) if gain else "%d/%d" % [mini(Play.count(k), 999), int(cost[k])]
		w += 34.0 + UiLook.wide(words_[k], 18, UiLook.bold) + 14.0
	if only_measure: return w
	var x := at.x - w / 2.0
	for k in cost:
		UiLook.draw_icon(c, k, Vector2(x + 15.0, at.y), 30.0)
		UiLook.write(c, words_[k], Vector2(x + 33.0, at.y + 6.0), 18, UiLook.BRIGHT if gain or Play.count(k) >= cost[k] else UiLook.SHORT, UiLook.bold, 0.0, 2.2)
		x += 34.0 + UiLook.wide(words_[k], 18, UiLook.bold) + 14.0
	return w

## A fish on the hook: the line from the rod to him, slack while there is give in it, straight and red when it is about to part.
var _reel_test := []      ## for looking at it: [tight, near]

func _reel(c: Control, tight: float, near: float) -> void:
	var a := Vector2(size.x / 2.0 - 190.0, size.y - 176.0 - UiVitals.lift())
	c.draw_style_box(_pill, Rect2(a.x - 26.0, a.y - 34.0, 432.0, 68.0))
	var tip_ := a + Vector2(20, -20)
	var end := a + Vector2(lerpf(372.0, 62.0, near), 6.0)
	var shake := sin(UI.clock * 60.0) * 2.4 * smoothstep(0.72, 1.0, tight)
	var sag := (1.0 - tight) * 30.0
	var p := PackedVector2Array()
	for i in 25:
		var u := i / 24.0
		p.append(tip_.lerp(end, u) + Vector2(0, sag * 2.8 * u * (1.0 - u) + shake * sin(u * PI)))
	var own := Color("9fc069").lerp(Color("e8b23c"), smoothstep(0.35, 0.62, tight)).lerp(Color("d8412c"), smoothstep(0.62, 0.88, tight))
	c.draw_polyline(p, Color("1c110a"), 6.4, true)
	c.draw_polyline(p, own, 3.4, true)
	c.draw_line(a + Vector2(-12, 24), tip_, Color("1c110a"), 7.0, true)
	c.draw_line(a + Vector2(-12, 24), tip_, Color("b98a52"), 3.6, true)
	c.draw_line(a + Vector2(-12, 24), a + Vector2(-4, 13), Color("e0c08a"), 4.6, true)
	UiLook.draw_icon(c, "fish", end + Vector2(17, shake), 44.0)

## The bow's aim: four small strokes that draw together as the string comes back.
func _aim(c: Control, k: float) -> void:
	var m := size / 2.0
	var r := 6.0 + tan(Flight.spread(clampf(k, 0.0, 1.0))) / tan(deg_to_rad(cam.fov) / 2.0) * m.y      # as wide as it may stray (Robin, 2026-12-29: worse while he moves)
	for pass_ in [[4.0, Color(0.1, 0.06, 0.04, 0.55)], [1.8, Color(UiLook.BRIGHT, 0.95)]]:
		for i in 4:
			var d := Vector2.from_angle(i * PI / 2.0 + PI / 4.0)
			c.draw_line(m + d * r, m + d * (r + 8.0), pass_[1], pass_[0], true)
	c.draw_circle(m, 2.6, Color(0.1, 0.06, 0.04, 0.6))
	c.draw_circle(m, 1.5, UiLook.BRIGHT)

# ---- talk, and the bare keys ----

var _words_on := false

func _draw_words(c: Control) -> void:
	_words_on = not UI.said.is_empty() or not UI.told_keys.is_empty()
	if not UI.said.is_empty() and UI.is_open() == "": _speech(c)
	if not UI.told_keys.is_empty() and UI.is_open() == "" and Main.it.view.shows == null: _keys(c)

func _speech(c: Control) -> void:
	var s: Dictionary = UI.said
	var a := smoothstep(0.0, 1.0, clampf(minf(s.age / 0.16, 1.0 - s.out / 0.3), 0.0, 1.0))
	var W := 860.0
	var face: Texture2D = UI.face(s.who)
	var lines := UiLook.font.get_multiline_string_size(s.x, HORIZONTAL_ALIGNMENT_LEFT, W - 88.0 - (170.0 if face else 0.0), 25)
	var H := maxf(128.0, lines.y + 74.0)
	var r := Rect2((size.x - W) / 2.0, size.y - 26.0 - H + (1.0 - a) * 10.0, W, H)
	c.modulate.a = a
	UiLook.board(c, r)
	var x := r.position.x + 24.0
	if face:
		var fr := Rect2(r.position.x + 20.0, r.end.y - 18.0 - 236.0, 142.0, 236.0)
		UiLook.tile_on(c.get_canvas_item(), "vellum", fr, Color(0.86, 0.90, 0.84))
		c.draw_texture_rect_region(face, fr, Rect2(Vector2(face.get_width() * 0.08, 0), Vector2(face.get_height() * 142.0 / 236.0, face.get_height())))
		UiLook.nine(c, "card", fr.grow(2.0), Color.WHITE)
		c.draw_rect(fr.grow(-3.0), Color(UiLook.OCHRE, 0.8), false, 1.6)
		x = fr.end.x + 14.0
	UiLook.nine(c, "well", Rect2(x, r.position.y + 24.0, r.end.x - 24.0 - x, H - 46.0))
	if s.who:
		var nw := UiLook.wide(s.who, 21, UiLook.bold) + 40.0
		UiLook.nine(c, "plaque", Rect2(x + 6.0, r.position.y - 16.0, nw, 38.0))
		UiLook.write(c, s.who, Vector2(x + 26.0, r.position.y + 10.0), 21, UiLook.GOLD, UiLook.bold)
	c.draw_multiline_string(UiLook.font if s.who else UiLook.italic, Vector2(x + 20.0, r.position.y + 24.0 + 32.0), s.x, HORIZONTAL_ALIGNMENT_LEFT, r.end.x - 64.0 - x, 25, -1, UiLook.BRIGHT)
	if Play.talk:
		var label := "Go on" if s.more else "Leave"
		var lw := UiLook.wide(label, 19, UiLook.medium)
		var y := r.end.y - 27.0 + (sin(UI.clock * 4.0) * 1.5 if s.more else 0.0)
		UiLook.nine(c, "plaque", Rect2(r.end.x - lw - 88.0, r.end.y - 21.0, lw + 66.0, 38.0))
		UiLook.key(c, "E", Vector2(r.end.x - lw - 64.0, r.end.y - 2.0))
		UiLook.write(c, label, Vector2(r.end.x - lw - 42.0, y + 31.0), 19, UiLook.CREAM, UiLook.medium)

## The bare keys, at the very start only and when something new needs one.
func _keys(c: Control) -> void:
	var l: Array = UI.told_keys.l
	var a: float = clampf(minf(UI.told_keys.t, UI.told_keys.age * 3.0), 0.0, 1.0)
	var y := (size.y - 40.0 if UI.made_news.is_empty() else _news_at().y - 54.0) - (l.size() - 1) * 38.0
	for q in l:
		var x := 26.0
		for k in str(q[0]).split(" + "):
			var w := UiLook.key(c, k, Vector2.ZERO, 0.0, true)
			UiLook.key(c, k, Vector2(x + w / 2.0, y), a)
			x += w + 5.0
		UiLook.write(c, q[1], Vector2(x + 8.0, y + 6.5), 20, Color(UiLook.BRIGHT, a), UiLook.medium, 0.0, 2.4)
		y += 38.0

# ---- news: things taken, a word, a quest, something new to make, a place ----

func _draw_news(c: Control) -> void:
	_toasts(c)
	_note(c)
	UiSlips.work(c)
	if UI.is_open() == "":
		_plaques(c)
		_place(c)
	if fps: UiLook.write(c, "%d fps   %.1f ms" % [Engine.get_frames_per_second(), ms], Vector2(24, size.y - 14.0), 18, UiLook.CREAM, null, 0.0, 2.0)

func _toasts(c: Control) -> void:
	var p := Vector2(size.x / 2.0 + 236.0, size.y - 46.0)
	if UI.is_open() != "": p = Vector2(size.x - 280.0 if UI.is_open() != "bag" else size.x / 2.0, size.y - 46.0 if UI.noted.is_empty() else size.y - 111.0)      # over a note, not under it
	elif not UI.said.is_empty(): p.x = size.x / 2.0 + 450.0
	elif Builder.on: p = Vector2(size.x / 2.0 + 290.0, size.y - 150.0)      # over the building keys
	elif Play.hand_kind_of(Play.in_hand()) in Arms.SHOOTS: p.x += 14.0 + 60.0 * maxi(1, Goods.ARROWS.filter(func(k: String) -> bool: return Play.count(k) > 0).size())      # beside the arrows, not over them
	var end := UI.toasts.size()
	while end > 0:      # what came at one go stands in one row: one thing with its name, several with their numbers only
		var from := end - 1
		while from > 0 and UI.toasts[from - 1].row == UI.toasts[end - 1].row: from -= 1
		var row: Array = UI.toasts.slice(from, end)
		end = from
		var alone := row.size() == 1
		var words_ := row.map(func(t): return t.label if alone else "+%d" % t.n)
		var asked_ := row.map(func(t: Dictionary) -> String: return "  " + Tasks.asked(t.it) if t.n > 0 and Tasks.asked(t.it) else "")      # somebody waits for so many of it
		var w := 16.0
		var young := 9.0
		var age := 0.0
		for i in row.size():
			w += 46.0 + UiLook.wide(words_[i], 20, UiLook.medium) + UiLook.wide(asked_[i], 18, UiLook.bold)
			young = minf(young, row[i].t)
			age = maxf(age, row[i].age)
		var a := clampf(minf(age * 9.0, (3.2 - young) * 2.0), 0.0, 1.0)
		_pill.bg_color.a = 0.74 * a
		_pill.border_color.a = 0.32 * a
		_pill.shadow_color.a = 0.2 * a
		var x := minf(p.x, size.x - 20.0 - w)
		c.draw_style_box(_pill, Rect2(x, p.y - 18.0, w, 36.0))
		for i in row.size():
			var t: Dictionary = row[i]
			UiLook.draw_icon(c, t.it, Vector2(x + 24.0, p.y), 34.0 * (1.0 + 0.22 * maxf(0.0, 1.0 - t.t * 7.0)), Color(1, 1, 1, a))
			UiLook.write(c, words_[i], Vector2(x + 46.0, p.y + 6.5), 20, Color(UiTip.RARE_LIT if Play.ITEM[t.it].get("rare") else UiLook.BRIGHT, a), UiLook.medium)
			x += 46.0 + UiLook.wide(words_[i], 20, UiLook.medium)
			UiLook.write(c, asked_[i], Vector2(x, p.y + 6.5), 18, Color(UiLook.GOLD, a), UiLook.bold)
			x += UiLook.wide(asked_[i], 18, UiLook.bold)
		p.y -= 41.0
	_pill.bg_color.a = 0.84
	_pill.border_color.a = 0.45
	_pill.shadow_color.a = 0.28

func _note(c: Control) -> void:
	if UI.noted.is_empty(): return
	var a := clampf(minf(UI.noted.age * 10.0, (UI.noted.long - UI.noted.age) * 3.0), 0.0, 1.0)
	var y := size.y - (128.0 + UiVitals.lift() + UiPieces.over() if UI.is_open() == "" and UI.said.is_empty() else 60.0 if UI.said.is_empty() else 236.0)
	if world.visible and _low > 0.0 and _whose: y = minf(y, stood.position.y - 26.0)      # over a prompt that stands low
	if UI.noted.get("c"):
		price(c, UI.noted.c, Vector2(size.x / 2.0, y - 8.0))
		return
	var w := UiLook.wide(UI.noted.x, 23, UiLook.medium) + 44.0
	_pill.bg_color.a = 0.80 * a
	_pill.border_color.a = 0.40 * a
	c.draw_style_box(_pill, Rect2((size.x - w) / 2.0, y - 27.0, w, 40.0))
	_pill.bg_color.a = 0.84
	_pill.border_color.a = 0.45
	UiLook.write(c, UI.noted.x, Vector2(size.x / 2.0, y), 23, Color(UiLook.BRIGHT, a), UiLook.medium, 0.5)

func _plaques(c: Control) -> void:
	if not UI.quest_news.is_empty():
		var q: Dictionary = UI.quest_news[0]
		if q.has("feat"): UiFeat.board(c, q, size.x)
		else:
			_ribbon(c, q, Vector2(size.x / 2.0, 84.0), true, "DONE" if q.done else "IN YOUR BOOK", q.title)
			_gifts(c, q)
	if not UI.made_news.is_empty():
		var m: Dictionary = UI.made_news[0]
		_ribbon(c, m, _news_at(), false, m.get("over", NEWS), m.title)

const NEWS := "NEW TO CRAFT"

## The news stands low at the left; where the glass is narrow and the words are long it stands over the bar of six and what is beside it, not on them.
func _news_at() -> Vector2:
	var m: Dictionary = UI.made_news[0]
	var room := size.x / 2.0 - (380.0 if Play.S.get("rune_on", []).size() else 212.0 if Crafting.job.is_empty() else 276.0)
	var food := buffs_at()
	if food and not UiVitals.in_corner(): room = minf(room, food[-1][1].x - 40.0)
	return Vector2(24.0, size.y - (60.0 if UI.is_open() != "" or 24.0 + _ribbon_wide(m, m.get("over", NEWS), m.title) < room else 142.0))

func _ribbon_wide(q: Dictionary, over: String, title: String) -> float:
	return maxf(UiLook.wide(title, 23, UiLook.medium), UiLook.wide(over, 14, UiLook.bold) + 20.0) + 96.0 + 45.0 * maxi(0, q.get("its", []).size() - 1)

func _ribbon(c: Control, q: Dictionary, at: Vector2, mid: bool, over: String, title: String) -> void:
	var a := smoothstep(0.0, 1.0, clampf(minf(q.age / 0.28, (q.long - q.age) / 0.6), 0.0, 1.0))
	var its: Array = q.get("its", [])
	var left := 64.0 + 45.0 * maxi(0, its.size() - 1)      # a ring for each thing, then the words
	var w := _ribbon_wide(q, over, title)
	var r := Rect2(at.x - (w / 2.0 if mid else 0.0), at.y - 31.0 + (1.0 - a) * (-12.0 if mid else 12.0), w, 62.0)
	UiLook.nine(c, "ribbon", r, Color(1, 1, 1, a))
	var m := Vector2(r.position.x + 36.0, r.position.y + 29.0)
	for i in maxi(1, its.size()): UiLook.put(c, "ring", m + Vector2(45.0 * i, 0), 1.0, 0.0, Color(1, 1, 1, a))
	for i in its.size(): UiLook.draw_icon(c, its[i], m + Vector2(45.0 * i, 0), 31.0, Color(1, 1, 1, a))
	if its: pass
	elif q.has("feat"): UiFeat.sign_on(c, q.feat if q.feat else "high", m, 38.0, Color(1, 1, 1, a))
	elif q.done: UiLook.put(c, "seal", m, 0.92 * (1.0 + 0.5 * maxf(0.0, 1.0 - q.age * 4.0)), 0.0, Color(1, 1, 1, a))
	else: c.draw_texture_rect(UiLook.small("ask_new"), Rect2(m - UiLook.measure("ask_new") * 0.29 + Vector2(-0.3, -0.5), UiLook.measure("ask_new") * 0.58), false, Color(1, 1, 1, a))
	UiLook.spaced(c, over, Vector2(r.position.x + left + UiLook.spaced_width(over, 13, 1.4) / 2.0, r.position.y + 23.0), 13, 1.4, Color("e8c060", a))
	UiLook.write(c, title, Vector2(r.position.x + left, r.position.y + 44.0), 23, Color(UiLook.BRIGHT, a), UiLook.medium)

## What the quest gave, under its ribbon: a slot with the thing and how many, or in words what it opened.
func _gifts(c: Control, q: Dictionary) -> void:
	var l: Array = q.get("gifts", [])
	if l.is_empty(): return
	var a := smoothstep(0.0, 1.0, clampf(minf((q.age - 0.35) / 0.3, (q.long - q.age) / 0.6), 0.0, 1.0))
	var things := l.filter(func(g): return g.has("it"))
	var y := 126.0
	var wide := 0.0
	for g: Dictionary in things: wide += 74.0 + UiLook.wide(Play.ITEM[g.it].n, 20, UiLook.medium)
	var tall := 52.0 if things else 0.0
	var broad := wide
	for g: Dictionary in l:
		if not g.has("t"): continue
		tall += 28.0
		broad = maxf(broad, UiLook.wide(g.t, 21, UiLook.bold_italic) + 20.0)
	if a <= 0.0: return      # while the news waits (at Arnor's meal) its shadow alone stood there, an empty box (Robin, 2026-12-29)
	_pill.bg_color.a = 0.78 * a
	_pill.border_color.a = 0.40 * a
	_pill.shadow_color.a = 0.28 * a
	c.draw_style_box(_pill, Rect2((size.x - broad) / 2.0 - 14.0, y - 8.0, broad + 28.0, tall + 14.0))
	_pill.bg_color.a = 0.84
	_pill.border_color.a = 0.45
	_pill.shadow_color.a = 0.28
	var x := (size.x - wide) / 2.0 + 10.0
	for g: Dictionary in things:
		var b := Rect2(x, y, 44.0, 44.0)
		UiLook.nine(c, "slot", b, Color(1, 1, 1, a))
		UiLook.draw_icon(c, g.it, b.get_center(), 36.0, Color(1, 1, 1, a))
		if int(g.n) > 1: UiLook.write(c, str(int(g.n)), b.end - Vector2(4, 5), 16, Color(UiLook.BRIGHT, a), UiLook.bold, 1.0, 2.0)
		UiLook.write(c, Play.ITEM[g.it].n, Vector2(b.end.x + 9.0, b.get_center().y + 7.0), 20, Color(UiLook.BRIGHT, a), UiLook.medium, 0.0, 2.4)
		x += 74.0 + UiLook.wide(Play.ITEM[g.it].n, 20, UiLook.medium)
	if things: y += 52.0
	for g: Dictionary in l:
		if not g.has("t"): continue
		UiLook.write(c, g.t, Vector2(size.x / 2.0, y + 20.0), 21, Color("f4d98a", a), UiLook.bold_italic, 0.5, 2.6)
		y += 28.0

## A place come to, in the map's lettering.
func _place(c: Control) -> void:
	if UI.cards.is_empty(): return
	var q: Dictionary = UI.cards[0]
	var a := smoothstep(0.0, 1.0, clampf(minf(q.age / 0.7, (q.long - q.age) / 1.1), 0.0, 1.0))
	var size_ := 50 if q.t.length() <= 12 else 42
	var y := 214.0
	var ink := Color(0.10, 0.06, 0.035, 0.5 * a)
	for e in [13.0, 10.0, 7.5, 5.0]: UiLook.spaced(c, q.t, Vector2(size.x / 2.0, y + 1.5), size_, 9.0, Color(1, 1, 1, 0), UiLook.bold, e, Color(ink, 1.0), 0.075 * a)
	var w := UiLook.spaced(c, q.t, Vector2(size.x / 2.0, y), size_, 9.0, Color("fbeecb", a), UiLook.bold, 2.6, Color("2a180c", 0.9))
	var x := size.x / 2.0
	var half := clampf(w * 0.31, 90.0, 260.0)
	for l in [[4.4, ink], [1.6, Color("fbeecb", 0.9 * a)]]:
		c.draw_line(Vector2(x - half, y + 24), Vector2(x - 13, y + 24), l[1], l[0], true)
		c.draw_line(Vector2(x + 13, y + 24), Vector2(x + half, y + 24), l[1], l[0], true)
	c.draw_colored_polygon([Vector2(x, y + 15.5), Vector2(x + 8.5, y + 24), Vector2(x, y + 32.5), Vector2(x - 8.5, y + 24)], Color(ink, 0.8 * a))
	c.draw_colored_polygon([Vector2(x, y + 17.5), Vector2(x + 6.5, y + 24), Vector2(x, y + 30.5), Vector2(x - 6.5, y + 24)], Color("c84a34", a))
	if q.x:      # small letters on leaves need more than a rim: a soft shade as wide as they are
		var under := UiLook.wide(q.x, 28, UiLook.bold_italic)
		c.draw_texture_rect(_soft, Rect2(x - under / 2.0 - 70.0, y + 14.0, under + 140.0, 82.0), false, Color(1, 1, 1, a))
		UiLook.write(c, q.x, Vector2(x, y + 64), 28, Color("fff4d8", a), UiLook.bold_italic, 0.5, 2.8, Color("2a180c", 0.95))
