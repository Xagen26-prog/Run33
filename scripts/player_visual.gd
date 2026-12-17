extends Node2D
## Draws the elven princess completely procedurally (no textures needed).
## States: run, jump, fall, wall, glide, vault, dead, win.

var facing := 1
var state_name: StringName = &"run"
var speed := 0.0
var vy := 0.0
var vault_progress := 0.0

var _t := 0.0
var _run_phase := 0.0

const SKIN := Color(0.99, 0.87, 0.77)
const SKIN_SHADE := Color(0.87, 0.69, 0.59)
const HAIR_LIGHT := Color(1.0, 0.95, 0.78)
const HAIR_MID := Color(0.93, 0.82, 0.55)
const HAIR_DARK := Color(0.72, 0.56, 0.3)
const EMERALD := Color(0.07, 0.5, 0.36)
const EMERALD_LIGHT := Color(0.2, 0.78, 0.56)
const EMERALD_DARK := Color(0.03, 0.3, 0.23)
const GOLD := Color(1.0, 0.83, 0.36)
const GOLD_LIGHT := Color(1.0, 0.95, 0.7)
const WHITE_GOLD := Color(0.97, 0.94, 0.84)
const BOOT := Color(0.86, 0.75, 0.5)
const OUTLINE := Color(0.08, 0.05, 0.14, 0.5)


func _process(delta: float) -> void:
	_t += delta
	_run_phase += delta * (4.0 + clampf(speed, 0.0, 460.0) * 0.028)
	queue_redraw()


func _draw() -> void:
	if state_name == &"vault":
		_draw_vault()
		return

	var bob := 0.0
	var lean := 0.0
	var leg_a := 0.0
	var leg_b := 0.0
	var arm_a := 0.0
	var arm_b := 0.0
	var hair_up := 0.0

	match state_name:
		&"run":
			bob = sin(_run_phase * 2.0) * 1.6
			lean = 0.1
			leg_a = sin(_run_phase) * 0.95
			leg_b = -sin(_run_phase) * 0.95
			arm_a = -sin(_run_phase) * 0.8
			arm_b = sin(_run_phase) * 0.8
			hair_up = 0.05
		&"jump":
			leg_a = -0.55
			leg_b = 0.45
			arm_a = -1.5
			arm_b = -0.6
			lean = 0.06
			hair_up = 0.35
		&"fall":
			leg_a = 0.35
			leg_b = -0.3
			arm_a = -2.2
			arm_b = -1.8
			lean = -0.05
			hair_up = 1.0
		&"wall":
			lean = -0.12
			leg_a = -0.35
			leg_b = 0.5
			arm_a = -2.4
			arm_b = 0.4
			hair_up = 1.0
		&"glide":
			lean = 0.12
			leg_a = 0.25
			leg_b = 0.45
			arm_a = -1.9
			arm_b = -1.2
			hair_up = 1.35
		&"dead":
			lean = -0.5
			arm_a = -2.6
			arm_b = 2.4
			leg_a = -0.7
			leg_b = 0.7
			hair_up = 0.7
		&"win":
			bob = -absf(sin(_t * 5.0)) * 5.0
			arm_a = -2.5
			arm_b = -2.1
			leg_a = 0.12
			leg_b = -0.12
			hair_up = 0.45

	draw_set_transform(Vector2(0.0, bob), lean, Vector2(float(facing), 1.0))

	if state_name == &"glide":
		_draw_glide_aura()
		_draw_glide_cloak()

	var stream := Vector2(-1.0, -0.12 - hair_up * 0.8 + clampf(vy, -600.0, 600.0) / 1500.0)
	stream = stream.normalized()
	_draw_hair(stream)
	_draw_cloak(hair_up)
	_draw_legs(leg_a, leg_b)
	_draw_skirt()
	_draw_bodice()
	_draw_arms(arm_a, arm_b)
	_draw_head()
	_draw_fringe()
	_draw_crown()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- pieces

func _draw_strand(start: Vector2, direction: Vector2, length: float, base_width: float, wave_amp: float, phase: float, color: Color) -> void:
	var segs := 9
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	for k in segs + 1:
		var s := float(k) / float(segs)
		var sway := sin(_t * 8.0 + phase + s * 5.0) * wave_amp * s
		var p := start + direction * length * s + Vector2(0.0, sway)
		pts.append(p)
		ws.append(base_width * (1.0 - s * 0.82))
	_ribbon(pts, ws, color)
	# light highlight in the middle of the strand
	var hl := PackedVector2Array()
	for i in pts.size():
		hl.append(pts[i] + Vector2(0.0, -ws[i] * 0.35))
	draw_polyline(hl, Color(HAIR_LIGHT.r, HAIR_LIGHT.g, HAIR_LIGHT.b, 0.5), 1.1, true)


