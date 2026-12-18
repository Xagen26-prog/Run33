class_name FragileTile
extends StaticBody2D
## Crumbling stone slab. Collapses 0.4 seconds after the player touches it.
## The slab is restored when the player respawns at a checkpoint.

signal collapsed_at(pos: Vector2)

var tile_size := Vector2(60.0, 22.0)
var delay := 0.4

var _armed := false
var _timer := 0.0
var _falling := false
var _dead := false
var _vel := Vector2.ZERO
var _rot_speed := 0.0
var _fade := 1.0
var _t := 0.0
var _origin := Vector2.ZERO
var _cs: CollisionShape2D
var _area: Area2D
var _fade_timer := 0.0


func setup(pos: Vector2, size: Vector2) -> void:
	position = pos
	_origin = pos
	tile_size = size


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group("fragile")
	_cs = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = tile_size - Vector2(2.0, 0.0)
	_cs.shape = rect
	add_child(_cs)

	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	_area.monitoring = true
	var acs := CollisionShape2D.new()
	var arect := RectangleShape2D.new()
	arect.size = Vector2(tile_size.x - 6.0, 20.0)
	acs.shape = arect
	acs.position = Vector2(0.0, -tile_size.y * 0.5 - 8.0)
	_area.add_child(acs)
	_area.body_entered.connect(_on_body_entered)
	add_child(_area)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and not _armed and not _falling and not _dead:
		_armed = true
		_timer = delay
		SoundManager.play(&"gate", 0.7, -12.0)


func reset_tile() -> void:
	position = _origin
	rotation = 0.0
	modulate.a = 1.0
	visible = true
	_armed = false
	_falling = false
	_dead = false
	_fade = 1.0
	_timer = 0.0
	_fade_timer = 0.0
	_vel = Vector2.ZERO
	_rot_speed = 0.0
	if _cs != null:
		_cs.set_deferred("disabled", false)
	if _area != null:
		_area.set_deferred("monitoring", true)
	queue_redraw()


func _collapse() -> void:
	_falling = true
	collision_layer = 0
	if _cs != null:
		_cs.set_deferred("disabled", true)
	_vel = Vector2(randf_range(-25.0, 25.0), 40.0)
	_rot_speed = randf_range(-2.8, 2.8)
	SoundManager.play(&"break", randf_range(0.9, 1.1), -3.0)
	Fx.burst(get_parent(), global_position, Color(0.55, 0.56, 0.7), 14, 220.0, 1.2, 0.7, Vector2(0.0, 900.0))
	var cam := get_tree().get_first_node_in_group("game_camera")
	if cam != null and cam.has_method("add_shake"):
		cam.add_shake(7.0)
	collapsed_at.emit(global_position)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_t += delta
	if _armed and not _falling:
		_timer -= delta
		if _timer <= 0.0:
			_collapse()
	if _falling:
		_vel.y += 1900.0 * delta
		position += _vel * delta
		rotation += _rot_speed * delta
		_fade -= delta * 1.1
		modulate.a = maxf(0.0, _fade)
		_fade_timer += delta
		if _fade <= 0.0 or _fade_timer > 1.6:
			# stay in the tree (invisible, inactive) so a checkpoint respawn can restore it
			_dead = true
			visible = false
			queue_redraw()
			return
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _draw() -> void:
	if _dead:
		return
	var w := tile_size.x
	var h := tile_size.y
	var off_x := 0.0
	if _armed and not _falling:
		off_x = sin(_t * 75.0) * 2.2
	var x0 := -w * 0.5 + off_x
	var y0 := -h * 0.5
	draw_rect(Rect2(x0, y0, w, h), Color(0.24, 0.25, 0.38))
	draw_rect(Rect2(x0, y0, w, 5.0), Color(0.5, 0.52, 0.7))
	draw_line(Vector2(x0, y0 + 7.0), Vector2(x0 + w, y0 + 7.0), Color(1.0, 0.82, 0.4, 0.5), 1.5)

	# cracks
	draw_polyline(PackedVector2Array([
		Vector2(x0 + w * 0.2, y0 + 2.0), Vector2(x0 + w * 0.35, y0 + h * 0.5), Vector2(x0 + w * 0.28, y0 + h - 2.0),
	]), Color(0.05, 0.05, 0.1), 1.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(x0 + w * 0.78, y0 + 1.0), Vector2(x0 + w * 0.62, y0 + h * 0.55), Vector2(x0 + w * 0.72, y0 + h - 1.0),
	]), Color(0.05, 0.05, 0.1), 1.6, true)

	# warning rune
	var glow := 0.12
	if _armed:
		glow = 0.55 + 0.35 * sin(_t * 14.0)
	var rune_col := Color(1.0, 0.48, 0.3, clampf(glow + 0.25, 0.0, 1.0))
	draw_line(Vector2(x0 + w * 0.42, y0 + 3.0), Vector2(x0 + w * 0.5, y0 + h - 3.0), rune_col, 2.0, true)
	draw_line(Vector2(x0 + w * 0.58, y0 + 3.0), Vector2(x0 + w * 0.5, y0 + h - 3.0), rune_col, 2.0, true)
	draw_circle(Vector2(x0 + w * 0.5, y0 + h * 0.5), 6.0, Color(1.0, 0.45, 0.35, glow * 0.35))
