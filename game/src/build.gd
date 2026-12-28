class_name Build
extends Node3D
## Not written yet: the empty frame of reference/browser3d/src/build.js (tools/export/frames.js). Whoever writes it puts its own words here.

static var it: Build
static var KIND: Variant = {}
static var LIST: Variant = []
static var pieces: Variant = []
static var settles: Variant = null
static var slabs: Variant = []
static var changed: Variant = null

static func framed(p = null):
	return null

static func lacks():
	return null

static func fill(which = null):
	return null

static func floor_at(x = null, z = null):
	return -INF

static func hold(p = null):
	return null

static func touch_ground():
	return null

static func place(k = null, x = null, y = null, z = null, a = 0, open = 0):
	return null

static func take(p = null):
	return null

static func turn_into(p = null, k = null):
	return null

static func swing(p = null):
	return null

static func clear():
	return null

static func fires(l = null):
	return null

static func deck(x = null, z = null, y = null):
	return null

static func ceiling(x = null, z = null, y = null):
	return INF

static func covers(x = null, z = null):
	return null

static func within(x = null, y = null, z = null, r = 0.12):
	return null

static func door(x = null, y = null, z = null):
	return null

static func look(o = null, d = null, hx = null, hy = null, hz = null, reach = 8):
	return null

static func aim(k = null, at = null, o = null, d = null, hx = null, hy = null, hz = null, a = null, free = null, was = null, row = null):
	return null

static func shape_of(k = null, v = 0):
	return null

static func icon(k = null):
	return null

static func warm(r = null):
	return null

static func on_change(f = null):
	return null

static func start(sc = null):
	return null

static func show_ghost(g = null, bad = null, at = null):
	return null

static func on_fell(f = null):
	return null

static func refuse():
	return null

static func tick(dt = null, x = null, y = null, z = null):
	return null

static func icons():
	return null

static func save(): return []

static func load_saved(_l = null): pass

## Arnor's roof as it is saved once all its pieces lie
static func arnors_roof(): return []
