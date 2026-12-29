class_name RaidFolk
extends RaidMen
## Those of a guarded place who do not guard it: they work, they see and hear like the others, and when it wakes they run, hide behind a barred door, or, a few of them, take up what is at hand.
## They can be struck, for nothing is off limits (Robin); nothing is ever won by it. There are no children in a raid.

var temper := "home"              ## home: in and bar the door; away: to the church or the wood; fork: he fights; thrall: she stays where she is, down on her knees, and can be cut loose (Fellow.what)
var who := ""                     ## her id, when she is one with a name
var woman := false
var priest := false               ## he does not run and does not fight: he goes to the altar, or stays on his knees where he is
var door: Variant = null          ## the door of the house that is his
var begging := 0.0
var spared := false
var at_work := "idle_hip"
var _inside := 0.0
var _far := Vector2.INF

const WORKS := ["interact", "idle_hip", "chop", "idle_clasp", "listen"]

## In a grey-brown gown to his feet.
static func robed(i: int) -> Dictionary:
	var head: String = ["head_m2", "head_m3", "head_m1"][i % 3]
	return {"wear": [head, head + "_hair", "dress", "dress_trim", "dress_shift", "boots", "arms"], "tint": {"dress": Color(["5a5046", "4c463f", "6a6052"][i % 3]), "dress_trim": Color("3c352d")}, "tall": 0.99}

static func looks(woman_: bool, i: int) -> Dictionary:
	var head: String = ["head_f1", "head_f2"][i % 2] if woman_ else ["head_m1", "head_m2", "head_m3"][i % 3]
	var body := "dress" if woman_ else "tunicA"
	var wear := [head, head + "_hair", body, body + "_trim", body + "_shift", "boots", "armsF" if woman_ else "arms"]
	if not woman_: wear.append("trousers")
	if i % 3 == 0: wear.append_array(["apronF", "apronF_trim"] if woman_ else ["apron", "apron_trim"])
	var tint := {body: Color(["7d6a4c", "6f7f6a", "8a5b45", "5f7183", "8c7a58"][i % 5]), "trousers": Color(["6b665c", "5c5040"][i % 2])}
	tint["apronF" if woman_ else "apron"] = Color("e4dccb") if woman_ else Color("b08a5c")
	return {"wear": wear, "tint": tint, "tall": (0.94 if woman_ else 1.0) * (0.97 + (i * 7 % 5) * 0.012)}

func setup(o: Dictionary) -> void:
	super(o)
	woman = o.get("woman", false)
	priest = o.get("priest", false)
	who = o.get("name", "")
	temper = o.get("temper", ["home", "away", "home", "fork" if not woman else "away", "home"][int(o.get("i", 0)) % 5])
	at_work = o.get("work", WORKS[int(o.get("i", 0)) % WORKS.size()])
	var m := 26.0
	for d in Village.doors:
		var l := Vector2(d.x - b.p.x, d.z - b.p.z).length()
		if l < m:
			m = l
			door = d

func fights() -> bool: return temper == "fork" and _armed

var _armed := false

func rouse_him(seen: bool) -> void:
	if mood == "roused": return
	super(seen)
	Snd.at("cry_fear", b.p + Vector3(0, 1.5, 0), 0.9 if seen else 0.6, 1.12 if woman else 0.95)
	Raid.says(self, "afraid")
	if temper == "fork" and not _armed:
		_armed = true
		b.K = b.K.duplicate()
		b.K.arms = {"R": "cudgel"}
		b.fig.hold("R", "cudgel")

## The nearest of those who came, within so many metres.
func _near(r: float) -> Variant:
	var best: Variant = null
	var h: Hero = Main.it.hero
	if not h.down and b.p.distance_to(h.p) < r:
		best = h
		r = b.p.distance_to(h.p)
	for q: Wits in all:
		if q.b.team != b.team and q.b.alive and b.p.distance_to(q.b.p) < r:
			best = q.b
			r = b.p.distance_to(q.b.p)
	return best

