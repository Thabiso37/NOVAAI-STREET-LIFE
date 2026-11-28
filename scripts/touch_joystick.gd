extends Control

var value := Vector2.ZERO
var active_touch := -1
var knob_position := Vector2.ZERO
const RADIUS := 54.0
const KNOB_RADIUS := 21.0

func _ready() -> void:
	custom_minimum_size = Vector2(128, 128)
	mouse_filter = Control.MOUSE_FILTER_STOP
	knob_position = size * 0.5

func get_value() -> Vector2:
	return value

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and active_touch == -1:
			active_touch = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			value = Vector2.ZERO
			knob_position = size * 0.5
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			active_touch = 0
			_update_stick(event.position)
		else:
			active_touch = -1
			value = Vector2.ZERO
			knob_position = size * 0.5
			queue_redraw()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_stick(event.position)

func _update_stick(local_position: Vector2) -> void:
	var center := size * 0.5
	var offset := local_position - center
	value = Vector2(offset.x, -offset.y).limit_length(RADIUS) / RADIUS
	knob_position = center + offset.limit_length(RADIUS)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(0.04, 0.06, 0.08, 0.42))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.72), 3.0)
	draw_circle(knob_position, KNOB_RADIUS, Color(0.92, 0.94, 0.98, 0.8))
	draw_arc(knob_position, KNOB_RADIUS, 0.0, TAU, 32, Color(0.1, 0.1, 0.12, 0.9), 2.0)
