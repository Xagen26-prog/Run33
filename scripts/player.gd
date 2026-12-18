class_name Player
extends CharacterBody2D
## Elven princess auto-runner controller.
## One-button controls: tap = small jump, hold = high jump,
## second press in the air = elven glide, jump near a wall = wall jump.

signal stats_changed
signal won
signal died
signal respawned

enum State { ALIVE, VAULT, DEAD, WIN }

const RUN_SPEED := 330.0
const GLIDE_SPEED := 410.0
const RUN_ACCEL := 2800.0
const AIR_ACCEL := 2200.0
const JUMP_VELOCITY := -590.0
const GRAVITY := 1800.0
const HOLD_GRAVITY := 900.0
const MAX_FALL_SPEED := 1150.0
const GLIDE_FALL_SPEED := 95.0
const GLIDE_MAX_ENERGY := 2.2
const GLIDE_RECHARGE := 0.85
const WALL_SLIDE_SPEED := 140.0
const WALL_JUMP_X := 400.0
const WALL_JUMP_Y := -600.0
const WALL_JUMP_LOCK := 0.30
const COYOTE_TIME := 0.12
const JUMP_BUFFER_TIME := 0.12
const VAULT_SPEED := 400.0
const VAULT_HOP := -520.0
const VAULT_TIME := 0.55
const FOOT := 30.0
const STOMP_BOUNCE := -560.0
const STOMP_BOUNCE_HELD := -700.0
const PLAYER_LAYER := 2

var initialized := false
var alive := true
var finished := false
var state: int = State.ALIVE

var dir := 1
var coyote := 0.0
var jump_buffer := 0.0
var wall_lock := 0.0
var clinging := false
var gliding := false
var glide_energy := GLIDE_MAX_ENERGY
var hold_locked := false
var vault_timer := 0.0
var invuln := 0.0
var dead_timer := 0.0

var coins := 0
var stones := 0
var deaths := 0
var kill_y := 860.0
var respawn_pos := Vector2.ZERO

var visual: Node2D
var _dust: CPUParticles2D
var _magic: CPUParticles2D
var _light: Sprite2D

# Direct input tracking (touch, mouse, keyboard) so taps work on Android
# without depending on mouse emulation or frame timing.
var _touches: Dictionary = {}
var _mouse_held := false
var _key_held := false


func _ready() -> void:
	collision_layer = PLAYER_LAYER
	collision_mask = 1
	z_index = 5
	add_to_group("player")
	visual = get_node_or_null("Visual")
	_setup_particles()
	_setup_light()


func setup(world: Node) -> void:
	kill_y = float(world.get("KILL_Y"))
	var sp: Vector2 = world.get("spawn_pos")
	respawn_pos = sp
	global_position = sp
	initialized = true


func _setup_particles() -> void:
	_dust = CPUParticles2D.new()
	_dust.texture = Fx.dot_texture(true)
	_dust.position = Vector2(0.0, FOOT)
	_dust.amount = 20
	_dust.lifetime = 0.5
	_dust.local_coords = false
	_dust.emitting = false
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(6.0, 2.0)
	_dust.direction = Vector2(-1.0, -0.35)
	_dust.spread = 28.0
	_dust.gravity = Vector2(0.0, -30.0)
	_dust.initial_velocity_min = 30.0
	_dust.initial_velocity_max = 90.0
	_dust.damping_min = 40.0
	_dust.damping_max = 90.0
	_dust.scale_amount_min = 0.9
	_dust.scale_amount_max = 2.0
	_dust.color = Color(0.86, 0.83, 0.78, 0.55)
	var dust_ramp := Gradient.new()
	dust_ramp.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	dust_ramp.colors = PackedColorArray([Color(0.9, 0.87, 0.8, 0.5), Color(0.8, 0.78, 0.75, 0.3), Color(0.7, 0.7, 0.75, 0.0)])
	_dust.color_ramp = dust_ramp
	add_child(_dust)

	_magic = CPUParticles2D.new()
	_magic.texture = Fx.dot_texture()
	_magic.position = Vector2(0.0, -4.0)
	_magic.amount = 36
	_magic.lifetime = 0.65
	_magic.local_coords = false
	_magic.emitting = false
	_magic.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_magic.emission_sphere_radius = 16.0
	_magic.direction = Vector2(-0.6, -0.3)
	_magic.spread = 180.0
	_magic.gravity = Vector2(0.0, -25.0)
	_magic.initial_velocity_min = 8.0
	_magic.initial_velocity_max = 46.0
	_magic.scale_amount_min = 1.0
	_magic.scale_amount_max = 2.6
	_magic.color = Color(0.55, 1.0, 0.82, 0.85)
	var magic_ramp := Gradient.new()
	magic_ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	magic_ramp.colors = PackedColorArray([Color(0.8, 1.0, 0.9, 0.85), Color(0.45, 0.95, 0.78, 0.55), Color(0.4, 0.75, 1.0, 0.0)])
	_magic.color_ramp = magic_ramp
	add_child(_magic)


