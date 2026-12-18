class_name PressurePlate
extends Area2D
## Pressure plate. "flip" reverses the running direction (secret rooms),
## "gate" opens the linked portcullis for a few seconds.

var plate_kind: StringName = &"flip"
var one_shot := true
var gate: Node = null
var tall_trigger := false

var _used := false
var _cooldown := 0.0
var _pressed_time := 0.0
var _t := 0.0
var _glow: ColorRect


func setup(kind_: StringName, one_shot_: bool, gate_: Node = null, tall: bool = false) -> void:
	plate_kind = kind_
	one_shot = one_shot_
	gate = gate_
	tall_trigger = tall


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	if tall_trigger:
		rect.size = Vector2(74.0, 200.0)
		cs.position = Vector2(0.0, -100.0)
	else:
		rect.size = Vector2(74.0, 34.0)
		cs.position = Vector2(0.0, -16.0)
	cs.shape = rect
	add_child(cs)
	body_entered.connect(_on_body_entered)
	var glow_col := Color(0.45, 0.9, 1.0) if plate_kind == &"flip" else Color(1.0, 0.75, 0.35)
	_glow = Fx.make_glow(glow_col, Vector2(150.0, 80.0), 0.5, 2.6, 0.25)
	_glow.position = Vector2(-75.0, -64.0)
	add_child(_glow)


func _process(delta: float) -> void:
	_t += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	_pressed_time = maxf(0.0, _pressed_time - delta)
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if _cooldown > 0.0:
		return
	if _used and one_shot:
		return
	if not (body is Player):
		return
	var p := body as Player
	if not p.alive or p.finished:
		return
	_cooldown = 0.6
	_pressed_time = 0.3
	var par := get_parent()
	if plate_kind == &"flip":
		if one_shot:
			_used = true
		p.reverse_run()
		Fx.burst(par, global_position + Vector2(0.0, -8.0), Color(0.5, 0.9, 1.0), 12, 170.0, 1.0, 0.45, Vector2(0.0, -40.0))
	else:
		if gate != null and gate.has_method("open"):
			gate.call("open", 4.5)
		SoundManager.play(&"gate", 1.0, -4.0)
		Fx.burst(par, global_position + Vector2(0.0, -8.0), Color(1.0, 0.8, 0.4), 12, 160.0, 1.0, 0.45, Vector2(0.0, -40.0))
	queue_redraw()


func _draw() -> void:
	var base_col := Color(0.45, 0.86, 1.0) if plate_kind == &"flip" else Color(1.0, 0.8, 0.42)
	var dead := _used and one_shot
	if dead:
		base_col = Color(0.45, 0.48, 0.58)
	var sink := 0.0
	if _pressed_time > 0.0 or dead:
		sink = 6.0

	# pedestal
	draw_rect(Rect2(-38.0, -12.0, 76.0, 16.0), Color(0.12, 0.13, 0.24))
	draw_rect(Rect2(-38.0, -12.0, 76.0, 4.0), Color(0.36, 0.38, 0.56))

	# top plate
	var top_y := -6.0 + sink
	draw_rect(Rect2(-31.0, top_y - 6.0, 62.0, 8.0), Color(base_col.r * 0.55, base_col.g * 0.6, base_col.b * 0.7))
	draw_rect(Rect2(-31.0, top_y - 6.0, 62.0, 3.0), base_col)

	var pulse := 0.65 + 0.35 * sin(_t * 5.0)
	if not dead:
		draw_circle(Vector2(0.0, top_y - 4.5), 9.0, Color(base_col.r, base_col.g, base_col.b, 0.35 * pulse))
		if plate_kind == &"flip":
			draw_polyline(PackedVector2Array([
				Vector2(-18.0, top_y - 4.0), Vector2(-10.0, top_y - 9.0), Vector2(-10.0, top_y - 6.0),
				Vector2(10.0, top_y - 6.0), Vector2(10.0, top_y - 9.0), Vector2(18.0, top_y - 4.0),
			]), Color(base_col.r, base_col.g, base_col.b, 0.95), 2.0, true)
		else:
			draw_polyline(PackedVector2Array([
				Vector2(-10.0, top_y - 4.0), Vector2(0.0, top_y - 11.0), Vector2(10.0, top_y - 4.0),
			]), Color(base_col.r, base_col.g, base_col.b, 0.95), 2.2, true)
