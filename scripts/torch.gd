class_name Torch
extends Node2D
## Wall torch with animated flame, additive glow,
## ember sparks and smoke particles.
## No PointLight2D: 2D lighting is too slow on phone GPUs.

var _t := 0.0
var _seed := 0.0
var _glow: ColorRect


func _ready() -> void:
	z_index = 1
	_t = fposmod(global_position.x * 0.017, 10.0)
	_seed = fposmod(global_position.x * 0.031, TAU)

	_glow = Fx.make_glow(Color(1.0, 0.55, 0.25), Vector2(220.0, 220.0), 0.55, 5.0, 0.25)
	_glow.position = Vector2(-110.0, -110.0)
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
	if Fx.near_view(self, 200.0):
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
