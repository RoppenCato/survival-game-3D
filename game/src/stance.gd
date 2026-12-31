class_name Stance
extends RefCounted
## How he stands and holds what he holds, told him anew each frame before he moves: on guard, winding up, the spear's thrust, the fist, the bow, the shield pushed out.
## fight.gd says what he does; this says how it looks (docs/state/figures.md: stance, reach, hold, twist, pitch).

const DRAW := [0.60, 1.0]          ## the part of the movement `bow_draw` in which the string comes back

## The shield by his side, c: from his chest and as it turns: a bent arm that carries it close before the ribs, a little lower and more open as he stands, higher as he runs. swing: it weighs (Body._weigh).
## (Robin, 2026-12-29: the arm is "moving too much when walking/running".)
static var SIDE := _slab(Vector3(0.95, 0.10, 0.28), Vector3(-0.26, -0.34, 0.90), Vector3(0.29, -0.27, 0.17), {"k": 16.0, "sway": 1.0, "swing": 1.0, "c": true})
static var SIDEW := _slab(Vector3(0.92, 0.08, 0.38), Vector3(-0.36, -0.16, 0.92), Vector3(0.285, -0.20, 0.19), {"k": 16.0, "swing": 1.0, "c": true})
static var SIDERUN := _slab(Vector3(0.88, 0.10, 0.46), Vector3(-0.46, 0.06, 0.88), Vector3(0.285, -0.13, 0.25), {"k": 18.0, "swing": 1.0, "c": true})
static var SIDELOW := _slab(Vector3(0.88, 0.14, 0.45), Vector3(-0.44, 0.10, 0.89), Vector3(0.29, -0.16, 0.19), {"k": 14.0, "swing": 0.6, "c": true})      # and as he sneaks
static var SIDESTOOP := _slab(Vector3(0.93, 0.12, 0.34), Vector3(-0.30, 0.72, 0.62), Vector3(0.28, -0.12, 0.20), {"k": 16.0, "swing": 0.4, "c": true})      # bent under a low roof with a foe near: tight by his side, the forearm level (else it hangs on his back: Hero._stow)
static var SIDEHIP := _slab(Vector3(0.92, 0.06, 0.38), Vector3(-0.34, -0.30, 0.89), Vector3(0.34, 1.02, 0.26), {})      # and in a dash: from the ground
## While he thrusts with the other hand (Strokes.HELD)
static var SIDEHELD := _slab(Vector3(0.99, 0.0, 0.14), Vector3(-0.14, 0.0, 0.99), Vector3(0.34, -0.13, 0.10), {"k": 22.0, "c": true})
## and as a blow gets through to him: drawn in before his breast
static var SIDEHURT := _slab(Vector3(0.80, 0.0, 0.60), Vector3(-0.60, 0.0, 0.80), Vector3(0.26, -0.15, 0.21), {"k": 20.0, "c": true})
## What he holds is carried, not waved about: low as he stands or walks, no p: the hand stays where the movements have it, and only turns, as far as a wrist goes; the rest goes with the arm (m).
## As he runs the hand is by his hip with the thing forward, and has a share of the arm's swing (with): an arm that carries something swings less.
const LOW := {"y": Vector3(-0.12, -0.42, 0.90), "x": Vector3(0, -0.90, -0.42), "k": 14.0, "m": 0.75}
const HIGH := {"p": Vector3(-0.27, -0.21, 0.27), "y": Vector3(-0.13, 0.22, 0.97), "x": Vector3(0, -0.97, 0.22), "k": 18.0, "m": 0.80, "e": Vector3(-0.45, -0.75, -0.45), "with": 0.6, "cp": true}
const UPR := {"p": Vector3(-0.36, 1.06, 0.20), "y": Vector3(-0.04, 0.98, 0.18), "x": Vector3(0, -0.18, 0.98), "k": 14.0, "e": Vector3(-0.7, -0.6, -0.4), "bob": 0.4, "sway": 1.0}
const UPRUN := {"p": Vector3(-0.30, -0.36, 0.22), "y": Vector3(0.02, 0.24, 0.97), "x": Vector3(0, -0.97, 0.24), "k": 18.0, "e": Vector3(-0.5, -0.7, -0.5), "with": 0.35, "cp": true}
const UPLOW := {"p": Vector3(-0.37, 0.76, 0.14), "y": Vector3(0.05, 0.07, 1.0), "x": Vector3(0, -1.0, 0.07), "k": 14.0, "e": Vector3(-0.6, -0.2, -0.8), "bob": 0.4}      # the spear under a low roof: level
const BRAND_R := {"p": Vector3(-0.33, 1.20, 0.34), "y": Vector3(-0.08, 1, 0.22), "k": 14.0, "e": Vector3(-0.7, -0.6, -0.4), "bob": 0.4}
const BRAND_L := {"p": Vector3(0.33, 1.20, 0.34), "y": Vector3(0.08, 1, 0.22), "k": 14.0, "e": Vector3(0.7, -0.6, -0.4), "bob": 0.4}
## And as he runs, leaning into it: further out before him, or his elbow would be left behind his back
const BRAND_R_RUN := {"p": Vector3(-0.33, 1.20, 0.43), "y": Vector3(-0.08, 1, 0.22), "k": 14.0, "e": Vector3(-0.7, -0.7, -0.3), "bob": 0.5}
const BRAND_L_RUN := {"p": Vector3(0.33, 1.20, 0.43), "y": Vector3(0.08, 1, 0.22), "k": 14.0, "e": Vector3(0.7, -0.7, -0.3), "bob": 0.5}
## Under a low roof, held out before him: over his head it would go into the rock.
const BRAND_R_LOW := {"p": Vector3(-0.36, 0.78, 0.62), "y": Vector3(-0.10, 0.62, 0.78), "k": 12.0, "e": Vector3(-0.8, -0.5, -0.3), "bob": 0.3}
const BRAND_L_LOW := {"p": Vector3(0.36, 0.78, 0.62), "y": Vector3(0.10, 0.62, 0.78), "k": 12.0, "e": Vector3(0.8, -0.5, -0.3), "bob": 0.3}
const HOPR := {"p": Vector3(-0.36, 1.00, 0.22), "y": Vector3(-0.25, 0.45, 0.86), "x": Vector3(0, -0.88, 0.46), "k": 30.0, "e": Vector3(-0.7, -0.6, -0.4)}
const OPEN := {"p": Vector3(0.23, 1.10, 0.40), "k": 30.0, "e": Vector3(0.40, -0.9, -0.2)}
const OUT := {"p": Vector3(0.50, 1.12, 0.22), "k": 34.0, "e": Vector3(0.6, -0.8, -0.2)}

