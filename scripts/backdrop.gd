class_name Backdrop
extends CanvasLayer
## Multi-layer procedural parallax background of the Forgotten Royal Castle:
##   1) night sky, moon and distant mountains
##   2) far hall with arched stained-glass windows and banners
##   3) mid colonnade with tall windows, banners and chandeliers
## plus baked additive god rays.

var _layers: Array = []
var _rays: TextureRect
var _rays_t := 0.0


class SkyLayer extends Node2D:
	func _draw() -> void:
		var top := Color(0.03, 0.03, 0.11)
		var midc := Color(0.12, 0.09, 0.27)
		var bot := Color(0.22, 0.13, 0.3)
		var bands := 24
		for i in bands:
			var f := float(i) / float(bands - 1)
			var col: Color = top.lerp(midc, f * 2.0) if f < 0.5 else midc.lerp(bot, (f - 0.5) * 2.0)
			draw_rect(Rect2(-500.0, -420.0 + f * 1600.0, 2800.0, 1600.0 / float(bands) + 1.0), col)

		# stars
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		for i in 160:
			var p := Vector2(rng.randf_range(-240.0, 2100.0), rng.randf_range(-140.0, 520.0))
			var a := rng.randf_range(0.25, 0.95)
			var r := rng.randf_range(0.7, 2.0)
			draw_circle(p, r, Color(0.9, 0.92, 1.0, a))

		# moon with halo
		var m := Vector2(930.0, 160.0)
		draw_circle(m, 170.0, Color(0.75, 0.82, 1.0, 0.03))
		draw_circle(m, 118.0, Color(0.8, 0.86, 1.0, 0.045))
		draw_circle(m, 104.0, Color(0.86, 0.9, 1.0, 0.07))
		draw_circle(m, 68.0, Color(0.94, 0.93, 0.86))
		draw_circle(m + Vector2(-20.0, -14.0), 14.0, Color(0.82, 0.82, 0.76, 0.5))
		draw_circle(m + Vector2(24.0, 18.0), 20.0, Color(0.82, 0.82, 0.76, 0.45))
		draw_circle(m + Vector2(-8.0, 30.0), 9.0, Color(0.82, 0.82, 0.76, 0.45))

		# thin night clouds
		for i in 5:
			var cy := 190.0 + float(i) * 54.0
			var cx := 80.0 + float(i) * 280.0
			draw_line(Vector2(cx, cy), Vector2(cx + 260.0, cy), Color(0.35, 0.33, 0.52, 0.16), 10.0)

		# far mountain ridge
		var ridge1 := PackedVector2Array()
		ridge1.append(Vector2(-400.0, 800.0))
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 77
		for i in 19:
			var x := -400.0 + float(i) * 140.0
			ridge1.append(Vector2(x, 560.0 - rng2.randf_range(20.0, 130.0)))
		ridge1.append(Vector2(2400.0, 800.0))
		draw_colored_polygon(ridge1, Color(0.09, 0.08, 0.22))

		# near mountain ridge with tiny lit towers
		var ridge2 := PackedVector2Array()
		ridge2.append(Vector2(-400.0, 840.0))
		for i in 14:
			var x2 := -400.0 + float(i) * 190.0
			ridge2.append(Vector2(x2, 650.0 - rng2.randf_range(10.0, 85.0)))
		ridge2.append(Vector2(2400.0, 840.0))
		draw_colored_polygon(ridge2, Color(0.055, 0.05, 0.15))
		for i in 7:
			var tx := 160.0 + float(i) * 250.0
			var ty := 590.0 - rng2.randf_range(10.0, 40.0)
			draw_rect(Rect2(tx - 5.0, ty - 26.0, 10.0, 28.0), Color(0.04, 0.035, 0.11))
			draw_colored_polygon(PackedVector2Array([Vector2(tx - 8.0, ty - 26.0), Vector2(tx, ty - 40.0), Vector2(tx + 8.0, ty - 26.0)]), Color(0.06, 0.03, 0.13))
			draw_rect(Rect2(tx - 1.5, ty - 18.0, 3.0, 5.0), Color(1.0, 0.78, 0.4, 0.8))


