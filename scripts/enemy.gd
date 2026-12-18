class_name DarkKnight
extends Node2D
## Patrolling castle guard. Can be defeated by jumping on the helmet.

const STEEL := Color(0.2, 0.21, 0.32)
const STEEL_LIGHT := Color(0.42, 0.45, 0.62)
const STEEL_DARK := Color(0.09, 0.09, 0.16)
const PURPLE := Color(0.45, 0.25, 0.7)
const CAPE := Color(0.22, 0.08, 0.28)
const GOLD := Color(1.0, 0.83, 0.36)

var patrol_min := 0.0
var patrol_max := 100.0
var speed := 80.0
var dir := 1
var alive := true

var _t := 0.0
var _defeat_t := 0.0
var _half := Vector2(18.0, 28.0)


func setup(x_min: float, x_max: float, spd: float = 80.0, start_x: float = INF) -> void:
	patrol_min = x_min
	patrol_max = x_max
	speed = spd
	if start_x != INF:
		position.x = start_x


func _ready() -> void:
	add_to_group("enemies")
	z_index = 4
	_t = fposmod(position.x * 0.013, TAU)


func defeat() -> void:
	if not alive:
		return
	alive = false
	_defeat_t = 0.55
	queue_redraw()


func check_player(p: Player) -> StringName:
	if not alive or p == null:
		return &""
	var center := global_position + Vector2(0.0, -_half.y)
	var p_center := p.global_position
	var dx := absf(p_center.x - center.x)
	if dx > _half.x + 15.0:
		return &""
	var p_top := p_center.y - 30.0
	var p_bottom := p_center.y + 30.0
	var e_top := center.y - _half.y
	var e_bottom := center.y + _half.y
	if p_bottom < e_top + 4.0 or p_top > e_bottom:
		return &""
	if p.velocity.y > 30.0 and p_bottom <= center.y - 4.0:
		return &"stomp"
	return &"hit"


func _process(delta: float) -> void:
	_t += delta
	if alive:
		position.x += float(dir) * speed * delta
		if position.x >= patrol_max:
			position.x = patrol_max
			dir = -1
		elif position.x <= patrol_min:
			position.x = patrol_min
			dir = 1
	else:
		_defeat_t -= delta
		if _defeat_t <= 0.0:
			queue_free()
			return
	if Fx.near_view(self, 240.0):
		queue_redraw()


