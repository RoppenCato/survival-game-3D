class_name UiNumbers
extends Control
## What a blow of his took, in numbers that spring up beside the one it met (Robin, 2026-12-30: "I also want there to be numbers when doing damage, so you can see how much damage you do. I think
## that was in the 2D version."). As there: they pop, rise and fade in under a second; how they look here is mine. Bone for a blow, larger for a heavy one, gold where it bit deeper than it
## would have (one who stands open, one who has not seen him, an arrow in the right place), small and pale for what is left of a sweep, orange for what burns. Only his own: what his fellows do is not told.
## They stand beside a head and go with it, first on the side the blade goes to, clear of him, of everybody's health and of each other. A shield that holds gives none: nothing came through.
## Foe.hurt and the trolls' own call dealt(), Fight what he takes himself (choices.numbers: "dealt", "both", "none").

const LIFE := 0.95
const HIGH := 2.0               ## no higher over the ground than this
const RISE := 78.0              ## units it goes up in that time
const KIND := {                 ## size, colour, how it pops, how much of it is seen
	"blow": [31, Color("f8ecce"), 0.5, 1.0],
	"big": [40, Color("fff3d2"), 0.8, 1.0],
	"deep": [42, Color("ffcb4d"), 0.9, 1.0],
	"part": [23, Color("ddd0b2"), 0.3, 0.85],
	"fire": [24, Color("ff9d45"), 0.3, 0.95],
	"taken": [31, Color("ff7560"), 0.5, 1.0],
	"stopped": [23, Color("c3ccd8"), 0.3, 0.9],
}

static var list: Array = []      ## {who, p: where in the world, tall: so far over its feet, s: what it says, k, t, side, up and out: moved so far, clear of what stands there, v}
static var shown: Array = []     ## what stood on the glass in the last picture, for the tests: {who, k, v, r}

var _had := false
var _dt := 0.0

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

## A blow of his has taken d from b. deep: it bit more than such a blow does; o.tell says what else it was (big, deep, part, fire).
static func dealt(b: Foe, d: float, o: Dictionary, deep := false) -> void:
	if not b.by_him or UI.choices.numbers == "none": return
	d = minf(d, maxf(1.0, b.most))      # what is only meant to kill says what there was to take
	if d < 0.05: return
	var k: String = o.get("tell", "blow")
	if deep and k in ["blow", "big"]: k = "deep"
	var cam: Camera3D = Main.it.cam
	var side := 0.0
	if o.has("along") and cam: side = signf((o.along as Vector3).dot(cam.global_basis.x))
	_add(b, b.p, minf(float(b.K.get("top", b.K.get("tall", 1.6))) * 0.86, HIGH), d, k, side)      # beside a troll it stands where he strikes, not up by its head

## What came through to him.
static func taken(d: float, stopped := false) -> void:
	if UI.choices.numbers != "both" or d < 0.05: return
	var h: Hero = Main.it.hero
	_add(h, h.p, 1.62, d, "stopped" if stopped else "taken", 1.0)

static func _add(who: Object, p: Vector3, tall: float, d: float, k: String, side: float) -> void:
	var id := who.get_instance_id()
	var last: Variant = null
	for q: Dictionary in list: if q.who == id and q.t < 0.45: last = q
	if last and k == "fire" and last.k != "fire": side = -last.side
	elif last: side = -last.side if side == 0.0 or last.t < 0.12 else side
	if side == 0.0: side = 1.0
	list.append({"who": id, "p": p, "tall": tall, "s": str(maxi(1, roundi(d))), "k": k, "t": 0.0, "side": side, "up": 0.0, "out": 0.0, "v": d})
	if list.size() > 24: list.pop_front()

func tick(dt: float, there: bool) -> void:
	_dt = dt
	for q: Dictionary in list: q.t += dt
	list = list.filter(func(q: Dictionary) -> bool: return q.t < LIFE * (1.2 if q.k in ["big", "deep"] else 1.0))
	visible = there
	if list.size() or _had: queue_redraw()
	_had = list.size() > 0