const _WIDE := [0.15, 0.30, 4, 0]
const _BACK := [-0.17, -0.26, -42, 0]
static var TRACK := {
	## The shield gathered to his chest and thrust out with the whole left side behind it
	"bash": Body.track([
		[0.00, {"h": [0, -0.09, -0.04], "hr": [-24, 6, 0], "c": [-30, 12, 0], "fL": _WIDE, "fR": _BACK, "R": {"p": [-0.36, 1.10, 0.02], "y": [0.06, 0.70, 0.60], "x": [0.1, -0.6, 0.7], "e": [-0.7, -0.5, -0.5]}, "L": Strokes.board(0.06, 1.16, 0.28, 6, -8)}],
		[0.30, {"h": [0.02, -0.08, 0.13], "hr": [-34, 10, 0], "c": [-52, 18, -4], "fL": [0.13, 0.46, 2, 0], "fR": [-0.17, -0.24, -40, 28], "R": {"p": [-0.44, 1.02, -0.12], "y": [-0.10, 0.60, 0.70]}, "L": Strokes.board(0.00, 1.24, 0.70, 2, 6)}],
		[0.52, {"h": [0.02, -0.08, 0.12], "hr": [-32, 9, 0], "c": [-48, 16, -4], "L": Strokes.board(0.01, 1.22, 0.64, 4, 2)}],
		[1.00, {"h": [0, -0.08, 0.04], "hr": [-22, 5, 0], "c": [-22, 10, 0], "fL": _WIDE, "fR": _BACK, "R": {"p": [-0.33, 1.12, 0.16], "y": [0.10, 0.88, 0.46], "x": [0.1, -0.46, 0.88]}, "L": Strokes.board(0.03, 1.15, 0.42, 10)}]]),
	## No shield: the knee up and the sole into him (Robin, 2026-12-28), at the height of a man's belt or of a wolf's chest
	"kick": Body.track([
		[0.00, {"h": [0, -0.06, -0.02], "hr": [-20, 4, 0], "c": [-20, 8, 0], "fL": [0.13, 0.20, 6, 0, 0], "fR": [-0.16, -0.22, -34, 24, 0.02], "R": {"p": [-0.38, 1.04, -0.02], "y": [-0.10, 0.55, 0.75], "x": [0.1, -0.7, 0.6], "e": [-0.8, -0.5, -0.4]}, "L": {"p": [0.20, 1.18, 0.34], "e": [0.50, -0.9, -0.1]}}],
		[0.16, {"h": [0.03, -0.05, 0.05], "hr": [-6, -4, 3], "c": [-8, 10, 0], "fL": [0.10, 0.12, 12, 0, 0], "fR": [-0.12, 0.22, -4, -10, 0.50], "R": {"p": [-0.42, 1.02, -0.06]}, "L": {"p": [0.24, 1.16, 0.30]}}],
		[0.34, {"h": [0.04, -0.05, 0.16], "hr": [14, -14, 4], "c": [10, -24, 5], "fL": [0.10, 0.02, 22, 10, 0], "fR": [-0.02, 0.99, 4, -62, 0.82], "R": {"p": [-0.50, 0.96, -0.18], "y": [-0.30, 0.30, 0.90]}, "L": {"p": [0.42, 1.12, 0.10]}}],
		[0.47, {"h": [0.04, -0.05, 0.16], "hr": [14, -13, 4], "c": [9, -21, 4], "fL": [0.10, 0.02, 22, 8, 0], "fR": [-0.02, 0.97, 4, -60, 0.82]}],
		[0.70, {"h": [0.02, -0.06, 0.08], "hr": [0, 2, 1], "c": [-6, 8, 0], "fL": [0.12, 0.10, 12, 0, 0], "fR": [-0.12, 0.30, -6, -12, 0.34], "R": {"p": [-0.38, 1.04, 0.04], "y": [0.05, 0.70, 0.60]}, "L": {"p": [0.22, 1.14, 0.32]}}],
		[1.00, {"h": [0, -0.08, 0.03], "hr": [-20, 5, 0], "c": [-22, 10, 0], "fL": _WIDE, "fR": [-0.17, -0.20, -40, 0, 0], "R": {"p": [-0.24, 1.08, 0.34], "y": [0.40, 0.84, 0.32]}, "L": {"p": [0.17, 1.12, 0.34], "e": [0.40, -0.9, -0.1]}}]]),
	"kick_low": Body.track([
		[0.00, {"h": [0, -0.06, -0.02], "hr": [-20, 4, 0], "c": [-20, 8, 0], "fL": [0.13, 0.20, 6, 0, 0], "fR": [-0.16, -0.22, -34, 24, 0.02], "R": {"p": [-0.38, 1.04, -0.02], "y": [-0.10, 0.55, 0.75], "x": [0.1, -0.7, 0.6], "e": [-0.8, -0.5, -0.4]}, "L": {"p": [0.20, 1.18, 0.34], "e": [0.50, -0.9, -0.1]}}],
		[0.16, {"h": [0.03, -0.05, 0.05], "hr": [-6, -4, 3], "c": [-8, 10, 0], "fL": [0.10, 0.12, 12, 0, 0], "fR": [-0.12, 0.22, -4, -10, 0.26], "R": {"p": [-0.42, 1.02, -0.06]}, "L": {"p": [0.24, 1.16, 0.30]}}],
		[0.34, {"h": [0.04, -0.05, 0.16], "hr": [14, -4, 4], "c": [10, -6, 5], "fL": [0.10, 0.02, 22, 10, 0], "fR": [-0.02, 0.9, 4, -62, 0.42], "R": {"p": [-0.50, 0.96, -0.18], "y": [-0.30, 0.30, 0.90]}, "L": {"p": [0.42, 1.12, 0.10]}}],
		[0.47, {"h": [0.04, -0.05, 0.16], "hr": [14, -4, 4], "c": [9, -6, 4], "fL": [0.10, 0.02, 22, 8, 0], "fR": [-0.02, 0.88, 4, -60, 0.42]}],
		[0.70, {"h": [0.02, -0.06, 0.08], "hr": [0, 2, 1], "c": [-6, 8, 0], "fL": [0.12, 0.10, 12, 0, 0], "fR": [-0.12, 0.30, -6, -12, 0.18], "R": {"p": [-0.38, 1.04, 0.04], "y": [0.05, 0.70, 0.60]}, "L": {"p": [0.22, 1.14, 0.32]}}],
		[1.00, {"h": [0, -0.08, 0.03], "hr": [-20, 5, 0], "c": [-22, 10, 0], "fL": _WIDE, "fR": [-0.17, -0.20, -40, 0, 0], "R": {"p": [-0.24, 1.08, 0.34], "y": [0.40, 0.84, 0.32]}, "L": {"p": [0.17, 1.12, 0.34], "e": [0.40, -0.9, -0.1]}}]]),
}

