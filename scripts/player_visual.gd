extends Node2D
## Draws the elven princess completely procedurally (no textures needed).
## Look based on the reference art: long pale-blonde hair with two braids,
## gold leaf crown with a green gem, pointed ears with green earrings,
## emerald bodice with gold leaf trim, white sleeves, gold bracers,
## green cape with pale lining, white tabard, tall brown boots with gold.
## States: run, jump, fall, wall, glide, vault, dead, win.

var facing := 1
var state_name: StringName = &"run"
var speed := 0.0
var vy := 0.0
var vault_progress := 0.0

var _t := 0.0
var _run_phase := 0.0

const SKIN := Color(0.96, 0.85, 0.76)
const SKIN_SHADE := Color(0.85, 0.70, 0.60)
const HAIR_LIGHT := Color(0.98, 0.93, 0.78)
const HAIR_MID := Color(0.91, 0.83, 0.61)
const HAIR_DARK := Color(0.72, 0.61, 0.38)
const EMERALD := Color(0.12, 0.42, 0.34)
const EMERALD_LIGHT := Color(0.24, 0.62, 0.49)
const EMERALD_DARK := Color(0.07, 0.27, 0.23)
const SAGE := Color(0.78, 0.84, 0.77)
const SAGE_SHADE := Color(0.62, 0.70, 0.63)
const WHITE_CLOTH := Color(0.94, 0.91, 0.84)
const WHITE_SHADE := Color(0.80, 0.76, 0.66)
const GOLD := Color(0.85, 0.69, 0.36)
const GOLD_LIGHT := Color(0.97, 0.88, 0.62)
const GOLD_DARK := Color(0.62, 0.48, 0.22)
const BOOT := Color(0.47, 0.38, 0.26)
const BOOT_LIGHT := Color(0.62, 0.52, 0.36)
const LEGGING := Color(0.82, 0.81, 0.78)
const LEGGING_SHADE := Color(0.66, 0.65, 0.63)
const GEM := Color(0.35, 0.85, 0.62)
const GEM_LIGHT := Color(0.78, 1.0, 0.9)
const OUTLINE := Color(0.20, 0.14, 0.1, 0.55)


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
		_draw_glide_wings()

	_draw_cape_back(hair_up)
	var stream := Vector2(-1.0, -0.12 - hair_up * 0.8 + clampf(vy, -600.0, 600.0) / 1500.0)
	stream = stream.normalized()
	if state_name != &"glide":
		_draw_hair_back(stream)
	_draw_legs(leg_a, leg_b)
	_draw_skirt()
	_draw_torso()
	_draw_arms(arm_a, arm_b)
	_draw_head(stream)
	if state_name != &"dead":
		_draw_braids()
	_draw_fringe()
	_draw_crown()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------------------------------------------------------------- helpers

func _shape(pts: PackedVector2Array, color: Color, outline_w := 1.1) -> void:
	draw_colored_polygon(pts, color)
	if outline_w > 0.0:
		var o := pts.duplicate()
		o.append(pts[0])
		draw_polyline(o, OUTLINE, outline_w, true)


func _draw_strand(start: Vector2, direction: Vector2, length: float, base_width: float, wave_amp: float, phase: float, color: Color) -> void:
	var segs := 8
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	for k in segs + 1:
		var s := float(k) / float(segs)
		var sway := sin(_t * 8.0 + phase + s * 5.0) * wave_amp * s
		var p := start + direction * length * s + Vector2(sway * 0.3, sway)
		pts.append(p)
		ws.append(base_width * (1.0 - s * 0.86))
	_ribbon(pts, ws, color)
	var hl := PackedVector2Array()
	for i in pts.size():
		hl.append(pts[i] + Vector2(0.0, -ws[i] * 0.35))
	draw_polyline(hl, Color(HAIR_LIGHT.r, HAIR_LIGHT.g, HAIR_LIGHT.b, 0.55), 1.0, true)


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
	draw_polyline(outline, OUTLINE, 1.0, true)


