class_name Fx
extends RefCounted
## Small helpers for particle bursts and additive glow rectangles.

static var _dot_cache: Dictionary = {}

const GLOW_SHADER := preload("res://shaders/glow.gdshader")


static func dot_texture(soft: bool = false) -> ImageTexture:
	var key := "soft" if soft else "hard"
	if _dot_cache.has(key):
		return _dot_cache[key]
	var size := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dx := (float(x) + 0.5) / float(size) * 2.0 - 1.0
			var dy := (float(y) + 0.5) / float(size) * 2.0 - 1.0
			var d := sqrt(dx * dx + dy * dy)
			var a := clampf(1.0 - d, 0.0, 1.0)
			if soft:
				a = a * a * a
			else:
				a = smoothstep(0.2, 1.0, a)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	var tex := ImageTexture.create_from_image(img)
	_dot_cache[key] = tex
	return tex


static func burst(parent: Node, pos: Vector2, color: Color, count: int = 14, speed: float = 190.0, size: float = 1.0, lifetime: float = 0.5, gravity: Vector2 = Vector2(0, 420)) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.texture = dot_texture()
	p.position = pos
	p.amount = maxi(1, count)
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = lifetime
	p.randomness = 0.35
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 5.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = gravity
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.damping_min = 30.0
	p.damping_max = 80.0
	p.angular_velocity_min = -220.0
	p.angular_velocity_max = 220.0
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.scale_amount_min = 0.8 * size
	p.scale_amount_max = 2.2 * size
	p.color = color
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	ramp.colors = PackedColorArray([color, color, Color(color.r, color.g, color.b, 0.0)])
	p.color_ramp = ramp
	p.emitting = true
	parent.add_child(p)
	var tree := parent.get_tree()
	if tree != null:
		tree.create_timer(lifetime + 0.25).timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)


static func near_view(node: Node2D, margin: float = 400.0) -> bool:
	## True when the node is close to the camera view (plus margin).
	## Off-screen animated nodes skip queue_redraw() to save CPU.
	if not node.is_inside_tree():
		return false
	var vp := node.get_viewport()
	if vp == null:
		return true
	var cam := vp.get_camera_2d()
	if cam == null:
		return true
	var c := cam.get_screen_center_position()
	return absf(node.global_position.x - c.x) <= 640.0 + margin and absf(node.global_position.y - c.y) <= 360.0 + margin


static func make_glow(color: Color, size: Vector2, intensity: float = 1.0, pulse_speed: float = 2.0, pulse_amount: float = 0.18) -> ColorRect:
	var rect := ColorRect.new()
	rect.size = size
	rect.position = -size * 0.5
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(1, 1, 1, 1)
	var mat := ShaderMaterial.new()
	mat.shader = GLOW_SHADER
	mat.set_shader_parameter("glow_color", color)
	mat.set_shader_parameter("intensity", intensity)
	mat.set_shader_parameter("pulse_speed", pulse_speed)
	mat.set_shader_parameter("pulse_amount", pulse_amount)
	rect.material = mat
	return rect
