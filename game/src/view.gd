class_name View
extends RefCounted
## The eye behind him: free to look, close to the ground without going into it, and a step aside when there is a fight.

var cam: Camera3D
var yaw := 0.0
var pitch := 0.16
var want := 5.6
var dist := 5.6
var got := 5.6
var y := NAN
var fray := 0.0
var nigh := 0.0
var aside := 0.0

func look(d: Vector2, k := 0.0032) -> void:
	yaw -= d.x * k
	pitch = clampf(pitch + d.y * k, -1.05, 1.45)

func tick(dt: float, h: Hero, foe: Foe) -> void:
	var E := Hero.toward
	dist = E.call(dist, want, 9.0, dt)
	var ey := h.p.y + 1.62
	y = ey if is_nan(y) or absf(y - ey) > 2.5 else E.call(y, ey, 11.0 if h.ground else 24.0, dt)
	var on := foe != null
	fray = E.call(fray, 1.0 if on else 0.0, 3.0, dt)
	nigh = E.call(nigh, clampf(1.0 - (foe.d - 2.0) / 4.0, 0.0, 1.0) if on else 0.0, 3.0, dt)
	var up := minf(1.45, pitch + 0.17 * fray + 0.13 * nigh)
	var d := Vector3(-sin(yaw) * cos(up), sin(up), -cos(yaw) * cos(up))
	var o := Vector3(h.p.x, y, h.p.z)
	var far := dist
	var built := Build.sight(o, d, dist, 0.24) if Build.pieces else dist   # what he has built: walls, floors and roofs
	for i in range(1, 41):
		var a := o + d * dist * i / 40.0
		var stop := a.y < Land.height(a.x, a.z) + 0.5 or dist * i / 40.0 > built
		if not stop:
			for q in Things.walls_near(a.x, a.z):
				if a.y > q[5] or a.y < q[6]: continue
				var e := Vector2(q[2] - q[0], q[3] - q[1])
				var t := clampf(Vector2(a.x - q[0], a.z - q[1]).dot(e) / maxf(0.001, e.length_squared()), 0.0, 1.0)
				if (Vector2(q[0], q[1]) + e * t).distance_to(Vector2(a.x, a.z)) < 0.24:
					stop = true
					break
		if stop:
			far = maxf(0.45, dist * (i - 1) / 40.0)
			break
	got = E.call(got, far, 26.0 if far < got else 5.0, dt)
	var t := minf(got, far + 0.25)
	aside = E.call(aside, 1.15 + 0.5 * nigh if on else 0.0, 3.0, dt)
	var sd := aside * minf(1.0, t / 2.4)
	var at := o + d * t + Vector3(-cos(yaw) * sd, aside * 0.2, sin(yaw) * sd)
	at.y = maxf(at.y, maxf(Land.height(at.x, at.z) + 0.55, Sea.level(at.x, at.z) + 0.38 if at.y < 1.2 else -9.0))
	cam.global_transform = Transform3D(Basis.from_euler(Vector3(-(pitch + 0.12 * fray + 0.10 * nigh), yaw + PI + 0.13 * fray + 0.07 * nigh, 0)), at)
	h.fig.visible = t > 0.75
