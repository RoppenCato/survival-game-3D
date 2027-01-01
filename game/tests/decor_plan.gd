extends RefCounted
## A house with a yard round it, and in it every form of every tile of the tab "Decorations", each laid where he would have it by looking at the place (decor_look.gd, decor_test.gd). b is a bot with the helpers of beams_look.gd.

## [the form, its look, where he stands, where he looks, turned so]: x to the right along the south gable, z towards who looks at it; the floor is at nought.
const HOME := [
	# on the gable
	["frame", 0, Vector3(-1, 0, 7), Vector3(-1, 1.4, 4)], ["hood", 3, Vector3(-7, 0, 1), Vector3(-4, 1.6, 1)], ["boxA", 0, Vector3(3, 0, 7), Vector3(3, 0.8, 4)], ["boxB", 0, Vector3(-3, 0, 7), Vector3(-3, 0.8, 4)],
	["wreath", 0, Vector3(1, 0, 7), Vector3(0.75, 1.75, 4)], ["tubA", 0, Vector3(0.2, 0, 6.5), Vector3(0.45, -0.25, 4.5)], ["tubB", 0, Vector3(-2, 0, 6.5), Vector3(-2.0, -0.25, 4.6)], ["hung", 1, Vector3(1, 0, 9), Vector3(1, 3.9, 4)],
	["lampW", 0, Vector3(1, 0, 6.5), Vector3(1.75, 1.75, 4)],
	# along the west side, under the eaves
	["stackA", 0, Vector3(-7, 0, -3), Vector3(-4, 0.6, -3)], ["stackA", 0, Vector3(-7, 0, -1), Vector3(-4, 0.6, -1)], ["stackB", 0, Vector3(-7, 0, 1), Vector3(-4, 0.6, 1)], ["casks", 0, Vector3(-7, 0, 3), Vector3(-4, 0.4, 3)],
	["pikeW", 0, Vector3(-7, 0, -2), Vector3(-4, 1.9, -2)],
	# and the east
	["woodbine", 0, Vector3(7, 0, 3), Vector3(4, 1.2, 3)], ["hops", 0, Vector3(7, 0, -3), Vector3(4, 1.2, -3)], ["benchB", 0, Vector3(7, 0, 1), Vector3(4, 0.3, 1)], ["rackW", 0, Vector3(7, 0, 1), Vector3(4, 1.75, 1)], ["boxA", 0, Vector3(7, 0, -1), Vector3(4, 0.8, -1)],
	# within
	["weave", 0, Vector3(-2, 0, -1.4), Vector3(-2, 2.0, -4)], ["benchW", 0, Vector3(-2, 0, -1.4), Vector3(-2, 0.5, -4)], ["clothB", 0, Vector3(2, 0, -1.4), Vector3(2, 2.0, -4)], ["benchB", 0, Vector3(2, 0, -1.4), Vector3(2, 0.5, -4)],
	["bowlW", 0, Vector3(0, 0, -1.4), Vector3(0, 1.75, -4)], ["bannerA", 0, Vector3(-2.6, 0, -0.1), Vector3(-4, 1.25, -1.0)], ["pegs", 0, Vector3(-1.6, 0, 3), Vector3(-4, 1.25, 3)], ["hung", 0, Vector3(-1, 0, 9), Vector3(-1, 3.6, 4)],
	["tools", 0, Vector3(1.8, 0, -2.2), Vector3(3.6, 0, -2.2)], ["shelfB", 0, Vector3(1.6, 0, 3), Vector3(4, 1.75, 3)], ["sacks", 0, Vector3(1.6, 0, 3), Vector3(3.4, 0, 3.2)], ["toolsW", 0, Vector3(1.6, 0, 2), Vector3(4, 1.75, 1)],
	["shelfP", 0, Vector3(1.6, 0, -2.6), Vector3(4, 1.75, -2.75)], ["clothC", 0, Vector3(1, 0, 1.6), Vector3(1, 1.5, 4)], ["copperLamp", 0, Vector3(1.6, 0, 1.6), Vector3(2.0, 1.75, 4)], ["bannerB", 0, Vector3(-1.6, 0, -2.6), Vector3(-4, 1.25, -2.75)],
	["dishA", 0, Vector3(0, 0, 1.5), Vector3(-0.35, 0.8, 0.0)], ["lampT", 0, Vector3(0, 0, 1.5), Vector3(0.6, 0.8, 0.0)], ["dishB", 0, Vector3(3.0, 0, 1.7), Vector3(3.3, 0.6, 0.0)],
	["onions", 0, Vector3(-3, 0, 2.6), Vector3(-3, 2.75, 1)], ["herbsO", 0, Vector3(-1.5, 0, 2.6), Vector3(-1.25, 2.75, 1)], ["hams", 0, Vector3(1, 0, 2.6), Vector3(1.25, 2.75, 1)], ["lampO", 0, Vector3(0, 0, 2.6), Vector3(0, 2.75, 1)],
	["potO", 0, Vector3(0, 0, 0.5), Vector3(0.75, 2.75, -1)], ["bowlO", 0, Vector3(0, 0, 0.5), Vector3(-1.0, 2.75, -1)], ["mat", 0, Vector3(1.4, 0, 0.4), Vector3(1.2, 0, 2.6)], ["rug", 0, Vector3(0, 0, -0.6), Vector3(0, 0, -2.3), PI / 2.0], ["bearRug", 0, Vector3(-0.6, 0, 2.2), Vector3(-2.7, 0, 2.7), PI / 2.0],
	["lampT", 0, Vector3(1.5, 0, 0.4), Vector3(3.6, 0, -1.2)],
	# the yard
	["whites", 0, Vector3(-1, 0, 8), Vector3(-2.0, -0.25, 6.2), PI / 2.0], ["whites", 0, Vector3(-1, 0, 8), Vector3(0.0, -0.25, 6.2), PI / 2.0], ["whites", 0, Vector3(-1, 0, 11), Vector3(-2.0, -0.25, 8.2), PI / 2.0], ["whites", 0, Vector3(-1, 0, 11), Vector3(0.0, -0.25, 8.2), PI / 2.0],
	["postH", 0, Vector3(-1, 0, 12.5), Vector3(-2.2, -0.25, 9.8), 0.0], ["prowP", 0, Vector3(-1, 0, 12.5), Vector3(0.2, -0.25, 9.8), 0.0], ["poleA", 0, Vector3(5, 0, 11), Vector3(5.6, -0.25, 8.6), 0.0], ["poleB", 0, Vector3(-7, 0, 11), Vector3(-7.2, -0.25, 8.6), 0.0],
	["kale", 0, Vector3(3, 0, 10), Vector3(2.4, -0.25, 7.6), 0.0], ["herbs", 0, Vector3(3, 0, 12), Vector3(2.4, -0.25, 9.4), 0.0], ["plot", 0, Vector3(-4, 0, 11), Vector3(-4.6, -0.25, 8.2), 0.0], ["rose", 0, Vector3(6.5, 0, 7.5), Vector3(5.2, -0.25, 5.2)],
	["patch", 0, Vector3(4, 0, 8), Vector3(4.6, -0.25, 6.6)], ["juniper", 0, Vector3(-5, 0, 8), Vector3(-5.4, -0.25, 5.4)], ["bedA", 0, Vector3(3, 0, 7), Vector3(3.0, -0.25, 4.7)], ["lampP", 0, Vector3(-1, 0, 13), Vector3(1.2, -0.25, 11.2)],
	["taflB", 0, Vector3(9, 0, 8.6), Vector3(9, 0.5, 7.0)], ["runeT", 0, Vector3(7, 0, 13), Vector3(7.4, -0.25, 11.0), 0.0], ["skullP", 0, Vector3(-7, 0, 14), Vector3(-6.4, -0.25, 11.6), 0.0],
	["runeS", 0, Vector3(-3, 0, 13), Vector3(-3.6, -0.25, 11.0), 0.0], ["dryF", 0, Vector3(-9, 0, 1), Vector3(-7.4, -0.25, -0.6), PI / 2.0], ["dryH", 0, Vector3(-9, 0, 4), Vector3(-7.6, -0.25, 2.6), PI / 2.0], ["wash", 0, Vector3(10, 0, 3), Vector3(8.4, -0.25, 1.6), PI / 2.0], ["skeps", 0, Vector3(10, 0, -2), Vector3(8.2, -0.25, -3.0), PI / 2.0],
	["prop", 0, Vector3(-7, 0, -4), Vector3(-4, 1.4, -4)], ["prop", 2, Vector3(7, 0, 4), Vector3(4, 1.4, 4)]]

