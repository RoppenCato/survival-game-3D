class_name Angler
extends RefCounted
## How a body fishes: standing and sitting, the rod drawn back, flung out, struck, bent against a fish with the whole back, and the catch held up in both hands. The same for the hero (src/fish.gd) and for
## whoever in the villages fishes (src/folk.gd, src/rowers.gd): each asks `at(what, o)` once a frame and lays what comes back on himself: {pose: Body.Pose, R, L: where a hand is led}.
## Of a body's own measure: x to his left, y from the ground he stands or sits on, z ahead. The rod points along the right hand's y.

const EDGE := Vector3(0, -0.40, 0)      ## how much lower his feet hang when he sits with his legs over an edge

const WIDE_L := [0.15, 0.20, 8, 0, 0]
const WIDE_R := [-0.16, -0.14, -26, 0, 0]

static var _made := {}

static func _pose(name_: String) -> Body.Pose:
	if _made.has(name_): return _made[name_]
	var p := {}
	var o := {"k": 9.0, "kin": 9.0}
	match name_:
		"wait": p = {"h": [-0.02, -0.03, -0.01], "hr": [-8, 1, 0], "c": [-2, 3, 0], "fL": [0.13, 0.13, 8, 0, 0], "fR": [-0.15, -0.09, -24, 0, 0]}
		"wind":
			p = {"h": [0.0, -0.05, -0.07], "hr": [-22, -3, 0], "c": [-26, -8, -4], "fL": WIDE_L, "fR": WIDE_R}
			o = {"k": 15.0, "kin": 20.0}
		"fling":
			p = {"h": [0.02, -0.06, 0.11], "hr": [10, 5, 0], "c": [14, 15, 0], "fL": WIDE_L, "fR": [-0.16, -0.14, -26, 22, 0.02]}
			o = {"k": 26.0, "kin": 30.0}
		"strike":
			p = {"h": [0.0, -0.06, -0.08], "hr": [-10, -4, 0], "c": [-8, -13, 0], "fL": WIDE_L, "fR": WIDE_R}
			o = {"k": 30.0, "kin": 34.0}
		"up": p = {"h": [0.0, -0.01, -0.02], "hr": [0, -2, 0], "c": [0, -5, 0], "fL": [0.13, 0.05, 10, 0, 0], "fR": [-0.13, -0.02, -12, 0, 0]}
		"heavy": p = {"h": [0.0, -0.05, -0.05], "hr": [0, -4, 0], "c": [0, -9, 0], "fL": [0.17, 0.06, 14, 0, 0], "fR": [-0.17, 0.0, -16, 0, 0]}
		"sit": p = {"h": [0.0, -0.815, -0.06], "hr": [0, -16, 0], "c": [0, 13, 0], "fL": [0.17, 0.46, 10, 0, 0], "fR": [-0.15, 0.56, -8, 0, 0]}
		"sit_up": p = {"h": [0.0, -0.815, -0.06], "hr": [0, -12, 0], "c": [0, 2, 0], "fL": [0.17, 0.46, 10, 0, 0], "fR": [-0.15, 0.56, -8, 0, 0]}
		"edge": p = {"h": [0.0, -0.815, -0.02], "hr": [0, -8, 0], "c": [0, 12, 0], "fL": [0.13, 0.44, 6, -12, 0], "fR": [-0.12, 0.47, -5, -16, 0]}
		"edge_up": p = {"h": [0.0, -0.815, -0.02], "hr": [0, -6, 0], "c": [0, 2, 0], "fL": [0.13, 0.44, 6, -12, 0], "fR": [-0.12, 0.47, -5, -16, 0]}
	var q := Strokes._still(p, o)
	q.free = name_.begins_with("sit") or name_.begins_with("edge")
	q.head = -1.0
	_made[name_] = q
	return q

