extends CanvasLayer
## Full-screen vignette and flash overlay. Created from game.tscn.

const VIGNETTE_SHADER := preload("res://shaders/vignette.gdshader")

var _rect: ColorRect
var _mat: ShaderMaterial
var _flash := 0.0
var _flash_decay := 3.0


func _ready() -> void:
	layer = 15
	_rect = ColorRect.new()
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color(1, 1, 1, 1)
	_mat = ShaderMaterial.new()
	_mat.shader = VIGNETTE_SHADER
	_rect.material = _mat
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func flash(amount: float = 1.0, color: Color = Color(1.0, 0.95, 0.8, 1.0), decay: float = 3.0) -> void:
	_flash = maxf(_flash, clampf(amount, 0.0, 1.0))
	_flash_decay = decay
	if _mat != null:
		_mat.set_shader_parameter("flash_color", color)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - _flash_decay * delta)
	if _mat != null:
		_mat.set_shader_parameter("flash", _flash)