# ---------------------------------------------------------------- back layers

func _draw_cape_back(hair_up: float) -> void:
	var wave := sin(_t * 5.0) * 2.2
	var top := Vector2(-3.0, -15.5)
	var l1 := Vector2(-11.0 - hair_up * 5.0, -6.0 - hair_up * 2.0)
	var l2 := Vector2(-17.0 - hair_up * 9.0, 10.0 - hair_up * 8.0 + wave)
	var l3 := Vector2(-19.0 - hair_up * 12.0, 23.0 - hair_up * 14.0 + wave)
	var pts := PackedVector2Array([
		top, l1, l2, l3,
		Vector2(-9.0 - hair_up * 3.0, 24.5 - hair_up * 6.0),
		Vector2(1.0, 22.0),
		Vector2(10.0, 12.0),
		Vector2(8.0, -14.0),
		Vector2(2.0, -15.0),
	])
	_shape(pts, EMERALD_DARK)
	# pale sage lining strip along the hem
	var lining := PackedVector2Array([
		l2 + Vector2(-0.5, 1.0),
		l3 + Vector2(0.0, 1.0),
		Vector2(-9.0 - hair_up * 3.0, 24.5 - hair_up * 6.0),
		Vector2(-10.5 - hair_up * 3.0, 20.0 - hair_up * 5.0 + wave),
		Vector2(-14.0 - hair_up * 8.0, 10.0 - hair_up * 7.0 + wave),
	])
	draw_colored_polygon(lining, SAGE)
	draw_polyline(PackedVector2Array([l1, l2, l3, Vector2(-9.0 - hair_up * 3.0, 24.5 - hair_up * 6.0)]), GOLD, 1.5, true)
	draw_polyline(PackedVector2Array([top, l1]), EMERALD_LIGHT, 1.0, true)
	# gold clasp at the shoulder
	draw_circle(Vector2(-4.0, -14.5), 1.9, GOLD)
	draw_circle(Vector2(-4.0, -14.5), 0.9, GEM)


func _draw_hair_back(stream: Vector2) -> void:
	var starts := [
		Vector2(-4.0, -32.0),
		Vector2(-6.0, -29.0),
		Vector2(-6.0, -25.0),
		Vector2(-4.0, -21.0),
		Vector2(-1.0, -18.0),
		Vector2(1.0, -17.0),
	]
	var lengths := [30.0, 38.0, 42.0, 38.0, 30.0, 24.0]
	var widths := [4.6, 5.4, 5.6, 5.0, 4.2, 3.6]
	var cols := [HAIR_MID, HAIR_DARK, HAIR_MID, HAIR_LIGHT, HAIR_MID, HAIR_DARK]
	for i in 6:
		var d := (stream + Vector2(0.0, 0.16 * float(i))).normalized()
		_draw_strand(starts[i], d, lengths[i], widths[i], 4.5 + float(i) * 1.1, float(i) * 1.05, cols[i])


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


func _draw_glide_wings() -> void:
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
	draw_colored_polygon(pts, EMERALD_DARK)
	var inner := PackedVector2Array([
		Vector2(0.0, -12.0),
		Vector2(-12.0, -24.0 + w),
		Vector2(-32.0, -29.0 - w),
		Vector2(-46.0, -18.0 + w),
		Vector2(-38.0, -6.0),
		Vector2(-20.0, 0.0),
		Vector2(-4.0, 2.0),
	])
	draw_colored_polygon(inner, SAGE)
	draw_polyline(PackedVector2Array([
		Vector2(-10.0, -30.0 + w),
		Vector2(-34.0, -38.0 - w),
		Vector2(-56.0, -26.0 + w),
		Vector2(-62.0, -4.0),
	]), GOLD, 1.8, true)
	draw_polyline(PackedVector2Array([
		Vector2(-2.0, -14.0), Vector2(-22.0, -16.0 + w), Vector2(-44.0, -8.0),
	]), EMERALD_LIGHT, 1.4, true)