func _ribbon(pts: PackedVector2Array, ws: PackedFloat32Array, color: Color) -> void:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in pts.size():
		var a := pts[maxi(i - 1, 0)]
		var b := pts[mini(i + 1, pts.size() - 1)]
		var tangent := (b - a).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		left.append(pts[i] + normal * ws[i])
		right.append(pts[i] - normal * ws[i])
	var poly := PackedVector2Array()
	for p in left:
		poly.append(p)
	for i in range(right.size() - 1, -1, -1):
		poly.append(right[i])
	draw_colored_polygon(poly, color)
	var outline := poly.duplicate()
	outline.append(poly[0])
	draw_polyline(outline, OUTLINE, 1.2, true)


func _draw_hair(stream: Vector2) -> void:
	var starts := [
		Vector2(-3.0, -32.0),
		Vector2(-5.0, -29.0),
		Vector2(-5.0, -25.0),
		Vector2(-3.0, -21.0),
		Vector2(0.0, -18.0),
	]
	var lengths := [36.0, 42.0, 38.0, 30.0, 24.0]
	var widths := [5.0, 5.5, 5.0, 4.2, 3.4]
	var cols := [HAIR_DARK, HAIR_MID, HAIR_LIGHT, HAIR_MID, HAIR_DARK]
	for i in 5:
		var d := (stream + Vector2(0.0, 0.12 * float(i))).normalized()
		_draw_strand(starts[i], d, lengths[i], widths[i], 5.0 + float(i) * 1.2, float(i) * 1.1, cols[i])


func _draw_cloak(hair_up: float) -> void:
	var wave := sin(_t * 6.0) * 3.0
	var top := Vector2(-2.0, -15.0)
	var p1 := Vector2(-9.0, -9.0)
	var p2 := Vector2(-12.0 - hair_up * 6.0, 4.0 - hair_up * 8.0 - wave)
	var tail := Vector2(-14.0 - hair_up * 10.0, 20.0 - hair_up * 16.0 + wave)
	var pts := PackedVector2Array([
		top, p1, p2, tail,
		Vector2(-4.0, 21.0),
		Vector2(2.0, 14.0),
		Vector2(1.0, -10.0),
	])
	draw_colored_polygon(pts, EMERALD_DARK)
	draw_polyline(PackedVector2Array([top, p1, p2, tail]), EMERALD_LIGHT, 1.6, true)
	draw_circle(Vector2(1.5, -14.5), 2.2, GOLD)


func _draw_glide_aura() -> void:
	var pulse := 0.5 + 0.5 * sin(_t * 6.0)
	for i in 5:
		var r := 33.0 + float(i) * 7.0 + pulse * 3.0
		draw_circle(Vector2(-6.0, 0.0), r, Color(0.4, 1.0, 0.75, 0.04))
	for i in 7:
		var a := _t * 2.3 + float(i) * 0.9
		var rad := 26.0 + fposmod(float(i) * 13.0 + _t * 22.0, 34.0)
		var p := Vector2(cos(a) * rad - 10.0, sin(a) * rad * 0.6)
		draw_circle(p, 2.1, Color(0.82, 1.0, 0.9, 0.75))


func _draw_glide_cloak() -> void:
	var w := sin(_t * 9.0) * 3.0
	var pts := PackedVector2Array([
		Vector2(2.0, -14.0),
		Vector2(-10.0, -30.0 + w),
		Vector2(-34.0, -38.0 - w),
		Vector2(-56.0, -26.0 + w),
		Vector2(-62.0, -4.0),
		Vector2(-42.0, 2.0 + w),
		Vector2(-46.0, 18.0),
		Vector2(-22.0, 12.0),
		Vector2(-2.0, 6.0),
	])
	draw_colored_polygon(pts, Color(0.06, 0.42, 0.32, 0.93))
	var inner := PackedVector2Array([
		Vector2(0.0, -12.0),
		Vector2(-12.0, -24.0 + w),
		Vector2(-32.0, -29.0 - w),
		Vector2(-46.0, -18.0 + w),
		Vector2(-38.0, -6.0),
		Vector2(-20.0, 0.0),
		Vector2(-4.0, 2.0),
	])
	draw_colored_polygon(inner, Color(0.2, 0.78, 0.56, 0.72))
	draw_polyline(PackedVector2Array([
		Vector2(-10.0, -30.0 + w),
		Vector2(-34.0, -38.0 - w),
		Vector2(-56.0, -26.0 + w),
		Vector2(-62.0, -4.0),
	]), GOLD, 1.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(-2.0, -14.0), Vector2(-22.0, -16.0 + w), Vector2(-44.0, -8.0),
	]), Color(1.0, 0.95, 0.75, 0.5), 1.4, true)


