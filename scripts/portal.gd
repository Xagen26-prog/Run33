class_name Portal
extends Area2D
## Glowing magic portal on the balcony at the end of the castle.
## Node position = floor level at the portal.

const PORTAL_SHADER := preload("res://shaders/portal.gdshader")

var _t := 0.0
var _swirl: ColorRect
var _glow: ColorRect


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 2
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(84.0, 200.0)
	cs.shape = rect
	cs.position = Vector2(0.0, -110.0)
	add_child(cs)
	body_entered.connect(_on_body_entered)

	var c := Vector2(0.0, -132.0)
	_glow = Fx.make_glow(Color(0.45, 0.95, 0.9), Vector2(380.0, 420.0), 0.65, 1.6, 0.22)
	_glow.position = c + Vector2(-190.0, -200.0)
	add_child(_glow)

	_swirl = ColorRect.new()
	_swirl.size = Vector2(168.0, 212.0)
	_swirl.position = c + Vector2(-84.0, -106.0)
	_swirl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_swirl.color = Color(1, 1, 1, 1)
	var mat := ShaderMaterial.new()
	mat.shader = PORTAL_SHADER
	_swirl.material = mat
	add_child(_swirl)


func _process(delta: float) -> void:
	_t += delta
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		var p := body as Player
		if p.alive and not p.finished:
			p.win()


func _draw() -> void:
	var c := Vector2(0.0, -132.0)

	# balcony floor
	draw_rect(Rect2(-132.0, -15.0, 264.0, 15.0), Color(0.26, 0.27, 0.42))
	draw_rect(Rect2(-132.0, -15.0, 264.0, 4.0), Color(0.55, 0.58, 0.8))
	draw_line(Vector2(-132.0, -8.5), Vector2(132.0, -8.5), Color(1.0, 0.84, 0.45, 0.7), 1.6)
	# gold railing posts
	for i in 7:
		var rx := -120.0 + float(i) * 40.0
		if absf(rx) > 40.0:
			draw_line(Vector2(rx, -15.0), Vector2(rx, -34.0), Color(0.6, 0.55, 0.36), 3.0, true)
			draw_circle(Vector2(rx, -36.0), 3.5, Color(1.0, 0.86, 0.45))

	# pillars
	for side in [-1.0, 1.0]:
		var px := float(side) * 108.0
		draw_rect(Rect2(px - 11.0, c.y, 22.0, -15.0 - c.y), Color(0.3, 0.31, 0.47))
		draw_rect(Rect2(px - 15.0, c.y - 8.0, 30.0, 10.0), Color(0.42, 0.44, 0.64))
		draw_line(Vector2(px - 8.0, c.y + 12.0), Vector2(px - 8.0, -22.0), Color(0.6, 0.64, 0.86, 0.35), 3.0, true)
		for k in 4:
			var ry := c.y + 24.0 + float(k) * 40.0
			var pulse := 0.5 + 0.4 * sin(_t * 2.0 + float(k) * 1.4 + side)
			draw_circle(Vector2(px, ry), 3.2, Color(0.6, 1.0, 0.9, pulse))

	# arch
	draw_arc(c, 108.0, PI, TAU, 28, Color(0.34, 0.35, 0.52), 18.0, true)
	draw_arc(c, 118.0, PI, TAU, 28, Color(0.52, 0.54, 0.75), 3.0, true)
	draw_arc(c, 99.0, PI, TAU, 24, Color(1.0, 0.84, 0.45, 0.55), 1.6, true)

	# crown ornament on top of the arch
	var top := c + Vector2(0.0, -124.0)
	draw_circle(top, 16.0, Color(0.45, 1.0, 0.85, 0.22))
	draw_colored_polygon(PackedVector2Array([
		top + Vector2(-14.0, 6.0), top + Vector2(-11.0, -8.0), top + Vector2(-4.0, 0.0),
		top + Vector2(0.0, -12.0), top + Vector2(4.0, 0.0), top + Vector2(11.0, -8.0),
		top + Vector2(14.0, 6.0),
	]), Color(1.0, 0.84, 0.4))
	draw_circle(top + Vector2(0.0, 0.0), 3.0, Color(0.4, 1.0, 0.82))

	# orbiting magic sparks
	for i in 9:
		var a := _t * (1.1 + 0.13 * float(i)) + float(i) * 0.7
		var rad := 70.0 + 24.0 * sin(_t * 0.9 + float(i))
		var p := c + Vector2(cos(a) * rad, sin(a) * rad * 0.82)
		draw_circle(p, 2.0 + 1.4 * absf(sin(_t * 2.0 + float(i))), Color(0.75, 1.0, 0.92, 0.8))