# ---------------------------------------------------------------- body

func _draw_legs(a: float, b: float) -> void:
	var hip := Vector2(0.0, 8.0)
	for i in 2:
		var ang: float = a if i == 0 else b
		var side := 1.6 if i == 0 else -1.6
		var col: Color = LEGGING if i == 0 else LEGGING_SHADE
		var knee := hip + Vector2(sin(ang) * 6.0 + side, 9.0 - absf(cos(ang)) * 1.6)
		var foot := knee + Vector2(sin(ang) * 7.5 + 1.4, 10.5 - absf(sin(ang)) * 3.6)
		# leggings (thigh + knee)
		draw_line(hip, knee, col, 5.4, true)
		draw_line(hip + Vector2(side * 0.6, 0.0), knee, Color(1, 1, 1, 0.18), 1.4, true)
		# tall boot from below the knee
		var boot_top := knee.lerp(foot, 0.16)
		draw_line(boot_top, foot, BOOT, 5.8, true)
		# gold leaf ornament down the shin
		draw_line(boot_top + Vector2(0.0, 1.2), foot + Vector2(0.0, -1.0), GOLD, 1.1, true)
		draw_line(boot_top + Vector2(-1.6, 2.2), boot_top + Vector2(1.6, 2.2), GOLD_LIGHT, 1.0, true)
		# boot cuff with gold trim
		draw_line(boot_top + Vector2(-2.9, 0.2), boot_top + Vector2(2.9, 0.2), GOLD, 1.9, true)
		draw_line(boot_top + Vector2(-2.7, 1.5), boot_top + Vector2(2.7, 1.5), GOLD_DARK, 0.9, true)
		# shoe
		draw_line(foot, foot + Vector2(4.4, 1.2), BOOT, 6.2, true)
		draw_line(foot + Vector2(2.2, -2.4), foot + Vector2(2.2, 1.6), GOLD_LIGHT, 1.2, true)
		draw_circle(foot + Vector2(4.4, 1.2), 2.2, BOOT_LIGHT)


func _draw_skirt() -> void:
	var w := sin(_t * 7.0) * 1.3
	# white tabard in the middle, pointed hem with gold border
	var tab := PackedVector2Array([
		Vector2(-4.6, -2.5), Vector2(4.6, -2.5), Vector2(6.4, 10.0),
		Vector2(0.0, 21.5 + w * 0.5), Vector2(-6.4, 10.0),
	])
	_shape(tab, WHITE_CLOTH)
	var tab_trim := PackedVector2Array([
		Vector2(-3.4, 0.5), Vector2(3.4, 0.5), Vector2(4.9, 10.0),
		Vector2(0.0, 18.6 + w * 0.4), Vector2(-4.9, 10.0),
	])
	draw_polyline(tab_trim, GOLD, 1.2, true)
	# gold leaf ornament on the tabard
	draw_line(Vector2(0.0, 3.0), Vector2(0.0, 16.0), GOLD, 1.1, true)
	draw_line(Vector2(0.0, 8.0), Vector2(-2.4, 6.2), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(0.0, 8.0), Vector2(2.4, 6.2), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(0.0, 12.0), Vector2(-2.6, 10.2), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(0.0, 12.0), Vector2(2.6, 10.2), GOLD_LIGHT, 1.0, true)
	draw_circle(Vector2(0.0, 4.0), 1.3, GEM)
	# open green coat panels at both sides
	var left := PackedVector2Array([
		Vector2(-11.5 + w, 20.5), Vector2(-13.0 + w * 0.5, 11.0),
		Vector2(-8.6, -2.5), Vector2(-4.6, -2.5), Vector2(-6.4, 10.0),
		Vector2(-9.0, 19.5),
	])
	_shape(left, EMERALD)
	draw_polyline(PackedVector2Array([
		Vector2(-8.6, -2.5), Vector2(-13.0 + w * 0.5, 11.0), Vector2(-11.5 + w, 20.5),
	]), GOLD, 1.6, true)
	draw_line(Vector2(-12.0 + w * 0.6, 13.0), Vector2(-10.4 + w * 0.8, 17.4), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(-10.4 + w * 0.6, 13.4), Vector2(-9.4 + w * 0.8, 16.6), GOLD_LIGHT, 0.9, true)
	var right := PackedVector2Array([
		Vector2(11.5 - w, 20.5), Vector2(13.0 - w * 0.5, 11.0),
		Vector2(8.6, -2.5), Vector2(4.6, -2.5), Vector2(6.4, 10.0),
		Vector2(9.0, 19.5),
	])
	_shape(right, EMERALD)
	draw_polyline(PackedVector2Array([
		Vector2(8.6, -2.5), Vector2(13.0 - w * 0.5, 11.0), Vector2(11.5 - w, 20.5),
	]), GOLD, 1.6, true)
	draw_line(Vector2(12.0 - w * 0.6, 13.0), Vector2(10.4 - w * 0.8, 17.4), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(10.4 - w * 0.6, 13.4), Vector2(9.4 - w * 0.8, 16.6), GOLD_LIGHT, 0.9, true)


