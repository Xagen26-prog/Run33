extends Control
## Game HUD: coin counter, timer, Royal Stones, progress bar, hints and
## the victory panel with 1-3 stars. Drawn procedurally.

signal restart_requested
signal menu_requested

const STONE_TINTS := [
	Color(1.0, 0.42, 0.72),
	Color(0.3, 0.95, 0.62),
	Color(1.0, 0.56, 0.86),
]

const HINTS: Array = [
	[80.0, 700.0, "Пробел / клик / тап — прыжок. Удерживай — высокий прыжок, короткий тап — маленький."],
	[700.0, 1000.0, "Бочка, ступенька и слизень: перекат сработает сам, скорость не потеряешь."],
	[1300.0, 1560.0, "Широкая пропасть! В воздухе нажми прыжок ещё раз и удерживай — эльфийское планирование."],
	[2960.0, 3340.0, "Хрупкие плиты: рушатся через 0.4 сек после касания — не задерживайся!"],
	[3380.0, 3760.0, "Узкий колодец: прыгай от стен! Отскок от стены бросает к противоположной."],
	[3860.0, 4360.0, "Наверху спрятан первый Королевский Камень."],
	[4620.0, 4900.0, "Магическая руна подбрасывает вверх — попади на верхнюю платформу."],
	[4960.0, 5700.0, "Плита с двумя стрелками разворачивает бег. Спрыгни влево на скрытый уступ с сундуком!"],
	[5700.0, 6160.0, "Нажимная плита открывает решётку на несколько секунд."],
	[6900.0, 7500.0, "Вторая руна ведёт к верхнему маршруту с Королевским Камнем."],
	[7520.0, 8800.0, "Маятник-лезвие и Тёмный рыцарь: прыгай на шлем сверху, чтобы отскочить."],
	[8940.0, 9240.0, "Летающие платформы движутся вверх-вниз. Выбирай момент для прыжка!"],
	[11040.0, 11200.0, "Последний рывок: разбег, прыжок и планирование к светящемуся порталу!"],
	[12000.0, 12500.0, "Портал ждёт на балконе!"],
]

const STAR_RADIUS := 26.0

var player: Player
var world: LevelBuilder
var post_fx: CanvasLayer

var elapsed := 0.0
var victory := false
var _pressed_restart := false
var _pressed_menu := false
var _action_sent := false
var _mouse := Vector2(-1000.0, -1000.0)
var _restart_rect := Rect2(430.0, 505.0, 200.0, 56.0)
var _menu_rect := Rect2(650.0, 505.0, 200.0, 56.0)
var _victory_t := 0.0
var _hint_alpha := 0.0
var _hint_text := ""
var _last_key := ""


func setup(player_: Player, world_: LevelBuilder, post_fx_: CanvasLayer) -> void:
	player = player_
	world = world_
	post_fx = post_fx_
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.stats_changed.connect(queue_redraw)
	player.won.connect(_on_won)
	player.died.connect(_on_died)
	player.respawned.connect(_on_respawned)


func _process(delta: float) -> void:
	if player == null or world == null:
		return
	if not victory and not player.finished:
		elapsed += delta
	else:
		_victory_t += delta

	# hint for the current section
	var target_text := ""
	var target_alpha := 0.0
	for h in HINTS:
		var x0: float = h[0]
		var x1: float = h[1]
		if player.global_position.x >= x0 and player.global_position.x <= x1 and not player.finished:
			target_text = h[2]
			target_alpha = 1.0
			break
	if target_text != "":
		_hint_text = target_text
	_hint_alpha = move_toward(_hint_alpha, target_alpha, delta * 3.0)
	_pressed_restart = false
	_pressed_menu = false

	_mouse = get_global_mouse_position()
	# Redraw only when something visible changed (timer tenths, progress
	# step, hint fade, victory animation, hover). Saves CPU on phones.
	var hover := 0
	if victory:
		hover = (1 if _restart_rect.has_point(_mouse) else 0) + (2 if _menu_rect.has_point(_mouse) else 0)
	var key := "%d|%d|%d|%d|%d|%d|%s|%d|%d|%s" % [
		int(elapsed * 10.0), player.coins, player.stones, player.deaths,
		int(player.global_position.x / 16.0), int(_hint_alpha * 32.0),
		_hint_text, int(_victory_t * 30.0), hover, str(victory)
	]
	if key != _last_key:
		_last_key = key
		queue_redraw()


func _fmt_time(t: float) -> String:
	var total_tenths := int(t * 10.0)
	var minutes := total_tenths / 600
	var seconds := (total_tenths / 10) % 60
	var tenths := total_tenths % 10
	return "%d:%02d.%d" % [minutes, seconds, tenths]


func _font() -> Font:
	return ThemeDB.fallback_font


