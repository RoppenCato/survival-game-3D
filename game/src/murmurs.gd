class_name Murmurs
extends RefCounted
## What people say in passing, to each other and not to him: at the well, over the pot, by the fire (game/text/life.json, the words are Lorne, LD's; how it is read: studios/lore/life.md). It is overheard, never asked for:
## one line small over the speaker's head, only within NEAR metres, never two at once, a good while between, never while he talks, fights, builds or has a board open (the numbers and the manner are mine).
## Who is about what is told by their errands (`key` in src/acts.gd); what has been said in a village is not said again there before the rest has been.

const NEAR := 9.0
const GAP := [25.0, 40.0]          ## seconds from the end of one talk to the next
const PAIR := 4.6                  ## who stands so near another is spoken with
const AT := {"water": "well", "net": "nets", "split": "wood", "smith": "smithy", "tool": "smithy", "stall": "stall", "sell": "stall", "wares": "stall", "mow": "hay", "rake": "hay", "hay": "hay", "meal": "supper", "fireside": "fire", "fire_whittle": "fire",
	"fire_comb": "fire", "keeps_shop": "stall", "wash": "wash", "pot": "pot", "supper": "supper", "sun": "sun", "jetty": "nets", "tale": "fire", "dye": "wash", "tafl": "board", "dice": "board", "glima": "wrestling", "cheer": "onlookers"}      ## errand: situation
const ALIKE := ["wash", "nets", "hay", "supper", "fire", "rain", "greeting"]      ## where both are at the same; in all others b is he whose work it is, and a who comes by
const STILL := ["jarl", "lady", "captain", "priest"]      ## they are spoken of

static var who: Folk.Soul = null   ## who says something just now (his name makes way for it: src/ui/names.gd)
static var rect := Rect2()         ## and where on the glass it stands
static var _to: Folk.Soul = null   ## to whom
static var _lines: Array = []      ## what is still to be said, by turns
static var _said := ""
static var _t := 0.0
static var _due := 8.0
static var _rain := 0.0            ## seconds since it began to rain or snow, for so long as anybody speaks of it
static var _order := {}            ## "voice.situation": [the day it was drawn by lot, what is left to say in that order]
static var _glass: UiSlate
static var _up := 0.0              ## how far what it stands over has pushed it up
static var _drawn := 0.0           ## and when in the line that was last looked at

## Whether these two are in the middle of a talk one can hear, and who of them speaks.
static func between(a: Folk.Soul, b: Folk.Soul) -> bool: return who != null and (who == a and _to == b or who == b and _to == a)
static func other(q: Folk.Soul) -> Folk.Soul: return _to if who == q else who if _to == q else null

static func forget() -> void:
	who = null
	_to = null
	_lines = []
	rect = Rect2()

static func _hush() -> bool:
	return Play.talk != null or UiSays.busy() or not UI.it or UI.is_open() != "" or Builder.on or Raid.here != "" or not UI.quest_news.is_empty() or Rite.quiet() or Ch1.riting() or not UI.choices.get("talks", true)

static func tick(dt: float) -> void:
	_rain = _rain + dt if Weather.sheltered() else 0.0
	if who:
		_t += dt
		if _hush(): return _ends(8.0)
		if not is_instance_valid(who.fig) or who.v == null or who.d > NEAR + 5.0 or who.talk: return _ends()      # gone out of hearing: another is no nearer for that (children at play ran off every eight seconds, and each time one began anew)
		if _t > _lasts() + 0.35: _next()
		if _glass:
			_glass.visible = who != null and _t < _lasts()
			if _glass.visible: _glass.queue_redraw()
		return
	_due -= dt
	if _due > 0.0: return
	var near := []
	for v in Folk._places: if v.on: for q in v.who: if q.d < NEAR + PAIR: near.append(q)
	if near.is_empty() or _hush():
		_due = 1.0
		return
	var hunted := Fight.hunted()
	if not hunted: _begins(near)
	if who == null: _due = 0.35 if not hunted else 5.0      # a nod in passing is over in a second

static func _lasts() -> float: return 1.7 + 0.05 * _said.length()

static func _ends(wait := -1.0) -> void:
	forget()
	if _glass: _glass.visible = false
	_due = wait if wait > 0.0 else randf_range(GAP[0], GAP[1])