func _draw_torso() -> void:
	# emerald bodice
	var body := PackedVector2Array([
		Vector2(-8.2, -15.5), Vector2(8.2, -15.5), Vector2(7.0, -8.0),
		Vector2(5.6, -2.0), Vector2(-5.6, -2.0), Vector2(-7.0, -8.0),
	])
	_shape(body, EMERALD)
	# side shading on the bodice
	draw_line(Vector2(-6.0, -14.0), Vector2(-4.4, -3.0), EMERALD_DARK, 2.2, true)
	draw_line(Vector2(6.0, -14.0), Vector2(4.4, -3.0), EMERALD_DARK, 2.2, true)
	# gold leaf pattern on the chest
	draw_line(Vector2(0.0, -9.6), Vector2(0.0, -2.6), GOLD, 1.1, true)
	draw_line(Vector2(0.0, -8.4), Vector2(-3.2, -11.4), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(0.0, -8.4), Vector2(3.2, -11.4), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(0.0, -5.6), Vector2(-3.0, -7.6), GOLD_LIGHT, 0.9, true)
	draw_line(Vector2(0.0, -5.6), Vector2(3.0, -7.6), GOLD_LIGHT, 0.9, true)
	draw_circle(Vector2(0.0, -4.2), 1.2, GEM)
	# cream high collar with gold edge
	var collar := PackedVector2Array([
		Vector2(-5.0, -16.0), Vector2(5.0, -16.0), Vector2(4.2, -11.6),
		Vector2(0.0, -9.2), Vector2(-4.2, -11.6),
	])
	_shape(collar, WHITE_CLOTH, 0.9)
	draw_polyline(PackedVector2Array([
		Vector2(-4.2, -11.6), Vector2(0.0, -9.2), Vector2(4.2, -11.6),
	]), GOLD, 1.2, true)
	draw_circle(Vector2(0.0, -10.0), 1.2, GOLD)
	# green sash belt with gold leaf buckle
	var sash := PackedVector2Array([
		Vector2(-6.2, -3.6), Vector2(6.2, -3.6), Vector2(5.8, 0.2), Vector2(-5.8, 0.2),
	])
	_shape(sash, EMERALD_LIGHT, 0.9)
	draw_line(Vector2(-5.8, -3.2), Vector2(5.8, -3.2), GOLD, 1.3, true)
	draw_line(Vector2(-5.6, -0.2), Vector2(5.6, -0.2), GOLD_DARK, 1.1, true)
	# gold leaf buckle
	draw_circle(Vector2(0.0, -1.7), 2.1, GOLD)
	draw_circle(Vector2(0.0, -1.7), 1.1, GEM)
	draw_line(Vector2(-5.0, -1.7), Vector2(-2.4, -1.7), GOLD_LIGHT, 1.0, true)
	draw_line(Vector2(2.4, -1.7), Vector2(5.0, -1.7), GOLD_LIGHT, 1.0, true)
	# hanging sash ends with gold tips
	var sw := sin(_t * 5.0) * 0.8
	draw_line(Vector2(-3.2, 0.0), Vector2(-5.4 + sw, 7.0), EMERALD_LIGHT, 2.2, true)
	draw_line(Vector2(3.2, 0.0), Vector2(5.4 - sw, 7.0), EMERALD_LIGHT, 2.2, true)
	draw_circle(Vector2(-5.4 + sw, 7.0), 1.1, GOLD)
	draw_circle(Vector2(5.4 - sw, 7.0), 1.1, GOLD)


