extends Camera2D
## Follows the player with look-ahead in the running direction,
## smooth vertical tracking, level bounds and screen shake.
##
## The player moves in _physics_process (fixed 60 Hz), while the camera
## updates in _process (every rendered frame, often 90/120 Hz on phones).
## The camera stores the wanted point at each physics tick and interpolates
## between the last two ticks, so the view moves evenly on every frame.

var target: Player
var max_center_x := 12360.0
var look_ahead := 170.0
var _pos := Vector2(640.0, 360.0)
var _shake := 0.0
var _rng := RandomNumberGenerator.new()
var _prev_want := Vector2(640.0, 360.0)
var _curr_want := Vector2(640.0, 360.0)
var _has_want := false


func _ready() -> void:
	add_to_group("game_camera")
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position_smoothing_enabled = false
	# Update before parallax layers (backdrop / foreground) read the camera.
	process_priority = -10
	# Sample the target after the player has moved in the same physics tick.
	process_physics_priority = 10
	make_current()


func setup(player: Player, level_end_x: float) -> void:
	target = player
	max_center_x = level_end_x - 640.0
	snap()


func snap() -> void:
	if target == null:
		return
	_curr_want = _desired_for(target.global_position, target.dir)
	_prev_want = _curr_want
	_has_want = true
	_pos = _curr_want
	global_position = _pos
	offset = Vector2.ZERO
	reset_smoothing()


func add_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _desired_for(p: Vector2, pdir: int) -> Vector2:
	var tx := p.x + float(pdir) * look_ahead
	var ty := minf(p.y - 110.0, 360.0)
	ty = maxf(ty, -150.0)
	return Vector2(clampf(tx, 640.0, max_center_x), ty)


func _desired() -> Vector2:
	return _desired_for(target.global_position, target.dir)


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	var want := _desired()
	if not _has_want:
		_prev_want = want
		_has_want = true
	else:
		_prev_want = _curr_want
	_curr_want = want


func _process(delta: float) -> void:
	if target == null:
		return
	var want := _desired()
	if _has_want:
		want = _prev_want.lerp(_curr_want, Engine.get_physics_interpolation_fraction())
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