## The next line of it, by the other one if there is one.
static func _next() -> void:
	if _lines.is_empty(): return _ends()
	_said = _lines.pop_front()
	_t = 0.0
	if _to:
		var a := who
		who = _to
		_to = a

# ---------------------------------------------------------------- who says what

static func _begins(near: Array) -> void:
	var L := near.duplicate()
	L.shuffle()
	for q: Folk.Soul in L:
		if q.d > NEAR or q.talk or q.role in STILL or q.spot and q.spot.bed != null and q.st == "stay" or Houses.between(Main.it.hero.p.x, Main.it.hero.p.z, q.x, q.z, q.y) or _behind_him(q): continue
		var k := _about(q)
		if k == "": continue
		var p := _with(q, k, near)
		if p and _behind_him(p): p = null
		if k != "greeting" and k != "rain" and not q.more.has("child") and randf() < 0.2 and not _voice(q) in Text.file("life").season.alone: k = Sky3.season
		var s: Variant = _draw(_voice(q), k, p != null)
		if s == null: continue
		if s is Array:
			_lines = s.duplicate()
			var first := p if not k in ALIKE or randf() < 0.5 else q      # a begins
			_to = first
			who = q if first == p else p      # _next turns them about
			_next()
		else:
			_lines = []
			_said = s
			_t = 0.0
			who = q
			_to = p
		if _glass == null or not is_instance_valid(_glass): _glass = UiSlate.on(Main.it.hud.world, _write)
		return

## Whether the hero's own back hides him: what he said would stand over the hero's head, as if it were his.
static func _behind_him(q: Folk.Soul) -> bool:
	var hud: Hud = Main.it.hud
	var him: Variant = hud._taken(Main.it.hero.p, 1.85) if Main.it.hero.fig.visible else null
	var at: Variant = hud.seen(Vector3(q.x, q.y + (1.0 if q.sits else 1.5) * q.fig.size, q.z))
	return him != null and at != null and (him as Rect2).grow_individual(12, 40, 12, 0).has_point(at) and hud.cam.global_position.distance_to(Vector3(q.x, q.y, q.z)) > hud.cam.global_position.distance_to(Main.it.hero.p)

## What he is about, as the words have it.
static func _about(q: Folk.Soul) -> String:
	if q.more.has("child"):      # they have words of their own (children.say), and call them out as they run
		return "" if q.e == null else "play" if q.e.fellow else "blade" if q.e.act == "in" else "bed" if q.e.act == "home" and Play.S.day.t > 19.0 else ""
	if q.by_t > 0.6 and q.by and q.st == "walk": return "greeting"
	if _rain > 1.0 and _rain < 24.0: return "rain"
	if q.e == null: return ""
	if q.e.act == "take_in" and _rain > 0.0: return "washing-in"
	if q.post and q.role in ["guard", "gateman"]: return "watch"
	if not q.e.here or q.e.act == "": return ""
	var host := q.e
	if q.e.act == "word" and q.e.mate: host = q.e.mate      # it is said of what the other one is at
	if host.act in ["water", "wash", "pot"] and host.place.is_ in ["pour", "door", "line", "bed"]: return ""
	return AT.get(host.act, Sky3.season if q.e.mate else "")

## Somebody he may say it to: whom he stands with, or who is close by.
static func _with(q: Folk.Soul, k: String, near: Array) -> Folk.Soul:
	if k == "greeting": return q.by
	if q.e and q.e.fellow: return q.e.fellow.who
	if q.e and q.e.mate: return q.e.mate.who
	var best: Folk.Soul = null
	var m := PAIR
	for o: Folk.Soul in near:
		if o == q or o.talk or o.more.has("child") != q.more.has("child") or o.role in STILL or absf(o.y - q.y) > 1.2: continue
		var d := Vector2(o.x - q.x, o.z - q.z).length()
		if d < m and (not k in ALIKE or k == "rain" or _about(o) == k):
			m = d
			best = o
	return best

static func _voice(q: Folk.Soul) -> String:
	if Waters.at_home(): return "home" if q.v.p.get("role") == "big" else "hamlet" if q.v.p.get("role") == "hamlet" else ""
	if q.v.p.get("key") == "skuggaby" or Waters.now == "north": return "north"
	return "town" if q.v.p.get("role") == "town" else "south" if Waters.now == "south" else ""

