extends Control
## Main menu with fully procedural title art. Start with click / tap / Space / Enter.

var _t := 0.0
var _starting := false
var _stars: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	for i in 110:
		_stars.append([rng.randf(), rng.randf_range(0.0, 0.55), rng.randf_range(0.6, 2.0), rng.randf_range(0.25, 0.9)])
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _starting:
		return
	if event is InputEventScreenTouch:
		if (event as InputEventScreenTouch).pressed:
			_start_game()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_start_game()
	elif event.is_action_pressed("jump"):
		_start_game()


func _start_game() -> void:
	if _starting:
		return
	_starting = true
	SoundManager.play(&"checkpoint", 1.15, -3.0)
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _text(pos: Vector2, text: String, fsize: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER, width: float = 0.0) -> void:
	var f := ThemeDB.fallback_font
	draw_string(f, pos + Vector2(3.0, 3.0), text, align, width, fsize, Color(0.0, 0.0, 0.02, 0.8))
	draw_string(f, pos, text, align, width, fsize, color)


func _draw() -> void:
	var vs := size
	if vs.x < 10.0:
		vs = get_viewport_rect().size
	var w := vs.x
	var h := vs.y

	# --- night sky
	var top := Color(0.025, 0.025, 0.09)
	var mid := Color(0.11, 0.085, 0.25)
	var bot := Color(0.2, 0.12, 0.28)
	var bands := 20
	for i in bands:
		var f := float(i) / float(bands - 1)
		var c: Color = top.lerp(mid, f * 2.0) if f < 0.5 else mid.lerp(bot, (f - 0.5) * 2.0)
		draw_rect(Rect2(0.0, h * f, w, h / float(bands) + 1.0), c)

	# --- stars
	for s in _stars:
		var sx: float = s[0] * w
		var sy: float = s[1] * h
		var sr: float = s[2]
		var sa: float = s[3] * (0.65 + 0.35 * sin(_t * 2.0 + sx * 0.05))
		draw_circle(Vector2(sx, sy), sr, Color(0.9, 0.93, 1.0, sa))

	# --- moon
	var m := Vector2(w * 0.76, h * 0.2)
	draw_circle(m, 170.0, Color(0.75, 0.82, 1.0, 0.035))
	draw_circle(m, 118.0, Color(0.8, 0.86, 1.0, 0.05))
	draw_circle(m, 76.0, Color(0.95, 0.94, 0.86))
	draw_circle(m + Vector2(-22.0, -16.0), 15.0, Color(0.83, 0.83, 0.77, 0.5))
	draw_circle(m + Vector2(26.0, 20.0), 21.0, Color(0.83, 0.83, 0.77, 0.45))
	draw_circle(m + Vector2(-6.0, 34.0), 10.0, Color(0.83, 0.83, 0.77, 0.45))

	# --- distant mountains
	var ridge := PackedVector2Array()
	ridge.append(Vector2(0.0, h))
	ridge.append(Vector2(0.0, h * 0.74))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 12:
		var rx := float(i) / 11.0 * w
		ridge.append(Vector2(rx, h * 0.74 - rng.randf_range(20.0, 130.0)))
	ridge.append(Vector2(w, h))
	draw_colored_polygon(ridge, Color(0.06, 0.05, 0.16))

	# --- castle silhouette
	_draw_castle(Vector2(w * 0.62, h * 0.8), h)

	# --- glowing portal on the right balcony
	_draw_portal(Vector2(w * 0.86, h * 0.6))

	# --- floor
	draw_rect(Rect2(0.0, h * 0.8, w, h * 0.2), Color(0.05, 0.045, 0.13))
	draw_rect(Rect2(0.0, h * 0.8, w, 6.0), Color(0.35, 0.36, 0.58))
	draw_line(Vector2(0.0, h * 0.8 + 10.0), Vector2(w, h * 0.8 + 10.0), Color(1.0, 0.84, 0.45, 0.4), 2.0)

	# --- princess silhouette on the left
	_draw_princess(Vector2(w * 0.2, h * 0.8))

	# --- drifting light motes
	for i in 14:
		var a := _t * 0.35 + float(i) * 0.9
		var mx := fposmod(float(i) * 173.0 + _t * (14.0 + float(i % 3) * 6.0), w + 80.0) - 40.0
		var my := h * 0.35 + sin(a) * 60.0 + float(i % 5) * 44.0
		draw_circle(Vector2(mx, my), 2.0 + 1.2 * absf(sin(a * 2.0)), Color(0.65, 1.0, 0.85, 0.35))

	# --- vignette edges
	draw_rect(Rect2(0.0, 0.0, w, 70.0), Color(0.02, 0.015, 0.06, 0.55))
	draw_rect(Rect2(0.0, h - 70.0, w, 70.0), Color(0.02, 0.015, 0.06, 0.45))

	# --- titles
	_text(Vector2(0.0, 96.0), "ЭЛЬФИЙСКАЯ ПРИНЦЕССА", 24, Color(0.75, 0.95, 0.85), HORIZONTAL_ALIGNMENT_CENTER, w)
	_text(Vector2(0.0, 162.0), "ЗАБЫТЫЙ КОРОЛЕВСКИЙ ЗАМОК", 56, Color(1.0, 0.92, 0.64), HORIZONTAL_ALIGNMENT_CENTER, w)
	_text(Vector2(0.0, 200.0), "2D автораннер в стиле Mario Run — один уровень, одна кнопка", 19, Color(0.82, 0.85, 1.0, 0.85), HORIZONTAL_ALIGNMENT_CENTER, w)

	# --- start prompt (pulsing)
	var pulse := 0.65 + 0.35 * sin(_t * 3.2)
	draw_rect(Rect2(w * 0.5 - 270.0, h - 150.0, 540.0, 58.0), Color(0.05, 0.05, 0.14, 0.75))
	draw_rect(Rect2(w * 0.5 - 270.0, h - 150.0, 540.0, 58.0), Color(1.0, 0.84, 0.45, 0.5 + 0.3 * pulse), false, 2.4)
	_text(Vector2(w * 0.5 - 270.0, h - 112.0), "Нажми ПРОБЕЛ / клик / тап — начать игру", 24, Color(1.0, 0.96, 0.85, 0.75 + 0.25 * pulse), HORIZONTAL_ALIGNMENT_CENTER, 540.0)

	# --- controls hint
	_text(Vector2(0.0, h - 58.0), "Прыжок: короткий тап — низко, удержание — высоко   •   2-е нажатие в воздухе — планирование   •   у стены — прыжок от стены", 16, Color(0.78, 0.82, 1.0, 0.7), HORIZONTAL_ALIGNMENT_CENTER, w)