func _text(pos: Vector2, text: String, size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var f := _font()
	draw_string(f, pos + Vector2(2.0, 2.0), text, align, width, size, Color(0.0, 0.0, 0.02, 0.75))
	draw_string(f, pos, text, align, width, size, color)


func _draw() -> void:
	if player == null or world == null:
		return
	var vs := size

	# ---------------------------------------------------------- top bar
	var pad_x := 26.0
	var top_y := 18.0
	# coins panel
	var coins_panel := Rect2(pad_x, top_y, 196.0, 44.0)
	draw_rect(coins_panel, Color(0.04, 0.035, 0.1, 0.72))
	draw_rect(coins_panel, Color(1.0, 0.84, 0.45, 0.5), false, 2.0)
	var cp := Vector2(pad_x + 24.0, top_y + 22.0)
	draw_circle(cp, 13.0, Color(1.0, 0.78, 0.25))
	draw_circle(cp, 9.0, Color(1.0, 0.9, 0.45))
	draw_colored_polygon(PackedVector2Array([
		cp + Vector2(0.0, -5.0), cp + Vector2(3.8, 0.0), cp + Vector2(0.0, 5.0), cp + Vector2(-3.8, 0.0),
	]), Color(0.9, 0.65, 0.18))
	var coin_text := "%d / %d" % [player.coins, world.total_coins]
	_text(Vector2(pad_x + 46.0, top_y + 30.0), coin_text, 22, Color(1.0, 0.95, 0.82))

	# timer panel
	var time_panel := Rect2(pad_x + 206.0, top_y, 148.0, 44.0)
	draw_rect(time_panel, Color(0.04, 0.035, 0.1, 0.72))
	draw_rect(time_panel, Color(0.45, 0.9, 1.0, 0.45), false, 2.0)
	_text(Vector2(time_panel.position.x, top_y + 30.0), _fmt_time(elapsed), 22, Color(0.85, 0.95, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 148.0)

	# royal stones panel (right of the progress bar)
	var stones_x := 1010.0
	var stones_panel := Rect2(stones_x, top_y, 244.0, 44.0)
	draw_rect(stones_panel, Color(0.04, 0.035, 0.1, 0.72))
	draw_rect(stones_panel, Color(1.0, 0.5, 0.78, 0.5), false, 2.0)
	_text(Vector2(stones_x + 12.0, top_y + 29.0), "Камни", 17, Color(0.95, 0.85, 0.95))
	for i in 3:
		var c := Vector2(stones_x + 108.0 + float(i) * 42.0, top_y + 22.0)
		var filled := i < player.stones
		var tint: Color = STONE_TINTS[i]
		if filled:
			draw_circle(c, 16.0, Color(tint.r, tint.g, tint.b, 0.25))
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0.0, -15.0), c + Vector2(11.0, 0.0), c + Vector2(0.0, 15.0), c + Vector2(-11.0, 0.0),
			]), tint)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(0.0, -15.0), c + Vector2(11.0, 0.0), c + Vector2(0.0, 0.0),
			]), Color(1.0, 1.0, 1.0, 0.45))
		else:
			draw_polyline(PackedVector2Array([
				c + Vector2(0.0, -15.0), c + Vector2(11.0, 0.0), c + Vector2(0.0, 15.0),
				c + Vector2(-11.0, 0.0), c + Vector2(0.0, -15.0),
			]), Color(tint.r, tint.g, tint.b, 0.45), 2.2, true)

	# progress bar
	var bar_x := 452.0
	var bar_y := 28.0
	var bar_w := 470.0
	var bar_h := 14.0
	_text(Vector2(bar_x, 20.0), "Забытый Королевский Замок", 15, Color(0.85, 0.85, 1.0, 0.85))
	draw_rect(Rect2(bar_x - 4.0, bar_y - 4.0, bar_w + 8.0, bar_h + 8.0), Color(0.03, 0.03, 0.08, 0.75))
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(0.12, 0.13, 0.25))
	var prog := clampf(player.global_position.x / world.LEVEL_END_X, 0.0, 1.0)
	draw_rect(Rect2(bar_x, bar_y, bar_w * prog, bar_h), Color(0.25, 0.72, 0.56))
	draw_rect(Rect2(bar_x, bar_y, bar_w * prog, 4.0), Color(0.6, 0.95, 0.8, 0.7))
	# stone markers on the bar (only the collected ones glow)
	for i in 3:
		var st: Vector2 = player.global_position
		if world.royal_stones.size() > i:
			st = world.royal_stones[i]
		var mx := bar_x + clampf(st.x / world.LEVEL_END_X, 0.0, 1.0) * bar_w
		draw_circle(Vector2(mx, bar_y + bar_h * 0.5), 5.0, Color(0.06, 0.05, 0.14))
		draw_circle(Vector2(mx, bar_y + bar_h * 0.5), 3.2, Color(STONE_TINTS[i].r, STONE_TINTS[i].g, STONE_TINTS[i].b, 0.9 if i < player.stones else 0.45))
	# player marker with a tiny crown
	var px := bar_x + prog * bar_w
	var my := bar_y + bar_h * 0.5
	draw_circle(Vector2(px, my), 9.0, Color(1.0, 0.95, 0.8))
	draw_circle(Vector2(px, my), 5.5, Color(0.25, 0.72, 0.56))
	draw_colored_polygon(PackedVector2Array([
		Vector2(px - 7.0, my - 10.0), Vector2(px - 5.0, my - 17.0), Vector2(px - 1.5, my - 12.0),
		Vector2(px, my - 19.0), Vector2(px + 1.5, my - 12.0), Vector2(px + 5.0, my - 17.0), Vector2(px + 7.0, my - 10.0),
	]), Color(1.0, 0.84, 0.4))

	# restart / menu hint
	_text(Vector2(vs.x - 232.0, top_y + 78.0), "R — заново   Esc — меню", 15, Color(0.8, 0.82, 1.0, 0.55), HORIZONTAL_ALIGNMENT_RIGHT, 210.0)
	if player.deaths > 0:
		_text(Vector2(pad_x, top_y + 78.0), "Падений: %d" % player.deaths, 15, Color(1.0, 0.7, 0.75, 0.7))

	# ---------------------------------------------------------- hint bar
	if _hint_alpha > 0.01 and not victory:
		var hint_w := 900.0
		var hx := (vs.x - hint_w) * 0.5
		var hy := vs.y - 74.0
		draw_rect(Rect2(hx, hy, hint_w, 44.0), Color(0.04, 0.035, 0.1, 0.66 * _hint_alpha))
		draw_rect(Rect2(hx, hy, hint_w, 44.0), Color(1.0, 0.84, 0.45, 0.35 * _hint_alpha), false, 1.6)
		_text(Vector2(hx, hy + 29.0), _hint_text, 18, Color(1.0, 0.96, 0.88, _hint_alpha), HORIZONTAL_ALIGNMENT_CENTER, hint_w)

	# ---------------------------------------------------------- victory
	if victory:
		_draw_victory(vs)


