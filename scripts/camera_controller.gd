extends Camera2D
## Follows the player with look-ahead in the running direction,
## smooth vertical tracking, level bounds and screen shake.

var target: Player
var max_center_x := 12360.0
var look_ahead := 170.0
var _pos := Vector2(640.0, 360.0)
var _shake := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("game_camera")
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position_smoothing_enabled = false
	make_current()


func setup(player: Player, level_end_x: float) -> void:
	target = player
	max_center_x = level_end_x - 640.0
	snap()


func snap() -> void:
	if target == null:
		return
	_pos = _desired()
	global_position = _pos
	offset = Vector2.ZERO
	reset_smoothing()


func add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _desired() -> Vector2:
	var tx := target.global_position.x + float(target.dir) * look_ahead
	var ty := minf(target.global_position.y - 110.0, 360.0)
	ty = maxf(ty, -150.0)
	return Vector2(clampf(tx, 640.0, max_center_x), ty)


func _process(delta: float) -> void:
	if target == null:
		return
	var want := _desired()
	var dist := _pos.distance_to(want)
	if dist > 420.0:
		_pos = want
	else:
		var k := 1.0 - exp(-7.0 * delta)
		var ky := 1.0 - exp(-4.5 * delta)
		_pos.x = lerpf(_pos.x, want.x, k)
		_pos.y = lerpf(_pos.y, want.y, ky)
	_shake = move_toward(_shake, 0.0, 34.0 * delta)
	var shake_off := Vector2.ZERO
	if _shake > 0.05:
		shake_off = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * _shake
	global_position = _pos
	offset = shake_off