static var _held := 0.0

static func _slab(n: Vector3, f: Vector3, at: Vector3, more: Dictionary) -> Dictionary:
	var d := {"p": at, "x": f, "y": f.cross(n), "e": Vector3(0.22, -0.65, -0.75)}
	d.merge(more)
	return d

static func _soft(t: float) -> float:
	return minf(1.0, 0.35 + t / 0.045 * 0.65)

## At rest, walking, running: where his hands carry what they carry. k: what kind of thing is in his hand.
static func carried(h: Hero, I: Hands, k: String, aware: bool) -> void:
	var o := h.one
	h.pitch = 0.0
	h.twist = 0.0
	h.hold = {}
	h.stance = null
	h.guarding = false
	h.reach = {"R": null, "L": null}
	if not o.has("kick"): _low_blow(h, o)
	h.body.swings = -1.0 if o.has("kick") else 0.0
	var own: bool = h.fixed == null and not h.down and not h.heavy and not h.swim
	var dashing := not h.dash.is_empty()
	var hopping: bool = dashing and h.dash.hop
	var arm := h.bears()
	var brand: bool = h.in_hand.get("L") == "torch"
	var fast: bool = h.speed > Hero.RUNS or dashing
	if own and h.in_hand.has("R") and k != "torch" and not h.is_("root") and not h.is_("hurt"):
		if k in Arms.TWO: Greats.carried(h, k, fast or not h.ground, I.sneak_on and h.ground)
		elif hopping: h.reach.R = HOPR
		elif k == "spear" or k == "rod" or h.in_hand.get("R") == "javelin": h.reach.R = UPLOW if h.stoops else UPRUN if fast else UPR
		else: h.reach.R = HIGH if fast else LOW
	if own and arm and not (h.is_("root") and not o.has("track")):
		h.reach.L = SIDEHURT if h.is_("hurt") else SIDESTOOP if h.stoops else SIDELOW if I.sneak_on and h.ground else SIDEW if hopping else _by_hip(h) if dashing else SIDERUN if fast or not h.ground else SIDEW if h.speed > 0.4 else SIDE
	var f: Variant = Fish.hands()
	if f: h.reach = {"R": f.R, "L": f.L}
	if h.torch_on and own and not (not o.is_empty() and not h.is_("hurt") and k == "torch"): h.reach["L" if brand else "R"] = (BRAND_L_LOW if h.stoops else BRAND_L_RUN if fast else BRAND_L) if brand else BRAND_R_LOW if h.stoops else BRAND_R_RUN if fast else BRAND_R
	if own and not dashing and not I.build and aware and k != "bow" and not I.sneak_on and h.speed <= 0.4:
		h.stance = Greats.ready(k) if k in Arms.TWO else Strokes.without(Strokes.POSE.readyBare, "RL") if not h.in_hand.has("R") else Strokes.POSE.ready if arm else Strokes.without(Strokes.POSE.readyBare, "L") if brand else Strokes.POSE.readyBare
	if o.get("kind") == "spear" and not o.has("track"): _thrust(h, o, not arm and not brand)
	elif o.get("kind") == "fist": _punch(h, o)
	elif o.get("bash") and h.torch_on: _shove_brand(h, o, brand)
	if h.is_("hurt") and o.has("track"):   # the shoulder it came at gives, the free hand flies out
		h.twist = (0.50 if o.get("side", 1.0) > 0.0 else -0.10) * maxf(0.0, 1.0 - o.t / o.dur)
		if not arm and not brand: h.reach.L = OUT
	if o.has("blow") and o.has("track") and (o.track as Body.Track).one and not (o.track as Body.Track).bare and not arm and not brand: h.reach.L = OPEN
	if own and brand and o.has("blow") and o.has("track") and (o.track as Body.Track).bare: h.reach.L = _brand_aside(o)
	if o.has("throws"): h.pitch = -Main.it.view.pitch * 0.8 * (1.0 - smoothstep(0.45, 0.9, o.t / o.dur))
	if h.heavy: h.hold = {"name": "carry", "rate": maxf(0.3, h.speed / 3.0), "k": 9.0}
	if o.get("name") == "bow_shoot": h.stance = Strokes.archer(h.bow_q, 40.0)

