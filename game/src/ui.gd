class_name UI
extends Node3D
## Not written yet: the empty frame of reference/browser3d/src/ui.js (tools/export/frames.js). Whoever writes it puts its own words here.

static var it: UI
static var fading: Variant = null
static var Z: Variant = {}

static func dirty():
	return null

static func start(ctx = null, r = null):
	return null

static func icon(k = null):
	return null

static func toast(it = null, n = null, label = null):
	return null

static func note(x = null):
	return null

static func lack(c = null):
	return null

static func quest(title = null, done = null):
	return null

static func fresh():
	return null

static func keys(l = null, s = 9):
	return null

static func speech(who = null, x = null, more = null):
	return null

static func flash(k = null, a = 1):
	return null

static func fade(f = null, s = 0.6, word = null):
	if f: f.call()
	return null

static func now():
	return null

static func fit():
	return null

static func tick(dt = null):
	return null

static func open(p = null, id = null):
	return null

static func shut(quiet = null):
	return null

static func fog():
	return ""

static func reach():
	return null

static func map_tick():
	return null

static func shop(title = null, sub = null, rows = null):
	return null

static func card(t = null, x = null):
	return null

static func ending():
	return null

static func is_open() -> String: return ""