func _draw_legs(a: float, b: float) -> void:
	var hip := Vector2(0.0, 10.0)
	for i in 2:
		var ang: float = a if i == 0 else b
		var color: Color = SKIN if i == 0 else SKIN_SHADE
		var side := 1.0 if i == 0 else -1.0
		var knee := hip + Vector2(sin(ang) * 7.0 + side, 9.0 - absf(cos(ang)) * 2.0)
		var foot := knee + Vector2(sin(ang) * 9.0, 10.0 - absf(sin(ang)) * 4.0)
		draw_line(hip, knee, color, 5.2, true)
		draw_line(knee, foot, color, 4.6, true)
		draw_line(foot, foot + Vector2(4.0, 1.0), BOOT, 6.0, true)
		draw_line(foot + Vector2(1.5, -4.0), foot + Vector2(1.5, 1.0), GOLD, 1.6, true)


func _draw_skirt() -> void:
	var w := sin(_t * 7.0) * 1.5
	var hem_y := 16.0
	var pts := PackedVector2Array([
		Vector2(-7.0, -4.0),
		Vector2(7.0, -4.0),
		Vector2(12.0, 6.0),
		Vector2(17.0 + w, hem_y),
		Vector2(9.0, hem_y + 2.5),
		Vector2(1.0 - w, hem_y + 1.0),
		Vector2(-8.0, hem_y + 2.5),
		Vector2(-17.0 + w, hem_y),
		Vector2(-11.0, 6.0),
	])
	draw_colored_polygon(pts, EMERALD)
	var hi := PackedVector2Array([
		Vector2(1.0, -4.0), Vector2(7.0, -4.0), Vector2(12.0, 6.0),
		Vector2(17.0 + w, hem_y), Vector2(7.0, hem_y + 1.6), Vector2(3.0, 6.0),
	])
	draw_colored_polygon(hi, Color(0.2, 0.78, 0.56, 0.5))
	draw_polyline(PackedVector2Array([
		Vector2(-17.0 + w, hem_y), Vector2(-8.0, hem_y + 2.5),
		Vector2(1.0 - w, hem_y + 1.0), Vector2(9.0, hem_y + 2.5),
		Vector2(17.0 + w, hem_y),
	]), GOLD, 2.2, true)
	draw_line(Vector2(0.0, -4.0), Vector2(1.0 - w, hem_y + 1.0), GOLD, 1.4, true)
	# small emerald leaf pattern on the skirt
	draw_line(Vector2(-8.0, 8.0), Vector2(-11.0 + w, 13.0), EMERALD_LIGHT, 1.2, true)
	draw_line(Vector2(9.0, 8.0), Vector2(12.0 + w, 13.0), EMERALD_LIGHT, 1.2, true)


func _draw_bodice() -> void:
	var pts := PackedVector2Array([
		Vector2(-7.5, -15.0), Vector2(7.5, -15.0), Vector2(9.0, -11.0),
		Vector2(7.0, -4.0), Vector2(-7.0, -4.0), Vector2(-9.0, -11.0),
	])
	draw_colored_polygon(pts, WHITE_GOLD)
	draw_line(Vector2(-7.5, -14.0), Vector2(7.5, -14.0), GOLD, 2.0, true)
	draw_line(Vector2(-7.0, -4.5), Vector2(7.0, -4.5), GOLD, 3.0, true)
	draw_line(Vector2(-7.0, -4.0), Vector2(7.0, -4.0), EMERALD, 1.4, true)
	draw_circle(Vector2(3.5, -13.0), 2.2, GOLD)
	draw_circle(Vector2(3.5, -13.0), 1.2, EMERALD_LIGHT)


func _draw_arms(a: float, b: float) -> void:
	var sh := Vector2(0.0, -14.0)
	_draw_arm(sh + Vector2(-2.0, 0.0), b, SKIN_SHADE)
	_draw_arm(sh + Vector2(3.0, 0.0), a, SKIN)


func _draw_arm(shoulder: Vector2, ang: float, skin: Color) -> void:
	var elbow := shoulder + Vector2(sin(ang) * 7.0 + 1.0, cos(ang) * 4.0 + 5.0)
	var hand := elbow + Vector2(sin(ang) * 6.0 + 2.0, 5.0 + cos(ang) * 3.0)
	draw_line(shoulder, elbow, WHITE_GOLD, 4.6, true)
	draw_line(elbow, hand, skin, 3.6, true)
	draw_circle(hand, 2.2, skin)


