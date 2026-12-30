class_name HisWall
extends RefCounted
## Arnor's house stands whole from the start, but for one length of wall that he is at work on himself (Robin, 2026-12-30: "It can be whole from the start. Maybe aa wall is a little broken and he's working on
## fixing that. Instead he can have a quest that he wants some wood to fix that wall."). It is the one beside his bench, the first that is seen by who comes up from the beach. He stands at it with his hammer
## until the wood is brought; then he closes it, in a few strokes, while one looks on. How much wood and how long, mine. What a save says of the four other gaps, from when they were mended by hand, is not asked any more.

const GAP := 0                      ## which of the five gaps in Houses.mends
const WOOD := 8                     ## so many lengths he asks for
const STAND := {"x": -4.5, "z": 24.75, "yaw": PI / 2.0}
const TAKES := 2.6                  ## seconds until the boards are in
const STROKES := [0.35, 0.95, 1.55, 2.15]

static var _t := -1.0               ## how long he has been closing it; under nought: he is not

static func closed() -> bool: return Play.S.mend.any(func(i: Variant) -> bool: return int(i) == GAP)

## While it is open he is there by day.
static func at_work() -> bool: return _t >= 0.0 or not closed()

## The house as the save has it: all of it but this.
static func settle() -> void:
	_t = -1.0
	if Houses.mends.is_empty(): return
	if Play.S.q in ["shore", "house"]: Play.S.mend = []      # half mended in a game from before: he does the rest himself
	elif not closed(): Play.S.mend = [GAP]
	for m: Dictionary in Houses.mends: Houses.mended(int(m.i), int(m.i) != GAP or closed())
	Build.fill()
	Houses.roofed(true)

static func closing() -> bool: return _t >= 0.0

static func enough() -> bool: return Play.count("wood") >= WOOD

## The wood is handed over.
static func bring() -> void:
	Play.spend("wood", WOOD)
	Play.did("gave:wood:arnor")
	Play._asked("mended", "meat")
	if Main.it.smith.at == "wall": _t = 0.0
	else: UI.fade(close, 0.5)      # he sits by the fire of an evening: it is done before one has turned round

static func tick(dt: float) -> void:
	if _t < 0.0: return
	var was := _t
	_t += dt
	var m: Dictionary = Houses.mends[GAP]
	for s: float in STROKES:
		if was < s and _t >= s:
			Snd.at("yard_build", Vector3(m.x, m.y + 1.2, m.z), 0.8, randf_range(0.92, 1.06))
			Bits.burst("dust", Vector3(m.x, m.y + 0.6 + s * 0.5, m.z), 5, 1.0)
	if _t >= TAKES: close()

static func close() -> void:
	_t = -1.0
	if closed(): return
	var m: Dictionary = Houses.mends[GAP]
	Play.S.mend = [GAP]
	Houses.mended(GAP, true)
	Bits.burst("dust", Vector3(m.x, m.y + 0.3, m.z), 14, 1.6)
	Build.touch_ground()
	Snd.say("fall", 0.2, 1.5)
	Play.did("mended:house")
	Play.place_arnor()
	Play.save()