## His left hand with the shield on its way: up from his side to over the shoulder, where it is let go; or up there for it, and home with it. u: how far toward his back it is (Sling).
static func over_shoulder(u: float, way: float) -> Dictionary:
	var e := smoothstep(0.0, 1.0, u) if way > 0.0 else sin(PI * minf(1.0, u))
	return {"p": Vector3(0.40, 1.06, 0.22).lerp(Vector3(0.36, 1.50, -0.02), e), "y": Vector3(0.10, 0.45, 0.88).lerp(Vector3(-0.35, 0.80, -0.48), e), "x": Vector3(0.2, -0.88, 0.45).lerp(Vector3(0.90, 0.40, 0.10), e),
		"k": 40.0, "e": Vector3(0.85, -0.25, -0.35)}

## In a dash the shield goes down with his hips.
static func _by_hip(h: Hero) -> Dictionary:
	var d := SIDEHIP.duplicate()
	d.p = Vector3(0.44, 1.10 - 0.85 * maxf(0.0, 0.96 - (h.fig.bone("Hips").origin.y - h.drawn)), 0.30)
	d.k = 30.0
	return d

## He bends into a blow at something low: more into one that comes from below, less into one that comes down by itself.
const BENDS := {"cut1": 0.45, "cut2": 1.30, "last": 0.35, "sword1": 0.45, "sword2": 1.30, "sword3": 0.35, "swordHeavy": 0.80, "club": 0.45, "heavy": 0.80, "leapStab": 0.35, "leapSpear": 0.35, "leapSlam": 0.0, "leapGreat": 0.0,
	"great1": 0.35, "great2": 1.20, "greatLast": 0.0, "long1": 0.45, "long2": 1.30, "longLast": 0.25}