func _draw_castle(base: Vector2, h: float) -> void:
	var sil := Color(0.045, 0.04, 0.12)
	var sil2 := Color(0.07, 0.065, 0.18)
	# main keep
	draw_rect(Rect2(base.x - 190.0, base.y - 300.0, 380.0, 300.0), sil)
	# side towers
	for side in [-1.0, 1.0]:
		var tx := base.x + float(side) * 200.0
		draw_rect(Rect2(tx - 36.0, base.y - 390.0, 72.0, 390.0), sil)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx - 46.0, base.y - 390.0), Vector2(tx, base.y - 480.0), Vector2(tx + 46.0, base.y - 390.0),
		]), sil2)
		draw_line(Vector2(tx, base.y - 480.0), Vector2(tx, base.y - 520.0), sil2, 3.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tx, base.y - 520.0), Vector2(tx + 18.0, base.y - 508.0), Vector2(tx, base.y - 498.0),
		]), Color(0.5, 0.15, 0.25))
	# central spire
	draw_rect(Rect2(base.x - 30.0, base.y - 420.0, 60.0, 130.0), sil2)
	draw_colored_polygon(PackedVector2Array([
		Vector2(base.x - 42.0, base.y - 420.0), Vector2(base.x, base.y - 520.0), Vector2(base.x + 42.0, base.y - 420.0),
	]), sil2)
	# battlements
	for i in 9:
		draw_rect(Rect2(base.x - 190.0 + float(i) * 44.0, base.y - 318.0, 24.0, 18.0), sil)
	# lit windows
	for i in 7:
		for j in 3:
			if (i + j) % 3 == 0:
				continue
			var wx := base.x - 150.0 + float(i) * 48.0
			var wy := base.y - 260.0 + float(j) * 76.0
			var glow := 0.55 + 0.3 * sin(_t * 2.0 + float(i + j))
			draw_rect(Rect2(wx, wy, 14.0, 26.0), Color(1.0, 0.78, 0.4, glow))
			draw_circle(Vector2(wx + 7.0, wy + 8.0), 14.0, Color(1.0, 0.7, 0.3, 0.1 * glow))
			draw_colored_polygon(PackedVector2Array([
				Vector2(wx - 2.0, wy), Vector2(wx + 7.0, wy - 12.0), Vector2(wx + 16.0, wy),
			]), Color(0.045, 0.04, 0.12))
	# big open gate arch
	draw_colored_polygon(PackedVector2Array([
		Vector2(base.x - 34.0, base.y), Vector2(base.x - 34.0, base.y - 58.0),
		Vector2(base.x, base.y - 86.0), Vector2(base.x + 34.0, base.y - 58.0), Vector2(base.x + 34.0, base.y),
	]), Color(0.13, 0.14, 0.3))


