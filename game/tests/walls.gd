extends Bot
## Up every stair of the walls and along their walks, on foot, in any water:   T=170 sh tools/play.sh walls all C:/folder water=trial [stairs=6]
## Of the slabs of stone (home.json): a narrow one that rises is a stair, the others are the walk, piece by piece.

var walk := []                   ## [Vector3 the middle of a piece of it, the slab]
var been := {}

func play() -> void:
	var stairs := []
	for s: Dictionary in Data.home().slabs:
		if not s.has("stone"): continue
		if absf(s.get("to", s.y) - s.y) > 1.2 and s.x1 - s.x0 < 1.7: stairs.append(s)
		else: walk.append([_at(s, 0.5), s])
	say("%d stairs, %d pieces of walk" % [stairs.size(), walk.size()])
	if stairs.is_empty(): return
	for s: Dictionary in stairs.slice(0, int(main.args.get("stairs", "6"))): await _up(s)
	await pic("on_the_wall", {"dist": 6.0, "pitch": 0.2})
	say("%d of %d pieces walked" % [been.size(), walk.size()])

## A place on a slab: k from its one end to the other.
func _at(s: Dictionary, k: float) -> Vector3:
	var m := Vector2((s.x0 + s.x1) / 2.0, (s.z0 + s.z1) / 2.0)
	var z: float = lerpf(s.z0, s.z1, k)
	var a: float = s.get("a", 0.0)
	return Vector3(m.x + sin(a) * (z - m.y), lerpf(s.y, s.get("to", s.y), k), m.y + cos(a) * (z - m.y))

func _up(s: Dictionary) -> void:
	var up: bool = s.get("to", s.y) > s.y
	var foot := _at(s, 0.0 if up else 1.0)
	var head := _at(s, 1.0 if up else 0.0)
	var way := Vector2(head.x - foot.x, head.z - foot.z).normalized()
	await tp(foot.x - way.x * 1.6, foot.z - way.y * 1.6, head.x, head.z)
	await go(head.x, head.z, 0.5, 9.0)
	if not want(h().p.y > head.y - 0.6, "the stair at %.0f, %.0f: he comes to %.1f of %.1f m" % [foot.x, foot.z, h().p.y, head.y]):
		await pic("stair_%.0f_%.0f" % [foot.x, foot.z])
		return
	var n := 0
	var was: Variant = null
	while n < 60:      # on to the nearest piece he has not been on, as long as there is one beside him
		var best: Variant = null
		var far := 7.5
		for q: Array in walk:
			var d: float = q[0].distance_to(h().p)
			if d < far and not been.has(q[1]) and absf(q[0].y - h().p.y) < 2.2:
				far = d
				best = q
		if best == null: break
		been[best[1]] = true
		var top: Vector3 = best[0]
		if not await go(top.x, top.z, 0.8, 8.0) or h().p.y < top.y - 0.7:
			want(false, "from the walk at %s he comes no further than %s, wanted %s" % [was, h().p.snappedf(0.1), top.snappedf(0.1)])
			await pic("walk_%.0f_%.0f" % [top.x, top.z])
			return
		was = top.snappedf(0.1)
		n += 1
	say("and %d pieces along the walk, to %s" % [n, h().p.snappedf(0.1)])
