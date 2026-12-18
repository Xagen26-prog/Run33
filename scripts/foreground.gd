class_name Foreground
extends CanvasLayer
## Foreground silhouettes (dark pillars and arches) that scroll faster than
## the level to add depth. Drawn on layer 6, in front of the world.
## One bay is baked once into a texture and repeated across the level.

var _layer: Node2D


class ForeTile extends Node2D:
	func _draw() -> void:
		var spacing := 900.0
		var x := 210.0
		# arch to the next pillar
		draw_arc(Vector2(x + spacing * 0.5, -60.0), spacing * 0.5 - 8.0, PI, TAU, 22, Color(0.015, 0.012, 0.04, 0.5), 26.0, true)
		# dark pillar silhouette
		draw_rect(Rect2(x, -300.0, 82.0, 1360.0), Color(0.015, 0.012, 0.04, 0.84))
		draw_rect(Rect2(x - 12.0, -300.0, 106.0, 34.0), Color(0.015, 0.012, 0.04, 0.86))
		draw_rect(Rect2(x - 10.0, 570.0, 102.0, 30.0), Color(0.015, 0.012, 0.04, 0.84))
		draw_line(Vector2(x + 8.0, -230.0), Vector2(x + 8.0, 545.0), Color(0.25, 0.25, 0.48, 0.22), 4.0)


func _ready() -> void:
	layer = 6
	_make_layer.call_deferred()


func _make_layer() -> void:
	_layer = await LayerBaker.bake_tiled(
		self,
		func() -> Node2D: return ForeTile.new(),
		Rect2(198.0, -520.0, 900.0, 1640.0),
		Rect2(198.0, -520.0, 18000.0, 1640.0),
		0.65
	)
	# heavy bottom shade
	var shade := ColorRect.new()
	shade.position = Vector2(-200.0, 770.0)
	shade.size = Vector2(18400.0, 360.0)
	shade.color = Color(0.015, 0.012, 0.04, 0.86)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(shade)
	add_child(_layer)


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam == null or _layer == null:
		return
	var c := cam.get_screen_center_position()
	_layer.position = Vector2(-(c.x - 640.0) * 1.35, -(c.y - 360.0) * 0.6)