func _draw_portal(c: Vector2) -> void:
	# arch
	for side in [-1.0, 1.0]:
		var px := c.x + float(side) * 82.0
		draw_rect(Rect2(px - 10.0, c.y - 60.0, 20.0, 230.0), Color(0.28, 0.29, 0.46))
	draw_circle(c, 150.0, Color(0.4, 0.95, 0.85, 0.08))
	draw_circle(c, 112.0, Color(0.45, 0.9, 1.0, 0.12))
	# swirl ellipses
	for i in 6:
		var rr := 92.0 - float(i) * 13.0
		var a0 := _t * (0.8 + float(i) * 0.25) + float(i) * 0.9
		var col := Color(0.45, 0.95, 0.88, 0.55 - float(i) * 0.05)
		if i % 2 == 1:
			col = Color(0.62, 0.55, 1.0, 0.5 - float(i) * 0.05)
		draw_arc(c, rr, a0, a0 + 2.4, 18, col, 6.0, true)
	draw_circle(c, 34.0 + 4.0 * sin(_t * 2.4), Color(1.0, 0.95, 0.78, 0.75))
	draw_circle(c, 18.0 + 3.0 * sin(_t * 3.1), Color(1.0, 1.0, 0.95, 0.95))
	# orbiting sparks
	for i in 10:
		var a := _t * (0.9 + 0.1 * float(i)) + float(i) * 0.7
		var rad := 64.0 + 22.0 * sin(_t * 1.1 + float(i))
		var p := c + Vector2(cos(a) * rad, sin(a) * rad * 1.2)
		draw_circle(p, 2.0 + 1.2 * absf(sin(_t * 2.0 + float(i))), Color(0.8, 1.0, 0.95, 0.8))


