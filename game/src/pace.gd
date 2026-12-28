class_name Pace
## How finely the world is drawn. Alone on the card it is drawn point for point; when something else has the card too (Robin, 2026-12-28: "The game is a little laggy, but maybe that is because ... im playing wow
## forever also") it is drawn a little coarser and laid out to the full size again (FSR 1), a step at a time, until it goes evenly, and finer again when there is room. The boards and letters are always at the full size.
## Where a step does not help, because the other one simply takes what is left, it goes back at once and leaves it so for a while.
## A step is not seen as a jerk (bot=ab_look measures it) and hardly as a picture; what each saves: bot=ab. Settings, Picture: by itself, or always the same.

const STEPS := [1.0, 0.87, 0.77, 0.67]
const SLOW := 13.5        ## ms a frame, in the middle: slower than that it gives way
const GOOD := 11.0        ## and so quick it must be after the step for it to go finer again

static var step := 0
static var _took := PackedFloat32Array()
static var _wait := 3.0          ## nothing is judged before that: a world just begun, a step just made
static var _calm := 0.0          ## so long it has had room for a finer step
static var _patience := 5.0      ## so long it must have; longer each time it went finer too soon
static var _since := 99.0        ## seconds since it last went finer
static var _before := 0.0        ## what a frame took before it gave way: a step that saves nothing is taken back
static var _no_use := 0.0        ## and for so long it does not try again

static func start() -> void:
	_took.clear()
	_wait = 3.0
	_calm = 0.0
	put(step if auto() else _fixed())

## A run by script is drawn at its finest, unless it asks for this (pace=1).
static func on() -> bool: return Main.it.args.has("pace") or not (Main.it.args.has("quiet") or Main.it.args.has("bot"))

static func auto() -> bool: return UI.choices.fine == 0

static func _fixed() -> int: return [0, 0, 2, 3][clampi(UI.choices.fine, 0, 3)]

## What was chosen in the settings takes hold.
static func chosen() -> void:
	_patience = 5.0
	_no_use = 0.0
	_before = 0.0
	put(0 if auto() else _fixed())

static func put(n: int) -> void:
	step = clampi(n, 0, STEPS.size() - 1)
	var v := Main.it.get_viewport()
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if step == 0 else Viewport.SCALING_3D_MODE_FSR
	v.fsr_sharpness = 0.9
	v.scaling_3d_scale = STEPS[step]
	_took.clear()
	_calm = 0.0

## The screen's own pace is no fault of the card: on one of 60 a second no frame is quicker than 16.7 ms.
static func _slow() -> float: return maxf(SLOW, 1150.0 / maxf(30.0, DisplayServer.screen_get_refresh_rate()))

static func _weight(n: int) -> float: return 0.35 + 0.65 * STEPS[n] * STEPS[n]      # about what a step costs beside the others

static func tick(dt: float) -> void:
	if not auto(): return
	_since += dt
	_no_use = maxf(0.0, _no_use - dt)
	_wait -= dt
	if _wait > 0.0 or dt > 0.12: return
	_took.append(dt * 1000.0)
	if _took.size() < 45: return
	_took.sort()
	var mid := _took[_took.size() / 2]
	var long := 0.0
	for t in _took: long += t / 1000.0
	_took.clear()
	judge(mid, long)

## The middle of some frames, and how long they took together.
static func judge(mid: float, long: float) -> void:
	if _before > 0.0:
		var saved := mid < _before * 0.955
		_before = 0.0
		if not saved and mid > _slow():
			put(step - 1)
			_no_use = 40.0
			_wait = 0.8
			return
	if mid > _slow():
		_calm = 0.0
		if step == STEPS.size() - 1 or _no_use > 0.0: return
		if _since < 12.0: _patience = minf(120.0, _patience * 2.0)      # it was too soon
		put(step + 1)
		_before = mid
		_wait = 0.8
	elif step > 0 and mid * _weight(step - 1) / _weight(step) < _slow() * GOOD / SLOW:
		_calm += long
		if _calm < _patience: return
		_since = 0.0
		put(step - 1)
		_wait = 0.8
	else: _calm = 0.0