func _draw_arms(a: float, b: float) -> void:
	var sh := Vector2(0.0, -14.5)
	_draw_arm(sh + Vector2(-6.8, 0.0), b, SKIN_SHADE, -1.0)
	_draw_arm(sh + Vector2(6.8, 0.0), a, SKIN, 1.0)
	# green shoulder caps with gold trim
	for side in [-1.0, 1.0]:
		var c := Vector2(side * 7.4, -14.6)
		draw_circle(c, 3.6, EMERALD)
		draw_arc(c, 3.4, -2.4 if side > 0.0 else 0.8, 0.6 if side > 0.0 else 2.4, 10, GOLD, 1.4, true)


func _draw_arm(shoulder: Vector2, ang: float, skin: Color, side: float) -> void:
	var elbow := shoulder + Vector2(sin(ang) * 7.0 + side * 0.9, 5.0 + cos(ang) * 3.6)
	var wrist := elbow + Vector2(sin(ang) * 5.4 + side * 0.5, 4.6 + cos(ang) * 3.0)
	var hand := wrist + Vector2(sin(ang) * 2.6 + side * 0.2, 2.0 + cos(ang) * 1.4)
	# white sleeve (upper arm)
	draw_line(shoulder, elbow, WHITE_CLOTH, 4.8, true)
	draw_line(elbow, elbow.lerp(wrist, 0.42), WHITE_CLOTH, 4.4, true)
	# gold bracer on the forearm
	var bracer_start := elbow.lerp(wrist, 0.38)
	draw_line(bracer_start, wrist, GOLD, 4.4, true)
	draw_line(bracer_start, wrist, GOLD_LIGHT, 1.2, true)
	draw_line(bracer_start - Vector2(0.0, 2.2), bracer_start + Vector2(0.0, 2.2), GOLD_DARK, 1.4, true)
	draw_line(wrist - Vector2(0.0, 2.0), wrist + Vector2(0.0, 2.0), GOLD_DARK, 1.2, true)
	draw_circle(bracer_start, 1.3, GEM)
	# hand
	draw_circle(hand, 2.3, skin)