func _draw() -> void:
	if not alive:
		var k := clampf(_defeat_t / 0.55, 0.0, 1.0)
		draw_set_transform(Vector2(0.0, 0.0), 0.0, Vector2(1.4 - 0.4 * k, 0.15 + 0.85 * k))
	elif dir < 0:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0, 1.0))
	else:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var bob := sin(_t * 8.0) * 1.5
	var wave := sin(_t * 6.0) * 3.0

	# tattered cape
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -46.0 + bob), Vector2(-26.0, -34.0 + wave), Vector2(-31.0, -2.0 + wave * 0.5),
		Vector2(-17.0, -9.0), Vector2(-2.0, -12.0),
	]), CAPE)

	# legs
	draw_line(Vector2(-6.0, -22.0 + bob), Vector2(-8.0 - bob, -4.0), STEEL_DARK, 8.0, true)
	draw_line(Vector2(6.0, -22.0 + bob), Vector2(8.0 + bob, -4.0), STEEL, 8.0, true)
	draw_rect(Rect2(-14.0 - bob, -6.0, 15.0, 6.0), STEEL_DARK)
	draw_rect(Rect2(1.0 + bob, -6.0, 15.0, 6.0), STEEL)

	# shield arm (behind)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-31.0, -40.0 + bob), Vector2(-15.0, -43.0 + bob), Vector2(-14.0, -21.0 + bob),
		Vector2(-22.0, -10.0 + bob), Vector2(-31.0, -20.0 + bob),
	]), STEEL_DARK)
	draw_line(Vector2(-29.5, -39.0 + bob), Vector2(-22.0, -12.0 + bob), GOLD, 1.6, true)
	draw_circle(Vector2(-22.0, -29.0 + bob), 4.0, PURPLE)

	# torso
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14.0, -46.0 + bob), Vector2(14.0, -46.0 + bob), Vector2(16.0, -30.0 + bob),
		Vector2(11.0, -19.0 + bob), Vector2(-11.0, -19.0 + bob), Vector2(-16.0, -30.0 + bob),
	]), STEEL)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9.0, -43.0 + bob), Vector2(9.0, -43.0 + bob), Vector2(11.0, -30.0 + bob),
		Vector2(5.0, -23.0 + bob), Vector2(-5.0, -23.0 + bob), Vector2(-11.0, -30.0 + bob),
	]), STEEL_LIGHT)
	draw_line(Vector2(0.0, -42.0 + bob), Vector2(0.0, -24.0 + bob), STEEL_DARK, 1.6, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0.0, -39.0 + bob), Vector2(5.0, -32.0 + bob), Vector2(0.0, -25.0 + bob), Vector2(-5.0, -32.0 + bob),
	]), PURPLE)

	# pauldrons
	draw_circle(Vector2(-16.0, -44.0 + bob), 8.0, STEEL_DARK)
	draw_circle(Vector2(16.0, -44.0 + bob), 8.0, STEEL)
	draw_circle(Vector2(-17.5, -46.0 + bob), 3.0, STEEL_LIGHT)
	draw_circle(Vector2(14.5, -46.0 + bob), 3.0, STEEL_LIGHT)

	# sword arm (front)
	draw_line(Vector2(18.0, -40.0 + bob), Vector2(26.0, -24.0 + bob), STEEL, 7.0, true)
	draw_line(Vector2(26.0, -24.0 + bob), Vector2(32.0, -12.0 + bob), STEEL_DARK, 6.0, true)

	# long sword held forward
	var hand := Vector2(32.0, -12.0 + bob)
	var sdir := Vector2(0.5, 0.86).normalized()
	var tip := hand + sdir * 38.0
	var perp := Vector2(-sdir.y, sdir.x)
	draw_line(hand, tip, Color(0.82, 0.86, 0.97), 4.4, true)
	draw_line(hand, tip, Color(1.0, 1.0, 1.0, 0.6), 1.2, true)
	draw_line(hand - perp * 8.0, hand + perp * 8.0, GOLD, 3.0, true)
	draw_line(hand, hand - sdir * 8.0, Color(0.3, 0.2, 0.12), 4.0, true)
	draw_circle(hand - sdir * 9.0, 3.0, GOLD)

	# helmet
	var hc := Vector2(1.0, -56.0 + bob)
	draw_colored_polygon(PackedVector2Array([
		hc + Vector2(-4.0, -8.0), hc + Vector2(-17.0, -16.0 + wave * 0.5), hc + Vector2(-12.0, -1.0), hc + Vector2(-2.0, -4.0),
	]), Color(0.7, 0.25, 0.45))
	draw_line(hc + Vector2(-10.0, -6.0), hc + Vector2(-17.0, -16.0), STEEL_LIGHT, 3.5, true)
	draw_line(hc + Vector2(10.0, -6.0), hc + Vector2(17.0, -16.0), STEEL_LIGHT, 3.5, true)
	draw_circle(hc, 12.0, STEEL)
	draw_colored_polygon(PackedVector2Array([
		hc + Vector2(-11.0, -4.0), hc + Vector2(11.0, -4.0), hc + Vector2(12.0, 8.0),
		hc + Vector2(0.0, 14.0), hc + Vector2(-12.0, 8.0),
	]), STEEL_DARK)
	draw_circle(hc + Vector2(-4.0, -5.0), 5.0, Color(STEEL_LIGHT.r, STEEL_LIGHT.g, STEEL_LIGHT.b, 0.55))
	# glowing visor
	draw_circle(hc + Vector2(4.0, 1.5), 8.0, Color(1.0, 0.3, 0.45, 0.22))
	draw_line(hc + Vector2(-2.0, 1.5), hc + Vector2(8.0, 1.5), Color(1.0, 0.38, 0.5), 3.0, true)
	draw_circle(hc + Vector2(7.0, 1.5), 2.2, Color(1.0, 0.85, 0.8))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