var b: Variant

func _init(bot: Variant) -> void: b = bot

func walls() -> void:
	b.floors("floorP", -4, 4, -4, 4)
	b.room("wall", -4, 4, -4, 4, {Vector2i(-1, 4): "door", Vector2i(3, 4): "window", Vector2i(-3, 4): "window", Vector2i(4, -1): "window", Vector2i(-4, 1): "window"})
	b.roof("roof", -4, 4, -4, 4, b.W)
	for z: int in [-4, 4]: for x: int in [-1, 1, -3, 3]: b.put("wall" if absi(x) == 1 else "gable", x, b.W, z, 0.0 if x >= 0 else PI)      # the walls first: a gable fills all that is left of its half (Fit._fill)
	for z: int in [-4, 4]: for s: int in [-1, 1]: b.put("gable", s, b.W + 2.0, z, 0.0 if s > 0 else PI)
	b.timbers(-4, 4, -4, 4)
	for z: int in [-1, 1]:
		for x: int in [-2, 2]: b.put("post", x, 0, z)
		for x: int in [-3, -1, 1, 3]: b.put("beam", x, b.W, z)
	b.put("table", 0.0, 0, 0.0)
	b.put("chest", 3.3, 0, 0.0, -PI / 2.0)
	b.put("elmTable", 9.0, -0.25, 7.0)

