class_name TrollGuests
extends Troll
## The tussar as one looks at them in the arena: the family by its fire in the middle of the ring, and Harung, who hides behind them. They fight nobody, and nothing does them harm.

const AT := [["grastein", -2.6, -0.5, {"sit": {"x": 0}}], ["stokk", 1.2, -2.5, {"sit": {"x": 0}, "talk": "says"}], ["mosa", -1.1, -2.6, {}], ["kvist", 2.7, -0.4, {}]]      ## who, where from the fire, what he does

var _souls := []
var _child: TrollChild
var _fire: Node3D
var _light: Lights.Source

func dress_up() -> void:
	fig = Trolls.person("stokk")      # the picture on the board is his
	fig.man = null
	fig.visible = false
	fig.now = "idle"

func _set_out() -> void:
	for a: Array in AT:
		var q := {"x": p.x + a[1], "z": p.z + a[2], "y": 0.0, "yaw": atan2(-a[1], -a[2]), "fig": Trolls.person(a[0]), "o": a[3].duplicate()}
		q.y = Land.height(q.x, q.z)
		if a[3].has("sit"):
			q.o.floor = func(x_: float, z_: float) -> float: return Land.height(x_, z_)
			var log_ := Fig.thing("looseStone")
			if log_:
				add_child(log_)
				log_.top_level = true
				log_.global_position = Vector3(q.x, q.y + 0.1, q.z) - Vector3(sin(q.yaw), 0, cos(q.yaw)) * 0.25
				log_.scale = Vector3.ONE * 1.1 / maxf(0.05, log_.mesh.get_aabb().get_longest_axis_size())
		add_child(q.fig)
		_souls.append(q)
	_fire = Flame.make(0.8)
	add_child(_fire)
	_fire.top_level = true
	_fire.global_position = p + Vector3(0, 0.05, 0)
	_light = Lights.source(p + Vector3(0, 0.8, 0), 1.0, 11.0)
	var hides := []
	for a: Array in AT.slice(0, 3): hides.append(p + Vector3(a[1], 0, a[2]) * 1.75)
	_child = TrollChild.make(p + Vector3(5.0, 0, 1.5), hides)

func tick(dt: float) -> void:
	var h: Hero = Main.it.hero
	d = Vector2(h.p.x - p.x, h.p.z - p.z).length()
	td = d
	if dummy:      # for his picture
		fig.visible = true
		position = p
		rotation.y = yaw
		fig.tick(dt)
		return
	if _souls.is_empty(): _set_out()
	for q: Dictionary in _souls:
		var o: Dictionary = q.o
		o.who = h.p if d < 7.0 else null
		Man.worker(q, dt, h, o)

func hurt(_dmg: float, _where: Variant, _hard := 1.0, _o := {}) -> String: return ""
func bal_up(_n: float) -> bool: return false
func stagger(_s := 1.7) -> void: pass
func burn(_s: float) -> void: pass
func awake() -> bool: return false
func calm() -> bool: return true

func _exit_tree() -> void:
	super()
	if _light: Lights.drop(_light)
	if is_instance_valid(_child): _child.queue_free()