class FarHallLayer extends Node2D:
	func _draw() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 90210
		# back wall
		draw_rect(Rect2(-300.0, -260.0, 4900.0, 1400.0), Color(0.075, 0.068, 0.18, 0.94))
		# subtle wall bricks
		for row in 22:
			var y := -240.0 + float(row) * 46.0
			draw_line(Vector2(-300.0, y), Vector2(4600.0, y), Color(0.02, 0.02, 0.07, 0.25), 2.0)
		draw_rect(Rect2(-300.0, -260.0, 4900.0, 70.0), Color(0.04, 0.035, 0.11))

		var count := 10
		for i in count:
			var bx := 40.0 + float(i) * 440.0
			# blind arch panel
			draw_rect(Rect2(bx, 70.0, 300.0, 580.0), Color(0.1, 0.09, 0.24, 0.9))
			draw_rect(Rect2(bx, 70.0, 300.0, 580.0), Color(0.22, 0.2, 0.44, 0.3), false, 4.0)
			draw_arc(Vector2(bx + 150.0, 150.0), 150.0, PI, TAU, 24, Color(0.22, 0.2, 0.44, 0.28), 5.0, true)
			# stained-glass window
			_draw_window(Vector2(bx + 150.0, 230.0), 176.0, 330.0, rng, 0.95 if i % 2 == 0 else 0.62)
			# sill
			draw_rect(Rect2(bx - 12.0, 560.0, 324.0, 16.0), Color(0.2, 0.19, 0.38))
			draw_line(Vector2(bx - 12.0, 560.0), Vector2(bx + 312.0, 560.0), Color(0.45, 0.42, 0.7, 0.35), 2.0)
			# hanging banner on odd panels
			if i % 2 == 1:
				_draw_banner(Vector2(bx + 390.0, 130.0), 58.0, 200.0)

		# floor shadow fade
		draw_rect(Rect2(-300.0, 700.0, 4900.0, 300.0), Color(0.02, 0.015, 0.06, 0.55))

	func _draw_window(center: Vector2, w: float, h: float, rng: RandomNumberGenerator, brightness: float) -> void:
		var hw := w * 0.5
		var top_y := center.y - h * 0.5
		var bot_y := center.y + h * 0.5
		var outline := PackedVector2Array([
			Vector2(center.x - hw - 9.0, bot_y + 9.0),
			Vector2(center.x - hw - 9.0, top_y + h * 0.28),
			Vector2(center.x, top_y - 18.0),
			Vector2(center.x + hw + 9.0, top_y + h * 0.28),
			Vector2(center.x + hw + 9.0, bot_y + 9.0),
		])
		draw_colored_polygon(outline, Color(0.025, 0.025, 0.075))
		var glass := PackedVector2Array([
			Vector2(center.x - hw, bot_y),
			Vector2(center.x - hw, top_y + h * 0.3),
			Vector2(center.x, top_y),
			Vector2(center.x + hw, top_y + h * 0.3),
			Vector2(center.x + hw, bot_y),
		])
		draw_colored_polygon(glass, Color(0.07, 0.1, 0.28).lerp(Color(0.25, 0.32, 0.62), brightness))

		# moon visible through the glass
		draw_circle(center + Vector2(0.0, -h * 0.12), w * 0.32, Color(0.75, 0.82, 1.0, 0.2 * brightness))
		draw_circle(center + Vector2(0.0, -h * 0.12), w * 0.15, Color(0.95, 0.94, 0.85, 0.7 * brightness))

		# coloured stained panes
		var palette := [
			Color(0.85, 0.25, 0.32), Color(0.95, 0.72, 0.3), Color(0.25, 0.75, 0.55),
			Color(0.35, 0.5, 0.95), Color(0.65, 0.35, 0.85),
		]
		var cols := 3
		var rows := 4
		var pane_h := h * 0.66 / float(rows)
		for r_i in rows:
			for c_i in cols:
				var px := center.x - hw + float(c_i) * (w / float(cols)) + 4.0
				var py := top_y + h * 0.32 + float(r_i) * pane_h + 4.0
				var pw := w / float(cols) - 8.0
				var ph := pane_h - 8.0
				var pcol: Color = palette[rng.randi_range(0, palette.size() - 1)]
				draw_rect(Rect2(px, py, pw, ph), Color(pcol.r, pcol.g, pcol.b, 0.4 * brightness))

		# rose window circle at the top
		var rc := center + Vector2(0.0, -h * 0.12)
		draw_circle(rc, w * 0.2, Color(0.02, 0.02, 0.06))
		draw_arc(rc, w * 0.2, 0.0, TAU, 20, Color(0.85, 0.72, 0.4, 0.55), 3.0, true)
		for k in 6:
			var a := float(k) / 6.0 * TAU
			var pcol2: Color = palette[k % palette.size()]
			draw_circle(rc + Vector2(cos(a), sin(a)) * w * 0.11, w * 0.055, Color(pcol2.r, pcol2.g, pcol2.b, 0.7 * brightness))

		# leading / mullions
		var dark := Color(0.02, 0.02, 0.06)
		draw_line(Vector2(center.x, top_y + 10.0), Vector2(center.x, bot_y), dark, 4.0)
		for c_i in range(1, cols):
			var lx := center.x - hw + float(c_i) * (w / float(cols))
			draw_line(Vector2(lx, top_y + h * 0.3), Vector2(lx, bot_y), dark, 3.0)
		for r_i in range(1, rows):
			var ly := top_y + h * 0.32 + float(r_i) * pane_h
			draw_line(Vector2(center.x - hw, ly), Vector2(center.x + hw, ly), dark, 3.0)

		# glass sheen
		draw_line(Vector2(center.x - hw + 12.0, top_y + h * 0.32), Vector2(center.x - hw + 12.0, bot_y - 12.0), Color(1.0, 1.0, 1.0, 0.08), 6.0)

		# stone frame
		var frame := outline.duplicate()
		frame.append(outline[0])
		draw_polyline(frame, Color(0.32, 0.3, 0.56, 0.8), 6.0, true)

	func _draw_banner(top: Vector2, w: float, h: float) -> void:
		var pts := PackedVector2Array([
			top + Vector2(-w * 0.5, 0.0), top + Vector2(w * 0.5, 0.0), top + Vector2(w * 0.5, h),
			top + Vector2(0.0, h - 26.0), top + Vector2(-w * 0.5, h),
		])
		draw_colored_polygon(pts, Color(0.24, 0.08, 0.2, 0.92))
		var gold := Color(1.0, 0.82, 0.42, 0.8)
		draw_line(top + Vector2(-w * 0.5 - 4.0, 0.0), top + Vector2(w * 0.5 + 4.0, 0.0), Color(1.0, 0.82, 0.42, 0.9), 5.0)
		draw_line(top + Vector2(-w * 0.5 + 6.0, 8.0), top + Vector2(-w * 0.5 + 6.0, h - 14.0), gold, 2.0)
		draw_line(top + Vector2(w * 0.5 - 6.0, 8.0), top + Vector2(w * 0.5 - 6.0, h - 14.0), gold, 2.0)
		var c := top + Vector2(0.0, h * 0.42)
		draw_circle(c, w * 0.22, gold)
		draw_circle(c, w * 0.13, Color(0.3, 0.12, 0.24))
		draw_line(c + Vector2(0.0, -w * 0.25), c + Vector2(0.0, w * 0.3), gold, 3.0)
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(0.0, -w * 0.34), c + Vector2(w * 0.14, -w * 0.16), c + Vector2(0.0, -w * 0.08), c + Vector2(-w * 0.14, -w * 0.16),
		]), Color(1.0, 0.84, 0.45, 0.9))


