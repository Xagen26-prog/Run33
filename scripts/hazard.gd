class_name Hazard
extends Area2D
## Lethal traps: a static strip of spikes or a swinging pendulum blade.

var hazard_type: StringName = &"spikes"
var width := 120.0
var arm_length := 220.0
var max_angle := 0.9
var angular_speed := 2.2
var phase := 0.0
var blade_radius := 27.0

var _t := 0.0
var _blade_pos := Vector2.ZERO
var _blade_shape: CollisionShape2D


func setup_spikes(w: float) -> void:
	hazard_type = &"spikes"
	width = w


func setup_pendulum(arm_len: float, max_ang: float, speed: float, ph: float) -> void:
	hazard_type = &"pendulum"
	arm_length = arm_len
	max_angle = max_ang
	angular_speed = speed
	phase = ph


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 3
	body_entered.connect(_on_body_entered)
	if hazard_type == &"spikes":
		var cs := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(width, 28.0)
		cs.shape = rect
		cs.position = Vector2(width * 0.5, 18.0)
		add_child(cs)
	else:
		_blade_shape = CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = blade_radius
		_blade_shape.shape = circle
		add_child(_blade_shape)
		_update_blade()


func _physics_process(delta: float) -> void:
	if hazard_type == &"pendulum":
		_t += delta
		_update_blade()


func _update_blade() -> void:
	var ang := sin(_t * angular_speed + phase) * max_angle
	_blade_pos = Vector2(sin(ang) * arm_length, cos(ang) * arm_length)
	if _blade_shape != null:
		_blade_shape.position = _blade_pos
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		(body as Player).die()


func _draw() -> void:
	if hazard_type == &"spikes":
		_draw_spikes()
	else:
		_draw_pendulum()


func _draw_spikes() -> void:
	draw_rect(Rect2(0.0, 22.0, width, 10.0), Color(0.13, 0.12, 0.2))
	draw_line(Vector2(0.0, 22.0), Vector2(width, 22.0), Color(0.42, 0.4, 0.58), 2.0)
	var n := maxi(1, int(width / 22.0))
	var step := width / float(n)
	for i in n:
		var x := float(i) * step
		var tip := Vector2(x + step * 0.5, 3.0 + fposmod(float(i) * 3.7, 5.0))
		var l := Vector2(x + 1.0, 24.0)
		var r := Vector2(x + step - 1.0, 24.0)
		draw_colored_polygon(PackedVector2Array([l, tip, r]), Color(0.62, 0.66, 0.8))
		draw_colored_polygon(PackedVector2Array([Vector2(x + step * 0.5, 24.0), tip, r]), Color(0.34, 0.36, 0.54))
		draw_line(Vector2(x + step * 0.42, 11.0), tip, Color(1.0, 0.85, 0.95, 0.65), 1.3, true)
		draw_circle(tip, 2.0, Color(1.0, 0.35, 0.45, 0.8))


func _draw_pendulum() -> void:
	draw_line(Vector2.ZERO, _blade_pos, Color(0.55, 0.58, 0.7), 4.0, true)
	draw_line(Vector2.ZERO, _blade_pos, Color(0.28, 0.3, 0.4), 1.6, true)
	var count := 7
	for i in count:
		var p := _blade_pos * (float(i) / float(count))
		draw_circle(p, 2.6, Color(0.7, 0.74, 0.86))
	draw_circle(Vector2.ZERO, 8.0, Color(0.3, 0.3, 0.42))
	draw_circle(Vector2(-2.0, -2.0), 3.0, Color(0.62, 0.66, 0.8))

	var ang := sin(_t * angular_speed + phase) * max_angle
	draw_set_transform(_blade_pos, -ang, Vector2.ONE)
	draw_circle(Vector2.ZERO, 32.0, Color(1.0, 0.3, 0.4, 0.12))
	var crescent := PackedVector2Array([
		Vector2(30.0, 0.0), Vector2(22.0, -22.0), Vector2(0.0, -30.0), Vector2(-22.0, -22.0),
		Vector2(-30.0, 0.0), Vector2(-22.0, 22.0), Vector2(0.0, 30.0), Vector2(22.0, 22.0),
	])
	draw_colored_polygon(crescent, Color(0.46, 0.5, 0.64))
	var inner := PackedVector2Array([
		Vector2(20.0, 0.0), Vector2(14.0, -15.0), Vector2(0.0, -21.0), Vector2(-14.0, -15.0),
		Vector2(-20.0, 0.0), Vector2(-14.0, 15.0), Vector2(0.0, 21.0), Vector2(14.0, 15.0),
	])
	draw_colored_polygon(inner, Color(0.72, 0.76, 0.9))
	draw_circle(Vector2.ZERO, 7.0, Color(0.2, 0.2, 0.32))
	draw_circle(Vector2(-2.0, -2.0), 2.6, Color(0.8, 0.84, 0.96))
	draw_arc(Vector2.ZERO, 28.0, 0.3, 2.8, 14, Color(1.0, 0.42, 0.52, 0.9), 2.4, true)
	draw_arc(Vector2.ZERO, 28.0, 3.5, 5.9, 14, Color(0.6, 0.85, 1.0, 0.65), 1.8, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
