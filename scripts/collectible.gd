class_name Collectible
extends Area2D
## Gold coin, Royal Stone (gem) or treasure chest with a Royal Stone.

const CRYSTAL_SHADER := preload("res://shaders/crystal.gdshader")

var kind: StringName = &"coin"
var tint: Color = Color(1.0, 0.45, 0.75, 1.0)

var _t := 0.0
var _seed := 0.0
var _base_y := 0.0
var _taken := false
var _opening := false
var _open_anim := 0.0
var _glow: ColorRect
var _gem: ColorRect


func setup(kind_: StringName, tint_: Color = Color(1.0, 0.45, 0.75, 1.0)) -> void:
	kind = kind_
	tint = tint_


func _ready() -> void:
	add_to_group("collectible")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 3
	_seed = fposmod(float(int(position.x)) * 0.137, TAU)
	_base_y = position.y
	var cs := CollisionShape2D.new()
	if kind == &"chest":
		var rect := RectangleShape2D.new()
		rect.size = Vector2(50.0, 48.0)
		cs.shape = rect
	else:
		var circ := CircleShape2D.new()
		circ.radius = 27.0
		cs.shape = circ
	add_child(cs)
	body_entered.connect(_on_body_entered)

	if kind == &"stone":
		_glow = Fx.make_glow(Color(tint.r, tint.g, tint.b, 1.0), Vector2(150.0, 150.0), 0.85, 2.4, 0.2)
		add_child(_glow)
		_gem = ColorRect.new()
		_gem.size = Vector2(46.0, 54.0)
		_gem.position = Vector2(-23.0, -27.0)
		_gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = CRYSTAL_SHADER
		mat.set_shader_parameter("tint", tint)
		_gem.material = mat
		add_child(_gem)
	elif kind == &"chest":
		_glow = Fx.make_glow(Color(1.0, 0.85, 0.45, 1.0), Vector2(150.0, 130.0), 0.35, 2.0, 0.15)
		_glow.position = Vector2(-75.0, -100.0)
		add_child(_glow)


func _process(delta: float) -> void:
	if not Fx.near_view(self, 240.0):
		return
	_t += delta
	if kind == &"coin":
		if not _taken:
			position.y = _base_y + sin(_t * 3.0 + _seed) * 5.0
	elif kind == &"stone":
		if not _taken:
			position.y = _base_y + sin(_t * 2.2 + _seed) * 5.0
	elif kind == &"chest":
		if _opening and _open_anim < 1.0:
			_open_anim = minf(1.0, _open_anim + delta / 0.4)
	queue_redraw()


func _draw() -> void:
	if kind == &"coin":
		_draw_coin()
	elif kind == &"chest":
		_draw_chest()