func _draw_head(stream: Vector2) -> void:
	var hc := Vector2(2.0, -26.0)
	# neck
	draw_line(Vector2(1.0, -18.5), Vector2(1.8, -21.5), SKIN_SHADE, 4.2, true)
	# long pointed ear
	var ear := PackedVector2Array([Vector2(6.4, -28.6), Vector2(16.8, -36.4), Vector2(8.6, -24.0)])
	_shape(ear, SKIN, 1.0)
	draw_line(Vector2(9.2, -29.0), Vector2(14.2, -33.6), Color(0.93, 0.62, 0.62, 0.8), 1.1, true)
	# green drop earring
	draw_circle(Vector2(10.4, -24.2), 1.0, GOLD)
	draw_circle(Vector2(10.4, -22.0), 1.7, GEM)
	draw_circle(Vector2(10.0, -22.5), 0.6, GEM_LIGHT)
	# face
	draw_circle(hc, 8.4, SKIN)
	# soft cheek blush
	draw_circle(hc + Vector2(5.0, 3.0), 2.0, Color(1.0, 0.6, 0.58, 0.3))
	# eye: lash line, teal-grey iris, highlight
	var eye := hc + Vector2(4.6, -0.6)
	draw_line(eye + Vector2(-1.8, -1.6), eye + Vector2(1.8, -2.0), Color(0.28, 0.2, 0.14), 1.2, true)
	draw_circle(eye, 1.7, Color(0.92, 0.95, 0.93))
	draw_circle(eye, 1.3, Color(0.32, 0.56, 0.5))
	draw_circle(eye + Vector2(-0.3, -0.4), 0.65, Color(0.05, 0.08, 0.1))
	draw_circle(eye + Vector2(0.5, -0.6), 0.45, Color(1, 1, 1, 0.95))
	# eyebrow
	draw_line(hc + Vector2(2.2, -4.2), hc + Vector2(6.8, -4.4), HAIR_DARK, 1.1, true)
	# nose and lips
	draw_line(hc + Vector2(3.6, 1.4), hc + Vector2(4.2, 2.6), SKIN_SHADE, 0.9, true)
	draw_line(hc + Vector2(4.8, 4.4), hc + Vector2(6.8, 4.2), Color(0.82, 0.42, 0.44, 0.95), 1.5, true)
	# hair cap around the head
	draw_circle(hc + Vector2(-1.8, -2.8), 8.8, HAIR_MID)
	draw_circle(hc + Vector2(-2.6, -4.2), 6.2, HAIR_LIGHT)


func _draw_fringe() -> void:
	# swept bangs with a middle part
	var pts := PackedVector2Array([
		Vector2(-6.8, -26.6), Vector2(-5.6, -32.4), Vector2(-1.0, -35.2),
		Vector2(4.6, -35.0), Vector2(10.6, -31.0), Vector2(9.4, -27.4),
		Vector2(6.4, -30.6), Vector2(3.2, -27.6), Vector2(0.6, -31.0),
		Vector2(-2.8, -27.8),
	])
	_shape(pts, HAIR_LIGHT, 0.9)
	draw_polyline(PackedVector2Array([
		Vector2(9.4, -27.4), Vector2(6.4, -30.6), Vector2(3.2, -27.6),
		Vector2(0.6, -31.0), Vector2(-2.8, -27.8),
	]), HAIR_DARK, 1.0, true)
	draw_line(Vector2(1.2, -34.4), Vector2(2.2, -31.6), HAIR_MID, 1.0, true)
	# loose side locks in front of the ears
	var sway := sin(_t * 6.0) * 1.2
	_draw_strand(Vector2(-4.4, -27.0), Vector2(-0.35, 0.94), 13.0, 2.0, 1.2, 0.5 + sway * 0.2, HAIR_MID)
	_draw_strand(Vector2(9.0, -27.4), Vector2(0.35, 0.94), 11.5, 1.8, 1.2, 1.7 + sway * 0.2, HAIR_MID)


func _draw_braids() -> void:
	var sway := sin(_t * 6.0) * 1.1 + clampf(speed, 0.0, 420.0) * 0.002
	for side in [-1.0, 1.0]:
		var start := Vector2(side * 6.2 + 1.0, -22.0)
		var end := Vector2(side * 4.8 + 1.0 - sway * 0.4, -4.2)
		var n := 7
		for k in n:
			var s := float(k) / float(n - 1)
			var p := start.lerp(end, s) + Vector2(sin(s * 5.0 + side) * 0.8, 0.0)
			var r := 1.9 - s * 0.55
			var col: Color = HAIR_LIGHT if k % 2 == 0 else HAIR_MID
			draw_circle(p, r, col)
			draw_arc(p, r, 0.4, 2.7, 8, OUTLINE, 0.8, true)
			draw_circle(p + Vector2(-0.5, -0.5), r * 0.35, Color(1, 1, 1, 0.35))
		# gold tie and green gem at the braid end
		draw_line(end + Vector2(-1.8, -0.6), end + Vector2(1.8, -0.6), GOLD, 1.7, true)
		draw_circle(end + Vector2(0.0, 1.4), 1.5, GEM)
		draw_circle(end + Vector2(-0.3, 1.1), 0.55, GEM_LIGHT)
		draw_line(end + Vector2(0.0, 2.4), end + Vector2(side * 0.5, 4.4), GOLD_LIGHT, 1.0, true)


