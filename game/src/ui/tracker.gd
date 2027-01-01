class_name UiTracker
extends RefCounted
## The quests he tracks, at the right of the screen under the small map, as in World of Warcraft (Robin, 2026-12-29): each with its number, its name and what it asks, with how far he has come.
## A line lights up for a moment when it has moved on. What he takes on stands first by itself (Robin, that night); he may let go of any.

const W := 268.0
const TOP := 306.0

static var _was := {}          ## what each line said last, and when it changed
static var _lit := {}
static var high := 0.0         ## how far down it reached, for the tests

static func shown() -> bool:
	return UI.is_open() in ["", "shop"] and UI.said.is_empty() and Main.it.view.shows == null and not Builder.board_open() and not (Quests.tracked() + Crafts.tracked()).is_empty()

## True while a line is lit and it must be drawn anew.
static func lit() -> bool: return _lit.values().any(func(t: float) -> bool: return UI.clock - t < 1.6)

## What stands under a quest's name: [[words, count, done]].
static func lines(id: String) -> Array:
	var p := UiLog.page(id)
	if UiLog.ready(p): return [["Go and tell %s" % p.giver, "", false]]
	return p.goals.map(func(g: Dictionary) -> Array: return [g.t, "%d/%d" % [mini(int(g.have), int(g.need)), int(g.need)] if g.has("need") else "", UiLog.met(g)])

## Dark in the middle and nothing at its edges.
static func _breath(c: Control, r: Rect2, soft: float) -> void:
	var X := [r.position.x - soft, r.position.x, r.end.x, r.end.x + soft]
	var Y := [r.position.y - soft, r.position.y, r.end.y, r.end.y + soft]
	var dark := func(i: int, j: int) -> Color: return Color(0.07, 0.05, 0.04, 0.30 if i in [1, 2] and j in [1, 2] else 0.0)
	for i in 3:
		for j in 3:
			var P := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]
			if (i == 0) == (j == 0) and i != 1 and j != 1 or i == 2 and j == 2: pass      # these corners are cut from the inner point outward as they stand
			else: P = [P[1], P[2], P[3], P[0]]
			for t: Array in [[P[0], P[1], P[2]], [P[0], P[2], P[3]]]:
				c.draw_polygon(PackedVector2Array(t.map(func(q: Array) -> Vector2: return Vector2(X[q[0]], Y[q[1]]))), PackedColorArray(t.map(func(q: Array) -> Color: return dark.call(q[0], q[1]))))

static func paint(c: Control) -> void:
	var x := c.size.x - 20.0 - W
	var y := TOP
	var L := Quests.tracked()
	var of_home := L.size()      # his own people's stand under the others, in a row of their own (Robin, 2027-01-01)
	L.append_array(Crafts.tracked())
	for i in L.size():
		var id: String = L[i]
		var giver := ""
		if i >= of_home:
			giver = UiLog.page(id).giver
			if i == of_home:
				_breath(c, Rect2(x + 6.0, y + 2.0, W - 12.0, 20.0), 30.0)
				UiLook.write(c, "At home", Vector2(x + 2.0, y + 17.0), 19, Color(UiLook.CREAM, 0.8), UiLook.italic, 0.0, 2.4)
				c.draw_line(Vector2(x + 8.0 + UiLook.wide("At home", 19, UiLook.italic), y + 12.0), Vector2(x + W, y + 12.0), Color(UiLook.GOLD, 0.45), 1.2, true)
				y += 29.0
		var rows := lines(id)
		var title: Array = UiMini._broken(UiLog.page(id).title, W - 34.0, 21, UiLook.bold)
		var broken: Array = rows.map(func(r: Array) -> Array: return UiMini._broken(r[0], W - 52.0 - (UiLook.wide(r[1], 18, UiLook.bold) + 8.0 if r[1] else 0.0), 18, UiLook.medium))
		var tall: float = title.size() * 24.0 + broken.reduce(func(n: int, b: Array) -> int: return n + b.size(), 0) * 21.0
		# a dark breath behind the letters, so that they stand clear of snow and sky
		_breath(c, Rect2(x + 6.0, y + 2.0, W - 12.0, tall - 6.0), 30.0)
		if giver == "": UiAreas.boss(c, Vector2(x + 13.0, y + 12.0), i + 1, Whither.ready_for(id), 0.72 if Whither.ready_for(id) else 0.86)
		elif UI.face(giver): UiLook.picture(c, UI.face(giver), Vector2(x + 13.0, y + 11.0), 34.0)
		else: UiLook.put(c, "quest_boss", Vector2(x + 13.0, y + 12.0), 0.86)
		for l: String in title:
			UiLook.write(c, l, Vector2(x + 34.0, y + 19.0), 21, UiLook.GOLD, UiLook.bold, 0.0, 2.6)
			y += 24.0
		for k in rows.size():
			var r: Array = rows[k]
			var key := "%s.%d" % [id, k]
			var now := "%s%s" % [r[1], r[2]]
			if _was.has(key) and _was[key] != now: _lit[key] = UI.clock
			_was[key] = now
			var glow := clampf(1.0 - (UI.clock - _lit.get(key, -9.0)) / 1.6, 0.0, 1.0)
			var own: Color = Color(UiLook.CREAM, 0.62) if r[2] else UiLook.CREAM
			own = own.lerp(Color("ffe27a"), glow)
			if r[2]: c.draw_polyline(PackedVector2Array([Vector2(x + 36.0, y + 11.0), Vector2(x + 40.0, y + 15.5), Vector2(x + 47.0, y + 5.5)]), own, 2.2, true)
			else: c.draw_circle(Vector2(x + 41.0, y + 11.0), 2.4, own, true, -1.0, true)
			for j in broken[k].size():
				UiLook.write(c, broken[k][j], Vector2(x + 52.0, y + 16.5), 18, own, UiLook.medium, 0.0, 2.3)
				if j == 0 and r[1]: UiLook.write(c, r[1], Vector2(x + W, y + 16.5), 18, own, UiLook.bold, 1.0, 2.3)
				y += 21.0
		y += 15.0
	high = y