static func _low_blow(h: Hero, o: Dictionary) -> void:
	var b: Variant = o.get("foe")
	if not (o.has("blow") or o.has("bash")) or not is_instance_valid(b): return
	var u: float = o.t / o.dur
	var l: float = o.get("lead", 0.0) / o.dur      # not while the blade is only drawn round
	var low: float = maxf(0.0, h.p.y + 1.22 - b.p.y - b.K.tall * 0.62) * float(BENDS.get(o.get("name"), 1.0))
	var till: float = o.hit if o.get("name") in ["cut1", "last", "sword1", "sword3", "club", "great1", "long1", "longLast"] else 0.62      # what goes on down needs no more of it past the mark: the point would go into the ground
	h.pitch = -minf(0.62, atan2(low, 1.15)) * (clampf((u - l) / (o.hit - l) * 1.3, 0.0, 1.0) if u < o.hit else maxf(0.0, 1.0 - maxf(0.0, u - till) / (1.0 - till)))

## A thrust and a punch are out by this part of the time to their blow.
const EARLY := 0.80

## The spear: drawn back, driven straight out from the shoulder, and home again.
static func _thrust(h: Hero, o: Dictionary, both: bool) -> void:
	var u: float = o.t / o.dur
	var c: float = o.hit * 0.36
	var there: float = o.hit * EARLY      # the arm follows a little behind: it is sent so early that the point is there when the blow counts
	var e: float = -0.45 * u / c if u < c else -0.45 + 1.45 * pow((u - c) / (there - c), 1.3) if u < there else 1.0 if u < o.hit + 0.06 else maxf(0.0, 1.0 - pow((u - o.hit - 0.06) / (0.94 - o.hit), 1.3))
	var out := maxf(0.0, e)
	var bent := maxf(0.0, -e) / 0.45
	var way := Vector3(0.02, h.pitch * 0.9 + 0.03, 1)
	var z := 0.02 + 0.62 * e
	h.stance = Strokes.without(Strokes.POSE.spear, "RL")
	h.twist = 0.95 * out - 0.25 * maxf(0.0, -e)
	h.reach.R = {"p": Vector3(-0.24 + 0.14 * out, 1.14 + 0.10 * out + h.pitch * 0.25 * out, z), "y": way, "x": Vector3(0, -1, 0), "k": 130.0 * _soft(o.t), "e": Vector3(-0.6 + 0.3 * bent, -0.75 + 0.45 * bent, -0.2 - 0.8 * bent)}
	if u < c: h.reach.R.cap = true
	if both: h.reach.L = {"p": Vector3(-0.20, 1.14 + h.pitch * 0.4 * out, 0.44 + 0.22 * out), "y": way, "x": Vector3(0, -1, 0), "haft": maxf(0.12, 0.44 + 0.22 * out - z), "k": 60.0 * _soft(o.t), "e": Vector3(0.7, -0.7, 0)}
	elif h.bears(): h.reach.L = SIDEHELD