func _setup_light() -> void:
	# Cheap additive glow sprite instead of PointLight2D:
	# 2D lighting is too slow on phone GPUs.
	var size := 96
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dx := (float(x) + 0.5) / float(size) * 2.0 - 1.0
			var dy := (float(y) + 0.5) / float(size) * 2.0 - 1.0
			var d := clampf(1.0 - sqrt(dx * dx + dy * dy), 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, d * d * d))
	_light = Sprite2D.new()
	_light.texture = ImageTexture.create_from_image(img)
	_light.scale = Vector2(2.6, 2.6)
	_light.modulate = Color(0.72, 1.0, 0.86, 0.5)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_light.material = mat
	_light.position = Vector2(0.0, -6.0)
	add_child(_light)


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = true
			_queue_jump_press()
		else:
			_touches.erase(st.index)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		# Emulated mouse events come from touches that we already handle above.
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.pressed:
			_mouse_held = true
			_queue_jump_press()
		else:
			_mouse_held = false
	elif event.is_action_pressed("jump"):
		_key_held = true
		_queue_jump_press()
	elif event.is_action_released("jump"):
		_key_held = false


func _queue_jump_press() -> void:
	if initialized and state != State.DEAD and state != State.WIN:
		jump_buffer = JUMP_BUFFER_TIME


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_touches.clear()
		_mouse_held = false
		_key_held = false


# ---------------------------------------------------------------- main loop

