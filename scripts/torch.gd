class_name Torch
extends Node2D
## Wall torch with animated flame, additive glow, PointLight2D flicker,
## ember sparks and smoke particles.

static var _light_tex: ImageTexture

var _t := 0.0
var _seed := 0.0
var _light: PointLight2D
var _glow: ColorRect


static func _get_light_tex() -> ImageTexture:
	if _light_tex != null:
		return _light_tex
	var size := 128
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var dx := (float(x) + 0.5) / float(size) * 2.0 - 1.0
			var dy := (float(y) + 0.5) / float(size) * 2.0 - 1.0
			var d := clampf(1.0 - sqrt(dx * dx + dy * dy), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, d * d * d))
	_light_tex = ImageTexture.create_from_image(img)
	return _light_tex


func _ready() -> void:
	z_index = 1
	_t = fposmod(global_position.x * 0.017, 10.0)
	_seed = fposmod(global_position.x * 0.031, TAU)

	_light = PointLight2D.new()
	_light.texture = _get_light_tex()
	_light.texture_scale = 2.1
	_light.color = Color(1.0, 0.66, 0.38)
	_light.energy = 1.15
	_light.blend_mode = Light2D.BLEND_MODE_ADD
	_light.position = Vector2(0.0, -12.0)
	add_child(_light)

	_glow = Fx.make_glow(Color(1.0, 0.55, 0.25), Vector2(170.0, 170.0), 0.5, 5.0, 0.25)
	_glow.position = Vector2(-85.0, -85.0)
	add_child(_glow)

	# rising embers
	var sparks := CPUParticles2D.new()
	sparks.texture = Fx.dot_texture()
	sparks.position = Vector2(0.0, -26.0)
	sparks.amount = 9
	sparks.lifetime = 1.1
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 4.0
	sparks.direction = Vector2(0.0, -1.0)
	sparks.spread = 24.0
	sparks.gravity = Vector2(0.0, -35.0)
	sparks.initial_velocity_min = 18.0
	sparks.initial_velocity_max = 52.0
	sparks.scale_amount_min = 0.6
	sparks.scale_amount_max = 1.6
	sparks.color = Color(1.0, 0.72, 0.3, 0.9)
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	ramp.colors = PackedColorArray([Color(1.0, 0.85, 0.45, 0.95), Color(1.0, 0.45, 0.15, 0.7), Color(0.6, 0.2, 0.1, 0.0)])
	sparks.color_ramp = ramp
	add_child(sparks)

	# thin smoke column
	var smoke := CPUParticles2D.new()
	smoke.texture = Fx.dot_texture(true)
	smoke.position = Vector2(0.0, -36.0)
	smoke.amount = 7
	smoke.lifetime = 1.8
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = 5.0
	smoke.direction = Vector2(0.0, -1.0)
	smoke.spread = 18.0
	smoke.gravity = Vector2(6.0, -24.0)
	smoke.initial_velocity_min = 14.0
	smoke.initial_velocity_max = 34.0
	smoke.scale_amount_min = 2.0
	smoke.scale_amount_max = 4.0
	smoke.color = Color(0.35, 0.34, 0.45, 0.28)
	var sramp := Gradient.new()
	sramp.offsets = PackedFloat32Array([0.0, 1.0])
	sramp.colors = PackedColorArray([Color(0.3, 0.3, 0.4, 0.3), Color(0.25, 0.25, 0.35, 0.0)])
	smoke.color_ramp = sramp
	add_child(smoke)


func _process(delta: float) -> void:
	_t += delta
	if _light != null:
		_light.energy = 1.05 + 0.16 * sin(_t * 11.0) + 0.08 * sin(_t * 23.0 + 1.3)
	queue_redraw()


func _draw() -> void:
	var flick := sin(_t * 12.0) * 2.0 + sin(_t * 19.0 + 1.2) * 1.4
	var sway := sin(_t * 9.0 + _seed) * 3.0
	var h := 30.0 + flick

	# iron bracket
	draw_rect(Rect2(-4.0, 14.0, 8.0, 20.0), Color(0.2, 0.19, 0.28))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13.0, 10.0), Vector2(13.0, 10.0), Vector2(8.0, 22.0), Vector2(-8.0, 22.0),
	]), Color(0.26, 0.24, 0.34))
	draw_line(Vector2(-13.0, 10.0), Vector2(13.0, 10.0), Color(0.6, 0.5, 0.32), 2.5, true)
	draw_line(Vector2(-5.0, 24.0), Vector2(5.0, 24.0), Color(0.14, 0.13, 0.2), 3.0, true)

	# flame layers
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, 10.0), Vector2(-11.0 + sway, -2.0), Vector2(sway * 1.5, -8.0 - h),
		Vector2(10.0 + sway, -2.0), Vector2(9.0, 10.0),
	]), Color(1.0, 0.42, 0.12, 0.9))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6.0, 10.0), Vector2(-7.0 + sway, 0.0), Vector2(sway * 1.2, -6.0 - h * 0.72),
		Vector2(7.0 + sway, 0.0), Vector2(6.0, 10.0),
	]), Color(1.0, 0.72, 0.25, 0.95))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-3.0, 10.0), Vector2(-3.5 + sway, 3.0), Vector2(sway, -4.0 - h * 0.42),
		Vector2(3.5 + sway, 3.0), Vector2(3.0, 10.0),
	]), Color(1.0, 0.96, 0.7, 0.95))
