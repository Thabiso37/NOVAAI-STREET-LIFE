extends CharacterBody3D

const WALK_SPEED := 4.5
const SPRINT_SPEED := 7.0
const TURN_RATE := 10.0

var joystick: Control
var sprinting := false
var camera_yaw := 0.0

func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if joystick != null and joystick.has_method("get_value"):
		var touch_value: Vector2 = joystick.get_value()
		if touch_value.length() > 0.08:
			input_vector = touch_value

	input_vector = input_vector.limit_length()
	var speed := SPRINT_SPEED if sprinting or Input.is_action_pressed("sprint") else WALK_SPEED

	var forward := Vector3(sin(camera_yaw), 0.0, cos(camera_yaw))
	var right := Vector3(forward.z, 0.0, -forward.x)
	var move_direction := (right * input_vector.x + forward * input_vector.y).normalized()

	if move_direction.length() > 0.01:
		velocity.x = move_direction.x * speed
		velocity.z = move_direction.z * speed
		var target_angle := atan2(move_direction.x, move_direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, minf(TURN_RATE * delta, 1.0))
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 5.0 * delta)

	if not is_on_floor():
		velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
	else:
		velocity.y = 0.0

	move_and_slide()