## What he does. what: "wait", "wind", "fling", "strike", "play", "up". o: seat ("", "sit", "edge"); u: how far on in it, 0 to 1; pull: how hard he draws, 0 to 1; load: how hard it draws, 0 to 1;
## lean: a direction he leans the rod, in his own measure (x to his left), 0 to 1 long; reel: metres of line he has taken in; turn: radians that what he fishes at lies to his left; big: metres, the fish he holds; t: a clock of his own.
static func at(what: String, o: Dictionary = {}) -> Dictionary:
	var seat: String = o.get("seat", "")
	var low := 0.56 if seat else 0.0          # so much lower his hands are
	var t: float = o.get("t", 0.0)
	var P: Body.Pose
	var R := {}
	var L := {}
	match what:
		"wind":
			var u: float = o.get("u", 1.0)
			P = _pose("wind") if seat == "" else _pose(seat + "_up")
			R = {"p": Vector3(-0.30, lerpf(1.36, 1.52, u) - low * 0.75, lerpf(0.10, -0.02, u)), "y": Vector3(-0.22, 1.0, lerpf(-0.25, -0.95, u)), "k": 15.0, "out": 0.7}
			L = {"p": Vector3(-0.10, 1.14 - low * 0.75, 0.20), "haft": -0.17, "k": 16.0, "out": 0.3}
		"fling":
			P = _pose("fling") if seat == "" else _pose(seat + "_up")
			R = {"p": Vector3(-0.10, 1.26 - low * 0.8, 0.52), "y": Vector3(0.06, 0.34, 0.94), "k": 30.0, "out": 0.35}
			L = {"p": Vector3(0.0, 1.10 - low * 0.8, 0.36), "haft": -0.17, "k": 30.0, "out": 0.4}
		"strike":
			P = _pose("strike") if seat == "" else _pose(seat + "_up")
			R = {"p": Vector3(-0.15, 1.20 - low, 0.24), "y": Vector3(0.0, 1.0, 0.22), "k": 38.0, "out": 0.5}
			L = {"p": Vector3(0.0, 1.35 - low, 0.30), "haft": 0.30, "k": 34.0, "out": 0.4}
		"play":
			var pull: float = o.get("pull", 0.0)
			var load_: float = o.get("load", 0.5)
			var lean: Vector2 = o.get("lean", Vector2.ZERO)      # x to his left, y ahead
			P = _against(seat, pull, load_, lean.x)
			var up := lerpf(0.66, 1.05, pull)      # he keeps it up, and lets it bend
			R = {"p": Vector3(-0.13 + 0.17 * lean.x, 1.05 - low + 0.06 * pull, 0.34 - 0.10 * pull - 0.05 * load_), "y": Vector3(lean.x * 1.25, up * (1.0 - 0.45 * absf(lean.x)), 0.56 - 0.18 * pull), "k": 13.0, "out": 0.45}
			var reel: float = o.get("reel", 0.0)
			var u := fposmod(reel / 0.62, 1.0)
			if pull > 0.35 and absf(lean.x) < 0.45 and load_ < 0.8:      # hand over hand: down with the line to his hip, up again for more
				if u < 0.72:
					var d := smoothstep(0.0, 1.0, u / 0.72)
					L = {"p": Vector3(0.02, 1.24 - low, 0.40).lerp(Vector3(0.24, 0.98 - low * 0.9, 0.12), d), "y": Vector3(0.1, 0.9, 0.3), "k": 22.0, "out": 0.5}
				else: L = {"p": Vector3(0.02, 1.24 - low, 0.40), "haft": 0.42, "k": 24.0, "out": 0.4}
			else: L = {"p": Vector3(0.02, 1.24 - low, 0.40), "haft": 0.36, "k": 16.0, "out": 0.4}
		"up":
			var big: float = o.get("big", 0.3)
			P = _pose(seat + "_up") if seat else _pose("heavy") if big > 0.62 else _pose("up")
			var half := clampf(big * 0.30, 0.075, 0.30)
			var y := (1.34 if big < 0.62 else 1.18) - low + 0.012 * sin(t * 2.3)
			var z := 0.42 if big < 0.62 else 0.36
			# palms up under it, one behind the head, one before the tail
			var to := Basis(Vector3.UP, float(o.get("aim", 0.0)) * (0.9 if seat else 0.55))      # to the side the eye is at
			R = {"p": to * Vector3(-half, y - 0.03, z), "y": to * Vector3(-0.35, 0.1, 0.95), "x": to * Vector3(0.95, 0.0, 0.35), "k": 14.0, "out": 0.55}
			L = {"p": to * Vector3(half, y + 0.02, z), "y": to * Vector3(0.35, 0.1, 0.95), "x": to * Vector3(0.95, 0.0, -0.35), "k": 14.0, "out": 0.55}
		_:
			P = _pose("wait") if seat == "" else _pose(seat)
			if seat:
				R = {"p": Vector3(-0.15, 0.46 + 0.006 * sin(t * 1.3), 0.30), "y": Vector3(0.05, 0.46, 0.89), "k": 8.0, "out": 0.35}
				L = {"p": Vector3(0.0, 0.62, 0.44), "haft": 0.28, "k": 8.0, "out": 0.4}
			else:
				R = {"p": Vector3(-0.17, 1.00 + 0.006 * sin(t * 1.3), 0.30), "y": Vector3(0.05, 0.56, 0.83), "k": 9.0, "out": 0.3}
				L = {"p": Vector3(0.0, 1.17, 0.42), "haft": 0.30, "k": 9.0, "out": 0.4}
	var turn: float = clampf(o.get("turn", 0.0), -0.8, 0.8)      # what he fishes at lies so far to his left (over nought) or right: his arms go there, the seat does not
	if absf(turn) > 0.02 and what != "up":
		var q := Basis(Vector3.UP, turn)
		for r: Dictionary in [R, L]: for k: String in ["p", "y", "x"]: if r.has(k): r[k] = q * (r[k] as Vector3)
	return {"pose": P, "R": R, "L": L}