## The next of what is said there about that: a line, or a talk if there is somebody to talk with; null if nothing fits.
static func _draw(voice: String, k: String, two: bool) -> Variant:
	var L: Dictionary = Text.file("life")
	var from: Dictionary = L.season if L.season.has(k) else L.children.say if L.children.say.has(k) else L.talk
	if not from.has(k): return null
	var R: Dictionary = from[k]
	var own: Array = R.get(voice, [])
	var alone: bool = voice in R.get("alone", []) or from == L.season and voice in L.season.get("alone", [])
	var id := voice + "." + k
	var day := int(Play.S.day.n)
	if not _order.has(id) or _order[id][1].is_empty() or day > _order[id][0] + 3:      # who is alone has few to choose among: rather silent for a while than the same again
		var all: Array = own.duplicate() if alone else own + R.get("all", [])
		all = all.filter(func(s: Variant) -> bool: return not s is String or not s.begins_with("(") or s.begins_with("(%s)" % Sky3.season)).map(func(s: Variant) -> Variant: return s.get_slice(") ", 1) if s is String and s.begins_with("(") else s)      # some are for one season only
		all.shuffle()
		_order[id] = [day, all]
	var left: Array = _order[id][1]
	for i in left.size(): if two or left[i] is String: return left.pop_at(i)
	return null

## What a child says to him who speaks to it, as Ch1.words has it.
static func to_him(q: Folk.Soul) -> Array: return [[_draw(_voice(q), "to_him", false)], Callable()]

# ---------------------------------------------------------------- on the glass

static func _write(c: Control) -> void:
	if who == null: return
	var a := smoothstep(0.0, 1.0, clampf(minf(_t / 0.25, (_lasts() - _t) / 0.5), 0.0, 1.0)) * (1.0 - smoothstep(NEAR, NEAR + 4.0, who.d))
	var cam: Camera3D = Main.it.cam
	var over := Vector3(who.x, who.y + (1.50 if who.sits else 2.04) * who.fig.size, who.z)
	rect = Rect2()
	if (cam.global_transform.affine_inverse() * over).z > -0.4: return
	var at := cam.unproject_position(over)
	var w := UiLook.wide(_said, 22, UiLook.medium)
	if at.x < -40.0 or at.x > c.size.x + 40.0 or at.y < 0.0 or at.y > c.size.y: return
	at.x = clampf(at.x, w / 2.0 + 44.0, c.size.x - w / 2.0 - 44.0)
	# over what E does and over a name, and beside the little map and what the quest asks: two writings never lie on each other
	var hud: Hud = Main.it.hud
	if hud.mini.visible: at.x = minf(at.x, c.size.x - (300.0 if at.y < 306.0 else UiTracker.W + 44.0 if hud.tracker.visible and at.y < UiTracker.high + 30.0 else 0.0) - w / 2.0 - 12.0)
	var there: Array = hud.names.shown.filter(func(q: Dictionary) -> bool: return q.a > 0.05 and q.who != who).map(func(q: Dictionary) -> Rect2: return q.r)
	if hud.hint is Dictionary: there.append(hud.stood)
	var up := at.y
	for turn in 3: for r: Rect2 in there: if r.size.x > 0.0 and r.grow(3.0).intersects(Rect2(at.x - w / 2.0 - 8.0, at.y - 24.0, w + 16.0, 32.0)): at.y = r.position.y - 13.0
	_up = move_toward(_up, up - at.y, (_t - _drawn) * 260.0) if _t > _drawn and _drawn > 0.0 else up - at.y      # it glides there
	_drawn = _t
	at.y = up - _up
	at.y = maxf(at.y, 70.0)
	rect = Rect2(at.x - w / 2.0 - 8.0, at.y - 24.0, w + 16.0, 32.0)
	c.draw_texture_rect(Main.it.hud._soft, Rect2(at.x - w / 2.0 - 54.0, at.y - 36.0, w + 108.0, 58.0), false, Color(1, 1, 1, a * 0.72))
	UiLook.write(c, _said, at, 22, Color(UiLook.CREAM, a * 0.96), UiLook.medium, 0.5, 2.4)