## With the bare hand: straight from the shoulder, the other hand kept up.
static func _punch(h: Hero, o: Dictionary) -> void:
	var u: float = o.t / o.dur
	var there: float = o.hit * EARLY
	var e := pow(u / there, 1.6) if u < there else 1.0 if u < o.hit + 0.05 else maxf(0.0, 1.0 - (u - o.hit - 0.05) / 0.42)
	var left: bool = o.get("left", false)
	var q := 1.0 if left else -1.0
	h.stance = Strokes.without(Strokes.POSE.fists, "RL")
	h.twist = 0.35 * e - q * (0.62 * e - 0.12)
	h.reach.R = {"p": Vector3(-0.10, 1.31, 0.28), "y": Vector3(0.40, 0.55, -0.62), "x": Vector3(0.15, 0.74, 0.66), "k": 50.0, "e": Vector3(-0.55, -0.85, 0.1)}
	h.reach.L = {"p": Vector3(0.12, 1.35, 0.42), "y": Vector3(-0.40, 0.55, -0.62), "x": Vector3(-0.15, 0.74, 0.66), "k": 50.0, "e": Vector3(0.55, -0.85, 0.1)}
	h.reach["L" if left else "R"] = {"p": Vector3(q * 0.12 * (1.0 - e) + q * 0.02, 1.30 + (0.06 + h.pitch * 0.45) * e, 0.26 + 0.60 * e), "y": Vector3(-q * (0.4 + 0.6 * e), 0.55 - 0.3 * e, -0.62 * (1.0 - e)),
		"x": Vector3(0, 0.74 * (1.0 - e), 0.66 + 0.34 * e), "k": 130.0 * _soft(o.t), "e": Vector3(q * 0.7, -0.7, 0.1)}

## A blow with a torch in the other hand: that arm goes with it as an empty one does, but less, and the fire stays up and out from his face.
static var _line := PackedVector4Array()
static func _brand_aside(o: Dictionary) -> Dictionary:
	if _line.is_empty(): _line.resize(Body.N)
	Body.at((o.track as Body.Track).bare, o.get("q", 0.0), _line)
	var b := _line[Body.LP]
	return {"p": Vector3(0.44, 0.0, 0.34).lerp(Vector3(b.x, b.y, b.z), 0.55), "y": Vector3(0.24, 1, 0.12), "k": 16.0, "e": Vector3(0.3, -0.95, -0.2), "cp": true, "by": true}

## The bash with a torch: the fire is what he drives at them.
static func _shove_brand(h: Hero, o: Dictionary, left: bool) -> void:
	var u: float = o.t / o.dur
	var there: float = o.hit * EARLY
	var e := pow(u / there, 1.4) if u < there else 1.0 if u < o.hit + 0.12 else maxf(0.0, 1.0 - (u - o.hit - 0.12) / 0.45)
	var q := 1.0 if left else -1.0
	h.twist = -q * 0.7 * e
	h.reach["L" if left else "R"] = {"p": Vector3(q * (0.30 - 0.22 * e), 1.10 + 0.12 * e + h.pitch * 0.6 * e, 0.22 + 0.52 * e), "y": Vector3(-q * 0.15 * e, 1.0 - 0.72 * e + h.pitch * 1.5 * e, 0.25 + 0.75 * e),
		"x": Vector3(0, -0.4, 1), "k": 130.0 * _soft(o.t), "e": Vector3(q * 0.7, -0.7, 0)}