func _physics_process(delta: float) -> void:
	if not initialized:
		return
	_tick_timers(delta)

	if state == State.DEAD:
		dead_timer -= delta
		velocity = Vector2.ZERO
		if dead_timer <= 0.0:
			_respawn()
		_update_visual()
		return

	if state == State.WIN:
		velocity.x = move_toward(velocity.x, 0.0, 1600.0 * delta)
		if not is_on_floor():
			velocity.y = minf(MAX_FALL_SPEED, velocity.y + GRAVITY * delta)
		else:
			velocity.y = 0.0
		move_and_slide()
		_update_visual()
		return

	var jump_held := _mouse_held or _key_held or not _touches.is_empty()
	var on_floor_now := is_on_floor()
	var wall_normal := get_wall_normal()
	var touching_wall := (not on_floor_now) and is_on_wall() and absf(wall_normal.x) > 0.5

	# Coyote time, glide energy recharge.
	if on_floor_now:
		coyote = COYOTE_TIME
		gliding = false
		wall_lock = 0.0
		glide_energy = minf(GLIDE_MAX_ENERGY, glide_energy + GLIDE_RECHARGE * delta)
	else:
		coyote = maxf(0.0, coyote - delta)
		glide_energy = minf(GLIDE_MAX_ENERGY, glide_energy + GLIDE_RECHARGE * 0.35 * delta)

	# Wall cling happens only after a wall jump lock is over.
	clinging = state == State.ALIVE and touching_wall and wall_lock <= 0.0

	# --- Jump / wall jump / glide start (buffered).
	if jump_buffer > 0.0 and state == State.ALIVE:
		if on_floor_now or coyote > 0.0:
			_do_jump()
		elif touching_wall and wall_lock <= 0.0:
			_do_wall_jump(wall_normal)
		elif not gliding and glide_energy > 0.35:
			_start_glide()

	# Glide stops when the button is released, energy ends or she lands.
	if gliding and (not jump_held or glide_energy <= 0.0 or on_floor_now):
		_stop_glide()

	# --- Horizontal motion.
	if state == State.VAULT:
		velocity.x = dir * VAULT_SPEED
	elif wall_lock > 0.0:
		pass  # keep wall-jump momentum
	elif clinging:
		velocity.x = -wall_normal.x * 25.0
	else:
		var target_x := float(dir) * (GLIDE_SPEED if gliding else RUN_SPEED)
		var accel := RUN_ACCEL if on_floor_now else AIR_ACCEL
		velocity.x = move_toward(velocity.x, target_x, accel * delta)

	# --- Vertical motion.
	if state == State.VAULT:
		velocity.y = minf(MAX_FALL_SPEED, velocity.y + GRAVITY * delta)
	elif gliding:
		glide_energy = maxf(0.0, glide_energy - delta)
		if velocity.y < GLIDE_FALL_SPEED:
			velocity.y = minf(GLIDE_FALL_SPEED, velocity.y + 1400.0 * delta)
	else:
		if velocity.y >= 0.0:
			hold_locked = false
		var g := GRAVITY
		if velocity.y < 0.0 and jump_held and not hold_locked:
			g = HOLD_GRAVITY
		velocity.y = minf(MAX_FALL_SPEED, velocity.y + g * delta)
		if clinging:
			velocity.y = minf(velocity.y, WALL_SLIDE_SPEED)

	move_and_slide()

	# --- Vault timer.
	if state == State.VAULT:
		vault_timer -= delta
		if vault_timer <= 0.0:
			state = State.ALIVE
			wall_lock = 0.0
			hold_locked = false

	# --- Auto vault over low obstacles.
	if state == State.ALIVE and is_on_floor() and is_on_wall():
		for i in get_slide_collision_count():
			var col := get_slide_collision(i).get_collider()
			if col != null and col is Node and (col as Node).is_in_group("vaultable"):
				_start_vault()
				break

	# --- Enemies: stomp from above or take a hit.
	if invuln <= 0.0 and state == State.ALIVE:
		var enemies: Array = get_tree().get_nodes_in_group("enemies")
		for e in enemies:
			if e == null or not is_instance_valid(e):
				continue
			var res: StringName = e.check_player(self)
			if res == &"stomp":
				e.defeat()
				velocity.y = STOMP_BOUNCE_HELD if jump_held else STOMP_BOUNCE
				hold_locked = false
				gliding = false
				wall_lock = 0.0
				SoundManager.play(&"stomp", randf_range(0.9, 1.12))
				Fx.burst(get_parent(), e.global_position + Vector2(0.0, -34.0), Color(0.62, 0.45, 0.95), 16, 230.0, 1.1, 0.45)
				_shake(5.0)
				break
			elif res == &"hit":
				die()
				break

	# --- Fell into a pit.
	if state != State.DEAD and global_position.y > kill_y:
		die()
		_update_visual()
		return

	_update_visual()