func _draw_victory(vs: Vector2) -> void:
	var fade := clampf(_victory_t / 0.4, 0.0, 1.0)
	draw_rect(Rect2(0.0, 0.0, vs.x, vs.y), Color(0.02, 0.015, 0.06, 0.55 * fade))
	var pw := 720.0
	var ph := 500.0
	var px := (vs.x - pw) * 0.5
	var py := (vs.y - ph) * 0.5 + (1.0 - fade) * 30.0
	draw_rect(Rect2(px, py, pw, ph), Color(0.06, 0.05, 0.14, 0.95 * fade))
	draw_rect(Rect2(px, py, pw, ph), Color(1.0, 0.84, 0.45, 0.9 * fade), false, 3.0)
	draw_rect(Rect2(px + 8.0, py + 8.0, pw - 16.0, ph - 16.0), Color(1.0, 0.84, 0.45, 0.22 * fade), false, 1.5)
	# corner diamonds
	for corner in [Vector2(px + 8.0, py + 8.0), Vector2(px + pw - 8.0, py + 8.0), Vector2(px + 8.0, py + ph - 8.0), Vector2(px + pw - 8.0, py + ph - 8.0)]:
		var cv: Vector2 = corner
		draw_colored_polygon(PackedVector2Array([
			cv + Vector2(0.0, -10.0), cv + Vector2(10.0, 0.0), cv + Vector2(0.0, 10.0), cv + Vector2(-10.0, 0.0),
		]), Color(1.0, 0.84, 0.45, 0.9 * fade))

	var cx := px + pw * 0.5
	_text(Vector2(px, py + 64.0), "ПОБЕДА!", 48, Color(1.0, 0.92, 0.62, fade), HORIZONTAL_ALIGNMENT_CENTER, pw)
	_text(Vector2(px, py + 98.0), "Принцесса-эльф выбралась из Забытого Королевского Замка", 19, Color(0.85, 0.88, 1.0, 0.9 * fade), HORIZONTAL_ALIGNMENT_CENTER, pw)

	# stars
	var stars := _calc_stars()
	var star_y := py + 172.0
	for i in 3:
		var sx := cx + float(i - 1) * 110.0
		var lit := i < stars
		var grow := clampf((_victory_t - 0.25 - float(i) * 0.22) / 0.25, 0.0, 1.0)
		var r := STAR_RADIUS * (1.0 + 0.35 * (1.0 - grow)) * (1.0 if lit else 0.85)
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI * 0.5 + float(k) * PI / 5.0
			var rr := r if k % 2 == 0 else r * 0.45
			pts.append(Vector2(sx + cos(a) * rr, star_y + sin(a) * rr))
		if lit and grow > 0.01:
			draw_circle(Vector2(sx, star_y), r * 1.7, Color(1.0, 0.85, 0.4, 0.16 * grow))
			draw_colored_polygon(pts, Color(1.0, 0.84, 0.32, grow))
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[6], pts[7], pts[8], pts[9], pts[0]]), Color(1.0, 0.97, 0.75, grow), 2.0, true)
		else:
			draw_colored_polygon(pts, Color(0.16, 0.16, 0.28, 0.9 * fade))
			draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[4], pts[5], pts[6], pts[7], pts[8], pts[9], pts[0]]), Color(0.4, 0.42, 0.6, 0.7 * fade), 2.0, true)

	# criteria
	var need_coins := int(ceil(float(world.total_coins) * 0.7))
	var crit1 := "1 звезда — дойти до портала"
	var crit2 := "2 звезда — собрать все 3 Королевских Камня (%d/3)" % player.stones
	var crit3 := "3 звезда — собрать 70%% монет (%d/%d)" % [player.coins, need_coins]
	_text(Vector2(px, py + 248.0), crit1, 18, Color(1.0, 0.95, 0.82, 0.95 * fade), HORIZONTAL_ALIGNMENT_CENTER, pw)
	_text(Vector2(px, py + 276.0), crit2, 18, Color(0.75, 1.0, 0.88, 0.95 * fade) if player.stones >= 3 else Color(0.8, 0.82, 0.95, 0.75 * fade), HORIZONTAL_ALIGNMENT_CENTER, pw)
	_text(Vector2(px, py + 304.0), crit3, 18, Color(0.75, 1.0, 0.88, 0.95 * fade) if player.coins >= need_coins else Color(0.8, 0.82, 0.95, 0.75 * fade), HORIZONTAL_ALIGNMENT_CENTER, pw)

	# stats row
	var stats := "Время: %s     Монеты: %d/%d     Камни: %d/3     Падений: %d" % [_fmt_time(elapsed), player.coins, world.total_coins, player.stones, player.deaths]
	_text(Vector2(px, py + 352.0), stats, 20, Color(0.92, 0.94, 1.0, fade), HORIZONTAL_ALIGNMENT_CENTER, pw)

	# buttons (reposition relative to panel)
	var b1 := Rect2(px + 130.0, py + 398.0, 210.0, 58.0)
	var b2 := Rect2(px + 380.0, py + 398.0, 210.0, 58.0)
	_restart_rect = b1
	_menu_rect = b2
	for i in 2:
		var r := b1 if i == 0 else b2
		var hover := r.has_point(_mouse)
		var base := Color(0.16, 0.42, 0.34) if i == 0 else Color(0.16, 0.18, 0.34)
		if hover:
			base = base.lightened(0.22)
		draw_rect(r, Color(base.r, base.g, base.b, 0.95 * fade))
		draw_rect(r, Color(1.0, 0.84, 0.45, 0.85 * fade), false, 2.4)
		var label := "Ещё раз (R)" if i == 0 else "В меню (Esc)"
		_text(Vector2(r.position.x, r.position.y + 37.0), label, 21, Color(1.0, 0.96, 0.86, fade), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


func _calc_stars() -> int:
	var stars := 1
	if player != null and world != null:
		if player.stones >= 3:
			stars += 1
		if player.coins >= int(ceil(float(world.total_coins) * 0.7)):
			stars += 1
	return stars


func _on_won() -> void:
	victory = true
	_victory_t = 0.0


func _on_died() -> void:
	if post_fx != null:
		post_fx.call("flash", 0.8, Color(1.0, 0.3, 0.35, 1.0), 2.6)


func _on_respawned() -> void:
	if post_fx != null:
		post_fx.call("flash", 0.45, Color(0.7, 1.0, 0.9, 1.0), 3.5)


func _unhandled_input(event: InputEvent) -> void:
	if not victory or _action_sent:
		return
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_victory_tap(st.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		# Emulated mouse events come from touches that are handled above.
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_victory_tap(mb.position)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("jump"):
		_action_sent = true
		_emit_restart()
		get_viewport().set_input_as_handled()


func _victory_tap(pos: Vector2) -> void:
	if _restart_rect.has_point(pos):
		_action_sent = true
		_emit_restart()
	elif _menu_rect.has_point(pos):
		_action_sent = true
		_emit_menu()


func _emit_restart() -> void:
	restart_requested.emit()


func _emit_menu() -> void:
	menu_requested.emit()
