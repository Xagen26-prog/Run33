class_name RunePad
extends Area2D
## Magic rune on the floor. Launches the princess high up to the upper route.

var strength := -1150.0
var cooldown := 0.0

var _t := 0.0
var _pulse := 0.0
var _flash := 0.0
var _glow: ColorRect


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24.0, 42.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -12.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)
	_glow = Fx.make_glow(Color(0.45, 0.8, 1.0), Vector2(170.0, 150.0), 0.4, 2.0, 0.2)
	_glow.position = Vector2(-85.0, -105.0)
	add_child(_glow)


func _process(delta: float) -> void:
	_t += delta
	cooldown = maxf(0.0, cooldown - delta)
	_pulse = 0.6 + 0.4 * sin(_t * 4.0)
	_flash = maxf(0.0, _flash - delta * 1.8)
	if _glow != null:
		_glow.modulate.a = clampf(_pulse * 0.55 + _flash, 0.0, 1.0)
	if Fx.near_view(self, 240.0):
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if not (body is Player):
		return
	if cooldown > 0.0:
		return
	var p := body as Player
	if not p.alive or p.finished or p.state == Player.State.DEAD:
		return
	cooldown = 0.7
	_flash = 1.0
	SoundManager.play(&"pad", randf_range(0.96, 1.06))
	Fx.burst(get_parent(), global_position + Vector2(0.0, -10.0), Color(0.5, 0.85, 1.0), 14, 200.0, 1.1, 0.5, Vector2(0.0, -120.0))
	p.launch(strength)


func _draw() -> void:
	# flattened glowing rune disc on the floor
	draw_set_transform(Vector2(0.0, -4.0), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 36.0, Color(0.12, 0.13, 0.24))
	draw_circle(Vector2.ZERO, 31.0, Color(0.2, 0.28, 0.45))
	draw_arc(Vector2.ZERO, 28.0, 0.0, TAU, 32, Color(0.5, 0.9, 1.0, clampf(0.45 + 0.4 * _pulse + _flash, 0.0, 1.0)), 3.0, true)
	draw_arc(Vector2.ZERO, 19.0, _t * 1.5, _t * 1.5 + 4.4, 20, Color(0.75, 0.95, 1.0, 0.55 + 0.35 * _pulse), 2.4, true)
	for i in 4:
		var a := _t * 1.2 + float(i) * TAU / 4.0
		draw_circle(Vector2(cos(a), sin(a)) * 24.0, 2.6, Color(0.85, 0.98, 1.0, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# rising up-arrow sparks
	for i in 3:
		var ax := -18.0 + float(i) * 18.0
		var bob := fposmod(_t * 60.0 + float(i) * 22.0, 54.0)
		var a2 := clampf(1.0 - bob / 54.0, 0.0, 1.0)
		draw_polyline(PackedVector2Array([
			Vector2(ax - 6.0, -14.0 - bob), Vector2(ax, -24.0 - bob), Vector2(ax + 6.0, -14.0 - bob),
		]), Color(0.65, 0.95, 1.0, a2 * (0.5 + _flash)), 2.4, true)
