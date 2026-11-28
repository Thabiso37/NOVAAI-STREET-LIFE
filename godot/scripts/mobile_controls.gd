extends CanvasLayer
## Simple touch controls for Android. Each control presses a Godot InputMap action.

var controls: Dictionary = {}

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	_add_action_button(root, "▲", "move_forward")
	_add_action_button(root, "▼", "move_back")
	_add_action_button(root, "◀", "move_left")
	_add_action_button(root, "▶", "move_right")
	_add_action_button(root, "RUN", "run")
	_add_action_button(root, "ENTER / EXIT", "interact")
	get_viewport().size_changed.connect(_layout)
	_layout()

func _add_action_button(root: Control, label: String, action: String) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(64, 58)
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(1, 1, 1, 0.82)
	button.add_theme_font_size_override("font_size", 15)
	root.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	controls[action] = button

func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var left := Vector2(22, size.y - 190)
	controls["move_forward"].position = left + Vector2(68, 0)
	controls["move_left"].position = left + Vector2(0, 62)
	controls["move_back"].position = left + Vector2(68, 62)
	controls["move_right"].position = left + Vector2(136, 62)
	controls["run"].position = Vector2(size.x - 166, size.y - 128)
	controls["interact"].position = Vector2(size.x - 166, size.y - 196)
