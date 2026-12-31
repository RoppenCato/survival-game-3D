class_name TrollFolk
extends Man
## One of the tussar, the friendly family under the mountain (docs/state/trolls.md). Folk does with his figure what it does with anybody's: Trolls.person(who) gives a Fig with one of these for its `man`, and Man.worker hands the
## asking on to `lives`. So he goes, stands at his work, sits, greets, turns his head to whom he speaks with, and speaks. What is his own: a flame held close makes him shy of it.

const SAYS := {"stokk": "tussar_father", "mosa": "tussar_wife", "kvist": "tussar_lad", "grastein": "tussar_old", "harung": "tussar_young"}
const PACE := {"walk": [0.42, 0.62], "run": [0.52, 0.44]}      ## how long a step is, in legs, and for how much of a round the foot stands (tools/sculpt/trolls/moves_tussar.py)

var who := ""
var legs := 1.0
var on: TrollBody
var _now := ""
var _said := 0.0
var _shy := 0.0

func _init(fig: Fig) -> void:      # Man's own _init is for a man's bones: it is not called
	f = fig
	f.man = self
	f.top_level = true
	who = f.kind.trim_prefix("troll_")
	on = TrollBody.new(f)
	on.slow = 1.3 if who == "grastein" else 0.8 if who == "harung" else 1.0
	on.stepped = _stepped
	legs = on.soles[0].reach
	life = randf() * 100.0

## What Folk asks of him (Folk._asked): v, far, sit, rate, clip, work, who, talk, floor.
func lives(q: Variant, dt: float, o: Dictionary) -> void:
	ask()
	p = Vector3(q.x, q.y, q.z)
	yaw = q.yaw
	go = o.get("v", 0.0)
	far = o.get("far", false)
	floor_at = o.get("floor", Callable())
	look = o.get("who")
	var sits: bool = true if o.get("sit") else false
	var asked: String = o.get("clip") if o.get("clip") else ""
	var says: bool = o.get("talk") == "says"
	if asked == "eat": sits = true
	if go < 0.12:
		if asked and f.has_clip(("sit_" if sits else "") + asked): clip = ("sit_" if sits else "") + asked
		elif asked and asked != "sit" and f.has_clip(asked): clip = asked
		elif sits: clip = "sit_talk" if says else "sit"
		elif o.get("work"): clip = "tend"
		elif says: clip = "talk"
	if says and look != null: _speaks(dt)
	tick(dt)

func _speaks(dt: float) -> void:
	_said -= dt
	if _said > 0.0: return
	_said = 2.2 + randf() * 2.6
	Snd.at(SAYS.get(who, "tussar_mumble"), p + Vector3(0, 1.6, 0), 0.6, randf_range(0.95, 1.06))

func _tick(dt: float) -> void:
	life += dt
	var n := clip
	if n == "lie" or rigid and n == "":      # they sleep sitting, on the edge of the bed
		n = "sleep"
		p.y -= 0.55
	elif go > 0.12: n = "run" if go > 2.0 * sqrt(legs) else "walk"
	elif n == "": n = "idle"
	# a flame before his nose
	var h: Hero = Main.it.hero
	var burns: bool = h.torch_on and h.p.distance_to(p) < 3.4 and n in ["idle", "talk"]
	_shy = move_toward(_shy, 1.0 if burns else 0.0, dt * 1.5)
	if _shy > 0.6 and n == "idle": n = "shy"
	var r := 1.0
	if PACE.has(n):
		var step_: float = 0.26 if who == "grastein" and n == "walk" else PACE[n][0]
		r = go * f.span(n) / (2.0 * step_ * legs / PACE[n][1])
	if n != _now:
		_now = n
		var a := f.low.act(n)
		if a and not a.live and not a.clip.loop: a.t = 0.0
	f.position = p
	f.rotation = Vector3(0, yaw, 0)
	f.low.mix(n, r, dt, 6.0)
	f.low.advance(dt)
	f.pale(dt)
	_out = not f.seen()
	if _out:
		on.loose()
		return
	f.sample()
	on.under = floor_at if floor_at.is_valid() else ground
	on.look = look
	on.gaze = 0.0 if n in ["sleep", "hide", "shy"] else 0.9
	on.lay(dt) if not far else on._fk()
	f.write()
	var s := smoothstep(16.0, 5.0, h.p.distance_to(p)) if h.torch_on else 0.0
	if absf(s - on.shine) > 0.02 and f.parts.has("eyes"):
		on.shine = s
		(f.parts.eyes as MeshInstance3D).set_instance_shader_parameter("shine", s * 0.35)      # kind eyes: they shine less

func _stepped(_o: TrollBody.Sole, at_: Vector3) -> void:
	if at_.distance_to(Main.it.hero.p) < 22.0: Snd.at("tussar_step", at_, 0.35, randf_range(0.94, 1.06) * (1.25 if who in ["kvist", "harung"] else 1.0))