func _draw_coin() -> void:
	var spin := absf(cos(_t * 4.0 + _seed))
	draw_circle(Vector2.ZERO, 24.0, Color(1.0, 0.82, 0.3, 0.12))
	draw_circle(Vector2.ZERO, 19.0, Color(1.0, 0.85, 0.4, 0.1))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(maxf(0.22, spin), 1.0))
	draw_circle(Vector2.ZERO, 15.0, Color(0.86, 0.62, 0.14))
	draw_circle(Vector2.ZERO, 12.5, Color(1.0, 0.84, 0.32))
	draw_circle(Vector2(-3.5, -4.0), 5.0, Color(1.0, 0.96, 0.72, 0.8))
	var diamond := PackedVector2Array([Vector2(0.0, -6.5), Vector2(5.0, 0.0), Vector2(0.0, 6.5), Vector2(-5.0, 0.0)])
	draw_colored_polygon(diamond, Color(0.97, 0.72, 0.2))
	draw_polyline(PackedVector2Array([
		Vector2(0.0, -6.5), Vector2(5.0, 0.0), Vector2(0.0, 6.5), Vector2(-5.0, 0.0), Vector2(0.0, -6.5),
	]), Color(1.0, 0.97, 0.8), 1.2, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_chest() -> void:
	var wood := Color(0.36, 0.2, 0.11)
	var wood_dark := Color(0.22, 0.11, 0.06)
	var wood_light := Color(0.52, 0.31, 0.16)
	var gold := Color(1.0, 0.82, 0.36)
	if _open_anim > 0.02:
		draw_circle(Vector2(0.0, -8.0), 24.0 * _open_anim, Color(1.0, 0.9, 0.55, 0.35))
	# body
	draw_rect(Rect2(-25.0, -6.0, 50.0, 30.0), wood)
	draw_rect(Rect2(-25.0, 18.0, 50.0, 6.0), wood_dark)
	draw_line(Vector2(-25.0, -6.0), Vector2(25.0, -6.0), wood_light, 2.0)
	for bx in [-17.0, 13.0]:
		draw_rect(Rect2(float(bx), -6.0, 4.0, 30.0), gold)
		draw_line(Vector2(float(bx) + 1.0, -6.0), Vector2(float(bx) + 1.0, 24.0), Color(1.0, 0.96, 0.75, 0.7), 1.0)
	draw_rect(Rect2(-5.0, 2.0, 10.0, 11.0), gold)
	draw_circle(Vector2(0.0, 7.0), 2.4, Color(0.2, 0.12, 0.05))
	# lid rotates around the hinge
	draw_set_transform(Vector2(-26.0, -5.0), -_open_anim * 1.95, Vector2.ONE)
	draw_rect(Rect2(0.0, -18.0, 52.0, 18.0), wood)
	draw_rect(Rect2(0.0, -18.0, 52.0, 6.0), wood_light)
	draw_rect(Rect2(0.0, -18.0, 52.0, 3.0), wood_dark)
	for bx in [7.0, 37.0]:
		draw_rect(Rect2(float(bx), -18.0, 4.0, 18.0), gold)
	draw_line(Vector2(0.0, -9.0), Vector2(52.0, -9.0), gold, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# gem hint above the closed chest
	if not _taken:
		var bob := sin(_t * 3.0) * 3.0
		var c := Vector2(0.0, -48.0 + bob)
		draw_circle(c, 18.0, Color(1.0, 0.45, 0.75, 0.16))
		var gem := PackedVector2Array([
			c + Vector2(0.0, -10.0), c + Vector2(8.0, 0.0), c + Vector2(0.0, 10.0), c + Vector2(-8.0, 0.0),
		])
		draw_colored_polygon(gem, Color(1.0, 0.5, 0.8))
		draw_polyline(PackedVector2Array([
			c + Vector2(0.0, -10.0), c + Vector2(8.0, 0.0), c + Vector2(0.0, 10.0),
			c + Vector2(-8.0, 0.0), c + Vector2(0.0, -10.0),
		]), Color(1.0, 0.95, 1.0), 1.4, true)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not (body is Player):
		return
	var p := body as Player
	if not p.alive or p.finished:
		return
	_taken = true
	set_deferred("monitoring", false)
	var parent := get_parent()
	match kind:
		&"coin":
			SoundManager.play(&"coin", randf_range(0.94, 1.16))
			p.add_coin()
			Fx.burst(parent, global_position, Color(1.0, 0.85, 0.35), 10, 160.0, 0.9, 0.4, Vector2(0.0, 220.0))
			_animate_pickup()
		&"stone":
			SoundManager.play(&"stone")
			p.add_stone()
			Fx.burst(parent, global_position, Color(tint.r, tint.g, tint.b), 22, 250.0, 1.4, 0.75, Vector2(0.0, 120.0))
			Fx.burst(parent, global_position, Color(1.0, 0.95, 1.0), 10, 150.0, 1.0, 0.6, Vector2(0.0, 60.0))
			_animate_pickup()
		&"chest":
			_opening = true
			SoundManager.play(&"chest")
			p.add_stone()
			Fx.burst(parent, global_position + Vector2(0.0, -14.0), Color(tint.r, tint.g, tint.b), 24, 260.0, 1.4, 0.8, Vector2(0.0, 100.0))
			Fx.burst(parent, global_position + Vector2(0.0, -14.0), Color(1.0, 0.88, 0.45), 16, 180.0, 1.1, 0.7, Vector2(0.0, 60.0))
			if _glow != null:
				var mat := _glow.material as ShaderMaterial
				if mat != null:
					mat.set_shader_parameter("intensity", 0.95)
				var tw := create_tween()
				tw.tween_property(_glow, "modulate:a", 0.35, 0.8)


func _animate_pickup() -> void:
	set_process(false)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2(1.55, 1.55), 0.16)
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(queue_free)
