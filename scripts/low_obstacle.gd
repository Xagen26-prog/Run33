class_name LowObstacle
extends StaticBody2D
## Low obstacle that the elven princess automatically vaults over.
## Kinds: "barrel", "step", "slime". All are in group "vaultable".

var kind: StringName = &"barrel"
var obstacle_size := Vector2(46.0, 46.0)


func setup(kind_: StringName, x: float, floor_y: float, size: Vector2) -> void:
	kind = kind_
	obstacle_size = size
	position = Vector2(x, floor_y - size.y * 0.5)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	add_to_group("vaultable")
	z_index = 1
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = obstacle_size
	cs.shape = rect
	add_child(cs)


func _draw() -> void:
	var w := obstacle_size.x
	var h := obstacle_size.y
	if kind == &"barrel":
		draw_rect(Rect2(-w * 0.5 + 2.0, -h * 0.5, w - 4.0, 10.0), Color(0.3, 0.18, 0.1))
		draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), Color(0.45, 0.27, 0.14))
		draw_rect(Rect2(-w * 0.5, -h * 0.5 + 7.0, w, 7.0), Color(0.25, 0.25, 0.36))
		draw_rect(Rect2(-w * 0.5, h * 0.5 - 15.0, w, 7.0), Color(0.25, 0.25, 0.36))
		draw_rect(Rect2(-w * 0.5, -h * 0.5 + 1.0, 7.0, h - 2.0), Color(0.55, 0.35, 0.18))
		draw_rect(Rect2(w * 0.5 - 7.0, -h * 0.5 + 1.0, 7.0, h - 2.0), Color(0.36, 0.2, 0.1))
		draw_line(Vector2(-w * 0.5 + 9.0, -h * 0.5 + 4.0), Vector2(-w * 0.5 + 9.0, h * 0.5 - 4.0), Color(1.0, 0.9, 0.7, 0.22), 2.0)
		draw_circle(Vector2(0.0, 3.0), 3.0, Color(0.95, 0.85, 0.85, 0.45))
		draw_circle(Vector2(0.0, -9.0), 3.0, Color(0.95, 0.85, 0.85, 0.45))
	elif kind == &"step":
		draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), Color(0.28, 0.3, 0.46))
		draw_rect(Rect2(-w * 0.5, -h * 0.5, w, 5.0), Color(0.55, 0.58, 0.8))
		draw_line(Vector2(-w * 0.5, -h * 0.5 + 6.0), Vector2(w * 0.5, -h * 0.5 + 6.0), Color(1.0, 0.84, 0.45, 0.6), 1.5)
		for i in 3:
			var lx := -w * 0.5 + 8.0 + float(i) * (w - 16.0) / 2.0
			draw_line(Vector2(lx, -h * 0.5 + 6.0), Vector2(lx, h * 0.5), Color(0.02, 0.02, 0.06, 0.4), 1.5)
	else:
		# small green slime
		var body := Color(0.32, 0.74, 0.54)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-w * 0.5, h * 0.5), Vector2(-w * 0.42, -h * 0.1), Vector2(-w * 0.2, -h * 0.45),
			Vector2(0.0, -h * 0.52), Vector2(w * 0.2, -h * 0.45), Vector2(w * 0.42, -h * 0.1),
			Vector2(w * 0.5, h * 0.5),
		]), body)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-w * 0.3, h * 0.42), Vector2(-w * 0.2, -h * 0.1), Vector2(0.0, -h * 0.3),
			Vector2(-w * 0.05, h * 0.1),
		]), Color(0.5, 0.9, 0.7, 0.6))
		draw_circle(Vector2(-w * 0.18, -h * 0.18), 2.2, Color(0.06, 0.1, 0.1))
		draw_circle(Vector2(w * 0.18, -h * 0.18), 2.2, Color(0.06, 0.1, 0.1))
		draw_circle(Vector2(-w * 0.23, -h * 0.28), 2.4, Color(1.0, 1.0, 1.0, 0.45))
		draw_arc(Vector2(0.0, 0.0), w * 0.18, 0.25, PI - 0.25, 8, Color(0.06, 0.2, 0.14), 1.6, true)