func _draw_crown() -> void:
	# gold circlet with leaf points and a central green gem
	var band := PackedVector2Array([
		Vector2(-5.2, -32.6), Vector2(-1.0, -34.4), Vector2(3.4, -34.8),
		Vector2(7.6, -34.0), Vector2(10.2, -32.4), Vector2(9.6, -30.8),
		Vector2(6.8, -32.2), Vector2(3.4, -32.8), Vector2(-0.8, -32.4),
		Vector2(-4.6, -31.0),
	])
	_shape(band, GOLD, 0.9)
	# leaf spikes
	var leaves := [
		[Vector2(-5.0, -32.4), Vector2(-7.6, -36.6), Vector2(-2.6, -34.2)],
		[Vector2(-1.6, -34.0), Vector2(-1.4, -39.0), Vector2(1.2, -35.0)],
		[Vector2(6.2, -33.8), Vector2(8.8, -38.4), Vector2(9.6, -32.6)],
	]
	for lf in leaves:
		_shape(PackedVector2Array([lf[0], lf[1], lf[2]]), GOLD_LIGHT, 0.8)
	# central gem: diamond in gold setting
	var gem_c := Vector2(3.6, -33.6)
	draw_colored_polygon(PackedVector2Array([
		gem_c + Vector2(0.0, -3.6), gem_c + Vector2(2.6, 0.0),
		gem_c + Vector2(0.0, 2.8), gem_c + Vector2(-2.6, 0.0),
	]), GOLD_LIGHT)
	draw_colored_polygon(PackedVector2Array([
		gem_c + Vector2(0.0, -2.4), gem_c + Vector2(1.7, 0.0),
		gem_c + Vector2(0.0, 1.8), gem_c + Vector2(-1.7, 0.0),
	]), GEM)
	draw_colored_polygon(PackedVector2Array([
		gem_c + Vector2(0.0, -2.0), gem_c + Vector2(1.0, -0.4),
		gem_c + Vector2(0.0, 0.2), gem_c + Vector2(-0.7, -0.5),
	]), GEM_LIGHT)
	# small side gems
	draw_circle(Vector2(-3.2, -32.2), 0.9, GEM)
	draw_circle(Vector2(8.6, -32.6), 0.9, GEM)


func _draw_vault() -> void:
	var ang := vault_progress * TAU * 1.3
	draw_set_transform(Vector2(0.0, 12.0), ang, Vector2(float(facing), 1.0))
	draw_circle(Vector2.ZERO, 17.0, EMERALD_DARK)
	draw_circle(Vector2(2.0, -2.0), 13.0, EMERALD)
	draw_arc(Vector2.ZERO, 14.5, -1.2, 0.9, 12, GOLD, 2.0, true)
	draw_circle(Vector2(7.0, -5.0), 6.0, WHITE_CLOTH)
	draw_circle(Vector2(9.0, -8.0), 4.6, SKIN)
	# tiny gold crown on the rolling head
	draw_arc(Vector2(9.0, -8.5), 4.4, -2.7, -0.5, 6, GOLD, 1.5, true)
	_draw_strand(Vector2(-6.0, -6.0), Vector2(-1.0, 0.2), 26.0, 5.0, 4.0, 0.3, HAIR_LIGHT)
	# dust streak behind the roll
	draw_arc(Vector2(-14.0, 10.0), 16.0, -0.6, 0.5, 8, Color(0.9, 0.86, 0.78, 0.4), 2.4, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
