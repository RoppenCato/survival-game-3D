class_name Cold
extends RefCounted
## What the north has and no other water: the great shade of its fells, which the engine's own shadows are too short for (docs/state/north.md). Still in every other water.

static var _hours := [5.6, 21.0]
static var _is := false

static func start() -> void:
	_is = false
	_put("uFellT", -1.0)
	var f: Dictionary = Waters.it.get("fell", {})
	if f.is_empty(): return
	var n := Vector3i(int(f.size[0]), int(f.size[1]), int(f.size[2]))
	var b := Data.bytes("fell.bin")
	var ims: Array[Image] = []
	var one := n.x * n.y * 2
	for i in n.z: ims.append(Image.create_from_data(n.x, n.y, false, Image.FORMAT_RH, b.slice(i * one, (i + 1) * one)))
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RH, n.x, n.y, n.z, false, ims)
	_put("uFell", t)
	_put("uFellB", Vector4(f.at[0], f.at[1], f.at[2], f.at[3]))
	_hours = f.hours
	_is = true
	tick(0.0)

static func _put(name: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(name, v)

static func tick(_dt: float) -> void:
	if not _is: return
	var n: float = Waters.it.fell.size[2]
	var k := clampf((Sky3.hour - _hours[0]) / (_hours[1] - _hours[0]), 0.0, 1.0)
	_put("uFellT", (k * (n - 1.0) + 0.5) / n if Sky3.now.sunP.y > -0.03 else -0.25)      # at night there is none: the moon stands high (-0.25: the north all the same, for what asks only that)
