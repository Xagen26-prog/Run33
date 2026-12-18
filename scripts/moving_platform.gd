class_name MovingPlatform
extends AnimatableBody2D
## Floating rune platform that moves up and down.

var platform_size := Vector2(200.0, 26.0)
var origin := Vector2.ZERO
var amplitude := 55.0
var speed := 1.5
var phase := 0.0

var _t := 0.0


func setup(pos: Vector2, size: Vector2, amp: float, spd: float, ph: float = 0.0) -> void:
	position = pos
	origin = pos
	platform_size = size
	amplitude = amp
	speed = spd
	phase = ph


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	add_to_group("floating_platform")
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = platform_size
	cs.shape = rect
	add_child(cs)
	var glow := Fx.make_glow(Color(0.45, 0.85, 1.0), Vector2(platform_size.x * 1.5, platform_size.y * 4.0), 0.32, 1.8, 0.2)
	add_child(glow)


func _physics_process(delta: float) -> void:
	_t += delta
	global_position = origin + Vector2(0.0, sin(_t * speed + phase) * amplitude)
	if Fx.near_view(self, 300.0):
		queue_redraw()


func _draw() -> void:
	var w := platform_size.x
	var h := platform_size.y
	draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), Color(0.19, 0.2, 0.34))
	draw_rect(Rect2(-w * 0.5, -h * 0.5, w, 6.0), Color(0.48, 0.52, 0.72))
	draw_line(Vector2(-w * 0.5, -h * 0.5 + 8.0), Vector2(w * 0.5, -h * 0.5 + 8.0), Color(0.45, 0.85, 1.0, 0.6), 1.6, true)
	draw_rect(Rect2(-w * 0.5, h * 0.5 - 5.0, w, 5.0), Color(0.1, 0.1, 0.2))

	var n := maxi(1, int(w / 36.0))
	for i in n:
		var cx := -w * 0.5 + 18.0 + float(i) * 36.0
		var pulse := 0.5 + 0.4 * sin(_t * 3.0 + float(i) * 1.3)
		draw_circle(Vector2(cx, 0.0), 6.0, Color(0.45, 0.9, 1.0, 0.22 * pulse))
		draw_polyline(PackedVector2Array([
			Vector2(cx - 4.0, 4.0), Vector2(cx, -5.0), Vector2(cx + 4.0, 4.0),
		]), Color(0.6, 0.95, 1.0, 0.45 + 0.4 * pulse), 1.6, true)

	draw_circle(Vector2(-w * 0.5 + 7.0, -h * 0.5 + 13.0), 3.2, Color(1.0, 0.85, 0.45))
	draw_circle(Vector2(w * 0.5 - 7.0, -h * 0.5 + 13.0), 3.2, Color(1.0, 0.85, 0.45))