## On guard; give: a blow taken on it {K, t, dur}: it gives, and comes back; a parry throws it out.
static func guard(h: Hero, k: String, give: Dictionary) -> void:
	var arm := h.in_hand.has("arm")
	var brand: bool = h.in_hand.get("L") == "torch"
	h.guarding = true
	if Strokes.AIM.has(k) and give.is_empty() and not brand:      # with a spear and a throwing axe the right button aims; the shield stays before him
		h.stance = Strokes.AIM["spear" if h.in_hand.get("R") == "javelin" else k]
		h.pitch = -Main.it.view.pitch * 0.8
		return
	if k in Arms.TWO:
		h.stance = Greats.guard(k)
		if not give.is_empty(): Greats.give(h, k, Strokes.board_at(give.K, minf(1.0, give.t / give.dur)))
		return
	h.stance = Strokes.POSE.wall if arm else Strokes.POSE.spear if k == "spear" else Strokes.POSE.fists if not h.in_hand.has("R") else Strokes.without(Strokes.POSE.blade, "L") if brand else Strokes.POSE.blade
	if give.is_empty(): return
	var b := Strokes.board_at(give.K, minf(1.0, give.t / give.dur))
	if arm:
		h.stance = Strokes.without(Strokes.POSE.wall, "L")
		h.reach.L = b
		h.reach.L.k = 140.0
	elif h.in_hand.has("R"):
		var z: float = b.p.z - 0.42
		h.stance = Strokes.without(h.stance, "R")
		h.reach.R = {"p": Vector3(-0.16, 1.08, 0.44 + z * 0.8), "y": Vector3(0.50, 0.84, 0.22 - z), "x": Vector3(0.1, -0.3, 1), "k": 140.0, "e": Vector3(-0.7, -0.6, -0.4)}

## The great blow gathered. t: how long it has been wound up; full: when it is as hard as it gets.
static func wound(h: Hero, k: String, t := 1.0, full := 0.35) -> void:
	var arm := h.in_hand.has("arm")
	var brand: bool = h.in_hand.get("L") == "torch"
	var p: Body.Pose = Strokes.POSE.windSpear if k == "spear" else Strokes.POSE.wind if arm or brand else Strokes.POSE.windBare
	h.stance = Greats.wind(k) if k in Arms.TWO else Strokes.without(p, "L") if brand else Strokes.POSE.windSpearArm if arm and k == "spear" else p
	# he winds himself up further till it is full, gives a jerk as it locks, and then he holds it with an effort
	var past := t - full
	h.twist = -0.10 * smoothstep(0.0, 1.0, t / full) - (0.12 * exp(-past * 9.0) + 0.011 * sin(past * 47.0) * minf(1.0, past * 3.0) if past > 0.0 else 0.0)

## The bow drawn: how far, 0 to 1; held long, the string hand trembles.
static func drawn(h: Hero, draw: float, dt: float) -> void:
	_held = _held + dt if draw >= 1.0 else 0.0
	h.stance = Strokes.archer(h.bow_q)
	if h.one.is_empty():
		h.hold = {"name": "bow_draw", "at": DRAW[0] + (DRAW[1] - DRAW[0]) * (minf(1.0, draw * 1.15) - (0.010 * (1.0 + sin(_held * 44.0)) if _held > 1.5 else 0.0)), "full": true, "k": 13.0}
	h.pitch = -Main.it.view.pitch * 0.9

## The crossbow at his shoulder, his eye along it; cocked: how far it is loaded.
static func crossed(h: Hero, _cocked: float, _dt: float) -> void:
	h.stance = Greats.aim()
	h.pitch = -Main.it.view.pitch * 0.9

## The bow upright, its back to the mark and its belly to the drawing hand, while he aims and as he looses; at his side it hangs along his way.
static func bow(h: Hero, aim: bool, draw: float) -> void:
	if not h.in_hand.get("L", "") in ["bow", "elmBow", "hornBow"] or h.fixed != null or h.swim or h.down or h.heavy or not h.dash.is_empty(): return
	var n: String = h.one.get("name", "")
	if n != "" and n != "bow_shoot" and n != "hit": return
	if not aim and n != "bow_shoot":
		h.reach.L = {"y": Vector3(0.10, 0.50, 0.86), "k": 14.0, "m": 0.8}
		return
	var x := Vector3(sin(h.yaw) * cos(h.pitch), sin(h.pitch), cos(h.yaw) * cos(h.pitch))
	if draw > 0.12: x = (h.fig.place("L").global_position - h.fig.place("R").global_position).normalized()
	h.reach.L = {"w": true, "x": x, "y": Vector3(-x.x * x.y + 0.16 * cos(h.yaw), 1.0 - x.y * x.y, -x.z * x.y - 0.16 * sin(h.yaw)), "k": 20.0}
