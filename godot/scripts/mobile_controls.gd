extends CanvasLayer
## Touch HUD for NOVAAI STREET LIFE. Kept lightweight for lower-end Android phones.

var controls: Dictionary = {}
var hud_root: Control
var location_label: Label
var cash_label: Label
var wanted_label: Label
var health_bar: ProgressBar
var stamina_bar: ProgressBar
var info_label: Label
var minimap: MiniMap

class MiniMap extends Control:
	func _draw() -> void:
		var centre := size * 0.5
		var radius := minf(size.x, size.y) * 0.48
		draw_circle(centre, radius, Color(0.035, 0.055, 0.075, 0.88))
		draw_arc(centre, radius - 2.0, 0.0, TAU, 48, Color(0.88, 0.91, 0.94, 0.95), 3.0, true)
		for i in range(-2, 3):
			var offset := float(i) * radius * 0.34
			draw_line(Vector2(centre.x + offset, centre.y - radius * 0.82), Vector2(centre.x + offset, centre.y + radius * 0.82), Color(0.55, 0.62, 0.67, 0.42), 5.0)
			draw_line(Vector2(centre.x - radius * 0.82, centre.y + offset), Vector2(centre.x + radius * 0.82, centre.y + offset), Color(0.55, 0.62, 0.67, 0.42), 5.0)
		draw_line(centre + Vector2(-radius * 0.82, radius * 0.30), centre + Vector2(radius * 0.82, -radius * 0.30), Color(0.95, 0.76, 0.25, 0.9), 7.0)
		var player_marker := PackedVector2Array()
		player_marker.append(centre + Vector2(0, -12))
		player_marker.append(centre + Vector2(-8, 9))
		player_marker.append(centre + Vector2(8, 9))
		draw_colored_polygon(player_marker, Color(1.0, 1.0, 1.0, 1.0))

func _ready() -> void:
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(hud_root)
	_build_hud()
	_build_touch_controls()
	get_viewport().size_changed.connect(_layout)
	_layout()

func _panel_style(colour: Color, radius: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.border_color = Color(1, 1, 1, 0.18)
	return style

func _build_hud() -> void:
	minimap = MiniMap.new()
	minimap.custom_minimum_size = Vector2(118, 118)
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(minimap)

	location_label = Label.new()
	location_label.text = "EVATON MALL\nEvaton, Gauteng"
	location_label.add_theme_font_size_override("font_size", 15)
	location_label.add_theme_color_override("font_color", Color.WHITE)
	location_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	location_label.add_theme_constant_override("shadow_offset_x", 1)
	location_label.add_theme_constant_override("shadow_offset_y", 1)
	location_label.add_theme_stylebox_override("normal", _panel_style(Color(0.035, 0.075, 0.13, 0.88), 10))
	location_label.add_theme_constant_override("line_spacing", 2)
	location_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(location_label)

	cash_label = Label.new()
	cash_label.text = "R 0"
	cash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cash_label.add_theme_font_size_override("font_size", 22)
	cash_label.add_theme_color_override("font_color", Color(0.45, 1.0, 0.36))
	cash_label.add_theme_stylebox_override("normal", _panel_style(Color(0.025, 0.035, 0.045, 0.9), 10))
	cash_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(cash_label)

	wanted_label = Label.new()
	wanted_label.text = "★ ★ ★ ★ ★"
	wanted_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wanted_label.add_theme_font_size_override("font_size", 17)
	wanted_label.add_theme_color_override("font_color", Color(0.62, 0.67, 0.72, 0.7))
	wanted_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(wanted_label)

	health_bar = _make_status_bar(Color(0.92, 0.20, 0.16))
	stamina_bar = _make_status_bar(Color(0.12, 0.63, 0.95))
	hud_root.add_child(health_bar)
	hud_root.add_child(stamina_bar)

	info_label = Label.new()
	info_label.text = "NOVAAI STREET LIFE  •  Your City. Your Story."
	info_label.add_theme_font_size_override("font_size", 13)
	info_label.add_theme_color_override("font_color", Color.WHITE)
	info_label.add_theme_stylebox_override("normal", _panel_style(Color(0.025, 0.035, 0.045, 0.82), 9))
	info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(info_label)

func _make_status_bar(fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _panel_style(Color(0.02, 0.025, 0.03, 0.88), 5))
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill
	fill_style.corner_radius_top_left = 5
	fill_style.corner_radius_top_right = 5
	fill_style.corner_radius_bottom_left = 5
	fill_style.corner_radius_bottom_right = 5
	bar.add_theme_stylebox_override("fill", fill_style)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar

func _build_touch_controls() -> void:
	_add_action_button("▲", "move_forward")
	_add_action_button("▼", "move_back")
	_add_action_button("◀", "move_left")
	_add_action_button("▶", "move_right")
	_add_action_button("RUN", "run")
	_add_action_button("ENTER", "interact")

func _add_action_button(label: String, action: String) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(54, 48)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.035, 0.075, 0.13, 0.72), 13))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.10, 0.28, 0.48, 0.94), 13))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.08, 0.16, 0.25, 0.88), 13))
	hud_root.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	controls[action] = button

func _layout() -> void:
	if not is_instance_valid(hud_root):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var scale_factor := clampf(viewport_size.x / 420.0, 0.72, 1.0)
	var map_size := 112.0 * scale_factor
	minimap.position = Vector2(12, 12)
	minimap.size = Vector2(map_size, map_size)
	location_label.position = Vector2(20 + map_size, 18)
	location_label.size = Vector2(164 * scale_factor, 52)
	location_label.add_theme_font_size_override("font_size", int(14 * scale_factor))
	cash_label.position = Vector2(viewport_size.x - 100 * scale_factor - 12, 12)
	cash_label.size = Vector2(100 * scale_factor, 38)
	wanted_label.position = Vector2(viewport_size.x - 148 * scale_factor - 12, 52)
	wanted_label.size = Vector2(148 * scale_factor, 25)
	health_bar.position = Vector2(viewport_size.x - 132 * scale_factor - 12, 80)
	health_bar.size = Vector2(132 * scale_factor, 10)
	stamina_bar.position = Vector2(viewport_size.x - 132 * scale_factor - 12, 94)
	stamina_bar.size = Vector2(132 * scale_factor, 8)
	info_label.position = Vector2(12, viewport_size.y - 34)
	info_label.size = Vector2(minf(300 * scale_factor, viewport_size.x - 24), 25)
	var button_size := Vector2(52, 46) * scale_factor
	for action in controls:
		controls[action].custom_minimum_size = button_size
	var left := Vector2(14, viewport_size.y - 166 * scale_factor)
	controls["move_forward"].position = left + Vector2(54, 0) * scale_factor
	controls["move_left"].position = left + Vector2(0, 48) * scale_factor
	controls["move_back"].position = left + Vector2(54, 48) * scale_factor
	controls["move_right"].position = left + Vector2(108, 48) * scale_factor
	controls["run"].position = Vector2(viewport_size.x - 70 * scale_factor - 14, viewport_size.y - 72 * scale_factor)
	controls["interact"].position = Vector2(viewport_size.x - 70 * scale_factor - 14, viewport_size.y - 130 * scale_factor)
