class_name Forge
## What a smith's hearth brings with it by itself (Robin's judges, 2026-12-31: "dead and dark, in a smithy"): its coals glow, a little by day and much more of an evening (the coals say so in their shape and the card draws it,
## game/shaders/thing.gdshaderinc, MARKED; so do those in the furnace's mouth), a small light of their own falls on what stands round it, and in a closed house its smoke goes out through the ridge as any fire's does (hearths.gd).
## It is no fire of his: nothing is cooked there and no beast shuns it.

const KIND := "smithHearth"
const AT := Vector3(0, 1.08, 0.14)      ## where its light comes from: over the coals, a little out from the low wall behind them
const COL := Color("ff8a48")

static var _seen := -1

static func start() -> void: _seen = -1

static func all() -> Array: return Build.parts.filter(func(p: Build.Piece) -> bool: return p.k == KIND)

## Once the fires have their smoke holes, so that a forge near one goes out through the same.
static func tick(_dt: float) -> void:
	if Build.it == null or _seen == Build.version or Hearths._seen != Build.version or not Hearths._rows.is_empty(): return
	var F := all()
	if F.any(func(p: Build.Piece) -> bool: return p.pop >= 0.0 or not p.rid.is_valid()): return
	_seen = Build.version
	for p: Build.Piece in F:
		if p.flame == null:      # what its smoke hangs on; it goes when the forge goes
			p.flame = Node3D.new()
			p.flame.position = p.X * AT
			Build.it.add_child(p.flame)
		var L := Eaves.Look.new()
		Hearths._show(p, L, Hearths._smoke_holes([p], L, p))

## Its light, laid anew with the other lights of his (Lights._his). No shadows: it costs no more than a lamp by the wall.
static func lights() -> void:
	for p: Build.Piece in all():
		var s := Lights.source(p.X * AT, 0.95, 5.0, COL, 0.42)
		s.bare = true
		s.his = true
		s.under = Build.ceiling(p.x, p.z, p.y + 0.4) < 1e8