class MidHallLayer extends Node2D:
	func _draw() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 31337
		# soft wall shade between columns
		draw_rect(Rect2(-200.0, -300.0, 7400.0, 1400.0), Color(0.04, 0.045, 0.12, 0.55))
		var count := 14
		for i in count:
			var cx := 110.0 + float(i) * 540.0
			# tall back window in every second bay
			if i % 2 == 0 and i + 1 < count:
				_draw_tall_window(Vector2(cx + 270.0, 200.0), 168.0, 420.0, rng)
			# banner and chandelier
			if i % 3 == 0:
				_draw_chandelier(Vector2(cx + 270.0, 60.0))
			if i % 3 == 1:
				_draw_banner(Vector2(cx + 6.0, -140.0), 68.0, 240.0)
			# massive stone column
			draw_rect(Rect2(cx - 34.0, -300.0, 68.0, 1320.0), Color(0.095, 0.095, 0.21, 0.96))
			draw_rect(Rect2(cx - 34.0, -300.0, 14.0, 1320.0), Color(0.17, 0.17, 0.34, 0.95))
			draw_rect(Rect2(cx + 18.0, -300.0, 16.0, 1320.0), Color(0.05, 0.05, 0.13, 0.96))
			for k in 3:
				var fx := cx - 14.0 + float(k) * 14.0
				draw_line(Vector2(fx, -240.0), Vector2(fx, 900.0), Color(0.02, 0.02, 0.08, 0.4), 3.0)
			# capital and mid band
			draw_rect(Rect2(cx - 50.0, -310.0, 100.0, 28.0), Color(0.21, 0.21, 0.42, 0.95))
			draw_rect(Rect2(cx - 50.0, -310.0, 100.0, 8.0), Color(0.34, 0.34, 0.6, 0.9))
			draw_rect(Rect2(cx - 44.0, 470.0, 88.0, 24.0), Color(0.17, 0.17, 0.35, 0.95))
			draw_line(Vector2(cx - 50.0, -282.0), Vector2(cx + 50.0, -282.0), Color(1.0, 0.82, 0.42, 0.45), 2.0)
			draw_line(Vector2(cx - 44.0, 494.0), Vector2(cx + 44.0, 494.0), Color(1.0, 0.82, 0.42, 0.3), 2.0)

		# ground haze
		draw_rect(Rect2(-200.0, 690.0, 7400.0, 320.0), Color(0.02, 0.015, 0.06, 0.5))

	func _draw_tall_window(center: Vector2, w: float, h: float, rng: RandomNumberGenerator) -> void:
		var hw := w * 0.5
		var top_y := center.y - h * 0.5
		var bot_y := center.y + h * 0.5
		var outline := PackedVector2Array([
			Vector2(center.x - hw - 10.0, bot_y + 10.0),
			Vector2(center.x - hw - 10.0, top_y + h * 0.26),
			Vector2(center.x, top_y - 22.0),
			Vector2(center.x + hw + 10.0, top_y + h * 0.26),
			Vector2(center.x + hw + 10.0, bot_y + 10.0),
		])
		draw_colored_polygon(outline, Color(0.03, 0.03, 0.09))
		var glass := PackedVector2Array([
			Vector2(center.x - hw, bot_y),
			Vector2(center.x - hw, top_y + h * 0.28),
			Vector2(center.x, top_y),
			Vector2(center.x + hw, top_y + h * 0.28),
			Vector2(center.x + hw, bot_y),
		])
		draw_colored_polygon(glass, Color(0.1, 0.14, 0.38))
		draw_circle(center + Vector2(0.0, -h * 0.18), w * 0.36, Color(0.5, 0.7, 1.0, 0.16))
		var palette := [
			Color(0.85, 0.25, 0.32), Color(0.95, 0.72, 0.3), Color(0.25, 0.75, 0.55),
			Color(0.35, 0.5, 0.95), Color(0.65, 0.35, 0.85), Color(0.92, 0.55, 0.75),
		]
		var cols := 2
		var rows := 5
		var pane_h := h * 0.64 / float(rows)
		for r_i in rows:
			for c_i in cols:
				var px := center.x - hw + float(c_i) * (w / float(cols)) + 5.0
				var py := top_y + h * 0.34 + float(r_i) * pane_h + 5.0
				var pcol: Color = palette[rng.randi_range(0, palette.size() - 1)]
				draw_rect(Rect2(px, py, w / float(cols) - 10.0, pane_h - 10.0), Color(pcol.r, pcol.g, pcol.b, 0.5))
		# rose at the top
		var rc := center + Vector2(0.0, -h * 0.18)
		draw_circle(rc, w * 0.22, Color(0.03, 0.03, 0.09))
		draw_arc(rc, w * 0.22, 0.0, TAU, 22, Color(0.95, 0.82, 0.45, 0.7), 3.0, true)
		for k in 6:
			var a := float(k) / 6.0 * TAU
			var pcol2: Color = palette[(k + 2) % palette.size()]
			draw_circle(rc + Vector2(cos(a), sin(a)) * w * 0.12, w * 0.06, Color(pcol2.r, pcol2.g, pcol2.b, 0.85))
		draw_circle(rc, w * 0.06, Color(1.0, 0.9, 0.6, 0.85))
		# mullions
		var dark := Color(0.02, 0.02, 0.06)
		draw_line(Vector2(center.x, top_y + 10.0), Vector2(center.x, bot_y), dark, 4.0)
		for r_i in range(1, rows):
			var ly := top_y + h * 0.34 + float(r_i) * pane_h
			draw_line(Vector2(center.x - hw, ly), Vector2(center.x + hw, ly), dark, 3.0)
		# frame
		var frame := outline.duplicate()
		frame.append(outline[0])
		draw_polyline(frame, Color(0.3, 0.29, 0.55, 0.85), 6.0, true)

	func _draw_banner(top: Vector2, w: float, h: float) -> void:
		var pts := PackedVector2Array([
			top + Vector2(-w * 0.5, 0.0), top + Vector2(w * 0.5, 0.0), top + Vector2(w * 0.5, h),
			top + Vector2(0.0, h - 30.0), top + Vector2(-w * 0.5, h),
		])
		draw_colored_polygon(pts, Color(0.12, 0.25, 0.22, 0.95))
		var gold := Color(1.0, 0.82, 0.42, 0.8)
		draw_line(top + Vector2(-w * 0.5 - 4.0, 0.0), top + Vector2(w * 0.5 + 4.0, 0.0), Color(1.0, 0.82, 0.42, 0.9), 5.0)
		draw_line(top + Vector2(-w * 0.5 + 7.0, 8.0), top + Vector2(-w * 0.5 + 7.0, h - 16.0), gold, 2.0)
		draw_line(top + Vector2(w * 0.5 - 7.0, 8.0), top + Vector2(w * 0.5 - 7.0, h - 16.0), gold, 2.0)
		var c := top + Vector2(0.0, h * 0.44)
		# golden elven leaf emblem
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(0.0, -w * 0.36), c + Vector2(w * 0.24, 0.0), c + Vector2(0.0, w * 0.34), c + Vector2(-w * 0.24, 0.0),
		]), gold)
		draw_line(c + Vector2(0.0, -w * 0.28), c + Vector2(0.0, w * 0.3), Color(0.12, 0.25, 0.22), 2.4)
		draw_circle(c, w * 0.08, Color(0.3, 0.85, 0.65))

	func _draw_chandelier(center: Vector2) -> void:
		var bob := sin(center.x * 0.01) * 4.0
		var ring_c := center + Vector2(0.0, bob)
		draw_line(Vector2(center.x, -400.0), ring_c, Color(0.32, 0.3, 0.42), 3.0)
		draw_set_transform(ring_c, 0.0, Vector2(1.0, 0.32))
		draw_arc(Vector2.ZERO, 76.0, 0.0, TAU, 32, Color(0.5, 0.42, 0.26), 7.0, true)
		draw_arc(Vector2.ZERO, 62.0, 0.0, TAU, 28, Color(0.85, 0.7, 0.35, 0.7), 3.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for k in 6:
			var a := float(k) / 6.0 * TAU
			var p := ring_c + Vector2(cos(a) * 76.0, sin(a) * 24.0)
			draw_rect(Rect2(p.x - 3.0, p.y - 17.0, 6.0, 17.0), Color(0.9, 0.86, 0.74))
			draw_circle(p + Vector2(0.0, -23.0), 8.0, Color(1.0, 0.75, 0.35, 0.2))
			draw_circle(p + Vector2(0.0, -23.0), 3.4, Color(1.0, 0.88, 0.55))
		for k in 3:
			var hx := -42.0 + float(k) * 42.0
			var p2 := ring_c + Vector2(hx, 30.0)
			draw_line(ring_c + Vector2(hx, 8.0), p2, Color(0.55, 0.52, 0.66), 1.6)
			draw_colored_polygon(PackedVector2Array([
				p2, p2 + Vector2(5.0, 6.0), p2 + Vector2(0.0, 17.0), p2 + Vector2(-5.0, 6.0),
			]), Color(0.55, 0.75, 0.95, 0.75))


func _ready() -> void:
	layer = -8
	_build_rays()
	_install_layers.call_deferred()


func _install_layers() -> void:
	# Each static layer is drawn once into textures, then shown as textured
	# quads. This removes thousands of draw commands per frame.
	var sky := await LayerBaker.bake(self, func() -> Node2D: return SkyLayer.new(), Rect2(-500.0, -420.0, 2800.0, 1600.0), 0.5)
	add_child(sky)
	_layers.append([sky, 0.04, 0.05])
	var far := await LayerBaker.bake(self, func() -> Node2D: return FarHallLayer.new(), Rect2(-300.0, -260.0, 4900.0, 1280.0), 0.5)
	add_child(far)
	_layers.append([far, 0.22, 0.16])
	var mid := await LayerBaker.bake(self, func() -> Node2D: return MidHallLayer.new(), Rect2(-200.0, -320.0, 7400.0, 1340.0), 0.65)
	add_child(mid)
	_layers.append([mid, 0.48, 0.34])


func _ray_noise(x: float, y: float) -> float:
	# Cheap smooth pseudo-noise, replaces the per-pixel shader noise.
	return 0.5 + 0.25 * (sin(x * 12.7 + y * 5.3) + sin(x * 4.1 - y * 9.7))


func _build_rays() -> void:
	# God rays are computed once into a small texture instead of running a
	# heavy per-pixel shader every frame.
	var w := 160
	var h := 90
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var ray := Color(1.0, 0.88, 0.62)
	var cool := Color(0.55, 0.75, 1.0)
	var intensity := 0.55
	var widths := [0.042, 0.058, 0.036, 0.052, 0.04]
	var centers := [0.12, 0.32, 0.52, 0.72, 0.92]
	for y in h:
		var v := (float(y) + 0.5) / float(h)
		var fade: float = smoothstep(0.0, 0.18, v) * (1.0 - smoothstep(0.35, 1.15, v))
		for x in w:
			var u := (float(x) + 0.5) / float(w)
			var sx: float = u - v * 0.55 + 1.0
			var fx: float = sx - floorf(sx)
			var band: float = 0.0
			for i in 5:
				var bw: float = widths[i]
				var c: float = centers[i]
				var d: float = absf(fx - c)
				d = minf(d, absf(fx - c - 1.0))
				d = minf(d, absf(fx - c + 1.0))
				band += smoothstep(bw, 0.0, d)
			band = clampf(band, 0.0, 1.0)
			var dust: float = 0.75 + 0.25 * _ray_noise(u * 9.0, v * 6.0)
			var flicker: float = 0.9 + 0.1 * sin(1.3 + u * 14.0)
			var a: float = clampf(band * fade * dust * flicker * intensity, 0.0, 1.0)
			var col: Color = ray.lerp(cool, smoothstep(0.25, 0.95, u))
			img.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	var rays := TextureRect.new()
	rays.texture = ImageTexture.create_from_image(img)
	rays.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rays.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rays.stretch_mode = TextureRect.STRETCH_SCALE
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rays.material = mat
	add_child(rays)
	rays.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rays = rays


func _process(delta: float) -> void:
	_rays_t += delta
	if _rays != null:
		_rays.modulate.a = 0.86 + 0.14 * sin(_rays_t * 0.9)
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return
	var c := cam.get_screen_center_position()
	for item in _layers:
		var node: Node2D = item[0]
		var fx: float = item[1]
		var fy: float = item[2]
		node.position = Vector2(-(c.x - 640.0) * fx, -(c.y - 360.0) * fy)