static var _bent: Body.Pose

## His whole body against it: back and down as he draws, over to the side he leans the rod.
static func _against(seat: String, pull: float, load_: float, lean: float) -> Body.Pose:
	if _bent == null:
		_bent = Body.Pose.new()
		_bent.k = 12.0
		_bent.kin = 16.0
	var w := clampf(pull * 0.6 + load_ * 0.6, 0.0, 1.0)
	if seat: _bent.v = Body.vec({"h": [0.0, -0.815, -0.06], "hr": [lean * 8.0, -12 - 8 * w, -lean * 5.0], "c": [lean * 16.0, 6 - 16 * w, -lean * 10.0]}.merged({"fL": [0.17, 0.46, 10, 0, 0], "fR": [-0.15, 0.56, -8, 0, 0]} if seat == "sit" else {"fL": [0.13, 0.44, 6, -12, 0], "fR": [-0.12, 0.47, -5, -16, 0]}))
	else: _bent.v = Body.vec({"h": [-lean * 0.05, -0.05 - 0.07 * w, -0.03 - 0.11 * w], "hr": [-8 + lean * 16.0, 2 - 5 * w, -lean * 4.0], "c": [-6 + lean * 26.0, 3 - 13 * w, -lean * 9.0], "fL": [0.17, 0.24, 10, 0, 0], "fR": [-0.18, -0.17, -30, 0, 0]})
	_bent.free = seat != ""
	return _bent

## How one sits down there: {kind: "edge" with the legs over a jetty's or a rock's edge, if there is one close before him, else "sit" on the ground; on: metres he shifts for it, and yaw: which way he sits (across the edge, as near
## as may be to where he looks)}.
const REACH := 1.15           ## so far before him an edge may be
const BACK := 0.30            ## and so far behind it he sits
static func seat_at(x: float, z: float, y: float, yaw: float, floor_at: Callable) -> Dictionary:
	var best := {"kind": "sit", "on": 0.0, "yaw": yaw}
	var m := 1e9
	for off: float in [0.0, 0.3, -0.3, 0.6, -0.6, 0.85, -0.85]:
		var d := Vector2(sin(yaw + off), cos(yaw + off))
		var r := 0.1
		while r <= REACH:
			if float(floor_at.call(x + d.x * r, z + d.y * r)) < y - 0.42:
				if r + absf(off) * 0.12 < m and float(floor_at.call(x + d.x * (r + 0.35), z + d.y * (r + 0.35))) < y - 0.42:      # no crack between two boards
					m = r + absf(off) * 0.12
					best = {"kind": "edge", "on": clampf(r - BACK, -0.25, 0.85), "yaw": yaw + off}
				break
			r += 0.05
	return best
