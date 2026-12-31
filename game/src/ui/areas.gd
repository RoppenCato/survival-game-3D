class_name UiAreas
extends RefCounted
## The ground a tracked quest leads to (whither.gd), on both maps: a wash of gold laid over the land inside a pen's ragged line, as a finger drawn round it, broken where he has not been;
## in the middle the quest's number, the same as beside it at the side of the screen (tracker.gd). With the pointer on it a card tells what the quest is and what it still needs.

const N := 44
const INK := Color("4a2410")
const GOLD := Color("ffc93c")

## Everything he tracks: [{id, n (from 1), ready, areas}], in the order it stands at the side.
static func tracked() -> Array:
	var o := []
	for id: String in Quests.tracked(): o.append(_one(id, o.size() + 1))
	return o

static func _one(id: String, n: int) -> Dictionary: return {"id": id, "n": n, "ready": Whither.ready_for(id), "areas": Whither.areas(id)}

## Its line on the ground, in metres: never a round, and always the same for the same quest.
static func outline(a: Dictionary, id: String) -> PackedVector2Array:
	var o := PackedVector2Array()
	var h := float(hash(id) % 628) / 100.0
	for i in N:
		var t := TAU * i / N
		o.append(Vector2(a.x, a.z) + Vector2.from_angle(t) * a.r * (1.0 + 0.055 * sin(t * 2.0 + h) + 0.040 * sin(t * 3.0 + h * 2.3) + 0.018 * sin(t * 7.0 + h * 3.1)))
	return o

## P: its line on the glass. inside: what may be drawn on (the small map's round), or none.
static func wash(c: Control, P: PackedVector2Array, known: bool, over := false, k := 1.0, inside := PackedVector2Array(), faint := 1.0) -> void:
	var parts: Array = Geometry2D.intersect_polygons(P, inside) if inside else [P]
	for q: PackedVector2Array in parts: _fill(c, q, Color(GOLD, (0.40 if over else 0.24) * faint))
	var line := P.duplicate()
	line.append(P[0])
	var bits: Array = [line] if known else range(0, P.size(), 4).map(func(i: int) -> PackedVector2Array: return line.slice(i, i + 4))
	if inside:
		var o := []
		for q: PackedVector2Array in bits: o.append_array(Geometry2D.intersect_polyline_with_polygon(q, inside))
		bits = o
	for q: Array in [[7.0 * k, Color("ffe08a", 0.34 if over else 0.22)], [2.6 * k, Color(INK, 0.92)], [1.1 * k, Color("f6c650", 0.95)]]:
		for p: PackedVector2Array in bits: if p.size() > 1: c.draw_polyline(p, q[1], q[0], true)

## Where the ground only just reaches into the small map's round, what is left of it can be a sliver with no inside, or with two corners on one spot: that is not filled.
static func _fill(c: Control, q: PackedVector2Array, col: Color) -> void:
	var o := PackedVector2Array()
	for p in q: if o.is_empty() or o[-1].distance_squared_to(p) > 0.04: o.append(p)
	if o.size() > 3 and o[0].distance_squared_to(o[-1]) < 0.04: o.remove_at(o.size() - 1)
	if o.size() > 2 and Geometry2D.triangulate_polygon(o).size(): c.draw_colored_polygon(o, col)

## A quest's number on its gilded boss; when all is done, the mark of one who waits to hear it.
static func boss(c: Control, at: Vector2, n: int, ready: bool, k := 1.0) -> void:
	if ready:
		UiLook.put(c, "quest_done", at, k)
		return
	UiLook.put(c, "quest_boss", at, k)
	UiLook.write(c, str(n), at + Vector2(0, 6.4 * k), int(19 * k), Color("2a180c"), UiLook.bold, 0.5, 1.4 * k, Color("ffe9a8", 0.55))

## What the card says of them, one after another: what the quest is, what it needs and how far it has come, and whom it is for.
static func card(ids: Array) -> Dictionary:
	var o := {}
	for id: String in ids:
		var p := UiLog.page(id)
		var L := []
		if o:
			o.lines.append_array([["", UiLook.INK], [p.title, UiLook.RUBRIC]])
		else: o = {"name": p.title, "sub": p.text, "lines": []}
		for g: Dictionary in p.goals:
			var words: String = g.t + ("  %d/%d" % [mini(int(g.have), int(g.need)), int(g.need)] if g.has("need") else "")
			L.append([words, UiLook.SOFT if UiLog.met(g) else UiLook.INK])
		if UiLog.ready(p): L.append(["Go and tell %s" % p.giver, UiLook.RUBRIC])
		elif p.giver: L.append(["For %s" % p.giver + (", %s" % p.place if p.place else ""), UiLook.SOFT])
		o.lines.append_array(L)
	return o
