extends Node2D
## Draws the elven princess from the sprite sheet textures/hero_sheet.png.
## Sheet layout: 8 columns x 2 rows of 128x256 frames, characters face right.
## Row 0: idle, run x4, (extra), jump, glide.
## Row 1: wall cling, vault roll x2, fall, (extra), dead, win x2.
## States: run, jump, fall, wall, glide, vault, dead, win.

const TEX: Texture2D = preload("res://textures/hero_sheet.png")
const CELL_W := 128.0
const CELL_H := 256.0
const CENTER_X := 64.0
const SCALE := 0.42
const FOOT_Y := 30.0

# Each frame: [column, row, bottom pixel of the character inside the cell].
# The frame bottom is aligned to FOOT_Y so the feet stay on the ground.
const IDLE := [0, 0, 244]
const RUN_FRAMES := [[1, 0, 241], [2, 0, 240], [3, 0, 239], [4, 0, 240]]
const JUMP := [6, 0, 238]
const FALL := [3, 1, 242]
const WALL := [0, 1, 248]
const GLIDE := [7, 0, 220]
const VAULT_A := [1, 1, 231]
const VAULT_B := [2, 1, 218]
const DEAD := [5, 1, 238]
const WIN_A := [6, 1, 256]
const WIN_B := [7, 1, 243]

var facing := 1
var state_name: StringName = &"run"
var speed := 0.0
var vy := 0.0
var vault_progress := 0.0

var _t := 0.0
var _run_phase := 0.0


func _process(delta: float) -> void:
	_t += delta
	_run_phase += delta * (3.5 + clampf(speed, 0.0, 460.0) * 0.022)
	queue_redraw()


func _current_frame() -> Array:
	match state_name:
		&"jump":
			return JUMP
		&"fall":
			return FALL
		&"wall":
			return WALL
		&"glide":
			return GLIDE
		&"vault":
			return VAULT_B if vault_progress > 0.45 else VAULT_A
		&"dead":
			return DEAD
		&"win":
			return WIN_B if int(_t / 0.6) % 2 == 1 else WIN_A
		_:
			if speed < 60.0:
				return IDLE
			var idx := int(_run_phase / (PI * 0.5)) % RUN_FRAMES.size()
			return RUN_FRAMES[idx]


func _draw() -> void:
	var f: Array = _current_frame()
	var col := float(f[0])
	var row := float(f[1])
	var bottom := float(f[2])
	var src := Rect2(col * CELL_W, row * CELL_H, CELL_W, CELL_H)
	var dest := Rect2(
		-CENTER_X * SCALE,
		FOOT_Y - bottom * SCALE,
		CELL_W * SCALE,
		CELL_H * SCALE
	)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
	draw_texture_rect_region(TEX, dest, src)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
