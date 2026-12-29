class_name Trolls
extends Object
## The trolls: what they look like is laid on here, how each kind fights stands in its table, and `spawn` sets one in the world. One of them is src/troll.gd, its body src/troll_body.gd.
## How they are made: tools/sculpt/trolls. What a level builder needs to know: docs/state/trolls.md.

static var _mats := {}

## The hide, the hair and the eyes, each a material shared by all of a kind.
static func material(kind: String, part: String) -> ShaderMaterial:
	var what := "hair" if part.begins_with("hair") else "eye" if part.begins_with("eye") else "skin"
	var key := kind + what
	if _mats.has(key): return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = load({"hair": "res://shaders/troll_hair.gdshader", "eye": "res://shaders/troll_eye.gdshader", "skin": "res://shaders/troll.gdshader"}[what])
	if what == "skin": m.set_shader_parameter("hide", load("res://models/troll_hide.png"))
	var own: Dictionary = LOOK.get(kind, {}).get(what, {})
	for k: String in own: m.set_shader_parameter(k, own[k])
	_mats[key] = m
	return m

## How coarse the hide is and how the hair is cut, by kind.
const LOOK := {
	"troll_brute": {"skin": {"grain": 1.5, "rough": 1.0}, "hair": {"locks": 5.0}},
}

## A figure out of game/models/troll_*.glb in its own materials.
static func dress(f: Fig) -> Fig:
	for n: String in f.parts: (f.parts[n] as MeshInstance3D).material_override = material(f.kind, n)
	return f