func _tick_timers(delta: float) -> void:
	wall_lock = maxf(0.0, wall_lock - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	invuln = maxf(0.0, invuln - delta)


# ---------------------------------------------------------------- actions

func _do_jump() -> void:
	velocity.y = JUMP_VELOCITY
	hold_locked = false
	gliding = false
	coyote = 0.0
	jump_buffer = 0.0
	SoundManager.play(&"jump", randf_range(0.95, 1.08))
	Fx.burst(get_parent(), global_position + Vector2(0.0, FOOT), Color(0.85, 0.82, 0.74), 7, 100.0, 0.75, 0.35, Vector2(0.0, 160.0))


func _do_wall_jump(n: Vector2) -> void:
	velocity.x = signf(n.x) * WALL_JUMP_X
	velocity.y = WALL_JUMP_Y
	dir = 1 if n.x > 0.0 else -1
	wall_lock = WALL_JUMP_LOCK
	jump_buffer = 0.0
	hold_locked = false
	gliding = false
	clinging = false
	SoundManager.play(&"walljump", randf_range(0.95, 1.1))
	Fx.burst(get_parent(), global_position + Vector2(0.0, -8.0), Color(0.75, 0.85, 0.95), 8, 130.0, 0.8, 0.35)


func _start_glide() -> void:
	gliding = true
	jump_buffer = 0.0
	SoundManager.play(&"glide", randf_range(0.9, 1.1))
	Fx.burst(get_parent(), global_position, Color(0.55, 1.0, 0.8), 10, 110.0, 1.0, 0.5, Vector2(0.0, -40.0))


func _stop_glide() -> void:
	gliding = false


func _start_vault() -> void:
	state = State.VAULT
	vault_timer = VAULT_TIME
	velocity.y = VAULT_HOP
	velocity.x = dir * VAULT_SPEED
	wall_lock = VAULT_TIME + 0.05
	hold_locked = true
	gliding = false
	SoundManager.play(&"vault", randf_range(0.95, 1.15))
	Fx.burst(get_parent(), global_position + Vector2(0.0, FOOT), Color(0.86, 0.82, 0.74), 8, 120.0, 0.8, 0.4)


func launch(strength: float) -> void:
	if state == State.DEAD or state == State.WIN:
		return
	state = State.ALIVE
	velocity.y = strength
	hold_locked = true
	gliding = false
	clinging = false
	wall_lock = 0.0
	if strength < 0.0:
		Fx.burst(get_parent(), global_position + Vector2(0.0, FOOT), Color(0.55, 0.9, 1.0), 12, 150.0, 1.0, 0.45, Vector2(0.0, 100.0))


func reverse_run() -> void:
	dir = -dir
	gliding = false
	SoundManager.play(&"vault", 0.7, -2.0)
	Fx.burst(get_parent(), global_position, Color(0.5, 0.9, 1.0), 12, 160.0, 1.0, 0.45, Vector2(0.0, -30.0))


func set_checkpoint(pos: Vector2) -> void:
	if finished:
		return
	respawn_pos = pos
	Fx.burst(get_parent(), pos, Color(0.55, 1.0, 0.85), 12, 120.0, 1.0, 0.6, Vector2(0.0, -60.0))


func add_coin() -> void:
	coins += 1
	stats_changed.emit()


func add_stone() -> void:
	stones += 1
	stats_changed.emit()


func die() -> void:
	if state == State.DEAD or state == State.WIN or not alive:
		return
	state = State.DEAD
	alive = false
	dead_timer = 0.55
	deaths += 1
	gliding = false
	clinging = false
	velocity = Vector2.ZERO
	SoundManager.play(&"hurt")
	Fx.burst(get_parent(), global_position, Color(1.0, 0.4, 0.45), 20, 230.0, 1.15, 0.5)
	_shake(9.0)
	died.emit()


func win() -> void:
	if finished or state == State.DEAD:
		return
	finished = true
	alive = true
	state = State.WIN
	dir = 1
	gliding = false
	clinging = false
	velocity = Vector2.ZERO
	glide_energy = GLIDE_MAX_ENERGY
	SoundManager.play(&"win")
	Fx.burst(get_parent(), global_position + Vector2(0.0, -10.0), Color(1.0, 0.9, 0.5), 26, 240.0, 1.3, 0.9, Vector2(0.0, 120.0))
	won.emit()


func _respawn() -> void:
	global_position = respawn_pos
	velocity = Vector2.ZERO
	dir = 1
	alive = true
	finished = false
	state = State.ALIVE
	gliding = false
	clinging = false
	wall_lock = 0.0
	jump_buffer = 0.0
	invuln = 0.8
	hold_locked = false
	glide_energy = GLIDE_MAX_ENERGY
	Fx.burst(get_parent(), global_position, Color(0.6, 1.0, 0.85), 14, 150.0, 1.0, 0.5, Vector2(0.0, -40.0))
	respawned.emit()


func _shake(amount: float) -> void:
	var cam := get_tree().get_first_node_in_group("game_camera")
	if cam != null and cam.has_method("add_shake"):
		cam.add_shake(amount)


# ---------------------------------------------------------------- visuals

func _update_visual() -> void:
	if visual == null:
		return
	var s: StringName = &"run"
	if state == State.DEAD:
		s = &"dead"
	elif state == State.WIN:
		s = &"win"
	elif state == State.VAULT:
		s = &"vault"
	elif gliding:
		s = &"glide"
	elif clinging:
		s = &"wall"
	elif not is_on_floor():
		s = &"jump" if velocity.y < -30.0 else &"fall"
	visual.set("facing", dir)
	visual.set("state_name", s)
	visual.set("speed", absf(velocity.x))
	visual.set("vy", velocity.y)
	visual.set("vault_progress", clampf(1.0 - vault_timer / VAULT_TIME, 0.0, 1.0))
	if _dust != null:
		_dust.emitting = alive and state == State.ALIVE and is_on_floor() and absf(velocity.x) > 100.0
		_dust.direction = Vector2(-float(dir), -0.35)
	if _magic != null:
		_magic.emitting = gliding
	if _light != null:
		var target_alpha := 0.8 if gliding else 0.5
		_light.modulate.a = lerpf(_light.modulate.a, target_alpha, 0.15)
