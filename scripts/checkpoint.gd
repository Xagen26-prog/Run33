class_name Checkpoint
extends Area2D
## Crystal brazier. Lights up green and saves the respawn position.

var active := false

var _t := 0.0
var _glow: ColorRect


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44.0, 130.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -65.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)
	_glow = Fx.make_glow(Color(0.45, 0.75, 1.0), Vector2(150.0, 190.0), 0.45, 2.2, 0.18)
	_glow.position = Vector2(-75.0, -160.0)
	add_child(_glow)


func _process(delta: float) -> void:
	_t += delta
	if Fx.near_view(self, 240.0):
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not (body is Player):
		return
	var p := body as Player
	if not p.alive or p.finished:
		return
	if active:
		return
	active = true
	p.set_checkpoint(global_position + Vector2(0.0, -30.0))
	SoundManager.play(&"checkpoint", randf_range(0.95, 1.05), -4.0)
	if _glow != null:
		var mat := _glow.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("glow_color", Color(0.4, 1.0, 0.78))
			mat.set_shader_parameter("intensity", 0.8)


func _draw() -> void:
	var col := Color(0.45, 0.75, 1.0) if not active else Color(0.45, 1.0, 0.78)
	# pedestal
	draw_rect(Rect2(-12.0, -34.0, 24.0, 34.0), Color(0.22, 0.23, 0.36))
	draw_rect(Rect2(-16.0, -40.0, 32.0, 8.0), Color(0.34, 0.36, 0.54))
	draw_line(Vector2(-16.0, -40.0), Vector2(16.0, -40.0), Color(1.0, 0.84, 0.45, 0.7), 1.4)
	draw_rect(Rect2(-9.0, -22.0, 18.0, 5.0), Color(0.1, 0.1, 0.2))
	draw_line(Vector2(0.0, -30.0), Vector2(0.0, -10.0), Color(col.r, col.g, col.b, 0.6), 2.0, true)

	# floating crystal
	var bob := sin(_t * 2.4) * 4.0
	var c := Vector2(0.0, -66.0 + bob)
	draw_circle(c, 24.0, Color(col.r, col.g, col.b, 0.18))
	if active:
		for i in 3:
			var a := _t * 1.6 + float(i) * TAU / 3.0
			draw_circle(c + Vector2(cos(a), sin(a) * 0.7) * 20.0, 2.4, Color(0.85, 1.0, 0.92, 0.85))
	var pts := PackedVector2Array([
		c + Vector2(0.0, -16.0), c + Vector2(9.0, -3.0), c + Vector2(0.0, 16.0), c + Vector2(-9.0, -3.0),
	])
	draw_colored_polygon(pts, col.darkened(0.15))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0.0, -16.0), c + Vector2(9.0, -3.0), c + Vector2(0.0, 2.0),
	]), col.lightened(0.35))
	draw_polyline(PackedVector2Array([
		c + Vector2(0.0, -16.0), c + Vector2(9.0, -3.0), c + Vector2(0.0, 16.0),
		c + Vector2(-9.0, -3.0), c + Vector2(0.0, -16.0),
	]), Color(1.0, 1.0, 1.0, 0.75), 1.4, true)

	# little brackets
	draw_line(Vector2(-12.0, -44.0), Vector2(-18.0, -54.0), Color(0.4, 0.42, 0.6), 3.0, true)
	draw_line(Vector2(12.0, -44.0), Vector2(18.0, -54.0), Color(0.4, 0.42, 0.6), 3.0, true)