func _draw() -> void:
	shown = []
	var cam: Camera3D = Main.it.cam
	var hud: Hud = UI.it.hud
	var him: Variant = hud._taken(Main.it.hero.p, 1.75) if Main.it.hero.fig.visible else null
	var fixed: Array[Rect2] = []      # everybody's health and the signs over their heads: what stands there already
	fixed.append_array(hud.foe_bars)
	for q: Dictionary in UiSides.shown:
		fixed.append(q.r)
		if q.has("text"): fixed.append(q.text)
	var taken_: Array[Rect2] = []
	# the newest first: it has the best place, and what is older goes up out of its way
	for i in range(list.size() - 1, -1, -1):
		var q: Dictionary = list[i]
		var who: Object = instance_from_id(q.who)
		if who is Hero or who is Foe and (who as Foe).alive: q.p = who.p      # it goes with the one it is told of; where he fell it stays
		var p: Vector3 = q.p + Vector3(0, q.tall, 0)
		if cam.is_position_behind(p): continue
		var deep := -(cam.global_transform.affine_inverse() * p).z
		if deep > 60.0: continue
		var one := size.y / 2.0 / tan(deg_to_rad(cam.fov / 2.0)) / maxf(0.6, deep)      # a metre there
		var K: Array = KIND[q.k]
		var life := LIFE * (1.2 if q.k in ["big", "deep"] else 1.0)
		var u: float = q.t / life
		var k := clampf(9.0 / maxf(1.0, deep), 0.72, 1.1)
		var go := 1.0 - pow(1.0 - u, 2.4)
		var s := cam.unproject_position(p)
		var wide := UiLook.wide(q.s, K[0], UiLook.bold) * k
		var broad: float = clampf(who.K.r * 0.85, 0.42, 1.3) if who is Foe else 0.42      # so far from his middle to his side
		s.x += q.side * (clampf(broad * one, 50.0, 300.0) + wide * 0.5 + 16.0 * go)
		s.y -= RISE * k * go
		s = s.clamp(Vector2(60, 70), size - Vector2(60, 190))
		var r := Rect2(s.x - wide / 2.0 - 3.0, s.y - K[0] * k * 0.78, wide + 6.0, K[0] * k * 0.92)
		if him and not who is Hero and r.intersects(him):      # low beasts are hidden behind him: beside him then
			var to: float = (him.end.x + 5.0 if q.side > 0.0 else him.position.x - 5.0 - r.size.x) - r.position.x
			s.x += to
			r.position.x += to
		# past a sign it goes outward, and from the start, so that it does not leap aside when it comes up to it
		var out_ := 0.0
		var way := Rect2(r.position + Vector2(-16.0 * (1.0 - go) if q.side < 0.0 else 0.0, -RISE * k * (1.0 - go)), r.size + Vector2(16.0 * (1.0 - go), RISE * k))
		for t: Rect2 in fixed:
			if not t.intersects(way): continue
			var to: float = t.end.x + 6.0 - r.position.x if q.side > 0.0 else r.end.x - t.position.x + 6.0
			if to < 170.0: out_ = maxf(out_, to)
		q.out = out_ if q.t < 0.05 else maxf(q.out, lerpf(q.out, out_, 1.0 - exp(-22.0 * _dt)))
		s.x += q.side * q.out
		r.position.x += q.side * q.out
		var up := 0.0
		for turn in 4:
			var hit := false
			for t: Rect2 in taken_ + fixed:
				if t.intersects(Rect2(r.position - Vector2(0, up), r.size)):
					hit = true
					up = maxf(up, r.end.y - t.position.y + 1.0)
			if not hit: break
		q.up = up if q.t < 0.05 else maxf(q.up, lerpf(q.up, up, 1.0 - exp(-22.0 * _dt)))      # it goes up, never down again
		r.position.y -= q.up
		taken_.append(r)
		var a: float = K[3] * (1.0 - smoothstep(0.62, 1.0, u))
		var pop: float = k * (1.0 + K[2] * pow(maxf(0.0, 1.0 - q.t / 0.14), 1.5))
		shown.append({"who": q.who, "k": q.k, "v": q.v, "r": r, "a": a})
		draw_set_transform(s - Vector2(0, q.up), 0.0, Vector2(pop, pop))
		UiLook.write(self, q.s, Vector2.ZERO, K[0], Color(K[1], a), UiLook.bold, 0.5, 3.2)
	draw_set_transform(Vector2.ZERO)