## The ghost of a form as he would have it who stands there and looks so.
func ghost(q: Array) -> Snap.Ghost:
	Decor.take(q[0], q[1])
	var him: Vector3 = b.O + q[2]
	him.y = maxf(Build.deck(him.x, him.z, b.O.y + 0.3), Land.height(him.x, him.z))
	var o := him + Vector3(0, 1.65, 0)
	var d: Vector3 = (b.O + q[3] - o).normalized()
	var at := Build.look(o, d, him, 9.0)
	return Decor.aim(Decor.tile_of(q[0]), at, o, d, him, q[4] if q.size() > 4 else null, false, null, null)

func lay(q: Array) -> Build.Piece:
	var g := ghost(q)
	if g.k != q[0] or g.taken or g.h <= 0.0:
		b.say("!! %s, looked for at %s: %s at %s%s, %s" % [q[0], q[3], g.k, (g.at() - b.O).snapped(Vector3.ONE * 0.01), " taken" if g.taken else "", Decor.why(g, Decor.tile_of(q[0]))])
		return null
	var p := Build.place(g.k, g.x, g.y, g.z, g.a, 0, g.cut, g.v)
	if p == null: b.say("!! %s: nothing holds it" % q[0])
	elif b.main.args.has("why"): b.say("   %s %d: %s turned %.2f" % [p.k, p.v, (p.at - b.O).snapped(Vector3.ONE * 0.01), p.a])
	return p

func dress() -> int:
	var n := 0
	for q: Array in HOME: n += int(lay(q) != null)
	b.say("%d of %d laid" % [n, HOME.size()])
	return n
