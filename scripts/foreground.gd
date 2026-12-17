class_name Foreground
extends CanvasLayer
## Foreground silhouettes (dark pillars and arches) that scroll faster than
## the level to add depth. Drawn on layer 6, in front of the world.

var _layer: Node2D


class ForeLayer extends Node2D:
	func _draw() -> void:
		var width := 17800.0
		var spacing := 900.0
		var count := int(width / spacing) + 1
		for i in count:
			var x := float(i) * spacing + 210.0
			# arch to the next pillar
			draw_arc(Vector2(x + spacing * 0.5, -60.0), spacing * 0.5 - 8.0, PI, TAU, 22, Color(0.015, 0.012, 0.04, 0.5), 26.0, true)
			# dark pillar silhouette
			draw_rect(Rect2(x, -300.0, 82.0, 1360.0), Color(0.015, 0.012, 0.04, 0.84))
			draw_rect(Rect2(x - 12.0, -300.0, 106.0, 34.0), Color(0.015, 0.012, 0.04, 0.86))
			draw_rect(Rect2(x - 10.0, 570.0, 102.0, 30.0), Color(0.015, 0.012, 0.04, 0.84))
			draw_line(Vector2(x + 8.0, -230.0), Vector2(x + 8.0, 545.0), Color(0.25, 0.25, 0.48, 0.22), 4.0)
		# heavy bottom shade
		draw_rect(Rect2(-200.0, 770.0, width + 800.0, 360.0), Color(0.015, 0.012, 0.04, 0.86))


func _ready() -> void:
	layer = 6
	_layer = ForeLayer.new()
	add_child(_layer)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null or _layer == null:
		return
	var c := cam.get_screen_center_position()
	_layer.position = Vector2(-(c.x - 640.0) * 1.35, -(c.y - 360.0) * 0.6)