func _draw_princess(feet: Vector2) -> void:
	# stylised princess silhouette facing the portal, drawn in local scaled space
	var sc := 2.3
	draw_set_transform(feet, 0.0, Vector2(sc, sc))
	var sway := sin(_t * 2.2) * 0.08
	# aura
	draw_circle(Vector2(0.0, -26.0), 46.0, Color(0.4, 1.0, 0.8, 0.07))
	# long flowing hair
	for i in 5:
		var off := float(i) * 0.12
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var start := Vector2(-3.0, -30.0 - float(i) * 2.0)
		for k in 9:
			var s := float(k) / 8.0
			var px := start.x - (26.0 + float(i) * 5.0) * s
			var py := start.y + (10.0 + float(i) * 5.0) * s + sin(_t * 3.0 + s * 4.0 + off) * 4.0 * s
			pts.append(Vector2(px, py))
			ws.append(4.0 * (1.0 - s * 0.8))
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for k in pts.size():
			left.append(pts[k] + Vector2(0.0, -ws[k]))
			right.append(pts[k] + Vector2(0.0, ws[k]))
		var poly := PackedVector2Array()
		for p in left:
			poly.append(p)
		for k in range(right.size() - 1, -1, -1):
			poly.append(right[k])
		draw_colored_polygon(poly, Color(0.93, 0.86, 0.62) if i % 2 == 0 else Color(0.8, 0.68, 0.42))
	# flowing cloak
	draw_colored_polygon(PackedVector2Array([
		Vector2(-2.0, -16.0), Vector2(-16.0 - sway * 30.0, -6.0), Vector2(-26.0 - sway * 40.0, 18.0),
		Vector2(-10.0, 20.0), Vector2(2.0, 12.0), Vector2(1.0, -10.0),
	]), Color(0.04, 0.28, 0.22))
	draw_polyline(PackedVector2Array([
		Vector2(-2.0, -16.0), Vector2(-16.0 - sway * 30.0, -6.0), Vector2(-26.0 - sway * 40.0, 18.0),
	]), Color(0.2, 0.75, 0.55), 1.4, true)
	# legs & boots
	draw_line(Vector2(-1.0, 10.0), Vector2(-2.0, 28.0), Color(0.87, 0.69, 0.59), 4.8, true)
	draw_line(Vector2(4.0, 10.0), Vector2(5.0, 28.0), Color(0.99, 0.87, 0.77), 4.8, true)
	draw_line(Vector2(-2.0, 29.0), Vector2(2.0, 30.0), Color(0.86, 0.75, 0.5), 6.0, true)
	draw_line(Vector2(5.0, 29.0), Vector2(9.0, 30.0), Color(0.86, 0.75, 0.5), 6.0, true)
	# skirt
	draw_colored_polygon(PackedVector2Array([
		Vector2(-7.0, -4.0), Vector2(7.0, -4.0), Vector2(13.0, 6.0), Vector2(17.0 + sway * 20.0, 17.0),
		Vector2(8.0, 19.0), Vector2(0.0, 17.5), Vector2(-8.0, 19.0), Vector2(-16.0 + sway * 20.0, 17.0), Vector2(-11.0, 6.0),
	]), Color(0.07, 0.5, 0.36))
	draw_polyline(PackedVector2Array([
		Vector2(-16.0 + sway * 20.0, 17.0), Vector2(-8.0, 19.0), Vector2(0.0, 17.5),
		Vector2(8.0, 19.0), Vector2(17.0 + sway * 20.0, 17.0),
	]), Color(1.0, 0.83, 0.36), 2.0, true)
	# bodice
	draw_colored_polygon(PackedVector2Array([
		Vector2(-7.5, -15.0), Vector2(7.5, -15.0), Vector2(9.0, -11.0), Vector2(7.0, -4.0),
		Vector2(-7.0, -4.0), Vector2(-9.0, -11.0),
	]), Color(0.97, 0.94, 0.84))
	draw_line(Vector2(-7.0, -4.5), Vector2(7.0, -4.5), Color(1.0, 0.83, 0.36), 3.0, true)
	draw_circle(Vector2(3.0, -13.0), 2.2, Color(1.0, 0.83, 0.36))
	# arm reaching to the portal
	draw_line(Vector2(4.0, -13.0), Vector2(13.0, -9.0 - sway * 10.0), Color(0.97, 0.94, 0.84), 4.4, true)
	draw_line(Vector2(13.0, -9.0 - sway * 10.0), Vector2(20.0, -12.0 - sway * 16.0), Color(0.99, 0.87, 0.77), 3.4, true)
	draw_circle(Vector2(20.5, -12.5 - sway * 16.0), 2.4, Color(0.99, 0.87, 0.77))
	# head
	var hc := Vector2(2.0, -25.0)
	draw_line(Vector2(1.0, -17.0), Vector2(2.0, -21.0), Color(0.87, 0.69, 0.59), 4.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(6.5, -27.5), Vector2(15.5, -35.0), Vector2(9.0, -22.0)]), Color(0.99, 0.87, 0.77))
	draw_circle(hc, 8.2, Color(0.99, 0.87, 0.77))
	draw_circle(hc + Vector2(-1.6, -2.6), 8.6, Color(0.93, 0.82, 0.55))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6.5, -27.0), Vector2(-5.0, -32.5), Vector2(0.0, -35.0), Vector2(6.0, -34.0),
		Vector2(10.5, -30.5), Vector2(9.0, -27.5), Vector2(6.0, -30.0), Vector2(3.0, -27.0),
		Vector2(0.5, -30.5), Vector2(-3.0, -27.5),
	]), Color(1.0, 0.95, 0.78))
	draw_circle(hc + Vector2(4.6, -0.5), 1.6, Color(0.12, 0.2, 0.24))
	# diadem
	draw_colored_polygon(PackedVector2Array([
		Vector2(-3.0, -35.0), Vector2(-1.5, -41.0), Vector2(1.5, -37.5), Vector2(4.0, -44.0),
		Vector2(6.5, -37.5), Vector2(9.5, -40.5), Vector2(10.0, -34.5),
	]), Color(1.0, 0.83, 0.36))
	draw_circle(Vector2(4.0, -38.5), 2.0, Color(0.2, 0.78, 0.56))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
