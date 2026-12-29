class_name Hands
extends RefCounted
## What the player's hands do, as the hero, the fight and the building read it. Main fills it from the keyboard and the mouse; tests fill it as they like.

var k := {"w": 0.0, "s": 0.0, "a": 0.0, "d": 0.0, "shift": 0.0}
var lmb := false
var rmb := false
var use := false         ## E is held: what lies by his feet is taken as he goes
var jump := false        ## set by the key, cleared by the hero
var held := false        ## the key for it is still down
var auto := false
var walk_on := false
var sneak_on := false
var aim := false         ## the bow is up
var sights := false      ## he aims what he will throw: the eye comes over his shoulder, though not as near as for the bow
var face := false        ## he turns to what he looks at: guard, bow, a blow wound up
var foe := false         ## something near means him harm
var foe_d := 99.0        ## and how near
var build := false       ## he builds
var wind := true         ## he has breath to run

func drop() -> void:
	for q in k: k[q] = 0.0
	auto = false
	let_go()

## What his hands do, but not where he goes.
func let_go() -> void:
	lmb = false
	rmb = false
	held = false
	use = false
	face = false
	aim = false
	sights = false
