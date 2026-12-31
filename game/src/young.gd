class_name Young
extends RefCounted
## Children, made out of the people's own figure (game/models/people.glb): the same clothes, heads and movements on bones of other lengths, each part of the mesh made larger or smaller with its bone.
## They are no small grown-ups: against its legs a child has a larger head, a longer body and slighter hands. In the figure's own measure the legs stay as long as a man's, so that everything src/body.gd knows
## of standing and stepping holds for them; the whole is then made smaller (`tall`). Made once in the skin, so that a child costs what a grown one does.
##
## The files' names are "child" (five to seven years) and "youth" (nine to eleven): Fig.src gives them as it gives "people".

## Each part: how wide, how high, how deep against a grown one's. The arms lie along x as the figure rests.
const KINDS := {
	"child": {"tall": 0.605, "Hips": [1.02, 1.0, 1.08], "Spine": [1.00, 1.08, 1.12], "Spine1": [0.98, 1.08, 1.14], "Spine2": [0.92, 1.08, 1.10], "Neck": [1.04, 0.48, 1.04], "Head": [1.40, 1.40, 1.40], "Shoulder": [0.96, 1.0, 1.0], "Arm": [0.98, 1.0, 1.0], "ForeArm": [0.98, 1.0, 1.0], "Hand": [1.02, 1.02, 1.02], "UpLeg": [1.0, 1.0, 1.0], "Leg": [1.0, 1.0, 1.0], "Foot": [1.06, 1.0, 1.04]},
	"youth": {"tall": 0.750, "Hips": [0.94, 1.0, 0.98], "Spine": [0.92, 1.03, 1.00], "Spine1": [0.90, 1.03, 1.00], "Spine2": [0.87, 1.03, 0.98], "Neck": [0.92, 0.70, 0.92], "Head": [1.19, 1.19, 1.19], "Shoulder": [0.92, 1.0, 0.95], "Arm": [0.99, 0.92, 0.92], "ForeArm": [0.99, 0.92, 0.92], "Hand": [0.98, 0.98, 0.98], "UpLeg": [0.92, 1.0, 0.92], "Leg": [0.92, 1.0, 0.92], "Foot": [1.0, 1.0, 1.0]},
}

static func is_(file: String) -> bool: return KINDS.has(file)

static func tall(file: String) -> float: return KINDS[file].tall

## What it wears, asked for as a grown one's: bare feet and shins where nothing covers them.
static func wear(w: Array) -> Array:
	return w.filter(func(n: String) -> bool: return n != "dress_trim") + ([] if "boots" in w else ["kidFeet"]) + ([] if "trousers" in w else ["kidShins"])

static func _of(K: Dictionary, bone: String) -> Vector3:
	var n := bone.trim_prefix("Left").trim_prefix("Right")
	return Body.v3(K[n]) if K.has(n) else Vector3.ONE

static func src(file: String) -> Fig.Src:
	var a := Fig.src("people")
	var K: Dictionary = KINDS[file]
	var s := Fig.Src.new()
	s.name = file
	for k: String in ["bones", "par", "own", "root", "meshes", "clips", "at", "lap", "thigh"]: s.set(k, a.get(k))
	s.meshes = a.meshes.duplicate()
	for k: String in ["dress", "dress_shift"]: s.meshes[k] = a.meshes[{"dress": "kidDress", "dress_shift": "kidDress_shift"}[k]]      # a child's own gown, whoever asks for a woman's
	s.meshes.erase("dress_trim")
	s.from = a
	var size: Array[Vector3] = []      # what carries a bone makes it larger; a bone nobody names goes with the one that carries it
	for i in a.bones.size():
		var p := a.par[i]
		var one := _of(K, a.bones[i])
		var named := one != Vector3.ONE or K.has(a.bones[i].trim_prefix("Left").trim_prefix("Right"))
		size.append(one if named or p < 0 else size[p])
		var o := a.whole[i].origin
		if p >= 0: o = s.whole[p].origin + size[p] * (a.whole[i].origin - a.whole[p].origin)
		var W := Transform3D(a.whole[i].basis, o)
		s.whole.append(W)
		s.rest.append(s.whole[p].affine_inverse() * W if p >= 0 else W)
		var R := a.whole[i].basis.orthonormalized()
		s.grown.append(R.inverse() * Basis.from_scale(size[i]) * R)
	for g: String in a.grips: s.grips[g] = [a.grips[g][0], Transform3D(a.grips[g][1].basis, s.grown[a.grips[g][0]] * a.grips[g][1].origin)]
	s.grips.head[1].basis = s.grown[a.at.Head] * s.grips.head[1].basis      # what is on its head grows with it; what is in its hand is as large as it is in anybody's
	s.skin = Fig.bound(a, s)
	return s