func _draw_head() -> void:
	var hc := Vector2(2.0, -25.0)
	draw_line(Vector2(1.0, -17.0), Vector2(2.0, -21.0), SKIN_SHADE, 4.0, true)
	# pointed elf ear
	var ear := PackedVector2Array([Vector2(6.5, -27.5), Vector2(15.5, -35.0), Vector2(9.0, -22.0)])
	draw_colored_polygon(ear, SKIN)
	draw_polyline(PackedVector2Array([Vector2(6.5, -27.5), Vector2(15.5, -35.0)]), OUTLINE, 1.1, true)
	draw_line(Vector2(9.0, -28.0), Vector2(12.8, -31.8), Color(0.95, 0.65, 0.65, 0.8), 1.2, true)
	# face
	draw_circle(hc, 8.2, SKIN)
	draw_circle(hc + Vector2(5.0, 3.0), 2.0, Color(1.0, 0.55, 0.55, 0.35))
	draw_circle(hc + Vector2(4.6, -0.5), 1.7, Color(0.12, 0.2, 0.24))
	draw_circle(hc + Vector2(5.1, -1.1), 0.7, Color(1.0, 1.0, 1.0, 0.9))
	draw_line(hc + Vector2(2.8, -3.6), hc + Vector2(6.4, -3.9), HAIR_DARK, 1.1, true)
	draw_line(hc + Vector2(5.4, 4.2), hc + Vector2(7.2, 4.0), Color(0.85, 0.35, 0.4, 0.9), 1.4, true)
	# hair cap
	draw_circle(hc + Vector2(-1.6, -2.6), 8.6, HAIR_MID)


func _draw_fringe() -> void:
	var pts := PackedVector2Array([
		Vector2(-6.5, -27.0), Vector2(-5.0, -32.5), Vector2(0.0, -35.0),
		Vector2(6.0, -34.0), Vector2(10.5, -30.5), Vector2(9.0, -27.5),
		Vector2(6.0, -30.0), Vector2(3.0, -27.0), Vector2(0.5, -30.5),
		Vector2(-3.0, -27.5),
	])
	draw_colored_polygon(pts, HAIR_LIGHT)
	draw_polyline(PackedVector2Array([
		Vector2(9.0, -27.5), Vector2(6.0, -30.0), Vector2(3.0, -27.0),
		Vector2(0.5, -30.5), Vector2(-3.0, -27.5),
	]), HAIR_DARK, 1.0, true)


func _draw_crown() -> void:
	var pts := PackedVector2Array([
		Vector2(-3.0, -35.0), Vector2(-1.5, -41.0), Vector2(1.5, -37.5),
		Vector2(4.0, -44.0), Vector2(6.5, -37.5), Vector2(9.5, -40.5),
		Vector2(10.0, -34.5),
	])
	draw_colored_polygon(pts, GOLD)
	draw_polyline(PackedVector2Array([
		Vector2(-3.0, -35.0), Vector2(-1.5, -41.0), Vector2(1.5, -37.5),
		Vector2(4.0, -44.0), Vector2(6.5, -37.5), Vector2(9.5, -40.5),
		Vector2(10.0, -34.5),
	]), GOLD_LIGHT, 1.4, true)
	draw_circle(Vector2(4.0, -38.5), 1.9, EMERALD_LIGHT)
	draw_circle(Vector2(4.0, -38.5), 0.8, Color(1.0, 1.0, 1.0, 0.85))


func _draw_vault() -> void:
	var ang := vault_progress * TAU * 1.3
	draw_set_transform(Vector2(0.0, 12.0), ang, Vector2(float(facing), 1.0))
	draw_circle(Vector2.ZERO, 17.0, EMERALD_DARK)
	draw_circle(Vector2(2.0, -2.0), 13.0, EMERALD)
	draw_circle(Vector2(7.0, -5.0), 6.0, WHITE_GOLD)
	draw_circle(Vector2(9.0, -8.0), 4.6, SKIN)
	_draw_strand(Vector2(-6.0, -6.0), Vector2(-1.0, 0.2), 26.0, 5.0, 4.0, 0.3, HAIR_LIGHT)
	draw_arc(Vector2.ZERO, 15.0, -1.2, 0.9, 12, GOLD, 2.0, true)
	# dust streak behind the roll
	draw_arc(Vector2(-14.0, 10.0), 16.0, -0.6, 0.5, 8, Color(0.9, 0.86, 0.78, 0.4), 2.4, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