func plan(dt: float) -> Array:
	if mood != "roused" or fights(): return super(dt)
	if temper == "thrall": return [0.0, _toward(Vector2(Main.it.hero.p.x, Main.it.hero.p.z)), 2.0]
	var by: Variant = _near(2.4)
	if begging > 0.0:
		begging -= dt
		if by != null: begging = maxf(begging, 1.2)
		if begging <= 0.0:
			if not spared: Raid.says(self, "spared")
			spared = true
			temper = "away"
			_far = Vector2.INF
		return [0.0, _toward(Vector2(by.p.x, by.p.z)) if by else b.yaw, 6.0]
	if by != null and not spared and (Houses.room_at(b.p.x, b.p.z) != null or b.rng.randf() < dt * 0.6):
		begging = 4.0
		Raid.says(self, "beg")
		return [0.0, b.yaw, 0.0]
	if temper == "pray":
		if by != null: Raid.says(self, "priest")
		if _far == Vector2.INF and not Raid.refuge.is_empty() and door != null and Houses.room_at(b.p.x, b.p.z) != null: _far = here()
		return [0.0, _toward(Vector2(by.p.x, by.p.z)) if by and b.p.distance_to(by.p) < 2.0 else b.yaw, 2.0]
	if temper == "home" and door != null and door.held != "gone": return _home(dt)
	return _away(dt)

## In, and the bar down behind him. If somebody of the others is in there already he runs on.
func _home(dt: float) -> Array:
	var in_ := Vector2(door.x - sin(door.a) * 1.9, door.z - cos(door.a) * 1.9)
	var room: Variant = Houses.room_at(in_.x, in_.y)
	if is_same(Houses.room_at(b.p.x, b.p.z), room) and room != null:
		_inside += dt
		if door.held == "" and _inside > 0.5:
			var h: Hero = Main.it.hero
			if is_same(Houses.room_at(h.p.x, h.p.z), room) or WaysIn.his(door): temper = "away"
			else:
				WaysIn.bar(door.x, door.z)
				Snd.at("bar_door", Vector3(door.x, door.y + 1.0, door.z), 0.9)
				Raid.says(self, "inside")
		if _far == Vector2.INF:      # to the far corner of it
			var c := Houses.out_of(room, lerpf(room.x0, room.x1, b.rng.randf_range(0.2, 0.8)), lerpf(room.z0, room.z1, b.rng.randf_range(0.15, 0.85)))
			var k: int = Wits.net.near(c.x, c.y, 2.5) if Wits.net else -1
			_far = Wits.net.place(k) if k >= 0 else here()
		var m := walk(_far, 2.6, dt, 0.6)
		return m if m[0] > 0.0 else [0.0, _toward(Vector2(door.x, door.z)), 4.0]
	if door.held == "bar":      # somebody has shut it before him
		temper = "away"
		return _away(dt)
	return walk(in_, b.K.run * 0.92, dt, 0.8)

func _away(dt: float) -> Array:
	if _far == Vector2.INF: _far = Raid.refuge_from(here())
	var m := walk(_far, b.K.run * 0.92, dt, 2.0)
	if m[0] > 0.0: return m
	var by: Variant = _near(12.0)
	if by != null: _far = Vector2.INF
	return [0.0, _toward(spot), 2.0]

func pose(m: Variant, dt: float) -> void:
	super(m, dt)
	if (begging > 0.0 or temper == "thrall" and mood == "roused" or temper == "pray" and (mood != "calm" and mood != "asleep" or at_work == "")) and b.alive and mood != "asleep": kneels(m)
	elif mood == "roused" and not fights() and m.go > 1.0: m.bow = 0.16
	elif mood == "roused" and not fights() and _inside > 0.0: m.clip = "idle_clasp"
	elif mood == "calm" and m.go < 0.1 and at_work != "": m.clip = at_work
