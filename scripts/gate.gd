class_name Gate
extends StaticBody2D
## Portcullis that opens for a few seconds when its pressure plate is pressed.

var gate_size := Vector2(40.0, 300.0)

var _open_timer := 0.0
var _open_amount := 0.0
var _cs: CollisionShape2D
var _t := 0.0


func setup(center: Vector2, size: Vector2) -> void:
	position = center
	gate_size = size


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	z_index = 2
	_cs = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = gate_size
	_cs.shape = rect
	add_child(_cs)


func open(duration: float) -> void:
	_open_timer = maxf(_open_timer, duration)
	if _cs != null:
		_cs.set_deferred("disabled", true)
	SoundManager.play(&"gate", 1.15, -2.0)


func close() -> void:
	if _cs != null:
		_cs.set_deferred("disabled", false)
	SoundManager.play(&"gate", 0.9, -4.0)


func _player_inside() -> bool:
	var players: Array = get_tree().get_nodes_in_group("player")
	for n in players:
		if n is Player:
			var p := n as Player
			if absf(p.global_position.x - global_position.x) < gate_size.x * 0.5 + 24.0:
				if p.global_position.y > global_position.y - gate_size.y * 0.5 - 20.0 and p.global_position.y < global_position.y + gate_size.y * 0.5 + 40.0:
					return true
	return false


func _physics_process(delta: float) -> void:
	_t += delta
	if _open_timer > 0.0:
		_open_timer -= delta
		_open_amount = minf(1.0, _open_amount + delta * 3.5)
		if _open_timer <= 0.0:
			if _player_inside():
				_open_timer = 0.2
			else:
				close()
	else:
		_open_amount = maxf(0.0, _open_amount - delta * 3.5)
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _draw() -> void:
	var w := gate_size.x
	var h := gate_size.y
	# stone frame posts
	draw_rect(Rect2(-w * 0.5 - 9.0, -h * 0.5, 11.0, h), Color(0.3, 0.31, 0.46))
	draw_rect(Rect2(w * 0.5 - 2.0, -h * 0.5, 11.0, h), Color(0.3, 0.31, 0.46))
	draw_rect(Rect2(-w * 0.5 - 11.0, -h * 0.5, w + 22.0, 12.0), Color(0.38, 0.4, 0.58))
	draw_line(Vector2(-w * 0.5 - 11.0, -h * 0.5 + 12.0), Vector2(w * 0.5 + 11.0, -h * 0.5 + 12.0), Color(1.0, 0.84, 0.45, 0.6), 1.6)

	# portcullis bars (slide up when open)
	var shift := -_open_amount * (h - 26.0)
	var bars := 5
	var span := maxf(1.0, w - 8.0)
	for i in bars:
		var bx := -w * 0.5 + 4.0 + float(i) * (span / float(bars - 1))
		draw_line(Vector2(bx, -h * 0.5 + 10.0 + shift), Vector2(bx, h * 0.5 - 10.0 + shift), Color(0.52, 0.55, 0.7), 4.0, true)
		draw_line(Vector2(bx - 1.0, -h * 0.5 + 10.0 + shift), Vector2(bx - 1.0, h * 0.5 - 10.0 + shift), Color(0.85, 0.88, 0.98, 0.7), 1.2, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(bx - 5.0, h * 0.5 - 10.0 + shift), Vector2(bx + 5.0, h * 0.5 - 10.0 + shift), Vector2(bx, h * 0.5 + 2.0 + shift),
		]), Color(0.7, 0.72, 0.86))

	# horizontal bars
	for j in 3:
		var by := -h * 0.5 + 44.0 + float(j) * (h - 96.0) * 0.5 + shift
		draw_line(Vector2(-w * 0.5 + 2.0, by), Vector2(w * 0.5 - 2.0, by), Color(0.42, 0.45, 0.62), 4.0, true)

	# indicator lamp
	var lamp := Color(1.0, 0.35, 0.35) if _open_amount < 0.5 else Color(0.4, 1.0, 0.6)
	var lc := Vector2(0.0, -h * 0.5 + 26.0)
	draw_circle(lc, 9.0, Color(lamp.r, lamp.g, lamp.b, 0.22 + 0.12 * sin(_t * 5.0)))
	draw_circle(lc, 4.0, lamp)
