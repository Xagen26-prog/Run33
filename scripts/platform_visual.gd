class_name PlatformVisual
extends Node2D
## Procedural stone / castle brickwork for floors, towers, walls and platforms.

var block_size := Vector2(200.0, 60.0)
var style: StringName = &"stone"


func setup(size: Vector2, style_: StringName = &"stone") -> void:
	block_size = size
	style = style_


func _ready() -> void:
	queue_redraw()


func _hash(x: float, y: float) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233) * 43758.5453, 1.0)


func _draw() -> void:
	var w := block_size.x
	var h := block_size.y
	var x0 := -w * 0.5
	var top := -h * 0.5

	# base body: vertical gradient in bands
	var bands := 6
	for i in bands:
		var f := float(i) / float(bands)
		var col := Color(0.2, 0.22, 0.36).lerp(Color(0.06, 0.07, 0.15), f)
		if style == &"platform":
			col = Color(0.24, 0.25, 0.4).lerp(Color(0.08, 0.09, 0.19), f)
		draw_rect(Rect2(x0, top + h * f, w, h / float(bands) + 1.0), col)

	# top highlight
	var top_col := Color(0.52, 0.56, 0.78) if style != &"platform" else Color(0.6, 0.64, 0.86)
	draw_rect(Rect2(x0, top, w, 5.0), top_col)
	draw_line(Vector2(x0, top + 8.0), Vector2(x0 + w, top + 8.0), Color(1.0, 0.84, 0.45, 0.75), 1.6)

	# bricks
	var rows := maxi(1, int(h / 26.0))
	var bh := h / float(rows)
	for r in rows:
		var y := top + float(r) * bh
		if r > 0:
			draw_line(Vector2(x0, y), Vector2(x0 + w, y), Color(0.02, 0.02, 0.06, 0.45), 1.5)
		var cols := maxi(1, int(w / 58.0))
		var bw := w / float(cols)
		var offset := 0.0 if r % 2 == 0 else bw * 0.5
		var bx := x0 + offset
		while bx < x0 + w - 4.0:
			draw_line(Vector2(bx, y), Vector2(bx, y + bh), Color(0.02, 0.02, 0.06, 0.4), 1.5)
			var hsh := _hash(floor(bx * 0.37), float(r))
			if hsh > 0.72:
				var rw := minf(bw - 4.0, x0 + w - bx - 2.0)
				if rw > 4.0:
					draw_rect(Rect2(bx + 2.0, y + 2.0, rw, bh - 4.0), Color(0.55, 0.58, 0.8, 0.08))
			bx += bw

	# moss on the top edge
	var moss_count := maxi(1, int(w / 120.0))
	for i in moss_count:
		var mx := x0 + _hash(float(i), 5.0) * maxf(1.0, w - 30.0)
		draw_circle(Vector2(mx, top + 4.0), 5.0, Color(0.16, 0.45, 0.3, 0.3))
		draw_circle(Vector2(mx + 9.0, top + 3.0), 3.0, Color(0.2, 0.55, 0.35, 0.25))

	# shadow / outline
	draw_rect(Rect2(x0, -h * 0.5 + h - 5.0, w, 5.0), Color(0.02, 0.02, 0.06, 0.6))
	draw_line(Vector2(x0, top), Vector2(x0, -h * 0.5 + h), Color(0.02, 0.02, 0.06, 0.5), 2.0)
	draw_line(Vector2(x0 + w, top), Vector2(x0 + w, -h * 0.5 + h), Color(0.02, 0.02, 0.06, 0.5), 2.0)

	if style == &"platform":
		for sx in [x0 + 2.0, x0 + w - 14.0]:
			draw_rect(Rect2(float(sx), top + 10.0, 12.0, 4.0), Color(1.0, 0.84, 0.45, 0.85))
		var cy := top + minf(h * 0.45, 26.0)
		var c := Vector2(0.0, cy)
		draw_circle(c, 10.0, Color(0.3, 0.9, 0.65, 0.18))
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(0.0, -8.0), c + Vector2(6.0, 0.0), c + Vector2(0.0, 8.0), c + Vector2(-6.0, 0.0),
		]), Color(0.25, 0.8, 0.58))
		draw_line(c + Vector2(0.0, -8.0), c + Vector2(6.0, 0.0), Color(0.85, 1.0, 0.9, 0.8), 1.2, true)
	elif style == &"tower":
		var ridges := int(w / 30.0)
		for i in ridges:
			var rx := x0 + float(i) * 30.0
			draw_line(Vector2(rx, top + 8.0), Vector2(rx, -h * 0.5 + h), Color(0.6, 0.62, 0.85, 0.07), 6.0)
