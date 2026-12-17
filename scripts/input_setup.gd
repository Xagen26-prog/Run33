extends Node
## Registers all input actions in code.
## This keeps the project compatible with Godot 4.3, 4.4, 4.5, 4.6 and 4.7
## without relying on version-specific serialized InputEvent blocks.

func _enter_tree() -> void:
	_add_action(&"jump", [KEY_SPACE, KEY_ENTER, KEY_W, KEY_UP], [MOUSE_BUTTON_LEFT])
	_add_action(&"restart", [KEY_R], [])
	_add_action(&"back", [KEY_ESCAPE], [])


func _add_action(action: StringName, keys: Array, mouse_buttons: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)
	for button in mouse_buttons:
		var mb := InputEventMouseButton.new()
		mb.button_index = button
		InputMap.action_add_event(action, mb)
